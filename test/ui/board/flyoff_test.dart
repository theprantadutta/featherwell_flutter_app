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
  bool gone = false;
  @override
  void onBirdsLifted(Species species) {}
  @override
  void onBirdLanded(Species species, {required bool first}) {}
  @override
  void onInvalid() {}
  @override
  void onFlockTakeoff(Species species, int branch) {}
  @override
  void onFlockGone(Species species) => gone = true;
  @override
  void onHatch(Species species) {}
  @override
  void onWake() {}
}

void main() {
  test('departed birds never reappear on the branch after the fly-off', () {
    final spec = MotionSpec.parse(
        File('assets/motion/motion-spec.json').readAsStringSync());
    final branches = ['4:r r r', '4:b b b r', '4:b'];
    final board = parseBoard(branches);
    final listener = _Listener();
    final scene = BoardScene(
      spec: spec,
      layout: BoardLayout.of(board, const Size(390, 700)),
      board: board,
      listener: listener,
      random: Random(1),
    );
    final out = applyMove(board, const Move(1, 0));
    scene.move(1, 0, 1, completed: [for (final f in out.flocks) f.branch], woke: const []);
    var sawFlying = false;
    for (var t = 0.0; t < 8000 && !listener.gone; t += 16) {
      scene.tick(t);
      for (final s in scene.departing) {
        final root = s.animator.poses.first;
        final visible = s.fade * (root.hasOpacity ? root.opacity : 1);
        final offBranch = root.ty.abs() > 1 || root.tx.abs() > 1;
        if (s.animator.isPlaying('flock-flyoff')) sawFlying = true;
        if (visible > 0.01 && s.flewOff && !s.animator.isPlaying('flock-flyoff')) {
          expect(offBranch, isTrue,
              reason: 'bird drawn back at its perch at t=$t after flying off');
        }
      }
    }
    expect(sawFlying, isTrue);
    expect(listener.gone, isTrue);
  });
}
