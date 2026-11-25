import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../engine/model/species.dart';
import '../felt/stitch_border.dart';
import '../theme/tokens.dart';
import 'bird_atlas.dart';

/// Felt eggs tinted with their species (no hidden information), drawn in code.
/// Bold silhouettes adds a dark rim and the species' shape mark.
final class EggPainter {
  EggPainter();

  static const width = 18.0;
  static const height = 24.0;

  final _fill = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  late final Path _shape = _eggPath();
  late final Path _highlight = dashPath(
    Path()
      ..addArc(Rect.fromCenter(center: const Offset(-2.5, -15), width: 9, height: 12),
          math.pi * 1.05, math.pi * 0.55),
    dash: 2.4,
    gap: 1.8,
  );
  static const _speckles = [
    Offset(-4, -8), Offset(3.5, -12), Offset(1, -4.5), Offset(-2, -16.5),
    Offset(4.6, -6.5), Offset(-4.8, -13),
  ];

  /// [feet] is the bottom center in screen px; [scale] is screen px per design px.
  void paint(
    Canvas canvas,
    Offset feet,
    double scale,
    Species species, {
    bool bold = false,
    double wobbleDeg = 0,
    double crack = 0,
    double opacity = 1,
  }) {
    if (opacity <= 0) return;
    final palette = speciesPalettes[species.name]!;
    canvas.save();
    canvas.translate(feet.dx, feet.dy);
    canvas.scale(scale);
    canvas.rotate(wobbleDeg * math.pi / 180);

    _fill.color = const Color(0x33000000).withValues(alpha: 0.2 * opacity);
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 0.5), width: 16, height: 4), _fill);
    _fill.color = palette.light.withValues(alpha: opacity);
    canvas.drawPath(_shape, _fill);
    _fill.color = palette.main.withValues(alpha: opacity);
    for (final s in _speckles) {
      canvas.drawCircle(s, 1.25, _fill);
    }
    _stroke
      ..strokeWidth = bold ? 2.4 : 1.3
      ..color = (bold ? boldRimColor : palette.rim).withValues(alpha: opacity);
    canvas.drawPath(_shape, _stroke);
    _stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xFFFFF6E4).withValues(alpha: 0.75 * opacity);
    canvas.drawPath(_highlight, _stroke);
    if (bold) _paintMark(canvas, species, opacity);
    if (crack > 0) _paintCrack(canvas, crack, palette.rim, opacity);
    canvas.restore();
  }

  void _paintCrack(Canvas canvas, double t, Color color, double opacity) {
    final path = Path()..moveTo(-8, -11);
    const points = [
      Offset(-5, -13.5), Offset(-2.5, -10.5), Offset(0.5, -13.8),
      Offset(3.2, -10.6), Offset(6, -13.2), Offset(8.4, -11),
    ];
    final n = (points.length * t.clamp(0, 1)).ceil();
    for (var i = 0; i < n; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    _stroke
      ..strokeWidth = 1.2
      ..color = color.withValues(alpha: opacity);
    canvas.drawPath(path, _stroke);
  }

  /// The silhouette cue color-blind players rely on, stitched on the egg.
  void _paintMark(Canvas canvas, Species species, double opacity) {
    final p = Path();
    switch (species) {
      case Species.robin:
        p
          ..moveTo(-1.5, -9)
          ..quadraticBezierTo(-3.5, -13, -1, -15)
          ..moveTo(1, -9)
          ..quadraticBezierTo(0, -13.5, 3, -14.5);
      case Species.bluebird:
        p
          ..moveTo(-4, -8)
          ..quadraticBezierTo(0, -7, 2, -11)
          ..quadraticBezierTo(3.5, -14.5, 1, -15);
      case Species.finch:
        p
          ..moveTo(-3.5, -14)
          ..lineTo(0, -9)
          ..lineTo(3.5, -14);
      case Species.parakeet:
        p
          ..moveTo(-3.5, -15)
          ..lineTo(2.5, -7.5)
          ..moveTo(-1, -15.5)
          ..lineTo(4.5, -9);
      case Species.cardinal:
        p
          ..moveTo(-3, -8.5)
          ..lineTo(0, -16)
          ..lineTo(3, -8.5);
      case Species.owl:
        p
          ..moveTo(-5, -10)
          ..lineTo(-3.5, -15)
          ..lineTo(-1.5, -11)
          ..moveTo(1.5, -11)
          ..lineTo(3.5, -15)
          ..lineTo(5, -10);
    }
    _stroke
      ..strokeWidth = 1.6
      ..color = boldRimColor.withValues(alpha: opacity);
    canvas.drawPath(p, _stroke);
  }

  static Path _eggPath() => Path()
    ..moveTo(0, -height)
    ..cubicTo(6.5, -height, width / 2, -9, width / 2, -6.5)
    ..cubicTo(width / 2, -1.5, 5, 0, 0, 0)
    ..cubicTo(-5, 0, -width / 2, -1.5, -width / 2, -6.5)
    ..cubicTo(-width / 2, -9, -6.5, -height, 0, -height)
    ..close();
}
