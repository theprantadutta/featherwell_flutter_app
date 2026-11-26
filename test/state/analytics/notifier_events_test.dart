import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/state/daily.dart';
import 'package:featherwell_flutter_app/state/day0.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late RecordingAnalytics analytics;
  late ProviderContainer c;

  setUp(() {
    analytics = RecordingAnalytics();
    c = ProviderContainer(overrides: [
      appStoreProvider.overrideWithValue(MemoryAppStore(const AppSnapshot(feathers: 500))),
      analyticsProvider.overrideWithValue(analytics),
    ]);
    addTearDown(c.dispose);
  });

  test('feathers earned and spent', () {
    c.read(walletProvider.notifier).earn(12, reason: 'level', source: '4');
    c.read(walletProvider.notifier).spend(100, reason: 'cosmetic', source: 'beanie-classic');
    expect(analytics.named('feathers_earned').single, {'amount': 12, 'source': 'level'});
    expect(analytics.named('feathers_spent').single, {'amount': 100, 'item': 'beanie-classic'});
  });

  test('gifts with feathers are logged; flags are not', () {
    c.read(giftsProvider.notifier).claim('level5', 100);
    c.read(giftsProvider.notifier).claim('intro:twigs', 0);
    expect(analytics.named('gift_claimed').single, {'gift': 'level5', 'feathers': 100});
  });

  test('only new species are discovered', () {
    c.read(birdbookProvider.notifier).discover([Species.robin, Species.owl]);
    c.read(birdbookProvider.notifier).discover([Species.robin]);
    expect([for (final e in analytics.named('bird_discovered')) e['species']], ['robin', 'owl']);
  });

  test('buying and equipping a cosmetic', () {
    final beanie = cosmeticById('beanie-classic')!;
    c.read(wardrobeProvider.notifier).buy(beanie);
    c.read(wardrobeProvider.notifier).equip(Species.finch, beanie);
    expect(analytics.named('cosmetic_bought').single, {'item': 'beanie-classic', 'price': beanie.price!});
    expect(analytics.named('cosmetic_equipped').single, {'item': 'beanie-classic', 'species': 'finch'});
  });

  test('settings log only what changed', () {
    c.read(settingsProvider.notifier).update((s) => s.copyWith(music: false, theme: ThemeChoice.dark));
    final changed = {for (final e in analytics.named('settings_changed')) e['setting']: e['value']};
    expect(changed, {'theme': 'dark', 'music': 'false'});
  });

  test('daily complete carries moves, seconds and streak', () {
    final now = DateTime(2026, 11, 26, 12);
    c.read(dailyProvider.notifier).complete(
          DailyRecord(
              puzzleId: '2026-11-26', moves: 31, durationMs: 95400, arrangement: const [], completedAt: now),
          now,
        );
    final e = analytics.named('daily_complete').single;
    expect(e['moves'], 31);
    expect(e['seconds'], 95.4);
    expect(e['streak'], 1);
  });

  test('day-0 depth is sent once, on a later day', () {
    final day0 = c.read(day0Provider);
    final install = DateTime(2026, 11, 26, 9);
    day0
      ..onLevelStart(install)
      ..onLevelComplete(1, install)
      ..onLevelComplete(2, install)
      ..onLevelStart(install);
    expect(analytics.named('day0_levels'), isEmpty);
    final later = DateTime(2026, 11, 27, 9);
    day0
      ..onLevelComplete(3, later)
      ..onLevelStart(later)
      ..onLevelStart(later);
    expect(analytics.named('day0_levels').single, {'levels': 2});
  });
}
