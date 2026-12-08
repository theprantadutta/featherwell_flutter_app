import '../data/cosmetics/catalog.dart';
import '../data/levels/level_repository.dart';
import '../data/purchases/products.dart';
import '../engine/model/species.dart';
import 'store.dart';

/// Store screenshots on simulators (debug/profile only, compiled out of release):
/// `--dart-define=SHOT_SEED=true [--dart-define=SHOT_SEED_LEVEL=113]` fills a fresh install with mid-game progress.
const bool kShotSeed = bool.fromEnvironment('SHOT_SEED') && !bool.fromEnvironment('dart.vm.product');
const int kShotSeedLevel = int.fromEnvironment('SHOT_SEED_LEVEL', defaultValue: 113);

Future<void> seedForScreenshots(AppStore store) async {
  if (!kShotSeed || store.snapshot.levels.isNotEmpty) return;
  final repo = LevelRepository();
  await repo.load();
  for (var id = 1; id < kShotSeedLevel; id++) {
    final twoStar = id % 9 == 0;
    final min = repo.campaignLevel(id).minMoves;
    store.saveLevel(id, LevelRecord(stars: twoStar ? 2 : 3, bestMoves: min + (twoStar ? 4 : 0), levelSetVersion: repo.levelSetVersion));
  }
  store.saveCurrentLevel(kShotSeedLevel);
  store.addFeathers(3600, reason: 'screenshot_seed');
  for (final s in Species.values) {
    store.saveDiscovered(s);
  }
  for (final key in [
    'level5',
    'intro:twigs',
    'intro:sleepy',
    'map-biome:meadow',
    'map-biome:blossom',
    'map-biome:autumn',
    'reminder-ask-done',
  ]) {
    store.saveGift(key);
  }
  store.saveEntitlement(ProductIds.removeAds);
  for (final pack in [OutfitPack.knits, OutfitPack.blooms]) {
    store.saveOwnedPack(pack);
  }
  final owned = cosmeticCatalog.where((i) => i.price != null).take(10).toList();
  for (final item in owned) {
    store.saveOwnedItem(item.id);
  }
  final heads = owned.where((i) => i.slot == AccessorySlot.head).toList();
  final necks = owned.where((i) => i.slot == AccessorySlot.neck).toList();
  for (final (n, s) in Species.values.indexed) {
    if (n.isEven && heads.isNotEmpty) store.saveEquipped(s, AccessorySlot.head, heads[n % heads.length].id);
    if (n.isOdd && necks.isNotEmpty) store.saveEquipped(s, AccessorySlot.neck, necks[n % necks.length].id);
  }
}
