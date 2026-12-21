//@GeneratedMicroModule;CoreStoragePackageModule;package:core_storage/src/di/core_storage_module.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_storage/src/di/core_storage_module.dart' as _i446;
import 'package:core_storage/src/token_storage.dart' as _i817;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:injectable/injectable.dart' as _i526;

class CoreStoragePackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreStorageRegisterModule = _$CoreStorageRegisterModule();
    gh.lazySingleton<_i558.FlutterSecureStorage>(
        () => coreStorageRegisterModule.secureStorage);
    gh.lazySingleton<_i817.TokenStorage>(
        () => _i817.SecureTokenStorage(gh<_i558.FlutterSecureStorage>()));
  }
}

class _$CoreStorageRegisterModule extends _i446.CoreStorageRegisterModule {}
