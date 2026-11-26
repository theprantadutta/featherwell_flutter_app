import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/data/levels/level_repository.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/state/daily.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/routing/router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'b_harness.dart';

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

DailyRecord _record(DateTime day) => DailyRecord(
      puzzleId: dailyPuzzleId(day),
      moves: 18,
      durationMs: 90000,
      arrangement: const [(Species.robin, 2), (Species.bluebird, 5)],
      completedAt: day,
    );

final _unlocked = {
  for (var i = 1; i <= 15; i++)
    i: const LevelRecord(stars: 3, bestMoves: 10, levelSetVersion: 1),
};

void main() {
  setUp(rootBundle.clear);

  final routes = {
    'daily': Routes.daily,
    'birdbook': Routes.birdbook,
    'species': Routes.species(Species.bluebird),
    'wardrobe': Routes.wardrobe,
  };

  for (final entry in routes.entries) {
    for (final size in phoneSizes) {
      for (final dark in [false, true]) {
        testWidgets(
            '${entry.key} renders cleanly at ${size.width.toInt()}x'
            '${size.height.toInt()} ${dark ? 'night' : 'day'}', (tester) async {
          final errors = captureErrors();
          await pumpRoute(
            tester,
            entry.value,
            size: size,
            dark: dark,
            snapshot: AppSnapshot(
              levels: _unlocked,
              feathers: 1240,
              discovered: {Species.robin, Species.bluebird, Species.owl},
              dailies: {
                for (final d in [_today().subtract(const Duration(days: 1))])
                  dailyPuzzleId(d): _record(d),
              },
            ),
          );
          expect(errors, isEmpty);
        });
      }
    }
  }

  testWidgets('daily is locked before level 15', (tester) async {
    await pumpRoute(tester, Routes.daily, size: phoneSizes.last);
    expect(find.text('Unlocks after level 15.'), findsOneWidget);
    expect(find.text("Play today's song"), findsNothing);
  });

  testWidgets('collected melodies list newest first and the streak counts',
      (tester) async {
    final today = _today();
    final days = [
      today,
      today.subtract(const Duration(days: 1)),
      today.subtract(const Duration(days: 3)),
    ];
    final container = await pumpRoute(
      tester,
      Routes.daily,
      size: phoneSizes.last,
      snapshot: AppSnapshot(
        levels: _unlocked,
        dailies: {for (final d in days) dailyPuzzleId(d): _record(d)},
      ),
    );
    expect(find.text('2 days'), findsOneWidget);
    expect(find.text("Today's melody is collected"), findsOneWidget);
    expect(container.read(dailyProvider).streakOn(today), 2);
    final ys = [
      for (final d in days)
        tester.getTopLeft(find.byKey(ValueKey('melody-${dailyPuzzleId(d)}'))).dy,
    ];
    expect(ys[0], lessThan(ys[1]));
    expect(ys[1], lessThan(ys[2]));
  });

  testWidgets('buying a hat spends feathers, owns and equips it', (tester) async {
    final container = await pumpRoute(
      tester,
      Routes.wardrobe,
      size: phoneSizes.last,
      snapshot: const AppSnapshot(feathers: 500),
    );
    final beanie = cosmeticById('beanie-classic')!;
    await tester.ensureVisible(find.text('Berry beanie'));
    await tester.tap(find.text('Berry beanie'));
    await settle(tester, seconds: 1);
    await tester.tap(find.text('Buy'));
    await settle(tester, seconds: 1);
    expect(container.read(walletProvider), 500 - beanie.price!);
    final wardrobe = container.read(wardrobeProvider);
    expect(wardrobe.owns(beanie), isTrue);
    expect(wardrobe.wornBy(Species.robin, AccessorySlot.head)?.id, beanie.id);
    expect(find.text('Wearing'), findsOneWidget);

    await tester.tap(find.text('Berry beanie'));
    await settle(tester, seconds: 0.5);
    expect(container.read(wardrobeProvider).wornBy(Species.robin, AccessorySlot.head),
        isNull, reason: 'tapping a worn item takes it off');
  });

  testWidgets('Head and Neck tabs filter by slot; one of each is worn together',
      (tester) async {
    final container = await pumpRoute(
      tester,
      Routes.wardrobe,
      size: phoneSizes.last,
      snapshot: const AppSnapshot(
          feathers: 0, ownedItems: {'bow-classic', 'scarf-classic'}),
    );
    expect(find.text('Head'), findsOneWidget);
    expect(find.text('Neck'), findsOneWidget);
    expect(find.text('Knit scarf'), findsNothing);
    expect(find.text('Berry beanie'), findsOneWidget);
    final notifier = container.read(wardrobeProvider.notifier);
    notifier.equip(Species.robin, cosmeticById('bow-classic')!);
    await tester.tap(find.text('Neck'));
    await settle(tester, seconds: 0.5);
    expect(find.text('Knit scarf'), findsOneWidget);
    expect(find.text('Berry beanie'), findsNothing);
    notifier.equip(Species.robin, cosmeticById('scarf-classic')!);
    final w = container.read(wardrobeProvider);
    expect(w.wornBy(Species.robin, AccessorySlot.head)?.id, 'bow-classic');
    expect(w.wornBy(Species.robin, AccessorySlot.neck)?.id, 'scarf-classic');
  });

  testWidgets('not enough feathers disables Buy with a friendly line',
      (tester) async {
    final container = await pumpRoute(tester, Routes.wardrobe,
        size: phoneSizes.last, snapshot: const AppSnapshot(feathers: 30));
    await tester.ensureVisible(find.text('Berry beanie'));
    await tester.tap(find.text('Berry beanie'));
    await settle(tester, seconds: 1);
    expect(find.textContaining('You need 70 more feathers'), findsOneWidget);
    await tester.tap(find.text('Buy'));
    await settle(tester, seconds: 0.5);
    expect(container.read(walletProvider), 30);
  });

  testWidgets('birdbook counts discoveries', (tester) async {
    await pumpRoute(tester, Routes.birdbook,
        size: phoneSizes.last,
        snapshot: const AppSnapshot(discovered: {Species.robin, Species.finch}));
    expect(find.text('2 of 12 discovered'), findsOneWidget);
    expect(find.text('Coming soon'), findsNWidgets(6));
  });
}
