import 'dart:async';

import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/services/account/account_service.dart';
import 'package:featherwell_flutter_app/services/api/api_client.dart';
import 'package:featherwell_flutter_app/services/auth/auth_gateway.dart';
import 'package:featherwell_flutter_app/services/auth/secret_store.dart';
import 'package:featherwell_flutter_app/services/notifications/notification_service.dart';
import 'package:featherwell_flutter_app/services/purchases/api_receipt_verifier.dart';
import 'package:featherwell_flutter_app/services/purchases/receipt_verifier.dart';
import 'package:featherwell_flutter_app/services/push/push_messaging.dart';
import 'package:featherwell_flutter_app/state/online.dart';
import 'package:featherwell_flutter_app/state/remote_state.dart';
import 'package:featherwell_flutter_app/state/session.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/state/sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Handler = ApiResponse Function(String method, String path, Object? body);

/// Records every call; [handler] answers, [down] simulates no network.
final class _FakeApi implements ApiClient {
  _FakeApi(this.handler);
  _Handler handler;
  bool down = false;
  final List<(String, String, Object?)> calls = [];

  Future<ApiResponse> _call(String method, String path, Object? body) async {
    calls.add((method, path, body));
    if (down) throw const ApiUnavailable('offline');
    return handler(method, path, body);
  }

  @override
  Future<ApiResponse> get(String path, {bool auth = true}) => _call('GET', path, null);
  @override
  Future<ApiResponse> post(String path, Object? body, {bool auth = true}) => _call('POST', path, body);
  @override
  Future<ApiResponse> put(String path, Object? body, {bool auth = true}) => _call('PUT', path, body);
  @override
  Future<ApiResponse> delete(String path, {Object? body, bool auth = true}) => _call('DELETE', path, body);

  Iterable<String> paths(String method) => calls.where((c) => c.$1 == method).map((c) => c.$2);
}

final class _FakeAuth implements AuthGateway {
  AuthUser? user;
  SignInOutcome googleOutcome = SignInOutcome.linked;
  String? googleUid;
  var signOuts = 0;

  @override
  AuthUser? get current => user;
  @override
  Future<AuthUser> signInAnonymously() async => user = const AuthUser(uid: 'anon-1', isAnonymous: true);
  @override
  Future<String?> idToken({bool forceRefresh = false}) async =>
      user == null ? null : 'id-${user!.isAnonymous ? 'a' : 'g'}-${user!.uid}';
  @override
  Future<SignInOutcome> signInWithGoogle() async {
    if (googleOutcome == SignInOutcome.linked) {
      user = AuthUser(uid: user!.uid, isAnonymous: false, email: 'ana@example.com');
    } else if (googleOutcome == SignInOutcome.switched) {
      user = AuthUser(uid: googleUid!, isAnonymous: false, email: 'ana@example.com');
    }
    return googleOutcome;
  }

  @override
  Future<SignInOutcome> signInWithApple() async => SignInOutcome.canceled;

  @override
  Future<bool> prepareAccountDeletion() async => true;

  @override
  Future<SignInOutcome> signInWithEmail(String email, String password) async {
    if (password != 'right') return SignInOutcome.wrongCredentials;
    user = const AuthUser(uid: 'review-1', isAnonymous: false, email: 'test.user@featherwell.pranta.dev');
    return SignInOutcome.switched;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    user = null;
  }
}

final class _FakePush implements PushMessaging {
  bool allowed = true;
  @override
  Future<bool> authorized() async => allowed;
  @override
  Future<String?> token() async => 'fcm-token';
  @override
  Stream<String> get tokenRefreshes => const Stream.empty();
  @override
  Stream<ForegroundPush> get foreground => const Stream.empty();
  @override
  Stream<NoteTap> get taps => const Stream.empty();
  @override
  Future<NoteTap?> launchTap() async => null;
}

/// The API's auth answer for whichever Firebase uid is signed in.
ApiResponse _authAnswer(Object? body) {
  final token = (body! as Map)['firebase_token'] as String;
  final anonymous = token.startsWith('id-a-');
  final uid = token.substring(5);
  return ApiResponse(200, {
    'user_id': 'user-$uid',
    'access_token': 'jwt-$uid',
    'username': 'CozyRobin4821',
    'is_anonymous': anonymous,
    'auth_provider': anonymous ? 'anonymous' : 'google',
    'email': anonymous ? null : 'ana@example.com',
  });
}

