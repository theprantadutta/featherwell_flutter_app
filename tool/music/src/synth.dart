import 'dart:math' as math;
import 'dart:typed_data';

import 'package:featherwell_flutter_app/engine/generator/pcg32.dart';

import 'wav.dart';

const double _twoPi = 2 * math.pi;

double midiToHz(num midi) => 440 * math.pow(2, (midi - 69) / 12).toDouble();

int frames(double seconds) => (seconds * sampleRate).round();

/// Deterministic noise source for every generated sound.
final class Noise {
  Noise(int seed) : _rng = Pcg32(seed, 7);
  final Pcg32 _rng;
  double next() => _rng.nextDouble() * 2 - 1;
  double uniform(double a, double b) => a + (b - a) * _rng.nextDouble();
  int nextInt(int max) => _rng.nextInt(max);
}

/// Attack/decay envelope: linear attack, exponential-ish release.
double env(double t, double attack, double length, {double curve = 3}) {
  if (t < 0 || t > length) return 0;
  if (t < attack) return t / attack;
  final x = (t - attack) / (length - attack);
  return math.pow(1 - x, curve).toDouble();
}

/// A sine voice whose pitch (semitones over [baseHz]) follows [glide].
Float64List glideTone(
  double seconds,
  double baseHz,
  double Function(double t) glide, {
  double attack = 0.01,
  double curve = 2,
  List<double> harmonics = const [1],
  double vibratoHz = 0,
  double vibratoSemis = 0,
}) {
  final n = frames(seconds);
  final out = Float64List(n);
  var phase = 0.0;
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    final semis =
        glide(t) + vibratoSemis * math.sin(_twoPi * vibratoHz * t);
    final hz = baseHz * math.pow(2, semis / 12);
    phase += hz / sampleRate;
    var v = 0.0;
    for (var h = 0; h < harmonics.length; h++) {
      v += harmonics[h] * math.sin(_twoPi * phase * (h + 1));
    }
    out[i] = v * env(t, attack, seconds, curve: curve);
  }
  return out;
}

/// One-pole low-pass, in place; [circular] runs twice so a loop stays seamless.
void lowPass(Float64List x, double cutoffHz, {bool circular = false}) {
  final a = math.exp(-_twoPi * cutoffHz / sampleRate);
  var y = 0.0;
  for (var pass = 0; pass < (circular ? 2 : 1); pass++) {
    for (var i = 0; i < x.length; i++) {
      y = (1 - a) * x[i] + a * y;
      if (!circular || pass == 1) x[i] = y;
    }
  }
}

void highPass(Float64List x, double cutoffHz) {
  final copy = Float64List.fromList(x);
  lowPass(copy, cutoffHz);
  for (var i = 0; i < x.length; i++) {
    x[i] -= copy[i];
  }
}

/// Band-limited noise burst with a time-varying band (Hz at 0..1 of length).
Float64List noiseSweep(Noise rng, double seconds, double fromHz, double toHz,
    {double attack = 0.05, double curve = 2}) {
  final n = frames(seconds);
  final out = Float64List(n);
  var lp1 = 0.0, lp2 = 0.0;
  for (var i = 0; i < n; i++) {
    final t = i / n;
    final hz = fromHz * math.pow(toHz / fromHz, t);
    final a = math.exp(-_twoPi * hz / sampleRate);
    final a2 = math.exp(-_twoPi * hz * 0.5 / sampleRate);
    final w = rng.next();
    lp1 = (1 - a) * w + a * lp1;
    lp2 = (1 - a2) * w + a2 * lp2;
    out[i] = (lp1 - lp2) * 2.5 * env(i / sampleRate, attack, seconds, curve: curve);
  }
  return out;
}

/// A soft bell: inharmonic partials with exponential decay.
Float64List bell(double hz, double seconds, {double brightness = 0.5}) {
  final n = frames(seconds);
  final out = Float64List(n);
  const ratios = [1.0, 2.0, 2.76, 5.4];
  final amps = [1.0, 0.35 * brightness, 0.5 * brightness, 0.2 * brightness];
  final decays = [3.0, 5.0, 6.0, 10.0];
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    var v = 0.0;
    for (var k = 0; k < ratios.length; k++) {
      v += amps[k] * math.sin(_twoPi * hz * ratios[k] * t) *
          math.exp(-decays[k] * t);
    }
    out[i] = v * math.min(1, t / 0.003);
  }
  return out;
}

Float64List silence(double seconds) => Float64List(frames(seconds));

Float64List concat(List<Float64List> parts) {
  final out = Float64List(parts.fold(0, (n, p) => n + p.length));
  var at = 0;
  for (final p in parts) {
    out.setRange(at, at + p.length, p);
    at += p.length;
  }
  return out;
}

/// Places [parts] at [offsets] (seconds) in one buffer.
Float64List layered(double seconds, List<(double, Float64List)> parts) {
  final out = Float64List(frames(seconds));
  for (final (at, p) in parts) {
    final start = frames(at);
    for (var i = 0; i < p.length && start + i < out.length; i++) {
      out[start + i] += p[i];
    }
  }
  return out;
}

Stereo monoToStereo(Float64List m, {double gain = 1}) {
  final s = Stereo(m.length)..mix(m, 0, gain: gain);
  return s;
}
