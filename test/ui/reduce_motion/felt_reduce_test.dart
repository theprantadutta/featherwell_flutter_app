import 'dart:io';

import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/ui/felt/felt_modal.dart';
import 'package:featherwell_flutter_app/ui/felt/joins_the_song_banner.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:featherwell_flutter_app/ui/screens/game/level_complete_sheet.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child) => MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  test('modals crossfade in 200 ms and out in 160 ms', () {
    final route = FeltModalRoute<void>(
        builder: (_) => const SizedBox(), reduceMotion: true);
    expect(route.transitionDuration, const Duration(milliseconds: 200));
    expect(route.reverseTransitionDuration, const Duration(milliseconds: 160));
  });

  testWidgets('banner fades in, holds and fades out with no scale',
      (tester) async {
    var finished = false;
    await tester.pumpWidget(_app(JoinsTheSongBanner(
      title: 'Robin flock!',
      subtitle: 'Flute joins the song',
      chipColor: const Color(0xFFFF7A2B),
      chipIcon: 'flute',
      reduceMotion: true,
      onFinished: () => finished = true,
    )));
    await tester.pump(const Duration(milliseconds: 100));
    for (final t in tester.widgetList<Transform>(find.byType(Transform))) {
      expect(t.transform.getMaxScaleOnAxis(), closeTo(1, 0.001));
    }
    await tester.pump(const Duration(milliseconds: 1950));
    expect(finished, isTrue);
    expect(JoinsTheSongBanner.reducedTotalMs, 2000);
  });

  testWidgets('level complete stars fade in 120 ms each on the same stagger',
      (tester) async {
    final spec = MotionSpec.parse(
        File('assets/motion/motion-spec.json').readAsStringSync());
    await tester.pumpWidget(_app(LevelCompleteSheet(
      spec: spec,
      levelNumber: 3,
      stars: 3,
      moves: 9,
      threeStarMoves: 13,
      onNext: () {},
      onReplay: () {},
      reduceMotion: true,
    )));
    double starOpacity() => tester
        .widgetList<Opacity>(find.byType(Opacity))
        .where((o) => o.child is Transform)
        .fold(0.0, (a, o) => a + o.opacity);
    await tester.pump(const Duration(milliseconds: 500));
    expect(starOpacity(), 0, reason: 'nothing before the first star time');
    await tester.pump(const Duration(milliseconds: 240));
    expect(starOpacity(), closeTo(1, 0.01), reason: 'star 1 by 600 + 120 ms');
    await tester.pump(const Duration(milliseconds: 600));
    expect(starOpacity(), closeTo(3, 0.01));
    for (final o in tester.widgetList<Opacity>(find.byType(Opacity))) {
      final child = o.child;
      if (child is Transform) {
        expect(child.transform.getMaxScaleOnAxis(), closeTo(1, 0.001),
            reason: 'no star pop or spin');
      }
    }
    await tester.pump(const Duration(seconds: 2));
  });
}
