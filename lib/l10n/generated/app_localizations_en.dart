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

  @override
  String starterGift(int feathers) {
    return 'Starter gift +$feathers';
  }

  @override
  String get home => 'Home';

  @override
  String get dailySongComplete => 'Daily Song complete!';

  @override
  String get dailySongTitle => 'Daily Song';

  @override
  String get noFreeHints => 'No hints left today';

  @override
  String get hintOnUs => 'No ad right now, this one\'s on us';

  @override
  String get softStuckTitle => 'This board can\'t be finished from here';

  @override
  String get rewindLastGood => 'Rewind to your last good move';

  @override
  String get extraBranch => 'Extra branch';

  @override
  String get extraBranchSub => 'Watch a short video';

  @override
  String get keepTrying => 'Keep trying';

  @override
  String get introGotIt => 'Got it';

  @override
  String get introNew => 'New in this biome';

  @override
  String get introTwigsTitle => 'Thin twigs';

  @override
  String get introTwigsBody =>
      'Twigs only hold 2 or 3 birds, so a flock can never finish on one. Use them to park birds.';

  @override
  String get introSleepyTitle => 'Sleepy birds';

  @override
  String get introSleepyBody =>
      'Sleepy birds can\'t be moved. Finish a flock on the branch just above or below them and the song wakes them up.';

  @override
  String get introEggsTitle => 'Surprise eggs';

  @override
  String get introEggsBody =>
      'Eggs take up a spot on the branch. Move the birds in front of an egg and it hatches into a new bird to sort.';

  @override
  String get allSettings => 'All settings';

  @override
  String pausedLevel(int number, String biome) {
    return 'Level $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Play Level $number';
  }

  @override
  String get homeDailySong => 'Daily Song';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-day streak',
      one: '1-day streak',
      zero: 'Start a streak',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'Unlocks after level 15';

  @override
  String get homeBirdbook => 'Birdbook';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Wardrobe';

  @override
  String get homeStore => 'Store';

  @override
  String get homeSettings => 'Settings';

  @override
  String homeFeathers(String count) {
    return '$count feathers';
  }

  @override
  String get homeBack => 'Back';

  @override
  String get homeLocked => 'Locked level';

  @override
  String homeNewBiome(String biome) {
    return 'Welcome to $biome';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsLook => 'Look';

  @override
  String get settingsBoldHint => 'Darker outlines on every bird';

  @override
  String get settingsReduceHint => 'Fades instead of movement';

  @override
  String get settingsHelp => 'Help';

  @override
  String get settingsHowToPlay => 'How to play';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsRestore => 'Restore purchases';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (build $build)';
  }

  @override
  String get settingsComingSoon => 'Coming soon';

  @override
  String get storeTitle => 'Store';

  @override
  String get storeOneTime => 'One-time';

  @override
  String get storeRemoveAds => 'Remove Ads';

  @override
  String get storeRemoveAdsBody =>
      'Removes ads between levels. Optional videos for hints stay available.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Remove Ads · $price';
  }

  @override
  String get storeBundle => 'Supporter Bundle';

  @override
  String get storeBundleBody => 'Remove Ads and all three outfit packs.';

  @override
  String storeBestValue(String amount) {
    return 'Best value · saves $amount';
  }

  @override
  String get storeOutfitPacks => 'Outfit packs';

  @override
  String get storeKnits => 'Cozy Knits';

  @override
  String get storeKnitsBody => '5 knit patterns for beanies and scarves';

  @override
  String get storeBlooms => 'Spring Blooms';

  @override
  String get storeBloomsBody => '5 patterns for flower crowns and bows';

  @override
  String get storeParty => 'Party Time';

  @override
  String get storePartyBody => '5 patterns for party hats and sun hats';

  @override
  String get storeOwned => 'Owned';

  @override
  String get storeRestore => 'Restore purchases';

  @override
  String get storeComingSoon => 'Coming soon';

  @override
  String get howToTitle => 'How to play';

  @override
  String howToStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get howToSortTitle => 'Sort the birds';

  @override
  String get howToSortBody =>
      'Tap a bird, then tap a branch. Birds only sit with their own kind.';

  @override
  String get howToSingTitle => 'A full branch sings';

  @override
  String get howToSingBody =>
      'Four of a kind sing together, then fly away and free up the branch.';

  @override
  String get howToSongTitle => 'Every flock adds to the song';

  @override
  String get howToSongBody =>
      'Each bird plays its own instrument. Finish a level to hear the whole tune.';

  @override
  String get howToSkip => 'Skip';

  @override
  String get howToNext => 'Next';

  @override
  String get howToGotIt => 'Got it';

  @override
  String get loadingText => 'Gathering the flock…';
}
