import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/level_catalog.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/ui/board/board_layout.dart';
import 'package:featherwell_flutter_app/ui/screens/game/game_screen.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _size = Size(390, 844);

Future<void> _settle(WidgetTester tester, {int seconds = 2}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _play(WidgetTester tester, LevelDef level) async {
  const area = Size(390, 844 - gameHudHeight - gameBottomHeight);
  final layout = BoardLayout.of(level.board, area).shift(const Offset(0, gameHudHeight));
  final moves = (solve(level.board) as Solved).moves;
  for (final m in moves) {
    for (final b in [m.from, m.to]) {
      final g = layout.branches[b];
      await tester.tapAt(layout.toScreen(g.slots[1] - const Offset(0, 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _settle(tester, seconds: 1);
  }
}

void main() {
  // Assets cached by one test never finish loading in the next.
  setUp(rootBundle.clear);

  testWidgets('a window with no room yet draws nothing, then the board once it has a size',
      (tester) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [audioProvider.overrideWith((ref) async => null)],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: appLocalizationsDelegates,
        home: const GameScreen(),
      ),
    ));
    // iOS can report a zero or tiny window while the app opens or goes to the background.
    for (final size in const [Size.zero, Size(390, 0), Size(390, 60)]) {
      tester.view.physicalSize = size * 3;
      await _settle(tester);
      expect(tester.takeException(), isNull, reason: '$size');
    }
    tester.view.physicalSize = _size * 3;
    await _settle(tester, seconds: 3);
    expect(tester.takeException(), isNull);
    expect(find.text('Level 1'), findsOneWidget);
  });

  testWidgets('plays level 1, presses Next, and level 2 loads cleanly',
      (tester) async {
    tester.view.physicalSize = _size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      debugPrint(details.toString());
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);

    await tester.pumpWidget(ProviderScope(
      overrides: [audioProvider.overrideWith((ref) async => null)],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: appLocalizationsDelegates,
        home: const GameScreen(),
      ),
    ));
    await _settle(tester, seconds: 4);
    expect(find.text('Level 1'), findsOneWidget);

    await _play(tester, builtInLevel(1));
    await _settle(tester, seconds: 6);
    expect(find.text('Level 1 complete!'), findsOneWidget);
    // The card's buttons wait 900 ms after they appear (tap guard).
    await _settle(tester, seconds: 2);

    await tester.tap(find.text('Next'));
    await _settle(tester, seconds: 3);
    final error = tester.takeException();
    if (error != null) debugPrint((error as FlutterError).toStringDeep());
    expect(error, isNull);
    expect(find.text('Level 2'), findsOneWidget);

    await _play(tester, builtInLevel(2));
    await _settle(tester, seconds: 6);
    expect(find.text('Level 2 complete!'), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
