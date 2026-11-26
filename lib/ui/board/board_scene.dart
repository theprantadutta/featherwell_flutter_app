import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../engine/model/board.dart';
import '../../engine/model/piece.dart';
import '../../engine/model/species.dart';
import '../motion/bird_animator.dart';
import '../motion/flight_path.dart';
import '../motion/motion_spec.dart';
import 'board_layout.dart';

/// Board events the scene reports, for audio, haptics and HUD.
abstract interface class BoardSceneListener {
  void onBirdsLifted(Species species);
  void onBirdLanded(Species species, {required bool first});
  void onInvalid();
  void onFlockTakeoff(Species species, int branch);
  void onFlockGone(Species species);
  void onHatch(Species species);
  void onWake();
}

final class BirdSprite {
  BirdSprite(this.species, this.animator, this.position,
      {required this.facesLeft, this.asleep = false, this.egg = false});

  final Species species;
  final BirdAnimator animator;
  Offset position;
  bool facesLeft;
  bool asleep;
  bool egg;
  FlightPath? flight;
  double flightStart = 0;
  bool departing = false;

  /// Set once the fly-off starts; when the clip ends the bird is hidden in the
  /// same tick so it never snaps back to its perch.
  bool flewOff = false;
  double hatchStart = double.nan;
  double fade = 1;
  double fadeTarget = 1;
  double _fadeFrom = 1;
  double _fadeStart = 0;
  double _fadeMs = 200;

  /// Fades to [target] over [ms], starting at [now] (time-based, not per frame).
  void fadeTo(double target, double now, {double ms = 200}) {
    _fadeFrom = fade;
    fadeTarget = target;
    _fadeStart = now;
    _fadeMs = ms;
  }

  void _tickFade(double now) {
    if (fade == fadeTarget) return;
    final k = _fadeMs <= 0 ? 1.0 : ((now - _fadeStart) / _fadeMs).clamp(0.0, 1.0);
    fade = _fadeFrom + (fadeTarget - _fadeFrom) * k;
  }
}

final class BranchFx {
  double rejectStart = -1e9;
}

/// A feather or note. [tint]: 0 = species main, 1 = light, 2 = white.
final class Particle {
  Particle(this.kind, this.origin, this.start, this.vars, this.species,
      {this.tint = 0});
  final String kind;
  final Offset origin;
  final double start;
  final Map<String, double> vars;
  final Species species;
  final int tint;
}

/// Holds every sprite and plays spec sequences in response to engine events.
/// Positions are in design px; [BoardPainter] maps them to the screen.
final class BoardScene extends ChangeNotifier {
  BoardScene({
    required this.spec,
    required this.layout,
    required Board board,
    required this.listener,
    this._reduceMotion = false,
    math.Random? random,
  }) : _random = random ?? math.Random() {
    _rebuild(board, fadeIn: false);
  }

  final MotionSpec spec;
  BoardLayout layout;
  final BoardSceneListener listener;
  bool _reduceMotion;

  bool get reduceMotion => _reduceMotion;

  /// Applies to every bird right away (the OS setting or toggle can change mid-level).
  set reduceMotion(bool value) {
    if (value == _reduceMotion) return;
    _reduceMotion = value;
    for (final s in perched.followedBy(_departing)) {
      s.animator.reduceMotion = value;
    }
  }
  final math.Random _random;

  final List<List<BirdSprite>> _slots = [];
  final List<BirdSprite> _departing = [];
  final List<BranchFx> branchFx = [];
  final List<Particle> particles = [];
  final List<(double, VoidCallback)> _timeline = [];
  double _now = 0;
  double beatMs = 600;
  int? selectedBranch;
  Set<int> ghostBranches = {};
  int? hintFrom;
  int? hintTo;

  double get now => _now;

  Iterable<BirdSprite> get perched => _slots.expand((s) => s);
  Iterable<BirdSprite> get departing => _departing;
  List<BirdSprite> spritesOn(int branch) => _slots[branch];

  /// Replace everything (level start, undo, restart).
  void _rebuild(Board board, {required bool fadeIn}) {
    _slots.clear();
    branchFx
      ..clear()
      ..addAll([for (var i = 0; i < board.length; i++) BranchFx()]);
    for (var b = 0; b < board.length; b++) {
      final geometry = layout.branches[b];
      _slots.add([
        for (var s = 0; s < board[b].pieces.length; s++)
          _spriteFor(board[b].pieces[s], geometry.slots[s], geometry, fadeIn),
      ]);
    }
    selectedBranch = null;
    ghostBranches = {};
    hintFrom = hintTo = null;
  }

