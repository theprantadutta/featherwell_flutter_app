// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Puzzle de organizar aves';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Canção do nível: $count de $total instrumentos tocando';
  }

  @override
  String flockTitle(String species) {
    return '$species em bando!';
  }

  @override
  String joinsTheSong(String instrument) {
    return 'Novo na canção: $instrument';
  }

  @override
  String levelTitle(int number) {
    return 'Nível $number';
  }

  @override
  String get speciesRobin => 'Sabiá';

  @override
  String get speciesBluebird => 'Pássaro-azul';

  @override
  String get speciesFinch => 'Pintassilgo';

  @override
  String get speciesParakeet => 'Periquito';

  @override
  String get speciesCardinal => 'Cardeal';

  @override
  String get speciesOwl => 'Coruja';

  @override
  String get instrumentFlute => 'Flauta';

  @override
  String get instrumentHarp => 'Harpa';

  @override
  String get instrumentGlockenspiel => 'Glockenspiel';

  @override
  String get instrumentMarimba => 'Marimba';

  @override
  String get instrumentStrings => 'Cordas';

  @override
  String get instrumentClarinet => 'Clarinete';

  @override
  String get biomeMeadow => 'Campina ensolarada';

  @override
  String get biomeBlossom => 'Bosque florido';

  @override
  String get biomeAutumn => 'Floresta de outono';

  @override
  String get pause => 'Pausar';

  @override
  String get restartLevel => 'Reiniciar nível';

  @override
  String get undo => 'Desfazer';

  @override
  String get hint => 'Dica';

  @override
  String get paused => 'Em pausa';

  @override
  String get resume => 'Continuar';

  @override
  String get restart => 'Reiniciar';

  @override
  String get music => 'Música';

  @override
  String get soundEffects => 'Efeitos';

  @override
  String get haptics => 'Vibração';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get boldSilhouettes => 'Silhuetas marcadas';

  @override
  String get reduceMotion => 'Reduzir movimento';

  @override
  String get frameStats => 'Mostrar tempo dos quadros';

  @override
  String get stressTest => 'Teste de carga (40 aves)';

  @override
  String levelComplete(int number) {
    return 'Nível $number concluído!';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 estrelas com até $moves movimentos';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves movimentos',
      one: '$moves movimento',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Próximo';

  @override
  String get replay => 'Repetir';

  @override
  String get noMovesLeft => 'Sem movimentos';

  @override
  String get stuckBody => 'Escolha uma saída:';

  @override
  String get undoLastMove => 'Desfazer último movimento';

  @override
  String get bestWithSound => 'Melhor com som';

  @override
  String starterGift(int feathers) {
    return 'Presente inicial +$feathers';
  }

  @override
  String get home => 'Início';

  @override
  String get dailySongComplete => 'Canção do dia concluída!';

  @override
  String get dailySongTitle => 'Canção do dia';

  @override
  String get noFreeHints => 'Sem mais dicas por hoje';

  @override
  String get hintOnUs => 'Sem anúncios agora: esta dica é por nossa conta';

  @override
  String get softStuckTitle => 'Daqui não dá mais para concluir o tabuleiro';

  @override
  String get rewindLastGood => 'Voltar à sua última boa jogada';

  @override
  String get extraBranch => 'Galho extra';

  @override
  String get extraBranchSub => 'Assista a um vídeo curto';

  @override
  String get keepTrying => 'Continuar tentando';

  @override
  String get introGotIt => 'Entendi';

  @override
  String get introNew => 'Novo neste lugar';

  @override
  String get introTwigsTitle => 'Galhinhos finos';

  @override
  String get introTwigsBody =>
      'Nos galhinhos só cabem 2 ou 3 aves, então um bando nunca se completa ali. Use-os para deixar aves por um tempo.';

  @override
  String get introSleepyTitle => 'Aves dorminhocas';

  @override
  String get introSleepyBody =>
      'Aves dorminhocas não podem ser movidas. Complete um bando no galho logo acima ou abaixo delas e a canção as acorda.';

  @override
  String get introEggsTitle => 'Ovos-surpresa';

  @override
  String get introEggsBody =>
      'Os ovos ocupam um lugar no galho. Mova as aves que estão na frente de um ovo e dele nasce uma nova ave para organizar.';

  @override
  String get allSettings => 'Todos os ajustes';

  @override
  String pausedLevel(int number, String biome) {
    return 'Nível $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Jogar nível $number';
  }

  @override
  String get homeDailySong => 'Canção do dia';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Sequência de $days dias',
      one: 'Sequência de $days dia',
      zero: 'Comece uma sequência',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'Abre após o nível 15';

  @override
  String get homeBirdbook => 'Álbum de aves';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Armário';

  @override
  String get homeStore => 'Loja';

  @override
  String get homeSettings => 'Ajustes';

  @override
  String homeFeathers(String count) {
    return '$count penas';
  }

  @override
  String get homeBack => 'Voltar';

  @override
  String get homeLocked => 'Nível bloqueado';

  @override
  String homeNewBiome(String biome) {
    return 'Olá, $biome!';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars estrelas',
      one: '$stars estrela',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSound => 'Som';

  @override
  String get settingsLook => 'Aparência';

  @override
  String get settingsBoldHint => 'Contornos mais escuros em todas as aves';

  @override
  String get settingsReduceHint => 'Transições suaves em vez de movimento';

  @override
  String get settingsSmoothMotion => 'Movimento fluido';

  @override
  String get settingsSmoothMotionHint =>
      'Usa a maior taxa de atualização da sua tela';

  @override
  String get settingsHelp => 'Ajuda';

  @override
  String get settingsHowToPlay => 'Como jogar';

  @override
  String get settingsAccount => 'Conta';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String get settingsPrivacy => 'Política de privacidade';

  @override
  String get settingsTerms => 'Termos de serviço';

  @override
  String get linkOpenFailed => 'Não foi possível abrir a página';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (compilação $build)';
  }

  @override
  String get settingsComingSoon => 'Em breve';

  @override
  String get storeTitle => 'Loja';

  @override
  String get storeOneTime => 'Pagamento único';

  @override
  String get storeRemoveAds => 'Remover anúncios';

  @override
  String get storeRemoveAdsBody =>
      'Remove os anúncios entre os níveis. Os vídeos opcionais para ganhar dicas continuam disponíveis.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Remover anúncios · $price';
  }

  @override
  String get storeBundle => 'Pacote de apoio';

  @override
  String get storeBundleBody => 'Remover anúncios e os três pacotes de looks.';

  @override
  String storeBestValue(String amount) {
    return 'Melhor oferta · economize $amount';
  }

  @override
  String get storeOutfitPacks => 'Pacotes de looks';

  @override
  String get storeKnits => 'Tricôs quentinhos';

  @override
  String get storeKnitsBody => '5 estampas de tricô para gorros e cachecóis';

  @override
  String get storeBlooms => 'Flores da primavera';

  @override
  String get storeBloomsBody => '5 estampas para coroas de flores e laços';

  @override
  String get storeParty => 'Hora da festa';

  @override
  String get storePartyBody =>
      '5 estampas para chapéus de festa e chapéus de sol';

  @override
  String get storeOwned => 'Já é seu';

  @override
  String get storeRestore => 'Restaurar compras';

  @override
  String get storePrivacy => 'Política de privacidade';

  @override
  String get storeTerms => 'Termos';

  @override
  String get storeComingSoon => 'Em breve';

  @override
  String get howToTitle => 'Como jogar';

  @override
  String howToStep(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get howToSortTitle => 'Organize as aves';

  @override
  String get howToSortBody =>
      'Toque em uma ave e depois em um galho. Cada ave só pousa ao lado das da mesma espécie.';

  @override
  String get howToSingTitle => 'Galho cheio canta';

  @override
  String get howToSingBody =>
      'Quatro da mesma espécie cantam juntas, saem voando e liberam o galho.';

  @override
  String get howToSongTitle => 'Cada bando enriquece a canção';

  @override
  String get howToSongBody =>
      'Cada ave toca seu próprio instrumento. Conclua um nível para ouvir a melodia inteira.';

  @override
  String get howToSkip => 'Pular';

  @override
  String get howToNext => 'Avançar';

  @override
  String get howToGotIt => 'Entendi';

  @override
  String get loadingText => 'Reunindo o bando…';

  @override
  String get birdbookBack => 'Voltar';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count penas',
      one: '$count pena',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Álbum de aves';

  @override
  String birdbookDiscovered(int found, int total) {
    return '$found de $total descobertas';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'Em breve';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Curioso';

  @override
  String get birdbookPersonalityCalm => 'Calmo';

  @override
  String get birdbookPersonalityEnergetic => 'Cheio de energia';

  @override
  String get birdbookPersonalityPlayful => 'Brincalhão';

  @override
  String get birdbookPersonalityConfident => 'Confiante';

  @override
  String get birdbookPersonalitySleepy => 'Dorminhoca';

  @override
  String get birdbookFactTitle => 'Fato real';

  @override
  String get birdbookFactRobin =>
      'O sabiá-americano costuma ser uma das primeiras aves a cantar ao amanhecer.';

  @override
  String get birdbookFactBluebird =>
      'O azul do pássaro-azul não é um pigmento. Estruturas minúsculas nas penas espalham a luz, do mesmo jeito que o céu parece azul.';

  @override
  String get birdbookFactFinch =>
      'O pintassilgo-americano come quase só sementes, o que é incomum até entre as aves canoras.';

  @override
  String get birdbookFactParakeet =>
      'Os periquitos-australianos selvagens vivem em grandes bandos pela Austrália e são naturalmente verdes e amarelos.';

  @override
  String get birdbookFactCardinal =>
      'Tanto o macho quanto a fêmea do cardeal-do-norte cantam, algo raro entre as aves canoras da América do Norte.';

  @override
  String get birdbookFactOwl =>
      'A coruja não consegue mover os olhos nas órbitas, então vira a cabeça, até cerca de 270 graus.';

  @override
  String get birdbookOutfits => 'Looks';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned de $total';
  }

  @override
  String get birdbookNoOutfit => 'Ainda sem nenhum look.';

  @override
  String get birdbookOpenWardrobe => 'Abrir armário';

  @override
  String get shareButton => 'Compartilhar';

  @override
  String get shareCardFooter => 'Featherwell · Puzzle de organizar aves';

  @override
  String shareAppText(String link) {
    return 'Estou organizando aves e criando canções no Featherwell, um puzzle tranquilo de organizar aves. Venha jogar: $link';
  }

  @override
  String get settingsShare => 'Compartilhar Featherwell';

  @override
  String get showPassword => 'Mostrar senha';

  @override
  String get hidePassword => 'Ocultar senha';

  @override
  String shareBirdText(String species, String link) {
    return 'Olha quem canta comigo no Featherwell: $species! $link';
  }

  @override
  String get dailyTitle => 'Canção do dia';

  @override
  String get dailyUnavailable =>
      'A canção de hoje está sendo preparada. Volte daqui a pouco.';

  @override
  String get dailyPlayToday => 'Jogar a canção de hoje';

  @override
  String get dailyCollectedToday => 'A melodia de hoje já é sua';

  @override
  String get dailyReplayBoard => 'Repetir tabuleiro';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bandos',
      one: '$count bando',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return '$instrument $word';
  }

  @override
  String get dailyWordMorning => 'da manhã';

  @override
  String get dailyWordMoonlit => 'ao luar';

  @override
  String get dailyWordSunny => 'ao sol';

  @override
  String get dailyWordRainy => 'de chuva';

  @override
  String get dailyWordGentle => 'da calmaria';

  @override
  String get dailyWordDewy => 'do orvalho';

  @override
  String get dailyWordBreezy => 'da brisa';

  @override
  String get dailyWordStarlit => 'sob as estrelas';

  @override
  String get dailyWordCozy => 'do aconchego';

  @override
  String get dailyWordGolden => 'de ouro';

  @override
  String get dailyWordMisty => 'na neblina';

  @override
  String get dailyWordTwilight => 'do entardecer';

  @override
  String get dailyLockedTitle => 'Canção do dia';

  @override
  String get dailyLockedBody => 'Abre após o nível 15.';

  @override
  String get dailyStreak => 'Sequência';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jogue mais $count dias para ganhar o cachecol Coruja da noite.',
      one: 'Jogue mais $count dia para ganhar o cachecol Coruja da noite.',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      'Sete dias seguidos! O cachecol Coruja da noite é seu.';

  @override
  String get dailyCollectedTitle => 'Melodias coletadas';

  @override
  String get dailyPlayMelody => 'Tocar melodia';

  @override
  String get dailyStopMelody => 'Parar melodia';

  @override
  String get dailyEmptyTitle => 'Nenhuma melodia ainda';

  @override
  String get dailyEmptyBody =>
      'Jogue a Canção do dia e a melodia dela fica aqui, pronta para ouvir quando quiser.';

  @override
  String get wardrobeTitle => 'Armário';

  @override
  String get wardrobeWearing => 'Em uso';

  @override
  String get wardrobeOwned => 'Já é seu';

  @override
  String get wardrobeBuy => 'Comprar';

  @override
  String get wardrobeCancel => 'Agora não';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count penas. Jogue alguns níveis para ganhar!',
      one: 'Falta $count pena. Jogue alguns níveis para ganhar!',
    );
    return '$_temp0';
  }

  @override
  String wardrobeItemName(String variant, String shape) {
    return '$shape $variant';
  }

  @override
  String get wardrobeShapeBeanie => 'Gorro';

  @override
  String get wardrobeShapeFlowerCrown => 'Coroa de flores';

  @override
  String get wardrobeShapePartyHat => 'Chapéu de festa';

  @override
  String get wardrobeShapeSunHat => 'Chapéu de sol';

  @override
  String get wardrobeShapeBow => 'Laço';

  @override
  String get wardrobeShapeScarf => 'Cachecol';

  @override
  String get wardrobeClassicBeanie => 'Gorro framboesa';

  @override
  String get wardrobeClassicFlowerCrown => 'Coroa de flores';

  @override
  String get wardrobeClassicPartyHat => 'Chapéu de festa';

  @override
  String get wardrobeClassicSunHat => 'Chapéu de sol';

  @override
  String get wardrobeClassicBow => 'Laço de fita';

  @override
  String get wardrobeClassicScarf => 'Cachecol de tricô';

  @override
  String get wardrobeColorwayMeadow => 'da campina';

  @override
  String get wardrobeColorwayBlossom => 'de primavera';

  @override
  String get wardrobeColorwayAutumn => 'de outono';

  @override
  String get wardrobeColorwayNight => 'da noite';

  @override
  String get wardrobePatternDots => 'de bolinhas';

  @override
  String get wardrobePatternStripes => 'de listras';

  @override
  String get wardrobePatternPatchwork => 'de retalhos';

  @override
  String get wardrobePatternPlaid => 'xadrez';

  @override
  String get wardrobePackKnits => 'Tricôs quentinhos';

  @override
  String get wardrobePackBlooms => 'Flores da primavera';

  @override
  String get wardrobePackParty => 'Hora da festa';

  @override
  String get completeFullSong => 'A canção completa';

  @override
  String get pauseDeveloper => 'Desenvolvimento';

  @override
  String get howToSongBanner => 'Periquito em bando!';

  @override
  String get howToSongChip => 'Novo na canção: Marimba';

  @override
  String get soundChipDismiss => 'Fechar';

  @override
  String get wardrobeTabHead => 'Cabeça';

  @override
  String get wardrobeTabNeck => 'Pescoço';

  @override
  String get birdbookFactRobin2 =>
      'Ao caçar, o sabiá-americano inclina a cabeça para que um dos olhos veja as minhocas se mexendo na grama.';

  @override
  String get birdbookFactRobin3 =>
      'Os ovos do sabiá-americano têm um azul-celeste tão bonito que, em inglês, a cor se chama “robin\'s egg blue” (azul ovo de sabiá).';

  @override
  String get birdbookFactRobin4 =>
      'No outono e no inverno, o sabiá-americano come muitas frutinhas e frutas em vez de minhocas.';

  @override
  String get birdbookFactRobin5 =>
      'O sabiá-americano é o maior dos sabiás da América do Norte.';

  @override
  String get birdbookFactRobin6 =>
      'Em inglês, costuma-se dizer que o canto do sabiá-americano soa como “cheerily, cheer up, cheer up” (com alegria, anime-se, anime-se).';

  @override
  String get birdbookFactRobin7 =>
      'A mamãe sabiá-americano constrói o ninho: com o peito, ela molda barro e capim em forma de tigela.';

  @override
  String get birdbookFactRobin8 =>
      'Os filhotes do sabiá-americano ficam prontos para deixar o ninho cerca de duas semanas depois de nascer.';

  @override
  String get birdbookFactRobin9 =>
      'Uma família de sabiás-americanos pode criar até três ninhadas em um ano.';

  @override
  String get birdbookFactRobin10 =>
      'No inverno, os sabiás-americanos costumam dormir juntos em grandes grupos, às vezes com milhares de aves.';

  @override
  String get birdbookFactBluebird2 =>
      'Um pássaro-azul consegue ver um inseto minúsculo na grama a cerca de 18 metros de distância.';

  @override
  String get birdbookFactBluebird3 =>
      'Os pássaros-azuis gostam de pousar em um poleiro baixo e depois descer ao chão para pegar insetos.';

  @override
  String get birdbookFactBluebird4 =>
      'O pássaro-azul-oriental faz ninho em ocos de árvores e também adora se mudar para caixas-ninho.';

  @override
  String get birdbookFactBluebird5 =>
      'A maioria dos ovos de pássaro-azul é azul-clara, mas algumas fêmeas botam ovos brancos.';

  @override
  String get birdbookFactBluebird6 =>
      'Às vezes, os pássaros-azuis jovens ajudam os pais a alimentar a próxima ninhada.';

  @override
  String get birdbookFactBluebird7 =>
      'No inverno, os pássaros-azuis comem frutinhas como as do azevinho, do corniso e do zimbro.';

  @override
  String get birdbookFactBluebird8 =>
      'As fêmeas do pássaro-azul são de um cinza-azulado mais suave, com asas e cauda de um azul mais vivo.';

  @override
  String get birdbookFactBluebird9 =>
      'As caixas-ninho instaladas por pessoas ajudaram os pássaros-azuis a se tornarem comuns de novo.';

  @override
  String get birdbookFactBluebird10 =>
      'O canto do pássaro-azul é um gorjeio suave e delicado, fácil de passar despercebido.';

  @override
  String get birdbookFactFinch2 =>
      'O macho do pintassilgo-americano fica amarelo-vivo na primavera e de um marrom-oliva suave no inverno.';

  @override
  String get birdbookFactFinch3 =>
      'O pintassilgo-americano troca as penas do corpo duas vezes por ano: na primavera e no outono.';

  @override
  String get birdbookFactFinch4 =>
      'O pintassilgo-americano espera até o meio do verão para fazer ninho, quando os cardos e as flores estão cheios de sementes.';

  @override
  String get birdbookFactFinch5 =>
      'O ninho do pintassilgo-americano tem uma trama tão fechada que consegue reter água.';

  @override
  String get birdbookFactFinch6 =>
      'O pintassilgo-americano voa subindo e descendo, como em uma pequena montanha-russa.';

  @override
  String get birdbookFactFinch7 =>
      'Em voo, o chamado do pintassilgo-americano lembra um pouco “po-ta-to-chip”, “batata chips” em inglês.';

  @override
  String get birdbookFactFinch8 =>
      'Os pintassilgos-americanos são acrobatas: conseguem ficar de cabeça para baixo para alcançar sementes.';

  @override
  String get birdbookFactFinch9 =>
      'O pintassilgo-americano é a ave símbolo dos estados de Iowa, Nova Jersey e Washington, nos Estados Unidos.';

  @override
  String get birdbookFactFinch10 =>
      'O pintassilgo-americano leva a penugem macia do cardo para o ninho e faz um forro aconchegante.';

  @override
  String get birdbookFactParakeet2 =>
      'Os periquitos-australianos são um tipo de papagaio pequeno da Austrália.';

  @override
  String get birdbookFactParakeet3 =>
      'Os periquitos-australianos selvagens percorrem longas distâncias por terras secas em busca de água e sementes.';

  @override
  String get birdbookFactParakeet4 =>
      'Algumas penas da cabeça do periquito-australiano brilham sob a luz ultravioleta, que ele enxerga e as pessoas não.';

  @override
  String get birdbookFactParakeet5 =>
      'A área sem penas acima do bico do periquito-australiano costuma ser azul nos machos adultos e marrom nas fêmeas.';

  @override
  String get birdbookFactParakeet6 =>
      'Um periquito-australiano chamado Puck aprendeu mais de 1.700 palavras.';

  @override
  String get birdbookFactParakeet7 =>
      'Os periquitos-australianos têm dois dedos para a frente e dois para trás, perfeitos para se segurar nos galhos.';

  @override
  String get birdbookFactParakeet8 =>
      'Os periquitos-australianos usam o bico como um pé extra quando escalam.';

  @override
  String get birdbookFactParakeet9 =>
      'Os periquitos-australianos selvagens costumam fazer ninho em ocos de árvores.';

  @override
  String get birdbookFactParakeet10 =>
      'Azul, branco e outras cores surgiram em periquitos-australianos de estimação; os selvagens são verdes e amarelos.';

  @override
  String get birdbookFactCardinal2 =>
      'O cardeal-do-norte não voa para o sul no inverno. Ele fica perto de casa o ano todo.';

  @override
  String get birdbookFactCardinal3 =>
      'O vermelho do cardeal-do-norte vem dos pigmentos das frutinhas e sementes que ele come.';

  @override
  String get birdbookFactCardinal4 =>
      'O macho do cardeal-do-norte costuma dar uma semente para a fêmea, de bico a bico.';

  @override
  String get birdbookFactCardinal5 =>
      'O cardeal-do-norte é a ave símbolo de sete estados dos Estados Unidos, mais do que qualquer outra.';

  @override
  String get birdbookFactCardinal6 =>
      'A fêmea do cardeal-do-norte é de um tom castanho-claro e quente, com vermelho nas asas, na cauda e na crista.';

  @override
  String get birdbookFactCardinal7 =>
      'Às vezes, os cardeais-do-norte bicam janelas porque acham que o reflexo é outra ave.';

  @override
  String get birdbookFactCardinal8 =>
      'Os cardeais-do-norte jovens têm o bico escuro, que fica vermelho-alaranjado quando crescem.';

  @override
  String get birdbookFactCardinal9 =>
      'O bico grosso do cardeal-do-norte é ótimo para abrir sementes de girassol.';

  @override
  String get birdbookFactCardinal10 =>
      'Os cardeais-do-norte podem criar até três ninhadas em um ano.';

  @override
  String get birdbookFactOwl2 =>
      'As bordas macias e franjadas das penas permitem que a coruja voe quase em silêncio.';

  @override
  String get birdbookFactOwl3 =>
      'A suindara, ou coruja-das-torres, consegue achar um rato na escuridão total só pela audição.';

  @override
  String get birdbookFactOwl4 =>
      'Algumas corujas têm um ouvido mais alto que o outro, o que ajuda a saber exatamente de onde vem um som.';

  @override
  String get birdbookFactOwl5 =>
      'As “orelhas” no alto da cabeça de algumas corujas são só penas. Os ouvidos de verdade ficam escondidos dos lados.';

  @override
  String get birdbookFactOwl6 =>
      'As corujas engolem inteiras as presas pequenas e depois soltam pelo bico os pelos e ossos em uma bolinha.';

  @override
  String get birdbookFactOwl7 =>
      'Em inglês, um grupo de corujas é chamado de “parliament”, ou seja, parlamento.';

  @override
  String get birdbookFactOwl8 =>
      'Os olhos da coruja não são esferas. O formato deles lembra mais um tubo.';

  @override
  String get birdbookFactOwl9 =>
      'A coruja-duende (“elf owl”, em inglês) é uma das menores corujas, com só uns 13 centímetros de altura.';

  @override
  String get birdbookFactOwl10 =>
      'Há corujas em todos os continentes, exceto na Antártida.';

  @override
  String get settingsContact => 'Fale conosco';

  @override
  String get contactEmailSubject => 'Comentários sobre o Featherwell';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nVersão do app: $version ($build)\nPlataforma: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'Não foi possível abrir um app de e-mail. Escreva para $email';
  }

  @override
  String get settingsDeleteData => 'Apagar meus dados';

  @override
  String get deleteDataTitle => 'Apagar todos os seus dados?';

  @override
  String get deleteDataBody =>
      'Isso apaga seu progresso nos níveis, suas penas, seus looks, seu Álbum de aves, seu histórico da Canção do dia e seus ajustes neste dispositivo. Quando os recursos online chegarem, também apagará sua conta online anônima e tudo o que estiver salvo com ela no nosso servidor. Isso não pode ser desfeito.';

  @override
  String get deleteDataConfirm => 'Apagar tudo';

  @override
  String get deleteDataCancel => 'Manter meus dados';

  @override
  String get deleteDataDone => 'Seus dados foram apagados.';

  @override
  String get adNoVideo =>
      'Nenhum vídeo no momento. Tente de novo daqui a pouco.';

  @override
  String get hintAdTitle => 'As dicas grátis de hoje acabaram';

  @override
  String get hintAdWatch => 'Ver um vídeo por uma dica';

  @override
  String get notNow => 'Agora não';

  @override
  String get doubleFeathers => 'Dobrar';

  @override
  String get feathersDoubled => 'Dobradas!';

  @override
  String get homeFeathersTitle => 'Penas grátis';

  @override
  String homeFeathersBody(int feathers) {
    return 'Veja um vídeo e ganhe +$feathers';
  }

  @override
  String homeFeathersWait(int minutes) {
    return 'Volta em $minutes min';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return '+$feathers penas';
  }

  @override
  String get outfitTrial => 'Usar por um dia';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Vídeo $done de $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'Mantenha sua sequência de $days dias';
  }

  @override
  String get streakSaverBody =>
      'Você não jogou ontem. Veja um vídeo e sua sequência continua.';

  @override
  String get streakSaverButton => 'Salvar sequência';

  @override
  String get streakSaved => 'Sequência salva!';

  @override
  String get skipLevel => 'Pular este nível';

  @override
  String get levelEndAdTitle => 'Penas extras';

  @override
  String levelEndAdBody(int feathers) {
    return 'Veja um vídeo curto e ganhe +$feathers penas';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return 'Começa em $seconds…';
  }

  @override
  String get levelEndAdNoThanks => 'Não, valeu';

  @override
  String get levelEndAdWatchNow => 'Ver agora';

  @override
  String get settingsPrivacyChoices => 'Opções de privacidade';

  @override
  String get settingsPrivacyChoicesSub =>
      'Mude como os anúncios usam seus dados';

  @override
  String get reminderAskTitle => 'Quer um lembrete gentil?';

  @override
  String get reminderAskBody =>
      'Podemos avisar quando houver uma nova Canção do dia. Nunca mais do que algumas vezes por semana.';

  @override
  String get reminderAskYes => 'Quero';

  @override
  String get reminderAskNo => 'Agora não';

  @override
  String get settingsReminders => 'Lembretes';

  @override
  String get settingsRemindersSubtitle =>
      'Avisos da Canção do dia e da sequência';

  @override
  String get settingsRemindersBlocked =>
      'Ative as notificações do Featherwell nos ajustes do seu celular.';

  @override
  String get reminderDayOneTitle => 'Suas aves estão com saudade';

  @override
  String get reminderDayOneBody1 => 'Um novo bando espera por você no galho.';

  @override
  String get reminderDayOneBody2 =>
      'Organize algumas aves e ouça a canção crescer.';

  @override
  String get reminderDayOneBody3 =>
      'Seu próximo nível está pronto quando você quiser.';

  @override
  String get reminderComeBackTitle => 'As aves esperam por você';

  @override
  String reminderComeBackBody1(int level) {
    return 'O nível $level está pronto quando você quiser.';
  }

  @override
  String get reminderComeBackBody2 => 'Um novo bando espera por você no galho.';

  @override
  String get reminderComeBackBody3 =>
      'Organize algumas aves e ouça a canção crescer.';

  @override
  String get reminderDailyTitle => 'A Canção do dia está pronta';

  @override
  String get reminderDailyBody1 =>
      'Guarde a melodia de hoje na sua caixinha de música.';

  @override
  String get reminderDailyBody2 =>
      'Um novo desafio e uma nova melodia esperam por você.';

  @override
  String get reminderDailyBody3 =>
      'Suas aves têm uma nova canção para cantar hoje.';

  @override
  String reminderStreakTitle(int streak) {
    return 'Sua sequência de $streak dias termina hoje à noite';
  }

  @override
  String get reminderStreakBody1 => 'Jogue a Canção do dia para continuar.';

  @override
  String get reminderStreakBody2 =>
      'Uma canção rápida mantém sua sequência viva.';

  @override
  String storeThanks(String item) {
    return 'Agradecemos! Aproveite sua compra: $item.';
  }

  @override
  String get storePending =>
      'Sua compra está pendente. Ela será liberada assim que o pagamento for confirmado.';

  @override
  String get storeFailed => 'A compra não foi concluída.';

  @override
  String get storeUnavailable =>
      'A loja não está disponível agora. Tente de novo mais tarde.';

  @override
  String get storeItemUnavailable =>
      'Este item ainda não está disponível. Tente de novo mais tarde.';

  @override
  String get storeRestored => 'Suas compras foram restauradas.';

  @override
  String get storeNothingToRestore =>
      'Não há compras para restaurar nesta conta da loja.';

  @override
  String get storeRestoreFailed =>
      'Não foi possível acessar a loja. Tente de novo.';

  @override
  String homeBiomeUnlocks(int level) {
    return 'Abre no nível $level';
  }

  @override
  String get accountSignInGoogle => 'Entrar com o Google';

  @override
  String get accountSignInApple => 'Entrar com a Apple';

  @override
  String get accountSignInGoogleSub =>
      'Proteja seu progresso e jogue em qualquer dispositivo';

  @override
  String get accountSignInEmail => 'Entrar com e-mail';

  @override
  String accountSignedInAs(String name) {
    return 'Você entrou como $name';
  }

  @override
  String get accountSignOut => 'Sair';

  @override
  String get accountSignOutSub => 'O progresso neste dispositivo continua aqui';

  @override
  String get accountUsername => 'Nome no ranking';

  @override
  String get accountOffline => 'Os recursos online estão indisponíveis agora';

  @override
  String get accountSigningIn => 'Entrando…';

  @override
  String get accountConnecting => 'Conectando…';

  @override
  String get accountSignedIn =>
      'Você entrou. Seu progresso está salvo na sua conta.';

  @override
  String get accountSignInCanceled => 'Login cancelado';

  @override
  String get accountSignInFailed => 'Não foi possível entrar. Tente de novo.';

  @override
  String get accountSignInOffline =>
      'Você está sem conexão. Tente de novo quando ela voltar.';

  @override
  String get accountWrongCredentials => 'O e-mail e a senha não coincidem.';

  @override
  String get accountSignedOut => 'Você saiu da conta';

  @override
  String get emailSignInTitle => 'Entrar com e-mail';

  @override
  String get emailSignInBody =>
      'Para contas que criamos para você. Se está começando a jogar agora, use as opções de login acima.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get emailSignInButton => 'Entrar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get usernameTitle => 'Seu nome no ranking';

  @override
  String get usernameHint =>
      'De 3 a 20 letras sem acento, números ou _, começando com uma letra';

  @override
  String get usernameTaken => 'Esse nome já está em uso. Tente outro.';

  @override
  String get usernameInvalid => 'Esse nome não pode ser usado. Tente outro.';

  @override
  String get usernameSaved => 'Nome salvo';

  @override
  String get leaderboardTitle => 'Ranking de hoje';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '$count participante',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty =>
      'Ninguém terminou a canção de hoje ainda. Que tal começar?';

  @override
  String get leaderboardOffline =>
      'Conecte-se à internet para ver como as outras pessoas foram.';

  @override
  String get leaderboardYou => 'Você';

  @override
  String leaderboardMoves(int moves) {
    return '$moves movimentos';
  }

  @override
  String get leaderboardEditName => 'Mudar nome';

  @override
  String get updateAvailable => 'Há uma nova versão do Featherwell.';

  @override
  String get updateRequired => 'Atualize o Featherwell para continuar jogando.';

  @override
  String get updateButton => 'Atualizar';

  @override
  String get updateLater => 'Depois';

  @override
  String get updateOfferTitle => 'Há uma nova versão';

  @override
  String get updateOfferBody =>
      'Atualize agora para receber as últimas correções e novas canções. Leva só um instante.';

  @override
  String get updateNow => 'Atualizar agora';

  @override
  String get settingsRate => 'Avaliar o Featherwell';

  @override
  String get phaseHatchling => 'Filhote';

  @override
  String get phaseFledgling => 'Primeiro voo';

  @override
  String get phaseSongbird => 'Ave canora';

  @override
  String get phaseChorus => 'Coro';

  @override
  String get phaseFlockLeader => 'Guia do bando';

  @override
  String get phaseMaestro => 'Batuta de ouro';

  @override
  String get phaseTaglineHatchling => 'Primeiros cantos na campina da manhã';

  @override
  String get phaseTaglineFledgling => 'Asas abertas sobre as flores do campo';

  @override
  String get phaseTaglineSongbird => 'Melodias entre as flores';

  @override
  String get phaseTaglineChorus => 'Todos os galhos entram no coro';

  @override
  String get phaseTaglineFlockLeader => 'Guiando o bando por bosques dourados';

  @override
  String get phaseTaglineMaestro => 'A floresta inteira toca a sua canção';

  @override
  String hudPhase(String phase, int number, int total) {
    return '$phase · $number/$total';
  }

  @override
  String levelCompletePhase(String phase, int number, int total) {
    return '$phase · $number de $total';
  }

  @override
  String difficultyBonus(int amount) {
    return '+$amount por dificuldade';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return 'Etapa concluída: $phase!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'A seguir: $phase · $biome';
  }

  @override
  String get phaseFinal =>
      'De Filhote a Batuta de ouro. A floresta inteira é sua.';

  @override
  String phaseChestFeathers(int amount) {
    return '+$amount penas';
  }

  @override
  String phaseChestItem(String item) {
    return 'Novo look: $item';
  }

  @override
  String get phaseContinue => 'Continuar';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Etapa $number de $count';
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
    return 'Baú no fim desta etapa: $amount penas';
  }

  @override
  String get phaseBannerAllDone => 'Todas as etapas concluídas';

  @override
  String phaseSignNumber(int number) {
    return 'Etapa $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'A Canção do dia espera por você: +$amount penas';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Volte amanhã para o dia $day da sua sequência';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count níveis para abrir a Canção do dia',
      one: 'Falta $count nível para abrir a Canção do dia',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count níveis para o baú: $phase',
      one: 'Falta $count nível para o baú: $phase',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $count penas para um novo look',
      one: 'Falta $count pena para um novo look',
    );
    return '$_temp0';
  }
}
