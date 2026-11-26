/// Accessory shapes from the design package (birds/accessories/*.svg).
enum AccessoryShape {
  beanie('beanie', AccessorySlot.head),
  flowerCrown('flower-crown', AccessorySlot.head),
  partyHat('party-hat', AccessorySlot.head),
  sunHat('sun-hat', AccessorySlot.head),
  bow('bow', AccessorySlot.head),
  scarf('scarf', AccessorySlot.neck);

  const AccessoryShape(this.file, this.slot);
  final String file;
  final AccessorySlot slot;
}

/// A bird wears at most one item per slot.
enum AccessorySlot { head, neck }

/// Palette swaps: the designed colors, or a biome colorway.
enum Colorway { classic, meadow, blossom, autumn, night }

/// Stitched pattern overlays (pack-exclusive).
enum Pattern { none, dots, stripes, patchwork, plaid }

/// IAP products that unlock pack-exclusive items.
enum OutfitPack { knits, blooms, party }

final class CosmeticItem {
  const CosmeticItem({
    required this.id,
    required this.shape,
    this.colorway = Colorway.classic,
    this.pattern = Pattern.none,
    this.price,
    this.pack,
  }) : assert((price == null) != (pack == null), 'feathers XOR pack');

  final String id;
  final AccessoryShape shape;
  final Colorway colorway;
  final Pattern pattern;

  /// Feather price, or null when only a pack unlocks it.
  final int? price;
  final OutfitPack? pack;

  AccessorySlot get slot => shape.slot;
}

const _featherPrices = {
  Colorway.classic: 100,
  Colorway.meadow: 120,
  Colorway.blossom: 140,
  Colorway.autumn: 160,
  Colorway.night: 200,
};

/// v1 catalog: 6 shapes × 5 colorways for feathers (30 items, 100–200), plus
/// 5 pattern variants per outfit pack. Owned once, worn by any species.
final List<CosmeticItem> cosmeticCatalog = [
  for (final shape in AccessoryShape.values)
    for (final colorway in Colorway.values)
      CosmeticItem(
        id: '${shape.file}-${colorway.name}',
        shape: shape,
        colorway: colorway,
        price: _featherPrices[colorway],
      ),
  ..._pack(OutfitPack.knits, [
    (AccessoryShape.beanie, Pattern.stripes),
    (AccessoryShape.beanie, Pattern.plaid),
    (AccessoryShape.beanie, Pattern.patchwork),
    (AccessoryShape.scarf, Pattern.stripes),
    (AccessoryShape.scarf, Pattern.plaid),
  ]),
  ..._pack(OutfitPack.blooms, [
    (AccessoryShape.flowerCrown, Pattern.dots),
    (AccessoryShape.flowerCrown, Pattern.patchwork),
    (AccessoryShape.flowerCrown, Pattern.stripes),
    (AccessoryShape.bow, Pattern.dots),
    (AccessoryShape.bow, Pattern.plaid),
  ]),
  ..._pack(OutfitPack.party, [
    (AccessoryShape.partyHat, Pattern.dots),
    (AccessoryShape.partyHat, Pattern.stripes),
    (AccessoryShape.partyHat, Pattern.plaid),
    (AccessoryShape.partyHat, Pattern.patchwork),
    (AccessoryShape.sunHat, Pattern.dots),
  ]),
];

List<CosmeticItem> _pack(
        OutfitPack pack, List<(AccessoryShape, Pattern)> items) =>
    [
      for (final (shape, pattern) in items)
        CosmeticItem(
          id: '${shape.file}-${pattern.name}-${pack.name}',
          shape: shape,
          pattern: pattern,
          pack: pack,
        ),
    ];

CosmeticItem? cosmeticById(String id) {
  for (final item in cosmeticCatalog) {
    if (item.id == id) return item;
  }
  return null;
}
