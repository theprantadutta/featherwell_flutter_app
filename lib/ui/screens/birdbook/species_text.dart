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

String speciesFact(AppLocalizations l, Species s) => switch (s) {
      Species.robin => l.birdbookFactRobin,
      Species.bluebird => l.birdbookFactBluebird,
      Species.finch => l.birdbookFactFinch,
      Species.parakeet => l.birdbookFactParakeet,
      Species.cardinal => l.birdbookFactCardinal,
      Species.owl => l.birdbookFactOwl,
    };

String biomeName(AppLocalizations l, Biome b) => switch (b) {
      Biome.meadow => l.biomeMeadow,
      Biome.blossom => l.biomeBlossom,
      Biome.autumn => l.biomeAutumn,
    };
