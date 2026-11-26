import 'dart:async';
import 'dart:isolate';

import 'package:featherwell_flutter_app/data/levels/level_codec.dart';
import 'package:featherwell_flutter_app/data/levels/onboarding_levels.dart';
import 'package:featherwell_flutter_app/engine/generator/campaign.dart';
import 'package:featherwell_flutter_app/engine/generator/schedule.dart';
import 'package:featherwell_flutter_app/engine/model/level.dart';

/// Bump when regenerated levels change; progress rows store the version they
/// were earned against.
const levelSetVersion = 1;
const defaultCampaignSeed = 20261126;
const defaultDailySeed = 20270101;
const defaultDailyCount = 400;

/// Fixed, so each level's choice depends only on earlier levels.
const campaignPeak = 42.0;

/// Daily Songs sit a little below the campaign peak.
const dailyTarget = 36.0;

const campaignCandidates = 10;
const dailyCandidates = 6;

/// Runs [jobs] on up to [workers] isolates; results come back in job order.
Future<List<R>> runPool<J, R>(
  List<J> jobs,
  R Function(J) work, {
  required int workers,
  void Function(int done, int total)? onProgress,
}) async {
  final results = List<R?>.filled(jobs.length, null);
  var next = 0;
  var done = 0;
  Future<void> worker() async {
    while (next < jobs.length) {
      final i = next++;
      final job = jobs[i];
      results[i] = await Isolate.run(() => work(job));
      onProgress?.call(++done, jobs.length);
    }
  }

  await Future.wait([for (var w = 0; w < workers; w++) worker()]);
  return results.cast<R>();
}

List<Candidate> _campaignPool((SlotSpec, int) job) =>
    candidatesFor(job.$1, job.$2, count: campaignCandidates);

List<Candidate> _dailyPool((SlotSpec, int) job) =>
    candidatesFor(job.$1, job.$2, count: dailyCandidates);

/// Hand-tuned 1–15 followed by generated slots, up to [lastId].
Future<LevelSet> generateCampaign({
  int seed = defaultCampaignSeed,
  int workers = 12,
  int lastId = 150,
  void Function(int, int)? onProgress,
}) async {
  final slots = campaignSlots().where((s) => s.id <= lastId).toList();
  final pools = await runPool(
    [for (final s in slots) (s, seed)],
    _campaignPool,
    workers: workers,
    onProgress: onProgress,
  );
  final prior = [for (final l in onboardingLevels) l.difficulty];
  final chosen =
      selectCampaign(slots, pools, prior: prior, peak: campaignPeak);
  return LevelSet(
    levelSetVersion: levelSetVersion,
    kind: LevelSetKind.campaign,
    seed: seed,
    levels: [
      for (final l in onboardingLevels) l.toLevel(),
      for (var i = 0; i < slots.length; i++) levelFrom(slots[i], chosen[i]),
    ],
  );
}

/// The Daily Song pool, generated from its own seed (never from campaign levels).
Future<LevelSet> generateDaily({
  int seed = defaultDailySeed,
  int count = defaultDailyCount,
  int workers = 12,
  void Function(int, int)? onProgress,
}) async {
  final slots = dailySlots(count);
  final pools = await runPool(
    [for (final s in slots) (s, seed)],
    _dailyPool,
    workers: workers,
    onProgress: onProgress,
  );
  final chosen = selectDaily(pools, dailyTarget);
  return LevelSet(
    levelSetVersion: levelSetVersion,
    kind: LevelSetKind.daily,
    seed: seed,
    levels: [
      for (var i = 0; i < slots.length; i++)
        LevelDef(
          id: i,
          biome: slots[i].biome,
          board: chosen[i].board,
          minMoves: chosen[i].minMoves,
          difficulty: (chosen[i].score * 100).roundToDouble() / 100,
        ),
    ],
  );
}
