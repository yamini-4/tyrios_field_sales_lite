import 'package:injectable/injectable.dart';

import '../logging/app_logger.dart';

abstract interface class ClearableCache {
  String get cacheName;
  Future<void> clearOnLogout();
}

@lazySingleton
class CacheClearerRegistry {
  final Set<ClearableCache> _caches = <ClearableCache>{};

  void register(ClearableCache cache) {
    _caches.add(cache);
  }

  Future<void> clearAll() async {
    for (final cache in _caches) {
      try {
        await cache.clearOnLogout();
        AppLogger.info('STORAGE', 'Cleared cache: ${cache.cacheName}');
      } catch (e) {
        AppLogger.error('STORAGE', 'Failed clearing ${cache.cacheName}', e);
      }
    }
  }
}
