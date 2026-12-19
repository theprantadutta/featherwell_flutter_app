import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cosmetics/catalog.dart';
import '../engine/model/phase.dart';
import 'daily.dart';
import 'economy.dart';
import 'progress.dart';
import 'rules/feathers.dart';
import 'tuning.dart';

enum NextGoalKind { dailyToday, dailyTomorrow, dailyUnlock, phaseChest, outfit }

/// Something unfinished worth coming back for. [count] is the levels or feathers left,
/// or the streak day waiting tomorrow.
final class NextGoal {
  const NextGoal(this.kind, {required this.count, required this.progress, this.phase});
  final NextGoalKind kind;
  final int count;
  final double progress;
  final Phase? phase;
}

abstract final class NextUpRules {
  /// The first levels stay quiet.
  static const fromLevel = 3;
  static const unlockFromLevel = 8;
  static const dailyUnlockLevel = 15;
  static const most = 2;
}

/// At most two goals, the nearest reason to return first.
List<NextGoal> nextGoals({
  required int highestCompleted,
  required bool playedToday,
  required int streak,
  required int feathers,
  required int? nextOutfitPrice,
  bool chestJustOpened = false,
}) {
  if (highestCompleted < NextUpRules.fromLevel) return const [];
  final phase = Phase.of(highestCompleted + 1);
  return [
    if (highestCompleted >= NextUpRules.dailyUnlockLevel)
      playedToday
          ? NextGoal(NextGoalKind.dailyTomorrow,
              count: streak + 1, progress: streak % FeatherRules.streakDays / FeatherRules.streakDays)
          : const NextGoal(NextGoalKind.dailyToday, count: FeatherRules.daily, progress: 0)
    else if (highestCompleted >= NextUpRules.unlockFromLevel)
      NextGoal(NextGoalKind.dailyUnlock,
          count: NextUpRules.dailyUnlockLevel - highestCompleted,
          progress: highestCompleted / NextUpRules.dailyUnlockLevel),
    // The chest sheet follows this card, so it introduces the next phase itself.
    if (phase != null && !chestJustOpened)
      NextGoal(NextGoalKind.phaseChest,
          count: phase.last - highestCompleted,
          progress: phase.clearedBy(highestCompleted) / phase.length,
          phase: phase),
    if (nextOutfitPrice != null && feathers < nextOutfitPrice)
      NextGoal(NextGoalKind.outfit,
          count: nextOutfitPrice - feathers, progress: feathers.clamp(0, nextOutfitPrice) / nextOutfitPrice),
  ].take(NextUpRules.most).toList();
}

/// The goals for the player as they stand now; none when tuning turns the panel off.
List<NextGoal> currentNextGoals(WidgetRef ref, DateTime now, {bool chestJustOpened = false}) {
  if (!ref.read(tuningProvider).nextUp) return const [];
  final daily = ref.read(dailyProvider);
  final wardrobe = ref.read(wardrobeProvider);
  int? cheapest;
  for (final item in cosmeticCatalog) {
    final price = item.price;
    if (price == null || wardrobe.owns(item)) continue;
    if (cheapest == null || price < cheapest) cheapest = price;
  }
  return nextGoals(
    highestCompleted: ref.read(progressProvider).highestCompleted,
    playedToday: daily.playedOn(now),
    streak: daily.streakOn(now),
    feathers: ref.read(walletProvider),
    nextOutfitPrice: cheapest,
    chestJustOpened: chestJustOpened,
  );
}
