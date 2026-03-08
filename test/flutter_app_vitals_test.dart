import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app_vitals/flutter_app_vitals.dart';

void main() {
  group('PerformanceReport', () {
    test('default values are all zero', () {
      const report = PerformanceReport();
      expect(report.startupTimeMs, 0);
      expect(report.averageFps, 0);
      expect(report.slowFrames, 0);
      expect(report.totalFrames, 0);
      expect(report.memoryUsageMb, 0);
      expect(report.cpuUsagePercent, 0);
      expect(report.apiAverageLatencyMs, 0);
      expect(report.failedRequests, 0);
      expect(report.totalRequests, 0);
      expect(report.widgetRebuilds, 0);
    });

    test('copyWith overrides selected fields', () {
      const original = PerformanceReport(averageFps: 60, slowFrames: 2);
      final updated = original.copyWith(slowFrames: 5, memoryUsageMb: 120);

      expect(updated.averageFps, 60);
      expect(updated.slowFrames, 5);
      expect(updated.memoryUsageMb, 120);
    });

    test('toString produces human-readable output', () {
      const report = PerformanceReport(
        startupTimeMs: 1200,
        averageFps: 58,
        slowFrames: 6,
        memoryUsageMb: 120,
        cpuUsagePercent: 18,
        apiAverageLatencyMs: 320,
        failedRequests: 1,
        widgetRebuilds: 45,
      );

      final output = report.toString();
      expect(output, contains('Startup Time: 1.2 seconds'));
      expect(output, contains('Average FPS: 58'));
      expect(output, contains('Slow Frames: 6'));
      expect(output, contains('Memory Usage: 120 MB'));
      expect(output, contains('CPU Usage: 18%'));
      expect(output, contains('API Average Latency: 320 ms'));
      expect(output, contains('Failed Requests: 1'));
      expect(output, contains('Widget Rebuilds: 45'));
    });
  });

  group('StartupTracker', () {
    test('records startup time', () async {
      final tracker = StartupTracker();
      tracker.start();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      tracker.stop();

      expect(tracker.hasCompleted, isTrue);
      expect(tracker.isRunning, isFalse);
      expect(tracker.startupTimeMs, greaterThan(0));
    });

    test('ignores duplicate start/stop calls', () {
      final tracker = StartupTracker();
      tracker.start();
      tracker.start(); // duplicate
      tracker.stop();
      tracker.stop(); // duplicate

      final time = tracker.startupTimeMs;
      expect(time, greaterThan(0));
      expect(tracker.hasCompleted, isTrue);
    });

    test('returns 0 if never started', () {
      final tracker = StartupTracker();
      expect(tracker.startupTimeMs, 0);
    });
  });

  group('RebuildTracker', () {
    test('increments total rebuild count', () {
      final tracker = RebuildTracker();
      tracker.recordRebuild();
      tracker.recordRebuild();
      tracker.recordRebuild();

      expect(tracker.totalRebuilds, 3);
    });

    test('tracks per-widget rebuilds', () {
      final tracker = RebuildTracker();
      tracker.recordRebuild('WidgetA');
      tracker.recordRebuild('WidgetB');
      tracker.recordRebuild('WidgetA');

      expect(tracker.rebuildsByWidget['WidgetA'], 2);
      expect(tracker.rebuildsByWidget['WidgetB'], 1);
    });

    test('reset clears all counts', () {
      final tracker = RebuildTracker();
      tracker.recordRebuild('X');
      tracker.reset();

      expect(tracker.totalRebuilds, 0);
      expect(tracker.rebuildsByWidget, isEmpty);
    });
  });

  group('NetworkTracker', () {
    test('tracks a basic request', () {
      final tracker = NetworkTracker();
      final record = tracker.trackRequest('https://example.com/api');
      tracker.completeRequest(record, statusCode: 200);

      expect(tracker.totalRequests, 1);
      expect(tracker.failedRequests, 0);
      expect(tracker.averageLatencyMs, greaterThanOrEqualTo(0));
    });

    test('counts failed requests', () {
      final tracker = NetworkTracker();

      final ok = tracker.trackRequest('https://example.com/ok');
      tracker.completeRequest(ok, statusCode: 200);

      final fail = tracker.trackRequest('https://example.com/fail');
      tracker.completeRequest(fail, statusCode: 500);

      expect(tracker.totalRequests, 2);
      expect(tracker.failedRequests, 1);
    });

    test('averageLatencyMs is 0 when no requests', () {
      final tracker = NetworkTracker();
      expect(tracker.averageLatencyMs, 0);
    });

    test('trackHttpCall records success', () async {
      final tracker = NetworkTracker();
      final result = await tracker.trackHttpCall<int>(
        'https://example.com/data',
        () async => 42,
      );

      expect(result, 42);
      expect(tracker.totalRequests, 1);
      expect(tracker.failedRequests, 0);
    });

    test('trackHttpCall records failure on exception', () async {
      final tracker = NetworkTracker();

      try {
        await tracker.trackHttpCall<int>(
          'https://example.com/error',
          () async => throw Exception('network error'),
        );
      } catch (_) {
        // expected
      }

      expect(tracker.totalRequests, 1);
      expect(tracker.failedRequests, 1);
    });

    test('reset clears tracked requests', () {
      final tracker = NetworkTracker();
      final r = tracker.trackRequest('https://example.com');
      tracker.completeRequest(r, statusCode: 200);
      tracker.reset();

      expect(tracker.totalRequests, 0);
      expect(tracker.averageLatencyMs, 0);
    });
  });

  group('FpsTracker', () {
    test('initial values are zero', () {
      final tracker = FpsTracker();
      expect(tracker.averageFps, 0);
      expect(tracker.slowFrames, 0);
      expect(tracker.totalFrames, 0);
      expect(tracker.isTracking, isFalse);
    });

    test('reset clears counters', () {
      final tracker = FpsTracker();
      tracker.reset();
      expect(tracker.slowFrames, 0);
      expect(tracker.totalFrames, 0);
    });
  });
}
