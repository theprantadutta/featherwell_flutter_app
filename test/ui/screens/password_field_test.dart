import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/ui/screens/settings/account_sheets.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required bool obscure}) => tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: appLocalizationsDelegates,
        home: Scaffold(
          body: FeltTextField(controller: TextEditingController(text: 'secret'), label: 'Password', obscure: obscure),
        ),
      ));

  bool hidden(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField)).obscureText;

  testWidgets('the eye shows and hides a password', (tester) async {
    await pump(tester, obscure: true);
    expect(hidden(tester), isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(hidden(tester), isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(hidden(tester), isTrue);
  });

  testWidgets('plain fields have no eye', (tester) async {
    await pump(tester, obscure: false);
    expect(find.byType(IconButton), findsNothing);
  });
}
