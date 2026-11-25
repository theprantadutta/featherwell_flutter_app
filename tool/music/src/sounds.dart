import 'dart:math' as math;
import 'dart:typed_data';

import 'synth.dart';
import 'wav.dart';

const int chirpRootMidi = 77;

/// One root chirp per species, all centered on [chirpRootMidi] (owl an octave down).
Map<String, Float64List> chirps() {
  final root = midiToHz(chirpRootMidi);
  return {
    'robin': concat([
      glideTone(0.11, root, (t) => 2 * (1 - t / 0.11), harmonics: [1, 0.15],
          vibratoHz: 28, vibratoSemis: 0.4),
      silence(0.03),
      glideTone(0.14, root, (t) => -1 + 3 * t / 0.14, harmonics: [1, 0.15]),
    ]),
    'bluebird': glideTone(0.3, root, (t) => 3 - 3 * math.sqrt(t / 0.3),
        attack: 0.03, harmonics: [1, 0.08], curve: 1.6),
    'finch': concat([
      for (var i = 0; i < 4; i++) ...[
        glideTone(0.045, root, (t) => i.isEven ? 0 : 4, harmonics: [1, 0.2]),
        silence(0.018),
      ],
    ]),
    'parakeet': concat([
      glideTone(0.07, root, (t) => 1 + 2 * math.sin(t * 90),
          harmonics: [1, 0.5, 0.3, 0.15]),
      silence(0.04),
      glideTone(0.09, root, (t) => 2 * math.sin(t * 70),
          harmonics: [1, 0.5, 0.3, 0.15]),
    ]),
    'cardinal': glideTone(0.3, root, (t) => -5 + 5 * math.min(1, t / 0.2),
        attack: 0.02, harmonics: [1, 0.05], curve: 1.4),
    'owl': glideTone(0.38, root / 2, (t) => -0.6 * t / 0.38,
        attack: 0.08, harmonics: [1, 0.25, 0.05], curve: 1.3),
  };
}

Map<String, Float64List> sfx() {
  final rng = Noise(11);
  return {
    'flap': layered(0.34, [
      for (var i = 0; i < 3; i++)
        (i * 0.1, noiseSweep(rng, 0.09, 900, 2200, attack: 0.01, curve: 2.5)),
    ]),
    'tap': layered(0.09, [
      (0, glideTone(0.08, 880, (t) => -3 * t / 0.08, attack: 0.001, curve: 4)),
      (0, _scale(noiseSweep(rng, 0.012, 3000, 2000, attack: 0.001), 0.4)),
    ]),
    'egg_crack': layered(0.3, [
      for (var i = 0; i < 4; i++)
        (i * 0.06 + rng.uniform(0, 0.02),
            _scale(noiseSweep(rng, 0.03, 4000, 2500, attack: 0.001, curve: 4),
                0.9 - i * 0.15)),
    ]),
    'hatch_peep': glideTone(0.16, 1800, (t) => 5 * t / 0.16,
        attack: 0.01, harmonics: [1, 0.1], curve: 1.5),
    'yawn': _lowPassed(
        glideTone(0.95, 280, (t) => 7 * math.sin(math.pi * t / 0.95) - 2 * t,
            attack: 0.12, harmonics: [1, 0.6, 0.4, 0.25, 0.12], curve: 1.2),
        1400),
    'wake_stretch': glideTone(0.6, 420, (t) => 12 * t / 0.6,
        attack: 0.05, harmonics: [1, 0.2], vibratoHz: 7, vibratoSemis: 0.3),
    'ui_click': layered(0.06, [
      (0, glideTone(0.05, 1400, (t) => 0, attack: 0.001, curve: 5)),
      (0, _scale(glideTone(0.03, 2800, (t) => 0, attack: 0.001, curve: 6), 0.3)),
    ]),
    'star': layered(0.9, [
      (0.0, bell(midiToHz(89), 0.8)),
      (0.07, bell(midiToHz(93), 0.8)),
      (0.14, bell(midiToHz(96), 0.75)),
    ]),
    'feather_tick':
        glideTone(0.045, 2200, (t) => 0, attack: 0.001, curve: 5, harmonics: [1, 0.2]),
    'invalid': _lowPassed(
        layered(0.42, [
          (0, glideTone(0.18, midiToHz(57), (t) => 0,
              attack: 0.04, harmonics: [1, 0.3, 0.1], curve: 1.5)),
          (0.16, glideTone(0.26, midiToHz(53), (t) => 0,
              attack: 0.04, harmonics: [1, 0.3, 0.1], curve: 1.8)),
        ]),
        900),
    'flyoff_whoosh': noiseSweep(rng, 0.75, 300, 3500, attack: 0.25, curve: 1.6),
  };
}

/// Seamless forest bed for one loop: soft wind plus sparse distant birdsong.
Stereo ambience(int loopFrames, {int seed = 3}) {
  final rng = Noise(seed);
  final out = Stereo(loopFrames);
  for (final side in [out.left, out.right]) {
    final wind = Float64List(loopFrames);
    for (var i = 0; i < loopFrames; i++) {
      wind[i] = rng.next();
    }
    lowPass(wind, 380, circular: true);
    lowPass(wind, 380, circular: true);
    for (var i = 0; i < loopFrames; i++) {
      final t = i / loopFrames;
      final gust = 0.55 + 0.45 * math.sin(2 * math.pi * (t * 3 + (side == out.left ? 0 : 0.3)));
      side[i] += wind[i] * 1.6 * gust;
    }
  }
  final voices = chirps().values.toList();
  final calls = loopFrames ~/ (sampleRate * 1.6);
  for (var c = 0; c < calls; c++) {
    final at = rng.nextInt(loopFrames);
    final voice = voices[rng.nextInt(voices.length)];
    final repeats = 1 + rng.nextInt(3);
    final gain = rng.uniform(0.04, 0.09);
    final pan = rng.uniform(-0.8, 0.8);
    for (var r = 0; r < repeats; r++) {
      out.mix(voice, at + r * frames(0.38), gain: gain, pan: pan, circular: true);
    }
  }
  return out;
}

Float64List _scale(Float64List x, double g) {
  for (var i = 0; i < x.length; i++) {
    x[i] *= g;
  }
  return x;
}

Float64List _lowPassed(Float64List x, double hz) {
  lowPass(x, hz);
  return x;
}
