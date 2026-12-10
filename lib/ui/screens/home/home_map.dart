import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../engine/model/level.dart';
import '../../../engine/model/phase.dart';
import '../../../engine/model/species.dart';
import '../../felt/stitch_border.dart';
import '../../theme/phase_palette.dart';
import '../../theme/tokens.dart';

/// Where every level node sits on the scrolling map. Distances are measured
/// from the bottom of the map (level 1 is at the bottom).
final class HomeMapGeometry {
  HomeMapGeometry({
    required this.width,
    required this.levels,
    required this.topPad,
    required this.bottomPad,
  });

  static const spacing = 78.0;

  /// The path keeps a phone-width swing on tablets; scenery fills the sides.
  static const maxPathSpan = 440.0;

  final double width;
  final int levels;
  final double topPad;
  final double bottomPad;

  double get height => topPad + bottomPad + (levels - 1) * spacing;

  double get pathSpan => math.min(width, maxPathSpan);

  /// Node center: dx from the left, dy from the bottom.
  Offset nodeCenter(int id) => Offset(
    width / 2 + math.sin((id - 1) * 0.72) * pathSpan * 0.27,
    bottomPad + (id - 1) * spacing,
  );

  /// Converts a from-bottom distance to a from-top position.
  double yTop(double fromBottom) => height - fromBottom;

  static int firstLevel(Biome b) => switch (b) {
    Biome.meadow => 1,
    Biome.blossom => 31,
    Biome.autumn => 81,
  };

  /// Where a biome's band begins (from the bottom).
  double bandStart(Biome b) =>
      b == Biome.meadow ? 0 : nodeCenter(firstLevel(b)).dy - spacing / 2;

  double bandEnd(Biome b) => switch (b) {
    Biome.meadow => bandStart(Biome.blossom),
    Biome.blossom => bandStart(Biome.autumn),
    Biome.autumn => height,
  };

  /// A biome's band in top-down map coordinates.
  Rect band(Biome b) =>
      Rect.fromLTRB(0, yTop(bandEnd(b)), width, yTop(bandStart(b)));

  /// A phase's stretch of the map in top-down coordinates (each phase has its own sky).
  Rect phaseBand(Phase p) {
    final start = p == Phase.hatchling
        ? 0.0
        : nodeCenter(p.first).dy - spacing / 2;
    final next = p.next;
    final end = next == null ? height : nodeCenter(next.first).dy - spacing / 2;
    return Rect.fromLTRB(0, yTop(end), width, yTop(start));
  }

  /// The biome at a from-bottom distance (for ambience while scrolling).
  Biome biomeAt(double fromBottom) {
    if (fromBottom >= bandStart(Biome.autumn)) return Biome.autumn;
    if (fromBottom >= bandStart(Biome.blossom)) return Biome.blossom;
    return Biome.meadow;
  }

  /// Scroll offset (reverse scroll view) that centers [id] in the viewport.
  double scrollOffsetFor(int id, double viewport) =>
      nodeCenter(id).dy - viewport / 2;
}

/// A Birdbook bird resting beside the path (top-down map coordinates).
final class HomePerch {
  const HomePerch(this.species, this.at, {required this.facesLeft});
  final Species species;
  final Offset at;
  final bool facesLeft;
}

/// One drawable piece of scenery with its bounds, so tiles skip what they
/// can't see.
final class _Decor {
  _Decor(this.bounds, this.draw);
  final Rect bounds;
  final void Function(Canvas canvas) draw;
}

/// The whole map's scenery, built once per size/theme/progress: biome skies,
/// sun or moon, felt clouds, hills with trees and flowers, cloud banks between
/// biomes, mist over locked biomes and the stitched ribbon path.
final class HomeScene {
  HomeScene({
    required this.geometry,
    required this.night,
    required this.current,
    required this.discovered,
  }) {
    _build(discovered);
  }

  final HomeMapGeometry geometry;
  final bool night;
  final int current;
  final Set<Species> discovered;

  late final Shader _sky;
  final List<_Decor> _back = [];
  final List<_Decor> _front = [];
  final List<HomePerch> perches = [];

  bool locked(Biome b) => current < HomeMapGeometry.firstLevel(b);

  BiomePalette _palette(Biome b) {
    final t = biomeTokens[b.name]!;
    if (night) return t.night;
    return b == Biome.meadow ? _skyTealHills(t.day) : t.day;
  }

  /// Daytime meadow hills in sky teal on Home (owner's choice); leaves stay green.
  static BiomePalette _skyTealHills(BiomePalette p) => BiomePalette(
    skyTop: p.skyTop,
    skyBottom: p.skyBottom,
    orb: p.orb,
    orb2: p.orb2,
    cloud: p.cloud,
    far: const Color(0xFFA6DEE3),
    far2: const Color(0xFF95D4DB),
    mid: const Color(0xFF7CC6CF),
    near: const Color(0xFF63B5C1),
    trunk: p.trunk,
    trunk2: p.trunk2,
    leaf: p.leaf,
    leaf2: p.leaf2,
    accent: p.accent,
    accent2: p.accent2,
    stitch: const Color(0xFFE6F7F8),
    glow: p.glow,
  );

  void _build(Set<Species> discovered) {
    final g = geometry;
    _sky = _skyShader();
    for (final b in Biome.values) {
      final rnd = math.Random(b.index * 7919 + (night ? 101 : 17));
      final band = g.band(b);
      final p = _palette(b);
      if (night) _stars(band, rnd);
      _clouds(band, p, rnd);
      _hills(band, p, b, rnd);
    }
    _pathside();
    _ground();
    for (final b in [Biome.blossom, Biome.autumn]) {
      _cloudBank(g.band(b).bottom, _palette(b), math.Random(b.index * 31));
    }
    _phaseMotifs();
    _path();
    for (final b in Biome.values) {
      if (locked(b)) _mist(g.band(b));
    }
    _placePerches(discovered);
  }

