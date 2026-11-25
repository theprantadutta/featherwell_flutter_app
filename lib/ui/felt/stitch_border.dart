import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Builds the dashed stitch path for a rounded rect: [inset] inside [size],
/// radius = [outerRadius] - [inset], [dash]/[gap] along the outline.
Path stitchPath(
  Size size, {
  required double outerRadius,
  double inset = StitchSpec.inset,
  double dash = StitchSpec.dash,
  double gap = StitchSpec.gap,
}) {
  final rect = Offset.zero & size;
  final inner = rect.deflate(inset);
  final radius = (outerRadius - inset).clamp(0.0, inner.shortestSide / 2);
  final outline = Path()
    ..addRRect(RRect.fromRectAndRadius(inner, Radius.circular(radius)));
  return dashPath(outline, dash: dash, gap: gap);
}

/// Any path as felt stitches (real dash segments, never a platform dash effect).
Path dashPath(Path source, {required double dash, required double gap}) {
  final dashed = Path();
  for (final ui.PathMetric metric in source.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      final end = (distance + dash).clamp(0.0, metric.length);
      dashed.addPath(metric.extractPath(distance, end), Offset.zero);
      distance += dash + gap;
    }
  }
  return dashed;
}

/// Paints the felt stitch: a 2 px round-capped dashed line inside the edge.
final class StitchBorderPainter extends CustomPainter {
  const StitchBorderPainter({
    required this.color,
    required this.outerRadius,
    this.inset = StitchSpec.inset,
    this.strokeWidth = StitchSpec.width,
    this.dash = StitchSpec.dash,
    this.gap = StitchSpec.gap,
  });

  final Color color;
  final double outerRadius;
  final double inset;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      stitchPath(size, outerRadius: outerRadius, inset: inset, dash: dash, gap: gap),
      paint,
    );
  }

  @override
  bool shouldRepaint(StitchBorderPainter old) =>
      old.color != color ||
      old.outerRadius != outerRadius ||
      old.inset != inset ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap;
}
