/// Game settings the dashboard can change without a release. The defaults are the
/// built-in game; keep keys and ranges in step with the API's `TuningCatalog`.
final class Tuning {
  const Tuning({
    this.levelEndAdsAndroid = true,
    this.levelEndAdsIos = true,
    this.levelEndAdFirstLevel = 10,
    this.levelEndAdEvery = 2,
    this.levelEndAdGapSeconds = 90,
    this.levelEndFeathers = 10,
    this.homeFeathers = 20,
    this.homeFeathersWaitMinutes = 30,
    this.freeHintsPerDay = 3,
    this.skipAfterRestarts = 3,
    this.nextUp = true,
    this.reviewMinLevelsAndroid = 5,
    this.reviewMinLevelsIos = 3,
    this.reviewMinDaysAndroid = 1,
    this.reviewMinDaysIos = 0,
  });

  final bool levelEndAdsAndroid;
  final bool levelEndAdsIos;
  final int levelEndAdFirstLevel;
  final int levelEndAdEvery;
  final int levelEndAdGapSeconds;
  final int levelEndFeathers;
  final int homeFeathers;
  final int homeFeathersWaitMinutes;
  final int freeHintsPerDay;
  final int skipAfterRestarts;
  final bool nextUp;
  final int reviewMinLevelsAndroid;
  final int reviewMinLevelsIos;
  final int reviewMinDaysAndroid;
  final int reviewMinDaysIos;

  bool levelEndAds({required bool ios}) => ios ? levelEndAdsIos : levelEndAdsAndroid;
  int reviewMinLevels({required bool ios}) => ios ? reviewMinLevelsIos : reviewMinLevelsAndroid;
  int reviewMinDays({required bool ios}) => ios ? reviewMinDaysIos : reviewMinDaysAndroid;

  /// Unknown keys and wrong types are ignored; numbers are clamped.
  factory Tuning.fromValues(Map<String, Object?> v) {
    const d = Tuning();
    int number(String key, int fallback, int min, int max) {
      final x = v[key];
      return x is num && x.isFinite ? x.round().clamp(min, max) : fallback;
    }

    bool flag(String key, bool fallback) {
      final x = v[key];
      return x is bool ? x : fallback;
    }

    return Tuning(
      levelEndAdsAndroid: flag('level_end_ads_android', d.levelEndAdsAndroid),
      levelEndAdsIos: flag('level_end_ads_ios', d.levelEndAdsIos),
      levelEndAdFirstLevel: number('level_end_ad_first_level', d.levelEndAdFirstLevel, 5, 50),
      levelEndAdEvery: number('level_end_ad_every', d.levelEndAdEvery, 1, 10),
      levelEndAdGapSeconds: number('level_end_ad_gap_seconds', d.levelEndAdGapSeconds, 60, 900),
      levelEndFeathers: number('level_end_feathers', d.levelEndFeathers, 0, 50),
      homeFeathers: number('home_feathers', d.homeFeathers, 5, 100),
      homeFeathersWaitMinutes: number('home_feathers_wait_minutes', d.homeFeathersWaitMinutes, 10, 240),
      freeHintsPerDay: number('free_hints_per_day', d.freeHintsPerDay, 1, 10),
      skipAfterRestarts: number('skip_after_restarts', d.skipAfterRestarts, 2, 10),
      nextUp: flag('next_up', d.nextUp),
      reviewMinLevelsAndroid: number('review_min_levels_android', d.reviewMinLevelsAndroid, 3, 50),
      reviewMinLevelsIos: number('review_min_levels_ios', d.reviewMinLevelsIos, 3, 50),
      reviewMinDaysAndroid: number('review_min_days_android', d.reviewMinDaysAndroid, 0, 14),
      reviewMinDaysIos: number('review_min_days_ios', d.reviewMinDaysIos, 0, 14),
    );
  }
}

/// A resolved document: the settings to play with and the groups this install is in.
typedef TuningResult = ({Tuning tuning, Map<String, String> enrolled});

/// Applies [document] for one install. [enrolled] holds earlier answers (`''` = left out)
/// and always wins, so a player never changes group; [isNew] is an install on its first day.
TuningResult resolveTuning(
  Map<String, Object?> document, {
  required String installId,
  required String platform,
  required bool isNew,
  Map<String, String> enrolled = const {},
}) {
  final values = <String, Object?>{..._map(document['values'])};
  final groups = {...enrolled};
  final experiments = document['experiments'];
  for (final raw in experiments is List ? experiments : const <Object?>[]) {
    final e = _map(raw);
    final key = e['key'];
    final variants = [
      for (final v in e['variants'] is List ? e['variants']! as List : const <Object?>[]) _map(v),
    ];
    if (key is! String || e['enabled'] != true || variants.isEmpty) continue;
    final only = e['platform'];
    if (only != null && only != platform) continue;
    final group = groups[key] ??= e['audience'] == 'new' && !isNew ? '' : _pick('$key:$installId', variants);
    if (group.isEmpty) continue;
    for (final v in variants) {
      if (v['name'] == group) values.addAll(_map(v['values']));
    }
  }
  return (tuning: Tuning.fromValues(values), enrolled: groups);
}

Map<String, Object?> _map(Object? v) => v is Map ? v.cast<String, Object?>() : const {};

String _pick(String seed, List<Map<String, Object?>> variants) {
  int weight(Map<String, Object?> v) => v['weight'] is int ? (v['weight']! as int).clamp(0, 1000) : 0;
  final total = variants.fold(0, (n, v) => n + weight(v));
  if (total == 0) return '';
  var at = stableHash(seed) % total;
  for (final v in variants) {
    at -= weight(v);
    if (at < 0) return v['name'] as String? ?? '';
  }
  return '';
}

/// 32-bit FNV-1a with a final mix, so similar ids still land in different groups.
int stableHash(String text) {
  var h = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    h = ((h ^ unit) * 0x01000193) & 0xffffffff;
  }
  h ^= h >> 15;
  h = (h * 0x2c1b3c6d) & 0xffffffff;
  return h ^ (h >> 13);
}