  // Each phase paints its own sky, blending softly into the next, so scrolling up reads as a day going by.
  Shader _skyShader() {
    final g = geometry;
    final colors = <Color>[];
    final stops = <double>[];
    for (final ph in Phase.values.reversed) {
      final band = g.phaseBand(ph);
      final sky = phaseSky(ph, night: night);
      final blend = math.min(140.0, band.height * 0.18);
      colors
        ..add(sky.top)
        ..add(sky.bottom);
      stops
        ..add(
          ((band.top + (ph == Phase.maestro ? 0 : blend)) / g.height).clamp(
            0,
            1,
          ),
        )
        ..add(
          ((band.bottom - (ph == Phase.hatchling ? 0 : blend)) / g.height)
              .clamp(0, 1),
        );
    }
    return ui.Gradient.linear(Offset.zero, Offset(0, g.height), colors, stops);
  }

  // One signature motif per phase in its sky, beside the path (the fixed sun or moon stays in paintSky).
  void _phaseMotifs() {
    final g = geometry;
    for (final ph in Phase.values) {
      final band = g.phaseBand(ph);
      final sky = phaseSky(ph, night: night);
      final rnd = math.Random(ph.index * 977 + (night ? 5 : 3));
      final side = ph.index.isEven ? 0.16 : 0.84;
      final at = Offset(g.width * side, band.top + band.height * 0.3);
      switch ((ph, night)) {
        case (Phase.hatchling, false):
          _sparkles(band, rnd, Colors.white, 14);
        case (Phase.hatchling, true):
          _fireflyDots(band, rnd, sky.accent, 16);
        case (Phase.fledgling, false):
          _kite(at, sky.accent);
        case (Phase.fledgling, true):
          _lanternString(
            Offset(g.width * 0.1, at.dy),
            Offset(g.width * 0.9, at.dy + 30),
            sky.accent,
          );
        case (Phase.songbird, _):
          _petals(band, rnd, night ? const Color(0xFFE7B8D4) : sky.accent, 18);
        case (Phase.chorus, false):
          _rainbow(
            Offset(g.width / 2, band.top + band.height * 0.62),
            math.min(g.width * 0.42, 210),
          );
        case (Phase.chorus, true):
          _floatingLanterns(band, rnd, sky.accent, 7);
        case (Phase.flockLeader, false):
          _leaves(band, rnd, 18);
        case (Phase.flockLeader, true):
          _mistWisps(band, const Color(0xFFD7C7E3));
        case (Phase.maestro, false):
          _notes(band, rnd, const Color(0xFFFFF1E0), 6);
        case (Phase.maestro, true):
          _aurora(band);
      }
    }
  }

  static Path _star(Offset p, double r) => Path()
    ..moveTo(p.dx, p.dy - r)
    ..lineTo(p.dx + r * 0.25, p.dy - r * 0.25)
    ..lineTo(p.dx + r, p.dy)
    ..lineTo(p.dx + r * 0.25, p.dy + r * 0.25)
    ..lineTo(p.dx, p.dy + r)
    ..lineTo(p.dx - r * 0.25, p.dy + r * 0.25)
    ..lineTo(p.dx - r, p.dy)
    ..lineTo(p.dx - r * 0.25, p.dy - r * 0.25)
    ..close();

  void _sparkles(Rect band, math.Random rnd, Color color, int n) {
    final pts = [
      for (var i = 0; i < n; i++)
        Offset(
          rnd.nextDouble() * band.width,
          band.top + rnd.nextDouble() * band.height * 0.7,
        ),
    ];
    final paint = Paint()..color = color.withValues(alpha: 0.85);
    _add(_back, band, (c) {
      for (final p in pts) {
        c.drawPath(_star(p, 4), paint);
      }
    });
  }

  void _fireflyDots(Rect band, math.Random rnd, Color color, int n) {
    final pts = [
      for (var i = 0; i < n; i++)
        Offset(
          rnd.nextDouble() * band.width,
          band.top + rnd.nextDouble() * band.height,
        ),
    ];
    final dot = Paint()..color = const Color(0xFFFFF8DC);
    _add(_back, band, (c) {
      for (final p in pts) {
        c.drawCircle(
          p,
          9,
          Paint()
            ..shader = ui.Gradient.radial(p, 9, [
              color.withValues(alpha: 0.6),
              color.withValues(alpha: 0),
            ]),
        );
        c.drawCircle(p, 1.6, dot);
      }
    });
  }

  void _kite(Offset at, Color color) {
    final kite = Path()
      ..moveTo(at.dx, at.dy - 26)
      ..lineTo(at.dx + 18, at.dy)
      ..lineTo(at.dx, at.dy + 30)
      ..lineTo(at.dx - 18, at.dy)
      ..close();
    final spars = Path()
      ..moveTo(at.dx, at.dy - 26)
      ..lineTo(at.dx, at.dy + 30)
      ..moveTo(at.dx - 18, at.dy)
      ..lineTo(at.dx + 18, at.dy);
    final tail = Path()..moveTo(at.dx, at.dy + 30);
    for (var i = 1; i < 12; i++) {
      tail.lineTo(at.dx + math.sin(i * 0.9) * 12, at.dy + 30 + i * 10);
    }
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    _add(
      _back,
      Rect.fromCenter(center: at + const Offset(0, 50), width: 80, height: 180),
      (c) {
        c.drawPath(kite, Paint()..color = color);
        c.drawPath(spars, line..color = Colors.white.withValues(alpha: 0.7));
        c.drawPath(tail, line..color = const Color(0xFF5B6B8C));
      },
    );
  }

