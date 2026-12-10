import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'felt_pressable.dart';
import 'stitch_border.dart';
import 'svg_icon.dart';

enum FeltButtonVariant { primary, secondary, quiet }

enum FeltButtonSize { regular, small }

/// Felt button: fill + hard edge (6 px, 2 px pressed) + soft shadow + stitch.
class FeltButton extends StatelessWidget {
  const FeltButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = FeltButtonVariant.primary,
    this.size = FeltButtonSize.regular,
    this.icon,
    this.onPressDown,
    this.expand = false,
    this.reduceMotion = false,
    this.busy = false,
    this.iconBusy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final FeltButtonVariant variant;
  final FeltButtonSize size;

  /// Optional leading icon name from assets/icons.
  final String? icon;
  final VoidCallback? onPressDown;
  final bool expand;
  final bool reduceMotion;

  /// Waiting on something (a store sheet): a spinner replaces the label, taps are ignored.
  final bool busy;

  /// A small spinner stands in for [icon] (e.g. an ad still loading); the button keeps its exact size.
  final bool iconBusy;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final enabled = onPressed != null;
    final (fill, edge, ink, stitch) = switch (variant) {
      _ when !enabled => (c.surfaceSunken, Colors.transparent, c.inkFaint, c.stitch),
      FeltButtonVariant.primary => (
          c.primary,
          c.primaryEdge,
          c.onPrimary,
          c.stitchOnColor.withValues(alpha: StitchSpec.onColorOpacity)
        ),
      FeltButtonVariant.secondary => (
          c.secondary,
          c.secondaryEdge,
          c.onSecondary,
          c.stitchOnColor.withValues(alpha: StitchSpec.onColorOpacity)
        ),
      FeltButtonVariant.quiet => (c.surfaceRaised, c.surfaceEdge, c.ink, c.stitch),
    };
    final small = size == FeltButtonSize.small;
    final height = small ? 44.0 : 56.0;
    final radius = small ? 16.0 : 20.0;
    final hPad = small ? 18.0 : 26.0;

    return FeltPressable(
      onPressed: busy ? null : onPressed,
      onPressDown: busy ? null : onPressDown,
      reduceMotion: reduceMotion,
      semanticLabel: label,
      builder: (context, depth) {
        final edgeH = enabled ? 6 - 4 * depth : 0.0;
        return Padding(
          padding: EdgeInsets.only(bottom: enabled ? 6 - edgeH : 0),
          child: Container(
            height: height,
            constraints: BoxConstraints(minWidth: expand ? double.infinity : 0),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                if (edgeH > 0) BoxShadow(color: edge, offset: Offset(0, edgeH)),
                if (enabled)
                  BoxShadow(
                    color: c.shadow,
                    offset: Offset(0, 10 - 7 * depth),
                    blurRadius: 18 - 12 * depth,
                  ),
              ],
            ),
            child: CustomPaint(
              foregroundPainter: StitchBorderPainter(
                  color: stitch, outerRadius: radius, inset: 5),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hPad),
                child: Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (busy)
                      SizedBox.square(
                        dimension: small ? 18 : 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: ink),
                      )
                    else ...[
                    if (icon != null) ...[
                      if (iconBusy)
                        SizedBox.square(
                          dimension: 22,
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: CircularProgressIndicator(strokeWidth: 2.4, color: ink),
                          ),
                        )
                      else
                        SvgIcon(icon!, size: 22, color: ink),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label,
                            maxLines: 1,
                            style: (small ? text.label : text.button)
                                .copyWith(color: ink)),
                      ),
                    ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Icon button, 52×52 by default (min touch 48): surface-raised, 5 px edge, stitch inset 5.
class FeltIconButton extends StatelessWidget {
  const FeltIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.onPressDown,
    this.round = false,
    this.reduceMotion = false,
    this.width = 52,
    this.height = 52,
  });

  final String icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final VoidCallback? onPressDown;
  final bool round;
  final bool reduceMotion;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final radius = round ? height / 2 : 18.0;
    // The icon grows with the button: 24 at the 52 default.
    final iconSize = 24 * height / 52;
    return FeltPressable(
      onPressed: onPressed,
      onPressDown: onPressDown,
      reduceMotion: reduceMotion,
      semanticLabel: semanticLabel,
      builder: (context, depth) {
        final edgeH = 5 - 3 * depth;
        return Padding(
          padding: EdgeInsets.only(bottom: 5 - edgeH),
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: c.surfaceRaised,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                BoxShadow(color: c.surfaceEdge, offset: Offset(0, edgeH)),
                BoxShadow(color: c.shadow, offset: const Offset(0, 6), blurRadius: 12),
              ],
            ),
            child: CustomPaint(
              foregroundPainter: StitchBorderPainter(
                  color: c.stitch, outerRadius: radius, inset: 5),
              child: Center(
                child: SvgIcon(icon,
                    size: iconSize, color: onPressed == null ? c.inkFaint : c.ink),
              ),
            ),
          ),
        );
      },
    );
  }
}
