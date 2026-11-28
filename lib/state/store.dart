import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics/catalog.dart';
import '../engine/model/species.dart';
import 'settings.dart';

/// Best result per campaign level, tagged with the level set it was earned on.
final class LevelRecord {
  const LevelRecord({
    required this.stars,
    required this.bestMoves,
    required this.levelSetVersion,
  });
  final int stars;
  final int bestMoves;
  final int levelSetVersion;
}

/// One collected Daily Song: the player's own arrangement of the day's song.
final class DailyRecord {
  const DailyRecord({
    required this.puzzleId,
    required this.moves,
    required this.durationMs,
    required this.arrangement,
    required this.completedAt,
  });
  final String puzzleId;
  final int moves;
  final int durationMs;

  /// Species in completion order with the bar each one joined on.
  final List<(Species, int)> arrangement;
  final DateTime completedAt;
}

/// Everything persisted, loaded once at startup.
final class AppSnapshot {
  const AppSnapshot({
    this.settings = const Settings(),
    this.currentLevel = 1,
    this.levels = const {},
    this.feathers = 0,
    this.discovered = const {},
    this.ownedItems = const {},
    this.ownedPacks = const {},
    this.equipped = const {},
    this.dailies = const {},
    this.hintsUsedOn = const {},
    this.giftsClaimed = const {},
    this.entitlements = const {},
  });

  final Settings settings;
  final int currentLevel;
  final Map<int, LevelRecord> levels;
  final int feathers;
  final Set<Species> discovered;
  final Set<String> ownedItems;
  final Set<OutfitPack> ownedPacks;
  final Map<Species, Map<AccessorySlot, String>> equipped;
  final Map<String, DailyRecord> dailies;

  /// Free hints used per local date 'yyyy-MM-dd'.
  final Map<String, int> hintsUsedOn;

  /// One-time gifts and flags already given (e.g. 'level5', 'intro:twigs').
  final Set<String> giftsClaimed;

  /// Store purchases this device knows about (product IDs; the bundle adds all four).
  final Set<String> entitlements;

  AppSnapshot copyWith({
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
  }) =>
      AppSnapshot(
        settings: settings ?? this.settings,
        currentLevel: currentLevel ?? this.currentLevel,
        levels: levels ?? this.levels,
        feathers: feathers ?? this.feathers,
        discovered: discovered ?? this.discovered,
        ownedItems: ownedItems ?? this.ownedItems,
        ownedPacks: ownedPacks ?? this.ownedPacks,
        equipped: equipped ?? this.equipped,
        dailies: dailies ?? this.dailies,
        hintsUsedOn: hintsUsedOn ?? this.hintsUsedOn,
        giftsClaimed: giftsClaimed ?? this.giftsClaimed,
        entitlements: entitlements ?? this.entitlements,
      );
}

/// Write-through persistence behind every notifier. Implementations must never
/// block gameplay: writes are fire-and-forget and failures are swallowed.
abstract interface class AppStore {
  AppSnapshot get snapshot;
  void saveSettings(Settings settings);
  void saveCurrentLevel(int id);
  void saveLevel(int id, LevelRecord record);
  void addFeathers(int delta, {required String reason, String? ref});
  void saveDiscovered(Species species);
  void saveOwnedItem(String itemId);
  void saveOwnedPack(OutfitPack pack);
  void saveEquipped(Species species, AccessorySlot slot, String? itemId);
  void saveDaily(DailyRecord record);
  void saveHintsUsed(String date, int count);
  void saveGift(String key);
  void saveEntitlement(String productId);

  /// Queues a store receipt in the sync outbox for server verification.
  void queueReceipt(Map<String, Object?> receipt);

  /// Deletes every saved row ("Delete my data"); the snapshot returns to a fresh install.
  Future<void> eraseAll();
}

/// In-memory store that keeps its snapshot current (tests and the DB fallback).
final class MemoryAppStore implements AppStore {
  MemoryAppStore([this.snapshot = const AppSnapshot()]);

  @override
  AppSnapshot snapshot;
  final List<(int, String, String?)> ledger = [];
  final List<Map<String, Object?>> receipts = [];

  void _set(AppSnapshot Function(AppSnapshot s) change) => snapshot = change(snapshot);

  @override
  void saveSettings(Settings settings) => _set((s) => s.copyWith(settings: settings));
  @override
  void saveCurrentLevel(int id) => _set((s) => s.copyWith(currentLevel: id));
  @override
  void saveLevel(int id, LevelRecord record) =>
      _set((s) => s.copyWith(levels: {...s.levels, id: record}));
  @override
  void addFeathers(int delta, {required String reason, String? ref}) {
    ledger.add((delta, reason, ref));
    _set((s) => s.copyWith(feathers: s.feathers + delta));
  }
  @override
  void saveDiscovered(Species species) =>
      _set((s) => s.copyWith(discovered: {...s.discovered, species}));
  @override
  void saveOwnedItem(String itemId) =>
      _set((s) => s.copyWith(ownedItems: {...s.ownedItems, itemId}));
  @override
  void saveOwnedPack(OutfitPack pack) =>
      _set((s) => s.copyWith(ownedPacks: {...s.ownedPacks, pack}));
  @override
  void saveEquipped(Species species, AccessorySlot slot, String? itemId) =>
      _set((s) {
        final per = {...?s.equipped[species]};
        if (itemId == null) {
          per.remove(slot);
        } else {
          per[slot] = itemId;
        }
        return s.copyWith(equipped: {...s.equipped, species: per});
      });
  @override
  void saveDaily(DailyRecord record) =>
      _set((s) => s.copyWith(dailies: {...s.dailies, record.puzzleId: record}));
  @override
  void saveHintsUsed(String date, int count) =>
      _set((s) => s.copyWith(hintsUsedOn: {...s.hintsUsedOn, date: count}));
  @override
  void saveGift(String key) =>
      _set((s) => s.copyWith(giftsClaimed: {...s.giftsClaimed, key}));
  @override
  void saveEntitlement(String productId) =>
      _set((s) => s.copyWith(entitlements: {...s.entitlements, productId}));
  @override
  void queueReceipt(Map<String, Object?> receipt) => receipts.add(receipt);
  @override
  Future<void> eraseAll() async {
    ledger.clear();
    receipts.clear();
    snapshot = const AppSnapshot();
  }
}

/// Overridden in main() with the loaded Drift store.
final appStoreProvider = Provider<AppStore>((ref) => MemoryAppStore());
