import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'svg_icon.dart';

/// One choice in a [FeltSegmented].
final class FeltSegment<T> {
  const FeltSegment({required this.value, required this.label, this.icon});
  final T value;
  final String label;
  final String? icon;
}

/// Felt segmented control: surface-sunken container (radius 14, padding 4),
/// 36 px segments (radius 10); the selected one is surface-raised with a 3 px edge.
class FeltSegmented<T> extends StatelessWidget {
  const FeltSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<FeltSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceSunken,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                selected: s.value == selected,
                button: true,
                label: s.label,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(s.value),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      height: 36,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: s.value == selected
                          ? BoxDecoration(
                              color: c.surfaceRaised,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(color: c.surfaceEdge, offset: const Offset(0, 3)),
                              ],
                            )
                          : null,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (s.icon != null) ...[
                              SvgIcon(s.icon!, size: 16, color: c.ink),
                              const SizedBox(width: 6),
                            ],
                            Text(s.label,
                                maxLines: 1,
                                style: text.label.copyWith(fontSize: 14, color: c.ink)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
