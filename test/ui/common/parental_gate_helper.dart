import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _question = RegExp(r'^What is (\d+) × (\d+)\?$');

/// Reads the gate's question and taps the right (or a wrong) answer.
Future<void> answerParentalGate(WidgetTester tester, {bool correctly = true}) async {
  final text = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .firstWhere(_question.hasMatch);
  final m = _question.firstMatch(text)!;
  final answer = int.parse(m[1]!) * int.parse(m[2]!);
  final options = [
    for (final t in tester.widgetList<Text>(find.byType(Text)))
      ?int.tryParse(t.data ?? ''),
  ];
  final pick = correctly ? answer : options.firstWhere((n) => n != answer);
  await tester.tap(find.text('$pick'));
}
