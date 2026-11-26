import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/services/ads/ad_service.dart';
import 'package:featherwell_flutter_app/state/ads.dart';
import 'package:featherwell_flutter_app/engine/model/board.dart';
import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/model/move.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/progress.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/board/board_layout.dart';
import 'package:featherwell_flutter_app/ui/board/board_painter.dart';
import 'package:featherwell_flutter_app/ui/screens/game/game_screen.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const e2eSize = Size(390, 844);

class _StartAt extends ProgressNotifier {
  _StartAt(this.id);
  final int id;
  @override
  Progress build() => Progress(current: id);
}

class _FixedSettings extends SettingsNotifier {
  _FixedSettings(this.initial);
  final Settings initial;
  @override
  Settings build() => initial;
}

/// Lets real timers and rasterization run, then advances frames.
Future<void> settleFrames(WidgetTester tester, {double seconds = 2}) async {
  for (var i = 0; i < (seconds * 10).round(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Collects every FlutterError (overflow, assertion) with full details.
/// Call [ErrorCapture.restore] before any expect().
final class ErrorCapture {
  ErrorCapture(this.errors, this._previous);
  final List<FlutterErrorDetails> errors;
  final void Function(FlutterErrorDetails)? _previous;
  void restore() => FlutterError.onError = _previous;
  List<String> get texts => errors.map((e) => e.exceptionAsString()).toList();
}

ErrorCapture captureErrors() {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    errors.add(details);
    try {
      debugPrint(details.toString());
    } on Object {
      debugPrint(details.exceptionAsString());
    }
  };
  addTearDown(() => FlutterError.onError = previous);
  return ErrorCapture(errors, previous);
}

Future<void> pumpGame(
  WidgetTester tester, {
  required int levelId,
  bool dark = false,
  Settings settings = const Settings(),
  AnalyticsService analytics = const NoAnalytics(),
  AdService? ads,
}) async {
  tester.view.physicalSize = e2eSize * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Intro cards have their own test; here they'd block the taps.
        appStoreProvider.overrideWithValue(
          MemoryAppStore(
            const AppSnapshot(
              giftsClaimed: {'intro:twigs', 'intro:sleepy', 'intro:eggs'},
            ),
          ),
        ),
        audioProvider.overrideWith((ref) async => null),
        progressProvider.overrideWith(() => _StartAt(levelId)),
        settingsProvider.overrideWith(() => _FixedSettings(settings)),
        analyticsProvider.overrideWithValue(analytics),
        if (ads != null) adsProvider.overrideWithValue(ads),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: appLocalizationsDelegates,
        home: const GameScreen(),
      ),
    ),
  );
  for (var i = 0; i < 60 && !boardReady(); i++) {
    await settleFrames(tester, seconds: 0.5);
  }
  debugPrint('board ready: ${boardReady()}');
}

bool boardReady() => find
    .byWidgetPredicate((w) => w is CustomPaint && w.painter is BoardPainter)
    .evaluate()
    .isNotEmpty;

/// Plays the solver's optimal line through screen taps; returns the moves.
Future<List<Move>> playOptimal(WidgetTester tester, LevelDef level) async {
  const area = Size(390, 844 - gameHudHeight - gameBottomHeight);
  final layout = BoardLayout.of(
    level.board,
    area,
  ).shift(const Offset(0, gameHudHeight));
  final moves = (solve(level.board, nodeBudget: 2000000) as Solved).moves;
  for (final m in moves) {
    for (final b in [m.from, m.to]) {
      final g = layout.branches[b];
      await tester.tapAt(layout.toScreen(g.slots[1] - const Offset(0, 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await settleFrames(tester, seconds: 1.2);
  }
  return moves;
}

/// Engine replay of [moves] from [start], returning every intermediate board.
List<Board> replay(Board start, List<Move> moves) {
  final boards = [start];
  for (final m in moves) {
    boards.add(applyMove(boards.last, m).board);
  }
  return boards;
}
