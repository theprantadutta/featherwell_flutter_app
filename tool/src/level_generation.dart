import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:featherwell_flutter_app/data/levels/level_codec.dart';
import 'package:featherwell_flutter_app/data/levels/onboarding_levels.dart';
import 'package:featherwell_flutter_app/engine/generator/campaign.dart';
import 'package:featherwell_flutter_app/engine/generator/schedule.dart';
import 'package:featherwell_flutter_app/engine/generator/difficulty.dart';
import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/notation.dart';

/// Bump when regenerated levels change; progress rows store the version they
/// were earned against.
const levelSetVersion = 1;
const defaultCampaignSeed = 20261126;
const defaultDailySeed = 20270101;
const defaultDailyCount = 400;

/// Fixed, so each level's choice depends only on earlier levels.
const campaignPeak = 42.0;

/// Daily Songs aim for a mean of about 30 (the owner's 28-32 band).
const dailyTarget = 30.0;

const campaignCandidates = 10;
const dailyCandidates = 10;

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

/// Bump whenever generation logic changes, so stale cached pools are ignored.
const generatorRevision = 3;

/// Finished slot pools are cached (gitignored) so an interrupted run resumes
/// where it stopped. Pools keep exact scores, so cached and fresh runs pick
/// identically. Pass `useCache: false` to regenerate from scratch.
typedef _Job = ({String kind, SlotSpec slot, int seed, int count, bool useCache});

List<Candidate> _pool(_Job job) {
  final file = File('tool/.cache/levels/r$generatorRevision-${job.kind}-'
      '${job.seed}-${job.count}/${job.slot.id}.json');
  if (job.useCache && file.existsSync()) return _decodePool(file.readAsStringSync());
  final pool = candidatesFor(job.slot, job.seed, count: job.count);
  if (job.useCache) {
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(_encodePool(pool));
  }
  return pool;
}

String _encodePool(List<Candidate> pool) => jsonEncode([
      for (final c in pool)
        {
          'b': [for (final b in c.board.branches) formatBranch(b)],
          'm': c.minMoves,
          's': c.score,
        },
    ]);

List<Candidate> _decodePool(String source) => [
      for (final raw in jsonDecode(source) as List<dynamic>)
        () {
          final m = raw as Map<String, dynamic>;
          final score = (m['s'] as num).toDouble();
          final minMoves = m['m'] as int;
          return Candidate(
            parseBoard([for (final b in m['b'] as List<dynamic>) b as String]),
            minMoves,
            DifficultyReport(
              minMoves: minMoves,
              decisions: 0,
              trapRate: 0,
              tightness: 0,
              twigs: 0,
              sleepers: 0,
              eggs: 0,
              birds: 0,
              score: score,
            ),
          );
        }(),
    ];

/// Hand-tuned 1–15 followed by generated slots, up to [lastId].
Future<LevelSet> generateCampaign({
  int seed = defaultCampaignSeed,
  int workers = 12,
  int lastId = 150,
  bool useCache = true,
  void Function(int, int)? onProgress,
}) async {
  final slots = campaignSlots().where((s) => s.id <= lastId).toList();
  final pools = await runPool<_Job, List<Candidate>>(
    [
      for (final s in slots)
        (kind: 'campaign', slot: s, seed: seed, count: campaignCandidates, useCache: useCache),
    ],
    _pool,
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
  bool useCache = true,
  void Function(int, int)? onProgress,
}) async {
  final slots = dailySlots(count);
  final pools = await runPool<_Job, List<Candidate>>(
    [
      for (final s in slots)
        (kind: 'daily', slot: s, seed: seed, count: dailyCandidates, useCache: useCache),
    ],
    _pool,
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
