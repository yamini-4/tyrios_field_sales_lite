import 'package:core_common/core_common.dart';
import 'package:core_network/core_network.dart';
import 'package:core_storage/core_storage.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit(
  externalPackageModulesBefore: <ExternalModule>[
    ExternalModule(CoreCommonPackageModule),
    ExternalModule(CoreStoragePackageModule),
    ExternalModule(CoreNetworkPackageModule),
    ExternalModule(FeatureAuthPackageModule),
    ExternalModule(FeatureLeadsPackageModule),
  ],
)
Future<void> configureDependencies(EnvConfig envConfig) async {
  if (!getIt.isRegistered<EnvConfig>()) {
    getIt.registerSingleton<EnvConfig>(envConfig);
  }
  await getIt.init();
}
