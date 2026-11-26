import '../../../data/cosmetics/catalog.dart';
import '../../../l10n/generated/app_localizations.dart';

String shapeName(AppLocalizations l, AccessoryShape s) => switch (s) {
      AccessoryShape.beanie => l.wardrobeShapeBeanie,
      AccessoryShape.flowerCrown => l.wardrobeShapeFlowerCrown,
      AccessoryShape.partyHat => l.wardrobeShapePartyHat,
      AccessoryShape.sunHat => l.wardrobeShapeSunHat,
      AccessoryShape.bow => l.wardrobeShapeBow,
      AccessoryShape.scarf => l.wardrobeShapeScarf,
    };

String? _variant(AppLocalizations l, CosmeticItem item) => switch (item.pattern) {
      Pattern.dots => l.wardrobePatternDots,
      Pattern.stripes => l.wardrobePatternStripes,
      Pattern.patchwork => l.wardrobePatternPatchwork,
      Pattern.plaid => l.wardrobePatternPlaid,
      Pattern.none => switch (item.colorway) {
          Colorway.classic => null,
          Colorway.meadow => l.wardrobeColorwayMeadow,
          Colorway.blossom => l.wardrobeColorwayBlossom,
          Colorway.autumn => l.wardrobeColorwayAutumn,
          Colorway.night => l.wardrobeColorwayNight,
        },
    };

/// The designed names of the classic items.
String classicName(AppLocalizations l, AccessoryShape s) => switch (s) {
      AccessoryShape.beanie => l.wardrobeClassicBeanie,
      AccessoryShape.flowerCrown => l.wardrobeClassicFlowerCrown,
      AccessoryShape.partyHat => l.wardrobeClassicPartyHat,
      AccessoryShape.sunHat => l.wardrobeClassicSunHat,
      AccessoryShape.bow => l.wardrobeClassicBow,
      AccessoryShape.scarf => l.wardrobeClassicScarf,
    };

/// "Night beanie", "Plaid scarf", or the designed name for classic items.
String itemName(AppLocalizations l, CosmeticItem item) {
  final variant = _variant(l, item);
  return variant == null
      ? classicName(l, item.shape)
      : l.wardrobeItemName(variant, shapeName(l, item.shape));
}

String packName(AppLocalizations l, OutfitPack p) => switch (p) {
      OutfitPack.knits => l.wardrobePackKnits,
      OutfitPack.blooms => l.wardrobePackBlooms,
      OutfitPack.party => l.wardrobePackParty,
    };
