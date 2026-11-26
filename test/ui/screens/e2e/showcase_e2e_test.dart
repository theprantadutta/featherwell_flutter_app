import 'package:flutter/services.dart';
import 'package:featherwell_flutter_app/engine/model/piece.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/state/level_catalog.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'e2e_harness.dart';

typedef _Run = ({int level, bool dark, bool bold, bool reduce});

final _runs = <_Run>[
  for (final id in [901, 902, 903])
    (level: id, dark: false, bold: false, reduce: false),
  for (final dark in [false, true])
    for (final bold in [false, true])
      (level: 904, dark: dark, bold: bold, reduce: false),
  (level: 902, dark: true, bold: true, reduce: false),
  (level: 903, dark: true, bold: true, reduce: false),
  (level: 904, dark: false, bold: false, reduce: true),
  (level: 902, dark: false, bold: false, reduce: true),
];

void main() {
  // The asset bundle cache from a previous test never resolves in the next one.
  setUp(rootBundle.clear);
  for (final run in _runs) {
    final name =
        'showcase ${run.level} '
        '${run.dark ? 'night' : 'day'}${run.bold ? ' bold' : ''}'
        '${run.reduce ? ' reduce-motion' : ''} plays to completion cleanly';
    testWidgets(name, (tester) async {
      final errors = captureErrors();
      final level = builtInLevel(run.level);
      await pumpGame(
        tester,
        levelId: run.level,
        dark: run.dark,
        settings: Settings(boldSilhouettes: run.bold, reduceMotion: run.reduce),
      );
      expect(find.text('Level ${run.level}'), findsOneWidget);

      final moves = await playOptimal(tester, level);
      await settleFrames(tester, seconds: 7);

      final exception = tester.takeException()?.toString();
      errors.restore();
      final errorTexts = errors.texts;
      if (find.text('Level ${run.level} complete!').evaluate().isEmpty) {
        final visible = find
            .byType(Text)
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .whereType<String>()
            .join(' | ');
        debugPrint('NOT COMPLETE ${run.level}: visible texts: $visible');
      }
      expect(find.text('Level ${run.level} complete!'), findsOneWidget);
      expect(find.text('${level.minMoves} moves'), findsOneWidget);
      expect(moves.length, level.minMoves);

      final boards = replay(level.board, moves);
      if (level.board.hasSleepers) {
        final wakeAt = boards.indexWhere((b) => !b.hasSleepers);
        expect(wakeAt, greaterThan(0), reason: 'every sleeper wakes');
        expect(boards.skip(wakeAt).every((b) => !b.hasSleepers), isTrue);
      }
      if (level.board.pieces.any((p) => p is Egg)) {
        final hatchedAt = boards.indexWhere(
          (b) => !b.pieces.any((p) => p is Egg),
        );
        expect(hatchedAt, greaterThan(0), reason: 'every egg hatches');
        var hatchEvents = 0;
        for (var i = 0; i < moves.length; i++) {
          hatchEvents += applyMove(
            boards[i],
            moves[i],
          ).events.whereType<EggHatched>().length;
        }
        expect(hatchEvents, level.board.pieces.whereType<Egg>().length);
      }
      expect(exception, isNull);
      expect(errorTexts, isEmpty);
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
