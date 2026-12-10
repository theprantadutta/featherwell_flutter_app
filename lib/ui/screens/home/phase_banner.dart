import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../engine/model/phase.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../state/rules/feathers.dart';
import '../../common/phase_names.dart';
import '../../felt/felt_card.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';

/// Home's phase card: where the player is in the journey, and the chest waiting at the end.
class PhaseBanner extends StatelessWidget {
  const PhaseBanner({
    super.key,
    required this.current,
    required this.highestCompleted,
    required this.claimedChests,
  });

  /// The level Play opens.
  final int current;
  final int highestCompleted;

  /// Gift keys already claimed (phase chests among them).
  final Set<String> claimedChests;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final allDone = highestCompleted >= Phase.maestro.last;
    final phase = allDone ? Phase.maestro : (Phase.of(current) ?? Phase.hatchling);
    final done = phase.clearedBy(highestCompleted);
    final fraction = done / phase.length;
    final claimed = claimedChests.contains(PhaseRewards.giftKey(phase));
    final chestFeathers = PhaseRewards.chestFeathers(phase);
    return FeltCard(
      stitched: true,
      radius: 18,
      color: c.surfaceRaised,
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      child: Row(
        children: [
          _Emblem(number: phase.index + 1),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          allDone ? l10n.phaseBannerAllDone : phaseName(l10n, phase),
                          maxLines: 1,
                          style: text.headline.copyWith(fontSize: 18, color: c.ink),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.phaseBannerProgress(phase.index + 1, Phase.values.length),
                      style: text.caption.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: _StitchedBar(fraction: fraction)),
                    const SizedBox(width: 8),
                    Text(
                      l10n.phaseBannerCleared(done, phase.length),
                      style: text.label.copyWith(color: c.ink, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            label: l10n.phaseBannerChestSemantics(chestFeathers),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgIcon(claimed ? 'check' : 'gift', size: 26, color: claimed ? c.success : c.star),
                  const SizedBox(height: 2),
                  Text(
                    l10n.phaseBannerChest(chestFeathers),
                    style: text.caption.copyWith(
                      color: claimed ? c.inkFaint : c.ink,
                      fontWeight: FontWeight.w700,
                      decoration: claimed ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The phase number in a felt badge.
class _Emblem extends StatelessWidget {
  const _Emblem({required this.number});
  final int number;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: c.primary,
        shape: BoxShape.circle,
        border: Border.all(color: c.surface.withValues(alpha: 0.7), width: 3),
        boxShadow: Elevations.e1.shadows(c.primaryEdge, c.shadow),
      ),
      alignment: Alignment.center,
      child: Text('$number', style: text.number.copyWith(color: c.onPrimary, fontSize: 20)),
    );
  }
}

/// A rounded felt track with a dashed stitch running through the filled part.
class _StitchedBar extends StatelessWidget {
  const _StitchedBar({required this.fraction});
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    return SizedBox(
      height: 12,
      child: CustomPaint(painter: _BarPainter(fraction: fraction.clamp(0.0, 1.0), track: c.surfaceSunken, fill: c.success, stitch: c.stitchOnColor)),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({required this.fraction, required this.track, required this.fill, required this.stitch});
  final double fraction;
  final Color track;
  final Color fill;
  final Color stitch;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, r), Paint()..color = track);
    if (fraction <= 0) return;
    final w = math.max(size.height, size.width * fraction);
    final filled = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, size.height), r);
    canvas.drawRRect(filled, Paint()..color = fill);
    final paint = Paint()
      ..color = stitch.withValues(alpha: 0.75)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    for (var x = size.height / 2; x + 4 < w - size.height / 2; x += 8) {
      canvas.drawLine(Offset(x, y), Offset(x + 4, y), paint);
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.fraction != fraction || old.fill != fill || old.track != track;
}
