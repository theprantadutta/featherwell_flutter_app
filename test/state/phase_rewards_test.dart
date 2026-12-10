import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/engine/model/phase.dart';
import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/phase_rewards.dart';
import 'package:featherwell_flutter_app/state/rules/feathers.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('difficulty bonus tiers', () {
    expect(difficultyBonus(2.9), 0);
    expect(difficultyBonus(14.99), 0);
    expect(difficultyBonus(15), 5);
    expect(difficultyBonus(24.9), 5);
    expect(difficultyBonus(25), 10);
    expect(difficultyBonus(34.9), 10);
    expect(difficultyBonus(35), 15);
    expect(difficultyBonus(48.3), 15);
  });

  test('every phase has a chest that grows, and a themed shop item that exists', () {
    var last = 0;
    for (final p in Phase.values) {
      final feathers = PhaseRewards.chestFeathers(p);
      expect(feathers, greaterThan(last));
      last = feathers;
      final item = cosmeticById(PhaseRewards.chestItem(p));
      expect(item, isNotNull, reason: p.name);
      expect(item!.price, isNotNull, reason: '${p.name} should be a feather item, not pack-only');
    }
  });

  group('phase chest', () {
    late RecordingAnalytics analytics;
    late MemoryAppStore store;
    late ProviderContainer c;

    setUp(() {
      analytics = RecordingAnalytics();
      store = MemoryAppStore(const AppSnapshot(feathers: 20));
      c = ProviderContainer(overrides: [
        appStoreProvider.overrideWithValue(store),
        analyticsProvider.overrideWithValue(analytics),
      ]);
      addTearDown(c.dispose);
    });

    test('pays feathers and the themed outfit once, then never again', () {
      final first = c.read(phaseRewardsProvider).claim(Phase.hatchling)!;
      expect(first.feathers, 50);
      expect(first.item?.id, PhaseRewards.chestItem(Phase.hatchling));
      expect(c.read(walletProvider), 70);
      expect(c.read(wardrobeProvider).owned, contains(PhaseRewards.chestItem(Phase.hatchling)));
      expect(store.snapshot.giftsClaimed, contains('phase-chest:hatchling'));

      expect(c.read(phaseRewardsProvider).claim(Phase.hatchling), isNull);
      expect(c.read(walletProvider), 70);
      expect(analytics.named('phase_chest_claimed').single,
          {'phase': 'hatchling', 'feathers': 50, 'item': 'beanie-meadow'});
    });

    test('an outfit already owned leaves feathers only', () {
      final item = cosmeticById(PhaseRewards.chestItem(Phase.songbird))!;
      c.read(walletProvider.notifier).earn(500, reason: 'test');
      c.read(wardrobeProvider.notifier).buy(item);
      final chest = c.read(phaseRewardsProvider).claim(Phase.songbird)!;
      expect(chest.item, isNull);
      expect(chest.feathers, 150);
      expect(analytics.named('phase_chest_claimed').single['item'], 'none');
    });

    test('a chest claimed on another device (synced gift) pays nothing here', () {
      final synced = MemoryAppStore(const AppSnapshot(giftsClaimed: {'phase-chest:fledgling'}));
      final other = ProviderContainer(overrides: [
        appStoreProvider.overrideWithValue(synced),
        analyticsProvider.overrideWithValue(analytics),
      ]);
      addTearDown(other.dispose);
      expect(other.read(phaseRewardsProvider).claim(Phase.fledgling), isNull);
      expect(other.read(walletProvider), 0);
    });
  });
}
