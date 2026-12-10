import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../engine/model/level.dart';
import '../../engine/model/phase.dart';
import '../motion/motion_spec.dart';
import '../motion/ui_clip.dart';
import '../theme/tokens.dart';
import 'board_layout.dart';

/// Biome ambience (backgrounds.json `particles`): petals, leaves, fireflies and
/// sleepers' Zzz. Fixed pools, sampled from the motion spec, drawn in code.
final class AmbientParticles {
  AmbientParticles({
    required this.spec,
    required this._biome,
    required this._night,
    required this._reduceMotion,
    this._phase,
    math.Random? random,
  }) : _random = random ?? math.Random() {
    _rebuild();
  }

  static const zzzIntervalMs = 1600.0;
  static const _zzzLifeMs = 2400.0;
  static const _maxZzz = 64;

  /// Zzz rise from 6 u above the head (0.4 px per u at board scale).
  static const _zzzLift = 6 * TreeMetrics.birdUnitScale;

  final MotionSpec spec;
  final math.Random _random;
  Biome _biome;
  bool _night;
  Phase? _phase;
  bool _reduceMotion;
  double _now = 0;

  final List<_Drifter> _drifters = [];
  final List<_Firefly> _fireflies = [];
  final List<_Flier> _butterflies = [];
  final List<_Flier> _birds = [];
  final List<_Firefly> _sparkles = [];
  final List<_Zzz> _zzz = [for (var i = 0; i < _maxZzz; i++) _Zzz()];
  final Map<Offset, double> _nextZzz = {};
  final List<Offset> _sleepers = [];

  final _pose = PartPose();
  final _fill = Paint()..isAntiAlias = true;
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final _glow = Paint();
  ui.Gradient? _glowShader;

  Biome get biome => _biome;
  bool get night => _night;
  bool get reduceMotion => _reduceMotion;

  set reduceMotion(bool value) {
    if (value == _reduceMotion) return;
    _reduceMotion = value;
    _rebuild();
  }

  void reconfigure({Biome? biome, bool? night, Phase? phase}) {
    final b = biome ?? _biome;
    final n = night ?? _night;
    final ph = phase ?? _phase;
    if (b == _biome && n == _night && ph == _phase) return;
    _biome = b;
    _night = n;
    _phase = ph;
    _rebuild();
  }

  int get butterflyCount => _butterflies.length;
  int get birdCount => _birds.length;
  int get sparkleCount => _sparkles.length;

  /// Petals or leaves currently drifting (0 in reduce motion).
  int get drifterCount => _drifters.length;
  int get fireflyCount => _fireflies.length;
  bool get driftersAreLeaves => _phase == null
      ? _biome == Biome.autumn
      : (_phase == Phase.flockLeader || _phase == Phase.maestro);

  /// Live floating Zzz, or one static Zzz per sleeper in reduce motion.
  int get zzzCount =>
      _reduceMotion ? _sleepers.length : _zzz.where((z) => z.alive).length;

  /// Opacity of firefly [i] right now (for tests and debugging).
  double fireflyOpacity(int i) => _fireflyPose(_fireflies[i]).opacity;

  BiomePalette get _palette {
    final tokens = biomeTokens[_biome.name]!;
    return _night ? tokens.night : tokens.day;
  }

