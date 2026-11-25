import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:material_ui/material_ui.dart';

const motionSpecAsset = 'assets/motion/motion-spec.json';

enum MotionProp { translate, rotate, scale, opacity }

/// One animated value: a number, or a symbolic term like `dx*1.15+30` or `+/-24`.
final class ValueExpr {
  const ValueExpr.constant(this.add)
      : variable = null,
        mul = 0;
  const ValueExpr._(this.variable, this.mul, this.add);

  final String? variable;
  final double mul;
  final double add;

  static final _term = RegExp(r'^([a-zA-Z]+)(?:\*([-\d.]+))?(?:([+-][\d.]+))?$');

  factory ValueExpr.parse(Object raw) {
    if (raw is num) return ValueExpr.constant(raw.toDouble());
    final s = (raw as String).replaceAll(' ', '');
    if (s.startsWith('+/-')) {
      return ValueExpr._('sign', double.parse(s.substring(3)), 0);
    }
    final m = _term.firstMatch(s);
    if (m == null) throw FormatException('Unsupported motion value "$raw"');
    return ValueExpr._(
      m.group(1),
      m.group(2) == null ? 1 : double.parse(m.group(2)!),
      m.group(3) == null ? 0 : double.parse(m.group(3)!),
    );
  }

  bool get isConstant => variable == null;

  double eval(Map<String, double> vars) {
    final v = variable;
    if (v == null) return add;
    return (vars[v] ?? (v == 'sign' ? 1 : 0)) * mul + add;
  }
}

final class MotionKey {
  const MotionKey(this.t, this.x, this.y, this.curve);

  final double t;
  final ValueExpr x;
  final ValueExpr? y;

  /// Easing for the segment from this key to the next.
  final Curve curve;
}

final class MotionTrack {
  MotionTrack(this.part, this.prop, this.keys);

  final String part;
  final MotionProp prop;
  final List<MotionKey> keys;

  double get endMs => keys.last.t;

  /// Samples at [t] ms into [out] as (x, y); y mirrors x for scalar props.
  void sample(double t, Map<String, double> vars, List<double> out) {
    final first = keys.first;
    if (t <= first.t || keys.length == 1) {
      _write(first, first, 0, vars, out);
      return;
    }
    final last = keys.last;
    if (t >= last.t) {
      _write(last, last, 0, vars, out);
      return;
    }
    var i = 0;
    while (keys[i + 1].t < t) {
      i++;
    }
    final a = keys[i];
    final b = keys[i + 1];
    final span = b.t - a.t;
    final p = span <= 0 ? 1.0 : a.curve.transform((t - a.t) / span);
    _write(a, b, p, vars, out);
  }

  static void _write(MotionKey a, MotionKey b, double p,
      Map<String, double> vars, List<double> out) {
    final ax = a.x.eval(vars);
    final bx = b.x.eval(vars);
    out[0] = ax + (bx - ax) * p;
    final ay = a.y?.eval(vars);
    final by = b.y?.eval(vars);
    out[1] = ay == null || by == null ? out[0] : ay + (by - ay) * p;
  }
}

final class MotionClip {
  MotionClip({
    required this.name,
    required this.duration,
    required this.loop,
    required this.hold,
    required this.tracks,
    this.reduceMotionNote = '',
  }) : effectiveDuration = tracks.fold<double>(
            duration, (m, t) => t.endMs > m ? t.endMs : m);

  final String name;

  /// Declared duration; loops wrap at this length.
  final double duration;

  /// Declared duration or the last key, whichever is later (keyframes win).
  final double effectiveDuration;
  final bool loop;
  final bool hold;
  final List<MotionTrack> tracks;
  final String reduceMotionNote;

  bool get extendedByKeys => effectiveDuration > duration;

  /// Clip-local time for [elapsed] ms, honoring loop and hold.
  double localTime(double elapsed) {
    if (loop) {
      final m = elapsed % duration;
      return m < 0 ? m + duration : m;
    }
    return elapsed > effectiveDuration ? effectiveDuration : elapsed;
  }

  bool isFinished(double elapsed) =>
      !loop && !hold && elapsed >= effectiveDuration;
}

final class SequenceStep {
  const SequenceStep(this.atMs, this.description);
  final double atMs;
  final String description;
}

/// A composed transform for one part. Opacity is NaN when no clip sets it.
final class PartPose {
  double tx = 0, ty = 0, rotation = 0, sx = 1, sy = 1, opacity = double.nan;

  bool get hasOpacity => !opacity.isNaN;

  void reset() {
    tx = 0;
    ty = 0;
    rotation = 0;
    sx = 1;
    sy = 1;
    opacity = double.nan;
  }

