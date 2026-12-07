import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/model/level.dart';
import 'board_layout.dart';

enum TreePiece {
  branchLeft('branch-left', Size(190, 60)),
  branchRight('branch-right', Size(190, 60)),
  twigLeft('twig-left', Size(140, 50)),
  twigRight('twig-right', Size(140, 50));

  const TreePiece(this.file, this.size);
  final String file;
  final Size size;
}

/// Vector art for one biome + time of day, rasterized on demand so frames
/// only ever draw images.
final class SceneArt {
  SceneArt._(this.biome, this.night, this._layers, this._trunk, this._pieces);

  final Biome biome;
  final bool night;
  final List<PictureInfo> _layers;
  final PictureInfo _trunk;
  final Map<TreePiece, PictureInfo> _pieces;

  static Future<SceneArt> load(Biome biome, {required bool night,
      AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    final dir = 'assets/backgrounds/${biome.name}/${night ? 'night' : 'day'}';
    Future<PictureInfo> picture(String path) async =>
        vg.loadPicture(SvgStringLoader(await assets.loadString(path)), null);
    final layerFiles = ['0-sky', '1-far', '2-mid', '3-near', if (night) '4-glow'];
    return SceneArt._(
      biome,
      night,
      [for (final f in layerFiles) await picture('$dir/$f.svg')],
      await picture('$dir/tree/trunk.svg'),
      {for (final p in TreePiece.values) p: await picture('$dir/tree/${p.file}.svg')},
    );
  }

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

    // The canopy keeps its size; only the plain shaft below it shortens with the tree.
    const canopyEnd = 96.0;
    const trunkTop = 10.0;
    final art = _trunk.size;
    final squash = (layout.trunkBottom - trunkTop - canopyEnd) / (art.height - canopyEnd);
    final top = layout.toScreen(const Offset(TreeMetrics.trunkX - 70, trunkTop));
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
    canvas.clipRect(Rect.fromLTWH(0, canopyEnd, art.width, art.height - canopyEnd));
    canvas.drawPicture(_trunk.picture);
    canvas.restore();
    return recorder
        .endRecording()
        .toImage((size.width * dpr).ceil(), (size.height * dpr).ceil());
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
