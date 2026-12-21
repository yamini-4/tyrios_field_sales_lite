import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../logging/app_logger.dart';

@lazySingleton
class NetworkStatusController {
  NetworkStatusController()
      : _connectivity = Connectivity(),
        _monitorPlatform = true {
    unawaited(_initPlatformMonitoring());
  }

  @visibleForTesting
  NetworkStatusController.forTesting({
    bool initialDeviceOffline = false,
    bool initialSimulateOffline = false,
  })  : _connectivity = Connectivity(),
        _monitorPlatform = false,
        _deviceOffline = initialDeviceOffline,
        _simulateOffline = initialSimulateOffline;

  final Connectivity _connectivity;
  final bool _monitorPlatform;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _deviceOffline = false;
  bool _simulateOffline = false;

  final StreamController<bool> _onlineStateController =
      StreamController<bool>.broadcast();

  bool get isSimulatingOffline => _simulateOffline;
  bool get isDeviceOffline => _deviceOffline;
  bool get isOffline => _simulateOffline || _deviceOffline;
  bool get isOnline => !isOffline;

  /// Emits `true` whenever effective connectivity becomes online, and `false` when offline.
  Stream<bool> get onOnlineChanged => _onlineStateController.stream;

  Future<void> _initPlatformMonitoring() async {
    if (!_monitorPlatform) return;
    try {
      final initial = await _connectivity.checkConnectivity();
      _updateDeviceOffline(_isNone(initial));
      _subscription = _connectivity.onConnectivityChanged.listen((results) {
        _updateDeviceOffline(_isNone(results));
      });
    } catch (_) {
      // Safe fallback in test environments without platform channels.
    }
  }

  bool _isNone(List<ConnectivityResult> results) {
    return results.isEmpty ||
        results.every((r) => r == ConnectivityResult.none);
  }

  void _updateDeviceOffline(bool offline) {
    final previousOnline = isOnline;
    _deviceOffline = offline;
    if (isOnline != previousOnline) {
      AppLogger.info(
        'NETWORK',
        'Device connectivity changed -> ${isOnline ? "ONLINE" : "OFFLINE"}',
      );
      _onlineStateController.add(isOnline);
    }
  }

  void setSimulateOffline(bool value) {
    if (_simulateOffline == value) return;
    final previousOnline = isOnline;
    _simulateOffline = value;
    AppLogger.info(
      'NETWORK',
      'Simulate Offline toggled -> ${_simulateOffline ? "OFFLINE" : "ONLINE"}',
    );
    if (isOnline != previousOnline) {
      _onlineStateController.add(isOnline);
    }
  }

  @visibleForTesting
  void setDeviceOfflineForTesting(bool value) {
    _updateDeviceOffline(value);
  }

  @disposeMethod
  Future<void> dispose() async {
    await _subscription?.cancel();
    await _onlineStateController.close();
  }
}
