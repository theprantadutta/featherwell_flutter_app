import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/state/game/level_telemetry.dart';
import 'package:featherwell_flutter_app/state/level_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late RecordingAnalytics analytics;
  late LevelTelemetry t;
  final level = builtInLevel(3);

  setUp(() {
    analytics = RecordingAnalytics();
    t = LevelTelemetry(analytics);
  });

  List<String> names() => [for (final (n, _) in analytics.events) n];

  test('start, one first_move, then a complete with assists', () {
    t.start(level);
    t
      ..move()
      ..move()
      ..undo()
      ..hint('allowance')
      ..extraBranchUsed()
      ..complete(moves: 7, stars: 2);
    expect(names(), ['level_start', 'first_move', 'hint_used', 'extra_branch_used', 'level_complete']);
    final start = analytics.named('level_start').single;
    expect(start['level'], 3);
    expect(start['attempt'], 1);
    expect(start['biome'], level.biome.name);
    final done = analytics.named('level_complete').single;
    expect(done['moves'], 7);
    expect(done['stars'], 2);
    expect(done['min_moves'], level.minMoves);
    expect(done['undos'], 1);
    expect(done['hints'], 1);
    expect(done['extra_branch'], true);
    expect(analytics.named('hint_used').single['source'], 'allowance');
  });

  test('leaving after completing logs nothing more', () {
    t.start(level);
    t
      ..move()
      ..complete(moves: 5, stars: 3)
      ..leave(moves: 5);
    expect(analytics.named('level_abandon'), isEmpty);
    expect(analytics.named('level_open_no_move'), isEmpty);
  });

  test('leaving with no moves is level_open_no_move', () {
    t.start(level);
    t.leave(moves: 0);
    expect(analytics.named('level_open_no_move'), hasLength(1));
    expect(analytics.named('level_abandon'), isEmpty);
  });

  test('backgrounding mid-level logs one abandon, even after leaving', () {
    t.start(level);
    t
      ..move()
      ..background(moves: 1)
      ..background(moves: 1)
      ..leave(moves: 1);
    final abandons = analytics.named('level_abandon');
    expect(abandons, hasLength(1));
    expect(abandons.single['reason'], 'background');
  });

  test('exiting mid-level is an abandon with reason exit', () {
    t.start(level);
    t
      ..move()
      ..leave(moves: 1);
    expect(analytics.named('level_abandon').single['reason'], 'exit');
  });

  test('restart logs level_restart and a second attempt', () {
    t.start(level);
    t
      ..move()
      ..restart(moves: 1);
    expect(analytics.named('level_restart').single['moves'], 1);
    expect(analytics.named('level_start').last['attempt'], 2);
  });

  test('stuck, offer and rewind', () {
    t.start(level);
    t
      ..stuck('soft')
      ..extraBranchOffered()
      ..rewind(3);
    expect(analytics.named('stuck_shown').single['kind'], 'soft');
    expect(analytics.named('extra_branch_offered'), hasLength(1));
    expect(analytics.named('rewind_used').single['moves_undone'], 3);
  });
}
