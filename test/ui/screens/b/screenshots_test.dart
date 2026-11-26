import 'dart:io';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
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

import 'b_harness.dart';

// Writes screenshots for side-by-side review with the mockups:
// flutter test test/ui/screens/b/screenshots_test.dart --dart-define=SCREENSHOT_DIR=<dir>
const _dir = String.fromEnvironment('SCREENSHOT_DIR');

Future<void> _loadFonts() async {
  for (final (family, weights) in [
    ('Fredoka', [400, 500, 600, 700]),
    ('Nunito', [400, 500, 600, 700, 800, 900]),
  ]) {
    final loader = FontLoader(family);
    for (final w in weights) {
      loader.addFont(
        rootBundle
            .load('assets/fonts/$family-$w.ttf')
            .then((d) => ByteData.sublistView(d.buffer.asUint8List())),
      );
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);
  setUp(rootBundle.clear);

  final snapshot = AppSnapshot(
    feathers: 1240,
    discovered: Species.values.toSet(),
    ownedItems: {
      'beanie-classic',
      'sun-hat-classic',
      'scarf-classic',
      'beanie-night',
    },
    equipped: {
      Species.robin: {
        AccessorySlot.head: 'beanie-classic',
        AccessorySlot.neck: 'scarf-classic',
      },
    },
  );
  final routes = {
    'birdbook': Routes.birdbook,
    'species': Routes.species(Species.bluebird),
    'wardrobe': Routes.wardrobe,
  };
  for (final size in const [Size(360, 640), Size(390, 844), Size(430, 932)]) {
    for (final dark in [false, true]) {
      for (final MapEntry(key: name, value: route) in routes.entries) {
        testWidgets('$name ${size.width.toInt()}x${size.height.toInt()} '
            '${dark ? 'dark' : 'light'} renders cleanly', (tester) async {
          final errors = captureErrors();
          tester.view.physicalSize = size * 2;
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          final key = GlobalKey();
          final container = ProviderContainer(
            overrides: [
              appStoreProvider.overrideWithValue(MemoryAppStore(snapshot)),
              audioProvider.overrideWith((ref) async => null),
            ],
          );
          addTearDown(container.dispose);
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: UncontrolledProviderScope(
                container: container,
                child: MaterialApp.router(
                  theme: AppTheme.light,
                  darkTheme: AppTheme.dark,
                  themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                  localizationsDelegates: appLocalizationsDelegates,
                  routerConfig: buildRouter(initialLocation: route),
                ),
              ),
            ),
          );
          await settle(tester, seconds: 3);
          if (_dir.isNotEmpty) {
            await tester.runAsync(() async {
              final boundary =
                  key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage(pixelRatio: 2);
              final png = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              File(
                  '$_dir/${name}_${size.width.toInt()}_${dark ? 'dark' : 'light'}.png',
                )
                ..createSync(recursive: true)
                ..writeAsBytesSync(png!.buffer.asUint8List());
            });
          }
          expect(errors, isEmpty);
        });
      }
    }
  }
}
