import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'keyframes.dart';
import 'stitch_border.dart';
import 'svg_icon.dart';

/// "Bluebird flock!" ribbon with the "Harp joins the song" sub-pill.
/// Plays banner-in (520 ms), holds 1600 ms, then banner-out (280 ms).
class JoinsTheSongBanner extends StatefulWidget {
  const JoinsTheSongBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.chipColor,
    required this.chipIcon,
    this.reduceMotion = false,
    this.hurry = false,
    this.onFinished,
  });

  final String title;
  final String subtitle;
  final Color chipColor;

  /// Instrument icon name from assets/icons.
  final String chipIcon;
  final bool reduceMotion;

  /// Another banner is waiting: hold only [hurryHoldMs], then hand over.
  final bool hurry;
  final VoidCallback? onFinished;

  static const inMs = 520.0;
  static const holdMs = 1600.0;
  static const hurryHoldMs = 550.0;
  static const outMs = 280.0;
  static const totalMs = inMs + holdMs + outMs;
  static const reducedFadeMs = 200.0;
  static const reducedTotalMs = reducedFadeMs + holdMs + reducedFadeMs;

  @override
  State<JoinsTheSongBanner> createState() => _JoinsTheSongBannerState();
}

class _JoinsTheSongBannerState extends State<JoinsTheSongBanner>
    with SingleTickerProviderStateMixin {
  late final double _total = widget.reduceMotion
      ? JoinsTheSongBanner.reducedTotalMs
      : JoinsTheSongBanner.totalMs;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _total.round()),
  )..forward().whenComplete(() => widget.onFinished?.call());

  static const _inY = Track1([
    Key1(0, -28, MotionCurves.plushBounce),
    Key1(520, 0),
  ]);
  static const _inScale = Track1([
    Key1(0, 0.6, MotionCurves.plushBounce),
    Key1(320, 1.08, MotionCurves.feltOut),
    Key1(520, 1),
  ]);
  static const _inOpacity = Track1([
    Key1(0, 0, MotionCurves.feltOut),
    Key1(160, 1),
    Key1(520, 1),
  ]);
  static const _chip = Track1([
    Key1(0, 0),
    Key1(200, 0, MotionCurves.sine),
    Key1(360, -10, MotionCurves.sine),
    Key1(520, 8, MotionCurves.sine),
    Key1(680, -4, MotionCurves.plushSettle),
    Key1(820, 0),
  ]);
  static const _outY = Track1([
    Key1(0, 0, MotionCurves.feltIn),
    Key1(280, -14),
  ]);
  static const _outOpacity = Track1([
    Key1(0, 1, MotionCurves.feltIn),
    Key1(280, 0),
  ]);

  Timer? _hurryTimer;

  @override
  void initState() {
    super.initState();
    if (widget.hurry) _hurryUp();
  }

  @override
  void didUpdateWidget(JoinsTheSongBanner old) {
    super.didUpdateWidget(old);
    if (widget.hurry && !old.hurry) _hurryUp();
  }

  // Skip the rest of the hold once the banner has been readable for [hurryHoldMs].
  void _hurryUp() {
    final inMs = widget.reduceMotion ? JoinsTheSongBanner.reducedFadeMs : JoinsTheSongBanner.inMs;
    final outStart = inMs + JoinsTheSongBanner.holdMs;
    final readyAt = inMs + JoinsTheSongBanner.hurryHoldMs;
    final now = _c.value * _total;
    if (now >= outStart) return;
    _hurryTimer?.cancel();
    _hurryTimer = Timer(Duration(milliseconds: math.max(0, readyAt - now).round()), () {
      if (mounted && _c.value * _total < outStart) {
        // Setting value cancels the first forward(), so its completion is re-attached here.
        _c.value = outStart / _total;
        _c.forward().whenComplete(() => widget.onFinished?.call());
      }
    });
  }

  @override
  void dispose() {
    _hurryTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final ms = _c.value * _total;
        double y = 0, scale = 1, opacity = 1, chip = 0;
        if (widget.reduceMotion) {
          const f = JoinsTheSongBanner.reducedFadeMs;
          opacity = ms < f
              ? ms / f
              : ms > _total - f
              ? (_total - ms) / f
              : 1;
        } else {
          final outStart = JoinsTheSongBanner.inMs + JoinsTheSongBanner.holdMs;
          chip = _chip.at(ms);
          if (ms < outStart) {
            y = _inY.at(ms);
            scale = _inScale.at(ms);
            opacity = _inOpacity.at(ms);
          } else {
            y = _outY.at(ms - outStart);
            opacity = _outOpacity.at(ms - outStart);
          }
        }
        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, y),
            child: Transform.scale(
              scale: scale,
              child: _content(context, chip),
            ),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, double chipDeg) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    const ribbonRadius = 16.0;
    return Semantics(
      liveRegion: true,
      label: '${widget.title}. ${widget.subtitle}',
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width - 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: c.primary,
                  borderRadius: BorderRadius.circular(ribbonRadius),
                  boxShadow: Elevations.e2.shadows(c.primaryEdge, c.shadow),
                ),
                child: CustomPaint(
                  foregroundPainter: StitchBorderPainter(
                    color: c.stitchOnColor.withValues(
                      alpha: StitchSpec.onColorOpacity,
                    ),
                    outerRadius: ribbonRadius,
                    inset: 5,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.title,
                        maxLines: 1,
                        style: TypeTokens.title
                            .style(c.onPrimary)
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 30,
                              height: 1,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.fromLTRB(5, 5, 16, 5),
                decoration: BoxDecoration(
                  color: c.surfaceRaised,
                  borderRadius: BorderRadius.circular(Radii.pill),
                  boxShadow: Elevations.e1.shadows(c.surfaceEdge, c.shadow),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.rotate(
                      angle: chipDeg * 3.141592653589793 / 180,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: widget.chipColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: SvgIcon(
                            widget.chipIcon,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.subtitle,
                          maxLines: 1,
                          style: text.body.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
