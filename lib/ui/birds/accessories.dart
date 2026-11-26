import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cosmetics/catalog.dart';
import '../../engine/model/species.dart';
import '../motion/bird_animator.dart';
import 'accessory_atlas.dart';
import 'rig.dart';

/// Per-species nudges so accessories sit beside or behind silhouette markers
/// (cardinal crest, owl ear tufts, robin's curl, every tail), never over them.
final class _Adjust {
  const _Adjust({this.scale = 1, this.anchor, this.rotation = 0, this.cutOut});
  final double scale;

  /// A part to cut out of the item so that marker stays in front of it.
  final String? cutOut;

  /// When set, the item's bottom-center lands here (design units).
  final Offset? anchor;

  /// Tilt in degrees (clockwise = forward, toward the beak) about the
  /// item's bottom-center.
  final double rotation;
}

const _hatAdjust = <Species, Map<AccessoryShape, _Adjust>>{
  // On the brow, forward of the crest, tilted forward so the crest stays clear.
  Species.cardinal: {
    AccessoryShape.beanie: _Adjust(scale: 0.62, anchor: Offset(30, -66), rotation: 32),
    AccessoryShape.flowerCrown:
        _Adjust(scale: 0.62, anchor: Offset(30, -66), rotation: 30),
    AccessoryShape.partyHat:
        _Adjust(scale: 0.62, anchor: Offset(31, -66), rotation: 34),
    AccessoryShape.sunHat: _Adjust(scale: 0.5, anchor: Offset(32, -65), rotation: 30),
    AccessoryShape.bow: _Adjust(scale: 0.9, anchor: Offset(31, -62), rotation: 20),
  },
  // On the crown above the eyes; the ear tufts are cut out of the hat so they
  // read as in front of it.
  Species.owl: {
    AccessoryShape.beanie:
        _Adjust(scale: 0.72, anchor: Offset(4, -73), cutOut: 'crest-slot'),
    AccessoryShape.flowerCrown:
        _Adjust(scale: 0.72, anchor: Offset(4, -73), cutOut: 'crest-slot'),
    AccessoryShape.partyHat:
        _Adjust(scale: 0.72, anchor: Offset(4, -74), cutOut: 'crest-slot'),
    AccessoryShape.sunHat:
        _Adjust(scale: 0.66, anchor: Offset(4, -73), cutOut: 'crest-slot'),
    AccessoryShape.bow:
        _Adjust(scale: 0.85, anchor: Offset(14, -75), cutOut: 'crest-slot'),
  },
  // Forward of the head curl, tilted a little toward the beak.
  Species.robin: {
    AccessoryShape.beanie: _Adjust(scale: 0.84, anchor: Offset(19, -60), rotation: 18),
    AccessoryShape.flowerCrown:
        _Adjust(scale: 0.84, anchor: Offset(18, -61), rotation: 16),
  },
  // Clear of the eyes.
  Species.finch: {
    AccessoryShape.bow: _Adjust(scale: 0.8, anchor: Offset(20, -58)),
  },
  Species.bluebird: {
    AccessoryShape.sunHat: _Adjust(anchor: Offset(12, -63)),
  },
};

const _neckAdjust = <Species, _Adjust>{};

/// Where one accessory goes on one species, in design units.
final class AccessoryPlacement {
  const AccessoryPlacement({
    required this.parent,
    required this.rect,
    required this.beforePart,
    this.rotation = 0,
    this.cutOut,
  });

  /// The node whose transform the accessory follows.
  final BirdPart parent;

  /// Destination rect in design units (origin between the feet).
  final Rect rect;

  /// Drawn just before this part, or after every part when null.
  final String? beforePart;

  /// Degrees about [pivot] (the rect's bottom-center).
  final double rotation;

  /// A rig part removed from the item's pixels (it stays visible over the item).
  final String? cutOut;
  Offset get pivot => rect.bottomCenter;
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
  final hat = item.slot == AccessorySlot.head;
  final socket = rig.sockets[hat ? 'hat' : 'neck']!;
  final adjust = hat
      ? (_hatAdjust[species]?[item.shape] ?? const _Adjust())
      : (_neckAdjust[species] ?? const _Adjust());
  final scale = (socketScales[hat ? 'hat' : 'neck'] ?? 1) * adjust.scale;
  final r = image.rect;
  var rect = Rect.fromLTWH(socket.dx + r.left * scale, socket.dy + r.top * scale,
      r.width * scale, r.height * scale);
  final anchor = adjust.anchor;
  if (anchor != null) rect = rect.shift(anchor - rect.bottomCenter);
  return AccessoryPlacement(
    parent: hat ? BirdPart.head : BirdPart.bodyWrap,
    rect: rect,
    beforePart: hat ? null : 'wing',
    rotation: adjust.rotation,
    cutOut: adjust.cutOut,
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
