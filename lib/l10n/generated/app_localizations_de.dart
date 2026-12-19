// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Vogel-Sortierpuzzle';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Lied des Levels: $count von $total Instrumenten spielen';
  }

  @override
  String flockTitle(String species) {
    return '$species-Schwarm!';
  }

  @override
  String joinsTheSong(String instrument) {
    return 'Neu im Lied: $instrument';
  }

  @override
  String levelTitle(int number) {
    return 'Level $number';
  }

  @override
  String get speciesRobin => 'Wanderdrossel';

  @override
  String get speciesBluebird => 'Hüttensänger';

  @override
  String get speciesFinch => 'Goldzeisig';

  @override
  String get speciesParakeet => 'Wellensittich';

  @override
  String get speciesCardinal => 'Rotkardinal';

  @override
  String get speciesOwl => 'Eule';

  @override
  String get instrumentFlute => 'Flöte';

  @override
  String get instrumentHarp => 'Harfe';

  @override
  String get instrumentGlockenspiel => 'Glockenspiel';

  @override
  String get instrumentMarimba => 'Marimba';

  @override
  String get instrumentStrings => 'Streicher';

  @override
  String get instrumentClarinet => 'Klarinette';

  @override
  String get biomeMeadow => 'Sonnenwiese';

  @override
  String get biomeBlossom => 'Blütenhain';

  @override
  String get biomeAutumn => 'Herbstwald';

  @override
  String get pause => 'Pause';

  @override
  String get restartLevel => 'Level neu starten';

  @override
  String get undo => 'Rückgängig';

  @override
  String get hint => 'Tipp';

  @override
  String get paused => 'Pause';

  @override
  String get resume => 'Weiter';

  @override
  String get restart => 'Neustart';

  @override
  String get music => 'Musik';

  @override
  String get soundEffects => 'Soundeffekte';

  @override
  String get haptics => 'Vibration';

  @override
  String get theme => 'Design';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get boldSilhouettes => 'Kräftige Umrisse';

  @override
  String get reduceMotion => 'Weniger Bewegung';

  @override
  String get frameStats => 'Frame-Zeiten anzeigen';

  @override
  String get stressTest => 'Stresstest (40 Vögel)';

  @override
  String levelComplete(int number) {
    return 'Level $number geschafft!';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 Sterne mit höchstens $moves Zügen';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves Züge',
      one: '1 Zug',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Weiter';

  @override
  String get replay => 'Nochmal';

  @override
  String get noMovesLeft => 'Keine Züge mehr';

  @override
  String get stuckBody => 'Wähle einen Ausweg:';

  @override
  String get undoLastMove => 'Letzten Zug zurücknehmen';

  @override
  String get bestWithSound => 'Am schönsten mit Ton';

  @override
  String starterGift(int feathers) {
    return 'Startgeschenk +$feathers';
  }

  @override
  String get home => 'Home';

  @override
  String get dailySongComplete => 'Tageslied geschafft!';

  @override
  String get dailySongTitle => 'Tageslied';

  @override
  String get noFreeHints => 'Heute keine Tipps mehr übrig';

  @override
  String get hintOnUs => 'Gerade keine Werbung da, dieser Tipp geht auf uns';

  @override
  String get softStuckTitle => 'Von hier aus ist das Level nicht mehr lösbar';

  @override
  String get rewindLastGood => 'Zurück zum letzten guten Zug';

  @override
  String get extraBranch => 'Extra-Ast';

  @override
  String get extraBranchSub => 'Kurzes Video ansehen';

  @override
  String get keepTrying => 'Weiter versuchen';

  @override
  String get introGotIt => 'Alles klar';

  @override
  String get introNew => 'Neu in diesem Gebiet';

  @override
  String get introTwigsTitle => 'Dünne Zweige';

  @override
  String get introTwigsBody =>
      'Auf Zweige passen nur 2 oder 3 Vögel, ein ganzer Schwarm wird dort also nie fertig. Nutze sie als Parkplatz.';

  @override
  String get introSleepyTitle => 'Schlafmützen';

  @override
  String get introSleepyBody =>
      'Schlafende Vögel lassen sich nicht bewegen. Mach auf dem Ast direkt darüber oder darunter einen Schwarm fertig, dann weckt das Lied sie auf.';

  @override
  String get introEggsTitle => 'Geheimnisvolle Eier';

  @override
  String get introEggsBody =>
      'Eier belegen einen Platz auf dem Ast. Setz die Vögel vor einem Ei um, dann schlüpft ein neuer Vogel zum Sortieren.';

  @override
  String get allSettings => 'Alle Einstellungen';

  @override
  String pausedLevel(int number, String biome) {
    return 'Level $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Level $number spielen';
  }

  @override
  String get homeDailySong => 'Tageslied';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Serie: $days Tage',
      one: 'Serie: 1 Tag',
      zero: 'Starte eine Serie',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'Ab Level 16';

  @override
  String get homeBirdbook => 'Vogelbuch';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Garderobe';

  @override
  String get homeStore => 'Shop';

  @override
  String get homeSettings => 'Einstellungen';

  @override
  String homeFeathers(String count) {
    return '$count Federn';
  }

  @override
  String get homeBack => 'Zurück';

  @override
  String get homeLocked => 'Gesperrtes Level';

  @override
  String homeNewBiome(String biome) {
    return 'Willkommen! Neues Gebiet: $biome';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars Sterne',
      one: '1 Stern',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsSound => 'Ton';

  @override
  String get settingsLook => 'Aussehen';

  @override
  String get settingsBoldHint => 'Dunklere Umrisse für alle Vögel';

  @override
  String get settingsReduceHint => 'Sanftes Überblenden statt Bewegung';

  @override
  String get settingsSmoothMotion => 'Flüssige Bewegung';

  @override
  String get settingsSmoothMotionHint =>
      'Nutzt die höchste Bildwiederholrate deines Displays';

  @override
  String get settingsHelp => 'Hilfe';

  @override
  String get settingsHowToPlay => 'So wird gespielt';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsRestore => 'Käufe wiederherstellen';

  @override
  String get settingsPrivacy => 'Datenschutzerklärung';

  @override
  String get settingsTerms => 'Nutzungsbedingungen';

  @override
  String get linkOpenFailed => 'Seite konnte nicht geöffnet werden';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (Build $build)';
  }

  @override
  String get settingsComingSoon => 'Kommt bald';

  @override
  String get storeTitle => 'Shop';

  @override
  String get storeOneTime => 'Einmalig';

  @override
  String get storeRemoveAds => 'Werbung entfernen';

  @override
  String get storeRemoveAdsBody =>
      'Entfernt Werbung zwischen den Levels. Freiwillige Videos für Tipps bleiben verfügbar.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Werbung entfernen · $price';
  }

  @override
  String get storeBundle => 'Dankeschön-Paket';

  @override
  String get storeBundleBody =>
      '„Werbung entfernen“ und alle drei Outfit-Pakete.';

  @override
  String storeBestValue(String amount) {
    return 'Bestes Angebot · spart $amount';
  }

  @override
  String get storeOutfitPacks => 'Outfit-Pakete';

  @override
  String get storeKnits => 'Strick & Co.';

  @override
  String get storeKnitsBody => '5 Strickmuster für Mützen und Schals';

  @override
  String get storeBlooms => 'Frühlingsblüten';

  @override
  String get storeBloomsBody => '5 Muster für Blumenkränze und Schleifen';

  @override
  String get storeParty => 'Partyzeit';

  @override
  String get storePartyBody => '5 Muster für Partyhüte und Sonnenhüte';

  @override
  String get storeOwned => 'Gehört dir';

  @override
  String get storeRestore => 'Käufe wiederherstellen';

  @override
  String get storePrivacy => 'Datenschutz';

  @override
  String get storeTerms => 'Bedingungen';

  @override
  String get storeComingSoon => 'Kommt bald';

  @override
  String get howToTitle => 'So wird gespielt';

  @override
  String howToStep(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get howToSortTitle => 'Sortiere die Vögel';

  @override
  String get howToSortBody =>
      'Tippe auf einen Vogel, dann auf einen Ast. Vögel setzen sich nur zu ihresgleichen.';

  @override
  String get howToSingTitle => 'Ein voller Ast singt';

  @override
  String get howToSingBody =>
      'Vier gleiche Vögel singen zusammen, fliegen davon und machen den Ast wieder frei.';

  @override
  String get howToSongTitle => 'Jeder Schwarm bereichert das Lied';

  @override
  String get howToSongBody =>
      'Jeder Vogel spielt sein eigenes Instrument. Schließe ein Level ab, um die ganze Melodie zu hören.';

  @override
  String get howToSkip => 'Überspringen';

  @override
  String get howToNext => 'Weiter';

  @override
  String get howToGotIt => 'Alles klar';

  @override
  String get loadingText => 'Der Schwarm sammelt sich…';

  @override
  String get birdbookBack => 'Zurück';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Federn',
      one: '1 Feder',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Vogelbuch';

  @override
  String birdbookDiscovered(int found, int total) {
    return '$found von $total entdeckt';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'Kommt bald';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Neugierig';

  @override
  String get birdbookPersonalityCalm => 'Ruhig';

  @override
  String get birdbookPersonalityEnergetic => 'Quirlig';

  @override
  String get birdbookPersonalityPlayful => 'Verspielt';

  @override
  String get birdbookPersonalityConfident => 'Selbstbewusst';

  @override
  String get birdbookPersonalitySleepy => 'Verschlafen';

  @override
  String get birdbookFactTitle => 'Echtes Vogelwissen';

  @override
  String get birdbookFactRobin =>
      'Wanderdrosseln gehören oft zu den ersten Vögeln, die in der Morgendämmerung singen.';

  @override
  String get birdbookFactBluebird =>
      'Das Blau der Hüttensänger ist kein Farbstoff. Winzige Strukturen in den Federn streuen das Licht, ähnlich wie der Himmel blau erscheint.';

  @override
  String get birdbookFactFinch =>
      'Goldzeisige fressen fast nur Samen. Das ist selbst unter Singvögeln ungewöhnlich.';

  @override
  String get birdbookFactParakeet =>
      'Wilde Wellensittiche leben in großen Schwärmen in ganz Australien und sind von Natur aus grün und gelb.';

  @override
  String get birdbookFactCardinal =>
      'Beim Rotkardinal singen Männchen und Weibchen. Das ist unter nordamerikanischen Singvögeln selten.';

  @override
  String get birdbookFactOwl =>
      'Eulen können ihre Augen nicht in den Höhlen bewegen. Stattdessen drehen sie den Kopf, und zwar bis zu etwa 270 Grad.';

  @override
  String get birdbookOutfits => 'Outfits';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned von $total';
  }

  @override
  String get birdbookNoOutfit => 'Trägt noch nichts.';

  @override
  String get birdbookOpenWardrobe => 'Zur Garderobe';

  @override
  String get shareButton => 'Teilen';

  @override
  String get shareCardFooter => 'Featherwell · Vogel-Sortierpuzzle';

  @override
  String shareAppText(String link) {
    return 'Ich sortiere Vögel und lasse Lieder entstehen: in Featherwell, einem ruhigen Vogel-Sortierpuzzle. Spiel mit: $link';
  }

  @override
  String get settingsShare => 'Featherwell teilen';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String shareBirdText(String species, String link) {
    return 'Darf ich vorstellen? Mein Vogel in Featherwell: $species! $link';
  }

  @override
  String get dailyTitle => 'Tageslied';

  @override
  String get dailyUnavailable =>
      'Das heutige Lied wird noch vorbereitet. Schau bald wieder vorbei.';

  @override
  String get dailyPlayToday => 'Heutiges Lied spielen';

  @override
  String get dailyCollectedToday => 'Die heutige Melodie ist gesammelt';

  @override
  String get dailyReplayBoard => 'Nochmal spielen';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Schwärme',
      one: '1 Schwarm',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return '$instrument $word';
  }

  @override
  String get dailyWordMorning => 'am Morgen';

  @override
  String get dailyWordMoonlit => 'im Mondschein';

  @override
  String get dailyWordSunny => 'in der Sonne';

  @override
  String get dailyWordRainy => 'im Regen';

  @override
  String get dailyWordGentle => 'zum Träumen';

  @override
  String get dailyWordDewy => 'im Morgentau';

  @override
  String get dailyWordBreezy => 'im Wind';

  @override
  String get dailyWordStarlit => 'unter Sternen';

  @override
  String get dailyWordCozy => 'am Kamin';

  @override
  String get dailyWordGolden => 'im Goldlicht';

  @override
  String get dailyWordMisty => 'im Nebel';

  @override
  String get dailyWordTwilight => 'im Zwielicht';

  @override
  String get dailyLockedTitle => 'Tageslied';

  @override
  String get dailyLockedBody => 'Wird nach Level 15 freigeschaltet.';

  @override
  String get dailyStreak => 'Serie';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spiele noch $count Tage, um den Nachteulen-Schal freizuschalten.',
      one: 'Spiele noch 1 Tag, um den Nachteulen-Schal freizuschalten.',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'Sieben Tage in Folge! Der Nachteulen-Schal gehört dir.';

  @override
  String get dailyCollectedTitle => 'Gesammelte Melodien';

  @override
  String get dailyPlayMelody => 'Melodie abspielen';

  @override
  String get dailyStopMelody => 'Melodie stoppen';

  @override
  String get dailyEmptyTitle => 'Noch keine Melodien';

  @override
  String get dailyEmptyBody =>
      'Spiele das heutige Tageslied, dann landet seine Melodie hier und du kannst sie jederzeit wieder anhören.';

  @override
  String get wardrobeTitle => 'Garderobe';

  @override
  String get wardrobeWearing => 'Aktiv';

  @override
  String get wardrobeOwned => 'Gehört dir';

  @override
  String get wardrobeBuy => 'Kaufen';

  @override
  String get wardrobeCancel => 'Nicht jetzt';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dir fehlen noch $count Federn. Spiele ein paar Level, um sie zu verdienen!',
      one:
          'Dir fehlt noch 1 Feder. Spiele ein paar Level, um sie zu verdienen!',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$shape · $variant';
  }

  @override
  String get wardrobeShapeBeanie => 'Mütze';

  @override
  String get wardrobeShapeFlowerCrown => 'Blumenkranz';

  @override
  String get wardrobeShapePartyHat => 'Partyhut';

  @override
  String get wardrobeShapeSunHat => 'Sonnenhut';

  @override
  String get wardrobeShapeBow => 'Schleife';

  @override
  String get wardrobeShapeScarf => 'Schal';

  @override
  String get wardrobeClassicBeanie => 'Beerenmütze';

  @override
  String get wardrobeClassicFlowerCrown => 'Blumenkranz';

  @override
  String get wardrobeClassicPartyHat => 'Partyhut';

  @override
  String get wardrobeClassicSunHat => 'Sonnenhut';

  @override
  String get wardrobeClassicBow => 'Schleife';

  @override
  String get wardrobeClassicScarf => 'Strickschal';

  @override
  String get wardrobeColorwayMeadow => 'Wiese';

  @override
  String get wardrobeColorwayBlossom => 'Blüte';

  @override
  String get wardrobeColorwayAutumn => 'Herbst';

  @override
  String get wardrobeColorwayNight => 'Nacht';

  @override
  String get wardrobePatternDots => 'Punkte';

  @override
  String get wardrobePatternStripes => 'Streifen';

  @override
  String get wardrobePatternPatchwork => 'Patchwork';

  @override
  String get wardrobePatternPlaid => 'Karo';

  @override
  String get wardrobePackKnits => 'Strick & Co.';

  @override
  String get wardrobePackBlooms => 'Frühlingsblüten';

  @override
  String get wardrobePackParty => 'Partyzeit';

  @override
  String get completeFullSong => 'Das ganze Lied';

  @override
  String get pauseDeveloper => 'Entwicklung';

  @override
  String get howToSongBanner => 'Wellensittich-Schwarm!';

  @override
  String get howToSongChip => 'Neu im Lied: Marimba';

  @override
  String get soundChipDismiss => 'Schließen';

  @override
  String get wardrobeTabHead => 'Kopf';

  @override
  String get wardrobeTabNeck => 'Hals';

  @override
  String get birdbookFactRobin2 =>
      'Bei der Jagd neigt die Wanderdrossel den Kopf, damit ein Auge Würmer erspähen kann, die sich im Gras bewegen.';

  @override
  String get birdbookFactRobin3 =>
      'Die Eier der Wanderdrossel sind so schön himmelblau, dass der Farbton auf Englisch nach ihnen benannt ist: „robin\'s egg blue“.';

  @override
  String get birdbookFactRobin4 =>
      'Im Herbst und Winter fressen Wanderdrosseln statt Würmern viele Beeren und Früchte.';

  @override
  String get birdbookFactRobin5 =>
      'Die Wanderdrossel ist die größte Drossel Nordamerikas.';

  @override
  String get birdbookFactRobin6 =>
      'Für englische Ohren klingt das Lied der Wanderdrossel wie „cheerily, cheer up, cheer up“, also etwa „fröhlich, Kopf hoch, Kopf hoch“.';

  @override
  String get birdbookFactRobin7 =>
      'Das Weibchen der Wanderdrossel baut das Nest und formt Schlamm und Gras mit der Brust zu einer Mulde.';

  @override
  String get birdbookFactRobin8 =>
      'Junge Wanderdrosseln können das Nest etwa zwei Wochen nach dem Schlüpfen verlassen.';

  @override
  String get birdbookFactRobin9 =>
      'Eine Wanderdrossel-Familie kann in einem Jahr bis zu drei Bruten großziehen.';

  @override
  String get birdbookFactRobin10 =>
      'Im Winter schlafen Wanderdrosseln oft in großen Gruppen, manchmal sind es Tausende Vögel.';

  @override
  String get birdbookFactBluebird2 =>
      'Ein Hüttensänger kann ein winziges Insekt im Gras aus etwa 18 Metern Entfernung erkennen.';

  @override
  String get birdbookFactBluebird3 =>
      'Hüttensänger sitzen gern auf einer niedrigen Warte und lassen sich dann zu Boden fallen, um Insekten zu fangen.';

  @override
  String get birdbookFactBluebird4 =>
      'Rotkehl-Hüttensänger nisten in Baumhöhlen und ziehen auch gern in Nistkästen ein.';

  @override
  String get birdbookFactBluebird5 =>
      'Die meisten Eier von Hüttensängern sind blassblau, aber einige Weibchen legen weiße.';

  @override
  String get birdbookFactBluebird6 =>
      'Junge Hüttensänger helfen ihren Eltern manchmal, die nächste Brut zu füttern.';

  @override
  String get birdbookFactBluebird7 =>
      'Im Winter fressen Hüttensänger Beeren, zum Beispiel von Stechpalme, Hartriegel und Wacholder.';

  @override
  String get birdbookFactBluebird8 =>
      'Weibliche Hüttensänger sind zart graublau, Flügel und Schwanz leuchten kräftiger blau.';

  @override
  String get birdbookFactBluebird9 =>
      'Von Menschen aufgehängte Nistkästen haben geholfen, dass Hüttensänger wieder häufig wurden.';

  @override
  String get birdbookFactBluebird10 =>
      'Der Gesang der Hüttensänger ist ein leises, sanftes Trällern, das man leicht überhört.';

  @override
  String get birdbookFactFinch2 =>
      'Männliche Goldzeisige werden im Frühling leuchtend gelb und im Winter sanft olivbraun.';

  @override
  String get birdbookFactFinch3 =>
      'Goldzeisige wechseln ihr Körpergefieder zweimal im Jahr: im Frühling und im Herbst.';

  @override
  String get birdbookFactFinch4 =>
      'Goldzeisige warten mit dem Nisten bis zum Hochsommer, wenn Disteln und Blumen voller Samen sind.';

  @override
  String get birdbookFactFinch5 =>
      'Das Nest eines Goldzeisigs ist so dicht gewebt, dass es Wasser halten kann.';

  @override
  String get birdbookFactFinch6 =>
      'Goldzeisige fliegen hüpfend auf und ab, wie in einer kleinen Achterbahn.';

  @override
  String get birdbookFactFinch7 =>
      'Der Flugruf des Goldzeisigs klingt ein bisschen wie das englische „po-ta-to-chip“ (Kartoffelchip).';

  @override
  String get birdbookFactFinch8 =>
      'Goldzeisige sind Akrobaten: Um an Samen zu kommen, hängen sie sich sogar kopfüber.';

  @override
  String get birdbookFactFinch9 =>
      'Der Goldzeisig ist der Staatsvogel der US-Bundesstaaten Iowa, New Jersey und Washington.';

  @override
  String get birdbookFactFinch10 =>
      'Goldzeisige polstern ihr Nest mit weichem Distelflaum schön kuschelig aus.';

  @override
  String get birdbookFactParakeet2 =>
      'Wellensittiche sind kleine Papageien aus Australien.';

  @override
  String get birdbookFactParakeet3 =>
      'Wilde Wellensittiche ziehen weit durch trockenes Land, um Wasser und Samen zu finden.';

  @override
  String get birdbookFactParakeet4 =>
      'Einige Kopffedern der Wellensittiche leuchten unter ultraviolettem Licht. Wellensittiche können es sehen, Menschen nicht.';

  @override
  String get birdbookFactParakeet5 =>
      'Die kahle Stelle über dem Schnabel ist bei erwachsenen Wellensittich-Männchen oft blau und bei Weibchen braun.';

  @override
  String get birdbookFactParakeet6 =>
      'Ein Wellensittich namens Puck lernte mehr als 1.700 Wörter.';

  @override
  String get birdbookFactParakeet7 =>
      'Bei Wellensittichen zeigen zwei Zehen nach vorn und zwei nach hinten. Perfekt, um sich an Ästen festzuhalten.';

  @override
  String get birdbookFactParakeet8 =>
      'Beim Klettern nutzen Wellensittiche ihren Schnabel wie einen zusätzlichen Fuß.';

  @override
  String get birdbookFactParakeet9 =>
      'Wilde Wellensittiche nisten meist in Baumhöhlen.';

  @override
  String get birdbookFactParakeet10 =>
      'Blau, Weiß und andere Farben stammen aus der Zucht von Wellensittichen. Wilde sind grün und gelb.';

  @override
  String get birdbookFactCardinal2 =>
      'Rotkardinäle fliegen im Winter nicht nach Süden. Sie bleiben das ganze Jahr in ihrer Heimat.';

  @override
  String get birdbookFactCardinal3 =>
      'Das Rot der Rotkardinäle kommt von Farbstoffen in den Beeren und Samen, die sie fressen.';

  @override
  String get birdbookFactCardinal4 =>
      'Das Männchen des Rotkardinals füttert das Weibchen oft mit einem Samen, von Schnabel zu Schnabel.';

  @override
  String get birdbookFactCardinal5 =>
      'Der Rotkardinal ist der Staatsvogel von sieben US-Bundesstaaten, mehr als jeder andere Vogel.';

  @override
  String get birdbookFactCardinal6 =>
      'Weibliche Rotkardinäle sind warm beigebraun, mit Rot an Flügeln, Schwanz und Haube.';

  @override
  String get birdbookFactCardinal7 =>
      'Rotkardinäle picken manchmal an Fenster, weil sie ihr Spiegelbild für einen anderen Vogel halten.';

  @override
  String get birdbookFactCardinal8 =>
      'Junge Rotkardinäle haben dunkle Schnäbel, die beim Heranwachsen orangerot werden.';

  @override
  String get birdbookFactCardinal9 =>
      'Mit seinem dicken Schnabel knackt der Rotkardinal mühelos Sonnenblumenkerne.';

  @override
  String get birdbookFactCardinal10 =>
      'Rotkardinäle können in einem Jahr bis zu drei Bruten großziehen.';

  @override
  String get birdbookFactOwl2 =>
      'Dank weicher, gefranster Federränder fliegen Eulen fast lautlos.';

  @override
  String get birdbookFactOwl3 =>
      'Eine Schleiereule findet eine Maus in völliger Dunkelheit, allein mit dem Gehör.';

  @override
  String get birdbookFactOwl4 =>
      'Bei manchen Eulen sitzt ein Ohr höher als das andere. So hören sie genau, woher ein Geräusch kommt.';

  @override
  String get birdbookFactOwl5 =>
      'Die „Ohren“ oben auf dem Kopf mancher Eulen sind nur Federn. Die echten Ohren sind seitlich versteckt.';

  @override
  String get birdbookFactOwl6 =>
      'Eulen verschlucken kleine Beute im Ganzen und würgen Fell und Knochen später als kleines Gewölle wieder hoch.';

  @override
  String get birdbookFactOwl7 =>
      'Auf Englisch heißt eine Gruppe von Eulen „parliament“, also Parlament.';

  @override
  String get birdbookFactOwl8 =>
      'Eulenaugen sind keine runden Kugeln. Sie haben eher die Form von Röhren.';

  @override
  String get birdbookFactOwl9 =>
      'Der Elfenkauz ist eine der kleinsten Eulen und nur etwa 13 cm groß.';

  @override
  String get birdbookFactOwl10 =>
      'Eulen leben auf allen Kontinenten außer der Antarktis.';

  @override
  String get settingsContact => 'Schreib uns';

  @override
  String get contactEmailSubject => 'Feedback zu Featherwell';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nApp-Version: $version ($build)\nPlattform: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'Es konnte keine Mail-App geöffnet werden. Schreib uns an $email';
  }

  @override
  String get settingsDeleteData => 'Meine Daten löschen';

  @override
  String get deleteDataTitle => 'Alle deine Daten löschen?';

  @override
  String get deleteDataBody =>
      'Das löscht deinen Levelfortschritt, deine Federn, deine Outfits, dein Vogelbuch, deinen Tageslied-Verlauf und deine Einstellungen auf diesem Gerät. Sobald es Online-Funktionen gibt, werden auch dein anonymes Online-Konto und alles, was damit auf unserem Server gespeichert ist, gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get deleteDataConfirm => 'Alles löschen';

  @override
  String get deleteDataCancel => 'Daten behalten';

  @override
  String get deleteDataDone => 'Deine Daten wurden gelöscht.';

  @override
  String get adNoVideo =>
      'Gerade kein Video verfügbar. Versuch es gleich nochmal.';

  @override
  String get hintAdTitle => 'Keine Gratis-Tipps mehr für heute';

  @override
  String get hintAdWatch => 'Video ansehen, Tipp erhalten';

  @override
  String get notNow => 'Nicht jetzt';

  @override
  String get doubleFeathers => 'Verdoppeln';

  @override
  String get feathersDoubled => 'Verdoppelt!';

  @override
  String get homeFeathersTitle => 'Gratis-Federn';

  @override
  String homeFeathersBody(int feathers) {
    return 'Video ansehen für +$feathers';
  }

  @override
  String homeFeathersWait(int minutes) {
    return 'Wieder in $minutes Min.';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return '+$feathers Federn';
  }

  @override
  String get outfitTrial => 'Einen Tag testen';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Video $done von $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'Rette deine $days-Tage-Serie';
  }

  @override
  String get streakSaverBody =>
      'Gestern hast du ausgelassen. Sieh dir ein Video an und deine Serie geht weiter.';

  @override
  String get streakSaverButton => 'Serie retten';

  @override
  String get streakSaved => 'Serie gerettet!';

  @override
  String get skipLevel => 'Level überspringen';

  @override
  String get levelEndAdTitle => 'Bonusfedern';

  @override
  String levelEndAdBody(int feathers) {
    return 'Sieh dir ein kurzes Video an: +$feathers Federn';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return 'Start in $seconds…';
  }

  @override
  String get levelEndAdNoThanks => 'Nein danke';

  @override
  String get levelEndAdWatchNow => 'Jetzt ansehen';

  @override
  String get settingsPrivacyChoices => 'Datenschutzoptionen';

  @override
  String get settingsPrivacyChoicesSub =>
      'Ändere, wie Werbung deine Daten nutzt';

  @override
  String get reminderAskTitle => 'Dürfen wir dich sanft erinnern?';

  @override
  String get reminderAskBody =>
      'Wir können dir Bescheid geben, wenn ein neues Tageslied bereit ist. Nie öfter als ein paar Mal pro Woche.';

  @override
  String get reminderAskYes => 'Ja, gern';

  @override
  String get reminderAskNo => 'Nicht jetzt';

  @override
  String get settingsReminders => 'Erinnerungen';

  @override
  String get settingsRemindersSubtitle => 'Hinweise zu Tageslied und Serie';

  @override
  String get settingsRemindersBlocked =>
      'Aktiviere Mitteilungen für Featherwell in den Einstellungen deines Handys.';

  @override
  String get reminderDayOneTitle => 'Deine Vögel vermissen dich';

  @override
  String get reminderDayOneBody1 => 'Ein neuer Schwarm wartet auf dem Ast.';

  @override
  String get reminderDayOneBody2 =>
      'Sortiere ein paar Vögel und hör zu, wie das Lied wächst.';

  @override
  String get reminderDayOneBody3 =>
      'Dein nächstes Level wartet, ganz ohne Eile.';

  @override
  String get reminderComeBackTitle => 'Die Vögel warten schon';

  @override
  String reminderComeBackBody1(int level) {
    return 'Level $level wartet, ganz ohne Eile.';
  }

  @override
  String get reminderComeBackBody2 => 'Ein neuer Schwarm wartet auf dem Ast.';

  @override
  String get reminderComeBackBody3 =>
      'Sortiere ein paar Vögel und hör zu, wie das Lied wächst.';

  @override
  String get reminderDailyTitle => 'Das heutige Tageslied ist da';

  @override
  String get reminderDailyBody1 =>
      'Sammle die heutige Melodie für deine Spieluhr.';

  @override
  String get reminderDailyBody2 =>
      'Ein frisches Puzzle und eine neue Melodie warten.';

  @override
  String get reminderDailyBody3 =>
      'Deine Vögel haben heute ein neues Lied für dich.';

  @override
  String reminderStreakTitle(int streak) {
    return 'Deine $streak-Tage-Serie endet heute Nacht';
  }

  @override
  String get reminderStreakBody1 =>
      'Spiele das heutige Tageslied, damit sie weitergeht.';

  @override
  String get reminderStreakBody2 =>
      'Ein kurzes Lied hält deine Serie am Leben.';

  @override
  String storeThanks(String item) {
    return 'Danke! Das gehört jetzt dir: $item';
  }

  @override
  String get storePending =>
      'Dein Kauf steht noch aus. Er wird freigeschaltet, sobald die Zahlung eingegangen ist.';

  @override
  String get storeFailed => 'Der Kauf hat nicht geklappt.';

  @override
  String get storeUnavailable =>
      'Der Shop ist gerade nicht verfügbar. Bitte versuch es später nochmal.';

  @override
  String get storeItemUnavailable =>
      'Dieser Artikel ist noch nicht verfügbar. Bitte versuch es später nochmal.';

  @override
  String get storeRestored => 'Deine Käufe sind wiederhergestellt.';

  @override
  String get storeNothingToRestore =>
      'Für dieses Store-Konto gibt es keine Käufe zum Wiederherstellen.';

  @override
  String get storeRestoreFailed =>
      'Der Store ist nicht erreichbar. Bitte versuch es nochmal.';

  @override
  String homeBiomeUnlocks(int level) {
    return 'Ab Level $level';
  }

  @override
  String get accountSignInGoogle => 'Mit Google anmelden';

  @override
  String get accountSignInApple => 'Mit Apple anmelden';

  @override
  String get accountSignInGoogleSub =>
      'Sichere deinen Fortschritt und spiele auf jedem Gerät';

  @override
  String get accountSignInEmail => 'Mit E-Mail anmelden';

  @override
  String accountSignedInAs(String name) {
    return 'Angemeldet als $name';
  }

  @override
  String get accountSignOut => 'Abmelden';

  @override
  String get accountSignOutSub => 'Der Fortschritt auf diesem Gerät bleibt';

  @override
  String get accountUsername => 'Name in der Bestenliste';

  @override
  String get accountOffline => 'Online-Funktionen sind gerade offline';

  @override
  String get accountSigningIn => 'Du wirst angemeldet…';

  @override
  String get accountConnecting => 'Verbinden…';

  @override
  String get accountSignedIn =>
      'Angemeldet. Dein Fortschritt ist in deinem Konto gespeichert.';

  @override
  String get accountSignInCanceled => 'Anmeldung abgebrochen';

  @override
  String get accountSignInFailed =>
      'Anmeldung fehlgeschlagen. Bitte versuch es nochmal.';

  @override
  String get accountSignInOffline =>
      'Du bist offline. Versuch es nochmal, sobald du verbunden bist.';

  @override
  String get accountWrongCredentials =>
      'E-Mail und Passwort passen nicht zusammen.';

  @override
  String get accountSignedOut => 'Abgemeldet';

  @override
  String get emailSignInTitle => 'Mit E-Mail anmelden';

  @override
  String get emailSignInBody =>
      'Für Konten, die wir für dich erstellt haben. Neu hier? Dann nutze die Anmeldeoptionen oben.';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get emailSignInButton => 'Anmelden';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get usernameTitle => 'Dein Name in der Bestenliste';

  @override
  String get usernameHint =>
      '3 bis 20 Zeichen: A–Z, Ziffern oder _, beginnend mit einem Buchstaben';

  @override
  String get usernameTaken => 'Der Name ist vergeben. Versuch einen anderen.';

  @override
  String get usernameInvalid =>
      'Der Name geht leider nicht. Versuch einen anderen.';

  @override
  String get usernameSaved => 'Name gespeichert';

  @override
  String get leaderboardTitle => 'Heutige Bestenliste';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen dabei',
      one: '1 Person dabei',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty =>
      'Noch hat niemand das heutige Lied geschafft. Mach du den Anfang!';

  @override
  String get leaderboardOffline =>
      'Geh online, um zu sehen, wie es bei den anderen lief.';

  @override
  String get leaderboardYou => 'Du';

  @override
  String leaderboardMoves(int moves) {
    return '$moves Züge';
  }

  @override
  String get leaderboardEditName => 'Name ändern';

  @override
  String get updateAvailable => 'Eine neue Version von Featherwell ist da.';

  @override
  String get updateRequired =>
      'Bitte aktualisiere Featherwell, um weiterzuspielen.';

  @override
  String get updateButton => 'Update';

  @override
  String get updateLater => 'Später';

  @override
  String get updateOfferTitle => 'Eine neue Version ist da';

  @override
  String get updateOfferBody =>
      'Hol dir jetzt die neuesten Verbesserungen und frische Lieder. Es dauert nur einen Moment.';

  @override
  String get updateNow => 'Jetzt updaten';

  @override
  String get settingsRate => 'Featherwell bewerten';

  @override
  String get phaseHatchling => 'Küken';

  @override
  String get phaseFledgling => 'Jungvogel';

  @override
  String get phaseSongbird => 'Singvogel';

  @override
  String get phaseChorus => 'Vogelchor';

  @override
  String get phaseFlockLeader => 'Leitvogel';

  @override
  String get phaseMaestro => 'Maestro';

  @override
  String get phaseTaglineHatchling => 'Erste Lieder auf der Morgenwiese';

  @override
  String get phaseTaglineFledgling => 'Mit offenen Flügeln über Wildblumen';

  @override
  String get phaseTaglineSongbird => 'Melodien zwischen den Blüten';

  @override
  String get phaseTaglineChorus => 'Jeder Ast stimmt mit ein';

  @override
  String get phaseTaglineFlockLeader =>
      'Dem Schwarm voran durch goldene Wälder';

  @override
  String get phaseTaglineMaestro => 'Der ganze Wald spielt dein Lied';

  @override
  String hudPhase(String phase, int number, int total) {
    return '$phase · $number/$total';
  }

  @override
  String levelCompletePhase(String phase, int number, int total) {
    return '$phase · $number von $total';
  }

  @override
  String difficultyBonus(int amount) {
    return '+$amount Schwierigkeitsbonus';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return '$phase geschafft!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'Als Nächstes: $phase · $biome';
  }

  @override
  String get phaseFinal => 'Vom Küken zum Maestro. Der ganze Wald gehört dir.';

  @override
  String phaseChestFeathers(int amount) {
    return '+$amount Federn';
  }

  @override
  String phaseChestItem(String item) {
    return 'Neues Outfit: $item';
  }

  @override
  String get phaseContinue => 'Weiter';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Phase $number von $count';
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
    return 'Truhe am Ende dieser Phase: $amount Federn';
  }

  @override
  String get phaseBannerAllDone => 'Alle Phasen geschafft';

  @override
  String phaseSignNumber(int number) {
    return 'Phase $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'Das heutige Tageslied wartet: +$amount Federn';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Komm morgen wieder: Tag $day deiner Serie';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Level bis zum Tageslied',
      one: 'Noch 1 Level bis zum Tageslied',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Level bis zur Truhe „$phase“',
      one: 'Noch 1 Level bis zur Truhe „$phase“',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Federn bis zum neuen Outfit',
      one: 'Noch 1 Feder bis zum neuen Outfit',
    );
    return '$_temp0';
  }
}
