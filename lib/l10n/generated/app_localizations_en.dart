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
  String get settingsSmoothMotion => 'Smooth motion';

  @override
  String get settingsSmoothMotionHint =>
      'Uses your screen\'s highest refresh rate';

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
  String shareAppText(String link) {
    return 'I\'m sorting birds and building songs in Featherwell, a calm bird sort puzzle. Come play: $link';
  }

  @override
  String get settingsShare => 'Share Featherwell';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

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
  String get soundChipDismiss => 'Dismiss';

  @override
  String get wardrobeTabHead => 'Head';

  @override
  String get wardrobeTabNeck => 'Neck';

  @override
  String get birdbookFactRobin2 =>
      'A robin tilts its head while it hunts so one eye can spot worms moving in the grass.';

  @override
  String get birdbookFactRobin3 =>
      'Robin eggs are such a pretty sky blue that the color is called robin\'s egg blue.';

  @override
  String get birdbookFactRobin4 =>
      'In fall and winter, robins eat lots of berries and fruit instead of worms.';

  @override
  String get birdbookFactRobin5 =>
      'The American robin is the biggest thrush in North America.';

  @override
  String get birdbookFactRobin6 =>
      'A robin\'s song is often said to sound like \"cheerily, cheer up, cheer up.\"';

  @override
  String get birdbookFactRobin7 =>
      'The mother robin builds the nest, shaping mud and grass into a cup with her chest.';

  @override
  String get birdbookFactRobin8 =>
      'Baby robins are ready to leave the nest about two weeks after they hatch.';

  @override
  String get birdbookFactRobin9 =>
      'A robin family can raise up to three sets of babies in one year.';

  @override
  String get birdbookFactRobin10 =>
      'In winter, robins often sleep together in big groups, sometimes thousands of birds.';

  @override
  String get birdbookFactBluebird2 =>
      'A bluebird can spot a tiny insect in the grass from about 60 feet away.';

  @override
  String get birdbookFactBluebird3 =>
      'Bluebirds like to sit on a low perch, then drop to the ground to catch bugs.';

  @override
  String get birdbookFactBluebird4 =>
      'Eastern bluebirds nest in tree holes, and they happily move into nest boxes too.';

  @override
  String get birdbookFactBluebird5 =>
      'Most bluebird eggs are pale blue, but a few bluebirds lay white eggs.';

  @override
  String get birdbookFactBluebird6 =>
      'Young bluebirds sometimes help their parents feed the next set of babies.';

  @override
  String get birdbookFactBluebird7 =>
      'In winter, bluebirds eat berries like holly, dogwood and juniper.';

  @override
  String get birdbookFactBluebird8 =>
      'Female bluebirds are softer gray-blue, with brighter blue wings and tail.';

  @override
  String get birdbookFactBluebird9 =>
      'Bluebird nest boxes put up by people helped bluebirds become common again.';

  @override
  String get birdbookFactBluebird10 =>
      'A bluebird\'s song is a soft, gentle warble that\'s easy to miss.';

  @override
  String get birdbookFactFinch2 =>
      'Male goldfinches turn bright yellow in spring and a soft olive brown in winter.';

  @override
  String get birdbookFactFinch3 =>
      'Goldfinches change their body feathers twice a year, in spring and in fall.';

  @override
  String get birdbookFactFinch4 =>
      'Goldfinches wait until midsummer to nest, when thistles and flowers are full of seeds.';

  @override
  String get birdbookFactFinch5 =>
      'A goldfinch nest is woven so tightly that it can hold water.';

  @override
  String get birdbookFactFinch6 =>
      'Goldfinches fly in a bouncy up-and-down path, like a little roller coaster.';

  @override
  String get birdbookFactFinch7 =>
      'In flight, a goldfinch\'s call sounds a bit like \"po-ta-to-chip.\"';

  @override
  String get birdbookFactFinch8 =>
      'Goldfinches are acrobats that can hang upside down to reach seeds.';

  @override
  String get birdbookFactFinch9 =>
      'The goldfinch is the state bird of Iowa, New Jersey and Washington.';

  @override
  String get birdbookFactFinch10 =>
      'Goldfinches pull soft thistle fluff into their nests to make a cozy lining.';

  @override
  String get birdbookFactParakeet2 =>
      'Budgies are a kind of small parrot from Australia.';

  @override
  String get birdbookFactParakeet3 =>
      'Wild budgies travel long distances across dry land to find water and seeds.';

  @override
  String get birdbookFactParakeet4 =>
      'Some of a budgie\'s head feathers glow under ultraviolet light, which budgies can see and people can\'t.';

  @override
  String get birdbookFactParakeet5 =>
      'The bare patch above a budgie\'s beak is often blue on grown-up males and brown on females.';

  @override
  String get birdbookFactParakeet6 =>
      'A budgie named Puck learned more than 1,700 words.';

  @override
  String get birdbookFactParakeet7 =>
      'Budgies have two toes pointing forward and two pointing back, perfect for gripping branches.';

  @override
  String get birdbookFactParakeet8 =>
      'Budgies use their beak like an extra foot when they climb.';

  @override
  String get birdbookFactParakeet9 =>
      'Wild budgies usually nest inside holes in trees.';

  @override
  String get birdbookFactParakeet10 =>
      'Blue, white and other budgie colors came from pet budgies; wild ones are green and yellow.';

  @override
  String get birdbookFactCardinal2 =>
      'Cardinals don\'t fly south for winter. They stay near home all year.';

  @override
  String get birdbookFactCardinal3 =>
      'A cardinal\'s red comes from colorful pigments in the berries and seeds it eats.';

  @override
  String get birdbookFactCardinal4 =>
      'A male cardinal often feeds a seed to the female, beak to beak.';

  @override
  String get birdbookFactCardinal5 =>
      'The cardinal is the state bird of seven states, more than any other bird.';

  @override
  String get birdbookFactCardinal6 =>
      'Female cardinals are warm tan, with red on their wings, tail and crest.';

  @override
  String get birdbookFactCardinal7 =>
      'Cardinals sometimes peck at windows because they think their reflection is another bird.';

  @override
  String get birdbookFactCardinal8 =>
      'Young cardinals have dark beaks that turn orange-red as they grow up.';

  @override
  String get birdbookFactCardinal9 =>
      'A cardinal\'s thick beak is great for cracking open sunflower seeds.';

  @override
  String get birdbookFactCardinal10 =>
      'Cardinals can raise up to three sets of babies in one year.';

  @override
  String get birdbookFactOwl2 =>
      'Soft, fringed edges on an owl\'s feathers let it fly almost silently.';

  @override
  String get birdbookFactOwl3 =>
      'A barn owl can find a mouse in total darkness just by listening.';

  @override
  String get birdbookFactOwl4 =>
      'Some owls have one ear higher than the other, which helps them tell exactly where a sound comes from.';

  @override
  String get birdbookFactOwl5 =>
      'The \"ears\" on top of some owls\' heads are just feathers. Their real ears are hidden on the sides.';

  @override
  String get birdbookFactOwl6 =>
      'Owls swallow small food whole, then cough up the fur and bones as a little pellet.';

  @override
  String get birdbookFactOwl7 => 'A group of owls is called a parliament.';

  @override
  String get birdbookFactOwl8 =>
      'An owl\'s eyes aren\'t round balls. They\'re shaped more like tubes.';

  @override
  String get birdbookFactOwl9 =>
      'The elf owl is one of the smallest owls, only about 5 inches tall.';

  @override
  String get birdbookFactOwl10 =>
      'Owls live on every continent except Antarctica.';

  @override
  String get settingsContact => 'Contact us';

  @override
  String get contactEmailSubject => 'Featherwell feedback';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nApp version: $version ($build)\nPlatform: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'Couldn\'t open a mail app. Write to us at $email';
  }

  @override
  String get settingsDeleteData => 'Delete my data';

  @override
  String get deleteDataTitle => 'Delete all your data?';

  @override
  String get deleteDataBody =>
      'This erases your level progress, feathers, outfits, Birdbook, Daily Song history and settings on this device. Once online features arrive, it also deletes your anonymous online account and everything saved with it on our server. This can\'t be undone.';

  @override
  String get deleteDataConfirm => 'Delete everything';

  @override
  String get deleteDataCancel => 'Keep my data';

  @override
  String get deleteDataDone => 'Your data was deleted.';

  @override
  String get adNoVideo => 'No video right now. Try again in a moment.';

  @override
  String get hintAdTitle => 'Out of free hints for today';

  @override
  String get hintAdWatch => 'Watch a video for a hint';

  @override
  String get notNow => 'Not now';

  @override
  String get doubleFeathers => 'Double them';

  @override
  String get feathersDoubled => 'Doubled!';

  @override
  String get homeFeathersTitle => 'Free feathers';

  @override
  String homeFeathersBody(int feathers) {
    return 'Watch a video for +$feathers';
  }

  @override
  String homeFeathersWait(int minutes) {
    return 'Back in $minutes min';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return '+$feathers feathers';
  }

  @override
  String get outfitTrial => 'Try it for a day';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Video $done of $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'Keep your $days-day streak';
  }

  @override
  String get streakSaverBody =>
      'You missed yesterday. Watch a video and your streak carries on.';

  @override
  String get streakSaverButton => 'Save my streak';

  @override
  String get streakSaved => 'Streak saved!';

  @override
  String get skipLevel => 'Skip this level';

  @override
  String get levelEndAdTitle => 'Bonus feathers';

  @override
  String levelEndAdBody(int feathers) {
    return 'Watch a short video for +$feathers feathers';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return 'Starting in $seconds…';
  }

  @override
  String get levelEndAdNoThanks => 'No thanks';

  @override
  String get levelEndAdWatchNow => 'Watch now';

  @override
  String get settingsPrivacyChoices => 'Privacy choices';

  @override
  String get settingsPrivacyChoicesSub => 'Change how ads use your data';

  @override
  String get reminderAskTitle => 'Want a gentle nudge?';

  @override
  String get reminderAskBody =>
      'We can let you know when a new Daily Song is ready. Never more than a few times a week.';

  @override
  String get reminderAskYes => 'Remind me';

  @override
  String get reminderAskNo => 'Not now';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsRemindersSubtitle => 'Daily Song and streak nudges';

  @override
  String get settingsRemindersBlocked =>
      'Turn on notifications for Featherwell in your phone\'s settings.';

  @override
  String get reminderDayOneTitle => 'Your birds miss you';

  @override
  String get reminderDayOneBody1 => 'A new flock is waiting on the branch.';

  @override
  String get reminderDayOneBody2 => 'Sort a few birds and hear the song grow.';

  @override
  String get reminderDayOneBody3 => 'Your next level is ready when you are.';

  @override
  String get reminderComeBackTitle => 'The birds are waiting';

  @override
  String reminderComeBackBody1(int level) {
    return 'Level $level is ready when you are.';
  }

  @override
  String get reminderComeBackBody2 => 'A new flock is waiting on the branch.';

  @override
  String get reminderComeBackBody3 =>
      'Sort a few birds and hear the song grow.';

  @override
  String get reminderDailyTitle => 'Today\'s Daily Song is ready';

  @override
  String get reminderDailyBody1 =>
      'Collect today\'s melody for your music box.';

  @override
  String get reminderDailyBody2 => 'A fresh puzzle and a new tune are waiting.';

  @override
  String get reminderDailyBody3 => 'Your birds have a new song to sing today.';

  @override
  String reminderStreakTitle(int streak) {
    return 'Your $streak-day streak ends tonight';
  }

  @override
  String get reminderStreakBody1 =>
      'Play today\'s Daily Song to keep it going.';

  @override
  String get reminderStreakBody2 => 'One quick song keeps your streak alive.';

  @override
  String storeThanks(String item) {
    return 'Thank you! $item is yours.';
  }

  @override
  String get storePending =>
      'Your purchase is pending. It unlocks as soon as the payment clears.';

  @override
  String get storeFailed => 'That purchase didn\'t go through.';

  @override
  String get storeUnavailable =>
      'The store isn\'t available right now. Please try again later.';

  @override
  String get storeItemUnavailable =>
      'This item isn\'t available yet. Please try again later.';

  @override
  String get storeRestored => 'Your purchases are restored.';

  @override
  String get storeNothingToRestore =>
      'No purchases to restore for this store account.';

  @override
  String get storeRestoreFailed =>
      'Couldn\'t reach the store. Please try again.';

  @override
  String homeBiomeUnlocks(int level) {
    return 'Unlocks at level $level';
  }

  @override
  String get accountSignInGoogle => 'Sign in with Google';

  @override
  String get accountSignInApple => 'Sign in with Apple';

  @override
  String get accountSignInGoogleSub =>
      'Keep your progress safe and play on any device';

  @override
  String get accountSignInEmail => 'Sign in with email';

  @override
  String accountSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutSub => 'Progress on this device stays';

  @override
  String get accountUsername => 'Leaderboard name';

  @override
  String get accountOffline => 'Online features are offline right now';

  @override
  String get accountSigningIn => 'Signing you in…';

  @override
  String get accountConnecting => 'Connecting…';

  @override
  String get accountSignedIn =>
      'Signed in. Your progress is saved to your account.';

  @override
  String get accountSignInCanceled => 'Sign-in canceled';

  @override
  String get accountSignInFailed => 'Couldn\'t sign in. Please try again.';

  @override
  String get accountSignInOffline =>
      'You\'re offline. Try again when you\'re connected.';

  @override
  String get accountWrongCredentials => 'That email and password don’t match.';

  @override
  String get accountSignedOut => 'Signed out';

  @override
  String get emailSignInTitle => 'Sign in with email';

  @override
  String get emailSignInBody =>
      'For accounts we created for you. New players can use the sign-in options above.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get emailSignInButton => 'Sign in';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get usernameTitle => 'Your leaderboard name';

  @override
  String get usernameHint =>
      '3 to 20 letters, digits or _, starting with a letter';

  @override
  String get usernameTaken => 'That name is taken. Try another.';

  @override
  String get usernameInvalid => 'That name won\'t work. Try another.';

  @override
  String get usernameSaved => 'Name saved';

  @override
  String get leaderboardTitle => 'Today\'s leaderboard';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count players',
      one: '1 player',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty => 'Be the first to finish today’s song.';

  @override
  String get leaderboardOffline =>
      'Connect to the internet to see how others did.';

  @override
  String get leaderboardYou => 'You';

  @override
  String leaderboardMoves(int moves) {
    return '$moves moves';
  }

  @override
  String get leaderboardEditName => 'Change name';

  @override
  String get updateAvailable => 'A new version of Featherwell is ready.';

  @override
  String get updateRequired => 'Please update Featherwell to keep playing.';

  @override
  String get updateButton => 'Update';

  @override
  String get updateLater => 'Later';

  @override
  String get updateOfferTitle => 'A new version is ready';

  @override
  String get updateOfferBody =>
      'Update now to get the latest fixes and fresh songs. It only takes a moment.';

  @override
  String get updateNow => 'Update now';

  @override
  String get settingsRate => 'Rate Featherwell';

  @override
  String get phaseHatchling => 'Hatchling';

  @override
  String get phaseFledgling => 'Fledgling';

  @override
  String get phaseSongbird => 'Songbird';

  @override
  String get phaseChorus => 'Chorus';

  @override
  String get phaseFlockLeader => 'Flock Leader';

  @override
  String get phaseMaestro => 'Maestro';

  @override
  String get phaseTaglineHatchling => 'First songs in the morning meadow';

  @override
  String get phaseTaglineFledgling => 'Wings open over the wildflowers';

  @override
  String get phaseTaglineSongbird => 'Melodies among the blossoms';

  @override
  String get phaseTaglineChorus => 'Every branch joins in';

  @override
  String get phaseTaglineFlockLeader =>
      'Guiding the flock through golden woods';

  @override
  String get phaseTaglineMaestro => 'The whole forest plays your song';

  @override
  String hudPhase(String phase, int number, int total) {
    return '$phase · $number/$total';
  }

  @override
  String levelCompletePhase(String phase, int number, int total) {
    return '$phase · $number of $total';
  }

  @override
  String difficultyBonus(int amount) {
    return '+$amount difficulty bonus';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return '$phase complete!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'Next: $phase · $biome';
  }

  @override
  String get phaseFinal =>
      'From Hatchling to Maestro. The whole forest is yours.';

  @override
  String phaseChestFeathers(int amount) {
    return '+$amount feathers';
  }

  @override
  String phaseChestItem(String item) {
    return 'New outfit: $item';
  }

  @override
  String get phaseContinue => 'Continue';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Phase $number of $count';
  }

  @override
  String phaseBannerCleared(int done, int total) {
    return '$done / $total';
  }

  @override
  String phaseBannerChest(int amount) {
    return '+$amount';
  }

  @override
  String phaseBannerChestSemantics(int amount) {
    return 'Chest at the end of this phase: $amount feathers';
  }

  @override
  String get phaseBannerAllDone => 'Every phase complete';

  @override
  String phaseSignNumber(int number) {
    return 'Phase $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'Today\'s Daily Song is waiting: +$amount feathers';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Come back tomorrow for day $day of your streak';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more levels unlock the Daily Song',
      one: '1 more level unlocks the Daily Song',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more levels to the $phase chest',
      one: '1 more level to the $phase chest',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more feathers for a new outfit',
      one: '1 more feather for a new outfit',
    );
    return '$_temp0';
  }
}
