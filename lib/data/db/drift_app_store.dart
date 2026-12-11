import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../engine/model/species.dart';
import '../../state/remote_state.dart';
import '../../state/settings.dart';
import '../../state/store.dart';
import '../cosmetics/catalog.dart';
import 'app_database.dart';

const _metaCurrentLevel = 'current_level';
const _metaFeathers = 'feathers';
const _metaStreakCurrent = 'cloud_streak_current';
const _metaStreakBest = 'cloud_streak_best';
const _metaStreakLast = 'cloud_streak_last';

/// SQLite persistence behind every notifier. The snapshot is loaded once;
/// each save updates it immediately and writes in the background, never
/// throwing and never blocking gameplay.
final class DriftAppStore implements AppStore {
  DriftAppStore._(this.db, this._snapshot);

  final AppDatabase db;
  AppSnapshot _snapshot;
  Future<void> _queue = Future.value();

  @override
  AppSnapshot get snapshot => _snapshot;

  static Future<DriftAppStore> open({QueryExecutor? executor}) async {
    final db = AppDatabase(executor ?? driftDatabase(name: 'featherwell'));
    return DriftAppStore._(db, await _load(db));
  }

  /// Waits for every queued write (tests and shutdown).
  Future<void> flush() => _queue;

  Future<void> close() async {
    await flush();
    await db.close();
  }

  static Future<AppSnapshot> _load(AppDatabase db) async {
    final settingsRows = await db.select(db.settingsEntries).get();
    final kv = {for (final r in settingsRows) r.key: r.value};
    DateTime? settingsAt;
    for (final r in settingsRows) {
      if (settingsAt == null || r.updatedAt.isAfter(settingsAt)) settingsAt = r.updatedAt;
    }
    final meta = {
      for (final r in await db.select(db.meta).get()) r.key: r.value,
    };
    final levels = {
      for (final r in await db.select(db.levelProgress).get())
        r.levelId: LevelRecord(
          stars: r.stars,
          bestMoves: r.bestMoves,
          levelSetVersion: r.levelSetVersion,
        ),
    };
    final sum = db.featherLedger.delta.sum();
    final total = await (db.selectOnly(db.featherLedger)..addColumns([sum]))
        .map((r) => r.read(sum) ?? 0)
        .getSingle();
    final equipped = <Species, Map<AccessorySlot, String>>{};
    for (final r in await db.select(db.cosmeticsEquipped).get()) {
      final slot = AccessorySlot.values.asNameMap()[r.slot == 'hat' ? 'head' : r.slot];
      if (slot == null || r.species >= Species.values.length) continue;
      (equipped[Species.values[r.species]] ??= {})[slot] = r.itemId;
    }
    return AppSnapshot(
      settings: _settingsFrom(kv),
      settingsUpdatedAt: settingsAt?.toUtc(),
      currentLevel: meta[_metaCurrentLevel] ?? 1,
      levels: levels,
      feathers: total,
      discovered: {
        for (final r in await db.select(db.birdbook).get())
          if (r.species < Species.values.length) Species.values[r.species],
      },
      ownedItems: {
        for (final r in await db.select(db.cosmeticsOwned).get()) r.itemId,
      },
      ownedPacks: {
        for (final r in await db.select(db.packsOwned).get())
          ?OutfitPack.values.asNameMap()[r.pack],
      },
      equipped: equipped,
      dailies: {
        for (final r in await db.select(db.dailyResults).get())
          r.puzzleId: DailyRecord(
            puzzleId: r.puzzleId,
            moves: r.moves,
            durationMs: r.durationMs,
            arrangement: decodeArrangement(r.arrangement),
            completedAt: r.completedAt,
          ),
      },
      hintsUsedOn: {
        for (final r in await db.select(db.hintAllowance).get()) r.date: r.used,
      },
      giftsClaimed: {for (final r in await db.select(db.gifts).get()) r.key},
      entitlements: {
        for (final r in await db.select(db.entitlements).get()) r.productId,
      },
      cloudStreak: _streakFrom(meta),
    );
  }

  // The last day is stored as yyyymmdd because meta values are integers.
  static CloudStreak? _streakFrom(Map<String, int> meta) {
    final last = meta[_metaStreakLast];
    if (last == null) return null;
    final id = '${last ~/ 10000}-${(last ~/ 100 % 100).toString().padLeft(2, '0')}-${(last % 100).toString().padLeft(2, '0')}';
    return CloudStreak(current: meta[_metaStreakCurrent] ?? 0, best: meta[_metaStreakBest] ?? 0, lastPuzzleId: id);
  }

  // Snapshot helpers.