  void _rebuild() {
    _drifters.clear();
    _fireflies.clear();
    _butterflies.clear();
    _birds.clear();
    _sparkles.clear();
    _glowShader = null;
    final phase = _phase;
    final drifters = phase == null
        ? switch ((_biome, _night)) {
            (Biome.blossom, false) => 7,
            (Biome.blossom, true) => 4,
            (Biome.autumn, false) => 5,
            _ => 0,
          }
        : switch ((phase, _night)) {
            (Phase.songbird, false) => 9,
            (Phase.songbird, true) => 5,
            (Phase.chorus, false) => 4,
            (Phase.flockLeader, false) => 8,
            (Phase.flockLeader, true) => 3,
            (Phase.maestro, false) => 4,
            _ => 0,
          };
    // Daytime life per phase (moving, so none with reduce motion).
    if (phase != null && !_night && !_reduceMotion) {
      final butterflies = switch (phase) {
        Phase.hatchling ||
        Phase.fledgling ||
        Phase.songbird ||
        Phase.chorus => 3,
        _ => 1,
      };
      for (var i = 0; i < butterflies; i++) {
        _butterflies.add(
          _Flier(
            x: 0.1 + _random.nextDouble() * 0.8,
            y: 0.45 + _random.nextDouble() * 0.3,
            phase: _random.nextDouble() * 9000,
            variant: i % 3,
          ),
        );
      }
      final birds = switch (phase) {
        Phase.hatchling || Phase.fledgling || Phase.maestro => 3,
        Phase.flockLeader => 5,
        _ => 0,
      };
      for (var i = 0; i < birds; i++) {
        _birds.add(
          _Flier(
            x: _random.nextDouble(),
            y: 0.1 + _random.nextDouble() * 0.22,
            phase: _random.nextDouble() * 9000,
            variant: i % 3,
          ),
        );
      }
      if (phase == Phase.chorus) {
        for (var i = 0; i < 10; i++) {
          _sparkles.add(
            _Firefly(
              x: 0.04 + _random.nextDouble() * 0.92,
              y: 0.5 + _random.nextDouble() * 0.45,
              phase: _random.nextDouble() * 4000,
              speed: 0.6 + _random.nextDouble() * 0.8,
            ),
          );
        }
      }
    }
    if (!_reduceMotion) {
      for (var i = 0; i < drifters; i++) {
        _drifters.add(
          _Drifter(
            x: _random.nextDouble(),
            phase: _random.nextDouble() * 7000,
            variant: i % 3,
            size: 0.8 + _random.nextDouble() * 0.5,
          ),
        );
      }
    }
    final fireflies = !_night
        ? 0
        : switch (phase) {
            Phase.hatchling => 16,
            Phase.songbird => 6,
            Phase.chorus => 8,
            _ => 12,
          };
    if (fireflies > 0) {
      for (var i = 0; i < fireflies; i++) {
        _fireflies.add(
          _Firefly(
            x: 0.06 + _random.nextDouble() * 0.88,
            y: 0.08 + _random.nextDouble() * 0.62,
            phase: _random.nextDouble() * 5200,
            speed: 0.7 + _random.nextDouble() * 0.6,
          ),
        );
      }
    }
  }

  /// [sleeperHeads] are design-px head positions of sleeping birds.
  void tick(double nowMs, {required Iterable<Offset> sleeperHeads}) {
    _now = nowMs;
    _sleepers
      ..clear()
      ..addAll(sleeperHeads);
    for (final z in _zzz) {
      if (z.alive && _now - z.start >= _zzzLifeMs) z.alive = false;
    }
    if (_reduceMotion) {
      _nextZzz.clear();
      return;
    }
    _nextZzz.removeWhere((head, _) => !_sleepers.contains(head));
    for (final head in _sleepers) {
      final next = _nextZzz[head];
      if (next == null || _now >= next) {
        _emitZzz(head);
        _nextZzz[head] = (next ?? _now) + zzzIntervalMs;
      }
    }
  }

  void _emitZzz(Offset head) {
    for (final z in _zzz) {
      if (!z.alive) {
        z
          ..alive = true
          ..origin = head
          ..start = _now;
        return;
      }
    }
  }

  PartPose _fireflyPose(_Firefly f) {
    if (_reduceMotion) {
      return _pose
        ..reset()
        ..opacity = 0.6;
    }
    return sampleUiClip(
      spec,
      'firefly',
      'firefly',
      _now * f.speed + f.phase,
      into: _pose,
    );
  }

