import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../state/links.dart';
import '../../state/online.dart';
import '../../state/updates.dart';
import '../felt/felt_button.dart';
import '../felt/felt_card.dart';
import '../felt/svg_icon.dart';
import '../theme/app_theme.dart';

/// The store page, through the permanent share link (it picks Play or the App Store).
const updateUrl = 'https://featherwell.pranta.dev/get?src=update';

/// The update check's answer: a dismissible card for a newer build, a blocking
/// screen when this build is no longer supported.
class AppUpdateBanner extends ConsumerWidget {
  const AppUpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider);
    if (update is UpToDate) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    void open() => ref.read(linkLauncherProvider).open(updateUrl);
    // Android tries Play's own update first; the store page is the fallback.
    Future<void> required() async {
      if (await ref.read(playUpdateControllerProvider).required()) return;
      open();
    }

    if (update is UpdateRequired) {
      return ColoredBox(
        color: c.bg,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgIcon('restore', size: 44, color: c.secondary),
                  const SizedBox(height: 14),
                  Text(update.message ?? l10n.updateRequired,
                      textAlign: TextAlign.center, style: text.title.copyWith(color: c.ink)),
                  const SizedBox(height: 22),
                  FeltButton(label: l10n.updateButton, icon: 'play', expand: true, onPressed: required),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final message = (update as UpdateAvailable).message ?? l10n.updateAvailable;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: FeltCard(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              child: Row(
                children: [
                  SvgIcon('restore', size: 22, color: c.secondary),
                  const SizedBox(width: 10),
                  Expanded(child: Text(message, style: text.label.copyWith(color: c.ink))),
                  TextButton(
                    onPressed: () => ref.read(appUpdateProvider.notifier).dismiss(),
                    child: Text(l10n.updateLater, style: text.label.copyWith(color: c.inkMuted)),
                  ),
                  TextButton(
                    onPressed: open,
                    child: Text(l10n.updateButton, style: text.label.copyWith(color: c.secondary)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
