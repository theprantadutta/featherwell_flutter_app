import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/content_width.dart';

import '../../../data/levels/level_repository.dart';
import '../../../engine/model/level.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../services/ads/ad_service.dart';
import '../../../state/ads.dart';
import '../../../state/daily.dart';
import '../../../state/level_catalog.dart';
import '../../../state/progress.dart';
import '../../../state/rules/feathers.dart';
import '../../../state/services.dart';
import '../../../state/store.dart';
import '../../ads/rewarded.dart';
import '../../birds/bird_preview.dart';
import '../../common/felt_snack.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_card.dart';
import '../../felt/instrument_tray.dart';
import '../../felt/stitch_border.dart';
import '../../felt/svg_icon.dart';
import '../../routing/router.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../birdbook/screen_header.dart';
import '../../common/locale_text.dart';
import 'daily_names.dart';
import 'leaderboard_card.dart';
import 'music_box.dart';

/// Today's Daily Song, the streak, and the collected melodies (music box).
class DailyScreen extends ConsumerStatefulWidget {
  const DailyScreen({super.key, this.now});

  /// Injectable clock for tests.
  final DateTime Function()? now;

  @override
  ConsumerState<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends ConsumerState<DailyScreen> {
  MusicBox? _box;
  String? _playingId;

  DateTime get _today {
    final n = (widget.now ?? DateTime.now)();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void dispose() {
    _box?.stop();
    super.dispose();
  }

  Future<void> _toggle(DailyRecord record, LevelRepository? repo) async {
    final box = _box ??= MusicBox(ref.read(audioProvider).value);
    if (_playingId == record.puzzleId) {
      await box.stop();
      if (mounted) setState(() => _playingId = null);
      return;
    }
    final date = puzzleDate(record.puzzleId);
    final biome =
        date == null || repo == null ? Biome.meadow : repo.dailyFor(date).biome;
    setState(() => _playingId = record.puzzleId);
    await box.play(biome, [for (final (s, _) in record.arrangement) s],
        onDone: () {
      if (mounted) setState(() => _playingId = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final catalog = ref.watch(levelCatalogProvider).value;
    final repo = catalog?.repository;
    final unlocked = ref.watch(progressProvider.select((p) => p.dailyUnlocked));
    final daily = ref.watch(dailyProvider);
    final today = _today;
    final streak = daily.streakOn(today);
    final records = daily.records.values.toList()
      ..sort((a, b) => b.puzzleId.compareTo(a.puzzleId));

    return Scaffold(
      backgroundColor: c.bg,
      body: ContentWidth(child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            ScreenHeader(title: l10n.dailyTitle, trailing: const FeatherBalance()),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: !unlocked
                  ? _LockedCard(l10n: l10n)
                  : repo == null
                      ? FeltCard(child: Text(l10n.dailyUnavailable, style: text.body))
                      : _TodayCard(
                          today: today,
                          level: repo.dailyFor(today),
                          played: daily.playedOn(today),
                        ),
            ),
            if (unlocked && daily.saveableStreak(today) > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _StreakSaverCard(today: today, days: daily.saveableStreak(today)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _StreakCard(today: today, daily: daily, streak: streak),
            ),
            if (unlocked && repo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: LeaderboardCard(puzzleId: dailyPuzzleId(today)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.dailyCollectedTitle, style: text.title)),
                  Text('${records.length}', style: text.headline.copyWith(color: c.inkMuted)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: records.isEmpty
                  ? _EmptyMelodies(unlocked: unlocked && repo != null)
                  : FeltCard(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      child: Column(
                        children: [
                          for (final r in records)
                            _MelodyRow(
                              key: ValueKey('melody-${r.puzzleId}'),
                              record: r,
                              playing: _playingId == r.puzzleId,
                              onToggle: () => _toggle(r, repo),
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      )),
    );
  }
}

/// Missed yesterday: one rewarded video keeps the streak going.
class _StreakSaverCard extends ConsumerStatefulWidget {
  const _StreakSaverCard({required this.today, required this.days});

  final DateTime today;
  final int days;

  @override
  ConsumerState<_StreakSaverCard> createState() => _StreakSaverCardState();
}

class _StreakSaverCardState extends ConsumerState<_StreakSaverCard> {
  bool _busy = false;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final outcome = await watchRewarded(context, ref, AdPlacement.streakSaver);
    if (!mounted) return;
    setState(() => _busy = false);
    if (outcome != RewardedOutcome.rewarded) return;
    ref.read(dailyProvider.notifier).saveStreak(widget.today);
    showFeltSnack(context, l10n.streakSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return FeltCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            SvgIcon('flame', size: 24, color: c.star),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.streakSaverTitle(widget.days), style: text.title)),
          ]),
          const SizedBox(height: 6),
          Text(l10n.streakSaverBody, style: text.bodyS.copyWith(color: c.inkMuted)),
          const SizedBox(height: 12),
          FeltButton(
            label: l10n.streakSaverButton,
            icon: 'video',
            variant: FeltButtonVariant.secondary,
            expand: true,
            reduceMotion: reduceMotionOf(context, ref),
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard({required this.today, required this.level, required this.played});

  final DateTime today;
  final LevelDef level;
  final bool played;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final species = {for (final p in level.board.pieces) p.species};
    final lead = leadSpecies(today, species);
    final reduce = reduceMotionOf(context, ref);
    return FeltCard(
      stitched: true,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(upperFor(context, DateFormat.MMMMEEEEd().format(today)),
                        style: text.overline.copyWith(color: c.primary)),
                    const SizedBox(height: 6),
                    Text(dailySongName(l10n, today, lead),
                        style: text.title, maxLines: 2),
                    const SizedBox(height: 4),
                    Text(l10n.dailyFlockCount(species.length),
                        style: text.body.copyWith(color: c.inkMuted)),
                  ],
                ),
              ),
              BirdPreview(species: lead, size: 88, animate: !reduce),
            ],
          ),
          const SizedBox(height: 16),
          if (!played)
            FeltButton(
              label: l10n.dailyPlayToday,
              icon: 'play',
              expand: true,
              reduceMotion: reduce,
              onPressed: () => context.push(Routes.dailyPlay),
            )
          else ...[
            Row(
              children: [
                SvgIcon('check', size: 20, color: c.success),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.dailyCollectedToday, style: text.headline)),
              ],
            ),
            const SizedBox(height: 12),
            FeltButton(
              label: l10n.dailyReplayBoard,
              icon: 'restart',
              variant: FeltButtonVariant.quiet,
              expand: true,
              reduceMotion: reduce,
              onPressed: () => context.push(Routes.dailyPlay),
            ),
          ],
        ],
      ),
    );
  }
}

