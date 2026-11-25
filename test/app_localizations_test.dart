import 'package:featherwell_flutter_app/l10n/generated/app_localizations.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('English strings resolve with material_ui localizations',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Text(AppLocalizations.of(context).tagline),
      ),
    ));
    expect(find.text('Bird Sort Puzzle'), findsOneWidget);
    final material = MaterialLocalizations.of(tester.element(find.byType(Text)));
    expect(material.okButtonLabel, isNotEmpty);
  });
}
