import 'dart:async';

import 'package:core_common/core_common.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';

sealed class _RefreshOutcome {
  const _RefreshOutcome();
}

final class _RefreshSuccess extends _RefreshOutcome {
  const _RefreshSuccess(this.tokens);
  final TokenPair tokens;
}

final class _RefreshSessionExpired extends _RefreshOutcome {
  const _RefreshSessionExpired(this.reason);
  final String reason;
}

final class _RefreshOffline extends _RefreshOutcome {
  const _RefreshOffline(this.exception);
  final DioException exception;
}

/// Intercepts `401 Unauthorized` responses, refreshes tokens using a single-flight
/// [Completer] lock so concurrent 401s trigger only ONE `/auth/refresh` call,
/// retries transient 5xx on `/auth/refresh` once, and logs the user out if
/// the refresh token is rejected while preserving offline queues on network drops.
class TokenRefreshInterceptor extends Interceptor {
  TokenRefreshInterceptor({
    required TokenStorage tokenStorage,
    required Dio refreshDio,
    required SessionController sessionController,
    required JwtDecoder jwtDecoder,
    required CacheClearerRegistry cacheClearerRegistry,
  })  : _tokenStorage = tokenStorage,
        _refreshDio = refreshDio,
        _sessionController = sessionController,
        _jwtDecoder = jwtDecoder,
        _cacheClearerRegistry = cacheClearerRegistry;

  final TokenStorage _tokenStorage;
  final Dio _refreshDio;
  final SessionController _sessionController;
  final JwtDecoder _jwtDecoder;
  final CacheClearerRegistry _cacheClearerRegistry;

  static const String _retryMarkerKey = 'tyrios_retried_after_refresh';

  Completer<_RefreshOutcome>? _refreshCompleter;

  bool _isAuthEndpoint(String path) {
    return path == '/auth/token' || path == '/auth/refresh';
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isAuthEndpoint(options.uri.path)) {
      handler.next(options);
      return;
    }

    if (options.extra[_retryMarkerKey] != true) {
      final tokens = await _tokenStorage.readTokens();
      if (tokens != null) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestOptions = err.requestOptions;

    if (statusCode != 401 ||
        _isAuthEndpoint(requestOptions.uri.path) ||
        requestOptions.extra[_retryMarkerKey] == true) {
      handler.next(err);
      return;
    }

    final failedToken = _extractBearerToken(requestOptions);

    // Fast path: if another request already completed a refresh before this 401
    // reached onError, immediately retry with the newer stored access token.
    if (_refreshCompleter == null) {
      final currentStored = await _tokenStorage.readTokens();
      if (currentStored != null &&
          failedToken != null &&
          currentStored.accessToken != failedToken) {
        AppLogger.info(
          'REFRESH',
          'Token already refreshed by peer request; retrying ${requestOptions.method} ${requestOptions.uri.path}',
        );
        await _retryRequest(requestOptions, currentStored.accessToken, handler);
        return;
      }
    }

    final outcome = await _acquireRefreshedTokens();

    switch (outcome) {
      case _RefreshSuccess(:final tokens):
        await _retryRequest(requestOptions, tokens.accessToken, handler);
      case _RefreshOffline(:final exception):
        handler.reject(
          DioException.connectionError(
            requestOptions: requestOptions,
            reason: exception.message ?? 'Offline during token refresh.',
          ),
        );
      case _RefreshSessionExpired():
        handler.next(err);
    }
  }