  void paint(Canvas canvas, BoardLayout layout, Size screen) {
    final palette = _palette;
    final s = layout.scale;
    for (final d in _drifters) {
      final pose = sampleUiClip(
        spec,
        'petal-drift',
        'petal',
        _now + d.phase,
        into: _pose,
      );
      final a = pose.hasOpacity ? pose.opacity : 1.0;
      if (a <= 0) continue;
      final x = d.x * screen.width + pose.tx * s;
      final y = pose.ty * s;
      if (y > screen.height + 20) continue;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(pose.rotation * math.pi / 180);
      canvas.scale(d.size * s);
      if (driftersAreLeaves) {
        _paintLeaf(canvas, d.variant, palette, a);
      } else {
        _paintBlossom(canvas, d.variant, palette, a);
      }
      canvas.restore();
    }

    if (_fireflies.isNotEmpty) {
      final glow = palette.glow ?? const Color(0xFFFFC56B);
      _glowShader ??= ui.Gradient.radial(
        Offset.zero,
        9,
        [glow, glow.withValues(alpha: 0.35), glow.withValues(alpha: 0)],
        [0, 0.35, 1],
      );
      _glow.shader = _glowShader;
      for (final f in _fireflies) {
        final pose = _fireflyPose(f);
        final a = pose.hasOpacity ? pose.opacity : 1.0;
        canvas.save();
        canvas.translate(
          f.x * screen.width + pose.tx * s,
          f.y * screen.height + pose.ty * s,
        );
        canvas.scale(s);
        _glow.color = Color.fromRGBO(0, 0, 0, a.clamp(0, 1));
        canvas.drawCircle(Offset.zero, 9, _glow);
        _fill.color = const Color(0xFFFFF6D8).withValues(alpha: a.clamp(0, 1));
        canvas.drawCircle(Offset.zero, 1.6, _fill);
        canvas.restore();
      }
    }

    _paintDaytime(canvas, screen, s, palette);

    final ink = (_night ? darkColors : lightColors).inkMuted;
    if (_reduceMotion) {
      for (final head in _sleepers) {
        final at = layout.toScreen(head - const Offset(0, _zzzLift));
        _paintZ(canvas, at + Offset(6 * s, -8 * s), s, ink, 0.7);
      }
      return;
    }
    for (final z in _zzz) {
      if (!z.alive) continue;
      final pose = sampleUiClip(
        spec,
        'zzz-float',
        'zzz',
        _now - z.start,
        into: _pose,
      );
      final a = pose.hasOpacity ? pose.opacity : 1.0;
      if (a <= 0) continue;
      final at =
          layout.toScreen(z.origin - const Offset(0, _zzzLift)) +
          Offset(pose.tx * s, pose.ty * s);
      _paintZ(canvas, at, s * pose.sx, ink, a);
    }
  }

  static const _wingColors = [
    Color(0xFFFF9EC4),
    Color(0xFFFFD86A),
    Color(0xFF8EC9FF),
  ];

