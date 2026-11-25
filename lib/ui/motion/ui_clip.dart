import 'motion_spec.dart';

/// Samples one part of a UI clip at [tMs] (clamped, or wrapped for loops).
/// Widgets drive tMs from an AnimationController (value × clip duration).
PartPose sampleUiClip(
  MotionSpec spec,
  String clipName,
  String part,
  double tMs, {
  Map<String, double> vars = const {},
  PartPose? into,
}) {
  final clip = spec.ui(clipName);
  final pose = (into ?? PartPose())..reset();
  final local = clip.localTime(tMs);
  final sample = <double>[0, 0];
  for (final track in clip.tracks) {
    if (track.part != part) continue;
    track.sample(local, vars, sample);
    pose.combine(track.prop, sample[0], sample[1]);
  }
  return pose;
}

/// Total length to animate a UI clip for (keyframes past the declared
/// duration win, e.g. branch-reject's tint and banner-in's chip).
double uiClipDurationMs(MotionSpec spec, String clipName) =>
    spec.ui(clipName).effectiveDuration;
