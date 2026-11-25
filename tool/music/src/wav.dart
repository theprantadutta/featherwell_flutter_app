import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int sampleRate = 48000;

/// A stereo float buffer.
final class Stereo {
  Stereo(int frames)
      : left = Float64List(frames),
        right = Float64List(frames);

  final Float64List left;
  final Float64List right;
  int get frames => left.length;

  /// Adds mono [src] at [at] with [gain] and [pan] (-1..1); wraps if [circular].
  void mix(Float64List src, int at,
      {double gain = 1, double pan = 0, bool circular = false}) {
    final angle = (pan + 1) * math.pi / 4;
    final gl = math.cos(angle) * gain;
    final gr = math.sin(angle) * gain;
    for (var i = 0; i < src.length; i++) {
      var j = at + i;
      if (circular) {
        j %= frames;
      } else if (j >= frames) {
        break;
      }
      left[j] += src[i] * gl;
      right[j] += src[i] * gr;
    }
  }
}

/// Writes 32-bit float stereo WAV.
void writeWav(String path, Stereo s) {
  final n = s.frames;
  final data = ByteData(n * 8);
  for (var i = 0; i < n; i++) {
    data.setFloat32(i * 8, s.left[i], Endian.little);
    data.setFloat32(i * 8 + 4, s.right[i], Endian.little);
  }
  final header = ByteData(44)
    ..setUint32(0, 0x46464952, Endian.little)
    ..setUint32(4, 36 + n * 8, Endian.little)
    ..setUint32(8, 0x45564157, Endian.little)
    ..setUint32(12, 0x20746d66, Endian.little)
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 3, Endian.little)
    ..setUint16(22, 2, Endian.little)
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 8, Endian.little)
    ..setUint16(32, 8, Endian.little)
    ..setUint16(34, 32, Endian.little)
    ..setUint32(36, 0x61746164, Endian.little)
    ..setUint32(40, n * 8, Endian.little);
  File(path).writeAsBytesSync((BytesBuilder(copy: false)
        ..add(header.buffer.asUint8List())
        ..add(data.buffer.asUint8List()))
      .takeBytes());
}
