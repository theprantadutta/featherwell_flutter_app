import '../model/board.dart';
import '../model/level.dart';
import '../solver/solver.dart';
import 'dealer.dart';
import 'difficulty.dart';
import 'pcg32.dart';
import 'schedule.dart';

/// A dealt, solved and scored board for one slot.
final class Candidate {
  const Candidate(this.board, this.minMoves, this.report);
  final Board board;
  final int minMoves;
  final DifficultyReport report;
  double get score => report.score;
}

/// Mixes the master seed with a slot id so slots generate independently (and in
/// any order or isolate) yet deterministically.
int slotSeed(int masterSeed, int id) {
  var h = (masterSeed ^ 0x9E3779B9) * 0x85EBCA6B + id * 0xC2B2AE35;
  h ^= h >>> 15;
  h *= 0x27D4EB2F;
  h ^= h >>> 13;
  return h & 0x7FFFFFFF;
}

/// Up to [count] accepted candidates for [slot], sorted by score. Every one is
/// solvable with a proven minimum; boards the solver can't settle are discarded.
/// Never generated backwards from a solved board.
List<Candidate> candidatesFor(
  SlotSpec slot,
  int masterSeed, {
  int count = 10,
  int maxDeals = 600,
  int maxMoves = 30,
  int solveBudget = 1500000,
}) {
  final rng = Pcg32(slotSeed(masterSeed, slot.id));
  final spec = DealSpec(
    species: slot.species,
    capacities: slot.capacities,
    sleepers: slot.sleepers,
    eggs: slot.eggs,
  );
  final seen = <int>{};
  final out = <Candidate>[];
  for (var i = 0; i < maxDeals && out.length < count; i++) {
    final board = deal(spec, rng);
    if (board == null || !seen.add(board.hashCode)) continue;
    final result = solve(board, nodeBudget: solveBudget);
    if (result is! Solved || !result.optimal) continue;
    if (result.moves.length < 6 || result.moves.length > maxMoves) continue;
    final report = scoreDifficulty(board, result.moves);
    if (report.trapRate > slot.maxTrapRate) continue;
    out.add(Candidate(board, result.moves.length, report));
  }
  out.sort((a, b) => a.score.compareTo(b.score));
  return out;
}

/// Curve rules shared by selection and the validator.
abstract final class CurveRules {
  /// Largest allowed step between consecutive levels in the first 20.
  static const earlyMaxJump = 5.0;

  /// A breather sits in [floor, ceiling] × the average of the previous 10.
  static const breatherFloor = 0.6;
  static const breatherCeiling = 0.9;
  static const breatherAim = 0.75;
}

double runningAverage(List<double> scores, int index, {int window = 10}) {
  final from = index - window < 0 ? 0 : index - window;
  var sum = 0.0;
  for (var i = from; i < index; i++) {
    sum += scores[i];
  }
  return index == from ? 0 : sum / (index - from);
}

/// Chooses one candidate per slot, in order, to follow a smooth curve from the
/// last hand-tuned score up to [peak]. [prior] are the scores of levels before
/// the first slot (the hand-tuned onboarding).
List<Candidate> selectCampaign(
  List<SlotSpec> slots,
  List<List<Candidate>> pools, {
  required List<double> prior,
  required double peak,
}) {
  final scores = [...prior];
  final chosen = <Candidate>[];
  final start = prior.last;
  final firstId = slots.first.id;
  final lastId = slots.last.id;
  for (var i = 0; i < slots.length; i++) {
    final slot = slots[i];
    final pool = pools[i];
    if (pool.isEmpty) throw StateError('No candidates for level ${slot.id}');
    final progress = (slot.id - firstId) / (lastId - firstId);
    final target = start + (peak - start) * _ease(progress);
    final index = scores.length;
    Candidate pick;
    if (slot.breather) {
      final avg = runningAverage(scores, index);
      pick = _closest(pool, avg * CurveRules.breatherAim,
          min: avg * CurveRules.breatherFloor, max: avg * CurveRules.breatherCeiling);
    } else if (slot.id <= 20) {
      final prev = scores.last;
      pick = _closest(pool, target,
          min: prev - CurveRules.earlyMaxJump, max: prev + CurveRules.earlyMaxJump);
    } else {
      pick = _closest(pool, target);
    }
    chosen.add(pick);
    scores.add(pick.score);
  }
  return chosen;
}

/// Daily picks: as close as possible to [target] (a little below the peak).
List<Candidate> selectDaily(List<List<Candidate>> pools, double target) => [
      for (final pool in pools) _closest(pool, target),
    ];

double _ease(double t) => 1 - (1 - t) * (1 - t) * (1 - t * 0.35);

Candidate _closest(List<Candidate> pool, double target,
    {double min = double.negativeInfinity, double max = double.infinity}) {
  final inRange = pool.where((c) => c.score >= min && c.score <= max).toList();
  final from = inRange.isEmpty ? pool : inRange;
  var best = from.first;
  for (final c in from) {
    if ((c.score - target).abs() < (best.score - target).abs()) best = c;
  }
  return best;
}

/// The generated level for a slot.
LevelDef levelFrom(SlotSpec slot, Candidate c) => LevelDef(
      id: slot.id,
      biome: slot.biome,
      board: c.board,
      minMoves: c.minMoves,
      difficulty: (c.score * 100).roundToDouble() / 100,
    );
