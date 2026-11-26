import '../../../engine/model/level.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';

String speciesName(AppLocalizations l, Species s) => switch (s) {
      Species.robin => l.speciesRobin,
      Species.bluebird => l.speciesBluebird,
      Species.finch => l.speciesFinch,
      Species.parakeet => l.speciesParakeet,
      Species.cardinal => l.speciesCardinal,
      Species.owl => l.speciesOwl,
    };

String instrumentName(AppLocalizations l, Species s) => switch (s) {
      Species.robin => l.instrumentFlute,
      Species.bluebird => l.instrumentHarp,
      Species.finch => l.instrumentGlockenspiel,
      Species.parakeet => l.instrumentMarimba,
      Species.cardinal => l.instrumentStrings,
      Species.owl => l.instrumentClarinet,
    };

/// Personality from each species' rig.json.
String speciesPersonality(AppLocalizations l, Species s) => switch (s) {
      Species.robin => l.birdbookPersonalityCurious,
      Species.bluebird => l.birdbookPersonalityCalm,
      Species.finch => l.birdbookPersonalityEnergetic,
      Species.parakeet => l.birdbookPersonalityPlayful,
      Species.cardinal => l.birdbookPersonalityConfident,
      Species.owl => l.birdbookPersonalitySleepy,
    };

/// Ten real facts per species; the Birdbook rotates through them.
List<String> speciesFacts(AppLocalizations l, Species s) => switch (s) {
      Species.robin => [
          l.birdbookFactRobin,
          l.birdbookFactRobin2,
          l.birdbookFactRobin3,
          l.birdbookFactRobin4,
          l.birdbookFactRobin5,
          l.birdbookFactRobin6,
          l.birdbookFactRobin7,
          l.birdbookFactRobin8,
          l.birdbookFactRobin9,
          l.birdbookFactRobin10,
        ],
      Species.bluebird => [
          l.birdbookFactBluebird,
          l.birdbookFactBluebird2,
          l.birdbookFactBluebird3,
          l.birdbookFactBluebird4,
          l.birdbookFactBluebird5,
          l.birdbookFactBluebird6,
          l.birdbookFactBluebird7,
          l.birdbookFactBluebird8,
          l.birdbookFactBluebird9,
          l.birdbookFactBluebird10,
        ],
      Species.finch => [
          l.birdbookFactFinch,
          l.birdbookFactFinch2,
          l.birdbookFactFinch3,
          l.birdbookFactFinch4,
          l.birdbookFactFinch5,
          l.birdbookFactFinch6,
          l.birdbookFactFinch7,
          l.birdbookFactFinch8,
          l.birdbookFactFinch9,
          l.birdbookFactFinch10,
        ],
      Species.parakeet => [
          l.birdbookFactParakeet,
          l.birdbookFactParakeet2,
          l.birdbookFactParakeet3,
          l.birdbookFactParakeet4,
          l.birdbookFactParakeet5,
          l.birdbookFactParakeet6,
          l.birdbookFactParakeet7,
          l.birdbookFactParakeet8,
          l.birdbookFactParakeet9,
          l.birdbookFactParakeet10,
        ],
      Species.cardinal => [
          l.birdbookFactCardinal,
          l.birdbookFactCardinal2,
          l.birdbookFactCardinal3,
          l.birdbookFactCardinal4,
          l.birdbookFactCardinal5,
          l.birdbookFactCardinal6,
          l.birdbookFactCardinal7,
          l.birdbookFactCardinal8,
          l.birdbookFactCardinal9,
          l.birdbookFactCardinal10,
        ],
      Species.owl => [
          l.birdbookFactOwl,
          l.birdbookFactOwl2,
          l.birdbookFactOwl3,
          l.birdbookFactOwl4,
          l.birdbookFactOwl5,
          l.birdbookFactOwl6,
          l.birdbookFactOwl7,
          l.birdbookFactOwl8,
          l.birdbookFactOwl9,
          l.birdbookFactOwl10,
        ],
    };

String biomeName(AppLocalizations l, Biome b) => switch (b) {
      Biome.meadow => l.biomeMeadow,
      Biome.blossom => l.biomeBlossom,
      Biome.autumn => l.biomeAutumn,
    };
