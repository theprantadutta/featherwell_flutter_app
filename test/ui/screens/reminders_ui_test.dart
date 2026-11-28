import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/reminders/reminders_controller.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/common/reminder_ask.dart';
import 'package:featherwell_flutter_app/ui/felt/felt_toggle.dart';
import 'package:featherwell_flutter_app/ui/routing/router.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../state/reminders_controller_test.dart' show FakeNotifications;

Future<void> _settle(WidgetTester tester, {double seconds = 1.2}) async {
  for (var i = 0; i < (seconds * 10).round(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required Widget Function(ProviderContainer) build,
  required FakeNotifications notes,
}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [
    appStoreProvider.overrideWithValue(MemoryAppStore()),
    audioProvider.overrideWith((ref) async => null),
    notificationsProvider.overrideWithValue(notes),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: build(container)));
  await _settle(tester);
  return container;
}

/// A screen with one button that runs the soft ask, as level complete does.
class _AskHost extends ConsumerWidget {
  const _AskHost();
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () =>
                maybeAskForReminders(context, ref, source: 'three_stars', reduceMotion: true),
            child: const Text('Complete'),
          ),
        ),
      );
}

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

  Widget askApp(ProviderContainer _) => MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: appLocalizationsDelegates,
        home: const _AskHost(),
      );

  testWidgets('"Not now" closes the ask and it stays away for a week', (tester) async {
    final notes = FakeNotifications();
    final container = await _pump(tester, build: askApp, notes: notes);
    await tester.tap(find.text('Complete'));
    await _settle(tester);
    expect(find.text('Want a gentle nudge?'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await _settle(tester);
    expect(find.text('Want a gentle nudge?'), findsNothing);
    expect(notes.prompts, 0);
    expect(container.read(giftsProvider).any((f) => f.startsWith('reminder-ask-later:')), isTrue);

    await tester.tap(find.text('Complete'));
    await _settle(tester);
    expect(find.text('Want a gentle nudge?'), findsNothing, reason: 'not again within 7 days');
  });

  testWidgets('"Remind me" shows the OS prompt and never asks again', (tester) async {
    final notes = FakeNotifications();
    await _pump(tester, build: askApp, notes: notes);
    await tester.tap(find.text('Complete'));
    await _settle(tester);
    await tester.tap(find.text('Remind me'));
    await _settle(tester);
    expect(notes.prompts, 1);
    expect(notes.scheduled, isNotEmpty);
    await tester.tap(find.text('Complete'));
    await _settle(tester);
    expect(find.text('Want a gentle nudge?'), findsNothing);
  });

  testWidgets('Settings Reminders toggle: off cancels; on while blocked opens settings', (tester) async {
    final notes = FakeNotifications(allowed: true, grant: false);
    final container = await _pump(
      tester,
      notes: notes,
      build: (_) => MaterialApp.router(
        theme: AppTheme.light,
        localizationsDelegates: appLocalizationsDelegates,
        routerConfig: buildRouter(initialLocation: Routes.settings),
      ),
    );
    final toggle = find.byWidgetPredicate((w) => w is FeltToggle && w.semanticLabel == 'Reminders');
    expect(toggle, findsOneWidget);
    await tester.tap(toggle);
    await _settle(tester);
    expect(container.read(settingsProvider).reminders, isFalse);
    expect(notes.cancels, 1);

    notes.allowed = false;
    await tester.tap(toggle);
    await _settle(tester);
    expect(container.read(settingsProvider).reminders, isTrue);
    expect(notes.settingsOpened, 1);
    expect(find.text("Turn on notifications for Featherwell in your phone's settings."), findsOneWidget);
  });
}
