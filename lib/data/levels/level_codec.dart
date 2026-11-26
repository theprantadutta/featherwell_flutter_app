import 'dart:typed_data';

import '../../engine/model/board.dart';
import '../../engine/model/branch.dart';
import '../../engine/model/level.dart';
import '../../engine/model/piece.dart';
import '../../engine/model/species.dart';

enum LevelSetKind { campaign, daily }

/// A bundled set of levels with the version progress rows are stored against.
final class LevelSet {
  LevelSet({
    this.formatVersion = currentFormatVersion,
    required this.levelSetVersion,
    required this.kind,
    required this.seed,
    required this.levels,
  });

  static const currentFormatVersion = 1;

  final int formatVersion;
  final int levelSetVersion;
  final LevelSetKind kind;
  final int seed;
  final List<LevelDef> levels;
}

const _magic = [0x46, 0x57, 0x4C, 0x56];

/// Deterministic little-endian encoding; the same set always yields the same bytes.
Uint8List encodeLevelSet(LevelSet set) {
  final out = BytesBuilder(copy: false);
  void u8(int v) {
    if (v < 0 || v > 0xFF) throw ArgumentError.value(v, 'u8');
    out.addByte(v);
  }

  void u16(int v) {
    if (v < 0 || v > 0xFFFF) throw ArgumentError.value(v, 'u16');
    out
      ..addByte(v & 0xFF)
      ..addByte(v >> 8);
  }

  void u32(int v) {
    if (v < 0 || v > 0xFFFFFFFF) throw ArgumentError.value(v, 'u32');
    for (var i = 0; i < 4; i++) {
      out.addByte((v >> (8 * i)) & 0xFF);
    }
  }

  out.add(_magic);
  u8(set.formatVersion);
  u16(set.levelSetVersion);
  u8(set.kind.index);
  u32(set.seed);
  u16(set.levels.length);
  for (final level in set.levels) {
    u16(level.id);
    u8(level.biome.index);
    u8(level.minMoves);
    u16((level.difficulty * 100).round().clamp(0, 0xFFFF));
    u8(level.board.length);
    for (final branch in level.board.branches) {
      u8(branch.side.index);
      u8(branch.row);
      u8(branch.capacity);
      u8(branch.pieces.length);
      for (final piece in branch.pieces) {
        final kind = switch (piece) {
          Bird(asleep: false) => 0,
          Bird(asleep: true) => 1,
          Egg() => 2,
        };
        u8(piece.species.index | (kind << 4));
      }
    }
  }
  return out.toBytes();
}

LevelSet decodeLevelSet(Uint8List bytes) {
  var i = 0;
  int u8() {
    if (i + 1 > bytes.length) throw const FormatException('Truncated level set');
    return bytes[i++];
  }

  int u16() => u8() | (u8() << 8);
  int u32() => u16() | (u16() << 16);

  for (final m in _magic) {
    if (u8() != m) throw const FormatException('Not a Featherwell level set');
  }
  final format = u8();
  if (format != LevelSet.currentFormatVersion) {
    throw FormatException('Unknown level format version $format');
  }
  final levelSetVersion = u16();
  final kindIndex = u8();
  if (kindIndex >= LevelSetKind.values.length) {
    throw FormatException('Unknown level set kind $kindIndex');
  }
  final seed = u32();
  final count = u16();
  final levels = <LevelDef>[];
  for (var n = 0; n < count; n++) {
    final id = u16();
    final biomeIndex = u8();
    if (biomeIndex >= Biome.values.length) {
      throw FormatException('Unknown biome $biomeIndex');
    }
    final minMoves = u8();
    final difficulty = u16() / 100;
    final branchCount = u8();
    final branches = <Branch>[];
    for (var b = 0; b < branchCount; b++) {
      final sideIndex = u8();
      if (sideIndex >= BranchSide.values.length) {
        throw FormatException('Unknown branch side $sideIndex');
      }
      final row = u8();
      final capacity = u8();
      final pieceCount = u8();
      if (capacity == 0 || pieceCount > capacity) {
        throw const FormatException('Branch overflows its capacity');
      }
      final pieces = <Piece>[];
      for (var p = 0; p < pieceCount; p++) {
        final byte = u8();
        final speciesIndex = byte & 0x0F;
        final kind = (byte >> 4) & 0x03;
        if (speciesIndex >= Species.values.length || (byte >> 6) != 0) {
          throw FormatException('Bad piece byte $byte');
        }
        final species = Species.values[speciesIndex];
        pieces.add(switch (kind) {
          0 => Bird(species),
          1 => Bird(species, asleep: true),
          2 => Egg(species),
          _ => throw FormatException('Unknown piece kind $kind'),
        });
      }
      branches.add(Branch(
        capacity: capacity,
        side: BranchSide.values[sideIndex],
        row: row,
        pieces: pieces,
      ));
    }
    levels.add(LevelDef(
      id: id,
      biome: Biome.values[biomeIndex],
      board: Board(branches),
      minMoves: minMoves,
      difficulty: difficulty,
    ));
  }
  if (i != bytes.length) throw const FormatException('Trailing bytes after level set');
  return LevelSet(
    formatVersion: format,
    levelSetVersion: levelSetVersion,
    kind: LevelSetKind.values[kindIndex],
    seed: seed,
    levels: levels,
  );
}
