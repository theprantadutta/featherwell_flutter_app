import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../state/leaderboard.dart';
import '../../../state/session.dart';
import '../../../state/settings.dart';
import '../../felt/felt_card.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';
import '../settings/account_sheets.dart';

/// Today's Daily Song leaderboard: the top ten, plus the player when they're lower.
class LeaderboardCard extends ConsumerWidget {
  const LeaderboardCard({super.key, required this.puzzleId});
  final String puzzleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final view = ref.watch(leaderboardProvider(puzzleId));
    final online = ref.watch(sessionProvider.select((s) => s.online));
    final reduce = ref.watch(settingsProvider.select((s) => s.reduceMotion)) ||
        MediaQuery.of(context).disableAnimations;
    final board = switch (view) {
      AsyncData(value: LeaderboardReady(:final board)) => board,
      _ => null,
    };
    return FeltCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SvgIcon('star', size: 22, color: c.star),
              const SizedBox(width: 8),
              // One line on narrow phones: the title shrinks instead of wrapping.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(l10n.leaderboardTitle, maxLines: 1, style: text.title.copyWith(color: c.ink)),
                ),
              ),
              const SizedBox(width: 8),
              if (board != null && board.players > 0)
                Text(l10n.leaderboardPlayers(board.players), style: text.caption.copyWith(color: c.inkMuted)),
              if (online)
                IconButton(
                  tooltip: l10n.leaderboardEditName,
                  onPressed: () async {
                    if (await editUsername(context, ref, reduceMotion: reduce)) {
                      ref.invalidate(leaderboardProvider(puzzleId));
                    }
                  },
                  icon: SvgIcon('person', size: 20, color: c.inkMuted),
                ),
            ],
          ),
          const SizedBox(height: 6),
          switch (view) {
            AsyncData(value: LeaderboardReady(:final board)) => _Rows(board: board),
            AsyncData(value: LeaderboardOffline()) || AsyncError() => _Note(
                icon: 'wifi-off',
                message: l10n.leaderboardOffline,
              ),
            _ => const Padding(
                padding: EdgeInsets.symmetric(vertical: 18),
                child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))),
              ),
          },
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.message});
  final String icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 8, 6),
      child: Row(
        children: [
          SvgIcon(icon, size: 20, color: c.inkFaint),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: FeltTextStyles.of(context).body.copyWith(color: c.inkMuted))),
        ],
      ),
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows({required this.board});
  final Leaderboard board;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (board.entries.isEmpty) return _Note(icon: 'note', message: l10n.leaderboardEmpty);
    final me = board.me;
    final meShown = board.entries.any((e) => e.isMe);
    return Column(
      children: [
        for (final e in board.entries) _EntryRow(entry: e),
        if (me != null && !meShown) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text('···', style: FeltTextStyles.of(context).label.copyWith(color: FeltColors.of(context).inkFaint)),
          ),
          _EntryRow(entry: me),
        ],
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});
  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final time = Duration(milliseconds: entry.durationMs);
    final clock = '${time.inMinutes}:${NumberFormat('00').format(time.inSeconds % 60)}';
    final medal = switch (entry.rank) { 1 => c.star, 2 => c.inkFaint, 3 => c.warning, _ => null };
    return Container(
      margin: const EdgeInsets.only(right: 8, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: entry.isMe
          ? BoxDecoration(color: c.secondary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12))
          : null,
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text('${entry.rank}',
                style: text.headline.copyWith(fontSize: 16, color: medal ?? c.inkMuted)),
          ),
          // The name shortens first; the "You" tag always stays visible.
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    entry.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.label.copyWith(color: c.ink, fontSize: 15),
                  ),
                ),
                if (entry.isMe) ...[
                  const SizedBox(width: 6),
                  Text('· ${l10n.leaderboardYou}', style: text.label.copyWith(color: c.inkMuted, fontSize: 15)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(l10n.leaderboardMoves(entry.moves), style: text.label.copyWith(color: c.ink)),
          const SizedBox(width: 10),
          SizedBox(
            width: 44,
            child: Text(clock, textAlign: TextAlign.end, style: text.caption.copyWith(color: c.inkMuted)),
          ),
        ],
      ),
    );
  }
}
