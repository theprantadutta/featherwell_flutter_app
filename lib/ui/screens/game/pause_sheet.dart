import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../state/settings.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../felt/stitch_border.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';

enum PauseAction { resume, restart, home, settings, toggleStats, stressTest }

/// Developer-only: open a showcase level by id.
final class OpenLevel {
  const OpenLevel(this.id);
  final int id;
}

/// Pause (13-pause): Music / Sound / Haptics tiles, Resume, Restart, Home and
/// a link to all settings. Developer rows only outside release builds.
class PauseSheet extends ConsumerWidget {
  const PauseSheet({
    super.key,
    required this.subtitle,
    required this.showStats,
  });

  final String subtitle;
  final bool showStats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = FeltTextStyles.of(context);
    final colors = FeltColors.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return FeltModalSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.paused, style: text.title, textAlign: TextAlign.center),
          Text(subtitle,
              style: text.bodyS.copyWith(color: colors.inkMuted),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Tile(
                  icon: 'music',
                  label: l10n.music,
                  on: settings.music,
                  onTap: () => notifier.update((s) => s.copyWith(music: !s.music)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Tile(
                  icon: 'sound',
                  label: l10n.soundEffects,
                  on: settings.sound,
                  onTap: () => notifier.update((s) => s.copyWith(sound: !s.sound)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Tile(
                  icon: 'haptics',
                  label: l10n.haptics,
                  on: settings.haptics,
                  onTap: () =>
                      notifier.update((s) => s.copyWith(haptics: !s.haptics)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FeltButton(
            label: l10n.resume,
            expand: true,
            onPressed: () => Navigator.of(context).pop(PauseAction.resume),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FeltButton(
                  label: l10n.restart,
                  variant: FeltButtonVariant.quiet,
                  onPressed: () => Navigator.of(context).pop(PauseAction.restart),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FeltButton(
                  label: l10n.home,
                  variant: FeltButtonVariant.quiet,
                  onPressed: () => Navigator.of(context).pop(PauseAction.home),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(PauseAction.settings),
            child: Text(l10n.allSettings,
                style: text.label.copyWith(color: colors.secondary)),
          ),
          if (!const bool.fromEnvironment('dart.vm.product')) ...[
            const Divider(),
            SwitchListTile(
              dense: true,
              title: Text(l10n.frameStats, style: text.caption),
              value: showStats,
              onChanged: (_) => Navigator.of(context).pop(PauseAction.toggleStats),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(PauseAction.stressTest),
                  child: Text(l10n.stressTest),
                ),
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
        ],
      ),
    );
  }
}

/// A felt toggle tile: icon + label, lit when on.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
          height: 86,
          decoration: BoxDecoration(
            color: on ? c.success : c.surfaceSunken,
            borderRadius: BorderRadius.circular(18),
          ),
          child: CustomPaint(
            foregroundPainter: StitchBorderPainter(
              color: on ? c.stitchOnColor.withValues(alpha: 0.6) : c.stitch,
              outerRadius: 18,
              inset: 5,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgIcon(icon, size: 26, color: on ? c.onPrimary : c.inkMuted),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label,
                        maxLines: 1,
                        style: text.caption
                            .copyWith(color: on ? c.onPrimary : c.ink)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
