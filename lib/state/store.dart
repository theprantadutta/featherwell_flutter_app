import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics/catalog.dart';
import '../engine/model/species.dart';
import 'remote_state.dart';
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
/// The account's Daily Song streak as the server last reported it (survives reinstalls).
final class CloudStreak {
  const CloudStreak({required this.current, required this.best, required this.lastPuzzleId});
  final int current;
  final int best;
  final String lastPuzzleId;
}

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
    this.settingsUpdatedAt,
    this.cloudStreak,
  });

  final Settings settings;

  /// When settings last changed on this device (last-write-wins against the server).
  final DateTime? settingsUpdatedAt;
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
  final CloudStreak? cloudStreak;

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
    CloudStreak? cloudStreak,
    Map<String, int>? hintsUsedOn,
    Set<String>? giftsClaimed,
    Set<String>? entitlements,
    DateTime? settingsUpdatedAt,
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
        settingsUpdatedAt: settingsUpdatedAt ?? this.settingsUpdatedAt,
        cloudStreak: cloudStreak ?? this.cloudStreak,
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
  /// [source]: how it was acquired, as the backend records it (feathers, grant).
  void saveOwnedItem(String itemId, {String source = 'feathers'});
  void saveOwnedPack(OutfitPack pack);
  void saveEquipped(Species species, AccessorySlot slot, String? itemId);
  void saveDaily(DailyRecord record);
  void saveHintsUsed(String date, int count);
  void saveGift(String key);
  void saveEntitlement(String productId);

  /// Queues a store receipt (`sync/push` domain `purchase`) for server verification.
  void queueReceipt(Map<String, Object?> receipt);

  /// Queues one cloud-save op for [domain] (e.g. `streak`); the store adds the op id and time.
  void queueSync(String domain, Map<String, Object?> data);

  /// Queues a Daily Song result for `POST daily/{puzzle_id}/result`.
  void queueDailyResult(DailyRecord record);

  /// Oldest pending outbox items first.
  Future<List<OutboxItem>> pendingOutbox({int limit = 200});

  /// Removes items the server accepted or rejected for good.
  Future<void> removeOutbox(Iterable<int> ids);

  /// Applies already-merged server state without queueing anything back.
  Future<void> applyRemote(AppSnapshot merged);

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
  final List<OutboxItem> outbox = [];
  var _nextId = 1;

  void _set(AppSnapshot Function(AppSnapshot s) change) => snapshot = change(snapshot);

  void _queue(String kind, Map<String, Object?> payload) =>
      outbox.add(OutboxItem(id: _nextId++, kind: kind, payload: payload));

  @override
  void saveSettings(Settings settings) {
    final now = DateTime.now().toUtc();
    _set((s) => s.copyWith(settings: settings, settingsUpdatedAt: now));
    _queue('preferences', SyncOps.op(SyncOps.preferences(settings), now));
  }
  @override
  void saveCurrentLevel(int id) => _set((s) => s.copyWith(currentLevel: id));
  @override
  void saveLevel(int id, LevelRecord record) {
    _set((s) => s.copyWith(levels: {...s.levels, id: record}));
    if (SyncOps.syncsLevel(id)) _queue('progress', SyncOps.op(SyncOps.progress(id, record)));
  }
  @override
  void addFeathers(int delta, {required String reason, String? ref}) {
    ledger.add((delta, reason, ref));
    _set((s) => s.copyWith(feathers: s.feathers + delta));
    for (final d in SyncOps.feathers(delta, reason, ref)) {
      _queue('feathers', SyncOps.op(d));
    }
  }
  @override
  void saveDiscovered(Species species) {
    _set((s) => s.copyWith(discovered: {...s.discovered, species}));
    _queue('birdbook', SyncOps.op({'species': species.name}));
  }
  @override
  void saveOwnedItem(String itemId, {String source = 'feathers'}) {
    _set((s) => s.copyWith(ownedItems: {...s.ownedItems, itemId}));
    _queue('cosmetic', SyncOps.op({'item_id': itemId, 'source': 'feathers'}));
  }
  @override
  void saveOwnedPack(OutfitPack pack) =>
      _set((s) => s.copyWith(ownedPacks: {...s.ownedPacks, pack}));
  @override
  void saveEquipped(Species species, AccessorySlot slot, String? itemId) {
    _set((s) {
        final per = {...?s.equipped[species]};
        if (itemId == null) {
          per.remove(slot);
        } else {
          per[slot] = itemId;
        }
        return s.copyWith(equipped: {...s.equipped, species: per});
      });
    _queue('equip', SyncOps.op({'species': species.name, 'slot': slot.name, 'item_id': itemId}));
  }
  @override
  void saveDaily(DailyRecord record) {
    _set((s) => s.copyWith(dailies: {...s.dailies, record.puzzleId: record}));
    queueDailyResult(record);
  }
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
  void queueReceipt(Map<String, Object?> receipt) {
    receipts.add(receipt);
    _queue('purchase', SyncOps.op(receipt));
  }
  @override
  void queueSync(String domain, Map<String, Object?> data) => _queue(domain, SyncOps.op(data));
  @override
  void queueDailyResult(DailyRecord record) => _queue(dailyResultKind, SyncOps.dailyResult(record));
  @override
  Future<List<OutboxItem>> pendingOutbox({int limit = 200}) async => outbox.take(limit).toList();
  @override
  Future<void> removeOutbox(Iterable<int> ids) async {
    final gone = ids.toSet();
    outbox.removeWhere((i) => gone.contains(i.id));
  }
  @override
  Future<void> applyRemote(AppSnapshot merged) async => snapshot = merged;
  @override
  Future<void> eraseAll() async {
    ledger.clear();
    receipts.clear();
    outbox.clear();
    snapshot = const AppSnapshot();
  }
}

