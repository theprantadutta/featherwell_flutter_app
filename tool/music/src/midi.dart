import 'dart:io';
import 'dart:typed_data';

const int ticksPerBeat = 480;

final class Note {
  const Note(this.beat, this.beats, this.pitch, this.velocity);
  final double beat;
  final double beats;
  final int pitch;
  final int velocity;
}

/// One instrument part on one MIDI channel.
final class Part {
  Part({
    required this.channel,
    required this.program,
    this.volume = 100,
    this.reverb = 64,
    List<Note>? notes,
  }) : notes = notes ?? [];

  final int channel;
  final int program;
  final int volume;
  final int reverb;
  final List<Note> notes;

  void add(double beat, double beats, int pitch, int velocity) =>
      notes.add(Note(beat, beats, pitch, velocity));

  /// The same part repeated [times], [lengthBeats] apart.
  Part repeated(int times, double lengthBeats) => Part(
        channel: channel,
        program: program,
        volume: volume,
        reverb: reverb,
        notes: [
          for (var i = 0; i < times; i++)
            for (final n in notes)
              Note(n.beat + i * lengthBeats, n.beats, n.pitch, n.velocity),
        ],
      );
}

/// Writes an SMF type 1 file: a tempo track plus one track per part.
/// [endBeat] pads the song so renderers keep the reverb tail.
void writeMidi(String path, List<Part> parts,
    {required double bpm, required double endBeat}) {
  final tracks = <List<int>>[_tempoTrack(bpm, endBeat)];
  for (final p in parts) {
    tracks.add(_partTrack(p, endBeat));
  }
  final out = BytesBuilder()
    ..add('MThd'.codeUnits)
    ..add(_u32(6))
    ..add(_u16(1))
    ..add(_u16(tracks.length))
    ..add(_u16(ticksPerBeat));
  for (final t in tracks) {
    out
      ..add('MTrk'.codeUnits)
      ..add(_u32(t.length))
      ..add(t);
  }
  File(path).writeAsBytesSync(out.toBytes());
}

List<int> _tempoTrack(double bpm, double endBeat) {
  final usPerBeat = (60000000 / bpm).round();
  return [
    ..._varLen(0), 0xFF, 0x51, 0x03,
    (usPerBeat >> 16) & 0xFF, (usPerBeat >> 8) & 0xFF, usPerBeat & 0xFF,
    ..._varLen(0), 0xFF, 0x58, 0x04, 4, 2, 24, 8,
    ..._varLen(_ticks(endBeat)), 0xFF, 0x2F, 0x00,
  ];
}

List<int> _partTrack(Part p, double endBeat) {
  final events = <(int, int, List<int>)>[];
  final ch = p.channel & 0x0F;
  events
    ..add((0, 0, [0xC0 | ch, p.program]))
    ..add((0, 0, [0xB0 | ch, 7, p.volume]))
    ..add((0, 0, [0xB0 | ch, 91, p.reverb]))
    ..add((0, 0, [0xB0 | ch, 93, 0]));
  for (final n in p.notes) {
    final on = _ticks(n.beat);
    final off = _ticks(n.beat + n.beats);
    events
      ..add((on, 2, [0x90 | ch, n.pitch, n.velocity]))
      ..add((off, 1, [0x80 | ch, n.pitch, 0]));
  }
  events.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  final bytes = <int>[];
  var last = 0;
  for (final e in events) {
    bytes
      ..addAll(_varLen(e.$1 - last))
      ..addAll(e.$3);
    last = e.$1;
  }
  final end = _ticks(endBeat);
  bytes.addAll([..._varLen(end > last ? end - last : 0), 0xFF, 0x2F, 0x00]);
  return bytes;
}

int _ticks(double beats) => (beats * ticksPerBeat).round();

List<int> _varLen(int value) {
  final out = <int>[value & 0x7F];
  var v = value >> 7;
  while (v > 0) {
    out.insert(0, (v & 0x7F) | 0x80);
    v >>= 7;
  }
  return out;
}

List<int> _u32(int v) =>
    [(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF];
List<int> _u16(int v) => [(v >> 8) & 0xFF, v & 0xFF];
