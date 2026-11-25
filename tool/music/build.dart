// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'src/autumn.dart';
import 'src/blossom.dart';
import 'src/meadow.dart';
import 'src/midi.dart';
import 'src/render.dart';
import 'src/song.dart';
import 'src/sounds.dart';
import 'src/synth.dart';
import 'src/wav.dart';

const _soundFontUrl =
    'https://raw.githubusercontent.com/mrbumpy409/GeneralUser-GS/684543d5e5efaef08d02be50dcda8d552478fa60/GeneralUser-GS.sf2';
const _soundFontSha =
    '9575028c7a1f589f5770fccc8cff2734566af40cd26ed836944e9a5152688cfe';

const _cache = 'tool/music/.cache';
const _sfxOut = 'assets/audio/sfx';
const _targetLufs = -17.0;
const _maxTruePeak = -1.2;
const _ambienceLufs = -30.0;

const _songs = <BiomeSong>[Meadow(), Blossom(), Autumn()];

/// Rebuilds every generated audio asset: dart run tool/music/build.dart
/// Options: --biome meadow,blossom,autumn (default all) and --no-sfx.
void main(List<String> args) {
  final biomeArg = args.indexOf('--biome');
  final wanted = biomeArg >= 0 && biomeArg + 1 < args.length
      ? args[biomeArg + 1].split(',').toSet()
      : {for (final s in _songs) s.name};
  Directory(_cache).createSync(recursive: true);
  final soundFont = _ensureSoundFont();
  final sizes = <String, int>{};
  for (final song in _songs.where((s) => wanted.contains(s.name))) {
    sizes[song.name] = _buildBiome(song, soundFont);
  }
  if (!args.contains('--no-sfx')) _buildSfx();
  sizes.forEach((name, bytes) =>
      print('$name: ${(bytes / 1024 / 1024).toStringAsFixed(2)} MB'));
  print('Done.');
}

String _ensureSoundFont() {
  final path = '$_cache/GeneralUser-GS.sf2';
  if (!File(path).existsSync()) {
    print('Downloading GeneralUser GS...');
    run('curl', ['-sL', '-o', path, _soundFontUrl]);
  }
  final sha = sha256(path);
  if (sha != _soundFontSha) {
    throw StateError('SoundFont checksum mismatch: $sha');
  }
  return path;
}

