import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/review/store_review.dart';
import 'autopilot.dart';
import 'economy.dart';
import 'progress.dart';
import 'tuning.dart';

final storeReviewProvider = Provider<StoreReview>(
    (ref) => kAutopilot ? const NoStoreReview() : const NativeStoreReview());

/// The stores' review card, only after a happy moment and only on Home, 60 days apart.
/// Android waits for 5 levels and a day; iOS for 3 levels, since most new players never
/// reach a second day and an App Store page without ratings is rarely found.
final class ReviewController {
  ReviewController(this._ref);
  final Ref _ref;

  static const cooldown = Duration(days: 60);
  static const _askedPrefix = 'review-asked:';
  static const _installPrefix = 'install:';
  bool _pending = false;

  bool get pending => _pending;

  /// A phase finished, a first three-star clear or a Daily Song: ask on the next Home.
  void noteHappyMoment() => _pending = true;

  bool due(DateTime now, {bool? ios}) {
    if (!_pending || kAutopilot) return false;
    final onIos = ios ?? Platform.isIOS;
    final tuning = _ref.read(tuningProvider);
    if (_ref.read(progressProvider).highestCompleted < tuning.reviewMinLevels(ios: onIos)) return false;
    DateTime? installed;
    DateTime? lastAsk;
    for (final f in _ref.read(giftsProvider)) {
      if (f.startsWith(_installPrefix)) installed = DateTime.tryParse(f.substring(_installPrefix.length));
      if (f.startsWith(_askedPrefix)) {
        final at = DateTime.tryParse(f.substring(_askedPrefix.length));
        if (at != null && (lastAsk == null || at.isAfter(lastAsk))) lastAsk = at;
      }
    }
    if (installed == null || now.isBefore(installed.add(Duration(days: tuning.reviewMinDays(ios: onIos))))) return false;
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
