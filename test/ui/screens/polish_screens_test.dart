import 'dart:io';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:featherwell_flutter_app/ui/screens/game/level_complete_sheet.dart';
import 'package:featherwell_flutter_app/ui/screens/game/pause_sheet.dart';
import 'package:featherwell_flutter_app/ui/screens/how_to_play/how_to_play_screen.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Set to a folder to write PNG screenshots: --dart-define=POLISH_SHOTS_DIR=...
const _shotsDir = String.fromEnvironment('POLISH_SHOTS_DIR');
const _sizes = [Size(360, 640), Size(390, 844), Size(430, 932)];
final _boundary = GlobalKey();

Future<void> _loadFonts() async {
  final fredoka = FontLoader('Fredoka');
  for (final w in [400, 500, 600, 700]) {
    fredoka.addFont(rootBundle.load('assets/fonts/Fredoka-$w.ttf'));
  }
  final nunito = FontLoader('Nunito');
  for (final w in [400, 500, 600, 700, 800, 900]) {
    nunito.addFont(rootBundle.load('assets/fonts/Nunito-$w.ttf'));
  }
  await Future.wait([fredoka.load(), nunito.load()]);
}

Future<void> _settle(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shotsDir.isEmpty) return;
  final boundary =
      _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    return image.toByteData(format: ui.ImageByteFormat.png);
  });
  Directory(_shotsDir).createSync(recursive: true);
  File('$_shotsDir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
}

List<FlutterErrorDetails> _captureErrors() {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (d) {
    errors.add(d);
    debugPrint(d.toString());
  };
  addTearDown(() => FlutterError.onError = previous);
  return errors;
}

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  Size size,
  bool dark,
) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appStoreProvider.overrideWithValue(MemoryAppStore()),
        audioProvider.overrideWith((ref) async => null),
      ],
      child: RepaintBoundary(
        key: _boundary,
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          localizationsDelegates: appLocalizationsDelegates,
          home: home,
        ),
      ),
    ),
  );
}

/// A board-colored backdrop so modal cards read as they do over the game.
Widget _overBoard(Widget card) => Builder(
  builder: (context) => Scaffold(
    backgroundColor: FeltColors.of(context).scrim,
    body: SafeArea(
      child: Center(child: SingleChildScrollView(child: card)),
    ),
  ),
);

void main() {
  late MotionSpec spec;

  setUpAll(() async {
    await _loadFonts();
    spec = MotionSpec.parse(
      File('assets/motion/motion-spec.json').readAsStringSync(),
    );
  });
  setUp(rootBundle.clear);

  for (final size in _sizes) {
    for (final dark in [false, true]) {
      final tag =
          '${size.width.toInt()}x${size.height.toInt()}_${dark ? 'dark' : 'light'}';

      testWidgets('level complete renders cleanly $tag', (tester) async {
        final errors = _captureErrors();
        await _pump(
          tester,
          _overBoard(
            LevelCompleteSheet(
              spec: spec,
              levelNumber: 12,
              stars: 3,
              moves: 14,
              threeStarMoves: 16,
              feathers: 24,
              onNext: () {},
              onReplay: () {},
              onHome: () {},
            ),
          ),
          size,
          dark,
        );
        await tester.pump(const Duration(milliseconds: 3400));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Level 12 complete!'), findsOneWidget);
        expect(find.text('+ 24'), findsOneWidget);
        expect(find.text('THE FULL SONG'), findsOneWidget);
        expect(find.text('Next'), findsOneWidget);
        await _shot(tester, 'complete_$tag');
        expect(errors.map((e) => e.exceptionAsString()), isEmpty);
      });

      testWidgets('pause renders cleanly $tag', (tester) async {
        final errors = _captureErrors();
        await _pump(
          tester,
          _overBoard(
            const PauseSheet(
              subtitle: 'Level 12 · Sunny Meadow',
              showStats: false,
            ),
          ),
          size,
          dark,
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Resume'), findsOneWidget);
        expect(
          find.text('Stress test (40 birds)'),
          findsNothing,
          reason: 'developer tools stay collapsed',
        );
        await _shot(tester, 'pause_$tag');
        expect(errors.map((e) => e.exceptionAsString()), isEmpty);
      });

      testWidgets('how to play renders cleanly $tag', (tester) async {
        final errors = _captureErrors();
        await _pump(tester, const HowToPlayScreen(), size, dark);
        await _settle(tester, 3);
        await _shot(tester, 'howto1_$tag');
        await tester.tap(find.text('Next'));
        await _settle(tester, 1.5);
        await _shot(tester, 'howto2_$tag');
        await tester.tap(find.text('Next'));
        await _settle(tester, 1.5);
        expect(find.text('Got it'), findsOneWidget);
        expect(find.text('Skip'), findsNothing);
        await _shot(tester, 'howto3_$tag');
        expect(errors.map((e) => e.exceptionAsString()), isEmpty);
      });
    }
  }

  testWidgets('a tap that skips the sequence never also presses Next', (
    tester,
  ) async {
    var nexts = 0;
    await _pump(
      tester,
      _overBoard(
        LevelCompleteSheet(
          spec: spec,
          levelNumber: 3,
          stars: 3,
          moves: 9,
          threeStarMoves: 13,
          onNext: () => nexts++,
          onReplay: () {},
        ),
      ),
      _sizes[1],
      false,
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Next'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 600));
    expect(nexts, 0, reason: 'the skip tap must not press Next');
    await tester.tap(find.text('Next'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(nexts, 0, reason: 'buttons wait 900 ms after they appear (tap guard)');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(nexts, 1);
  });

  testWidgets('the pause developer row expands on demand', (tester) async {
    await _pump(
      tester,
      _overBoard(
        const PauseSheet(subtitle: 'Level 1 · Sunny Meadow', showStats: false),
      ),
      _sizes[2],
      false,
    );
    await tester.pump();
    expect(find.text('Stress test (40 birds)'), findsNothing);
    await tester.tap(find.textContaining('Developer'));
    await tester.pump();
    expect(find.text('Stress test (40 birds)'), findsOneWidget);
  });
}
