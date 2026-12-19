import 'package:featherwell_flutter_app/data/levels/level_repository.dart';
import 'package:featherwell_flutter_app/services/api/api_client.dart';
import 'package:featherwell_flutter_app/services/auth/secret_store.dart';
import 'package:featherwell_flutter_app/services/tuning/tuning.dart';
import 'package:featherwell_flutter_app/state/activity.dart';
import 'package:featherwell_flutter_app/state/next_up.dart';
import 'package:featherwell_flutter_app/state/session.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/state/tuning.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Api implements ApiClient {
  bool down = false;
  Map<String, Object?> document = {};
  final List<Map<String, dynamic>> days = [];

  @override
  Future<ApiResponse> get(String path, {bool auth = true}) async {
    if (down) throw const ApiUnavailable('offline');
    return ApiResponse(200, {'version': 1, 'document': document});
  }

  @override
  Future<ApiResponse> post(String path, Object? body, {bool auth = true}) async {
    if (down) throw const ApiUnavailable('offline');
    expect(path, 'telemetry/batch');
    expect(auth, isFalse);
    for (final e in (body! as Map)['events'] as List) {
      days.add(((e as Map)['payload'] as Map).cast<String, dynamic>());
    }
    return const ApiResponse(204, null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Map<String, Object?> _experiment({String audience = 'new', String? platform, bool enabled = true, int hints = 7}) => {
      'key': 'hints_v1',
      'enabled': enabled,
      'audience': audience,
      'platform': ?platform,
      'variants': [
        {'name': 'control', 'weight': 50},
        {'name': 'more', 'weight': 50, 'values': {'free_hints_per_day': hints}},
      ],
    };

TuningResult _resolve(Map<String, Object?> doc, {String id = 'a', bool isNew = true, Map<String, String> enrolled = const {}}) =>
    resolveTuning(doc, installId: id, platform: 'android', isNew: isNew, enrolled: enrolled);

void main() {
  final today = DateTime(2026, 12, 20, 12);

  group('tuning document', () {
    test('empty plays the built-in game; numbers clamp and bad types are ignored', () {
      expect(_resolve({}).tuning.freeHintsPerDay, 3);
      final t = Tuning.fromValues({
        'free_hints_per_day': 99,
        'level_end_ad_gap_seconds': 1,
        'next_up': 'no',
        'level_end_ads_ios': false,
        'made_up': 4,
      });
      expect((t.freeHintsPerDay, t.levelEndAdGapSeconds, t.nextUp), (10, 60, true));
      expect((t.levelEndAds(ios: true), t.levelEndAds(ios: false)), (false, true));
    });

    test('splits installs evenly and gives each group its values', () {
      final doc = {'experiments': [_experiment()]};
      var more = 0;
      for (var i = 0; i < 4000; i++) {
        final r = _resolve(doc, id: 'install-$i');
        if (r.enrolled['hints_v1'] == 'more') {
          more++;
          expect(r.tuning.freeHintsPerDay, 7);
        } else {
          expect(r.tuning.freeHintsPerDay, 3);
        }
      }
      expect(more, inInclusiveRange(1850, 2150));
    });

    test('a group is for good, and an older player stays out of a "new" experiment', () {
      final doc = {'experiments': [_experiment()]};
      expect(_resolve(doc, isNew: false).enrolled, {'hints_v1': ''});
      expect(_resolve(doc, enrolled: {'hints_v1': ''}).tuning.freeHintsPerDay, 3);
      for (var i = 0; i < 20; i++) {
        expect(_resolve(doc, id: '$i', isNew: false, enrolled: {'hints_v1': 'more'}).tuning.freeHintsPerDay, 7);
      }
    });

    test('another platform or a paused experiment stores nothing', () {
      expect(_resolve({'experiments': [_experiment(platform: 'ios')]}).enrolled, isEmpty);
      expect(_resolve({'experiments': [_experiment(enabled: false)]}).enrolled, isEmpty);
    });
  });

  group('active days', () {
    late _Api api;
    late MemorySecretStore secrets;
    late MemoryAppStore store;

    ProviderContainer open() {
      final c = ProviderContainer(overrides: [
        apiClientProvider.overrideWithValue(api),
        secretStoreProvider.overrideWithValue(secrets),
        appStoreProvider.overrideWithValue(store),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    setUp(() {
      api = _Api();
      secrets = MemorySecretStore();
      store = MemoryAppStore();
    });

    test('offline days wait, keep their level counts and go up once', () async {
      api.down = true;
      var log = open().read(activityProvider);
      await log.opened(today);
      expect(log.isNewInstall(today), isTrue);
      await log.levelCleared(today);
      await log.levelCleared(today);
      await log.flush();
      expect(api.days, isEmpty);

      api.down = false;
      log = open().read(activityProvider);
      final next = today.add(const Duration(days: 1));
      await log.opened(next);
      expect(log.isNewInstall(next), isFalse);
      await log.flush();
      expect(api.days, [
        {'first_day': '2026-12-20', 'day': '2026-12-20', 'levels': 2},
        {'first_day': '2026-12-20', 'day': '2026-12-21', 'levels': 0},
      ]);
      await log.opened(next);
      await log.flush();
      expect(api.days, hasLength(2));
    });

    test('a player from an older build is never new', () async {
      const played = {7: LevelRecord(stars: 3, bestMoves: 9, levelSetVersion: 1)};
      store = MemoryAppStore(const AppSnapshot(levels: played, giftsClaimed: {'install:2026-12-01'}));
      var log = open().read(activityProvider);
      await log.opened(today);
      await log.flush();
      expect(log.isNewInstall(today), isFalse);
      expect(api.days.single['first_day'], '2026-12-01');

      secrets = MemorySecretStore();
      store = MemoryAppStore(const AppSnapshot(levels: played));
      log = open().read(activityProvider);
      await log.opened(today);
      expect(log.isNewInstall(today), isFalse);
    });

    test('tuning enrolls on day one, reports the group, and the cached document works offline', () async {
      api.document = {
        'values': {'home_feathers': 30},
        'experiments': [_experiment()],
      };
      var c = open();
      await c.read(activityProvider).opened(today);
      await c.read(tuningProvider.notifier).start(now: today);
      await c.read(activityProvider).flush();
      final hints = c.read(tuningProvider).freeHintsPerDay;
      expect(c.read(tuningProvider).homeFeathers, 30);
      expect(api.days.single['experiments'], 'hints_v1:${hints == 7 ? 'more' : 'control'}');

      api.down = true;
      c = open();
      final later = today.add(const Duration(days: 3));
      await c.read(activityProvider).opened(later);
      await c.read(tuningProvider.notifier).start(now: later);
      expect(c.read(tuningProvider).freeHintsPerDay, hints);
      expect(c.read(tuningProvider).homeFeathers, 30);
    });

    test('forgetting drops past days but does not make the device new again', () async {
      final log = open().read(activityProvider);
      await log.opened(today);
      await log.forget();
      await log.flush();
      expect(api.days, isEmpty);
      expect(log.isNewInstall(today), isFalse);
      expect(secrets.values[ActivityLog.storageKey], contains(dailyPuzzleId(today)));
    });
  });

  group('next goals', () {
    List<NextGoal> goals(int level, {bool played = false, int streak = 0, int feathers = 0, int? price = 100, bool chest = false}) =>
        nextGoals(
            highestCompleted: level, playedToday: played, streak: streak, feathers: feathers,
            nextOutfitPrice: price, chestJustOpened: chest);
    List<(NextGoalKind, int)> brief(List<NextGoal> g) => [for (final x in g) (x.kind, x.count)];

    test('quiet at first, then the chest and an outfit', () {
      expect(goals(2), isEmpty);
      expect(brief(goals(3, feathers: 40)), [(NextGoalKind.phaseChest, 7), (NextGoalKind.outfit, 60)]);
    });

    test('the Daily Song leads: unlock, today, then tomorrow', () {
      expect(brief(goals(12)), [(NextGoalKind.dailyUnlock, 3), (NextGoalKind.phaseChest, 18)]);
      expect(brief(goals(15)).first, (NextGoalKind.dailyToday, 40));
      expect(brief(goals(20, played: true, streak: 3)).first, (NextGoalKind.dailyTomorrow, 4));
    });

    test('after a chest the phase row steps aside, and the last level leaves no phase', () {
      expect(brief(goals(10, chest: true)), [(NextGoalKind.dailyUnlock, 5), (NextGoalKind.outfit, 100)]);
      expect(brief(goals(150, played: true, price: null)), [(NextGoalKind.dailyTomorrow, 1)]);
    });
  });
}
