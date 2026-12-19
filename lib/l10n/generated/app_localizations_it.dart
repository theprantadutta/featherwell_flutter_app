// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Puzzle di uccellini';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Canzone del livello, strumenti in gioco: $count di $total';
  }

  @override
  String flockTitle(String species) {
    return 'Stormo $species!';
  }

  @override
  String joinsTheSong(String instrument) {
    return 'La canzone cresce: $instrument';
  }

  @override
  String levelTitle(int number) {
    return 'Livello $number';
  }

  @override
  String get speciesRobin => 'Tordo';

  @override
  String get speciesBluebird => 'Sialia';

  @override
  String get speciesFinch => 'Lucherino';

  @override
  String get speciesParakeet => 'Cocorita';

  @override
  String get speciesCardinal => 'Cardinale';

  @override
  String get speciesOwl => 'Gufo';

  @override
  String get instrumentFlute => 'Flauto';

  @override
  String get instrumentHarp => 'Arpa';

  @override
  String get instrumentGlockenspiel => 'Glockenspiel';

  @override
  String get instrumentMarimba => 'Marimba';

  @override
  String get instrumentStrings => 'Archi';

  @override
  String get instrumentClarinet => 'Clarinetto';

  @override
  String get biomeMeadow => 'Prato soleggiato';

  @override
  String get biomeBlossom => 'Boschetto in fiore';

  @override
  String get biomeAutumn => 'Bosco d\'autunno';

  @override
  String get pause => 'Pausa';

  @override
  String get restartLevel => 'Ricomincia il livello';

  @override
  String get undo => 'Annulla';

  @override
  String get hint => 'Indizio';

  @override
  String get paused => 'In pausa';

  @override
  String get resume => 'Riprendi';

  @override
  String get restart => 'Riavvia';

  @override
  String get music => 'Musica';

  @override
  String get soundEffects => 'Effetti';

  @override
  String get haptics => 'Vibrazione';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get boldSilhouettes => 'Sagome marcate';

  @override
  String get reduceMotion => 'Riduci animazioni';

  @override
  String get frameStats => 'Mostra tempi dei fotogrammi';

  @override
  String get stressTest => 'Stress test (40 uccellini)';

  @override
  String levelComplete(int number) {
    return 'Livello $number completato!';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 stelle con $moves mosse o meno';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves mosse',
      one: '$moves mossa',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Avanti';

  @override
  String get replay => 'Rigioca';

  @override
  String get noMovesLeft => 'Nessuna mossa rimasta';

  @override
  String get stuckBody => 'Scegli una via d\'uscita:';

  @override
  String get undoLastMove => 'Annulla l\'ultima mossa';

  @override
  String get bestWithSound => 'Meglio con l\'audio';

  @override
  String starterGift(int feathers) {
    return 'Regalo di benvenuto +$feathers';
  }

  @override
  String get home => 'Home';

  @override
  String get dailySongComplete => 'Canzone del giorno completata!';

  @override
  String get dailySongTitle => 'Canzone del giorno';

  @override
  String get noFreeHints => 'Indizi finiti per oggi';

  @override
  String get hintOnUs => 'Nessuna pubblicità ora, questo lo offriamo noi';

  @override
  String get softStuckTitle => 'Da qui non si può più finire';

  @override
  String get rewindLastGood => 'Torna alla tua ultima mossa buona';

  @override
  String get extraBranch => 'Ramo extra';

  @override
  String get extraBranchSub => 'Guarda un breve video';

  @override
  String get keepTrying => 'Continua a provare';

  @override
  String get introGotIt => 'Ho capito';

  @override
  String get introNew => 'Novità in questo luogo';

  @override
  String get introTwigsTitle => 'Rametti sottili';

  @override
  String get introTwigsBody =>
      'Un rametto regge solo 2 o 3 uccellini, quindi lì uno stormo non si completa mai. Usalo per parcheggiarli.';

  @override
  String get introSleepyTitle => 'Uccellini addormentati';

  @override
  String get introSleepyBody =>
      'Gli uccellini addormentati non si spostano. Completa uno stormo sul ramo appena sopra o sotto di loro e la canzone li sveglierà.';

  @override
  String get introEggsTitle => 'Uova a sorpresa';

  @override
  String get introEggsBody =>
      'Un uovo occupa un posto sul ramo. Sposta gli uccellini che ha davanti e si schiude: un nuovo uccellino da ordinare!';

  @override
  String get allSettings => 'Tutte le impostazioni';

  @override
  String pausedLevel(int number, String biome) {
    return 'Livello $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Gioca il livello $number';
  }

  @override
  String get homeDailySong => 'Canzone del giorno';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Serie di $days giorni',
      one: 'Serie di $days giorno',
      zero: 'Inizia una serie',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'Dopo il livello 15';

  @override
  String get homeBirdbook => 'Album alato';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Guardaroba';

  @override
  String get homeStore => 'Negozio';

  @override
  String get homeSettings => 'Impostazioni';

  @override
  String homeFeathers(String count) {
    return 'Piume: $count';
  }

  @override
  String get homeBack => 'Indietro';

  @override
  String get homeLocked => 'Livello bloccato';

  @override
  String homeNewBiome(String biome) {
    return 'Ecco a te: $biome!';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars stelle',
      one: '$stars stella',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsSound => 'Audio';

  @override
  String get settingsLook => 'Aspetto';

  @override
  String get settingsBoldHint => 'Contorni più scuri su ogni uccellino';

  @override
  String get settingsReduceHint => 'Dissolvenze al posto dei movimenti';

  @override
  String get settingsSmoothMotion => 'Animazioni fluide';

  @override
  String get settingsSmoothMotionHint =>
      'Usa la frequenza massima del tuo schermo';

  @override
  String get settingsHelp => 'Aiuto';

  @override
  String get settingsHowToPlay => 'Come si gioca';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsRestore => 'Ripristina acquisti';

  @override
  String get settingsPrivacy => 'Informativa sulla privacy';

  @override
  String get settingsTerms => 'Termini di servizio';

  @override
  String get linkOpenFailed => 'Impossibile aprire la pagina';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (build $build)';
  }

  @override
  String get settingsComingSoon => 'In arrivo';

  @override
  String get storeTitle => 'Negozio';

  @override
  String get storeOneTime => 'Una tantum';

  @override
  String get storeRemoveAds => 'Rimuovi pubblicità';

  @override
  String get storeRemoveAdsBody =>
      'Rimuove la pubblicità tra i livelli. I video facoltativi per gli indizi restano disponibili.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Rimuovi pubblicità · $price';
  }

  @override
  String get storeBundle => 'Pacchetto Sostegno';

  @override
  String get storeBundleBody =>
      'Rimuovi pubblicità e tutti e tre i pacchetti di outfit.';

  @override
  String storeBestValue(String amount) {
    return 'Più conveniente · risparmi $amount';
  }

  @override
  String get storeOutfitPacks => 'Pacchetti di outfit';

  @override
  String get storeKnits => 'Lana e coccole';

  @override
  String get storeKnitsBody => '5 fantasie a maglia per berretti e sciarpe';

  @override
  String get storeBlooms => 'Fiori di primavera';

  @override
  String get storeBloomsBody => '5 fantasie per corone di fiori e fiocchi';

  @override
  String get storeParty => 'Aria di festa';

  @override
  String get storePartyBody =>
      '5 fantasie per cappellini da festa e cappelli da sole';

  @override
  String get storeOwned => 'Ce l\'hai';

  @override
  String get storeRestore => 'Ripristina acquisti';

  @override
  String get storePrivacy => 'Informativa sulla privacy';

  @override
  String get storeTerms => 'Termini';

  @override
  String get storeComingSoon => 'In arrivo';

  @override
  String get howToTitle => 'Come si gioca';

  @override
  String howToStep(int step, int total) {
    return 'Passo $step di $total';
  }

  @override
  String get howToSortTitle => 'Ordina gli uccellini';

  @override
  String get howToSortBody =>
      'Tocca un uccellino, poi un ramo. Gli uccellini si posano solo accanto ai loro simili.';

  @override
  String get howToSingTitle => 'Un ramo pieno canta';

  @override
  String get howToSingBody =>
      'Quattro uccellini uguali cantano insieme, poi volano via e liberano il ramo.';

  @override
  String get howToSongTitle => 'Ogni stormo arricchisce la canzone';

  @override
  String get howToSongBody =>
      'Ogni uccellino suona il suo strumento. Completa un livello per sentire tutta la melodia.';

  @override
  String get howToSkip => 'Salta';

  @override
  String get howToNext => 'Avanti';

  @override
  String get howToGotIt => 'Ho capito';

  @override
  String get loadingText => 'Lo stormo si raduna…';

  @override
  String get birdbookBack => 'Indietro';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piume',
      one: '$count piuma',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Album alato';

  @override
  String birdbookDiscovered(int found, int total) {
    return 'Scoperti: $found di $total';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'In arrivo';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Curioso';

  @override
  String get birdbookPersonalityCalm => 'Calma';

  @override
  String get birdbookPersonalityEnergetic => 'Vivace';

  @override
  String get birdbookPersonalityPlayful => 'Giocosa';

  @override
  String get birdbookPersonalityConfident => 'Sicuro di sé';

  @override
  String get birdbookPersonalitySleepy => 'Dormiglione';

  @override
  String get birdbookFactTitle => 'Lo sapevi?';

  @override
  String get birdbookFactRobin =>
      'Il tordo migratore americano è spesso tra i primi uccelli a cantare all\'alba.';

  @override
  String get birdbookFactBluebird =>
      'L\'azzurro della sialia non è un pigmento. Minuscole strutture nelle sue piume diffondono la luce, un po\' come il cielo che ci appare azzurro.';

  @override
  String get birdbookFactFinch =>
      'Il lucherino americano mangia quasi soltanto semi, una cosa insolita perfino tra gli uccelli canori.';

  @override
  String get birdbookFactParakeet =>
      'Le cocorite selvatiche vivono in grandi stormi in tutta l\'Australia e in natura sono verdi e gialle.';

  @override
  String get birdbookFactCardinal =>
      'Nel cardinale rosso cantano sia il maschio sia la femmina, una cosa rara tra gli uccelli canori del Nord America.';

  @override
  String get birdbookFactOwl =>
      'Il gufo non può muovere gli occhi nelle orbite, quindi gira la testa, fino a circa 270 gradi.';

  @override
  String get birdbookOutfits => 'Outfit';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned di $total';
  }

  @override
  String get birdbookNoOutfit => 'Ancora nessun outfit.';

  @override
  String get birdbookOpenWardrobe => 'Apri il guardaroba';

  @override
  String get shareButton => 'Condividi';

  @override
  String get shareCardFooter => 'Featherwell · Puzzle di uccellini';

  @override
  String shareAppText(String link) {
    return 'Sto ordinando uccellini e creando canzoni in Featherwell, un puzzle rilassante. Vieni a giocare: $link';
  }

  @override
  String get settingsShare => 'Condividi Featherwell';

  @override
  String get showPassword => 'Mostra password';

  @override
  String get hidePassword => 'Nascondi password';

  @override
  String shareBirdText(String species, String link) {
    return 'Ti presento il mio uccellino in Featherwell: $species! $link';
  }

  @override
  String get dailyTitle => 'Canzone del giorno';

  @override
  String get dailyUnavailable =>
      'La canzone di oggi si sta preparando. Torna tra poco.';

  @override
  String get dailyPlayToday => 'Suona la canzone di oggi';

  @override
  String get dailyCollectedToday => 'La melodia di oggi è nella tua collezione';

  @override
  String get dailyReplayBoard => 'Rigioca la partita';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stormi',
      one: '$count stormo',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return 'Canzone $word · $instrument';
  }

  @override
  String get dailyWordMorning => 'del mattino';

  @override
  String get dailyWordMoonlit => 'al chiaro di luna';

  @override
  String get dailyWordSunny => 'del sole';

  @override
  String get dailyWordRainy => 'della pioggia';

  @override
  String get dailyWordGentle => 'dolce';

  @override
  String get dailyWordDewy => 'della rugiada';

  @override
  String get dailyWordBreezy => 'della brezza';

  @override
  String get dailyWordStarlit => 'delle stelle';

  @override
  String get dailyWordCozy => 'coccolosa';

  @override
  String get dailyWordGolden => 'dorata';

  @override
  String get dailyWordMisty => 'della nebbia';

  @override
  String get dailyWordTwilight => 'del crepuscolo';

  @override
  String get dailyLockedTitle => 'Canzone del giorno';

  @override
  String get dailyLockedBody => 'Si sblocca dopo il livello 15.';

  @override
  String get dailyStreak => 'Serie';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gioca ancora $count giorni per sbloccare la sciarpa Nottambula.',
      one: 'Gioca ancora $count giorno per sbloccare la sciarpa Nottambula.',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'Sette giorni di fila! La sciarpa Nottambula è tua.';

  @override
  String get dailyCollectedTitle => 'Melodie raccolte';

  @override
  String get dailyPlayMelody => 'Ascolta la melodia';

  @override
  String get dailyStopMelody => 'Ferma la melodia';

  @override
  String get dailyEmptyTitle => 'Ancora nessuna melodia';

  @override
  String get dailyEmptyBody =>
      'Gioca la Canzone del giorno: la sua melodia si poserà qui, da riascoltare quando vuoi.';

  @override
  String get wardrobeTitle => 'Guardaroba';

  @override
  String get wardrobeWearing => 'In uso';

  @override
  String get wardrobeOwned => 'Ce l\'hai';

  @override
  String get wardrobeBuy => 'Compra';

  @override
  String get wardrobeCancel => 'Non ora';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ti mancano $count piume. Gioca qualche livello per guadagnarle!',
      one: 'Ti manca $count piuma. Gioca qualche livello per guadagnarla!',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$shape $variant';
  }

  @override
  String get wardrobeShapeBeanie => 'Berretto';

  @override
  String get wardrobeShapeFlowerCrown => 'Corona di fiori';

  @override
  String get wardrobeShapePartyHat => 'Cappellino da festa';

  @override
  String get wardrobeShapeSunHat => 'Cappello da sole';

  @override
  String get wardrobeShapeBow => 'Fiocco';

  @override
  String get wardrobeShapeScarf => 'Sciarpa';

  @override
  String get wardrobeClassicBeanie => 'Berretto frutti di bosco';

  @override
  String get wardrobeClassicFlowerCrown => 'Corona di fiori';

  @override
  String get wardrobeClassicPartyHat => 'Cappellino da festa';

  @override
  String get wardrobeClassicSunHat => 'Cappello da sole';

  @override
  String get wardrobeClassicBow => 'Fiocco di nastro';

  @override
  String get wardrobeClassicScarf => 'Sciarpa a maglia';

  @override
  String get wardrobeColorwayMeadow => 'prato';

  @override
  String get wardrobeColorwayBlossom => 'petalo';

  @override
  String get wardrobeColorwayAutumn => 'autunno';

  @override
  String get wardrobeColorwayNight => 'notte';

  @override
  String get wardrobePatternDots => 'a pois';

  @override
  String get wardrobePatternStripes => 'a righe';

  @override
  String get wardrobePatternPatchwork => 'patchwork';

  @override
  String get wardrobePatternPlaid => 'scozzese';

  @override
  String get wardrobePackKnits => 'Lana e coccole';

  @override
  String get wardrobePackBlooms => 'Fiori di primavera';

  @override
  String get wardrobePackParty => 'Aria di festa';

  @override
  String get completeFullSong => 'La canzone completa';

  @override
  String get pauseDeveloper => 'Sviluppatore';

  @override
  String get howToSongBanner => 'Stormo Cocorita!';

  @override
  String get howToSongChip => 'La canzone cresce: Marimba';

  @override
  String get soundChipDismiss => 'Chiudi';

  @override
  String get wardrobeTabHead => 'Testa';

  @override
  String get wardrobeTabNeck => 'Collo';

  @override
  String get birdbookFactRobin2 =>
      'Quando caccia, il tordo migratore americano inclina la testa per scorgere con un occhio i vermi che si muovono nell\'erba.';

  @override
  String get birdbookFactRobin3 =>
      'Le uova del tordo migratore americano sono di un celeste così bello che in inglese un colore porta il loro nome: «robin\'s egg blue».';

  @override
  String get birdbookFactRobin4 =>
      'In autunno e in inverno il tordo migratore americano mangia tante bacche e frutti al posto dei vermi.';

  @override
  String get birdbookFactRobin5 =>
      'Il tordo migratore americano è il più grande tra i tordi del Nord America.';

  @override
  String get birdbookFactRobin6 =>
      'Per chi parla inglese, il canto del tordo migratore americano somiglia a «cheerily, cheer up, cheer up», come un invito all\'allegria.';

  @override
  String get birdbookFactRobin7 =>
      'Nel tordo migratore americano è la madre a costruire il nido: con il petto modella fango ed erba a forma di coppa.';

  @override
  String get birdbookFactRobin8 =>
      'I piccoli del tordo migratore americano sono pronti a lasciare il nido circa due settimane dopo la schiusa.';

  @override
  String get birdbookFactRobin9 =>
      'Una famiglia di tordi migratori americani può allevare fino a tre nidiate in un anno.';

  @override
  String get birdbookFactRobin10 =>
      'In inverno i tordi migratori americani dormono spesso in grandi gruppi, a volte di migliaia di uccelli.';

  @override
  String get birdbookFactBluebird2 =>
      'Una sialia può scorgere un minuscolo insetto nell\'erba da circa 18 metri.';

  @override
  String get birdbookFactBluebird3 =>
      'La sialia ama stare su un posatoio basso, per poi calarsi a terra a catturare insetti.';

  @override
  String get birdbookFactBluebird4 =>
      'La sialia orientale fa il nido nelle cavità degli alberi, e si trasferisce volentieri anche nelle cassette nido.';

  @override
  String get birdbookFactBluebird5 =>
      'Quasi tutte le uova di sialia sono azzurro pallido, ma alcune femmine depongono uova bianche.';

  @override
  String get birdbookFactBluebird6 =>
      'Le giovani sialie a volte aiutano i genitori a nutrire la nidiata successiva.';

  @override
  String get birdbookFactBluebird7 =>
      'In inverno la sialia mangia bacche come quelle di agrifoglio, corniolo e ginepro.';

  @override
  String get birdbookFactBluebird8 =>
      'La femmina della sialia è di un grigio-azzurro più tenue, con ali e coda di un azzurro più acceso.';

  @override
  String get birdbookFactBluebird9 =>
      'Le cassette nido messe dalle persone hanno aiutato le sialie a tornare numerose.';

  @override
  String get birdbookFactBluebird10 =>
      'Il canto della sialia è un gorgheggio dolce e sommesso, che può facilmente sfuggire.';

  @override
  String get birdbookFactFinch2 =>
      'Il maschio del lucherino americano diventa giallo acceso in primavera e di un tenue bruno oliva in inverno.';

  @override
  String get birdbookFactFinch3 =>
      'Il lucherino americano cambia le piume del corpo due volte l\'anno, in primavera e in autunno.';

  @override
  String get birdbookFactFinch4 =>
      'Il lucherino americano aspetta la piena estate per fare il nido, quando cardi e fiori sono pieni di semi.';

  @override
  String get birdbookFactFinch5 =>
      'Il nido del lucherino americano è intrecciato così fitto che può trattenere l\'acqua.';

  @override
  String get birdbookFactFinch6 =>
      'Il lucherino americano vola su e giù a balzi, come su piccole montagne russe.';

  @override
  String get birdbookFactFinch7 =>
      'In volo, il richiamo del lucherino americano ricorda un po\' le parole inglesi «po-ta-to-chip».';

  @override
  String get birdbookFactFinch8 =>
      'Il lucherino americano è un acrobata: sa appendersi a testa in giù per raggiungere i semi.';

  @override
  String get birdbookFactFinch9 =>
      'Il lucherino americano è l\'uccello simbolo di tre Stati USA: Iowa, New Jersey e Washington.';

  @override
  String get birdbookFactFinch10 =>
      'Il lucherino americano riveste il nido con la soffice lanugine dei cardi, per renderlo accogliente.';

  @override
  String get birdbookFactParakeet2 =>
      'La cocorita è un piccolo pappagallo originario dell\'Australia.';

  @override
  String get birdbookFactParakeet3 =>
      'Le cocorite selvatiche percorrono lunghe distanze in terre aride per trovare acqua e semi.';

  @override
  String get birdbookFactParakeet4 =>
      'Alcune piume della testa della cocorita brillano alla luce ultravioletta, che le cocorite vedono e noi no.';

  @override
  String get birdbookFactParakeet5 =>
      'La zona senza piume sopra il becco della cocorita adulta è spesso azzurra nei maschi e marrone nelle femmine.';

  @override
  String get birdbookFactParakeet6 =>
      'Una cocorita di nome Puck ha imparato più di 1.700 parole.';

  @override
  String get birdbookFactParakeet7 =>
      'La cocorita ha due dita rivolte in avanti e due all\'indietro, perfette per afferrare i rami.';

  @override
  String get birdbookFactParakeet8 =>
      'Quando si arrampica, la cocorita usa il becco come una zampa in più.';

  @override
  String get birdbookFactParakeet9 =>
      'In natura la cocorita fa di solito il nido nelle cavità degli alberi.';

  @override
  String get birdbookFactParakeet10 =>
      'L\'azzurro, il bianco e altri colori sono nati tra le cocorite domestiche. Quelle selvatiche sono verdi e gialle.';

  @override
  String get birdbookFactCardinal2 =>
      'Il cardinale rosso non vola a sud per l\'inverno. Resta vicino a casa tutto l\'anno.';

  @override
  String get birdbookFactCardinal3 =>
      'Il rosso del cardinale viene dai pigmenti colorati delle bacche e dei semi che mangia.';

  @override
  String get birdbookFactCardinal4 =>
      'Il cardinale maschio offre spesso un seme alla femmina, becco a becco.';

  @override
  String get birdbookFactCardinal5 =>
      'Il cardinale rosso è l\'uccello simbolo di sette Stati USA, più di qualsiasi altro uccello.';

  @override
  String get birdbookFactCardinal6 =>
      'La femmina del cardinale rosso è di un caldo color nocciola, con del rosso su ali, coda e cresta.';

  @override
  String get birdbookFactCardinal7 =>
      'A volte il cardinale becca le finestre perché scambia il suo riflesso per un altro uccello.';

  @override
  String get birdbookFactCardinal8 =>
      'I giovani cardinali hanno il becco scuro, che diventa rosso-arancio quando crescono.';

  @override
  String get birdbookFactCardinal9 =>
      'Il becco robusto del cardinale è ottimo per aprire i semi di girasole.';

  @override
  String get birdbookFactCardinal10 =>
      'I cardinali possono allevare fino a tre nidiate in un anno.';

  @override
  String get birdbookFactOwl2 =>
      'I bordi morbidi e sfrangiati delle piume permettono al gufo di volare quasi in silenzio.';

  @override
  String get birdbookFactOwl3 =>
      'Il barbagianni può trovare un topo nel buio totale soltanto ascoltando.';

  @override
  String get birdbookFactOwl4 =>
      'Alcuni rapaci notturni, come certi gufi, hanno un orecchio più in alto dell\'altro: così capiscono da dove arriva esattamente un suono.';

  @override
  String get birdbookFactOwl5 =>
      'Le «orecchie» sulla testa di alcuni gufi sono solo piume. Quelle vere sono nascoste ai lati.';

  @override
  String get birdbookFactOwl6 =>
      'Il gufo ingoia intere le piccole prede, poi rigetta pelo e ossa in una pallottolina, la borra.';

  @override
  String get birdbookFactOwl7 =>
      'In inglese un gruppo di gufi si chiama «parliament», cioè parlamento.';

  @override
  String get birdbookFactOwl8 =>
      'Gli occhi del gufo non sono sfere rotonde. La loro forma somiglia di più a un tubo.';

  @override
  String get birdbookFactOwl9 =>
      'Il gufo elfo è uno dei rapaci notturni più piccoli: è alto solo circa 13 cm.';

  @override
  String get birdbookFactOwl10 =>
      'Gufi e civette vivono in tutti i continenti tranne l\'Antartide.';

  @override
  String get settingsContact => 'Contattaci';

  @override
  String get contactEmailSubject => 'La mia opinione su Featherwell';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nVersione dell\'app: $version ($build)\nPiattaforma: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'Impossibile aprire un\'app di posta. Scrivici a $email';
  }

  @override
  String get settingsDeleteData => 'Elimina i miei dati';

  @override
  String get deleteDataTitle => 'Eliminare tutti i tuoi dati?';

  @override
  String get deleteDataBody =>
      'Questa azione cancella i tuoi progressi nei livelli, le piume, gli outfit, l\'Album alato, la cronologia della Canzone del giorno e le impostazioni su questo dispositivo. Quando arriveranno le funzioni online, eliminerà anche il tuo account online anonimo e tutto ciò che è salvato con esso sul nostro server. L\'operazione non può essere annullata.';

  @override
  String get deleteDataConfirm => 'Elimina tutto';

  @override
  String get deleteDataCancel => 'Conserva i miei dati';

  @override
  String get deleteDataDone => 'I tuoi dati sono stati eliminati.';

  @override
  String get adNoVideo => 'Nessun video al momento. Riprova tra poco.';

  @override
  String get hintAdTitle => 'Indizi gratuiti finiti per oggi';

  @override
  String get hintAdWatch => 'Guarda un video per un indizio';

  @override
  String get notNow => 'Non ora';

  @override
  String get doubleFeathers => 'Raddoppiale';

  @override
  String get feathersDoubled => 'Raddoppiate!';

  @override
  String get homeFeathersTitle => 'Piume gratis';

  @override
  String homeFeathersBody(int feathers) {
    return 'Guarda un video: +$feathers';
  }

  @override
  String homeFeathersWait(int minutes) {
    return 'Tra $minutes min';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return '+$feathers piume';
  }

  @override
  String get outfitTrial => 'Provalo per un giorno';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Video $done di $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'Conserva la tua serie (giorni: $days)';
  }

  @override
  String get streakSaverBody =>
      'Ieri hai saltato un giorno. Guarda un video e la tua serie continua.';

  @override
  String get streakSaverButton => 'Salva la mia serie';

  @override
  String get streakSaved => 'Serie salvata!';

  @override
  String get skipLevel => 'Salta questo livello';

  @override
  String get levelEndAdTitle => 'Piume bonus';

  @override
  String levelEndAdBody(int feathers) {
    return 'Guarda un breve video per +$feathers piume';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return 'Inizia tra $seconds…';
  }

  @override
  String get levelEndAdNoThanks => 'No, grazie';

  @override
  String get levelEndAdWatchNow => 'Guarda ora';

  @override
  String get settingsPrivacyChoices => 'Scelte sulla privacy';

  @override
  String get settingsPrivacyChoicesSub =>
      'Cambia il modo in cui la pubblicità usa i tuoi dati';

  @override
  String get reminderAskTitle => 'Ti va un piccolo promemoria?';

  @override
  String get reminderAskBody =>
      'Possiamo avvisarti quando è pronta una nuova Canzone del giorno. Mai più di qualche volta a settimana.';

  @override
  String get reminderAskYes => 'Ricordamelo';

  @override
  String get reminderAskNo => 'Non ora';

  @override
  String get settingsReminders => 'Promemoria';

  @override
  String get settingsRemindersSubtitle =>
      'Per la Canzone del giorno e la tua serie';

  @override
  String get settingsRemindersBlocked =>
      'Attiva le notifiche di Featherwell nelle impostazioni del telefono.';

  @override
  String get reminderDayOneTitle => 'Manchi ai tuoi uccellini';

  @override
  String get reminderDayOneBody1 => 'Un nuovo stormo ti aspetta sul ramo.';

  @override
  String get reminderDayOneBody2 =>
      'Ordina qualche uccellino e senti crescere la canzone.';

  @override
  String get reminderDayOneBody3 =>
      'Il prossimo livello ti aspetta, quando vuoi.';

  @override
  String get reminderComeBackTitle => 'Gli uccellini ti aspettano';

  @override
  String reminderComeBackBody1(int level) {
    return 'Il livello $level ti aspetta, quando vuoi.';
  }

  @override
  String get reminderComeBackBody2 => 'Un nuovo stormo ti aspetta sul ramo.';

  @override
  String get reminderComeBackBody3 =>
      'Ordina qualche uccellino e senti crescere la canzone.';

  @override
  String get reminderDailyTitle => 'La Canzone del giorno è pronta';

  @override
  String get reminderDailyBody1 =>
      'Aggiungi la melodia di oggi al tuo carillon.';

  @override
  String get reminderDailyBody2 =>
      'Ti aspettano un nuovo puzzle e una nuova melodia.';

  @override
  String get reminderDailyBody3 =>
      'Oggi i tuoi uccellini hanno una nuova canzone da cantare.';

  @override
  String reminderStreakTitle(int streak) {
    return 'La tua serie di $streak giorni finisce stasera';
  }

  @override
  String get reminderStreakBody1 =>
      'Gioca la Canzone del giorno per continuarla.';

  @override
  String get reminderStreakBody2 =>
      'Basta una canzone veloce per non perdere la serie.';

  @override
  String storeThanks(String item) {
    return 'Grazie! Ora hai: $item.';
  }

  @override
  String get storePending =>
      'Il tuo acquisto è in sospeso. Si sbloccherà appena il pagamento sarà confermato.';

  @override
  String get storeFailed => 'L\'acquisto non è andato a buon fine.';

  @override
  String get storeUnavailable =>
      'Il negozio non è disponibile al momento. Riprova più tardi.';

  @override
  String get storeItemUnavailable =>
      'Questo articolo non è ancora disponibile. Riprova più tardi.';

  @override
  String get storeRestored => 'I tuoi acquisti sono stati ripristinati.';

  @override
  String get storeNothingToRestore =>
      'Nessun acquisto da ripristinare per questo account del negozio.';

  @override
  String get storeRestoreFailed =>
      'Impossibile raggiungere il negozio. Riprova.';

  @override
  String homeBiomeUnlocks(int level) {
    return 'Si sblocca al livello $level';
  }

  @override
  String get accountSignInGoogle => 'Accedi con Google';

  @override
  String get accountSignInApple => 'Accedi con Apple';

  @override
  String get accountSignInGoogleSub =>
      'Metti al sicuro i progressi e gioca su ogni dispositivo';

  @override
  String get accountSignInEmail => 'Accedi con l\'email';

  @override
  String accountSignedInAs(String name) {
    return 'Account connesso: $name';
  }

  @override
  String get accountSignOut => 'Esci';

  @override
  String get accountSignOutSub => 'I progressi su questo dispositivo restano';

  @override
  String get accountUsername => 'Nome in classifica';

  @override
  String get accountOffline =>
      'Le funzioni online non sono disponibili al momento';

  @override
  String get accountSigningIn => 'Accesso in corso…';

  @override
  String get accountConnecting => 'Connessione…';

  @override
  String get accountSignedIn =>
      'Accesso effettuato. I tuoi progressi sono salvati nel tuo account.';

  @override
  String get accountSignInCanceled => 'Accesso annullato';

  @override
  String get accountSignInFailed => 'Accesso non riuscito. Riprova.';

  @override
  String get accountSignInOffline =>
      'Sei offline. Riprova quando torna la connessione.';

  @override
  String get accountWrongCredentials => 'Email e password non corrispondono.';

  @override
  String get accountSignedOut => 'Account disconnesso';

  @override
  String get emailSignInTitle => 'Accedi con l\'email';

  @override
  String get emailSignInBody =>
      'Per gli account che abbiamo creato per te. Se stai iniziando ora, usa le opzioni di accesso qui sopra.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get emailSignInButton => 'Accedi';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonSave => 'Salva';

  @override
  String get usernameTitle => 'Il tuo nome in classifica';

  @override
  String get usernameHint =>
      'Da 3 a 20 lettere senza accenti, cifre o _, iniziando con una lettera';

  @override
  String get usernameTaken => 'Questo nome è già in uso. Provane un altro.';

  @override
  String get usernameInvalid => 'Questo nome non va bene. Provane un altro.';

  @override
  String get usernameSaved => 'Nome salvato';

  @override
  String get leaderboardTitle => 'Classifica di oggi';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partecipanti',
      one: '$count partecipante',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty =>
      'Nessuno ha ancora finito la canzone di oggi. Apri tu le danze!';

  @override
  String get leaderboardOffline =>
      'Connettiti a Internet per vedere i risultati degli altri.';

  @override
  String get leaderboardYou => 'Tu';

  @override
  String leaderboardMoves(int moves) {
    return '$moves mosse';
  }

  @override
  String get leaderboardEditName => 'Cambia nome';

  @override
  String get updateAvailable => 'È pronta una nuova versione di Featherwell.';

  @override
  String get updateRequired => 'Aggiorna Featherwell per continuare a giocare.';

  @override
  String get updateButton => 'Aggiorna';

  @override
  String get updateLater => 'Più tardi';

  @override
  String get updateOfferTitle => 'È pronta una nuova versione';

  @override
  String get updateOfferBody =>
      'Aggiorna ora per avere le ultime correzioni e nuove canzoni. Ci vuole solo un attimo.';

  @override
  String get updateNow => 'Aggiorna ora';

  @override
  String get settingsRate => 'Valuta Featherwell';

  @override
  String get phaseHatchling => 'Pulcino';

  @override
  String get phaseFledgling => 'Primo volo';

  @override
  String get phaseSongbird => 'Uccello canoro';

  @override
  String get phaseChorus => 'Coro';

  @override
  String get phaseFlockLeader => 'Capostormo';

  @override
  String get phaseMaestro => 'Maestro';

  @override
  String get phaseTaglineHatchling => 'Prime canzoni nel prato del mattino';

  @override
  String get phaseTaglineFledgling => 'Ali aperte sui fiori di campo';

  @override
  String get phaseTaglineSongbird => 'Melodie tra i fiori';

  @override
  String get phaseTaglineChorus => 'Ogni ramo si unisce al canto';

  @override
  String get phaseTaglineFlockLeader =>
      'Alla guida dello stormo nei boschi dorati';

  @override
  String get phaseTaglineMaestro => 'Tutta la foresta suona la tua canzone';

  @override
  String hudPhase(String phase, int number, int total) {
    return '$phase · $number/$total';
  }

  @override
  String levelCompletePhase(String phase, int number, int total) {
    return '$phase · $number di $total';
  }

  @override
  String difficultyBonus(int amount) {
    return '+$amount bonus difficoltà';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return '$phase: fase completata!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'Prossima fase: $phase · $biome';
  }

  @override
  String get phaseFinal => 'Da Pulcino a Maestro. Tutta la foresta è tua.';

  @override
  String phaseChestFeathers(int amount) {
    return '+$amount piume';
  }

  @override
  String phaseChestItem(String item) {
    return 'Nuovo outfit: $item';
  }

  @override
  String get phaseContinue => 'Continua';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Fase $number di $count';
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
    return 'Forziere alla fine di questa fase: $amount piume';
  }

  @override
  String get phaseBannerAllDone => 'Tutte le fasi completate';

  @override
  String phaseSignNumber(int number) {
    return 'Fase $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'La Canzone del giorno ti aspetta: +$amount piume';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Torna domani per il giorno $day della tua serie';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count livelli per sbloccare la Canzone del giorno',
      one: 'Ancora $count livello per sbloccare la Canzone del giorno',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count livelli al forziere $phase',
      one: 'Ancora $count livello al forziere $phase',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count piume per un nuovo outfit',
      one: 'Ancora $count piuma per un nuovo outfit',
    );
    return '$_temp0';
  }
}
