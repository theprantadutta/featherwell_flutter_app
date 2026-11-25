import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../state/settings.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../theme/app_theme.dart';

enum PauseAction { resume, restart, toggleStats, stressTest }

/// Developer-only: open a showcase level by id.
final class OpenLevel {
  const OpenLevel(this.id);
  final int id;
}

/// Pause: resume, restart and the quick settings. Developer rows are only
/// shown outside release builds.
class PauseSheet extends ConsumerWidget {
  const PauseSheet({super.key, required this.levelNumber, required this.showStats});

  final int levelNumber;
  final bool showStats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = FeltTextStyles.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    Widget toggle(String label, bool value, Settings Function(bool) change) =>
        SwitchListTile(
          dense: true,
          title: Text(label, style: text.label),
          value: value,
          onChanged: (v) => notifier.update((_) => change(v)),
        );

    return FeltModalSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.paused, style: text.title, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          toggle(l10n.music, settings.music, (v) => settings.copyWith(music: v)),
          toggle(l10n.soundEffects, settings.sound,
              (v) => settings.copyWith(sound: v)),
          toggle(l10n.haptics, settings.haptics,
              (v) => settings.copyWith(haptics: v)),
          toggle(l10n.boldSilhouettes, settings.boldSilhouettes,
              (v) => settings.copyWith(boldSilhouettes: v)),
          toggle(l10n.reduceMotion, settings.reduceMotion,
              (v) => settings.copyWith(reduceMotion: v)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: SegmentedButton<ThemeChoice>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: ThemeChoice.light, label: Text(l10n.themeLight)),
                ButtonSegment(value: ThemeChoice.dark, label: Text(l10n.themeDark)),
                ButtonSegment(value: ThemeChoice.system, label: Text(l10n.themeSystem)),
              ],
              selected: {settings.theme},
              onSelectionChanged: (s) =>
                  notifier.update((x) => x.copyWith(theme: s.first)),
            ),
          ),
          if (!const bool.fromEnvironment('dart.vm.product')) ...[
            toggle(l10n.frameStats, showStats, (_) {
              Navigator.of(context).pop(PauseAction.toggleStats);
              return settings;
            }),
            TextButton(
              onPressed: () => Navigator.of(context).pop(PauseAction.stressTest),
              child: Text(l10n.stressTest),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              children: [
                for (final (id, label) in const [
                  (901, 'Twigs'), (902, 'Sleepy'), (903, 'Eggs'), (904, 'Mixed'),
                ])
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(OpenLevel(id)),
                    child: Text(label),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          FeltButton(
            label: l10n.resume,
            expand: true,
            onPressed: () => Navigator.of(context).pop(PauseAction.resume),
          ),
          const SizedBox(height: 10),
          FeltButton(
            label: l10n.restart,
            variant: FeltButtonVariant.quiet,
            expand: true,
            onPressed: () => Navigator.of(context).pop(PauseAction.restart),
          ),
        ],
      ),
    );
  }
}