ApiResponse _default(String method, String path, Object? body) {
  if (path == 'auth/firebase') return _authAnswer(body);
  if (path == 'sync/push') {
    final ops = ((body! as Map)['ops'] as List).cast<Map<String, Object?>>();
    return ApiResponse(200, {'accepted': [for (final o in ops) o['op_id']], 'rejected': [], 'deferred': []});
  }
  if (path == 'sync/pull') return const ApiResponse(200, {'progress': [], 'feathers': 0});
  return const ApiResponse(204, null);
}

({ProviderContainer c, _FakeApi api, _FakeAuth auth, MemoryAppStore store, MemorySecretStore secrets, _FakePush push})
    _setup({_Handler handler = _default, AppSnapshot snapshot = const AppSnapshot()}) {
  final api = _FakeApi(handler);
  final auth = _FakeAuth();
  final store = MemoryAppStore(snapshot);
  final secrets = MemorySecretStore();
  final push = _FakePush();
  final c = ProviderContainer(overrides: [
    apiClientProvider.overrideWithValue(api),
    authGatewayProvider.overrideWithValue(auth),
    secretStoreProvider.overrideWithValue(secrets),
    appStoreProvider.overrideWithValue(store),
    pushProvider.overrideWithValue(push),
  ]);
  addTearDown(c.dispose);
  return (c: c, api: api, auth: auth, store: store, secrets: secrets, push: push);
}