  Future<_RefreshOutcome> _acquireRefreshedTokens() async {
    final existingCompleter = _refreshCompleter;
    if (existingCompleter != null) {
      AppLogger.info(
        'REFRESH',
        'Joining in-flight token refresh (single-flight lock active)...',
      );
      return existingCompleter.future;
    }

    final completer = Completer<_RefreshOutcome>();
    _refreshCompleter = completer;

    try {
      final outcome = await _executeRefreshCall();
      completer.complete(outcome);
      return outcome;
    } catch (e) {
      const fallback = _RefreshSessionExpired(
        'Unexpected error refreshing session.',
      );
      if (!completer.isCompleted) {
        completer.complete(fallback);
      }
      return fallback;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<_RefreshOutcome> _executeRefreshCall() async {
    final storedTokens = await _tokenStorage.readTokens();
    if (storedTokens == null || storedTokens.refreshToken.isEmpty) {
      await _forceLogout('Session expired: missing refresh token.');
      return const _RefreshSessionExpired(
        'Session expired: missing refresh token.',
      );
    }

    AppLogger.info(
      'REFRESH',
      '401 intercepted -> executing single-flight POST /auth/refresh',
    );

    // Attempt up to 2 tries ONLY when a transient 5xx hits /auth/refresh.
    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        final response = await _refreshDio.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: <String, dynamic>{
            'refreshToken': storedTokens.refreshToken,
          },
        );

        final body = response.data;
        final newAccess = body?['accessToken'] as String?;
        final newRefresh = body?['refreshToken'] as String?;
        if (newAccess == null || newRefresh == null) {
          await _forceLogout('Invalid refresh response from server.');
          return const _RefreshSessionExpired(
            'Invalid refresh response from server.',
          );
        }

        final newTokens = TokenPair(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );
        await _tokenStorage.saveTokens(newTokens);
        final updatedSession = _jwtDecoder.toSession(newTokens);
        _sessionController.updateSession(updatedSession);

        AppLogger.info(
          'REFRESH',
          'Token refresh succeeded (new exp: ${updatedSession.expiresAt.toIso8601String()})',
        );
        return _RefreshSuccess(newTokens);
      } on DioException catch (dioErr) {
        if (_isConnectivityFailure(dioErr)) {
          AppLogger.warn(
            'REFRESH',
            'Connectivity dropped mid-refresh; preserving stored session & offline queue.',
          );
          return _RefreshOffline(dioErr);
        }

        final status = dioErr.response?.statusCode ?? 0;
        if (status >= 500 && attempt == 1) {
          AppLogger.warn(
            'REFRESH',
            'Transient HTTP $status on /auth/refresh (attempt 1/2); retrying once...',
          );
          continue;
        }

        final reason = status == 401 || status == 403
            ? 'Your session has expired. Please log in again.'
            : 'Unable to refresh session (HTTP $status). Please log in again.';
        await _forceLogout(reason);
        return _RefreshSessionExpired(reason);
      }
    }

    await _forceLogout('Unable to refresh session. Please log in again.');
    return const _RefreshSessionExpired(
      'Unable to refresh session. Please log in again.',
    );
  }

  Future<void> _retryRequest(
    RequestOptions failedOptions,
    String freshAccessToken,
    ErrorInterceptorHandler handler,
  ) async {
    final retryHeaders = Map<String, dynamic>.from(failedOptions.headers)
      ..['Authorization'] = 'Bearer $freshAccessToken';
    final retryExtra = Map<String, dynamic>.from(failedOptions.extra)
      ..[_retryMarkerKey] = true;

    final retryOptions = failedOptions.copyWith(
      headers: retryHeaders,
      extra: retryExtra,
    );

    try {
      final response = await _refreshDio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.reject(retryError);
    }
  }

  Future<void> _forceLogout(String reason) async {
    await _tokenStorage.clearTokens();
    await _cacheClearerRegistry.clearAll();
    _sessionController.notifyForcedLogout(reason: reason);
  }

  bool _isConnectivityFailure(DioException e) {
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout;
  }

  String? _extractBearerToken(RequestOptions options) {
    final header = options.headers['Authorization']?.toString() ??
        options.headers['authorization']?.toString();
    if (header == null || !header.startsWith('Bearer ')) {
      return null;
    }
    return header.substring('Bearer '.length).trim();
  }
}
