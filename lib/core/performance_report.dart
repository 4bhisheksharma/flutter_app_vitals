/// Aggregated snapshot of all performance metrics.
class PerformanceReport {
  /// App startup time in milliseconds.
  final double startupTimeMs;

  /// Rolling average frames per second.
  final double averageFps;

  /// Number of frames exceeding the 16 ms threshold.
  final int slowFrames;

  /// Total frames rendered since tracking began.
  final int totalFrames;

  /// Current resident memory in megabytes.
  final double memoryUsageMb;

  /// CPU usage percentage (0–100). Requires native implementation.
  final double cpuUsagePercent;

  /// Average API request latency in milliseconds.
  final double apiAverageLatencyMs;

  /// Number of failed HTTP requests (status >= 400 or error).
  final int failedRequests;

  /// Total HTTP requests tracked.
  final int totalRequests;

  /// Total widget rebuild count.
  final int widgetRebuilds;

  const PerformanceReport({
    this.startupTimeMs = 0,
    this.averageFps = 0,
    this.slowFrames = 0,
    this.totalFrames = 0,
    this.memoryUsageMb = 0,
    this.cpuUsagePercent = 0,
    this.apiAverageLatencyMs = 0,
    this.failedRequests = 0,
    this.totalRequests = 0,
    this.widgetRebuilds = 0,
  });

  /// Create a copy with selected fields overridden.
  PerformanceReport copyWith({
    double? startupTimeMs,
    double? averageFps,
    int? slowFrames,
    int? totalFrames,
    double? memoryUsageMb,
    double? cpuUsagePercent,
    double? apiAverageLatencyMs,
    int? failedRequests,
    int? totalRequests,
    int? widgetRebuilds,
  }) {
    return PerformanceReport(
      startupTimeMs: startupTimeMs ?? this.startupTimeMs,
      averageFps: averageFps ?? this.averageFps,
      slowFrames: slowFrames ?? this.slowFrames,
      totalFrames: totalFrames ?? this.totalFrames,
      memoryUsageMb: memoryUsageMb ?? this.memoryUsageMb,
      cpuUsagePercent: cpuUsagePercent ?? this.cpuUsagePercent,
      apiAverageLatencyMs: apiAverageLatencyMs ?? this.apiAverageLatencyMs,
      failedRequests: failedRequests ?? this.failedRequests,
      totalRequests: totalRequests ?? this.totalRequests,
      widgetRebuilds: widgetRebuilds ?? this.widgetRebuilds,
    );
  }

  @override
  String toString() {
    return '## Performance Report\n'
        'Startup Time: ${(startupTimeMs / 1000).toStringAsFixed(1)} seconds\n'
        'Average FPS: ${averageFps.round()}\n'
        'Slow Frames: $slowFrames\n'
        'Memory Usage: ${memoryUsageMb.round()} MB\n'
        'CPU Usage: ${cpuUsagePercent.round()}%\n'
        'API Average Latency: ${apiAverageLatencyMs.round()} ms\n'
        'Failed Requests: $failedRequests\n'
        'Widget Rebuilds: $widgetRebuilds';
  }
}
