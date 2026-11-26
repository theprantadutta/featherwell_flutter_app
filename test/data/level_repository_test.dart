import 'package:featherwell_flutter_app/data/levels/level_codec.dart';
import 'package:featherwell_flutter_app/data/levels/level_repository.dart';
import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/notation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.files);
  final Map<String, Uint8List> files;

  @override
  Future<ByteData> load(String key) async {
    final bytes = files[key];
    if (bytes == null) throw StateError('missing $key');
    return ByteData.sublistView(bytes);
  }
}

LevelSet _make(LevelSetKind kind, int count, {int version = 4}) => LevelSet(
      levelSetVersion: version,
      kind: kind,
      seed: 11,
      levels: [
        for (var i = 1; i <= count; i++)
          LevelDef(
            id: i,
            biome: Biome.meadow,
            board: parseBoard(['4:r r r', '4:r']),
            minMoves: i % 200,
            difficulty: i.toDouble(),
          ),
      ],
    );

Future<LevelRepository> _repo({int dailyCount = 400}) async {
  final repo = LevelRepository(
    bundle: _FakeBundle({
      LevelRepository.campaignAsset:
          encodeLevelSet(_make(LevelSetKind.campaign, 150)),
      LevelRepository.dailyAsset: encodeLevelSet(_make(LevelSetKind.daily, dailyCount)),
    }),
  );
  await repo.load();
  return repo;
}

void main() {
  test('loads campaign and daily sets', () async {
    final repo = await _repo();
    expect(repo.campaignLength, 150);
    expect(repo.levelSetVersion, 4);
    expect(repo.dailyPoolLength, 400);
    expect(repo.campaignLevel(37).minMoves, 37);
    expect(() => repo.campaignLevel(151), throwsRangeError);
  });

  test('missing assets give a clear error', () async {
    final repo = LevelRepository(bundle: _FakeBundle({}));
    expect(
      repo.load,
      throwsA(isA<StateError>().having(
          (e) => e.message, 'message', contains('tool/generate_levels.dart'))),
    );
  });

  group('daily', () {
    test('same date, same puzzle; consecutive days differ', () async {
      final repo = await _repo();
      final a = repo.dailyFor(DateTime(2027, 3, 14, 8));
      final b = repo.dailyFor(DateTime(2027, 3, 14, 23, 59));
      expect(a.id, b.id);
      expect(repo.dailyFor(DateTime(2027, 3, 15)).id, isNot(a.id));
    });

    test('epoch is index 0 and negative days wrap', () {
      expect(dailyIndex(DateTime(2027), 400), 0);
      expect(dailyIndex(DateTime(2027, 1, 2), 400), 1);
      expect(dailyIndex(DateTime(2026, 12, 31), 400), 399);
      expect(dailyIndex(DateTime(2025, 11, 27), 400), 0);
      expect(dailyIndex(DateTime(2028, 2, 5), 400), 400 % 400);
    });

    test('daylight saving changes do not shift the index', () {
      final before = dailyIndex(DateTime(2027, 3, 13), 1000);
      expect(dailyIndex(DateTime(2027, 3, 14), 1000), before + 1);
      expect(dailyIndex(DateTime(2027, 3, 15), 1000), before + 2);
      final fall = dailyIndex(DateTime(2027, 11, 6), 1000);
      expect(dailyIndex(DateTime(2027, 11, 7), 1000), fall + 1);
      expect(dailyIndex(DateTime(2027, 11, 8), 1000), fall + 2);
    });

    test('a pool of one always gives that level', () async {
      final repo = await _repo(dailyCount: 1);
      expect(repo.dailyFor(DateTime(2031, 6, 1)).id, 1);
    });

    test('puzzle id is yyyy-MM-dd', () {
      expect(dailyPuzzleId(DateTime(2027, 3, 4, 22)), '2027-03-04');
      expect(dailyPuzzleId(DateTime(2030, 12, 31)), '2030-12-31');
    });
  });
}
