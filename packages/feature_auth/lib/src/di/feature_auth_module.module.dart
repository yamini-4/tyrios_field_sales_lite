//@GeneratedMicroModule;FeatureAuthPackageModule;package:feature_auth/src/di/feature_auth_module.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_common/core_common.dart' as _i699;
import 'package:core_storage/core_storage.dart' as _i78;
import 'package:dio/dio.dart' as _i361;
import 'package:feature_auth/src/data/datasources/auth_remote_data_source.dart'
    as _i371;
import 'package:feature_auth/src/data/repositories/auth_repository_impl.dart'
    as _i953;
import 'package:feature_auth/src/domain/repositories/auth_repository.dart'
    as _i1063;
import 'package:feature_auth/src/domain/usecases/login_use_case.dart' as _i63;
import 'package:feature_auth/src/domain/usecases/logout_use_case.dart' as _i619;
import 'package:feature_auth/src/domain/usecases/restore_session_use_case.dart'
    as _i709;
import 'package:feature_auth/src/presentation/cubit/auth_cubit.dart' as _i1047;
import 'package:feature_auth/src/presentation/cubit/login_cubit.dart' as _i802;
import 'package:injectable/injectable.dart' as _i526;

class FeatureAuthPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i371.AuthRemoteDataSource>(
        () => _i371.DioAuthRemoteDataSource(gh<_i361.Dio>()));
    gh.lazySingleton<_i1063.AuthRepository>(() => _i953.AuthRepositoryImpl(
          gh<_i371.AuthRemoteDataSource>(),
          gh<_i78.TokenStorage>(),
          gh<_i699.JwtDecoder>(),
          gh<_i699.SessionController>(),
          gh<_i699.CacheClearerRegistry>(),
        ));
    gh.factory<_i63.LoginUseCase>(
        () => _i63.LoginUseCase(gh<_i1063.AuthRepository>()));
    gh.factory<_i619.LogoutUseCase>(
        () => _i619.LogoutUseCase(gh<_i1063.AuthRepository>()));
    gh.factory<_i709.RestoreSessionUseCase>(
        () => _i709.RestoreSessionUseCase(gh<_i1063.AuthRepository>()));
    gh.lazySingleton<_i1047.AuthCubit>(
      () => _i1047.AuthCubit(
        gh<_i709.RestoreSessionUseCase>(),
        gh<_i619.LogoutUseCase>(),
        gh<_i699.SessionController>(),
      ),
      dispose: (i) => i.close(),
    );
    gh.factory<_i802.LoginCubit>(() => _i802.LoginCubit(
          gh<_i63.LoginUseCase>(),
          gh<_i1047.AuthCubit>(),
        ));
  }
}
