import 'dart:async';

import 'package:core_common/core_common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/usecases/logout_use_case.dart';
import '../../domain/usecases/restore_session_use_case.dart';
import 'auth_state.dart';

@lazySingleton
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._restoreSessionUseCase,
    this._logoutUseCase,
    this._sessionController,
  ) : super(const AuthState.initial()) {
    _forcedLogoutSub = _sessionController.forcedLogoutStream.listen((reason) {
      if (!isClosed) {
        emit(AuthState.unauthenticated(message: reason));
      }
    });
    _sessionSub = _sessionController.sessionStream.listen((session) {
      if (isClosed) return;
      if (session != null && state is AuthAuthenticated) {
        emit(AuthState.authenticated(session));
      }
    });
  }

  final RestoreSessionUseCase _restoreSessionUseCase;
  final LogoutUseCase _logoutUseCase;
  final SessionController _sessionController;

  StreamSubscription<String>? _forcedLogoutSub;
  StreamSubscription<UserSession?>? _sessionSub;

  Future<void> checkExistingSession() async {
    final session = await _restoreSessionUseCase();
    if (isClosed) return;
    if (session != null) {
      emit(AuthState.authenticated(session));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  void onLoginSucceeded(UserSession session) {
    emit(AuthState.authenticated(session));
  }

  Future<void> logout() async {
    await _logoutUseCase();
    if (!isClosed) {
      emit(const AuthState.unauthenticated());
    }
  }

  @disposeMethod
  @override
  Future<void> close() async {
    await _forcedLogoutSub?.cancel();
    await _sessionSub?.cancel();
    return super.close();
  }
}
