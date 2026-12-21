import 'dart:async';

import 'package:core_common/core_common.dart';
import 'package:core_storage/core_storage.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'di/injection.dart';

Future<void> bootstrap(EnvConfig envConfig) async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.info(
    'BOOT',
    'Starting ${envConfig.appName} [flavor=${envConfig.flavor.name}, baseUrl=${envConfig.apiBaseUrl}]',
  );

  await HiveInitializer.init();
  await configureDependencies(envConfig);

  // Eagerly resolve local storage & sync queue singletons so:
  // 1) Hive boxes are registered with CacheClearerRegistry prior to any logout
  // 2) Connectivity listeners and any surviving queued offline mutations flush on launch
  getIt<LeadsLocalDataSource>();
  final syncService = getIt<SyncQueueService>();
  final authCubit = getIt<AuthCubit>();

  await authCubit.checkExistingSession();
  if (authCubit.state is AuthAuthenticated) {
    unawaited(syncService.syncPendingOperations());
  }

  runApp(
    TyriosFieldSalesApp(
      envConfig: envConfig,
      authCubit: authCubit,
      serviceLocator: getIt,
    ),
  );
}
