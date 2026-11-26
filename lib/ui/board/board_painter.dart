import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../engine/model/species.dart';
import '../birds/accessories.dart';
import '../birds/bird_painter.dart';
import '../birds/egg_painter.dart';
import '../felt/stitch_border.dart';
import '../motion/motion_spec.dart';
import '../motion/ui_clip.dart';
import '../theme/tokens.dart';
import 'ambient_particles.dart';
import 'board_layout.dart';
import 'board_scene.dart';
import 'scene_art.dart';

/// Rasterized art the painter needs; rebuilt when size, theme or level changes.
final class BoardImages {
  BoardImages({required this.backdrop, required this.pieces, required this.dpr});
  final ui.Image backdrop;
  final Map<TreePiece, ui.Image> pieces;
  final double dpr;

  void dispose() {
    backdrop.dispose();
    for (final p in pieces.values) {
      p.dispose();
    }
  }
}

/// Paints the whole board every frame from cached images and sprite poses.
final class BoardPainter extends CustomPainter {
  BoardPainter({
    required this.scene,
    required this.images,
    required this.birds,
    required this.spec,
    required this.danger,
    required this.ghost,
    required this.ambient,
    required this.pillFill,
    required this.pillInk,
    this.bold = false,
    this.halo = const Color(0x662E8FE6),
    this.outfits = const {},
  }) : super(repaint: scene);

  final BoardScene scene;
  final BoardImages images;
  final Map<Species, BirdPainter> birds;
  final MotionSpec spec;
  final Color danger;
  final Color ghost;
  final AmbientParticles? ambient;
  final Color pillFill;
  final Color pillInk;
  final bool bold;

  /// Each species' equipped outfit (every robin wears the robin's outfit).
  final Map<Species, BirdOutfit> outfits;

  /// Reduce motion replaces the selection flutter with a lift + this halo.
  final Color halo;

