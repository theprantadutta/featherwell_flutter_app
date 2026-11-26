import 'dart:async';

import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/ui/splash/featherwell_splash.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Future<void> ready, VoidCallback onDone) =>
    tester.pumpWidget(MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      home: FeatherwellSplash(
        ready: ready,
        onDone: onDone,
        removeNativeSplash: false,
      ),
    ));

void main() {
  testWidgets('waits for ready, then fades out and reports done', (tester) async {
    final ready = Completer<void>();
    var done = false;
    await _pump(tester, ready.future, () => done = true);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(done, isFalse, reason: 'level data is still loading');
    ready.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(done, isTrue);
  });

  testWidgets('stays at least 900 ms even when ready is instant', (tester) async {
    var done = false;
    await _pump(tester, Future<void>.value(), () => done = true);
    await tester.pump(const Duration(milliseconds: 600));
    expect(done, isFalse);
    await tester.pump(const Duration(milliseconds: 400));
    expect(done, isFalse, reason: 'the fade starts at 900 ms');
    await tester.pump(const Duration(milliseconds: 400));
    expect(done, isTrue);
  });

  testWidgets('a typed ready future that fails still lets the splash leave', (tester) async {
    var done = false;
    final failing = Future<int>.delayed(
        const Duration(milliseconds: 100), () => throw StateError('no levels'));
    await _pump(tester, failing, () => done = true);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));
    expect(done, isTrue);
  });

  testWidgets('a typed ready future that hangs times out after 4 s', (tester) async {
    var done = false;
    await _pump(tester, Completer<int>().future, () => done = true);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 400));
    expect(done, isTrue);
  });
}
