import 'package:material_ui/material_ui.dart';

import '../../engine/model/phase.dart';

/// Sky colors per phase, matching the board scenery in assets/backgrounds/phases (tool/scenery/make_scenery.py).
final class PhaseSky {
  const PhaseSky(this.top, this.bottom, this.accent);
  final Color top;
  final Color bottom;

  /// The phase's signature color on the map (sun, kite, lanterns, aurora).
  final Color accent;
}

PhaseSky phaseSky(Phase phase, {required bool night}) =>
    switch ((phase, night)) {
      (Phase.hatchling, false) => const PhaseSky(
        Color(0xFFB9D3F2),
        Color(0xFFFFE6C9),
        Color(0xFFFFC66B),
      ),
      (Phase.hatchling, true) => const PhaseSky(
        Color(0xFF1B1F45),
        Color(0xFF4A4F86),
        Color(0xFFFFF2C8),
      ),
      (Phase.fledgling, false) => const PhaseSky(
        Color(0xFF5FB8F0),
        Color(0xFFDDF3FC),
        Color(0xFFFF6F61),
      ),
      (Phase.fledgling, true) => const PhaseSky(
        Color(0xFF16203F),
        Color(0xFF3B4C8A),
        Color(0xFFFFD98A),
      ),
      (Phase.songbird, false) => const PhaseSky(
        Color(0xFFF9C9DC),
        Color(0xFFFFF2F5),
        Color(0xFFF49AB8),
      ),
      (Phase.songbird, true) => const PhaseSky(
        Color(0xFF241A47),
        Color(0xFF5A4683),
        Color(0xFFFFF2D4),
      ),
      (Phase.chorus, false) => const PhaseSky(
        Color(0xFF9FC7E6),
        Color(0xFFF1F8F6),
        Color(0xFF7FB8F0),
      ),
      (Phase.chorus, true) => const PhaseSky(
        Color(0xFF14223F),
        Color(0xFF33507E),
        Color(0xFFFFCF7A),
      ),
      (Phase.flockLeader, false) => const PhaseSky(
        Color(0xFFF6C477),
        Color(0xFFFFEFCF),
        Color(0xFFE5653A),
      ),
      (Phase.flockLeader, true) => const PhaseSky(
        Color(0xFF1E1A33),
        Color(0xFF4F3B55),
        Color(0xFFFFB867),
      ),
      (Phase.maestro, false) => const PhaseSky(
        Color(0xFF8D7BC9),
        Color(0xFFFFE0A8),
        Color(0xFFFF9F5A),
      ),
      (Phase.maestro, true) => const PhaseSky(
        Color(0xFF0B1430),
        Color(0xFF24356A),
        Color(0xFF5BF0C0),
      ),
    };
