import 'package:material_ui/material_ui.dart';

import '../../engine/model/species.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'keyframes.dart';
import 'stitch_border.dart';
import 'svg_icon.dart';

/// Instrument icon file per species, in tray order.
const instrumentIcons = <Species, String>{
  Species.robin: 'flute',
  Species.bluebird: 'harp',
  Species.finch: 'glock',
  Species.parakeet: 'marimba',
  Species.cardinal: 'strings',
  Species.owl: 'clarinet',
};

/// The song tray: six instrument slots that light as flocks complete.
/// A species newly added to [lit] plays tray-slot-light; neighbors dip.
class InstrumentTray extends StatefulWidget {
  const InstrumentTray({
    super.key,
    required this.lit,
    required this.semanticLabel,
    this.reduceMotion = false,
  });

  final Set<Species> lit;

  /// e.g. "Level song: 2 of 6 instruments playing".
  final String semanticLabel;
  final bool reduceMotion;

  @override
  State<InstrumentTray> createState() => InstrumentTrayState();
}

class InstrumentTrayState extends State<InstrumentTray>
    with TickerProviderStateMixin {
  final Map<Species, AnimationController> _slots = {};

  AnimationController _slot(Species s) => _slots.putIfAbsent(
        s,
        () => AnimationController(
            vsync: this, duration: const Duration(milliseconds: 900), value: 1),
      );

  @override
  void didUpdateWidget(InstrumentTray oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final s in widget.lit.difference(oldWidget.lit)) {
      _slot(s).forward(from: 0);
    }
  }

  /// Level complete: every lit slot runs tray-slot-light, 180 ms apart.
  Future<void> lightAllInSequence() async {
    for (final s in Species.values) {
      if (!mounted) return;
      if (widget.lit.contains(s)) _slot(s).forward(from: 0);
      await Future<void>.delayed(const Duration(milliseconds: 180));
    }
  }

  @override
  void dispose() {
    for (final c in _slots.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    const radius = 22.0;
    final controllers = [for (final s in Species.values) _slot(s)];
    return Semantics(
      label: widget.semanticLabel,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: Elevations.e2.shadows(c.surfaceEdge, c.shadow),
        ),
        child: CustomPaint(
          foregroundPainter:
              StitchBorderPainter(color: c.stitch, outerRadius: radius, inset: 4),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: AnimatedBuilder(
              animation: Listenable.merge(controllers),
              builder: (context, _) => LayoutBuilder(
                builder: (context, box) {
                  final slots = [
                    for (var i = 0; i < Species.values.length; i++)
                      _TraySlot(
                        species: Species.values[i],
                        lit: widget.lit.contains(Species.values[i]),
                        ms: controllers[i].value * 900,
                        neighborDip: _neighborDip(controllers, i),
                        reduceMotion: widget.reduceMotion,
                      ),
                  ];
                  // Narrow phones scale the six slots down instead of overflowing.
                  if (box.maxWidth >= Species.values.length * 34) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: slots,
                    );
                  }
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < slots.length; i++) ...[
                          if (i > 0) const SizedBox(width: 2),
                          slots[i],
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  double _neighborDip(List<AnimationController> cs, int i) {
    if (widget.reduceMotion) return 1;
    var scale = 1.0;
    for (final j in [i - 1, i + 1]) {
      if (j < 0 || j >= cs.length || !cs[j].isAnimating) continue;
      scale *= _neighbors.at(cs[j].value * 900);
    }
    return scale;
  }

  static const _neighbors = Track1([
    Key1(0, 1),
    Key1(60, 1, MotionCurves.sine),
    Key1(200, 0.94, MotionCurves.plushSettle),
    Key1(360, 1),
  ]);
}

class _TraySlot extends StatelessWidget {
  const _TraySlot({
    required this.species,
    required this.lit,
    required this.ms,
    required this.neighborDip,
    required this.reduceMotion,
  });

  final Species species;
  final bool lit;
  final double ms;
  final double neighborDip;
  final bool reduceMotion;

  static const _scale = Track1([
    Key1(0, 0.6, MotionCurves.plushBounce),
    Key1(320, 1.14, MotionCurves.feltOut),
    Key1(520, 1),
  ]);
  static const _fill = Track1([Key1(0, 0, MotionCurves.feltOut), Key1(200, 1)]);
  static const _iconRotate =
      Track1([Key1(0, -14, MotionCurves.plushSettle), Key1(520, 0)]);
  static const _ringScale = Track1([
    Key1(0, 1),
    Key1(120, 1, MotionCurves.feltOut),
    Key1(900, 1.9),
  ]);
  static const _ringOpacity = Track1([
    Key1(0, 0),
    Key1(120, 0.9, MotionCurves.feltOut),
    Key1(900, 0),
  ]);

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final palette = speciesPalettes[species.name]!;
    final fill = lit ? _fill.at(ms) : 0.0;
    final scale = !lit || reduceMotion ? 1.0 : _scale.at(ms);
    final rotate = !lit || reduceMotion ? 0.0 : _iconRotate.at(ms);
    final ringOpacity = !lit || reduceMotion ? 0.0 : _ringOpacity.at(ms);
    const size = 32.0;
    return Transform.scale(
      scale: scale * neighborDip,
      child: SizedBox.square(
        dimension: size,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          if (ringOpacity > 0)
            Transform.scale(
              scale: _ringScale.at(ms),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: palette.main.withValues(alpha: ringOpacity), width: 2),
                ),
              ),
            ),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(c.surfaceSunken, palette.main, fill),
              boxShadow: fill > 0
                  ? [
                      BoxShadow(
                          color: palette.shade.withValues(alpha: fill),
                          offset: const Offset(0, -2),
                          blurRadius: 0,
                          spreadRadius: -1),
                    ]
                  : null,
            ),
            child: CustomPaint(
              foregroundPainter: fill > 0
                  ? StitchBorderPainter(
                      color: Colors.white.withValues(alpha: 0.7 * fill),
                      outerRadius: size / 2,
                      inset: 3,
                      strokeWidth: 1.5,
                      dash: 3,
                      gap: 3,
                    )
                  : null,
              child: Center(
                child: Transform.rotate(
                  angle: rotate * 3.141592653589793 / 180,
                  child: SvgIcon(instrumentIcons[species]!,
                      size: 18,
                      color: Color.lerp(c.inkFaint, Colors.white, fill)),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
