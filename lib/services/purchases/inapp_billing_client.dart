import 'dart:async';
import 'dart:io';

import 'package:flutter_inapp_purchase/flutter_inapp_purchase.dart' as iap;

import 'billing_client.dart';

/// Play Billing / StoreKit 2 through flutter_inapp_purchase (OpenIAP).
final class InappBillingClient implements BillingClient {
  final iap.FlutterInappPurchase _iap = iap.FlutterInappPurchase.instance;

  // App Store product IDs are unique per developer account, so iOS prefixes the shared IDs with the bundle ID.
  static const _iosPrefix = 'com.pranta.featherwell.';
  static String _toStore(String id) => Platform.isIOS ? '$_iosPrefix$id' : id;
  static String _fromStore(String id) => id.startsWith(_iosPrefix) ? id.substring(_iosPrefix.length) : id;

  static final _uuid = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');

  @override
  Stream<StorePurchase> get purchases => _iap.purchaseUpdatedListener.map(_map);

  @override
  Stream<BillingError> get errors => _iap.purchaseErrorListener.map(_mapError);

  @override
  Future<bool> connect() async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    try {
      return await _iap.initConnection().timeout(const Duration(seconds: 10));
    } on Object {
      return false;
    }
  }

  @override
  Future<List<StoreProduct>> fetchProducts(List<String> ids) async {
    final products = await _iap
        .fetchProducts<iap.ProductCommon>(skus: [for (final id in ids) _toStore(id)], type: iap.ProductQueryType.InApp)
        .timeout(const Duration(seconds: 10));
    return [
      // Play Billing 8+ returns unknown SKUs as NOT_FOUND products with no price.
      for (final p in products)
        if (p.displayPrice.isNotEmpty &&
            (p is! iap.ProductAndroid ||
                p.productStatusAndroid == null ||
                p.productStatusAndroid == iap.ProductStatusAndroid.Ok))
        StoreProduct(
          id: _fromStore(p.id),
          displayPrice: p.displayPrice,
          price: p.price,
          currency: p.currency,
        ),
    ];
  }

  @override
  Future<void> requestPurchase(String productId, {String? accountId}) async {
    // StoreKit silently drops an appAccountToken that isn't a UUID.
    final token = accountId != null && _uuid.hasMatch(accountId) ? accountId : null;
    try {
      await _iap.requestPurchase(iap.RequestPurchaseProps.inApp((
        apple: iap.RequestPurchaseIosProps(sku: _toStore(productId), appAccountToken: token),
        google: iap.RequestPurchaseAndroidProps(
            skus: [productId], obfuscatedAccountId: accountId),
      )));
    } on iap.PurchaseError catch (e) {
      throw _mapError(e, fallbackProductId: productId);
    }
  }

  @override
  Future<void> finish(StorePurchase purchase) async {
    final raw = purchase.raw;
    if (raw is! iap.Purchase) return;
    await _iap.finishTransaction(purchase: raw, isConsumable: false);
  }

  @override
  Future<List<StorePurchase>> ownedPurchases() async =>
      [for (final p in await _iap.getAvailablePurchases()) _map(p)];

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  Future<void> dispose() async {
    try {
      await _iap.endConnection();
    } on Object {
      // Already closed.
    }
  }

  StorePurchase _map(iap.Purchase p) => StorePurchase(
        productId: _fromStore(p.productId),
        state: switch (p.purchaseState) {
          iap.PurchaseState.Pending => StorePurchaseState.pending,
          iap.PurchaseState.Purchased => StorePurchaseState.purchased,
          iap.PurchaseState.Unknown => StorePurchaseState.unknown,
        },
        platform: p is iap.PurchaseIOS ? 'ios' : 'android',
        identity: switch (p) {
          final iap.PurchaseIOS ios when ios.transactionId.isNotEmpty => ios.transactionId,
          _ when p.id.isNotEmpty => p.id,
          _ => null,
        },
        token: p.purchaseToken,
        transactionId: switch (p) {
          final iap.PurchaseIOS ios => ios.transactionId,
          final iap.PurchaseAndroid android => android.transactionId,
        },
        acknowledged: p is iap.PurchaseAndroid && p.isAcknowledgedAndroid == true,
        raw: p,
      );

  BillingError _mapError(iap.PurchaseError e, {String? fallbackProductId}) => BillingError(
        switch (e.code) {
          // The plugin's cancel code, matched by value to keep its UK spelling out of our code.
          final code? when code.value.startsWith('user-cancel') => BillingErrorKind.canceled,
          iap.ErrorCode.DeferredPayment || iap.ErrorCode.Pending => BillingErrorKind.pending,
          iap.ErrorCode.AlreadyOwned => BillingErrorKind.alreadyOwned,
          iap.ErrorCode.ItemUnavailable ||
          iap.ErrorCode.SkuNotFound ||
          iap.ErrorCode.NotPrepared ||
          iap.ErrorCode.BillingUnavailable ||
          iap.ErrorCode.FeatureNotSupported ||
          iap.ErrorCode.IapNotAvailable =>
            BillingErrorKind.unavailable,
          _ => BillingErrorKind.other,
        },
        productId: e.productId != null ? _fromStore(e.productId!) : fallbackProductId,
        code: e.code?.value ?? 'unknown',
      );
}
