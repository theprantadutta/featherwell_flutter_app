import 'midi.dart';
import 'song.dart';
import 'sounds.dart';
import 'wav.dart';

/// Autumn Woods: Eb major, 84 bpm, 4/4 with a gentle swing (off-beats at
/// 2/3), 12 bars. Warm and cozy; every stem stays on chord tones or the Eb
/// pentatonic so any combination works.
final class Autumn extends BiomeSong {
  const Autumn();

  @override
  String get name => 'autumn';
  @override
  double get bpm => 84.0;
  @override
  int get bars => 12;
  @override
  String get key => 'Eb major';
  @override
  List<int> get scale => const [63, 65, 67, 70, 72];

  static const _chords = [
    'Eb', 'Cm', 'Ab', 'Bb', 'Gm', 'Cm', 'Fm', 'Bb', 'Ab', 'Eb', 'Fm', 'Bb',
  ];
  static const _tones = {
    'Eb': [51, 55, 58],
    'Cm': [48, 51, 55],
    'Ab': [44, 48, 51],
    'Bb': [46, 50, 53],
    'Gm': [43, 46, 50],
    'Fm': [41, 44, 48],
  };

  /// Swung off-beat inside a beat.
  static const _swing = 0.66;

  List<int> _chord(int bar) => _tones[_chords[bar]]!;

  @override
  Stereo ambience(int loopFrames) => autumnAmbience(loopFrames);

