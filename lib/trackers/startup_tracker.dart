/// Tracks the time from app start until the first frame is rendered.
class StartupTracker {
  final Stopwatch _stopwatch = Stopwatch();
  bool _isRunning = false;
  bool _hasCompleted = false;

  /// Begin timing. Call this as early as possible (e.g. in `main()`).
  void start() {
    if (_isRunning || _hasCompleted) return;
    _isRunning = true;
    _stopwatch.start();
  }

  /// Stop timing. Call this after the first frame renders.
  ///
  /// Typically used inside:
  /// ```dart
  /// WidgetsBinding.instance.addPostFrameCallback((_) {
  ///   vitals.stopStartup();
  /// });
  /// ```
  void stop() {
    if (!_isRunning || _hasCompleted) return;
    _stopwatch.stop();
    _isRunning = false;
    _hasCompleted = true;
  }

  /// Elapsed startup time in milliseconds.
  double get startupTimeMs => _stopwatch.elapsedMicroseconds / 1000.0;

  /// Whether [stop] has been called.
  bool get hasCompleted => _hasCompleted;

  /// Whether the timer is currently running.
  bool get isRunning => _isRunning;
}
