import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:package_info_plus/package_info_plus.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../state/analytics.dart';
import '../../../state/display.dart';
import '../../../state/review.dart';
import '../../../state/account.dart';
import '../../../state/settings.dart';
import '../../common/content_width.dart';
import '../../common/felt_snack.dart';
import '../../../state/ads.dart';
import '../../common/brand_logo.dart';
import '../../common/links.dart';
import '../../common/open_link.dart';
import '../../common/screen_header.dart';
import '../../felt/felt_card.dart';
import '../../felt/felt_modal.dart';
import '../../felt/felt_segmented.dart';
import '../../felt/felt_toggle.dart';
import '../../felt/svg_icon.dart';
import '../../routing/router.dart';
import '../../theme/app_theme.dart';
import '../store/purchase_feedback.dart';
import '../../../services/account/account_service.dart';
import '../../../services/analytics/game_events.dart';
import '../../../services/auth/auth_gateway.dart';
import '../../../state/online.dart';
import '../../../state/session.dart';
import '../../share/share_app.dart';
import 'account_sheets.dart';
import 'delete_data_sheet.dart';
import '../../../state/reminders/reminders_controller.dart';
import '../../common/locale_text.dart';

final _packageInfoProvider =
    FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform());

/// Settings (18): sound, look, help and account, all persisted.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final reduce =
        settings.reduceMotion || MediaQuery.of(context).disableAnimations;
    final info = ref.watch(_packageInfoProvider).value;

    Widget toggleRow(String icon, String label, bool value,
            Settings Function(bool) change,
            {String? hint}) =>
        _Row(
          icon: icon,
          label: label,
          hint: hint,
          trailing: FeltToggle(
            value: value,
            semanticLabel: label,
            reduceMotion: reduce,
            onChanged: (v) => notifier.update((_) => change(v)),
          ),
        );

    return Scaffold(
      backgroundColor: c.bg,
      body: ContentWidth(child: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: l10n.settingsTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  _Section(l10n.settingsSound),
                  _Group(children: [
                    toggleRow('music', l10n.music, settings.music,
                        (v) => settings.copyWith(music: v)),
                    toggleRow('sound', l10n.soundEffects, settings.sound,
                        (v) => settings.copyWith(sound: v)),
                    toggleRow('haptics', l10n.haptics, settings.haptics,
                        (v) => settings.copyWith(haptics: v)),
                    _Row(
                      icon: 'calendar',
                      label: l10n.settingsReminders,
                      hint: l10n.settingsRemindersSubtitle,
                      trailing: FeltToggle(
                        value: settings.reminders,
                        semanticLabel: l10n.settingsReminders,
                        reduceMotion: reduce,
                        onChanged: (v) async {
                          final ok = await ref.read(remindersProvider).setEnabled(v);
                          if (!ok && context.mounted) {
                            showFeltSnack(context, l10n.settingsRemindersBlocked);
                          }
                        },
                      ),
                    ),
                  ]),
                  _Section(l10n.settingsLook),
                  _Group(children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.theme, style: text.label.copyWith(fontSize: 15)),
                          const SizedBox(height: 8),
                          FeltSegmented<ThemeChoice>(
                            selected: settings.theme,
                            onChanged: (t) =>
                                notifier.update((s) => s.copyWith(theme: t)),
                            segments: [
                              FeltSegment(
                                  value: ThemeChoice.light,
                                  label: l10n.themeLight,
                                  icon: 'sun'),
                              FeltSegment(
                                  value: ThemeChoice.dark,
                                  label: l10n.themeDark,
                                  icon: 'moon'),
                              FeltSegment(
                                  value: ThemeChoice.system,
                                  label: l10n.themeSystem,
                                  icon: 'system'),
                            ],
                          ),
                        ],
                      ),
                    ),
                    toggleRow('eye', l10n.boldSilhouettes, settings.boldSilhouettes,
                        (v) => settings.copyWith(boldSilhouettes: v),
                        hint: l10n.settingsBoldHint),
                    toggleRow('motion', l10n.reduceMotion, settings.reduceMotion,
                        (v) => settings.copyWith(reduceMotion: v),
                        hint: l10n.settingsReduceHint),
                    if (ref.watch(canGoFasterProvider).value ?? false)
                      toggleRow('speed', l10n.settingsSmoothMotion, settings.highRefreshRate,
                          (v) => settings.copyWith(highRefreshRate: v),
                          hint: l10n.settingsSmoothMotionHint),
                  ]),
                  _Section(l10n.settingsHelp),
                  _Group(children: [
                    _Row(
                      icon: 'info',
                      label: l10n.settingsHowToPlay,
                      onTap: () => context.push(Routes.howToPlay),
                    ),
                    _Row(
                      icon: 'mail',
                      label: l10n.settingsContact,
                      onTap: () => openContactEmail(context, ref),
                    ),
                    _Row(
                      icon: 'share',
                      label: l10n.settingsShare,
                      onTap: () {
                        unawaited(ref.read(analyticsProvider).shareApp());
                        unawaited(shareApp(l10n));
                      },
                    ),
                    _Row(
                      icon: 'star',
                      label: l10n.settingsRate,
                      onTap: () => ref.read(reviewControllerProvider).openStorePage(),
                    ),
                  ]),
                  _Section(l10n.settingsAccount),
                  _Group(children: [
                    ..._accountRows(context, ref, l10n, reduce),
                    _Row(
                      icon: 'restore',
                      label: l10n.settingsRestore,
                      onTap: () => restorePurchases(context, ref),
                    ),
                    _Row(
                      icon: 'shield',
                      label: l10n.settingsPrivacy,
                      onTap: () => openLink(context, ref, privacyPolicyUrl),
                    ),
                    _Row(
                      icon: 'book',
                      label: l10n.settingsTerms,
                      onTap: () => openLink(context, ref, termsOfServiceUrl),
                    ),
                    if (ref.read(adsProvider).privacyOptionsRequired)
                      _Row(
                        icon: 'eye',
                        label: l10n.settingsPrivacyChoices,
                        hint: l10n.settingsPrivacyChoicesSub,
                        onTap: () => ref.read(adsProvider).showPrivacyOptions(),
                      ),
                    _Row(
                      icon: 'trash',
                      label: l10n.settingsDeleteData,
                      danger: true,
                      onTap: () => _deleteData(context, ref, reduce),
                    ),
                  ]),
                  const SizedBox(height: 22),
                  Center(child: BrandLockup(width: 140, semanticLabel: l10n.appTitle)),
                  const SizedBox(height: 8),
                  if (info != null)
                    Text(
                      l10n.settingsVersion(info.version, info.buildNumber),
                      textAlign: TextAlign.center,
                      style: text.caption.copyWith(color: c.inkMuted),
                    ),
                ],
              ),
            ),
          ],
        ),
      )),
    );
  }
}

