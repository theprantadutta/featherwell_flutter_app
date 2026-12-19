import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/services/auth/secret_store.dart';
import 'package:featherwell_flutter_app/services/review/store_review.dart';
import 'package:featherwell_flutter_app/services/updates/play_updates.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/state/online.dart';
import 'package:featherwell_flutter_app/state/review.dart';
import 'package:featherwell_flutter_app/state/session.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/state/updates.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

PlayUpdateInfo _info({
  bool available = true,
  int priority = 0,
  bool immediate = true,
  bool flexible = true,
  bool downloaded = false,
}) =>
    PlayUpdateInfo(
        available: available,
        priority: priority,
        immediateAllowed: immediate,
        flexibleAllowed: flexible,
        downloaded: downloaded);

final class _Events implements AnalyticsService {
  final List<(String, Map<String, Object>)> logged = [];
  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async => logged.add((name, params));
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

final class _FakePlay implements PlayUpdates {
  _FakePlay(this.info);
  PlayUpdateInfo? info;
  PlayUpdateResult result = PlayUpdateResult.success;
  int immediates = 0, flexibles = 0, completes = 0;
  @override
  Future<PlayUpdateInfo?> check() async => info;
  @override
  Future<PlayUpdateResult> immediate() async {
    immediates++;
    return result;
  }

  @override
  Future<bool> flexible() async {
    flexibles++;
    return true;
  }

