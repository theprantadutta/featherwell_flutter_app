import 'dart:math';

import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/ui/common/parental_gate.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'parental_gate_helper.dart';

Future<bool?> _run(WidgetTester tester, {required bool correctly}) async {
  bool? result;
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: appLocalizationsDelegates,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async => result = await showParentalGate(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(find.text('Ask a grown-up'), findsOneWidget);
  await answerParentalGate(tester, correctly: correctly);
  await tester.pumpAndSettle();
  expect(find.text('Ask a grown-up'), findsNothing);
  return result;
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('the right answer passes', (tester) async {
    expect(await _run(tester, correctly: true), isTrue);
  });

  testWidgets('a wrong answer blocks', (tester) async {
    expect(await _run(tester, correctly: false), isFalse);
  });

  test('questions are two-digit products with four distinct two-digit choices', () {
    final random = Random(7);
    for (var i = 0; i < 500; i++) {
      final q = ParentalQuestion.random(random);
      expect(q.answer, inInclusiveRange(10, 99));
      expect(q.choices.toSet(), hasLength(4));
      expect(q.choices, contains(q.answer));
      for (final c in q.choices) {
        expect(c, inInclusiveRange(10, 99));
      }
    }
  });
}
