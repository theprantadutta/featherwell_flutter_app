import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/review/store_review.dart';
import 'autopilot.dart';
import 'economy.dart';
import 'progress.dart';

final storeReviewProvider = Provider<StoreReview>(
    (ref) => kAutopilot ? const NoStoreReview() : const NativeStoreReview());

/// The stores' review card, only after a happy moment and only on Home: at least
/// 5 levels cleared, a day after install, and 60 days since our last ask.
final class ReviewController {
  ReviewController(this._ref);
  final Ref _ref;

  static const minLevels = 5;
  static const minAge = Duration(days: 1);
  static const cooldown = Duration(days: 60);
  static const _askedPrefix = 'review-asked:';
  static const _installPrefix = 'install:';
  bool _pending = false;

  bool get pending => _pending;

  /// A phase finished, a first three-star clear or a Daily Song: ask on the next Home.
  void noteHappyMoment() => _pending = true;

  bool due(DateTime now) {
    if (!_pending || kAutopilot) return false;
    if (_ref.read(progressProvider).highestCompleted < minLevels) return false;
    DateTime? installed;
    DateTime? lastAsk;
    for (final f in _ref.read(giftsProvider)) {
      if (f.startsWith(_installPrefix)) installed = DateTime.tryParse(f.substring(_installPrefix.length));
      if (f.startsWith(_askedPrefix)) {
        final at = DateTime.tryParse(f.substring(_askedPrefix.length));
        if (at != null && (lastAsk == null || at.isAfter(lastAsk))) lastAsk = at;
      }
    }
    if (installed == null || now.isBefore(installed.add(minAge))) return false;
    return lastAsk == null || !now.isBefore(lastAsk.add(cooldown));
  }

  /// True when the card was requested (the store still decides whether it shows).
  Future<bool> maybeAsk({DateTime? now}) async {
    final when = now ?? DateTime.now();
    if (!due(when)) return false;
    final review = _ref.read(storeReviewProvider);
    if (!await review.isAvailable()) return false;
    _pending = false;
    _ref.read(giftsProvider.notifier).claim('$_askedPrefix${when.toIso8601String()}', 0);
    await review.request();
    return true;
  }

  /// Settings "Rate Featherwell": the store page, never quota-limited.
  Future<void> openStorePage() => _ref.read(storeReviewProvider).openListing();
}

final reviewControllerProvider = Provider<ReviewController>(ReviewController.new);
