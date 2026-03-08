/// Real-time Flutter application performance monitoring.
///
/// Tracks startup time, FPS, memory, CPU, network latency, and widget
/// rebuilds, then displays them in a floating overlay dashboard.
///
/// Quick start:
/// ```dart
/// import 'package:flutter_app_vitals/flutter_app_vitals.dart';
///
/// void main() {
///   final vitals = VitalsManager();
///   vitals.start();
///   runApp(MyApp());
/// }
/// ```
library flutter_app_vitals;

export 'core/performance_report.dart';
export 'core/vitals_manager.dart';
export 'overlay/vitals_overlay.dart';
export 'trackers/cpu_tracker.dart';
export 'trackers/fps_tracker.dart';
export 'trackers/memory_tracker.dart';
export 'trackers/network_tracker.dart';
export 'trackers/rebuild_tracker.dart';
export 'trackers/startup_tracker.dart';
