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
  String get settingsTerms => 'Terms of service';

  @override
  String get linkOpenFailed => 'Couldn\'t open the page';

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
  String get storePrivacy => 'Privacy policy';

  @override
  String get storeTerms => 'Terms';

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

  @override
  String get birdbookBack => 'Back';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count feathers',
      one: '1 feather',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Birdbook';

  @override
  String birdbookDiscovered(int found, int total) {
    return '$found of $total discovered';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'Coming soon';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Curious';

  @override
  String get birdbookPersonalityCalm => 'Calm';

  @override
  String get birdbookPersonalityEnergetic => 'Energetic';

  @override
  String get birdbookPersonalityPlayful => 'Playful';

  @override
  String get birdbookPersonalityConfident => 'Confident';

  @override
  String get birdbookPersonalitySleepy => 'Sleepy';

  @override
  String get birdbookFactTitle => 'Real bird fact';

  @override
  String get birdbookFactRobin =>
      'American robins are often among the first birds to start singing at dawn.';

  @override
  String get birdbookFactBluebird =>
      'A bluebird\'s blue isn\'t a pigment. Tiny structures in its feathers scatter light, the same way the sky looks blue.';

  @override
  String get birdbookFactFinch =>
      'Goldfinches eat almost nothing but seeds, which is unusual even among songbirds.';

  @override
  String get birdbookFactParakeet =>
      'Wild budgerigars live in big flocks across Australia and are naturally green and yellow.';

  @override
  String get birdbookFactCardinal =>
      'Both male and female northern cardinals sing, which is rare among North American songbirds.';

  @override
  String get birdbookFactOwl =>
      'An owl can\'t move its eyes in their sockets, so it turns its head instead, up to about 270 degrees.';

  @override
  String get birdbookOutfits => 'Outfits';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned of $total';
  }

  @override
  String get birdbookNoOutfit => 'Not wearing anything yet.';

  @override
  String get birdbookOpenWardrobe => 'Open wardrobe';

  @override
  String get shareButton => 'Share';

  @override
  String get shareCardFooter => 'Featherwell · Bird Sort Puzzle';

  @override
  String shareBirdText(String species, String link) {
    return 'Meet my $species in Featherwell! $link';
  }

  @override
  String get dailyTitle => 'Daily Song';

  @override
  String get dailyUnavailable =>
      'Today\'s song is getting ready. Check back soon.';

  @override
  String get dailyPlayToday => 'Play today\'s song';

  @override
  String get dailyCollectedToday => 'Today\'s melody is collected';

  @override
  String get dailyReplayBoard => 'Replay board';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flocks',
      one: '1 flock',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return '$word $instrument Song';
  }

  @override
  String get dailyWordMorning => 'Morning';

  @override
  String get dailyWordMoonlit => 'Moonlit';

  @override
  String get dailyWordSunny => 'Sunny';

  @override
  String get dailyWordRainy => 'Rainy';

  @override
  String get dailyWordGentle => 'Gentle';

  @override
  String get dailyWordDewy => 'Dewy';

  @override
  String get dailyWordBreezy => 'Breezy';

  @override
  String get dailyWordStarlit => 'Starlit';

  @override
  String get dailyWordCozy => 'Cozy';

  @override
  String get dailyWordGolden => 'Golden';

  @override
  String get dailyWordMisty => 'Misty';

  @override
  String get dailyWordTwilight => 'Twilight';

  @override
  String get dailyLockedTitle => 'Daily Song';

  @override
  String get dailyLockedBody => 'Unlocks after level 15.';

  @override
  String get dailyStreak => 'Streak';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Play $count more days to unlock the Night Owl scarf.',
      one: 'Play 1 more day to unlock the Night Owl scarf.',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'Seven days in a row! The Night Owl scarf is yours.';

  @override
  String get dailyCollectedTitle => 'Collected melodies';

  @override
  String get dailyPlayMelody => 'Play melody';

  @override
  String get dailyStopMelody => 'Stop melody';

  @override
  String get dailyEmptyTitle => 'No melodies yet';

  @override
  String get dailyEmptyBody =>
      'Play today\'s Daily Song and its melody lands here, ready to replay any time.';

  @override
  String get wardrobeTitle => 'Wardrobe';

  @override
  String get wardrobeTabHats => 'Hats';

  @override
  String get wardrobeTabScarves => 'Scarves';

  @override
  String get wardrobeWearing => 'Wearing';

  @override
  String get wardrobeOwned => 'Owned';

  @override
  String get wardrobeBuy => 'Buy';

  @override
  String get wardrobeCancel => 'Not now';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You need $count more feathers. Play a few levels to earn them!',
      one: 'You need 1 more feather. Play a few levels to earn it!',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$variant $shape';
  }

  @override
  String get wardrobeShapeBeanie => 'beanie';

  @override
  String get wardrobeShapeFlowerCrown => 'flower crown';

  @override
  String get wardrobeShapePartyHat => 'party hat';

  @override
  String get wardrobeShapeSunHat => 'sun hat';

  @override
  String get wardrobeShapeBow => 'bow';

  @override
  String get wardrobeShapeScarf => 'scarf';

  @override
  String get wardrobeClassicBeanie => 'Berry beanie';

  @override
  String get wardrobeClassicFlowerCrown => 'Flower crown';

  @override
  String get wardrobeClassicPartyHat => 'Party hat';

  @override
  String get wardrobeClassicSunHat => 'Sun hat';

  @override
  String get wardrobeClassicBow => 'Ribbon bow';

  @override
  String get wardrobeClassicScarf => 'Knit scarf';

  @override
  String get wardrobeColorwayMeadow => 'Meadow';

  @override
  String get wardrobeColorwayBlossom => 'Blossom';

  @override
  String get wardrobeColorwayAutumn => 'Autumn';

  @override
  String get wardrobeColorwayNight => 'Night';

  @override
  String get wardrobePatternDots => 'Polka-dot';

  @override
  String get wardrobePatternStripes => 'Striped';

  @override
  String get wardrobePatternPatchwork => 'Patchwork';

  @override
  String get wardrobePatternPlaid => 'Plaid';

  @override
  String get wardrobePackKnits => 'Cozy Knits';

  @override
  String get wardrobePackBlooms => 'Spring Blooms';

  @override
  String get wardrobePackParty => 'Party Time';

  @override
  String get completeFullSong => 'The full song';

  @override
  String get pauseDeveloper => 'Developer';

  @override
  String get howToSongBanner => 'Parakeet flock!';

  @override
  String get howToSongChip => 'Marimba joins the song';

  @override
  String get wardrobeTabCrowns => 'Crowns';

  @override
  String get soundChipDismiss => 'Dismiss';
}
