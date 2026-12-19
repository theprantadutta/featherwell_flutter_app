import 'dart:io';

import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/engine/model/phase.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/phase_rewards.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/state/next_up.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:featherwell_flutter_app/ui/screens/game/level_complete_sheet.dart';
import 'package:featherwell_flutter_app/ui/screens/game/phase_complete_sheet.dart';
import 'package:featherwell_flutter_app/ui/screens/home/phase_banner.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _sizes = [Size(360, 640), Size(800, 1340)];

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

List<FlutterErrorDetails> _captureErrors() {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = errors.add;
  addTearDown(() => FlutterError.onError = previous);
  return errors;
}

// Lets real async work (asset loads for outfit thumbnails) finish between frames.
Future<void> _settle(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pump(WidgetTester tester, Widget home, Size size, bool dark) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appStoreProvider.overrideWithValue(MemoryAppStore()),
      audioProvider.overrideWith((ref) async => null),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: appLocalizationsDelegates,
      home: home,
    ),
  ));
}

Widget _overBoard(Widget card) => Builder(
      builder: (context) => Scaffold(
        backgroundColor: FeltColors.of(context).scrim,
        body: SafeArea(child: Center(child: SingleChildScrollView(child: card))),
      ),
    );

Widget _atTop(Widget banner) => Builder(
      builder: (context) => Scaffold(
        backgroundColor: FeltColors.of(context).bg,
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(padding: const EdgeInsets.all(16), child: banner),
          ),
        ),
      ),
    );

void main() {
  late MotionSpec spec;

  setUpAll(() async {
    await _loadFonts();
    spec = MotionSpec.parse(File('assets/motion/motion-spec.json').readAsStringSync());
  });
  setUp(rootBundle.clear);

  for (final size in _sizes) {
    for (final dark in [false, true]) {
      final tag = '${size.width.toInt()}x${size.height.toInt()}_${dark ? 'dark' : 'light'}';

      testWidgets('phase celebration renders cleanly $tag', (tester) async {
        final errors = _captureErrors();
        var continued = false;
        await _pump(
          tester,
          _overBoard(PhaseCompleteSheet(
            chest: PhaseChest(
              phase: Phase.fledgling,
              feathers: 100,
              item: cosmeticById('sun-hat-meadow'),
            ),
            onContinue: () => continued = true,
          )),
          size,
          dark,
        );
        await _settle(tester, 2);
        expect(find.text('Fledgling complete!'), findsOneWidget);
        expect(find.text('+100 feathers'), findsOneWidget);
        expect(find.textContaining('New outfit:'), findsOneWidget);
        expect(find.text('Next: Songbird · Blossom Grove'), findsOneWidget);
        await tester.tap(find.text('Continue'));
        expect(continued, isTrue);
        expect(errors.map((e) => e.exceptionAsString()), isEmpty);
      });

      testWidgets('home phase banner renders cleanly $tag', (tester) async {
        final errors = _captureErrors();
        await _pump(
          tester,
          _atTop(const PhaseBanner(current: 17, highestCompleted: 16, claimedChests: {'phase-chest:hatchling'})),
          size,
          dark,
        );
        await tester.pump();
        expect(find.text('Fledgling'), findsOneWidget);
        expect(find.text('Phase 2 of 6'), findsOneWidget);
        expect(find.text('6 / 20'), findsOneWidget);
        expect(find.text('+100'), findsOneWidget);
        expect(errors.map((e) => e.exceptionAsString()), isEmpty);
      });
    }
  }

  testWidgets('the last phase says the journey is complete', (tester) async {
    final errors = _captureErrors();
    await _pump(
      tester,
      _overBoard(PhaseCompleteSheet(
        chest: const PhaseChest(phase: Phase.maestro, feathers: 400),
        onContinue: () {},
      )),
      const Size(360, 640),
      false,
    );
    await _settle(tester, 2);
    expect(find.text('Maestro complete!'), findsOneWidget);
    expect(find.text('From Hatchling to Maestro. The whole forest is yours.'), findsOneWidget);
    expect(find.textContaining('New outfit:'), findsNothing);
    expect(errors.map((e) => e.exceptionAsString()), isEmpty);
  });

  testWidgets('every phase complete on the banner', (tester) async {
    await _pump(tester, _atTop(const PhaseBanner(current: 150, highestCompleted: 150, claimedChests: {})),
        const Size(360, 640), true);
    await tester.pump();
    expect(find.text('Every phase complete'), findsOneWidget);
    expect(find.text('35 / 35'), findsOneWidget);
  });

  testWidgets('level complete shows the phase and the difficulty bonus', (tester) async {
    final errors = _captureErrors();
    await _pump(
      tester,
      _overBoard(LevelCompleteSheet(
        spec: spec,
        levelNumber: 7,
        stars: 3,
        moves: 14,
        threeStarMoves: 16,
        feathers: 34,
        difficultyBonus: 10,
        phaseLine: 'Hatchling · 7 of 10',
        onNext: () {},
        onReplay: () {},
        onHome: () {},
      )),
      const Size(360, 640),
      false,
    );
    await tester.pump(const Duration(milliseconds: 3400));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Hatchling · 7 of 10'), findsOneWidget);
    expect(find.text('+10 difficulty bonus'), findsOneWidget);
    expect(find.text('+ 34'), findsOneWidget);
    expect(errors.map((e) => e.exceptionAsString()), isEmpty);
  });

  testWidgets('level complete keeps its height when Next and Double turn on', (tester) async {
    await _pump(
      tester,
      _overBoard(LevelCompleteSheet(
        spec: spec,
        levelNumber: 7,
        stars: 3,
        moves: 14,
        threeStarMoves: 16,
        feathers: 34,
        difficultyBonus: 10,
        phaseLine: 'Hatchling · 7 of 10',
        onDoubleFeathers: () async => true,
        onNext: () {},
        onReplay: () {},
        onHome: () {},
      )),
      const Size(360, 640),
      false,
    );
    final heights = <double>{};
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      heights.add(tester.getSize(find.byType(LevelCompleteSheet)).height);
    }
    expect(heights, hasLength(1));
  });

  for (final (size, rows) in [(const Size(360, 640), 1), (const Size(384, 800), 2)]) {
    testWidgets('next up fits ${size.height.toInt()} px with the buttons on screen', (tester) async {
      final errors = _captureErrors();
      var opened = 0;
      await _pump(
        tester,
        _overBoard(LevelCompleteSheet(
          spec: spec,
          levelNumber: 17,
          stars: 3,
          moves: 14,
          threeStarMoves: 16,
          feathers: 34,
          difficultyBonus: 10,
          phaseLine: 'Fledgling · 7 of 20',
          onDoubleFeathers: () async => true,
          goals: nextGoals(
              highestCompleted: 17, playedToday: false, streak: 0, feathers: 20, nextOutfitPrice: 100),
          onOpenDaily: () => opened++,
          onNext: () {},
          onReplay: () {},
          onHome: () {},
        )),
        size,
        false,
      );
      final daily = find.textContaining('Daily Song is waiting');
      await tester.pump(const Duration(milliseconds: 3400));
      await tester.tap(daily, warnIfMissed: false);
      expect(opened, 0, reason: 'guarded like the other buttons');
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(LinearProgressIndicator), findsNWidgets(rows - 1));
      expect(tester.getRect(find.text('Next')).bottom, lessThan(size.height));
      await tester.tap(daily);
      await tester.pump(const Duration(milliseconds: 300));
      expect(opened, 1);
      expect(errors.map((e) => e.exceptionAsString()), isEmpty);
    });
  }
}
