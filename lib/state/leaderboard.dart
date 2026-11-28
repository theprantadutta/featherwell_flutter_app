import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api/api_client.dart';
import 'session.dart';

final class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.username,
    required this.moves,
    required this.durationMs,
    required this.isMe,
  });
  final int rank;
  final String username;
  final int moves;
  final int durationMs;
  final bool isMe;

  static LeaderboardEntry fromJson(Map<String, dynamic> j) => LeaderboardEntry(
        rank: (j['rank'] as num).toInt(),
        username: j['username'] as String? ?? '',
        moves: (j['moves'] as num).toInt(),
        durationMs: (j['duration_ms'] as num?)?.toInt() ?? 0,
        isMe: j['is_me'] as bool? ?? false,
      );
}

final class Leaderboard {
  const Leaderboard({required this.players, required this.entries, this.me});
  final int players;
  final List<LeaderboardEntry> entries;
  final LeaderboardEntry? me;

  static Leaderboard fromJson(Map<String, dynamic> j) => Leaderboard(
        players: (j['players'] as num?)?.toInt() ?? 0,
        entries: [
          for (final e in (j['entries'] as List<dynamic>? ?? const []))
            LeaderboardEntry.fromJson(e as Map<String, dynamic>),
        ],
        me: j['me'] == null ? null : LeaderboardEntry.fromJson(j['me'] as Map<String, dynamic>),
      );
}

/// What the Daily screen's leaderboard card shows.
sealed class LeaderboardView {
  const LeaderboardView();
}

/// Not connected (offline, API down, still signing in).
final class LeaderboardOffline extends LeaderboardView {
  const LeaderboardOffline();
}

final class LeaderboardReady extends LeaderboardView {
  const LeaderboardReady(this.board);
  final Leaderboard board;
}

/// Today's global board for a puzzle id; refetches when the session comes online.
final leaderboardProvider = FutureProvider.autoDispose.family<LeaderboardView, String>((ref, puzzleId) async {
  final online = ref.watch(sessionProvider.select((s) => s.online));
  if (!online) return const LeaderboardOffline();
  try {
    final r = await ref.read(apiClientProvider).get('daily/$puzzleId/leaderboard?scope=global&limit=10');
    if (!r.ok) return const LeaderboardOffline();
    return LeaderboardReady(Leaderboard.fromJson(r.json));
  } on ApiUnavailable {
    return const LeaderboardOffline();
  }
});