  @override
  List<Part> bed() {
    final pad = Part(channel: 0, program: 89, volume: 86, reverb: 95);
    final strings = Part(channel: 7, program: 49, volume: 70, reverb: 90);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      pad
        ..add(b, 4, c[0], 42)
        ..add(b, 4, c[1] + 12, 36)
        ..add(b, 4, c[2] + 12, 34);
      strings
        ..add(b, 4, c[0] - 12, 40)
        ..add(b, 4, c[2], 32);
    }
    final shaker = Part(channel: 9, program: 0, volume: 62, reverb: 50);
    for (var beat = 0; beat < loopBeats; beat++) {
      shaker
        ..add(beat.toDouble(), 0.2, 70, 26)
        ..add(beat + _swing, 0.2, 70, 18);
    }
    return [pad, strings, shaker];
  }

  Part robin() {
    final p = Part(channel: 1, program: 73, volume: 76, reverb: 80);
    const melody = <(double, double, int)>[
      (0, 1.5, 79), (1.66, 0.34, 82), (2, 1, 82), (3, 1, 79),
      (4, 2, 84), (6, 0.66, 82), (6.66, 1.34, 79),
      (8, 1, 84), (9, 1, 87), (10, 2, 84),
      (12, 3, 82), (15, 0.66, 77), (15.66, 0.34, 79),
      (16, 2, 79), (18, 1, 82), (19, 1, 77),
      (20, 3, 79), (23, 1, 75),
      (24, 2, 77), (26, 2, 84),
      (28, 2, 82), (30, 2, 77),
      (32, 1.5, 84), (33.66, 0.34, 82), (34, 2, 79),
      (36, 1, 79), (37, 1, 82), (38, 2, 87),
      (40, 2, 84), (42, 2, 77),
      (44, 3, 82), (47, 1, 77),
    ];
    for (final (beat, len, pitch) in melody) {
      p.add(beat, len * 0.93, pitch, 70);
    }
    return p;
  }

  Part bluebird() {
    final p = Part(channel: 2, program: 46, volume: 88, reverb: 85);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      final roll = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24];
      for (var i = 0; i < roll.length; i++) {
        p.add(b + i * 0.07, 2.4, roll[i], 52 - i * 2);
      }
      p
        ..add(b + 2 + _swing, 1, c[2] + 12, 40)
        ..add(b + 3, 1, c[1] + 12, 42);
    }
    return p;
  }

  Part finch() {
    final p = Part(channel: 3, program: 9, volume: 122, reverb: 95);
    const leaves = {
      'Eb': [94, 91], 'Cm': [91, 87], 'Ab': [92, 87], 'Bb': [94, 89],
      'Gm': [91, 86], 'Fm': [92, 89],
    };
    for (var bar = 0; bar < bars; bar++) {
      final t = leaves[_chords[bar]]!;
      final b = bar * 4.0;
      p
        ..add(b + 3 + _swing, 0.3, t[0], 80)
        ..add(b + 4, 0.6, t[1], 74);
      if (bar % 3 == 1) p.add(b + 1 + _swing, 0.3, t[0], 70);
    }
    return Part(
      channel: p.channel,
      program: p.program,
      volume: p.volume,
      reverb: p.reverb,
      notes: [
        for (final n in p.notes)
          Note(n.beat % loopBeats, n.beats, n.pitch, n.velocity),
      ],
    );
  }

  Part parakeet() {
    final p = Part(channel: 4, program: 12, volume: 112, reverb: 60);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      p
        ..add(b, 0.4, c[0] + 24, 70)
        ..add(b + _swing, 0.3, c[2] + 12, 54)
        ..add(b + 1 + _swing, 0.3, c[1] + 24, 60)
        ..add(b + 2, 0.4, c[0] + 24, 64)
        ..add(b + 3, 0.4, c[2] + 12, 60)
        ..add(b + 3 + _swing, 0.3, c[1] + 24, 50);
    }
    return p;
  }

  Part cardinal() {
    final p = Part(channel: 5, program: 45, volume: 92, reverb: 65);
    for (var bar = 0; bar < bars; bar++) {
      final c = _chord(bar);
      final b = bar * 4.0;
      final root = c[0] > 46 ? c[0] - 12 : c[0];
      p
        ..add(b, 0.7, root, 80)
        ..add(b + 2, 0.6, root + 7, 64)
        ..add(b + 3 + _swing, 0.4, root + 12, 48);
    }
    return p;
  }

  Part owl() {
    final p = Part(channel: 6, program: 71, volume: 80, reverb: 85);
    const counter = {
      'Eb': [67, 70], 'Cm': [67, 63], 'Ab': [63, 68], 'Bb': [65, 70],
      'Gm': [62, 67], 'Fm': [65, 68],
    };
    for (var bar = 0; bar < bars; bar++) {
      final n = counter[_chords[bar]]!;
      final b = bar * 4.0;
      p
        ..add(b, 2.9, n[0], 54)
        ..add(b + 3, 0.95, n[1], 46);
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

  /// One swung beat of pickup, then a warm Eb major resolution.
  @override
  List<Part> sting() {
    final flute = Part(channel: 1, program: 73, volume: 100, reverb: 85)
      ..add(0, 0.6, 82, 78)
      ..add(_swing, 0.3, 84, 82)
      ..add(1, 3, 87, 90);
    final harp = Part(channel: 2, program: 46, volume: 96, reverb: 90);
    const arp = [51, 55, 58, 63, 67, 70, 75, 79];
    for (var i = 0; i < arp.length; i++) {
      harp.add(1 + i * 0.14, 2.5, arp[i], 66);
    }
    final glock = Part(channel: 3, program: 9, volume: 86, reverb: 95)
      ..add(1, 1.5, 91, 58)
      ..add(1.66, 1.5, 94, 54)
      ..add(2.33, 2, 99, 50);
    final pad = Part(channel: 0, program: 89, volume: 90, reverb: 100)
      ..add(1, 4, 39, 54)
      ..add(1, 4, 63, 48)
      ..add(1, 4, 67, 46)
      ..add(1, 4, 70, 44);
    final pizz = Part(channel: 5, program: 45, volume: 100, reverb: 75)
      ..add(1, 0.8, 39, 86)
      ..add(1, 0.8, 51, 76);
    return [flute, harp, glock, pad, pizz];
  }
}
