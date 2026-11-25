import 'package:material_ui/material_ui.dart';

import 'motion_spec.dart';

/// What reduce motion does to a bird clip (spec: motion-spec.md, Reduce motion).
sealed class ReduceRule {
  const ReduceRule();
}

/// Play the clip unchanged (feedback, not decoration).
final class KeepClip extends ReduceRule {
  const KeepClip();
}

/// Skip the clip entirely; callbacks still fire.
final class SkipClip extends ReduceRule {
  const SkipClip();
}

/// Keep only the tracks on [parts].
final class KeepParts extends ReduceRule {
  const KeepParts(this.parts);
  final Set<String> parts;
}

/// Replace the clip with a short crossfade or nudge built from [build].
final class ReplaceClip extends ReduceRule {
  const ReplaceClip(this.build);
  final MotionClip Function(String name, MotionSpec spec) build;
}

const reduceMotionRules = <String, ReduceRule>{
  'idle-breathe': SkipClip(),
  'blink': KeepClip(),
  'ambient-look': SkipClip(),
  'ambient-preen': SkipClip(),
  'ambient-peck': SkipClip(),
  'ambient-ruffle': SkipClip(),
  'selected': ReplaceClip(_lift),
  'selected-hover': SkipClip(),
  'deselect': ReplaceClip(_drop),
  'hop-takeoff': ReplaceClip(_fadeOutTravel),
  'flight-loop': ReplaceClip(_fadeInTravel),
  'landing': SkipClip(),
  'invalid': ReplaceClip(_smallShake),
  'sleep-enter': ReplaceClip(_eyesClose),
  'sleep-loop': SkipClip(),
  'wake': ReplaceClip(_eyesOpen),
  'sing-beat': KeepParts({'beak-upper', 'beak-lower'}),
  'sing-bar': SkipClip(),
  'flock-crouch': SkipClip(),
  'flock-flyoff': ReplaceClip(_fadeOutFlock),
};

ReduceRule reduceRuleFor(String clip) =>
    reduceMotionRules[clip] ?? const KeepClip();

/// Clips whose reduced version should travel instantly (no flight path).
const reducedTravelClips = {'hop-takeoff', 'flight-loop', 'flock-flyoff'};

MotionTrack _track(String part, MotionProp prop, List<(double, Object, Curve)> keys) =>
    MotionTrack(part, prop, [
      for (final (t, v, c) in keys)
        v is List
            ? MotionKey(t, ValueExpr.parse(v[0] as Object),
                ValueExpr.parse(v[1] as Object), c)
            : MotionKey(t, ValueExpr.parse(v), null, c),
    ]);

MotionClip _clip(String name, double duration, List<MotionTrack> tracks,
        {bool hold = false}) =>
    MotionClip(
        name: name, duration: duration, loop: false, hold: hold, tracks: tracks);

MotionClip _lift(String name, MotionSpec s) => _clip(name, 160, [
      _track('root', MotionProp.translate, [
        (0, [0, 0], s.easings['felt-out']!),
        (160, [0, -6], Curves.linear),
      ]),
    ], hold: true);

MotionClip _drop(String name, MotionSpec s) => _clip(name, 160, [
      _track('root', MotionProp.translate, [
        (0, [0, -6], s.easings['felt-in']!),
        (160, [0, 0], Curves.linear),
      ]),
    ]);

MotionClip _fadeOutTravel(String name, MotionSpec s) => _clip(name, 120, [
      _track('root', MotionProp.opacity, [
        (0, 1, Curves.linear),
        (120, 0, Curves.linear),
      ]),
    ], hold: true);

MotionClip _fadeInTravel(String name, MotionSpec s) => _clip(name, 120, [
      _track('root', MotionProp.opacity, [
        (0, 0, Curves.linear),
        (120, 1, Curves.linear),
      ]),
    ]);

MotionClip _smallShake(String name, MotionSpec s) => _clip(name, 240, [
      _track('head', MotionProp.rotate, [
        (0, 0, s.easings['sine']!),
        (80, -3, s.easings['sine']!),
        (160, 3, s.easings['sine']!),
        (240, 0, Curves.linear),
      ]),
    ]);

MotionClip _eyesClose(String name, MotionSpec s) => _clip(name, 200, [
      _track('eyes', MotionProp.opacity, [
        (0, 1, Curves.linear),
        (200, 0, Curves.linear),
      ]),
      _track('eyes-closed', MotionProp.opacity, [
        (0, 0, Curves.linear),
        (200, 1, Curves.linear),
      ]),
    ], hold: true);

MotionClip _eyesOpen(String name, MotionSpec s) => _clip(name, 200, [
      _track('eyes', MotionProp.opacity, [
        (0, 0, Curves.linear),
        (200, 1, Curves.linear),
      ]),
      _track('eyes-closed', MotionProp.opacity, [
        (0, 1, Curves.linear),
        (200, 0, Curves.linear),
      ]),
    ]);

MotionClip _fadeOutFlock(String name, MotionSpec s) => _clip(name, 240, [
      _track('root', MotionProp.opacity, [
        (0, 1, Curves.linear),
        (240, 0, Curves.linear),
      ]),
    ], hold: true);

/// The clip to actually play for [name], or null when reduce motion skips it.
MotionClip? reducedClip(MotionSpec spec, String name) {
  final original = spec.bird(name);
  return switch (reduceRuleFor(name)) {
    KeepClip() => original,
    SkipClip() => null,
    KeepParts(:final parts) => MotionClip(
        name: original.name,
        duration: original.duration,
        loop: original.loop,
        hold: original.hold,
        tracks: [
          for (final t in original.tracks)
            if (parts.contains(t.part)) t,
        ],
      ),
    ReplaceClip(:final build) => build(name, spec),
  };
}
