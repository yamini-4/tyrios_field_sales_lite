import 'package:hive_ce_flutter/hive_flutter.dart';

class HiveInitializer {
  const HiveInitializer._();

  static bool _initialized = false;

  static Future<void> init({String? subDir}) async {
    if (_initialized) return;
    await Hive.initFlutter(subDir);
    _initialized = true;
  }
}