  static final _eggs = EggPainter();
  static final Map<(int, int), TextPainter> _pillText = {};
  final _pose = PartPose();
  final _imagePaint = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = scene.layout;
    canvas.drawImageRect(
      images.backdrop,
      Rect.fromLTWH(0, 0, images.backdrop.width.toDouble(),
          images.backdrop.height.toDouble()),
      Offset.zero & size,
      _imagePaint,
    );
    for (final g in layout.branches) {
      _paintBranch(canvas, layout, g);
      if (g.capacity < Species.flockSize) _paintTwigPill(canvas, layout, g);
    }
    ambient?.paint(canvas, layout, size);
    for (final i in scene.ghostBranches) {
      _paintGhost(canvas, layout, i);
    }
    final unit = TreeMetrics.birdUnitScale * layout.scale;
    if (scene.reduceMotion) _paintHalos(canvas, layout);
    for (var b = 0; b < layout.branches.length; b++) {
      for (final sprite in scene.spritesOn(b)) {
        if (sprite.flight == null) _paintBird(canvas, layout, sprite, unit);
      }
    }
    for (final sprite in scene.perched) {
      if (sprite.flight != null) _paintBird(canvas, layout, sprite, unit);
    }
    for (final sprite in scene.departing) {
      _paintBird(canvas, layout, sprite, unit);
    }
    _paintParticles(canvas, layout);
  }

  void _paintBird(
      Canvas canvas, BoardLayout layout, BirdSprite sprite, double unit) {
    if (sprite.egg) {
      final t = scene.now - sprite.hatchStart;
      final hatching = !sprite.hatchStart.isNaN && t >= 0;
      _eggs.paint(
        canvas,
        layout.toScreen(sprite.position),
        layout.scale,
        sprite.species,
        bold: bold,
        wobbleDeg: hatching && !scene.reduceMotion
            ? 10 * math.sin(t / 420 * 3 * math.pi) * (1 - t / 600).clamp(0, 1)
            : 0,
        crack: hatching ? ((t - 250) / 200).clamp(0, 1).toDouble() : 0,
        opacity: sprite.fade,
      );
      return;
    }
    final painter = birds[sprite.species];
    if (painter == null) return;
    painter.paint(
      canvas,
      sprite.animator.poses,
      feet: layout.toScreen(sprite.position),
      unitScale: unit,
      facesLeft: sprite.facesLeft,
      opacity: sprite.fade,
      outfit: outfits[sprite.species],
    );
  }

  void _paintBranch(Canvas canvas, BoardLayout layout, BranchGeometry g) {
    final twig = g.capacity < Species.flockSize || g.isHelper;
    final piece = g.isLeft
        ? (twig ? TreePiece.twigLeft : TreePiece.branchLeft)
        : (twig ? TreePiece.twigRight : TreePiece.branchRight);
    final image = images.pieces[piece]!;
    final width = twig ? g.length + 20 : piece.size.width;
    final height = piece.size.height;
    final left = g.isLeft ? TreeMetrics.trunkX - width : TreeMetrics.trunkX;
    final top = g.perch.dy - TreeMetrics.perchLineInPiece;
    final dst = Rect.fromLTWH(left, top, width, height);

    final rejectT = scene.now - scene.branchFx[g.index].rejectStart;
    final rejecting = rejectT >= 0 && rejectT < 520;
    canvas.save();
    final pivot = layout.toScreen(g.perch);
    if (rejecting && !scene.reduceMotion) {
      final r = sampleUiClip(spec, 'branch-reject', 'branch', rejectT, into: _pose);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate((g.isLeft ? -r.rotation : r.rotation) * math.pi / 180);
      canvas.translate(-pivot.dx, -pivot.dy);
    }
    final screen = Rect.fromPoints(layout.toScreen(dst.topLeft),
        layout.toScreen(dst.bottomRight));
    final src = Rect.fromLTWH(
        0, 0, image.width.toDouble(), image.height.toDouble());
    canvas.drawImageRect(image, src, screen,
        g.isHelper ? (Paint()..color = const Color(0xD9000000)) : _imagePaint);
    if (g.isHelper) {
      canvas.drawPath(
        dashPath(
          Path()
            ..addRRect(RRect.fromRectAndRadius(
                screen.deflate(4 * layout.scale), Radius.circular(10 * layout.scale))),
          dash: 5 * layout.scale,
          gap: 4 * layout.scale,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.6 * layout.scale
          ..color = ghost,
      );
    }
    if (rejecting) {
      final tint =
          sampleUiClip(spec, 'branch-reject', 'branch-tint', rejectT, into: _pose);
      final a = tint.hasOpacity ? tint.opacity : 0.0;
      if (a > 0) {
        canvas.drawImageRect(
          image,
          src,
          screen,
          Paint()
            ..colorFilter = ColorFilter.mode(
                danger.withValues(alpha: a), BlendMode.srcATop),
        );
      }
    }
    canvas.restore();
  }

  void _paintHalos(Canvas canvas, BoardLayout layout) {
    final paint = Paint()..color = halo;
    for (final sprite in scene.perched) {
      if (sprite.egg || !sprite.animator.isSelected) continue;
      final c = layout.toScreen(sprite.position + const Offset(0, -18));
      canvas.drawOval(
          Rect.fromCenter(
              center: c, width: 44 * layout.scale, height: 52 * layout.scale),
          paint);
    }
  }

  /// The capacity pill under a twig's tip (twig icon stitch + number).
  void _paintTwigPill(Canvas canvas, BoardLayout layout, BranchGeometry g) {
    final tip = layout.toScreen(g.slots.last + const Offset(0, 14));
    final s = layout.scale;
    final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: tip, width: 26 * s, height: 16 * s),
        Radius.circular(8 * s));
    canvas.drawRRect(rect.shift(Offset(0, 2 * s)),
        Paint()..color = pillInk.withValues(alpha: 0.25));
    canvas.drawRRect(rect, Paint()..color = pillFill);
    canvas.drawRRect(
      rect.deflate(2.2 * s),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * s
        ..color = pillInk.withValues(alpha: 0.45),
    );
    final key = (g.capacity, (s * 100).round());
    final text = _pillText.putIfAbsent(key, () => TextPainter(
          text: TextSpan(
            text: '${g.capacity}',
            style: TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w600,
                fontSize: 11 * s,
                color: pillInk),
          ),
          textDirection: TextDirection.ltr,
        )..layout());
    text.paint(canvas, tip - Offset(text.width / 2, text.height / 2));
  }

  void _paintGhost(Canvas canvas, BoardLayout layout, int branch) {
    final g = layout.branches[branch];
    final filled = scene.spritesOn(branch).length;
    if (filled >= g.slots.length) return;
    final center = layout.toScreen(g.slots[filled] - const Offset(0, 22));
    final r = 17 * layout.scale;
    final path = stitchPath(
      Size.square(2 * r),
      outerRadius: r,
      inset: 0,
      dash: 5 * layout.scale,
      gap: 4 * layout.scale,
    ).shift(center - Offset(r, r));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2 * layout.scale
        ..color = ghost,
    );
  }

  void _paintParticles(Canvas canvas, BoardLayout layout) {
    for (final p in scene.particles) {
      final t = scene.now - p.start;
      final palette = speciesPalettes[p.species.name]!;
      if (p.kind == 'feather') {
        final pose = sampleUiClip(spec, 'feathers-burst', 'feather', t,
            vars: p.vars, into: _pose);
        final a = pose.hasOpacity ? pose.opacity : 1.0;
        if (a <= 0) continue;
        final at = layout.toScreen(p.origin + Offset(pose.tx, pose.ty));
        final color = switch (p.tint) {
          0 => palette.main,
          1 => palette.light,
          _ => const Color(0xFFFFFFFF),
        };
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(pose.rotation * math.pi / 180);
        canvas.scale(pose.sx * layout.scale);
        canvas.drawPath(_feather, Paint()..color = color.withValues(alpha: a));
        canvas.restore();
      } else if (p.kind == 'wakeNote' && scene.reduceMotion) {
        if (t > 600) continue;
        final at = layout.toScreen(
            p.origin + Offset(p.vars['dx']!, p.vars['dy']! - 10));
        final a = t < 120 ? t / 120 : (600 - t) / 480;
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.scale(layout.scale);
        canvas.drawPath(_note,
            Paint()..color = palette.shade.withValues(alpha: a.clamp(0, 1)));
        canvas.restore();
      } else if (p.kind == 'wakeNote') {
        final k = (t / 900).clamp(0.0, 1.0);
        if (t > 1000) continue;
        final eased = Curves.easeInOut.transform(k);
        final dx = p.vars['dx']!, dy = p.vars['dy']!;
        final lift = math.sin(k * math.pi) * -30;
        final at = layout.toScreen(p.origin + Offset(dx * eased, dy * eased + lift));
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.scale(layout.scale * (0.8 + 0.3 * math.sin(k * math.pi)));
        canvas.drawPath(_note,
            Paint()..color = palette.shade.withValues(alpha: 1 - k * 0.6));
        canvas.restore();
      } else if (p.kind == 'note') {
        final pose = sampleUiClip(spec, 'note-float', 'note', t,
            vars: p.vars, into: _pose);
        final a = pose.hasOpacity ? pose.opacity : 1.0;
        if (a <= 0) continue;
        final at = layout.toScreen(p.origin + Offset(pose.tx, pose.ty));
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(pose.rotation * math.pi / 180);
        canvas.scale(pose.sx * layout.scale);
        canvas.drawPath(_note, Paint()..color = palette.shade.withValues(alpha: a));
        canvas.restore();
      }
    }
  }

  static final Path _feather = Path()
    ..moveTo(0, -8)
    ..quadraticBezierTo(5, -2, 0, 8)
    ..quadraticBezierTo(-5, -2, 0, -8)
    ..close();

  static final Path _note = Path()
    ..addOval(Rect.fromCircle(center: const Offset(-2, 5), radius: 3.6))
    ..addRect(const Rect.fromLTWH(0.8, -9, 1.8, 14))
    ..addRect(const Rect.fromLTWH(0.8, -9, 6, 2.2));

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.images != images ||
      old.birds != birds ||
      old.scene != scene ||
      old.outfits != outfits;
}
