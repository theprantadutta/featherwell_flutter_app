import 'package:material_ui/material_ui.dart';

/// One key: at [ms], [value]; [curve] eases the segment to the next key.
final class Key1 {
  const Key1(this.ms, this.value, [this.curve = Curves.linear]);
  final double ms;
  final double value;
  final Curve curve;
}

/// A scalar track sampled at a time in ms, holding the end values outside.
final class Track1 {
  const Track1(this.keys);
  final List<Key1> keys;

  double at(double ms) {
    if (ms <= keys.first.ms) return keys.first.value;
    for (var i = 0; i < keys.length - 1; i++) {
      final a = keys[i], b = keys[i + 1];
      if (ms <= b.ms) {
        final span = b.ms - a.ms;
        final t = span <= 0 ? 1.0 : (ms - a.ms) / span;
        return a.value + (b.value - a.value) * a.curve.transform(t);
      }
    }
    return keys.last.value;
  }
}