  void copyFrom(PartPose o) {
    tx = o.tx;
    ty = o.ty;
    rotation = o.rotation;
    sx = o.sx;
    sy = o.sy;
    opacity = o.opacity;
  }

  /// Translate and rotate add, scale multiplies, opacity replaces.
  void combine(MotionProp prop, double x, double y) {
    switch (prop) {
      case MotionProp.translate:
        tx += x;
        ty += y;
      case MotionProp.rotate:
        rotation += x;
      case MotionProp.scale:
        sx *= x;
        sy *= y;
      case MotionProp.opacity:
        opacity = x;
    }
  }

  @override
  String toString() =>
      'PartPose(t: $tx,$ty r: $rotation s: $sx,$sy o: $opacity)';
}

final class MotionSpec {
  MotionSpec._({
    required this.easings,
    required this.durations,
    required this.birdClips,
    required this.uiClips,
    required this.sequences,
    required this.ambientWeights,
  });

  final Map<String, Cubic> easings;
  final Map<String, double> durations;
  final Map<String, MotionClip> birdClips;
  final Map<String, MotionClip> uiClips;
  final Map<String, List<SequenceStep>> sequences;

  /// Ambient pool weights per species name, with a `default` entry.
  final Map<String, Map<String, int>> ambientWeights;

  MotionClip bird(String name) =>
      birdClips[name] ?? (throw ArgumentError('Unknown bird clip "$name"'));
  MotionClip ui(String name) =>
      uiClips[name] ?? (throw ArgumentError('Unknown UI clip "$name"'));

  Map<String, int> weightsFor(String species) =>
      ambientWeights[species] ?? ambientWeights['default']!;

  static Future<MotionSpec> load([AssetBundle? bundle]) async =>
      parse(await (bundle ?? rootBundle).loadString(motionSpecAsset));

  static MotionSpec parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final tokens = json['tokens'] as Map<String, dynamic>;
    final easings = <String, Cubic>{
      for (final e in (tokens['easing'] as Map<String, dynamic>).entries)
        e.key: _cubic(e.value as List),
    };
    Curve curveOf(Object? name) {
      if (name == null) return Curves.linear;
      return easings[name] ??
          (throw FormatException('Unknown easing "$name"'));
    }

    MotionClip clipOf(Map<String, dynamic> c) => MotionClip(
          name: c['name'] as String,
          duration: (c['duration'] as num).toDouble(),
          loop: c['loop'] as bool? ?? false,
          hold: c['hold'] as bool? ?? false,
          reduceMotionNote: c['reduceMotion'] as String? ?? '',
          tracks: [
            for (final t in c['tracks'] as List)
              MotionTrack(
                (t as Map<String, dynamic>)['part'] as String,
                MotionProp.values.byName(t['prop'] as String),
                [
                  for (final k in t['keys'] as List)
                    _key(k as List, curveOf(k.length > 2 ? k[2] : null)),
                ],
              ),
          ],
        );

    final ambient = json['ambient'] as Map<String, dynamic>;
    return MotionSpec._(
      easings: easings,
      durations: {
        for (final e in (tokens['duration'] as Map<String, dynamic>).entries)
          e.key: (e.value as num).toDouble(),
      },
      birdClips: {
        for (final c in json['bird'] as List)
          (c as Map<String, dynamic>)['name'] as String: clipOf(c),
      },
      uiClips: {
        for (final c in json['ui'] as List)
          (c as Map<String, dynamic>)['name'] as String: clipOf(c),
      },
      sequences: {
        for (final e in (json['sequences'] as Map<String, dynamic>).entries)
          e.key: [
            for (final s in e.value as List)
              SequenceStep((s[0] as num).toDouble(), s[1] as String),
          ]..sort((a, b) => a.atMs.compareTo(b.atMs)),
      },
      ambientWeights: {
        for (final e in (ambient['weights'] as Map<String, dynamic>).entries)
          e.key: {
            for (final w in (e.value as Map<String, dynamic>).entries)
              w.key: (w.value as num).toInt(),
          },
      },
    );
  }

  static Cubic _cubic(List v) => Cubic(
        (v[0] as num).toDouble(),
        (v[1] as num).toDouble(),
        (v[2] as num).toDouble(),
        (v[3] as num).toDouble(),
      );

  static MotionKey _key(List k, Curve curve) {
    final t = (k[0] as num).toDouble();
    final v = k[1];
    if (v is List) {
      return MotionKey(t, ValueExpr.parse(v[0] as Object),
          ValueExpr.parse(v[1] as Object), curve);
    }
    return MotionKey(t, ValueExpr.parse(v as Object), null, curve);
  }
}
