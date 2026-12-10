import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/model/phase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('phases cover levels 1-150 in order, with no gaps, inside their biomes', () {
    var expected = 1;
    for (final p in Phase.values) {
      expect(p.first, expected);
      expected = p.last + 1;
    }
    expect(expected, 151);
    for (var id = 1; id <= 150; id++) {
      final p = Phase.of(id)!;
      final biome = id <= 30 ? Biome.meadow : (id <= 80 ? Biome.blossom : Biome.autumn);
      expect(p.biome, biome, reason: 'level $id');
    }
    expect(Phase.of(0), isNull);
    expect(Phase.of(901), isNull);
  });

  test('progress within a phase', () {
    expect(Phase.hatchling.clearedBy(0), 0);
    expect(Phase.hatchling.clearedBy(7), 7);
    expect(Phase.hatchling.clearedBy(40), 10);
    expect(Phase.fledgling.clearedBy(10), 0);
    expect(Phase.maestro.next, isNull);
  });
}
