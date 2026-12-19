import 'dart:io';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/l10n/generated/app_localizations.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/common/empty_state.dart';
import 'package:featherwell_flutter_app/ui/common/loading_state.dart';
import 'package:featherwell_flutter_app/ui/felt/felt_button.dart';
import 'package:featherwell_flutter_app/ui/felt/felt_modal.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:featherwell_flutter_app/ui/routing/router.dart';
import 'package:featherwell_flutter_app/ui/screens/game/level_complete_sheet.dart';
import 'package:featherwell_flutter_app/ui/screens/game/pause_sheet.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:material_ui/material_ui.dart';

// Renders every screen at phone and tablet sizes with zero FlutterErrors.
// Screenshots: flutter test test/ui/layout --dart-define=LAYOUT_DIR=<dir>
const _dir = String.fromEnvironment('LAYOUT_DIR');
const _only = String.fromEnvironment('LAYOUT_ONLY');
const _wait = int.fromEnvironment('LAYOUT_WAIT', defaultValue: 3);

const sizes = {
  'p360': Size(360, 640),
  'p390': Size(390, 844),
  'p430': Size(430, 932),
  't800': Size(800, 1280),
  't1280': Size(1280, 800),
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

final _snapshot = AppSnapshot(
  feathers: 1240,
  currentLevel: 18,
  discovered: Species.values.toSet(),
  ownedItems: const {'beanie-classic', 'scarf-classic', 'sun-hat-classic'},
  equipped: const {
    Species.robin: {AccessorySlot.head: 'beanie-classic', AccessorySlot.neck: 'scarf-classic'},
  },
  giftsClaimed: const {'intro:twigs', 'intro:sleepy', 'intro:eggs', 'map-biome:meadow'},
);

Future<void> _shoot(WidgetTester tester, GlobalKey key, String name) async {
  if (_dir.isEmpty) return;
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

List<FlutterErrorDetails> _capture() {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (d) {
    errors.add(d);
    debugPrint(d.toString());
  };
  addTearDown(() => FlutterError.onError = previous);
  return errors;
}

Widget _app(ProviderContainer c, bool dark, {String? route, Widget? home, Locale? locale}) =>
    UncontrolledProviderScope(
      container: c,
      child: route != null
          ? MaterialApp.router(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              routerConfig: buildRouter(initialLocation: route),
            )
          : MaterialApp(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              home: home,
            ),
    );

void main() {
  setUpAll(_loadFonts);
  setUp(rootBundle.clear);

  final routes = {
    'home': Routes.home,
    'board_short': Routes.playLevel(1),
    'board_full': Routes.playLevel(904),
    'daily': Routes.daily,
    'birdbook': Routes.birdbook,
    'species': Routes.species(Species.bluebird),
    'wardrobe': Routes.wardrobe,
    'settings': Routes.settings,
    'store': Routes.store,
    'howto': Routes.howToPlay,
  };
  final spec = MotionSpec.parse(File('assets/motion/motion-spec.json').readAsStringSync());
  final sheets = <String, Widget Function()>{
    'complete': () => LevelCompleteSheet(
          spec: spec,
          levelNumber: 12,
          stars: 3,
          moves: 14,
          threeStarMoves: 16,
          feathers: 24,
          reduceMotion: true,
          onNext: () {},
          onReplay: () {},
          onHome: () {},
        ),
    'pause': () => const PauseSheet(subtitle: 'Level 12 · Sunny Meadow', showStats: false),
    'stuck': () => FeltModalSheet(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('No moves left'),
            const SizedBox(height: 16),
            FeltButton(label: 'Extra branch', expand: true, onPressed: () {}),
            const SizedBox(height: 10),
            FeltButton(label: 'Undo last move', expand: true, onPressed: () {}),
          ]),
        ),
    'loading': () => const Scaffold(body: LoadingState()),
    'empty': () => Scaffold(
          body: EmptyState(
            title: 'No melodies yet',
            body: "Play today's Daily Song and its melody lands here.",
            actionLabel: "Play today's song",
            onAction: () {},
          ),
        ),
  };

  // Every size and theme in English, then the smallest phone in every other language.
  final passes = [
    for (final size in sizes.keys)
      for (final dark in [false, true]) (sizeName: size, dark: dark, locale: const Locale('en')),
    for (final l in AppLocalizations.supportedLocales)
      if (l.languageCode != 'en') (sizeName: 'p360', dark: false, locale: l),
  ];
  for (final (:sizeName, :dark, :locale) in passes) {
    final size = sizes[sizeName]!;
    final theme = locale.languageCode == 'en' ? (dark ? 'dark' : 'light') : locale.languageCode;
    {
      for (final MapEntry(key: name, value: route) in routes.entries) {
        final id = '${name}_${sizeName}_$theme';
        if (_only.isNotEmpty && !id.contains(_only)) continue;
        testWidgets('$id renders cleanly', (tester) async {
          final errors = _capture();
          Intl.defaultLocale = locale.languageCode;
          addTearDown(() => Intl.defaultLocale = null);
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final c = ProviderContainer(overrides: [
            appStoreProvider.overrideWithValue(MemoryAppStore(_snapshot)),
            audioProvider.overrideWith((ref) async => null),
          ]);
          addTearDown(c.dispose);
          final key = GlobalKey();
          await tester.pumpWidget(RepaintBoundary(key: key, child: _app(c, dark, route: route, locale: locale)));
          await _settle(tester, _wait.toDouble());
          await _shoot(tester, key, id);
          expect(errors, isEmpty);
        }, timeout: const Timeout(Duration(minutes: 2)));
      }
      for (final MapEntry(key: name, value: build) in sheets.entries) {
        final id = '${name}_${sizeName}_$theme';
        if (_only.isNotEmpty && !id.contains(_only)) continue;
        testWidgets('$id renders cleanly', (tester) async {
          final errors = _capture();
          Intl.defaultLocale = locale.languageCode;
          addTearDown(() => Intl.defaultLocale = null);
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final c = ProviderContainer(overrides: [
            appStoreProvider.overrideWithValue(MemoryAppStore(_snapshot)),
            audioProvider.overrideWith((ref) async => null),
          ]);
          addTearDown(c.dispose);
          final key = GlobalKey();
          final sheet = build();
          final home = sheet is Scaffold
              ? sheet
              : Scaffold(
                  backgroundColor: const Color(0xFF8E8A86),
                  body: Center(child: sheet),
                );
          await tester.pumpWidget(RepaintBoundary(key: key, child: _app(c, dark, home: home, locale: locale)));
          await _settle(tester, 2.5);
          await _shoot(tester, key, id);
          expect(errors, isEmpty);
        }, timeout: const Timeout(Duration(minutes: 2)));
      }
    }
  }
}
