import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The Featherwell lockup (bird + wordmark), light or dark by theme.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.width = 160, required this.semanticLabel});

  final double width;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SvgPicture.asset(
      dark ? 'assets/brand/lockup-horizontal-dark.svg' : 'assets/brand/lockup-horizontal-light.svg',
      width: width,
      semanticsLabel: semanticLabel,
    );
  }
}
