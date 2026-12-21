//@GeneratedMicroModule;FeatureLeadsPackageModule;package:feature_leads/src/di/feature_leads_module.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_common/core_common.dart' as _i699;
import 'package:dio/dio.dart' as _i361;
import 'package:feature_leads/src/data/datasources/leads_local_data_source.dart'
    as _i1047;
import 'package:feature_leads/src/data/datasources/leads_remote_data_source.dart'
    as _i161;
import 'package:feature_leads/src/data/repositories/leads_repository_impl.dart'
    as _i1000;
import 'package:feature_leads/src/data/services/sync_queue_service_impl.dart'
    as _i647;
import 'package:feature_leads/src/domain/entities/lead.dart' as _i551;
import 'package:feature_leads/src/domain/repositories/leads_repository.dart'
    as _i909;
import 'package:feature_leads/src/domain/services/sync_queue_service.dart'
    as _i467;
import 'package:feature_leads/src/presentation/cubit/lead_form_cubit.dart'
    as _i32;
import 'package:feature_leads/src/presentation/cubit/lead_list_cubit.dart'
    as _i248;
import 'package:feature_leads/src/presentation/cubit/sync_cubit.dart' as _i936;
import 'package:injectable/injectable.dart' as _i526;

class FeatureLeadsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i161.LeadsRemoteDataSource>(
        () => _i161.DioLeadsRemoteDataSource(gh<_i361.Dio>()));
    gh.lazySingleton<_i1047.LeadsLocalDataSource>(() =>
        _i1047.HiveLeadsLocalDataSource(gh<_i699.CacheClearerRegistry>()));
    gh.lazySingleton<_i467.SyncQueueService>(
      () => _i647.SyncQueueServiceImpl(
        gh<_i1047.LeadsLocalDataSource>(),
        gh<_i161.LeadsRemoteDataSource>(),
        gh<_i699.NetworkStatusController>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i909.LeadsRepository>(() => _i1000.LeadsRepositoryImpl(
          gh<_i1047.LeadsLocalDataSource>(),
          gh<_i161.LeadsRemoteDataSource>(),
          gh<_i699.SessionProvider>(),
          gh<_i699.NetworkStatusController>(),
          gh<_i467.SyncQueueService>(),
        ));
    gh.factory<_i936.SyncCubit>(() => _i936.SyncCubit(
          gh<_i467.SyncQueueService>(),
          gh<_i699.NetworkStatusController>(),
        ));
    gh.factory<_i248.LeadListCubit>(() => _i248.LeadListCubit(
          gh<_i909.LeadsRepository>(),
          gh<_i467.SyncQueueService>(),
        ));
    gh.factoryParam<_i32.LeadFormCubit, _i551.Lead?, dynamic>((
      initialLead,
      _,
    ) =>
        _i32.LeadFormCubit(
          gh<_i909.LeadsRepository>(),
          gh<_i699.SessionProvider>(),
          initialLead: initialLead,
        ));
  }
}
