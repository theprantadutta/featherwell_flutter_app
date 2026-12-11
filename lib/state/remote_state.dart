import '../data/cosmetics/catalog.dart';
import '../data/purchases/products.dart';
import '../engine/model/species.dart';
import 'settings.dart';
import 'store.dart';

/// One queued change for the backend; [kind] is a sync domain or `daily_result`.
final class OutboxItem {
  const OutboxItem({required this.id, required this.kind, required this.payload});
  final int id;
  final String kind;
  final Map<String, Object?> payload;

  bool get isSyncOp => kind != dailyResultKind;
}

/// Outbox kind for Daily Song results (their own endpoint, not `sync/push`).
const dailyResultKind = 'daily_result';

/// `GET sync/pull`: the account's full server state.
final class RemoteState {
  const RemoteState({
    this.levels = const {},
    this.settings,
    this.settingsUpdatedAt,
    this.feathers,
    this.cosmetics = const {},
    this.equips = const {},
    this.birdbook = const {},
    this.entitlements = const {},
    this.streak,
  });

  final Map<int, LevelRecord> levels;
  final Settings? settings;
  final DateTime? settingsUpdatedAt;
  final int? feathers;
  final Set<String> cosmetics;
  final Map<Species, Map<AccessorySlot, String>> equips;
  final Set<Species> birdbook;
  final Set<String> entitlements;
  final CloudStreak? streak;

  static RemoteState fromJson(Map<String, dynamic> j) {
    final levels = <int, LevelRecord>{};
    for (final p in (j['progress'] as List<dynamic>? ?? const [])) {
      final m = p as Map<String, dynamic>;
      levels[(m['level_id'] as num).toInt()] = LevelRecord(
        stars: (m['stars'] as num).toInt(),
        bestMoves: (m['best_moves'] as num).toInt(),
        levelSetVersion: (m['level_set_version'] as num).toInt(),
      );
    }
    final prefs = j['preferences'] as Map<String, dynamic>?;
    const d = Settings();
    final settings = prefs == null
        ? null
        : Settings(
            theme: ThemeChoice.values.asNameMap()[prefs['theme']] ?? d.theme,
            music: prefs['music'] as bool? ?? d.music,
            sound: prefs['sound'] as bool? ?? d.sound,
            haptics: prefs['haptics'] as bool? ?? d.haptics,
            boldSilhouettes: prefs['bold_silhouettes'] as bool? ?? d.boldSilhouettes,
            reduceMotion: prefs['reduce_motion'] as bool? ?? d.reduceMotion,
            reminders: prefs['reminders'] as bool? ?? d.reminders,
          );
    final species = Species.values.asNameMap();
    final slots = AccessorySlot.values.asNameMap();
    final equips = <Species, Map<AccessorySlot, String>>{};
    for (final e in (j['equips'] as List<dynamic>? ?? const [])) {
      final m = e as Map<String, dynamic>;
      final s = species[m['species']];
      final slot = slots[m['slot']];
      final item = m['item_id'] as String?;
      if (s != null && slot != null && item != null) (equips[s] ??= {})[slot] = item;
    }
    final s = j['streak'] as Map<String, dynamic>?;
    final last = s?['last_puzzle_id'] as String?;
    return RemoteState(
      streak: s == null || last == null
          ? null
          : CloudStreak(current: (s['current'] as num).toInt(), best: (s['best'] as num).toInt(), lastPuzzleId: last),
      levels: levels,
      settings: settings,
      settingsUpdatedAt: DateTime.tryParse(prefs?['client_updated_at'] as String? ?? ''),
      feathers: (j['feathers'] as num?)?.toInt(),
      cosmetics: {for (final c in (j['cosmetics'] as List<dynamic>? ?? const [])) c as String},
      equips: equips,
      birdbook: {
        for (final b in (j['birdbook'] as List<dynamic>? ?? const [])) ?species[b],
      },
      entitlements: {for (final e in (j['entitlements'] as List<dynamic>? ?? const [])) e as String},
    );
  }
}

/// Merges server state into local with the cloud-save rules: stars only rise,
/// best moves only fall (same level set; a newer set replaces), settings are
/// last-write-wins, sets are unions, and the feather balance is the server's
/// only when nothing local is still waiting to upload.
AppSnapshot mergeRemote(AppSnapshot local, RemoteState remote, {required bool adoptServerFeathers}) {
  final levels = {...local.levels};
  remote.levels.forEach((id, r) {
    final l = levels[id];
    if (l == null || r.levelSetVersion > l.levelSetVersion) {
      levels[id] = r;
    } else if (r.levelSetVersion == l.levelSetVersion) {
      levels[id] = LevelRecord(
        stars: r.stars > l.stars ? r.stars : l.stars,
        bestMoves: r.bestMoves < l.bestMoves ? r.bestMoves : l.bestMoves,
        levelSetVersion: l.levelSetVersion,
      );
    }
  });
  final highest = levels.keys.where((id) => id < 900).fold<int>(0, (a, b) => b > a ? b : a);
  final next = highest >= 150 ? 150 : highest + 1;
  final remoteNewer = remote.settings != null &&
      remote.settingsUpdatedAt != null &&
      (local.settingsUpdatedAt == null || remote.settingsUpdatedAt!.isAfter(local.settingsUpdatedAt!));
  final equipped = {
    for (final e in local.equipped.entries) e.key: {...e.value},
  };
  remote.equips.forEach((species, slots) {
    final mine = equipped[species] ??= {};
    slots.forEach((slot, item) => mine.putIfAbsent(slot, () => item));
  });
  return local.copyWith(
    levels: levels,
    currentLevel: next > local.currentLevel ? next : local.currentLevel,
    // The refresh rate is this device's choice; cloud settings never carry it.
    settings: remoteNewer
        ? remote.settings!.copyWith(highRefreshRate: local.settings.highRefreshRate)
        : local.settings,
    settingsUpdatedAt: remoteNewer ? remote.settingsUpdatedAt : local.settingsUpdatedAt,
    feathers: adoptServerFeathers && remote.feathers != null ? remote.feathers : local.feathers,
    ownedItems: {...local.ownedItems, ...remote.cosmetics},
    equipped: equipped,
    discovered: {...local.discovered, ...remote.birdbook},
    entitlements: {...local.entitlements, ...remote.entitlements},
    cloudStreak: remote.streak ?? local.cloudStreak,
    ownedPacks: {
      ...local.ownedPacks,
      for (final e in remote.entitlements) ?packForEntitlement(e),
    },
  );
}
