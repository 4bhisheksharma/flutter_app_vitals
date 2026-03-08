import 'package:flutter/material.dart';

import '../core/vitals_manager.dart';

/// A draggable floating overlay that displays real-time performance metrics.
///
/// Place inside a [Stack] that covers the full screen:
/// ```dart
/// Stack(
///   children: [
///     MyApp(),
///     VitalsOverlay(),
///   ],
/// )
/// ```
///
/// By default uses [VitalsManager.instance]. Pass a custom [vitalsManager]
/// to use a different instance.
class VitalsOverlay extends StatefulWidget {
  /// The manager whose [PerformanceReport] is displayed.
  /// Defaults to [VitalsManager.instance].
  final VitalsManager? vitalsManager;

  /// Whether the overlay is visible.
  final bool enabled;

  const VitalsOverlay({
    super.key,
    this.vitalsManager,
    this.enabled = true,
  });

  @override
  State<VitalsOverlay> createState() => _VitalsOverlayState();
}

class _VitalsOverlayState extends State<VitalsOverlay> {
  Offset _position = const Offset(10, 50);
  bool _minimized = false;

  VitalsManager get _manager =>
      widget.vitalsManager ?? VitalsManager.instance;

  @override
  void initState() {
    super.initState();
    _manager.addListener(_onUpdate);
  }

  @override
  void didUpdateWidget(VitalsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldManager =
        oldWidget.vitalsManager ?? VitalsManager.instance;
    if (oldManager != _manager) {
      oldManager.removeListener(_onUpdate);
      _manager.addListener(_onUpdate);
    }
  }

  @override
  void dispose() {
    _manager.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();

    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _position += details.delta;
          });
        },
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Material(
            color: Colors.transparent,
            child: _minimized ? _buildMinimized() : _buildExpanded(),
          ),
        ),
      ),
    );
  }

  Widget _buildMinimized() {
    return GestureDetector(
      onTap: () => setState(() => _minimized = false),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.speed, color: Colors.greenAccent, size: 14),
            SizedBox(width: 4),
            Text(
              'Vitals',
              style: TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpanded() {
    final report = _manager.report;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Performance Report',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _minimized = true),
                child: const Icon(
                  Icons.minimize,
                  color: Colors.white54,
                  size: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _metricRow('Startup', '${report.startupTimeMs.round()} ms'),
          _metricRow('FPS', '${report.averageFps.round()}'),
          _metricRow('Slow Frames', '${report.slowFrames}'),
          _metricRow('Memory', '${report.memoryUsageMb.round()} MB'),
          _metricRow('CPU', '${report.cpuUsagePercent.round()}%'),
          _metricRow('Latency', '${report.apiAverageLatencyMs.round()} ms'),
          _metricRow('Rebuilds', '${report.widgetRebuilds}'),
        ],
      ),
    );
  }

  Widget _metricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
