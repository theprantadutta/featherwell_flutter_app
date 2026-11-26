import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../motion/bird_animator.dart';
import '../motion/motion_spec.dart';
import 'accessories.dart';
import 'accessory_atlas.dart';
import 'bird_atlas.dart';
import 'rig.dart';

/// Draws one rigged bird from an atlas and a set of part poses, using only
/// transforms. One canvas transform + one drawImageRect per visible part.
final class BirdPainter {
  BirdPainter(this.atlas) : _rig = atlas.rig {
    for (final part in BirdPart.values) {
      final node = _rig.nodes[part.specName];
      _parentIndex[part.index] = node == null || node.parent == 'root'
          ? (part == BirdPart.root ? -1 : BirdPart.root.index)
          : BirdPart.bySpecName[node.parent]!.index;
      _pivotX[part.index] = node?.pivot.dx ?? 0;
      _pivotY[part.index] = node?.pivot.dy ?? 0;
    }
    for (final node in _rig.artInZOrder) {
      final part = BirdPart.bySpecName[node.name];
      if (part != null) _drawOrder.add((part, node, atlas.parts[node.name]!));
    }
  }

  final BirdAtlas atlas;
  final Rig _rig;
  final _parentIndex = List<int>.filled(BirdPart.values.length, -1);
  final _pivotX = Float64List(BirdPart.values.length);
  final _pivotY = Float64List(BirdPart.values.length);
  final _drawOrder = <(BirdPart, RigNode, AtlasPart)>[];
  final _world = Float64List(BirdPart.values.length * 6);
  final _done = List<bool>.filled(BirdPart.values.length, false);
  final _matrix = Float64List(16);
  final _paint = Paint()..filterQuality = FilterQuality.medium;
  final _cutPaint = Paint()
    ..filterQuality = FilterQuality.medium
    ..blendMode = BlendMode.dstOut;

  /// [feet] is the origin in canvas px; [unitScale] is px per design unit.
  void paint(
    Canvas canvas,
    List<PartPose> poses, {
    required Offset feet,
    required double unitScale,
    bool facesLeft = false,
    double opacity = 1,
    BirdOutfit? outfit,
  }) {
    final root = poses[BirdPart.root.index];
    final rootOpacity = root.hasOpacity ? root.opacity : 1.0;
    final alpha = opacity * rootOpacity;
    if (alpha <= 0) return;
    for (var i = 0; i < _done.length; i++) {
      _done[i] = false;
    }
    final sx = facesLeft ? -unitScale : unitScale;
    _setBase(sx, unitScale, feet.dx, feet.dy);

    final pieces = outfit == null || outfit.isEmpty ? null : outfit.pieces;
    for (final (part, node, atlasPart) in _drawOrder) {
      if (pieces != null) {
        for (final piece in pieces) {
          if (piece.$2.beforePart == part.specName) {
            _drawPiece(canvas, piece, poses, alpha);
          }
        }
      }
      final pose = poses[part.index];
      final partOpacity = pose.hasOpacity ? pose.opacity : node.opacity;
      final a = alpha * partOpacity;
      if (a <= 0.001) continue;
      final w = _resolve(part.index, poses) * 6;
      _matrix
        ..[0] = _world[w]
        ..[1] = _world[w + 1]
        ..[4] = _world[w + 2]
        ..[5] = _world[w + 3]
        ..[12] = _world[w + 4]
        ..[13] = _world[w + 5]
        ..[10] = 1
        ..[15] = 1;
      _paint.color = Color.fromRGBO(0, 0, 0, a.clamp(0, 1));
      canvas.save();
      canvas.transform(_matrix);
      canvas.drawImageRect(
          atlas.image, atlasPart.source, atlasPart.destination, _paint);
      canvas.restore();
    }
    if (pieces != null) {
      for (final piece in pieces) {
        if (piece.$2.beforePart == null) _drawPiece(canvas, piece, poses, alpha);
      }
    }
  }

  /// An accessory follows its parent node's transform (head or body-wrap).
  void _drawPiece(Canvas canvas, (AccessoryImage, AccessoryPlacement) piece,
      List<PartPose> poses, double alpha) {
    final (image, placement) = piece;
    final w = _resolve(placement.parent.index, poses) * 6;
    _matrix
      ..[0] = _world[w]
      ..[1] = _world[w + 1]
      ..[4] = _world[w + 2]
      ..[5] = _world[w + 3]
      ..[12] = _world[w + 4]
      ..[13] = _world[w + 5]
      ..[10] = 1
      ..[15] = 1;
    _paint.color = Color.fromRGBO(0, 0, 0, alpha.clamp(0, 1));
    canvas.save();
    canvas.transform(_matrix);
    final cut = placement.cutOut == null ? null : atlas.parts[placement.cutOut];
    if (cut != null) {
      canvas.saveLayer(placement.rect.inflate(placement.rect.longestSide * 0.3), Paint());
    }
    final rotated = placement.rotation != 0;
    if (rotated) {
      final p = placement.pivot;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(placement.rotation * math.pi / 180);
      canvas.translate(-p.dx, -p.dy);
    }
    canvas.drawImageRect(image.image, image.source, placement.rect, _paint);
    if (rotated) canvas.restore();
    if (cut != null) {
      // The cut-out part shares the hat's head space (head-back copies head).
      canvas.drawImageRect(atlas.image, cut.source, cut.destination, _cutPaint);
      canvas.restore();
    }
    canvas.restore();
  }

  late double _ba, _bd, _be, _bf;

  void _setBase(double a, double d, double e, double f) {
    _ba = a;
    _bd = d;
    _be = e;
    _bf = f;
  }

  /// Computes the world affine of [index] (parents first) and returns it.
  int _resolve(int index, List<PartPose> poses) {
    if (_done[index]) return index;
    final parent = _parentIndex[index];
    double pa, pb, pc, pd, pe, pf;
    if (parent < 0) {
      pa = _ba;
      pb = 0;
      pc = 0;
      pd = _bd;
      pe = _be;
      pf = _bf;
    } else {
      final p = _resolve(parent, poses) * 6;
      pa = _world[p];
      pb = _world[p + 1];
      pc = _world[p + 2];
      pd = _world[p + 3];
      pe = _world[p + 4];
      pf = _world[p + 5];
    }
    final source = index == BirdPart.headBack.index ? BirdPart.head.index : index;
    final pose = poses[source];
    final px = _pivotX[index], py = _pivotY[index];
    final rad = pose.rotation * math.pi / 180;
    final cos = math.cos(rad), sin = math.sin(rad);
    final la = cos * pose.sx, lb = sin * pose.sx;
    final lc = -sin * pose.sy, ld = cos * pose.sy;
    final le = px + pose.tx - (la * px + lc * py);
    final lf = py + pose.ty - (lb * px + ld * py);
    final o = index * 6;
    _world[o] = pa * la + pc * lb;
    _world[o + 1] = pb * la + pd * lb;
    _world[o + 2] = pa * lc + pc * ld;
    _world[o + 3] = pb * lc + pd * ld;
    _world[o + 4] = pa * le + pc * lf + pe;
    _world[o + 5] = pb * le + pd * lf + pf;
    _done[index] = true;
    return index;
  }
}
