import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/levels/level_repository.dart';
import '../data/levels/onboarding_levels.dart';
import '../data/levels/showcase_levels.dart';
import '../engine/model/level.dart';

/// Every playable level: the generated campaign (1–150) plus developer showcase
/// levels (901+). Falls back to the built-in onboarding if the asset is missing.
final class LevelCatalog {
  LevelCatalog(this.repository);

  final LevelRepository? repository;

  int get campaignLength => repository?.campaignLength ?? onboardingLevels.length;
  int get levelSetVersion => repository?.levelSetVersion ?? 0;

  LevelDef level(int id) {
    for (final l in showcaseLevels) {
      if (l.id == id) return l.toLevel();
    }
    final repo = repository;
    if (repo != null && id >= 1 && id <= repo.campaignLength) {
      return repo.campaignLevel(id);
    }
    return builtInLevel(id);
  }

  /// The level after [id]; showcase levels cycle, the campaign stops at its end.
  int next(int id) {
    final showcase = showcaseLevels.indexWhere((l) => l.id == id);
    if (showcase >= 0) {
      return showcaseLevels[(showcase + 1) % showcaseLevels.length].id;
    }
    return id >= campaignLength ? campaignLength : id + 1;
  }
}

/// Hand-tuned onboarding and showcase levels, without the generated asset.
LevelDef builtInLevel(int id) {
  for (final l in showcaseLevels) {
    if (l.id == id) return l.toLevel();
  }
  return onboardingLevels[(id - 1).clamp(0, onboardingLevels.length - 1)].toLevel();
}

final levelCatalogProvider = FutureProvider<LevelCatalog>((ref) async {
  final repository = LevelRepository();
  try {
    await repository.load();
  } on StateError {
    return LevelCatalog(null);
  }
  return LevelCatalog(repository);
});
