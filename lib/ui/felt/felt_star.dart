import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'stitch_border.dart';

/// A rounded felt star: filled with a hard edge when earned, a stitched outline when not.
class FeltStar extends StatelessWidget {
  const FeltStar({super.key, required this.earned, this.size = 52});

  final bool earned;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    return CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(
        earned: earned,
        fill: c.star,
        edge: c.starEdge,
        outline: c.stitch,
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.earned,
    required this.fill,
    required this.edge,
    required this.outline,
  });

  final bool earned;
  final Color fill;
  final Color edge;
  final Color outline;

  Path _star(Size size, double inset) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2 - inset;
    final inner = outer * 0.5;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final round = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.width * 0.08;
    final star = _star(size, size.width * 0.06);
    if (!earned) {
      canvas.drawPath(
        dashPath(star, dash: size.width * 0.08, gap: size.width * 0.07),
        round
          ..color = outline
          ..strokeCap = StrokeCap.round
          ..strokeWidth = size.width * 0.05,
      );
      return;
    }
    canvas.drawPath(star.shift(Offset(0, size.width * 0.06)), round..color = edge);
    canvas.drawPath(star.shift(Offset(0, size.width * 0.06)),
        Paint()..color = edge);
    canvas.drawPath(star, round..color = fill);
    canvas.drawPath(star, Paint()..color = fill);
    canvas.drawPath(
      dashPath(_star(size, size.width * 0.2),
          dash: size.width * 0.07, gap: size.width * 0.06),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.width * 0.035
        ..color = const Color(0x99FFF6E4),
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.earned != earned || old.fill != fill || old.outline != outline;
}
