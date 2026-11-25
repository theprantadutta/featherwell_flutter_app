import 'dart:math';

import 'package:featherwell_flutter_app/ui/motion/bird_animator.dart';
import 'package:featherwell_flutter_app/ui/motion/flight_path.dart';
import 'package:featherwell_flutter_app/ui/motion/reduce_motion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'motion_spec_test.dart' show loadSpec;

void main() {
  final spec = loadSpec();

  BirdAnimator quiet({bool reduce = false, String species = 'default'}) =>
      BirdAnimator(
        spec: spec,
        random: Random(1),
        species: species,
        reduceMotion: reduce,
        autoSchedule: false,
      )..stop('idle-breathe');

  test('rest pose is identity with no opacity set', () {
    final b = quiet()..tick(0);
    for (final p in b.poses) {
      expect([p.tx, p.ty, p.rotation, p.sx, p.sy], [0, 0, 0, 1, 1]);
      expect(p.hasOpacity, isFalse);
    }
  });

  test('additive composition: translate and rotate add, scale multiplies', () {
    final b = quiet()
      ..play('idle-breathe', startMs: 0)
      ..play('ambient-ruffle', startMs: 0)
      ..tick(160);
    final idle = spec.bird('idle-breathe');
    final out = [0.0, 0.0];
    idle.tracks.firstWhere((t) => t.part == 'body-wrap').sample(160, const {}, out);
    final scale = b.pose(BirdPart.bodyWrap);
    expect(scale.sx, closeTo(out[0] * 1.09, 1e-9));
    expect(scale.sy, closeTo(out[1] * 1.05, 1e-9));
    expect(scale.rotation, closeTo(4, 1e-9));
  });

  test('opacity replaces: the last started clip wins', () {
    final b = quiet()
      ..play('sleep-enter', startMs: 0)
      ..tick(900);
    expect(b.pose(BirdPart.eyes).opacity, 0);
    expect(b.pose(BirdPart.eyesClosed).opacity, 1);
    b
      ..play('wake', startMs: 1000)
      ..tick(1990);
    expect(b.isAsleep, isFalse);
    expect(b.pose(BirdPart.eyes).opacity, 1);
    expect(b.pose(BirdPart.eyesClosed).opacity, 0);
    b.tick(2100);
    expect(b.pose(BirdPart.eyes).hasOpacity, isFalse, reason: 'rig default');
  });

  test('head-back copies the head every tick', () {
    final b = quiet()
      ..play('ambient-look', startMs: 0)
      ..tick(500);
    expect(b.pose(BirdPart.headBack).rotation, b.pose(BirdPart.head).rotation);
    expect(b.pose(BirdPart.head).rotation, -8);
  });

  test('selected holds, then selected-hover follows; deselect replaces both', () {
    final b = quiet()
      ..play('selected', startMs: 0)
      ..tick(460)
      ..tick(470);
    expect(b.isPlaying('selected'), isTrue);
    expect(b.isPlaying('selected-hover'), isTrue);
    expect(b.pose(BirdPart.root).ty, lessThan(-21));
    b
      ..play('deselect', startMs: 500)
      ..tick(500);
    expect(b.isSelected, isFalse);
    expect(b.pose(BirdPart.root).ty, -22);
    b.tick(900);
    expect(b.pose(BirdPart.root).ty, 0);
    expect(b.isPlaying('deselect'), isFalse);
  });

  test('travel chain: takeoff holds, flight replaces it, landing settles', () {
    var landed = false;
    final b = quiet()
      ..play('hop-takeoff', startMs: 0)
      ..tick(340)
      ..tick(1000);
    expect(b.pose(BirdPart.root).ty, -14);
    b
      ..play('flight-loop', startMs: 1000)
      ..tick(1000);
    expect(b.isPlaying('hop-takeoff'), isFalse);
    expect(b.pose(BirdPart.wing).rotation, 48);
    b
      ..play('landing', startMs: 1500, onDone: () => landed = true)
      ..tick(1500)
      ..tick(2060);
    expect(landed, isTrue);
    expect(b.isTraveling, isFalse);
  });

  test('sleep-enter is followed by the sleep loop', () {
    final b = quiet()
      ..play('sleep-enter', startMs: 0)
      ..tick(900)
      ..tick(901);
    expect(b.isPlaying('sleep-loop'), isTrue);
  });

  test('beat clips scale with the tempo and restart on the beat', () {
    final b = quiet()
      ..play('sing-beat', startMs: 0, beatMs: 600)
      ..tick(108);
    expect(b.pose(BirdPart.beakLower).ty, closeTo(3.2, 1e-9));
    b
      ..onBeat(600)
      ..tick(600);
    expect(b.pose(BirdPart.beakLower).ty, 0);
    b.tick(708);
    expect(b.pose(BirdPart.beakLower).ty, closeTo(3.2, 1e-9));
  });

  test('blink schedule and double blinks are seeded and skip sleepers', () {
    final b = BirdAnimator(spec: spec, random: Random(3));
    var blinks = 0;
    var wasBlinking = false;
    for (var t = 0.0; t < 120000; t += 16) {
      b.tick(t);
      final blinking = b.isPlaying('blink');
      if (blinking && !wasBlinking) blinks++;
      wasBlinking = blinking;
    }
    expect(blinks, inInclusiveRange(20, 60));
    final sleeper = BirdAnimator(spec: spec, random: Random(3))
      ..play('sleep-enter', startMs: 0);
    var slept = false;
    for (var t = 0.0; t < 30000; t += 16) {
      sleeper.tick(t);
      if (sleeper.isPlaying('blink')) slept = true;
    }
    expect(slept, isFalse);
  });

  test('ambient picks follow weights, never repeat, skip busy birds', () {
    final b = BirdAnimator(spec: spec, random: Random(9), species: 'owl');
    final picks = <String>[];
    String? current;
    for (var t = 0.0; t < 600000; t += 16) {
      b.tick(t);
      final now = b.activeClips.where((c) => c.startsWith('ambient')).firstOrNull;
      if (now != null && now != current) picks.add(now);
      current = now;
    }
    expect(picks.length, greaterThan(40));
    for (var i = 1; i < picks.length; i++) {
      expect(picks[i], isNot(picks[i - 1]));
    }
    final pecks = picks.where((p) => p == 'ambient-peck').length;
    final looks = picks.where((p) => p == 'ambient-look').length;
    expect(looks, greaterThan(pecks * 3));

    final busy = BirdAnimator(spec: spec, random: Random(9))..play('selected');
    for (var t = 0.0; t < 60000; t += 16) {
      busy.tick(t);
      expect(busy.activeClips.any((c) => c.startsWith('ambient')), isFalse);
    }
  });

  group('reduce motion', () {
    test('selection lifts 6 units without squash or flutter', () {
      final b = quiet(reduce: true)
        ..play('selected', startMs: 0)
        ..tick(160)
        ..tick(2000);
      expect(b.pose(BirdPart.root).ty, -6);
      expect(b.pose(BirdPart.bodyWrap).sx, 1);
      expect(b.pose(BirdPart.wing).rotation, 0);
      expect(b.isPlaying('selected-hover'), isFalse);
    });

    test('breathing and ambient are off; blink stays', () {
      final b = BirdAnimator(spec: spec, random: Random(1), reduceMotion: true);
      expect(b.isPlaying('idle-breathe'), isFalse);
      var blinked = false;
      for (var t = 0.0; t < 60000; t += 16) {
        b.tick(t);
        if (b.isPlaying('blink')) blinked = true;
        expect(b.activeClips.any((c) => c.startsWith('ambient')), isFalse);
      }
      expect(blinked, isTrue);
    });

    test('travel fades instead of flying; skipped clips still call back', () {
      var done = false;
      final b = quiet(reduce: true)
        ..play('hop-takeoff', startMs: 0)
        ..tick(120);
      expect(b.pose(BirdPart.root).opacity, 0);
      b
        ..play('landing', onDone: () => done = true)
        ..tick(130);
      expect(done, isTrue);
      expect(reducedTravelClips, contains('flight-loop'));
    });

    test('singing keeps the beak only; invalid shakes ±3°', () {
      final b = quiet(reduce: true)
        ..play('sing-beat', startMs: 0)
        ..tick(90);
      expect(b.pose(BirdPart.beakLower).ty, closeTo(3.2, 1e-9));
      expect(b.pose(BirdPart.bodyWrap).sx, 1);
      b
        ..play('invalid', startMs: 1000)
        ..tick(1080);
      expect(b.pose(BirdPart.head).rotation, -3);
    });

    test('every bird clip has a rule', () {
      for (final name in spec.birdClips.keys) {
        expect(reduceMotionRules.containsKey(name), isTrue, reason: name);
      }
    });

    test('toggling at runtime restarts breathing', () {
      final b = BirdAnimator(spec: spec, random: Random(1), reduceMotion: true);
      b.reduceMotion = false;
      expect(b.isPlaying('idle-breathe'), isTrue);
    });
  });

  test('flight path follows the spec formula', () {
    expect(FlightPath.durationFor(0), 380);
    expect(FlightPath.durationFor(200), 460);
    expect(FlightPath.durationFor(1000), 720);
    final path = FlightPath.between(const Offset(0, 100), const Offset(200, 100),
        curve: spec.easings['felt-inout']!);
    expect(path.control, const Offset(100, 100 - 90));
    expect(path.at(0), const Offset(0, 100));
    expect(path.at(path.durationMs), const Offset(200, 100));
    expect(path.at(path.durationMs / 2).dy, lessThan(100));
    expect(path.facesLeft, isFalse);
  });

  test('40 birds tick and compose well within a frame', () {
    final birds = [
      for (var i = 0; i < 40; i++)
        BirdAnimator(spec: spec, random: Random(i))
          ..play(i.isEven ? 'ambient-ruffle' : 'sing-beat', beatMs: 500),
    ];
    for (var t = 0.0; t < 2000; t += 16) {
      for (final b in birds) {
        b.tick(t);
      }
    }
    const frames = 600;
    final sw = Stopwatch()..start();
    var t = 2000.0;
    var checksum = 0.0;
    for (var f = 0; f < frames; f++) {
      t += 16.6;
      for (final b in birds) {
        b.tick(t);
        for (final p in b.poses) {
          checksum += p.tx + p.rotation;
        }
      }
    }
    final avgMs = sw.elapsedMicroseconds / frames / 1000;
    // ignore: avoid_print
    print('40 birds: ${avgMs.toStringAsFixed(3)} ms per frame ($checksum)');
    expect(avgMs, lessThan(2));
  });
}
