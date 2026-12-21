import 'package:core_common/core_common.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:field_sales_app/src/di/injection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() async {
    await getIt.reset();
  });

  test('EnvConfig configures distinct dev and prod flavor endpoints and names', () {
    const dev = EnvConfig.dev();
    const prod = EnvConfig.prod();

    expect(dev.flavor, AppFlavor.dev);
    expect(dev.appName, 'TYRIOS Sales Dev');
    expect(dev.apiBaseUrl, 'https://api.dev.tyrios.test');
    expect(dev.showDemoHelpers, isTrue);

    expect(prod.flavor, AppFlavor.prod);
    expect(prod.appName, 'TYRIOS Sales');
    expect(prod.apiBaseUrl, 'https://api.tyrios.test');
    expect(prod.showDemoHelpers, isFalse);
  });

  test('configureDependencies registers all micro-package dependencies', () async {
    await configureDependencies(const EnvConfig.dev());

    expect(getIt.isRegistered<LeadsLocalDataSource>(), isTrue);
    expect(getIt.isRegistered<SyncQueueService>(), isTrue);
    expect(getIt.isRegistered<LeadsRepository>(), isTrue);
    expect(getIt.isRegistered<AuthCubit>(), isTrue);
    expect(getIt.isRegistered<LoginCubit>(), isTrue);
    expect(getIt.isRegistered<LeadListCubit>(), isTrue);
    expect(getIt.isRegistered<LeadFormCubit>(), isTrue);
    expect(getIt.isRegistered<SyncCubit>(), isTrue);
  });
}
