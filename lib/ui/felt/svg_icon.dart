import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// A design-system UI icon from assets/icons (24 px grid, currentColor).
class SvgIcon extends StatelessWidget {
  const SvgIcon(this.name, {super.key, this.size = 24, this.color});

  /// File name without extension, e.g. `pause`, `harp`.
  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}
