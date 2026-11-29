import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/account/account_service.dart';
import '../services/api/api_client.dart';
import 'leaderboard.dart';
import 'refresh.dart';
import 'remote_state.dart';
import 'session.dart';
import 'store.dart';

/// What one sync pass did (for tests and debugging).
final class SyncReport {
  const SyncReport({this.pushed = 0, this.dropped = 0, this.kept = 0, this.pulled = false, this.offline = false});
  final int pushed;
  final int dropped;
  final int kept;
  final bool pulled;
  final bool offline;
}

/// Cloud save: drains the outbox to `sync/push` (accepted and rejected leave,
/// deferred stay), sends Daily Song results, then pulls and merges server state.
/// Runs only when the session is online; everything stays queued otherwise.
class SyncEngine {
  SyncEngine(this._ref);
  final Ref _ref;

  Future<SyncReport>? _running;
  DateTime? _lastPull;
  Timer? _kick;

  static const pullEvery = Duration(minutes: 5);

  /// A debounced background pass (after a change worth uploading soon).
  void kick() {
    _kick?.cancel();
    _kick = Timer(const Duration(seconds: 4), () => unawaited(run(pull: false)));
  }

  void dispose() => _kick?.cancel();

  Future<SyncReport> run({bool pull = true, bool forcePull = false}) =>
      _running ??= _run(pull: pull, forcePull: forcePull).whenComplete(() => _running = null);

  Future<SyncReport> _run({required bool pull, required bool forcePull}) async {
    if (!_ref.read(sessionProvider).online) return const SyncReport(offline: true);
    // A queued "Delete my data" must finish first, or a pull would bring the old account back.
    if (await _ref.read(secretStoreProvider).read(pendingDeletionKey) != null) {
      return const SyncReport(offline: true);
    }
    final store = _ref.read(appStoreProvider);
    final api = _ref.read(apiClientProvider);
    var pushed = 0, dropped = 0, kept = 0;
    try {
      // Cloud-save ops, 200 at a time, until the outbox is empty or the server says later.
      while (true) {
        final items = (await store.pendingOutbox()).where((i) => i.isSyncOp).toList();
        if (items.isEmpty) break;
        final byOp = {for (final i in items) i.payload['op_id'] as String?: i};
        final r = await api.post('sync/push', {
          'ops': [
            for (final i in items)
              {
                'op_id': i.payload['op_id'],
                'domain': i.kind,
                'client_ts': i.payload['client_ts'],
                'data': i.payload['data'],
              },
          ],
        });
        if (!r.ok) {
          kept += items.length;
          break;
        }
        final accepted = [for (final id in (r.json['accepted'] as List<dynamic>? ?? const [])) byOp[id]?.id];
        final rejected = [
          for (final x in (r.json['rejected'] as List<dynamic>? ?? const []))
            byOp[(x as Map<String, dynamic>)['op_id']]?.id,
        ];
        final deferred = (r.json['deferred'] as List<dynamic>? ?? const []).length;
        await store.removeOutbox([...accepted.whereType<int>(), ...rejected.whereType<int>()]);
        pushed += accepted.length;
        dropped += rejected.length;
        kept += deferred;
        if (deferred > 0 || accepted.length + rejected.length == 0) break;
      }
      // Daily Song results, one call each.
      for (final i in await store.pendingOutbox()) {
        if (i.isSyncOp) continue;
        final p = i.payload;
        final r = await api.post('daily/${p['puzzle_id']}/result', {
          'moves': p['moves'],
          'duration_ms': p['duration_ms'],
          'arrangement': p['arrangement'],
        });
        if (r.ok || r.permanent) {
          await store.removeOutbox([i.id]);
          r.ok ? pushed++ : dropped++;
          // The player's new rank shows as soon as the server has the result.
          if (r.ok) _ref.invalidate(leaderboardProvider(p['puzzle_id'] as String));
        } else {
          kept++;
          break;
        }
      }
      var pulled = false;
      final due = _lastPull == null || DateTime.now().difference(_lastPull!) >= pullEvery;
      if (pull && (forcePull || due)) pulled = await _pull(store, api);
      return SyncReport(pushed: pushed, dropped: dropped, kept: kept, pulled: pulled);
    } on ApiUnavailable {
      return SyncReport(pushed: pushed, dropped: dropped, kept: kept, offline: true);
    } on Object catch (e) {
      debugPrint('Sync failed: $e');
      return SyncReport(pushed: pushed, dropped: dropped, kept: kept);
    }
  }

  Future<bool> _pull(AppStore store, ApiClient api) async {
    final r = await api.get('sync/pull');
    if (!r.ok) return false;
    _lastPull = DateTime.now();
    final remote = RemoteState.fromJson(r.json);
    // The server balance is only right once every local feather event has uploaded.
    final waiting = (await store.pendingOutbox()).any((i) => i.kind == 'feathers');
    final before = store.snapshot;
    final merged = mergeRemote(before, remote, adoptServerFeathers: !waiting);
    if (_same(before, merged)) return true;
    await store.applyRemote(merged);
    reloadStateFromStore(_ref);
    return true;
  }

  /// Puts this device's progress into the account it just switched to, so nothing is
  /// lost (the server keeps the best of both). Feather ids are stable per account, so a
  /// second seed into the same account never counts twice.
  Future<void> seedAccount(String toUid) async {
    final store = _ref.read(appStoreProvider);
    final s = store.snapshot;
    s.levels.forEach((id, r) {
      if (SyncOps.syncsLevel(id)) store.queueSync('progress', SyncOps.progress(id, r));
    });
    store.queueSync('preferences', SyncOps.preferences(s.settings));
    for (final b in s.discovered) {
      store.queueSync('birdbook', {'species': b.name});
    }
    for (final item in s.ownedItems) {
      store.queueSync('cosmetic', {'item_id': item, 'source': 'feathers'});
    }
    s.equipped.forEach((species, slots) => slots.forEach((slot, item) =>
        store.queueSync('equip', {'species': species.name, 'slot': slot.name, 'item_id': item})));
    final installId = await _ref.read(installIdProvider.future);
    final events = SyncOps.feathers(s.feathers, 'device_merge', null);
    for (var i = 0; i < events.length; i++) {
      store.queueSync('feathers', {...events[i], 'event_id': SyncOps.mergeEventId(toUid, installId, i)});
    }
    await run(forcePull: true);
  }

  static bool _same(AppSnapshot a, AppSnapshot b) =>
      a.feathers == b.feathers &&
      a.currentLevel == b.currentLevel &&
      a.settingsUpdatedAt == b.settingsUpdatedAt &&
      a.discovered.length == b.discovered.length &&
      a.ownedItems.length == b.ownedItems.length &&
      a.ownedPacks.length == b.ownedPacks.length &&
      a.entitlements.length == b.entitlements.length &&
      a.cloudStreak?.current == b.cloudStreak?.current &&
      a.cloudStreak?.lastPuzzleId == b.cloudStreak?.lastPuzzleId &&
      mapEquals(a.levels.map((k, v) => MapEntry(k, '${v.stars}/${v.bestMoves}/${v.levelSetVersion}')),
          b.levels.map((k, v) => MapEntry(k, '${v.stars}/${v.bestMoves}/${v.levelSetVersion}'))) &&
      mapEquals(
          {for (final e in a.equipped.entries) for (final s in e.value.entries) '${e.key.name}.${s.key.name}': s.value},
          {for (final e in b.equipped.entries) for (final s in e.value.entries) '${e.key.name}.${s.key.name}': s.value});
}

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(ref);
  ref.onDispose(engine.dispose);
  return engine;
});
