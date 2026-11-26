import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/cosmetics/catalog.dart';
import '../../engine/model/species.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/share/share_links.dart';
import '../birds/bird_preview.dart';
import '../common/brand_logo.dart';
import '../felt/stitch_border.dart';
import '../felt/svg_icon.dart';
import '../felt/instrument_tray.dart';
import '../screens/birdbook/species_text.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';

/// The felt "bird card" shared from the species page: bird in its outfit,
/// name, instrument and the Featherwell name.
class BirdCard extends StatelessWidget {
  const BirdCard({super.key, required this.species, this.outfit = const {}});

  final Species species;
  final Map<AccessorySlot, CosmeticItem> outfit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final palette = speciesPalettes[species.name]!;
    return CustomPaint(
      foregroundPainter:
          StitchBorderPainter(color: c.stitch, outerRadius: Radii.xl, inset: 7),
      child: Container(
        width: 320,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(Radii.xl),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: palette.light.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(Radii.lg),
              ),
              child: Center(
                child: BirdPreview(
                    species: species, outfit: outfit, size: 160, animate: false),
              ),
            ),
            const SizedBox(height: 14),
            Text(speciesName(l10n, species), style: text.display),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration:
                      BoxDecoration(color: palette.main, shape: BoxShape.circle),
                  child: Center(
                    child: SvgIcon(instrumentIcons[species]!,
                        size: 16, color: const Color(0xFFFFFFFF)),
                  ),
                ),
                const SizedBox(width: 8),
                Text(instrumentName(l10n, species), style: text.headline),
              ],
            ),
            const SizedBox(height: 14),
            BrandLockup(width: 150, semanticLabel: l10n.shareCardFooter),
          ],
        ),
      ),
    );
  }
}

/// Renders the card behind [boundaryKey] to a PNG and opens the share sheet.
Future<void> shareBirdCard(
  GlobalKey boundaryKey, {
  required Species species,
  required AppLocalizations l10n,
}) async {
  final boundary =
      boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return;
  final image = await boundary.toImage(pixelRatio: 3);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) return;
  final link = shareLink('birdcard');
  await SharePlus.instance.share(
    ShareParams(
      text: l10n.shareBirdText(speciesName(l10n, species), link),
      files: [
        XFile.fromData(
          data.buffer.asUint8List(),
          mimeType: 'image/png',
          name: 'featherwell-${species.name}.png',
        ),
      ],
    ),
  );
}
