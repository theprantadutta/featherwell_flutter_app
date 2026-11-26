import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cosmetics/catalog.dart';
import '../felt/stitch_border.dart';
import '../theme/tokens.dart';
import 'bird_atlas.dart';

/// Placement data from accessories.json, in socket-local design units.
final class AccessoryShapeInfo {
  const AccessoryShapeInfo({required this.offset, required this.size, required this.layer});
  final Offset offset;
  final Size size;
  final String layer;
}

/// One rasterized catalog item: its image and the rect it covers in
/// socket-local design units (before the species socket scale).
final class AccessoryImage {
  AccessoryImage(this.item, this.image, this.rect);
  final CosmeticItem item;
  final ui.Image image;
  final Rect rect;
  Rect get source =>
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
}

/// Rasterizes catalog items once per (item, resolution, bold) so frames only
/// draw images. Colorways remap the shape's colors by lightness onto a biome
/// palette; patterns are stitched segments clipped to the shape.
abstract final class AccessoryAtlas {
  static final Map<String, Future<AccessoryImage>> _cache = {};
  static Map<String, AccessoryShapeInfo>? _info;

  static const _pad = 1.5;

  static Future<Map<String, AccessoryShapeInfo>> shapeInfo([AssetBundle? bundle]) async {
    final cached = _info;
    if (cached != null) return cached;
    final json = jsonDecode(await (bundle ?? rootBundle)
        .loadString('assets/birds/accessories/accessories.json')) as Map<String, dynamic>;
    return _info = {
      for (final e in json.entries)
        e.key: () {
          final m = e.value as Map<String, dynamic>;
          final o = m['offsetFromSocket'] as Map<String, dynamic>;
          final s = m['size'] as Map<String, dynamic>;
          return AccessoryShapeInfo(
            offset: Offset((o['x'] as num).toDouble(), (o['y'] as num).toDouble()),
            size: Size((s['w'] as num).toDouble(), (s['h'] as num).toDouble()),
            layer: m['layer'] as String,
          );
        }(),
    };
  }

  static Future<AccessoryImage> load(CosmeticItem item,
      {required double pixelsPerUnit, bool bold = false, AssetBundle? bundle}) {
    final key = '${item.id}@$pixelsPerUnit${bold ? 'b' : ''}';
    return _cache.putIfAbsent(key, () => _build(item, pixelsPerUnit, bold, bundle));
  }

  static Future<AccessoryImage> _build(
      CosmeticItem item, double ppu, bool bold, AssetBundle? bundle) async {
    final assets = bundle ?? rootBundle;
    final info = (await shapeInfo(assets))[item.shape.file]!;
    final svg = await assets.loadString('assets/birds/accessories/${item.shape.file}.svg');
    final mapper = _ItemColors(svg, item.colorway, bold);
    final picture = await vg.loadPicture(SvgStringLoader(svg, colorMapper: mapper), null);
    final rect = (info.offset & info.size).inflate(_pad);
    final w = (rect.width * ppu).ceil();
    final h = (rect.height * ppu).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(ppu)
      ..translate(_pad, _pad);
    final sx = info.size.width / picture.size.width;
    final sy = info.size.height / picture.size.height;
    canvas.saveLayer(null, Paint());
    canvas.save();
    canvas.scale(sx, sy);
    canvas.drawPicture(picture.picture);
    canvas.restore();
    if (item.pattern != Pattern.none) {
      _paintPattern(canvas, item, info.size);
    }
    canvas.restore();
    picture.picture.dispose();
    final image = await recorder.endRecording().toImage(math.max(1, w), math.max(1, h));
    return AccessoryImage(item, image, rect);
  }

