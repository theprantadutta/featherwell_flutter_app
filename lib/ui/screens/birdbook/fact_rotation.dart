import 'dart:math';

import '../../../engine/model/species.dart';

/// Picks a different fact each time a species page opens: a random start per
/// launch, then the next fact on every visit, so none repeats until all are seen.
abstract final class FactRotation {
  static final _random = Random();
  static final Map<Species, int> _next = {};

  static int take(Species species, int count) {
    final i = _next[species] ?? _random.nextInt(count);
    _next[species] = (i + 1) % count;
    return i % count;
  }
}
