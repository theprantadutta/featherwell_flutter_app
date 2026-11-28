/// The store as the purchase logic sees it: a thin seam over the plugin so
/// the verify → deliver → finish flow can be tested without a device.
abstract interface class BillingClient {
  /// Purchase updates; listened to before [connect] (StoreKit replays at once).
  Stream<StorePurchase> get purchases;

  /// Purchase errors (cancel, decline, already owned).
  Stream<BillingError> get errors;

  /// Opens the store connection; false when billing isn't available.
  Future<bool> connect();

  /// Products the store knows; missing IDs are simply absent.
  Future<List<StoreProduct>> fetchProducts(List<String> ids);

  /// Opens the store sheet; the outcome arrives on [purchases] or [errors].
  /// Throws a [BillingError] when the store refuses synchronously.
  Future<void> requestPurchase(String productId, {String? accountId});

  /// Acknowledges a non-consumable with the store.
  Future<void> finish(StorePurchase purchase);

  /// Everything the store says this account owns, including unfinished ones.
  Future<List<StorePurchase>> ownedPurchases();

  /// Asks the store to resync (iOS restore); results arrive via [ownedPurchases].
  Future<void> restore();

  Future<void> dispose();
}

enum StorePurchaseState { pending, purchased, unknown }

/// One purchase as reported by the store.
final class StorePurchase {
  const StorePurchase({
    required this.productId,
    required this.state,
    required this.platform,
    this.identity,
    this.token,
    this.transactionId,
    this.acknowledged = false,
    this.raw,
  });

  final String productId;
  final StorePurchaseState state;

  /// 'android' or 'ios'.
  final String platform;

  /// Stable per-purchase ID used to avoid delivering or verifying twice.
  final String? identity;

  /// Play purchase token or the StoreKit 2 signed transaction (JWS).
  final String? token;
  final String? transactionId;
  final bool acknowledged;

  /// The plugin's own object, needed to finish the transaction.
  final Object? raw;
}

/// A product with the store's localized price.
final class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.displayPrice,
    this.price,
    this.currency,
  });

  final String id;
  final String displayPrice;
  final double? price;
  final String? currency;
}

enum BillingErrorKind { canceled, pending, alreadyOwned, unavailable, other }

final class BillingError implements Exception {
  const BillingError(this.kind, {this.productId, this.code = ''});
  final BillingErrorKind kind;
  final String? productId;

  /// The store's own error code, for analytics.
  final String code;

  @override
  String toString() => 'BillingError($kind, $productId, $code)';
}

/// No store at all (tests, unsupported platforms, or a failed plugin).
final class UnavailableBillingClient implements BillingClient {
  const UnavailableBillingClient();
  @override
  Stream<StorePurchase> get purchases => const Stream.empty();
  @override
  Stream<BillingError> get errors => const Stream.empty();
  @override
  Future<bool> connect() async => false;
  @override
  Future<List<StoreProduct>> fetchProducts(List<String> ids) async => const [];
  @override
  Future<void> requestPurchase(String productId, {String? accountId}) async =>
      throw BillingError(BillingErrorKind.unavailable, productId: productId);
  @override
  Future<void> finish(StorePurchase purchase) async {}
  @override
  Future<List<StorePurchase>> ownedPurchases() async => const [];
  @override
  Future<void> restore() async {}
  @override
  Future<void> dispose() async {}
}
