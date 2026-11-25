import 'dart:async';

import 'music_engine.dart';

/// Beat and bar of the running score, for singing on the beat and UI pulses.
/// The engine reports position per audio buffer, so reads are extrapolated
/// with a stopwatch between buffer updates.
final class MusicClock {
  MusicClock(this._engine, {Stopwatch? stopwatch})
      : _watch = stopwatch ?? (Stopwatch()..start());

  final MusicEngine _engine;
  final Stopwatch _watch;
  double _anchorPosition = -1;
  int _anchorMicros = 0;
  StreamController<int>? _beats;
  Timer? _ticker;
  int _lastBeat = -1;

  /// Smoothed loop position in seconds.
  double get positionSeconds {
    final raw = _engine.positionSeconds;
    final now = _watch.elapsedMicroseconds;
    if (raw != _anchorPosition) {
      _anchorPosition = raw;
      _anchorMicros = now;
      return raw;
    }
    final m = _engine.manifest;
    if (m == null || !_engine.isPlaying) return raw;
    final ahead = (now - _anchorMicros) / 1e6;
    return (raw + (ahead > 0.1 ? 0.1 : ahead)) % m.loopSeconds;
  }

  /// Fractional beats since the loop started.
  double beatAt() {
    final m = _engine.manifest;
    if (m == null) return 0;
    return positionSeconds / m.beatSeconds;
  }

  /// 0..1 progress through the current beat (for painters).
  double get beatPhase => beatAt() % 1;

  int get beat => beatAt().floor();

  int get beatInBar {
    final m = _engine.manifest;
    return m == null ? 0 : beat % m.beatsPerBar;
  }

  int get bar {
    final m = _engine.manifest;
    return m == null ? 0 : beat ~/ m.beatsPerBar;
  }

  /// Emits the beat number (since loop start) on every beat while listened to.
  Stream<int> get onBeat {
    _beats ??= StreamController<int>.broadcast(
      onListen: () => _ticker = Timer.periodic(
          const Duration(milliseconds: 8), (_) => _tick()),
      onCancel: () {
        _ticker?.cancel();
        _ticker = null;
      },
    );
    return _beats!.stream;
  }

  void _tick() {
    if (!_engine.isPlaying) return;
    final b = beat;
    if (b != _lastBeat) {
      _lastBeat = b;
      _beats?.add(b);
    }
  }

  void dispose() {
    _ticker?.cancel();
    _beats?.close();
  }
}