void main() {
  group('session', () {
    test('signs in anonymously in the background and exchanges for our JWT', () async {
      final t = _setup();
      await t.c.read(sessionProvider.notifier).start();
      final s = t.c.read(sessionProvider);
      expect(s.online, isTrue);
      expect(s.signedIn, isFalse, reason: 'anonymous is not "signed in"');
      expect(s.user!.id, 'user-anon-1');
      expect(await t.c.read(sessionProvider.notifier).accessToken(), 'jwt-anon-1');
    });

    test('offline: stays offline without throwing, play is never blocked', () async {
      final t = _setup();
      t.api.down = true;
      await t.c.read(sessionProvider.notifier).start();
      expect(t.c.read(sessionProvider).status, SessionStatus.offline);
    });

    test('Google linking keeps the uid, so no account seeding happens', () async {
      final t = _setup();
      await t.c.read(sessionProvider.notifier).start();
      final changes = <(String?, String)>[];
      t.c.read(sessionProvider.notifier).onAccountChanged.add((f, to) async => changes.add((f, to)));
      expect(await t.c.read(sessionProvider.notifier).signInWithGoogle(), SignInOutcome.linked);
      expect(t.c.read(sessionProvider).signedIn, isTrue);
      expect(changes, isEmpty);
    });

    test('switching to an existing Google account reports the change', () async {
      final t = _setup();
      t.auth
        ..googleOutcome = SignInOutcome.switched
        ..googleUid = 'google-9';
      await t.c.read(sessionProvider.notifier).start();
      final changes = <(String?, String)>[];
      t.c.read(sessionProvider.notifier).onAccountChanged.add((f, to) async => changes.add((f, to)));
      expect(await t.c.read(sessionProvider.notifier).signInWithGoogle(), SignInOutcome.switched);
      expect(changes, [('anon-1', 'google-9')]);
      expect(t.c.read(sessionProvider).user!.id, 'user-google-9');
    });

    test('review-account email sign-in: a wrong password changes nothing', () async {
      final t = _setup();
      await t.c.read(sessionProvider.notifier).start();
      final s = t.c.read(sessionProvider.notifier);
      expect(await s.signInWithEmail('test.user@featherwell.pranta.dev', 'nope'), SignInOutcome.wrongCredentials);
      expect(t.c.read(sessionProvider).signedIn, isFalse);
      expect(await s.signInWithEmail('test.user@featherwell.pranta.dev', 'right'), SignInOutcome.switched);
      expect(t.c.read(sessionProvider).signedIn, isTrue);
    });

    test('a taken username is reported, not thrown', () async {
      final t = _setup(handler: (m, p, b) => p == 'users/me/username' ? const ApiResponse(409, null) : _default(m, p, b));
      await t.c.read(sessionProvider.notifier).start();
      expect(await t.c.read(sessionProvider.notifier).setUsername('Peacock88'), 'taken');
    });
  });

  group('sync', () {
    test('accepted and rejected ops leave the outbox, deferred ones stay', () async {
      final t = _setup(handler: (m, p, b) {
        if (p != 'sync/push') return _default(m, p, b);
        final ops = ((b! as Map)['ops'] as List).cast<Map<String, Object?>>();
        return ApiResponse(200, {
          'accepted': [ops[0]['op_id']],
          'rejected': [
            {'op_id': ops[1]['op_id'], 'reason': 'invalid_data'},
          ],
          'deferred': [
            {'op_id': ops[2]['op_id'], 'reason': 'play_unavailable'},
          ],
        });
      });
      t.store
        ..saveDiscovered(Species.robin)
        ..saveDiscovered(Species.owl)
        ..saveDiscovered(Species.finch);
      await t.c.read(sessionProvider.notifier).start();
      final report = await t.c.read(syncEngineProvider).run(pull: false);
      expect(report.pushed, 1);
      expect(report.dropped, 1);
      expect(report.kept, 1);
      final left = await t.store.pendingOutbox();
      expect(left.single.payload['data'], {'species': 'finch'});
    });

    test('offline: nothing is sent and the outbox is untouched', () async {
      final t = _setup();
      t.store.saveDiscovered(Species.robin);
      final report = await t.c.read(syncEngineProvider).run();
      expect(report.offline, isTrue);
      expect(await t.store.pendingOutbox(), hasLength(1));
      expect(t.api.paths('POST'), isNot(contains('sync/push')));
    });

    test('Daily Song results go to their own endpoint', () async {
      final t = _setup();
      t.store.saveDaily(DailyRecord(
        puzzleId: '2026-11-28',
        moves: 31,
        durationMs: 184000,
        arrangement: const [(Species.robin, 3)],
        completedAt: DateTime(2026, 11, 28),
      ));
      await t.c.read(sessionProvider.notifier).start();
      await t.c.read(syncEngineProvider).run(pull: false);
      final call = t.api.calls.firstWhere((c) => c.$2 == 'daily/2026-11-28/result');
      expect(call.$3, {
        'moves': 31,
        'duration_ms': 184000,
        'arrangement': [
          ['robin', 3],
        ],
      });
      expect(await t.store.pendingOutbox(), isEmpty);
    });

    test('a pending account deletion blocks sync, so old data never comes back', () async {
      final t = _setup();
      await t.c.read(sessionProvider.notifier).start();
      await t.secrets.write(pendingDeletionKey, '1');
      t.store.saveDiscovered(Species.robin);
      final report = await t.c.read(syncEngineProvider).run();
      expect(report.offline, isTrue);
      expect(t.api.paths('GET'), isNot(contains('sync/pull')));
    });
  });

  test('seeding feather ids stay within the 64-character API limit', () {
    final uid = 'A' * 128;
    final install = 'f' * 32;
    expect(SyncOps.mergeEventId(uid, install, 12).length, lessThanOrEqualTo(64));
    expect(SyncOps.mergeEventId('abc', install, 0), SyncOps.mergeEventId('abc', install, 0));
  });

  group('merge', () {
    const local = AppSnapshot(
      levels: {
        1: LevelRecord(stars: 2, bestMoves: 10, levelSetVersion: 1),
        2: LevelRecord(stars: 3, bestMoves: 8, levelSetVersion: 1),
      },
      currentLevel: 3,
      feathers: 50,
      discovered: {Species.robin},
    );

    test('stars only rise, best moves only fall, sets are unions', () {
      const remote = RemoteState(
        levels: {
          1: LevelRecord(stars: 3, bestMoves: 12, levelSetVersion: 1),
          2: LevelRecord(stars: 1, bestMoves: 6, levelSetVersion: 1),
          4: LevelRecord(stars: 2, bestMoves: 20, levelSetVersion: 1),
        },
        birdbook: {Species.owl},
        feathers: 900,
      );
      final m = mergeRemote(local, remote, adoptServerFeathers: true);
      expect(m.levels[1]!.stars, 3);
      expect(m.levels[1]!.bestMoves, 10);
      expect(m.levels[2]!.stars, 3);
      expect(m.levels[2]!.bestMoves, 6);
      expect(m.currentLevel, 5);
      expect(m.discovered, {Species.robin, Species.owl});
      expect(m.feathers, 900);
    });

    test('the server feather balance waits while local feather events are unsent', () {
      final m = mergeRemote(local, const RemoteState(feathers: 900), adoptServerFeathers: false);
      expect(m.feathers, 50);
    });

    test('settings are last-write-wins', () {
      final older = local.copyWith(settingsUpdatedAt: DateTime.utc(2026, 11, 28, 10));
      final remote = RemoteState(settings: const Settings(music: false), settingsUpdatedAt: DateTime.utc(2026, 11, 28, 9));
      expect(mergeRemote(older, remote, adoptServerFeathers: false).settings.music, isTrue);
      final newer = RemoteState(settings: const Settings(music: false), settingsUpdatedAt: DateTime.utc(2026, 11, 28, 11));
      expect(mergeRemote(older, newer, adoptServerFeathers: false).settings.music, isFalse);
    });

    test('smooth motion stays this device\'s choice when newer cloud settings win', () {
      final mine = local.copyWith(
          settings: const Settings(highRefreshRate: false), settingsUpdatedAt: DateTime.utc(2026, 11, 28, 10));
      final newer = RemoteState(settings: const Settings(music: false), settingsUpdatedAt: DateTime.utc(2026, 11, 28, 11));
      final m = mergeRemote(mine, newer, adoptServerFeathers: false);
      expect(m.settings.music, isFalse);
      expect(m.settings.highRefreshRate, isFalse);
      expect(SyncOps.preferences(m.settings).keys, isNot(contains('high_refresh_rate')));
    });
  });

  group('push tokens', () {
    test('registered only when notifications are allowed and the session is online', () async {
      final t = _setup();
      final online = t.c.read(onlineProvider);
      await online.registerPushToken();
      expect(t.api.paths('POST'), isNot(contains('users/me/push-token')), reason: 'offline');
      await t.c.read(sessionProvider.notifier).start();
      t.push.allowed = false;
      await online.registerPushToken();
      expect(t.api.paths('POST'), isNot(contains('users/me/push-token')), reason: 'not allowed');
      t.push.allowed = true;
      await online.registerPushToken();
      final call = t.api.calls.lastWhere((c) => c.$2 == 'users/me/push-token');
      expect((call.$3! as Map)['token'], 'fcm-token');
      expect((call.$3! as Map).containsKey('route'), isFalse);
    });
  });

  group('purchases verify', () {
    Future<VerifyOutcome> verifyWith(ApiResponse answer, {bool online = true}) {
      final api = _FakeApi((m, p, b) => answer);
      return ApiReceiptVerifier(api: api, online: () => online).verify(const ReceiptPayload(
        platform: 'android',
        productId: 'pack_knits',
        transactionId: 't1',
        receiptData: 'token',
        purchaseToken: 'token',
      ));
    }

    test('maps the server status to the purchase flow', () async {
      expect(await verifyWith(const ApiResponse(200, {'status': 'verified'})), VerifyOutcome.granted);
      expect(await verifyWith(const ApiResponse(200, {'status': 'pending'})), VerifyOutcome.pending);
      expect(await verifyWith(const ApiResponse(200, {'status': 'rejected', 'reason': 'invalid'})), VerifyOutcome.rejected);
      expect(await verifyWith(const ApiResponse(200, {'status': 'unverifiable'})), VerifyOutcome.transient);
      expect(await verifyWith(const ApiResponse(503, null)), VerifyOutcome.transient);
      expect(await verifyWith(const ApiResponse(200, {'status': 'verified'}), online: false), VerifyOutcome.transient);
    });
  });

  group('account deletion', () {
    test('offline: the deletion is remembered, then sent once online', () async {
      final api = _FakeApi((m, p, b) => const ApiResponse(204, null))..down = true;
      final secrets = MemorySecretStore();
      final service = ApiAccountService(api: api, secrets: secrets, signedIn: () => true);
      expect(await service.deleteAccount(), AccountDeletionResult.queued);
      expect(await secrets.read(pendingDeletionKey), '1');
      api.down = false;
      expect(await service.retryPendingDeletion(), isTrue);
      expect(api.paths('DELETE'), contains('users/me'));
      expect(await secrets.read(pendingDeletionKey), isNull);
    });
  });

  group('app release', () {
    test('below the minimum must update; below latest gets a nudge', () {
      final json = {'min_supported_build': 3, 'latest_build': 5, 'message': 'New birds!'};
      expect(AppUpdateNotifier.decide(2, json), isA<UpdateRequired>());
      expect(AppUpdateNotifier.decide(4, json), isA<UpdateAvailable>());
      expect(AppUpdateNotifier.decide(5, json), isA<UpToDate>());
    });
  });
}
