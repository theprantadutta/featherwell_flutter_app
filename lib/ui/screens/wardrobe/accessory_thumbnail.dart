import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/cosmetics/catalog.dart';
import '../../../state/settings.dart';
import '../../asset_providers.dart';
import '../../birds/accessory_atlas.dart';

/// The rasterized item (with its colorway and pattern), cached per resolution.
final _thumbnailProvider =
    FutureProvider.family<
      AccessoryImage,
      ({String id, double pixelsPerUnit, bool bold})
    >(
      (ref, key) => AccessoryAtlas.load(
        cosmeticById(key.id)!,
        pixelsPerUnit: key.pixelsPerUnit,
        bold: key.bold,
      ),
    );

/// One catalog item drawn as it really looks: colorways and stitched patterns
/// included, fitted into [size].
class AccessoryThumbnail extends ConsumerWidget {
  const AccessoryThumbnail({super.key, required this.item, this.size = 56});

  final CosmeticItem item;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final bold = ref.watch(settingsProvider.select((s) => s.boldSilhouettes));
    final image = ref
        .watch(
          _thumbnailProvider((
            id: item.id,
            pixelsPerUnit: quantizePixelsPerUnit(size / 36 * dpr),
            bold: bold,
          )),
        )
        .value;
    return SizedBox.square(
      dimension: size,
      child: image == null ? null : CustomPaint(painter: _ThumbPainter(image)),
    );
  }
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter(this.image);
  final AccessoryImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final src = image.source;
    final scale = (size.width / src.width) < (size.height / src.height)
        ? size.width / src.width
        : size.height / src.height;
    final w = src.width * scale, h = src.height * scale;
    canvas.drawImageRect(
      image.image,
      src,
      Rect.fromLTWH((size.width - w) / 2, (size.height - h) / 2, w, h),
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_ThumbPainter old) => old.image != image;
}
