import 'package:core_common/core_common.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

@freezed
sealed class AuthState with _$AuthState {
  const factory AuthState.initial() = AuthInitial;

  const factory AuthState.authenticated(UserSession session) =
      AuthAuthenticated;

  const factory AuthState.unauthenticated({
    String? message,
  }) = AuthUnauthenticated;
}
