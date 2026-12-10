import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics/catalog.dart';
import '../engine/model/phase.dart';
import '../services/analytics/game_events.dart';
import 'analytics.dart';
import 'economy.dart';
import 'rules/feathers.dart';

/// What a phase chest paid: feathers, and the themed outfit if it was new.
final class PhaseChest {
  const PhaseChest({required this.phase, required this.feathers, this.item});
  final Phase phase;
  final int feathers;
  final CosmeticItem? item;
}

/// Pays [phase]'s chest once (its gift key syncs); null if it was already claimed.
/// Only a first clear of the phase's last level calls this, so players already past
/// a phase on update never get a flood of chests.
final class PhaseRewardsService {
  PhaseRewardsService(this.ref);
  final Ref ref;

  PhaseChest? claim(Phase phase) => claimPhaseChest(ref, phase);
}

final phaseRewardsProvider = Provider<PhaseRewardsService>(PhaseRewardsService.new);

PhaseChest? claimPhaseChest(Ref ref, Phase phase) {
  if (!ref.read(giftsProvider.notifier).claim(PhaseRewards.giftKey(phase), 0)) return null;
  final feathers = PhaseRewards.chestFeathers(phase);
  ref.read(walletProvider.notifier).earn(feathers, reason: 'phase_chest', source: phase.name);
  final candidate = cosmeticById(PhaseRewards.chestItem(phase));
  final item = candidate != null && ref.read(wardrobeProvider.notifier).grant(candidate) ? candidate : null;
  unawaited(ref
      .read(analyticsProvider)
      .phaseChestClaimed(phase: phase.name, feathers: feathers, item: item?.id));
  return PhaseChest(phase: phase, feathers: feathers, item: item);
}
