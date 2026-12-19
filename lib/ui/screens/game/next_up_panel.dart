import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../state/next_up.dart';
import '../../common/phase_names.dart';
import '../../felt/felt_pressable.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';

/// "Next up" on level complete: one slim row per goal with its progress.
class NextUpPanel extends StatelessWidget {
  const NextUpPanel({super.key, required this.goals, this.onOpenDaily, this.reduceMotion = false});

  final List<NextGoal> goals;

  /// Opens today's Daily Song; null while the card's buttons are still guarded.
  final VoidCallback? onOpenDaily;
  final bool reduceMotion;

  /// Short phones get one goal, so Next never drops below the fold.
  static const twoGoalsFrom = 740.0;

  @override
  Widget build(BuildContext context) {
    final shown = MediaQuery.sizeOf(context).height < twoGoalsFrom ? goals.take(1) : goals;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, goal) in shown.indexed) ...[
          if (i > 0) const SizedBox(height: 6),
          goal.kind == NextGoalKind.dailyToday
              ? FeltPressable(
                  onPressed: onOpenDaily,
                  reduceMotion: reduceMotion,
                  semanticLabel: _label(context, goal),
                  builder: (context, _) => _row(context, goal),
                )
              : _row(context, goal),
        ],
      ],
    );
  }

  static String _label(BuildContext context, NextGoal goal) {
    final l10n = AppLocalizations.of(context);
    return switch (goal.kind) {
      NextGoalKind.dailyToday => l10n.nextUpDaily(goal.count),
      NextGoalKind.dailyTomorrow => l10n.nextUpTomorrow(goal.count),
      NextGoalKind.dailyUnlock => l10n.nextUpDailyUnlock(goal.count),
      NextGoalKind.phaseChest => l10n.nextUpPhaseChest(goal.count, phaseName(l10n, goal.phase!)),
      NextGoalKind.outfit => l10n.nextUpOutfit(goal.count),
    };
  }

  Widget _row(BuildContext context, NextGoal goal) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final today = goal.kind == NextGoalKind.dailyToday;
    return Container(
      constraints: BoxConstraints(minHeight: today ? 48 : 40),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: today ? c.surfaceRaised : c.surfaceSunken,
        borderRadius: BorderRadius.circular(Radii.md),
        boxShadow: today ? Elevations.e1.shadows(c.surfaceEdge, c.shadow) : null,
      ),
      child: Row(children: [
        SvgIcon(
          switch (goal.kind) {
            NextGoalKind.dailyToday || NextGoalKind.dailyUnlock => 'music',
            NextGoalKind.dailyTomorrow => 'flame',
            NextGoalKind.phaseChest => 'gift',
            NextGoalKind.outfit => 'hanger',
          },
          size: 20,
          color: c.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_label(context, goal),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.caption.copyWith(color: today ? c.ink : c.inkMuted)),
              if (!today) ...[
                const SizedBox(height: 4),
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: LinearProgressIndicator(
                      value: goal.progress,
                      minHeight: 5,
                      color: c.primary,
                      backgroundColor: c.surface,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (today) SvgIcon('forward', size: 18, color: c.inkMuted),
      ]),
    );
  }
}
