import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/notation.dart';
import 'package:featherwell_flutter_app/ui/board/ambient_particles.dart';
import 'package:featherwell_flutter_app/ui/board/board_layout.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final spec =
      MotionSpec.parse(File('assets/motion/motion-spec.json').readAsStringSync());

  AmbientParticles make(Biome biome, {bool night = false, bool reduce = false}) =>
      AmbientParticles(
        spec: spec,
        biome: biome,
        night: night,
        reduceMotion: reduce,
        random: Random(1),
      );

  test('counts per biome and time of day', () {
    expect(make(Biome.meadow).drifterCount, 0);
    expect(make(Biome.meadow).fireflyCount, 0);
    expect(make(Biome.blossom).drifterCount, 7);
    expect(make(Biome.autumn).drifterCount, 5);
    expect(make(Biome.autumn).driftersAreLeaves, isTrue);
    for (final b in Biome.values) {
      expect(make(b, night: true).fireflyCount, 12);
    }
    expect(make(Biome.blossom, night: true).drifterCount, 4);
    expect(make(Biome.autumn, night: true).drifterCount, 0);
  });

  test('reduce motion: static fireflies at 0.6, no drifters, one Zzz each', () {
    final p = make(Biome.blossom, night: true, reduce: true);
    expect(p.drifterCount, 0);
    expect(p.fireflyCount, 12);
    p.tick(1234, sleeperHeads: const [Offset(10, 10), Offset(50, 10)]);
    expect(p.fireflyOpacity(0), 0.6);
    p.tick(9000, sleeperHeads: const [Offset(10, 10), Offset(50, 10)]);
    expect(p.zzzCount, 2);
  });

  test('switching reduce motion and biome rebuilds the pools', () {
    final p = make(Biome.blossom);
    p.reduceMotion = true;
    expect(p.drifterCount, 0);
    p.reduceMotion = false;
    p.reconfigure(biome: Biome.autumn, night: false);
    expect(p.drifterCount, 5);
  });

  test('each sleeper emits a Zzz every 1600 ms', () {
    final p = make(Biome.meadow);
    const heads = [Offset(10, 10)];
    for (var t = 0.0; t <= 1500; t += 16) {
      p.tick(t, sleeperHeads: heads);
    }
    expect(p.zzzCount, 1);
    for (var t = 1504.0; t <= 1700; t += 16) {
      p.tick(t, sleeperHeads: heads);
    }
    expect(p.zzzCount, 2);
    for (var t = 1712.0; t <= 3300; t += 16) {
      p.tick(t, sleeperHeads: heads);
    }
    expect(p.zzzCount, 2, reason: 'the first Zzz expired after 2400 ms');
    p.tick(3400, sleeperHeads: const []);
    p.tick(6000, sleeperHeads: const []);
    expect(p.zzzCount, 0);
  });

  test('paints every configuration without errors', () {
    final layout =
        BoardLayout.of(parseBoard(List.filled(8, '4:')), const Size(390, 700));
    for (final b in Biome.values) {
      for (final night in [false, true]) {
        for (final reduce in [false, true]) {
          final p = make(b, night: night, reduce: reduce);
          for (var t = 0.0; t < 3000; t += 500) {
            p.tick(t, sleeperHeads: const [Offset(150, 200)]);
            final recorder = ui.PictureRecorder();
            p.paint(Canvas(recorder), layout, const Size(390, 844));
            recorder.endRecording().dispose();
          }
        }
      }
    }
  });
}
