import 'dart:convert';
import 'dart:io';

import 'package:featherwell_flutter_app/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) => {for (final k in arb.keys) if (!k.startsWith('@')) k};

// A variable either stands alone or opens a plural block.
Set<String> _variables(String text) =>
    {for (final m in RegExp(r'\{(\w+)(?=\}|,\s*plural)').allMatches(text)) m[1]!};

void main() {
  final english = _arb('en');
  final languages = [for (final l in AppLocalizations.supportedLocales) l.languageCode];

  test('the platforms list the same languages as the app', () {
    final ios = File('ios/Runner/Info.plist').readAsStringSync();
    final listed = RegExp(r'CFBundleLocalizations</key>\s*<array>(.*?)</array>', dotAll: true).firstMatch(ios)![1]!;
    expect({for (final m in RegExp('<string>(.*?)</string>').allMatches(listed)) m[1]}, languages.toSet());
    // Without this key iOS hides Settings > Featherwell > Language on phones with a single language.
    expect(ios, matches(RegExp(r'UIPrefersShowingLanguageSettings</key>\s*<true/>')));
    final android = File('android/app/src/main/res/xml/locales_config.xml').readAsStringSync();
    expect({for (final m in RegExp('android:name="(.*?)"').allMatches(android)) m[1]}, languages.toSet());
  });

  for (final lang in languages.where((l) => l != 'en')) {
    test('$lang has every string with the same variables', () {
      final arb = _arb(lang);
      expect(_keys(arb), _keys(english));
      for (final key in _keys(english)) {
        expect(_variables(arb[key] as String), _variables(english[key] as String), reason: key);
      }
    });
  }

  test('plurals follow each language', () async {
    await initializeDateFormatting();
    for (final l in AppLocalizations.supportedLocales) {
      final strings = lookupAppLocalizations(l);
      for (final n in [1, 2, 5, 21, 22, 1240]) {
        final digits = RegExp(r'\d+').allMatches(strings.birdbookFeathers(n).replaceAll(RegExp(r'[.,\s]'), ''));
        expect(digits.map((m) => m[0]), ['$n'], reason: '${l.languageCode} $n: ${strings.birdbookFeathers(n)}');
      }
      expect(DateFormat.MMMMEEEEd(l.languageCode).format(DateTime(2026, 12, 20)), isNotEmpty);
    }
    final ru = lookupAppLocalizations(AppLocalizations.supportedLocales.firstWhere((l) => l.languageCode == 'ru'));
    expect({for (final n in [1, 2, 5]) ru.birdbookFeathers(n).replaceAll('$n', '')}, hasLength(3));
  });
}
