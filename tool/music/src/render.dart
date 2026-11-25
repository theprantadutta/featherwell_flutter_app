import 'dart:convert';
import 'dart:io';

final String fluidsynth = Platform.environment['FLUIDSYNTH'] ??
    r'C:\Users\pranta\tools\fluidsynth\fluidsynth-v2.6.3-win10-x64-cpp11\bin\fluidsynth.exe';
final String ffmpeg = Platform.environment['FFMPEG'] ?? 'ffmpeg';
final String ffprobe = Platform.environment['FFPROBE'] ?? 'ffprobe';

ProcessResult run(String exe, List<String> args) {
  final r = Process.runSync(exe, args, stdoutEncoding: utf8, stderrEncoding: utf8);
  if (r.exitCode != 0) {
    throw ProcessException(exe, args, '${r.stderr}', r.exitCode);
  }
  return r;
}

/// Renders [mid] to 48 kHz float WAV with FluidSynth's reverb on, chorus off.
void renderMidi(String soundFont, String mid, String wav) {
  run(fluidsynth, [
    '-ni', '-q', '-F', wav, '-T', 'wav', '-O', 'float', '-r', '48000',
    '-g', '0.5', '-R', '1', '-C', '0',
    '-o', 'synth.reverb.room-size=0.7',
    '-o', 'synth.reverb.damp=0.35',
    '-o', 'synth.reverb.width=0.9',
    '-o', 'synth.reverb.level=0.6',
    soundFont, mid,
  ]);
}

/// Keeps samples [start, end) so a loop's wrapped tail lands at its start.
void trimSamples(String input, String output, int start, int end) {
  run(ffmpeg, [
    '-y', '-v', 'error', '-i', input,
    '-af', 'atrim=start_sample=$start:end_sample=$end,asetpts=PTS-STARTPTS',
    '-c:a', 'pcm_f32le', output,
  ]);
}

/// Trims to [seconds] from the start (one-shots like the sting).
void trimSeconds(String input, String output, double seconds) {
  run(ffmpeg, [
    '-y', '-v', 'error', '-i', input, '-t', seconds.toStringAsFixed(4),
    '-af', 'afade=t=out:st=${(seconds - 0.4).toStringAsFixed(3)}:d=0.4',
    '-c:a', 'pcm_f32le', output,
  ]);
}

final class Loudness {
  const Loudness(this.integrated, this.truePeak);
  final double integrated;
  final double truePeak;
  @override
  String toString() =>
      '${integrated.toStringAsFixed(1)} LUFS, ${truePeak.toStringAsFixed(1)} dBTP';
}

/// EBU R128 integrated loudness and true peak of the sum of [inputs].
Loudness measure(List<String> inputs) {
  final args = <String>['-v', 'info', '-nostats'];
  for (final i in inputs) {
    args.addAll(['-i', i]);
  }
  final mix = inputs.length == 1
      ? '[0:a]ebur128=peak=true[out]'
      : '${[for (var i = 0; i < inputs.length; i++) '[$i:a]'].join()}'
          'amix=inputs=${inputs.length}:normalize=0:duration=longest,'
          'ebur128=peak=true[out]';
  args.addAll(['-filter_complex', mix, '-map', '[out]', '-f', 'null', '-']);
  final r = Process.runSync(ffmpeg, args, stderrEncoding: utf8);
  final text = r.stderr as String;
  final summary = text.substring(text.lastIndexOf('Summary:'));
  final i = RegExp(r'I:\s+(-?[\d.]+|-inf) LUFS').firstMatch(summary);
  final p = RegExp(r'Peak:\s+(-?[\d.]+|-inf) dBFS').firstMatch(summary);
  double parse(String? s) => s == null || s == '-inf' ? -99 : double.parse(s);
  return Loudness(parse(i?.group(1)), parse(p?.group(1)));
}

void encodeOgg(String wav, String ogg,
    {double gainDb = 0, int channels = 2, String bitrate = '96k'}) {
  run(ffmpeg, [
    '-y', '-v', 'error', '-i', wav,
    '-af', 'volume=${gainDb.toStringAsFixed(2)}dB',
    '-ar', '48000', '-ac', '$channels',
    '-c:a', 'libvorbis', '-b:a', bitrate, ogg,
  ]);
}

/// Decoded length in samples (exact for Ogg Vorbis).
int sampleCount(String file) {
  final r = Process.runSync(
      ffmpeg, ['-v', 'error', '-i', file, '-f', 'u8', '-ac', '1', '-'],
      stdoutEncoding: null);
  if (r.exitCode != 0) throw ProcessException(ffmpeg, [file], '${r.stderr}');
  return (r.stdout as List<int>).length;
}

/// SHA-256 via certutil/sha256sum, whichever exists.
String sha256(String path) {
  final r = Process.runSync('sha256sum', [path], stdoutEncoding: utf8);
  if (r.exitCode == 0) return (r.stdout as String).split(' ').first.trim();
  final c = run('certutil', ['-hashfile', path, 'SHA256']);
  return (c.stdout as String).split('\n')[1].trim().replaceAll(' ', '');
}
