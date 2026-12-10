import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/model/level.dart';
import '../../engine/model/phase.dart';
import '../theme/tokens.dart';
import 'board_layout.dart';

/// The scenery a board shows: its campaign phase, or the biome's middle phase for daily and showcase boards.
Phase scenePhase(int levelId, Biome biome) =>
    Phase.of(levelId) ??
    switch (biome) {
      Biome.meadow => Phase.fledgling,
      Biome.blossom => Phase.songbird,
      Biome.autumn => Phase.flockLeader,
    };

enum TreePiece {
  branchLeft('branch-left', Size(190, 60)),
  branchRight('branch-right', Size(190, 60)),
  twigLeft('twig-left', Size(140, 50)),
  twigRight('twig-right', Size(140, 50));

  const TreePiece(this.file, this.size);
  final String file;
  final Size size;
}

/// Vector art for one phase's scenery + time of day (tree from its biome),
/// rasterized on demand so frames only ever draw images.
final class SceneArt {
  SceneArt._(
    this.biome,
    this.night,
    this._layers,
    this._trunk,
    this._pieces, {
    this.phase,
  });

  final Biome biome;
  final bool night;
  final Phase? phase;
  final List<PictureInfo> _layers;
  final PictureInfo _trunk;
  final Map<TreePiece, PictureInfo> _pieces;

  static Future<SceneArt> load(
    Biome biome, {
    required bool night,
    Phase? phase,
    AssetBundle? bundle,
  }) async {
    final assets = bundle ?? rootBundle;
    final time = night ? 'night' : 'day';
    final dir = 'assets/backgrounds/${biome.name}/$time';
    // Phase scenery (tool/scenery/make_scenery.py) has a glow layer by day too: dew, sparkles, mist.
    final layerDir = phase == null
        ? dir
        : 'assets/backgrounds/phases/${phase.name}/$time';
    Future<PictureInfo> picture(String path) async =>
        vg.loadPicture(SvgStringLoader(await assets.loadString(path)), null);
    final layerFiles = [
      '0-sky',
      '1-far',
      '2-mid',
      '3-near',
      if (night || phase != null) '4-glow',
    ];
    return SceneArt._(
      biome,
      night,
      [for (final f in layerFiles) await picture('$layerDir/$f.svg')],
      await picture('$dir/tree/trunk.svg'),
      {
        for (final p in TreePiece.values)
          p: await picture('$dir/tree/${p.file}.svg'),
      },
      phase: phase,
    );
  }

  /// Tablets get a fuller canopy and scenery in the margins beside the board.
  static bool isWide(Size size) => size.shortestSide >= 600;

  /// Biome layers scaled to cover [size], with the trunk on top.
  Future<ui.Image> renderBackdrop(Size size, double dpr, BoardLayout layout) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(dpr);
    final cover = math.max(size.width / 390, size.height / 844);
    final left = (size.width - 390 * cover) / 2;
    for (var i = 0; i < _layers.length; i++) {
      // Sky top-anchored (keeps the sun/moon on wide screens), ground bottom-anchored.
      canvas.save();
      canvas.translate(left, i == 0 ? 0 : size.height - 844 * cover);
      canvas.scale(cover);
      canvas.drawPicture(_layers[i].picture);
      canvas.restore();
    }

    final wide = isWide(size);
    if (wide) _paintMargins(canvas, size, layout, cover);

