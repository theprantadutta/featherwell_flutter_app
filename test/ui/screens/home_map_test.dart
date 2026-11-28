import 'dart:io';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/routing/router.dart';
import 'package:featherwell_flutter_app/ui/screens/home/home_map.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Home map scenery at every size, theme and stage of the campaign.
// Screenshots: flutter test test/ui/screens/home_map_test.dart --dart-define=HOME_DIR=<dir>
const _dir = String.fromEnvironment('HOME_DIR');
const _only = String.fromEnvironment('HOME_ONLY');

const _sizes = {
  'p360': Size(360, 640),
  'p390': Size(390, 844),
  'p430': Size(430, 932),
  't800': Size(800, 1280),
  't1024': Size(1024, 1366),
};

Future<void> _loadFonts() async {
  for (final (family, weights) in [
    ('Fredoka', [400, 500, 600, 700]),
    ('Nunito', [400, 500, 600, 700, 800, 900]),
  ]) {
    final loader = FontLoader(family);
    for (final w in weights) {
      loader.addFont(rootBundle
          .load('assets/fonts/$family-$w.ttf')
          .then((d) => ByteData.sublistView(d.buffer.asUint8List())));
    }
    await loader.load();
  }
}

Future<void> _settle(WidgetTester tester, double seconds) async {
  for (var i = 0; i < (seconds * 10).round(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

AppSnapshot _at(int current) => AppSnapshot(
      currentLevel: current,
      feathers: 1240,
      discovered: Species.values.toSet(),
      levels: {
        for (var i = 1; i < current; i++)
          i: LevelRecord(stars: 1 + i % 3, bestMoves: 10, levelSetVersion: 1),
      },
      giftsClaimed: const {
        'intro:twigs', 'intro:sleepy', 'intro:eggs',
        'map-biome:meadow', 'map-biome:blossom', 'map-biome:autumn',
      },
    );

Future<void> _pump(WidgetTester tester, Size size, bool dark, int current,
    GlobalKey key) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = ProviderContainer(overrides: [
    appStoreProvider.overrideWithValue(MemoryAppStore(_at(current))),
    audioProvider.overrideWith((ref) async => null),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(RepaintBoundary(
    key: key,
    child: UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: appLocalizationsDelegates,
        routerConfig: buildRouter(initialLocation: Routes.home),
      ),
    ),
  ));
  await _settle(tester, 3);
}

void main() {
  setUpAll(_loadFonts);
  setUp(rootBundle.clear);

  for (final MapEntry(key: sizeName, value: size) in _sizes.entries) {
    for (final dark in [false, true]) {
      for (final level in [1, 18, 29, 45, 110]) {
        final id = 'home_${sizeName}_${dark ? 'dark' : 'light'}_L$level';
        if (_only.isNotEmpty && !id.contains(_only)) continue;
        testWidgets('$id renders cleanly', (tester) async {
          final errors = <FlutterErrorDetails>[];
          final previous = FlutterError.onError;
          FlutterError.onError = errors.add;
          addTearDown(() => FlutterError.onError = previous);
          final key = GlobalKey();
          await _pump(tester, size, dark, level, key);
          FlutterError.onError = previous;
          expect(errors.map((e) => e.exceptionAsString()), isEmpty);
          expect(find.text('Play Level $level'), findsOneWidget);
          if (_dir.isEmpty) return;
          await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final image = await boundary.toImage(pixelRatio: 1);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File('$_dir/$id.png')
              ..createSync(recursive: true)
              ..writeAsBytesSync(png!.buffer.asUint8List());
          });
        }, timeout: const Timeout(Duration(minutes: 2)));
      }
    }
  }

  testWidgets('each biome has a sign; locked ones say when they open', (tester) async {
    await _pump(tester, const Size(390, 844), false, 18, GlobalKey());
    expect(find.text('Sunny Meadow', skipOffstage: false), findsOneWidget);
    expect(find.text('Blossom Grove', skipOffstage: false), findsOneWidget);
    expect(find.text('Autumn Woods', skipOffstage: false), findsOneWidget);
    expect(find.text('Unlocks at level 31', skipOffstage: false), findsOneWidget);
    expect(find.text('Unlocks at level 81', skipOffstage: false), findsOneWidget);
  });

  testWidgets('reaching a biome lifts its mist and sign lock', (tester) async {
    await _pump(tester, const Size(390, 844), false, 45, GlobalKey());
    expect(find.text('Unlocks at level 31', skipOffstage: false), findsNothing);
    expect(find.text('Unlocks at level 81', skipOffstage: false), findsOneWidget);
  });

  test('scene locks biomes by progress and perches birds only where unlocked', () {
    final g = HomeMapGeometry(width: 390, levels: 150, topPad: 120, bottomPad: 250);
    final scene = HomeScene(
        geometry: g, night: false, current: 45, discovered: Species.values.toSet());
    expect(scene.locked(Biome.meadow), isFalse);
    expect(scene.locked(Biome.blossom), isFalse);
    expect(scene.locked(Biome.autumn), isTrue);
    final autumnTop = g.band(Biome.autumn).bottom;
    expect(scene.perches, isNotEmpty);
    expect(scene.perches.every((p) => p.at.dy > autumnTop), isTrue);
  });

  test('the path keeps a phone-width swing on tablets', () {
    final g = HomeMapGeometry(width: 1024, levels: 150, topPad: 120, bottomPad: 250);
    final xs = [for (var id = 1; id <= 150; id++) g.nodeCenter(id).dx];
    final swing = xs.reduce((a, b) => a > b ? a : b) - xs.reduce((a, b) => a < b ? a : b);
    expect(swing, lessThanOrEqualTo(HomeMapGeometry.maxPathSpan * 0.54 + 1));
  });
}
