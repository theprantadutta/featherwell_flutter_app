import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cosmetics/catalog.dart';
import '../../engine/model/species.dart';
import '../../state/settings.dart';
import '../asset_providers.dart';
import '../motion/bird_animator.dart';
import 'accessories.dart';
import 'bird_painter.dart';

/// A single bird for menus (wardrobe, Birdbook, share card), optionally
/// wearing an [outfit] and idling (breathe, blink, ambient) when [animate].
class BirdPreview extends ConsumerStatefulWidget {
  const BirdPreview({
    super.key,
    required this.species,
    this.outfit = const {},
    this.size = 120,
    this.animate = true,
    this.facesLeft = false,
  });

  final Species species;
  final Map<AccessorySlot, CosmeticItem> outfit;

  /// Height of the 120 u design box in logical px.
  final double size;
  final bool animate;
  final bool facesLeft;

  @override
  ConsumerState<BirdPreview> createState() => _BirdPreviewState();
}

class _BirdPreviewState extends ConsumerState<BirdPreview>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  BirdAnimator? _animator;
  final _repaint = ValueNotifier<int>(0);

  void _tick(Duration elapsed) {
    _animator?.tick(elapsed.inMicroseconds / 1000);
    _repaint.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = ref.watch(motionSpecProvider).value;
    final bold = ref.watch(settingsProvider.select((s) => s.boldSilhouettes));
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final ppu = quantizePixelsPerUnit(widget.size / 120 * dpr * 1.2);
    final painters = ref
        .watch(birdPaintersProvider((pixelsPerUnit: ppu, bold: bold)))
        .value;
    final reduce = MediaQuery.of(context).disableAnimations ||
        ref.watch(settingsProvider.select((s) => s.reduceMotion));
    if (spec != null && _animator == null) {
      _animator = BirdAnimator(
        spec: spec,
        species: widget.species.name,
        reduceMotion: reduce,
        autoSchedule: widget.animate,
      )..tick(0);
      if (widget.animate) _ticker.start();
    }
    _animator?.reduceMotion = reduce;
    final painter = painters?[widget.species];
    final outfit = painter == null || widget.outfit.isEmpty
        ? null
        : ref
            .watch(outfitProvider((
              species: widget.species,
              items: outfitItemsKey(widget.outfit.values),
              pixelsPerUnit: ppu,
              bold: bold,
              rig: painter.atlas.rig,
            )))
            .value;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: painter == null || _animator == null
          ? null
          : CustomPaint(
              painter: _PreviewPainter(
                painter: painter,
                animator: _animator!,
                facesLeft: widget.facesLeft,
                outfit: outfit,
                repaint: _repaint,
              ),
            ),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter({
    required this.painter,
    required this.animator,
    required this.facesLeft,
    required this.outfit,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final BirdPainter painter;
  final BirdAnimator animator;
  final bool facesLeft;
  final BirdOutfit? outfit;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.height / 120;
    painter.paint(
      canvas,
      animator.poses,
      feet: Offset(size.width / 2, size.height - 10 * unit),
      unitScale: unit,
      facesLeft: facesLeft,
      outfit: outfit,
    );
  }

  @override
  bool shouldRepaint(_PreviewPainter old) =>
      old.painter != painter || old.facesLeft != facesLeft || old.outfit != outfit;
}
