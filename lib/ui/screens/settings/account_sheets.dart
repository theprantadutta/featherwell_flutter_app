import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../services/auth/auth_gateway.dart';
import '../../../state/session.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';

/// A felt text field (sunken well, stitched focus); password fields get a show/hide eye.
class FeltTextField extends StatefulWidget {
  const FeltTextField({
    super.key,
    required this.controller,
    required this.label,
    this.obscure = false,
    this.keyboard,
    this.autofill,
    this.error,
    this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final bool obscure;
  final TextInputType? keyboard;
  final Iterable<String>? autofill;
  final String? error;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  State<FeltTextField> createState() => _FeltTextFieldState();
}

class _FeltTextFieldState extends State<FeltTextField> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hidden = widget.obscure && !_shown;
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: 2),
        );
    return TextField(
      controller: widget.controller,
      obscureText: hidden,
      keyboardType: widget.keyboard,
      autofillHints: widget.autofill,
      autofocus: widget.autofocus,
      autocorrect: false,
      enableSuggestions: !widget.obscure,
      onSubmitted: widget.onSubmitted,
      style: text.body.copyWith(color: c.ink),
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: text.label.copyWith(color: c.inkMuted),
        errorText: widget.error,
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: hidden ? l10n.showPassword : l10n.hidePassword,
                onPressed: () => setState(() => _shown = !_shown),
                icon: SvgIcon(hidden ? 'eye' : 'eye-off', size: 22, color: c.inkMuted),
              )
            : null,
        filled: true,
        fillColor: c.surfaceSunken,
        enabledBorder: border(c.surfaceEdge),
        focusedBorder: border(c.secondary),
        errorBorder: border(c.danger),
        focusedErrorBorder: border(c.danger),
      ),
    );
  }
}

/// Email and password for the review/test accounts we create (no sign-up here).
class EmailSignInSheet extends ConsumerStatefulWidget {
  const EmailSignInSheet({super.key, required this.reduceMotion});
  final bool reduceMotion;

  @override
  ConsumerState<EmailSignInSheet> createState() => _EmailSignInSheetState();
}

class _EmailSignInSheetState extends ConsumerState<EmailSignInSheet> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_email.text.trim().isEmpty || _password.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final outcome = await ref.read(sessionProvider.notifier).signInWithEmail(_email.text, _password.text);
    if (!mounted) return;
    if (outcome == SignInOutcome.linked || outcome == SignInOutcome.switched) {
      Navigator.of(context).pop(outcome);
      return;
    }
    setState(() {
      _busy = false;
      _error = switch (outcome) {
        SignInOutcome.wrongCredentials => l10n.accountWrongCredentials,
        SignInOutcome.offline => l10n.accountSignInOffline,
        _ => l10n.accountSignInFailed,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return FeltModalSheet(
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: SvgIcon('mail', size: 34, color: c.secondary)),
            const SizedBox(height: 10),
            Text(l10n.emailSignInTitle, textAlign: TextAlign.center, style: text.title.copyWith(color: c.ink)),
            const SizedBox(height: 6),
            Text(l10n.emailSignInBody,
                textAlign: TextAlign.center, style: text.body.copyWith(color: c.inkMuted)),
            const SizedBox(height: 16),
            FeltTextField(
              controller: _email,
              label: l10n.emailLabel,
              keyboard: TextInputType.emailAddress,
              autofill: const [AutofillHints.email],
            ),
            const SizedBox(height: 12),
            FeltTextField(
              controller: _password,
              label: l10n.passwordLabel,
              obscure: true,
              autofill: const [AutofillHints.password],
              error: _error,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 18),
            FeltButton(
              label: l10n.emailSignInButton,
              expand: true,
              busy: _busy,
              reduceMotion: widget.reduceMotion,
              onPressed: _busy ? null : _submit,
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
                child: Text(l10n.commonCancel, style: text.label.copyWith(color: c.inkMuted)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `PUT users/me/username` with the server's rules (taken, filtered) shown inline.
class UsernameSheet extends ConsumerStatefulWidget {
  const UsernameSheet({super.key, required this.current, required this.reduceMotion});
  final String current;
  final bool reduceMotion;

  @override
  ConsumerState<UsernameSheet> createState() => _UsernameSheetState();
}

class _UsernameSheetState extends ConsumerState<UsernameSheet> {
  late final _name = TextEditingController(text: widget.current);
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  static final _shape = RegExp(r'^[A-Za-z][A-Za-z0-9_]{2,19}$');

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name == widget.current) {
      Navigator.of(context).pop();
      return;
    }
    if (!_shape.hasMatch(name)) {
      setState(() => _error = l10n.usernameHint);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final problem = await ref.read(sessionProvider.notifier).setUsername(name);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = switch (problem) {
        'taken' => l10n.usernameTaken,
        'invalid' => l10n.usernameInvalid,
        'offline' => l10n.accountSignInOffline,
        _ => l10n.accountSignInFailed,
      };
    });
  }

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
          Center(child: SvgIcon('person', size: 34, color: c.secondary)),
          const SizedBox(height: 10),
          Text(l10n.usernameTitle, textAlign: TextAlign.center, style: text.title.copyWith(color: c.ink)),
          const SizedBox(height: 6),
          Text(l10n.usernameHint, textAlign: TextAlign.center, style: text.caption.copyWith(color: c.inkMuted)),
          const SizedBox(height: 16),
          FeltTextField(
            controller: _name,
            label: l10n.accountUsername,
            error: _error,
            autofocus: true,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 18),
          FeltButton(
            label: l10n.commonSave,
            expand: true,
            busy: _busy,
            reduceMotion: widget.reduceMotion,
            onPressed: _busy ? null : _save,
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: _busy ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.commonCancel, style: text.label.copyWith(color: c.inkMuted)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the username sheet; true when a new name was saved.
Future<bool> editUsername(BuildContext context, WidgetRef ref, {required bool reduceMotion}) async {
  final current = ref.read(sessionProvider).user?.username ?? '';
  final saved = await showFeltModal<bool>(
    context,
    reduceMotion: reduceMotion,
    barrierDismissible: true,
    builder: (_) => UsernameSheet(current: current, reduceMotion: reduceMotion),
  );
  return saved == true;
}
