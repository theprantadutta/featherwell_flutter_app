import '../../engine/model/phase.dart';
import '../../l10n/generated/app_localizations.dart';

String phaseName(AppLocalizations l, Phase phase) => switch (phase) {
      Phase.hatchling => l.phaseHatchling,
      Phase.fledgling => l.phaseFledgling,
      Phase.songbird => l.phaseSongbird,
      Phase.chorus => l.phaseChorus,
      Phase.flockLeader => l.phaseFlockLeader,
      Phase.maestro => l.phaseMaestro,
    };

String phaseTagline(AppLocalizations l, Phase phase) => switch (phase) {
      Phase.hatchling => l.phaseTaglineHatchling,
      Phase.fledgling => l.phaseTaglineFledgling,
      Phase.songbird => l.phaseTaglineSongbird,
      Phase.chorus => l.phaseTaglineChorus,
      Phase.flockLeader => l.phaseTaglineFlockLeader,
      Phase.maestro => l.phaseTaglineMaestro,
    };

/// Level [id]'s place within its phase, counted from 1.
int placeInPhase(Phase phase, int id) => id - phase.first + 1;