  void _update({
    Settings? settings,
    int? currentLevel,
    Map<int, LevelRecord>? levels,
    int? feathers,
    Set<Species>? discovered,
    Set<String>? ownedItems,
    Set<OutfitPack>? ownedPacks,
    Map<Species, Map<AccessorySlot, String>>? equipped,
    Map<String, DailyRecord>? dailies,
    Map<String, int>? hintsUsedOn,
    Set<String>? giftsClaimed,
    Set<String>? entitlements,
    DateTime? settingsUpdatedAt,
  }) {
    final s = _snapshot;
    _snapshot = AppSnapshot(
      settings: settings ?? s.settings,
      settingsUpdatedAt: settingsUpdatedAt ?? s.settingsUpdatedAt,
      currentLevel: currentLevel ?? s.currentLevel,
      levels: levels ?? s.levels,
      feathers: feathers ?? s.feathers,
      discovered: discovered ?? s.discovered,
      ownedItems: ownedItems ?? s.ownedItems,
      ownedPacks: ownedPacks ?? s.ownedPacks,
      equipped: equipped ?? s.equipped,
      dailies: dailies ?? s.dailies,
      hintsUsedOn: hintsUsedOn ?? s.hintsUsedOn,
      giftsClaimed: giftsClaimed ?? s.giftsClaimed,
      entitlements: entitlements ?? s.entitlements,
    );
  }

  /// Serializes writes in order; failures are logged and swallowed.
  void _write(String what, Future<void> Function() op) {
    _queue = _queue.then((_) async {
      try {
        await op();
      } on Object catch (e, st) {
        developer.log('store write "$what" failed: $e',
            name: 'featherwell.store', error: e, stackTrace: st);
      }
    });
  }

  @override
  Future<void> eraseAll() {
    _snapshot = const AppSnapshot();
    // Runs after pending writes so nothing lands once the tables are empty.
    final done = _queue.then((_) => db.transaction(() async {
          for (final table in db.allTables) {
            await db.delete(table).go();
          }
        }));
    _queue = done.catchError((Object e, StackTrace st) {
      developer.log('store erase failed: $e',
          name: 'featherwell.store', error: e, stackTrace: st);
    });
    return done;
  }

  Future<void> _outbox(String kind, Map<String, Object?> payload) =>
      db.into(db.syncOutbox).insert(SyncOutboxCompanion.insert(
            kind: kind,
            payload: jsonEncode(payload),
            createdAt: DateTime.now(),
          ));

  Future<void> _op(String domain, Map<String, Object?> data, [DateTime? at]) =>
      _outbox(domain, SyncOps.op(data, at));

  // AppStore.

  @override
  void saveSettings(Settings settings) {
    final now = DateTime.now().toUtc();
    _update(settings: settings, settingsUpdatedAt: now);
    _write('settings', () => db.transaction(() async {
          for (final e in _settingsTo(settings).entries) {
            await db.into(db.settingsEntries).insertOnConflictUpdate(
                SettingsEntriesCompanion.insert(
                    key: e.key, value: e.value, updatedAt: now));
          }
          await _op('preferences', SyncOps.preferences(settings), now);
        }));
  }

  @override
  void saveCurrentLevel(int id) {
    _update(currentLevel: id);
    _write('current level', () => db.into(db.meta).insertOnConflictUpdate(
        MetaCompanion.insert(key: _metaCurrentLevel, value: id)));
  }

  @override
  void saveLevel(int id, LevelRecord record) {
    _update(levels: {..._snapshot.levels, id: record});
    final now = DateTime.now();
    _write('level $id', () => db.transaction(() async {
          await db.into(db.levelProgress).insertOnConflictUpdate(
              LevelProgressCompanion.insert(
                levelId: Value(id),
                stars: record.stars,
                bestMoves: record.bestMoves,
                levelSetVersion: record.levelSetVersion,
                updatedAt: now,
              ));
          if (SyncOps.syncsLevel(id)) await _op('progress', SyncOps.progress(id, record));
        }));
  }

  @override
  void addFeathers(int delta, {required String reason, String? ref}) {
    final total = _snapshot.feathers + delta;
    _update(feathers: total);
    final now = DateTime.now();
    _write('feathers', () => db.transaction(() async {
          await db.into(db.featherLedger).insert(FeatherLedgerCompanion.insert(
              delta: delta, reason: reason, ref: Value(ref), at: now));
          await db.into(db.meta).insertOnConflictUpdate(
              MetaCompanion.insert(key: _metaFeathers, value: total));
          for (final event in SyncOps.feathers(delta, reason, ref)) {
            await _op('feathers', event);
          }
        }));
  }

  @override
  void saveDiscovered(Species species) {
    _update(discovered: {..._snapshot.discovered, species});
    _write('birdbook', () async {
      await db.into(db.birdbook).insertOnConflictUpdate(
          BirdbookCompanion.insert(species: Value(species.index), discoveredAt: DateTime.now()));
      await _op('birdbook', {'species': species.name});
    });
  }

