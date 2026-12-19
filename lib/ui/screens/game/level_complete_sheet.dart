import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../state/next_up.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../felt/felt_pressable.dart';
import '../../felt/felt_star.dart';
import '../../felt/instrument_tray.dart';
import '../../felt/keyframes.dart';
import '../../felt/stitch_border.dart';
import '../../felt/svg_icon.dart';
import '../../motion/motion_spec.dart';
import '../../motion/ui_clip.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../../common/locale_text.dart';
import 'next_up_panel.dart';

/// Level complete (10): a tap skips the sequence; Next only takes a later press.
class LevelCompleteSheet extends StatefulWidget {
  const LevelCompleteSheet({
    super.key,
    required this.spec,
    required this.levelNumber,
    required this.stars,
    required this.moves,
    required this.threeStarMoves,
    required this.onNext,
    required this.onReplay,
    this.onStarThree,
    this.reduceMotion = false,
    this.autoNextAfter,
    this.feathers = 0,
    this.giftFeathers = 0,
    this.difficultyBonus = 0,
    this.phaseLine,
    this.onDoubleFeathers,
    this.doubleReady,
    this.title,
    this.onHome,
    this.goals = const [],
    this.onOpenDaily,
  });

  /// "Next up" rows above the buttons; empty hides them.
  final List<NextGoal> goals;
  final VoidCallback? onOpenDaily;

  /// Feathers earned this clear, counted up during the sequence.
  final int feathers;

  /// A one-time gift shown on its own line (the level-5 starter gift).
  final int giftFeathers;

  /// Feathers already in [feathers] for a harder level, shown on their own line.
  final int difficultyBonus;

  /// "Hatchling · 7 of 10" under the title; null for the Daily Song and showcase boards.
  final String? phaseLine;

  /// Plays a rewarded video; true when it paid the feathers again.
  final Future<bool> Function()? onDoubleFeathers;

  /// Whether the rewarded ad behind [onDoubleFeathers] is loaded; null means always ready.
  final ValueListenable<bool>? doubleReady;

  /// Overrides "Level N complete!" (e.g. for the Daily Song).
  final String? title;
  final VoidCallback? onHome;

  final MotionSpec spec;
  final int levelNumber;
  final int stars;
  final int moves;
  final int threeStarMoves;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback? onStarThree;
  final bool reduceMotion;

  /// Developer autopilot only: presses Next by itself after this delay.
  final Duration? autoNextAfter;

  @override
  State<LevelCompleteSheet> createState() => _LevelCompleteSheetState();
}

