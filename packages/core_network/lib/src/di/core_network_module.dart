import 'package:core_common/core_common.dart';
import 'package:core_storage/core_storage.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../interceptors/token_refresh_interceptor.dart';
import '../mock/mock_backend_adapter.dart';

@module
abstract class CoreNetworkRegisterModule {
  @lazySingleton
  MockBackendAdapter provideMockBackendAdapter(
    NetworkStatusController networkStatus,
    JwtDecoder jwtDecoder,
  ) {
    return MockBackendAdapter(
      networkStatus: networkStatus,
      jwtDecoder: jwtDecoder,
    );
  }

  @Named('refreshDio')
  @lazySingleton
  Dio provideRefreshDio(
    EnvConfig envConfig,
    MockBackendAdapter mockAdapter,
  ) {
    final dio = Dio(
      BaseOptions(
        baseUrl: envConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: const <String, dynamic>{
          Headers.acceptHeader: Headers.jsonContentType,
          Headers.contentTypeHeader: Headers.jsonContentType,
        },
      ),
    );
    if (envConfig.useMockApi) {
      dio.httpClientAdapter = mockAdapter;
    }
    return dio;
  }

  @lazySingleton
  TokenRefreshInterceptor provideTokenRefreshInterceptor(
    TokenStorage tokenStorage,
    @Named('refreshDio') Dio refreshDio,
    SessionController sessionController,
    JwtDecoder jwtDecoder,
    CacheClearerRegistry cacheClearerRegistry,
  ) {
    return TokenRefreshInterceptor(
      tokenStorage: tokenStorage,
      refreshDio: refreshDio,
      sessionController: sessionController,
      jwtDecoder: jwtDecoder,
      cacheClearerRegistry: cacheClearerRegistry,
    );
  }

  @lazySingleton
  Dio provideApiDio(
    EnvConfig envConfig,
    TokenRefreshInterceptor tokenRefreshInterceptor,
    MockBackendAdapter mockAdapter,
  ) {
    final dio = Dio(
      BaseOptions(
        baseUrl: envConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: const <String, dynamic>{
          Headers.acceptHeader: Headers.jsonContentType,
          Headers.contentTypeHeader: Headers.jsonContentType,
        },
      ),
    );
    if (envConfig.useMockApi) {
      dio.httpClientAdapter = mockAdapter;
    }
    dio.interceptors.add(tokenRefreshInterceptor);
    return dio;
  }
}

@InjectableInit.microPackage()
void initCoreNetworkMicroPackage() {}
