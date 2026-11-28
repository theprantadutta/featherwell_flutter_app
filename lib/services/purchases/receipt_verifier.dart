import 'billing_client.dart';

/// The backend's verdict on a receipt.
enum VerifyOutcome {
  /// Verified: deliver and finish.
  granted,

  /// Couldn't verify right now (offline, no backend yet): deliver locally,
  /// queue the receipt, finish.
  transient,

  /// A deferred payment the store hasn't settled: don't deliver or finish yet.
  pending,

  /// The backend looked and said no: deliver nothing. On Android it stays
  /// unacknowledged so Play refunds it; on iOS it's finished so StoreKit
  /// stops replaying it.
  rejected,
}

/// What `POST purchases/verify` receives.
final class ReceiptPayload {
  const ReceiptPayload({
    required this.platform,
    required this.productId,
    required this.transactionId,
    required this.receiptData,
    this.purchaseToken,
  });

  final String platform;
  final String productId;
  final String transactionId;

  /// Play purchase token or the StoreKit 2 JWS.
  final String receiptData;
  final String? purchaseToken;

  static ReceiptPayload? from(StorePurchase p) {
    final token = p.token;
    if (token == null || token.isEmpty) return null;
    final tx = p.transactionId;
    return ReceiptPayload(
      platform: p.platform,
      productId: p.productId,
      transactionId: (tx != null && tx.isNotEmpty) ? tx : token,
      receiptData: token,
      purchaseToken: p.platform == 'android' ? token : null,
    );
  }

  /// The `purchases/verify` body (also the `purchase` sync op's data).
  Map<String, Object?> toJson() => {
        'platform': platform,
        'product_id': productId,
        if (platform == 'android') 'purchase_token': purchaseToken ?? receiptData,
        if (platform != 'android') 'signed_transaction': receiptData,
      };
}

abstract interface class ReceiptVerifier {
  /// Never throws: failures to reach the backend are [VerifyOutcome.transient].
  Future<VerifyOutcome> verify(ReceiptPayload payload);
}

/// Until the backend exists (Phase 11 wires `POST purchases/verify`): every
/// receipt is "not verified yet", so it is delivered and queued in the sync
/// outbox for the server to check later.
final class LocalReceiptVerifier implements ReceiptVerifier {
  const LocalReceiptVerifier();

  @override
  Future<VerifyOutcome> verify(ReceiptPayload payload) async => VerifyOutcome.transient;
}