/// Overridden in main() with the loaded Drift store.
final appStoreProvider = Provider<AppStore>((ref) => MemoryAppStore());

/// Builds outbox payloads in the shape `docs/api-contract.md` defines.
abstract final class SyncOps {
  static final _random = Random.secure();

  /// A random id the server uses to make every op idempotent.
  /// A stable feather event id for seeding an account from this device; the API caps ids at 64.
  static String mergeEventId(String toUid, String installId, int index) {
    String cut(String s, int n) => s.length > n ? s.substring(0, n) : s;
    return 'm-${cut(toUid, 32)}-${cut(installId, 20)}-$index';
  }

  static String newId() =>
      List.generate(16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();

  static Map<String, Object?> op(Map<String, Object?> data, [DateTime? at]) => {
        'op_id': newId(),
        'client_ts': (at ?? DateTime.now()).toUtc().toIso8601String(),
        'data': data,
      };

  /// Campaign levels only; showcase and developer levels stay local.
  static bool syncsLevel(int id) => id >= 1 && id < 900;

  static Map<String, Object?> progress(int id, LevelRecord r) => {
        'level_id': id,
        'level_set_version': r.levelSetVersion,
        'stars': r.stars,
        'best_moves': r.bestMoves,
      };

  static Map<String, Object?> preferences(Settings s) => {
        'music': s.music,
        'sound': s.sound,
        'haptics': s.haptics,
        'bold_silhouettes': s.boldSilhouettes,
        'reduce_motion': s.reduceMotion,
        'reminders': s.reminders,
        'theme': s.theme.name,
      };

  /// Ledger events; the server caps one event at 2000 either way, so big deltas split.
  static List<Map<String, Object?>> feathers(int delta, String reason, String? ref) {
    final events = <Map<String, Object?>>[];
    var left = delta;
    final r = reason.length > 32 ? reason.substring(0, 32) : reason;
    while (left != 0) {
      final part = left.abs() > 2000 ? 2000 * left.sign : left;
      events.add({'event_id': newId(), 'amount': part, 'reason': r, 'source_ref': ?ref});
      left -= part;
    }
    return events;
  }

  static Map<String, Object?> dailyResult(DailyRecord r) => {
        'puzzle_id': r.puzzleId,
        'moves': r.moves,
        'duration_ms': r.durationMs,
        'arrangement': [
          for (final (s, bar) in r.arrangement) [s.name, bar],
        ],
      };
}
