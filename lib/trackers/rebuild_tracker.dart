import 'package:flutter/widgets.dart';

/// Tracks widget rebuild counts.
///
/// Use [recordRebuild] manually or wrap widgets with [RebuildCounter]
/// to automatically count rebuilds.
class RebuildTracker {
  int _totalRebuilds = 0;
  final Map<String, int> _rebuildsByWidget = <String, int>{};

  /// Record a single rebuild, optionally tagged with [widgetName].
  void recordRebuild([String? widgetName]) {
    _totalRebuilds++;
    if (widgetName != null) {
      _rebuildsByWidget[widgetName] =
          (_rebuildsByWidget[widgetName] ?? 0) + 1;
    }
  }

  /// Total rebuilds recorded.
  int get totalRebuilds => _totalRebuilds;

  /// Per-widget rebuild counts.
  Map<String, int> get rebuildsByWidget =>
      Map<String, int>.unmodifiable(_rebuildsByWidget);

  /// Reset all counters.
  void reset() {
    _totalRebuilds = 0;
    _rebuildsByWidget.clear();
  }
}

/// A widget wrapper that records a rebuild each time it builds.
///
/// ```dart
/// RebuildCounter(
///   tracker: vitalsManager.rebuildTracker,
///   label: 'MyWidget',
///   child: MyWidget(),
/// )
/// ```
class RebuildCounter extends StatelessWidget {
  /// The tracker instance to record rebuilds on.
  final RebuildTracker tracker;

  /// Optional label (e.g. the widget name) for per-widget tracking.
  final String? label;

  /// The child widget to render.
  final Widget child;

  const RebuildCounter({
    super.key,
    required this.tracker,
    required this.child,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    tracker.recordRebuild(label);
    return child;
  }
}
