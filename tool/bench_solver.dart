import 'package:featherwell_flutter_app/engine/generator/dealer.dart';
import 'package:featherwell_flutter_app/engine/generator/difficulty.dart';
import 'package:featherwell_flutter_app/engine/generator/pcg32.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';

// ignore_for_file: avoid_print

/// Solver throughput on full-size v1 boards: dart run tool/bench_solver.dart
void main(List<String> args) {
  final count = args.isEmpty ? 20 : int.parse(args.first);
  final specs = {
    '6sp 8br 2 spare': const DealSpec(
        species: Species.values, capacities: [4, 4, 4, 4, 4, 4, 4, 4]),
    '6sp 7br 1 spare': const DealSpec(
        species: Species.values, capacities: [4, 4, 4, 4, 4, 4, 4]),
    '6sp 8br twigs': const DealSpec(
        species: Species.values, capacities: [4, 4, 4, 4, 4, 4, 3, 2]),
    '6sp 8br 3 sleepers': const DealSpec(
        species: Species.values,
        capacities: [4, 4, 4, 4, 4, 4, 4, 4],
        sleepers: 3),
    '6sp 8br 3 eggs': const DealSpec(
        species: Species.values,
        capacities: [4, 4, 4, 4, 4, 4, 4, 4],
        eggs: 3),
  };
  for (final entry in specs.entries) {
    final rng = Pcg32(99);
    var solved = 0, unsolvable = 0, budget = 0, maxNodes = 0, totalMs = 0;
    var maxMoves = 0, scoreMs = 0;
    double maxScore = 0;
    var done = 0;
    while (done < count) {
      final board = deal(entry.value, rng);
      if (board == null) continue;
      final sw = Stopwatch()..start();
      final r = solve(board, nodeBudget: 2000000);
      totalMs += sw.elapsedMilliseconds;
      if (r.nodes > maxNodes) maxNodes = r.nodes;
      switch (r) {
        case Solved(:final moves):
          solved++;
          if (moves.length > maxMoves) maxMoves = moves.length;
          final sw2 = Stopwatch()..start();
          final report = scoreDifficulty(board, moves);
          scoreMs += sw2.elapsedMilliseconds;
          if (report.score > maxScore) maxScore = report.score;
        case Unsolvable():
          unsolvable++;
        case BudgetExceeded():
          budget++;
      }
      done++;
    }
    print('${entry.key}: solved $solved, unsolvable $unsolvable, '
        'budget $budget, max nodes $maxNodes, max moves $maxMoves, '
        'avg ${totalMs ~/ count} ms, score avg ${solved == 0 ? 0 : scoreMs ~/ solved} ms, '
        'max score ${maxScore.toStringAsFixed(1)}');
  }
}
