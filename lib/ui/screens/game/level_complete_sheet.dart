import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../felt/felt_star.dart';
import '../../motion/motion_spec.dart';
import '../../motion/ui_clip.dart';
import '../../theme/app_theme.dart';

/// The level-complete card. A tap during the sequence skips it; Next only
/// accepts a press that starts after the sequence has finished.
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
  });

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
    with SingleTickerProviderStateMixin {
  static const _sequenceMs = 2400.0;
  static const _starTimes = [600.0, 820.0, 1040.0];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..forward();
  final _pose = PartPose();
  int? _skipPointer;
  bool _starThreeFired = false;

  bool get _done => _controller.isCompleted;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_maybeFireStarThree);
    if (widget.reduceMotion) _controller.value = 1;
    final auto = widget.autoNextAfter;
    if (auto != null) {
      Future<void>.delayed(auto, () {
        if (mounted) widget.onNext();
      });
    }
  }

  void _maybeFireStarThree() {
    if (!_starThreeFired && _controller.value * _sequenceMs >= _starTimes[2]) {
      _starThreeFired = true;
      widget.onStarThree?.call();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) {
        if (!_done) {
          _skipPointer = e.pointer;
          _controller.value = 1;
          setState(() {});
        }
      },
      onPointerUp: (e) {
        if (e.pointer == _skipPointer) setState(() => _skipPointer = null);
      },
      onPointerCancel: (e) {
        if (e.pointer == _skipPointer) setState(() => _skipPointer = null);
      },
      child: FeltModalSheet(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value * _sequenceMs;
            final nextEnabled = _done && _skipPointer == null;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++) _star(i, t, colors),
                  ],
                ),
                const SizedBox(height: 12),
                Text(l10n.levelComplete(widget.levelNumber),
                    style: text.title, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(l10n.movesUsed(widget.moves), style: text.bodyS),
                Text(l10n.threeStarTarget(widget.threeStarMoves),
                    style: text.caption.copyWith(color: colors.inkMuted)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FeltButton(
                        label: l10n.replay,
                        variant: FeltButtonVariant.quiet,
                        onPressed: nextEnabled ? widget.onReplay : null,
                        reduceMotion: widget.reduceMotion,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Opacity(
                        opacity: math.min(1, math.max(0, (t - 1900) / 300)),
                        child: IgnorePointer(
                          ignoring: !nextEnabled,
                          child: FeltButton(
                            label: l10n.next,
                            onPressed: nextEnabled ? widget.onNext : null,
                            reduceMotion: widget.reduceMotion,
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

  Widget _star(int i, double t, FeltColors colors) {
    final earned = i < widget.stars;
    final local = t - _starTimes[i];
    double scale = 1, rotation = 0, opacity = 1;
    if (earned && !widget.reduceMotion) {
      final pose = sampleUiClip(widget.spec, 'star-pop', 'star',
          local.clamp(0, 420).toDouble(), into: _pose);
      scale = local < 0 ? 0 : pose.sx;
      rotation = pose.rotation;
      opacity = local < 0 ? 0 : (pose.hasOpacity ? pose.opacity : 1);
    } else if (earned) {
      opacity = (local / 120).clamp(0, 1).toDouble();
    }
    final size = i == 1 ? 64.0 : 52.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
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
