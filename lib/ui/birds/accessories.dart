import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cosmetics/catalog.dart';
import '../../engine/model/species.dart';
import '../motion/bird_animator.dart';
import 'accessory_atlas.dart';
import 'rig.dart';

/// Per-species nudges so accessories sit beside or behind silhouette markers
/// (cardinal crest, owl ear tufts, every tail), never over them.
final class _Adjust {
  const _Adjust({this.dx = 0, this.dy = 0, this.scale = 1, this.behind = false});
  final double dx;
  final double dy;
  final double scale;

  /// Draw before the crest (behind it and behind the head).
  final bool behind;
}

const _hatAdjust = <Species, Map<AccessoryShape, _Adjust>>{
  Species.cardinal: {
    AccessoryShape.beanie: _Adjust(behind: true, dy: -2),
    AccessoryShape.flowerCrown: _Adjust(behind: true, dy: -2),
    AccessoryShape.partyHat: _Adjust(behind: true, dx: -6, dy: 2),
    AccessoryShape.sunHat: _Adjust(behind: true, dy: -2),
    AccessoryShape.bow: _Adjust(dx: 4, dy: 6),
  },
  Species.owl: {
    AccessoryShape.beanie: _Adjust(scale: 0.64, dy: 8),
    AccessoryShape.flowerCrown: _Adjust(scale: 0.8, dy: 6),
    AccessoryShape.partyHat: _Adjust(scale: 0.7, dy: 8),
    AccessoryShape.sunHat: _Adjust(scale: 0.72, dy: 7),
    AccessoryShape.bow: _Adjust(scale: 0.9, dx: 3, dy: 8),
  },
};

const _neckAdjust = <Species, _Adjust>{};

/// Where one accessory goes on one species, in design units.
final class AccessoryPlacement {
  const AccessoryPlacement({
    required this.parent,
    required this.rect,
    required this.beforePart,
  });

  /// The node whose transform the accessory follows.
  final BirdPart parent;

  /// Destination rect in design units (origin between the feet).
  final Rect rect;

  /// Drawn just before this part, or after every part when null.
  final String? beforePart;
}

/// Socket scales per species ('hat', 'neck') from rig.json.
final Map<Species, Map<String, double>> _socketScales = {};

Future<Map<String, double>> _scalesFor(Species species, [AssetBundle? bundle]) async {
  final cached = _socketScales[species];
  if (cached != null) return cached;
  final json = jsonDecode(await (bundle ?? rootBundle)
      .loadString('assets/birds/${species.name}/rig.json')) as Map<String, dynamic>;
  final sockets = json['sockets'] as Map<String, dynamic>;
  return _socketScales[species] = {
    for (final e in sockets.entries)
      e.key: ((e.value as Map<String, dynamic>)['scale'] as num? ?? 1).toDouble(),
  };
}

AccessoryPlacement placementFor(Rig rig, CosmeticItem item, AccessoryImage image,
    Map<String, double> socketScales) {
  final species = rig.species;
  final hat = item.slot == AccessorySlot.hat;
  final socket = rig.sockets[hat ? 'hat' : 'neck']!;
  final adjust = hat
      ? (_hatAdjust[species]?[item.shape] ?? const _Adjust())
      : (_neckAdjust[species] ?? const _Adjust());
  final scale = (socketScales[hat ? 'hat' : 'neck'] ?? 1) * adjust.scale;
  final origin = socket + Offset(adjust.dx, adjust.dy);
  final r = image.rect;
  return AccessoryPlacement(
    parent: hat ? BirdPart.head : BirdPart.bodyWrap,
    rect: Rect.fromLTWH(origin.dx + r.left * scale, origin.dy + r.top * scale,
        r.width * scale, r.height * scale),
    beforePart: hat ? (adjust.behind ? 'crest-slot' : null) : 'wing',
  );
}

/// A species' outfit, ready to draw: images plus placements.
final class BirdOutfit {
  const BirdOutfit(this.pieces);
  final List<(AccessoryImage, AccessoryPlacement)> pieces;
  static const empty = BirdOutfit([]);
  bool get isEmpty => pieces.isEmpty;
}

Future<BirdOutfit> buildOutfit(
  Rig rig,
  Iterable<CosmeticItem> items, {
  required double pixelsPerUnit,
  bool bold = false,
}) async {
  final scales = await _scalesFor(rig.species);
  final pieces = <(AccessoryImage, AccessoryPlacement)>[];
  for (final item in items) {
    final image =
        await AccessoryAtlas.load(item, pixelsPerUnit: pixelsPerUnit, bold: bold);
    pieces.add((image, placementFor(rig, item, image, scales)));
  }
  return BirdOutfit(pieces);
}

/// Outfit images for a species by item ids (stable key), resolution and Bold.
typedef OutfitKey = ({
  Species species,
  String items,
  double pixelsPerUnit,
  bool bold,
  Rig rig,
});

final outfitProvider =
    FutureProvider.family<BirdOutfit, OutfitKey>((ref, key) async {
  if (key.items.isEmpty) return BirdOutfit.empty;
  final items = [
    for (final id in key.items.split(','))
      ?cosmeticById(id),
  ];
  return buildOutfit(key.rig, items,
      pixelsPerUnit: key.pixelsPerUnit, bold: key.bold);
});

/// Stable key text for a set of items (sorted ids).
String outfitItemsKey(Iterable<CosmeticItem> items) =>
    (items.map((i) => i.id).toList()..sort()).join(',');
