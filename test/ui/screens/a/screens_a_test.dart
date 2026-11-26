import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/services/links/link_launcher.dart';
import 'package:featherwell_flutter_app/state/links.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/progress.dart';
import 'package:featherwell_flutter_app/ui/common/links.dart';
import 'package:featherwell_flutter_app/ui/screens/game/game_screen.dart';
import 'package:featherwell_flutter_app/ui/felt/felt_toggle.dart';
import 'package:featherwell_flutter_app/ui/routing/router.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../common/parental_gate_helper.dart';

const _sizes = [Size(360, 640), Size(430, 932)];

/// Records opened links instead of leaving the app.
final class _FakeLinks implements LinkLauncher {
  _FakeLinks({this.succeeds = true});
  final bool succeeds;
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return succeeds;
  }
}

Finder _toggle(String label) => find.byWidgetPredicate(
    (w) => w is FeltToggle && w.semanticLabel == label);

Future<void> _settle(WidgetTester tester, {double seconds = 1.5}) async {
  for (var i = 0; i < (seconds * 10).round(); i++) {
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps the real router at [location]; returns the provider container.
Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required String location,
  required Size size,
  bool dark = false,
  AppSnapshot snapshot = const AppSnapshot(),
  LinkLauncher? links,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [
    appStoreProvider.overrideWithValue(MemoryAppStore(snapshot)),
    audioProvider.overrideWith((ref) async => null),
    linkLauncherProvider.overrideWithValue(links ?? _FakeLinks()),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: buildRouter(initialLocation: location),
    ),
  ));
  await _settle(tester);
  return container;
}

List<FlutterErrorDetails> _captureErrors() {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    errors.add(details);
    debugPrint(details.toString());
  };
  addTearDown(() => FlutterError.onError = previous);
  return errors;
}

