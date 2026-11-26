import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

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
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
