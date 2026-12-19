// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Puzzle de tri d\'oiseaux';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Chanson du niveau, instruments en jeu : $count sur $total';
  }

  @override
  String flockTitle(String species) {
    return 'Volée $species !';
  }

  @override
  String joinsTheSong(String instrument) {
    return 'La chanson grandit : $instrument';
  }

  @override
  String levelTitle(int number) {
    return 'Niveau $number';
  }

  @override
  String get speciesRobin => 'Merle';

  @override
  String get speciesBluebird => 'Merlebleu';

  @override
  String get speciesFinch => 'Chardonneret';

  @override
  String get speciesParakeet => 'Perruche';

  @override
  String get speciesCardinal => 'Cardinal';

  @override
  String get speciesOwl => 'Hibou';

  @override
  String get instrumentFlute => 'Flûte';

  @override
  String get instrumentHarp => 'Harpe';

  @override
  String get instrumentGlockenspiel => 'Glockenspiel';

  @override
  String get instrumentMarimba => 'Marimba';

  @override
  String get instrumentStrings => 'Cordes';

  @override
  String get instrumentClarinet => 'Clarinette';

  @override
  String get biomeMeadow => 'Pré ensoleillé';

  @override
  String get biomeBlossom => 'Bosquet en fleurs';

  @override
  String get biomeAutumn => 'Bois d\'automne';

  @override
  String get pause => 'Pause';

  @override
  String get restartLevel => 'Recommencer le niveau';

  @override
  String get undo => 'Annuler';

  @override
  String get hint => 'Indice';

  @override
  String get paused => 'En pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get restart => 'Refaire';

  @override
  String get music => 'Musique';

  @override
  String get soundEffects => 'Effets';

  @override
  String get haptics => 'Vibrations';

  @override
  String get theme => 'Thème';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get boldSilhouettes => 'Silhouettes marquées';

  @override
  String get reduceMotion => 'Réduire les animations';

  @override
  String get frameStats => 'Afficher le temps par image';

  @override
  String get stressTest => 'Test de charge (40 oiseaux)';

  @override
  String levelComplete(int number) {
    return 'Niveau $number terminé !';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 étoiles en $moves coups ou moins';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves coups',
      one: '$moves coup',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Suivant';

  @override
  String get replay => 'Rejouer';

  @override
  String get noMovesLeft => 'Plus aucun coup possible';

  @override
  String get stuckBody => 'Choisis une issue :';

  @override
  String get undoLastMove => 'Annuler le dernier coup';

  @override
  String get bestWithSound => 'Encore mieux avec le son';

  @override
  String starterGift(int feathers) {
    return 'Cadeau de bienvenue +$feathers';
  }

  @override
  String get home => 'Accueil';

  @override
  String get dailySongComplete => 'Chanson du jour terminée !';

  @override
  String get dailySongTitle => 'Chanson du jour';

  @override
  String get noFreeHints => 'Plus d\'indices pour aujourd\'hui';

  @override
  String get hintOnUs => 'Pas de pub pour l\'instant, celui-ci est offert';

  @override
  String get softStuckTitle => 'Impossible de finir à partir d\'ici';

  @override
  String get rewindLastGood => 'Revenir à ton dernier bon coup';

  @override
  String get extraBranch => 'Branche en plus';

  @override
  String get extraBranchSub => 'Regarde une courte vidéo';

  @override
  String get keepTrying => 'Continuer à essayer';

  @override
  String get introGotIt => 'Compris';

  @override
  String get introNew => 'Nouveau dans ce lieu';

  @override
  String get introTwigsTitle => 'Fines brindilles';

  @override
  String get introTwigsBody =>
      'Une brindille ne porte que 2 ou 3 oiseaux : impossible d\'y compléter une volée. Sers-t\'en pour les faire patienter.';

  @override
  String get introSleepyTitle => 'Oiseaux endormis';

  @override
  String get introSleepyBody =>
      'Un oiseau endormi ne peut pas être déplacé. Complète une volée sur la branche juste au-dessus ou en dessous, et la chanson le réveillera.';

  @override
  String get introEggsTitle => 'Œufs surprises';

  @override
  String get introEggsBody =>
      'Un œuf occupe une place sur la branche. Déplace les oiseaux devant lui et il éclot : un nouvel oiseau à trier !';

  @override
  String get allSettings => 'Tous les réglages';

  @override
  String pausedLevel(int number, String biome) {
    return 'Niveau $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Jouer au niveau $number';
  }

  @override
  String get homeDailySong => 'Chanson du jour';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Série de $days jours',
      one: 'Série de $days jour',
      zero: 'Lance une série',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'Après le niveau 15';

  @override
  String get homeBirdbook => 'Carnet ailé';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Garde-robe';

  @override
  String get homeStore => 'Boutique';

  @override
  String get homeSettings => 'Réglages';

  @override
  String homeFeathers(String count) {
    return 'Plumes : $count';
  }

  @override
  String get homeBack => 'Retour';

  @override
  String get homeLocked => 'Niveau verrouillé';

  @override
  String homeNewBiome(String biome) {
    return 'Et voici : $biome !';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars étoiles',
      one: '$stars étoile',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSound => 'Son';

  @override
  String get settingsLook => 'Affichage';

  @override
  String get settingsBoldHint => 'Des contours plus foncés sur chaque oiseau';

  @override
  String get settingsReduceHint => 'Des fondus à la place des mouvements';

  @override
  String get settingsSmoothMotion => 'Animations fluides';

  @override
  String get settingsSmoothMotionHint =>
      'Utilise la fréquence maximale de ton écran';

  @override
  String get settingsHelp => 'Aide';

  @override
  String get settingsHowToPlay => 'Comment jouer';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsRestore => 'Restaurer les achats';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get linkOpenFailed => 'Impossible d\'ouvrir la page';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (build $build)';
  }

  @override
  String get settingsComingSoon => 'Bientôt disponible';

  @override
  String get storeTitle => 'Boutique';

  @override
  String get storeOneTime => 'Achat unique';

  @override
  String get storeRemoveAds => 'Retirer les pubs';

  @override
  String get storeRemoveAdsBody =>
      'Retire les pubs entre les niveaux. Les vidéos facultatives pour les indices restent disponibles.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Retirer les pubs · $price';
  }

  @override
  String get storeBundle => 'Pack Soutien';

  @override
  String get storeBundleBody =>
      'Retirer les pubs, plus les trois packs de tenues.';

  @override
  String storeBestValue(String amount) {
    return 'Meilleure offre · économise $amount';
  }

  @override
  String get storeOutfitPacks => 'Packs de tenues';

  @override
  String get storeKnits => 'Tricots douillets';

  @override
  String get storeKnitsBody => '5 motifs tricotés pour bonnets et écharpes';

  @override
  String get storeBlooms => 'Fleurs de printemps';

  @override
  String get storeBloomsBody => '5 motifs pour couronnes de fleurs et nœuds';

  @override
  String get storeParty => 'C\'est la fête';

  @override
  String get storePartyBody => '5 motifs pour chapeaux de fête et de soleil';

  @override
  String get storeOwned => 'À toi';

  @override
  String get storeRestore => 'Restaurer les achats';

  @override
  String get storePrivacy => 'Politique de confidentialité';

  @override
  String get storeTerms => 'Conditions';

  @override
  String get storeComingSoon => 'Bientôt disponible';

  @override
  String get howToTitle => 'Comment jouer';

  @override
  String howToStep(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get howToSortTitle => 'Trie les oiseaux';

  @override
  String get howToSortBody =>
      'Touche un oiseau, puis une branche. Les oiseaux ne se posent qu\'à côté des leurs.';

  @override
  String get howToSingTitle => 'Une branche pleine chante';

  @override
  String get howToSingBody =>
      'Quatre oiseaux pareils chantent ensemble, puis s\'envolent et libèrent la branche.';

  @override
  String get howToSongTitle => 'Chaque volée enrichit la chanson';

  @override
  String get howToSongBody =>
      'Chaque oiseau joue de son instrument. Termine un niveau pour entendre tout le morceau.';

  @override
  String get howToSkip => 'Passer';

  @override
  String get howToNext => 'Suivant';

  @override
  String get howToGotIt => 'Compris';

  @override
  String get loadingText => 'La volée se rassemble…';

  @override
  String get birdbookBack => 'Retour';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plumes',
      one: '$count plume',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Carnet ailé';

  @override
  String birdbookDiscovered(int found, int total) {
    return 'Découverts : $found sur $total';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'Bientôt disponible';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Curieux';

  @override
  String get birdbookPersonalityCalm => 'Calme';

  @override
  String get birdbookPersonalityEnergetic => 'Énergique';

  @override
  String get birdbookPersonalityPlayful => 'Espiègle';

  @override
  String get birdbookPersonalityConfident => 'Sûr de lui';

  @override
  String get birdbookPersonalitySleepy => 'Somnolent';

  @override
  String get birdbookFactTitle => 'Le savais-tu ?';

  @override
  String get birdbookFactRobin =>
      'Le merle d\'Amérique est souvent l\'un des premiers oiseaux à chanter à l\'aube.';

  @override
  String get birdbookFactBluebird =>
      'Le bleu du merlebleu n\'est pas un pigment. De minuscules structures dans ses plumes diffusent la lumière, un peu comme le ciel qui nous paraît bleu.';

  @override
  String get birdbookFactFinch =>
      'Le chardonneret jaune ne mange presque que des graines, ce qui est rare même chez les oiseaux chanteurs.';

  @override
  String get birdbookFactParakeet =>
      'Les perruches ondulées sauvages vivent en grandes volées à travers l\'Australie. Leurs couleurs naturelles sont le vert et le jaune.';

  @override
  String get birdbookFactCardinal =>
      'Chez le cardinal rouge, le mâle et la femelle chantent tous les deux, ce qui est rare chez les oiseaux chanteurs d\'Amérique du Nord.';

  @override
  String get birdbookFactOwl =>
      'Le hibou ne peut pas bouger les yeux dans leurs orbites. Il tourne donc la tête, jusqu\'à environ 270 degrés.';

  @override
  String get birdbookOutfits => 'Tenues';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned sur $total';
  }

  @override
  String get birdbookNoOutfit => 'Aucune tenue pour l\'instant.';

  @override
  String get birdbookOpenWardrobe => 'Ouvrir la garde-robe';

  @override
  String get shareButton => 'Partager';

  @override
  String get shareCardFooter => 'Featherwell · Puzzle de tri d\'oiseaux';

  @override
  String shareAppText(String link) {
    return 'Je trie des oiseaux et je compose des chansons dans Featherwell, un puzzle de tri tout en douceur. Viens jouer : $link';
  }

  @override
  String get settingsShare => 'Partager Featherwell';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String shareBirdText(String species, String link) {
    return 'Je te présente mon oiseau dans Featherwell : $species ! $link';
  }

  @override
  String get dailyTitle => 'Chanson du jour';

  @override
  String get dailyUnavailable =>
      'La chanson du jour se prépare. Reviens bientôt.';

  @override
  String get dailyPlayToday => 'Jouer la chanson du jour';

  @override
  String get dailyCollectedToday => 'La mélodie du jour est dans ta collection';

  @override
  String get dailyReplayBoard => 'Rejouer la partie';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volées',
      one: '$count volée',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return 'Chanson $word · $instrument';
  }

  @override
  String get dailyWordMorning => 'du matin';

  @override
  String get dailyWordMoonlit => 'au clair de lune';

  @override
  String get dailyWordSunny => 'du soleil';

  @override
  String get dailyWordRainy => 'de la pluie';

  @override
  String get dailyWordGentle => 'douce';

  @override
  String get dailyWordDewy => 'de la rosée';

  @override
  String get dailyWordBreezy => 'de la brise';

  @override
  String get dailyWordStarlit => 'des étoiles';

  @override
  String get dailyWordCozy => 'douillette';

  @override
  String get dailyWordGolden => 'dorée';

  @override
  String get dailyWordMisty => 'de la brume';

  @override
  String get dailyWordTwilight => 'du crépuscule';

  @override
  String get dailyLockedTitle => 'Chanson du jour';

  @override
  String get dailyLockedBody => 'À débloquer après le niveau 15.';

  @override
  String get dailyStreak => 'Série';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Joue encore $count jours pour débloquer l\'écharpe Oiseau de nuit.',
      one: 'Joue encore $count jour pour débloquer l\'écharpe Oiseau de nuit.',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'Sept jours d\'affilée ! L\'écharpe Oiseau de nuit est à toi.';

  @override
  String get dailyCollectedTitle => 'Mélodies collectées';

  @override
  String get dailyPlayMelody => 'Écouter la mélodie';

  @override
  String get dailyStopMelody => 'Arrêter la mélodie';

  @override
  String get dailyEmptyTitle => 'Pas encore de mélodie';

  @override
  String get dailyEmptyBody =>
      'Joue la Chanson du jour : sa mélodie se posera ici, à réécouter quand tu veux.';

  @override
  String get wardrobeTitle => 'Garde-robe';

  @override
  String get wardrobeWearing => 'Équipé';

  @override
  String get wardrobeOwned => 'À toi';

  @override
  String get wardrobeBuy => 'Acheter';

  @override
  String get wardrobeCancel => 'Plus tard';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Il te manque $count plumes. Joue quelques niveaux pour les gagner !',
      one: 'Il te manque $count plume. Joue quelques niveaux pour la gagner !',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$shape $variant';
  }

  @override
  String get wardrobeShapeBeanie => 'Bonnet';

  @override
  String get wardrobeShapeFlowerCrown => 'Couronne de fleurs';

  @override
  String get wardrobeShapePartyHat => 'Chapeau de fête';

  @override
  String get wardrobeShapeSunHat => 'Chapeau de soleil';

  @override
  String get wardrobeShapeBow => 'Nœud';

  @override
  String get wardrobeShapeScarf => 'Écharpe';

  @override
  String get wardrobeClassicBeanie => 'Bonnet fruits rouges';

  @override
  String get wardrobeClassicFlowerCrown => 'Couronne de fleurs';

  @override
  String get wardrobeClassicPartyHat => 'Chapeau de fête';

  @override
  String get wardrobeClassicSunHat => 'Chapeau de soleil';

  @override
  String get wardrobeClassicBow => 'Nœud en ruban';

  @override
  String get wardrobeClassicScarf => 'Écharpe en tricot';

  @override
  String get wardrobeColorwayMeadow => 'prairie';

  @override
  String get wardrobeColorwayBlossom => 'pétale';

  @override
  String get wardrobeColorwayAutumn => 'automne';

  @override
  String get wardrobeColorwayNight => 'nuit';

  @override
  String get wardrobePatternDots => 'à pois';

  @override
  String get wardrobePatternStripes => 'à rayures';

  @override
  String get wardrobePatternPatchwork => 'patchwork';

  @override
  String get wardrobePatternPlaid => 'à carreaux';

  @override
  String get wardrobePackKnits => 'Tricots douillets';

  @override
  String get wardrobePackBlooms => 'Fleurs de printemps';

  @override
  String get wardrobePackParty => 'C\'est la fête';

  @override
  String get completeFullSong => 'La chanson entière';

  @override
  String get pauseDeveloper => 'Développeur';

  @override
  String get howToSongBanner => 'Volée Perruche !';

  @override
  String get howToSongChip => 'La chanson grandit : Marimba';

  @override
  String get soundChipDismiss => 'Fermer';

  @override
  String get wardrobeTabHead => 'Tête';

  @override
  String get wardrobeTabNeck => 'Cou';

  @override
  String get birdbookFactRobin2 =>
      'Quand il chasse, le merle d\'Amérique penche la tête pour repérer d\'un œil les vers qui bougent dans l\'herbe.';

  @override
  String get birdbookFactRobin3 =>
      'Les œufs du merle d\'Amérique sont d\'un si joli bleu ciel qu\'en anglais, une couleur porte leur nom : « robin\'s egg blue ».';

  @override
  String get birdbookFactRobin4 =>
      'En automne et en hiver, le merle d\'Amérique mange beaucoup de baies et de fruits à la place des vers.';

  @override
  String get birdbookFactRobin5 =>
      'Le merle d\'Amérique est le plus grand membre de la famille des grives en Amérique du Nord.';

  @override
  String get birdbookFactRobin6 =>
      'Pour les anglophones, le chant du merle d\'Amérique ressemble à « cheerily, cheer up, cheer up », comme un appel à la bonne humeur.';

  @override
  String get birdbookFactRobin7 =>
      'Chez le merle d\'Amérique, c\'est la mère qui construit le nid : avec sa poitrine, elle façonne la boue et l\'herbe en forme de coupe.';

  @override
  String get birdbookFactRobin8 =>
      'Les petits du merle d\'Amérique sont prêts à quitter le nid environ deux semaines après l\'éclosion.';

  @override
  String get birdbookFactRobin9 =>
      'Une famille de merles d\'Amérique peut élever jusqu\'à trois nichées par an.';

  @override
  String get birdbookFactRobin10 =>
      'En hiver, les merles d\'Amérique dorment souvent en grands groupes, parfois par milliers.';

  @override
  String get birdbookFactBluebird2 =>
      'Un merlebleu peut repérer un minuscule insecte dans l\'herbe à environ 18 mètres.';

  @override
  String get birdbookFactBluebird3 =>
      'Le merlebleu aime se percher assez bas, puis se laisser tomber au sol pour attraper des insectes.';

  @override
  String get birdbookFactBluebird4 =>
      'Le merlebleu de l\'Est niche dans les trous des arbres, et s\'installe aussi volontiers dans un nichoir.';

  @override
  String get birdbookFactBluebird5 =>
      'La plupart des œufs de merlebleu sont bleu pâle, mais quelques femelles pondent des œufs blancs.';

  @override
  String get birdbookFactBluebird6 =>
      'Les jeunes merlebleus aident parfois leurs parents à nourrir la nichée suivante.';

  @override
  String get birdbookFactBluebird7 =>
      'En hiver, le merlebleu mange des baies, comme celles du houx, du cornouiller et du genévrier.';

  @override
  String get birdbookFactBluebird8 =>
      'La femelle du merlebleu est d\'un gris-bleu plus doux, avec les ailes et la queue d\'un bleu plus vif.';

  @override
  String get birdbookFactBluebird9 =>
      'Les nichoirs installés par les humains ont aidé les merlebleus à redevenir nombreux.';

  @override
  String get birdbookFactBluebird10 =>
      'Le chant du merlebleu est un gazouillis doux et léger, qu\'on peut facilement manquer.';

  @override
  String get birdbookFactFinch2 =>
      'Le mâle du chardonneret jaune devient jaune vif au printemps et d\'un doux brun olive en hiver.';

  @override
  String get birdbookFactFinch3 =>
      'Le chardonneret jaune change les plumes de son corps deux fois par an, au printemps et en automne.';

  @override
  String get birdbookFactFinch4 =>
      'Le chardonneret jaune attend le milieu de l\'été pour nicher, quand les chardons et les fleurs sont pleins de graines.';

  @override
  String get birdbookFactFinch5 =>
      'Le nid du chardonneret jaune est tissé si serré qu\'il peut retenir l\'eau.';

  @override
  String get birdbookFactFinch6 =>
      'Le chardonneret jaune vole en montant et en descendant, comme sur de petites montagnes russes.';

  @override
  String get birdbookFactFinch7 =>
      'En vol, le cri du chardonneret jaune rappelle un peu les mots anglais « po-ta-to-chip ».';

  @override
  String get birdbookFactFinch8 =>
      'Le chardonneret jaune est un acrobate : il peut se suspendre la tête en bas pour atteindre des graines.';

  @override
  String get birdbookFactFinch9 =>
      'Le chardonneret jaune est l\'oiseau emblème de trois États américains : l\'Iowa, le New Jersey et Washington.';

  @override
  String get birdbookFactFinch10 =>
      'Le chardonneret jaune garnit son nid de duvet de chardon pour le rendre bien douillet.';

  @override
  String get birdbookFactParakeet2 =>
      'La perruche ondulée est un petit perroquet venu d\'Australie.';

  @override
  String get birdbookFactParakeet3 =>
      'Les perruches ondulées sauvages parcourent de longues distances en terres arides pour trouver de l\'eau et des graines.';

  @override
  String get birdbookFactParakeet4 =>
      'Certaines plumes de la tête des perruches ondulées brillent sous la lumière ultraviolette, qu\'elles voient, mais pas nous.';

  @override
  String get birdbookFactParakeet5 =>
      'La zone sans plumes au-dessus du bec d\'une perruche ondulée adulte est souvent bleue chez le mâle et brune chez la femelle.';

  @override
  String get birdbookFactParakeet6 =>
      'Une perruche ondulée nommée Puck a appris plus de 1 700 mots.';

  @override
  String get birdbookFactParakeet7 =>
      'La perruche ondulée a deux doigts vers l\'avant et deux vers l\'arrière : parfait pour s\'agripper aux branches.';

  @override
  String get birdbookFactParakeet8 =>
      'La perruche ondulée se sert de son bec comme d\'une patte de plus pour grimper.';

  @override
  String get birdbookFactParakeet9 =>
      'À l\'état sauvage, la perruche ondulée niche généralement dans les trous des arbres.';

  @override
  String get birdbookFactParakeet10 =>
      'Le bleu, le blanc et d\'autres couleurs sont apparus chez les perruches ondulées domestiques. Les sauvages sont vertes et jaunes.';

  @override
  String get birdbookFactCardinal2 =>
      'Le cardinal rouge ne part pas vers le sud en hiver. Il reste près de chez lui toute l\'année.';

  @override
  String get birdbookFactCardinal3 =>
      'Le rouge du cardinal vient des pigments colorés des baies et des graines qu\'il mange.';

  @override
  String get birdbookFactCardinal4 =>
      'Le cardinal mâle offre souvent une graine à la femelle, bec à bec.';

  @override
  String get birdbookFactCardinal5 =>
      'Le cardinal rouge est l\'oiseau emblème de sept États américains, plus que tout autre oiseau.';

  @override
  String get birdbookFactCardinal6 =>
      'La femelle du cardinal rouge est d\'un beige chaud, avec du rouge sur les ailes, la queue et la huppe.';

  @override
  String get birdbookFactCardinal7 =>
      'Le cardinal donne parfois des coups de bec aux fenêtres, car il prend son reflet pour un autre oiseau.';

  @override
  String get birdbookFactCardinal8 =>
      'Les jeunes cardinaux ont le bec sombre. Il devient rouge orangé quand ils grandissent.';

  @override
  String get birdbookFactCardinal9 =>
      'Le bec épais du cardinal est idéal pour ouvrir les graines de tournesol.';

  @override
  String get birdbookFactCardinal10 =>
      'Les cardinaux peuvent élever jusqu\'à trois nichées par an.';

  @override
  String get birdbookFactOwl2 =>
      'Grâce aux bords doux et frangés de ses plumes, le hibou vole presque sans bruit.';

  @override
  String get birdbookFactOwl3 =>
      'La chouette effraie peut trouver une souris dans le noir complet, rien qu\'à l\'oreille.';

  @override
  String get birdbookFactOwl4 =>
      'Certains hiboux et chouettes ont une oreille plus haute que l\'autre, ce qui les aide à savoir exactement d\'où vient un son.';

  @override
  String get birdbookFactOwl5 =>
      'Les « oreilles » sur la tête de certains hiboux ne sont que des plumes. Leurs vraies oreilles sont cachées sur les côtés.';

  @override
  String get birdbookFactOwl6 =>
      'Le hibou avale les petites proies entières, puis recrache les poils et les os en une petite pelote.';

  @override
  String get birdbookFactOwl7 =>
      'En anglais, un groupe de hiboux s\'appelle « a parliament », un parlement.';

  @override
  String get birdbookFactOwl8 =>
      'Les yeux du hibou ne sont pas des boules rondes. Leur forme ressemble plutôt à un tube.';

  @override
  String get birdbookFactOwl9 =>
      'La chevêchette des saguaros est l\'une des plus petites chouettes du monde : environ 13 cm de haut.';

  @override
  String get birdbookFactOwl10 =>
      'Les hiboux et les chouettes vivent sur tous les continents, sauf l\'Antarctique.';

  @override
  String get settingsContact => 'Nous écrire';

  @override
  String get contactEmailSubject => 'Mon avis sur Featherwell';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nVersion de l\'app : $version ($build)\nPlateforme : $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'Impossible d\'ouvrir une app de messagerie. Écris-nous à $email';
  }

  @override
  String get settingsDeleteData => 'Supprimer mes données';

  @override
  String get deleteDataTitle => 'Supprimer toutes tes données ?';

  @override
  String get deleteDataBody =>
      'Cela efface ta progression dans les niveaux, tes plumes, tes tenues, ton Carnet ailé, ton historique de la Chanson du jour et tes réglages sur cet appareil. Quand les fonctions en ligne arriveront, cela supprimera aussi ton compte en ligne anonyme et tout ce qui est enregistré avec lui sur notre serveur. Cette action est irréversible.';

  @override
  String get deleteDataConfirm => 'Tout supprimer';

  @override
  String get deleteDataCancel => 'Garder mes données';

  @override
  String get deleteDataDone => 'Tes données ont été supprimées.';

  @override
  String get adNoVideo =>
      'Pas de vidéo pour l\'instant. Réessaie dans un moment.';

  @override
  String get hintAdTitle => 'Plus d\'indices gratuits pour aujourd\'hui';

  @override
  String get hintAdWatch => 'Regarder une vidéo pour un indice';

  @override
  String get notNow => 'Plus tard';

  @override
  String get doubleFeathers => 'Les doubler';

  @override
  String get feathersDoubled => 'Doublées !';

  @override
  String get homeFeathersTitle => 'Plumes gratuites';

  @override
  String homeFeathersBody(int feathers) {
    return 'Regarde une vidéo : +$feathers';
  }

  @override
  String homeFeathersWait(int minutes) {
    return 'Dans $minutes min';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return '+$feathers plumes';
  }

  @override
  String get outfitTrial => 'Essayer pour un jour';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Vidéo $done sur $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'Garde ta série ($days j)';
  }

  @override
  String get streakSaverBody =>
      'Tu as manqué la journée d\'hier. Regarde une vidéo et ta série continue.';

  @override
  String get streakSaverButton => 'Sauver ma série';

  @override
  String get streakSaved => 'Série sauvée !';

  @override
  String get skipLevel => 'Passer ce niveau';

  @override
  String get levelEndAdTitle => 'Plumes bonus';

  @override
  String levelEndAdBody(int feathers) {
    return 'Regarde une courte vidéo pour +$feathers plumes';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return 'Début dans $seconds…';
  }

  @override
  String get levelEndAdNoThanks => 'Non merci';

  @override
  String get levelEndAdWatchNow => 'Regarder';

  @override
  String get settingsPrivacyChoices => 'Choix de confidentialité';

  @override
  String get settingsPrivacyChoicesSub =>
      'Change la façon dont les pubs utilisent tes données';

  @override
  String get reminderAskTitle => 'Envie d\'un petit rappel ?';

  @override
  String get reminderAskBody =>
      'On peut te prévenir quand une nouvelle Chanson du jour est prête. Jamais plus de quelques fois par semaine.';

  @override
  String get reminderAskYes => 'Me le rappeler';

  @override
  String get reminderAskNo => 'Plus tard';

  @override
  String get settingsReminders => 'Rappels';

  @override
  String get settingsRemindersSubtitle => 'Pour la Chanson du jour et ta série';

  @override
  String get settingsRemindersBlocked =>
      'Active les notifications de Featherwell dans les réglages de ton téléphone.';

  @override
  String get reminderDayOneTitle => 'Tu manques à tes oiseaux';

  @override
  String get reminderDayOneBody1 =>
      'Une nouvelle volée t\'attend sur la branche.';

  @override
  String get reminderDayOneBody2 =>
      'Trie quelques oiseaux et écoute la chanson grandir.';

  @override
  String get reminderDayOneBody3 =>
      'Ton prochain niveau t\'attend, quand tu veux.';

  @override
  String get reminderComeBackTitle => 'Les oiseaux t\'attendent';

  @override
  String reminderComeBackBody1(int level) {
    return 'Le niveau $level t\'attend, quand tu veux.';
  }

  @override
  String get reminderComeBackBody2 =>
      'Une nouvelle volée t\'attend sur la branche.';

  @override
  String get reminderComeBackBody3 =>
      'Trie quelques oiseaux et écoute la chanson grandir.';

  @override
  String get reminderDailyTitle => 'La Chanson du jour est prête';

  @override
  String get reminderDailyBody1 =>
      'Ajoute la mélodie du jour à ta boîte à musique.';

  @override
  String get reminderDailyBody2 =>
      'Un nouveau puzzle et un nouvel air t\'attendent.';

  @override
  String get reminderDailyBody3 =>
      'Tes oiseaux ont une nouvelle chanson à chanter aujourd\'hui.';

  @override
  String reminderStreakTitle(int streak) {
    return 'Ta série de $streak jours se termine ce soir';
  }

  @override
  String get reminderStreakBody1 =>
      'Joue la Chanson du jour pour la continuer.';

  @override
  String get reminderStreakBody2 =>
      'Une petite chanson suffit pour garder ta série.';

  @override
  String storeThanks(String item) {
    return 'Merci ! C\'est à toi : $item.';
  }

  @override
  String get storePending =>
      'Ton achat est en attente. Il sera débloqué dès que le paiement sera validé.';

  @override
  String get storeFailed => 'L\'achat n\'a pas abouti.';

  @override
  String get storeUnavailable =>
      'La boutique n\'est pas disponible pour l\'instant. Réessaie plus tard.';

  @override
  String get storeItemUnavailable =>
      'Cet article n\'est pas encore disponible. Réessaie plus tard.';

  @override
  String get storeRestored => 'Tes achats sont restaurés.';

  @override
  String get storeNothingToRestore =>
      'Aucun achat à restaurer pour ce compte de la boutique.';

  @override
  String get storeRestoreFailed =>
      'Impossible de joindre la boutique. Réessaie.';

  @override
  String homeBiomeUnlocks(int level) {
    return 'À débloquer au niveau $level';
  }

  @override
  String get accountSignInGoogle => 'Se connecter avec Google';

  @override
  String get accountSignInApple => 'Se connecter avec Apple';

  @override
  String get accountSignInGoogleSub =>
      'Protège ta progression et joue sur tous tes appareils';

  @override
  String get accountSignInEmail => 'Se connecter par e-mail';

  @override
  String accountSignedInAs(String name) {
    return 'Compte connecté : $name';
  }

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get accountSignOutSub => 'Ta progression reste sur cet appareil';

  @override
  String get accountUsername => 'Nom au classement';

  @override
  String get accountOffline =>
      'Les fonctions en ligne sont indisponibles pour l\'instant';

  @override
  String get accountSigningIn => 'Connexion à ton compte…';

  @override
  String get accountConnecting => 'Connexion…';

  @override
  String get accountSignedIn =>
      'Connexion réussie. Ta progression est enregistrée sur ton compte.';

  @override
  String get accountSignInCanceled => 'Connexion annulée';

  @override
  String get accountSignInFailed => 'Connexion impossible. Réessaie.';

  @override
  String get accountSignInOffline =>
      'Tu es hors ligne. Réessaie une fois la connexion rétablie.';

  @override
  String get accountWrongCredentials =>
      'Cet e-mail et ce mot de passe ne correspondent pas.';

  @override
  String get accountSignedOut => 'Compte déconnecté';

  @override
  String get emailSignInTitle => 'Se connecter par e-mail';

  @override
  String get emailSignInBody =>
      'Pour les comptes que nous avons créés pour toi. Si tu débutes, utilise les options de connexion ci-dessus.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get emailSignInButton => 'Se connecter';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get usernameTitle => 'Ton nom au classement';

  @override
  String get usernameHint =>
      '3 à 20 lettres sans accent, chiffres ou _, en commençant par une lettre';

  @override
  String get usernameTaken => 'Ce nom est déjà pris. Essaies-en un autre.';

  @override
  String get usernameInvalid => 'Ce nom ne convient pas. Essaies-en un autre.';

  @override
  String get usernameSaved => 'Nom enregistré';

  @override
  String get leaderboardTitle => 'Classement du jour';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '$count participant',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty =>
      'Personne n\'a encore fini la chanson du jour. Ouvre le bal !';

  @override
  String get leaderboardOffline =>
      'Connecte-toi à Internet pour voir les résultats des autres.';

  @override
  String get leaderboardYou => 'Toi';

  @override
  String leaderboardMoves(int moves) {
    return '$moves coups';
  }

  @override
  String get leaderboardEditName => 'Changer de nom';

  @override
  String get updateAvailable =>
      'Une nouvelle version de Featherwell est prête.';

  @override
  String get updateRequired =>
      'Mets Featherwell à jour pour continuer à jouer.';

  @override
  String get updateButton => 'Mettre à jour';

  @override
  String get updateLater => 'Plus tard';

  @override
  String get updateOfferTitle => 'Une nouvelle version est prête';

  @override
  String get updateOfferBody =>
      'Mets le jeu à jour pour profiter des dernières corrections et de nouvelles chansons. Ça ne prend qu\'un instant.';

  @override
  String get updateNow => 'Mettre à jour';

  @override
  String get settingsRate => 'Noter Featherwell';

  @override
  String get phaseHatchling => 'Oisillon';

  @override
  String get phaseFledgling => 'Premier envol';

  @override
  String get phaseSongbird => 'Oiseau chanteur';

  @override
  String get phaseChorus => 'Chorale';

  @override
  String get phaseFlockLeader => 'Guide de volée';

  @override
  String get phaseMaestro => 'Maestro';

  @override
  String get phaseTaglineHatchling => 'Premières chansons dans le pré du matin';

  @override
  String get phaseTaglineFledgling =>
      'Les ailes s\'ouvrent sur les fleurs sauvages';

  @override
  String get phaseTaglineSongbird => 'Des mélodies parmi les fleurs';

  @override
  String get phaseTaglineChorus => 'Chaque branche se joint au chant';

  @override
  String get phaseTaglineFlockLeader =>
      'Guider la volée à travers les bois dorés';

  @override
  String get phaseTaglineMaestro => 'Toute la forêt joue ta chanson';

  @override
  String hudPhase(String phase, int number, int total) {
    return '$phase · $number/$total';
  }

  @override
  String levelCompletePhase(String phase, int number, int total) {
    return '$phase · $number sur $total';
  }

  @override
  String difficultyBonus(int amount) {
    return '+$amount bonus de difficulté';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return '$phase : phase terminée !';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'À suivre : $phase · $biome';
  }

  @override
  String get phaseFinal => 'D\'Oisillon à Maestro. Toute la forêt est à toi.';

  @override
  String phaseChestFeathers(int amount) {
    return '+$amount plumes';
  }

  @override
  String phaseChestItem(String item) {
    return 'Nouvelle tenue : $item';
  }

  @override
  String get phaseContinue => 'Continuer';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Phase $number sur $count';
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
    return 'Coffre à la fin de cette phase : $amount plumes';
  }

  @override
  String get phaseBannerAllDone => 'Toutes les phases terminées';

  @override
  String phaseSignNumber(int number) {
    return 'Phase $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'La Chanson du jour t\'attend : +$amount plumes';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Reviens demain pour le jour $day de ta série';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count niveaux pour débloquer la Chanson du jour',
      one: 'Encore $count niveau pour débloquer la Chanson du jour',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count niveaux avant le coffre $phase',
      one: 'Encore $count niveau avant le coffre $phase',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count plumes pour une nouvelle tenue',
      one: 'Encore $count plume pour une nouvelle tenue',
    );
    return '$_temp0';
  }
}
