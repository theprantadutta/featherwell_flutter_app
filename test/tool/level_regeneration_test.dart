import 'dart:io';

import 'package:featherwell_flutter_app/data/levels/level_codec.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/level_generation.dart';

LevelSet _prefix(LevelSet set, int count) => LevelSet(
      levelSetVersion: set.levelSetVersion,
      kind: set.kind,
      seed: set.seed,
      levels: set.levels.take(count).toList(),
    );

void main() {
  // Each level's choice depends only on earlier levels (fixed peak), so the
  // first generated levels can be regenerated and byte-compared on their own.
  // Full check: dart run tool/generate_levels.dart --verify
  test('the committed campaign regenerates byte-for-byte (levels 1-17)',
      () async {
    final committed =
        decodeLevelSet(File('assets/levels/campaign.bin').readAsBytesSync());
    final regenerated =
        await generateCampaign(lastId: 17, workers: 2, useCache: false);
    expect(regenerated.levels.length, 17);
    expect(encodeLevelSet(regenerated), encodeLevelSet(_prefix(committed, 17)));
    expect(committed.seed, defaultCampaignSeed);
    expect(committed.levelSetVersion, levelSetVersion);
  }, timeout: const Timeout(Duration(minutes: 10)));

  test('the committed daily pool regenerates byte-for-byte (first 4)',
      () async {
    final committed =
        decodeLevelSet(File('assets/levels/daily.bin').readAsBytesSync());
    final regenerated = await generateDaily(count: 4, workers: 4, useCache: false);
    expect(encodeLevelSet(regenerated), encodeLevelSet(_prefix(committed, 4)));
    expect(committed.seed, defaultDailySeed);
    expect(committed.levels.length, defaultDailyCount);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