AppSnapshot _played(int levels) => AppSnapshot(
      currentLevel: levels + 1,
      levels: {
        for (var i = 1; i <= levels; i++)
          i: LevelRecord(stars: 1 + i % 3, bestMoves: 10, levelSetVersion: 1),
      },
      feathers: 1240,
    );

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

  for (final location in [
    Routes.home,
    Routes.settings,
    Routes.store,
    Routes.howToPlay,
  ]) {
    for (final size in _sizes) {
      for (final dark in [false, true]) {
        testWidgets(
            '$location renders cleanly at ${size.width.toInt()}x'
            '${size.height.toInt()} ${dark ? 'night' : 'day'}', (tester) async {
          final errors = _captureErrors();
          await _pump(tester,
              location: location, size: size, dark: dark, snapshot: _played(40));
          expect(tester.takeException(), isNull);
          expect(errors.map((e) => e.exceptionAsString()), isEmpty);
        });
      }
    }
  }

  testWidgets('settings toggles and theme persist into settings', (tester) async {
    final container =
        await _pump(tester, location: Routes.settings, size: _sizes.last);
    expect(container.read(settingsProvider).music, isTrue);
    await tester.tap(_toggle('Music'));
    await _settle(tester, seconds: 0.5);
    expect(container.read(settingsProvider).music, isFalse);
    await tester.tap(find.text('Dark'));
    await _settle(tester, seconds: 0.5);
    expect(container.read(settingsProvider).theme, ThemeChoice.dark);
    await tester.tap(_toggle('Bold silhouettes'));
    await _settle(tester, seconds: 0.5);
    expect(container.read(settingsProvider).boldSilhouettes, isTrue);
  });

  testWidgets('the Daily Song card is locked before level 15', (tester) async {
    await _pump(tester,
        location: Routes.home, size: _sizes.last, snapshot: _played(3));
    expect(find.text('Unlocks after level 15'), findsOneWidget);
    expect(find.text('Play Level 4'), findsOneWidget);
  });

  testWidgets('the Daily Song card unlocks after level 15', (tester) async {
    await _pump(tester,
        location: Routes.home, size: _sizes.last, snapshot: _played(15));
    expect(find.text('Unlocks after level 15'), findsNothing);
    expect(find.text('Start a streak'), findsOneWidget);
  });

  testWidgets('how to play pages through to Got it', (tester) async {
    await _pump(tester, location: Routes.howToPlay, size: _sizes.last);
    expect(find.text('Sort the birds'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await _settle(tester, seconds: 1);
    expect(find.text('A full branch sings'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await _settle(tester, seconds: 1);
    expect(find.text('Got it'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('settings opens the privacy policy and terms', (tester) async {
    final links = _FakeLinks();
    await _pump(tester,
        location: Routes.settings, size: _sizes.last, links: links);
    await tester.scrollUntilVisible(find.text('Terms of service'), 200,
        scrollable: find.byType(Scrollable).first);
    await _settle(tester, seconds: 0.5);
    await tester.tap(find.text('Privacy policy'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    await tester.tap(find.text('Terms of service'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    expect(links.opened, [privacyPolicyUrl, termsOfServiceUrl]);
    expect(find.text('Coming soon'), findsNothing);
  });

  testWidgets('settings says so when a link fails to open', (tester) async {
    await _pump(tester,
        location: Routes.settings,
        size: _sizes.last,
        links: _FakeLinks(succeeds: false));
    await tester.scrollUntilVisible(find.text('Privacy policy'), 200,
        scrollable: find.byType(Scrollable).first);
    await _settle(tester, seconds: 0.5);
    await tester.tap(find.text('Privacy policy'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    expect(find.text("Couldn't open the page"), findsOneWidget);
  });

  testWidgets('a wrong gate answer opens nothing', (tester) async {
    final links = _FakeLinks();
    await _pump(tester, location: Routes.settings, size: _sizes.last, links: links);
    await tester.scrollUntilVisible(find.text('Privacy policy'), 200,
        scrollable: find.byType(Scrollable).first);
    await _settle(tester, seconds: 0.5);
    await tester.tap(find.text('Privacy policy'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester, correctly: false);
    await _settle(tester, seconds: 0.6);
    expect(links.opened, isEmpty);
  });

  testWidgets('Contact us opens a mailto to the developer', (tester) async {
    final links = _FakeLinks();
    await _pump(tester, location: Routes.settings, size: _sizes.last, links: links);
    await tester.scrollUntilVisible(find.text('Contact us'), 200,
        scrollable: find.byType(Scrollable).first);
    await _settle(tester, seconds: 0.5);
    await tester.tap(find.text('Contact us'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    expect(links.opened, hasLength(1));
    final uri = Uri.parse(links.opened.single);
    expect(uri.scheme, 'mailto');
    expect(uri.path, 'prantadutta1997@gmail.com');
    expect(uri.queryParameters['subject'], 'Featherwell feedback');
    expect(uri.queryParameters['body'], contains('App version: 1.0.0 (1)'));
  });

  testWidgets('Contact us shows the address when no mail app opens', (tester) async {
    await _pump(tester,
        location: Routes.settings, size: _sizes.last, links: _FakeLinks(succeeds: false));
    await tester.scrollUntilVisible(find.text('Contact us'), 200,
        scrollable: find.byType(Scrollable).first);
    await _settle(tester, seconds: 0.5);
    await tester.tap(find.text('Contact us'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    expect(find.textContaining('prantadutta1997@gmail.com'), findsOneWidget);
  });

  testWidgets('Delete my data erases everything and starts over at level 1',
      (tester) async {
    final container = await _pump(tester,
        location: Routes.settings,
        size: _sizes.last,
        snapshot: _played(20).copyWith(giftsClaimed: {'level5'}));
    expect(container.read(walletProvider), 1240);
    await tester.scrollUntilVisible(find.text('Delete my data'), 200,
        scrollable: find.byType(Scrollable).first);
    await _settle(tester, seconds: 0.5);
    await tester.tap(find.text('Delete my data'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    expect(find.text('Delete all your data?'), findsOneWidget);
    await tester.tap(find.text('Delete everything'));
    await _settle(tester, seconds: 3);
    final s = container.read(appStoreProvider).snapshot;
    expect(s.feathers, 0);
    expect(s.levels, isEmpty);
    expect(s.currentLevel, 1);
    expect(s.giftsClaimed, isEmpty);
    expect(container.read(walletProvider), 0);
    expect(container.read(progressProvider).current, 1);
    expect(container.read(giftsProvider), isEmpty);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('keeping my data changes nothing', (tester) async {
    final container = await _pump(tester,
        location: Routes.settings, size: _sizes.last, snapshot: _played(20));
    await tester.scrollUntilVisible(find.text('Delete my data'), 200,
        scrollable: find.byType(Scrollable).first);
    await _settle(tester, seconds: 0.5);
    await tester.tap(find.text('Delete my data'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    await tester.tap(find.text('Keep my data'));
    await _settle(tester, seconds: 0.6);
    expect(container.read(walletProvider), 1240);
    expect(container.read(appStoreProvider).snapshot.levels, hasLength(20));
  });

  testWidgets('store purchase buttons ask a grown-up first', (tester) async {
    await _pump(tester, location: Routes.store, size: _sizes.last);
    await tester.tap(find.textContaining('Remove Ads ·').first);
    await _settle(tester, seconds: 0.6);
    expect(find.text('Ask a grown-up'), findsOneWidget);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    expect(find.text('Coming soon'), findsOneWidget);
  });

  testWidgets('store footer links open the privacy policy and terms',
      (tester) async {
    final links = _FakeLinks();
    await _pump(tester, location: Routes.store, size: _sizes.last, links: links);
    await tester.scrollUntilVisible(find.text('Terms'), 200,
        scrollable: find.byType(Scrollable).first);
    await _settle(tester, seconds: 0.5);
    await tester.tap(find.text('Privacy policy'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    await tester.tap(find.text('Terms'));
    await _settle(tester, seconds: 0.6);
    await answerParentalGate(tester);
    await _settle(tester, seconds: 0.6);
    expect(links.opened, [privacyPolicyUrl, termsOfServiceUrl]);
  });
}
