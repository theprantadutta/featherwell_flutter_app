import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'keyframes.dart';
import 'stitch_border.dart';

/// Modal sheet: 20 px from the screen edges, radius 28, surface, e3, stitch inset 7.
class FeltModalSheet extends StatelessWidget {
  const FeltModalSheet({super.key, required this.child});

  static const maxWidth = 520.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    const radius = Radii.xl;
    // Readable width on tablets; scrolls if ever taller than the screen.
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: Elevations.e3.shadows(c.surfaceEdge, c.shadow),
        ),
        child: CustomPaint(
          foregroundPainter:
              StitchBorderPainter(color: c.stitch, outerRadius: radius, inset: 7),
          child: Material(
            type: MaterialType.transparency,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
              child: child,
            ),
          ),
        ),
      ),
    ));
  }
}

/// Opens a felt modal with modal-in (420 ms) and modal-out (240 ms) from the spec.
Future<T?> showFeltModal<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool reduceMotion = false,
  bool barrierDismissible = false,
}) {
  return Navigator.of(context).push<T>(FeltModalRoute<T>(
    builder: builder,
    reduceMotion: reduceMotion,
    dismissible: barrierDismissible,
  ));
}

class FeltModalRoute<T> extends PopupRoute<T> {
  FeltModalRoute({
    required this.builder,
    this.reduceMotion = false,
    this.dismissible = false,
  });

  final WidgetBuilder builder;
  final bool reduceMotion;
  final bool dismissible;

  static const _inScrim = Track1([Key1(0, 0, MotionCurves.feltOut), Key1(200, 1)]);
  static const _inY = Track1([Key1(0, 40, MotionCurves.plushBounce), Key1(420, 0)]);
  static const _inScale =
      Track1([Key1(0, 0.94, MotionCurves.plushBounce), Key1(420, 1)]);
  static const _inOpacity = Track1([Key1(0, 0, MotionCurves.feltOut), Key1(160, 1)]);
  static const _outY = Track1([Key1(0, 0, MotionCurves.feltIn), Key1(240, 24)]);
  static const _outFade = Track1([Key1(0, 1, MotionCurves.feltIn), Key1(240, 0)]);

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => dismissible;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration =>
      Duration(milliseconds: reduceMotion ? 200 : 420);

  @override
  Duration get reverseTransitionDuration =>
      Duration(milliseconds: reduceMotion ? 160 : 240);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation) =>
      builder(context);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final scrimColor = FeltColors.of(context).scrim;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final reversing = animation.status == AnimationStatus.reverse;
        double scrim, y = 0, scale = 1, opacity;
        if (reduceMotion) {
          scrim = opacity = animation.value;
        } else if (reversing) {
          final ms = (1 - animation.value) * 240;
          scrim = opacity = _outFade.at(ms);
          y = _outY.at(ms);
        } else {
          final ms = animation.value * 420;
          scrim = _inScrim.at(ms);
          y = _inY.at(ms);
          scale = _inScale.at(ms);
          opacity = _inOpacity.at(ms);
        }
        return Stack(fit: StackFit.expand, children: [
          GestureDetector(
            onTap: dismissible ? () => Navigator.of(context).maybePop() : null,
            child: ColoredBox(
                color: scrimColor.withValues(alpha: scrimColor.a * scrim)),
          ),
          SafeArea(
            child: Center(
              child: Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, y),
                  child: Transform.scale(scale: scale, child: child),
                ),
              ),
            ),
          ),
        ]);
      },
    );
  }
}
