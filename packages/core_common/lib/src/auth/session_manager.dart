import 'dart:async';

import 'package:injectable/injectable.dart';

import '../logging/app_logger.dart';
import 'user_session.dart';

abstract interface class SessionProvider {
  UserSession? get currentSession;
  Stream<UserSession?> get sessionStream;
}

abstract interface class SessionController implements SessionProvider {
  void updateSession(UserSession? session);
  void notifyForcedLogout({String reason = 'Session expired. Please sign in again.'});
  Stream<String> get forcedLogoutStream;
  Future<void> dispose();
}

@LazySingleton(as: SessionController)
class InMemorySessionManager implements SessionController {
  UserSession? _currentSession;

  final StreamController<UserSession?> _sessionController =
      StreamController<UserSession?>.broadcast();
  final StreamController<String> _forcedLogoutController =
      StreamController<String>.broadcast();

  @override
  UserSession? get currentSession => _currentSession;

  @override
  Stream<UserSession?> get sessionStream => _sessionController.stream;

  @override
  Stream<String> get forcedLogoutStream => _forcedLogoutController.stream;

  @override
  void updateSession(UserSession? session) {
    _currentSession = session;
    _sessionController.add(session);
  }

  @override
  void notifyForcedLogout({
    String reason = 'Session expired. Please sign in again.',
  }) {
    AppLogger.warn('SESSION', 'Forced logout triggered: $reason');
    _currentSession = null;
    _sessionController.add(null);
    _forcedLogoutController.add(reason);
  }

  @disposeMethod
  @override
  Future<void> dispose() async {
    await _sessionController.close();
    await _forcedLogoutController.close();
  }
}
