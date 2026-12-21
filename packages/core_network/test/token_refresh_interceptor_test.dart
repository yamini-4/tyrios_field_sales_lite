import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:core_common/core_common.dart';
import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryTokenStorage implements TokenStorage {
  TokenPair? current;
  int clearCalls = 0;

  @override
  Future<TokenPair?> readTokens() async => current;

  @override
  Future<void> saveTokens(TokenPair tokens) async {
    current = tokens;
  }

  @override
  Future<void> clearTokens() async {
    clearCalls++;
    current = null;
  }
}

class _SpyCache implements ClearableCache {
  int clearCount = 0;

  @override
  String get cacheName => 'spy_leads_cache';

  @override
  Future<void> clearOnLogout() async {
    clearCount++;
  }
}

/// Deterministic test [HttpClientAdapter] for verifying concurrency and failure paths
/// of [TokenRefreshInterceptor].
class _ControllableAuthAdapter implements HttpClientAdapter {
  int refreshCalls = 0;
  int protectedCalls = 0;
  String validAccessToken = 'fresh_jwt';

  Future<ResponseBody> Function(int attempt)? onRefresh;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path == '/auth/refresh') {
      refreshCalls++;
      if (onRefresh != null) {
        return onRefresh!(refreshCalls);
      }
    }

    protectedCalls++;
    final auth = options.headers['Authorization']?.toString() ?? '';
    if (auth != 'Bearer $validAccessToken') {
      return ResponseBody.fromString(
        jsonEncode(<String, dynamic>{'error': 'Token expired'}),
        401,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }

    return ResponseBody.fromString(
      jsonEncode(<String, dynamic>{
        'ok': true,
        'path': options.uri.path,
      }),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _InMemoryTokenStorage tokenStorage;
  late InMemorySessionManager sessionManager;
  late CacheClearerRegistry cacheRegistry;
  late _SpyCache spyCache;
  late _ControllableAuthAdapter adapter;
  late Dio refreshDio;
  late Dio apiDio;
  const jwtDecoder = JwtDecoder();

  String buildJwt({required Duration ttlOffset}) {
    return MockJwtFactory.createAccessToken(
      userId: 'usr_rep_1',
      email: 'rep1@tyrios.test',
      role: UserRole.rep,
      issuedAt: DateTime.now().toUtc(),
      ttl: ttlOffset,
    );
  }

  setUp(() {
    tokenStorage = _InMemoryTokenStorage();
    sessionManager = InMemorySessionManager();
    cacheRegistry = CacheClearerRegistry();
    spyCache = _SpyCache();
    cacheRegistry.register(spyCache);

    adapter = _ControllableAuthAdapter();

    refreshDio = Dio(BaseOptions(baseUrl: 'https://api.dev.tyrios.test'))
      ..httpClientAdapter = adapter;

    final interceptor = TokenRefreshInterceptor(
      tokenStorage: tokenStorage,
      refreshDio: refreshDio,
      sessionController: sessionManager,
      jwtDecoder: jwtDecoder,
      cacheClearerRegistry: cacheRegistry,
    );

    apiDio = Dio(BaseOptions(baseUrl: 'https://api.dev.tyrios.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(interceptor);
  });

  tearDown(() async {
    await sessionManager.dispose();
  });

  test(
    'fires ONLY ONE /auth/refresh call when 5 concurrent requests fail with 401 and retries all 5',
    () async {
      final expiredJwt = buildJwt(ttlOffset: const Duration(seconds: -10));
      final refreshedJwt = buildJwt(ttlOffset: const Duration(seconds: 60));
      adapter.validAccessToken = refreshedJwt;

      await tokenStorage.saveTokens(
        TokenPair(accessToken: expiredJwt, refreshToken: 'rt_initial'),
      );

      adapter.onRefresh = (attempt) async {
        // Add small async delay so all 5 concurrent 401s overlap in flight.
        await Future<void>.delayed(const Duration(milliseconds: 40));
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'accessToken': refreshedJwt,
            'refreshToken': 'rt_rotated',
          }),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      };

      final responses = await Future.wait(<Future<Response<dynamic>>>[
        apiDio.get<dynamic>('/leads?page=1'),
        apiDio.get<dynamic>('/leads?page=2'),
        apiDio.get<dynamic>('/leads?q=Cauvery'),
        apiDio.get<dynamic>('/leads/1'),
        apiDio.get<dynamic>('/leads/2'),
      ]);

      expect(adapter.refreshCalls, 1, reason: 'Single-flight lock must coalesce refreshes');
      expect(responses, hasLength(5));
      for (final res in responses) {
        expect(res.statusCode, 200);
      }
      expect(tokenStorage.current?.accessToken, refreshedJwt);
      expect(tokenStorage.current?.refreshToken, 'rt_rotated');
      expect(sessionManager.currentSession?.email, 'rep1@tyrios.test');
    },
  );

  test(
    'retries transient HTTP 500 on /auth/refresh once before succeeding',
    () async {
      final expiredJwt = buildJwt(ttlOffset: const Duration(seconds: -5));
      final refreshedJwt = buildJwt(ttlOffset: const Duration(seconds: 60));
      adapter.validAccessToken = refreshedJwt;

      await tokenStorage.saveTokens(
        TokenPair(accessToken: expiredJwt, refreshToken: 'rt_valid'),
      );

      adapter.onRefresh = (attempt) async {
        if (attempt == 1) {
          return ResponseBody.fromString(
            jsonEncode(<String, dynamic>{'error': 'Simulated 500 chaos'}),
            500,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{
            'accessToken': refreshedJwt,
            'refreshToken': 'rt_rotated_after_500',
          }),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      };

      final response = await apiDio.get<Map<String, dynamic>>('/leads');

      expect(response.statusCode, 200);
      expect(adapter.refreshCalls, 2);
      expect(tokenStorage.clearCalls, 0);
      expect(spyCache.clearCount, 0);
    },
  );

  test(
    'logs user out and clears tokens + registered caches when /auth/refresh returns 401',
    () async {
      final expiredJwt = buildJwt(ttlOffset: const Duration(seconds: -5));
      await tokenStorage.saveTokens(
        TokenPair(accessToken: expiredJwt, refreshToken: 'rt_revoked'),
      );

      final forcedLogoutReasons = <String>[];
      final sub = sessionManager.forcedLogoutStream.listen(
        forcedLogoutReasons.add,
      );

      adapter.onRefresh = (_) async {
        return ResponseBody.fromString(
          jsonEncode(<String, dynamic>{'error': 'Refresh token revoked'}),
          401,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      };

      await expectLater(
        () => apiDio.get<dynamic>('/leads'),
        throwsA(isA<DioException>()),
      );

      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(adapter.refreshCalls, 1);
      expect(tokenStorage.current, isNull);
      expect(tokenStorage.clearCalls, 1);
      expect(spyCache.clearCount, 1);
      expect(forcedLogoutReasons, isNotEmpty);
    },
  );

  test(
    'preserves tokens and offline caches when connectivity drops mid-refresh',
    () async {
      final expiredJwt = buildJwt(ttlOffset: const Duration(seconds: -5));
      await tokenStorage.saveTokens(
        TokenPair(accessToken: expiredJwt, refreshToken: 'rt_still_valid'),
      );

      final forcedLogoutReasons = <String>[];
      final sub = sessionManager.forcedLogoutStream.listen(
        forcedLogoutReasons.add,
      );

      adapter.onRefresh = (_) async {
        throw DioException.connectionError(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          reason: 'Lost signal in rural Karnataka',
        );
      };

      await expectLater(
        () => apiDio.get<dynamic>('/leads'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );

      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(tokenStorage.current?.refreshToken, 'rt_still_valid');
      expect(tokenStorage.clearCalls, 0);
      expect(spyCache.clearCount, 0);
      expect(forcedLogoutReasons, isEmpty);
    },
  );

  test(
    'integrates end-to-end with MockBackendAdapter when 60s JWT expires',
    () async {
      var simulatedNow = DateTime.utc(2026, 6, 1, 10, 0, 0);
      final networkStatus = NetworkStatusController.forTesting();
      final mockBackend = MockBackendAdapter(
        networkStatus: networkStatus,
        failureRate: 0,
        simulatedLatency: Duration.zero,
        tokenTtl: const Duration(seconds: 60),
        clock: () => simulatedNow,
      );

      final e2eRefreshDio = Dio(BaseOptions(baseUrl: 'https://api.dev.tyrios.test'))
        ..httpClientAdapter = mockBackend;
      final e2eApiDio = Dio(BaseOptions(baseUrl: 'https://api.dev.tyrios.test'))
        ..httpClientAdapter = mockBackend
        ..interceptors.add(
          TokenRefreshInterceptor(
            tokenStorage: tokenStorage,
            refreshDio: e2eRefreshDio,
            sessionController: sessionManager,
            jwtDecoder: jwtDecoder,
            cacheClearerRegistry: cacheRegistry,
          ),
        );

      final loginRes = await e2eApiDio.post<Map<String, dynamic>>(
        '/auth/token',
        data: <String, dynamic>{
          'email': 'rep1@tyrios.test',
          'password': r'Pass@123',
        },
      );
      await tokenStorage.saveTokens(
        TokenPair(
          accessToken: loginRes.data!['accessToken'] as String,
          refreshToken: loginRes.data!['refreshToken'] as String,
        ),
      );

      // Advance clock past 60s TTL -> triggers 401 -> single-flight refresh -> 200
      simulatedNow = simulatedNow.add(const Duration(seconds: 61));

      final results = await Future.wait(<Future<Response<Map<String, dynamic>>>>[
        e2eApiDio.get<Map<String, dynamic>>('/leads?page=1'),
        e2eApiDio.get<Map<String, dynamic>>('/leads?page=2'),
      ]);

      expect(mockBackend.refreshCallCount, 1);
      expect((results[0].data!['items'] as List<dynamic>).length, 20);
      expect((results[1].data!['items'] as List<dynamic>).length, 2);

      await networkStatus.dispose();
    },
  );
}
