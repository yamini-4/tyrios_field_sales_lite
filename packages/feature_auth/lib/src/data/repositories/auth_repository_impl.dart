import 'package:core_common/core_common.dart';
import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(
    this._remoteDataSource,
    this._tokenStorage,
    this._jwtDecoder,
    this._sessionController,
    this._cacheClearerRegistry,
  );

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;
  final JwtDecoder _jwtDecoder;
  final SessionController _sessionController;
  final CacheClearerRegistry _cacheClearerRegistry;

  @override
  Future<Result<UserSession>> login({
    required String email,
    required String password,
  }) async {
    try {
      final dto = await _remoteDataSource.login(
        email: email,
        password: password,
      );
      final tokens = dto.toTokenPair();
      final session = _jwtDecoder.toSession(tokens);
      await _tokenStorage.saveTokens(tokens);
      _sessionController.updateSession(session);
      AppLogger.info(
        'AUTH',
        'Login succeeded for ${session.email} (JWT role=${session.role.claimValue})',
      );
      return Success<UserSession>(session);
    } on DioException catch (e) {
      return Err<UserSession>(DioErrorMapper.map(e));
    } on FormatException catch (e) {
      return Err<UserSession>(
        Failure.server(message: 'Invalid authentication token: ${e.message}'),
      );
    }
  }

  @override
  Future<UserSession?> restoreSession() async {
    try {
      final storedTokens = await _tokenStorage.readTokens();
      if (storedTokens == null) {
        return null;
      }
      final session = _jwtDecoder.toSession(storedTokens);
      _sessionController.updateSession(session);
      AppLogger.info(
        'AUTH',
        'Restored persisted session for ${session.email} (role=${session.role.claimValue})',
      );
      return session;
    } catch (e) {
      AppLogger.warn('AUTH', 'Corrupt stored tokens found; clearing session.');
      await _tokenStorage.clearTokens();
      return null;
    }
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearTokens();
    await _cacheClearerRegistry.clearAll();
    _sessionController.updateSession(null);
    AppLogger.info('AUTH', 'User logged out; cleared tokens and cached data.');
  }
}
