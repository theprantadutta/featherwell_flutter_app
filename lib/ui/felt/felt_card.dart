import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'stitch_border.dart';

/// Card: radius 22, surface fill, e1 elevation, optional stitched border.
class FeltCard extends StatelessWidget {
  const FeltCard({
    super.key,
    required this.child,
    this.stitched = false,
    this.padding = const EdgeInsets.all(16),
    this.radius = Radii.lg,
    this.color,
  });

  final Widget child;
  final bool stitched;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: Elevations.e1.shadows(c.surfaceEdge, c.shadow),
      ),
      child: CustomPaint(
        foregroundPainter: stitched
            ? StitchBorderPainter(color: c.stitch, outerRadius: radius)
            : null,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
