import 'dart:async';
import 'dart:convert';

import 'audio_backend.dart';
import 'audio_manifest.dart';
import 'music_math.dart';

/// Runs [action] after [delay]; returns a cancel function. Injected for tests.
typedef Scheduler = void Function() Function(Duration delay, void Function() action);

void Function() timerScheduler(Duration delay, void Function() action) =>
    Timer(delay, action).cancel;

/// Loads text assets; injected for tests (defaults to rootBundle in AudioService).
typedef TextLoader = Future<String> Function(String path);

/// The adaptive score: bed + six stems looping in lockstep, stems join on bar lines.
final class MusicEngine {
  MusicEngine(this._backend, this._loadText, {Scheduler? scheduler})
      : _schedule = scheduler ?? timerScheduler;

  final AudioBackend _backend;
  final TextLoader _loadText;
  final Scheduler _schedule;

  BiomeManifest? _manifest;
  AudioClip? _stingClip;
  AudioVoice? _ambience;
  AudioVoice? _bed;
  AudioVoice? _group;
  final Map<String, AudioVoice> _stems = {};
  final Set<String> _joined = {};
  final List<void Function()> _pending = [];
  bool _musicOn = true;
  bool _soundOn = true;
  bool _suspended = false;

  BiomeManifest? get manifest => _manifest;
  bool get isPlaying => _bed != null;
  Set<String> get joined => Set.unmodifiable(_joined);
  bool get musicEnabled => _musicOn;
  bool get soundEnabled => _soundOn;

  /// Current position in the loop, in seconds (0 when stopped).
  double get positionSeconds {
    final bed = _bed;
    final m = _manifest;
    if (bed == null || m == null) return 0;
    return (_backend.position(bed).inMicroseconds / 1e6) % m.loopSeconds;
  }

  /// Loads a biome and starts every layer together; only the bed and ambience are audible.
  Future<void> start(String biome) async {
    await stop();
    final root = 'assets/audio/$biome';
    final m = BiomeManifest.fromJson(
        jsonDecode(await _loadText('$root/manifest.json')) as Map<String, dynamic>);
    final ambience = await _backend.loadAsset('$root/${m.ambience.file}');
    final bed = await _backend.loadAsset('$root/${m.bed.file}');
    final stems = {
      for (final s in stemSpecies)
        s: await _backend.loadAsset('$root/${m.stems[s]!.file}'),
    };
    _stingClip = await _backend.loadAsset('$root/${m.sting.file}');
    _manifest = m;
    _ambience = _backend.play(ambience,
        volume: _soundOn ? m.ambience.gain : 0, looping: true, paused: true);
    _bed = _backend.play(bed,
        volume: _musicOn ? m.bed.gain : 0, looping: true, paused: true);
    for (final s in stemSpecies) {
      _stems[s] = _backend.play(stems[s]!, volume: 0, looping: true, paused: true);
    }
    _group = _backend.group([_ambience!, _bed!, ..._stems.values]);
    if (!_suspended) _backend.setPaused(_group!, false);
  }

  /// Fades [species]' stem in over one bar from the next bar line. Returns the
  /// wait until it starts, or null if it already joined or nothing is playing.
  Duration? join(String species) {
    final m = _manifest;
    if (m == null || _bed == null || !_joined.add(species)) return null;
    final wait = secondsToNextBar(positionSeconds, m.barSeconds);
    final delay = _seconds(wait);
    _later(delay, () {
      final voice = _stems[species];
      if (voice != null && _musicOn) {
        _backend.fadeVolume(voice, m.stems[species]!.gain, _seconds(m.barSeconds));
      }
    });
    return delay;
  }

  /// Every stem that hasn't joined yet joins on the next bar line.
  Duration? playFullArrangement() {
    Duration? first;
    for (final s in stemSpecies) {
      final wait = join(s);
      first ??= wait;
    }
    return first;
  }

  /// Plays the win sting so its downbeat lands on the next bar line.
  Duration? playSting() {
    final m = _manifest;
    final clip = _stingClip;
    if (m == null || clip == null || _bed == null) return null;
    final wait = secondsToPickup(
        positionSeconds, m.barSeconds, m.beatSeconds, m.stingOffsetBeats);
    final delay = _seconds(wait);
    _later(delay, () {
      if (_musicOn && !_suspended) _backend.play(clip, volume: m.sting.gain);
    });
    return delay;
  }

  /// Home/map mix: the bed plus the given stems, no bar wait.
  void setStems(Iterable<String> species, {Duration fade = const Duration(milliseconds: 600)}) {
    final m = _manifest;
    if (m == null || _bed == null) return;
    _joined
      ..clear()
      ..addAll(species);
    for (final s in stemSpecies) {
      final on = _musicOn && _joined.contains(s);
      _backend.fadeVolume(_stems[s]!, on ? m.stems[s]!.gain : 0, fade);
    }
  }

  /// New attempt: stems fade out, bed and ambience keep playing.
  void resetStems({Duration fade = const Duration(milliseconds: 400)}) {
    _cancelPending();
    setStems(const [], fade: fade);
  }

  void setMusicEnabled(bool on) {
    _musicOn = on;
    final m = _manifest;
    if (m == null) return;
    const fade = Duration(milliseconds: 300);
    _backend.fadeVolume(_bed!, on ? m.bed.gain : 0, fade);
    for (final s in stemSpecies) {
      final audible = on && _joined.contains(s);
      _backend.fadeVolume(_stems[s]!, audible ? m.stems[s]!.gain : 0, fade);
    }
  }

  /// Pauses every layer while the app is hidden, so nothing plays in the background.
  void setSuspended(bool suspended) {
    _suspended = suspended;
    final group = _group;
    if (group != null) _backend.setPaused(group, suspended);
  }

  void setSoundEnabled(bool on) {
    _soundOn = on;
    final m = _manifest;
    if (m == null || _ambience == null) return;
    _backend.fadeVolume(
        _ambience!, on ? m.ambience.gain : 0, const Duration(milliseconds: 300));
  }

  /// Fades everything out and stops.
  Future<void> stop({Duration fade = const Duration(milliseconds: 500)}) async {
    _cancelPending();
    final voices = [_ambience, _bed, ..._stems.values].whereType<AudioVoice>();
    for (final v in voices) {
      if (fade > Duration.zero) {
        _backend.fadeVolume(v, 0, fade);
        _backend.stopAfter(v, fade);
      } else {
        _backend.stop(v);
      }
    }
    _ambience = null;
    _bed = null;
    _group = null;
    _stems.clear();
    _joined.clear();
    _manifest = null;
    _stingClip = null;
  }

  void _later(Duration delay, void Function() action) {
    late void Function() cancel;
    cancel = _schedule(delay, () {
      _pending.remove(cancel);
      action();
    });
    _pending.add(cancel);
  }

  void _cancelPending() {
    for (final c in _pending) {
      c();
    }
    _pending.clear();
  }

  static Duration _seconds(double s) => Duration(microseconds: (s * 1e6).round());
}
