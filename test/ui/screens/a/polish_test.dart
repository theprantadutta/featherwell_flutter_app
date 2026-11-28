import 'dart:io';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/routing/router.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Set to write screenshots for visual review: `--dart-define=SHOT_DIR=dir`.
const _shotDir = String.fromEnvironment('SHOT_DIR');

Future<void> _settle(WidgetTester tester, {double seconds = 1.5}) async {
  for (var i = 0; i < (seconds * 10).round(); i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

AppSnapshot _played(int levels) => AppSnapshot(
      currentLevel: levels + 1,
      levels: {
        for (var i = 1; i <= levels; i++)
          i: LevelRecord(stars: 1 + i % 3, bestMoves: 10, levelSetVersion: 1),
      },
      feathers: 1240,
    );

final _boundary = GlobalKey();

Future<void> _pump(WidgetTester tester, String location, Size size,
    {bool dark = false, AppSnapshot snapshot = const AppSnapshot()}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appStoreProvider.overrideWithValue(MemoryAppStore(snapshot)),
      audioProvider.overrideWith((ref) async => null),
    ],
    child: RepaintBoundary(
      key: _boundary,
      child: MaterialApp.router(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: appLocalizationsDelegates,
        routerConfig: buildRouter(initialLocation: location),
      ),
    ),
  ));
  await _settle(tester);
}

Future<void> _shot(WidgetTester tester, String name) async {
  if (_shotDir.isEmpty) return;
  await tester.runAsync(() async {
    final boundary =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(_shotDir).createSync(recursive: true);
    File('$_shotDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> _loadFonts() async {
  for (final (family, weights) in [
    ('Fredoka', [400, 500, 600, 700]),
    ('Nunito', [400, 500, 600, 700, 800, 900]),
  ]) {
    final loader = FontLoader(family);
    for (final w in weights) {
      loader.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
    }
    await loader.load();
  }
}

void main() {
  setUp(() {
    rootBundle.clear();
    PackageInfo.setMockInitialValues(
      appName: 'Featherwell',
      packageName: 'com.pranta.featherwell',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('the locked Daily Song toast floats above the cards and Play',
      (tester) async {
    await _pump(tester, Routes.home, const Size(390, 844), snapshot: _played(3));
    await tester.tap(find.text('Unlocks after level 15'));
    await _settle(tester, seconds: 0.5);
    expect(find.byType(SnackBar), findsNothing);
    final toast = tester.getRect(find.text('Unlocks after level 15').last);
    final play = tester.getRect(find.text('Play Level 4'));
    final card = tester.getRect(find.text('Unlocks after level 15').first);
    expect(toast.bottom, lessThan(card.top));
    expect(toast.bottom, lessThan(play.top));
    await _settle(tester, seconds: 3);
  });

  testWidgets('the Sunny Meadow sign marks the start of the map, clear of the cards',
      (tester) async {
    await _pump(tester, Routes.home, const Size(390, 844), snapshot: _played(0));
    final label = find.text('Sunny Meadow');
    expect(label, findsOneWidget);
    final cards = tester.getRect(find.text('Birdbook'));
    final rect = tester.getRect(label);
    expect(rect.bottom, lessThan(cards.top));
    expect(rect.top, greaterThan(0));
  });

  test('system bars are transparent with theme-matched icons', () {
    final day = systemBarsFor(Brightness.light);
    final night = systemBarsFor(Brightness.dark);
    expect(day.systemNavigationBarColor!.a, 0);
    expect(day.systemNavigationBarIconBrightness, Brightness.dark);
    expect(night.systemNavigationBarIconBrightness, Brightness.light);
    expect(day.statusBarIconBrightness, Brightness.dark);
  });

  if (_shotDir.isNotEmpty) {
    for (final size in const [
      Size(360, 640),
      Size(390, 844),
      Size(430, 932),
      Size(800, 1340),
    ]) {
      for (final dark in [false, true]) {
        final tag = '${size.width.toInt()}x${size.height.toInt()}_${dark ? 'night' : 'day'}';
        testWidgets('screenshots $tag', (tester) async {
          await tester.runAsync(_loadFonts);
          await _pump(tester, Routes.home, size, dark: dark, snapshot: _played(12));
          await _shot(tester, 'home_$tag');
          await _pump(tester, Routes.store, size, dark: dark, snapshot: _played(12));
          await _shot(tester, 'store_$tag');
          await _pump(tester, Routes.playLevel(8), size, dark: dark, snapshot: _played(12));
          await _settle(tester, seconds: 3);
          await _shot(tester, 'board_$tag');
        }, timeout: const Timeout(Duration(minutes: 3)));
      }
    }
  }
}
