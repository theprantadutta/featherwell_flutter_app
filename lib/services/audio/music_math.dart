import 'dart:math' as math;

/// Seconds from [positionSeconds] until the next bar line (0 < result <= bar).
double secondsToNextBar(double positionSeconds, double barSeconds) {
  final into = positionSeconds % barSeconds;
  final left = barSeconds - into;
  return left < 1e-6 ? barSeconds : left;
}

/// Seconds until [beatsBefore] beats before the next bar line; skips to the
/// following bar if that moment has already passed.
double secondsToPickup(
    double positionSeconds, double barSeconds, double beatSeconds, int beatsBefore) {
  var wait = secondsToNextBar(positionSeconds, barSeconds) - beatsBefore * beatSeconds;
  while (wait < 0) {
    wait += barSeconds;
  }
  return wait;
}

/// Playback-speed ratio for a shift of [semitones].
double pitchRatio(num semitones) => math.pow(2, semitones / 12).toDouble();

/// Semitone shifts from [rootMidi] that land on the [scale]'s pitch classes,
/// within ±[maxShift].
List<int> chirpShifts(List<int> scale, int rootMidi, int maxShift) {
  final classes = {for (final n in scale) n % 12};
  return [
    for (var s = -maxShift; s <= maxShift; s++)
      if (classes.contains((rootMidi + s) % 12)) s,
  ];
}

/// Beat position (fractional beats since the loop start) for a stream position.
double beatPosition(double positionSeconds, double beatSeconds) =>
    positionSeconds / beatSeconds;
