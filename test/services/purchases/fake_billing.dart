import 'dart:async';

import 'package:featherwell_flutter_app/services/purchases/billing_client.dart';
import 'package:featherwell_flutter_app/services/purchases/receipt_verifier.dart';

/// A scriptable store: tests push purchase events and inspect what got finished.
final class FakeBillingClient implements BillingClient {
  FakeBillingClient({this.connects = true, this.products = const []});

  bool connects;
  List<StoreProduct> products;
  final owned = <StorePurchase>[];
  final finished = <StorePurchase>[];
  final requested = <String>[];
  BillingError? refuseWith;
  int restores = 0;

  final _purchases = StreamController<StorePurchase>.broadcast();
  final _errors = StreamController<BillingError>.broadcast();

  void emit(StorePurchase p) => _purchases.add(p);
  void emitError(BillingError e) => _errors.add(e);

  @override
  Stream<StorePurchase> get purchases => _purchases.stream;
  @override
  Stream<BillingError> get errors => _errors.stream;
  @override
  Future<bool> connect() async => connects;
  @override
  Future<List<StoreProduct>> fetchProducts(List<String> ids) async =>
      products.where((p) => ids.contains(p.id)).toList();
  @override
  Future<void> requestPurchase(String productId, {String? accountId}) async {
    requested.add(productId);
    final refusal = refuseWith;
    if (refusal != null) throw refusal;
  }

  @override
  Future<void> finish(StorePurchase purchase) async => finished.add(purchase);
  @override
  Future<List<StorePurchase>> ownedPurchases() async => List.of(owned);
  @override
  Future<void> restore() async => restores++;
  @override
  Future<void> dispose() async {}
}

StorePurchase paid(String productId,
        {String platform = 'android', String? id, bool acknowledged = false}) =>
    StorePurchase(
      productId: productId,
      state: StorePurchaseState.purchased,
      platform: platform,
      identity: id ?? 'order-$productId',
      token: 'token-$productId',
      transactionId: 'GPA.$productId',
      acknowledged: acknowledged,
    );

StorePurchase pending(String productId) => StorePurchase(
      productId: productId,
      state: StorePurchaseState.pending,
      platform: 'android',
      identity: 'order-$productId',
      token: 'token-$productId',
    );

/// Returns a fixed verdict and records every receipt it saw.
final class FakeVerifier implements ReceiptVerifier {
  FakeVerifier(this.outcome);
  VerifyOutcome outcome;
  final seen = <ReceiptPayload>[];

  @override
  Future<VerifyOutcome> verify(ReceiptPayload payload) async {
    seen.add(payload);
    return outcome;
  }
}
