import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_role.dart';

part 'user_session.freezed.dart';

@freezed
abstract class UserSession with _$UserSession {
  const UserSession._();

  const factory UserSession({
    required String userId,
    required String email,
    required UserRole role,
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
  }) = _UserSession;

  bool isAccessTokenExpired({DateTime? now}) {
    final reference = now ?? DateTime.now().toUtc();
    return !expiresAt.isAfter(reference);
  }
}
