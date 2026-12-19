// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Featherwell';

  @override
  String get tagline => 'Puzzle de ordenar aves';

  @override
  String levelSongSemantics(int count, int total) {
    return 'Canción del nivel: suenan $count de $total instrumentos';
  }

  @override
  String flockTitle(String species) {
    return '¡$species en bandada!';
  }

  @override
  String joinsTheSong(String instrument) {
    return 'Nuevo en la canción: $instrument';
  }

  @override
  String levelTitle(int number) {
    return 'Nivel $number';
  }

  @override
  String get speciesRobin => 'Petirrojo';

  @override
  String get speciesBluebird => 'Azulejo';

  @override
  String get speciesFinch => 'Jilguero';

  @override
  String get speciesParakeet => 'Periquito';

  @override
  String get speciesCardinal => 'Cardenal';

  @override
  String get speciesOwl => 'Búho';

  @override
  String get instrumentFlute => 'Flauta';

  @override
  String get instrumentHarp => 'Arpa';

  @override
  String get instrumentGlockenspiel => 'Glockenspiel';

  @override
  String get instrumentMarimba => 'Marimba';

  @override
  String get instrumentStrings => 'Cuerdas';

  @override
  String get instrumentClarinet => 'Clarinete';

  @override
  String get biomeMeadow => 'Pradera soleada';

  @override
  String get biomeBlossom => 'Arboleda en flor';

  @override
  String get biomeAutumn => 'Bosque de otoño';

  @override
  String get pause => 'Pausa';

  @override
  String get restartLevel => 'Reiniciar nivel';

  @override
  String get undo => 'Deshacer';

  @override
  String get hint => 'Pista';

  @override
  String get paused => 'En pausa';

  @override
  String get resume => 'Seguir';

  @override
  String get restart => 'Reiniciar';

  @override
  String get music => 'Música';

  @override
  String get soundEffects => 'Efectos';

  @override
  String get haptics => 'Vibración';

  @override
  String get theme => 'Tema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get boldSilhouettes => 'Siluetas marcadas';

  @override
  String get reduceMotion => 'Reducir movimiento';

  @override
  String get frameStats => 'Mostrar tiempos de fotogramas';

  @override
  String get stressTest => 'Prueba de carga (40 aves)';

  @override
  String levelComplete(int number) {
    return '¡Nivel $number completo!';
  }

  @override
  String threeStarTarget(int moves) {
    return '3 estrellas con $moves movimientos o menos';
  }

  @override
  String movesUsed(int moves) {
    String _temp0 = intl.Intl.pluralLogic(
      moves,
      locale: localeName,
      other: '$moves movimientos',
      one: '1 movimiento',
    );
    return '$_temp0';
  }

  @override
  String get next => 'Siguiente';

  @override
  String get replay => 'Repetir';

  @override
  String get noMovesLeft => 'No quedan movimientos';

  @override
  String get stuckBody => 'Elige cómo seguir:';

  @override
  String get undoLastMove => 'Deshacer último movimiento';

  @override
  String get bestWithSound => 'Mejor con sonido';

  @override
  String starterGift(int feathers) {
    return 'Regalo de inicio +$feathers';
  }

  @override
  String get home => 'Inicio';

  @override
  String get dailySongComplete => '¡Canción del día completa!';

  @override
  String get dailySongTitle => 'Canción del día';

  @override
  String get noFreeHints => 'No quedan pistas por hoy';

  @override
  String get hintOnUs =>
      'No hay anuncios ahora: esta pista va por nuestra cuenta';

  @override
  String get softStuckTitle => 'Desde aquí no se puede completar el tablero';

  @override
  String get rewindLastGood => 'Volver a tu última buena jugada';

  @override
  String get extraBranch => 'Rama extra';

  @override
  String get extraBranchSub => 'Mira un video corto';

  @override
  String get keepTrying => 'Seguir intentando';

  @override
  String get introGotIt => 'Entendido';

  @override
  String get introNew => 'Nuevo en este lugar';

  @override
  String get introTwigsTitle => 'Ramitas finas';

  @override
  String get introTwigsBody =>
      'En las ramitas solo caben 2 o 3 aves, así que ahí nunca se completa una bandada. Úsalas para dejar aves un rato.';

  @override
  String get introSleepyTitle => 'Aves dormidas';

  @override
  String get introSleepyBody =>
      'Las aves dormidas no se pueden mover. Completa una bandada en la rama de justo arriba o abajo y la canción las despertará.';

  @override
  String get introEggsTitle => 'Huevos sorpresa';

  @override
  String get introEggsBody =>
      'Los huevos ocupan un lugar en la rama. Mueve las aves que están delante de un huevo y nacerá una nueva para ordenar.';

  @override
  String get allSettings => 'Todos los ajustes';

  @override
  String pausedLevel(int number, String biome) {
    return 'Nivel $number · $biome';
  }

  @override
  String homePlayLevel(int number) {
    return 'Jugar nivel $number';
  }

  @override
  String get homeDailySong => 'Canción del día';

  @override
  String homeStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Racha de $days días',
      one: 'Racha de 1 día',
      zero: 'Empieza tu racha',
    );
    return '$_temp0';
  }

  @override
  String get homeDailyLocked => 'Se abre tras el nivel 15';

  @override
  String get homeBirdbook => 'Álbum de aves';

  @override
  String homeBirdbookCount(int found, int total) {
    return '$found / $total';
  }

  @override
  String get homeWardrobe => 'Armario';

  @override
  String get homeStore => 'Tienda';

  @override
  String get homeSettings => 'Ajustes';

  @override
  String homeFeathers(String count) {
    return '$count plumas';
  }

  @override
  String get homeBack => 'Atrás';

  @override
  String get homeLocked => 'Nivel bloqueado';

  @override
  String homeNewBiome(String biome) {
    return '¡Hola, $biome!';
  }

  @override
  String homeLevelStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars estrellas',
      one: '1 estrella',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSound => 'Sonido';

  @override
  String get settingsLook => 'Aspecto';

  @override
  String get settingsBoldHint => 'Contornos más oscuros en todas las aves';

  @override
  String get settingsReduceHint => 'Fundidos en lugar de movimiento';

  @override
  String get settingsSmoothMotion => 'Movimiento fluido';

  @override
  String get settingsSmoothMotionHint =>
      'Usa la frecuencia de actualización más alta de tu pantalla';

  @override
  String get settingsHelp => 'Ayuda';

  @override
  String get settingsHowToPlay => 'Cómo jugar';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsRestore => 'Restaurar compras';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get settingsTerms => 'Términos del servicio';

  @override
  String get linkOpenFailed => 'No se pudo abrir la página';

  @override
  String settingsVersion(String version, String build) {
    return 'Featherwell $version (compilación $build)';
  }

  @override
  String get settingsComingSoon => 'Próximamente';

  @override
  String get storeTitle => 'Tienda';

  @override
  String get storeOneTime => 'Pago único';

  @override
  String get storeRemoveAds => 'Quitar anuncios';

  @override
  String get storeRemoveAdsBody =>
      'Quita los anuncios entre niveles. Los videos opcionales para obtener pistas siguen disponibles.';

  @override
  String storeRemoveAdsButton(String price) {
    return 'Quitar anuncios · $price';
  }

  @override
  String get storeBundle => 'Paquete de apoyo';

  @override
  String get storeBundleBody =>
      'Quitar anuncios y los tres paquetes de atuendos.';

  @override
  String storeBestValue(String amount) {
    return 'Mejor precio · ahorra $amount';
  }

  @override
  String get storeOutfitPacks => 'Paquetes de atuendos';

  @override
  String get storeKnits => 'Tejidos calentitos';

  @override
  String get storeKnitsBody => '5 diseños tejidos para gorros y bufandas';

  @override
  String get storeBlooms => 'Flores de primavera';

  @override
  String get storeBloomsBody => '5 diseños para coronas de flores y moños';

  @override
  String get storeParty => 'Hora de la fiesta';

  @override
  String get storePartyBody =>
      '5 diseños para gorros de fiesta y sombreros de sol';

  @override
  String get storeOwned => 'Ya es tuyo';

  @override
  String get storeRestore => 'Restaurar compras';

  @override
  String get storePrivacy => 'Política de privacidad';

  @override
  String get storeTerms => 'Términos';

  @override
  String get storeComingSoon => 'Próximamente';

  @override
  String get howToTitle => 'Cómo jugar';

  @override
  String howToStep(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get howToSortTitle => 'Ordena las aves';

  @override
  String get howToSortBody =>
      'Toca un ave y luego una rama. Cada ave solo se posa junto a las de su especie.';

  @override
  String get howToSingTitle => 'Una rama llena canta';

  @override
  String get howToSingBody =>
      'Cuatro de la misma especie cantan juntas, alzan el vuelo y dejan libre la rama.';

  @override
  String get howToSongTitle => 'Cada bandada suma a la canción';

  @override
  String get howToSongBody =>
      'Cada ave toca su propio instrumento. Completa un nivel para oír toda la melodía.';

  @override
  String get howToSkip => 'Saltar';

  @override
  String get howToNext => 'Siguiente';

  @override
  String get howToGotIt => 'Entendido';

  @override
  String get loadingText => 'Reuniendo a la bandada…';

  @override
  String get birdbookBack => 'Atrás';

  @override
  String birdbookFeathers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plumas',
      one: '1 pluma',
    );
    return '$_temp0';
  }

  @override
  String get birdbookTitle => 'Álbum de aves';

  @override
  String birdbookDiscovered(int found, int total) {
    return '$found de $total descubiertas';
  }

  @override
  String get birdbookUnknown => '???';

  @override
  String get birdbookComingSoon => 'Próximamente';

  @override
  String birdbookPersonalityHome(String personality, String biome) {
    return '$personality · $biome';
  }

  @override
  String get birdbookPersonalityCurious => 'Curioso';

  @override
  String get birdbookPersonalityCalm => 'Tranquilo';

  @override
  String get birdbookPersonalityEnergetic => 'Enérgico';

  @override
  String get birdbookPersonalityPlayful => 'Juguetón';

  @override
  String get birdbookPersonalityConfident => 'Seguro de sí';

  @override
  String get birdbookPersonalitySleepy => 'Dormilón';

  @override
  String get birdbookFactTitle => 'Dato real';

  @override
  String get birdbookFactRobin =>
      'El petirrojo americano suele ser una de las primeras aves en cantar al amanecer.';

  @override
  String get birdbookFactBluebird =>
      'El azul del azulejo no es un pigmento. Unas estructuras diminutas en sus plumas dispersan la luz, igual que cuando vemos azul el cielo.';

  @override
  String get birdbookFactFinch =>
      'El jilguero americano come casi solo semillas, algo poco común incluso entre las aves cantoras.';

  @override
  String get birdbookFactParakeet =>
      'Los periquitos australianos silvestres viven en grandes bandadas por toda Australia y son verdes y amarillos por naturaleza.';

  @override
  String get birdbookFactCardinal =>
      'En el cardenal norteño cantan tanto el macho como la hembra, algo raro entre las aves cantoras de Norteamérica.';

  @override
  String get birdbookFactOwl =>
      'Los búhos no pueden mover los ojos en sus cuencas, así que giran la cabeza hasta unos 270 grados.';

  @override
  String get birdbookOutfits => 'Atuendos';

  @override
  String birdbookOutfitCount(int owned, int total) {
    return '$owned de $total';
  }

  @override
  String get birdbookNoOutfit => 'Aún no lleva nada puesto.';

  @override
  String get birdbookOpenWardrobe => 'Abrir armario';

  @override
  String get shareButton => 'Compartir';

  @override
  String get shareCardFooter => 'Featherwell · Puzzle de ordenar aves';

  @override
  String shareAppText(String link) {
    return 'Estoy ordenando aves y creando canciones en Featherwell, un puzzle tranquilo de ordenar aves. Ven a jugar: $link';
  }

  @override
  String get settingsShare => 'Compartir Featherwell';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String shareBirdText(String species, String link) {
    return '¡Mira quién canta conmigo en Featherwell: $species! $link';
  }

  @override
  String get dailyTitle => 'Canción del día';

  @override
  String get dailyUnavailable =>
      'La canción de hoy se está preparando. Vuelve en un rato.';

  @override
  String get dailyPlayToday => 'Jugar la canción de hoy';

  @override
  String get dailyCollectedToday => 'Ya tienes la melodía de hoy';

  @override
  String get dailyReplayBoard => 'Repetir tablero';

  @override
  String dailyFlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bandadas',
      one: '1 bandada',
    );
    return '$_temp0';
  }

  @override
  String dailySongName(String word, String instrument) {
    return '$instrument $word';
  }

  @override
  String get dailyWordMorning => 'de la mañana';

  @override
  String get dailyWordMoonlit => 'bajo la luna';

  @override
  String get dailyWordSunny => 'al sol';

  @override
  String get dailyWordRainy => 'de lluvia';

  @override
  String get dailyWordGentle => 'en calma';

  @override
  String get dailyWordDewy => 'del rocío';

  @override
  String get dailyWordBreezy => 'de la brisa';

  @override
  String get dailyWordStarlit => 'entre estrellas';

  @override
  String get dailyWordCozy => 'del hogar';

  @override
  String get dailyWordGolden => 'de oro';

  @override
  String get dailyWordMisty => 'en la niebla';

  @override
  String get dailyWordTwilight => 'del atardecer';

  @override
  String get dailyLockedTitle => 'Canción del día';

  @override
  String get dailyLockedBody => 'Se abre tras el nivel 15.';

  @override
  String get dailyStreak => 'Racha';

  @override
  String dailyStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String dailyStreakToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Juega $count días más para obtener la bufanda Búho nocturno.',
      one: 'Juega 1 día más para obtener la bufanda Búho nocturno.',
    );
    return '$_temp0';
  }

  @override
  String get dailyStreakUnlocked =>
      '¡Siete días seguidos! La bufanda Búho nocturno es tuya.';

  @override
  String get dailyCollectedTitle => 'Melodías reunidas';

  @override
  String get dailyPlayMelody => 'Reproducir melodía';

  @override
  String get dailyStopMelody => 'Detener melodía';

  @override
  String get dailyEmptyTitle => 'Aún no hay melodías';

  @override
  String get dailyEmptyBody =>
      'Juega la Canción del día y su melodía quedará aquí, lista para oírla cuando quieras.';

  @override
  String get wardrobeTitle => 'Armario';

  @override
  String get wardrobeWearing => 'En uso';

  @override
  String get wardrobeOwned => 'Ya es tuyo';

  @override
  String get wardrobeBuy => 'Comprar';

  @override
  String get wardrobeCancel => 'Ahora no';

  @override
  String wardrobeNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te faltan $count plumas. ¡Juega unos niveles para ganarlas!',
      one: 'Te falta 1 pluma. ¡Juega unos niveles para ganarla!',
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
  String get wardrobeShapeFlowerCrown => 'Corona de flores';

  @override
  String get wardrobeShapePartyHat => 'Gorro de fiesta';

  @override
  String get wardrobeShapeSunHat => 'Sombrero de sol';

  @override
  String get wardrobeShapeBow => 'Moño';

  @override
  String get wardrobeShapeScarf => 'Bufanda';

  @override
  String get wardrobeClassicBeanie => 'Gorro frambuesa';

  @override
  String get wardrobeClassicFlowerCrown => 'Corona de flores';

  @override
  String get wardrobeClassicPartyHat => 'Gorro de fiesta';

  @override
  String get wardrobeClassicSunHat => 'Sombrero de sol';

  @override
  String get wardrobeClassicBow => 'Moño de listón';

  @override
  String get wardrobeClassicScarf => 'Bufanda tejida';

  @override
  String get wardrobeColorwayMeadow => 'de pradera';

  @override
  String get wardrobeColorwayBlossom => 'de primavera';

  @override
  String get wardrobeColorwayAutumn => 'de otoño';

  @override
  String get wardrobeColorwayNight => 'de noche';

  @override
  String get wardrobePatternDots => 'de lunares';

  @override
  String get wardrobePatternStripes => 'a rayas';

  @override
  String get wardrobePatternPatchwork => 'de retazos';

  @override
  String get wardrobePatternPlaid => 'a cuadros';

  @override
  String get wardrobePackKnits => 'Tejidos calentitos';

  @override
  String get wardrobePackBlooms => 'Flores de primavera';

  @override
  String get wardrobePackParty => 'Hora de la fiesta';

  @override
  String get completeFullSong => 'La canción completa';

  @override
  String get pauseDeveloper => 'Desarrollo';

  @override
  String get howToSongBanner => '¡Periquito en bandada!';

  @override
  String get howToSongChip => 'Nuevo en la canción: Marimba';

  @override
  String get soundChipDismiss => 'Cerrar';

  @override
  String get wardrobeTabHead => 'Cabeza';

  @override
  String get wardrobeTabNeck => 'Cuello';

  @override
  String get birdbookFactRobin2 =>
      'Cuando busca comida, el petirrojo americano ladea la cabeza para que un ojo vea las lombrices que se mueven en el pasto.';

  @override
  String get birdbookFactRobin3 =>
      'Los huevos del petirrojo americano son de un celeste tan lindo que en inglés ese color se llama “robin\'s egg blue” (azul huevo de petirrojo).';

  @override
  String get birdbookFactRobin4 =>
      'En otoño e invierno, el petirrojo americano come muchas bayas y frutas en lugar de lombrices.';

  @override
  String get birdbookFactRobin5 =>
      'El petirrojo americano es el zorzal más grande de Norteamérica.';

  @override
  String get birdbookFactRobin6 =>
      'En inglés suele decirse que el canto del petirrojo americano suena como “cheerily, cheer up, cheer up” (con alegría, anímate, anímate).';

  @override
  String get birdbookFactRobin7 =>
      'La mamá petirrojo construye el nido: con el pecho da forma de taza al barro y al pasto.';

  @override
  String get birdbookFactRobin8 =>
      'Las crías del petirrojo americano están listas para dejar el nido unas dos semanas después de nacer.';

  @override
  String get birdbookFactRobin9 =>
      'Una familia de petirrojos americanos puede criar hasta tres nidadas en un año.';

  @override
  String get birdbookFactRobin10 =>
      'En invierno, los petirrojos americanos suelen dormir juntos en grandes grupos, a veces de miles de aves.';

  @override
  String get birdbookFactBluebird2 =>
      'Un azulejo puede ver un insecto diminuto en el pasto a unos 18 metros de distancia.';

  @override
  String get birdbookFactBluebird3 =>
      'A los azulejos les gusta posarse en un lugar bajo y luego lanzarse al suelo para atrapar insectos.';

  @override
  String get birdbookFactBluebird4 =>
      'El azulejo oriental anida en huecos de árboles, y también se muda con gusto a las cajas nido.';

  @override
  String get birdbookFactBluebird5 =>
      'La mayoría de los huevos de azulejo son celestes, pero algunas hembras los ponen blancos.';

  @override
  String get birdbookFactBluebird6 =>
      'A veces, los azulejos jóvenes ayudan a sus padres a alimentar a la siguiente nidada.';

  @override
  String get birdbookFactBluebird7 =>
      'En invierno, los azulejos comen bayas como las del acebo, el cornejo y el enebro.';

  @override
  String get birdbookFactBluebird8 =>
      'Las hembras de azulejo son de un gris azulado más suave, con las alas y la cola de un azul más vivo.';

  @override
  String get birdbookFactBluebird9 =>
      'Las cajas nido que puso la gente ayudaron a que los azulejos volvieran a ser comunes.';

  @override
  String get birdbookFactBluebird10 =>
      'El canto del azulejo es un gorjeo suave y delicado que es fácil pasar por alto.';

  @override
  String get birdbookFactFinch2 =>
      'El macho del jilguero americano se vuelve amarillo brillante en primavera y de un suave café oliva en invierno.';

  @override
  String get birdbookFactFinch3 =>
      'El jilguero americano cambia las plumas del cuerpo dos veces al año: en primavera y en otoño.';

  @override
  String get birdbookFactFinch4 =>
      'El jilguero americano espera hasta mediados del verano para anidar, cuando los cardos y las flores están llenos de semillas.';

  @override
  String get birdbookFactFinch5 =>
      'El nido del jilguero americano está tejido tan apretado que puede retener agua.';

  @override
  String get birdbookFactFinch6 =>
      'El jilguero americano vuela subiendo y bajando, como en una pequeña montaña rusa.';

  @override
  String get birdbookFactFinch7 =>
      'En vuelo, el llamado del jilguero americano suena un poco como “po-ta-to-chip”, “papa frita” en inglés.';

  @override
  String get birdbookFactFinch8 =>
      'Los jilgueros americanos son acróbatas: pueden colgarse boca abajo para alcanzar las semillas.';

  @override
  String get birdbookFactFinch9 =>
      'El jilguero americano es el ave estatal de Iowa, Nueva Jersey y Washington, en Estados Unidos.';

  @override
  String get birdbookFactFinch10 =>
      'El jilguero americano lleva pelusa suave de cardo a su nido para forrarlo y hacerlo acogedor.';

  @override
  String get birdbookFactParakeet2 =>
      'Los periquitos australianos son una especie de loro pequeño de Australia.';

  @override
  String get birdbookFactParakeet3 =>
      'Los periquitos silvestres recorren largas distancias por tierras secas en busca de agua y semillas.';

  @override
  String get birdbookFactParakeet4 =>
      'Algunas plumas de la cabeza del periquito brillan bajo la luz ultravioleta, que ellos pueden ver y las personas no.';

  @override
  String get birdbookFactParakeet5 =>
      'La zona sin plumas sobre el pico del periquito suele ser azul en los machos adultos y café en las hembras.';

  @override
  String get birdbookFactParakeet6 =>
      'Un periquito llamado Puck aprendió más de 1700 palabras.';

  @override
  String get birdbookFactParakeet7 =>
      'Los periquitos tienen dos dedos hacia adelante y dos hacia atrás, perfectos para agarrarse de las ramas.';

  @override
  String get birdbookFactParakeet8 =>
      'Los periquitos usan el pico como si fuera una pata más cuando trepan.';

  @override
  String get birdbookFactParakeet9 =>
      'Los periquitos silvestres suelen anidar en huecos de árboles.';

  @override
  String get birdbookFactParakeet10 =>
      'El azul, el blanco y otros colores surgieron en periquitos domésticos; los silvestres son verdes y amarillos.';

  @override
  String get birdbookFactCardinal2 =>
      'El cardenal norteño no vuela al sur en invierno. Se queda cerca de casa todo el año.';

  @override
  String get birdbookFactCardinal3 =>
      'El rojo del cardenal norteño viene de los pigmentos de las bayas y semillas que come.';

  @override
  String get birdbookFactCardinal4 =>
      'El macho del cardenal norteño suele darle una semilla a la hembra, pico a pico.';

  @override
  String get birdbookFactCardinal5 =>
      'El cardenal norteño es el ave estatal de siete estados de Estados Unidos, más que ninguna otra.';

  @override
  String get birdbookFactCardinal6 =>
      'La hembra del cardenal norteño es de un tono canela cálido, con rojo en las alas, la cola y la cresta.';

  @override
  String get birdbookFactCardinal7 =>
      'A veces, los cardenales picotean las ventanas porque creen que su reflejo es otra ave.';

  @override
  String get birdbookFactCardinal8 =>
      'Los cardenales norteños jóvenes tienen el pico oscuro, y se vuelve rojo anaranjado al crecer.';

  @override
  String get birdbookFactCardinal9 =>
      'El pico grueso del cardenal norteño es ideal para abrir semillas de girasol.';

  @override
  String get birdbookFactCardinal10 =>
      'Los cardenales norteños pueden criar hasta tres nidadas en un año.';

  @override
  String get birdbookFactOwl2 =>
      'Los bordes suaves y con flecos de sus plumas permiten que los búhos vuelen casi en silencio.';

  @override
  String get birdbookFactOwl3 =>
      'La lechuza común, pariente de los búhos, puede encontrar un ratón en plena oscuridad solo con el oído.';

  @override
  String get birdbookFactOwl4 =>
      'Algunos búhos tienen un oído más alto que el otro, y eso les ayuda a saber de dónde viene exactamente un sonido.';

  @override
  String get birdbookFactOwl5 =>
      'Las “orejas” que algunos búhos tienen sobre la cabeza son solo plumas. Sus oídos de verdad están ocultos a los lados.';

  @override
  String get birdbookFactOwl6 =>
      'Los búhos tragan enteras las presas pequeñas y luego expulsan por el pico el pelo y los huesos en una bolita.';

  @override
  String get birdbookFactOwl7 =>
      'En inglés, a un grupo de búhos se le llama “parliament”, es decir, parlamento.';

  @override
  String get birdbookFactOwl8 =>
      'Los ojos de los búhos no son esferas. Su forma se parece más a la de un tubo.';

  @override
  String get birdbookFactOwl9 =>
      'El tecolote enano es uno de los búhos más pequeños: mide solo unos 13 centímetros.';

  @override
  String get birdbookFactOwl10 =>
      'Hay búhos en todos los continentes, excepto en la Antártida.';

  @override
  String get settingsContact => 'Contáctanos';

  @override
  String get contactEmailSubject => 'Comentarios sobre Featherwell';

  @override
  String contactEmailBody(String version, String build, String platform) {
    return '\n\n---\nVersión de la app: $version ($build)\nPlataforma: $platform';
  }

  @override
  String contactNoMailApp(String email) {
    return 'No se pudo abrir una app de correo. Escríbenos a $email';
  }

  @override
  String get settingsDeleteData => 'Borrar mis datos';

  @override
  String get deleteDataTitle => '¿Borrar todos tus datos?';

  @override
  String get deleteDataBody =>
      'Esto borra tu progreso en los niveles, tus plumas, tus atuendos, tu Álbum de aves, tu historial de la Canción del día y tus ajustes en este dispositivo. Cuando lleguen las funciones en línea, también borrará tu cuenta anónima en línea y todo lo guardado con ella en nuestro servidor. Esto no se puede deshacer.';

  @override
  String get deleteDataConfirm => 'Borrar todo';

  @override
  String get deleteDataCancel => 'Conservar mis datos';

  @override
  String get deleteDataDone => 'Tus datos se borraron.';

  @override
  String get adNoVideo =>
      'No hay videos ahora. Vuelve a intentarlo en un momento.';

  @override
  String get hintAdTitle => 'Ya no quedan pistas gratis por hoy';

  @override
  String get hintAdWatch => 'Ver un video por una pista';

  @override
  String get notNow => 'Ahora no';

  @override
  String get doubleFeathers => 'Duplicarlas';

  @override
  String get feathersDoubled => '¡Duplicadas!';

  @override
  String get homeFeathersTitle => 'Plumas gratis';

  @override
  String homeFeathersBody(int feathers) {
    return 'Mira un video y gana +$feathers';
  }

  @override
  String homeFeathersWait(int minutes) {
    return 'Vuelve en $minutes min';
  }

  @override
  String homeFeathersEarned(int feathers) {
    return '+$feathers plumas';
  }

  @override
  String get outfitTrial => 'Probar por un día';

  @override
  String outfitTrialProgress(int done, int total) {
    return 'Video $done de $total';
  }

  @override
  String streakSaverTitle(int days) {
    return 'Conserva tu racha de $days días';
  }

  @override
  String get streakSaverBody =>
      'Ayer no jugaste. Mira un video y tu racha continúa.';

  @override
  String get streakSaverButton => 'Salvar mi racha';

  @override
  String get streakSaved => '¡Racha a salvo!';

  @override
  String get skipLevel => 'Saltar este nivel';

  @override
  String get levelEndAdTitle => 'Plumas extra';

  @override
  String levelEndAdBody(int feathers) {
    return 'Mira un video corto y gana +$feathers plumas';
  }

  @override
  String levelEndAdStarting(int seconds) {
    return 'Empieza en $seconds…';
  }

  @override
  String get levelEndAdNoThanks => 'No, gracias';

  @override
  String get levelEndAdWatchNow => 'Ver ahora';

  @override
  String get settingsPrivacyChoices => 'Opciones de privacidad';

  @override
  String get settingsPrivacyChoicesSub =>
      'Cambia cómo usan tus datos los anuncios';

  @override
  String get reminderAskTitle => '¿Quieres un aviso amable?';

  @override
  String get reminderAskBody =>
      'Podemos avisarte cuando haya una nueva Canción del día. Nunca más de unas pocas veces por semana.';

  @override
  String get reminderAskYes => 'Avísame';

  @override
  String get reminderAskNo => 'Ahora no';

  @override
  String get settingsReminders => 'Recordatorios';

  @override
  String get settingsRemindersSubtitle =>
      'Avisos de la Canción del día y tu racha';

  @override
  String get settingsRemindersBlocked =>
      'Activa las notificaciones de Featherwell en los ajustes de tu teléfono.';

  @override
  String get reminderDayOneTitle => 'Tus aves te extrañan';

  @override
  String get reminderDayOneBody1 => 'Una nueva bandada te espera en la rama.';

  @override
  String get reminderDayOneBody2 => 'Ordena unas aves y oye crecer la canción.';

  @override
  String get reminderDayOneBody3 =>
      'Tu próximo nivel está listo cuando quieras.';

  @override
  String get reminderComeBackTitle => 'Las aves te esperan';

  @override
  String reminderComeBackBody1(int level) {
    return 'El nivel $level está listo cuando quieras.';
  }

  @override
  String get reminderComeBackBody2 => 'Una nueva bandada te espera en la rama.';

  @override
  String get reminderComeBackBody3 =>
      'Ordena unas aves y oye crecer la canción.';

  @override
  String get reminderDailyTitle => 'Ya está lista la Canción del día';

  @override
  String get reminderDailyBody1 =>
      'Suma la melodía de hoy a tu caja de música.';

  @override
  String get reminderDailyBody2 =>
      'Te esperan un nuevo desafío y una nueva melodía.';

  @override
  String get reminderDailyBody3 =>
      'Hoy tus aves tienen una nueva canción para cantar.';

  @override
  String reminderStreakTitle(int streak) {
    return 'Tu racha de $streak días termina esta noche';
  }

  @override
  String get reminderStreakBody1 => 'Juega la Canción del día para mantenerla.';

  @override
  String get reminderStreakBody2 =>
      'Una canción rápida mantiene viva tu racha.';

  @override
  String storeThanks(String item) {
    return '¡Gracias! Ya puedes disfrutar tu compra: $item.';
  }

  @override
  String get storePending =>
      'Tu compra está pendiente. Se desbloqueará en cuanto se confirme el pago.';

  @override
  String get storeFailed => 'La compra no se completó.';

  @override
  String get storeUnavailable =>
      'La tienda no está disponible ahora. Inténtalo de nuevo más tarde.';

  @override
  String get storeItemUnavailable =>
      'Este artículo aún no está disponible. Inténtalo de nuevo más tarde.';

  @override
  String get storeRestored => 'Tus compras se restauraron.';

  @override
  String get storeNothingToRestore =>
      'No hay compras para restaurar en esta cuenta de la tienda.';

  @override
  String get storeRestoreFailed =>
      'No se pudo conectar con la tienda. Inténtalo de nuevo.';

  @override
  String homeBiomeUnlocks(int level) {
    return 'Se abre en el nivel $level';
  }

  @override
  String get accountSignInGoogle => 'Iniciar sesión con Google';

  @override
  String get accountSignInApple => 'Iniciar sesión con Apple';

  @override
  String get accountSignInGoogleSub =>
      'Guarda tu progreso y juega en cualquier dispositivo';

  @override
  String get accountSignInEmail => 'Iniciar sesión con correo';

  @override
  String accountSignedInAs(String name) {
    return 'Sesión iniciada como $name';
  }

  @override
  String get accountSignOut => 'Cerrar sesión';

  @override
  String get accountSignOutSub => 'El progreso en este dispositivo se conserva';

  @override
  String get accountUsername => 'Nombre en la clasificación';

  @override
  String get accountOffline =>
      'Las funciones en línea no están disponibles ahora';

  @override
  String get accountSigningIn => 'Iniciando sesión…';

  @override
  String get accountConnecting => 'Conectando…';

  @override
  String get accountSignedIn =>
      'Sesión iniciada. Tu progreso está guardado en tu cuenta.';

  @override
  String get accountSignInCanceled => 'Inicio de sesión cancelado';

  @override
  String get accountSignInFailed =>
      'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get accountSignInOffline =>
      'No tienes conexión. Inténtalo de nuevo cuando la recuperes.';

  @override
  String get accountWrongCredentials =>
      'El correo y la contraseña no coinciden.';

  @override
  String get accountSignedOut => 'Sesión cerrada';

  @override
  String get emailSignInTitle => 'Iniciar sesión con correo';

  @override
  String get emailSignInBody =>
      'Para cuentas que creamos para ti. Si empiezas a jugar ahora, usa las opciones de inicio de sesión de arriba.';

  @override
  String get emailLabel => 'Correo';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get emailSignInButton => 'Entrar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get usernameTitle => 'Tu nombre en la clasificación';

  @override
  String get usernameHint =>
      'De 3 a 20 letras sin acentos, números o _, empezando con una letra';

  @override
  String get usernameTaken => 'Ese nombre ya está en uso. Prueba con otro.';

  @override
  String get usernameInvalid => 'Ese nombre no sirve. Prueba con otro.';

  @override
  String get usernameSaved => 'Nombre guardado';

  @override
  String get leaderboardTitle => 'Clasificación de hoy';

  @override
  String leaderboardPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participantes',
      one: '1 participante',
    );
    return '$_temp0';
  }

  @override
  String get leaderboardEmpty =>
      'Nadie ha terminado la canción de hoy. ¡Empieza tú!';

  @override
  String get leaderboardOffline =>
      'Conéctate a internet para ver cómo le fue al resto.';

  @override
  String get leaderboardYou => 'Tú';

  @override
  String leaderboardMoves(int moves) {
    return '$moves movimientos';
  }

  @override
  String get leaderboardEditName => 'Cambiar nombre';

  @override
  String get updateAvailable => 'Hay una nueva versión de Featherwell.';

  @override
  String get updateRequired => 'Actualiza Featherwell para seguir jugando.';

  @override
  String get updateButton => 'Actualizar';

  @override
  String get updateLater => 'Después';

  @override
  String get updateOfferTitle => 'Hay una nueva versión';

  @override
  String get updateOfferBody =>
      'Actualiza ahora para tener las últimas correcciones y canciones nuevas. Solo toma un momento.';

  @override
  String get updateNow => 'Actualizar ahora';

  @override
  String get settingsRate => 'Calificar Featherwell';

  @override
  String get phaseHatchling => 'Polluelo';

  @override
  String get phaseFledgling => 'Primer vuelo';

  @override
  String get phaseSongbird => 'Ave cantora';

  @override
  String get phaseChorus => 'Coro';

  @override
  String get phaseFlockLeader => 'Guía de bandada';

  @override
  String get phaseMaestro => 'Batuta de oro';

  @override
  String get phaseTaglineHatchling => 'Primeros cantos en la pradera matinal';

  @override
  String get phaseTaglineFledgling =>
      'Alas abiertas sobre las flores silvestres';

  @override
  String get phaseTaglineSongbird => 'Melodías entre las flores';

  @override
  String get phaseTaglineChorus => 'Cada rama se une al canto';

  @override
  String get phaseTaglineFlockLeader =>
      'Guiando a la bandada por bosques dorados';

  @override
  String get phaseTaglineMaestro => 'Todo el bosque toca tu canción';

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
    return '+$amount por dificultad';
  }

  @override
  String phaseCompleteTitle(String phase) {
    return '¡Fase completa: $phase!';
  }

  @override
  String phaseNext(String phase, String biome) {
    return 'Sigue: $phase · $biome';
  }

  @override
  String get phaseFinal =>
      'De Polluelo a Batuta de oro. Todo el bosque es tuyo.';

  @override
  String phaseChestFeathers(int amount) {
    return '+$amount plumas';
  }

  @override
  String phaseChestItem(String item) {
    return 'Nuevo atuendo: $item';
  }

  @override
  String get phaseContinue => 'Continuar';

  @override
  String phaseBannerProgress(int number, int count) {
    return 'Fase $number de $count';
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
    return 'Cofre al final de esta fase: $amount plumas';
  }

  @override
  String get phaseBannerAllDone => 'Todas las fases completas';

  @override
  String phaseSignNumber(int number) {
    return 'Fase $number';
  }

  @override
  String nextUpDaily(int amount) {
    return 'Te espera la Canción del día: +$amount plumas';
  }

  @override
  String nextUpTomorrow(int day) {
    return 'Vuelve mañana para el día $day de tu racha';
  }

  @override
  String nextUpDailyUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count niveles para abrir la Canción del día',
      one: 'Falta 1 nivel para abrir la Canción del día',
    );
    return '$_temp0';
  }

  @override
  String nextUpPhaseChest(int count, String phase) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count niveles para el cofre de $phase',
      one: 'Falta 1 nivel para el cofre de $phase',
    );
    return '$_temp0';
  }

  @override
  String nextUpOutfit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count plumas para un nuevo atuendo',
      one: 'Falta 1 pluma para un nuevo atuendo',
    );
    return '$_temp0';
  }
}
