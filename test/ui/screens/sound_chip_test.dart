import 'dart:async';

import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/services/audio/volume_source.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/screens/game/game_screen.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final class _FakeVolume implements VolumeSource {
  _FakeVolume(this.volume);
  double volume;
  final _changes = StreamController<double>.broadcast();

  void set(double v) {
    volume = v;
    _changes.add(v);
  }

  @override
  Future<double?> current() async => volume;

  @override
  Stream<double> changes() => _changes.stream;
}

Future<void> _settle(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<_FakeVolume> _pump(WidgetTester tester, double volume) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final fake = _FakeVolume(volume);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appStoreProvider.overrideWithValue(MemoryAppStore()),
      audioProvider.overrideWith((ref) async => null),
      volumeSourceProvider.overrideWithValue(fake),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: appLocalizationsDelegates,
      home: const GameScreen(),
    ),
  ));
  await _settle(tester, 4);
  return fake;
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('muted on level 1 shows the chip; raising the volume hides it',
      (tester) async {
    final fake = await _pump(tester, 0);
    expect(find.text('Best with sound'), findsOneWidget);
    fake.set(0.4);
    await _settle(tester, 1);
    expect(find.text('Best with sound'), findsNothing);
  });

  testWidgets('the close button dismisses the chip', (tester) async {
    await _pump(tester, 0);
    await tester.tap(find.byTooltip('Dismiss'));
    await _settle(tester, 1);
    expect(find.text('Best with sound'), findsNothing);
  });

  testWidgets('no chip when the device is audible', (tester) async {
    await _pump(tester, 0.6);
    expect(find.text('Best with sound'), findsNothing);
  });
}
