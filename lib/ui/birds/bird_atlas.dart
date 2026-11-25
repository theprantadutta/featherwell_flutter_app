import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/model/species.dart';
import 'rig.dart';

/// Bold silhouettes: rims become 4 u of this color (design system).
const boldRimColor = Color(0xFF2B1C24);

/// The design rim is about 2.6 u; Bold silhouettes grows it to 4 u.
const _boldExtraUnits = 1.4;

/// Only the outer silhouette grows; eyes and beak keep their shape.
const _silhouetteParts = {'feet', 'tail', 'crest-slot', 'body', 'wing', 'head'};

/// One species' parts rasterized into a single image, with each part's source
/// rect in the image and its destination rect in design units.
final class BirdAtlas {
  BirdAtlas._(this.rig, this.image, this.parts, this.pixelsPerUnit);

  final Rig rig;
  final ui.Image image;
  final Map<String, AtlasPart> parts;
  final double pixelsPerUnit;

  void dispose() => image.dispose();

  static Future<BirdAtlas> build(
    Species species, {
    required double pixelsPerUnit,
    bool bold = false,
    AssetBundle? bundle,
  }) async {
    final assets = bundle ?? rootBundle;
    final base = 'assets/birds/${species.name}';
    final rig = Rig.parse(species, await assets.loadString('$base/rig.json'));
    final mapper = bold ? _RimMapper(rig.rimColor) : null;
    final padUnits = bold ? _boldExtraUnits + 1 : 1.0;

    final pictures = <RigNode, PictureInfo>{};
    for (final node in rig.artInZOrder) {
      final svg = await assets.loadString('$base/${node.file}');
      pictures[node] = await vg.loadPicture(
        SvgStringLoader(svg, colorMapper: mapper),
        null,
      );
    }

    final placements = _pack(rig.artInZOrder, pixelsPerUnit, padUnits);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final parts = <String, AtlasPart>{};
    for (final node in rig.artInZOrder) {
      final slot = placements[node]!;
      final info = pictures[node]!;
      final pad = padUnits * pixelsPerUnit;
      canvas.save();
      canvas.translate(slot.left + pad, slot.top + pad);
      canvas.scale(
        node.size.width * pixelsPerUnit / info.size.width,
        node.size.height * pixelsPerUnit / info.size.height,
      );
      if (bold && _silhouetteParts.contains(node.name)) {
        final r = _boldExtraUnits * info.size.width / node.size.width;
        canvas.saveLayer(
          null,
          Paint()
            ..imageFilter = ui.ImageFilter.dilate(radiusX: r, radiusY: r)
            ..colorFilter =
                const ColorFilter.mode(boldRimColor, BlendMode.srcIn),
        );
        canvas.drawPicture(info.picture);
        canvas.restore();
      }
      canvas.drawPicture(info.picture);
      canvas.restore();
      info.picture.dispose();
      parts[node.name] = AtlasPart(
        source: slot,
        destination: Rect.fromLTWH(
          node.offset.dx - padUnits,
          node.offset.dy - padUnits,
          node.size.width + 2 * padUnits,
          node.size.height + 2 * padUnits,
        ),
      );
    }
    final width = placements.values.map((r) => r.right).fold(1.0, math.max);
    final height = placements.values.map((r) => r.bottom).fold(1.0, math.max);
    final image = await recorder
        .endRecording()
        .toImage(width.ceil(), height.ceil());
    return BirdAtlas._(rig, image, parts, pixelsPerUnit);
  }
}

final class AtlasPart {
  const AtlasPart({required this.source, required this.destination});
  final Rect source;
  final Rect destination;
}

/// Shelf packing, tallest first, into rows at most 1024 px wide.
Map<RigNode, Rect> _pack(List<RigNode> nodes, double ppu, double padUnits) {
  const maxWidth = 1024.0;
  final sorted = [...nodes]
    ..sort((a, b) => b.size.height.compareTo(a.size.height));
  final out = <RigNode, Rect>{};
  var x = 0.0, y = 0.0, rowHeight = 0.0;
  for (final n in sorted) {
    final w = ((n.size.width + 2 * padUnits) * ppu).ceilToDouble() + 2;
    final h = ((n.size.height + 2 * padUnits) * ppu).ceilToDouble() + 2;
    if (x + w > maxWidth) {
      x = 0;
      y += rowHeight;
      rowHeight = 0;
    }
    out[n] = Rect.fromLTWH(x + 1, y + 1, w - 2, h - 2);
    x += w;
    rowHeight = math.max(rowHeight, h);
  }
  return out;
}

final class _RimMapper extends ColorMapper {
  const _RimMapper(this.rim);
  final Color rim;

  @override
  Color substitute(
      String? id, String elementName, String attributeName, Color color) {
    return color.toARGB32() == rim.toARGB32() ? boldRimColor : color;
  }
}