class _LevelCompleteSheetState extends State<LevelCompleteSheet>
    with TickerProviderStateMixin {
  // Spec level-complete: stars 600/820/1040, feathers 1250, song 1400+, Next 1900/2400.
  static const _totalMs = 3300.0;
  static const _doneMs = 2400.0;
  static const _starTimes = [600.0, 820.0, 1040.0];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3300),
  );
  late final AnimationController _breathe = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  final _pose = PartPose();
  int? _skipPointer;
  bool _starThreeFired = false;

  double get _t => _controller.value * _totalMs;
  bool get _done => _t >= _doneMs;

  // Buttons wait 900 ms after they appear so a tap meant for the board or the
  // skip never lands on them (or on the ad that may follow).
  static const _tapGuard = Duration(milliseconds: 900);
  bool _guardOpen = false;
  Timer? _guardTimer;
  bool _doubled = false;
  bool _doubling = false;

  Future<void> _double() async {
    final watch = widget.onDoubleFeathers;
    if (watch == null || _doubling || _doubled) return;
    setState(() => _doubling = true);
    final ok = await watch();
    if (!mounted) return;
    setState(() {
      _doubling = false;
      _doubled = ok;
    });
  }

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_onTick)
      ..forward();
    final auto = widget.autoNextAfter;
    if (auto != null) {
      Future<void>.delayed(auto, () {
        if (mounted) widget.onNext();
      });
    }
  }

  void _onTick() {
    if (!_starThreeFired && _t >= _starTimes[2]) {
      _starThreeFired = true;
      widget.onStarThree?.call();
    }
    if (_done && _guardTimer == null) {
      _guardTimer = Timer(_tapGuard, () {
        if (mounted) setState(() => _guardOpen = true);
      });
    }
    if (_done && !widget.reduceMotion && !_breathe.isAnimating) {
      _breathe.repeat();
    }
  }

  @override
  void dispose() {
    _guardTimer?.cancel();
    _controller.dispose();
    _breathe.dispose();
    super.dispose();
  }

  void _skip(PointerDownEvent e) {
    if (_done) return;
    _skipPointer = e.pointer;
    _controller.value = 1;
    setState(() {});
  }

  void _release(PointerEvent e) {
    if (e.pointer == _skipPointer) setState(() => _skipPointer = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _skip,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: FeltModalSheet(
        child: AnimatedBuilder(
          animation: Listenable.merge([_controller, _breathe]),
          builder: (context, _) {
            final t = _t;
            final nextEnabled = _done && _guardOpen && _skipPointer == null;
            final breathe = widget.reduceMotion || !_done
                ? 1.0
                : 1 + 0.04 * math.sin(_breathe.value * math.pi);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [for (var i = 0; i < 3; i++) _star(i, t)],
                ),
                const SizedBox(height: 14),
                Text(
                  widget.title ?? l10n.levelComplete(widget.levelNumber),
                  style: text.displayXl.copyWith(color: colors.ink),
                  textAlign: TextAlign.center,
                ),
                if (widget.phaseLine != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      widget.phaseLine!,
                      textAlign: TextAlign.center,
                      style: text.label.copyWith(color: colors.inkMuted),
                    ),
                  ),
                if (widget.feathers > 0) ...[
                  const SizedBox(height: 12),
                  // The double offer sits beside the pill so the card never grows taller.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _featherPill(t, widget.feathers * (_doubled ? 2 : 1)),
                        if (widget.onDoubleFeathers != null) ...[
                          const SizedBox(width: 10),
                          _doubleSlot(t, l10n, text, colors, nextEnabled),
                        ],
                      ],
                    ),
                  ),
                ],
                // Laid out from the start and faded in, so the card never grows mid-sequence.
                if (widget.difficultyBonus > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Opacity(
                      opacity: ((t - 2100) / 250).clamp(0.0, 1.0),
                      child: Text(
                        l10n.difficultyBonus(widget.difficultyBonus),
                        style: text.bodyS.copyWith(color: colors.feather),
                      ),
                    ),
                  ),
                if (widget.giftFeathers > 0 && t >= 2100)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.starterGift(widget.giftFeathers),
                      style: text.bodyS.copyWith(color: colors.feather),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  l10n.movesUsed(widget.moves),
                  style: text.bodyS.copyWith(color: colors.inkMuted),
                ),
                Text(
                  l10n.threeStarTarget(widget.threeStarMoves),
                  style: text.caption.copyWith(color: colors.inkFaint),
                ),
                const SizedBox(height: 14),
                Text(
                  upperFor(context, l10n.completeFullSong),
                  style: text.overline.copyWith(color: colors.inkMuted),
                ),
                const SizedBox(height: 8),
                _FullSong(
                  t: t,
                  dance: _breathe.value,
                  reduceMotion: widget.reduceMotion,
                  semanticLabel: l10n.levelSongSemantics(
                    Species.values.length,
                    Species.values.length,
                  ),
                ),
                if (widget.goals.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  // Laid out from the start and faded in, so the card never grows mid-sequence.
                  Opacity(
                    opacity: ((t - 2100) / 250).clamp(0.0, 1.0),
                    child: NextUpPanel(
                      goals: widget.goals,
                      onOpenDaily: nextEnabled ? widget.onOpenDaily : null,
                      reduceMotion: widget.reduceMotion,
                    ),
                  ),
                ],
                SizedBox(height: widget.goals.isEmpty ? 20 : 14),
                Row(
                  children: [
                    if (widget.onHome != null) ...[
                      FeltIconButton(
                        icon: 'home',
                        semanticLabel: l10n.home,
                        onPressed: nextEnabled ? widget.onHome : null,
                        reduceMotion: widget.reduceMotion,
                      ),
                      const SizedBox(width: 12),
                    ],
                    FeltIconButton(
                      icon: 'restart',
                      semanticLabel: l10n.replay,
                      onPressed: nextEnabled ? widget.onReplay : null,
                      reduceMotion: widget.reduceMotion,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Opacity(
                        opacity: ((t - 1900) / 300).clamp(0.0, 1.0),
                        child: IgnorePointer(
                          ignoring: !nextEnabled,
                          child: Transform.scale(
                            scale: breathe,
                            child: _NextButton(
                              label: l10n.next,
                              onPressed: nextEnabled ? widget.onNext : null,
                              reduceMotion: widget.reduceMotion,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Spec counter-tick from 1250 ms (max 900 ms), then the pill pops.
  static final ValueListenable<bool> _alwaysReady = ValueNotifier(true);

  // The slot is laid out from the first frame and only fades in, so the row never reflows.
  Widget _doubleSlot(double t, AppLocalizations l10n, FeltTextStyles text, FeltColors colors, bool nextEnabled) {
    final shown = ((t - 2200) / 200).clamp(0.0, 1.0);
    return IgnorePointer(
      ignoring: shown < 1,
      child: Opacity(
        opacity: shown,
        child: ValueListenableBuilder<bool>(
          valueListenable: widget.doubleReady ?? _alwaysReady,
          builder: (context, ready, _) => Stack(
            alignment: Alignment.center,
            children: [
              Visibility(
                visible: !_doubled,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: FeltButton(
                  label: l10n.doubleFeathers,
                  icon: 'video',
                  iconBusy: !ready || _doubling,
                  size: FeltButtonSize.small,
                  variant: FeltButtonVariant.secondary,
                  reduceMotion: widget.reduceMotion,
                  onPressed: ready && nextEnabled && !_doubling ? _double : null,
                ),
              ),
              if (_doubled)
                Positioned.fill(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.feathersDoubled, style: text.label.copyWith(color: colors.feather)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featherPill(double t, int total) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final k = widget.reduceMotion ? 1.0 : ((t - 1250) / 900).clamp(0.0, 1.0);
    final shown = (total * k).round();
    final pop = widget.reduceMotion ? 1.0 : _pillPop.at(t - 2150);
    return Transform.scale(
      scale: pop,
      child: Container(
        height: 46,
        padding: const EdgeInsets.fromLTRB(14, 0, 20, 0),
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(Radii.pill),
          boxShadow: Elevations.e1.shadows(c.surfaceEdge, c.shadow),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon('feather', size: 26, color: c.feather),
            const SizedBox(width: 10),
            // Sized for the largest number it can show (doubled included), so counting up never reflows the row.
            Stack(
              alignment: Alignment.centerLeft,
              children: [
                Opacity(
                  opacity: 0,
                  // Widest digit per place, so the sizer never reads as a second real number.
                  child: Text('+ ${'${widget.feathers * (widget.onDoubleFeathers != null ? 2 : 1)}'.replaceAll(RegExp(r'\d'), '8')}',
                      style: text.number),
                ),
                Text('+ $shown', style: text.number.copyWith(color: c.ink)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const _pillPop = Track1([
    Key1(0, 1, MotionCurves.plushBounce),
    Key1(180, 1.12, MotionCurves.feltOut),
    Key1(320, 1),
  ]);

  Widget _star(int i, double t) {
    final earned = i < widget.stars;
    final local = t - _starTimes[i];
    double scale = 1, rotation = 0, opacity = 1;
    if (earned && !widget.reduceMotion) {
      final pose = sampleUiClip(
        widget.spec,
        'star-pop',
        'star',
        local.clamp(0, 420).toDouble(),
        into: _pose,
      );
      scale = local < 0 ? 0 : pose.sx;
      rotation = pose.rotation;
      opacity = local < 0 ? 0 : (pose.hasOpacity ? pose.opacity : 1);
    } else if (earned) {
      opacity = (local / 120).clamp(0, 1).toDouble();
    }
    final size = i == 1 ? 74.0 : 58.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(6, 0, 6, i == 1 ? 10 : 0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          FeltStar(earned: false, size: size),
          if (earned)
            Opacity(
              opacity: opacity,
              child: Transform.rotate(
                angle: rotation * math.pi / 180,
                child: Transform.scale(
                  scale: scale,
                  child: FeltStar(earned: true, size: size),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "The full song": six instruments light 180 ms apart from 1400 ms, with bars.
class _FullSong extends StatelessWidget {
  const _FullSong({
    required this.t,
    required this.dance,
    required this.reduceMotion,
    required this.semanticLabel,
  });

  final double t;
  final double dance;
  final bool reduceMotion;
  final String semanticLabel;

  static const _scale = Track1([
    Key1(0, 0.6, MotionCurves.plushBounce),
    Key1(320, 1.14, MotionCurves.feltOut),
    Key1(520, 1),
  ]);
  static const _fill = Track1([Key1(0, 0, MotionCurves.feltOut), Key1(200, 1)]);
  static const _rotate = Track1([
    Key1(0, -14, MotionCurves.plushSettle),
    Key1(520, 0),
  ]);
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
    return Semantics(
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
        decoration: BoxDecoration(
          color: c.surfaceSunken,
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final disc = math.min(44.0, box.maxWidth / 6 - 8);
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < Species.values.length; i++)
                  _disc(context, Species.values[i], i, disc),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _disc(BuildContext context, Species species, int i, double size) {
    final c = FeltColors.of(context);
    final palette = speciesPalettes[species.name]!;
    final ms = t - (1400 + 180 * i);
    final lit = ms >= 0;
    final fill = lit ? _fill.at(ms) : 0.0;
    final scale = !lit || reduceMotion ? 1.0 : _scale.at(ms);
    final rotate = !lit || reduceMotion ? 0.0 : _rotate.at(ms);
    final ring = !lit || reduceMotion ? 0.0 : _ringOpacity.at(ms);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (ring > 0)
                Transform.scale(
                  scale: _ringScale.at(ms),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: palette.main.withValues(alpha: ring),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              Transform.scale(
                scale: scale,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(c.surfaceRaised, palette.main, fill),
                    boxShadow: [
                      BoxShadow(
                        color: Color.lerp(c.surfaceEdge, palette.shade, fill)!,
                        offset: const Offset(0, 3),
                      ),
                    ],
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
                        angle: rotate * math.pi / 180,
                        child: SvgIcon(
                          instrumentIcons[species]!,
                          size: size * 0.5,
                          color: Color.lerp(c.inkFaint, Colors.white, fill),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 14,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var b = 0; b < 3; b++)
                Container(
                  width: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  height: 14 * _bar(i, b, fill),
                  decoration: BoxDecoration(
                    color: palette.main.withValues(alpha: 0.35 + 0.65 * fill),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Equalizer bar height 0..1; gently dances once the slot is lit.
  double _bar(int slot, int bar, double fill) {
    const base = [0.45, 1.0, 0.65];
    if (fill <= 0) return 0.25;
    final wobble = reduceMotion
        ? 0.0
        : 0.25 * math.sin((dance + slot * 0.17 + bar * 0.31) * 2 * math.pi);
    return (base[bar] * (0.75 + wobble) * fill).clamp(0.2, 1.0);
  }
}

/// The primary Next pill with a trailing arrow (the shared button only leads).
class _NextButton extends StatelessWidget {
  const _NextButton({
    required this.label,
    required this.onPressed,
    required this.reduceMotion,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final enabled = onPressed != null;
    const radius = 20.0;
    return FeltPressable(
      onPressed: onPressed,
      reduceMotion: reduceMotion,
      semanticLabel: label,
      builder: (context, depth) {
        final edgeH = enabled ? 6 - 4 * depth : 0.0;
        return Padding(
          padding: EdgeInsets.only(bottom: enabled ? 6 - edgeH : 0),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: enabled ? c.primary : c.surfaceSunken,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                if (edgeH > 0)
                  BoxShadow(color: c.primaryEdge, offset: Offset(0, edgeH)),
                if (enabled)
                  BoxShadow(
                    color: c.shadow,
                    offset: Offset(0, 10 - 7 * depth),
                    blurRadius: 18 - 12 * depth,
                  ),
              ],
            ),
            child: CustomPaint(
              foregroundPainter: StitchBorderPainter(
                color: enabled
                    ? c.stitchOnColor.withValues(
                        alpha: StitchSpec.onColorOpacity,
                      )
                    : c.stitch,
                outerRadius: radius,
                inset: 5,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: text.button.copyWith(
                          color: enabled ? c.onPrimary : c.inkFaint,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SvgIcon(
                    'forward',
                    size: 22,
                    color: enabled ? c.onPrimary : c.inkFaint,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
