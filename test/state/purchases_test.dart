import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/data/purchases/products.dart';
import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/services/purchases/billing_client.dart';
import 'package:featherwell_flutter_app/services/purchases/purchase_controller.dart';
import 'package:featherwell_flutter_app/services/purchases/receipt_verifier.dart';
import 'package:featherwell_flutter_app/state/account.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/purchases.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../services/purchases/fake_billing.dart';

(ProviderContainer, FakeBillingClient, MemoryAppStore) _container([
  AppSnapshot snapshot = const AppSnapshot(),
]) {
  final billing = FakeBillingClient();
  final store = MemoryAppStore(snapshot);
  final c = ProviderContainer(overrides: [
    appStoreProvider.overrideWithValue(store),
    billingClientProvider.overrideWithValue(billing),
    receiptVerifierProvider.overrideWithValue(const LocalReceiptVerifier()),
    analyticsProvider.overrideWithValue(RecordingAnalytics()),
  ]);
  addTearDown(c.dispose);
  return (c, billing, store);
}

Future<void> _drain() async {
  for (var i = 0; i < 3; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('a pack purchase unlocks its items in the wardrobe and persists', () async {
    final (c, billing, store) = _container();
    final controller = c.read(purchaseControllerProvider);
    await controller.start();
    billing.emit(paid(ProductIds.packKnits));
    await _drain();

    expect(c.read(entitlementsProvider), {ProductIds.packKnits});
    expect(c.read(wardrobeProvider).packs, {OutfitPack.knits});
    final knit = cosmeticCatalog.firstWhere((i) => i.pack == OutfitPack.knits);
    final bloom = cosmeticCatalog.firstWhere((i) => i.pack == OutfitPack.blooms);
    expect(c.read(wardrobeProvider).owns(knit), isTrue);
    expect(c.read(wardrobeProvider).owns(bloom), isFalse);
    expect(store.snapshot.entitlements, {ProductIds.packKnits});
    expect(store.snapshot.ownedPacks, {OutfitPack.knits});
    expect(store.receipts.single['product_id'], ProductIds.packKnits);
    expect(c.read(removeAdsProvider), isFalse);
  });

  test('the bundle turns on Remove Ads and every pack', () async {
    final (c, billing, _) = _container();
    await c.read(purchaseControllerProvider).start();
    billing.emit(paid(ProductIds.supporterBundle));
    await _drain();
    expect(c.read(removeAdsProvider), isTrue);
    expect(c.read(wardrobeProvider).packs, OutfitPack.values.toSet());
  });

  test('entitlements load from the store at launch', () {
    final (c, _, _) = _container(const AppSnapshot(entitlements: {ProductIds.removeAds}));
    expect(c.read(removeAdsProvider), isTrue);
  });

  test('Delete my data clears entitlements; Restore brings them back', () async {
    final (c, billing, store) = _container();
    final controller = c.read(purchaseControllerProvider);
    await controller.start();
    billing.emit(paid(ProductIds.supporterBundle));
    await _drain();
    billing.owned.add(paid(ProductIds.supporterBundle, acknowledged: true));

    await c.read(dataEraserProvider).eraseEverything();
    expect(c.read(entitlementsProvider), isEmpty);
    expect(c.read(wardrobeProvider).packs, isEmpty);
    expect(store.snapshot.entitlements, isEmpty);

    expect(await controller.restore(), RestoreResult.restored);
    expect(c.read(entitlementsProvider), ProductIds.bundleContents);
    expect(c.read(wardrobeProvider).packs, OutfitPack.values.toSet());
  });

  test('the Store state shows store prices and busy purchases', () async {
    final (c, billing, _) = _container();
    billing.products = const [
      StoreProduct(id: 'pack_party', displayPrice: '₹89.00', price: 89, currency: 'INR'),
    ];
    expect(c.read(storeStateProvider).prices[ProductIds.packParty], r'$0.99');
    await c.read(purchaseControllerProvider).start();
    await _drain();
    expect(c.read(storeStateProvider).prices[ProductIds.packParty], '₹89.00');
    expect(c.read(storeStateProvider).available, isTrue);
    await c.read(purchaseControllerProvider).buy(ProductIds.packParty);
    expect(c.read(storeStateProvider).busy, {ProductIds.packParty});
  });
}
