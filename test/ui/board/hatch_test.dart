import 'dart:io';
import 'dart:math';

import 'package:featherwell_flutter_app/engine/model/move.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/notation.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/ui/board/board_layout.dart';
import 'package:featherwell_flutter_app/ui/board/board_scene.dart';
import 'package:featherwell_flutter_app/ui/motion/bird_animator.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Listener implements BoardSceneListener {
  int hatches = 0;
  @override
  void onBirdsLifted(Species species) {}
  @override
  void onBirdLanded(Species species, {required bool first}) {}
  @override
  void onInvalid() {}
  @override
  void onFlockTakeoff(Species species, int branch) {}
  @override
  void onFlockGone(Species species) {}
  @override
  void onHatch(Species species) => hatches++;
  @override
  void onWake() {}
}

void main() {
  for (final reduce in [false, true]) {
    test('a hatched chick ends fully visible with open eyes (reduce: $reduce)', () {
      final spec = MotionSpec.parse(
          File('assets/motion/motion-spec.json').readAsStringSync());
      final branches = ['4:r eb r', '4:'];
      final board = parseBoard(branches);
      final listener = _Listener();
      final scene = BoardScene(
        spec: spec,
        layout: BoardLayout.of(board, const Size(390, 700)),
        board: board,
        listener: listener,
        reduceMotion: reduce,
        random: Random(2),
      );
      final out = applyMove(board, const Move(0, 1));
      scene.move(0, 1, 1,
          completed: const [],
          woke: const [],
          hatched: [
            for (final h in out.events.whereType<EggHatched>()) (h.branch, h.slot),
          ]);
      for (var t = 0.0; t <= 2500; t += 16) {
        scene.tick(t);
      }
      expect(listener.hatches, 1);
      final chick = scene.spritesOn(0).last;
      expect(chick.egg, isFalse);
      expect(chick.species, Species.bluebird);
      expect(chick.fade, closeTo(1, 1e-6));
      final eyes = chick.animator.pose(BirdPart.eyes);
      final closed = chick.animator.pose(BirdPart.eyesClosed);
      expect(eyes.hasOpacity ? eyes.opacity : 1, greaterThan(0.99));
      expect(closed.hasOpacity ? closed.opacity : 0, lessThan(0.01));
      final root = chick.animator.pose(BirdPart.root);
      expect(root.hasOpacity ? root.opacity : 1, greaterThan(0.99));
    });
  }
}
