import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/services/ads/ad_service.dart';
import 'package:featherwell_flutter_app/services/ads/level_end_ad_gate.dart';
import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/state/ads.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/data/levels/level_repository.dart';
import 'package:featherwell_flutter_app/state/daily.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_ads.dart';

(ProviderContainer, FakeAds, RecordingAnalytics, MemoryAppStore) _container(
    {AppSnapshot snapshot = const AppSnapshot(currentLevel: 30, levels: {1: LevelRecord(stars: 3, bestMoves: 3, levelSetVersion: 1)})}) {
  final ads = FakeAds();
  final analytics = RecordingAnalytics();
  final store = MemoryAppStore(snapshot);
  final c = ProviderContainer(overrides: [
    adsProvider.overrideWithValue(ads),
    analyticsProvider.overrideWithValue(analytics),
    appStoreProvider.overrideWithValue(store),
  ]);
  addTearDown(c.dispose);
  return (c, ads, analytics, store);
}

void main() {
  test('watchRewarded shows once and logs rewarded_offer', () async {
    final (c, ads, analytics, _) = _container();
    ads.next = RewardedOutcome.unavailable;
    final o = await c.read(adActionsProvider).watchRewarded(AdPlacement.hint);
    expect(o, RewardedOutcome.unavailable);
    expect(ads.rewardedShows, [AdPlacement.hint]);
    expect(analytics.events.last.$1, 'rewarded_offer');
    expect(analytics.events.last.$2, {'placement': 'hint', 'outcome': 'no_fill'});
  });

  test('the after-level ad is offered every 2nd completion and logs skips', () {
    final (c, _, analytics, _) = _container();
    final a = c.read(adActionsProvider);
    expect(a.levelEndDecision(daily: false, levelId: 20, afterRestartOrResume: false),
        LevelEndAdOutcome.cap);
    expect(a.levelEndDecision(daily: false, levelId: 21, afterRestartOrResume: false), isNull);
    a.logLevelEnd(LevelEndAdOutcome.shown, daily: false, levelId: 21);
    expect(a.levelEndDecision(daily: false, levelId: 22, afterRestartOrResume: false),
        LevelEndAdOutcome.cap);
    expect(analytics.events.where((e) => e.$1 == 'level_end_ad').map((e) => e.$2['outcome']),
        ['skipped_cap', 'shown', 'skipped_cap']);
  });

  test('Remove Ads turns off only the rewarded interstitial', () async {
    final (c, ads, _, _) = _container();
    ads.removeAds = true;
    final a = c.read(adActionsProvider)
      ..levelEndDecision(daily: false, levelId: 20, afterRestartOrResume: false);
    expect(a.levelEndDecision(daily: false, levelId: 21, afterRestartOrResume: false),
        LevelEndAdOutcome.adsOff);
    expect(await a.watchRewarded(AdPlacement.hint), RewardedOutcome.rewarded);
  });

  test('an outfit trial is worn for a day, then taken off', () {
    final (c, _, _, store) = _container();
    final item = cosmeticById('sun-hat-night')!;
    c.read(adActionsProvider).startOutfitTrial(Species.robin, item);
    expect(c.read(wardrobeProvider).wornBy(Species.robin, item.slot)?.id, item.id);
    expect(c.read(outfitTrialsProvider).active(item.id, DateTime.now()), isTrue);
    expect(c.read(wardrobeProvider).owns(item), isFalse);

    final expired = DateTime.now().subtract(const Duration(minutes: 1)).millisecondsSinceEpoch;
    final c2 = ProviderContainer(overrides: [
      appStoreProvider.overrideWithValue(MemoryAppStore(store.snapshot.copyWith(
          giftsClaimed: {'trial:${item.id}:$expired'}))),
    ]);
    addTearDown(c2.dispose);
    c2.read(adActionsProvider).expireOutfitTrials();
    expect(c2.read(wardrobeProvider).wornBy(Species.robin, item.slot), isNull);
  });

  test('the streak saver keeps a streak after one missed day', () {
    final today = DateTime(2026, 11, 26);
    DailyRecord rec(int day) => DailyRecord(
        puzzleId: dailyPuzzleId(DateTime(2026, 11, day)),
        moves: 30,
        durationMs: 1000,
        arrangement: const [],
        completedAt: DateTime(2026, 11, day));
    final (c, _, _, store) = _container(snapshot: AppSnapshot(dailies: {
      for (final d in [22, 23, 24]) dailyPuzzleId(DateTime(2026, 11, d)): rec(d),
    }));
    final daily = c.read(dailyProvider);
    expect(daily.streakOn(today), 0);
    expect(daily.saveableStreak(today), 3);
    c.read(dailyProvider.notifier).saveStreak(today);
    expect(c.read(dailyProvider).streakOn(today), 4);
    expect(c.read(dailyProvider).saveableStreak(today), 0);
    expect(store.snapshot.giftsClaimed, contains('streak-saver:2026-11-25'));
  });
}
