import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../state/reminders/reminders_controller.dart';
import '../felt/felt_button.dart';
import '../felt/felt_modal.dart';
import '../felt/svg_icon.dart';
import '../theme/app_theme.dart';

/// Debug/profile only: `--dart-define=REMINDER_ASK_NOW=true` makes the soft ask due on any completion.
const kReminderAskNow =
    bool.fromEnvironment('REMINDER_ASK_NOW') && !bool.fromEnvironment('dart.vm.product');

/// The soft ask at a good moment ([source] says which); true when it showed.
Future<bool> maybeAskForReminders(
  BuildContext context,
  WidgetRef ref, {
  required String source,
  required bool reduceMotion,
}) async {
  final reminders = ref.read(remindersProvider);
  if (!kReminderAskNow && !reminders.askDue(DateTime.now())) return false;
  final accepted = await showFeltModal<bool>(
    context,
    reduceMotion: reduceMotion,
    builder: (_) => ReminderAskSheet(reduceMotion: reduceMotion),
  );
  await reminders.answerAsk(accepted: accepted ?? false, source: source);
  return true;
}

/// "Want a gentle nudge?": Remind me shows the OS prompt, Not now waits a week.
class ReminderAskSheet extends StatelessWidget {
  const ReminderAskSheet({super.key, required this.reduceMotion});

  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return FeltModalSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: SvgIcon('calendar', size: 36, color: c.secondary)),
          const SizedBox(height: 10),
          Text(l10n.reminderAskTitle,
              textAlign: TextAlign.center, style: text.title.copyWith(color: c.ink)),
          const SizedBox(height: 10),
          Text(l10n.reminderAskBody,
              textAlign: TextAlign.center, style: text.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: 20),
          FeltButton(
            label: l10n.reminderAskYes,
            expand: true,
            reduceMotion: reduceMotion,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 10),
          FeltButton(
            label: l10n.reminderAskNo,
            variant: FeltButtonVariant.quiet,
            expand: true,
            reduceMotion: reduceMotion,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
