import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../data/purchases/products.dart';
import '../analytics/analytics_service.dart';
import 'billing_client.dart';
import 'receipt_verifier.dart';

/// What happened to a purchase, for the Store's toasts.
sealed class PurchaseEvent {
  const PurchaseEvent(this.productId);
  final String productId;
}

final class PurchaseDelivered extends PurchaseEvent {
  const PurchaseDelivered(super.productId, {required this.restored});
  final bool restored;
}

final class PurchasePending extends PurchaseEvent {
  const PurchasePending(super.productId);
}

final class PurchaseCanceled extends PurchaseEvent {
  const PurchaseCanceled(super.productId);
}

final class PurchaseFailed extends PurchaseEvent {
  const PurchaseFailed(super.productId, this.reason);
  final String reason;
}

enum RestoreResult { restored, nothingToRestore, unavailable, failed }

/// Verify → deliver → finish:
/// - verified or "can't verify now": deliver, queue the receipt if unverified, finish;
/// - rejected: deliver nothing; Android leaves it unacknowledged so Play refunds it;
/// - pending (deferred payment): never delivered or finished, picked up by [reconcile].
final class PurchaseController extends ChangeNotifier {
  PurchaseController({
    required this._billing,
    required this._verifier,
    required this._entitlements,
    required this._grant,
    required this._queueReceipt,
    required this._analytics,
    this._accountId,
  });

  final BillingClient _billing;
  final ReceiptVerifier _verifier;
  final Set<String> Function() _entitlements;
  final void Function(Set<String>) _grant;
  final void Function(Map<String, Object?>) _queueReceipt;
  final AnalyticsService _analytics;
  final String? Function()? _accountId;

  final _events = StreamController<PurchaseEvent>.broadcast();
  final List<StreamSubscription<Object>> _subs = [];

  /// Purchases being verified now; the stream event and a resume reconcile
  /// both see a fresh purchase, and only one may deliver it.
  final Set<String> _fulfilling = {};

  /// Refused this session: left unfinished on Android until Play refunds them.
  final Set<String> _rejected = {};

  /// Store sheets opened with no event yet; a resume treats them as canceled.
  final Set<String> _inFlight = {};
  Timer? _resumeWatchdog;
  Future<bool>? _connecting;

  bool _started = false;
  bool _available = false;
  bool _restoring = false;
  bool _productsLoaded = false;
  bool _reconciling = false;
  int _restoredCount = 0;
  Map<String, StoreProduct> _products = const {};

  Stream<PurchaseEvent> get events => _events.stream;
  bool get available => _available;

  /// Products waiting on the store (spinner on their button).
  Set<String> get busy => Set.unmodifiable(_inFlight);

  /// The store's localized price, or the US fallback.
  String priceOf(String productId) =>
      _products[productId]?.displayPrice ?? fallbackPrices[productId] ?? '';

  /// What the bundle saves in the store's currency, or the US fallback before the
  /// store answers; empty when it can't be worked out from real prices.
  String bundleSaves() {
    if (!_productsLoaded) return fallbackBundleSaves;
    final parts = [for (final id in ProductIds.bundleContents) _products[id]];
    final bundle = _products[ProductIds.supporterBundle];
    if (bundle == null || bundle.price == null || parts.any((p) => p?.price == null)) {
      return '';
    }
    if (parts.any((p) => p!.currency != bundle.currency)) return '';
    final saves = parts.fold<double>(0, (sum, p) => sum + p!.price!) - bundle.price!;
    if (saves <= 0) return '';
    return NumberFormat.simpleCurrency(name: bundle.currency).format(saves);
  }

  /// Whether the store returned this product (false until Play/App Store list it).
  bool listed(String productId) => _products.containsKey(productId);

  /// The store answered and doesn't sell this yet; it turns into a price by itself
  /// once the product is created there.
  bool comingSoon(String productId) => _productsLoaded && !listed(productId);

