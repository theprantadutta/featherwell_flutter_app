import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/data/levels/level_repository.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/state/ads.dart';
import 'package:featherwell_flutter_app/state/daily.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/routing/router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../screens/b/b_harness.dart';
import 'fake_ads.dart';

final _returning = AppSnapshot(
  currentLevel: 30,
  levels: {for (var i = 1; i <= 29; i++) i: LevelRecord(stars: 3, bestMoves: 5, levelSetVersion: 1)},
  giftsClaimed: {'map-biome:meadow'},
);

void main() {
  setUp(rootBundle.clear);

  testWidgets('Home: the free feathers pill pays +20, then cools down', (tester) async {
    final ads = FakeAds();
    final c = await pumpRoute(tester, Routes.home,
        size: phoneSizes.last, snapshot: _returning, overrides: [adsProvider.overrideWithValue(ads)]);
    expect(ads.inits, greaterThan(0), reason: 'Home warms up consent and preloads');
    await tester.tap(find.text('+20'));
    await settle(tester, seconds: 1);
    expect(ads.rewardedShows, [AdPlacement.homeFeathers]);
    expect(c.read(walletProvider), 20);
    expect(find.text('Back in 30 min'), findsOneWidget);
    await tester.tap(find.text('Back in 30 min'), warnIfMissed: false);
    await settle(tester, seconds: 0.5);
    expect(ads.rewardedShows, hasLength(1));
  });

  testWidgets('Wardrobe: two videos unlock a one-day trial that is worn', (tester) async {
    final ads = FakeAds();
    final c = await pumpRoute(tester, Routes.wardrobe,
        size: phoneSizes.last, snapshot: _returning, overrides: [adsProvider.overrideWithValue(ads)]);
    await tester.ensureVisible(find.text('Berry beanie'));
    await tester.tap(find.text('Berry beanie'));
    await settle(tester, seconds: 1);
    await tester.tap(find.text('Try it for a day'));
    await settle(tester, seconds: 1);
    expect(find.text('Video 2 of 2'), findsOneWidget);
    await tester.tap(find.text('Video 2 of 2'));
    await settle(tester, seconds: 1);
    expect(ads.rewardedShows, [AdPlacement.outfitTrial, AdPlacement.outfitTrial]);
    final beanie = cosmeticById('beanie-classic')!;
    expect(c.read(wardrobeProvider).owns(beanie), isFalse);
    expect(c.read(wardrobeProvider).wornBy(Species.robin, beanie.slot)?.id, beanie.id);
    expect(c.read(walletProvider), 0, reason: 'a trial costs no feathers');
  });

  testWidgets('Daily Song: missed yesterday, a video saves the streak', (tester) async {
    final now = DateTime.now();
    DailyRecord rec(int back) {
      final d = DateTime(now.year, now.month, now.day - back);
      return DailyRecord(puzzleId: dailyPuzzleId(d), moves: 30, durationMs: 1000,
          arrangement: const [], completedAt: d);
    }

    final ads = FakeAds();
    final c = await pumpRoute(tester, Routes.daily,
        size: phoneSizes.last,
        snapshot: _returning.copyWith(dailies: {
          for (final b in [2, 3]) rec(b).puzzleId: rec(b),
        }),
        overrides: [adsProvider.overrideWithValue(ads)]);
    expect(find.text('Keep your 2-day streak'), findsOneWidget);
    await tester.tap(find.text('Save my streak'));
    await settle(tester, seconds: 1);
    expect(ads.rewardedShows, [AdPlacement.streakSaver]);
    expect(c.read(dailyProvider).streakOn(now), 3);
    expect(find.text('Keep your 2-day streak'), findsNothing);
  });
}
