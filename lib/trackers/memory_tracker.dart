import 'dart:io' show ProcessInfo;

import 'package:flutter/services.dart';

/// Tracks application memory usage.
///
/// Uses a platform channel (`flutter_app_vitals/memory`) when native code is
/// registered. Falls back to [ProcessInfo.currentRss] from `dart:io`.
///
/// Native handler should respond to `getMemoryUsage` with a `double` (MB).
class MemoryTracker {
  static const _channel = MethodChannel('flutter_app_vitals/memory');

  double _memoryUsageMb = 0;

  /// Query current memory usage and cache the result.
  Future<void> update() async {
    try {
      final result = await _channel.invokeMethod<double>('getMemoryUsage');
      if (result != null && result > 0) {
        _memoryUsageMb = result;
        return;
      }
    } on MissingPluginException {
      // No native handler — fall through to dart:io.
    } on PlatformException {
      // Native error — fall through to dart:io.
    }

    // Fallback: resident set size from dart:io.
    final rss = ProcessInfo.currentRss;
    _memoryUsageMb = rss / (1024 * 1024);
  }

  /// Last recorded memory usage in megabytes.
  double get currentMemoryMb => _memoryUsageMb;
}