  /// Listeners first, then the connection (StoreKit replays at once), then
  /// products and the store's own inventory.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      _subs
        ..add(_billing.purchases.listen((p) => unawaited(_onPurchase(p)),
            onError: (Object _) {}))
        ..add(_billing.errors.listen(_onError, onError: (Object _) {}));
    } on Object {
      return;
    }
    if (!await _connect()) return;
    await loadProducts();
    await reconcile();
  }

  /// One attempt at a time; tried again later, so an offline launch isn't final.
  Future<bool> _connect() => _connecting ??= () async {
        _available = await _billing.connect();
        notifyListeners();
        return _available;
      }()
          .whenComplete(() => _connecting = null);

  /// Runs at launch, whenever the Store opens, and on resume while something is missing,
  /// so products created or repriced in the consoles need no app update.
  Future<void> loadProducts() async {
    if (!_available) {
      if (!await _connect()) return;
      unawaited(reconcile());
    }
    try {
      final list = await _billing.fetchProducts(ProductIds.all);
      // Merged, so one short answer from the store never hides a known price.
      _products = {..._products, for (final p in list) if (p.displayPrice.isNotEmpty) p.id: p};
      _productsLoaded = true;
      notifyListeners();
    } on Object {
      // Offline or not listed yet: fallback prices stay.
    }
  }

  /// Opens the store sheet; the outcome arrives on [events].
  Future<void> buy(String productId) async {
    if (!_available) {
      _events.add(PurchaseFailed(productId, 'unavailable'));
      return;
    }
    if (_entitlements().containsAll(entitlementsFor(productId))) {
      _events.add(PurchaseDelivered(productId, restored: true));
      return;
    }
    if (comingSoon(productId)) await loadProducts();
    if (comingSoon(productId)) {
      // Not created in Play Console / App Store Connect yet: don't open an empty sheet.
      _fail(productId, 'unavailable:not_listed');
      return;
    }
    unawaited(_analytics.log('purchase_start', {'product_id': productId}));
    _inFlight.add(productId);
    notifyListeners();
    try {
      await _billing.requestPurchase(productId, accountId: _accountId?.call());
    } on BillingError catch (e) {
      _inFlight.remove(productId);
      notifyListeners();
      _onError(e);
    } on Object {
      _inFlight.remove(productId);
      notifyListeners();
      _fail(productId, 'exception');
    }
  }

  /// Restores every owned product; the bundle restores all four entitlements.
  Future<RestoreResult> restore() async {
    if (!_available) return RestoreResult.unavailable;
    _restoring = true;
    _restoredCount = 0;
    try {
      try {
        await _billing.restore();
      } on Object {
        // Android has nothing to sync; the inventory below is what counts.
      }
      final ok = await reconcile();
      if (!ok) return RestoreResult.failed;
      final restored = _restoredCount;
      unawaited(_analytics.log('purchase_restored', {'count': restored}));
      return restored > 0 ? RestoreResult.restored : RestoreResult.nothingToRestore;
    } finally {
      _restoring = false;
    }
  }

  /// Runs every paid purchase the store reports through delivery: unfinished
  /// ones, cleared deferred payments, and restores. False if the store failed.
  Future<bool> reconcile() async {
    if (!_available || _reconciling) return true;
    _reconciling = true;
    try {
      for (final p in await _billing.ownedPurchases()) {
        if (p.state == StorePurchaseState.purchased) await _fulfill(p, fromStore: true);
      }
      return true;
    } on Object {
      return false;
    } finally {
      _reconciling = false;
    }
  }

  /// App back in the foreground: catch cleared payments, and clear a store
  /// sheet that closed without any event (Play sometimes sends none).
  void onResumed() {
    unawaited(reconcile());
    if (_started && !ProductIds.all.every(listed)) unawaited(loadProducts());
    if (_inFlight.isEmpty) return;
    _resumeWatchdog?.cancel();
    _resumeWatchdog = Timer(const Duration(seconds: 3), () {
      final abandoned = _inFlight.toList();
      _inFlight.clear();
      for (final id in abandoned) {
        _events.add(PurchaseCanceled(id));
      }
      notifyListeners();
    });
  }

  Future<void> _onPurchase(StorePurchase p) async {
    _inFlight.remove(p.productId);
    notifyListeners();
    switch (p.state) {
      case StorePurchaseState.pending:
        _events.add(PurchasePending(p.productId));
      case StorePurchaseState.purchased:
        await _fulfill(p);
      case StorePurchaseState.unknown:
        _fail(p.productId, 'unknown_state');
    }
  }

  void _onError(BillingError e) {
    final ids = e.productId != null ? {e.productId!} : {..._inFlight};
    _inFlight.removeAll(ids);
    notifyListeners();
    for (final id in ids) {
      switch (e.kind) {
        case BillingErrorKind.canceled:
          _events.add(PurchaseCanceled(id));
        case BillingErrorKind.pending:
          _events.add(PurchasePending(id));
        case BillingErrorKind.alreadyOwned:
          // The store says they own it and we don't know: pick it up from the store.
          unawaited(reconcile());
        case BillingErrorKind.unavailable:
          _fail(id, 'unavailable:${e.code}');
        case BillingErrorKind.other:
          _fail(id, e.code);
      }
    }
  }

  void _fail(String productId, String reason) {
    _events.add(PurchaseFailed(productId, reason));
    unawaited(_analytics.log('purchase_failed', {'product_id': productId, 'reason': reason}));
  }

  /// [fromStore]: found in the store's inventory rather than a fresh event.
  Future<void> _fulfill(StorePurchase p, {bool fromStore = false}) async {
    final key = p.identity ?? '${p.productId}|${p.token}';
    if (!_fulfilling.add(key)) return;
    try {
      await _fulfillOnce(p, key, fromStore: fromStore);
    } finally {
      _fulfilling.remove(key);
    }
  }

  Future<void> _fulfillOnce(StorePurchase p, String key, {required bool fromStore}) async {
    final grants = entitlementsFor(p.productId);
    if (grants.isEmpty || _rejected.contains(key)) return;
    final held = _entitlements();
    if (held.containsAll(grants)) {
      // Already delivered (a store replay or a restore of what we have): just finish.
      await _finish(p);
      return;
    }

    final payload = ReceiptPayload.from(p);
    final outcome =
        payload == null ? VerifyOutcome.rejected : await _verifier.verify(payload);
    switch (outcome) {
      case VerifyOutcome.granted:
      case VerifyOutcome.transient:
        if (outcome == VerifyOutcome.transient) _queueReceipt(payload!.toJson());
        _grant(grants);
        await _finish(p);
        // An old purchase found in the inventory (reinstall, Delete my data) is a
        // restore; an unfinished one is new (crash before finish, cleared payment).
        final restored =
            _restoring || (fromStore && (p.acknowledged || p.platform == 'ios'));
        if (_restoring) _restoredCount += grants.difference(held).length;
        _events.add(PurchaseDelivered(p.productId, restored: restored));
        final product = _products[p.productId];
        if (!restored) {
          unawaited(_analytics.log('purchase_complete', {
            'product_id': p.productId,
            'price': ?product?.price,
            'currency': ?product?.currency,
          }));
        }
      case VerifyOutcome.pending:
        // Rechecked on the next resume's reconcile; nothing delivered meanwhile.
        return;
      case VerifyOutcome.rejected:
        _rejected.add(key);
        // iOS replays unfinished transactions forever; Android refunds unacknowledged ones.
        if (p.platform == 'ios') await _finish(p);
        _fail(p.productId, 'backend_rejected');
    }
  }

  Future<void> _finish(StorePurchase p) async {
    if (p.acknowledged) return;
    try {
      await _billing.finish(p);
    } on Object {
      // Comes back on the next reconcile; Play allows three days.
    }
  }

  @override
  void dispose() {
    _resumeWatchdog?.cancel();
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    unawaited(_events.close());
    unawaited(_billing.dispose());
    super.dispose();
  }
}
