import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'stitch_border.dart';

/// Felt toggle: 56×34 track; off = surface-sunken with a raised thumb, on =
/// success with a white thumb and a stitched ring. Thumb moves 240 ms felt-out.
class FeltToggle extends StatelessWidget {
  const FeltToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.reduceMotion = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 240);
    return Semantics(
      toggled: value,
      label: semanticLabel,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: SizedBox(
          width: 56,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              curve: MotionCurves.feltOut,
              width: 56,
              height: 34,
              decoration: BoxDecoration(
                color: value ? c.success : c.surfaceSunken,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Stack(
                children: [
                  if (value)
                    Positioned(
                      left: 8,
                      top: 10,
                      child: CustomPaint(
                        size: const Size(14, 14),
                        painter: StitchBorderPainter(
                          color: c.onSecondary.withValues(alpha: 0.6),
                          outerRadius: 7,
                          inset: 0,
                          dash: 3,
                          gap: 2.5,
                        ),
                      ),
                    ),
                  AnimatedAlign(
                    duration: duration,
                    curve: MotionCurves.feltOut,
                    alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 26,
                      height: 26,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: value ? const Color(0xFFFFFFFF) : c.surfaceRaised,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: c.surfaceEdge, offset: const Offset(0, 3)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
