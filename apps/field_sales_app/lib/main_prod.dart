import 'package:core_common/core_common.dart';

import 'src/bootstrap.dart';

Future<void> main() async {
  const useMock = bool.fromEnvironment('USE_MOCK_API', defaultValue: true);
  await bootstrap(const EnvConfig.prod(useMockApi: useMock));
}
