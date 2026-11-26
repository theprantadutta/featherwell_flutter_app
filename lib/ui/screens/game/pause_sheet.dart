import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../state/settings.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../felt/felt_pressable.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';

enum PauseAction { resume, restart, home, settings, toggleStats, stressTest, skipLevel }

/// Developer-only: open a showcase level by id.
final class OpenLevel {
  const OpenLevel(this.id);
  final int id;
}

/// Pause (13): sound tiles, Resume/Restart/Home, All settings; dev tools collapsed.
class PauseSheet extends ConsumerStatefulWidget {
  const PauseSheet({
    super.key,
    required this.subtitle,
    required this.showStats,
    this.canSkip = false,
  });

  final String subtitle;
  final bool showStats;

  /// After 3 restarts: "Skip this level" for a rewarded video.
  final bool canSkip;

  @override
  ConsumerState<PauseSheet> createState() => _PauseSheetState();
}

class _PauseSheetState extends ConsumerState<PauseSheet> {
  bool _developerOpen = false;

  void _pop(Object action) => Navigator.of(context).pop(action);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = FeltTextStyles.of(context);
    final colors = FeltColors.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final reduce =
        settings.reduceMotion || MediaQuery.of(context).disableAnimations;

    return FeltModalSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.paused,
            style: text.display.copyWith(color: colors.ink),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            widget.subtitle,
            style: text.body.copyWith(color: colors.inkMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ToggleTile(
                icon: 'music',
                label: l10n.music,
                on: settings.music,
                reduceMotion: reduce,
                onTap: () =>
                    notifier.update((s) => s.copyWith(music: !s.music)),
              ),
              _ToggleTile(
                icon: 'sound',
                label: l10n.soundEffects,
                on: settings.sound,
                reduceMotion: reduce,
                onTap: () =>
                    notifier.update((s) => s.copyWith(sound: !s.sound)),
              ),
              _ToggleTile(
                icon: 'haptics',
                label: l10n.haptics,
                on: settings.haptics,
                reduceMotion: reduce,
                onTap: () =>
                    notifier.update((s) => s.copyWith(haptics: !s.haptics)),
              ),
            ],
          ),
          const SizedBox(height: 22),
          FeltButton(
            label: l10n.resume,
            icon: 'play',
            expand: true,
            reduceMotion: reduce,
            onPressed: () => _pop(PauseAction.resume),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FeltButton(
                  label: l10n.restart,
                  icon: 'restart',
                  variant: FeltButtonVariant.quiet,
                  expand: true,
                  reduceMotion: reduce,
                  onPressed: () => _pop(PauseAction.restart),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FeltButton(
                  label: l10n.home,
                  icon: 'home',
                  variant: FeltButtonVariant.quiet,
                  expand: true,
                  reduceMotion: reduce,
                  onPressed: () => _pop(PauseAction.home),
                ),
              ),
            ],
          ),
          if (widget.canSkip) ...[
            const SizedBox(height: 12),
            FeltButton(
              label: l10n.skipLevel,
              icon: 'video',
              variant: FeltButtonVariant.secondary,
              expand: true,
              reduceMotion: reduce,
              onPressed: () => _pop(PauseAction.skipLevel),
            ),
          ],
          const SizedBox(height: 6),
          Center(
            child: TextButton.icon(
              onPressed: () => _pop(PauseAction.settings),
              icon: SvgIcon('settings', size: 20, color: colors.secondary),
              label: Text(
                l10n.allSettings,
                style: text.label.copyWith(
                  color: colors.secondary,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          if (!const bool.fromEnvironment('dart.vm.product'))
            _developer(l10n, text, colors),
        ],
      ),
    );
  }

  Widget _developer(
    AppLocalizations l10n,
    FeltTextStyles text,
    FeltColors colors,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton(
          onPressed: () => setState(() => _developerOpen = !_developerOpen),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.pauseDeveloper,
                style: text.caption.copyWith(color: colors.inkFaint),
              ),
              const SizedBox(width: 4),
              Transform.rotate(
                angle: _developerOpen ? 1.5708 : 0,
                child: SvgIcon('forward', size: 14, color: colors.inkFaint),
              ),
            ],
          ),
        ),
        if (_developerOpen) ...[
          SwitchListTile(
            dense: true,
            title: Text(l10n.frameStats, style: text.caption),
            value: widget.showStats,
            onChanged: (_) => _pop(PauseAction.toggleStats),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              TextButton(
                onPressed: () => _pop(PauseAction.stressTest),
                child: Text(l10n.stressTest),
              ),
              for (final (id, label) in const [
                (901, 'Twigs'),
                (902, 'Sleepy'),
                (903, 'Eggs'),
                (904, 'Mixed'),
              ])
                TextButton(
                  onPressed: () => _pop(OpenLevel(id)),
                  child: Text(label),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A felt toggle tile (13): lights green when on, label underneath.
class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
    required this.reduceMotion,
  });

  final String icon;
  final String label;
  final bool on;
  final VoidCallback onTap;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    const size = 64.0;
    const radius = 20.0;
    final edge = Color.lerp(c.success, Colors.black, 0.25)!;
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: 92,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FeltPressable(
              onPressed: onTap,
              reduceMotion: reduceMotion,
              builder: (context, depth) {
                final edgeH = 5 - 3 * depth;
                return Padding(
                  padding: EdgeInsets.only(bottom: 5 - edgeH),
                  child: AnimatedContainer(
                    duration: Duration(milliseconds: reduceMotion ? 0 : 240),
                    curve: Curves.easeOut,
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: on ? c.success : c.surfaceSunken,
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: [
                        BoxShadow(
                          color: on ? edge : c.surfaceEdge,
                          offset: Offset(0, edgeH),
                        ),
                      ],
                    ),
                    child: Center(
                      child: SvgIcon(
                        icon,
                        size: 28,
                        color: on ? Colors.white : c.inkFaint,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: text.label.copyWith(color: c.ink, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
