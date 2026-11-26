import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/l10n/generated/app_localizations_en.dart';
import 'package:featherwell_flutter_app/ui/screens/birdbook/fact_rotation.dart';
import 'package:featherwell_flutter_app/ui/screens/birdbook/species_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l = AppLocalizationsEn();

  test('every species has ten distinct facts', () {
    final all = <String>{};
    for (final s in Species.values) {
      final facts = speciesFacts(l, s);
      expect(facts.toSet(), hasLength(10), reason: s.name);
      expect(facts.every((f) => f.trim().isNotEmpty), isTrue);
      all.addAll(facts);
    }
    expect(all, hasLength(60));
  });

  test('ten visits show ten different facts', () {
    for (final s in Species.values) {
      final seen = {for (var i = 0; i < 10; i++) FactRotation.take(s, 10)};
      expect(seen, hasLength(10), reason: s.name);
    }
  });
}