    // The canopy keeps its size; only the plain shaft below it shortens with the tree.
    const canopyEnd = 96.0;
    const trunkTop = 10.0;
    final art = _trunk.size;
    final squash =
        (layout.trunkBottom - trunkTop - canopyEnd) / (art.height - canopyEnd);
    final top = layout.toScreen(
      const Offset(TreeMetrics.trunkX - 70, trunkTop),
    );
    canvas.save();
    canvas.translate(top.dx, top.dy);
    canvas.scale(layout.scale);
    canvas.clipRect(Rect.fromLTWH(0, 0, art.width, canopyEnd + 1));
    canvas.drawPicture(_trunk.picture);
    canvas.restore();
    canvas.save();
    canvas.translate(top.dx, top.dy + canopyEnd * layout.scale);
    canvas.scale(layout.scale, layout.scale * squash);
    canvas.translate(0, -canopyEnd);
    canvas.clipRect(
      Rect.fromLTWH(0, canopyEnd, art.width, art.height - canopyEnd),
    );
    canvas.drawPicture(_trunk.picture);
    canvas.restore();
    if (wide) _paintCanopy(canvas, layout);
    return recorder.endRecording().toImage(
      (size.width * dpr).ceil(),
      (size.height * dpr).ceil(),
    );
  }

  BiomePalette get _palette {
    final t = biomeTokens[biome.name]!;
    return night ? t.night : t.day;
  }

  // Felt leaf cluster: a soft disc with a stitched arc on its upper half.
  void _felt(Canvas canvas, Offset c, double r, Color fill, Color stitch) {
    canvas.drawCircle(c, r, Paint()..color = fill);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, r * 0.07)
      ..strokeCap = StrokeCap.round
      ..color = stitch.withValues(alpha: night ? 0.35 : 0.55);
    final inner = r * 0.8;
    const dashes = 9;
    for (var i = 0; i < dashes; i++) {
      final a0 = math.pi + i * math.pi / dashes;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: inner),
        a0,
        math.pi / dashes * 0.55,
        false,
        arc,
      );
    }
  }

  // Extra leaf clusters around the trunk's canopy (tablets): drawn after the trunk, around its edge.
  void _paintCanopy(Canvas canvas, BoardLayout layout) {
    final p = _palette;
    final s = layout.scale;
    final c = layout.toScreen(const Offset(TreeMetrics.trunkX, 58));
    final clusters = <(double, double, double, Color)>[
      (-62, 24, 26, p.leaf2),
      (62, 26, 26, p.leaf2),
      (-40, -6, 24, p.leaf),
      (42, -4, 24, p.leaf),
      (0, -30, 24, p.leaf),
    ];
    for (final (dx, dy, r, color) in clusters) {
      _felt(canvas, c + Offset(dx * s, dy * s), r * s, color, p.stitch);
    }
  }

  // Bushes, flowers and a distant tree in the side margins the board leaves on wide screens.
  void _paintMargins(
    Canvas canvas,
    Size size,
    BoardLayout layout,
    double cover,
  ) {
    final p = _palette;
    final boardLeft = layout.origin.dx;
    final boardRight = boardLeft + TreeMetrics.designWidth * layout.scale;
    final groundY = size.height - (844 - 700) * cover;
    final s = layout.scale;
    final rnd = math.Random(
      biome.index * 31 + (phase?.index ?? 0) * 7 + (night ? 1 : 0),
    );
    for (final (from, to) in [(0.0, boardLeft), (boardRight, size.width)]) {
      final width = to - from;
      if (width < 40) continue;
      final cx = from + width / 2;
      // A distant tree, then a bush in front of it, both standing on the near ground.
      final treeX = cx + (rnd.nextDouble() - 0.5) * width * 0.4;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(treeX, groundY - 26 * s),
            width: 8 * s,
            height: 52 * s,
          ),
          Radius.circular(3 * s),
        ),
        Paint()..color = p.trunk,
      );
      _felt(
        canvas,
        Offset(treeX - 14 * s, groundY - 58 * s),
        18 * s,
        p.leaf2,
        p.stitch,
      );
      _felt(
        canvas,
        Offset(treeX + 14 * s, groundY - 60 * s),
        18 * s,
        p.leaf2,
        p.stitch,
      );
      _felt(canvas, Offset(treeX, groundY - 76 * s), 22 * s, p.leaf, p.stitch);
      final bushX = cx + (rnd.nextDouble() - 0.5) * width * 0.5;
      _felt(
        canvas,
        Offset(bushX - 12 * s, groundY - 6 * s),
        14 * s,
        p.leaf2,
        p.stitch,
      );
      _felt(
        canvas,
        Offset(bushX + 10 * s, groundY - 8 * s),
        16 * s,
        p.leaf,
        p.stitch,
      );
      for (var i = 0; i < 5; i++) {
        final fx = from + rnd.nextDouble() * width;
        final fy = groundY + 10 * s + rnd.nextDouble() * 40 * s;
        final petal = Paint()
          ..color = (i.isEven ? p.accent : p.accent2).withValues(
            alpha: night ? 0.7 : 1,
          );
        for (var k = 0; k < 5; k++) {
          final a = k * 2 * math.pi / 5;
          canvas.drawCircle(
            Offset(fx + math.cos(a) * 3.2 * s, fy + math.sin(a) * 3.2 * s),
            2.5 * s,
            petal,
          );
        }
        canvas.drawCircle(
          Offset(fx, fy),
          1.7 * s,
          Paint()..color = const Color(0xFFFFF2B3),
        );
      }
    }
  }

  /// One tree piece at [pixelsPerUnit] (screen scale × dpr).
  Future<ui.Image> renderPiece(TreePiece piece, double pixelsPerUnit) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelsPerUnit);
    canvas.drawPicture(_pieces[piece]!.picture);
    return recorder.endRecording().toImage(
      (piece.size.width * pixelsPerUnit).ceil(),
      (piece.size.height * pixelsPerUnit).ceil(),
    );
  }

  void dispose() {
    for (final l in _layers) {
      l.picture.dispose();
    }
    _trunk.picture.dispose();
    for (final p in _pieces.values) {
      p.picture.dispose();
    }
  }
}
