// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Kuş Sıralama Bulmacası';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Bölüm şarkısı: $total enstrümandan $count tanesi çalıyor';
  }

  @override
  String flockTitle(String species) {
    return '$species sürüsü!';
  }

  @override
  String joinsTheSong(String instrument) {
    return '$instrument şarkıya katıldı';
  }

  @override
  String levelTitle(int number) {
    return 'Bölüm $number';
  }

  @override
  String get speciesRobin => 'Ardıç kuşu';

  @override
  String get speciesBluebird => 'Mavi kuş';

  @override
  String get speciesFinch => 'Saka';

  @override
  String get speciesParakeet => 'Muhabbet kuşu';

  @override
  String get speciesCardinal => 'Kardinal';

  @override
  String get speciesOwl => 'Baykuş';

  @override
  String get instrumentFlute => 'Flüt';

  @override
  String get instrumentHarp => 'Arp';

  @override
  String get instrumentGlockenspiel => 'Metalofon';

  @override
  String get instrumentMarimba => 'Marimba';

  @override
  String get instrumentStrings => 'Yaylılar';

  @override
  String get instrumentClarinet => 'Klarnet';

  @override
  String get biomeMeadow => 'Güneşli Çayır';

  @override
  String get biomeBlossom => 'Çiçekli Koru';

  @override
  String get biomeAutumn => 'Sonbahar Ormanı';

  @override
  String get pause => 'Duraklat';

  @override
  String get restartLevel => 'Bölümü baştan başlat';

  @override
  String get undo => 'Geri al';

  @override
  String get hint => 'İpucu';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get resume => 'Devam et';

  @override
  String get restart => 'Baştan';

  @override
  String get music => 'Müzik';

  @override
  String get soundEffects => 'Ses efektleri';

  @override
  String get haptics => 'Titreşim';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get boldSilhouettes => 'Belirgin hatlar';

  @override
  String get reduceMotion => 'Hareketi azalt';

  @override
  String get frameStats => 'Kare süresi göstergesi';

  @override
  String get stressTest => 'Stres testi (40 kuş)';

  @override
  String levelComplete(int number) {
    return 'Bölüm $number tamam!';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 yıldız için en fazla $moves hamle';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves hamle',
      one: '1 hamle',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Sonraki';

  @override
  String get replay => 'Tekrar';

  @override
  String get noMovesLeft => 'Hamle kalmadı';

  @override
  String get stuckBody => 'Bir çıkış yolu seç:';

  @override
  String get undoLastMove => 'Son hamleyi geri al';

  @override
  String get bestWithSound => 'Sesli daha güzel';

  @override
  String starterGift(int feathers) {
    return 'Başlangıç hediyesi +$feathers';
  }

  @override
  String get home => 'Harita';

  @override
  String get dailySongComplete => 'Günün Şarkısı tamam!';

  @override
  String get dailySongTitle => 'Günün Şarkısı';

  @override
  String get noFreeHints => 'Bugünlük ipucu kalmadı';

  @override
  String get hintOnUs => 'Şu an reklam yok, bu ipucu bizden';

  @override
  String get softStuckTitle => 'Bu bölüm artık buradan tamamlanamaz';

  @override
  String get rewindLastGood => 'Son iyi hamlene dön';

  @override
  String get extraBranch => 'Ek dal';

  @override
  String get extraBranchSub => 'Kısa bir video izle';

  @override
  String get keepTrying => 'Denemeye devam et';

  @override
  String get introGotIt => 'Anladım';

  @override
  String get introNew => 'Bu bölgede yeni';

  @override
  String get introTwigsTitle => 'İnce dallar';

  @override
  String get introTwigsBody =>
      'İnce dallara yalnızca 2 ya da 3 kuş sığar, bu yüzden orada sürü tamamlanmaz. Kuşları kısa süreliğine oraya kondur.';

  @override
  String get introSleepyTitle => 'Uykucu kuşlar';

  @override
  String get introSleepyBody =>
      'Uykucu kuşlar yerinden oynatılamaz. Hemen üstlerindeki ya da altlarındaki dalda bir sürü tamamla, şarkı onları uyandırsın.';

  @override
  String get introEggsTitle => 'Sürpriz yumurtalar';

  @override
  String get introEggsBody =>
      'Yumurtalar dalda yer kaplar. Yumurtanın önündeki kuşları taşı, içinden sıralayacağın yeni bir kuş çıksın.';

  @override
  String get allSettings => 'Tüm ayarlar';

  @override
  String pausedLevel(int number, String biome) {
    return 'Bölüm $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Bölüm $number: Oyna';
  }

  @override
  String get homeDailySong => 'Günün Şarkısı';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days günlük seri',
      one: '1 günlük seri',
      zero: 'Seri başlat',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => '15. bölümden sonra';

  @override
  String get homeBirdbook => 'Kuş Defteri';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Gardırop';

  @override
  String get homeStore => 'Mağaza';

  @override
  String get homeSettings => 'Ayarlar';

  @override
  String homeFeathers(String count) {
    return '$count tüy';
  }

  @override
  String get homeBack => 'Geri';

  @override
  String get homeLocked => 'Kilitli bölüm';

  @override
  String homeNewBiome(String biome) {
    return 'Hoş geldin! Burası $biome';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars yıldız',
      one: '1 yıldız',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSound => 'Ses';

  @override
  String get settingsLook => 'Görünüm';

  @override
  String get settingsBoldHint => 'Tüm kuşlarda daha koyu dış çizgiler';

  @override
  String get settingsReduceHint => 'Hareket yerine yumuşak geçişler';

  @override
  String get settingsSmoothMotion => 'Akıcı hareket';

  @override
  String get settingsSmoothMotionHint =>
      'Ekranının en yüksek yenileme hızını kullanır';

  @override
  String get settingsHelp => 'Yardım';

  @override
  String get settingsHowToPlay => 'Nasıl oynanır?';

  @override
  String get settingsAccount => 'Hesap';

  @override
  String get settingsRestore => 'Satın alımları geri yükle';

  @override
  String get settingsPrivacy => 'Gizlilik politikası';

  @override
  String get settingsTerms => 'Hizmet koşulları';

  @override
  String get linkOpenFailed => 'Sayfa açılamadı';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (derleme $build)';
  }

  @override
  String get settingsComingSoon => 'Çok yakında';

  @override
  String get storeTitle => 'Mağaza';

  @override
  String get storeOneTime => 'Tek seferlik';

  @override
  String get storeRemoveAds => 'Reklamları Kaldır';

  @override
  String get storeRemoveAdsBody =>
      'Bölümler arasındaki reklamları kaldırır. İpucu için isteğe bağlı videolar kalır.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Reklamları Kaldır · $price';
  }

  @override
  String get storeBundle => 'Destekçi Paketi';

  @override
  String get storeBundleBody =>
      'Reklamları Kaldır ve üç kıyafet paketinin tamamı.';

  @override
  String storeBestValue(String amount) {
    return 'En avantajlı · $amount tasarruf';
  }

  @override
  String get storeOutfitPacks => 'Kıyafet paketleri';

  @override
  String get storeKnits => 'Sıcacık Örgüler';

  @override
  String get storeKnitsBody => 'Bereler ve atkılar için 5 örgü deseni';

  @override
  String get storeBlooms => 'Bahar Çiçekleri';

  @override
  String get storeBloomsBody => 'Çiçek taçları ve fiyonklar için 5 desen';

  @override
  String get storeParty => 'Parti Zamanı';

  @override
  String get storePartyBody =>
      'Parti şapkaları ve güneş şapkaları için 5 desen';

  @override
  String get storeOwned => 'Senin';

  @override
  String get storeRestore => 'Satın alımları geri yükle';

  @override
  String get storePrivacy => 'Gizlilik politikası';

  @override
  String get storeTerms => 'Koşullar';

  @override
  String get storeComingSoon => 'Çok yakında';

  @override
  String get howToTitle => 'Nasıl oynanır?';

  @override
  String howToStep(int step, int total) {
    return 'Adım $step / $total';
  }

  @override
  String get howToSortTitle => 'Kuşları sırala';

  @override
  String get howToSortBody =>
      'Önce bir kuşa, sonra bir dala dokun. Kuşlar yalnızca kendi türünün yanına konar.';

  @override
  String get howToSingTitle => 'Dolan dal şarkı söyler';

  @override
  String get howToSingBody =>
      'Aynı türden dört kuş birlikte şarkı söyler, sonra uçup gider ve dalı boşaltır.';

  @override
  String get howToSongTitle => 'Her sürü şarkıya bir ses katar';

  @override
  String get howToSongBody =>
      'Her kuş kendi enstrümanını çalar. Ezginin tamamını duymak için bölümü bitir.';

  @override
  String get howToSkip => 'Atla';

  @override
  String get howToNext => 'Sonraki';

  @override
  String get howToGotIt => 'Anladım';

  @override
  String get loadingText => 'Sürü toplanıyor…';

  @override
  String get birdbookBack => 'Geri';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tüy',
      one: '1 tüy',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Kuş Defteri';

  @override
  String birdbookDiscovered(int found, int total) {
    return '$found / $total keşfedildi';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'Çok yakında';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Meraklı';

  @override
  String get birdbookPersonalityCalm => 'Sakin';

  @override
  String get birdbookPersonalityEnergetic => 'Enerjik';

  @override
  String get birdbookPersonalityPlayful => 'Oyuncu';

  @override
  String get birdbookPersonalityConfident => 'Özgüvenli';

  @override
  String get birdbookPersonalitySleepy => 'Uykucu';

  @override
  String get birdbookFactTitle => 'Gerçek kuş bilgisi';

  @override
  String get birdbookFactRobin =>
      'Amerika ardıçları çoğu zaman şafakta ötmeye başlayan ilk kuşlar arasındadır.';

  @override
  String get birdbookFactBluebird =>
      'Mavi kuşun mavisi bir pigment değildir. Tüylerindeki minicik yapılar ışığı saçar, tıpkı gökyüzünün mavi görünmesi gibi.';

  @override
  String get birdbookFactFinch =>
      'Amerika sakaları neredeyse yalnızca tohum yer. Bu, ötücü kuşlar arasında bile alışılmadık bir durumdur.';

  @override
  String get birdbookFactParakeet =>
      'Yabani muhabbet kuşları Avustralya\'nın dört bir yanında büyük sürüler hâlinde yaşar. Doğal renkleri yeşil ve sarıdır.';

  @override
  String get birdbookFactCardinal =>
      'Kuzey kardinallerinde hem erkekler hem dişiler öter. Bu, Kuzey Amerika\'nın ötücü kuşları arasında nadirdir.';

  @override
  String get birdbookFactOwl =>
      'Baykuşlar gözlerini yuvalarında oynatamaz. Bunun yerine başlarını yaklaşık 270 dereceye kadar çevirirler.';

  @override
  String get birdbookOutfits => 'Kıyafetler';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned / $total';
  }

  @override
  String get birdbookNoOutfit => 'Henüz bir şey giymiyor.';

  @override
  String get birdbookOpenWardrobe => 'Gardırobu aç';

  @override
  String get shareButton => 'Paylaş';

  @override
  String get shareCardFooter => 'Featherwell · Kuş Sıralama Bulmacası';

  @override
  String shareAppText(String link) {
    return 'Sakin bir kuş sıralama bulmacası olan Featherwell\'de kuşları sıralıyor, şarkılar oluşturuyorum. Sen de gel: $link';
  }

  @override
  String get settingsShare => 'Featherwell\'i paylaş';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String shareBirdText(String species, String link) {
    return 'Featherwell\'deki kuşumla tanış: $species! $link';
  }

  @override
  String get dailyTitle => 'Günün Şarkısı';

  @override
  String get dailyUnavailable =>
      'Bugünün şarkısı hazırlanıyor. Birazdan yine uğra.';

  @override
  String get dailyPlayToday => 'Bugünün şarkısını oyna';

  @override
  String get dailyCollectedToday => 'Bugünün melodisi koleksiyonunda';

  @override
  String get dailyReplayBoard => 'Tekrar oyna';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sürü',
      one: '1 sürü',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return '$word Şarkısı · $instrument';
  }

  @override
  String get dailyWordMorning => 'Sabah';

  @override
  String get dailyWordMoonlit => 'Mehtap';

  @override
  String get dailyWordSunny => 'Güneş';

  @override
  String get dailyWordRainy => 'Yağmur';

  @override
  String get dailyWordGentle => 'Huzur';

  @override
  String get dailyWordDewy => 'Çiy';

  @override
  String get dailyWordBreezy => 'Meltem';

  @override
  String get dailyWordStarlit => 'Yıldız';

  @override
  String get dailyWordCozy => 'Yuva';

  @override
  String get dailyWordGolden => 'Altın Işık';

  @override
  String get dailyWordMisty => 'Sis';

  @override
  String get dailyWordTwilight => 'Akşam';

  @override
  String get dailyLockedTitle => 'Günün Şarkısı';

  @override
  String get dailyLockedBody => '15. bölümden sonra açılır.';

  @override
  String get dailyStreak => 'Seri';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gece Kuşu atkısını açmak için $count gün daha oyna.',
      one: 'Gece Kuşu atkısını açmak için 1 gün daha oyna.',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'Üst üste yedi gün! Gece Kuşu atkısı senin.';

  @override
  String get dailyCollectedTitle => 'Toplanan melodiler';

  @override
  String get dailyPlayMelody => 'Melodiyi çal';

  @override
  String get dailyStopMelody => 'Melodiyi durdur';

  @override
  String get dailyEmptyTitle => 'Henüz melodi yok';

  @override
  String get dailyEmptyBody =>
      'Günün Şarkısı\'nı oyna, melodisi buraya gelsin. Sonra dilediğin zaman yeniden dinle.';

  @override
  String get wardrobeTitle => 'Gardırop';

  @override
  String get wardrobeWearing => 'Üzerinde';

  @override
  String get wardrobeOwned => 'Senin';

  @override
  String get wardrobeBuy => 'Satın al';

  @override
  String get wardrobeCancel => 'Şimdi değil';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tüy daha gerekiyor. Kazanmak için birkaç bölüm oyna!',
      one: '1 tüy daha gerekiyor. Kazanmak için birkaç bölüm oyna!',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$shape · $variant';
  }

  @override
  String get wardrobeShapeBeanie => 'Bere';

  @override
  String get wardrobeShapeFlowerCrown => 'Çiçek tacı';

  @override
  String get wardrobeShapePartyHat => 'Parti şapkası';

  @override
  String get wardrobeShapeSunHat => 'Güneş şapkası';

  @override
  String get wardrobeShapeBow => 'Fiyonk';

  @override
  String get wardrobeShapeScarf => 'Atkı';

  @override
  String get wardrobeClassicBeanie => 'Böğürtlen bere';

  @override
  String get wardrobeClassicFlowerCrown => 'Çiçek tacı';

  @override
  String get wardrobeClassicPartyHat => 'Parti şapkası';

  @override
  String get wardrobeClassicSunHat => 'Güneş şapkası';

  @override
  String get wardrobeClassicBow => 'Kurdele fiyonk';

  @override
  String get wardrobeClassicScarf => 'Örgü atkı';

  @override
  String get wardrobeColorwayMeadow => 'Çayır';

  @override
  String get wardrobeColorwayBlossom => 'Bahar';

  @override
  String get wardrobeColorwayAutumn => 'Sonbahar';

  @override
  String get wardrobeColorwayNight => 'Gece';

  @override
  String get wardrobePatternDots => 'Puantiye';

  @override
  String get wardrobePatternStripes => 'Çizgi';

  @override
  String get wardrobePatternPatchwork => 'Kırkyama';

  @override
  String get wardrobePatternPlaid => 'Ekose';

  @override
  String get wardrobePackKnits => 'Sıcacık Örgüler';

  @override
  String get wardrobePackBlooms => 'Bahar Çiçekleri';

  @override
  String get wardrobePackParty => 'Parti Zamanı';

  @override
  String get completeFullSong => 'Şarkının tamamı';

  @override
  String get pauseDeveloper => 'Geliştirici';

  @override
  String get howToSongBanner => 'Muhabbet kuşu sürüsü!';

  @override
  String get howToSongChip => 'Marimba şarkıya katıldı';

  @override
  String get soundChipDismiss => 'Kapat';

  @override
  String get wardrobeTabHead => 'Baş';

  @override
  String get wardrobeTabNeck => 'Boyun';

  @override
  String get birdbookFactRobin2 =>
      'Amerika ardıcı avlanırken başını yana eğer, böylece tek gözüyle çimenlerde kıpırdayan solucanları görebilir.';

  @override
  String get birdbookFactRobin3 =>
      'Amerika ardıcının yumurtaları öyle güzel bir gök mavisidir ki İngilizcede bu renge “robin\'s egg blue” (ardıç yumurtası mavisi) denir.';

  @override
  String get birdbookFactRobin4 =>
      'Amerika ardıçları sonbaharda ve kışın solucan yerine bol bol yemiş ve meyve yer.';

  @override
  String get birdbookFactRobin5 =>
      'Amerika ardıcı, Kuzey Amerika\'nın en büyük ardıç kuşudur.';

  @override
  String get birdbookFactRobin6 =>
      'Amerika ardıcının ötüşü İngilizcedeki “cheerily, cheer up, cheer up” (neşeyle, neşelen, neşelen) sözlerine benzetilir.';

  @override
  String get birdbookFactRobin7 =>
      'Yuvayı anne ardıç yapar. Çamuru ve otları göğsüyle bastırarak kâse biçimi verir.';

  @override
  String get birdbookFactRobin8 =>
      'Yavru Amerika ardıçları, yumurtadan çıktıktan yaklaşık iki hafta sonra yuvadan ayrılmaya hazırdır.';

  @override
  String get birdbookFactRobin9 =>
      'Bir Amerika ardıcı ailesi yılda en fazla üç kez yavru büyütebilir.';

  @override
  String get birdbookFactRobin10 =>
      'Amerika ardıçları kışın çoğunlukla büyük gruplar hâlinde uyur. Bazen binlerce kuş bir araya gelir.';

  @override
  String get birdbookFactBluebird2 =>
      'Mavi kuş, çimenlerdeki minicik bir böceği yaklaşık 18 metreden görebilir.';

  @override
  String get birdbookFactBluebird3 =>
      'Mavi kuşlar alçak bir yere tünemeyi sever, sonra böcek yakalamak için yere süzülür.';

  @override
  String get birdbookFactBluebird4 =>
      'Doğu mavi kuşları ağaç kovuklarına yuva yapar, kuş evlerine de seve seve yerleşir.';

  @override
  String get birdbookFactBluebird5 =>
      'Mavi kuş yumurtalarının çoğu soluk mavidir, ama birkaç mavi kuş beyaz yumurtlar.';

  @override
  String get birdbookFactBluebird6 =>
      'Genç mavi kuşlar bazen sonraki yavruları beslerken anne babalarına yardım eder.';

  @override
  String get birdbookFactBluebird7 =>
      'Mavi kuşlar kışın çobanpüskülü, kızılcık ve ardıç ağacı gibi bitkilerin yemişlerini yer.';

  @override
  String get birdbookFactBluebird8 =>
      'Dişi mavi kuşlar daha yumuşak bir gri mavidir. Kanatları ve kuyrukları ise daha parlak mavidir.';

  @override
  String get birdbookFactBluebird9 =>
      'İnsanların astığı kuş evleri, mavi kuşların yeniden çoğalmasına yardımcı oldu.';

  @override
  String get birdbookFactBluebird10 =>
      'Mavi kuşun şarkısı yumuşak, hafif bir şakımadır ve kolayca duyulmadan geçer.';

  @override
  String get birdbookFactFinch2 =>
      'Erkek Amerika sakaları ilkbaharda parlak sarıya, kışın yumuşak bir zeytin kahvesine döner.';

  @override
  String get birdbookFactFinch3 =>
      'Amerika sakaları gövde tüylerini yılda iki kez değiştirir: ilkbaharda ve sonbaharda.';

  @override
  String get birdbookFactFinch4 =>
      'Amerika sakaları yuva yapmak için yaz ortasını bekler. O zaman devedikenleri ve çiçekler tohumla doludur.';

  @override
  String get birdbookFactFinch5 =>
      'Amerika sakasının yuvası öyle sıkı örülür ki su bile tutabilir.';

  @override
  String get birdbookFactFinch6 =>
      'Amerika sakaları minik bir lunapark treni gibi bir yukarı bir aşağı uçar.';

  @override
  String get birdbookFactFinch7 =>
      'Amerika sakasının uçarken çıkardığı ses, İngilizcede patates cipsi demek olan “po-ta-to-chip” sözüne biraz benzer.';

  @override
  String get birdbookFactFinch8 =>
      'Amerika sakaları tam bir akrobattır, tohumlara ulaşmak için baş aşağı asılabilir.';

  @override
  String get birdbookFactFinch9 =>
      'Amerika sakası; ABD\'de Iowa, New Jersey ve Washington\'ın eyalet kuşudur.';

  @override
  String get birdbookFactFinch10 =>
      'Amerika sakaları yuvalarının içini yumuşacık devedikeni tüyleriyle döşer.';

  @override
  String get birdbookFactParakeet2 =>
      'Muhabbet kuşları, Avustralya\'dan gelen bir küçük papağan türüdür.';

  @override
  String get birdbookFactParakeet3 =>
      'Yabani muhabbet kuşları su ve tohum bulmak için kurak topraklarda uzun yollar kateder.';

  @override
  String get birdbookFactParakeet4 =>
      'Muhabbet kuşunun bazı baş tüyleri morötesi ışıkta parlar. Muhabbet kuşları bu ışığı görebilir, insanlar göremez.';

  @override
  String get birdbookFactParakeet5 =>
      'Muhabbet kuşunun gagasının üstündeki tüysüz bölge, yetişkin erkeklerde çoğunlukla mavi, dişilerde kahverengidir.';

  @override
  String get birdbookFactParakeet6 =>
      'Puck adlı bir muhabbet kuşu 1.700\'den fazla kelime öğrendi.';

  @override
  String get birdbookFactParakeet7 =>
      'Muhabbet kuşlarının iki parmağı öne, iki parmağı arkaya bakar. Dalları kavramak için birebir.';

  @override
  String get birdbookFactParakeet8 =>
      'Muhabbet kuşları tırmanırken gagalarını fazladan bir ayak gibi kullanır.';

  @override
  String get birdbookFactParakeet9 =>
      'Yabani muhabbet kuşları genellikle ağaç kovuklarına yuva yapar.';

  @override
  String get birdbookFactParakeet10 =>
      'Mavi, beyaz ve diğer renkler evcil muhabbet kuşlarında ortaya çıkmıştır. Yabani olanlar yeşil ve sarıdır.';

  @override
  String get birdbookFactCardinal2 =>
      'Kuzey kardinalleri kışın güneye uçmaz. Bütün yıl yaşadıkları yerin yakınında kalır.';

  @override
  String get birdbookFactCardinal3 =>
      'Kuzey kardinalinin kırmızısı, yediği yemiş ve tohumlardaki renkli pigmentlerden gelir.';

  @override
  String get birdbookFactCardinal4 =>
      'Erkek kardinal çoğu zaman dişiye gagadan gagaya tohum yedirir.';

  @override
  String get birdbookFactCardinal5 =>
      'Kuzey kardinali ABD\'de yedi eyaletin eyalet kuşudur. Başka hiçbir kuş bu sayıya ulaşamaz.';

  @override
  String get birdbookFactCardinal6 =>
      'Dişi kardinaller sıcak bir açık kahverengidir. Kanatlarında, kuyruklarında ve ibiklerinde kırmızı vardır.';

  @override
  String get birdbookFactCardinal7 =>
      'Kardinaller bazen camları gagalar, çünkü yansımalarını başka bir kuş sanırlar.';

  @override
  String get birdbookFactCardinal8 =>
      'Genç kardinallerin gagası koyu renklidir, büyüdükçe turuncu kırmızıya döner.';

  @override
  String get birdbookFactCardinal9 =>
      'Kardinalin kalın gagası, ayçiçeği çekirdeği kırmak için birebirdir.';

  @override
  String get birdbookFactCardinal10 =>
      'Kuzey kardinalleri yılda en fazla üç kez yavru büyütebilir.';

  @override
  String get birdbookFactOwl2 =>
      'Baykuşlar, tüylerinin yumuşak ve saçaklı kenarları sayesinde neredeyse sessizce uçar.';

  @override
  String get birdbookFactOwl3 =>
      'Peçeli baykuş, zifiri karanlıkta bir fareyi yalnızca dinleyerek bulabilir.';

  @override
  String get birdbookFactOwl4 =>
      'Bazı baykuşların bir kulağı diğerinden yukarıdadır. Bu sayede sesin tam olarak nereden geldiğini anlarlar.';

  @override
  String get birdbookFactOwl5 =>
      'Bazı baykuşların başının üstündeki “kulaklar” aslında tüydür. Gerçek kulakları yanlarda gizlidir.';

  @override
  String get birdbookFactOwl6 =>
      'Baykuşlar küçük avlarını bütün yutar, sonra kürkü ve kemikleri küçük bir topak hâlinde çıkarır.';

  @override
  String get birdbookFactOwl7 =>
      'İngilizcede baykuş topluluğuna “parliament”, yani parlamento denir.';

  @override
  String get birdbookFactOwl8 =>
      'Baykuşların gözleri yuvarlak değildir. Şekilleri daha çok bir tüpe benzer.';

  @override
  String get birdbookFactOwl9 =>
      'Elf baykuşu en küçük baykuşlardan biridir, boyu yalnızca yaklaşık 13 cm\'dir.';

  @override
  String get birdbookFactOwl10 =>
      'Baykuşlar Antarktika dışında her kıtada yaşar.';

  @override
  String get settingsContact => 'Bize yaz';

  @override
  String get contactEmailSubject => 'Featherwell geri bildirimi';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nUygulama sürümü: $version ($build)\nPlatform: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'E-posta uygulaması açılamadı. Bize yaz: $email';
  }

  @override
  String get settingsDeleteData => 'Verilerimi sil';

  @override
  String get deleteDataTitle => 'Tüm verilerin silinsin mi?';

  @override
  String get deleteDataBody =>
      'Bu işlem; bu cihazdaki bölüm ilerlemeni, tüylerini, kıyafetlerini, Kuş Defteri\'ni, Günün Şarkısı geçmişini ve ayarlarını siler. Çevrimiçi özellikler geldiğinde, anonim çevrimiçi hesabını ve onunla birlikte sunucumuzda kayıtlı her şeyi de siler. Bu işlem geri alınamaz.';

  @override
  String get deleteDataConfirm => 'Her şeyi sil';

  @override
  String get deleteDataCancel => 'Verilerim kalsın';

  @override
  String get deleteDataDone => 'Verilerin silindi.';

  @override
  String get adNoVideo => 'Şu an video yok. Birazdan tekrar dene.';

  @override
  String get hintAdTitle => 'Bugünlük ücretsiz ipuçların bitti';

  @override
  String get hintAdWatch => 'İpucu için video izle';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get doubleFeathers => 'İkiye katla';

  @override
  String get feathersDoubled => 'İkiye katlandı!';

  @override
  String get homeFeathersTitle => 'Bedava tüy';

  @override
  String homeFeathersBody(int feathers) {
    return 'Video izle, +$feathers kazan';
  }

  @override
  String homeFeathersWait(int minutes) {
    return '$minutes dk sonra yine';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return '+$feathers tüy';
  }

  @override
  String get outfitTrial => 'Bir gün dene';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Video $done / $total';
  }

  @override
  String streakSaverTitle(int days) {
    return '$days günlük serini koru';
  }

  @override
  String get streakSaverBody =>
      'Dün oynamadın. Bir video izle, serin kaldığı yerden sürsün.';

  @override
  String get streakSaverButton => 'Serimi kurtar';

  @override
  String get streakSaved => 'Serin kurtuldu!';

  @override
  String get skipLevel => 'Bu bölümü atla';

  @override
  String get levelEndAdTitle => 'Bonus tüyler';

  @override
  String levelEndAdBody(int feathers) {
    return 'Kısa bir video izle, +$feathers tüy kazan';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return '$seconds sn sonra başlıyor…';
  }

  @override
  String get levelEndAdNoThanks => 'Hayır, sağ ol';

  @override
  String get levelEndAdWatchNow => 'Şimdi izle';

  @override
  String get settingsPrivacyChoices => 'Gizlilik tercihleri';

  @override
  String get settingsPrivacyChoicesSub =>
      'Reklamların verilerini nasıl kullandığını değiştir';

  @override
  String get reminderAskTitle => 'Ara sıra hatırlatalım mı?';

  @override
  String get reminderAskBody =>
      'Yeni bir Günün Şarkısı hazır olduğunda sana haber verebiliriz. Haftada birkaç kereden fazla asla.';

  @override
  String get reminderAskYes => 'Hatırlat';

  @override
  String get reminderAskNo => 'Şimdi değil';

  @override
  String get settingsReminders => 'Hatırlatıcılar';

  @override
  String get settingsRemindersSubtitle =>
      'Günün Şarkısı ve seri hatırlatmaları';

  @override
  String get settingsRemindersBlocked =>
      'Telefonunun ayarlarından Featherwell bildirimlerini aç.';

  @override
  String get reminderDayOneTitle => 'Kuşların seni özledi';

  @override
  String get reminderDayOneBody1 => 'Dalda yeni bir sürü seni bekliyor.';

  @override
  String get reminderDayOneBody2 =>
      'Birkaç kuş sırala, şarkının büyüyüşünü dinle.';

  @override
  String get reminderDayOneBody3 =>
      'Sıradaki bölümün hazır, ne zaman istersen.';

  @override
  String get reminderComeBackTitle => 'Kuşlar seni bekliyor';

  @override
  String reminderComeBackBody1(int level) {
    return 'Bölüm $level hazır, ne zaman istersen.';
  }

  @override
  String get reminderComeBackBody2 => 'Dalda yeni bir sürü seni bekliyor.';

  @override
  String get reminderComeBackBody3 =>
      'Birkaç kuş sırala, şarkının büyüyüşünü dinle.';

  @override
  String get reminderDailyTitle => 'Günün Şarkısı hazır';

  @override
  String get reminderDailyBody1 => 'Bugünün melodisini müzik kutuna ekle.';

  @override
  String get reminderDailyBody2 =>
      'Taptaze bir bulmaca ve yeni bir ezgi seni bekliyor.';

  @override
  String get reminderDailyBody3 =>
      'Kuşlarının bugün söyleyecek yeni bir şarkısı var.';

  @override
  String reminderStreakTitle(int streak) {
    return '$streak günlük serin bu gece bitiyor';
  }

  @override
  String get reminderStreakBody1 =>
      'Sürdürmek için bugün Günün Şarkısı\'nı oyna.';

  @override
  String get reminderStreakBody2 => 'Kısacık bir şarkı serini yaşatır.';

  @override
  String storeThanks(String item) {
    return 'Teşekkürler! Artık senin: $item';
  }

  @override
  String get storePending =>
      'Satın alımın beklemede. Ödeme onaylanır onaylanmaz açılacak.';

  @override
  String get storeFailed => 'Satın alma tamamlanamadı.';

  @override
  String get storeUnavailable =>
      'Mağaza şu an kullanılamıyor. Lütfen daha sonra tekrar dene.';

  @override
  String get storeItemUnavailable =>
      'Bu ürün henüz mevcut değil. Lütfen daha sonra tekrar dene.';

  @override
  String get storeRestored => 'Satın alımların geri yüklendi.';

  @override
  String get storeNothingToRestore =>
      'Bu mağaza hesabında geri yüklenecek satın alım yok.';

  @override
  String get storeRestoreFailed => 'Mağazaya ulaşılamadı. Lütfen tekrar dene.';

  @override
  String homeBiomeUnlocks(int level) {
    return '$level. bölümde açılır';
  }

  @override
  String get accountSignInGoogle => 'Google ile giriş yap';

  @override
  String get accountSignInApple => 'Apple ile giriş yap';

  @override
  String get accountSignInGoogleSub => 'İlerlemeni güvene al, her cihazda oyna';

  @override
  String get accountSignInEmail => 'E-posta ile giriş yap';

  @override
  String accountSignedInAs(String name) {
    return '$name olarak giriş yapıldı';
  }

  @override
  String get accountSignOut => 'Çıkış yap';

  @override
  String get accountSignOutSub => 'Bu cihazdaki ilerleme kalır';

  @override
  String get accountUsername => 'Sıralamadaki adın';

  @override
  String get accountOffline => 'Çevrimiçi özellikler şu an çevrimdışı';

  @override
  String get accountSigningIn => 'Giriş yapılıyor…';

  @override
  String get accountConnecting => 'Bağlanıyor…';

  @override
  String get accountSignedIn => 'Giriş yapıldı. İlerlemen hesabına kaydedildi.';

  @override
  String get accountSignInCanceled => 'Giriş iptal edildi';

  @override
  String get accountSignInFailed => 'Giriş yapılamadı. Lütfen tekrar dene.';

  @override
  String get accountSignInOffline => 'Çevrimdışısın. Bağlanınca tekrar dene.';

  @override
  String get accountWrongCredentials => 'E-posta ve şifre eşleşmiyor.';

  @override
  String get accountSignedOut => 'Çıkış yapıldı';

  @override
  String get emailSignInTitle => 'E-posta ile giriş yap';

  @override
  String get emailSignInBody =>
      'Senin için oluşturduğumuz hesaplar içindir. Yeni oyuncular yukarıdaki giriş seçeneklerini kullanabilir.';

  @override
  String get emailLabel => 'E-posta';

  @override
  String get passwordLabel => 'Şifre';

  @override
  String get emailSignInButton => 'Giriş yap';

  @override
  String get commonCancel => 'İptal';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get usernameTitle => 'Sıralamadaki adın';

  @override
  String get usernameHint =>
      '3-20 karakter: A–Z harfleri, rakam veya _; harfle başlamalı';

  @override
  String get usernameTaken => 'Bu ad alınmış. Başka bir ad dene.';

  @override
  String get usernameInvalid => 'Bu ad olmaz. Başka bir ad dene.';

  @override
  String get usernameSaved => 'Ad kaydedildi';

  @override
  String get leaderboardTitle => 'Bugünün sıralaması';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oyuncu',
      one: '1 oyuncu',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty => 'Bugünün şarkısını ilk bitiren sen ol.';

  @override
  String get leaderboardOffline =>
      'Diğerlerinin sonuçlarını görmek için internete bağlan.';

  @override
  String get leaderboardYou => 'Sen';

  @override
  String leaderboardMoves(int moves) {
    return '$moves hamle';
  }

  @override
  String get leaderboardEditName => 'Adı değiştir';

  @override
  String get updateAvailable => 'Featherwell\'in yeni sürümü hazır.';

  @override
  String get updateRequired =>
      'Oynamaya devam etmek için lütfen Featherwell\'i güncelle.';

  @override
  String get updateButton => 'Güncelle';

  @override
  String get updateLater => 'Sonra';

  @override
  String get updateOfferTitle => 'Yeni sürüm hazır';

  @override
  String get updateOfferBody =>
      'En yeni düzeltmeler ve taptaze şarkılar için şimdi güncelle. Yalnızca bir dakikanı alır.';

  @override
  String get updateNow => 'Şimdi güncelle';

  @override
  String get settingsRate => 'Featherwell\'i değerlendir';

  @override
  String get phaseHatchling => 'Yavru Kuş';

  @override
  String get phaseFledgling => 'Acemi Kanat';

  @override
  String get phaseSongbird => 'Ötücü Kuş';

  @override
  String get phaseChorus => 'Koro';

  @override
  String get phaseFlockLeader => 'Sürü Lideri';

  @override
  String get phaseMaestro => 'Maestro';

  @override
  String get phaseTaglineHatchling => 'Sabah çayırında ilk şarkılar';

  @override
  String get phaseTaglineFledgling =>
      'Kır çiçeklerinin üstünde açılan kanatlar';

  @override
  String get phaseTaglineSongbird => 'Çiçekler arasında melodiler';

  @override
  String get phaseTaglineChorus => 'Her dal şarkıya katılıyor';

  @override
  String get phaseTaglineFlockLeader => 'Altın ormanlarda sürüye yol göster';

  @override
  String get phaseTaglineMaestro => 'Bütün orman senin şarkını çalıyor';

  @override
  String hudPhase(String phase, int number, int total) {
    return '$phase · $number/$total';
  }

  @override
  String levelCompletePhase(String phase, int number, int total) {
    return '$phase · $number / $total';
  }

  @override
  String difficultyBonus(int amount) {
    return '+$amount zorluk bonusu';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return '$phase tamam!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'Sırada: $phase · $biome';
  }

  @override
  String get phaseFinal => 'Yavru Kuş\'tan Maestro\'ya. Bütün orman senin.';

  @override
  String phaseChestFeathers(int amount) {
    return '+$amount tüy';
  }

  @override
  String phaseChestItem(String item) {
    return 'Yeni kıyafet: $item';
  }

  @override
  String get phaseContinue => 'Devam';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Aşama $number / $count';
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
    return 'Bu aşamanın sonundaki sandık: $amount tüy';
  }

  @override
  String get phaseBannerAllDone => 'Tüm aşamalar tamam';

  @override
  String phaseSignNumber(int number) {
    return 'Aşama $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'Günün Şarkısı seni bekliyor: +$amount tüy';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Yarın yine gel: serinin $day. günü';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Günün Şarkısı için $count bölüm kaldı',
      one: 'Günün Şarkısı için 1 bölüm kaldı',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$phase sandığına $count bölüm kaldı',
      one: '$phase sandığına 1 bölüm kaldı',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yeni kıyafet için $count tüy kaldı',
      one: 'Yeni kıyafet için 1 tüy kaldı',
    );
    return '$_temp0';
  }
}
