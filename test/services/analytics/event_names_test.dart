import 'package:featherwell_flutter_app/services/analytics/event_names.dart';
import 'package:featherwell_flutter_app/ui/routing/screen_names.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reserved event names are rejected', () {
    for (final name in ['app_update', 'error', 'session_start', 'screen_view', 'ad_impression', 'first_open']) {
      expect(EventNames.problem(name), isNotNull, reason: name);
    }
  });

  test('reserved prefixes, bad shapes and long names are rejected', () {
    expect(EventNames.problem('firebase_thing'), isNotNull);
    expect(EventNames.problem('google_x'), isNotNull);
    expect(EventNames.problem('ga_x'), isNotNull);
    expect(EventNames.problem('1level'), isNotNull);
    expect(EventNames.problem('level-start'), isNotNull);
    expect(EventNames.problem('a' * 41), isNotNull);
  });

  test('our event names pass', () {
    for (final name in ['level_start', 'level_complete', 'level_abandon', 'day0_levels', 'hint_used']) {
      expect(EventNames.problem(name), isNull, reason: name);
    }
    expect(EventNames.problem('error', isParam: true), isNull, reason: 'only events are reserved');
  });

  test('params: bools become 0/1 and long text is cut to 100', () {
    final clean = EventNames.clean({'a': true, 'b': false, 'n': 3, 's': 'x' * 150});
    expect(clean['a'], 1);
    expect(clean['b'], 0);
    expect(clean['n'], 3);
    expect((clean['s']! as String).length, 100);
  });

  test('screen names by path', () {
    expect(screenNameFor('/'), 'home');
    expect(screenNameFor('/play'), 'game');
    expect(screenNameFor('/daily/play'), 'daily_game');
    expect(screenNameFor('/birdbook/owl'), 'species');
    expect(screenNameFor('/settings/how-to-play'), 'how_to_play');
    expect(screenNameFor('/nowhere'), 'other');
  });
}
