import 'package:material_ui/material_ui.dart';

import '../felt/stitch_border.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';

OverlayEntry? _current;

/// A short felt toast floating [bottom] px above the safe area, so callers
/// can keep it clear of their own controls (e.g. Home's Play button).
void showFeltSnack(BuildContext context, String message, {double bottom = 24}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _current?.remove();
  _current = null;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _FeltToast(
      message: message,
      bottom: bottom,
      onDone: () {
        if (_current == entry) _current = null;
        entry.remove();
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

class _FeltToast extends StatefulWidget {
  const _FeltToast({
    required this.message,
    required this.bottom,
    required this.onDone,
  });
  final String message;
  final double bottom;
  final VoidCallback onDone;

  @override
  State<_FeltToast> createState() => _FeltToastState();
}

class _FeltToastState extends State<_FeltToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 2400),
        )
        ..forward().whenComplete(() {
          if (mounted) widget.onDone();
        });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final media = MediaQuery.of(context);
    final reduce = media.disableAnimations;
    return Positioned(
      left: 24,
      right: 24,
      bottom: media.padding.bottom + widget.bottom,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final t = _c.value * 2400;
            final opacity = t < 200
                ? t / 200
                : (t > 2160 ? (2400 - t) / 240 : 1.0);
            final dy = reduce || t >= 240 ? 0.0 : 12 * (1 - t / 240);
            return Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.translate(offset: Offset(0, dy), child: child),
            );
          },
          child: Center(
            child: Material(
              type: MaterialType.transparency,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surfaceRaised,
                  borderRadius: BorderRadius.circular(Radii.md),
                  boxShadow: Elevations.e2.shadows(c.surfaceEdge, c.shadow),
                ),
                child: CustomPaint(
                  foregroundPainter: StitchBorderPainter(
                    color: c.stitch,
                    outerRadius: Radii.md,
                    inset: 5,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 13),
                    child: Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: text.body.copyWith(
                        color: c.ink,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
