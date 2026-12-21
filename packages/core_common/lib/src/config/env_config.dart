enum AppFlavor {
  dev,
  prod;

  bool get isDev => this == AppFlavor.dev;
}

class EnvConfig {
  const EnvConfig({
    required this.flavor,
    required this.appName,
    required this.apiBaseUrl,
    required this.useMockApi,
    required this.showDemoHelpers,
  });

  const EnvConfig.dev({
    this.useMockApi = true,
  })  : flavor = AppFlavor.dev,
        appName = 'TYRIOS Sales Dev',
        apiBaseUrl = 'https://api.dev.tyrios.test',
        showDemoHelpers = true;

  const EnvConfig.prod({
    this.useMockApi = true,
  })  : flavor = AppFlavor.prod,
        appName = 'TYRIOS Sales',
        apiBaseUrl = 'https://api.tyrios.test',
        showDemoHelpers = false;

  final AppFlavor flavor;
  final String appName;
  final String apiBaseUrl;
  final bool useMockApi;
  final bool showDemoHelpers;
}