/// Google and email sign-in, the leaderboard name and sign-out (Settings → Account).
/// The signed-in title and subtitle: the profile name over the email, or the email alone.
(String name, String? hint) accountIdentity(ApiUser user) {
  final display = user.displayName?.trim();
  if (display != null && display.isNotEmpty) return (display, user.email);
  return (user.email ?? user.username, null);
}

List<Widget> _accountRows(BuildContext context, WidgetRef ref, AppLocalizations l10n, bool reduce) {
  final session = ref.watch(sessionProvider);
  final user = session.user;
  if (ref.read(authGatewayProvider) == null) return const [];
  final status = switch (session.status) {
    SessionStatus.offline => l10n.accountOffline,
    SessionStatus.starting => l10n.accountConnecting,
    SessionStatus.online => null,
  };
  if (session.signedIn) {
    final (name, hint) = accountIdentity(user!);
    return [
      _Row(icon: 'person', label: l10n.accountSignedInAs(name), hint: hint),
      _Row(
        icon: 'star',
        label: l10n.accountUsername,
        hint: user.username,
        onTap: () => _editName(context, ref, l10n, reduce),
      ),
      _Row(
        icon: 'back',
        label: l10n.accountSignOut,
        hint: l10n.accountSignOutSub,
        onTap: session.busy ? null : () => _signOut(context, ref, l10n),
      ),
    ];
  }
  // The account switch and first sync take a few seconds after the Google sheet closes.
  final spinner = SizedBox(
    width: 20,
    height: 20,
    child: CircularProgressIndicator(strokeWidth: 2.4, color: FeltColors.of(context).inkMuted),
  );
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  return [
    if (ios)
      _Row(
        icon: 'person',
        label: l10n.accountSignInApple,
        hint: session.busy ? l10n.accountSigningIn : status ?? l10n.accountSignInGoogleSub,
        trailing: session.busy ? spinner : null,
        onTap: session.busy ? null : () => _signInApple(context, ref, l10n),
      ),
    _Row(
      icon: 'person',
      label: l10n.accountSignInGoogle,
      hint: ios ? null : (session.busy ? l10n.accountSigningIn : status ?? l10n.accountSignInGoogleSub),
      trailing: session.busy && !ios ? spinner : null,
      onTap: session.busy ? null : () => _signInGoogle(context, ref, l10n),
    ),
    _Row(
      icon: 'mail',
      label: l10n.accountSignInEmail,
      onTap: session.busy ? null : () => _signInEmail(context, ref, l10n, reduce),
    ),
    if (session.online)
      _Row(
        icon: 'star',
        label: l10n.accountUsername,
        hint: user!.username,
        onTap: () => _editName(context, ref, l10n, reduce),
      ),
  ];
}

