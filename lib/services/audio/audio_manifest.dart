import 'dart:math' as math;

const supportedContractVersion = 1;

/// Species stem order used everywhere in audio (matches the engine's Species names).
const stemSpecies = ['robin', 'bluebird', 'finch', 'parakeet', 'cardinal', 'owl'];

final class AudioFileRef {
  const AudioFileRef(this.file, {this.gainDb = 0});
  final String file;
  final double gainDb;

  double get gain => dbToGain(gainDb);

  factory AudioFileRef.fromJson(Map<String, dynamic> json) => AudioFileRef(
        json['file'] as String,
        gainDb: (json['gainDb'] as num? ?? 0).toDouble(),
      );
}

/// `assets/audio/<biome>/manifest.json` (docs/audio-contract.md).
final class BiomeManifest {
  const BiomeManifest({
    required this.biome,
    required this.key,
    required this.scale,
    required this.bpm,
    required this.beatsPerBar,
    required this.barsPerLoop,
    required this.sampleRate,
    required this.loopSamples,
    required this.ambience,
    required this.bed,
    required this.stems,
    required this.sting,
    required this.stingOffsetBeats,
  });

  final String biome;
  final String key;
  final List<int> scale;
  final double bpm;
  final int beatsPerBar;
  final int barsPerLoop;
  final int sampleRate;
  final int loopSamples;
  final AudioFileRef ambience;
  final AudioFileRef bed;
  final Map<String, AudioFileRef> stems;
  final AudioFileRef sting;
  final int stingOffsetBeats;

  double get beatSeconds => 60 / bpm;
  double get barSeconds => beatSeconds * beatsPerBar;
  double get loopSeconds => loopSamples / sampleRate;

  factory BiomeManifest.fromJson(Map<String, dynamic> json) {
    final version = json['contractVersion'] as int?;
    if (version != supportedContractVersion) {
      throw FormatException('Unsupported audio contractVersion $version');
    }
    final stemsJson = json['stems'] as Map<String, dynamic>;
    final stems = {
      for (final s in stemSpecies)
        s: AudioFileRef.fromJson(stemsJson[s] as Map<String, dynamic>),
    };
    final stingJson = json['sting'] as Map<String, dynamic>;
    final m = BiomeManifest(
      biome: json['biome'] as String,
      key: json['key'] as String,
      scale: [for (final n in json['scale'] as List) (n as num).toInt()],
      bpm: (json['bpm'] as num).toDouble(),
      beatsPerBar: json['beatsPerBar'] as int,
      barsPerLoop: json['barsPerLoop'] as int,
      sampleRate: json['sampleRate'] as int,
      loopSamples: json['loopSamples'] as int,
      ambience: AudioFileRef.fromJson(json['ambience'] as Map<String, dynamic>),
      bed: AudioFileRef.fromJson(json['bed'] as Map<String, dynamic>),
      stems: stems,
      sting: AudioFileRef.fromJson(stingJson),
      stingOffsetBeats: stingJson['offsetBeats'] as int? ?? 0,
    );
    final expected =
        (m.sampleRate * 60 / m.bpm * m.beatsPerBar * m.barsPerLoop).round();
    if (expected != m.loopSamples) {
      throw FormatException('loopSamples ${m.loopSamples} != $expected');
    }
    return m;
  }
}

/// `assets/audio/sfx/manifest.json`.
final class SfxManifest {
  const SfxManifest({
    required this.chirpRootMidi,
    required this.maxShiftSemitones,
    required this.chirps,
    required this.sfx,
  });

  final int chirpRootMidi;
  final int maxShiftSemitones;
  final Map<String, String> chirps;
  final Map<String, String> sfx;

  factory SfxManifest.fromJson(Map<String, dynamic> json) {
    final version = json['contractVersion'] as int?;
    if (version != supportedContractVersion) {
      throw FormatException('Unsupported audio contractVersion $version');
    }
    return SfxManifest(
      chirpRootMidi: json['chirpRootMidi'] as int,
      maxShiftSemitones: json['maxShiftSemitones'] as int? ?? 7,
      chirps: (json['chirps'] as Map<String, dynamic>).cast<String, String>(),
      sfx: (json['sfx'] as Map<String, dynamic>).cast<String, String>(),
    );
  }
}

double dbToGain(double db) => math.pow(10, db / 20).toDouble();
