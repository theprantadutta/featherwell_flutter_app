/// PCG32 (XSH RR), so generated levels never depend on the SDK's Random.
/// Relies on 64-bit wrapping ints: run generation on the Dart VM, not the web.
final class Pcg32 {
  Pcg32(int seed, [int stream = 54]) : _inc = (stream << 1) | 1 {
    _step();
    _state += seed;
    _step();
  }

  static const int _multiplier = 6364136223846793005;
  static const int _mask32 = 0xFFFFFFFF;

  final int _inc;
  int _state = 0;

  int nextUint32() {
    final old = _state;
    _step();
    final xorshifted = (((old >>> 18) ^ old) >>> 27) & _mask32;
    final rot = old >>> 59;
    return ((xorshifted >>> rot) | (xorshifted << ((-rot) & 31))) & _mask32;
  }

  /// Uniform in [0, max) without modulo bias.
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max');
    final threshold = (0x100000000 - max) % max;
    while (true) {
      final r = nextUint32();
      if (r >= threshold) return r % max;
    }
  }

  double nextDouble() => nextUint32() / 0x100000000;

  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final t = list[i];
      list[i] = list[j];
      list[j] = t;
    }
  }

  void _step() => _state = _state * _multiplier + _inc;
}
