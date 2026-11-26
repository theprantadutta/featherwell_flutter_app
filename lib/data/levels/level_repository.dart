import 'package:flutter/services.dart';

import '../../engine/model/level.dart';
import 'level_codec.dart';

/// Bundled campaign and Daily Song levels, decoded once and cached.
class LevelRepository {
  LevelRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const campaignAsset = 'assets/levels/campaign.bin';
  static const dailyAsset = 'assets/levels/daily.bin';

  /// Day zero of the Daily Song rotation (local calendar date).
  static final epoch = DateTime.utc(2027);

  final AssetBundle _bundle;
  LevelSet? _campaign;
  LevelSet? _daily;

  Future<void> load() async {
    _campaign ??= await _read(campaignAsset);
    _daily ??= await _read(dailyAsset);
  }

  Future<LevelSet> _read(String asset) async {
    final ByteData data;
    try {
      data = await _bundle.load(asset);
    } on Object {
      throw StateError('Missing $asset: run tool/generate_levels.dart');
    }
    return decodeLevelSet(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }

  LevelSet get _campaignSet =>
      _campaign ?? (throw StateError('LevelRepository.load() not called'));
  LevelSet get _dailySet =>
      _daily ?? (throw StateError('LevelRepository.load() not called'));

  int get campaignLength => _campaignSet.levels.length;
  int get levelSetVersion => _campaignSet.levelSetVersion;
  int get dailyPoolLength => _dailySet.levels.length;

  LevelDef campaignLevel(int id) {
    for (final level in _campaignSet.levels) {
      if (level.id == id) return level;
    }
    throw RangeError.value(id, 'id', 'No campaign level');
  }

  /// The same puzzle for everyone on a local calendar date, offline.
  LevelDef dailyFor(DateTime localDate) {
    final pool = _dailySet.levels;
    return pool[dailyIndex(localDate, pool.length)];
  }
}

/// Days since [LevelRepository.epoch] from y/m/d only (no time zone or DST),
/// wrapped into [poolLength].
int dailyIndex(DateTime localDate, int poolLength) {
  if (poolLength <= 0) throw RangeError.value(poolLength, 'poolLength');
  final day = DateTime.utc(localDate.year, localDate.month, localDate.day);
  final days = day.difference(LevelRepository.epoch).inDays;
  return days % poolLength;
}

/// The Daily Song puzzle id, the local date as yyyy-MM-dd.
String dailyPuzzleId(DateTime localDate) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${localDate.year.toString().padLeft(4, '0')}-'
      '${two(localDate.month)}-${two(localDate.day)}';
}
