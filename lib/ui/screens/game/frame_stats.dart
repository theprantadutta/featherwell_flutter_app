import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Rolling build/raster percentiles from real frame timings (profile builds).
class FrameStats extends ChangeNotifier {
  FrameStats({this.window = 600});

  final int window;
  final List<int> _build = [];
  final List<int> _raster = [];
  bool _listening = false;

  void start() {
    if (_listening) return;
    _listening = true;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void stop() {
    if (!_listening) return;
    _listening = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  void _onTimings(List<ui.FrameTiming> timings) {
    for (final t in timings) {
      _build.add(t.buildDuration.inMicroseconds);
      _raster.add(t.rasterDuration.inMicroseconds);
    }
    while (_build.length > window) {
      _build.removeAt(0);
      _raster.removeAt(0);
    }
    notifyListeners();
  }

  int get frames => _build.length;
  double percentileMs(List<int> values, double p) {
    if (values.isEmpty) return 0;
    final sorted = [...values]..sort();
    final i = ((sorted.length - 1) * p).round();
    return sorted[i] / 1000;
  }

  String get summary =>
      'frames $frames  build p95 ${percentileMs(_build, .95).toStringAsFixed(1)} '
      'p99 ${percentileMs(_build, .99).toStringAsFixed(1)} ms\n'
      'raster p95 ${percentileMs(_raster, .95).toStringAsFixed(1)} '
      'p99 ${percentileMs(_raster, .99).toStringAsFixed(1)} ms';

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}

class FrameStatsOverlay extends StatelessWidget {
  const FrameStatsOverlay({super.key, required this.stats});
  final FrameStats stats;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ListenableBuilder(
        listenable: stats,
        builder: (context, _) => Container(
          padding: const EdgeInsets.all(6),
          color: const Color(0xAA000000),
          child: Text(
            stats.summary,
            style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 11),
          ),
        ),
      ),
    );
  }
}
