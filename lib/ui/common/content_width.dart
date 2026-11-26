import 'package:material_ui/material_ui.dart';

/// Centers menu content at a readable width on tablets (no effect on phones).
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = maxContentWidth,
  });

  static const maxContentWidth = 640.0;

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
