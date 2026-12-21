//@GeneratedMicroModule;CoreCommonPackageModule;package:core_common/src/di/core_common_module.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_common/src/auth/jwt_decoder.dart' as _i393;
import 'package:core_common/src/auth/session_manager.dart' as _i131;
import 'package:core_common/src/di/core_common_module.dart' as _i767;
import 'package:core_common/src/network/network_status_controller.dart'
    as _i767;
import 'package:core_common/src/storage/clearable_cache.dart' as _i158;
import 'package:injectable/injectable.dart' as _i526;

class CoreCommonPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreCommonBindingsModule = _$CoreCommonBindingsModule();
    gh.lazySingleton<_i393.JwtDecoder>(() => const _i393.JwtDecoder());
    gh.lazySingleton<_i767.NetworkStatusController>(
      () => _i767.NetworkStatusController(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i158.CacheClearerRegistry>(
        () => _i158.CacheClearerRegistry());
    gh.lazySingleton<_i131.SessionController>(
      () => _i131.InMemorySessionManager(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i131.SessionProvider>(() => coreCommonBindingsModule
        .provideSessionProvider(gh<_i131.SessionController>()));
  }
}

class _$CoreCommonBindingsModule extends _i767.CoreCommonBindingsModule {}
