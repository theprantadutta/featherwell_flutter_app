import 'dart:math';
import 'dart:ui' show VoidCallback;

import 'motion_spec.dart';
import 'reduce_motion.dart';

/// Rig nodes a bird clip can move. Spec names map via [BirdPart.specName].
enum BirdPart {
  root('root'),
  shadow('shadow'),
  feet('feet'),
  bodyWrap('body-wrap'),
  tail('tail'),
  headBack('head-back'),
  crestSlot('crest-slot'),
  body('body'),
  wing('wing'),
  head('head'),
  beakLower('beak-lower'),
  beakUpper('beak-upper'),
  eyes('eyes'),
  eyesClosed('eyes-closed');

  const BirdPart(this.specName);
  final String specName;

  static final Map<String, BirdPart> bySpecName = {
    for (final p in values) p.specName: p,
  };
}

const _idle = 'idle-breathe';
const _blink = 'blink';
const _ambient = {
  'ambient-look',
  'ambient-preen',
  'ambient-peck',
  'ambient-ruffle',
};
const _travel = {'hop-takeoff', 'flight-loop', 'landing', 'flock-flyoff'};
const _singing = {'sing-beat', 'sing-bar'};
const _sleep = {'sleep-enter', 'sleep-loop'};
const _selection = {'selected', 'selected-hover'};

/// Starting a clip removes these (held poses it supersedes).
const _replaces = <String, Set<String>>{
  'selected': {'deselect', 'landing', 'invalid'},
  'deselect': {'selected', 'selected-hover', 'invalid'},
  'hop-takeoff': {'selected', 'selected-hover', 'invalid', 'deselect', 'landing'},
  'flight-loop': {'hop-takeoff'},
  'landing': {'flight-loop', 'hop-takeoff'},
  'sleep-enter': {'wake', 'selected', 'selected-hover'},
  'wake': {'sleep-enter', 'sleep-loop'},
  'sing-beat': {'selected', 'selected-hover'},
  'flock-crouch': {'sing-beat', 'sing-bar'},
  'flock-flyoff': {'flock-crouch'},
};

/// Clips that start automatically when another reaches its end.
const _followUps = {'selected': 'selected-hover', 'sleep-enter': 'sleep-loop'};

final class _Active {
  _Active(this.clip, this.parts, this.start, this.scale, this.onDone,
      this.vars);
  final MotionClip clip;
  final List<int> parts;
  double start;
  final double scale;
  final VoidCallback? onDone;
  final Map<String, double> vars;
  bool endReached = false;

  double elapsed(double now) => (now - start) / scale;
}

/// Plays spec clips on one bird. Driven by [tick]; owns no Ticker.
final class BirdAnimator {
  BirdAnimator({
    required this.spec,
    Random? random,
    this.species = 'default',
    this._reduceMotion = false,
    double nowMs = 0,
    this.autoSchedule = true,
  })  : _random = random ?? Random(),
        _now = nowMs {
    _startIdle();
    _nextBlinkAt = _now + _between(2400, 6000);
    _nextAmbientAt = _now + _between(4000, 9000);
  }

  final MotionSpec spec;
  final String species;

  /// When false, blink and ambient clips only play when asked.
  final bool autoSchedule;
  final Random _random;
  bool _reduceMotion;
  double _now;

  final List<_Active> _active = [];
  final List<VoidCallback> _pending = [];
  final List<PartPose> _poses = [for (final _ in BirdPart.values) PartPose()];
  final List<double> _sample = [0, 0];
  final Map<MotionClip, List<int>> _partCache = {};
  static const Map<String, double> _noVars = {};

  double _nextBlinkAt = 0;
  double _nextAmbientAt = 0;
  double? _doubleBlinkAt;
  String? _lastAmbient;

  /// Composed poses indexed by [BirdPart.index]; reused every tick.
  List<PartPose> get poses => _poses;
  PartPose pose(BirdPart part) => _poses[part.index];
  PartPose poseOf(String specName) => _poses[BirdPart.bySpecName[specName]!.index];

  double get nowMs => _now;
  bool get reduceMotion => _reduceMotion;
  set reduceMotion(bool value) {
    if (value == _reduceMotion) return;
    _reduceMotion = value;
    _active.removeWhere((a) => a.clip.name == _idle || _ambient.contains(a.clip.name));
    _startIdle();
  }

  bool isPlaying(String clip) => _active.any((a) => a.clip.name == clip);
  bool get isSelected => _active.any((a) => _selection.contains(a.clip.name));
  bool get isTraveling => _active.any((a) => _travel.contains(a.clip.name));
  bool get isSinging => _active.any((a) => _singing.contains(a.clip.name));
  bool get isAsleep => _active.any((a) => _sleep.contains(a.clip.name));
  Iterable<String> get activeClips => _active.map((a) => a.clip.name);

