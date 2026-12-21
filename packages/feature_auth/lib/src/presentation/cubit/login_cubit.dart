import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/login_use_case.dart';
import '../../domain/validators/auth_validators.dart';
import 'auth_cubit.dart';
import 'login_state.dart';

@injectable
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(
    this._loginUseCase,
    this._authCubit,
  ) : super(const LoginState());

  final LoginUseCase _loginUseCase;
  final AuthCubit _authCubit;

  void onEmailChanged(String value) {
    emit(
      state.copyWith(
        email: value,
        emailError: null,
        submitErrorMessage: null,
      ),
    );
  }

  void onPasswordChanged(String value) {
    emit(
      state.copyWith(
        password: value,
        passwordError: null,
        submitErrorMessage: null,
      ),
    );
  }

  void togglePasswordVisibility() {
    emit(state.copyWith(obscurePassword: !state.obscurePassword));
  }

  void fillDemoCredentials({
    required String email,
    required String password,
  }) {
    emit(
      state.copyWith(
        email: email,
        password: password,
        emailError: null,
        passwordError: null,
        submitErrorMessage: null,
      ),
    );
  }

  Future<void> submit() async {
    if (state.isSubmitting) return;

    final emailError = AuthValidators.validateEmail(state.email);
    final passwordError = AuthValidators.validatePassword(state.password);

    if (emailError != null || passwordError != null) {
      emit(
        state.copyWith(
          emailError: emailError,
          passwordError: passwordError,
          submitErrorMessage: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        emailError: null,
        passwordError: null,
        submitErrorMessage: null,
      ),
    );

    final result = await _loginUseCase(
      email: state.email,
      password: state.password,
    );

    if (isClosed) return;

    result.fold(
      onFailure: (failure) {
        emit(
          state.copyWith(
            isSubmitting: false,
            submitErrorMessage: failure.message,
          ),
        );
      },
      onSuccess: (session) {
        emit(state.copyWith(isSubmitting: false));
        _authCubit.onLoginSucceeded(session);
      },
    );
  }
}