/// Renders one biome's loops, sting and ambience; returns the bytes written.
int _buildBiome(BiomeSong song, String soundFont) {
  final out = 'assets/audio/${song.name}';
  final id = song.name;
  Directory(out).createSync(recursive: true);
  final loopFrames =
      (sampleRate * 60 / song.bpm * song.loopBeats).round();
  const tailBeats = 8.0;
  final loops = <String, String>{};

  void renderLoop(String name, List<Part> parts) {
    final mid = '$_cache/${id}_$name.mid';
    final raw = '$_cache/${id}_${name}_raw.wav';
    final cut = '$_cache/${id}_$name.wav';
    writeMidi(mid, [for (final p in parts) p.repeated(2, song.loopBeats.toDouble())],
        bpm: song.bpm, endBeat: 2 * song.loopBeats + tailBeats);
    renderMidi(soundFont, mid, raw);
    trimSamples(raw, cut, loopFrames, 2 * loopFrames);
    loops[name] = cut;
  }

  print('Rendering $id (${song.bars} bars @ ${song.bpm} bpm, '
      '$loopFrames samples)...');
  renderLoop('bed', song.bed());
  song.stems.forEach((species, part) => renderLoop(species, [part()]));

  final music = [loops['bed']!, for (final s in song.stems.keys) loops[s]!];
  final raw = measure(music);
  var gain = _targetLufs - raw.integrated;
  if (raw.truePeak + gain > _maxTruePeak) gain = _maxTruePeak - raw.truePeak;
  print('Full mix before gain: $raw; applying ${gain.toStringAsFixed(2)} dB');
  for (final entry in loops.entries) {
    encodeOgg(entry.value, '$out/${entry.key}.ogg', gainDb: gain);
  }

  final amb = '$_cache/${id}_ambience.wav';
  writeWav(amb, song.ambience(loopFrames));
  final ambRaw = measure([amb]);
  encodeOgg(amb, '$out/ambience.ogg',
      gainDb: _ambienceLufs - ambRaw.integrated);

  final stingMid = '$_cache/${id}_sting.mid';
  final stingRaw = '$_cache/${id}_sting_raw.wav';
  final stingCut = '$_cache/${id}_sting.wav';
  writeMidi(stingMid, song.sting(), bpm: song.bpm, endBeat: 12);
  renderMidi(soundFont, stingMid, stingRaw);
  trimSeconds(stingRaw, stingCut, 60 / song.bpm * 5 + 2.6);
  final stingLoud = measure([stingCut]);
  var stingGain = (_targetLufs + 1) - stingLoud.integrated;
  if (stingLoud.truePeak + stingGain > _maxTruePeak) {
    stingGain = _maxTruePeak - stingLoud.truePeak;
  }
  encodeOgg(stingCut, '$out/sting.ogg', gainDb: stingGain);

  final oggs = [for (final n in loops.keys) '$out/$n.ogg'];
  for (final f in [...oggs, '$out/ambience.ogg']) {
    final n = sampleCount(f);
    if (n != loopFrames) throw StateError('$f is $n samples, want $loopFrames');
  }
  print('Full mix after encode: ${measure(oggs)}');
  print('Ambience: ${measure(['$out/ambience.ogg'])}');
  print('Sting: ${measure(['$out/sting.ogg'])}');

  final manifest = {
    'contractVersion': 1,
    'biome': song.name,
    'key': song.key,
    'scale': song.scale,
    'bpm': song.bpm,
    'beatsPerBar': song.beatsPerBar,
    'barsPerLoop': song.bars,
    'sampleRate': sampleRate,
    'loopSamples': loopFrames,
    'ambience': {'file': 'ambience.ogg', 'gainDb': 0},
    'bed': {'file': 'bed.ogg', 'gainDb': 0},
    'stems': {
      for (final s in song.stems.keys) s: {'file': '$s.ogg', 'gainDb': 0},
    },
    'sting': {
      'file': 'sting.ogg',
      'offsetBeats': song.stingOffsetBeats,
      'gainDb': 0,
    },
  };
  File('$out/manifest.json')
      .writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(manifest)}\n');
  var bytes = 0;
  for (final f in Directory(out).listSync().whereType<File>()) {
    if (f.path.endsWith('.ogg')) bytes += f.lengthSync();
  }
  return bytes;
}

void _buildSfx() {
  Directory(_sfxOut).createSync(recursive: true);
  final chirpFiles = <String, String>{};
  chirps().forEach((species, mono) {
    final file = 'chirp_$species.ogg';
    _writeOneShot(mono, '$_sfxOut/$file', peak: 0.5);
    chirpFiles[species] = file;
  });
  const peaks = {
    'invalid': 0.35, 'flyoff_whoosh': 0.4, 'yawn': 0.4, 'flap': 0.4,
    'ui_click': 0.4, 'tap': 0.4, 'feather_tick': 0.3, 'star': 0.5,
  };
  final sfxFiles = <String, String>{};
  sfx().forEach((name, mono) {
    final file = '$name.ogg';
    _writeOneShot(mono, '$_sfxOut/$file', peak: peaks[name] ?? 0.45);
    sfxFiles[name] = file;
  });
  final manifest = {
    'contractVersion': 1,
    'chirpRootMidi': chirpRootMidi,
    'maxShiftSemitones': 7,
    'chirps': chirpFiles,
    'sfx': sfxFiles,
  };
  File('$_sfxOut/manifest.json')
      .writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(manifest)}\n');
}

/// Normalizes a mono one-shot to [peak], adds a 5 ms tail fade, writes mono Ogg.
void _writeOneShot(Float64List mono, String ogg, {required double peak}) {
  var max = 0.0;
  for (final v in mono) {
    max = math.max(max, v.abs());
  }
  final g = max == 0 ? 1.0 : peak / max;
  final fade = frames(0.005);
  for (var i = 0; i < mono.length; i++) {
    final tail = mono.length - i;
    mono[i] *= g * (tail < fade ? tail / fade : 1);
  }
  final wav = '$_cache/${ogg.split('/').last.replaceAll('.ogg', '.wav')}';
  writeWav(wav, monoToStereo(mono));
  encodeOgg(wav, ogg, channels: 1, bitrate: '64k');
}
