import 'package:flutter/services.dart';

/// Tracks CPU usage through a platform channel.
///
/// Requires native implementation on each platform:
/// - Android: Read from `/proc/stat` or use `ActivityManager`
/// - iOS: Use `host_processor_info` via Mach APIs
///
/// Register a handler on the `flutter_app_vitals/cpu` MethodChannel
/// that responds to `getCpuUsage` with a `double` (percentage 0–100).
/// Falls back to 0% when no native handler is registered.
class CpuTracker {
  static const _channel = MethodChannel('flutter_app_vitals/cpu');

  double _cpuUsagePercent = 0;

  /// Queries the native platform for current CPU usage.
  Future<void> update() async {
    try {
      final result = await _channel.invokeMethod<double>('getCpuUsage');
      _cpuUsagePercent = (result ?? 0).clamp(0, 100);
    } on MissingPluginException {
      _cpuUsagePercent = 0;
    } on PlatformException {
      _cpuUsagePercent = 0;
    }
  }

  /// Last recorded CPU usage percentage (0–100).
  double get cpuUsagePercent => _cpuUsagePercent;
}