  /// Starts [name]. [phaseMs] starts partway in; [beatMs] scales beat clips
  /// (key times × beatMs / 500); [vars] fills symbolic values.
  void play(
    String name, {
    double? startMs,
    double phaseMs = 0,
    double? beatMs,
    VoidCallback? onDone,
    Map<String, double>? vars,
  }) {
    final clip = _reduceMotion ? reducedClip(spec, name) : spec.bird(name);
    _active.removeWhere((a) =>
        a.clip.name == name || (_replaces[name]?.contains(a.clip.name) ?? false));
    if (name != _idle && name != _blink && !_ambient.contains(name)) {
      _active.removeWhere((a) => _ambient.contains(a.clip.name));
    }
    if (clip == null) {
      if (onDone != null) _pending.add(onDone);
      return;
    }
    final scale = beatMs == null ? 1.0 : beatMs / 500;
    _active.add(_Active(
      clip,
      _partsOf(clip),
      (startMs ?? _now) - phaseMs * scale,
      scale,
      onDone,
      vars ?? _noVars,
    ));
  }

  void stop(String name) => _active.removeWhere((a) => a.clip.name == name);

  /// Stops everything except breathing and blinking.
  void stopAll() =>
      _active.removeWhere((a) => a.clip.name != _idle && a.clip.name != _blink);

  /// Restarts the beat clips on the audio clock's beat (and bar) boundary.
  void onBeat(double nowMs, {bool barStart = false}) {
    for (final a in _active) {
      if (a.clip.name == 'sing-beat' || (barStart && a.clip.name == 'sing-bar')) {
        a.start = nowMs;
        a.endReached = false;
      }
    }
  }

  /// Advances to [nowMs]: schedulers, clip lifetimes, then pose composition.
  void tick(double nowMs) {
    _now = nowMs;
    if (_pending.isNotEmpty) {
      final callbacks = [..._pending];
      _pending.clear();
      for (final c in callbacks) {
        c();
      }
    }
    if (autoSchedule) _schedule();

    List<_Active>? ended;
    for (var i = 0; i < _active.length; i++) {
      final a = _active[i];
      final elapsed = a.elapsed(nowMs);
      if (!a.endReached && !a.clip.loop && elapsed >= a.clip.effectiveDuration) {
        a.endReached = true;
        (ended ??= []).add(a);
        if (a.clip.isFinished(elapsed)) _active.removeAt(i--);
      }
    }
    if (ended != null) {
      for (final a in ended) {
        final follow = _followUps[a.clip.name];
        if (follow != null && !isPlaying(follow)) {
          play(follow, startMs: a.start + a.clip.effectiveDuration * a.scale);
        }
        a.onDone?.call();
      }
    }

    for (final p in _poses) {
      p.reset();
    }
    for (final a in _active) {
      final local = a.clip.localTime(a.elapsed(nowMs));
      final tracks = a.clip.tracks;
      for (var t = 0; t < tracks.length; t++) {
        final part = a.parts[t];
        if (part < 0) continue;
        final track = tracks[t];
        track.sample(local, a.vars, _sample);
        _poses[part].combine(track.prop, _sample[0], _sample[1]);
      }
    }
    _poses[BirdPart.headBack.index].copyFrom(_poses[BirdPart.head.index]);
  }

  void _schedule() {
    if (_now >= _nextBlinkAt) {
      if (!isAsleep) {
        play(_blink);
        if (_random.nextDouble() < 0.18) _doubleBlinkAt = _now + 260;
      }
      _nextBlinkAt = _now + _between(2400, 6000);
    }
    if (_doubleBlinkAt != null && _now >= _doubleBlinkAt!) {
      _doubleBlinkAt = null;
      if (!isAsleep) play(_blink);
    }
    if (_now >= _nextAmbientAt) {
      final busy = _active.any((a) =>
          a.clip.name != _idle && a.clip.name != _blink);
      if (!busy && !_reduceMotion) {
        final clip = _pickAmbient();
        play(clip);
        _lastAmbient = clip;
        _nextAmbientAt =
            _now + spec.bird(clip).effectiveDuration + _between(4000, 9000);
      } else {
        _nextAmbientAt = _now + _between(4000, 9000);
      }
    }
  }

  String _pickAmbient() {
    final weights = spec.weightsFor(species);
    final pool = [
      for (final e in weights.entries)
        if (e.key != _lastAmbient) e,
    ];
    final total = pool.fold<int>(0, (n, e) => n + e.value);
    var roll = _random.nextInt(total);
    for (final e in pool) {
      roll -= e.value;
      if (roll < 0) return e.key;
    }
    return pool.last.key;
  }

  void _startIdle() {
    if (_reduceMotion || isPlaying(_idle)) return;
    final idle = spec.bird(_idle);
    play(_idle, phaseMs: _random.nextDouble() * idle.duration);
  }

  double _between(double min, double max) =>
      min + _random.nextDouble() * (max - min);

  List<int> _partsOf(MotionClip clip) => _partCache.putIfAbsent(
        clip,
        () => [
          for (final t in clip.tracks) BirdPart.bySpecName[t.part]?.index ?? -1,
        ],
      );
}
