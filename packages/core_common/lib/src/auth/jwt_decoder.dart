import 'dart:convert';

import 'package:injectable/injectable.dart';

import 'token_pair.dart';
import 'user_role.dart';
import 'user_session.dart';

class JwtClaims {
  const JwtClaims({
    required this.subject,
    required this.email,
    required this.role,
    required this.issuedAt,
    required this.expiresAt,
  });

  final String subject;
  final String email;
  final UserRole role;
  final DateTime issuedAt;
  final DateTime expiresAt;

  bool isExpired({DateTime? now}) {
    final current = now ?? DateTime.now().toUtc();
    return !expiresAt.isAfter(current);
  }
}

@lazySingleton
class JwtDecoder {
  const JwtDecoder();

  JwtClaims decode(String jwt) {
    final parts = jwt.split('.');
    if (parts.length != 3) {
      throw const FormatException('Invalid JWT format: expected 3 segments.');
    }

    final normalizedPayload = base64Url.normalize(parts[1]);
    final decodedBytes = base64Url.decode(normalizedPayload);
    final decodedJson =
        jsonDecode(utf8.decode(decodedBytes)) as Map<String, dynamic>;

    final sub = decodedJson['sub'] as String?;
    final email = decodedJson['email'] as String?;
    final roleClaim = decodedJson['role'] as String?;
    final expSeconds = decodedJson['exp'] as num?;
    final iatSeconds = decodedJson['iat'] as num?;

    if (sub == null || email == null || expSeconds == null) {
      throw const FormatException('Invalid JWT payload: missing required claims.');
    }

    return JwtClaims(
      subject: sub,
      email: email,
      role: UserRole.fromClaim(roleClaim),
      issuedAt: iatSeconds != null
          ? DateTime.fromMillisecondsSinceEpoch(
              (iatSeconds * 1000).round(),
              isUtc: true,
            )
          : DateTime.now().toUtc(),
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        (expSeconds * 1000).round(),
        isUtc: true,
      ),
    );
  }

  UserSession toSession(TokenPair tokens) {
    final claims = decode(tokens.accessToken);
    return UserSession(
      userId: claims.subject,
      email: claims.email,
      role: claims.role,
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      expiresAt: claims.expiresAt,
    );
  }
}
