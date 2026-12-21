import 'package:injectable/injectable.dart';

import '../auth/session_manager.dart';

@module
abstract class CoreCommonBindingsModule {
  @lazySingleton
  SessionProvider provideSessionProvider(SessionController controller) =>
      controller;
}

@InjectableInit.microPackage()
void initCoreCommonMicroPackage() {}
