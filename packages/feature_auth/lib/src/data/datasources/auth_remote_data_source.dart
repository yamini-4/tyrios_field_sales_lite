import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../models/auth_tokens_dto.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthTokensDto> login({
    required String email,
    required String password,
  });
}

@LazySingleton(as: AuthRemoteDataSource)
class DioAuthRemoteDataSource implements AuthRemoteDataSource {
  const DioAuthRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<AuthTokensDto> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/token',
      data: <String, dynamic>{
        'email': email,
        'password': password,
      },
    );
    return AuthTokensDto.fromJson(response.data!);
  }
}