  BirdSprite _spriteFor(
      Piece piece, Offset at, BranchGeometry geometry, bool fadeIn) {
    final animator = BirdAnimator(
      spec: spec,
      species: piece.species.name,
      reduceMotion: reduceMotion,
      nowMs: _now,
    );
    final asleep = piece is Bird && piece.asleep;
    if (asleep) animator.play('sleep-enter', phaseMs: 900);
    final sprite = BirdSprite(piece.species, animator, at,
        facesLeft: geometry.birdsFaceLeft, asleep: asleep, egg: piece is Egg);
    if (fadeIn) {
      sprite.fade = 0;
      sprite.fadeTo(1, _now);
    }
    return sprite;
  }

  void resync(Board board) {
    _rebuild(board, fadeIn: true);
    notifyListeners();
  }

  /// Adds empty branches when the board grows (the extra-branch helper).
  void syncBranchCount(int count) {
    while (_slots.length < count) {
      _slots.add([]);
      branchFx.add(BranchFx());
    }
  }

  void relayout(BoardLayout next) {
    layout = next;
    syncBranchCount(next.branches.length);
    for (var b = 0; b < _slots.length; b++) {
      for (var s = 0; s < _slots[b].length; s++) {
        final sprite = _slots[b][s];
        if (sprite.flight == null) sprite.position = layout.branches[b].slots[s];
      }
    }
  }

  void _at(double t, VoidCallback action) => _timeline.add((t, action));

  void select(int branch, int count, {required Set<int> ghosts}) {
    selectedBranch = branch;
    ghostBranches = ghosts;
    final sprites = _slots[branch];
    for (var i = 0; i < count; i++) {
      sprites[sprites.length - 1 - i].animator.play('selected',
          startMs: _now + i * 40);
    }
    listener.onBirdsLifted(sprites.last.species);
  }

  void deselect(int branch) {
    final sprites = _slots[branch];
    for (final s in sprites) {
      if (s.animator.isSelected) s.animator.play('deselect');
    }
    selectedBranch = null;
    ghostBranches = {};
  }

  void reject(int from, int to) {
    for (final s in _slots[from]) {
      if (s.animator.isSelected) s.animator.play('invalid');
    }
    branchFx[to].rejectStart = _now;
    listener.onInvalid();
  }

  /// Animates [count] birds from the tip of [from] to [to], then any flocks.
  void move(int from, int to, int count, {required List<int> completed,
      required List<int> woke, List<(int, int)> hatched = const []}) {
    selectedBranch = null;
    ghostBranches = {};
    hintFrom = hintTo = null;
    final source = _slots[from];
    final target = _slots[to];
    final moving = [
      for (var i = 0; i < count; i++) source.removeAt(source.length - 1),
    ];
    final targetGeometry = layout.branches[to];
    var latestLanding = _now;
    for (var i = 0; i < moving.length; i++) {
      final sprite = moving[i];
      final slot = targetGeometry.slots[target.length];
      target.add(sprite);
      final start = _now + i * 70;
      sprite.animator.play('hop-takeoff', startMs: start);
      if (reduceMotion) {
        _at(start + 120, () {
          sprite.position = slot;
          sprite.facesLeft = targetGeometry.birdsFaceLeft;
          sprite.animator.play('flight-loop');
        });
        latestLanding = math.max(latestLanding, start + 240);
        _at(start + 240, () => listener.onBirdLanded(sprite.species, first: i == 0));
        continue;
      }
      final path = FlightPath.between(sprite.position, slot,
          curve: spec.easings['felt-inout']!);
      final takeoff = start + 200;
      _at(takeoff, () {
        sprite.flight = path;
        sprite.flightStart = takeoff;
        sprite.facesLeft = path.facesLeft;
        sprite.animator.play('flight-loop');
      });
      final land = takeoff + path.durationMs;
      latestLanding = math.max(latestLanding, land + 300);
      _at(land, () {
        sprite.flight = null;
        sprite.position = slot;
        sprite.facesLeft = targetGeometry.birdsFaceLeft;
        sprite.animator.stop('flight-loop');
        sprite.animator.play('landing');
        listener.onBirdLanded(sprite.species, first: i == 0);
      });
    }
    for (final (branch, slot) in hatched) {
      if (slot < _slots[branch].length) _hatch(_slots[branch][slot], _now + 200);
    }
    var t = latestLanding;
    for (final branch in completed) {
      _flock(branch, t, wakes: woke);
      t += 400;
    }
    if (woke.isNotEmpty) {
      _at(t + 900, () {
        var i = 0;
        for (final b in woke) {
          for (final s in _slots[b]) {
            if (s.asleep) {
              s.asleep = false;
              s.animator.play('wake', startMs: _now + 120 * i++);
            }
          }
        }
        listener.onWake();
      });
    }
    notifyListeners();
  }

  /// Egg wobble (0–420 ms), crack (250–450 ms), then the chick pops out.
  static const hatchMs = 450.0;

