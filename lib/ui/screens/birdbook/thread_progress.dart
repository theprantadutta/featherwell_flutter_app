import 'package:material_ui/material_ui.dart';

import '../../felt/stitch_border.dart';
import '../../theme/app_theme.dart';

/// The felt "thread" progress bar: success fill with a dashed thread through it.
class ThreadProgress extends StatelessWidget {
  const ThreadProgress({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    return SizedBox(
      height: 14,
      width: double.infinity,
      child: CustomPaint(
        painter: _ThreadPainter(
          value: value.clamp(0.0, 1.0),
          track: c.surfaceSunken,
          fill: c.success,
        ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter({required this.value, required this.track, required this.fill});

  final double value;
  final Color track;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, r), Paint()..color = track);
    if (value <= 0) return;
    final w = size.width * value < size.height ? size.height : size.width * value;
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, size.height), r),
        Paint()..color = fill);
    final y = size.height / 2;
    if (w > 12) {
      canvas.drawPath(
        dashPath(Path()
          ..moveTo(6, y)
          ..lineTo(w - 6, y), dash: 6, gap: 5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = const Color(0x99FFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.value != value || old.track != track || old.fill != fill;
}
