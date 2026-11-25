// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'src/meadow.dart';
import 'src/midi.dart';
import 'src/render.dart';
import 'src/sounds.dart';
import 'src/synth.dart';
import 'src/wav.dart';

const _soundFontUrl =
    'https://raw.githubusercontent.com/mrbumpy409/GeneralUser-GS/684543d5e5efaef08d02be50dcda8d552478fa60/GeneralUser-GS.sf2';
const _soundFontSha =
    '9575028c7a1f589f5770fccc8cff2734566af40cd26ed836944e9a5152688cfe';

const _cache = 'tool/music/.cache';
const _meadowOut = 'assets/audio/meadow';
const _sfxOut = 'assets/audio/sfx';
const _targetLufs = -17.0;
const _maxTruePeak = -1.2;
const _ambienceLufs = -30.0;

/// Rebuilds every generated audio asset: dart run tool/music/build.dart
void main() {
  Directory(_cache).createSync(recursive: true);
  final soundFont = _ensureSoundFont();
  _buildMeadow(soundFont);
  _buildSfx();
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

void _buildMeadow(String soundFont) {
  Directory(_meadowOut).createSync(recursive: true);
  final loopFrames =
      (sampleRate * 60 / Meadow.bpm * Meadow.loopBeats).round();
  const tailBeats = 8.0;
  final loops = <String, String>{};

  void renderLoop(String name, List<Part> parts) {
    final mid = '$_cache/meadow_$name.mid';
    final raw = '$_cache/meadow_${name}_raw.wav';
    final cut = '$_cache/meadow_$name.wav';
    writeMidi(mid, [for (final p in parts) p.repeated(2, Meadow.loopBeats.toDouble())],
        bpm: Meadow.bpm, endBeat: 2 * Meadow.loopBeats + tailBeats);
    renderMidi(soundFont, mid, raw);
    trimSamples(raw, cut, loopFrames, 2 * loopFrames);
    loops[name] = cut;
  }

  print('Rendering Sunny Meadow (${Meadow.bars} bars @ ${Meadow.bpm} bpm, '
      '$loopFrames samples)...');
  renderLoop('bed', Meadow.bed());
  Meadow.stems.forEach((species, part) => renderLoop(species, [part()]));

  final music = [loops['bed']!, for (final s in Meadow.stems.keys) loops[s]!];
  final raw = measure(music);
  var gain = _targetLufs - raw.integrated;
  if (raw.truePeak + gain > _maxTruePeak) gain = _maxTruePeak - raw.truePeak;
  print('Full mix before gain: $raw; applying ${gain.toStringAsFixed(2)} dB');
  for (final entry in loops.entries) {
    encodeOgg(entry.value, '$_meadowOut/${entry.key}.ogg', gainDb: gain);
  }

  final amb = '$_cache/meadow_ambience.wav';
  writeWav(amb, ambience(loopFrames));
  final ambRaw = measure([amb]);
  encodeOgg(amb, '$_meadowOut/ambience.ogg',
      gainDb: _ambienceLufs - ambRaw.integrated);

  final stingMid = '$_cache/meadow_sting.mid';
  final stingRaw = '$_cache/meadow_sting_raw.wav';
  final stingCut = '$_cache/meadow_sting.wav';
  writeMidi(stingMid, Meadow.sting(), bpm: Meadow.bpm, endBeat: 12);
  renderMidi(soundFont, stingMid, stingRaw);
  trimSeconds(stingRaw, stingCut, 60 / Meadow.bpm * 5 + 2.6);
  final stingLoud = measure([stingCut]);
  var stingGain = (_targetLufs + 1) - stingLoud.integrated;
  if (stingLoud.truePeak + stingGain > _maxTruePeak) {
    stingGain = _maxTruePeak - stingLoud.truePeak;
  }
  encodeOgg(stingCut, '$_meadowOut/sting.ogg', gainDb: stingGain);

  final oggs = [for (final n in loops.keys) '$_meadowOut/$n.ogg'];
  for (final f in [...oggs, '$_meadowOut/ambience.ogg']) {
    final n = sampleCount(f);
    if (n != loopFrames) throw StateError('$f is $n samples, want $loopFrames');
  }
  print('Full mix after encode: ${measure(oggs)}');
  print('Ambience: ${measure(['$_meadowOut/ambience.ogg'])}');
  print('Sting: ${measure(['$_meadowOut/sting.ogg'])}');

  final manifest = {
    'contractVersion': 1,
    'biome': 'meadow',
    'key': Meadow.key,
    'scale': Meadow.scale,
    'bpm': Meadow.bpm,
    'beatsPerBar': Meadow.beatsPerBar,
    'barsPerLoop': Meadow.bars,
    'sampleRate': sampleRate,
    'loopSamples': loopFrames,
    'ambience': {'file': 'ambience.ogg', 'gainDb': 0},
    'bed': {'file': 'bed.ogg', 'gainDb': 0},
    'stems': {
      for (final s in Meadow.stems.keys) s: {'file': '$s.ogg', 'gainDb': 0},
    },
    'sting': {
      'file': 'sting.ogg',
      'offsetBeats': Meadow.stingOffsetBeats,
      'gainDb': 0,
    },
  };
  File('$_meadowOut/manifest.json')
      .writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(manifest)}\n');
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
