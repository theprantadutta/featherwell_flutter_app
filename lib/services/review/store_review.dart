import 'package:in_app_review/in_app_review.dart';

/// The App Store id; without it openStoreListing does nothing on iOS.
const appStoreId = '6844372274';

/// The stores' review card behind a seam; tests use [NoStoreReview].
abstract interface class StoreReview {
  Future<bool> isAvailable();

  /// The native card; the store decides whether it shows (about 3 times a year at most).
  Future<void> request();

  /// The store page, for the Settings row (never quota-limited).
  Future<void> openListing();
}

final class NoStoreReview implements StoreReview {
  const NoStoreReview();
  @override
  Future<bool> isAvailable() async => false;
  @override
  Future<void> request() async {}
  @override
  Future<void> openListing() async {}
}

final class NativeStoreReview implements StoreReview {
  const NativeStoreReview();
  static final _review = InAppReview.instance;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _review.isAvailable();
    } on Object {
      return false;
    }
  }

  @override
  Future<void> request() async {
    try {
      await _review.requestReview();
    } on Object {
      return;
    }
  }

  @override
  Future<void> openListing() async {
    try {
      await _review.openStoreListing(appStoreId: appStoreId);
    } on Object {
      return;
    }
  }
}
