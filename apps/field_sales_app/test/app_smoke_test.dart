import 'package:core_common/core_common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