class _LockedCard extends StatelessWidget {
  const _LockedCard({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return FeltCard(
      stitched: true,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: c.surfaceSunken, shape: BoxShape.circle),
            child: Center(child: SvgIcon('lock', color: c.inkMuted)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.dailyLockedTitle, style: text.headline),
                const SizedBox(height: 2),
                Text(l10n.dailyLockedBody, style: text.bodyS.copyWith(color: c.inkMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.today, required this.daily, required this.streak});

  final DateTime today;
  final DailyState daily;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final toGo = FeatherRules.streakDays - streak % FeatherRules.streakDays;
    final unlockedReward = streak > 0 && streak % FeatherRules.streakDays == 0;
    return FeltCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.dailyStreak, style: text.title)),
              SvgIcon('flame', size: 20, color: c.warning),
              const SizedBox(width: 4),
              Text(l10n.dailyStreakDays(streak),
                  style: text.headline.copyWith(color: c.warning)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                _DayBubble(
                  day: DateTime(monday.year, monday.month, monday.day + i),
                  today: today,
                  played: daily.countsOn(
                      DateTime(monday.year, monday.month, monday.day + i)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            unlockedReward ? l10n.dailyStreakUnlocked : l10n.dailyStreakToGo(toGo),
            style: text.bodyS.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _DayBubble extends StatelessWidget {
  const _DayBubble({required this.day, required this.today, required this.played});

  final DateTime day;
  final DateTime today;
  final bool played;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final isToday = day == today;
    Widget bubble;
    if (played) {
      bubble = Container(
        decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
        child: const Center(child: SvgIcon('check', size: 20, color: Color(0xFFFFFFFF))),
      );
    } else if (isToday) {
      bubble = CustomPaint(
        painter: _DashedRing(c.primary),
        child: Center(child: SvgIcon('note', size: 18, color: c.primary)),
      );
    } else {
      bubble = DecoratedBox(
          decoration: BoxDecoration(color: c.surfaceSunken, shape: BoxShape.circle));
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 34, height: 34, child: bubble),
        const SizedBox(height: 4),
        Text(DateFormat('EEEEE').format(day), style: text.caption),
      ],
    );
  }
}

class _DashedRing extends CustomPainter {
  _DashedRing(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 - 1;
    final ring = Path()..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: r));
    canvas.drawPath(
      dashPath(ring, dash: 4, gap: 3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_DashedRing old) => old.color != color;
}

class _MelodyRow extends ConsumerWidget {
  const _MelodyRow(
      {super.key, required this.record, required this.playing, required this.onToggle});

  final DailyRecord record;
  final bool playing;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final date = puzzleDate(record.puzzleId) ?? record.completedAt;
    final order = [for (final (s, _) in record.arrangement) s];
    final lead = order.isEmpty ? Species.robin : order.first;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          FeltIconButton(
            icon: playing ? 'close' : 'play',
            round: true,
            semanticLabel: playing ? l10n.dailyStopMelody : l10n.dailyPlayMelody,
            reduceMotion: reduceMotionOf(context, ref),
            onPressed: onToggle,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dailySongName(l10n, date, lead),
                    style: text.headline, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(DateFormat.MMMEd().format(date),
                    style: text.bodyS.copyWith(color: c.inkMuted)),
              ],
            ),
          ),
          _InstrumentChips(order: order),
        ],
      ),
    );
  }
}

class _InstrumentChips extends StatelessWidget {
  const _InstrumentChips({required this.order});
  final List<Species> order;

  @override
  Widget build(BuildContext context) {
    final shown = order.take(4).toList();
    return SizedBox(
      width: shown.isEmpty ? 0 : 32.0 + 22 * (shown.length - 1),
      height: 32,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: 22.0 * i,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: speciesPalettes[shown[i].name]!.main,
                  shape: BoxShape.circle,
                  border: Border.all(color: FeltColors.of(context).surface, width: 2),
                ),
                child: Center(
                  child: SvgIcon(instrumentIcons[shown[i]]!,
                      size: 16, color: const Color(0xFFFFFFFF)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyMelodies extends ConsumerWidget {
  const _EmptyMelodies({required this.unlocked});
  final bool unlocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final reduce = reduceMotionOf(context, ref);
    return FeltCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          BirdPreview(species: Species.owl, size: 96, animate: !reduce),
          const SizedBox(height: 10),
          Text(l10n.dailyEmptyTitle, style: text.title, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(l10n.dailyEmptyBody,
              style: text.body.copyWith(color: c.inkMuted), textAlign: TextAlign.center),
          if (unlocked) ...[
            const SizedBox(height: 16),
            FeltButton(
              label: l10n.dailyPlayToday,
              icon: 'play',
              reduceMotion: reduce,
              onPressed: () => context.push(Routes.dailyPlay),
            ),
          ],
        ],
      ),
    );
  }
}