  void _lanternString(Offset a, Offset b, Color color) {
    final mid = Offset((a.dx + b.dx) / 2, math.max(a.dy, b.dy) + 40);
    final wire = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);
    final metrics = wire.computeMetrics().first;
    final lamps = [
      for (var i = 1; i < 8; i++)
        metrics.getTangentForOffset(metrics.length * i / 8)!.position,
    ];
    final wirePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFF6E5A8A);
    _add(_back, Rect.fromPoints(a, b).inflate(70), (c) {
      c.drawPath(wire, wirePaint);
      for (final p in lamps) {
        final lamp = p + const Offset(0, 9);
        c.drawCircle(
          lamp,
          20,
          Paint()
            ..shader = ui.Gradient.radial(lamp, 20, [
              color.withValues(alpha: 0.55),
              color.withValues(alpha: 0),
            ]),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: lamp, width: 9, height: 12),
            const Radius.circular(3),
          ),
          Paint()..color = color,
        );
      }
    });
  }

  static final Path _petalShape = Path()
    ..moveTo(0, 0)
    ..cubicTo(-3.2, -2.4, -2.6, -6.4, 0, -7)
    ..cubicTo(2.6, -6.4, 3.2, -2.4, 0, 0)
    ..close();

  static final Path _leafShape = Path()
    ..moveTo(0, -7)
    ..quadraticBezierTo(5.5, -1, 0, 7)
    ..quadraticBezierTo(-5.5, -1, 0, -7)
    ..close();

  void _scatter(
    Rect band,
    math.Random rnd,
    int n,
    Path shape,
    List<Color> colors,
    double scale,
  ) {
    final items = [
      for (var i = 0; i < n; i++)
        (
          Offset(
            rnd.nextDouble() * band.width,
            band.top + rnd.nextDouble() * band.height * 0.8,
          ),
          rnd.nextDouble() * math.pi * 2,
          colors[i % colors.length],
        ),
    ];
    _add(_back, band, (c) {
      for (final (p, a, color) in items) {
        c.save();
        c.translate(p.dx, p.dy);
        c.rotate(a);
        c.scale(scale);
        c.drawPath(shape, Paint()..color = color);
        c.restore();
      }
    });
  }

  void _petals(Rect band, math.Random rnd, Color color, int n) => _scatter(
    band,
    rnd,
    n,
    _petalShape,
    [color.withValues(alpha: 0.85), Colors.white.withValues(alpha: 0.8)],
    1.4,
  );

  void _leaves(Rect band, math.Random rnd, int n) =>
      _scatter(band, rnd, n, _leafShape, const [
        Color(0xFFE5653A),
        Color(0xFFF2A23E),
        Color(0xFFC9452E),
        Color(0xFFE8C24E),
      ], 1.3);

  void _rainbow(Offset center, double r) {
    const colors = [
      Color(0xFFFF8A8A),
      Color(0xFFFFB86B),
      Color(0xFFFFE07A),
      Color(0xFF8FD48A),
      Color(0xFF7FB8F0),
      Color(0xFFA99AE8),
    ];
    _add(_back, Rect.fromCircle(center: center, radius: r + 10), (c) {
      for (var i = 0; i < colors.length; i++) {
        c.drawArc(
          Rect.fromCircle(center: center, radius: r - i * 8),
          math.pi,
          math.pi,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8
            ..color = colors[i].withValues(alpha: 0.5),
        );
      }
    });
  }

  void _floatingLanterns(Rect band, math.Random rnd, Color color, int n) {
    final pts = [
      for (var i = 0; i < n; i++)
        Offset(
          rnd.nextDouble() * band.width,
          band.top + band.height * (0.15 + rnd.nextDouble() * 0.6),
        ),
    ];
    final body = Paint()..color = color;
    _add(_back, band, (c) {
      for (final p in pts) {
        c.drawCircle(
          p,
          24,
          Paint()
            ..shader = ui.Gradient.radial(p, 24, [
              color.withValues(alpha: 0.5),
              color.withValues(alpha: 0),
            ]),
        );
        c.drawPath(
          Path()
            ..moveTo(p.dx - 6, p.dy + 7)
            ..lineTo(p.dx + 6, p.dy + 7)
            ..lineTo(p.dx + 4.5, p.dy - 6)
            ..lineTo(p.dx - 4.5, p.dy - 6)
            ..close(),
          body,
        );
      }
    });
  }

  void _mistWisps(Rect band, Color color) {
    _add(_back, band, (c) {
      for (final f in [0.25, 0.5, 0.75]) {
        final y = band.top + band.height * f;
        final r = Rect.fromLTWH(-20, y - 26, band.width + 40, 52);
        c.drawRect(
          r,
          Paint()
            ..shader = ui.Gradient.linear(
              r.topCenter,
              r.bottomCenter,
              [
                color.withValues(alpha: 0),
                color.withValues(alpha: 0.16),
                color.withValues(alpha: 0),
              ],
              [0, 0.5, 1],
            ),
        );
      }
    });
  }

  void _notes(Rect band, math.Random rnd, Color color, int n) {
    final pts = [
      for (var i = 0; i < n; i++)
        Offset(
          rnd.nextDouble() * band.width,
          band.top + band.height * (0.1 + rnd.nextDouble() * 0.6),
        ),
    ];
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.9);
    final fill = Paint()..color = color.withValues(alpha: 0.9);
    _add(_back, band, (c) {
      for (final p in pts) {
        c.drawOval(Rect.fromCenter(center: p, width: 11, height: 8), fill);
        c.drawPath(
          Path()
            ..moveTo(p.dx + 5, p.dy)
            ..lineTo(p.dx + 5, p.dy - 20)
            ..quadraticBezierTo(p.dx + 14, p.dy - 15, p.dx + 12, p.dy - 9),
          stroke,
        );
      }
    });
  }

  void _aurora(Rect band) {
    const colors = [Color(0xFF5BF0C0), Color(0xFF9E7BFF), Color(0xFF5BF0C0)];
    _add(_back, band, (c) {
      for (var k = 0; k < 3; k++) {
        final y0 = band.top + band.height * (0.18 + k * 0.17);
        final ribbon = Path()..moveTo(-10, y0);
        for (double x = -10; x <= band.width + 10; x += 10) {
          ribbon.lineTo(x, y0 + 30 * math.sin(x / 70 + k * 2));
        }
        for (double x = band.width + 10; x >= -10; x -= 10) {
          ribbon.lineTo(
            x,
            y0 +
                30 * math.sin(x / 70 + k * 2) +
                38 -
                k * 8 +
                8 * math.sin(x / 40),
          );
        }
        ribbon.close();
        c.drawPath(
          ribbon,
          Paint()
            ..shader = ui.Gradient.linear(
              Offset(0, y0),
              Offset(band.width, y0),
              [
                colors[k].withValues(alpha: 0),
                colors[k].withValues(alpha: 0.4),
                colors[k].withValues(alpha: 0),
              ],
              [0, 0.5, 1],
            ),
        );
      }
    });
  }

  void _add(List<_Decor> layer, Rect bounds, void Function(Canvas) draw) =>
      layer.add(_Decor(bounds, draw));

  void _stars(Rect band, math.Random rnd) {
    final count = (band.height / 34).round();
    final dots = <Offset>[];
    final sizes = <double>[];
    for (var i = 0; i < count; i++) {
      dots.add(
        Offset(
          rnd.nextDouble() * band.width,
          band.top + rnd.nextDouble() * band.height,
        ),
      );
      sizes.add(0.8 + rnd.nextDouble() * 1.5);
    }
    final paint = Paint()..color = const Color(0xFFFFF6D8);
    for (var i = 0; i < dots.length; i++) {
      final d = dots[i];
      final s = sizes[i];
      final alpha = 0.45 + (i % 5) * 0.11;
      final sparkle = i % 9 == 0;
      _add(_back, Rect.fromCircle(center: d, radius: 8), (c) {
        paint.color = const Color(0xFFFFF6D8).withValues(alpha: alpha);
        if (sparkle) {
          final r = s * 3.2;
          final path = Path()
            ..moveTo(d.dx, d.dy - r)
            ..quadraticBezierTo(d.dx, d.dy, d.dx + r, d.dy)
            ..quadraticBezierTo(d.dx, d.dy, d.dx, d.dy + r)
            ..quadraticBezierTo(d.dx, d.dy, d.dx - r, d.dy)
            ..quadraticBezierTo(d.dx, d.dy, d.dx, d.dy - r);
          c.drawPath(path, paint);
        } else {
          c.drawCircle(d, s, paint);
        }
      });
    }
  }

  Path _cloudShape(Offset at, double s) {
    var path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: at + Offset(0, 8 * s),
            width: 92 * s,
            height: 26 * s,
          ),
          Radius.circular(13 * s),
        ),
      );
    for (final (dx, dy, r) in const [
      (-24.0, 2.0, 17.0),
      (0.0, -8.0, 23.0),
      (24.0, 0.0, 18.0),
    ]) {
      path = Path.combine(
        PathOperation.union,
        path,
        Path()..addOval(
          Rect.fromCircle(center: at + Offset(dx * s, dy * s), radius: r * s),
        ),
      );
    }
    return path;
  }

  void _cloud(List<_Decor> layer, Offset at, double s, Color color) {
    final shape = _cloudShape(at, s);
    final inner = shape.transform(
      (Matrix4.identity()
            ..translateByDouble(at.dx, at.dy, 0, 1)
            ..scaleByDouble(0.8, 0.72, 1, 1)
            ..translateByDouble(-at.dx, -at.dy, 0, 1))
          .storage,
    );
    final stitch = dashPath(inner, dash: 5, gap: 4);
    final fill = Paint()..color = color;
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: night ? 0.10 : 0.05);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = (night ? Colors.white : const Color(0xFFB9D6EE)).withValues(
        alpha: night ? 0.25 : 0.7,
      );
    final bounds = shape.getBounds().inflate(6);
    _add(layer, bounds, (c) {
      c.save();
      c.translate(0, 4 * s);
      c.drawPath(shape, shadow);
      c.restore();
      c.drawPath(shape, fill);
      c.drawPath(stitch, line);
    });
  }

  void _clouds(Rect band, BiomePalette p, math.Random rnd) {
    final g = geometry;
    final cloud = p.cloud.withValues(alpha: night ? 0.55 : 0.92);
    final side = (g.width - g.pathSpan) / 2;
    var left = rnd.nextBool();
    for (
      var y = band.top + 140;
      y < band.bottom - 120;
      y += 300 + rnd.nextDouble() * 180
    ) {
      final s = 0.7 + rnd.nextDouble() * 0.5;
      final x = left
          ? side * 0.5 + 30 + rnd.nextDouble() * 60
          : g.width - side * 0.5 - 30 - rnd.nextDouble() * 60;
      _cloud(_back, Offset(x, y), s, cloud);
      if (g.width > 700 && rnd.nextBool()) {
        final x2 = left ? side * 0.25 + 40 : g.width - side * 0.25 - 40;
        _cloud(_back, Offset(x2, y + 90), s * 0.8, cloud);
      }
      left = !left;
    }
  }

  void _hills(Rect band, BiomePalette p, Biome b, math.Random rnd) {
    final g = geometry;
    final side = (g.width - g.pathSpan) / 2;
    final reach = side + g.pathSpan * (g.width > 700 ? 0.36 : 0.46);
    var leftFirst = rnd.nextBool();
    for (
      var y = band.top + 300;
      y < band.bottom - 60;
      y += 330 + rnd.nextDouble() * 130
    ) {
      for (final left in [
        leftFirst,
        if (rnd.nextDouble() < (g.width > 700 ? 0.3 : 0.2)) !leftFirst,
      ]) {
        _mound(
          left: left,
          y: y,
          reach: reach * (0.8 + rnd.nextDouble() * 0.25),
          p: p,
          b: b,
          rnd: rnd,
        );
      }
      leftFirst = !leftFirst;
    }
  }

  /// Felt hills rising from one edge (several staggered bumps when the side is
  /// wide); their bodies fade into the sky below.
  void _mound({
    required bool left,
    required double y,
    required double reach,
    required BiomePalette p,
    required Biome b,
    required math.Random rnd,
  }) {
    final n = math.max(1, (reach / 230).round());
    final seg = reach / n;
    for (var i = n - 1; i >= 0; i--) {
      final x0 = i == 0
          ? (n == 1 ? -seg * 0.3 : -seg * 0.7)
          : i * seg - seg * 0.45;
      final x1 = (i + 1) * seg + seg * 0.15;
      _bump(
        left: left,
        y: y + (i.isOdd ? 38 : 0) + rnd.nextDouble() * 14,
        x0: x0,
        x1: x1,
        p: p,
        b: b,
        rnd: rnd,
      );
    }
  }

  void _bump({
    required bool left,
    required double y,
    required double x0,
    required double x1,
    required BiomePalette p,
    required Biome b,
    required math.Random rnd,
  }) {
    final g = geometry;
    final w = g.width;
    final span = x1 - x0;
    final rise = 60 + rnd.nextDouble() * 30;
    const depth = 100.0;
    double ex(double x) => left ? x : w - x;
    Path hill(double lift, double grow) {
      final a = x0 - grow, z = x1 + grow, m = (a + z) / 2, sw = z - a;
      return Path()
        ..moveTo(ex(a), y + depth)
        ..cubicTo(
          ex(a + sw * 0.12),
          y - rise * 0.25 - lift,
          ex(a + sw * 0.26),
          y - rise - lift,
          ex(m),
          y - rise - lift,
        )
        ..cubicTo(
          ex(z - sw * 0.26),
          y - rise - lift,
          ex(z - sw * 0.12),
          y - rise * 0.25 - lift,
          ex(z),
          y + depth,
        )
        ..close();
    }

    final far = hill(22, span * 0.06);
    final near = hill(0, 0);
    Paint body(Color color) => Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, y - rise - 22),
        Offset(0, y + depth),
        [color, color, color.withValues(alpha: 0)],
        [0, 0.42, 1],
      );
    final farPaint = body(p.far);
    final nearPaint = body(p.mid);
    final m = (x0 + x1) / 2;
    final ridge = Path()
      ..moveTo(ex(x0 + span * 0.1), y - rise * 0.35 + 8)
      ..cubicTo(
        ex(x0 + span * 0.24),
        y - rise + 8,
        ex(x0 + span * 0.3),
        y - rise + 8,
        ex(m),
        y - rise + 8,
      )
      ..cubicTo(
        ex(x1 - span * 0.3),
        y - rise + 8,
        ex(x1 - span * 0.24),
        y - rise + 8,
        ex(x1 - span * 0.1),
        y - rise * 0.35 + 8,
      );
    final stitch = dashPath(ridge, dash: 8, gap: 6);
    final stitchPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = p.stitch.withValues(alpha: night ? 0.5 : 0.75);
    final bounds = far.getBounds().inflate(4);
    _add(_back, bounds, (c) {
      c.drawPath(far, farPaint);
      c.drawPath(near, nearPaint);
      c.drawPath(stitch, stitchPaint);
    });

    // Trees along the crest, flowers and props on the slope.
    double crestY(double x) {
      final t = ((x - x0) / span).clamp(0.0, 1.0);
      return y - rise * math.pow(math.sin(t * math.pi), 0.6) + 8;
    }

    final visible0 = math.max(x0, 0.0);
    final usable = x1 - visible0;
    final trees = math.max(1, (usable / 70).floor());
    for (var i = 0; i < trees; i++) {
      final x =
          visible0 +
          usable * ((i + 0.5) / trees) +
          (rnd.nextDouble() - 0.5) * 20;
      _tree(
        Offset(ex(x), crestY(x)),
        0.85 + rnd.nextDouble() * 0.35,
        p,
        b,
        rnd,
      );
    }
    final props = 2 + (usable / 60).floor();
    for (var i = 0; i < props; i++) {
      final x = visible0 + usable * rnd.nextDouble();
      _prop(Offset(ex(x), crestY(x) + 16 + rnd.nextDouble() * 30), p, b, rnd);
    }
    if (night && rnd.nextDouble() < 0.45) {
      final x = visible0 + usable * (0.3 + rnd.nextDouble() * 0.4);
      _lantern(Offset(ex(x), crestY(x) + 6), p);
    }
  }

  void _tree(Offset base, double s, BiomePalette p, Biome b, math.Random rnd) {
    final trunk = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: base + Offset(0, -16 * s),
        width: 11 * s,
        height: 36 * s,
      ),
      Radius.circular(4 * s),
    );
    final crownAt = base + Offset(0, -46 * s);
    final crownColor = switch (b) {
      Biome.autumn => [p.leaf, p.leaf2, p.accent][rnd.nextInt(3)],
      _ => rnd.nextBool() ? p.leaf : p.leaf2,
    };
    Path crown;
    if (b == Biome.blossom) {
      crown = Path();
      for (final (dx, dy, r) in const [
        (-14.0, 4.0, 17.0),
        (14.0, 4.0, 17.0),
        (0.0, -10.0, 20.0),
      ]) {
        crown = Path.combine(
          PathOperation.union,
          crown,
          Path()..addOval(
            Rect.fromCircle(
              center: crownAt + Offset(dx * s, dy * s),
              radius: r * s,
            ),
          ),
        );
      }
    } else if (b == Biome.autumn && rnd.nextBool()) {
      crown = Path()
        ..moveTo(crownAt.dx, crownAt.dy - 30 * s)
        ..cubicTo(
          crownAt.dx + 30 * s,
          crownAt.dy - 4 * s,
          crownAt.dx + 22 * s,
          crownAt.dy + 22 * s,
          crownAt.dx,
          crownAt.dy + 22 * s,
        )
        ..cubicTo(
          crownAt.dx - 22 * s,
          crownAt.dy + 22 * s,
          crownAt.dx - 30 * s,
          crownAt.dy - 4 * s,
          crownAt.dx,
          crownAt.dy - 30 * s,
        );
    } else {
      crown = Path()..addOval(Rect.fromCircle(center: crownAt, radius: 26 * s));
    }
    final ring = dashPath(
      Path()..addOval(Rect.fromCircle(center: crownAt, radius: 15 * s)),
      dash: 5,
      gap: 4,
    );
    final dots = <Offset>[
      if (b == Biome.blossom)
        for (var i = 0; i < 5; i++)
          crownAt +
              Offset(
                (rnd.nextDouble() - 0.5) * 36 * s,
                (rnd.nextDouble() - 0.6) * 30 * s,
              ),
    ];
    final trunkPaint = Paint()..color = p.trunk;
    final crownPaint = Paint()..color = crownColor;
    final shade = Paint()..color = Colors.black.withValues(alpha: 0.08);
    final stitchPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: night ? 0.3 : 0.55);
    final dotPaint = Paint()..color = p.accent;
    final dotCenter = Paint()..color = p.accent2;
    _add(
      _front,
      crown.getBounds().expandToInclude(trunk.outerRect).inflate(6),
      (c) {
        c.drawRRect(trunk, trunkPaint);
        c.save();
        c.translate(0, 4 * s);
        c.drawPath(crown, shade);
        c.restore();
        c.drawPath(crown, crownPaint);
        c.drawPath(ring, stitchPaint);
        for (final d in dots) {
          c.drawCircle(d, 3.4 * s, dotPaint);
          c.drawCircle(d, 1.3 * s, dotCenter);
        }
      },
    );
  }

  void _prop(Offset at, BiomePalette p, Biome b, math.Random rnd) {
    switch (b) {
      case Biome.meadow:
        _flower(at, p.accent, p.accent2, 1 + rnd.nextDouble() * 0.4);
        if (rnd.nextBool()) {
          _flower(at + const Offset(14, 6), p.accent2, p.accent, 0.8);
        }
      case Biome.blossom:
        _flower(
          at,
          const Color(0xFFFFFFFF),
          p.accent2,
          0.9 + rnd.nextDouble() * 0.3,
        );
        if (rnd.nextBool()) {
          _flower(at + const Offset(-13, 5), p.leaf2, p.accent2, 0.8);
        }
      case Biome.autumn:
        if (rnd.nextBool()) {
          _mushroom(at, p, 0.9 + rnd.nextDouble() * 0.4);
        } else {
          _fallenLeaf(
            at,
            rnd.nextBool() ? p.leaf : p.leaf2,
            rnd.nextDouble() * math.pi,
          );
        }
    }
  }

  void _flower(Offset at, Color petal, Color center, double s) {
    final petals = Paint()..color = petal;
    final mid = Paint()..color = center;
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..color = Colors.black.withValues(alpha: 0.18);
    _add(_front, Rect.fromCircle(center: at, radius: 12 * s), (c) {
      c.drawLine(at, at + Offset(0, 9 * s), stem);
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5 - math.pi / 2;
        c.drawCircle(
          at + Offset(math.cos(a), math.sin(a)) * 4.6 * s,
          3.6 * s,
          petals,
        );
      }
      c.drawCircle(at, 2.6 * s, mid);
    });
  }

  void _mushroom(Offset at, BiomePalette p, double s) {
    final cap = Path()
      ..moveTo(at.dx - 11 * s, at.dy - 6 * s)
      ..quadraticBezierTo(at.dx, at.dy - 22 * s, at.dx + 11 * s, at.dy - 6 * s)
      ..close();
    final stem = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: at + Offset(0, 1 * s),
        width: 7 * s,
        height: 14 * s,
      ),
      Radius.circular(3 * s),
    );
    final capPaint = Paint()..color = p.accent;
    final stemPaint = Paint()..color = const Color(0xFFFFF3E0);
    final dot = Paint()..color = const Color(0xFFFFF3E0);
    _add(_front, Rect.fromCircle(center: at, radius: 16 * s), (c) {
      c.drawRRect(stem, stemPaint);
      c.drawPath(cap, capPaint);
      c.drawCircle(at + Offset(-4 * s, -11 * s), 1.8 * s, dot);
      c.drawCircle(at + Offset(4 * s, -9 * s), 1.4 * s, dot);
    });
  }

  void _fallenLeaf(Offset at, Color color, double angle) {
    final leaf = Path()
      ..moveTo(0, -7)
      ..quadraticBezierTo(6, 0, 0, 7)
      ..quadraticBezierTo(-6, 0, 0, -7)
      ..close();
    final paint = Paint()..color = color;
    _add(_front, Rect.fromCircle(center: at, radius: 9), (c) {
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(angle);
      c.drawPath(leaf, paint);
      c.restore();
    });
  }

  void _lantern(Offset base, BiomePalette p) {
    final glowColor = p.glow ?? const Color(0xFFFFC56B);
    final head = base + const Offset(0, -38);
    final glow = Paint()
      ..shader = ui.Gradient.radial(head, 34, [
        glowColor.withValues(alpha: 0.55),
        glowColor.withValues(alpha: 0),
      ]);
    final post = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = p.trunk;
    final box = Paint()..color = const Color(0xFFFFE6A8);
    final cap = Paint()..color = p.trunk2;
    _add(
      _front,
      Rect.fromCircle(
        center: head,
        radius: 36,
      ).expandToInclude(Rect.fromCircle(center: base, radius: 4)),
      (c) {
        c.drawCircle(head, 34, glow);
        c.drawLine(base, head + const Offset(0, 6), post);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: head, width: 12, height: 15),
            const Radius.circular(3),
          ),
          box,
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: head + const Offset(0, -9),
              width: 16,
              height: 4,
            ),
            const Radius.circular(2),
          ),
          cap,
        );
      },
    );
  }

  /// Little clusters of flowers, mushrooms or leaves beside the path.
  void _pathside() {
    final g = geometry;
    final rnd = math.Random(night ? 77 : 41);
    for (var id = 2; id < g.levels; id += 2) {
      final b = id <= 30
          ? Biome.meadow
          : (id <= 80 ? Biome.blossom : Biome.autumn);
      final p = _palette(b);
      final c = g.nodeCenter(id);
      final next = g.nodeCenter(id + 1);
      final outward = c.dx > g.width / 2 ? 1.0 : -1.0;
      final at = Offset(
        c.dx + outward * (48 + rnd.nextDouble() * 22),
        g.yTop((c.dy + next.dy) / 2) + rnd.nextDouble() * 10,
      );
      _prop(at, p, b, rnd);
      if (rnd.nextDouble() < 0.5) {
        _prop(at + Offset(outward * 18, 10), p, b, rnd);
      }
    }
  }

  /// Rolling meadow hills below level 1, so the map starts on solid ground.
  void _ground() {
    final g = geometry;
    final p = _palette(Biome.meadow);
    final top = g.yTop(g.bottomPad) + 70;
    final w = g.width;
    final layers = <(Path, Paint)>[];
    for (final (i, color) in [(0, p.far), (1, p.mid), (2, p.near)]) {
      final y = top + i * 46.0;
      final path = Path()..moveTo(0, y + 20);
      for (var x = 0.0; x <= w; x += w / 3) {
        path.quadraticBezierTo(
          x + w / 6,
          y - 20 + (i.isEven ? 0 : 18),
          x + w / 3,
          y + 12,
        );
      }
      path
        ..lineTo(w, g.height)
        ..lineTo(0, g.height)
        ..close();
      layers.add((path, Paint()..color = color));
    }
    final rnd = math.Random(5);
    _add(_back, Rect.fromLTRB(0, top - 40, w, g.height), (c) {
      for (final (path, paint) in layers) {
        c.drawPath(path, paint);
      }
    });
    for (var i = 0; i < (w / 34).round(); i++) {
      _flower(
        Offset(rnd.nextDouble() * w, top + 40 + rnd.nextDouble() * 120),
        i.isEven ? p.accent : p.accent2,
        i.isEven ? p.accent2 : p.accent,
        0.9,
      );
    }
  }

  /// A row of felt clouds across a biome boundary hides the seam.
  void _cloudBank(double y, BiomePalette upper, math.Random rnd) {
    final g = geometry;
    final color = upper.cloud.withValues(alpha: night ? 0.6 : 0.95);
    for (var x = -20.0; x < g.width + 40; x += 70 + rnd.nextDouble() * 30) {
      _cloud(
        _front,
        Offset(x, y + (rnd.nextDouble() - 0.5) * 22),
        0.85 + rnd.nextDouble() * 0.4,
        color,
      );
    }
  }

  /// Catmull-Rom through the node centers: a soft, winding felt ribbon.
  Path _spline(int from, int to) {
    final g = geometry;
    Offset pt(int id) {
      final c = g.nodeCenter(id.clamp(1, g.levels));
      return Offset(c.dx, g.yTop(c.dy));
    }

    final path = Path();
    final start = pt(from);
    path.moveTo(start.dx, start.dy);
    for (var i = from; i < to; i++) {
      final p0 = pt(i - 1), p1 = pt(i), p2 = pt(i + 1), p3 = pt(i + 2);
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  void _path() {
    final g = geometry;
    final here = current.clamp(1, g.levels);
    final done = _spline(1, here);
    final ahead = _spline(here, g.levels);
    final edge = night ? const Color(0xFF26224A) : const Color(0xFFE2C79C);
    final fill = night ? const Color(0xFF4A4583) : const Color(0xFFFFF4DF);
    final stitch = night ? const Color(0xFFB9B2E6) : const Color(0xFFC9A57A);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    for (final (path, alpha) in [(done, 1.0), (ahead, 0.6)]) {
      final dashes = dashPath(path, dash: 9, gap: 7);
      final edgePaint = stroke(edge.withValues(alpha: alpha * 0.9), 26);
      final fillPaint = stroke(fill.withValues(alpha: alpha), 19);
      final stitchPaint = stroke(stitch.withValues(alpha: alpha), 2.4);
      final bounds = path.getBounds().inflate(16);
      _add(_front, bounds, (c) {
        c.drawPath(path, edgePaint);
        c.drawPath(path, fillPaint);
        c.drawPath(dashes, stitchPaint);
      });
    }
  }

  /// Locked biomes sit behind a soft mist.
  void _mist(Rect band) {
    final color = night ? const Color(0xFF1B1838) : const Color(0xFFF5F8FC);
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, band.top),
        Offset(0, band.bottom),
        [
          color.withValues(alpha: 0.62),
          color.withValues(alpha: 0.55),
          color.withValues(alpha: 0.15),
        ],
        [0, 0.85, 1],
      );
    _add(_front, band, (c) => c.drawRect(band, paint));
  }

  void _placePerches(Set<Species> discovered) {
    final g = geometry;
    final birds = [
      for (final s in Species.values)
        if (discovered.contains(s)) s,
    ];
    if (birds.isEmpty) return;
    var k = 0;
    for (var id = 4; id <= g.levels; id += 9) {
      final b = id <= 30
          ? Biome.meadow
          : (id <= 80 ? Biome.blossom : Biome.autumn);
      if (locked(b) || id > current + 6) break;
      final c = g.nodeCenter(id);
      final pathRight = c.dx > g.width / 2;
      final dx = pathRight ? c.dx - 74 : c.dx + 74;
      perches.add(
        HomePerch(
          birds[k % birds.length],
          Offset(dx, g.yTop(c.dy) - 6),
          facesLeft: !pathRight,
        ),
      );
      k++;
    }
  }

  /// The sky behind the scrolling scenery: the map's gradient at this scroll
  /// position, with the sun or moon of the biome in view fixed near the top.
  void paintSky(
    Canvas canvas,
    Size size,
    double screenTop,
    Biome inView,
    double topInset,
  ) {
    canvas.save();
    canvas.translate(0, -screenTop);
    canvas.drawRect(
      Rect.fromLTWH(0, screenTop, size.width, size.height),
      Paint()..shader = _sky,
    );
    canvas.restore();
    final p = _palette(inView);
    final side =
        (size.width - math.min(size.width, HomeMapGeometry.maxPathSpan)) / 2;
    final at = Offset(size.width - math.max(78.0, side * 0.55), topInset + 150);
    _paintOrb(canvas, at, p, night);
  }

  static void _paintOrb(Canvas c, Offset at, BiomePalette p, bool night) {
    const r = 36.0;
    final halo = Paint()
      ..shader = ui.Gradient.radial(at, r * 3.4, [
        p.orb.withValues(alpha: night ? 0.32 : 0.55),
        p.orb.withValues(alpha: 0),
      ]);
    c.drawCircle(at, r * 3.4, halo);
    if (!night) {
      final rays = Path();
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        final dir = Offset(math.cos(a), math.sin(a));
        rays
          ..moveTo(at.dx + dir.dx * (r + 9), at.dy + dir.dy * (r + 9))
          ..lineTo(at.dx + dir.dx * (r + 19), at.dy + dir.dy * (r + 19));
      }
      c.drawPath(
        rays,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..color = p.orb2,
      );
    }
    c.drawCircle(at + const Offset(0, 3), r, Paint()..color = p.orb2);
    c.drawCircle(at, r, Paint()..color = p.orb);
    if (night) {
      final crater = Paint()..color = p.orb2.withValues(alpha: 0.85);
      c.drawCircle(at + const Offset(-10, -8), 7, crater);
      c.drawCircle(at + const Offset(11, 6), 5, crater);
      c.drawCircle(at + const Offset(-4, 13), 4, crater);
    }
    c.drawPath(
      dashPath(
        Path()..addOval(Rect.fromCircle(center: at, radius: r - 7)),
        dash: 6,
        gap: 5,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: night ? 0.45 : 0.7),
    );
  }

  /// Paints the slice [window] (map coordinates) into a tile.
  void paintWindow(Canvas canvas, Rect window) {
    canvas.save();
    canvas.translate(0, -window.top);
    for (final d in _back) {
      if (d.bounds.overlaps(window)) d.draw(canvas);
    }
    for (final d in _front) {
      if (d.bounds.overlaps(window)) d.draw(canvas);
    }
    canvas.restore();
  }
}

