import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/progress.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/screens/game/game_screen.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _StartAt extends ProgressNotifier {
  @override
  Progress build() => const Progress(current: 901);
}

Future<void> _settle(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('the thin-twig intro card shows once, then never again', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = MemoryAppStore();
    Widget app() => ProviderScope(
          overrides: [
            appStoreProvider.overrideWithValue(store),
            audioProvider.overrideWith((ref) async => null),
            progressProvider.overrideWith(_StartAt.new),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: appLocalizationsDelegates,
            home: const GameScreen(),
          ),
        );
    await tester.pumpWidget(app());
    await _settle(tester, 4);
    expect(find.text('Thin twigs'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await _settle(tester, 1);
    expect(find.text('Thin twigs'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app());
    await _settle(tester, 4);
    expect(find.text('Thin twigs'), findsNothing);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
