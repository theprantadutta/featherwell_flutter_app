import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/routing/router.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Real timers and rasterization run, then frames advance.
Future<void> settle(WidgetTester tester, {double seconds = 1.5}) async {
  for (var i = 0; i < (seconds * 10).round(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Collects FlutterErrors (overflow, assertions) for the current test.
List<FlutterErrorDetails> captureErrors() {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (d) {
    errors.add(d);
    debugPrint(d.toString());
  };
  addTearDown(() => FlutterError.onError = previous);
  return errors;
}

Future<ProviderContainer> pumpRoute(
  WidgetTester tester,
  String route, {
  required Size size,
  bool dark = false,
  AppSnapshot snapshot = const AppSnapshot(),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [
    appStoreProvider.overrideWithValue(MemoryAppStore(snapshot)),
    audioProvider.overrideWith((ref) async => null),
    ...overrides,
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: buildRouter(initialLocation: route),
    ),
  ));
  await settle(tester);
  return container;
}

const phoneSizes = [Size(360, 640), Size(430, 932)];