  @override
  void saveOwnedItem(String itemId, {String source = 'feathers'}) {
    _update(ownedItems: {..._snapshot.ownedItems, itemId});
    _write('owned item', () async {
      await db.into(db.cosmeticsOwned).insertOnConflictUpdate(CosmeticsOwnedCompanion.insert(itemId: itemId));
      await _op('cosmetic', {'item_id': itemId, 'source': source});
    });
  }

  @override
  void saveOwnedPack(OutfitPack pack) {
    _update(ownedPacks: {..._snapshot.ownedPacks, pack});
    _write('owned pack', () => db.into(db.packsOwned)
        .insertOnConflictUpdate(PacksOwnedCompanion.insert(pack: pack.name)));
  }

  @override
  void saveEquipped(Species species, AccessorySlot slot, String? itemId) {
    final perSpecies = {...?_snapshot.equipped[species]};
    if (itemId == null) {
      perSpecies.remove(slot);
    } else {
      perSpecies[slot] = itemId;
    }
    _update(equipped: {..._snapshot.equipped, species: perSpecies});
    _write('equipped', () async {
      if (itemId == null) {
        await (db.delete(db.cosmeticsEquipped)
              ..where((t) =>
                  t.species.equals(species.index) & t.slot.equals(slot.name)))
            .go();
      } else {
        await db.into(db.cosmeticsEquipped).insertOnConflictUpdate(
            CosmeticsEquippedCompanion.insert(
                species: species.index, slot: slot.name, itemId: itemId));
      }
      await _op('equip', {'species': species.name, 'slot': slot.name, 'item_id': itemId});
    });
  }

  @override
  void saveDaily(DailyRecord record) {
    _update(dailies: {..._snapshot.dailies, record.puzzleId: record});
    _write('daily', () => db.transaction(() async {
          await db.into(db.dailyResults).insertOnConflictUpdate(
              DailyResultsCompanion.insert(
                puzzleId: record.puzzleId,
                moves: record.moves,
                durationMs: record.durationMs,
                arrangement: encodeArrangement(record.arrangement),
                completedAt: record.completedAt,
              ));
          await _outbox(dailyResultKind, SyncOps.dailyResult(record));
        }));
  }

  @override
  void saveHintsUsed(String date, int count) {
    _update(hintsUsedOn: {..._snapshot.hintsUsedOn, date: count});
    _write('hints', () => db.into(db.hintAllowance).insertOnConflictUpdate(
        HintAllowanceCompanion.insert(date: date, used: count)));
  }

  @override
  void saveGift(String key) {
    _update(giftsClaimed: {..._snapshot.giftsClaimed, key});
    _write('gift', () =>
        db.into(db.gifts).insertOnConflictUpdate(GiftsCompanion.insert(key: key)));
  }

  @override
  void saveEntitlement(String productId) {
    _update(entitlements: {..._snapshot.entitlements, productId});
    _write('entitlement', () => db.into(db.entitlements).insertOnConflictUpdate(
        EntitlementsCompanion.insert(productId: productId, grantedAt: DateTime.now())));
  }

  @override
  void queueReceipt(Map<String, Object?> receipt) =>
      _write('receipt', () => _op('purchase', receipt));

  @override
  void queueSync(String domain, Map<String, Object?> data) =>
      _write('sync $domain', () => _op(domain, data));

  @override
  void queueDailyResult(DailyRecord record) =>
      _write('daily result', () => _outbox(dailyResultKind, SyncOps.dailyResult(record)));

  @override
  Future<List<OutboxItem>> pendingOutbox({int limit = 200}) async {
    await _queue;
    final rows = await (db.select(db.syncOutbox)
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(limit))
        .get();
    return [
      for (final r in rows)
        OutboxItem(id: r.id, kind: r.kind, payload: jsonDecode(r.payload) as Map<String, Object?>),
    ];
  }

  @override
  Future<void> removeOutbox(Iterable<int> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    await _queue;
    await (db.delete(db.syncOutbox)..where((t) => t.id.isIn(list))).go();
  }

