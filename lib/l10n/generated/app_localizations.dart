import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('tr'),
  ];

  /// App name shown in the task switcher and splash.
  ///
  /// In en, this message translates to:
  /// **'Featherwell'**
  String get appTitle;

  /// Subtitle under the logo.
  ///
  /// In en, this message translates to:
  /// **'Bird Sort Puzzle'**
  String get tagline;

  /// Screen reader label for the instrument tray.
  ///
  /// In en, this message translates to:
  /// **'Level song: {count} of {total} instruments playing'**
  String levelSongSemantics(int count, int total);

  /// Banner title when a flock completes, e.g. 'Bluebird flock!'.
  ///
  /// In en, this message translates to:
  /// **'{species} flock!'**
  String flockTitle(String species);

  /// Banner sub-pill when a flock's instrument joins the music.
  ///
  /// In en, this message translates to:
  /// **'{instrument} joins the song'**
  String joinsTheSong(String instrument);

  /// HUD level pill title.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String levelTitle(int number);

  /// Bird species name.
  ///
  /// In en, this message translates to:
  /// **'Robin'**
  String get speciesRobin;

  /// Bird species name.
  ///
  /// In en, this message translates to:
  /// **'Bluebird'**
  String get speciesBluebird;

  /// Bird species name.
  ///
  /// In en, this message translates to:
  /// **'Finch'**
  String get speciesFinch;

  /// Bird species name.
  ///
  /// In en, this message translates to:
  /// **'Parakeet'**
  String get speciesParakeet;

  /// Bird species name.
  ///
  /// In en, this message translates to:
  /// **'Cardinal'**
  String get speciesCardinal;

  /// Bird species name.
  ///
  /// In en, this message translates to:
  /// **'Owl'**
  String get speciesOwl;

  /// Robin's instrument.
  ///
  /// In en, this message translates to:
  /// **'Flute'**
  String get instrumentFlute;

  /// Bluebird's instrument.
  ///
  /// In en, this message translates to:
  /// **'Harp'**
  String get instrumentHarp;

  /// Finch's instrument.
  ///
  /// In en, this message translates to:
  /// **'Glockenspiel'**
  String get instrumentGlockenspiel;

  /// Parakeet's instrument.
  ///
  /// In en, this message translates to:
  /// **'Marimba'**
  String get instrumentMarimba;

  /// Cardinal's instrument (pizzicato strings).
  ///
  /// In en, this message translates to:
  /// **'Strings'**
  String get instrumentStrings;

  /// Owl's instrument.
  ///
  /// In en, this message translates to:
  /// **'Clarinet'**
  String get instrumentClarinet;

  /// Biome name.
  ///
  /// In en, this message translates to:
  /// **'Sunny Meadow'**
  String get biomeMeadow;

  /// Biome name.
  ///
  /// In en, this message translates to:
  /// **'Blossom Grove'**
  String get biomeBlossom;

  /// Biome name.
  ///
  /// In en, this message translates to:
  /// **'Autumn Woods'**
  String get biomeAutumn;

  /// HUD button label.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// HUD button label.
  ///
  /// In en, this message translates to:
  /// **'Restart level'**
  String get restartLevel;

  /// HUD button label.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// HUD button label.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// Pause sheet title.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// Pause sheet button.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// Pause sheet button.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// Setting label.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// Setting label.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// Setting label.
  ///
  /// In en, this message translates to:
  /// **'Haptics'**
  String get haptics;

  /// Setting label.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Theme option.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme option.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Theme option.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Setting label.
  ///
  /// In en, this message translates to:
  /// **'Bold silhouettes'**
  String get boldSilhouettes;

  /// Setting label.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotion;

  /// Developer setting label.
  ///
  /// In en, this message translates to:
  /// **'Frame timing overlay'**
  String get frameStats;

  /// Developer action label.
  ///
  /// In en, this message translates to:
  /// **'Stress test (40 birds)'**
  String get stressTest;

  /// Level complete title.
  ///
  /// In en, this message translates to:
  /// **'Level {number} complete!'**
  String levelComplete(int number);

  /// Shown on level complete.
  ///
  /// In en, this message translates to:
  /// **'3 stars at {moves} moves or fewer'**
  String threeStarTarget(int moves);

  /// Moves the player used.
  ///
  /// In en, this message translates to:
  /// **'{moves, plural, =1{1 move} other{{moves} moves}}'**
  String movesUsed(int moves);

  /// Level complete button.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Level complete button.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// Stuck modal title.
  ///
  /// In en, this message translates to:
  /// **'No moves left'**
  String get noMovesLeft;

  /// Stuck modal body.
  ///
  /// In en, this message translates to:
  /// **'Pick a way out:'**
  String get stuckBody;

  /// Stuck option.
  ///
  /// In en, this message translates to:
  /// **'Undo last move'**
  String get undoLastMove;

  /// Chip shown on level 1 when muted.
  ///
  /// In en, this message translates to:
  /// **'Best with sound'**
  String get bestWithSound;

  /// One-time feathers gift on level 5.
  ///
  /// In en, this message translates to:
  /// **'Starter gift +{feathers}'**
  String starterGift(int feathers);

  /// Button that returns to the forest map.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Title of the Daily Song complete card.
  ///
  /// In en, this message translates to:
  /// **'Daily Song complete!'**
  String get dailySongComplete;

  /// Level pill title in Daily Song mode.
  ///
  /// In en, this message translates to:
  /// **'Daily Song'**
  String get dailySongTitle;

  /// Shown when the daily free hints are used up.
  ///
  /// In en, this message translates to:
  /// **'No hints left today'**
  String get noFreeHints;

  /// Shown when a hint is given free because no ad loaded.
  ///
  /// In en, this message translates to:
  /// **'No ad right now, this one\'s on us'**
  String get hintOnUs;

  /// Soft-stuck sheet title.
  ///
  /// In en, this message translates to:
  /// **'This board can\'t be finished from here'**
  String get softStuckTitle;

  /// Soft-stuck sheet action.
  ///
  /// In en, this message translates to:
  /// **'Rewind to your last good move'**
  String get rewindLastGood;

  /// Stuck sheet action label.
  ///
  /// In en, this message translates to:
  /// **'Extra branch'**
  String get extraBranch;

  /// Stuck sheet action subtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch a short video'**
  String get extraBranchSub;

  /// Dismisses the soft-stuck sheet.
  ///
  /// In en, this message translates to:
  /// **'Keep trying'**
  String get keepTrying;

  /// Mechanic intro card button.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get introGotIt;

  /// Mechanic intro card eyebrow.
  ///
  /// In en, this message translates to:
  /// **'New in this biome'**
  String get introNew;

  /// Intro card title.
  ///
  /// In en, this message translates to:
  /// **'Thin twigs'**
  String get introTwigsTitle;

  /// Intro card body.
  ///
  /// In en, this message translates to:
  /// **'Twigs only hold 2 or 3 birds, so a flock can never finish on one. Use them to park birds.'**
  String get introTwigsBody;

  /// Intro card title.
  ///
  /// In en, this message translates to:
  /// **'Sleepy birds'**
  String get introSleepyTitle;

  /// Intro card body.
  ///
  /// In en, this message translates to:
  /// **'Sleepy birds can\'t be moved. Finish a flock on the branch just above or below them and the song wakes them up.'**
  String get introSleepyBody;

  /// Intro card title.
  ///
  /// In en, this message translates to:
  /// **'Surprise eggs'**
  String get introEggsTitle;

  /// Intro card body.
  ///
  /// In en, this message translates to:
  /// **'Eggs take up a spot on the branch. Move the birds in front of an egg and it hatches into a new bird to sort.'**
  String get introEggsBody;

  /// Pause sheet link.
  ///
  /// In en, this message translates to:
  /// **'All settings'**
  String get allSettings;

  /// Pause sheet subtitle.
  ///
  /// In en, this message translates to:
  /// **'Level {number} · {biome}'**
  String pausedLevel(int number, String biome);

  /// Home main button.
  ///
  /// In en, this message translates to:
  /// **'Play Level {number}'**
  String homePlayLevel(int number);

  /// Home card title.
  ///
  /// In en, this message translates to:
  /// **'Daily Song'**
  String get homeDailySong;

  /// Daily Song card streak line.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Start a streak} =1{1-day streak} other{{days}-day streak}}'**
  String homeStreak(int days);

  /// Daily Song card while locked.
  ///
  /// In en, this message translates to:
  /// **'Unlocks after level 15'**
  String get homeDailyLocked;

  /// Home card title.
  ///
  /// In en, this message translates to:
  /// **'Birdbook'**
  String get homeBirdbook;

  /// Birdbook discovered count.
  ///
  /// In en, this message translates to:
  /// **'{found} / {total}'**
  String homeBirdbookCount(int found, int total);

  /// Home card title.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get homeWardrobe;

  /// Store button label.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get homeStore;

  /// Settings button label.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettings;

  /// Feather counter semantics.
  ///
  /// In en, this message translates to:
  /// **'{count} feathers'**
  String homeFeathers(String count);

  /// Back button label.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get homeBack;

  /// Semantics for a locked map node.
  ///
  /// In en, this message translates to:
  /// **'Locked level'**
  String get homeLocked;

  /// Banner when the player reaches a new biome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {biome}'**
  String homeNewBiome(String biome);

  /// Semantics for a finished map node.
  ///
  /// In en, this message translates to:
  /// **'{stars, plural, =1{1 star} other{{stars} stars}}'**
  String homeLevelStars(int stars);

  /// Settings screen title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get settingsLook;

  /// Bold silhouettes subtitle.
  ///
  /// In en, this message translates to:
  /// **'Darker outlines on every bird'**
  String get settingsBoldHint;

  /// Reduce motion subtitle.
  ///
  /// In en, this message translates to:
  /// **'Fades instead of movement'**
  String get settingsReduceHint;

  /// Settings toggle: use the screen's highest refresh rate.
  ///
  /// In en, this message translates to:
  /// **'Smooth motion'**
  String get settingsSmoothMotion;

  /// Hint under the Smooth motion toggle; mentions the battery cost implicitly.
  ///
  /// In en, this message translates to:
  /// **'Uses your screen\'s highest refresh rate'**
  String get settingsSmoothMotionHint;

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// Settings row.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get settingsHowToPlay;

  /// Settings section.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Settings row.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get settingsRestore;

  /// Settings row.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// Settings row; opens the terms of service web page.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settingsTerms;

  /// Shown when a web link (privacy policy, terms) fails to open.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the page'**
  String get linkOpenFailed;

  /// Settings footer.
  ///
  /// In en, this message translates to:
  /// **'Featherwell {version} (build {build})'**
  String settingsVersion(String version, String build);

  /// Shown for features not available yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get settingsComingSoon;

  /// Store screen title.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get storeTitle;

  /// Overline above Remove Ads.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get storeOneTime;

  /// Remove Ads title.
  ///
  /// In en, this message translates to:
  /// **'Remove Ads'**
  String get storeRemoveAds;

  /// Remove Ads description.
  ///
  /// In en, this message translates to:
  /// **'Removes ads between levels. Optional videos for hints stay available.'**
  String get storeRemoveAdsBody;

  /// Remove Ads purchase button.
  ///
  /// In en, this message translates to:
  /// **'Remove Ads · {price}'**
  String storeRemoveAdsButton(String price);

  /// Bundle title.
  ///
  /// In en, this message translates to:
  /// **'Supporter Bundle'**
  String get storeBundle;

  /// Bundle description.
  ///
  /// In en, this message translates to:
  /// **'Remove Ads and all three outfit packs.'**
  String get storeBundleBody;

  /// Bundle badge.
  ///
  /// In en, this message translates to:
  /// **'Best value · saves {amount}'**
  String storeBestValue(String amount);

  /// Store section.
  ///
  /// In en, this message translates to:
  /// **'Outfit packs'**
  String get storeOutfitPacks;

  /// Outfit pack name.
  ///
  /// In en, this message translates to:
  /// **'Cozy Knits'**
  String get storeKnits;

  /// Outfit pack contents.
  ///
  /// In en, this message translates to:
  /// **'5 knit patterns for beanies and scarves'**
  String get storeKnitsBody;

  /// Outfit pack name.
  ///
  /// In en, this message translates to:
  /// **'Spring Blooms'**
  String get storeBlooms;

  /// Outfit pack contents.
  ///
  /// In en, this message translates to:
  /// **'5 patterns for flower crowns and bows'**
  String get storeBloomsBody;

  /// Outfit pack name.
  ///
  /// In en, this message translates to:
  /// **'Party Time'**
  String get storeParty;

  /// Outfit pack contents.
  ///
  /// In en, this message translates to:
  /// **'5 patterns for party hats and sun hats'**
  String get storePartyBody;

  /// Shown on a purchased product.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get storeOwned;

  /// Store link.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get storeRestore;

  /// Small link in the store footer.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get storePrivacy;

  /// Small link in the store footer; opens the terms of service.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get storeTerms;

  /// Shown until purchases are available.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get storeComingSoon;

  /// How to play screen title.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToTitle;

  /// Onboarding step overline.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String howToStep(int step, int total);

  /// Onboarding step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Sort the birds'**
  String get howToSortTitle;

  /// Onboarding step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Tap a bird, then tap a branch. Birds only sit with their own kind.'**
  String get howToSortBody;

  /// Onboarding step 2 title.
  ///
  /// In en, this message translates to:
  /// **'A full branch sings'**
  String get howToSingTitle;

  /// Onboarding step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Four of a kind sing together, then fly away and free up the branch.'**
  String get howToSingBody;

  /// Onboarding step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Every flock adds to the song'**
  String get howToSongTitle;

  /// Onboarding step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Each bird plays its own instrument. Finish a level to hear the whole tune.'**
  String get howToSongBody;

  /// Skip onboarding.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get howToSkip;

  /// Next onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get howToNext;

  /// Finish onboarding.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get howToGotIt;

  /// Loading state text.
  ///
  /// In en, this message translates to:
  /// **'Gathering the flock…'**
  String get loadingText;

  /// Header back button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get birdbookBack;

  /// Feather balance semantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 feather} other{{count} feathers}}'**
  String birdbookFeathers(int count);

  /// Birdbook screen title.
  ///
  /// In en, this message translates to:
  /// **'Birdbook'**
  String get birdbookTitle;

  /// Birdbook progress.
  ///
  /// In en, this message translates to:
  /// **'{found} of {total} discovered'**
  String birdbookDiscovered(int found, int total);

  /// Undiscovered launch species.
  ///
  /// In en, this message translates to:
  /// **'???'**
  String get birdbookUnknown;

  /// Future species placeholder.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get birdbookComingSoon;

  /// Species subtitle.
  ///
  /// In en, this message translates to:
  /// **'{personality} · {biome}'**
  String birdbookPersonalityHome(String personality, String biome);

  /// Species personality.
  ///
  /// In en, this message translates to:
  /// **'Curious'**
  String get birdbookPersonalityCurious;

  /// Species personality.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get birdbookPersonalityCalm;

  /// Species personality.
  ///
  /// In en, this message translates to:
  /// **'Energetic'**
  String get birdbookPersonalityEnergetic;

  /// Species personality.
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get birdbookPersonalityPlayful;

  /// Species personality.
  ///
  /// In en, this message translates to:
  /// **'Confident'**
  String get birdbookPersonalityConfident;

  /// Species personality.
  ///
  /// In en, this message translates to:
  /// **'Sleepy'**
  String get birdbookPersonalitySleepy;

  /// Fact card eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Real bird fact'**
  String get birdbookFactTitle;

  /// Real bird fact; needs sign-off before launch.
  ///
  /// In en, this message translates to:
  /// **'American robins are often among the first birds to start singing at dawn.'**
  String get birdbookFactRobin;

  /// Real bird fact; needs sign-off before launch.
  ///
  /// In en, this message translates to:
  /// **'A bluebird\'s blue isn\'t a pigment. Tiny structures in its feathers scatter light, the same way the sky looks blue.'**
  String get birdbookFactBluebird;

  /// Real bird fact; needs sign-off before launch.
  ///
  /// In en, this message translates to:
  /// **'Goldfinches eat almost nothing but seeds, which is unusual even among songbirds.'**
  String get birdbookFactFinch;

  /// Real bird fact; needs sign-off before launch.
  ///
  /// In en, this message translates to:
  /// **'Wild budgerigars live in big flocks across Australia and are naturally green and yellow.'**
  String get birdbookFactParakeet;

  /// Real bird fact; needs sign-off before launch.
  ///
  /// In en, this message translates to:
  /// **'Both male and female northern cardinals sing, which is rare among North American songbirds.'**
  String get birdbookFactCardinal;

  /// Real bird fact; needs sign-off before launch.
  ///
  /// In en, this message translates to:
  /// **'An owl can\'t move its eyes in their sockets, so it turns its head instead, up to about 270 degrees.'**
  String get birdbookFactOwl;

  /// Outfits section title.
  ///
  /// In en, this message translates to:
  /// **'Outfits'**
  String get birdbookOutfits;

  /// Owned outfits count.
  ///
  /// In en, this message translates to:
  /// **'{owned} of {total}'**
  String birdbookOutfitCount(int owned, int total);

  /// No outfit equipped.
  ///
  /// In en, this message translates to:
  /// **'Not wearing anything yet.'**
  String get birdbookNoOutfit;

  /// Button to the wardrobe.
  ///
  /// In en, this message translates to:
  /// **'Open wardrobe'**
  String get birdbookOpenWardrobe;

  /// Share button semantics.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButton;

  /// Footer on the shared bird card.
  ///
  /// In en, this message translates to:
  /// **'Featherwell · Bird Sort Puzzle'**
  String get shareCardFooter;

  /// Text shared from Settings > Share Featherwell.
  ///
  /// In en, this message translates to:
  /// **'I\'m sorting birds and building songs in Featherwell, a calm bird sort puzzle. Come play: {link}'**
  String shareAppText(String link);

  /// Settings row that opens the share sheet with the store link.
  ///
  /// In en, this message translates to:
  /// **'Share Featherwell'**
  String get settingsShare;

  /// Accessibility label of the eye button in a password field.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Accessibility label of the eye button while the password is shown.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Share sheet text.
  ///
  /// In en, this message translates to:
  /// **'Meet my {species} in Featherwell! {link}'**
  String shareBirdText(String species, String link);

  /// Daily screen title.
  ///
  /// In en, this message translates to:
  /// **'Daily Song'**
  String get dailyTitle;

  /// Daily pool missing.
  ///
  /// In en, this message translates to:
  /// **'Today\'s song is getting ready. Check back soon.'**
  String get dailyUnavailable;

  /// Daily play button.
  ///
  /// In en, this message translates to:
  /// **'Play today\'s song'**
  String get dailyPlayToday;

  /// Daily already played.
  ///
  /// In en, this message translates to:
  /// **'Today\'s melody is collected'**
  String get dailyCollectedToday;

  /// Replay today's board.
  ///
  /// In en, this message translates to:
  /// **'Replay board'**
  String get dailyReplayBoard;

  /// Flocks in today's song.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flock} other{{count} flocks}}'**
  String dailyFlockCount(int count);

  /// Daily song name, e.g. Morning Harp Song.
  ///
  /// In en, this message translates to:
  /// **'{word} {instrument} Song'**
  String dailySongName(String word, String instrument);

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get dailyWordMorning;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Moonlit'**
  String get dailyWordMoonlit;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Sunny'**
  String get dailyWordSunny;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Rainy'**
  String get dailyWordRainy;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get dailyWordGentle;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Dewy'**
  String get dailyWordDewy;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Breezy'**
  String get dailyWordBreezy;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Starlit'**
  String get dailyWordStarlit;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Cozy'**
  String get dailyWordCozy;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Golden'**
  String get dailyWordGolden;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Misty'**
  String get dailyWordMisty;

  /// Word used in Daily Song names.
  ///
  /// In en, this message translates to:
  /// **'Twilight'**
  String get dailyWordTwilight;

  /// Locked daily card title.
  ///
  /// In en, this message translates to:
  /// **'Daily Song'**
  String get dailyLockedTitle;

  /// Locked daily explanation.
  ///
  /// In en, this message translates to:
  /// **'Unlocks after level 15.'**
  String get dailyLockedBody;

  /// Streak card title.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get dailyStreak;

  /// Streak length.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String dailyStreakDays(int count);

  /// Days left to the streak reward.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Play 1 more day to unlock the Night Owl scarf.} other{Play {count} more days to unlock the Night Owl scarf.}}'**
  String dailyStreakToGo(int count);

  /// Streak reward reached.
  ///
  /// In en, this message translates to:
  /// **'Seven days in a row! The Night Owl scarf is yours.'**
  String get dailyStreakUnlocked;

  /// Collected melodies title.
  ///
  /// In en, this message translates to:
  /// **'Collected melodies'**
  String get dailyCollectedTitle;

  /// Music box play semantics.
  ///
  /// In en, this message translates to:
  /// **'Play melody'**
  String get dailyPlayMelody;

  /// Music box stop semantics.
  ///
  /// In en, this message translates to:
  /// **'Stop melody'**
  String get dailyStopMelody;

  /// Empty collected melodies.
  ///
  /// In en, this message translates to:
  /// **'No melodies yet'**
  String get dailyEmptyTitle;

  /// Empty collected melodies body.
  ///
  /// In en, this message translates to:
  /// **'Play today\'s Daily Song and its melody lands here, ready to replay any time.'**
  String get dailyEmptyBody;

  /// Wardrobe title.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get wardrobeTitle;

  /// Item worn by this species.
  ///
  /// In en, this message translates to:
  /// **'Wearing'**
  String get wardrobeWearing;

  /// Item owned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get wardrobeOwned;

  /// Buy button.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get wardrobeBuy;

  /// Cancel buying.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get wardrobeCancel;

  /// Not enough feathers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You need 1 more feather. Play a few levels to earn it!} other{You need {count} more feathers. Play a few levels to earn them!}}'**
  String wardrobeNeedMore(int count);

  /// Item name, e.g. Night beanie.
  ///
  /// In en, this message translates to:
  /// **'{variant} {shape}'**
  String wardrobeItemName(String variant, String shape);

  /// Accessory noun used after a variant.
  ///
  /// In en, this message translates to:
  /// **'beanie'**
  String get wardrobeShapeBeanie;

  /// Accessory noun used after a variant.
  ///
  /// In en, this message translates to:
  /// **'flower crown'**
  String get wardrobeShapeFlowerCrown;

  /// Accessory noun used after a variant.
  ///
  /// In en, this message translates to:
  /// **'party hat'**
  String get wardrobeShapePartyHat;

  /// Accessory noun used after a variant.
  ///
  /// In en, this message translates to:
  /// **'sun hat'**
  String get wardrobeShapeSunHat;

  /// Accessory noun used after a variant.
  ///
  /// In en, this message translates to:
  /// **'bow'**
  String get wardrobeShapeBow;

  /// Accessory noun used after a variant.
  ///
  /// In en, this message translates to:
  /// **'scarf'**
  String get wardrobeShapeScarf;

  /// Designed accessory name.
  ///
  /// In en, this message translates to:
  /// **'Berry beanie'**
  String get wardrobeClassicBeanie;

  /// Designed accessory name.
  ///
  /// In en, this message translates to:
  /// **'Flower crown'**
  String get wardrobeClassicFlowerCrown;

  /// Designed accessory name.
  ///
  /// In en, this message translates to:
  /// **'Party hat'**
  String get wardrobeClassicPartyHat;

  /// Designed accessory name.
  ///
  /// In en, this message translates to:
  /// **'Sun hat'**
  String get wardrobeClassicSunHat;

  /// Designed accessory name.
  ///
  /// In en, this message translates to:
  /// **'Ribbon bow'**
  String get wardrobeClassicBow;

  /// Designed accessory name.
  ///
  /// In en, this message translates to:
  /// **'Knit scarf'**
  String get wardrobeClassicScarf;

  /// Colorway variant word.
  ///
  /// In en, this message translates to:
  /// **'Meadow'**
  String get wardrobeColorwayMeadow;

  /// Colorway variant word.
  ///
  /// In en, this message translates to:
  /// **'Blossom'**
  String get wardrobeColorwayBlossom;

  /// Colorway variant word.
  ///
  /// In en, this message translates to:
  /// **'Autumn'**
  String get wardrobeColorwayAutumn;

  /// Colorway variant word.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get wardrobeColorwayNight;

  /// Pattern variant word.
  ///
  /// In en, this message translates to:
  /// **'Polka-dot'**
  String get wardrobePatternDots;

  /// Pattern variant word.
  ///
  /// In en, this message translates to:
  /// **'Striped'**
  String get wardrobePatternStripes;

  /// Pattern variant word.
  ///
  /// In en, this message translates to:
  /// **'Patchwork'**
  String get wardrobePatternPatchwork;

  /// Pattern variant word.
  ///
  /// In en, this message translates to:
  /// **'Plaid'**
  String get wardrobePatternPlaid;

  /// Outfit pack name.
  ///
  /// In en, this message translates to:
  /// **'Cozy Knits'**
  String get wardrobePackKnits;

  /// Outfit pack name.
  ///
  /// In en, this message translates to:
  /// **'Spring Blooms'**
  String get wardrobePackBlooms;

  /// Outfit pack name.
  ///
  /// In en, this message translates to:
  /// **'Party Time'**
  String get wardrobePackParty;

  /// Eyebrow over the six instruments on the level-complete card.
  ///
  /// In en, this message translates to:
  /// **'The full song'**
  String get completeFullSong;

  /// Collapsed developer tools row in the pause sheet (debug builds only).
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get pauseDeveloper;

  /// Example banner on the third How to play slide.
  ///
  /// In en, this message translates to:
  /// **'Parakeet flock!'**
  String get howToSongBanner;

  /// Example banner chip on the third How to play slide.
  ///
  /// In en, this message translates to:
  /// **'Marimba joins the song'**
  String get howToSongChip;

  /// Accessibility label for closing the Best with sound chip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get soundChipDismiss;

  /// Wardrobe tab for items worn on the head: hats, crowns and bows.
  ///
  /// In en, this message translates to:
  /// **'Head'**
  String get wardrobeTabHead;

  /// Wardrobe tab for items worn at the neck: scarves.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get wardrobeTabNeck;

  /// Real bird fact 2 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A robin tilts its head while it hunts so one eye can spot worms moving in the grass.'**
  String get birdbookFactRobin2;

  /// Real bird fact 3 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Robin eggs are such a pretty sky blue that the color is called robin\'s egg blue.'**
  String get birdbookFactRobin3;

  /// Real bird fact 4 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'In fall and winter, robins eat lots of berries and fruit instead of worms.'**
  String get birdbookFactRobin4;

  /// Real bird fact 5 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'The American robin is the biggest thrush in North America.'**
  String get birdbookFactRobin5;

  /// Real bird fact 6 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A robin\'s song is often said to sound like \"cheerily, cheer up, cheer up.\"'**
  String get birdbookFactRobin6;

  /// Real bird fact 7 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'The mother robin builds the nest, shaping mud and grass into a cup with her chest.'**
  String get birdbookFactRobin7;

  /// Real bird fact 8 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Baby robins are ready to leave the nest about two weeks after they hatch.'**
  String get birdbookFactRobin8;

  /// Real bird fact 9 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A robin family can raise up to three sets of babies in one year.'**
  String get birdbookFactRobin9;

  /// Real bird fact 10 of 10 about the robin, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'In winter, robins often sleep together in big groups, sometimes thousands of birds.'**
  String get birdbookFactRobin10;

  /// Real bird fact 2 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A bluebird can spot a tiny insect in the grass from about 60 feet away.'**
  String get birdbookFactBluebird2;

  /// Real bird fact 3 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Bluebirds like to sit on a low perch, then drop to the ground to catch bugs.'**
  String get birdbookFactBluebird3;

  /// Real bird fact 4 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Eastern bluebirds nest in tree holes, and they happily move into nest boxes too.'**
  String get birdbookFactBluebird4;

  /// Real bird fact 5 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Most bluebird eggs are pale blue, but a few bluebirds lay white eggs.'**
  String get birdbookFactBluebird5;

  /// Real bird fact 6 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Young bluebirds sometimes help their parents feed the next set of babies.'**
  String get birdbookFactBluebird6;

  /// Real bird fact 7 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'In winter, bluebirds eat berries like holly, dogwood and juniper.'**
  String get birdbookFactBluebird7;

  /// Real bird fact 8 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Female bluebirds are softer gray-blue, with brighter blue wings and tail.'**
  String get birdbookFactBluebird8;

  /// Real bird fact 9 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Bluebird nest boxes put up by people helped bluebirds become common again.'**
  String get birdbookFactBluebird9;

  /// Real bird fact 10 of 10 about the bluebird, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A bluebird\'s song is a soft, gentle warble that\'s easy to miss.'**
  String get birdbookFactBluebird10;

  /// Real bird fact 2 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Male goldfinches turn bright yellow in spring and a soft olive brown in winter.'**
  String get birdbookFactFinch2;

  /// Real bird fact 3 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Goldfinches change their body feathers twice a year, in spring and in fall.'**
  String get birdbookFactFinch3;

  /// Real bird fact 4 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Goldfinches wait until midsummer to nest, when thistles and flowers are full of seeds.'**
  String get birdbookFactFinch4;

  /// Real bird fact 5 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A goldfinch nest is woven so tightly that it can hold water.'**
  String get birdbookFactFinch5;

  /// Real bird fact 6 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Goldfinches fly in a bouncy up-and-down path, like a little roller coaster.'**
  String get birdbookFactFinch6;

  /// Real bird fact 7 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'In flight, a goldfinch\'s call sounds a bit like \"po-ta-to-chip.\"'**
  String get birdbookFactFinch7;

  /// Real bird fact 8 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Goldfinches are acrobats that can hang upside down to reach seeds.'**
  String get birdbookFactFinch8;

  /// Real bird fact 9 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'The goldfinch is the state bird of Iowa, New Jersey and Washington.'**
  String get birdbookFactFinch9;

  /// Real bird fact 10 of 10 about the finch, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Goldfinches pull soft thistle fluff into their nests to make a cozy lining.'**
  String get birdbookFactFinch10;

  /// Real bird fact 2 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Budgies are a kind of small parrot from Australia.'**
  String get birdbookFactParakeet2;

  /// Real bird fact 3 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Wild budgies travel long distances across dry land to find water and seeds.'**
  String get birdbookFactParakeet3;

  /// Real bird fact 4 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Some of a budgie\'s head feathers glow under ultraviolet light, which budgies can see and people can\'t.'**
  String get birdbookFactParakeet4;

  /// Real bird fact 5 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'The bare patch above a budgie\'s beak is often blue on grown-up males and brown on females.'**
  String get birdbookFactParakeet5;

  /// Real bird fact 6 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A budgie named Puck learned more than 1,700 words.'**
  String get birdbookFactParakeet6;

  /// Real bird fact 7 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Budgies have two toes pointing forward and two pointing back, perfect for gripping branches.'**
  String get birdbookFactParakeet7;

  /// Real bird fact 8 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Budgies use their beak like an extra foot when they climb.'**
  String get birdbookFactParakeet8;

  /// Real bird fact 9 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Wild budgies usually nest inside holes in trees.'**
  String get birdbookFactParakeet9;

  /// Real bird fact 10 of 10 about the parakeet, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Blue, white and other budgie colors came from pet budgies; wild ones are green and yellow.'**
  String get birdbookFactParakeet10;

  /// Real bird fact 2 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Cardinals don\'t fly south for winter. They stay near home all year.'**
  String get birdbookFactCardinal2;

  /// Real bird fact 3 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A cardinal\'s red comes from colorful pigments in the berries and seeds it eats.'**
  String get birdbookFactCardinal3;

  /// Real bird fact 4 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A male cardinal often feeds a seed to the female, beak to beak.'**
  String get birdbookFactCardinal4;

  /// Real bird fact 5 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'The cardinal is the state bird of seven states, more than any other bird.'**
  String get birdbookFactCardinal5;

  /// Real bird fact 6 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Female cardinals are warm tan, with red on their wings, tail and crest.'**
  String get birdbookFactCardinal6;

  /// Real bird fact 7 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Cardinals sometimes peck at windows because they think their reflection is another bird.'**
  String get birdbookFactCardinal7;

  /// Real bird fact 8 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Young cardinals have dark beaks that turn orange-red as they grow up.'**
  String get birdbookFactCardinal8;

  /// Real bird fact 9 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A cardinal\'s thick beak is great for cracking open sunflower seeds.'**
  String get birdbookFactCardinal9;

  /// Real bird fact 10 of 10 about the cardinal, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Cardinals can raise up to three sets of babies in one year.'**
  String get birdbookFactCardinal10;

  /// Real bird fact 2 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Soft, fringed edges on an owl\'s feathers let it fly almost silently.'**
  String get birdbookFactOwl2;

  /// Real bird fact 3 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A barn owl can find a mouse in total darkness just by listening.'**
  String get birdbookFactOwl3;

  /// Real bird fact 4 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Some owls have one ear higher than the other, which helps them tell exactly where a sound comes from.'**
  String get birdbookFactOwl4;

  /// Real bird fact 5 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'The \"ears\" on top of some owls\' heads are just feathers. Their real ears are hidden on the sides.'**
  String get birdbookFactOwl5;

  /// Real bird fact 6 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Owls swallow small food whole, then cough up the fur and bones as a little pellet.'**
  String get birdbookFactOwl6;

  /// Real bird fact 7 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'A group of owls is called a parliament.'**
  String get birdbookFactOwl7;

  /// Real bird fact 8 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'An owl\'s eyes aren\'t round balls. They\'re shaped more like tubes.'**
  String get birdbookFactOwl8;

  /// Real bird fact 9 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'The elf owl is one of the smallest owls, only about 5 inches tall.'**
  String get birdbookFactOwl9;

  /// Real bird fact 10 of 10 about the owl, shown on its Birdbook page.
  ///
  /// In en, this message translates to:
  /// **'Owls live on every continent except Antarctica.'**
  String get birdbookFactOwl10;

  /// Settings row that opens an email to the developer.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get settingsContact;

  /// Subject of the contact email.
  ///
  /// In en, this message translates to:
  /// **'Featherwell feedback'**
  String get contactEmailSubject;

  /// Pre-filled footer of the contact email.
  ///
  /// In en, this message translates to:
  /// **'\n\n---\nApp version: {version} ({build})\nPlatform: {platform}'**
  String contactEmailBody(String version, String build, String platform);

  /// Toast when no mail app is available.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open a mail app. Write to us at {email}'**
  String contactNoMailApp(String email);

  /// Destructive settings row that erases all player data.
  ///
  /// In en, this message translates to:
  /// **'Delete my data'**
  String get settingsDeleteData;

  /// Delete data confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete all your data?'**
  String get deleteDataTitle;

  /// Delete data confirmation body.
  ///
  /// In en, this message translates to:
  /// **'This erases your level progress, feathers, outfits, Birdbook, Daily Song history and settings on this device. Once online features arrive, it also deletes your anonymous online account and everything saved with it on our server. This can\'t be undone.'**
  String get deleteDataBody;

  /// Confirms deleting all data.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteDataConfirm;

  /// Cancels deleting data.
  ///
  /// In en, this message translates to:
  /// **'Keep my data'**
  String get deleteDataCancel;

  /// Toast after data is deleted.
  ///
  /// In en, this message translates to:
  /// **'Your data was deleted.'**
  String get deleteDataDone;

  /// Toast when a rewarded video couldn't load.
  ///
  /// In en, this message translates to:
  /// **'No video right now. Try again in a moment.'**
  String get adNoVideo;

  /// Sheet title when the daily free hints are used up.
  ///
  /// In en, this message translates to:
  /// **'Out of free hints for today'**
  String get hintAdTitle;

  /// Button: watch a rewarded video to get a hint.
  ///
  /// In en, this message translates to:
  /// **'Watch a video for a hint'**
  String get hintAdWatch;

  /// Button that closes an optional offer.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// Level complete: watch a rewarded video to double the feathers.
  ///
  /// In en, this message translates to:
  /// **'Double them'**
  String get doubleFeathers;

  /// Shown after the feathers were doubled.
  ///
  /// In en, this message translates to:
  /// **'Doubled!'**
  String get feathersDoubled;

  /// Home card title for the rewarded feathers offer.
  ///
  /// In en, this message translates to:
  /// **'Free feathers'**
  String get homeFeathersTitle;

  /// Home card body; feathers is the reward.
  ///
  /// In en, this message translates to:
  /// **'Watch a video for +{feathers}'**
  String homeFeathersBody(int feathers);

  /// Home card while the free feathers offer is cooling down.
  ///
  /// In en, this message translates to:
  /// **'Back in {minutes} min'**
  String homeFeathersWait(int minutes);

  /// Toast after the free feathers video.
  ///
  /// In en, this message translates to:
  /// **'+{feathers} feathers'**
  String homeFeathersEarned(int feathers);

  /// Wardrobe: watch videos to wear a locked item for 24 hours.
  ///
  /// In en, this message translates to:
  /// **'Try it for a day'**
  String get outfitTrial;

  /// Wardrobe trial progress.
  ///
  /// In en, this message translates to:
  /// **'Video {done} of {total}'**
  String outfitTrialProgress(int done, int total);

  /// Daily Song: offer to save a streak after one missed day.
  ///
  /// In en, this message translates to:
  /// **'Keep your {days}-day streak'**
  String streakSaverTitle(int days);

  /// Daily Song streak saver explanation.
  ///
  /// In en, this message translates to:
  /// **'You missed yesterday. Watch a video and your streak carries on.'**
  String get streakSaverBody;

  /// Daily Song streak saver button.
  ///
  /// In en, this message translates to:
  /// **'Save my streak'**
  String get streakSaverButton;

  /// Toast after the streak saver video.
  ///
  /// In en, this message translates to:
  /// **'Streak saved!'**
  String get streakSaved;

  /// Pause/stuck sheet: watch a video to skip a level after several restarts.
  ///
  /// In en, this message translates to:
  /// **'Skip this level'**
  String get skipLevel;

  /// Title of the card before the after-level video.
  ///
  /// In en, this message translates to:
  /// **'Bonus feathers'**
  String get levelEndAdTitle;

  /// Card before the after-level video.
  ///
  /// In en, this message translates to:
  /// **'Watch a short video for +{feathers} feathers'**
  String levelEndAdBody(int feathers);

  /// Countdown before the after-level video plays.
  ///
  /// In en, this message translates to:
  /// **'Starting in {seconds}…'**
  String levelEndAdStarting(int seconds);

  /// Skips the after-level video.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get levelEndAdNoThanks;

  /// Plays the after-level video right away.
  ///
  /// In en, this message translates to:
  /// **'Watch now'**
  String get levelEndAdWatchNow;

  /// Settings row that reopens the ad consent form.
  ///
  /// In en, this message translates to:
  /// **'Privacy choices'**
  String get settingsPrivacyChoices;

  /// Settings privacy choices subtitle.
  ///
  /// In en, this message translates to:
  /// **'Change how ads use your data'**
  String get settingsPrivacyChoicesSub;

  /// Title of the soft notification permission prompt.
  ///
  /// In en, this message translates to:
  /// **'Want a gentle nudge?'**
  String get reminderAskTitle;

  /// Body of the soft notification permission prompt.
  ///
  /// In en, this message translates to:
  /// **'We can let you know when a new Daily Song is ready. Never more than a few times a week.'**
  String get reminderAskBody;

  /// Accepts the soft prompt and shows the system notification prompt.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get reminderAskYes;

  /// Declines the soft notification prompt.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get reminderAskNo;

  /// Settings toggle for local reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsReminders;

  /// Subtitle under the Reminders toggle.
  ///
  /// In en, this message translates to:
  /// **'Daily Song and streak nudges'**
  String get settingsRemindersSubtitle;

  /// Toast when reminders are on but the system permission is off.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications for Featherwell in your phone\'s settings.'**
  String get settingsRemindersBlocked;

  /// Day-after-install reminder title.
  ///
  /// In en, this message translates to:
  /// **'Your birds miss you'**
  String get reminderDayOneTitle;

  /// Day-after-install reminder body.
  ///
  /// In en, this message translates to:
  /// **'A new flock is waiting on the branch.'**
  String get reminderDayOneBody1;

  /// Day-after-install reminder body.
  ///
  /// In en, this message translates to:
  /// **'Sort a few birds and hear the song grow.'**
  String get reminderDayOneBody2;

  /// Day-after-install reminder body.
  ///
  /// In en, this message translates to:
  /// **'Your next level is ready when you are.'**
  String get reminderDayOneBody3;

  /// Come-back reminder title before the Daily Song unlocks.
  ///
  /// In en, this message translates to:
  /// **'The birds are waiting'**
  String get reminderComeBackTitle;

  /// Come-back reminder body naming the next level.
  ///
  /// In en, this message translates to:
  /// **'Level {level} is ready when you are.'**
  String reminderComeBackBody1(int level);

  /// Come-back reminder body.
  ///
  /// In en, this message translates to:
  /// **'A new flock is waiting on the branch.'**
  String get reminderComeBackBody2;

  /// Come-back reminder body.
  ///
  /// In en, this message translates to:
  /// **'Sort a few birds and hear the song grow.'**
  String get reminderComeBackBody3;

  /// Daily Song reminder title.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Daily Song is ready'**
  String get reminderDailyTitle;

  /// Daily Song reminder body.
  ///
  /// In en, this message translates to:
  /// **'Collect today\'s melody for your music box.'**
  String get reminderDailyBody1;

  /// Daily Song reminder body.
  ///
  /// In en, this message translates to:
  /// **'A fresh puzzle and a new tune are waiting.'**
  String get reminderDailyBody2;

  /// Daily Song reminder body.
  ///
  /// In en, this message translates to:
  /// **'Your birds have a new song to sing today.'**
  String get reminderDailyBody3;

  /// Streak-at-risk reminder title.
  ///
  /// In en, this message translates to:
  /// **'Your {streak}-day streak ends tonight'**
  String reminderStreakTitle(int streak);

  /// Streak-at-risk reminder body.
  ///
  /// In en, this message translates to:
  /// **'Play today\'s Daily Song to keep it going.'**
  String get reminderStreakBody1;

  /// Streak-at-risk reminder body.
  ///
  /// In en, this message translates to:
  /// **'One quick song keeps your streak alive.'**
  String get reminderStreakBody2;

  /// Toast after a purchase is delivered.
  ///
  /// In en, this message translates to:
  /// **'Thank you! {item} is yours.'**
  String storeThanks(String item);

  /// Toast when the store reports a deferred payment.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is pending. It unlocks as soon as the payment clears.'**
  String get storePending;

  /// Toast when a purchase fails.
  ///
  /// In en, this message translates to:
  /// **'That purchase didn\'t go through.'**
  String get storeFailed;

  /// Toast when billing can't connect.
  ///
  /// In en, this message translates to:
  /// **'The store isn\'t available right now. Please try again later.'**
  String get storeUnavailable;

  /// Toast when the store doesn't list the product yet.
  ///
  /// In en, this message translates to:
  /// **'This item isn\'t available yet. Please try again later.'**
  String get storeItemUnavailable;

  /// Toast after Restore finds purchases.
  ///
  /// In en, this message translates to:
  /// **'Your purchases are restored.'**
  String get storeRestored;

  /// Toast when Restore finds nothing.
  ///
  /// In en, this message translates to:
  /// **'No purchases to restore for this store account.'**
  String get storeNothingToRestore;

  /// Toast when Restore fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the store. Please try again.'**
  String get storeRestoreFailed;

  /// On a locked biome's signboard on the home map.
  ///
  /// In en, this message translates to:
  /// **'Unlocks at level {level}'**
  String homeBiomeUnlocks(int level);

  /// Settings row: link progress to a Google account.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get accountSignInGoogle;

  /// Settings row (iOS only): link progress to an Apple ID.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get accountSignInApple;

  /// Hint under Sign in with Google.
  ///
  /// In en, this message translates to:
  /// **'Keep your progress safe and play on any device'**
  String get accountSignInGoogleSub;

  /// Smaller Settings row for review/test accounts.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get accountSignInEmail;

  /// Settings row title once signed in.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String accountSignedInAs(String name);

  /// Settings row: sign out of Google or email.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// Hint under Sign out.
  ///
  /// In en, this message translates to:
  /// **'Progress on this device stays'**
  String get accountSignOutSub;

  /// Settings row: the player name on leaderboards.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard name'**
  String get accountUsername;

  /// Settings hint when the API is unreachable.
  ///
  /// In en, this message translates to:
  /// **'Online features are offline right now'**
  String get accountOffline;

  /// Settings hint on the account row while a Google or email sign-in finishes (the account switch and progress sync can take a few seconds).
  ///
  /// In en, this message translates to:
  /// **'Signing you in…'**
  String get accountSigningIn;

  /// Settings hint while the background sign-in runs.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get accountConnecting;

  /// Toast after signing in.
  ///
  /// In en, this message translates to:
  /// **'Signed in. Your progress is saved to your account.'**
  String get accountSignedIn;

  /// Toast when the player closes the Google picker.
  ///
  /// In en, this message translates to:
  /// **'Sign-in canceled'**
  String get accountSignInCanceled;

  /// Toast for a failed sign-in.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Please try again.'**
  String get accountSignInFailed;

  /// Toast when sign-in needs a connection.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Try again when you\'re connected.'**
  String get accountSignInOffline;

  /// Error in the email sign-in sheet.
  ///
  /// In en, this message translates to:
  /// **'That email and password don’t match.'**
  String get accountWrongCredentials;

  /// Toast after signing out.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get accountSignedOut;

  /// Email sign-in sheet title.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get emailSignInTitle;

  /// Email sign-in sheet explanation.
  ///
  /// In en, this message translates to:
  /// **'For accounts we created for you. New players can use the sign-in options above.'**
  String get emailSignInBody;

  /// Email field label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// Password field label.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Email sign-in sheet confirm button.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get emailSignInButton;

  /// Generic cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Generic save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Username sheet title.
  ///
  /// In en, this message translates to:
  /// **'Your leaderboard name'**
  String get usernameTitle;

  /// Username rules.
  ///
  /// In en, this message translates to:
  /// **'3 to 20 letters, digits or _, starting with a letter'**
  String get usernameHint;

  /// Username error: taken.
  ///
  /// In en, this message translates to:
  /// **'That name is taken. Try another.'**
  String get usernameTaken;

  /// Username error: invalid or filtered.
  ///
  /// In en, this message translates to:
  /// **'That name won\'t work. Try another.'**
  String get usernameInvalid;

  /// Toast after saving a username.
  ///
  /// In en, this message translates to:
  /// **'Name saved'**
  String get usernameSaved;

  /// Daily screen leaderboard card title.
  ///
  /// In en, this message translates to:
  /// **'Today\'s leaderboard'**
  String get leaderboardTitle;

  /// Players count on the leaderboard.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 player} other{{count} players}}'**
  String leaderboardPlayers(int count);

  /// Leaderboard empty state.
  ///
  /// In en, this message translates to:
  /// **'Be the first to finish today’s song.'**
  String get leaderboardEmpty;

  /// Leaderboard offline state.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to see how others did.'**
  String get leaderboardOffline;

  /// Marks the player row on the leaderboard.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get leaderboardYou;

  /// Moves on a leaderboard row.
  ///
  /// In en, this message translates to:
  /// **'{moves} moves'**
  String leaderboardMoves(int moves);

  /// Tooltip on the leaderboard name button.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get leaderboardEditName;

  /// Soft update banner text.
  ///
  /// In en, this message translates to:
  /// **'A new version of Featherwell is ready.'**
  String get updateAvailable;

  /// Hard update screen text.
  ///
  /// In en, this message translates to:
  /// **'Please update Featherwell to keep playing.'**
  String get updateRequired;

  /// Update button.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateButton;

  /// Dismiss the soft update banner.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// Title of the Android update offer on Home.
  ///
  /// In en, this message translates to:
  /// **'A new version is ready'**
  String get updateOfferTitle;

  /// Body of the Android update offer on Home.
  ///
  /// In en, this message translates to:
  /// **'Update now to get the latest fixes and fresh songs. It only takes a moment.'**
  String get updateOfferBody;

  /// Starts Google Play's update from the offer.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// Settings row that opens the app's store page.
  ///
  /// In en, this message translates to:
  /// **'Rate Featherwell'**
  String get settingsRate;

  /// Name of the campaign phase "Hatchling" (a stage of a bird growing up).
  ///
  /// In en, this message translates to:
  /// **'Hatchling'**
  String get phaseHatchling;

  /// Name of the campaign phase "Fledgling" (a stage of a bird growing up).
  ///
  /// In en, this message translates to:
  /// **'Fledgling'**
  String get phaseFledgling;

  /// Name of the campaign phase "Songbird" (a stage of a bird growing up).
  ///
  /// In en, this message translates to:
  /// **'Songbird'**
  String get phaseSongbird;

  /// Name of the campaign phase "Chorus" (a stage of a bird growing up).
  ///
  /// In en, this message translates to:
  /// **'Chorus'**
  String get phaseChorus;

  /// Name of the campaign phase "Flock Leader" (a stage of a bird growing up).
  ///
  /// In en, this message translates to:
  /// **'Flock Leader'**
  String get phaseFlockLeader;

  /// Name of the campaign phase "Maestro" (a stage of a bird growing up).
  ///
  /// In en, this message translates to:
  /// **'Maestro'**
  String get phaseMaestro;

  /// One-line story for the "Hatchling" phase, on its celebration card and Home banner.
  ///
  /// In en, this message translates to:
  /// **'First songs in the morning meadow'**
  String get phaseTaglineHatchling;

  /// One-line story for the "Fledgling" phase, on its celebration card and Home banner.
  ///
  /// In en, this message translates to:
  /// **'Wings open over the wildflowers'**
  String get phaseTaglineFledgling;

  /// One-line story for the "Songbird" phase, on its celebration card and Home banner.
  ///
  /// In en, this message translates to:
  /// **'Melodies among the blossoms'**
  String get phaseTaglineSongbird;

  /// One-line story for the "Chorus" phase, on its celebration card and Home banner.
  ///
  /// In en, this message translates to:
  /// **'Every branch joins in'**
  String get phaseTaglineChorus;

  /// One-line story for the "Flock Leader" phase, on its celebration card and Home banner.
  ///
  /// In en, this message translates to:
  /// **'Guiding the flock through golden woods'**
  String get phaseTaglineFlockLeader;

  /// One-line story for the "Maestro" phase, on its celebration card and Home banner.
  ///
  /// In en, this message translates to:
  /// **'The whole forest plays your song'**
  String get phaseTaglineMaestro;

  /// Game HUD subtitle under the level number: the phase and this level's place in it.
  ///
  /// In en, this message translates to:
  /// **'{phase} · {number}/{total}'**
  String hudPhase(String phase, int number, int total);

  /// Level-complete card line under the title: the phase and this level's place in it.
  ///
  /// In en, this message translates to:
  /// **'{phase} · {number} of {total}'**
  String levelCompletePhase(String phase, int number, int total);

  /// Level-complete card: extra feathers for a harder level (already in the feather total).
  ///
  /// In en, this message translates to:
  /// **'+{amount} difficulty bonus'**
  String difficultyBonus(int amount);

  /// Celebration card title after the last level of a phase.
  ///
  /// In en, this message translates to:
  /// **'{phase} complete!'**
  String phaseCompleteTitle(String phase);

  /// Celebration card: the phase that opens next and where it is.
  ///
  /// In en, this message translates to:
  /// **'Next: {phase} · {biome}'**
  String phaseNext(String phase, String biome);

  /// Celebration card after the last phase (Maestro).
  ///
  /// In en, this message translates to:
  /// **'From Hatchling to Maestro. The whole forest is yours.'**
  String get phaseFinal;

  /// Celebration card: feathers from the phase chest.
  ///
  /// In en, this message translates to:
  /// **'+{amount} feathers'**
  String phaseChestFeathers(int amount);

  /// Celebration card: a themed outfit from the phase chest.
  ///
  /// In en, this message translates to:
  /// **'New outfit: {item}'**
  String phaseChestItem(String item);

  /// Button that closes the phase celebration card.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get phaseContinue;

  /// Home phase banner: which phase this is.
  ///
  /// In en, this message translates to:
  /// **'Phase {number} of {count}'**
  String phaseBannerProgress(int number, int count);

  /// Home phase banner: levels cleared in this phase.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total}'**
  String phaseBannerCleared(int done, int total);

  /// Home phase banner: feathers in the chest at the end of this phase.
  ///
  /// In en, this message translates to:
  /// **'+{amount}'**
  String phaseBannerChest(int amount);

  /// Screen-reader label for the chest on the Home phase banner.
  ///
  /// In en, this message translates to:
  /// **'Chest at the end of this phase: {amount} feathers'**
  String phaseBannerChestSemantics(int amount);

  /// Home phase banner once all six phases are done.
  ///
  /// In en, this message translates to:
  /// **'Every phase complete'**
  String get phaseBannerAllDone;

  /// Small line on a phase signpost on the Home map.
  ///
  /// In en, this message translates to:
  /// **'Phase {number}'**
  String phaseSignNumber(int number);

  /// Level complete, next goal: opens the Daily Song.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Daily Song is waiting: +{amount} feathers'**
  String nextUpDaily(int amount);

  /// Level complete, next goal once the Daily Song is played.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow for day {day} of your streak'**
  String nextUpTomorrow(int day);

  /// Level complete, next goal before level 15.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more level unlocks the Daily Song} other{{count} more levels unlock the Daily Song}}'**
  String nextUpDailyUnlock(int count);

  /// Level complete, next goal: the chest at the end of the current phase.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more level to the {phase} chest} other{{count} more levels to the {phase} chest}}'**
  String nextUpPhaseChest(int count, String phase);

  /// Level complete, next goal: the cheapest outfit still to buy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more feather for a new outfit} other{{count} more feathers for a new outfit}}'**
  String nextUpOutfit(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'it',
    'pl',
    'pt',
    'ru',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