  // Butterflies wander and flap, birds glide across the sky and wrap, Chorus sparkles twinkle.
  void _paintDaytime(Canvas canvas, Size screen, double s, BiomePalette p) {
    for (final b in _butterflies) {
      final t = _now + b.phase;
      final x =
          (b.x + 0.12 * math.sin(t * 0.00031) + 0.05 * math.sin(t * 0.0011)) *
          screen.width;
      final y = (b.y + 0.04 * math.sin(t * 0.0007 + 1)) * screen.height;
      final flap = 0.35 + 0.65 * math.sin(t * 0.018).abs();
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(s);
      _fill.color = _wingColors[b.variant];
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * 4 * flap, -2),
            width: 8 * flap,
            height: 8,
          ),
          _fill,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(side * 3 * flap, 3),
            width: 6 * flap,
            height: 5.5,
          ),
          _fill,
        );
      }
      _fill.color = const Color(0xFF4A3A3A);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 1.6, height: 9),
          const Radius.circular(1),
        ),
        _fill,
      );
      canvas.restore();
    }
    for (final b in _birds) {
      final t = _now + b.phase;
      final x = ((b.x + t * 0.000025) % 1.2 - 0.1) * screen.width;
      final y = (b.y + 0.015 * math.sin(t * 0.0012)) * screen.height;
      final wing = 3 + 2.5 * math.sin(t * 0.009 + b.variant);
      _stroke
        ..strokeWidth = 1.6 * s
        ..color =
            (_phase == Phase.maestro
                    ? const Color(0xFF6B4A6A)
                    : const Color(0xFF4A5A7A))
                .withValues(alpha: 0.7);
      final path = Path()
        ..moveTo(x - 6 * s, y - wing * s)
        ..quadraticBezierTo(x - 3 * s, y - 1 * s, x, y)
        ..quadraticBezierTo(x + 3 * s, y - 1 * s, x + 6 * s, y - wing * s);
      canvas.drawPath(path, _stroke);
    }
    for (final sp in _sparkles) {
      final a = math
          .pow(math.sin((_now * sp.speed + sp.phase) * 0.0012).abs(), 6)
          .toDouble();
      if (a < 0.02) continue;
      final c = Offset(sp.x * screen.width, sp.y * screen.height);
      final r = 4.0 * s * (0.6 + 0.4 * a);
      _fill.color = Colors.white.withValues(alpha: a * 0.9);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy - r)
          ..lineTo(c.dx + r * 0.25, c.dy - r * 0.25)
          ..lineTo(c.dx + r, c.dy)
          ..lineTo(c.dx + r * 0.25, c.dy + r * 0.25)
          ..lineTo(c.dx, c.dy + r)
          ..lineTo(c.dx - r * 0.25, c.dy + r * 0.25)
          ..lineTo(c.dx - r, c.dy)
          ..lineTo(c.dx - r * 0.25, c.dy - r * 0.25)
          ..close(),
        _fill,
      );
    }
  }

  static final Path _petal = Path()
    ..moveTo(0, 0)
    ..cubicTo(-3.2, -2.4, -2.6, -6.4, 0, -7)
    ..cubicTo(2.6, -6.4, 3.2, -2.4, 0, 0)
    ..close();

  void _paintBlossom(Canvas canvas, int variant, BiomePalette p, double a) {
    final petalColor = variant == 1 ? p.leaf2 : p.leaf;
    _fill.color = petalColor.withValues(alpha: a);
    for (var i = 0; i < 5; i++) {
      canvas.save();
      canvas.rotate(i * 2 * math.pi / 5);
      canvas.drawPath(_petal, _fill);
      canvas.restore();
    }
    _fill.color = p.accent2.withValues(alpha: a);
    canvas.drawCircle(Offset.zero, 1.6, _fill);
  }

  static final Path _leaf = Path()
    ..moveTo(0, -7)
    ..quadraticBezierTo(5.5, -1, 0, 7)
    ..quadraticBezierTo(-5.5, -1, 0, -7)
    ..close();

  static final Path _vein = Path()
    ..moveTo(0, -5)
    ..lineTo(0, 5);

  void _paintLeaf(Canvas canvas, int variant, BiomePalette p, double a) {
    final color = switch (variant) {
      0 => p.leaf,
      1 => p.leaf2,
      _ => p.accent,
    };
    _fill.color = color.withValues(alpha: a);
    canvas.drawPath(_leaf, _fill);
    _stroke
      ..strokeWidth = 0.9
      ..color = p.stitch.withValues(alpha: a * 0.7);
    canvas.drawPath(_vein, _stroke);
  }

  static final Path _z = Path()
    ..moveTo(-4, -4)
    ..lineTo(4, -4)
    ..lineTo(-4, 4)
    ..lineTo(4, 4);

  void _paintZ(Canvas canvas, Offset at, double scale, Color color, double a) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    _stroke
      ..strokeWidth = 2
      ..color = color.withValues(alpha: a.clamp(0, 1));
    canvas.drawPath(_z, _stroke);
    canvas.restore();
  }
}

final class _Drifter {
  _Drifter({
    required this.x,
    required this.phase,
    required this.variant,
    required this.size,
  });
  final double x;
  final double phase;
  final int variant;
  final double size;
}

final class _Firefly {
  _Firefly({
    required this.x,
    required this.y,
    required this.phase,
    required this.speed,
  });
  final double x;
  final double y;
  final double phase;
  final double speed;
}

final class _Flier {
  _Flier({
    required this.x,
    required this.y,
    required this.phase,
    required this.variant,
  });
  final double x;
  final double y;
  final double phase;
  final int variant;
}

final class _Zzz {
  bool alive = false;
  Offset origin = Offset.zero;
  double start = 0;
}
