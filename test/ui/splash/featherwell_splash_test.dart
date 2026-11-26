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
}
