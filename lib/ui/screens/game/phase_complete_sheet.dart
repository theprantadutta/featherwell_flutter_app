import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../engine/model/level.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../state/phase_rewards.dart';
import '../../common/phase_names.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../wardrobe/accessory_thumbnail.dart';
import '../wardrobe/item_names.dart';

/// After the last level of a phase: the chest opens, the reward shows, and the next phase is named.
class PhaseCompleteSheet extends StatefulWidget {
  const PhaseCompleteSheet({
    super.key,
    required this.chest,
    required this.onContinue,
    this.reduceMotion = false,
  });

  final PhaseChest chest;
  final VoidCallback onContinue;
  final bool reduceMotion;

  @override
  State<PhaseCompleteSheet> createState() => _PhaseCompleteSheetState();
}

class _PhaseCompleteSheetState extends State<PhaseCompleteSheet> with SingleTickerProviderStateMixin {
  static const _openAt = 450.0;
  static const _openMs = 650.0;
  static const _totalMs = 1600.0;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.reduceMotion ? 1 : _totalMs.round()),
  )..forward();

  // Same tap guard as the other end-of-level cards, so a stray tap never skips the moment.
  bool _guardOpen = false;
  Timer? _guard;

  @override
  void initState() {
    super.initState();
    _guard = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _guardOpen = true);
    });
  }

  @override
  void dispose() {
    _guard?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final chest = widget.chest;
    final next = chest.phase.next;
    return FeltModalSheet(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = widget.reduceMotion ? _totalMs : _c.value * _totalMs;
          final open = ((t - _openAt) / _openMs).clamp(0.0, 1.0);
          final reveal = ((t - _openAt - 200) / 400).clamp(0.0, 1.0);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 150,
                height: 120,
                child: CustomPaint(painter: _ChestPainter(open: Curves.easeOutBack.transform(open), colors: c)),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.phaseCompleteTitle(phaseName(l10n, chest.phase)),
                textAlign: TextAlign.center,
                style: text.displayXl.copyWith(color: c.ink),
              ),
              const SizedBox(height: 4),
              Text(
                phaseTagline(l10n, chest.phase),
                textAlign: TextAlign.center,
                style: text.body.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: 16),
              // Rewards fade in as the lid opens; their space is held from the start.
              Opacity(
                opacity: reveal,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    _RewardChip(
                      leading: SvgIcon('feather', size: 24, color: c.feather),
                      label: l10n.phaseChestFeathers(chest.feathers),
                    ),
                    if (chest.item != null)
                      _RewardChip(
                        leading: AccessoryThumbnail(item: chest.item!, size: 36),
                        label: l10n.phaseChestItem(itemName(l10n, chest.item!)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                next == null ? l10n.phaseFinal : l10n.phaseNext(phaseName(l10n, next), _biome(l10n, next.biome)),
                textAlign: TextAlign.center,
                style: text.label.copyWith(color: c.ink),
              ),
              if (next != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    phaseTagline(l10n, next),
                    textAlign: TextAlign.center,
                    style: text.bodyS.copyWith(color: c.inkMuted),
                  ),
                ),
              const SizedBox(height: 20),
              FeltButton(
                label: l10n.phaseContinue,
                expand: true,
                reduceMotion: widget.reduceMotion,
                onPressed: _guardOpen ? widget.onContinue : null,
              ),
            ],
          );
        },
      ),
    );
  }

  String _biome(AppLocalizations l10n, Biome b) => switch (b) {
        Biome.meadow => l10n.biomeMeadow,
        Biome.blossom => l10n.biomeBlossom,
        Biome.autumn => l10n.biomeAutumn,
      };
}

class _RewardChip extends StatelessWidget {
  const _RewardChip({required this.leading, required this.label});
  final Widget leading;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 16, 6),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: BorderRadius.circular(Radii.pill),
        boxShadow: Elevations.e1.shadows(c.surfaceEdge, c.shadow),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 8),
          Flexible(
            child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.label.copyWith(color: c.ink)),
          ),
        ],
      ),
    );
  }
}

/// A felt treasure chest; [open] 0..1 swings the lid back and lets the glow out.
class _ChestPainter extends CustomPainter {
  _ChestPainter({required this.open, required this.colors});
  final double open;
  final FeltColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.12, h * 0.48, w * 0.76, h * 0.44), const Radius.circular(12));
    final wood = const Color(0xFFB0703F);
    final woodDark = const Color(0xFF8A522C);
    final gold = colors.star;

    if (open > 0) {
      final glow = Paint()
        ..shader = RadialGradient(colors: [gold.withValues(alpha: 0.55 * open.clamp(0, 1)), gold.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: Offset(w / 2, h * 0.45), radius: w * 0.55));
      canvas.drawCircle(Offset(w / 2, h * 0.45), w * 0.55, glow);
      final rays = Paint()
        ..color = gold.withValues(alpha: 0.6 * open.clamp(0, 1))
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 7; i++) {
        final a = math.pi + (i + 1) * math.pi / 8;
        final r0 = w * 0.18;
        final r1 = w * (0.28 + 0.12 * open);
        final o = Offset(w / 2, h * 0.5);
        canvas.drawLine(o + Offset(math.cos(a), math.sin(a)) * r0, o + Offset(math.cos(a), math.sin(a)) * r1, rays);
      }
    }

    canvas.drawRRect(body.shift(const Offset(0, 4)), Paint()..color = woodDark);
    canvas.drawRRect(body, Paint()..color = wood);
    // Gold band and clasp.
    canvas.drawRect(Rect.fromLTWH(w * 0.12, h * 0.6, w * 0.76, h * 0.07), Paint()..color = gold);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w / 2, h * 0.64), width: w * 0.12, height: h * 0.16),
            const Radius.circular(4)),
        Paint()..color = gold);
    _stitch(canvas, body.deflate(5), colors.stitchOnColor);

    // Seen from the front, an opening lid lifts and tips back: it rises and flattens, showing the glow inside.
    if (open > 0) {
      final mouth = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.16, h * 0.42, w * 0.68, h * 0.1 * open), const Radius.circular(6));
      canvas.drawRRect(mouth, Paint()..color = const Color(0xFF4A2A14));
      canvas.drawRRect(mouth.deflate(2), Paint()..color = gold.withValues(alpha: 0.8 * open));
    }
    final lift = h * 0.2 * open;
    final squash = 1 - 0.55 * open;
    final lidH = h * 0.22 * squash;
    final lid = RRect.fromRectAndCorners(Rect.fromLTWH(w * 0.12, h * 0.48 - lidH - lift, w * 0.76, lidH),
        topLeft: Radius.circular(22 * squash + 4), topRight: Radius.circular(22 * squash + 4),
        bottomLeft: const Radius.circular(4), bottomRight: const Radius.circular(4));
    canvas.drawRRect(lid.shift(const Offset(0, 3)), Paint()..color = woodDark);
    canvas.drawRRect(lid, Paint()..color = Color.lerp(wood, woodDark, 0.35 * open)!);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.12, lid.bottom - lidH * 0.35, w * 0.76, lidH * 0.2), Paint()..color = gold);
    _stitch(canvas, lid.deflate(4), colors.stitchOnColor);
  }

  void _stitch(Canvas canvas, RRect r, Color color) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()..addRRect(r);
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ChestPainter old) => old.open != open || old.colors != colors;
}
