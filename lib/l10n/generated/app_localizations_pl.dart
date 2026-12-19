// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Ptasia układanka';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Piosenka poziomu: grające instrumenty: $count z $total';
  }

  @override
  String flockTitle(String species) {
    return '$species: całe stadko!';
  }

  @override
  String joinsTheSong(String instrument) {
    return 'Nowy głos w piosence: $instrument';
  }

  @override
  String levelTitle(int number) {
    return 'Poziom $number';
  }

  @override
  String get speciesRobin => 'Drozd';

  @override
  String get speciesBluebird => 'Błękitnik';

  @override
  String get speciesFinch => 'Czyżyk';

  @override
  String get speciesParakeet => 'Papużka';

  @override
  String get speciesCardinal => 'Kardynał';

  @override
  String get speciesOwl => 'Sowa';

  @override
  String get instrumentFlute => 'Flet';

  @override
  String get instrumentHarp => 'Harfa';

  @override
  String get instrumentGlockenspiel => 'Dzwonki';

  @override
  String get instrumentMarimba => 'Marimba';

  @override
  String get instrumentStrings => 'Smyczki';

  @override
  String get instrumentClarinet => 'Klarnet';

  @override
  String get biomeMeadow => 'Słoneczna łąka';

  @override
  String get biomeBlossom => 'Kwitnący gaj';

  @override
  String get biomeAutumn => 'Jesienny las';

  @override
  String get pause => 'Pauza';

  @override
  String get restartLevel => 'Zacznij poziom od nowa';

  @override
  String get undo => 'Cofnij';

  @override
  String get hint => 'Podpowiedź';

  @override
  String get paused => 'Pauza';

  @override
  String get resume => 'Graj dalej';

  @override
  String get restart => 'Od nowa';

  @override
  String get music => 'Muzyka';

  @override
  String get soundEffects => 'Efekty';

  @override
  String get haptics => 'Wibracje';

  @override
  String get theme => 'Motyw';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get boldSilhouettes => 'Wyraźne sylwetki';

  @override
  String get reduceMotion => 'Mniej animacji';

  @override
  String get frameStats => 'Nakładka czasu klatek';

  @override
  String get stressTest => 'Test obciążenia (40 ptaków)';

  @override
  String levelComplete(int number) {
    return 'Poziom $number ukończony!';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 gwiazdki: do $moves ruchów';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves ruchu',
      many: '$moves ruchów',
      few: '$moves ruchy',
      one: '$moves ruch',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Dalej';

  @override
  String get replay => 'Powtórz';

  @override
  String get noMovesLeft => 'Brak ruchów';

  @override
  String get stuckBody => 'Wybierz wyjście:';

  @override
  String get undoLastMove => 'Cofnij ostatni ruch';

  @override
  String get bestWithSound => 'Najlepiej z dźwiękiem';

  @override
  String starterGift(int feathers) {
    return 'Prezent na start +$feathers';
  }

  @override
  String get home => 'Mapa';

  @override
  String get dailySongComplete => 'Piosenka dnia ukończona!';

  @override
  String get dailySongTitle => 'Piosenka dnia';

  @override
  String get noFreeHints => 'Na dziś koniec podpowiedzi';

  @override
  String get hintOnUs => 'Nie ma teraz reklamy, ta podpowiedź jest od nas';

  @override
  String get softStuckTitle => 'Z tego miejsca nie da się już ukończyć planszy';

  @override
  String get rewindLastGood => 'Wróć do ostatniego dobrego ruchu';

  @override
  String get extraBranch => 'Dodatkowa gałąź';

  @override
  String get extraBranchSub => 'Obejrzyj krótki film';

  @override
  String get keepTrying => 'Próbuję dalej';

  @override
  String get introGotIt => 'Jasne';

  @override
  String get introNew => 'Nowość w tej krainie';

  @override
  String get introTwigsTitle => 'Cienkie gałązki';

  @override
  String get introTwigsBody =>
      'Na gałązce mieszczą się tylko 2 lub 3 ptaki, więc stadko nigdy się na niej nie zbierze. Niech ptaki tam na chwilę przysiądą.';

  @override
  String get introSleepyTitle => 'Śpiące ptaki';

  @override
  String get introSleepyBody =>
      'Śpiących ptaków nie da się przenieść. Zbierz stadko na gałęzi tuż nad nimi lub pod nimi, a piosenka je obudzi.';

  @override
  String get introEggsTitle => 'Jajka niespodzianki';

  @override
  String get introEggsBody =>
      'Jajka zajmują miejsce na gałęzi. Przenieś ptaki siedzące przed jajkiem, a wykluje się z niego nowy ptak do ułożenia.';

  @override
  String get allSettings => 'Wszystkie ustawienia';

  @override
  String pausedLevel(int number, String biome) {
    return 'Poziom $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Graj: poziom $number';
  }

  @override
  String get homeDailySong => 'Piosenka dnia';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Seria: $days dnia',
      many: 'Seria: $days dni',
      few: 'Seria: $days dni',
      one: 'Seria: $days dzień',
      zero: 'Zacznij serię',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'Po poziomie 15';

  @override
  String get homeBirdbook => 'Ptasi album';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Szafa';

  @override
  String get homeStore => 'Sklep';

  @override
  String get homeSettings => 'Ustawienia';

  @override
  String homeFeathers(String count) {
    return 'Piórka: $count';
  }

  @override
  String get homeBack => 'Wstecz';

  @override
  String get homeLocked => 'Zablokowany poziom';

  @override
  String homeNewBiome(String biome) {
    return 'Przed tobą $biome!';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars gwiazdki',
      many: '$stars gwiazdek',
      few: '$stars gwiazdki',
      one: '$stars gwiazdka',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsSound => 'Dźwięk';

  @override
  String get settingsLook => 'Wygląd';

  @override
  String get settingsBoldHint => 'Ciemniejsze kontury wszystkich ptaków';

  @override
  String get settingsReduceHint => 'Przenikanie zamiast ruchu';

  @override
  String get settingsSmoothMotion => 'Płynny ruch';

  @override
  String get settingsSmoothMotionHint =>
      'Używa najwyższej częstotliwości odświeżania ekranu';

  @override
  String get settingsHelp => 'Pomoc';

  @override
  String get settingsHowToPlay => 'Jak grać';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsRestore => 'Przywróć zakupy';

  @override
  String get settingsPrivacy => 'Polityka prywatności';

  @override
  String get settingsTerms => 'Warunki korzystania';

  @override
  String get linkOpenFailed => 'Nie udało się otworzyć strony';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (kompilacja $build)';
  }

  @override
  String get settingsComingSoon => 'Już wkrótce';

  @override
  String get storeTitle => 'Sklep';

  @override
  String get storeOneTime => 'Jednorazowo';

  @override
  String get storeRemoveAds => 'Usuń reklamy';

  @override
  String get storeRemoveAdsBody =>
      'Usuwa reklamy między poziomami. Opcjonalne filmy za podpowiedzi pozostają dostępne.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Usuń reklamy · $price';
  }

  @override
  String get storeBundle => 'Pakiet wsparcia';

  @override
  String get storeBundleBody =>
      'Usunięcie reklam i wszystkie trzy pakiety strojów.';

  @override
  String storeBestValue(String amount) {
    return 'Najlepsza oferta · taniej o $amount';
  }

  @override
  String get storeOutfitPacks => 'Pakiety strojów';

  @override
  String get storeKnits => 'Ciepłe dzianiny';

  @override
  String get storeKnitsBody => '5 dzianinowych wzorów na czapki i szaliki';

  @override
  String get storeBlooms => 'Wiosenne kwiaty';

  @override
  String get storeBloomsBody => '5 wzorów na wianki i kokardy';

  @override
  String get storeParty => 'Czas na zabawę';

  @override
  String get storePartyBody => '5 wzorów na czapki imprezowe i kapelusze';

  @override
  String get storeOwned => 'Kupione';

  @override
  String get storeRestore => 'Przywróć zakupy';

  @override
  String get storePrivacy => 'Polityka prywatności';

  @override
  String get storeTerms => 'Warunki';

  @override
  String get storeComingSoon => 'Już wkrótce';

  @override
  String get howToTitle => 'Jak grać';

  @override
  String howToStep(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get howToSortTitle => 'Ułóż ptaki';

  @override
  String get howToSortBody =>
      'Dotknij ptaka, a potem gałęzi. Ptaki siadają tylko obok swoich.';

  @override
  String get howToSingTitle => 'Pełna gałąź śpiewa';

  @override
  String get howToSingBody =>
      'Cztery takie same ptaki śpiewają razem, a potem odlatują i zwalniają gałąź.';

  @override
  String get howToSongTitle => 'Każde stadko wzbogaca piosenkę';

  @override
  String get howToSongBody =>
      'Każdy ptak gra na swoim instrumencie. Ukończ poziom, aby usłyszeć całą melodię.';

  @override
  String get howToSkip => 'Pomiń';

  @override
  String get howToNext => 'Dalej';

  @override
  String get howToGotIt => 'Jasne';

  @override
  String get loadingText => 'Stadko się zbiera…';

  @override
  String get birdbookBack => 'Wstecz';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count piórka',
      many: '$count piórek',
      few: '$count piórka',
      one: '$count piórko',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Ptasi album';

  @override
  String birdbookDiscovered(int found, int total) {
    return 'Odkryte: $found z $total';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'Już wkrótce';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Ciekawski';

  @override
  String get birdbookPersonalityCalm => 'Spokojny';

  @override
  String get birdbookPersonalityEnergetic => 'Energiczny';

  @override
  String get birdbookPersonalityPlayful => 'Figlarna';

  @override
  String get birdbookPersonalityConfident => 'Pewny siebie';

  @override
  String get birdbookPersonalitySleepy => 'Zaspana';

  @override
  String get birdbookFactTitle => 'Prawdziwa ciekawostka';

  @override
  String get birdbookFactRobin =>
      'Drozdy wędrowne często należą do pierwszych ptaków, które zaczynają śpiewać o świcie.';

  @override
  String get birdbookFactBluebird =>
      'Błękit błękitnika to nie barwnik. Maleńkie struktury w piórach rozpraszają światło, podobnie jak na błękitnym niebie.';

  @override
  String get birdbookFactFinch =>
      'Czyżyki złote jedzą prawie wyłącznie nasiona, co jest rzadkie nawet wśród ptaków śpiewających.';

  @override
  String get birdbookFactParakeet =>
      'Dzikie papużki faliste żyją w dużych stadach w całej Australii i z natury są zielono-żółte.';

  @override
  String get birdbookFactCardinal =>
      'U kardynałów szkarłatnych śpiewają i samce, i samice, co jest rzadkie wśród ptaków śpiewających Ameryki Północnej.';

  @override
  String get birdbookFactOwl =>
      'Sowa nie może poruszać oczami w oczodołach, więc obraca głowę, nawet o około 270 stopni.';

  @override
  String get birdbookOutfits => 'Stroje';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned z $total';
  }

  @override
  String get birdbookNoOutfit => 'Na razie bez stroju.';

  @override
  String get birdbookOpenWardrobe => 'Otwórz szafę';

  @override
  String get shareButton => 'Udostępnij';

  @override
  String get shareCardFooter => 'Featherwell · Ptasia układanka';

  @override
  String shareAppText(String link) {
    return 'Układam ptaki i tworzę piosenki w Featherwell, spokojnej ptasiej układance. Zagraj i ty: $link';
  }

  @override
  String get settingsShare => 'Udostępnij Featherwell';

  @override
  String get showPassword => 'Pokaż hasło';

  @override
  String get hidePassword => 'Ukryj hasło';

  @override
  String shareBirdText(String species, String link) {
    return 'Oto $species z mojego stadka w Featherwell! $link';
  }

  @override
  String get dailyTitle => 'Piosenka dnia';

  @override
  String get dailyUnavailable =>
      'Dzisiejsza piosenka jeszcze się stroi. Zajrzyj tu za jakiś czas.';

  @override
  String get dailyPlayToday => 'Zagraj dzisiejszą piosenkę';

  @override
  String get dailyCollectedToday => 'Dzisiejsza melodia już w kolekcji';

  @override
  String get dailyReplayBoard => 'Zagraj jeszcze raz';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stadka',
      many: '$count stadek',
      few: '$count stadka',
      one: '$count stadko',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return '$word piosenka: $instrument';
  }

  @override
  String get dailyWordMorning => 'Poranna';

  @override
  String get dailyWordMoonlit => 'Księżycowa';

  @override
  String get dailyWordSunny => 'Słoneczna';

  @override
  String get dailyWordRainy => 'Deszczowa';

  @override
  String get dailyWordGentle => 'Łagodna';

  @override
  String get dailyWordDewy => 'Rosista';

  @override
  String get dailyWordBreezy => 'Wietrzna';

  @override
  String get dailyWordStarlit => 'Gwiezdna';

  @override
  String get dailyWordCozy => 'Przytulna';

  @override
  String get dailyWordGolden => 'Złota';

  @override
  String get dailyWordMisty => 'Mglista';

  @override
  String get dailyWordTwilight => 'Wieczorna';

  @override
  String get dailyLockedTitle => 'Piosenka dnia';

  @override
  String get dailyLockedBody => 'Dostępna po poziomie 15.';

  @override
  String get dailyStreak => 'Seria';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zagraj jeszcze $count dnia, aby odblokować szalik „Nocna sowa”.',
      many: 'Zagraj jeszcze $count dni, aby odblokować szalik „Nocna sowa”.',
      few: 'Zagraj jeszcze $count dni, aby odblokować szalik „Nocna sowa”.',
      one: 'Zagraj jeszcze $count dzień, aby odblokować szalik „Nocna sowa”.',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'Siedem dni z rzędu! Szalik „Nocna sowa” jest twój.';

  @override
  String get dailyCollectedTitle => 'Zebrane melodie';

  @override
  String get dailyPlayMelody => 'Odtwórz melodię';

  @override
  String get dailyStopMelody => 'Zatrzymaj melodię';

  @override
  String get dailyEmptyTitle => 'Nie ma jeszcze melodii';

  @override
  String get dailyEmptyBody =>
      'Zagraj dzisiejszą Piosenkę dnia, a jej melodia trafi tutaj i posłuchasz jej, kiedy zechcesz.';

  @override
  String get wardrobeTitle => 'Szafa';

  @override
  String get wardrobeWearing => 'Założone';

  @override
  String get wardrobeOwned => 'W szafie';

  @override
  String get wardrobeBuy => 'Kup';

  @override
  String get wardrobeCancel => 'Nie teraz';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Brakuje ci jeszcze $count piórka. Zagraj kilka poziomów, aby je zdobyć!',
      many:
          'Brakuje ci jeszcze $count piórek. Zagraj kilka poziomów, aby je zdobyć!',
      few:
          'Brakuje ci jeszcze $count piórek. Zagraj kilka poziomów, aby je zdobyć!',
      one:
          'Brakuje ci jeszcze $count piórka. Zagraj kilka poziomów, aby je zdobyć!',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$shape $variant';
  }

  @override
  String get wardrobeShapeBeanie => 'Czapka';

  @override
  String get wardrobeShapeFlowerCrown => 'Wianek';

  @override
  String get wardrobeShapePartyHat => 'Czapka imprezowa';

  @override
  String get wardrobeShapeSunHat => 'Kapelusz';

  @override
  String get wardrobeShapeBow => 'Kokarda';

  @override
  String get wardrobeShapeScarf => 'Szalik';

  @override
  String get wardrobeClassicBeanie => 'Jagodowa czapka';

  @override
  String get wardrobeClassicFlowerCrown => 'Kwiatowy wianek';

  @override
  String get wardrobeClassicPartyHat => 'Czapka imprezowa';

  @override
  String get wardrobeClassicSunHat => 'Letni kapelusz';

  @override
  String get wardrobeClassicBow => 'Kokarda ze wstążki';

  @override
  String get wardrobeClassicScarf => 'Szalik z włóczki';

  @override
  String get wardrobeColorwayMeadow => '„Łąka”';

  @override
  String get wardrobeColorwayBlossom => '„Kwiaty”';

  @override
  String get wardrobeColorwayAutumn => '„Jesień”';

  @override
  String get wardrobeColorwayNight => '„Noc”';

  @override
  String get wardrobePatternDots => 'w kropki';

  @override
  String get wardrobePatternStripes => 'w paski';

  @override
  String get wardrobePatternPatchwork => 'w łatki';

  @override
  String get wardrobePatternPlaid => 'w kratę';

  @override
  String get wardrobePackKnits => 'Ciepłe dzianiny';

  @override
  String get wardrobePackBlooms => 'Wiosenne kwiaty';

  @override
  String get wardrobePackParty => 'Czas na zabawę';

  @override
  String get completeFullSong => 'Cała piosenka';

  @override
  String get pauseDeveloper => 'Deweloper';

  @override
  String get howToSongBanner => 'Papużka: całe stadko!';

  @override
  String get howToSongChip => 'Nowy głos w piosence: Marimba';

  @override
  String get soundChipDismiss => 'Zamknij';

  @override
  String get wardrobeTabHead => 'Głowa';

  @override
  String get wardrobeTabNeck => 'Szyja';

  @override
  String get birdbookFactRobin2 =>
      'Polujący drozd przechyla głowę, żeby jednym okiem wypatrzyć dżdżownice ruszające się w trawie.';

  @override
  String get birdbookFactRobin3 =>
      'Jaja drozda wędrownego są tak pięknie błękitne, że po angielsku ten kolor nazywa się „robin\'s egg blue”, czyli „błękit jaja drozda”.';

  @override
  String get birdbookFactRobin4 =>
      'Jesienią i zimą drozdy wędrowne zamiast dżdżownic jedzą dużo jagód i owoców.';

  @override
  String get birdbookFactRobin5 =>
      'Drozd wędrowny to największy drozd Ameryki Północnej.';

  @override
  String get birdbookFactRobin6 =>
      'Anglojęzyczni słyszą w śpiewie drozda wędrownego słowa „cheerily, cheer up, cheer up”, czyli „wesoło, głowa do góry”.';

  @override
  String get birdbookFactRobin7 =>
      'Gniazdo buduje samica drozda wędrownego: piersią formuje z błota i trawy miseczkę.';

  @override
  String get birdbookFactRobin8 =>
      'Młode drozdy wędrowne są gotowe opuścić gniazdo około dwóch tygodni po wykluciu.';

  @override
  String get birdbookFactRobin9 =>
      'Para drozdów wędrownych może odchować do trzech lęgów w ciągu roku.';

  @override
  String get birdbookFactRobin10 =>
      'Zimą drozdy wędrowne często nocują razem w dużych grupach, czasem po tysiące ptaków.';

  @override
  String get birdbookFactBluebird2 =>
      'Błękitnik potrafi dostrzec maleńkiego owada w trawie z około 18 metrów.';

  @override
  String get birdbookFactBluebird3 =>
      'Błękitniki lubią siedzieć nisko, a potem sfruwać na ziemię po owady.';

  @override
  String get birdbookFactBluebird4 =>
      'Błękitniki rudogardłe gniazdują w dziuplach, ale chętnie wprowadzają się też do budek lęgowych.';

  @override
  String get birdbookFactBluebird5 =>
      'Jaja błękitników są zwykle bladoniebieskie, ale niektóre samice znoszą białe.';

  @override
  String get birdbookFactBluebird6 =>
      'Młode błękitniki czasem pomagają rodzicom karmić kolejny lęg.';

  @override
  String get birdbookFactBluebird7 =>
      'Zimą błękitniki jedzą owoce, na przykład ostrokrzewu, derenia i jałowca.';

  @override
  String get birdbookFactBluebird8 =>
      'Samice błękitnika są delikatnie szaroniebieskie, a skrzydła i ogon mają bardziej błękitne.';

  @override
  String get birdbookFactBluebird9 =>
      'Budki lęgowe wieszane przez ludzi pomogły błękitnikom znów stać się pospolitymi ptakami.';

  @override
  String get birdbookFactBluebird10 =>
      'Śpiew błękitnika to ciche, łagodne szczebiotanie, które łatwo przeoczyć.';

  @override
  String get birdbookFactFinch2 =>
      'Samce czyżyka złotego wiosną są jaskrawożółte, a zimą łagodnie oliwkowobrązowe.';

  @override
  String get birdbookFactFinch3 =>
      'Czyżyki złote wymieniają pióra na ciele dwa razy w roku: wiosną i jesienią.';

  @override
  String get birdbookFactFinch4 =>
      'Czyżyki złote czekają z gniazdowaniem do środka lata, gdy osty i kwiaty są pełne nasion.';

  @override
  String get birdbookFactFinch5 =>
      'Gniazdo czyżyka złotego jest splecione tak ciasno, że utrzyma wodę.';

  @override
  String get birdbookFactFinch6 =>
      'Czyżyki złote latają falami w górę i w dół, jak mała kolejka górska.';

  @override
  String get birdbookFactFinch7 =>
      'Głos czyżyka złotego w locie brzmi dla anglojęzycznych trochę jak „po-ta-to-chip”, czyli „chips ziemniaczany”.';

  @override
  String get birdbookFactFinch8 =>
      'Czyżyki złote to akrobaci: potrafią zwisać głową w dół, żeby sięgnąć do nasion.';

  @override
  String get birdbookFactFinch9 =>
      'Czyżyk złoty to ptasi symbol stanów Iowa, New Jersey i Waszyngton.';

  @override
  String get birdbookFactFinch10 =>
      'Czyżyki złote wyściełają gniazda miękkim puchem ostów, żeby było w nich przytulnie.';

  @override
  String get birdbookFactParakeet2 =>
      'Papużki faliste to gatunek małych papug z Australii.';

  @override
  String get birdbookFactParakeet3 =>
      'Dzikie papużki faliste pokonują duże odległości nad suchymi terenami, szukając wody i nasion.';

  @override
  String get birdbookFactParakeet4 =>
      'Niektóre pióra na głowie papużki falistej świecą w ultrafiolecie, który papużki widzą, a ludzie nie.';

  @override
  String get birdbookFactParakeet5 =>
      'Naga skóra nad dziobem papużki falistej jest u dorosłych samców często niebieska, a u samic brązowa.';

  @override
  String get birdbookFactParakeet6 =>
      'Papużka falista o imieniu Puck poznała ponad 1700 słów.';

  @override
  String get birdbookFactParakeet7 =>
      'Papużki faliste mają dwa palce skierowane do przodu i dwa do tyłu, w sam raz do chwytania gałęzi.';

  @override
  String get birdbookFactParakeet8 =>
      'Papużki faliste podczas wspinaczki używają dzioba jak dodatkowej nogi.';

  @override
  String get birdbookFactParakeet9 =>
      'Dzikie papużki faliste zwykle gniazdują w dziuplach drzew.';

  @override
  String get birdbookFactParakeet10 =>
      'Niebieskie, białe i inne odmiany barwne papużek falistych pochodzą z hodowli, dzikie są zielono-żółte.';

  @override
  String get birdbookFactCardinal2 =>
      'Kardynały nie odlatują na zimę na południe. Przez cały rok trzymają się blisko domu.';

  @override
  String get birdbookFactCardinal3 =>
      'Czerwień kardynała pochodzi z barwników zawartych w jagodach i nasionach, które zjada.';

  @override
  String get birdbookFactCardinal4 =>
      'Samiec kardynała często karmi samicę nasionkiem, z dzioba do dzioba.';

  @override
  String get birdbookFactCardinal5 =>
      'Kardynał jest ptasim symbolem siedmiu stanów USA, częściej niż jakikolwiek inny ptak.';

  @override
  String get birdbookFactCardinal6 =>
      'Samice kardynała są ciepło beżowe, z czerwienią na skrzydłach, ogonie i czubie.';

  @override
  String get birdbookFactCardinal7 =>
      'Kardynały czasem stukają dziobem w okna, bo biorą swoje odbicie za innego ptaka.';

  @override
  String get birdbookFactCardinal8 =>
      'Młode kardynały mają ciemne dzioby, które z wiekiem robią się pomarańczowoczerwone.';

  @override
  String get birdbookFactCardinal9 =>
      'Gruby dziób kardynała świetnie radzi sobie z łuskaniem słonecznika.';

  @override
  String get birdbookFactCardinal10 =>
      'Kardynały mogą odchować do trzech lęgów w ciągu roku.';

  @override
  String get birdbookFactOwl2 =>
      'Miękkie, postrzępione brzegi piór pozwalają sowie latać niemal bezgłośnie.';

  @override
  String get birdbookFactOwl3 =>
      'Płomykówka potrafi znaleźć mysz w zupełnej ciemności, kierując się samym słuchem.';

  @override
  String get birdbookFactOwl4 =>
      'Niektóre sowy mają jedno ucho wyżej niż drugie, dzięki czemu dokładnie wiedzą, skąd dochodzi dźwięk.';

  @override
  String get birdbookFactOwl5 =>
      '„Uszy” na czubku głowy niektórych sów to tylko pióra. Prawdziwe uszy są ukryte po bokach.';

  @override
  String get birdbookFactOwl6 =>
      'Sowy połykają małe zdobycze w całości, a potem zwracają sierść i kości w postaci małej wypluwki.';

  @override
  String get birdbookFactOwl7 =>
      'Po angielsku grupa sów to „parliament”, czyli „parlament”.';

  @override
  String get birdbookFactOwl8 =>
      'Oczy sowy nie są okrągłymi kulami. Kształtem bardziej przypominają rurki.';

  @override
  String get birdbookFactOwl9 =>
      'Sóweczka kaktusowa to jedna z najmniejszych sów, ma tylko około 13 cm wysokości.';

  @override
  String get birdbookFactOwl10 =>
      'Sowy żyją na wszystkich kontynentach oprócz Antarktydy.';

  @override
  String get settingsContact => 'Napisz do nas';

  @override
  String get contactEmailSubject => 'Opinia o Featherwell';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nWersja aplikacji: $version ($build)\nPlatforma: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'Nie udało się otworzyć aplikacji pocztowej. Napisz do nas: $email';
  }

  @override
  String get settingsDeleteData => 'Usuń moje dane';

  @override
  String get deleteDataTitle => 'Usunąć wszystkie twoje dane?';

  @override
  String get deleteDataBody =>
      'Spowoduje to usunięcie z tego urządzenia twoich postępów w poziomach, piórek, strojów, Ptasiego albumu, historii Piosenki dnia i ustawień. Gdy pojawią się funkcje online, usunie to też twoje anonimowe konto online i wszystko, co jest z nim zapisane na naszym serwerze. Tego nie można cofnąć.';

  @override
  String get deleteDataConfirm => 'Usuń wszystko';

  @override
  String get deleteDataCancel => 'Zachowaj moje dane';

  @override
  String get deleteDataDone => 'Twoje dane zostały usunięte.';

  @override
  String get adNoVideo => 'Nie ma teraz filmu. Spróbuj za chwilę.';

  @override
  String get hintAdTitle => 'Darmowe podpowiedzi na dziś się skończyły';

  @override
  String get hintAdWatch => 'Obejrzyj film za podpowiedź';

  @override
  String get notNow => 'Nie teraz';

  @override
  String get doubleFeathers => 'Podwój je';

  @override
  String get feathersDoubled => 'Podwojone!';

  @override
  String get homeFeathersTitle => 'Darmowe piórka';

  @override
  String homeFeathersBody(int feathers) {
    return 'Obejrzyj film: +$feathers';
  }

  @override
  String homeFeathersWait(int minutes) {
    return 'Znów za $minutes min';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return 'Piórka: +$feathers';
  }

  @override
  String get outfitTrial => 'Przymierz na jeden dzień';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Film $done z $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'Zachowaj $days-dniową serię';
  }

  @override
  String get streakSaverBody =>
      'Wczoraj wypadła przerwa. Obejrzyj film, a twoja seria będzie trwać dalej.';

  @override
  String get streakSaverButton => 'Ratuj serię';

  @override
  String get streakSaved => 'Seria uratowana!';

  @override
  String get skipLevel => 'Pomiń ten poziom';

  @override
  String get levelEndAdTitle => 'Dodatkowe piórka';

  @override
  String levelEndAdBody(int feathers) {
    return 'Obejrzyj krótki film, a dostaniesz piórka: +$feathers';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return 'Start za $seconds…';
  }

  @override
  String get levelEndAdNoThanks => 'Nie, dzięki';

  @override
  String get levelEndAdWatchNow => 'Obejrzyj teraz';

  @override
  String get settingsPrivacyChoices => 'Opcje prywatności';

  @override
  String get settingsPrivacyChoicesSub =>
      'Zmień sposób, w jaki reklamy używają twoich danych';

  @override
  String get reminderAskTitle => 'Czasem delikatnie przypomnieć?';

  @override
  String get reminderAskBody =>
      'Możemy dać ci znać, gdy nowa Piosenka dnia będzie gotowa. Nigdy częściej niż kilka razy w tygodniu.';

  @override
  String get reminderAskYes => 'Przypominaj mi';

  @override
  String get reminderAskNo => 'Nie teraz';

  @override
  String get settingsReminders => 'Przypomnienia';

  @override
  String get settingsRemindersSubtitle => 'O Piosence dnia i serii';

  @override
  String get settingsRemindersBlocked =>
      'Włącz powiadomienia Featherwell w ustawieniach telefonu.';

  @override
  String get reminderDayOneTitle => 'Ptaki za tobą tęsknią';

  @override
  String get reminderDayOneBody1 => 'Na gałęzi czeka nowe stadko.';

  @override
  String get reminderDayOneBody2 =>
      'Ułóż kilka ptaków i posłuchaj, jak rośnie piosenka.';

  @override
  String get reminderDayOneBody3 =>
      'Kolejny poziom czeka, aż znajdziesz chwilę.';

  @override
  String get reminderComeBackTitle => 'Ptaki czekają';

  @override
  String reminderComeBackBody1(int level) {
    return 'Poziom $level czeka, aż znajdziesz chwilę.';
  }

  @override
  String get reminderComeBackBody2 => 'Na gałęzi czeka nowe stadko.';

  @override
  String get reminderComeBackBody3 =>
      'Ułóż kilka ptaków i posłuchaj, jak rośnie piosenka.';

  @override
  String get reminderDailyTitle => 'Nowa Piosenka dnia już jest';

  @override
  String get reminderDailyBody1 =>
      'Dodaj dzisiejszą melodię do swojej pozytywki.';

  @override
  String get reminderDailyBody2 => 'Czeka świeża łamigłówka i nowa melodia.';

  @override
  String get reminderDailyBody3 =>
      'Twoje ptaki mają dziś nową piosenkę do zaśpiewania.';

  @override
  String reminderStreakTitle(int streak) {
    return 'Twoja $streak-dniowa seria kończy się dziś w nocy';
  }

  @override
  String get reminderStreakBody1 =>
      'Zagraj dzisiejszą Piosenkę dnia, aby ją przedłużyć.';

  @override
  String get reminderStreakBody2 => 'Jedna krótka piosenka i seria trwa dalej.';

  @override
  String storeThanks(String item) {
    return 'Dziękujemy! Już dla ciebie: $item.';
  }

  @override
  String get storePending =>
      'Twój zakup oczekuje. Odblokuje się, gdy tylko płatność zostanie zaksięgowana.';

  @override
  String get storeFailed => 'Zakup się nie powiódł.';

  @override
  String get storeUnavailable =>
      'Sklep jest teraz niedostępny. Spróbuj ponownie później.';

  @override
  String get storeItemUnavailable =>
      'Ten produkt nie jest jeszcze dostępny. Spróbuj ponownie później.';

  @override
  String get storeRestored => 'Twoje zakupy zostały przywrócone.';

  @override
  String get storeNothingToRestore =>
      'Na tym koncie sklepu nie ma zakupów do przywrócenia.';

  @override
  String get storeRestoreFailed =>
      'Nie udało się połączyć ze sklepem. Spróbuj ponownie.';

  @override
  String homeBiomeUnlocks(int level) {
    return 'Dostępne od poziomu $level';
  }

  @override
  String get accountSignInGoogle => 'Zaloguj się przez Google';

  @override
  String get accountSignInApple => 'Zaloguj się przez Apple';

  @override
  String get accountSignInGoogleSub =>
      'Zabezpiecz postępy i graj na każdym urządzeniu';

  @override
  String get accountSignInEmail => 'Zaloguj się e-mailem';

  @override
  String accountSignedInAs(String name) {
    return 'Zalogowano jako $name';
  }

  @override
  String get accountSignOut => 'Wyloguj się';

  @override
  String get accountSignOutSub => 'Postępy na tym urządzeniu zostaną';

  @override
  String get accountUsername => 'Nazwa w rankingu';

  @override
  String get accountOffline => 'Funkcje online są teraz niedostępne';

  @override
  String get accountSigningIn => 'Logowanie…';

  @override
  String get accountConnecting => 'Łączenie…';

  @override
  String get accountSignedIn =>
      'Zalogowano. Twoje postępy są zapisane na koncie.';

  @override
  String get accountSignInCanceled => 'Anulowano logowanie';

  @override
  String get accountSignInFailed =>
      'Nie udało się zalogować. Spróbuj ponownie.';

  @override
  String get accountSignInOffline =>
      'Nie masz połączenia. Spróbuj ponownie, gdy wróci internet.';

  @override
  String get accountWrongCredentials =>
      'Ten e-mail i hasło do siebie nie pasują.';

  @override
  String get accountSignedOut => 'Wylogowano';

  @override
  String get emailSignInTitle => 'Zaloguj się e-mailem';

  @override
  String get emailSignInBody =>
      'Dla kont, które utworzyliśmy dla ciebie. Nowi gracze mogą użyć opcji logowania powyżej.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Hasło';

  @override
  String get emailSignInButton => 'Zaloguj się';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String get commonSave => 'Zapisz';

  @override
  String get usernameTitle => 'Twoja nazwa w rankingu';

  @override
  String get usernameHint =>
      'Od 3 do 20 znaków: litery łacińskie (A–Z), cyfry lub _, na początku litera';

  @override
  String get usernameTaken => 'Ta nazwa jest zajęta. Wybierz inną.';

  @override
  String get usernameInvalid => 'Ta nazwa się nie nada. Wybierz inną.';

  @override
  String get usernameSaved => 'Zapisano nazwę';

  @override
  String get leaderboardTitle => 'Dzisiejszy ranking';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gracza',
      many: '$count graczy',
      few: '$count graczy',
      one: '$count gracz',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty =>
      'Nikt jeszcze nie ukończył dzisiejszej piosenki. Otwórz ranking!';

  @override
  String get leaderboardOffline =>
      'Połącz się z internetem, aby zobaczyć, jak poszło innym.';

  @override
  String get leaderboardYou => 'Ty';

  @override
  String leaderboardMoves(int moves) {
    return 'Ruchy: $moves';
  }

  @override
  String get leaderboardEditName => 'Zmień nazwę';

  @override
  String get updateAvailable => 'Nowa wersja Featherwell jest gotowa.';

  @override
  String get updateRequired => 'Zaktualizuj Featherwell, aby grać dalej.';

  @override
  String get updateButton => 'Aktualizuj';

  @override
  String get updateLater => 'Później';

  @override
  String get updateOfferTitle => 'Nowa wersja jest gotowa';

  @override
  String get updateOfferBody =>
      'Zaktualizuj teraz, aby mieć najnowsze poprawki i świeże piosenki. To tylko chwila.';

  @override
  String get updateNow => 'Aktualizuj teraz';

  @override
  String get settingsRate => 'Oceń Featherwell';

  @override
  String get phaseHatchling => 'Pisklę';

  @override
  String get phaseFledgling => 'Podlot';

  @override
  String get phaseSongbird => 'Śpiewak';

  @override
  String get phaseChorus => 'Chór';

  @override
  String get phaseFlockLeader => 'Przewodnik stadka';

  @override
  String get phaseMaestro => 'Maestro';

  @override
  String get phaseTaglineHatchling => 'Pierwsze piosenki na porannej łące';

  @override
  String get phaseTaglineFledgling =>
      'Skrzydła rozpostarte nad polnymi kwiatami';

  @override
  String get phaseTaglineSongbird => 'Melodie wśród kwitnących drzew';

  @override
  String get phaseTaglineChorus => 'Śpiewa każda gałąź';

  @override
  String get phaseTaglineFlockLeader => 'Ze stadkiem przez złoty las';

  @override
  String get phaseTaglineMaestro => 'Cały las gra twoją piosenkę';

  @override
  String hudPhase(String phase, int number, int total) {
    return '$phase · $number/$total';
  }

  @override
  String levelCompletePhase(String phase, int number, int total) {
    return '$phase · $number z $total';
  }

  @override
  String difficultyBonus(int amount) {
    return '+$amount za trudność';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return '$phase: etap ukończony!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'Dalej: $phase · $biome';
  }

  @override
  String get phaseFinal => 'Od pisklęcia do maestro. Cały las jest twój.';

  @override
  String phaseChestFeathers(int amount) {
    return 'Piórka: +$amount';
  }

  @override
  String phaseChestItem(String item) {
    return 'Nowy strój: $item';
  }

  @override
  String get phaseContinue => 'Dalej';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Etap $number z $count';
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
    return 'Skrzynka na końcu tego etapu, piórka: $amount';
  }

  @override
  String get phaseBannerAllDone => 'Wszystkie etapy ukończone';

  @override
  String phaseSignNumber(int number) {
    return 'Etap $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'Czeka dzisiejsza Piosenka dnia, piórka: +$amount';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Wróć jutro na $day. dzień serii';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jeszcze $count poziomu do Piosenki dnia',
      many: 'Jeszcze $count poziomów do Piosenki dnia',
      few: 'Jeszcze $count poziomy do Piosenki dnia',
      one: 'Jeszcze $count poziom do Piosenki dnia',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$phase: jeszcze $count poziomu do skrzynki',
      many: '$phase: jeszcze $count poziomów do skrzynki',
      few: '$phase: jeszcze $count poziomy do skrzynki',
      one: '$phase: jeszcze $count poziom do skrzynki',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jeszcze $count piórka do nowego stroju',
      many: 'Jeszcze $count piórek do nowego stroju',
      few: 'Jeszcze $count piórka do nowego stroju',
      one: 'Jeszcze $count piórko do nowego stroju',
    );
    return '$_temp0';
  }
}
