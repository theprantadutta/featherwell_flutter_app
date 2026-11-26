import 'package:material_ui/material_ui.dart';

/// Placeholder silhouettes for the six coming-soon species (15-birdbook), drawn
/// in a 120-unit box: wren, hummingbird, puffin, kingfisher, toucan, swan.
class FutureSilhouette extends StatelessWidget {
  const FutureSilhouette({super.key, required this.index, required this.color});

  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _SilhouettePainter(index % _shapes.length, color));
}

typedef _Shape = void Function(Path p);

void _feet(Path p) => p
  ..addRRect(RRect.fromLTRBR(44, 104, 50, 111, const Radius.circular(2)))
  ..addRRect(RRect.fromLTRBR(62, 104, 68, 111, const Radius.circular(2)));

final List<_Shape> _shapes = [
  (p) => p
    ..addOval(
      Rect.fromCenter(center: const Offset(60, 88), width: 48, height: 40),
    )
    ..addOval(Rect.fromCircle(center: const Offset(70, 66), radius: 16))
    ..addPolygon(const [Offset(40, 82), Offset(30, 48), Offset(44, 58)], true),
  (p) => p
    ..addOval(
      Rect.fromCenter(center: const Offset(58, 86), width: 44, height: 36),
    )
    ..addOval(Rect.fromCircle(center: const Offset(72, 64), radius: 15))
    ..addPolygon(const [Offset(84, 64), Offset(112, 60), Offset(84, 68)], true)
    ..addPath(
      Path()
        ..moveTo(38, 80)
        ..cubicTo(24, 70, 18, 88, 22, 100)
        ..close(),
      Offset.zero,
    ),
  (p) => p
    ..addOval(
      Rect.fromCenter(center: const Offset(60, 84), width: 56, height: 52),
    )
    ..addOval(Rect.fromCircle(center: const Offset(66, 54), radius: 19))
    ..addPath(
      Path()
        ..moveTo(80, 52)
        ..cubicTo(96, 50, 98, 66, 82, 66)
        ..close(),
      Offset.zero,
    ),
  (p) => p
    ..addOval(
      Rect.fromCenter(center: const Offset(58, 88), width: 52, height: 36),
    )
    ..addOval(Rect.fromCircle(center: const Offset(70, 64), radius: 17))
    ..addPolygon(const [Offset(84, 62), Offset(114, 68), Offset(84, 72)], true)
    ..addPolygon(const [Offset(36, 90), Offset(14, 96), Offset(36, 98)], true),
  (p) => p
    ..addOval(
      Rect.fromCenter(center: const Offset(56, 86), width: 52, height: 44),
    )
    ..addOval(Rect.fromCircle(center: const Offset(66, 60), radius: 17))
    ..addPath(
      Path()
        ..moveTo(78, 52)
        ..cubicTo(110, 50, 112, 74, 80, 72)
        ..close(),
      Offset.zero,
    ),
  (p) => p
    ..addOval(
      Rect.fromCenter(center: const Offset(54, 94), width: 68, height: 32),
    )
    ..addPath(
      Path()
        ..moveTo(76, 90)
        ..cubicTo(70, 60, 74, 40, 86, 36)
        ..cubicTo(94, 34, 98, 42, 92, 44)
        ..cubicTo(84, 48, 82, 62, 88, 86)
        ..close(),
      Offset.zero,
    )
    ..addPolygon(const [Offset(90, 38), Offset(102, 42), Offset(90, 46)], true),
];

class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter(this.index, this.color);
  final int index;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 120;
    canvas.translate(
      (size.width - 120 * scale) / 2,
      (size.height - 120 * scale) / 2,
    );
    canvas.scale(scale);
    final path = Path();
    _shapes[index](path);
    _feet(path);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SilhouettePainter old) =>
      old.index != index || old.color != color;
}
