import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/purchases/products.dart';
import '../services/purchases/billing_client.dart';
import '../services/purchases/inapp_billing_client.dart';
import '../services/purchases/purchase_controller.dart';
import '../services/purchases/api_receipt_verifier.dart';
import '../services/purchases/receipt_verifier.dart';
import 'analytics.dart';
import 'autopilot.dart';
import 'economy.dart';
import 'session.dart';
import 'store.dart';

/// The real store; tests override it with a fake.
final billingClientProvider = Provider<BillingClient>(
    (ref) => kAutopilot ? const UnavailableBillingClient() : InappBillingClient());

/// The backend's `POST purchases/verify` once signed in; local-only in tests and autopilot.
final receiptVerifierProvider = Provider<ReceiptVerifier>((ref) {
  if (ref.read(authGatewayProvider) == null) return const LocalReceiptVerifier();
  return ApiReceiptVerifier(
    api: ref.read(apiClientProvider),
    online: () => ref.read(sessionProvider).online,
  );
});

/// Store purchases owned on this device; packs also unlock in the wardrobe.
class EntitlementsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.read(appStoreProvider).snapshot.entitlements;

  void grant(Set<String> ids) {
    final added = ids.difference(state);
    if (added.isEmpty) return;
    state = {...state, ...added};
    final store = ref.read(appStoreProvider);
    for (final id in added) {
      store.saveEntitlement(id);
      final pack = packForEntitlement(id);
      if (pack != null) ref.read(wardrobeProvider.notifier).unlockPack(pack);
    }
  }
}

final entitlementsProvider =
    NotifierProvider<EntitlementsNotifier, Set<String>>(EntitlementsNotifier.new);

/// Remove Ads turns off rewarded interstitials only; rewarded videos stay.
final removeAdsProvider =
    Provider<bool>((ref) => ref.watch(entitlementsProvider).contains(ProductIds.removeAds));

final purchaseControllerProvider = Provider<PurchaseController>((ref) {
  final controller = PurchaseController(
    billing: ref.watch(billingClientProvider),
    verifier: ref.watch(receiptVerifierProvider),
    entitlements: () => ref.read(entitlementsProvider),
    grant: (ids) => ref.read(entitlementsProvider.notifier).grant(ids),
    queueReceipt: (receipt) => ref.read(appStoreProvider).queueReceipt(receipt),
    analytics: ref.read(analyticsProvider),
  );
  ref.onDispose(controller.dispose);
  unawaited(controller.start());
  return controller;
});

/// What the Store screen shows: availability, prices and in-flight purchases.
final class StoreState {
  const StoreState({
    required this.available,
    required this.prices,
    required this.busy,
    required this.bundleSaves,
    this.comingSoon = const {},
  });
  final bool available;
  final Map<String, String> prices;
  final Set<String> busy;
  final String bundleSaves;

  /// Products the store answered about but doesn't sell yet.
  final Set<String> comingSoon;
}

class StoreStateNotifier extends Notifier<StoreState> {
  @override
  StoreState build() {
    final controller = ref.watch(purchaseControllerProvider);
    void sync() => state = _read(controller);
    controller.addListener(sync);
    ref.onDispose(() => controller.removeListener(sync));
    return _read(controller);
  }

  StoreState _read(PurchaseController c) => StoreState(
        available: c.available,
        prices: {for (final id in ProductIds.all) id: c.priceOf(id)},
        busy: c.busy,
        bundleSaves: c.bundleSaves(),
        comingSoon: {for (final id in ProductIds.all) if (c.comingSoon(id)) id},
      );
}

final storeStateProvider =
    NotifierProvider<StoreStateNotifier, StoreState>(StoreStateNotifier.new);