void _toastFor(BuildContext context, AppLocalizations l10n, SignInOutcome outcome) {
  final message = switch (outcome) {
    SignInOutcome.linked || SignInOutcome.switched => l10n.accountSignedIn,
    SignInOutcome.canceled => l10n.accountSignInCanceled,
    SignInOutcome.offline => l10n.accountSignInOffline,
    SignInOutcome.wrongCredentials || SignInOutcome.failed => l10n.accountSignInFailed,
  };
  showFeltSnack(context, message);
}

Future<void> _signInGoogle(BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
  final outcome = await ref.read(sessionProvider.notifier).signInWithGoogle();
  if (context.mounted) _toastFor(context, l10n, outcome);
}

Future<void> _signInApple(BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
  final outcome = await ref.read(sessionProvider.notifier).signInWithApple();
  if (context.mounted) _toastFor(context, l10n, outcome);
}

Future<void> _signInEmail(BuildContext context, WidgetRef ref, AppLocalizations l10n, bool reduce) async {
  final outcome = await showFeltModal<SignInOutcome>(
    context,
    reduceMotion: reduce,
    barrierDismissible: true,
    builder: (_) => EmailSignInSheet(reduceMotion: reduce),
  );
  if (outcome != null && context.mounted) _toastFor(context, l10n, outcome);
}

Future<void> _editName(BuildContext context, WidgetRef ref, AppLocalizations l10n, bool reduce) async {
  if (await editUsername(context, ref, reduceMotion: reduce) && context.mounted) {
    showFeltSnack(context, l10n.usernameSaved);
  }
}

Future<void> _signOut(BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
  final online = ref.read(onlineProvider);
  await ref.read(sessionProvider.notifier).signOut(beforeSignOut: online.unregisterPushToken);
  if (context.mounted) showFeltSnack(context, l10n.accountSignedOut);
}

/// Confirm, erase everything (online account first), then start fresh at level 1.
Future<void> _deleteData(BuildContext context, WidgetRef ref, bool reduce) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showFeltModal<bool>(
    context,
    reduceMotion: reduce,
    barrierDismissible: true,
    builder: (_) => DeleteDataSheet(reduceMotion: reduce),
  );
  if (confirmed != true || !context.mounted) return;
  final result = await ref.read(dataEraserProvider).eraseEverything();
  if (!context.mounted || result == AccountDeletionResult.canceled) return;
  showFeltSnack(context, l10n.deleteDataDone);
  context.go(Routes.play);
}

class _Section extends StatelessWidget {
  const _Section(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 18, 6, 8),
        child: Text(upperFor(context, label),
            style: FeltTextStyles.of(context).overline),
      );
}

/// A card of rows separated by stitched dividers.
class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    return FeltCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: c.stitch.withValues(alpha: 0.5),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    this.hint,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final bool danger;
  final String icon;
  final String label;
  final String? hint;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.surfaceSunken,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: SvgIcon(icon, size: 20, color: danger ? c.danger : c.inkMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.label.copyWith(
                            fontSize: 15, color: danger ? c.danger : null)),
                    if (hint != null)
                      Text(hint!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.caption.copyWith(color: c.inkMuted)),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                SvgIcon('forward', size: 20, color: c.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}
