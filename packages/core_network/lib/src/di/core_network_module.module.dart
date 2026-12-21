//@GeneratedMicroModule;CoreNetworkPackageModule;package:core_network/src/di/core_network_module.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_common/core_common.dart' as _i699;
import 'package:core_network/src/di/core_network_module.dart' as _i265;
import 'package:core_network/src/interceptors/token_refresh_interceptor.dart'
    as _i198;
import 'package:core_network/src/mock/mock_backend_adapter.dart' as _i1002;
import 'package:core_storage/core_storage.dart' as _i78;
import 'package:dio/dio.dart' as _i361;
import 'package:injectable/injectable.dart' as _i526;

class CoreNetworkPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreNetworkRegisterModule = _$CoreNetworkRegisterModule();
    gh.lazySingleton<_i1002.MockBackendAdapter>(
        () => coreNetworkRegisterModule.provideMockBackendAdapter(
              gh<_i699.NetworkStatusController>(),
              gh<_i699.JwtDecoder>(),
            ));
    gh.lazySingleton<_i361.Dio>(
      () => coreNetworkRegisterModule.provideRefreshDio(
        gh<_i699.EnvConfig>(),
        gh<_i1002.MockBackendAdapter>(),
      ),
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i198.TokenRefreshInterceptor>(
        () => coreNetworkRegisterModule.provideTokenRefreshInterceptor(
              gh<_i78.TokenStorage>(),
              gh<_i361.Dio>(instanceName: 'refreshDio'),
              gh<_i699.SessionController>(),
              gh<_i699.JwtDecoder>(),
              gh<_i699.CacheClearerRegistry>(),
            ));
    gh.lazySingleton<_i361.Dio>(() => coreNetworkRegisterModule.provideApiDio(
          gh<_i699.EnvConfig>(),
          gh<_i198.TokenRefreshInterceptor>(),
          gh<_i1002.MockBackendAdapter>(),
        ));
  }
}

class _$CoreNetworkRegisterModule extends _i265.CoreNetworkRegisterModule {}
