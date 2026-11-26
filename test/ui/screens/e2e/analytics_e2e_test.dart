import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/state/level_catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'e2e_harness.dart';

void main() {
  setUp(rootBundle.clear);

  testWidgets('playing a level sends start, first move and complete once each', (tester) async {
    final analytics = RecordingAnalytics();
    await pumpGame(tester, levelId: 3, analytics: analytics);
    final level = builtInLevel(3);
    final moves = await playOptimal(tester, level);
    await settleFrames(tester, seconds: 3);
    expect(analytics.named('level_start'), hasLength(1));
    expect(analytics.named('level_start').single['level'], 3);
    expect(analytics.named('first_move'), hasLength(1));
    final done = analytics.named('level_complete').single;
    expect(done['level'], 3);
    expect(done['moves'], moves.length);
    expect(done['stars'], 3);
    expect(done['attempt'], 1);
    expect(analytics.named('level_abandon'), isEmpty);
  });
}
