// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'बर्ड सॉर्ट पज़ल';

  @override
  String levelSongSemantics(int count, int total) {
    return 'लेवल का गाना: $total में से $count साज़ बज रहे हैं';
  }

  @override
  String flockTitle(String species) {
    return '$species का झुंड!';
  }

  @override
  String joinsTheSong(String instrument) {
    return 'गाने में $instrument भी शामिल';
  }

  @override
  String levelTitle(int number) {
    return 'लेवल $number';
  }

  @override
  String get speciesRobin => 'रॉबिन';

  @override
  String get speciesBluebird => 'ब्लूबर्ड';

  @override
  String get speciesFinch => 'फ़िंच';

  @override
  String get speciesParakeet => 'पैराकीट';

  @override
  String get speciesCardinal => 'कार्डिनल';

  @override
  String get speciesOwl => 'उल्लू';

  @override
  String get instrumentFlute => 'बाँसुरी';

  @override
  String get instrumentHarp => 'हार्प';

  @override
  String get instrumentGlockenspiel => 'ग्लॉकनस्पील';

  @override
  String get instrumentMarimba => 'मारिम्बा';

  @override
  String get instrumentStrings => 'स्ट्रिंग्स';

  @override
  String get instrumentClarinet => 'क्लैरिनेट';

  @override
  String get biomeMeadow => 'धूप वाला मैदान';

  @override
  String get biomeBlossom => 'फूलों की बगिया';

  @override
  String get biomeAutumn => 'पतझड़ का जंगल';

  @override
  String get pause => 'रोकें';

  @override
  String get restartLevel => 'लेवल फिर शुरू करें';

  @override
  String get undo => 'अनडू';

  @override
  String get hint => 'हिंट';

  @override
  String get paused => 'गेम रुका है';

  @override
  String get resume => 'जारी रखें';

  @override
  String get restart => 'फिर से शुरू';

  @override
  String get music => 'म्यूज़िक';

  @override
  String get soundEffects => 'साउंड इफ़ेक्ट';

  @override
  String get haptics => 'वाइब्रेशन';

  @override
  String get theme => 'थीम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get boldSilhouettes => 'मोटी आउटलाइन';

  @override
  String get reduceMotion => 'एनिमेशन कम करें';

  @override
  String get frameStats => 'फ़्रेम टाइमिंग ओवरले';

  @override
  String get stressTest => 'स्ट्रेस टेस्ट (40 चिड़ियाँ)';

  @override
  String levelComplete(int number) {
    return 'लेवल $number पूरा!';
  }

  @override
  String threeStarTarget(int moves) {
    return '$moves या उससे कम चालों में 3 स्टार';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves चालें',
      one: '$moves चाल',
    );
    return '$_temp0';
  }

  @override
  String get next => 'अगला';

  @override
  String get replay => 'फिर खेलें';

  @override
  String get noMovesLeft => 'कोई चाल नहीं बची';

  @override
  String get stuckBody => 'आगे का रास्ता चुनें:';

  @override
  String get undoLastMove => 'पिछली चाल अनडू करें';

  @override
  String get bestWithSound => 'साउंड के साथ ज़्यादा मज़ा';

  @override
  String starterGift(int feathers) {
    return 'शुरुआती तोहफ़ा +$feathers';
  }

  @override
  String get home => 'होम';

  @override
  String get dailySongComplete => 'डेली सॉन्ग पूरा!';

  @override
  String get dailySongTitle => 'डेली सॉन्ग';

  @override
  String get noFreeHints => 'आज के हिंट खत्म';

  @override
  String get hintOnUs => 'अभी कोई ऐड नहीं है, यह हिंट हमारी तरफ़ से';

  @override
  String get softStuckTitle => 'यहाँ से यह लेवल पूरा नहीं हो सकता';

  @override
  String get rewindLastGood => 'पिछली सही चाल पर लौटें';

  @override
  String get extraBranch => 'एक और डाल';

  @override
  String get extraBranchSub => 'छोटा-सा वीडियो देखें';

  @override
  String get keepTrying => 'कोशिश जारी रखें';

  @override
  String get introGotIt => 'समझ गए';

  @override
  String get introNew => 'इस जगह में नया';

  @override
  String get introTwigsTitle => 'पतली टहनियाँ';

  @override
  String get introTwigsBody =>
      'टहनी पर सिर्फ़ 2 या 3 चिड़ियाँ बैठ सकती हैं, इसलिए झुंड यहाँ कभी पूरा नहीं होता। चिड़ियों को थोड़ी देर बिठाने के लिए इनका इस्तेमाल करें।';

  @override
  String get introSleepyTitle => 'सोती चिड़ियाँ';

  @override
  String get introSleepyBody =>
      'सोती चिड़ियों को हिलाया नहीं जा सकता। उनके ठीक ऊपर या नीचे वाली डाल पर झुंड पूरा करें, गाना सुनकर वे जाग जाएँगी।';

  @override
  String get introEggsTitle => 'सरप्राइज़ अंडे';

  @override
  String get introEggsBody =>
      'अंडे डाल पर एक जगह घेरते हैं। अंडे के आगे बैठी चिड़ियों को हटाएँ, तो उसमें से सॉर्ट करने के लिए एक नई चिड़िया निकलेगी।';

  @override
  String get allSettings => 'सभी सेटिंग्स';

  @override
  String pausedLevel(int number, String biome) {
    return 'लेवल $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'लेवल $number खेलें';
  }

  @override
  String get homeDailySong => 'डेली सॉन्ग';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन की स्ट्रीक',
      one: '$days दिन की स्ट्रीक',
      zero: 'स्ट्रीक शुरू करें',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'लेवल 15 के बाद खुलेगा';

  @override
  String get homeBirdbook => 'बर्डबुक';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'अलमारी';

  @override
  String get homeStore => 'स्टोर';

  @override
  String get homeSettings => 'सेटिंग्स';

  @override
  String homeFeathers(String count) {
    return '$count पंख';
  }

  @override
  String get homeBack => 'वापस';

  @override
  String get homeLocked => 'लॉक लेवल';

  @override
  String homeNewBiome(String biome) {
    return 'स्वागत है! नई जगह: $biome';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars स्टार',
      one: '$stars स्टार',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsSound => 'साउंड';

  @override
  String get settingsLook => 'लुक';

  @override
  String get settingsBoldHint => 'हर चिड़िया पर गहरी आउटलाइन';

  @override
  String get settingsReduceHint => 'हिलने-डुलने की जगह हल्का फ़ेड';

  @override
  String get settingsSmoothMotion => 'स्मूद एनिमेशन';

  @override
  String get settingsSmoothMotionHint =>
      'आपकी स्क्रीन का सबसे ऊँचा रिफ़्रेश रेट इस्तेमाल होता है';

  @override
  String get settingsHelp => 'मदद';

  @override
  String get settingsHowToPlay => 'कैसे खेलें';

  @override
  String get settingsAccount => 'अकाउंट';

  @override
  String get settingsRestore => 'खरीदारी रीस्टोर करें';

  @override
  String get settingsPrivacy => 'प्राइवेसी पॉलिसी';

  @override
  String get settingsTerms => 'सेवा की शर्तें';

  @override
  String get linkOpenFailed => 'पेज नहीं खुल पाया';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (बिल्ड $build)';
  }

  @override
  String get settingsComingSoon => 'जल्द आ रहा है';

  @override
  String get storeTitle => 'स्टोर';

  @override
  String get storeOneTime => 'बस एक बार';

  @override
  String get storeRemoveAds => 'ऐड हटाएँ';

  @override
  String get storeRemoveAdsBody =>
      'लेवल के बीच आने वाले ऐड हट जाते हैं। हिंट वाले वीडियो मिलते रहेंगे, देखना आपकी मर्ज़ी।';

  @override
  String storeRemoveAdsButton(String price) {
    return 'ऐड हटाएँ · $price';
  }

  @override
  String get storeBundle => 'सपोर्टर बंडल';

  @override
  String get storeBundleBody => 'ऐड हटाएँ और तीनों आउटफ़िट पैक पाएँ।';

  @override
  String storeBestValue(String amount) {
    return 'सबसे किफ़ायती · $amount की बचत';
  }

  @override
  String get storeOutfitPacks => 'आउटफ़िट पैक';

  @override
  String get storeKnits => 'गर्म बुनाई';

  @override
  String get storeKnitsBody => 'टोपी और स्कार्फ़ के लिए बुनाई के 5 पैटर्न';

  @override
  String get storeBlooms => 'बहार के फूल';

  @override
  String get storeBloomsBody => 'फ़्लावर क्राउन और रिबन बो के लिए 5 पैटर्न';

  @override
  String get storeParty => 'पार्टी टाइम';

  @override
  String get storePartyBody => 'पार्टी हैट और सन हैट के लिए 5 पैटर्न';

  @override
  String get storeOwned => 'आपके पास है';

  @override
  String get storeRestore => 'खरीदारी रीस्टोर करें';

  @override
  String get storePrivacy => 'प्राइवेसी पॉलिसी';

  @override
  String get storeTerms => 'शर्तें';

  @override
  String get storeComingSoon => 'जल्द आ रहा है';

  @override
  String get howToTitle => 'कैसे खेलें';

  @override
  String howToStep(int step, int total) {
    return 'स्टेप $step / $total';
  }

  @override
  String get howToSortTitle => 'चिड़ियों को सॉर्ट करें';

  @override
  String get howToSortBody =>
      'पहले चिड़िया पर टैप करें, फिर डाल पर। चिड़ियाँ सिर्फ़ अपने जैसी चिड़ियों के साथ बैठती हैं।';

  @override
  String get howToSingTitle => 'भरी डाल गाती है';

  @override
  String get howToSingBody =>
      'एक जैसी चार चिड़ियाँ साथ में गाती हैं, फिर उड़ जाती हैं और डाल खाली हो जाती है।';

  @override
  String get howToSongTitle => 'हर झुंड से गाना बढ़ता है';

  @override
  String get howToSongBody =>
      'हर चिड़िया अपना अलग साज़ बजाती है। पूरी धुन सुनने के लिए लेवल पूरा करें।';

  @override
  String get howToSkip => 'छोड़ें';

  @override
  String get howToNext => 'आगे';

  @override
  String get howToGotIt => 'समझ गए';

  @override
  String get loadingText => 'झुंड इकट्ठा हो रहा है…';

  @override
  String get birdbookBack => 'वापस';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पंख',
      one: '$count पंख',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'बर्डबुक';

  @override
  String birdbookDiscovered(int found, int total) {
    return '$total में से $found मिलीं';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'जल्द आ रहा है';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'जिज्ञासु';

  @override
  String get birdbookPersonalityCalm => 'शांत';

  @override
  String get birdbookPersonalityEnergetic => 'चुस्त';

  @override
  String get birdbookPersonalityPlayful => 'चंचल';

  @override
  String get birdbookPersonalityConfident => 'कॉन्फ़िडेंट';

  @override
  String get birdbookPersonalitySleepy => 'नींद में मगन';

  @override
  String get birdbookFactTitle => 'असली चिड़िया की बात';

  @override
  String get birdbookFactRobin =>
      'सुबह होते ही सबसे पहले गाने वाली चिड़ियों में अक्सर अमेरिकन रॉबिन भी होते हैं।';

  @override
  String get birdbookFactBluebird =>
      'ब्लूबर्ड का नीला रंग किसी पिगमेंट से नहीं आता। उसके पंखों की बेहद बारीक बनावट रोशनी को बिखेरती है, वैसे ही जैसे आसमान नीला दिखता है।';

  @override
  String get birdbookFactFinch =>
      'अमेरिकन गोल्डफ़िंच लगभग सिर्फ़ बीज ही खाते हैं, जो गाने वाली चिड़ियों में भी अनोखी बात है।';

  @override
  String get birdbookFactParakeet =>
      'जंगली बजरीगर पूरे ऑस्ट्रेलिया में बड़े-बड़े झुंडों में रहते हैं और कुदरती तौर पर हरे-पीले होते हैं।';

  @override
  String get birdbookFactCardinal =>
      'नॉर्दर्न कार्डिनल में नर और मादा दोनों गाते हैं, जो उत्तरी अमेरिका की गाने वाली चिड़ियों में कम ही होता है।';

  @override
  String get birdbookFactOwl =>
      'उल्लू अपनी आँखें घुमा नहीं सकता, इसलिए वह अपना सिर घुमाता है, करीब 270 डिग्री तक।';

  @override
  String get birdbookOutfits => 'आउटफ़िट';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned / $total';
  }

  @override
  String get birdbookNoOutfit => 'अभी कुछ नहीं पहना है।';

  @override
  String get birdbookOpenWardrobe => 'अलमारी खोलें';

  @override
  String get shareButton => 'शेयर करें';

  @override
  String get shareCardFooter => 'Featherwell · बर्ड सॉर्ट पज़ल';

  @override
  String shareAppText(String link) {
    return 'Featherwell में चिड़ियाँ सॉर्ट करके गाने बनाने में बड़ा मज़ा आ रहा है। यह एक सुकून भरा बर्ड सॉर्ट पज़ल है। आप भी खेलें: $link';
  }

  @override
  String get settingsShare => 'Featherwell शेयर करें';

  @override
  String get showPassword => 'पासवर्ड दिखाएँ';

  @override
  String get hidePassword => 'पासवर्ड छिपाएँ';

  @override
  String shareBirdText(String species, String link) {
    return 'Featherwell में मेरे $species से मिलिए! $link';
  }

  @override
  String get dailyTitle => 'डेली सॉन्ग';

  @override
  String get dailyUnavailable =>
      'आज का गाना तैयार हो रहा है। थोड़ी देर में फिर देखें।';

  @override
  String get dailyPlayToday => 'आज का गाना खेलें';

  @override
  String get dailyCollectedToday => 'आज की धुन मिल चुकी है';

  @override
  String get dailyReplayBoard => 'फिर से खेलें';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count झुंड',
      one: '$count झुंड',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return '$word $instrument सॉन्ग';
  }

  @override
  String get dailyWordMorning => 'सुबह का';

  @override
  String get dailyWordMoonlit => 'चाँदनी का';

  @override
  String get dailyWordSunny => 'धूप का';

  @override
  String get dailyWordRainy => 'बारिश का';

  @override
  String get dailyWordGentle => 'सुकून का';

  @override
  String get dailyWordDewy => 'ओस का';

  @override
  String get dailyWordBreezy => 'हवाओं का';

  @override
  String get dailyWordStarlit => 'तारों का';

  @override
  String get dailyWordCozy => 'आराम का';

  @override
  String get dailyWordGolden => 'सुनहरा';

  @override
  String get dailyWordMisty => 'कोहरे का';

  @override
  String get dailyWordTwilight => 'साँझ का';

  @override
  String get dailyLockedTitle => 'डेली सॉन्ग';

  @override
  String get dailyLockedBody => 'लेवल 15 के बाद खुलेगा।';

  @override
  String get dailyStreak => 'स्ट्रीक';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'नाइट आउल स्कार्फ़ पाने के लिए $count दिन और खेलें।',
      one: 'नाइट आउल स्कार्फ़ पाने के लिए $count दिन और खेलें।',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'लगातार सात दिन! नाइट आउल स्कार्फ़ अब आपका है।';

  @override
  String get dailyCollectedTitle => 'आपकी धुनें';

  @override
  String get dailyPlayMelody => 'धुन चलाएँ';

  @override
  String get dailyStopMelody => 'धुन रोकें';

  @override
  String get dailyEmptyTitle => 'अभी कोई धुन नहीं';

  @override
  String get dailyEmptyBody =>
      'आज का डेली सॉन्ग खेलें। उसकी धुन यहाँ आ जाएगी और आप उसे कभी भी फिर सुन सकेंगे।';

  @override
  String get wardrobeTitle => 'अलमारी';

  @override
  String get wardrobeWearing => 'पहना है';

  @override
  String get wardrobeOwned => 'आपके पास है';

  @override
  String get wardrobeBuy => 'खरीदें';

  @override
  String get wardrobeCancel => 'अभी नहीं';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपको $count पंख और चाहिए। कुछ लेवल खेलकर कमाएँ!',
      one: 'आपको $count पंख और चाहिए। कुछ लेवल खेलकर कमाएँ!',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$variant $shape';
  }

  @override
  String get wardrobeShapeBeanie => 'टोपी';

  @override
  String get wardrobeShapeFlowerCrown => 'फ़्लावर क्राउन';

  @override
  String get wardrobeShapePartyHat => 'पार्टी हैट';

  @override
  String get wardrobeShapeSunHat => 'सन हैट';

  @override
  String get wardrobeShapeBow => 'रिबन बो';

  @override
  String get wardrobeShapeScarf => 'स्कार्फ़';

  @override
  String get wardrobeClassicBeanie => 'बेरी टोपी';

  @override
  String get wardrobeClassicFlowerCrown => 'फ़्लावर क्राउन';

  @override
  String get wardrobeClassicPartyHat => 'पार्टी हैट';

  @override
  String get wardrobeClassicSunHat => 'सन हैट';

  @override
  String get wardrobeClassicBow => 'रिबन बो';

  @override
  String get wardrobeClassicScarf => 'ऊनी स्कार्फ़';

  @override
  String get wardrobeColorwayMeadow => 'मैदानी';

  @override
  String get wardrobeColorwayBlossom => 'बहारी';

  @override
  String get wardrobeColorwayAutumn => 'पतझड़ी';

  @override
  String get wardrobeColorwayNight => 'नाइट';

  @override
  String get wardrobePatternDots => 'पोल्का डॉट';

  @override
  String get wardrobePatternStripes => 'धारीदार';

  @override
  String get wardrobePatternPatchwork => 'पैचवर्क';

  @override
  String get wardrobePatternPlaid => 'चेक';

  @override
  String get wardrobePackKnits => 'गर्म बुनाई';

  @override
  String get wardrobePackBlooms => 'बहार के फूल';

  @override
  String get wardrobePackParty => 'पार्टी टाइम';

  @override
  String get completeFullSong => 'पूरा गाना';

  @override
  String get pauseDeveloper => 'डेवलपर';

  @override
  String get howToSongBanner => 'पैराकीट का झुंड!';

  @override
  String get howToSongChip => 'गाने में मारिम्बा भी शामिल';

  @override
  String get soundChipDismiss => 'हटाएँ';

  @override
  String get wardrobeTabHead => 'सिर';

  @override
  String get wardrobeTabNeck => 'गला';

  @override
  String get birdbookFactRobin2 =>
      'अमेरिकन रॉबिन शिकार करते समय सिर टेढ़ा करता है, ताकि एक आँख से घास में हिलते केंचुए देख सके।';

  @override
  String get birdbookFactRobin3 =>
      'अमेरिकन रॉबिन के अंडे इतने सुंदर आसमानी होते हैं कि अंग्रेज़ी में इस रंग का नाम ही \"robin\'s egg blue\" है।';

  @override
  String get birdbookFactRobin4 =>
      'पतझड़ और सर्दियों में अमेरिकन रॉबिन केंचुओं की जगह खूब सारी बेरी और फल खाते हैं।';

  @override
  String get birdbookFactRobin5 =>
      'अमेरिकन रॉबिन उत्तरी अमेरिका का सबसे बड़ा थ्रश पक्षी है।';

  @override
  String get birdbookFactRobin6 =>
      'कहते हैं कि अमेरिकन रॉबिन का गाना अंग्रेज़ी के \"cheerily, cheer up, cheer up\" जैसा सुनाई देता है, यानी \"खुश हो जाओ\"।';

  @override
  String get birdbookFactRobin7 =>
      'घोंसला माँ रॉबिन बनाती है। वह मिट्टी और घास को अपने सीने से दबाकर कटोरी का आकार देती है।';

  @override
  String get birdbookFactRobin8 =>
      'अमेरिकन रॉबिन के बच्चे अंडे से निकलने के करीब दो हफ़्ते बाद घोंसला छोड़ने को तैयार हो जाते हैं।';

  @override
  String get birdbookFactRobin9 =>
      'अमेरिकन रॉबिन का परिवार एक साल में तीन बार तक बच्चे पाल सकता है।';

  @override
  String get birdbookFactRobin10 =>
      'सर्दियों में अमेरिकन रॉबिन अक्सर बड़े झुंडों में साथ सोते हैं, कभी-कभी हज़ारों की संख्या में।';

  @override
  String get birdbookFactBluebird2 =>
      'ब्लूबर्ड करीब 18 मीटर दूर से घास में छोटा-सा कीड़ा देख लेता है।';

  @override
  String get birdbookFactBluebird3 =>
      'ब्लूबर्ड नीची जगह पर बैठना पसंद करते हैं, फिर कीड़े पकड़ने के लिए झट से ज़मीन पर उतर आते हैं।';

  @override
  String get birdbookFactBluebird4 =>
      'ईस्टर्न ब्लूबर्ड पेड़ों के कोटर में घोंसला बनाते हैं, और लकड़ी के नेस्ट बॉक्स में भी खुशी-खुशी रहने लगते हैं।';

  @override
  String get birdbookFactBluebird5 =>
      'ब्लूबर्ड के ज़्यादातर अंडे हल्के नीले होते हैं, पर कुछ ब्लूबर्ड सफ़ेद अंडे भी देते हैं।';

  @override
  String get birdbookFactBluebird6 =>
      'छोटे ब्लूबर्ड कभी-कभी अपने बाद आए बच्चों को खिलाने में माँ-बाप की मदद करते हैं।';

  @override
  String get birdbookFactBluebird7 =>
      'सर्दियों में ब्लूबर्ड हॉली, डॉगवुड और जूनिपर जैसे पौधों की बेरी खाते हैं।';

  @override
  String get birdbookFactBluebird8 =>
      'मादा ब्लूबर्ड हल्के स्लेटी-नीले रंग की होती है, और उसके डैने और पूँछ ज़्यादा चटक नीले होते हैं।';

  @override
  String get birdbookFactBluebird9 =>
      'लोगों के लगाए नेस्ट बॉक्स की मदद से ब्लूबर्ड फिर से आम दिखने लगे।';

  @override
  String get birdbookFactBluebird10 =>
      'ब्लूबर्ड का गाना इतना धीमा और कोमल होता है कि अक्सर ध्यान ही नहीं जाता।';

  @override
  String get birdbookFactFinch2 =>
      'नर अमेरिकन गोल्डफ़िंच बसंत में चटक पीला और सर्दियों में हल्का जैतूनी-भूरा हो जाता है।';

  @override
  String get birdbookFactFinch3 =>
      'अमेरिकन गोल्डफ़िंच साल में दो बार अपने शरीर के पंख बदलते हैं, बसंत में और पतझड़ में।';

  @override
  String get birdbookFactFinch4 =>
      'अमेरिकन गोल्डफ़िंच घोंसला बनाने के लिए आधी गर्मी बीतने का इंतज़ार करते हैं, जब थिसल (एक काँटेदार पौधा) और फूल बीजों से भरे होते हैं।';

  @override
  String get birdbookFactFinch5 =>
      'अमेरिकन गोल्डफ़िंच का घोंसला इतना कसकर बुना होता है कि उसमें पानी भी ठहर सकता है।';

  @override
  String get birdbookFactFinch6 =>
      'गोल्डफ़िंच ऊपर-नीचे उछलते हुए उड़ते हैं, जैसे कोई छोटा रोलर कोस्टर।';

  @override
  String get birdbookFactFinch7 =>
      'उड़ते समय अमेरिकन गोल्डफ़िंच की आवाज़ कुछ-कुछ अंग्रेज़ी के \"po-ta-to-chip\" (पो-टे-टो-चिप) जैसी लगती है।';

  @override
  String get birdbookFactFinch8 =>
      'गोल्डफ़िंच कमाल के कलाबाज़ हैं, बीज तक पहुँचने के लिए उल्टे भी लटक जाते हैं।';

  @override
  String get birdbookFactFinch9 =>
      'अमेरिकन गोल्डफ़िंच अमेरिका के आयोवा, न्यू जर्सी और वॉशिंगटन राज्यों का राज्य पक्षी है।';

  @override
  String get birdbookFactFinch10 =>
      'गोल्डफ़िंच घोंसले को अंदर से नर्म बनाने के लिए थिसल पौधे के मुलायम रोएँ बिछाते हैं।';

  @override
  String get birdbookFactParakeet2 =>
      'बजरीगर, यानी बजी, ऑस्ट्रेलिया का एक छोटा तोता है।';

  @override
  String get birdbookFactParakeet3 =>
      'जंगली बजरीगर पानी और बीजों की तलाश में सूखे इलाकों में लंबी दूरी तय करते हैं।';

  @override
  String get birdbookFactParakeet4 =>
      'बजरीगर के सिर के कुछ पंख अल्ट्रावॉयलेट रोशनी में चमकते हैं। यह रोशनी बजरीगर देख सकते हैं, इंसान नहीं।';

  @override
  String get birdbookFactParakeet5 =>
      'बजरीगर की चोंच के ऊपर की खाली जगह अक्सर बड़े नर में नीली और मादा में भूरी होती है।';

  @override
  String get birdbookFactParakeet6 =>
      'पक नाम के एक बजरीगर ने 1,700 से ज़्यादा शब्द सीखे थे।';

  @override
  String get birdbookFactParakeet7 =>
      'बजरीगर के पंजे में दो उँगलियाँ आगे और दो पीछे होती हैं, डाल पकड़ने के लिए एकदम सही।';

  @override
  String get birdbookFactParakeet8 =>
      'चढ़ते समय बजरीगर अपनी चोंच को एक और पैर की तरह इस्तेमाल करते हैं।';

  @override
  String get birdbookFactParakeet9 =>
      'जंगली बजरीगर आमतौर पर पेड़ों के कोटर में घोंसला बनाते हैं।';

  @override
  String get birdbookFactParakeet10 =>
      'नीले, सफ़ेद और बाकी रंगों के बजरीगर पालतू बजरीगरों से आए हैं। जंगली बजरीगर हरे-पीले होते हैं।';

  @override
  String get birdbookFactCardinal2 =>
      'नॉर्दर्न कार्डिनल सर्दियों में दक्षिण की ओर नहीं उड़ते। वे पूरे साल अपने घर के आसपास ही रहते हैं।';

  @override
  String get birdbookFactCardinal3 =>
      'नॉर्दर्न कार्डिनल का लाल रंग उन बेरी और बीजों के रंगीन पिगमेंट से आता है जो वह खाता है।';

  @override
  String get birdbookFactCardinal4 =>
      'नर कार्डिनल अक्सर मादा को चोंच से चोंच मिलाकर बीज खिलाता है।';

  @override
  String get birdbookFactCardinal5 =>
      'नॉर्दर्न कार्डिनल अमेरिका के सात राज्यों का राज्य पक्षी है, किसी भी और पक्षी से ज़्यादा।';

  @override
  String get birdbookFactCardinal6 =>
      'मादा नॉर्दर्न कार्डिनल हल्के भूरे रंग की होती है, और उसके डैनों, पूँछ और कलगी पर लाल रंग होता है।';

  @override
  String get birdbookFactCardinal7 =>
      'कार्डिनल कभी-कभी खिड़कियों पर चोंच मारते हैं, क्योंकि उन्हें अपनी परछाईं कोई दूसरी चिड़िया लगती है।';

  @override
  String get birdbookFactCardinal8 =>
      'छोटे नॉर्दर्न कार्डिनल की चोंच गहरे रंग की होती है, जो बड़े होने पर नारंगी-लाल हो जाती है।';

  @override
  String get birdbookFactCardinal9 =>
      'कार्डिनल की मोटी चोंच सूरजमुखी के बीज तोड़ने के लिए बढ़िया होती है।';

  @override
  String get birdbookFactCardinal10 =>
      'नॉर्दर्न कार्डिनल एक साल में तीन बार तक बच्चे पाल सकते हैं।';

  @override
  String get birdbookFactOwl2 =>
      'उल्लू के पंखों के नर्म, झालरदार किनारों की वजह से वह लगभग बिना आवाज़ के उड़ता है।';

  @override
  String get birdbookFactOwl3 =>
      'बार्न उल्लू घुप अँधेरे में भी सिर्फ़ सुनकर चूहा ढूँढ सकता है।';

  @override
  String get birdbookFactOwl4 =>
      'कुछ उल्लुओं का एक कान दूसरे से ऊपर होता है। इससे उन्हें ठीक-ठीक पता चलता है कि आवाज़ कहाँ से आई।';

  @override
  String get birdbookFactOwl5 =>
      'कुछ उल्लुओं के सिर पर जो \"कान\" दिखते हैं, वे बस पंख हैं। असली कान सिर के दोनों तरफ़ छिपे होते हैं।';

  @override
  String get birdbookFactOwl6 =>
      'उल्लू छोटे शिकार को पूरा निगल जाते हैं, फिर बाल और हड्डियाँ एक छोटी गोली बनाकर उगल देते हैं।';

  @override
  String get birdbookFactOwl7 =>
      'अंग्रेज़ी में उल्लुओं के झुंड को \"parliament\" कहते हैं, यानी संसद।';

  @override
  String get birdbookFactOwl8 =>
      'उल्लू की आँखें गेंद जैसी गोल नहीं होतीं। उनका आकार ट्यूब जैसा होता है।';

  @override
  String get birdbookFactOwl9 =>
      'एल्फ़ उल्लू दुनिया के सबसे छोटे उल्लुओं में से एक है, बस करीब 13 सेंटीमीटर लंबा।';

  @override
  String get birdbookFactOwl10 =>
      'उल्लू अंटार्कटिका को छोड़कर हर महाद्वीप पर रहते हैं।';

  @override
  String get settingsContact => 'हमसे संपर्क करें';

  @override
  String get contactEmailSubject => 'Featherwell फ़ीडबैक';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nऐप वर्शन: $version ($build)\nप्लैटफ़ॉर्म: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'मेल ऐप नहीं खुल पाया। हमें यहाँ लिखें: $email';
  }

  @override
  String get settingsDeleteData => 'मेरा डेटा मिटाएँ';

  @override
  String get deleteDataTitle => 'आपका सारा डेटा मिटा दें?';

  @override
  String get deleteDataBody =>
      'इससे इस डिवाइस पर मौजूद आपकी लेवल की प्रोग्रेस, पंख, आउटफ़िट, बर्डबुक, डेली सॉन्ग की हिस्ट्री और सेटिंग्स मिट जाएँगी। ऑनलाइन फ़ीचर आने के बाद, इससे आपका गुमनाम ऑनलाइन अकाउंट और उसके साथ हमारे सर्वर पर सेव की गई हर चीज़ भी मिट जाएगी। इसे वापस नहीं लाया जा सकता।';

  @override
  String get deleteDataConfirm => 'सब कुछ मिटाएँ';

  @override
  String get deleteDataCancel => 'मेरा डेटा रहने दें';

  @override
  String get deleteDataDone => 'आपका डेटा मिटा दिया गया।';

  @override
  String get adNoVideo =>
      'अभी कोई वीडियो नहीं है। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get hintAdTitle => 'आज के फ़्री हिंट खत्म';

  @override
  String get hintAdWatch => 'हिंट के लिए वीडियो देखें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get doubleFeathers => 'डबल करें';

  @override
  String get feathersDoubled => 'डबल हो गए!';

  @override
  String get homeFeathersTitle => 'फ़्री पंख';

  @override
  String homeFeathersBody(int feathers) {
    return 'वीडियो देखें, +$feathers पाएँ';
  }

  @override
  String homeFeathersWait(int minutes) {
    return '$minutes मिनट में फिर';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return '+$feathers पंख';
  }

  @override
  String get outfitTrial => 'एक दिन पहनकर देखें';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'वीडियो $done / $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'अपनी $days दिन की स्ट्रीक बचाएँ';
  }

  @override
  String get streakSaverBody =>
      'कल का दिन छूट गया। एक वीडियो देखें और आपकी स्ट्रीक जारी रहेगी।';

  @override
  String get streakSaverButton => 'स्ट्रीक बचाएँ';

  @override
  String get streakSaved => 'स्ट्रीक बच गई!';

  @override
  String get skipLevel => 'यह लेवल छोड़ें';

  @override
  String get levelEndAdTitle => 'बोनस पंख';

  @override
  String levelEndAdBody(int feathers) {
    return 'छोटा-सा वीडियो देखें और +$feathers पंख पाएँ';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return '$seconds में शुरू…';
  }

  @override
  String get levelEndAdNoThanks => 'नहीं, शुक्रिया';

  @override
  String get levelEndAdWatchNow => 'अभी देखें';

  @override
  String get settingsPrivacyChoices => 'प्राइवेसी के विकल्प';

  @override
  String get settingsPrivacyChoicesSub =>
      'बदलें कि ऐड आपका डेटा कैसे इस्तेमाल करते हैं';

  @override
  String get reminderAskTitle => 'हल्के से याद दिला दें?';

  @override
  String get reminderAskBody =>
      'नया डेली सॉन्ग तैयार होने पर हम आपको बता सकते हैं। हफ़्ते में बस कुछ ही बार, उससे ज़्यादा कभी नहीं।';

  @override
  String get reminderAskYes => 'याद दिलाएँ';

  @override
  String get reminderAskNo => 'अभी नहीं';

  @override
  String get settingsReminders => 'रिमाइंडर';

  @override
  String get settingsRemindersSubtitle => 'डेली सॉन्ग और स्ट्रीक के रिमाइंडर';

  @override
  String get settingsRemindersBlocked =>
      'अपने फ़ोन की सेटिंग्स में Featherwell के नोटिफ़िकेशन चालू करें।';

  @override
  String get reminderDayOneTitle => 'चिड़ियाँ आपको याद कर रही हैं';

  @override
  String get reminderDayOneBody1 =>
      'डाल पर एक नया झुंड आपका इंतज़ार कर रहा है।';

  @override
  String get reminderDayOneBody2 =>
      'कुछ चिड़ियाँ सॉर्ट करें और गाने को बढ़ते सुनें।';

  @override
  String get reminderDayOneBody3 => 'अगला लेवल तैयार है, जब आपका मन हो।';

  @override
  String get reminderComeBackTitle => 'चिड़ियाँ इंतज़ार कर रही हैं';

  @override
  String reminderComeBackBody1(int level) {
    return 'लेवल $level तैयार है, जब आपका मन हो।';
  }

  @override
  String get reminderComeBackBody2 =>
      'डाल पर एक नया झुंड आपका इंतज़ार कर रहा है।';

  @override
  String get reminderComeBackBody3 =>
      'कुछ चिड़ियाँ सॉर्ट करें और गाने को बढ़ते सुनें।';

  @override
  String get reminderDailyTitle => 'आज का डेली सॉन्ग तैयार है';

  @override
  String get reminderDailyBody1 => 'अपने म्यूज़िक बॉक्स के लिए आज की धुन पाएँ।';

  @override
  String get reminderDailyBody2 =>
      'एक नया पज़ल और नई धुन आपका इंतज़ार कर रहे हैं।';

  @override
  String get reminderDailyBody3 =>
      'आज आपकी चिड़ियों के पास गाने को एक नया गाना है।';

  @override
  String reminderStreakTitle(int streak) {
    return 'आपकी $streak दिन की स्ट्रीक आज रात टूट जाएगी';
  }

  @override
  String get reminderStreakBody1 =>
      'इसे जारी रखने के लिए आज का डेली सॉन्ग खेलें।';

  @override
  String get reminderStreakBody2 =>
      'बस एक छोटा-सा गाना और आपकी स्ट्रीक बच जाएगी।';

  @override
  String storeThanks(String item) {
    return 'शुक्रिया! अब यह आपके पास है: $item';
  }

  @override
  String get storePending =>
      'आपकी खरीदारी अभी पेंडिंग है। पेमेंट पूरा होते ही यह अनलॉक हो जाएगी।';

  @override
  String get storeFailed => 'खरीदारी पूरी नहीं हो पाई।';

  @override
  String get storeUnavailable =>
      'स्टोर अभी उपलब्ध नहीं है। थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get storeItemUnavailable =>
      'यह आइटम अभी उपलब्ध नहीं है। थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get storeRestored => 'आपकी खरीदारी रीस्टोर हो गई।';

  @override
  String get storeNothingToRestore =>
      'इस स्टोर अकाउंट में रीस्टोर करने के लिए कोई खरीदारी नहीं है।';

  @override
  String get storeRestoreFailed =>
      'स्टोर से कनेक्ट नहीं हो पाया। फिर से कोशिश करें।';

  @override
  String homeBiomeUnlocks(int level) {
    return 'लेवल $level पर खुलेगा';
  }

  @override
  String get accountSignInGoogle => 'Google से साइन इन करें';

  @override
  String get accountSignInApple => 'Apple से साइन इन करें';

  @override
  String get accountSignInGoogleSub =>
      'अपनी प्रोग्रेस सुरक्षित रखें और किसी भी डिवाइस पर खेलें';

  @override
  String get accountSignInEmail => 'ईमेल से साइन इन करें';

  @override
  String accountSignedInAs(String name) {
    return 'साइन इन: $name';
  }

  @override
  String get accountSignOut => 'साइन आउट करें';

  @override
  String get accountSignOutSub => 'इस डिवाइस की प्रोग्रेस बनी रहेगी';

  @override
  String get accountUsername => 'लीडरबोर्ड का नाम';

  @override
  String get accountOffline => 'ऑनलाइन फ़ीचर अभी ऑफ़लाइन हैं';

  @override
  String get accountSigningIn => 'साइन इन हो रहा है…';

  @override
  String get accountConnecting => 'कनेक्ट हो रहा है…';

  @override
  String get accountSignedIn =>
      'साइन इन हो गया। आपकी प्रोग्रेस आपके अकाउंट में सेव है।';

  @override
  String get accountSignInCanceled => 'साइन इन कैंसल हुआ';

  @override
  String get accountSignInFailed => 'साइन इन नहीं हो पाया। फिर से कोशिश करें।';

  @override
  String get accountSignInOffline =>
      'आप ऑफ़लाइन हैं। इंटरनेट से कनेक्ट होने पर फिर कोशिश करें।';

  @override
  String get accountWrongCredentials => 'यह ईमेल और पासवर्ड मेल नहीं खाते।';

  @override
  String get accountSignedOut => 'साइन आउट हो गया';

  @override
  String get emailSignInTitle => 'ईमेल से साइन इन करें';

  @override
  String get emailSignInBody =>
      'यह उन अकाउंट के लिए है जो हमने आपके लिए बनाए हैं। नए खिलाड़ी ऊपर दिए गए साइन इन विकल्प इस्तेमाल कर सकते हैं।';

  @override
  String get emailLabel => 'ईमेल';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get emailSignInButton => 'साइन इन करें';

  @override
  String get commonCancel => 'कैंसल करें';

  @override
  String get commonSave => 'सेव करें';

  @override
  String get usernameTitle => 'लीडरबोर्ड पर आपका नाम';

  @override
  String get usernameHint =>
      '3 से 20 अंग्रेज़ी अक्षर, अंक या _, शुरुआत अक्षर से';

  @override
  String get usernameTaken => 'यह नाम लिया जा चुका है। कोई दूसरा आज़माएँ।';

  @override
  String get usernameInvalid => 'यह नाम नहीं चलेगा। कोई दूसरा आज़माएँ।';

  @override
  String get usernameSaved => 'नाम सेव हो गया';

  @override
  String get leaderboardTitle => 'आज का लीडरबोर्ड';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खिलाड़ी',
      one: '$count खिलाड़ी',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty => 'आज का गाना सबसे पहले आप पूरा करें।';

  @override
  String get leaderboardOffline =>
      'बाकी खिलाड़ियों ने कैसा खेला, यह देखने के लिए इंटरनेट से कनेक्ट करें।';

  @override
  String get leaderboardYou => 'आप';

  @override
  String leaderboardMoves(int moves) {
    return 'चालें: $moves';
  }

  @override
  String get leaderboardEditName => 'नाम बदलें';

  @override
  String get updateAvailable => 'Featherwell का नया वर्शन तैयार है।';

  @override
  String get updateRequired =>
      'खेलते रहने के लिए कृपया Featherwell को अपडेट करें।';

  @override
  String get updateButton => 'अपडेट करें';

  @override
  String get updateLater => 'बाद में';

  @override
  String get updateOfferTitle => 'नया वर्शन तैयार है';

  @override
  String get updateOfferBody =>
      'नए सुधार और नए गाने पाने के लिए अभी अपडेट करें। बस थोड़ा-सा समय लगेगा।';

  @override
  String get updateNow => 'अभी अपडेट करें';

  @override
  String get settingsRate => 'Featherwell को रेट करें';

  @override
  String get phaseHatchling => 'नन्हा पंछी';

  @override
  String get phaseFledgling => 'नई उड़ान';

  @override
  String get phaseSongbird => 'सुरीला पंछी';

  @override
  String get phaseChorus => 'कोरस';

  @override
  String get phaseFlockLeader => 'झुंड लीडर';

  @override
  String get phaseMaestro => 'उस्ताद';

  @override
  String get phaseTaglineHatchling => 'सुबह के मैदान में पहले गाने';

  @override
  String get phaseTaglineFledgling => 'जंगली फूलों के ऊपर खुले पंख';

  @override
  String get phaseTaglineSongbird => 'खिले फूलों के बीच मीठी धुनें';

  @override
  String get phaseTaglineChorus => 'हर डाल सुर में सुर मिलाए';

  @override
  String get phaseTaglineFlockLeader =>
      'सुनहरे जंगल में झुंड को राह दिखाते हुए';

  @override
  String get phaseTaglineMaestro => 'पूरा जंगल आपका गाना बजाए';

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
    return '+$amount मुश्किल लेवल का बोनस';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return 'पड़ाव पूरा: $phase!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'आगे: $phase · $biome';
  }

  @override
  String get phaseFinal => 'नन्हे पंछी से उस्ताद तक। अब पूरा जंगल आपका है।';

  @override
  String phaseChestFeathers(int amount) {
    return '+$amount पंख';
  }

  @override
  String phaseChestItem(String item) {
    return 'नया आउटफ़िट: $item';
  }

  @override
  String get phaseContinue => 'आगे बढ़ें';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'पड़ाव $number / $count';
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
    return 'इस पड़ाव के आखिर में पिटारा: $amount पंख';
  }

  @override
  String get phaseBannerAllDone => 'सारे पड़ाव पूरे';

  @override
  String phaseSignNumber(int number) {
    return 'पड़ाव $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'आज का डेली सॉन्ग इंतज़ार में है: +$amount पंख';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'कल फिर आएँ, स्ट्रीक का दिन $day पूरा करें';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लेवल और, फिर डेली सॉन्ग खुलेगा',
      one: '$count लेवल और, फिर डेली सॉन्ग खुलेगा',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$phase: पिटारे तक $count लेवल और',
      one: '$phase: पिटारे तक $count लेवल और',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'नए आउटफ़िट के लिए $count पंख और',
      one: 'नए आउटफ़िट के लिए $count पंख और',
    );
    return '$_temp0';
  }
}
