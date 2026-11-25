import 'dart:convert';
import 'dart:io';

import 'package:featherwell_flutter_app/services/audio/audio_manifest.dart';
import 'package:featherwell_flutter_app/services/audio/music_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('bar math', () {
    test('next bar boundary', () {
      expect(secondsToNextBar(0.5, 2.4), closeTo(1.9, 1e-9));
      expect(secondsToNextBar(2.4, 2.4), closeTo(2.4, 1e-9));
      expect(secondsToNextBar(0, 2.4), closeTo(2.4, 1e-9));
      expect(secondsToNextBar(5.0, 2.4), closeTo(2.2, 1e-9));
    });

    test('pickup lands its downbeat on the next bar line', () {
      expect(secondsToPickup(0.5, 2.4, 0.6, 1), closeTo(1.3, 1e-9));
      expect(secondsToPickup(2.0, 2.4, 0.6, 1), closeTo(2.2, 1e-9));
    });
  });

  test('pitch ratio', () {
    expect(pitchRatio(12), closeTo(2, 1e-12));
    expect(pitchRatio(-12), closeTo(0.5, 1e-12));
    expect(pitchRatio(0), 1);
  });

  test('chirp shifts stay in the pentatonic and within ±7', () {
    final shifts = chirpShifts([65, 67, 69, 72, 74], 77, 7);
    expect(shifts, [-5, -3, 0, 2, 4, 7]);
    expect(shifts.every((s) => s.abs() <= 7), isTrue);
  });

  test('generated manifests follow the contract', () {
    final meadow = BiomeManifest.fromJson(jsonDecode(
            File('assets/audio/meadow/manifest.json').readAsStringSync())
        as Map<String, dynamic>);
    expect(meadow.loopSamples, 1843200);
    expect(meadow.stems.keys, stemSpecies);
    expect(meadow.stingOffsetBeats, 1);
    expect(meadow.barSeconds, closeTo(2.4, 1e-9));
    for (final f in [meadow.ambience, meadow.bed, ...meadow.stems.values, meadow.sting]) {
      expect(File('assets/audio/meadow/${f.file}').existsSync(), isTrue, reason: f.file);
    }

    final sfx = SfxManifest.fromJson(jsonDecode(
            File('assets/audio/sfx/manifest.json').readAsStringSync())
        as Map<String, dynamic>);
    expect(sfx.chirps.keys, containsAll(stemSpecies));
    expect(sfx.sfx.keys, containsAll([
      'flap', 'tap', 'egg_crack', 'hatch_peep', 'yawn', 'wake_stretch',
      'ui_click', 'star', 'feather_tick', 'invalid', 'flyoff_whoosh',
    ]));
    for (final f in [...sfx.chirps.values, ...sfx.sfx.values]) {
      expect(File('assets/audio/sfx/$f').existsSync(), isTrue, reason: f);
    }
  });

  test('rejects an unknown contract version', () {
    expect(() => SfxManifest.fromJson({'contractVersion': 2}),
        throwsFormatException);
  });
}
