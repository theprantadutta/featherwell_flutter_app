import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../engine/model/species.dart';
import '../../state/settings.dart';
import '../../state/store.dart';
import '../cosmetics/catalog.dart';
import 'app_database.dart';

const _metaCurrentLevel = 'current_level';
const _metaFeathers = 'feathers';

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
    );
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
  }) {
    final s = _snapshot;
    _snapshot = AppSnapshot(
      settings: settings ?? s.settings,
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

  // AppStore.

  @override
  void saveSettings(Settings settings) {
    _update(settings: settings);
    final now = DateTime.now();
    _write('settings', () => db.transaction(() async {
          for (final e in _settingsTo(settings).entries) {
            await db.into(db.settingsEntries).insertOnConflictUpdate(
                SettingsEntriesCompanion.insert(
                    key: e.key, value: e.value, updatedAt: now));
          }
          await _outbox('settings', {
            ..._settingsTo(settings),
            'updatedAt': now.toUtc().toIso8601String(),
          });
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
          await _outbox('level', {
            'levelId': id,
            'stars': record.stars,
            'bestMoves': record.bestMoves,
            'levelSetVersion': record.levelSetVersion,
          });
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
          await _outbox('feathers', {'delta': delta, 'reason': reason, 'ref': ref});
        }));
  }

  @override
  void saveDiscovered(Species species) {
    _update(discovered: {..._snapshot.discovered, species});
    _write('birdbook', () => db.into(db.birdbook).insertOnConflictUpdate(
        BirdbookCompanion.insert(
            species: Value(species.index), discoveredAt: DateTime.now())));
  }

  @override
  void saveOwnedItem(String itemId) {
    _update(ownedItems: {..._snapshot.ownedItems, itemId});
    _write('owned item', () => db.into(db.cosmeticsOwned)
        .insertOnConflictUpdate(CosmeticsOwnedCompanion.insert(itemId: itemId)));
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
          await _outbox('daily', {
            'puzzleId': record.puzzleId,
            'moves': record.moves,
            'durationMs': record.durationMs,
          });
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
      _write('receipt', () => _outbox('purchase', receipt));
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
  );
}
