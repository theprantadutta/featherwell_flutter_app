import 'package:featherwell_flutter_app/data/purchases/products.dart';
import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/services/purchases/billing_client.dart';
import 'package:featherwell_flutter_app/services/purchases/purchase_controller.dart';
import 'package:featherwell_flutter_app/services/purchases/receipt_verifier.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_billing.dart';

final class _Harness {
  _Harness({VerifyOutcome outcome = VerifyOutcome.transient, bool connects = true})
      : billing = FakeBillingClient(connects: connects, products: const [
          StoreProduct(id: 'remove_ads', displayPrice: '€2.29', price: 2.29, currency: 'EUR'),
          StoreProduct(id: 'pack_knits', displayPrice: '€1.19', price: 1.19, currency: 'EUR'),
          StoreProduct(id: 'pack_blooms', displayPrice: '€1.19', price: 1.19, currency: 'EUR'),
          StoreProduct(id: 'pack_party', displayPrice: '€1.19', price: 1.19, currency: 'EUR'),
          StoreProduct(id: 'supporter_bundle', displayPrice: '€3.49', price: 3.49, currency: 'EUR'),
        ]),
        verifier = FakeVerifier(outcome) {
    controller = PurchaseController(
      billing: billing,
      verifier: verifier,
      entitlements: () => held,
      grant: (ids) => held = {...held, ...ids},
      queueReceipt: receipts.add,
      analytics: analytics,
    );
    controller.events.listen(events.add);
  }

  final FakeBillingClient billing;
  final FakeVerifier verifier;
  final analytics = RecordingAnalytics();
  final receipts = <Map<String, Object?>>[];
  final events = <PurchaseEvent>[];
  Set<String> held = {};
  late final PurchaseController controller;

  List<String> get eventNames => [for (final (name, _) in analytics.events) name];
}

Future<void> _drain() => Future<void>.delayed(Duration.zero);

