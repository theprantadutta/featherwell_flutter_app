import 'package:featherwell_flutter_app/services/ads/ad_load_stats.dart';
import 'package:featherwell_flutter_app/services/ads/level_end_ad_gate.dart';
import 'package:flutter_test/flutter_test.dart';

String? gate({
  bool adsEnabled = true,
  bool daily = false,
  int levelId = 20,
  bool firstSession = false,
  int sessionCompletions = 9,
  int completionsSinceAd = 1,
  int msSince = 1 << 30,
  bool interrupted = false,
  bool loaded = true,
}) =>
    levelEndAdSkip(
      adsEnabled: adsEnabled,
      daily: daily,
      levelId: levelId,
      firstSession: firstSession,
      sessionCompletions: sessionCompletions,
      completionsSinceAd: completionsSinceAd,
      msSinceFullScreenAd: msSince,
      afterRestartOrResume: interrupted,
      loaded: loaded,
    );

void main() {
  test('offers on every 2nd completion from level 10', () {
    expect(gate(), isNull);
    expect(gate(completionsSinceAd: 0), LevelEndAdOutcome.cap);
  });

  test('grace: before level 10 and the first session\'s first 5 levels', () {
    expect(gate(levelId: 9), LevelEndAdOutcome.grace);
    expect(gate(daily: true, levelId: 900), isNull);
    expect(gate(firstSession: true, sessionCompletions: 5), LevelEndAdOutcome.grace);
    expect(gate(firstSession: true, sessionCompletions: 6), isNull);
  });

  test('caps: 90 s gap, restart or resume, ads off, nothing loaded', () {
    expect(gate(msSince: 89 * 1000), LevelEndAdOutcome.cap);
    expect(gate(msSince: 90 * 1000), isNull);
    expect(gate(interrupted: true), LevelEndAdOutcome.cap);
    expect(gate(adsEnabled: false), LevelEndAdOutcome.adsOff);
    expect(gate(loaded: false), LevelEndAdOutcome.notLoaded);
  });

  test('ad_load_stats drains per format with error codes, then resets', () {
    final stats = AdLoadStats()
      ..requested('rewarded')
      ..requested('rewarded')
      ..filled('rewarded')
      ..failed('rewarded', 3)
      ..requested('rewarded_interstitial')
      ..failed('rewarded_interstitial', 3)
      ..failed('rewarded_interstitial', 3);
    final out = stats.drain();
    expect(out, [
      {'format': 'rewarded', 'requests': 2, 'filled': 1, 'failed': 1, 'codes': '3:1'},
      {'format': 'rewarded_interstitial', 'requests': 1, 'filled': 0, 'failed': 2, 'codes': '3:2'},
    ]);
    expect(stats.drain(), isEmpty);
  });
}
