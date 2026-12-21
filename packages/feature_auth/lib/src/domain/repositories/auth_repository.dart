import 'package:core_common/core_common.dart';

abstract interface class AuthRepository {
  Future<Result<UserSession>> login({
    required String email,
    required String password,
  });

  Future<UserSession?> restoreSession();

  Future<void> logout();
}
