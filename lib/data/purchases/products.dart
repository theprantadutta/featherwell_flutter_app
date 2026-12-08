import '../cosmetics/catalog.dart';

/// Store product IDs. Play uses them as is; App Store Connect prefixes them with `com.pranta.featherwell.`
/// (product IDs are unique per Apple developer account), mapped in `InappBillingClient`.
/// All are non-consumable one-time purchases; each one is an entitlement.
abstract final class ProductIds {
  static const removeAds = 'remove_ads';
  static const packKnits = 'pack_knits';
  static const packBlooms = 'pack_blooms';
  static const packParty = 'pack_party';
  static const supporterBundle = 'supporter_bundle';

  static const all = [removeAds, packKnits, packBlooms, packParty, supporterBundle];

  /// Everything the bundle grants; restoring the bundle restores all four.
  static const bundleContents = {removeAds, packKnits, packBlooms, packParty};

  static String forPack(OutfitPack pack) => switch (pack) {
        OutfitPack.knits => packKnits,
        OutfitPack.blooms => packBlooms,
        OutfitPack.party => packParty,
      };
}

/// The entitlements a product grants; unknown IDs grant nothing.
Set<String> entitlementsFor(String productId) => switch (productId) {
      ProductIds.supporterBundle => ProductIds.bundleContents,
      ProductIds.removeAds ||
      ProductIds.packKnits ||
      ProductIds.packBlooms ||
      ProductIds.packParty =>
        {productId},
      _ => const {},
    };

/// The outfit pack an entitlement unlocks, if it is a pack.
OutfitPack? packForEntitlement(String entitlement) => switch (entitlement) {
      ProductIds.packKnits => OutfitPack.knits,
      ProductIds.packBlooms => OutfitPack.blooms,
      ProductIds.packParty => OutfitPack.party,
      _ => null,
    };

/// US prices shown until the store reports localized ones (or when offline).
const fallbackPrices = {
  ProductIds.removeAds: r'$1.99',
  ProductIds.packKnits: r'$0.99',
  ProductIds.packBlooms: r'$0.99',
  ProductIds.packParty: r'$0.99',
  ProductIds.supporterBundle: r'$2.99',
};

/// What the bundle saves against buying all four separately, in US dollars.
const fallbackBundleSaves = r'$1.97';