  @override
  Future<void> applyRemote(AppSnapshot merged) {
    final before = _snapshot;
    _snapshot = merged;
    final now = DateTime.now();
    final done = _queue.then((_) => db.transaction(() async {
          for (final e in merged.levels.entries) {
            final old = before.levels[e.key];
            final r = e.value;
            if (old != null && old.stars == r.stars && old.bestMoves == r.bestMoves &&
                old.levelSetVersion == r.levelSetVersion) {
              continue;
            }
            await db.into(db.levelProgress).insertOnConflictUpdate(LevelProgressCompanion.insert(
                levelId: Value(e.key),
                stars: r.stars,
                bestMoves: r.bestMoves,
                levelSetVersion: r.levelSetVersion,
                updatedAt: now));
          }
          if (merged.currentLevel != before.currentLevel) {
            await db.into(db.meta).insertOnConflictUpdate(
                MetaCompanion.insert(key: _metaCurrentLevel, value: merged.currentLevel));
          }
          if (merged.settingsUpdatedAt != before.settingsUpdatedAt) {
            final at = merged.settingsUpdatedAt ?? now;
            for (final e in _settingsTo(merged.settings).entries) {
              await db.into(db.settingsEntries).insertOnConflictUpdate(
                  SettingsEntriesCompanion.insert(key: e.key, value: e.value, updatedAt: at));
            }
          }
          final streak = merged.cloudStreak;
          final last = int.tryParse(streak?.lastPuzzleId.replaceAll('-', '') ?? '');
          if (streak != null && last != null && streak != before.cloudStreak) {
            for (final (key, value) in [(_metaStreakCurrent, streak.current), (_metaStreakBest, streak.best), (_metaStreakLast, last)]) {
              await db.into(db.meta).insertOnConflictUpdate(MetaCompanion.insert(key: key, value: value));
            }
          }
          final delta = merged.feathers - before.feathers;
          if (delta != 0) {
            await db.into(db.featherLedger).insert(FeatherLedgerCompanion.insert(
                delta: delta, reason: 'cloud_sync', ref: const Value(null), at: now));
            await db.into(db.meta).insertOnConflictUpdate(
                MetaCompanion.insert(key: _metaFeathers, value: merged.feathers));
          }
          for (final s in merged.discovered.difference(before.discovered)) {
            await db.into(db.birdbook).insertOnConflictUpdate(
                BirdbookCompanion.insert(species: Value(s.index), discoveredAt: now));
          }
          for (final id in merged.ownedItems.difference(before.ownedItems)) {
            await db.into(db.cosmeticsOwned).insertOnConflictUpdate(CosmeticsOwnedCompanion.insert(itemId: id));
          }
          for (final p in merged.ownedPacks.difference(before.ownedPacks)) {
            await db.into(db.packsOwned).insertOnConflictUpdate(PacksOwnedCompanion.insert(pack: p.name));
          }
          for (final e in merged.equipped.entries) {
            for (final slot in e.value.entries) {
              if (before.equipped[e.key]?[slot.key] == slot.value) continue;
              await db.into(db.cosmeticsEquipped).insertOnConflictUpdate(CosmeticsEquippedCompanion.insert(
                  species: e.key.index, slot: slot.key.name, itemId: slot.value));
            }
          }
          for (final id in merged.entitlements.difference(before.entitlements)) {
            await db.into(db.entitlements).insertOnConflictUpdate(
                EntitlementsCompanion.insert(productId: id, grantedAt: now));
          }
        }));
    _queue = done.catchError((Object e, StackTrace st) {
      developer.log('apply remote failed: $e', name: 'featherwell.store', error: e, stackTrace: st);
    });
    return _queue;
  }
}

String encodeArrangement(List<(Species, int)> arrangement) =>
    jsonEncode([for (final (s, bar) in arrangement) [s.index, bar]]);

List<(Species, int)> decodeArrangement(String json) => [
      for (final e in jsonDecode(json) as List<dynamic>)
        if ((e as List<dynamic>)[0] as int < Species.values.length)
          (Species.values[e[0] as int], e[1] as int),
    ];

Map<String, String> _settingsTo(Settings s) => {
      'theme': s.theme.name,
      'music': '${s.music}',
      'sound': '${s.sound}',
      'haptics': '${s.haptics}',
      'reduceMotion': '${s.reduceMotion}',
      'boldSilhouettes': '${s.boldSilhouettes}',
      'reminders': '${s.reminders}',
      'highRefreshRate': '${s.highRefreshRate}',
    };

Settings _settingsFrom(Map<String, String> kv) {
  const d = Settings();
  bool flag(String key, bool fallback) =>
      kv[key] == null ? fallback : kv[key] == 'true';
  return Settings(
    theme: ThemeChoice.values.asNameMap()[kv['theme']] ?? d.theme,
    music: flag('music', d.music),
    sound: flag('sound', d.sound),
    haptics: flag('haptics', d.haptics),
    reduceMotion: flag('reduceMotion', d.reduceMotion),
    boldSilhouettes: flag('boldSilhouettes', d.boldSilhouettes),
    reminders: flag('reminders', d.reminders),
    highRefreshRate: flag('highRefreshRate', d.highRefreshRate),
  );
}
