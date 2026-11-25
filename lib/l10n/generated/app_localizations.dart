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
