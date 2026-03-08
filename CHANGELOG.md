## 0.1.0

- Initial release.
- App startup time tracking via `StartupTracker`.
- Frame timing, rolling average FPS, and slow frame detection via `FpsTracker`.
- Widget rebuild counting (global and per-widget) via `RebuildTracker` and `RebuildCounter`.
- Network request tracking (latency, failed requests, total requests) via `NetworkTracker`.
- Memory usage tracking with `dart:io` fallback via `MemoryTracker`.
- CPU usage tracking via platform channel via `CpuTracker`.
- Central `VitalsManager` controller with `ChangeNotifier` support.
- `PerformanceReport` immutable data model with `copyWith` and `toString`.
- Draggable, minimisable `VitalsOverlay` floating dashboard widget.
