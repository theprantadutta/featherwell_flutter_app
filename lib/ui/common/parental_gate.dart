import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../state/settings.dart';
import '../felt/felt_button.dart';
import '../felt/felt_modal.dart';
import '../theme/app_theme.dart';

/// A grown-up check before anything that leaves the game, spends money or erases
/// data. True only when the right answer is picked; a wrong one closes it.
Future<bool> showParentalGate(BuildContext context, {Random? random}) async {
  final settings = ProviderScope.containerOf(context, listen: false).read(settingsProvider);
  final reduce = settings.reduceMotion || MediaQuery.of(context).disableAnimations;
  final question = ParentalQuestion.random(random ?? Random());
  final passed = await showFeltModal<bool>(
    context,
    reduceMotion: reduce,
    barrierDismissible: true,
    builder: (_) => _ParentalGateSheet(question: question, reduceMotion: reduce),
  );
  return passed ?? false;
}

/// A two-digit multiplication with four distinct two-digit choices.
final class ParentalQuestion {
  const ParentalQuestion(this.a, this.b, this.choices);

  factory ParentalQuestion.random(Random random) {
    final a = 6 + random.nextInt(4);
    final b = 6 + random.nextInt(4);
    final answer = a * b;
    final choices = <int>{answer};
    const offsets = [-10, -9, -8, -7, -6, -3, -2, 2, 3, 6, 7, 8, 9, 10];
    while (choices.length < 4) {
      final c = answer + offsets[random.nextInt(offsets.length)];
      if (c >= 10 && c <= 99) choices.add(c);
    }
    return ParentalQuestion(a, b, choices.toList()..shuffle(random));
  }

  final int a;
  final int b;
  final List<int> choices;
  int get answer => a * b;
}

class _ParentalGateSheet extends StatelessWidget {
  const _ParentalGateSheet({required this.question, required this.reduceMotion});

  final ParentalQuestion question;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    Widget choice(int value) => Expanded(
          child: Semantics(
            button: true,
            label: l10n.parentalGateAnswer('$value'),
            excludeSemantics: true,
            child: FeltButton(
              label: '$value',
              variant: FeltButtonVariant.quiet,
              expand: true,
              reduceMotion: reduceMotion,
              onPressed: () => Navigator.of(context).pop(value == question.answer),
            ),
          ),
        );
    final q = question.choices;
    return FeltModalSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.parentalGateTitle,
              textAlign: TextAlign.center, style: text.title.copyWith(color: c.ink)),
          const SizedBox(height: 6),
          Text(l10n.parentalGateBody,
              textAlign: TextAlign.center, style: text.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: 18),
          Semantics(
            header: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.parentalGateQuestion('${question.a}', '${question.b}'),
                  style: text.display.copyWith(color: c.ink)),
            ),
          ),
          const SizedBox(height: 18),
          Row(children: [choice(q[0]), const SizedBox(width: 12), choice(q[1])]),
          const SizedBox(height: 12),
          Row(children: [choice(q[2]), const SizedBox(width: 12), choice(q[3])]),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.parentalGateCancel,
                  style: text.label.copyWith(color: c.secondary, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
