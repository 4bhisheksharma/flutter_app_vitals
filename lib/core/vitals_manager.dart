import 'dart:async';

import 'package:flutter/foundation.dart';

import '../trackers/cpu_tracker.dart';
import '../trackers/fps_tracker.dart';
import '../trackers/memory_tracker.dart';
import '../trackers/network_tracker.dart';
import '../trackers/rebuild_tracker.dart';
import '../trackers/startup_tracker.dart';
import 'performance_report.dart';

/// Central controller that manages all performance trackers and
/// produces periodic [PerformanceReport] snapshots.
///
/// Extends [ChangeNotifier] so widgets (like [VitalsOverlay]) can
/// listen for report updates.
///
/// Quick start:
/// ```dart
/// final vitals = VitalsManager();
/// vitals.start();
/// ```
class VitalsManager extends ChangeNotifier {
  /// Shared convenience instance.
  static final VitalsManager instance = VitalsManager();

  /// Individual trackers — exposed so callers can interact directly
  /// (e.g. `vitals.networkTracker.trackRequest(...)`).
  final StartupTracker startupTracker;
  final FpsTracker fpsTracker;
  final RebuildTracker rebuildTracker;
  final NetworkTracker networkTracker;
  final MemoryTracker memoryTracker;
  final CpuTracker cpuTracker;

  /// How often the report is refreshed.
  final Duration updateInterval;

  Timer? _updateTimer;
  PerformanceReport _report = const PerformanceReport();
  bool _isRunning = false;

  VitalsManager({
    StartupTracker? startupTracker,
    FpsTracker? fpsTracker,
    RebuildTracker? rebuildTracker,
    NetworkTracker? networkTracker,
    MemoryTracker? memoryTracker,
    CpuTracker? cpuTracker,
    this.updateInterval = const Duration(seconds: 1),
  })  : startupTracker = startupTracker ?? StartupTracker(),
        fpsTracker = fpsTracker ?? FpsTracker(),
        rebuildTracker = rebuildTracker ?? RebuildTracker(),
        networkTracker = networkTracker ?? NetworkTracker(),
        memoryTracker = memoryTracker ?? MemoryTracker(),
        cpuTracker = cpuTracker ?? CpuTracker();

  /// Latest aggregated performance report.
  PerformanceReport get report => _report;

  /// Whether the manager is actively collecting metrics.
  bool get isRunning => _isRunning;

  /// Start all trackers and begin periodic report updates.
  void start() {
    if (_isRunning) return;
    _isRunning = true;
    startupTracker.start();
    fpsTracker.start();
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(updateInterval, (_) => _updateReport());
  }

  /// Stop the startup timer. Call this after the first frame renders.
  void stopStartup() {
    startupTracker.stop();
    _updateReport();
  }

  /// Stop all trackers and periodic updates.
  void stop() {
    if (!_isRunning) return;
    _isRunning = false;
    _updateTimer?.cancel();
    _updateTimer = null;
    fpsTracker.stop();
  }

  /// Force a report update.
  Future<void> refresh() => _updateReport();

  Future<void> _updateReport() async {
    await Future.wait([
      memoryTracker.update(),
      cpuTracker.update(),
    ]);

    _report = PerformanceReport(
      startupTimeMs: startupTracker.startupTimeMs,
      averageFps: fpsTracker.averageFps,
      slowFrames: fpsTracker.slowFrames,
      totalFrames: fpsTracker.totalFrames,
      memoryUsageMb: memoryTracker.currentMemoryMb,
      cpuUsagePercent: cpuTracker.cpuUsagePercent,
      apiAverageLatencyMs: networkTracker.averageLatencyMs,
      failedRequests: networkTracker.failedRequests,
      totalRequests: networkTracker.totalRequests,
      widgetRebuilds: rebuildTracker.totalRebuilds,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
