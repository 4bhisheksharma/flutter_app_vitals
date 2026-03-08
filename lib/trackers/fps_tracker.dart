import 'dart:collection';
import 'dart:ui' show FrameTiming;

import 'package:flutter/scheduler.dart';

/// Tracks frame rendering performance using Flutter engine callbacks.
///
/// Measures average FPS, total frames, and slow frames (>16 ms).
class FpsTracker {
  /// Frames exceeding this duration are considered slow (targeting 60 fps).
  static const Duration slowFrameThreshold = Duration(milliseconds: 16);

  /// Maximum recent frames kept for rolling FPS calculation.
  static const int maxRecentFrames = 120;

  final Queue<Duration> _recentFrameDurations = Queue<Duration>();
  int _slowFrameCount = 0;
  int _totalFrameCount = 0;
  bool _isTracking = false;

  /// Start listening to frame timings from the Flutter engine.
  void start() {
    if (_isTracking) return;
    _isTracking = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  /// Stop listening to frame timings.
  void stop() {
    if (!_isTracking) return;
    _isTracking = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      _totalFrameCount++;
      final duration = timing.totalSpan;

      if (duration > slowFrameThreshold) {
        _slowFrameCount++;
      }

      _recentFrameDurations.addLast(duration);
      while (_recentFrameDurations.length > maxRecentFrames) {
        _recentFrameDurations.removeFirst();
      }
    }
  }

  /// Rolling average FPS based on recent frame durations.
  double get averageFps {
    if (_recentFrameDurations.isEmpty) return 0;
    final totalMicroseconds = _recentFrameDurations.fold<int>(
      0,
      (sum, d) => sum + d.inMicroseconds,
    );
    final avg = totalMicroseconds / _recentFrameDurations.length;
    if (avg <= 0) return 0;
    return 1000000.0 / avg;
  }

  /// Number of frames that exceeded [slowFrameThreshold].
  int get slowFrames => _slowFrameCount;

  /// Total frames observed since tracking started.
  int get totalFrames => _totalFrameCount;

  /// Whether the tracker is currently active.
  bool get isTracking => _isTracking;

  /// Reset all counters.
  void reset() {
    _slowFrameCount = 0;
    _totalFrameCount = 0;
    _recentFrameDurations.clear();
  }
}