  void _hatch(BirdSprite egg, double start) {
    if (!reduceMotion) egg.hatchStart = start;
    _at(start + (reduceMotion ? 0 : hatchMs), () {
      egg.egg = false;
      egg.hatchStart = double.nan;
      egg.fade = reduceMotion ? 0 : 0.2;
      egg.fadeTo(1, _now);
      egg.animator.play('landing');
      listener.onHatch(egg.species);
    });
  }

  /// The flock-complete sequence (motion spec sequences.flock-complete).
  void _flock(int branch, double start, {List<int> wakes = const []}) {
    final birds = [..._slots[branch]];
    final from = _branchCenter(branch);
    for (final b in wakes) {
      for (final s in _slots[b]) {
        if (!s.asleep) continue;
        final head = s.position + const Offset(0, -34);
        particles.add(Particle('wakeNote', from, start, {
          'dx': head.dx - from.dx,
          'dy': head.dy - from.dy,
        }, birds.first.species));
      }
    }
    _slots[branch].clear();
    _departing.addAll(birds);
    final species = birds.first.species;
    final singFor = beatMs * 2;
    _at(start, () {
      for (final b in birds) {
        b.animator.play('sing-beat', beatMs: beatMs);
        b.animator.play('sing-bar', beatMs: beatMs);
      }
    });
    final crouchAt = start + singFor;
    final takeoffAt = crouchAt + 260;
    final order = _innerToOuter(birds.length);
    for (var k = 0; k < order.length; k++) {
      final bird = birds[order[k]];
      bird.departing = true;
      if (reduceMotion) {
        _at(crouchAt, () => bird.fadeTo(0, _now, ms: 240));
        continue;
      }
      _at(crouchAt + k * 70, () {
        bird.animator.stop('sing-beat');
        bird.animator.stop('sing-bar');
        bird.animator.play('flock-crouch');
      });
      _at(takeoffAt + k * 70, () {
        bird.animator.play('flock-flyoff');
        bird.animator.play('flight-loop');
        bird.flewOff = true;
      });
    }
    _at(takeoffAt, () {
      if (!reduceMotion) _burst(branch, species);
      listener.onFlockTakeoff(species, branch);
    });
    _at(takeoffAt + 2100 + order.length * 70, () {
      _departing.removeWhere(birds.contains);
      listener.onFlockGone(species);
    });
  }

  List<int> _innerToOuter(int n) => [for (var i = 0; i < n; i++) i];

  Offset _branchCenter(int branch) {
    final g = layout.branches[branch];
    return Offset((g.slots.first.dx + g.slots.last.dx) / 2, g.perch.dy - 24);
  }

  /// Head positions of sleeping birds (design px), for Zzz particles.
  Iterable<Offset> get sleeperHeads => perched
      .where((s) => s.asleep && !s.egg)
      .map((s) => s.position + const Offset(0, -34));

  void _burst(int branch, Species species) {
    final center = _branchCenter(branch);
    for (var i = 0; i < 14; i++) {
      final angle = (i * 360 / 14 + _random.nextDouble() * 20 - 10) * math.pi / 180;
      final radius = 90 + _random.nextDouble() * 40;
      particles.add(Particle('feather', center, _now, {
        'dx': math.cos(angle) * radius,
        'dy': math.sin(angle) * radius * 0.8,
        'r': _random.nextDouble() * 360 - 180,
      }, species, tint: i % 3));
    }
  }

  int _noteSign = 1;

  void onBeat({required bool barStart}) {
    for (final s in _departing) {
      if (!s.animator.isSinging) continue;
      s.animator.onBeat(_now, barStart: barStart);
      if (reduceMotion) continue;
      final beak = Offset(s.facesLeft ? -4.8 : 4.8, -20.4);
      particles.add(Particle('note', s.position + beak, _now,
          {'sign': (_noteSign = -_noteSign).toDouble()}, s.species));
    }
  }

  void tick(double nowMs) {
    _now = nowMs;
    if (_timeline.isNotEmpty) {
      _timeline.sort((a, b) => a.$1.compareTo(b.$1));
      while (_timeline.isNotEmpty && _timeline.first.$1 <= _now) {
        _timeline.removeAt(0).$2();
      }
    }
    for (final sprite in perched.followedBy(_departing)) {
      final flight = sprite.flight;
      if (flight != null) {
        sprite.position = flight.at(_now - sprite.flightStart);
      }
      sprite._tickFade(_now);
      sprite.animator.tick(_now);
      if (sprite.flewOff && !sprite.animator.isPlaying('flock-flyoff')) {
        sprite.fade = 0;
        sprite.fadeTo(0, _now, ms: 0);
      }
    }
    particles.removeWhere((p) => _now - p.start > 1900);
    notifyListeners();
  }

  bool get isIdle => _timeline.isEmpty && _departing.isEmpty;
}