  @override
  Future<void> completeFlexible() async => completes++;
}

final class _FakeReview implements StoreReview {
  bool available = true;
  int requests = 0, listings = 0;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<void> request() async => requests++;
  @override
  Future<void> openListing() async => listings++;
}

void main() {
  final now = DateTime(2026, 12, 11, 12);

  group('Play update decision', () {
    test('a routine update is offered; nothing when Play cannot answer', () {
      expect(decidePlayUpdate(_info(), now: now), PlayUpdateFlow.offer);
      expect(decidePlayUpdate(null, now: now), PlayUpdateFlow.none);
      expect(decidePlayUpdate(_info(available: false), now: now), PlayUpdateFlow.none);
      expect(decidePlayUpdate(_info(immediate: false, flexible: false), now: now), PlayUpdateFlow.none);
    });

    test('"Later" holds the offer for its snooze; priority 4 cuts through it', () {
      final until = now.add(const Duration(hours: 3));
      expect(decidePlayUpdate(_info(), now: now, snoozedUntil: until), PlayUpdateFlow.none);
      expect(decidePlayUpdate(_info(), now: now.add(const Duration(hours: 4)), snoozedUntil: until),
          PlayUpdateFlow.offer);
      expect(decidePlayUpdate(_info(priority: 4), now: now, snoozedUntil: until), PlayUpdateFlow.urgent);
      expect(decidePlayUpdate(_info(priority: 4, immediate: false), now: now), PlayUpdateFlow.offer);
    });

    test('a finished download installs first', () {
      expect(decidePlayUpdate(_info(available: false, downloaded: true), now: now),
          PlayUpdateFlow.installDownloaded);
    });
  });

  group('Play update controller', () {
    late _FakePlay play;
    late _Events events;
    late MemorySecretStore secrets;
    late ProviderContainer c;

    ProviderContainer make() => ProviderContainer(overrides: [
          playUpdatesProvider.overrideWithValue(play),
          analyticsProvider.overrideWithValue(events),
          secretStoreProvider.overrideWithValue(secrets),
        ]);

    setUp(() {
      play = _FakePlay(_info());
      events = _Events();
      secrets = MemorySecretStore();
      c = make();
      addTearDown(c.dispose);
    });

    test('checks once a session; urgent runs Play\'s update straight away', () async {
      play.info = _info(priority: 5);
      final updates = c.read(playUpdateControllerProvider);
      expect(await updates.checkOnce(now: now), PlayUpdateFlow.urgent);
      expect(await updates.checkOnce(now: now), PlayUpdateFlow.urgent);
      expect(play.immediates, 1);
      expect(events.logged.map((e) => e.$2['stage']), ['urgent', 'immediate_result']);
      expect(events.logged.every((e) => e.$1 == 'play_update'), isTrue);
    });

    test('a waiting download installs on Home', () async {
      play.info = _info(downloaded: true);
      expect(await c.read(playUpdateControllerProvider).checkOnce(now: now), PlayUpdateFlow.installDownloaded);
      expect(play.completes, 1);
    });

    test('Later snoozes for a day in a new session; a backed-out update counts as Later', () async {
      final updates = c.read(playUpdateControllerProvider);
      expect(await updates.checkOnce(now: now), PlayUpdateFlow.offer);
      await updates.snooze(now: now);
      final next = make();
      addTearDown(next.dispose);
      expect(await next.read(playUpdateControllerProvider).checkOnce(now: now.add(const Duration(hours: 1))),
          PlayUpdateFlow.none);

      play.result = PlayUpdateResult.denied;
      secrets.values.clear();
      final third = make();
      addTearDown(third.dispose);
      final u = third.read(playUpdateControllerProvider);
      await u.checkOnce(now: now);
      await u.accept(now: now);
      expect(play.immediates, 1);
      expect(secrets.values, isNotEmpty);
    });

    test('Update now falls back to a background download when Play forbids the full screen', () async {
      play.info = _info(immediate: false);
      final updates = c.read(playUpdateControllerProvider);
      await updates.checkOnce(now: now);
      await updates.accept(now: now);
      expect(play.flexibles, 1);
      expect(play.immediates, 0);
    });

    test('a required update uses Play when it can, otherwise the store page', () async {
      final updates = c.read(playUpdateControllerProvider);
      expect(await updates.required(), isTrue);
      play.info = null;
      final other = make();
      addTearDown(other.dispose);
      expect(await other.read(playUpdateControllerProvider).required(), isFalse);
    });
  });

  group('backend release policy', () {
    final json = {'min_supported_build': 3, 'latest_build': 5};
    test('Android ignores the latest build (Play offers it) but keeps the minimum', () {
      expect(AppUpdateNotifier.decide(4, json, android: true), isA<UpToDate>());
      expect(AppUpdateNotifier.decide(2, json, android: true), isA<UpdateRequired>());
    });
    test('a snoozed iOS notice stays hidden; a required update never does', () {
      expect(AppUpdateNotifier.decide(4, json, snoozed: true), isA<UpToDate>());
      expect(AppUpdateNotifier.decide(2, json, snoozed: true), isA<UpdateRequired>());
    });
  });

  group('review prompt', () {
    late _FakeReview review;

    ProviderContainer make({int levels = 6, Set<String> gifts = const {'install:2026-12-01'}}) {
      final store = MemoryAppStore(AppSnapshot(
        levels: {
          for (var i = 1; i <= levels; i++) i: const LevelRecord(stars: 3, bestMoves: 5, levelSetVersion: 1),
        },
        giftsClaimed: gifts,
      ));
      final c = ProviderContainer(overrides: [
        appStoreProvider.overrideWithValue(store),
        storeReviewProvider.overrideWithValue(review),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    setUp(() => review = _FakeReview());

    test('asks only after a happy moment, then waits 60 days', () async {
      final c = make();
      final r = c.read(reviewControllerProvider);
      expect(await r.maybeAsk(now: now), isFalse);
      r.noteHappyMoment();
      expect(await r.maybeAsk(now: now), isTrue);
      expect(review.requests, 1);
      r.noteHappyMoment();
      expect(await r.maybeAsk(now: now.add(const Duration(days: 30))), isFalse);
      expect(await r.maybeAsk(now: now.add(const Duration(days: 61))), isTrue);
      expect(review.requests, 2);
    });

    test('needs 5 levels and a day since install, and a store that can show it', () async {
      final few = make(levels: 4).read(reviewControllerProvider)..noteHappyMoment();
      expect(await few.maybeAsk(now: now), isFalse);
      final fresh = make(gifts: {'install:2026-12-11'}).read(reviewControllerProvider)..noteHappyMoment();
      expect(await fresh.maybeAsk(now: now), isFalse);
      review.available = false;
      // iOS asks from level 3 on the first day; nothing earlier.
      final ios = make(levels: 3, gifts: {'install:2026-12-11'}).read(reviewControllerProvider);
      expect(ios.due(now, ios: true), isFalse, reason: 'no happy moment yet');
      ios.noteHappyMoment();
      expect(ios.due(now, ios: true), isTrue);
      expect(ios.due(now, ios: false), isFalse);
      expect((make(levels: 2).read(reviewControllerProvider)..noteHappyMoment()).due(now, ios: true), isFalse);
      final unavailable = make().read(reviewControllerProvider)..noteHappyMoment();
      expect(await unavailable.maybeAsk(now: now), isFalse);
      expect(unavailable.pending, isTrue);
      expect(review.requests, 0);
    });

    test('the Settings row opens the store page', () async {
      await make().read(reviewControllerProvider).openStorePage();
      expect(review.listings, 1);
    });
  });
}
