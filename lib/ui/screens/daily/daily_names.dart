import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../birdbook/species_text.dart';

int _dateSeed(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// The day's lead instrument: a date-seeded pick among the birds in the puzzle.
Species leadSpecies(DateTime date, Iterable<Species> present) {
  final list = present.toSet().toList()..sort((a, b) => a.index - b.index);
  if (list.isEmpty) return Species.robin;
  return list[_dateSeed(date) % list.length];
}

/// A friendly, deterministic song name such as "Morning Harp Song".
String dailySongName(AppLocalizations l, DateTime date, Species lead) {
  final words = [
    l.dailyWordMorning,
    l.dailyWordMoonlit,
    l.dailyWordSunny,
    l.dailyWordRainy,
    l.dailyWordGentle,
    l.dailyWordDewy,
    l.dailyWordBreezy,
    l.dailyWordStarlit,
    l.dailyWordCozy,
    l.dailyWordGolden,
    l.dailyWordMisty,
    l.dailyWordTwilight,
  ];
  final word = words[(_dateSeed(date) * 7 + 3) % words.length];
  return l.dailySongName(word, instrumentName(l, lead));
}

/// Parses a puzzle id ('yyyy-MM-dd') back into a local date.
DateTime? puzzleDate(String id) {
  final parts = id.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]), m = int.tryParse(parts[1]), d = int.tryParse(parts[2]);
  return y == null || m == null || d == null ? null : DateTime(y, m, d);
}
