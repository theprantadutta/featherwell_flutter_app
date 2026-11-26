import 'dart:async';

import '../../engine/model/piece.dart';
import '../../engine/model/level.dart';
import '../../services/analytics/analytics_service.dart';
import '../../services/analytics/game_events.dart';

/// One attempt's analytics: start, first move, assists, then exactly one of
/// complete, restart or abandon/no-move.
final class LevelTelemetry {
  LevelTelemetry(this._analytics);

  final AnalyticsService _analytics;
  final Map<int, int> _attempts = {};
  final _clock = Stopwatch();
  LevelDef? _level;
  bool _daily = false;
  int _moves = 0;
  int _undos = 0;
  int _hints = 0;
  bool _extraBranch = false;
  bool _ended = false;
  bool _abandonLogged = false;

  int get attempt => _attempts[_level?.id] ?? 0;
  double get _seconds => _clock.elapsedMilliseconds / 1000;

  void start(LevelDef level, {bool daily = false}) {
    _level = level;
    _daily = daily;
    _attempts[level.id] = (_attempts[level.id] ?? 0) + 1;
    _moves = _undos = _hints = 0;
    _extraBranch = _ended = _abandonLogged = false;
    _clock
      ..reset()
      ..start();
    final b = level.board;
    unawaited(_analytics.levelStart(
      level: level.id,
      biome: level.biome.name,
      attempt: attempt,
      twigs: b.branches.any((x) => x.isTwig),
      sleepers: b.pieces.any((p) => p is Bird && p.asleep),
      eggs: b.pieces.any((p) => p is Egg),
      daily: daily,
    ));
  }

  void move() {
    final level = _level;
    if (level == null || _ended) return;
    if (_moves++ == 0) unawaited(_analytics.firstMove(level: level.id, seconds: _seconds));
  }

  void undo() => _undos++;

  void hint(String source) {
    final level = _level;
    if (level == null) return;
    _hints++;
    unawaited(_analytics.hintUsed(level: level.id, source: source));
  }

  void stuck(String kind) {
    final level = _level;
    if (level != null) unawaited(_analytics.stuckShown(level: level.id, kind: kind));
  }

  void extraBranchOffered() {
    final level = _level;
    if (level != null) unawaited(_analytics.extraBranchOffered(level: level.id));
  }

  void extraBranchUsed() {
    final level = _level;
    if (level == null) return;
    _extraBranch = true;
    unawaited(_analytics.extraBranchUsed(level: level.id));
  }

  void rewind(int movesUndone) {
    final level = _level;
    if (level != null) {
      unawaited(_analytics.rewindUsed(level: level.id, movesUndone: movesUndone));
    }
  }

  void complete({required int moves, required int stars}) {
    final level = _level;
    if (level == null || _ended) return;
    _ended = true;
    _clock.stop();
    unawaited(_analytics.levelComplete(
      level: level.id,
      moves: moves,
      minMoves: level.minMoves,
      stars: stars,
      seconds: _seconds,
      undos: _undos,
      hints: _hints,
      extraBranch: _extraBranch,
      attempt: attempt,
      daily: _daily,
    ));
  }

  void restart({required int moves}) {
    final level = _level;
    if (level == null) return;
    if (!_ended) unawaited(_analytics.levelRestart(level: level.id, moves: moves));
    start(level, daily: _daily);
  }

  /// The app went to the background mid-level (logged once per attempt).
  void background({required int moves}) {
    final level = _level;
    if (level == null || _ended || _abandonLogged || moves == 0) return;
    _abandonLogged = true;
    unawaited(_analytics.levelAbandon(
        level: level.id, moves: moves, seconds: _seconds, reason: 'background'));
  }

  /// Left the level for Home, another level or the map without finishing.
  void leave({required int moves}) {
    final level = _level;
    if (level == null || _ended) return;
    _ended = true;
    if (moves == 0) {
      unawaited(_analytics.levelOpenNoMove(level: level.id, seconds: _seconds));
    } else if (!_abandonLogged) {
      unawaited(_analytics.levelAbandon(
          level: level.id, moves: moves, seconds: _seconds, reason: 'exit'));
    }
  }
}