  /// Stitched pattern overlay, kept inside the shape with srcATop.
  static void _paintPattern(Canvas canvas, CosmeticItem item, Size size) {
    final stitch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.1
      ..blendMode = BlendMode.srcATop
      ..color = const Color(0xE6FFF6E4);
    final fill = Paint()..blendMode = BlendMode.srcATop;
    final accent = _patternAccent(item);
    switch (item.pattern) {
      case Pattern.dots:
        for (var y = 2.5; y < size.height; y += 5) {
          final shift = ((y / 5).floor().isEven) ? 0.0 : 2.5;
          for (var x = 2.5 + shift; x < size.width; x += 5) {
            canvas.drawCircle(Offset(x, y), 1.1, fill..color = const Color(0xF2FFF6E4));
          }
        }
      case Pattern.stripes:
        final p = Path();
        for (var x = -size.height; x < size.width + size.height; x += 4.5) {
          p
            ..moveTo(x, size.height)
            ..lineTo(x + size.height, 0);
        }
        canvas.drawPath(p, fill..color = accent.withValues(alpha: 0.55));
        canvas.drawPath(dashPath(p, dash: 2.2, gap: 1.6), stitch);
      case Pattern.plaid:
        final bands = Paint()
          ..blendMode = BlendMode.srcATop
          ..color = accent.withValues(alpha: 0.4);
        for (var y = 2.0; y < size.height; y += 7) {
          canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2.4), bands);
        }
        for (var x = 2.0; x < size.width; x += 7) {
          canvas.drawRect(Rect.fromLTWH(x, 0, 2.4, size.height), bands);
        }
        final lines = Path();
        for (var y = 5.5; y < size.height; y += 7) {
          lines
            ..moveTo(0, y)
            ..lineTo(size.width, y);
        }
        for (var x = 5.5; x < size.width; x += 7) {
          lines
            ..moveTo(x, 0)
            ..lineTo(x, size.height);
        }
        canvas.drawPath(dashPath(lines, dash: 1.8, gap: 1.4), stitch);
      case Pattern.patchwork:
        const cell = 6.0;
        final colors = [accent, const Color(0xFFFFF6E4), _patternAccent(item, second: true)];
        for (var row = 0; row * cell < size.height; row++) {
          for (var col = 0; col * cell < size.width; col++) {
            // Staggered by row so patches read as a quilt, never as columns.
            final pick = (col + row * 2) % 4;
            if (pick == 3) continue;
            final r = Rect.fromLTWH(col * cell, row * cell, cell, cell);
            canvas.drawRect(r, fill..color = colors[pick].withValues(alpha: 0.7));
            canvas.drawPath(
                dashPath(Path()..addRect(r.deflate(1)), dash: 1.6, gap: 1.2), stitch);
          }
        }
      case Pattern.none:
        break;
    }
  }

  static Color _patternAccent(CosmeticItem item, {bool second = false}) => switch (item.pack) {
        OutfitPack.knits => second ? const Color(0xFF3E6FB0) : const Color(0xFF7A3B6E),
        OutfitPack.blooms => second ? const Color(0xFF4DBA66) : const Color(0xFFFFE066),
        OutfitPack.party => second ? const Color(0xFFFFE066) : const Color(0xFF7B5CE0),
        null => second ? const Color(0xFF3E9FE8) : const Color(0xFFE8506A),
      };

  /// Tests and memory pressure: drop every cached raster.
  static void clear() => _cache.clear();
}

/// Lightness-ranked palette swap for a colorway; Bold darkens the outline.
final class _ItemColors extends ColorMapper {
  _ItemColors(String svg, this.colorway, this.bold) {
    final found = RegExp(r'(fill|stroke)="#([0-9A-Fa-f]{6})"')
        .allMatches(svg)
        .map((m) => Color(int.parse('FF${m.group(2)}', radix: 16)))
        .toSet()
        .toList()
      ..sort((a, b) => a.computeLuminance().compareTo(b.computeLuminance()));
    _darkest = found.isEmpty ? null : found.first.toARGB32();
    if (colorway == Colorway.classic) return;
    _remap(found);
  }

  void _remap(List<Color> found) {
    final palette = _palettes[colorway]!;
    for (var i = 0; i < found.length; i++) {
      final t = found.length == 1 ? 0.5 : i / (found.length - 1);
      final slot = (t * (palette.length - 1)).round();
      _map[found[i].toARGB32()] = palette[slot];
    }
  }

  final Colorway colorway;
  final bool bold;
  final Map<int, Color> _map = {};
  late final int? _darkest;

  /// Dark to light, drawn from each biome's palette (night = moonlit meadow).
  static final Map<Colorway, List<Color>> _palettes = {
    Colorway.meadow: _biome('meadow', night: false),
    Colorway.blossom: _biome('blossom', night: false),
    Colorway.autumn: _biome('autumn', night: false),
    Colorway.night: [
      biomeTokens['meadow']!.night.skyTop,
      biomeTokens['meadow']!.night.skyBottom,
      biomeTokens['blossom']!.night.leaf,
      biomeTokens['meadow']!.night.glow ?? const Color(0xFFFFC56B),
      biomeTokens['meadow']!.night.orb,
    ],
  };

  static List<Color> _biome(String name, {required bool night}) {
    final p = night ? biomeTokens[name]!.night : biomeTokens[name]!.day;
    return [p.trunk2, p.leaf2, p.leaf, p.accent, p.accent2];
  }

  @override
  Color substitute(String? id, String elementName, String attributeName, Color color) {
    final argb = color.toARGB32();
    if (bold && attributeName == 'stroke' && argb == _darkest) return boldRimColor;
    return _map[argb] ?? color;
  }
}
