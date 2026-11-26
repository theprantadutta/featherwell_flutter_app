import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../engine/model/species.dart';
import '../../l10n/generated/app_localizations.dart';
import '../birds/bird_preview.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';

/// Loading (20a): a finch, six species dots pulsing in turn, and a line of copy.
class LoadingState extends StatefulWidget {
  const LoadingState({super.key});

  @override
  State<LoadingState> createState() => _LoadingStateState();
}

class _LoadingStateState extends State<LoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    return ColoredBox(
      color: c.bg,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BirdPreview(species: Species.finch, size: 120),
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < Species.values.length; i++)
                    _dot(speciesPalettes[Species.values[i].name]!.main, i),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context).loadingText,
                style: FeltTextStyles.of(context).body.copyWith(color: c.inkMuted)),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color, int i) {
    final phase = (_pulse.value * 6 - i) % 6;
    final lift = phase < 1 ? math.sin(phase * math.pi) : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Transform.translate(
        offset: Offset(0, -6 * lift),
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
