import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../engine/model/level.dart';
import '../../felt/stitch_border.dart';
import '../../theme/tokens.dart';

/// Where every level node sits on the scrolling map. Distances are measured
/// from the bottom of the map (level 1 is at the bottom).
final class HomeMapGeometry {
  HomeMapGeometry({
    required this.width,
    required this.levels,
    required this.topPad,
    required this.bottomPad,
  });

  static const spacing = 78.0;

  final double width;
  final int levels;
  final double topPad;
  final double bottomPad;

  double get height => topPad + bottomPad + (levels - 1) * spacing;

  /// Node center: dx from the left, dy from the bottom.
  Offset nodeCenter(int id) => Offset(
        width / 2 + math.sin((id - 1) * 0.72) * width * 0.27,
        bottomPad + (id - 1) * spacing,
      );

  /// Converts a from-bottom distance to a from-top position.
  double yTop(double fromBottom) => height - fromBottom;

  static int firstLevel(Biome b) => switch (b) {
        Biome.meadow => 1,
        Biome.blossom => 31,
        Biome.autumn => 81,
      };

  /// Where a biome's band begins (from the bottom).
  double bandStart(Biome b) => b == Biome.meadow
      ? 0
      : nodeCenter(firstLevel(b)).dy - spacing / 2;

  double bandEnd(Biome b) => switch (b) {
        Biome.meadow => bandStart(Biome.blossom),
        Biome.blossom => bandStart(Biome.autumn),
        Biome.autumn => height,
      };

  /// Scroll offset (reverse scroll view) that centers [id] in the viewport.
  double scrollOffsetFor(int id, double viewport) =>
      nodeCenter(id).dy - viewport / 2;
}

/// Biome bands, felt trees and the stitched path.
class HomeMapPainter extends CustomPainter {
  HomeMapPainter({
    required this.geometry,
    required this.night,
    required this.pathColor,
  });

  final HomeMapGeometry geometry;
  final bool night;
  final Color pathColor;

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    for (final biome in Biome.values) {
      final tokens = biomeTokens[biome.name]!;
      final p = night ? tokens.night : tokens.day;
      final top = g.yTop(g.bandEnd(biome));
      final bottom = g.yTop(g.bandStart(biome));
      final band = Rect.fromLTRB(0, top, size.width, bottom);
      canvas.drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [p.far, p.mid, p.near],
          ).createShader(band),
      );
      _trees(canvas, band, p, biome.index);
    }
    _path(canvas);
  }

  void _trees(Canvas canvas, Rect band, BiomePalette p, int seed) {
    final rnd = math.Random(seed * 7919 + 17);
    final stitch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = p.stitch.withValues(alpha: 0.8);
    for (var y = band.top + 120.0; y < band.bottom - 40; y += 170 + rnd.nextDouble() * 80) {
      final left = rnd.nextBool();
      final x = left
          ? 26 + rnd.nextDouble() * 50
          : band.width - 26 - rnd.nextDouble() * 50;
      final r = 30 + rnd.nextDouble() * 12;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y + r + 14), width: 10, height: 34),
            const Radius.circular(4)),
        Paint()..color = p.trunk,
      );
      canvas.drawCircle(Offset(x, y), r, Paint()..color = rnd.nextBool() ? p.leaf : p.leaf2);
      canvas.drawPath(
        dashPath(Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r - 7)),
            dash: 6, gap: 5),
        stitch,
      );
    }
  }

  void _path(Canvas canvas) {
    final g = geometry;
    final path = Path();
    for (var id = 1; id <= g.levels; id++) {
      final c = g.nodeCenter(id);
      final p = Offset(c.dx, g.yTop(c.dy));
      id == 1 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFEAF4FF).withValues(alpha: night ? 0.12 : 0.35),
    );
    canvas.drawPath(
      dashPath(path, dash: 10, gap: 8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = pathColor.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(HomeMapPainter old) =>
      old.geometry.width != geometry.width ||
      old.geometry.levels != geometry.levels ||
      old.night != night ||
      old.pathColor != pathColor;
}
