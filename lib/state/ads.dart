import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics/catalog.dart';
import '../engine/model/species.dart';
import '../services/ads/ad_service.dart';
import '../services/ads/level_end_ad_gate.dart';
import 'analytics.dart';
import 'economy.dart';
import 'progress.dart';
import 'tuning.dart';

/// Device checks only (`--dart-define=ADS_FORCE_LEVEL_END=true`): the
/// after-level ad ignores its caps when one is loaded. Never in release.
const kAdsForceLevelEnd = bool.fromEnvironment('ADS_FORCE_LEVEL_END') && !kReleaseMode;

/// Overridden in main.dart with [GoogleAdService]; no ads in tests.
final adsProvider = Provider<AdService>((ref) => NoAdService());

/// Rewarded placements, logged as the `placement` param.
abstract final class AdPlacement {
  static const hint = 'hint';
  static const extraBranch = 'extra_branch';
  static const doubleFeathers = 'double_feathers';
  static const homeFeathers = 'home_feathers';
  static const outfitTrial = 'outfit_trial';
  static const dailyDouble = 'daily_double';
  static const streakSaver = 'streak_saver';
  static const skipLevel = 'skip_level';
  static const levelEnd = 'level_end';
  static const dailyEnd = 'daily_end';
}

/// Fixed limits for the rewarded placements; amounts and waits live in [Tuning].
abstract final class AdRewards {
  static const trialVideos = 2;
  static const trialLength = Duration(hours: 24);
}

/// Session counters for the after-level ad caps (not persisted on purpose).
final class AdSession {
  AdSession({required this.firstSession});
  final bool firstSession;
  int sessionCompletions = 0;
  int completionsSinceAd = 0;
  DateTime? homeFeathersAt;
  final Map<String, int> trialViews = {};
}

final adSessionProvider = Provider<AdSession>((ref) =>
    AdSession(firstSession: ref.read(progressProvider).highestCompleted == 0));

String rewardedOutcomeName(RewardedOutcome o) => switch (o) {
      RewardedOutcome.rewarded => 'rewarded',
      RewardedOutcome.dismissedEarly => 'declined',
      RewardedOutcome.unavailable => 'no_fill',
    };

/// Every ad decision the screens make, with its analytics.
final class AdActions {
  AdActions(this._ref);
  final Ref _ref;

  AdService get _ads => _ref.read(adsProvider);

  /// Starts consent and preloads; safe to call often (between levels, on Home).
  void warmUp() => unawaited(_ads.init());

  /// Refills ads without consent prompts; called when a level opens so the offers at its end are ready.
  void preload() => _ads.preload();

  /// Whether a rewarded ad is loaded, for offers that should look ready before they're tapped.
  ValueListenable<bool> get rewardedReady => _ads.rewardedReady;

  /// Ads can be shown at all (consent given, SDK started).
  bool get enabled => _ads.enabled.value;

  void logOffer(String placement, String outcome) => unawaited(_ref
      .read(analyticsProvider)
      .log('rewarded_offer', {'placement': placement, 'outcome': outcome}));

  /// Watches a rewarded ad for [placement] and logs it. Completes once.
  Future<RewardedOutcome> watchRewarded(String placement) async {
    final outcome = await _ads.showRewardedOrWait(placement: placement);
    logOffer(placement, rewardedOutcomeName(outcome));
    return outcome;
  }

  /// Null when the after-level rewarded interstitial may be offered;
  /// otherwise the logged skip outcome.
  String? levelEndDecision({required bool daily, required int levelId,
      required bool afterRestartOrResume}) {
    final session = _ref.read(adSessionProvider)..sessionCompletions += 1;
    final last = _ads.lastFullScreenAdMs;
    final tuning = _ref.read(tuningProvider);
    final skip = levelEndAdSkip(
      adsEnabled: _ads.rewardedInterstitialAllowed,
      daily: daily,
      levelId: levelId,
      firstSession: session.firstSession,
      sessionCompletions: session.sessionCompletions,
      completionsSinceAd: session.completionsSinceAd,
      msSinceFullScreenAd:
          last == 0 ? 1 << 30 : DateTime.now().millisecondsSinceEpoch - last,
      afterRestartOrResume: afterRestartOrResume,
      loaded: _ads.rewardedInterstitialReady,
      platformOn: tuning.levelEndAds(ios: Platform.isIOS),
      firstLevel: tuning.levelEndAdFirstLevel,
      everyNth: tuning.levelEndAdEvery,
      gapMs: tuning.levelEndAdGapSeconds * 1000,
    );
    if (kAdsForceLevelEnd && skip != null && _ads.rewardedInterstitialReady) {
      return null;
    }
    if (skip != null) {
      session.completionsSinceAd += 1;
      logLevelEnd(skip, daily: daily, levelId: levelId);
    }
    return skip;
  }

  Future<RewardedOutcome> showLevelEnd({required bool daily}) =>
      _ads.showRewardedInterstitial(placement: daily ? AdPlacement.dailyEnd : AdPlacement.levelEnd);

  void logLevelEnd(String outcome, {required bool daily, required int levelId}) {
    if (outcome == LevelEndAdOutcome.shown || outcome == LevelEndAdOutcome.declined) {
      _ref.read(adSessionProvider).completionsSinceAd = 0;
    }
    unawaited(_ref.read(analyticsProvider).log('level_end_ad', {
      'outcome': outcome,
      'daily': daily ? 1 : 0,
      'level': levelId,
    }));
  }

  /// Starts a 24 h trial of [item] and puts it on [species].
  void startOutfitTrial(Species species, CosmeticItem item) {
    final until = DateTime.now().add(AdRewards.trialLength);
    _ref.read(giftsProvider.notifier).claim('trial:${item.id}:${until.millisecondsSinceEpoch}', 0);
    _ref.read(wardrobeProvider.notifier).equip(species, item, trial: true);
  }

  /// Takes off trial items whose day is over.
  void expireOutfitTrials() {
    final trials = _ref.read(outfitTrialsProvider);
    final wardrobe = _ref.read(wardrobeProvider);
    final now = DateTime.now();
    for (final MapEntry(key: species, value: slots) in wardrobe.equipped.entries) {
      for (final MapEntry(key: slot, value: id) in slots.entries) {
        final item = cosmeticById(id);
        if (item == null || wardrobe.owns(item) || trials.active(id, now)) continue;
        _ref.read(wardrobeProvider.notifier).unequip(species, slot);
      }
    }
  }
}

final adActionsProvider = Provider<AdActions>(AdActions.new);

/// Outfit trials: "watch 2 videos, wear it for a day". Stored as gift keys
/// `trial:<itemId>:<expiresMs>`, so Delete my data erases them too.
final class OutfitTrials {
  const OutfitTrials(this.expires);
  final Map<String, DateTime> expires;

  bool active(String itemId, DateTime now) => expires[itemId]?.isAfter(now) ?? false;

  static OutfitTrials fromGifts(Set<String> gifts) {
    final out = <String, DateTime>{};
    for (final g in gifts) {
      if (!g.startsWith('trial:')) continue;
      final i = g.lastIndexOf(':');
      final ms = int.tryParse(g.substring(i + 1));
      if (ms == null) continue;
      final id = g.substring(6, i);
      final at = DateTime.fromMillisecondsSinceEpoch(ms);
      if (out[id] == null || at.isAfter(out[id]!)) out[id] = at;
    }
    return OutfitTrials(out);
  }
}

final outfitTrialsProvider =
    Provider<OutfitTrials>((ref) => OutfitTrials.fromGifts(ref.watch(giftsProvider)));