void main() {
  test('a paid purchase is delivered, its receipt queued, then finished', () async {
    final h = _Harness();
    await h.controller.start();
    await h.controller.buy(ProductIds.removeAds);
    expect(h.billing.requested, [ProductIds.removeAds]);
    h.billing.emit(paid(ProductIds.removeAds));
    await _drain();

    expect(h.held, {ProductIds.removeAds});
    expect(h.receipts.single['product_id'], ProductIds.removeAds);
    expect(h.receipts.single['purchase_token'], 'token-remove_ads');
    expect(h.billing.finished.single.productId, ProductIds.removeAds);
    expect(h.events.last, isA<PurchaseDelivered>());
    expect(h.eventNames, containsAllInOrder(['purchase_start', 'purchase_complete']));
    final complete = h.analytics.events.firstWhere((e) => e.$1 == 'purchase_complete').$2;
    expect(complete, {'product_id': 'remove_ads', 'price': 2.29, 'currency': 'EUR'});
  });

  test('a verified purchase is delivered without queueing the receipt', () async {
    final h = _Harness(outcome: VerifyOutcome.granted);
    await h.controller.start();
    h.billing.emit(paid(ProductIds.packKnits));
    await _drain();
    expect(h.held, {ProductIds.packKnits});
    expect(h.receipts, isEmpty);
    expect(h.billing.finished, hasLength(1));
  });

  test('the bundle grants all four entitlements', () async {
    final h = _Harness();
    await h.controller.start();
    h.billing.emit(paid(ProductIds.supporterBundle));
    await _drain();
    expect(h.held, ProductIds.bundleContents);
  });

  test('a rejected receipt delivers nothing and stays unacknowledged on Android', () async {
    final h = _Harness(outcome: VerifyOutcome.rejected);
    await h.controller.start();
    h.billing.emit(paid(ProductIds.removeAds));
    await _drain();
    expect(h.held, isEmpty);
    expect(h.billing.finished, isEmpty, reason: 'Play refunds it after three days');
    expect((h.events.last as PurchaseFailed).reason, 'backend_rejected');
    expect(h.eventNames, contains('purchase_failed'));

    // A replay this session is ignored, not re-verified.
    h.billing.emit(paid(ProductIds.removeAds));
    await _drain();
    expect(h.verifier.seen, hasLength(1));
  });

  test('a rejected receipt is finished on iOS so StoreKit stops replaying it', () async {
    final h = _Harness(outcome: VerifyOutcome.rejected);
    await h.controller.start();
    h.billing.emit(paid(ProductIds.removeAds, platform: 'ios'));
    await _drain();
    expect(h.held, isEmpty);
    expect(h.billing.finished, hasLength(1));
  });

  test('a pending purchase is never delivered or finished until it clears', () async {
    final h = _Harness();
    await h.controller.start();
    h.billing.emit(pending(ProductIds.packParty));
    await _drain();
    expect(h.held, isEmpty);
    expect(h.billing.finished, isEmpty);
    expect(h.events.last, isA<PurchasePending>());

    // The payment clears; the next resume reconcile delivers it.
    h.billing.owned.add(paid(ProductIds.packParty));
    h.controller.onResumed();
    await _drain();
    await _drain();
    expect(h.held, {ProductIds.packParty});
    expect(h.billing.finished, hasLength(1));
  });

  test('restore re-grants owned purchases and reports the result', () async {
    final h = _Harness();
    await h.controller.start();
    expect(await h.controller.restore(), RestoreResult.nothingToRestore);

    h.billing.owned.add(paid(ProductIds.supporterBundle, acknowledged: true));
    expect(await h.controller.restore(), RestoreResult.restored);
    expect(h.held, ProductIds.bundleContents);
    expect(h.billing.finished, isEmpty, reason: 'already acknowledged');
    expect(h.eventNames, isNot(contains('purchase_complete')));
    expect(h.eventNames, contains('purchase_restored'));
    await _drain();
    expect((h.events.last as PurchaseDelivered).restored, isTrue);
  });

  test('a store replay of something already owned only finishes it', () async {
    final h = _Harness()..held = {ProductIds.removeAds};
    await h.controller.start();
    h.billing.emit(paid(ProductIds.removeAds));
    await _drain();
    expect(h.verifier.seen, isEmpty);
    expect(h.billing.finished, hasLength(1));
    expect(h.eventNames, isNot(contains('purchase_complete')));
  });

  test('old purchases found at launch are restores, not new sales', () async {
    final h = _Harness();
    h.billing.owned.add(paid(ProductIds.packBlooms, acknowledged: true));
    await h.controller.start();
    expect(h.held, {ProductIds.packBlooms});
    expect(h.eventNames, isNot(contains('purchase_complete')));
  });

  test('the same purchase from the stream and a reconcile delivers once', () async {
    final h = _Harness();
    await h.controller.start();
    h.billing.owned.add(paid(ProductIds.packKnits));
    h.billing.emit(paid(ProductIds.packKnits));
    await h.controller.reconcile();
    await _drain();
    expect(h.verifier.seen, hasLength(1));
    expect(h.receipts, hasLength(1));
  });

  test('cancel, unavailable store and unlisted products are reported', () async {
    final h = _Harness();
    await h.controller.start();
    await h.controller.buy(ProductIds.packKnits);
    h.billing.emitError(const BillingError(BillingErrorKind.canceled, productId: 'pack_knits'));
    await _drain();
    expect(h.events.last, isA<PurchaseCanceled>());
    expect(h.controller.busy, isEmpty);

    h.billing.refuseWith = const BillingError(BillingErrorKind.unavailable,
        productId: 'pack_party', code: 'sku-not-found');
    await h.controller.buy(ProductIds.packParty);
    await _drain();
    expect((h.events.last as PurchaseFailed).reason, 'unavailable:sku-not-found');

    final offline = _Harness(connects: false);
    await offline.controller.start();
    await offline.controller.buy(ProductIds.removeAds);
    await _drain();
    expect((offline.events.last as PurchaseFailed).reason, 'unavailable');
    expect(offline.billing.requested, isEmpty);
    expect(await offline.controller.restore(), RestoreResult.unavailable);
  });

  testWidgets('a store sheet closed with no event clears on resume', (tester) async {
    final h = _Harness();
    await h.controller.start();
    await h.controller.buy(ProductIds.removeAds);
    expect(h.controller.busy, {ProductIds.removeAds});
    h.controller.onResumed();
    await tester.pump(const Duration(seconds: 4));
    expect(h.controller.busy, isEmpty);
    expect(h.events.last, isA<PurchaseCanceled>());
  });

  test('an offline launch connects and loads once the store is back', () async {
    final h = _Harness(connects: false);
    await h.controller.start();
    expect(h.controller.available, isFalse);
    expect(h.controller.comingSoon(ProductIds.removeAds), isFalse);
    h.billing.connects = true;
    h.controller.onResumed();
    await _drain();
    await _drain();
    expect(h.controller.available, isTrue);
    expect(h.controller.priceOf(ProductIds.removeAds), '€2.29');
  });

  test('a short answer later never hides a known price', () async {
    final h = _Harness();
    await h.controller.start();
    h.billing.products = const [];
    await h.controller.loadProducts();
    expect(h.controller.priceOf(ProductIds.packParty), '€1.19');
    expect(h.controller.comingSoon(ProductIds.packParty), isFalse);
  });

  test('prices come from the store, with the US fallback before it answers', () async {
    final h = _Harness();
    expect(h.controller.priceOf(ProductIds.removeAds), r'$1.99');
    expect(h.controller.bundleSaves(), r'$1.97');
    await h.controller.start();
    expect(h.controller.priceOf(ProductIds.removeAds), '€2.29');
    expect(h.controller.bundleSaves(), contains('2.37'));
  });

  test('products the store lists without a price keep the fallback and never open a sheet',
      () async {
    final h = _Harness();
    h.billing.products = const [StoreProduct(id: 'remove_ads', displayPrice: '')];
    await h.controller.start();
    expect(h.controller.priceOf(ProductIds.removeAds), r'$1.99');
    await h.controller.buy(ProductIds.removeAds);
    await _drain();
    expect(h.billing.requested, isEmpty);
    expect((h.events.last as PurchaseFailed).reason, 'unavailable:not_listed');
  });
}
