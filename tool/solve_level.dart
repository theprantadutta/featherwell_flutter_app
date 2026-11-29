import 'dart:io';

import 'package:featherwell_flutter_app/data/levels/level_codec.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';

// ignore_for_file: avoid_print

/// Prints a level's branches and a shortest solution (store shots, support):
///   dart run tool/solve_level.dart 35          (campaign level)
///   dart run tool/solve_level.dart 2026-11-29  (that day's Daily Song; same index as dailyIndex in level_repository)
void main(List<String> args) {
  final date = DateTime.tryParse(args.first);
  final file = date == null ? 'campaign' : 'daily';
  final set = decodeLevelSet(File('assets/levels/$file.bin').readAsBytesSync());
  final level = date == null
      ? set.levels.firstWhere((l) => l.id == int.parse(args.first))
      : set.levels[DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(2027)).inDays % set.levels.length];
  for (var i = 0; i < level.board.length; i++) {
    print('branch $i: ${level.board.branches[i]}');
  }
  switch (solve(level.board, nodeBudget: 2000000)) {
    case Solved(:final moves):
      print('${moves.length} moves (min ${level.minMoves}): ${moves.map((m) => '${m.from}>${m.to}').join(' ')}');
    case final other:
      print('not solved: $other');
  }
}
