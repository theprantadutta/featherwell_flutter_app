import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/state/leaderboard.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/screens/daily/leaderboard_card.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _id = '2026-11-28';

Future<void> _pump(WidgetTester tester, LeaderboardView view) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appStoreProvider.overrideWithValue(MemoryAppStore()),
      leaderboardProvider(_id).overrideWith((ref) async => view),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: appLocalizationsDelegates,
      home: const Scaffold(body: SingleChildScrollView(child: LeaderboardCard(puzzleId: _id))),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

LeaderboardEntry _e(int rank, String name, {bool me = false}) =>
    LeaderboardEntry(rank: rank, username: name, moves: 26 + rank, durationMs: 90000 + rank * 1000, isMe: me);

void main() {
  setUp(rootBundle.clear);

  testWidgets('offline shows a calm note, never an error', (tester) async {
    await _pump(tester, const LeaderboardOffline());
    expect(find.byType(LeaderboardCard), findsOneWidget);
    expect(find.textContaining('Connect to the internet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty board invites the first finish', (tester) async {
    await _pump(tester, const LeaderboardReady(Leaderboard(players: 0, entries: [])));
    expect(find.textContaining('Be the first'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ranks the top players and adds "you" below when lower', (tester) async {
    await _pump(
      tester,
      LeaderboardReady(Leaderboard(
        players: 340,
        entries: [_e(1, 'CozyRobin4821'), _e(2, 'Peacock88')],
        me: _e(12, 'SleepyOwl7', me: true),
      )),
    );
    expect(find.text('CozyRobin4821'), findsOneWidget);
    expect(find.text('Peacock88'), findsOneWidget);
    expect(find.textContaining('SleepyOwl7'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('···'), findsOneWidget);
  });
}
