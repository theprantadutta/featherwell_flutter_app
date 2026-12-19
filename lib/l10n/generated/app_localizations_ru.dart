// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Птичья головоломка';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Песня уровня: звучит инструментов: $count из $total';
  }

  @override
  String flockTitle(String species) {
    return '$species: стая в сборе!';
  }

  @override
  String joinsTheSong(String instrument) {
    return 'Новый голос в песне: $instrument';
  }

  @override
  String levelTitle(int number) {
    return 'Уровень $number';
  }

  @override
  String get speciesRobin => 'Дрозд';

  @override
  String get speciesBluebird => 'Сиалия';

  @override
  String get speciesFinch => 'Чиж';

  @override
  String get speciesParakeet => 'Попугайчик';

  @override
  String get speciesCardinal => 'Кардинал';

  @override
  String get speciesOwl => 'Сова';

  @override
  String get instrumentFlute => 'Флейта';

  @override
  String get instrumentHarp => 'Арфа';

  @override
  String get instrumentGlockenspiel => 'Колокольчики';

  @override
  String get instrumentMarimba => 'Маримба';

  @override
  String get instrumentStrings => 'Струнные';

  @override
  String get instrumentClarinet => 'Кларнет';

  @override
  String get biomeMeadow => 'Солнечный луг';

  @override
  String get biomeBlossom => 'Цветущая роща';

  @override
  String get biomeAutumn => 'Осенний лес';

  @override
  String get pause => 'Пауза';

  @override
  String get restartLevel => 'Начать уровень заново';

  @override
  String get undo => 'Отменить';

  @override
  String get hint => 'Подсказка';

  @override
  String get paused => 'Пауза';

  @override
  String get resume => 'Продолжить';

  @override
  String get restart => 'Заново';

  @override
  String get music => 'Музыка';

  @override
  String get soundEffects => 'Эффекты';

  @override
  String get haptics => 'Вибрация';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Системная';

  @override
  String get boldSilhouettes => 'Чёткие силуэты';

  @override
  String get reduceMotion => 'Меньше движения';

  @override
  String get frameStats => 'Показ времени кадров';

  @override
  String get stressTest => 'Стресс-тест (40 птиц)';

  @override
  String levelComplete(int number) {
    return 'Уровень $number пройден!';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 звезды: ходов не больше $moves';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves хода',
      many: '$moves ходов',
      few: '$moves хода',
      one: '$moves ход',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Далее';

  @override
  String get replay => 'Ещё раз';

  @override
  String get noMovesLeft => 'Ходов больше нет';

  @override
  String get stuckBody => 'Выбери выход:';

  @override
  String get undoLastMove => 'Отменить последний ход';

  @override
  String get bestWithSound => 'Лучше со звуком';

  @override
  String starterGift(int feathers) {
    return 'Подарок на старт +$feathers';
  }

  @override
  String get home => 'Карта';

  @override
  String get dailySongComplete => 'Песня дня пройдена!';

  @override
  String get dailySongTitle => 'Песня дня';

  @override
  String get noFreeHints => 'На сегодня подсказок нет';

  @override
  String get hintOnUs => 'Рекламы сейчас нет, эта подсказка от нас';

  @override
  String get softStuckTitle => 'Отсюда это поле уже не пройти';

  @override
  String get rewindLastGood => 'Вернуться к последнему удачному ходу';

  @override
  String get extraBranch => 'Ещё одна ветка';

  @override
  String get extraBranchSub => 'Посмотри короткое видео';

  @override
  String get keepTrying => 'Играть дальше';

  @override
  String get introGotIt => 'Понятно';

  @override
  String get introNew => 'Новое в этих краях';

  @override
  String get introTwigsTitle => 'Тонкие веточки';

  @override
  String get introTwigsBody =>
      'На веточке помещаются только 2 или 3 птицы, поэтому стая на ней никогда не соберётся. Пусть птицы там просто подождут.';

  @override
  String get introSleepyTitle => 'Сонные птицы';

  @override
  String get introSleepyBody =>
      'Сонных птиц нельзя пересадить. Собери стаю на ветке прямо над ними или под ними, и песня их разбудит.';

  @override
  String get introEggsTitle => 'Яйца с сюрпризом';

  @override
  String get introEggsBody =>
      'Яйца занимают место на ветке. Пересади птиц, сидящих перед яйцом, и из него вылупится новая птица, которой тоже нужна своя стая.';

  @override
  String get allSettings => 'Все настройки';

  @override
  String pausedLevel(int number, String biome) {
    return 'Уровень $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Играть: уровень $number';
  }

  @override
  String get homeDailySong => 'Песня дня';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Серия: $days дня',
      many: 'Серия: $days дней',
      few: 'Серия: $days дня',
      one: 'Серия: $days день',
      zero: 'Начни серию',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'После уровня 15';

  @override
  String get homeBirdbook => 'Птичий альбом';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Гардероб';

  @override
  String get homeStore => 'Магазин';

  @override
  String get homeSettings => 'Настройки';

  @override
  String homeFeathers(String count) {
    return 'Перья: $count';
  }

  @override
  String get homeBack => 'Назад';

  @override
  String get homeLocked => 'Закрытый уровень';

  @override
  String homeNewBiome(String biome) {
    return 'Перед тобой $biome!';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars звезды',
      many: '$stars звёзд',
      few: '$stars звезды',
      one: '$stars звезда',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsSound => 'Звук';

  @override
  String get settingsLook => 'Вид';

  @override
  String get settingsBoldHint => 'Более тёмные контуры у всех птиц';

  @override
  String get settingsReduceHint => 'Плавное появление вместо движения';

  @override
  String get settingsSmoothMotion => 'Плавное движение';

  @override
  String get settingsSmoothMotionHint =>
      'Использует максимальную частоту обновления экрана';

  @override
  String get settingsHelp => 'Помощь';

  @override
  String get settingsHowToPlay => 'Как играть';

  @override
  String get settingsAccount => 'Аккаунт';

  @override
  String get settingsRestore => 'Восстановить покупки';

  @override
  String get settingsPrivacy => 'Политика конфиденциальности';

  @override
  String get settingsTerms => 'Условия использования';

  @override
  String get linkOpenFailed => 'Не удалось открыть страницу';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (сборка $build)';
  }

  @override
  String get settingsComingSoon => 'Скоро';

  @override
  String get storeTitle => 'Магазин';

  @override
  String get storeOneTime => 'Разовая покупка';

  @override
  String get storeRemoveAds => 'Убрать рекламу';

  @override
  String get storeRemoveAdsBody =>
      'Убирает рекламу между уровнями. Видео за подсказки по желанию остаются доступны.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Убрать рекламу · $price';
  }

  @override
  String get storeBundle => 'Набор поддержки';

  @override
  String get storeBundleBody => 'Отключение рекламы и все три набора нарядов.';

  @override
  String storeBestValue(String amount) {
    return 'Выгоднее всего · экономия $amount';
  }

  @override
  String get storeOutfitPacks => 'Наборы нарядов';

  @override
  String get storeKnits => 'Уютная вязка';

  @override
  String get storeKnitsBody => '5 вязаных узоров для шапок и шарфов';

  @override
  String get storeBlooms => 'Весенние цветы';

  @override
  String get storeBloomsBody => '5 узоров для венков и бантов';

  @override
  String get storeParty => 'Время праздника';

  @override
  String get storePartyBody => '5 узоров для праздничных колпаков и шляп';

  @override
  String get storeOwned => 'Куплено';

  @override
  String get storeRestore => 'Восстановить покупки';

  @override
  String get storePrivacy => 'Политика конфиденциальности';

  @override
  String get storeTerms => 'Условия';

  @override
  String get storeComingSoon => 'Скоро';

  @override
  String get howToTitle => 'Как играть';

  @override
  String howToStep(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get howToSortTitle => 'Рассади птиц';

  @override
  String get howToSortBody =>
      'Коснись птицы, а потом ветки. Птицы садятся только рядом со своими.';

  @override
  String get howToSingTitle => 'Полная ветка поёт';

  @override
  String get howToSingBody =>
      'Четыре одинаковые птицы поют вместе, а потом улетают и освобождают ветку.';

  @override
  String get howToSongTitle => 'Каждая стая дополняет песню';

  @override
  String get howToSongBody =>
      'У каждой птицы свой инструмент. Пройди уровень, чтобы услышать всю мелодию.';

  @override
  String get howToSkip => 'Пропустить';

  @override
  String get howToNext => 'Далее';

  @override
  String get howToGotIt => 'Понятно';

  @override
  String get loadingText => 'Стая собирается…';

  @override
  String get birdbookBack => 'Назад';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пера',
      many: '$count перьев',
      few: '$count пера',
      one: '$count перо',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Птичий альбом';

  @override
  String birdbookDiscovered(int found, int total) {
    return 'Открыто: $found из $total';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'Скоро';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Любопытный';

  @override
  String get birdbookPersonalityCalm => 'Спокойная';

  @override
  String get birdbookPersonalityEnergetic => 'Энергичный';

  @override
  String get birdbookPersonalityPlayful => 'Игривый';

  @override
  String get birdbookPersonalityConfident => 'Уверенный';

  @override
  String get birdbookPersonalitySleepy => 'Сонная';

  @override
  String get birdbookFactTitle => 'Факт о настоящих птицах';

  @override
  String get birdbookFactRobin =>
      'Странствующие дрозды часто одними из первых начинают петь на рассвете.';

  @override
  String get birdbookFactBluebird =>
      'Синий цвет сиалии создаёт не пигмент. Крошечные структуры в перьях рассеивают свет, и мы видим синеву, как у неба.';

  @override
  String get birdbookFactFinch =>
      'Американские чижи едят почти одни семена, а это редкость даже среди певчих птиц.';

  @override
  String get birdbookFactParakeet =>
      'Дикие волнистые попугайчики живут большими стаями по всей Австралии, и их природный цвет зелёный с жёлтым.';

  @override
  String get birdbookFactCardinal =>
      'У красных кардиналов поют и самцы, и самки, а это редкость среди певчих птиц Северной Америки.';

  @override
  String get birdbookFactOwl =>
      'Сова не может двигать глазами в глазницах, поэтому поворачивает голову, причём на угол примерно до 270 градусов.';

  @override
  String get birdbookOutfits => 'Наряды';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned из $total';
  }

  @override
  String get birdbookNoOutfit => 'Пока без наряда.';

  @override
  String get birdbookOpenWardrobe => 'Открыть гардероб';

  @override
  String get shareButton => 'Поделиться';

  @override
  String get shareCardFooter => 'Featherwell · Птичья головоломка';

  @override
  String shareAppText(String link) {
    return 'Я рассаживаю птиц по веткам и собираю песни в Featherwell, спокойной птичьей головоломке. Заходи поиграть: $link';
  }

  @override
  String get settingsShare => 'Поделиться Featherwell';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String shareBirdText(String species, String link) {
    return 'Знакомься, это $species из моей стаи в Featherwell! $link';
  }

  @override
  String get dailyTitle => 'Песня дня';

  @override
  String get dailyUnavailable =>
      'Сегодняшняя песня ещё готовится. Загляни чуть позже.';

  @override
  String get dailyPlayToday => 'Сыграть песню дня';

  @override
  String get dailyCollectedToday => 'Сегодняшняя мелодия уже в коллекции';

  @override
  String get dailyReplayBoard => 'Сыграть ещё раз';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count стаи',
      many: '$count стай',
      few: '$count стаи',
      one: '$count стая',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return '$word песня: $instrument';
  }

  @override
  String get dailyWordMorning => 'Утренняя';

  @override
  String get dailyWordMoonlit => 'Лунная';

  @override
  String get dailyWordSunny => 'Солнечная';

  @override
  String get dailyWordRainy => 'Дождливая';

  @override
  String get dailyWordGentle => 'Нежная';

  @override
  String get dailyWordDewy => 'Росистая';

  @override
  String get dailyWordBreezy => 'Ветреная';

  @override
  String get dailyWordStarlit => 'Звёздная';

  @override
  String get dailyWordCozy => 'Уютная';

  @override
  String get dailyWordGolden => 'Золотая';

  @override
  String get dailyWordMisty => 'Туманная';

  @override
  String get dailyWordTwilight => 'Сумеречная';

  @override
  String get dailyLockedTitle => 'Песня дня';

  @override
  String get dailyLockedBody => 'Откроется после уровня 15.';

  @override
  String get dailyStreak => 'Серия';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Играй ещё $count дня, чтобы открыть шарф «Ночная сова».',
      many: 'Играй ещё $count дней, чтобы открыть шарф «Ночная сова».',
      few: 'Играй ещё $count дня, чтобы открыть шарф «Ночная сова».',
      one: 'Играй ещё $count день, чтобы открыть шарф «Ночная сова».',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'Семь дней подряд! Шарф «Ночная сова» твой.';

  @override
  String get dailyCollectedTitle => 'Собранные мелодии';

  @override
  String get dailyPlayMelody => 'Включить мелодию';

  @override
  String get dailyStopMelody => 'Остановить мелодию';

  @override
  String get dailyEmptyTitle => 'Мелодий пока нет';

  @override
  String get dailyEmptyBody =>
      'Сыграй сегодняшнюю Песню дня, и её мелодия появится здесь: слушай когда угодно.';

  @override
  String get wardrobeTitle => 'Гардероб';

  @override
  String get wardrobeWearing => 'Надето';

  @override
  String get wardrobeOwned => 'Уже есть';

  @override
  String get wardrobeBuy => 'Купить';

  @override
  String get wardrobeCancel => 'Не сейчас';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не хватает ещё $count пера. Пройди пару уровней, чтобы добрать!',
      many: 'Не хватает ещё $count перьев. Пройди пару уровней, чтобы добрать!',
      few: 'Не хватает ещё $count перьев. Пройди пару уровней, чтобы добрать!',
      one: 'Не хватает ещё $count пера. Пройди пару уровней, чтобы добрать!',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$shape $variant';
  }

  @override
  String get wardrobeShapeBeanie => 'Шапка';

  @override
  String get wardrobeShapeFlowerCrown => 'Венок';

  @override
  String get wardrobeShapePartyHat => 'Колпак';

  @override
  String get wardrobeShapeSunHat => 'Шляпа';

  @override
  String get wardrobeShapeBow => 'Бант';

  @override
  String get wardrobeShapeScarf => 'Шарф';

  @override
  String get wardrobeClassicBeanie => 'Ягодная шапка';

  @override
  String get wardrobeClassicFlowerCrown => 'Цветочный венок';

  @override
  String get wardrobeClassicPartyHat => 'Праздничный колпак';

  @override
  String get wardrobeClassicSunHat => 'Летняя шляпа';

  @override
  String get wardrobeClassicBow => 'Бант из ленты';

  @override
  String get wardrobeClassicScarf => 'Вязаный шарф';

  @override
  String get wardrobeColorwayMeadow => '«Луг»';

  @override
  String get wardrobeColorwayBlossom => '«Цветы»';

  @override
  String get wardrobeColorwayAutumn => '«Осень»';

  @override
  String get wardrobeColorwayNight => '«Ночь»';

  @override
  String get wardrobePatternDots => 'в горошек';

  @override
  String get wardrobePatternStripes => 'в полоску';

  @override
  String get wardrobePatternPatchwork => 'из лоскутков';

  @override
  String get wardrobePatternPlaid => 'в клетку';

  @override
  String get wardrobePackKnits => 'Уютная вязка';

  @override
  String get wardrobePackBlooms => 'Весенние цветы';

  @override
  String get wardrobePackParty => 'Время праздника';

  @override
  String get completeFullSong => 'Вся песня';

  @override
  String get pauseDeveloper => 'Разработчику';

  @override
  String get howToSongBanner => 'Попугайчик: стая в сборе!';

  @override
  String get howToSongChip => 'Новый голос в песне: Маримба';

  @override
  String get soundChipDismiss => 'Закрыть';

  @override
  String get wardrobeTabHead => 'Голова';

  @override
  String get wardrobeTabNeck => 'Шея';

  @override
  String get birdbookFactRobin2 =>
      'На охоте дрозд наклоняет голову, чтобы одним глазом заметить червяков, шевелящихся в траве.';

  @override
  String get birdbookFactRobin3 =>
      'Яйца странствующего дрозда такого красивого небесного цвета, что по-английски этот оттенок называется «robin\'s egg blue», то есть «голубой, как яйцо дрозда».';

  @override
  String get birdbookFactRobin4 =>
      'Осенью и зимой странствующие дрозды вместо червяков едят много ягод и фруктов.';

  @override
  String get birdbookFactRobin5 =>
      'Странствующий дрозд самый крупный из дроздов Северной Америки.';

  @override
  String get birdbookFactRobin6 =>
      'Тем, кто говорит по-английски, в песне странствующего дрозда слышится «cheerily, cheer up, cheer up», то есть «веселей, не грусти».';

  @override
  String get birdbookFactRobin7 =>
      'Гнездо строит самка странствующего дрозда: грудью она лепит из грязи и травы чашу.';

  @override
  String get birdbookFactRobin8 =>
      'Птенцы странствующего дрозда готовы покинуть гнездо примерно через две недели после вылупления.';

  @override
  String get birdbookFactRobin9 =>
      'Пара странствующих дроздов может вырастить до трёх выводков за год.';

  @override
  String get birdbookFactRobin10 =>
      'Зимой странствующие дрозды часто ночуют вместе большими группами, иногда по несколько тысяч птиц.';

  @override
  String get birdbookFactBluebird2 =>
      'Сиалия может заметить крошечное насекомое в траве примерно с 18 метров.';

  @override
  String get birdbookFactBluebird3 =>
      'Сиалии любят сидеть невысоко, а потом слетать на землю за насекомыми.';

  @override
  String get birdbookFactBluebird4 =>
      'Восточные сиалии гнездятся в дуплах, но охотно селятся и в скворечниках.';

  @override
  String get birdbookFactBluebird5 =>
      'Яйца сиалий обычно бледно-голубые, но некоторые самки откладывают белые.';

  @override
  String get birdbookFactBluebird6 =>
      'Молодые сиалии иногда помогают родителям кормить следующий выводок.';

  @override
  String get birdbookFactBluebird7 =>
      'Зимой сиалии едят ягоды, например падуба, дёрена и можжевельника.';

  @override
  String get birdbookFactBluebird8 =>
      'Самки сиалии нежного серо-голубого цвета, а крылья и хвост у них ярче и синее.';

  @override
  String get birdbookFactBluebird9 =>
      'Домики, которые люди развешивали для сиалий, помогли этим птицам снова стать обычными.';

  @override
  String get birdbookFactBluebird10 =>
      'Сиалия поёт тихо и нежно, её щебетание легко не заметить.';

  @override
  String get birdbookFactFinch2 =>
      'Самцы американского чижа весной становятся ярко-жёлтыми, а зимой мягкого оливково-коричневого цвета.';

  @override
  String get birdbookFactFinch3 =>
      'Американские чижи меняют перья на теле дважды в год: весной и осенью.';

  @override
  String get birdbookFactFinch4 =>
      'Американские чижи ждут с гнездом до середины лета, когда чертополох и цветы полны семян.';

  @override
  String get birdbookFactFinch5 =>
      'Гнездо американского чижа сплетено так плотно, что может удержать воду.';

  @override
  String get birdbookFactFinch6 =>
      'Американские чижи летают волнами, вверх и вниз, как на маленьких американских горках.';

  @override
  String get birdbookFactFinch7 =>
      'В полёте голос американского чижа для англичан и американцев звучит почти как «po-ta-to-chip», то есть «картофельный чипс».';

  @override
  String get birdbookFactFinch8 =>
      'Американские чижи настоящие акробаты: они могут висеть вниз головой, чтобы достать семена.';

  @override
  String get birdbookFactFinch9 =>
      'Американский чиж служит птицей-символом штатов Айова, Нью-Джерси и Вашингтон.';

  @override
  String get birdbookFactFinch10 =>
      'Американские чижи выстилают гнёзда мягким пухом чертополоха, чтобы внутри было уютно.';

  @override
  String get birdbookFactParakeet2 =>
      'Волнистые попугайчики относятся к маленьким попугаям и родом из Австралии.';

  @override
  String get birdbookFactParakeet3 =>
      'Дикие волнистые попугайчики преодолевают большие расстояния над засушливыми землями в поисках воды и семян.';

  @override
  String get birdbookFactParakeet4 =>
      'Некоторые перья на голове волнистого попугайчика светятся в ультрафиолете: попугайчики его видят, а люди нет.';

  @override
  String get birdbookFactParakeet5 =>
      'Голая кожа над клювом у взрослых самцов волнистого попугайчика часто голубая, а у самок коричневая.';

  @override
  String get birdbookFactParakeet6 =>
      'Волнистый попугайчик по кличке Пак выучил больше 1700 слов.';

  @override
  String get birdbookFactParakeet7 =>
      'У волнистых попугайчиков два пальца смотрят вперёд и два назад: идеально, чтобы держаться за ветки.';

  @override
  String get birdbookFactParakeet8 =>
      'Когда волнистые попугайчики лазают, клюв служит им дополнительной лапой.';

  @override
  String get birdbookFactParakeet9 =>
      'Дикие волнистые попугайчики обычно гнездятся в дуплах деревьев.';

  @override
  String get birdbookFactParakeet10 =>
      'Голубой, белый и другие цвета появились у домашних волнистых попугайчиков, а дикие зелёные с жёлтым.';

  @override
  String get birdbookFactCardinal2 =>
      'Кардиналы не улетают на зиму на юг. Они круглый год держатся рядом с домом.';

  @override
  String get birdbookFactCardinal3 =>
      'Красный цвет кардиналу дают пигменты из ягод и семян, которые он ест.';

  @override
  String get birdbookFactCardinal4 =>
      'Самец кардинала часто угощает самку семечком, из клюва в клюв.';

  @override
  String get birdbookFactCardinal5 =>
      'Кардинал служит птицей-символом семи штатов США, чаще любой другой птицы.';

  @override
  String get birdbookFactCardinal6 =>
      'Самки кардинала тёплого песочного цвета, с красным на крыльях, хвосте и хохолке.';

  @override
  String get birdbookFactCardinal7 =>
      'Кардиналы иногда стучат клювом в окна: они принимают своё отражение за другую птицу.';

  @override
  String get birdbookFactCardinal8 =>
      'У молодых кардиналов тёмный клюв, который с возрастом становится оранжево-красным.';

  @override
  String get birdbookFactCardinal9 =>
      'Толстый клюв кардинала отлично щёлкает семечки подсолнуха.';

  @override
  String get birdbookFactCardinal10 =>
      'Кардиналы могут вырастить до трёх выводков за год.';

  @override
  String get birdbookFactOwl2 =>
      'Мягкая бахрома по краям перьев позволяет сове летать почти бесшумно.';

  @override
  String get birdbookFactOwl3 =>
      'Сипуха может найти мышь в полной темноте просто на слух.';

  @override
  String get birdbookFactOwl4 =>
      'У некоторых сов одно ухо выше другого: так они точно определяют, откуда идёт звук.';

  @override
  String get birdbookFactOwl5 =>
      'То, что похоже на уши на макушке у некоторых сов, на самом деле просто перья. Настоящие уши спрятаны по бокам.';

  @override
  String get birdbookFactOwl6 =>
      'Совы глотают мелкую добычу целиком, а потом отрыгивают шерсть и кости маленьким комочком, погадкой.';

  @override
  String get birdbookFactOwl7 =>
      'По-английски группа сов называется «parliament», то есть «парламент».';

  @override
  String get birdbookFactOwl8 =>
      'Глаза совы не круглые, как шары. По форме они больше похожи на трубочки.';

  @override
  String get birdbookFactOwl9 =>
      'Сычик-эльф относится к самым маленьким совам, его рост всего около 13 см.';

  @override
  String get birdbookFactOwl10 =>
      'Совы живут на всех континентах, кроме Антарктиды.';

  @override
  String get settingsContact => 'Написать нам';

  @override
  String get contactEmailSubject => 'Отзыв о Featherwell';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nВерсия приложения: $version ($build)\nПлатформа: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'Не удалось открыть почтовое приложение. Напиши нам: $email';
  }

  @override
  String get settingsDeleteData => 'Удалить мои данные';

  @override
  String get deleteDataTitle => 'Удалить все твои данные?';

  @override
  String get deleteDataBody =>
      'С этого устройства будут удалены твой прогресс по уровням, перья, наряды, Птичий альбом, история Песни дня и настройки. Когда появятся онлайн-функции, будут удалены также твой анонимный онлайн-аккаунт и всё, что сохранено с ним на нашем сервере. Это действие нельзя отменить.';

  @override
  String get deleteDataConfirm => 'Удалить всё';

  @override
  String get deleteDataCancel => 'Оставить мои данные';

  @override
  String get deleteDataDone => 'Твои данные удалены.';

  @override
  String get adNoVideo => 'Сейчас видео нет. Попробуй чуть позже.';

  @override
  String get hintAdTitle => 'Бесплатные подсказки на сегодня закончились';

  @override
  String get hintAdWatch => 'Посмотреть видео за подсказку';

  @override
  String get notNow => 'Не сейчас';

  @override
  String get doubleFeathers => 'Удвоить';

  @override
  String get feathersDoubled => 'Удвоено!';

  @override
  String get homeFeathersTitle => 'Бесплатные перья';

  @override
  String homeFeathersBody(int feathers) {
    return 'Посмотри видео: +$feathers';
  }

  @override
  String homeFeathersWait(int minutes) {
    return 'Снова через $minutes мин';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return 'Перья: +$feathers';
  }

  @override
  String get outfitTrial => 'Примерить на день';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Видео $done из $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'Сохрани $days-дневную серию';
  }

  @override
  String get streakSaverBody =>
      'Вчера вышел пропуск. Посмотри видео, и твоя серия продолжится.';

  @override
  String get streakSaverButton => 'Спасти серию';

  @override
  String get streakSaved => 'Серия спасена!';

  @override
  String get skipLevel => 'Пропустить уровень';

  @override
  String get levelEndAdTitle => 'Бонусные перья';

  @override
  String levelEndAdBody(int feathers) {
    return 'Посмотри короткое видео и получи перья: +$feathers';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return 'Начало через $seconds…';
  }

  @override
  String get levelEndAdNoThanks => 'Нет, спасибо';

  @override
  String get levelEndAdWatchNow => 'Смотреть';

  @override
  String get settingsPrivacyChoices => 'Настройки приватности';

  @override
  String get settingsPrivacyChoicesSub =>
      'Изменить, как реклама использует твои данные';

  @override
  String get reminderAskTitle => 'Иногда тихонько напоминать?';

  @override
  String get reminderAskBody =>
      'Мы можем сообщать, когда готова новая Песня дня. Не чаще нескольких раз в неделю.';

  @override
  String get reminderAskYes => 'Напоминать';

  @override
  String get reminderAskNo => 'Не сейчас';

  @override
  String get settingsReminders => 'Напоминания';

  @override
  String get settingsRemindersSubtitle => 'О Песне дня и серии';

  @override
  String get settingsRemindersBlocked =>
      'Включи уведомления для Featherwell в настройках телефона.';

  @override
  String get reminderDayOneTitle => 'Птицы по тебе скучают';

  @override
  String get reminderDayOneBody1 => 'На ветке ждёт новая стая.';

  @override
  String get reminderDayOneBody2 =>
      'Рассади пару птиц и послушай, как растёт песня.';

  @override
  String get reminderDayOneBody3 =>
      'Следующий уровень ждёт, когда будет минутка.';

  @override
  String get reminderComeBackTitle => 'Птицы ждут';

  @override
  String reminderComeBackBody1(int level) {
    return 'Уровень $level ждёт, когда будет минутка.';
  }

  @override
  String get reminderComeBackBody2 => 'На ветке ждёт новая стая.';

  @override
  String get reminderComeBackBody3 =>
      'Рассади пару птиц и послушай, как растёт песня.';

  @override
  String get reminderDailyTitle => 'Новая Песня дня готова';

  @override
  String get reminderDailyBody1 =>
      'Добавь сегодняшнюю мелодию в свою музыкальную шкатулку.';

  @override
  String get reminderDailyBody2 => 'Ждут свежая головоломка и новая мелодия.';

  @override
  String get reminderDailyBody3 => 'Сегодня у твоих птиц новая песня.';

  @override
  String reminderStreakTitle(int streak) {
    return 'Твоя $streak-дневная серия закончится сегодня ночью';
  }

  @override
  String get reminderStreakBody1 =>
      'Сыграй сегодняшнюю Песню дня, чтобы её продолжить.';

  @override
  String get reminderStreakBody2 => 'Одна короткая песня, и серия продолжится.';

  @override
  String storeThanks(String item) {
    return 'Спасибо! Теперь у тебя есть: $item.';
  }

  @override
  String get storePending =>
      'Покупка обрабатывается. Она откроется, как только платёж пройдёт.';

  @override
  String get storeFailed => 'Покупка не прошла.';

  @override
  String get storeUnavailable => 'Магазин сейчас недоступен. Попробуй позже.';

  @override
  String get storeItemUnavailable =>
      'Этот товар пока недоступен. Попробуй позже.';

  @override
  String get storeRestored => 'Твои покупки восстановлены.';

  @override
  String get storeNothingToRestore =>
      'В этом аккаунте магазина нет покупок для восстановления.';

  @override
  String get storeRestoreFailed =>
      'Не удалось связаться с магазином. Попробуй ещё раз.';

  @override
  String homeBiomeUnlocks(int level) {
    return 'Откроется на уровне $level';
  }

  @override
  String get accountSignInGoogle => 'Войти через Google';

  @override
  String get accountSignInApple => 'Войти через Apple';

  @override
  String get accountSignInGoogleSub =>
      'Сохрани прогресс и играй на любом устройстве';

  @override
  String get accountSignInEmail => 'Войти по эл. почте';

  @override
  String accountSignedInAs(String name) {
    return 'Вход выполнен: $name';
  }

  @override
  String get accountSignOut => 'Выйти';

  @override
  String get accountSignOutSub => 'Прогресс на этом устройстве останется';

  @override
  String get accountUsername => 'Имя в рейтинге';

  @override
  String get accountOffline => 'Онлайн-функции сейчас недоступны';

  @override
  String get accountSigningIn => 'Выполняется вход…';

  @override
  String get accountConnecting => 'Подключение…';

  @override
  String get accountSignedIn =>
      'Вход выполнен. Твой прогресс сохранён в аккаунте.';

  @override
  String get accountSignInCanceled => 'Вход отменён';

  @override
  String get accountSignInFailed => 'Не удалось войти. Попробуй ещё раз.';

  @override
  String get accountSignInOffline =>
      'Нет подключения. Попробуй снова, когда появится интернет.';

  @override
  String get accountWrongCredentials => 'Почта и пароль не совпадают.';

  @override
  String get accountSignedOut => 'Выход выполнен';

  @override
  String get emailSignInTitle => 'Войти по эл. почте';

  @override
  String get emailSignInBody =>
      'Для аккаунтов, которые мы создали для тебя. Новые игроки могут войти одним из способов выше.';

  @override
  String get emailLabel => 'Эл. почта';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get emailSignInButton => 'Войти';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get usernameTitle => 'Твоё имя в рейтинге';

  @override
  String get usernameHint =>
      'От 3 до 20 символов: латинские буквы, цифры или _, первой идёт буква';

  @override
  String get usernameTaken => 'Это имя занято. Попробуй другое.';

  @override
  String get usernameInvalid => 'Это имя не подойдёт. Попробуй другое.';

  @override
  String get usernameSaved => 'Имя сохранено';

  @override
  String get leaderboardTitle => 'Рейтинг за сегодня';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count игрока',
      many: '$count игроков',
      few: '$count игрока',
      one: '$count игрок',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty =>
      'Сегодняшнюю песню ещё никто не прошёл. Открой рейтинг!';

  @override
  String get leaderboardOffline =>
      'Подключись к интернету, чтобы увидеть результаты других.';

  @override
  String get leaderboardYou => 'Ты';

  @override
  String leaderboardMoves(int moves) {
    return 'Ходы: $moves';
  }

  @override
  String get leaderboardEditName => 'Изменить имя';

  @override
  String get updateAvailable => 'Вышла новая версия Featherwell.';

  @override
  String get updateRequired => 'Обнови Featherwell, чтобы играть дальше.';

  @override
  String get updateButton => 'Обновить';

  @override
  String get updateLater => 'Позже';

  @override
  String get updateOfferTitle => 'Вышла новая версия';

  @override
  String get updateOfferBody =>
      'Обнови сейчас, чтобы получить последние исправления и свежие песни. Это займёт всего минутку.';

  @override
  String get updateNow => 'Обновить сейчас';

  @override
  String get settingsRate => 'Оценить Featherwell';

  @override
  String get phaseHatchling => 'Птенец';

  @override
  String get phaseFledgling => 'Слёток';

  @override
  String get phaseSongbird => 'Певчая птица';

  @override
  String get phaseChorus => 'Хор';

  @override
  String get phaseFlockLeader => 'Вожак стаи';

  @override
  String get phaseMaestro => 'Маэстро';

  @override
  String get phaseTaglineHatchling => 'Первые песни на утреннем лугу';

  @override
  String get phaseTaglineFledgling => 'Крылья раскрыты над полевыми цветами';

  @override
  String get phaseTaglineSongbird => 'Мелодии среди цветущих деревьев';

  @override
  String get phaseTaglineChorus => 'Поёт каждая ветка';

  @override
  String get phaseTaglineFlockLeader => 'Во главе стаи через золотой лес';

  @override
  String get phaseTaglineMaestro => 'Весь лес играет твою песню';

  @override
  String hudPhase(String phase, int number, int total) {
    return '$phase · $number/$total';
  }

  @override
  String levelCompletePhase(String phase, int number, int total) {
    return '$phase · $number из $total';
  }

  @override
  String difficultyBonus(int amount) {
    return '+$amount за сложность';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return '$phase: этап пройден!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'Дальше: $phase · $biome';
  }

  @override
  String get phaseFinal => 'От птенца до маэстро. Весь лес твой.';

  @override
  String phaseChestFeathers(int amount) {
    return 'Перья: +$amount';
  }

  @override
  String phaseChestItem(String item) {
    return 'Новый наряд: $item';
  }

  @override
  String get phaseContinue => 'Продолжить';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Этап $number из $count';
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
    return 'Сундучок в конце этого этапа, перья: $amount';
  }

  @override
  String get phaseBannerAllDone => 'Все этапы пройдены';

  @override
  String phaseSignNumber(int number) {
    return 'Этап $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'Сегодняшняя Песня дня ждёт, перья: +$amount';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Возвращайся завтра: $day-й день серии';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count уровня до Песни дня',
      many: 'Ещё $count уровней до Песни дня',
      few: 'Ещё $count уровня до Песни дня',
      one: 'Ещё $count уровень до Песни дня',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$phase: ещё $count уровня до сундучка',
      many: '$phase: ещё $count уровней до сундучка',
      few: '$phase: ещё $count уровня до сундучка',
      one: '$phase: ещё $count уровень до сундучка',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count пера до нового наряда',
      many: 'Ещё $count перьев до нового наряда',
      few: 'Ещё $count пера до нового наряда',
      one: 'Ещё $count перо до нового наряда',
    );
    return '$_temp0';
  }
}
