import 'package:featherwell_flutter_app/state/daily.dart';
import 'package:featherwell_flutter_app/state/remote_state.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:flutter_test/flutter_test.dart';

DailyRecord _played(String id) => DailyRecord(
    puzzleId: id, moves: 20, durationMs: 120000, arrangement: const [], completedAt: DateTime(2026, 11, 29));

void main() {
  final today = DateTime(2026, 11, 29);
  const cloud = CloudStreak(current: 12, best: 18, lastPuzzleId: '2026-11-28');

  test('a fresh device shows the server streak until a day is missed', () {
    const s = DailyState(cloud: cloud);
    expect(s.streakOn(today), 12);
    expect(s.streakOn(DateTime(2026, 11, 30)), 0);
    expect(s.bestStreak(), 18);
  });

  test('days inside the server streak count, so no saver is offered', () {
    const s = DailyState(cloud: cloud);
    expect(s.countsOn(DateTime(2026, 11, 28)), isTrue);
    expect(s.countsOn(DateTime(2026, 11, 17)), isTrue);
    expect(s.countsOn(DateTime(2026, 11, 16)), isFalse);
    expect(s.saveableStreak(today), 0);
    expect(s.saveableStreak(DateTime(2026, 11, 30)), 12);
  });

  test('playing today continues the server streak', () {
    final s = DailyState(records: {'2026-11-29': _played('2026-11-29')}, cloud: cloud);
    expect(s.streakOn(today), 13);
  });

  test('local days before the server day are not counted twice', () {
    final s = DailyState(
        records: {for (final id in ['2026-11-27', '2026-11-28']) id: _played(id)}, cloud: cloud);
    expect(s.streakOn(today), 12);
  });

  test('without a server streak the local run counts as before', () {
    final s = DailyState(records: {for (final id in ['2026-11-28', '2026-11-29']) id: _played(id)});
    expect(s.streakOn(today), 2);
    expect(s.bestStreak(), 2);
  });

  test('sync pull reads the streak and merge keeps it', () {
    final remote = RemoteState.fromJson({
      'streak': {'current': 12, 'best': 18, 'last_puzzle_id': '2026-11-28'},
    });
    final merged = mergeRemote(const AppSnapshot(), remote, adoptServerFeathers: false);
    expect(merged.cloudStreak?.current, 12);
    expect(merged.cloudStreak?.lastPuzzleId, '2026-11-28');
  });
}
