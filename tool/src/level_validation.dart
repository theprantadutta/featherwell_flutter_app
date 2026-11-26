import 'package:featherwell_flutter_app/data/levels/level_codec.dart';
import 'package:featherwell_flutter_app/engine/generator/campaign.dart';
import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/model/piece.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';
import 'package:featherwell_flutter_app/engine/solver/state_key.dart';

const maxBranchesV1 = 8;
const campaignLength = 150;
const dailyMinimum = 400;
const dailyMeanMin = 28.0;
const dailyMeanMax = 32.0;

Biome expectedBiome(int id) =>
    id <= 30 ? Biome.meadow : (id <= 80 ? Biome.blossom : Biome.autumn);

/// Problems with one level on its own (empty when valid). [resolve] re-proves
/// the stored minimum with the solver (slow; skip for quick structural checks).
List<String> validateLevel(LevelDef level, {bool resolve = true}) {
  final p = <String>[];
  final b = level.board;
  final tag = 'level ${level.id}';
  if (b.length > maxBranchesV1) p.add('$tag: ${b.length} branches > $maxBranchesV1');
  if (!b.neighborsFollowRule) p.add('$tag: neighbor lists break the fixed rule');
  if (settle(b).events.isNotEmpty) {
    p.add('$tag: an egg starts at a tip or a flock starts complete');
  }
  final counts = <Species, int>{};
  for (final piece in b.pieces) {
    counts[piece.species] = (counts[piece.species] ?? 0) + 1;
  }
  if (counts.values.any((c) => c != Species.flockSize)) {
    p.add('$tag: not exactly one flock of ${Species.flockSize} per species');
  }
  if (resolve) {
    final r = solve(b, nodeBudget: 3000000);
    if (r is! Solved || !r.optimal) {
      p.add('$tag: not provably solvable ($r)');
    } else if (r.moves.length != level.minMoves) {
      p.add('$tag: stored minMoves ${level.minMoves} != proven ${r.moves.length}');
    }
  }
  return p;
}

/// Campaign-wide rules: length, biomes, mechanic schedule and the curve.
List<String> validateCampaign(LevelSet set, {bool resolve = true}) {
  final p = <String>[];
  final levels = set.levels;
  if (levels.length != campaignLength) {
    p.add('campaign has ${levels.length} levels, expected $campaignLength');
  }
  for (var i = 0; i < levels.length; i++) {
    final l = levels[i];
    if (l.id != i + 1) p.add('level at index $i has id ${l.id}');
    if (l.biome != expectedBiome(l.id)) {
      p.add('level ${l.id}: biome ${l.biome.name}, expected ${expectedBiome(l.id).name}');
    }
    final b = l.board;
    if (l.id < 16 && b.branches.any((x) => x.isTwig)) p.add('level ${l.id}: twig before 16');
    if (l.id < 31 && b.hasSleepers) p.add('level ${l.id}: sleeper before 31');
    if (l.id < 81 && b.pieces.any((x) => x is Egg)) p.add('level ${l.id}: egg before 81');
    p.addAll(validateLevel(l, resolve: resolve));
  }
  p.addAll(validateCurve([for (final l in levels) l.difficulty]));
  return p;
}

/// The curve rules on a list of difficulty scores (index 0 = level 1).
List<String> validateCurve(List<double> scores) {
  final p = <String>[];
  for (var i = 1; i < scores.length && i < 20; i++) {
    final jump = (scores[i] - scores[i - 1]).abs();
    if (jump > CurveRules.earlyMaxJump + 1e-9) {
      p.add('level ${i + 1}: jump ${jump.toStringAsFixed(2)} > ${CurveRules.earlyMaxJump}');
    }
  }
  for (var start = 20; start < scores.length; start += 10) {
    final end = start + 10 > scores.length ? scores.length : start + 10;
    var found = false;
    for (var i = start; i < end && !found; i++) {
      final avg = runningAverage(scores, i);
      found = scores[i] >= avg * CurveRules.breatherFloor &&
          scores[i] <= avg * CurveRules.breatherCeiling;
    }
    if (!found) p.add('levels ${start + 1}-$end: no breather in the window');
  }
  return p;
}

/// Daily pool rules: size, independence from the campaign, and difficulty.
List<String> validateDaily(LevelSet daily, LevelSet campaign, {bool resolve = true}) {
  final p = <String>[];
  if (daily.levels.length < dailyMinimum) {
    p.add('daily pool has ${daily.levels.length} levels, expected >= $dailyMinimum');
  }
  final campaignKeys = {for (final l in campaign.levels) canonicalKey(l.board)};
  final peak = _mean([
    for (final l in campaign.levels)
      if (l.id > campaign.levels.length - 30) l.difficulty,
  ]);
  for (final l in daily.levels) {
    if (l.board.hasSleepers || l.board.pieces.any((x) => x is Egg)) {
      p.add('daily ${l.id}: dailies use core rules and twigs only');
    }
    if (campaignKeys.contains(canonicalKey(l.board))) {
      p.add('daily ${l.id}: same board as a campaign level');
    }
    for (final e in validateLevel(l, resolve: resolve)) {
      p.add(e.replaceFirst('level', 'daily'));
    }
  }
  final mean = _mean([for (final l in daily.levels) l.difficulty]);
  if (mean >= peak) {
    p.add('daily mean ${mean.toStringAsFixed(1)} is not below the campaign peak ${peak.toStringAsFixed(1)}');
  }
  if (daily.levels.length >= dailyMinimum &&
      (mean < dailyMeanMin || mean > dailyMeanMax)) {
    p.add('daily mean ${mean.toStringAsFixed(1)} is outside $dailyMeanMin-$dailyMeanMax');
  }
  return p;
}

/// Feathers a full first-time 3-star run pays (1 per bird + 10 per level).
int campaignFeathers(LevelSet set) =>
    set.levels.fold(0, (n, l) => n + l.board.pieces.length + 10);

double _mean(List<double> xs) =>
    xs.isEmpty ? 0 : xs.reduce((a, b) => a + b) / xs.length;
