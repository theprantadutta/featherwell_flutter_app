import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics/catalog.dart';
import '../engine/model/species.dart';
import '../services/analytics/game_events.dart';
import 'analytics.dart';
import 'autopilot.dart';
import 'store.dart';

/// The feather balance; every change goes to the store's ledger.
class WalletNotifier extends Notifier<int> {
  @override
  int build() => ref.read(appStoreProvider).snapshot.feathers;

  void earn(int amount, {required String reason, String? source}) {
    if (amount <= 0) return;
    state += amount;
    if (!kAutopilot) {
      ref.read(appStoreProvider).addFeathers(amount, reason: reason, ref: source);
    }
    unawaited(ref.read(analyticsProvider).feathersEarned(amount: amount, source: reason));
  }

  bool spend(int amount, {required String reason, String? source}) {
    if (amount > state) return false;
    state -= amount;
    if (!kAutopilot) {
      ref.read(appStoreProvider).addFeathers(-amount, reason: reason, ref: source);
    }
    unawaited(ref.read(analyticsProvider).feathersSpent(amount: amount, item: source ?? reason));
    return true;
  }
}

final walletProvider = NotifierProvider<WalletNotifier, int>(WalletNotifier.new);

/// One-time gifts (the level-5 starter gift).
class GiftsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.read(appStoreProvider).snapshot.giftsClaimed;

  /// Gives [key] once; returns true the first time.
  bool claim(String key, int feathers) {
    if (state.contains(key)) return false;
    state = {...state, key};
    ref.read(walletProvider.notifier).earn(feathers, reason: 'gift', source: key);
    if (!kAutopilot) ref.read(appStoreProvider).saveGift(key);
    if (feathers > 0) unawaited(ref.read(analyticsProvider).giftClaimed(gift: key, feathers: feathers));
    return true;
  }
}

final giftsProvider =
    NotifierProvider<GiftsNotifier, Set<String>>(GiftsNotifier.new);

/// Species seen on a board at least once.
class BirdbookNotifier extends Notifier<Set<Species>> {
  @override
  Set<Species> build() => ref.read(appStoreProvider).snapshot.discovered;

  /// Returns the species that were new.
  Set<Species> discover(Iterable<Species> seen) {
    final fresh = seen.toSet().difference(state);
    if (fresh.isEmpty) return fresh;
    state = {...state, ...fresh};
    if (!kAutopilot) {
      for (final s in fresh) {
        ref.read(appStoreProvider).saveDiscovered(s);
      }
    }
    for (final s in fresh) {
      unawaited(ref.read(analyticsProvider).birdDiscovered(species: s.name));
    }
    return fresh;
  }
}

final birdbookProvider =
    NotifierProvider<BirdbookNotifier, Set<Species>>(BirdbookNotifier.new);

final class Wardrobe {
  const Wardrobe(
      {this.owned = const {}, this.packs = const {}, this.equipped = const {}});
  final Set<String> owned;
  final Set<OutfitPack> packs;
  final Map<Species, Map<AccessorySlot, String>> equipped;

  bool owns(CosmeticItem item) =>
      owned.contains(item.id) || (item.pack != null && packs.contains(item.pack));

  CosmeticItem? wornBy(Species species, AccessorySlot slot) {
    final id = equipped[species]?[slot];
    return id == null ? null : cosmeticById(id);
  }
}

/// Owned once, wearable by any species, equipped per species.
class WardrobeNotifier extends Notifier<Wardrobe> {
  @override
  Wardrobe build() {
    final s = ref.read(appStoreProvider).snapshot;
    return Wardrobe(owned: s.ownedItems, packs: s.ownedPacks, equipped: s.equipped);
  }

  /// Buys a feather item; false if unaffordable, pack-only or already owned.
  bool buy(CosmeticItem item) {
    final price = item.price;
    if (price == null || state.owns(item)) return false;
    final paid = ref
        .read(walletProvider.notifier)
        .spend(price, reason: 'cosmetic', source: item.id);
    if (!paid) return false;
    state = Wardrobe(
        owned: {...state.owned, item.id}, packs: state.packs, equipped: state.equipped);
    if (!kAutopilot) ref.read(appStoreProvider).saveOwnedItem(item.id);
    unawaited(ref.read(analyticsProvider).cosmeticBought(item: item.id, price: price));
    return true;
  }

  /// A free item from a reward (the phase chests); false if it was already owned.
  bool grant(CosmeticItem item) {
    if (state.owns(item)) return false;
    state = Wardrobe(
        owned: {...state.owned, item.id}, packs: state.packs, equipped: state.equipped);
    if (!kAutopilot) ref.read(appStoreProvider).saveOwnedItem(item.id, source: 'grant');
    return true;
  }

  void unlockPack(OutfitPack pack) {
    if (state.packs.contains(pack)) return;
    state = Wardrobe(
        owned: state.owned, packs: {...state.packs, pack}, equipped: state.equipped);
    if (!kAutopilot) ref.read(appStoreProvider).saveOwnedPack(pack);
  }

  /// [trial]: a 24 h outfit trial from rewarded videos (not owned).
  void equip(Species species, CosmeticItem item, {bool trial = false}) {
    if (!trial && !state.owns(item)) return;
    _set(species, item.slot, item.id);
    unawaited(ref.read(analyticsProvider).cosmeticEquipped(item: item.id, species: species.name));
  }

  void unequip(Species species, AccessorySlot slot) => _set(species, slot, null);

  void _set(Species species, AccessorySlot slot, String? id) {
    final perSpecies = {...?state.equipped[species]};
    if (id == null) {
      perSpecies.remove(slot);
    } else {
      perSpecies[slot] = id;
    }
    state = Wardrobe(
      owned: state.owned,
      packs: state.packs,
      equipped: {...state.equipped, species: perSpecies},
    );
    if (!kAutopilot) ref.read(appStoreProvider).saveEquipped(species, slot, id);
  }
}

final wardrobeProvider =
    NotifierProvider<WardrobeNotifier, Wardrobe>(WardrobeNotifier.new);

/// Free hints used per local date, for the 3/day (5 with Remove Ads) rule.
class HintAllowanceNotifier extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => ref.read(appStoreProvider).snapshot.hintsUsedOn;

  int usedOn(String date) => state[date] ?? 0;

  void use(String date) {
    final n = usedOn(date) + 1;
    state = {...state, date: n};
    if (!kAutopilot) ref.read(appStoreProvider).saveHintsUsed(date, n);
  }
}

final hintAllowanceProvider =
    NotifierProvider<HintAllowanceNotifier, Map<String, int>>(
        HintAllowanceNotifier.new);
