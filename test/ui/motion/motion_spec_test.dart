import 'dart:io';

import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:featherwell_flutter_app/ui/motion/ui_clip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

MotionSpec loadSpec() =>
    MotionSpec.parse(File(motionSpecAsset).readAsStringSync());

void main() {
  final spec = loadSpec();
  final out = <double>[0, 0];

  test('parses every clip, easing and sequence', () {
    expect(spec.birdClips.length, 20);
    expect(spec.uiClips.length, 18);
    expect(spec.easings.keys, containsAll(['felt-out', 'plush-bounce', 'sine']));
    expect(spec.sequences.keys,
        containsAll(['flock-complete', 'level-complete', 'invalid-move', 'wake-up']));
    expect(spec.weightsFor('owl')['ambient-peck'], 5);
    expect(spec.weightsFor('robin')['ambient-look'], 35);
    final flock = spec.sequences['flock-complete']!;
    expect(flock.map((s) => s.atMs), orderedEquals([...flock.map((s) => s.atMs)]..sort()));
  });

  test('easing tokens become the exact cubic curves', () {
    final c = spec.easings['plush-bounce']!;
    expect([c.a, c.b, c.c, c.d], [0.34, 1.45, 0.64, 1.0]);
  });

  test('samples exact key values and eased midpoints', () {
    final selected = spec.bird('selected');
    final root = selected.tracks.firstWhere((t) => t.part == 'root');
    root.sample(0, const {}, out);
    expect(out, [0, 0]);
    root.sample(300, const {}, out);
    expect(out, [0, -26]);
    root.sample(460, const {}, out);
    expect(out, [0, -22]);
    root.sample(190, const {}, out);
    final p = spec.easings['felt-out']!.transform((190 - 80) / 220);
    expect(out[1], closeTo(2 + (-26 - 2) * p, 1e-9));
  });

  test('a key without easing uses linear for its segment', () {
    final wake = spec.bird('wake');
    final wing = wake.tracks.firstWhere((t) => t.part == 'wing');
    wing.sample(950, const {}, out);
    expect(out[0], 0);
  });

  test('loops wrap, holds clamp, non-hold clips finish', () {
    final idle = spec.bird('idle-breathe');
    expect(idle.localTime(3200 + 100), closeTo(100, 1e-9));
    final selected = spec.bird('selected');
    expect(selected.localTime(5000), 460);
    expect(selected.isFinished(5000), isFalse);
    final landing = spec.bird('landing');
    expect(landing.isFinished(559), isFalse);
    expect(landing.isFinished(560), isTrue);
  });

  test('branch-reject runs to its last key: keyframes win', () {
    final clip = spec.ui('branch-reject');
    expect(clip.duration, 420);
    expect(clip.effectiveDuration, 520);
    expect(clip.extendedByKeys, isTrue);
    expect(uiClipDurationMs(spec, 'banner-in'), 820);
    expect(spec.birdClips.values.where((c) => c.extendedByKeys), isEmpty);
  });

  test('symbolic values evaluate from vars', () {
    final pose = sampleUiClip(spec, 'feathers-burst', 'feather', 900,
        vars: const {'dx': 100, 'dy': -50, 'r': 90});
    expect(pose.tx, closeTo(115, 1e-9));
    expect(pose.ty, closeTo(-57.5 + 30, 1e-9));
    expect(pose.rotation, closeTo(90, 1e-9));
    final note = sampleUiClip(spec, 'note-float', 'note', 1800,
        vars: const {'sign': -1});
    expect(note.tx, -24);
    expect(note.ty, -72);
    expect(ValueExpr.parse('+/-16').eval(const {}), 16);
  });

  test('UI clip sampling composes per part', () {
    final sheet = sampleUiClip(spec, 'modal-in', 'sheet', 0);
    expect(sheet.ty, 40);
    expect(sheet.sx, 0.94);
    expect(sheet.opacity, 0);
    final end = sampleUiClip(spec, 'modal-in', 'sheet', 420);
    expect([end.ty, end.sx, end.opacity], [0, 1, 1]);
    final mid = sampleUiClip(spec, 'star-pop', 'star', 260);
    expect(mid.sx, closeTo(1.25, 1e-9));
    expect(sampleUiClip(spec, 'modal-in', 'scrim', 100).hasOpacity, isTrue);
    expect(sampleUiClip(spec, 'modal-in', 'nothing', 100).hasOpacity, isFalse);
  });

  test('plush curves overshoot', () {
    final c = spec.easings['plush-bounce']! as Curve;
    var peak = 0.0;
    for (var i = 0; i <= 100; i++) {
      final v = c.transform(i / 100);
      if (v > peak) peak = v;
    }
    expect(peak, greaterThan(1.05));
  });
}
