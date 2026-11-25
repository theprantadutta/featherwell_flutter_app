import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Press physics shared by felt buttons: button-press (90 ms, scale 0.95, +3 px)
/// and button-release (300 ms, overshoot to 1.04 / -1 px, settle). [builder]
/// receives the press depth 0..1 so callers can shrink their felt edge 6→2 px.
class FeltPressable extends StatefulWidget {
  const FeltPressable({
    super.key,
    required this.builder,
    this.onPressed,
    this.onPressDown,
    this.reduceMotion = false,
    this.semanticLabel,
  });

  final Widget Function(BuildContext context, double depth) builder;
  final VoidCallback? onPressed;

  /// Fires on pointer down (light haptic hook).
  final VoidCallback? onPressDown;
  final bool reduceMotion;
  final String? semanticLabel;

  @override
  State<FeltPressable> createState() => _FeltPressableState();
}

class _FeltPressableState extends State<FeltPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  double _depthFrom = 0, _depthTo = 0;
  List<_Key> _scaleKeys = const [];
  List<_Key> _dyKeys = const [];

  bool get _enabled => widget.onPressed != null;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _press() {
    widget.onPressDown?.call();
    _start(
      const Duration(milliseconds: 90),
      [const _Key(0, 1, MotionCurves.feltIn), const _Key(1, 0.95, null)],
      [const _Key(0, 0, MotionCurves.feltIn), const _Key(1, 3, null)],
      depthTo: 1,
    );
  }

  void _release() {
    if (widget.reduceMotion) {
      _start(
        const Duration(milliseconds: 120),
        [const _Key(0, 0.95, MotionCurves.feltOut), const _Key(1, 1, null)],
        [const _Key(0, 3, MotionCurves.feltOut), const _Key(1, 0, null)],
        depthTo: 0,
      );
      return;
    }
    _start(
      const Duration(milliseconds: 300),
      [
        const _Key(0, 0.95, MotionCurves.feltOut),
        const _Key(140 / 300, 1.04, MotionCurves.plushSettle),
        const _Key(1, 1, null),
      ],
      [
        const _Key(0, 3, MotionCurves.feltOut),
        const _Key(140 / 300, -1, MotionCurves.plushSettle),
        const _Key(1, 0, null),
      ],
      depthTo: 0,
    );
  }

  void _start(Duration d, List<_Key> scale, List<_Key> dy,
      {required double depthTo}) {
    _depthFrom = _depth;
    _depthTo = depthTo;
    _scaleKeys = scale;
    _dyKeys = dy;
    _c
      ..duration = d
      ..forward(from: 0);
  }

  double get _depth =>
      _depthFrom + (_depthTo - _depthFrom) * _c.value.clamp(0.0, 1.0);

  static double _sample(List<_Key> keys, double t, double fallback) {
    if (keys.isEmpty) return fallback;
    for (var i = 0; i < keys.length - 1; i++) {
      final a = keys[i], b = keys[i + 1];
      if (t <= b.t) {
        final local = ((t - a.t) / (b.t - a.t)).clamp(0.0, 1.0);
        final eased = (a.curve ?? Curves.linear).transform(local);
        return a.value + (b.value - a.value) * eased;
      }
    }
    return keys.last.value;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => _press() : null,
        onTapUp: _enabled ? (_) => _release() : null,
        onTapCancel: _enabled ? _release : null,
        onTap: widget.onPressed,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final scale = _sample(_scaleKeys, t, 1);
            final dy = _sample(_dyKeys, t, 0);
            return Transform.translate(
              offset: Offset(0, dy),
              child: Transform.scale(
                scale: scale,
                child: widget.builder(context, _depth),
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _Key {
  const _Key(this.t, this.value, this.curve);
  final double t;
  final double value;
  final Curve? curve;
}
