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

  /// One-time gifts already given (e.g. 'level5').
  final Set<String> giftsClaimed;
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
}

/// Keeps everything in memory (tests, and until the Drift store loads).
final class MemoryAppStore implements AppStore {
  MemoryAppStore([this.snapshot = const AppSnapshot()]);

  @override
  AppSnapshot snapshot;
  final List<(int, String, String?)> ledger = [];

  @override
  void saveSettings(Settings settings) {}
  @override
  void saveCurrentLevel(int id) {}
  @override
  void saveLevel(int id, LevelRecord record) {}
  @override
  void addFeathers(int delta, {required String reason, String? ref}) =>
      ledger.add((delta, reason, ref));
  @override
  void saveDiscovered(Species species) {}
  @override
  void saveOwnedItem(String itemId) {}
  @override
  void saveOwnedPack(OutfitPack pack) {}
  @override
  void saveEquipped(Species species, AccessorySlot slot, String? itemId) {}
  @override
  void saveDaily(DailyRecord record) {}
  @override
  void saveHintsUsed(String date, int count) {}
  @override
  void saveGift(String key) {}
}

/// Overridden in main() with the loaded Drift store.
final appStoreProvider = Provider<AppStore>((ref) => MemoryAppStore());
