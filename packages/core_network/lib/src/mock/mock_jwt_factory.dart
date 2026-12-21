import 'dart:convert';

import 'package:core_common/core_common.dart';
import 'package:uuid/uuid.dart';

class MockJwtFactory {
  const MockJwtFactory._();

  static const Uuid _uuid = Uuid();

  static String createAccessToken({
    required String userId,
    required String email,
    required UserRole role,
    required DateTime issuedAt,
    required Duration ttl,
  }) {
    final header = _encodeBase64UrlJson(<String, dynamic>{
      'alg': 'HS256',
      'typ': 'JWT',
    });

    final expiresAt = issuedAt.toUtc().add(ttl);
    final payload = _encodeBase64UrlJson(<String, dynamic>{
      'sub': userId,
      'email': email,
      'role': role.claimValue,
      'iat': issuedAt.toUtc().millisecondsSinceEpoch ~/ 1000,
      'exp': expiresAt.millisecondsSinceEpoch ~/ 1000,
      'jti': _uuid.v4(),
    });

    final signature = _encodeBase64UrlBytes(
      utf8.encode('mock-tyrios-sig-$userId-${_uuid.v4()}'),
    );

    return '$header.$payload.$signature';
  }

  static String createRefreshToken({required String userId}) {
    return 'rt_${userId}_${_uuid.v4()}';
  }

  static String _encodeBase64UrlJson(Map<String, dynamic> map) {
    return _encodeBase64UrlBytes(utf8.encode(jsonEncode(map)));
  }

  static String _encodeBase64UrlBytes(List<int> bytes) {
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}
