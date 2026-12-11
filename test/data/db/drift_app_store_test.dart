import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/data/db/drift_app_store.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('fw_store_');
    file = File('${dir.path}/store.sqlite');
  });

  tearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // The OS may still hold the file briefly on Windows.
    }
  });

  Future<DriftAppStore> openStore() =>
      DriftAppStore.open(executor: NativeDatabase(file));

  Future<DriftAppStore> reopen(DriftAppStore store) async {
    await store.close();
    return openStore();
  }

  test('a fresh store starts with defaults', () async {
    final store = await openStore();
    final s = store.snapshot;
    expect(s.currentLevel, 1);
    expect(s.feathers, 0);
    expect(s.levels, isEmpty);
    expect(s.settings.theme, ThemeChoice.system);
    await store.close();
  });

  test('every save round-trips through close and reopen', () async {
    var store = await openStore();
    const settings = Settings(
      theme: ThemeChoice.dark,
      music: false,
      sound: false,
      haptics: false,
      reduceMotion: true,
      boldSilhouettes: true,
      highRefreshRate: false,
    );
    store
      ..saveSettings(settings)
      ..saveCurrentLevel(17)
      ..saveLevel(16,
          const LevelRecord(stars: 3, bestMoves: 14, levelSetVersion: 1))
      ..saveDiscovered(Species.owl)
      ..saveDiscovered(Species.robin)
      ..saveOwnedItem('beanie-night')
      ..saveOwnedPack(OutfitPack.blooms)
      ..saveEquipped(Species.owl, AccessorySlot.head, 'beanie-night')
      ..saveHintsUsed('2027-01-02', 2)
      ..saveGift('level5');
    expect(store.snapshot.currentLevel, 17, reason: 'snapshot updates at once');
    store = await reopen(store);
    final s = store.snapshot;
    expect(s.settings.theme, ThemeChoice.dark);
    expect(s.settings.music, isFalse);
    expect(s.settings.sound, isFalse);
    expect(s.settings.haptics, isFalse);
    expect(s.settings.highRefreshRate, isFalse);
    expect(s.settings.reduceMotion, isTrue);
    expect(s.settings.boldSilhouettes, isTrue);
    expect(s.currentLevel, 17);
    expect(s.levels[16]!.stars, 3);
    expect(s.levels[16]!.bestMoves, 14);
    expect(s.levels[16]!.levelSetVersion, 1);
    expect(s.discovered, {Species.owl, Species.robin});
    expect(s.ownedItems, {'beanie-night'});
    expect(s.ownedPacks, {OutfitPack.blooms});
    expect(s.equipped[Species.owl]![AccessorySlot.head], 'beanie-night');
    expect(s.hintsUsedOn['2027-01-02'], 2);
    expect(s.giftsClaimed, {'level5'});
    await store.close();
  });

  test('the feather ledger sums earn and spend', () async {
    var store = await openStore();
    store
      ..addFeathers(24, reason: 'level', ref: '1')
      ..addFeathers(100, reason: 'gift', ref: 'level5')
      ..addFeathers(-120, reason: 'cosmetic', ref: 'party-hat-meadow')
      ..addFeathers(40, reason: 'daily');
    expect(store.snapshot.feathers, 44);
    store = await reopen(store);
    expect(store.snapshot.feathers, 44);
    final rows = await store.db.select(store.db.featherLedger).get();
    expect(rows.map((r) => r.delta), [24, 100, -120, 40]);
    expect(rows[2].ref, 'party-hat-meadow');
    await store.close();
  });

  test('unequipping clears the slot', () async {
    var store = await openStore();
    store
      ..saveEquipped(Species.robin, AccessorySlot.head, 'bow-classic')
      ..saveEquipped(Species.robin, AccessorySlot.neck, 'scarf-classic')
      ..saveEquipped(Species.robin, AccessorySlot.head, null);
    expect(store.snapshot.equipped[Species.robin]!.containsKey(AccessorySlot.head),
        isFalse);
    store = await reopen(store);
    final robin = store.snapshot.equipped[Species.robin]!;
    expect(robin.containsKey(AccessorySlot.head), isFalse);
    expect(robin[AccessorySlot.neck], 'scarf-classic');
    await store.close();
  });

  test('a daily arrangement round-trips', () async {
    var store = await openStore();
    final record = DailyRecord(
      puzzleId: '2027-03-04',
      moves: 19,
      durationMs: 123456,
      arrangement: const [
        (Species.finch, 2),
        (Species.owl, 5),
        (Species.robin, 9),
      ],
      completedAt: DateTime(2027, 3, 4, 8, 30),
    );
    store.saveDaily(record);
    store = await reopen(store);
    final back = store.snapshot.dailies['2027-03-04']!;
    expect(back.moves, 19);
    expect(back.durationMs, 123456);
    expect(back.arrangement, record.arrangement);
    expect(back.completedAt, record.completedAt);
    expect(decodeArrangement(encodeArrangement(record.arrangement)),
        record.arrangement);
    await store.close();
  });

  test('level results, settings, feathers and dailies queue outbox rows',
      () async {
    final store = await openStore();
    store
      ..saveLevel(3,
          const LevelRecord(stars: 2, bestMoves: 11, levelSetVersion: 1))
      ..saveSettings(const Settings(music: false))
      ..addFeathers(10, reason: 'level')
      ..saveDaily(DailyRecord(
        puzzleId: '2027-01-01',
        moves: 5,
        durationMs: 1000,
        arrangement: const [],
        completedAt: DateTime(2027),
      ));
    await store.flush();
    final rows = await store.db.select(store.db.syncOutbox).get();
    expect(rows.map((r) => r.kind), ['progress', 'preferences', 'feathers', 'daily_result']);
    final level = jsonDecode(rows.first.payload) as Map<String, dynamic>;
    expect(level['op_id'], isA<String>());
    expect(level['client_ts'], isA<String>());
    expect(level['data'], containsPair('level_id', 3));
    expect(level['data'], containsPair('stars', 2));
    final daily = jsonDecode(rows.last.payload) as Map<String, dynamic>;
    expect(daily, containsPair('puzzle_id', '2027-01-01'));
    await store.close();
  });

  test('a failed write never throws and the snapshot still updates', () async {
    final store = await openStore();
    await store.db.close();
    expect(() => store.saveCurrentLevel(9), returnsNormally);
    expect(() => store.addFeathers(5, reason: 'level'), returnsNormally);
    await store.flush();
    expect(store.snapshot.currentLevel, 9);
    expect(store.snapshot.feathers, 5);
  });

  test('eraseAll empties every table and survives a reopen as a fresh install',
      () async {
    var store = await openStore();
    store
      ..saveCurrentLevel(12)
      ..saveLevel(3, const LevelRecord(stars: 3, bestMoves: 9, levelSetVersion: 1))
      ..addFeathers(250, reason: 'level')
      ..saveDiscovered(Species.owl)
      ..saveOwnedItem('beanie-classic')
      ..saveOwnedPack(OutfitPack.knits)
      ..saveEquipped(Species.owl, AccessorySlot.head, 'beanie-classic')
      ..saveHintsUsed('2026-11-26', 2)
      ..saveGift('level5')
      ..saveSettings(const Settings(music: false));
    await store.eraseAll();
    expect(store.snapshot.feathers, 0);
    for (final table in store.db.allTables) {
      expect(await store.db.select(table).get(), isEmpty, reason: table.actualTableName);
    }
    store = await reopen(store);
    final s = store.snapshot;
    expect(s.currentLevel, 1);
    expect(s.feathers, 0);
    expect(s.levels, isEmpty);
    expect(s.discovered, isEmpty);
    expect(s.ownedItems, isEmpty);
    expect(s.equipped, isEmpty);
    expect(s.giftsClaimed, isEmpty);
    expect(s.settings.music, isTrue);
    await store.close();
  });

  test('entitlements and purchase receipts round-trip and are erased', () async {
    var store = await openStore();
    store
      ..saveEntitlement('remove_ads')
      ..saveEntitlement('pack_party')
      ..queueReceipt({'product_id': 'remove_ads', 'receipt_data': 'token'});
    await store.flush();
    final outbox = await store.db.select(store.db.syncOutbox).get();
    expect(outbox.single.kind, 'purchase');
    final op = jsonDecode(outbox.single.payload) as Map<String, dynamic>;
    expect(op['op_id'], isA<String>());
    expect(op['data'], {'product_id': 'remove_ads', 'receipt_data': 'token'});
    store = await reopen(store);
    expect(store.snapshot.entitlements, {'remove_ads', 'pack_party'});
    await store.eraseAll();
    store = await reopen(store);
    expect(store.snapshot.entitlements, isEmpty);
    await store.close();
  });

  test('a version 1 database upgrades to 2 and keeps its data', () async {
    var store = await openStore();
    store
      ..saveGift('level5')
      ..addFeathers(40, reason: 'daily');
    await store.close();

    // Turn the file back into schema 1: no entitlements table.
    final v1 = NativeDatabase(file, setup: (raw) {
      raw.execute('DROP TABLE IF EXISTS entitlements');
      raw.execute('PRAGMA user_version = 1');
    });
    store = await DriftAppStore.open(executor: v1);
    expect(store.snapshot.giftsClaimed, {'level5'});
    expect(store.snapshot.feathers, 40);
    expect(store.snapshot.entitlements, isEmpty);
    store.saveEntitlement('pack_knits');
    await store.close();

    store = await openStore();
    expect(store.snapshot.entitlements, {'pack_knits'});
    expect(store.snapshot.giftsClaimed, {'level5'});
    await store.close();
  });
}
