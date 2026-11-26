import 'package:material_ui/material_ui.dart';

import '../../engine/model/species.dart';
import '../birds/bird_preview.dart';
import '../felt/felt_button.dart';
import '../theme/app_theme.dart';

/// Empty state (20b): a resting owl, a title, a line of body copy and an
/// optional call to action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BirdPreview(species: Species.owl, size: 110, animate: false),
          const SizedBox(height: 12),
          Text(title, style: text.title, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(body,
              style: text.body.copyWith(color: c.inkMuted),
              textAlign: TextAlign.center),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            FeltButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
