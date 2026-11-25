import 'midi.dart';
import 'song.dart';
import 'sounds.dart';
import 'wav.dart';

/// Blossom Grove: D major, 92 bpm, 4/4, 16 bars. Airy and spring-like; every
/// stem stays on chord tones or the D pentatonic so any combination works.
final class Blossom extends BiomeSong {
  const Blossom();

  @override
  String get name => 'blossom';
  @override
  double get bpm => 92.0;
  @override
  int get bars => 16;
  @override
  String get key => 'D major';
  @override
  List<int> get scale => const [62, 64, 66, 69, 71];

  static const _chords = [
    'D', 'G', 'Bm', 'A', 'G', 'D', 'Em', 'A',
    'Bm', 'G', 'D', 'A', 'Em', 'G', 'A', 'A',
  ];
  static const _tones = {
    'D': [50, 54, 57],
    'G': [43, 47, 50],
    'Bm': [47, 50, 54],
    'A': [45, 49, 52],
    'Em': [52, 55, 59],
  };

  List<int> _chord(int bar) => _tones[_chords[bar]]!;

  @override
  Stereo ambience(int loopFrames) => blossomAmbience(loopFrames, scale);

  @override
  List<Part> bed() {
    final pad = Part(channel: 0, program: 88, volume: 84, reverb: 110);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      pad
        ..add(b, 4, c[0] + 12, 40)
        ..add(b, 4, c[1] + 12, 34)
        ..add(b, 4, c[2] + 12, 34)
        ..add(b, 4, c[1] + 24, 26);
    }
    final triangle = Part(channel: 9, program: 0, volume: 64, reverb: 70);
    for (var beat = 1.0; beat < loopBeats; beat += 2) {
      triangle.add(beat, 0.25, 80, 22);
    }
    return [pad, triangle];
  }

  Part robin() {
    final p = Part(channel: 1, program: 73, volume: 76, reverb: 90);
    const melody = <(double, double, int)>[
      (0, 2, 78), (2, 1, 81), (3, 1, 83),
      (4, 3, 83), (7, 1, 81),
      (8, 1, 78), (9, 1, 81), (10, 2, 86),
      (12, 3, 81), (15, 1, 76),
      (16, 2, 74), (18, 1, 76), (19, 1, 78),
      (20, 3, 81),
      (24, 1, 83), (25, 1, 81), (26, 2, 76),
      (28, 4, 76),
      (32, 1, 86), (33, 1, 83), (34, 2, 78),
      (36, 2, 83), (38, 1, 81), (39, 1, 78),
      (40, 2, 74), (42, 1, 78), (43, 1, 81),
      (44, 3, 76), (47, 1, 78),
      (48, 2, 79), (50, 2, 83),
      (52, 1, 86), (53, 1, 83), (54, 2, 81),
      (56, 2, 81), (58, 2, 76),
      (60, 3, 76), (63, 1, 78),
    ];
    for (final (beat, len, pitch) in melody) {
      p.add(beat, len * 0.92, pitch, 70);
    }
    return p;
  }

  Part bluebird() {
    final p = Part(channel: 2, program: 46, volume: 90, reverb: 95);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      final cascade = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24];
      for (var i = 0; i < 4; i++) {
        p.add(b + i * 0.25, 1.8, cascade[i], 54 - i * 3);
      }
      p
        ..add(b + 2, 1.5, c[2] + 24, 46)
        ..add(b + 3, 1, c[1] + 24, 40);
    }
    return p;
  }

  Part finch() {
    final p = Part(channel: 3, program: 9, volume: 122, reverb: 100);
    const tops = {
      'D': [93, 90], 'G': [91, 95], 'Bm': [90, 95],
      'A': [93, 88], 'Em': [91, 95],
    };
    for (var bar = 0; bar < bars; bar++) {
      final t = tops[_chords[bar]]!;
      final b = bar * 4.0;
      p
        ..add(b + 0.5, 0.5, t[0], 82)
        ..add(b + 2.5, 0.5, t[1], 78);
      if (bar.isEven) p.add(b + 3.75, 0.25, t[0], 68);
    }
    return p;
  }

  Part parakeet() {
    final p = Part(channel: 4, program: 12, volume: 112, reverb: 70);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      p
        ..add(b, 0.4, c[0] + 24, 72)
        ..add(b + 1.5, 0.4, c[1] + 24, 62)
        ..add(b + 3, 0.4, c[2] + 24, 66)
        ..add(b + 3.5, 0.3, c[0] + 36, 50);
    }
    return p;
  }

  Part cardinal() {
    final p = Part(channel: 5, program: 45, volume: 92, reverb: 75);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      final root = c[0] > 47 ? c[0] - 12 : c[0];
      p
        ..add(b, 0.6, root, 78)
        ..add(b + 1, 0.5, root + 12, 48)
        ..add(b + 2, 0.6, root + 7, 64)
        ..add(b + 3, 0.5, c[1], 50);
    }
    return p;
  }

  Part owl() {
    final p = Part(channel: 6, program: 71, volume: 80, reverb: 95);
    const counter = {
      'D': [66, 69], 'G': [67, 71], 'Bm': [66, 71],
      'A': [64, 69], 'Em': [67, 64],
    };
    for (var bar = 0; bar < bars; bar++) {
      final n = counter[_chords[bar]]!;
      final b = bar * 4.0;
      p
        ..add(b, 1.95, n[0], 52)
        ..add(b + 2, 1.95, n[1], 46);
    }
    return p;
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

  /// One beat of pickup, then a resolving D major bloom.
  @override
  List<Part> sting() {
    final flute = Part(channel: 1, program: 73, volume: 100, reverb: 95)
      ..add(0, 0.45, 81, 78)
      ..add(0.5, 0.45, 83, 82)
      ..add(1, 3, 86, 90);
    final harp = Part(channel: 2, program: 46, volume: 96, reverb: 100);
    const arp = [50, 54, 57, 62, 66, 69, 74, 78];
    for (var i = 0; i < arp.length; i++) {
      harp.add(1 + i * 0.125, 2.5, arp[i], 68);
    }
    final glock = Part(channel: 3, program: 9, volume: 88, reverb: 100)
      ..add(1, 1.5, 90, 60)
      ..add(1.5, 1.5, 93, 56)
      ..add(2, 2, 98, 52);
    final pad = Part(channel: 0, program: 88, volume: 90, reverb: 110)
      ..add(1, 4, 50, 52)
      ..add(1, 4, 62, 48)
      ..add(1, 4, 66, 46)
      ..add(1, 4, 69, 44);
    final pizz = Part(channel: 5, program: 45, volume: 100, reverb: 80)
      ..add(1, 0.8, 38, 86)
      ..add(1, 0.8, 50, 76);
    return [flute, harp, glock, pad, pizz];
  }
}
