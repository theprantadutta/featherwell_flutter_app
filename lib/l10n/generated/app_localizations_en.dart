// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Bird Sort Puzzle';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Level song: $count of $total instruments playing';
  }

  @override
  String flockTitle(String species) {
    return '$species flock!';
  }

  @override
  String joinsTheSong(String instrument) {
    return '$instrument joins the song';
  }

  @override
  String levelTitle(int number) {
    return 'Level $number';
  }

  @override
  String get speciesRobin => 'Robin';

  @override
  String get speciesBluebird => 'Bluebird';

  @override
  String get speciesFinch => 'Finch';

  @override
  String get speciesParakeet => 'Parakeet';

  @override
  String get speciesCardinal => 'Cardinal';

  @override
  String get speciesOwl => 'Owl';

  @override
  String get instrumentFlute => 'Flute';

  @override
  String get instrumentHarp => 'Harp';

  @override
  String get instrumentGlockenspiel => 'Glockenspiel';

  @override
  String get instrumentMarimba => 'Marimba';

  @override
  String get instrumentStrings => 'Strings';

  @override
  String get instrumentClarinet => 'Clarinet';

  @override
  String get biomeMeadow => 'Sunny Meadow';

  @override
  String get biomeBlossom => 'Blossom Grove';

  @override
  String get biomeAutumn => 'Autumn Woods';

  @override
  String get pause => 'Pause';

  @override
  String get restartLevel => 'Restart level';

  @override
  String get undo => 'Undo';

  @override
  String get hint => 'Hint';

  @override
  String get paused => 'Paused';

  @override
  String get resume => 'Resume';

  @override
  String get restart => 'Restart';

  @override
  String get music => 'Music';

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get haptics => 'Haptics';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get boldSilhouettes => 'Bold silhouettes';

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get frameStats => 'Frame timing overlay';

  @override
  String get stressTest => 'Stress test (40 birds)';

  @override
  String levelComplete(int number) {
    return 'Level $number complete!';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 stars at $moves moves or fewer';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Next';

  @override
  String get replay => 'Replay';

  @override
  String get noMovesLeft => 'No moves left';

  @override
  String get stuckBody => 'Pick a way out:';

  @override
  String get undoLastMove => 'Undo last move';

  @override
  String get bestWithSound => 'Best with sound';
}
