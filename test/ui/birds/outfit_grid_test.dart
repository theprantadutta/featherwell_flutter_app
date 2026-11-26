import 'dart:io';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/birds/bird_preview.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Every item on every species with Bold silhouettes, one sheet per shape.
// Sheets: flutter test test/ui/birds/outfit_grid_test.dart --dart-define=GRID_DIR=<dir>
const _dir = String.fromEnvironment('GRID_DIR');
const _cell = 132.0;
const _label = 150.0;

Future<void> _loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final w in [600, 800]) {
    loader.addFont(rootBundle
        .load('assets/fonts/Nunito-$w.ttf')
        .then((d) => ByteData.sublistView(d.buffer.asUint8List())));
  }
  await loader.load();
}

Future<void> _settle(WidgetTester tester, double seconds) async {
  for (var i = 0; i < (seconds * 10).round(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

String _name(CosmeticItem i) =>
    i.pack == null ? i.colorway.name : '${i.pattern.name} (${i.pack!.name})';

Widget _sheet(AccessoryShape shape, GlobalKey key) {
  final items = cosmeticCatalog.where((i) => i.shape == shape).toList();
  final scarf = cosmeticById('scarf-classic')!;
  const style = TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF2B2440));
  Widget row(String label, Map<AccessorySlot, CosmeticItem> Function(Species) outfit) => Row(children: [
        SizedBox(width: _label, child: Padding(padding: const EdgeInsets.only(left: 10), child: Text(label, style: style))),
        for (final s in Species.values)
          SizedBox(
            width: _cell,
            height: _cell,
            child: Center(child: BirdPreview(species: s, outfit: outfit(s), size: 110, animate: false)),
          ),
      ]);
  return RepaintBoundary(
    key: key,
    child: Container(
      color: const Color(0xFFF6F0E4),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          SizedBox(width: _label, child: Padding(padding: const EdgeInsets.all(10), child: Text(shape.file, style: style.copyWith(fontSize: 18)))),
          for (final s in Species.values)
            SizedBox(width: _cell, child: Center(child: Text(s.name, style: style))),
        ]),
        row('none', (_) => const {}),
        for (final item in items) row(_name(item), (_) => {item.slot: item}),
        if (shape.slot == AccessorySlot.head)
          row('classic + scarf', (_) => {shape.slot: items.first, AccessorySlot.neck: scarf}),
      ]),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);
  setUp(rootBundle.clear);

  // One test for every sheet: the atlas caches futures statically, and a
  // future made in one testWidgets never completes in the next.
  testWidgets('every item renders on every species with bold silhouettes', (tester) async {
    for (final shape in AccessoryShape.values) {
      final rows = cosmeticCatalog.where((i) => i.shape == shape).length + 3;
      tester.view.physicalSize = Size(_label + _cell * 6, 40 + _cell * rows);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previous);
      final key = GlobalKey();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          appStoreProvider.overrideWithValue(MemoryAppStore(
              const AppSnapshot(settings: Settings(boldSilhouettes: true)))),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: appLocalizationsDelegates,
          home: Align(alignment: Alignment.topLeft, child: _sheet(shape, key)),
        ),
      ));
      await _settle(tester, 10);
      FlutterError.onError = previous;
      expect(errors.map((e) => e.exceptionAsString()), isEmpty);
      if (_dir.isEmpty) continue;
      await tester.runAsync(() async {
        final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_dir/${shape.file}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      });
    }
  });
}
