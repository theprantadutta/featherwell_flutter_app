import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics/catalog.dart';

/// What the store screen can ask for. Real purchases arrive in Phase 8; until
/// then every action reports that it isn't available yet.
abstract interface class PurchaseActions {
  bool get available;
  Future<void> buyRemoveAds();
  Future<void> buyPack(OutfitPack pack);
  Future<void> buyBundle();
  Future<void> restore();
}

final class UnavailablePurchases implements PurchaseActions {
  const UnavailablePurchases();
  @override
  bool get available => false;
  @override
  Future<void> buyRemoveAds() async {}
  @override
  Future<void> buyPack(OutfitPack pack) async {}
  @override
  Future<void> buyBundle() async {}
  @override
  Future<void> restore() async {}
}

/// Display prices until the store reports localized ones.
abstract final class DisplayPrices {
  static const removeAds = r'$1.99';
  static const pack = r'$0.99';
  static const bundle = r'$2.99';
  static const bundleSaves = r'$1.97';
}

final purchaseActionsProvider =
    Provider<PurchaseActions>((ref) => const UnavailablePurchases());

/// Remove Ads entitlement; real purchases replace this in Phase 8.
final removeAdsProvider = Provider<bool>((ref) => false);
