import 'package:core_common/core_common.dart';
import 'package:injectable/injectable.dart';

import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

@injectable
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserSession>> call({
    required String email,
    required String password,
  }) async {
    final emailError = AuthValidators.validateEmail(email);
    if (emailError != null) {
      return Err<UserSession>(Failure.validation(message: emailError));
    }
    final passwordError = AuthValidators.validatePassword(password);
    if (passwordError != null) {
      return Err<UserSession>(Failure.validation(message: passwordError));
    }
    return _repository.login(email: email.trim(), password: password);
  }
}
