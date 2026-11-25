import 'dart:io';
import 'dart:math';

import 'package:featherwell_flutter_app/engine/model/move.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/notation.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/ui/board/board_layout.dart';
import 'package:featherwell_flutter_app/ui/board/board_scene.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Listener implements BoardSceneListener {
  int hatches = 0, wakes = 0, takeoffs = 0;
  @override
  void onBirdsLifted(Species species) {}
  @override
  void onBirdLanded(Species species, {required bool first}) {}
  @override
  void onInvalid() {}
  @override
  void onFlockTakeoff(Species species, int branch) => takeoffs++;
  @override
  void onFlockGone(Species species) {}
  @override
  void onHatch(Species species) => hatches++;
  @override
  void onWake() => wakes++;
}

final _spec =
    MotionSpec.parse(File('assets/motion/motion-spec.json').readAsStringSync());

(BoardScene, _Listener) _scene(List<String> branches, {bool reduce = true}) {
  final board = parseBoard(branches);
  final listener = _Listener();
  final scene = BoardScene(
    spec: _spec,
    layout: BoardLayout.of(board, const Size(390, 700)),
    board: board,
    listener: listener,
    reduceMotion: reduce,
    random: Random(1),
  );
  return (scene, listener);
}

/// Applies a move to the scene the way the game screen does.
void _move(BoardScene scene, List<String> branches, int from, int to) {
  final out = applyMove(parseBoard(branches), Move(from, to));
  final moved = out.events.whereType<BirdsMoved>().first;
  scene.move(
    from,
    to,
    moved.count,
    completed: [for (final f in out.flocks) f.branch],
    woke: {for (final w in out.events.whereType<BirdWoke>()) w.branch}.toList(),
    hatched: [
      for (final h in out.events.whereType<EggHatched>()) (h.branch, h.slot),
    ],
  );
}

void _run(BoardScene scene, double from, double to, void Function(double) each) {
  for (var t = from; t <= to; t += 16) {
    scene.tick(t);
    each(t);
  }
}

double _rootOpacity(BirdSprite s) {
  final root = s.animator.poses.first;
  return root.hasOpacity ? root.opacity : 1;
}

void main() {
  test('travel never uses a flight path and lands at the target slot', () {
    const b = ['4:r r r b', '4:b b', '4:'];
    final (scene, _) = _scene(b);
    scene.tick(0);
    scene.select(0, 1, ghosts: {1});
    _move(scene, b, 0, 1);
    _run(scene, 0, 1200, (_) {
      for (final s in scene.perched) {
        expect(s.flight, isNull);
      }
    });
    final landed = scene.spritesOn(1).last;
    expect(landed.position, scene.layout.branches[1].slots[2]);
    expect(_rootOpacity(landed), closeTo(1, 0.01));
  });

  test('flock birds fade out together in 240 ms with no feathers or crouch', () {
    const b = ['4:r r r', '4:r', '4:'];
    final (scene, listener) = _scene(b);
    scene.tick(0);
    _move(scene, b, 1, 0);
    var crouched = false;
    double? fadeStart;
    double? fadeEnd;
    _run(scene, 0, 4000, (t) {
      for (final s in scene.departing) {
        if (s.animator.isPlaying('flock-crouch')) crouched = true;
        if (fadeStart == null && s.fadeTarget == 0) fadeStart = t;
        if (fadeStart != null && fadeEnd == null && s.fade == 0) fadeEnd = t;
      }
      scene.onBeat(barStart: false);
    });
    expect(crouched, isFalse);
    expect(scene.particles.where((p) => p.kind == 'feather'), isEmpty);
    expect(scene.particles.where((p) => p.kind == 'note'), isEmpty);
    expect(fadeStart, isNotNull);
    expect(fadeEnd! - fadeStart!, inInclusiveRange(220, 272));
    expect(listener.takeoffs, 1);
  });

  test('beat notes play when motion is on', () {
    const b = ['4:r r r', '4:r', '4:'];
    final (scene, _) = _scene(b, reduce: false);
    scene.tick(0);
    _move(scene, b, 1, 0);
    var notes = 0;
    _run(scene, 0, 2400, (_) {
      scene.onBeat(barStart: false);
      notes += scene.particles.where((p) => p.kind == 'note').length;
    });
    expect(notes, greaterThan(0));
  });

  test('a hatch crossfades with no wobble or crack', () {
    const b = ['4:r eb b', '4:', '4:'];
    final (scene, listener) = _scene(b);
    scene.tick(0);
    _move(scene, b, 0, 1);
    final egg = scene.spritesOn(0).last;
    var sawFadeIn = false;
    _run(scene, 0, 800, (_) {
      expect(egg.hatchStart.isNaN, isTrue,
          reason: 'the painter keys wobble and crack off hatchStart');
      if (!egg.egg && egg.fade > 0 && egg.fade < 1) sawFadeIn = true;
    });
    expect(egg.egg, isFalse);
    expect(egg.fade, 1);
    expect(sawFadeIn, isTrue);
    expect(listener.hatches, 1);
  });

  test('toggling reduce motion reaches every bird', () {
    final (scene, _) = _scene(['4:r b', '4:f'], reduce: false);
    scene.reduceMotion = true;
    expect(scene.perched.every((s) => s.animator.reduceMotion), isTrue);
    scene.reduceMotion = false;
    expect(scene.perched.every((s) => !s.animator.reduceMotion), isTrue);
  });

  test('invalid is a 3 degree head shake over 240 ms; the tint still flashes', () {
    final (scene, listener) = _scene(['4:r b', '4:r', '4:']);
    scene.tick(0);
    scene.select(0, 1, ghosts: {});
    _run(scene, 0, 400, (_) {});
    scene.reject(0, 1);
    var maxTurn = 0.0;
    double settledAt = -1;
    _run(scene, 400, 1000, (t) {
      final head = scene.spritesOn(0).last.animator.poses[9].rotation.abs();
      if (head > maxTurn) maxTurn = head;
      if (settledAt < 0 && t > 450 && head < 0.01) settledAt = t;
    });
    expect(maxTurn, inInclusiveRange(1, 3.01));
    expect(settledAt, lessThanOrEqualTo(400 + 260));
    expect(scene.branchFx[1].rejectStart, 400, reason: 'tint flash still scheduled');
    expect(listener.takeoffs, 0);
  });

  test('reduced selection is a 6 u lift with no hover loop', () {
    final (scene, _) = _scene(['4:r b', '4:']);
    scene.tick(0);
    scene.select(0, 1, ghosts: {});
    _run(scene, 0, 2000, (_) {});
    final bird = scene.spritesOn(0).last;
    expect(bird.animator.isPlaying('selected-hover'), isFalse);
    expect(bird.animator.poses.first.ty, closeTo(-6, 0.01));
  });
}
