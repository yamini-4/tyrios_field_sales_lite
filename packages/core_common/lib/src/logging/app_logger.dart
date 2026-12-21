import 'package:flutter/foundation.dart';

class AppLogger {
  const AppLogger._();

  static void info(String tag, String message) {
    final ts = DateTime.now().toIso8601String().substring(11, 23);
    debugPrint('[$ts] [$tag] $message');
  }

  static void warn(String tag, String message) {
    final ts = DateTime.now().toIso8601String().substring(11, 23);
    debugPrint('[$ts] [WARN:$tag] $message');
  }

  static void error(String tag, String message, [Object? error]) {
    final ts = DateTime.now().toIso8601String().substring(11, 23);
    final suffix = error != null ? ' | $error' : '';
    debugPrint('[$ts] [ERR:$tag] $message$suffix');
  }
}
