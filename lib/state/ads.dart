import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics/catalog.dart';
import '../services/ads/ad_service.dart';
import '../services/ads/level_end_ad_gate.dart';
import 'analytics.dart';
import 'economy.dart';
import 'progress.dart';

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

/// Rewards and limits for the rewarded placements.
abstract final class AdRewards {
  static const homeFeathers = 20;
  static const homeCooldown = Duration(minutes: 30);
  static const trialVideos = 2;
  static const trialLength = Duration(hours: 24);
  static const levelEndFeathers = 10;
  static const skipAfterRestarts = 3;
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

/// Logs `rewarded_offer` for every placement outcome.
void logRewardedOffer(Ref ref, String placement, String outcome) => unawaited(ref
    .read(analyticsProvider)
    .log('rewarded_offer', {'placement': placement, 'outcome': outcome}));

String rewardedOutcomeName(RewardedOutcome o) => switch (o) {
      RewardedOutcome.rewarded => 'rewarded',
      RewardedOutcome.dismissedEarly => 'declined',
      RewardedOutcome.unavailable => 'no_fill',
    };

/// Watches a rewarded ad for [placement] and logs it. Completes once.
Future<RewardedOutcome> watchRewarded(Ref ref, String placement) async {
  final outcome = await ref.read(adsProvider).showRewardedOrWait(placement: placement);
  logRewardedOffer(ref, placement, rewardedOutcomeName(outcome));
  return outcome;
}

/// Decides and logs whether the after-level rewarded interstitial may play.
String? levelEndAdDecision(Ref ref, {required bool daily, required int levelId,
    required bool afterRestartOrResume}) {
  final ads = ref.read(adsProvider);
  final session = ref.read(adSessionProvider)..sessionCompletions += 1;
  final last = ads.lastFullScreenAdMs;
  final skip = levelEndAdSkip(
    adsEnabled: ads.rewardedInterstitialAllowed,
    daily: daily,
    levelId: levelId,
    firstSession: session.firstSession,
    sessionCompletions: session.sessionCompletions,
    completionsSinceAd: session.completionsSinceAd,
    msSinceFullScreenAd:
        last == 0 ? 1 << 30 : DateTime.now().millisecondsSinceEpoch - last,
    afterRestartOrResume: afterRestartOrResume,
    loaded: ads.rewardedInterstitialReady,
  );
  if (skip != null) {
    session.completionsSinceAd += 1;
    logLevelEndAd(ref, skip, daily: daily, levelId: levelId);
  }
  return skip;
}

void logLevelEndAd(Ref ref, String outcome, {required bool daily, required int levelId}) {
  if (outcome == LevelEndAdOutcome.shown || outcome == LevelEndAdOutcome.declined) {
    ref.read(adSessionProvider).completionsSinceAd = 0;
  }
  unawaited(ref.read(analyticsProvider).log('level_end_ad', {
    'outcome': outcome,
    'daily': daily ? 1 : 0,
    'level': levelId,
  }));
}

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

/// Starts a 24 h trial of [item] after the player watched enough videos.
void startOutfitTrial(Ref ref, CosmeticItem item) {
  final until = DateTime.now().add(AdRewards.trialLength);
  ref.read(giftsProvider.notifier).claim('trial:${item.id}:${until.millisecondsSinceEpoch}', 0);
}

/// Takes off trial items whose day is over (called when outfits are read).
void expireOutfitTrials(Ref ref) {
  final trials = ref.read(outfitTrialsProvider);
  final wardrobe = ref.read(wardrobeProvider);
  final now = DateTime.now();
  for (final MapEntry(key: species, value: slots) in wardrobe.equipped.entries) {
    for (final MapEntry(key: slot, value: id) in slots.entries) {
      final item = cosmeticById(id);
      if (item == null || wardrobe.owns(item) || trials.active(id, now)) continue;
      ref.read(wardrobeProvider.notifier).unequip(species, slot);
    }
  }
}
