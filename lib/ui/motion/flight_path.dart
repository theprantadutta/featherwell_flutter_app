import 'package:material_ui/material_ui.dart';

/// Engine-driven travel path from the flight-loop note: a quadratic Bezier
/// whose control point is the midpoint raised by (40 + 0.25 × distance) px.
final class FlightPath {
  FlightPath._(this.from, this.to, this.control, this.durationMs, this.curve);

  factory FlightPath.between(Offset from, Offset to, {required Curve curve}) {
    final distance = (to - from).distance;
    final mid = Offset.lerp(from, to, 0.5)!;
    final control = mid.translate(0, -(40 + 0.25 * distance));
    return FlightPath._(from, to, control, durationFor(distance), curve);
  }

  final Offset from;
  final Offset to;
  final Offset control;
  final double durationMs;

  /// Easing on path progress (felt-inout in the spec).
  final Curve curve;

  /// clamp(280 + 0.9 × distance, 380, 720) ms.
  static double durationFor(double distancePx) =>
      (280 + 0.9 * distancePx).clamp(380, 720).toDouble();

  /// True when the bird should be mirrored to face left while traveling.
  bool get facesLeft => to.dx < from.dx;

  /// Position at [elapsedMs] since take-off.
  Offset at(double elapsedMs) {
    final raw = (elapsedMs / durationMs).clamp(0.0, 1.0);
    final t = curve.transform(raw);
    final u = 1 - t;
    return from * (u * u) + control * (2 * u * t) + to * (t * t);
  }

  bool isDone(double elapsedMs) => elapsedMs >= durationMs;
}
