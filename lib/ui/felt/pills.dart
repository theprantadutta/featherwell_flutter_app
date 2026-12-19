import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../common/locale_text.dart';
import 'keyframes.dart';
import 'stitch_border.dart';
import 'svg_icon.dart';

/// HUD level pill: "Level 12" over the biome name.
class LevelPill extends StatelessWidget {
  const LevelPill({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    const radius = 18.0;
    return Semantics(
      label: '$title, $subtitle',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: Elevations.e2.shadows(c.surfaceEdge, c.shadow),
        ),
        child: CustomPaint(
          foregroundPainter:
              StitchBorderPainter(color: c.stitch, outerRadius: radius, inset: 4),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 5, 22, 7),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // One line each; long phase names shrink instead of wrapping.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(title, maxLines: 1, style: text.number),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(upperFor(context, subtitle), maxLines: 1, style: text.overline),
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

/// Feather counter pill; pulses (counter-tick pill track) when [value] changes.
class CounterPill extends StatefulWidget {
  const CounterPill({
    super.key,
    required this.value,
    required this.semanticLabel,
    this.icon = 'feather',
    this.reduceMotion = false,
  });

  /// Already formatted for the locale.
  final String value;
  final String semanticLabel;
  final String icon;
  final bool reduceMotion;

  @override
  State<CounterPill> createState() => _CounterPillState();
}

class _CounterPillState extends State<CounterPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 320), value: 1);
  static const _scale = Track1([
    Key1(0, 1, MotionCurves.plushBounce),
    Key1(180, 1.12, MotionCurves.feltOut),
    Key1(320, 1),
  ]);

  @override
  void didUpdateWidget(CounterPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !widget.reduceMotion) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Semantics(
      label: widget.semanticLabel,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) =>
            Transform.scale(scale: _scale.at(_c.value * 320), child: child),
        child: Container(
          height: 40,
          padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: BorderRadius.circular(Radii.pill),
            boxShadow: Elevations.e1.shadows(c.surfaceEdge, c.shadow),
          ),
          child: ExcludeSemantics(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SvgIcon(widget.icon, size: 26, color: c.feather),
              const SizedBox(width: 6),
              Text(widget.value, style: text.number.copyWith(fontSize: 19)),
            ]),
          ),
        ),
      ),
    );
  }
}