/// One horizontal slice of the map; slices repaint independently and cache well.
class HomeTilePainter extends CustomPainter {
  HomeTilePainter(this.scene, this.window);

  final HomeScene scene;
  final Rect window;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    scene.paintWindow(canvas, window);
  }

  @override
  bool shouldRepaint(HomeTilePainter old) =>
      old.scene != scene || old.window != window;
}

/// The map scenery as stacked tiles.
class HomeMapScenery extends StatelessWidget {
  const HomeMapScenery({super.key, required this.scene});

  static const tileHeight = 900.0;

  final HomeScene scene;

  @override
  Widget build(BuildContext context) {
    final g = scene.geometry;
    final tiles = (g.height / tileHeight).ceil();
    return Column(
      children: [
        for (var i = 0; i < tiles; i++)
          SizedBox(
            width: g.width,
            height: math.min(tileHeight, g.height - i * tileHeight),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: HomeTilePainter(
                  scene,
                  Rect.fromLTWH(
                    0,
                    i * tileHeight,
                    g.width,
                    math.min(tileHeight, g.height - i * tileHeight),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The fixed sky layer: follows the scroll position so biome skies blend as
/// you travel, while the sun or moon stays in view like on the game board.
class HomeSky extends StatefulWidget {
  const HomeSky({
    super.key,
    required this.scene,
    required this.scroll,
    required this.topInset,
  });

  final HomeScene scene;
  final ScrollController scroll;
  final double topInset;

  @override
  State<HomeSky> createState() => _HomeSkyState();
}

class _HomeSkyState extends State<HomeSky> {
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _SkyPainter(widget.scene, widget.scroll, widget.topInset),
      size: Size.infinite,
    ),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.scene, this.scroll, this.topInset) : super(repaint: scroll);

  final HomeScene scene;
  final ScrollController scroll;
  final double topInset;

  @override
  void paint(Canvas canvas, Size size) {
    final g = scene.geometry;
    final offset = scroll.hasClients ? scroll.offset : 0.0;
    final screenTop = g.height - size.height - offset;
    final inView = g.biomeAt(offset + size.height / 2);
    scene.paintSky(canvas, size, screenTop, inView, topInset);
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.scene != scene || old.topInset != topInset;
}
