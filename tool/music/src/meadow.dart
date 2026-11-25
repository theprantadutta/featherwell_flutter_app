import 'midi.dart';
import 'song.dart';
import 'sounds.dart';
import 'wav.dart';

/// Sunny Meadow: F major, 100 bpm, 4/4, 16 bars. Every stem stays on chord
/// tones or the F pentatonic so any combination of stems sounds right.
final class Meadow extends BiomeSong {
  const Meadow();

  @override
  String get name => 'meadow';
  @override
  double get bpm => 100.0;
  @override
  int get bars => 16;
  @override
  String get key => 'F major';
  @override
  List<int> get scale => const [65, 67, 69, 72, 74];

  @override
  Stereo ambience(int loopFrames) => forestAmbience(loopFrames);

  /// Root (MIDI, octave 3) and triad tones per bar.
  static const _chords = [
    'F', 'Dm', 'Bb', 'C', 'F', 'Am', 'Bb', 'C',
    'Dm', 'Bb', 'F', 'C', 'Bb', 'C', 'F', 'C',
  ];
  static const _tones = {
    'F': [53, 57, 60],
    'Dm': [50, 53, 57],
    'Bb': [46, 50, 53],
    'C': [48, 52, 55],
    'Am': [45, 48, 52],
  };

  List<int> _chord(int bar) => _tones[_chords[bar]]!;

  @override
  List<Part> bed() {
    final pad = Part(channel: 0, program: 89, volume: 92, reverb: 90);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      pad
        ..add(b, 4, c[0] - 12, 44)
        ..add(b, 4, c[0] + 12, 40)
        ..add(b, 4, c[1] + 12, 38)
        ..add(b, 4, c[2] + 12, 36);
    }
    final shaker = Part(channel: 9, program: 0, volume: 70, reverb: 40);
    for (var beat = 0.0; beat < loopBeats; beat += 0.5) {
      shaker.add(beat, 0.25, 82, beat % 1 == 0 ? 34 : 22);
    }
    return [pad, shaker];
  }

  Part robin() {
    final p = Part(channel: 1, program: 73, volume: 78, reverb: 70);
    const melody = <(double, double, int)>[
      (0, 1, 84), (1, .5, 81), (1.5, .5, 79), (2, 2, 77),
      (5, 1, 81), (6, 1, 77), (7, 1, 74),
      (8, 1.5, 74), (9.5, .5, 77), (10, 2, 79),
      (12, 1, 79), (13, 1, 81), (14, 1, 84), (15, 1, 79),
      (16, 1, 84), (17, .5, 86), (17.5, .5, 84), (18, 2, 81),
      (20, 1, 81), (21, 1, 84), (22, 1.5, 81), (23.5, .5, 79),
      (24, 2, 77), (26, 1, 79), (27, 1, 77),
      (28, 3, 79),
      (32, 1, 86), (33, 1, 84), (34, 1, 81), (35, 1, 77),
      (36, 2, 79), (38, 1, 77), (39, 1, 74),
      (40, 1, 72), (41, 1, 77), (42, 2, 81),
      (44, 1, 79), (45, .5, 81), (45.5, .5, 79), (46, 2, 72),
      (48, 1, 74), (49, 1, 77), (50, 1, 79), (51, 1, 81),
      (52, 2, 84), (54, 2, 79),
      (56, 1, 81), (57, 1, 79), (58, 2, 77),
      (60, 2, 79),
    ];
    for (final (beat, len, pitch) in melody) {
      p.add(beat, len * 0.95, pitch, 74);
    }
    return p;
  }

  Part bluebird() {
    final p = Part(channel: 2, program: 46, volume: 92, reverb: 80);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final up = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24];
      final pattern = [...up, up[2], up[1], up[0], up[1]];
      for (var i = 0; i < 8; i++) {
        p.add(bar * 4 + i * 0.5, 1.2, pattern[i], i == 0 ? 62 : 50);
      }
    }
    return p;
  }

  Part finch() {
    final p = Part(channel: 3, program: 9, volume: 124, reverb: 95);
    const tops = {
      'F': [93, 96], 'Dm': [98, 93], 'Bb': [98, 89],
      'C': [91, 96], 'Am': [93, 96],
    };
    for (var bar = 0; bar < bars; bar++) {
      final t = tops[_chords[bar]]!;
      final b = bar * 4.0;
      p
        ..add(b + 0.5, 0.5, t[1], 70)
        ..add(b + 1.5, 0.5, t[0], 86)
        ..add(b + 3.5, 0.5, t[1], 80);
      if (bar.isOdd) p.add(b + 2.75, 0.25, t[1], 70);
    }
    return p;
  }

  Part parakeet() {
    final p = Part(channel: 4, program: 12, volume: 114, reverb: 60);
    const hits = <(double, int, int)>[
      (0, 0, 64), (0.75, 2, 50), (1.5, 3, 56), (2.5, 2, 50), (3, 1, 54), (3.5, 2, 48),
    ];
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final tones = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24];
      for (final (beat, idx, vel) in hits) {
        p.add(bar * 4 + beat, 0.4, tones[idx], vel);
      }
    }
    return p;
  }

  Part cardinal() {
    final p = Part(channel: 5, program: 45, volume: 110, reverb: 60);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      final root = c[0] - 12 < 36 ? c[0] : c[0] - 12;
      p
        ..add(b, 0.6, root, 82)
        ..add(b + 2, 0.6, root + 7, 70)
        ..add(b + 3.5, 0.4, root + 12, 58);
    }
    return p;
  }

  Part owl() {
    final p = Part(channel: 6, program: 71, volume: 104, reverb: 80);
    const counter = {
      'F': [69, 72], 'Dm': [65, 69], 'Bb': [62, 65],
      'C': [67, 72], 'Am': [72, 69],
    };
    for (var bar = 0; bar < bars; bar++) {
      final n = counter[_chords[bar]]!;
      final b = bar * 4.0;
      p
        ..add(b, 2.9, n[0], 56)
        ..add(b + 3, 0.95, n[1], 48);
    }
    return p;
  }

  /// One beat of pickup, then a resolving F major flourish.

  @override
  List<Part> sting() {
    final flute = Part(channel: 1, program: 73, volume: 100, reverb: 80)
      ..add(0, 0.45, 84, 80)
      ..add(0.5, 0.45, 86, 84)
      ..add(1, 3, 89, 92);
    final harp = Part(channel: 2, program: 46, volume: 96, reverb: 90);
    const arp = [53, 57, 60, 65, 69, 72, 77, 81];
    for (var i = 0; i < arp.length; i++) {
      harp.add(1 + i * 0.125, 2.5, arp[i], 70);
    }
    final glock = Part(channel: 3, program: 9, volume: 90, reverb: 90)
      ..add(1, 1.5, 93, 64)
      ..add(1.5, 1.5, 96, 60)
      ..add(2, 2, 101, 56);
    final pad = Part(channel: 0, program: 89, volume: 92, reverb: 95)
      ..add(1, 4, 41, 56)
      ..add(1, 4, 65, 52)
      ..add(1, 4, 69, 50)
      ..add(1, 4, 72, 48);
    final pizz = Part(channel: 5, program: 45, volume: 100, reverb: 70)
      ..add(1, 0.8, 41, 90)
      ..add(1, 0.8, 53, 80);
    return [flute, harp, glock, pad, pizz];
  }

  @override
  Map<String, Part Function()> get stems => {
        'robin': robin,
        'bluebird': bluebird,
        'finch': finch,
        'parakeet': parakeet,
        'cardinal': cardinal,
        'owl': owl,
      };
}
