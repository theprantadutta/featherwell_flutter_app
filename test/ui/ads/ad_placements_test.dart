import 'package:featherwell_flutter_app/services/tuning/tuning.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/services/ads/ad_service.dart';
import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/state/ads.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/level_catalog.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/ads/level_end_ad.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/e2e/e2e_harness.dart';
import 'fake_ads.dart';

/// A host page whose button runs the after-level ad flow for level 20.
Future<ProviderContainer> _host(WidgetTester tester, FakeAds ads, RecordingAnalytics analytics) async {
  tester.view.physicalSize = e2eSize * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [
    adsProvider.overrideWithValue(ads),
    analyticsProvider.overrideWithValue(analytics),
    appStoreProvider.overrideWithValue(MemoryAppStore()),
    // A returning player one completion after the last ad: the card is due.
    adSessionProvider.overrideWithValue(AdSession(firstSession: false)..completionsSinceAd = 1),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: appLocalizationsDelegates,
      home: Consumer(
        builder: (context, ref, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => runLevelEndAd(context, ref,
                  daily: false, levelId: 20, afterRestartOrResume: false, reduceMotion: true),
              child: const Text('done'),
            ),
          ),
        ),
      ),
    ),
  ));
  return container;
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('the after-level card plays itself after 5 s and pays +10', (tester) async {
    final ads = FakeAds();
    final analytics = RecordingAnalytics();
    final c = await _host(tester, ads, analytics);
    await tester.tap(find.text('done'));
    await settleFrames(tester, seconds: 1);
    expect(find.text('Bonus feathers'), findsOneWidget);
    expect(ads.riShows, isEmpty);
    await settleFrames(tester, seconds: 6);
    expect(ads.riShows, ['level_end']);
    expect(c.read(walletProvider), const Tuning().levelEndFeathers);
    expect(analytics.events.where((e) => e.$1 == 'level_end_ad').last.$2['outcome'], 'shown');
  });

  testWidgets('No thanks declines; taps in the first 500 ms are ignored', (tester) async {
    final ads = FakeAds();
    final analytics = RecordingAnalytics();
    final c = await _host(tester, ads, analytics);
    await tester.tap(find.text('done'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('No thanks'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Bonus feathers'), findsOneWidget, reason: 'guarded tap');
    await settleFrames(tester, seconds: 0.6);
    await tester.tap(find.text('No thanks'));
    await settleFrames(tester, seconds: 1);
    expect(find.text('Bonus feathers'), findsNothing);
    expect(ads.riShows, isEmpty);
    expect(c.read(walletProvider), 0);
    expect(analytics.events.where((e) => e.$1 == 'level_end_ad').last.$2['outcome'], 'declined');
  });

  Future<void> useFreeHints(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel('Hint'));
      await settleFrames(tester, seconds: 1.5);
    }
  }

  testWidgets('past the free hints a video pays for the hint', (tester) async {
    final ads = FakeAds();
    await pumpGame(tester, levelId: 20, ads: ads);
    await useFreeHints(tester);
    expect(ads.rewardedShows, isEmpty);
    await tester.tap(find.bySemanticsLabel('Hint'));
    await settleFrames(tester, seconds: 1.5);
    expect(find.text('Out of free hints for today'), findsOneWidget);
    await tester.tap(find.text('Watch a video for a hint'));
    await settleFrames(tester, seconds: 1.5);
    expect(ads.rewardedShows, ['hint']);
    expect(find.text("No ad right now, this one's on us"), findsNothing);
  });

  testWidgets('no video: the hint is on the house (no-fill rule)', (tester) async {
    final ads = FakeAds(next: RewardedOutcome.unavailable);
    await pumpGame(tester, levelId: 20, ads: ads);
    await useFreeHints(tester);
    await tester.tap(find.bySemanticsLabel('Hint'));
    await settleFrames(tester, seconds: 1.5);
    await tester.tap(find.text('Watch a video for a hint'));
    await settleFrames(tester, seconds: 0.5);
    expect(find.text("No ad right now, this one's on us"), findsOneWidget);
  });

  testWidgets('after 3 restarts the pause sheet offers Skip this level', (tester) async {
    final ads = FakeAds();
    await pumpGame(tester, levelId: 20, ads: ads);
    await tester.tap(find.bySemanticsLabel('Pause'));
    await settleFrames(tester, seconds: 1);
    expect(find.text('Skip this level'), findsNothing);
    await tester.tap(find.text('Resume'));
    await settleFrames(tester, seconds: 1);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.bySemanticsLabel('Restart level'));
      await settleFrames(tester, seconds: 0.5);
    }
    await tester.tap(find.bySemanticsLabel('Pause'));
    await settleFrames(tester, seconds: 1);
    await tester.tap(find.text('Skip this level'));
    await settleFrames(tester, seconds: 3);
    expect(ads.rewardedShows, [AdPlacement.skipLevel]);
    expect(find.text('Level 21'), findsOneWidget);
  });

  testWidgets('level complete: Double them pays the feathers again', (tester) async {
    final ads = FakeAds();
    await pumpGame(tester, levelId: 12, ads: ads);
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    await playOptimal(tester, builtInLevel(12));
    await settleFrames(tester, seconds: 6);
    expect(find.text('Level 12 complete!'), findsOneWidget);
    final paid = container.read(walletProvider);
    expect(paid, greaterThan(0));
    await tester.tap(find.text('Double them'));
    await settleFrames(tester, seconds: 1);
    expect(ads.rewardedShows, [AdPlacement.doubleFeathers]);
    expect(container.read(walletProvider), paid * 2);
    expect(find.text('Doubled!'), findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
