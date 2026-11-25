import 'package:featherwell_flutter_app/engine/generator/pcg32.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matches the PCG32 reference output', () {
    // Reference: pcg32_random_r seeded with initstate=42, initseq=54.
    final rng = Pcg32(42, 54);
    expect([for (var i = 0; i < 6; i++) rng.nextUint32()], [
      0xa15c02b7, 0x7b47f409, 0xba1d3330, 0x83d2f293, 0xbfa4784b, 0xcbed606e,
    ]);
  });

  test('same seed, same sequence', () {
    final a = Pcg32(123);
    final b = Pcg32(123);
    for (var i = 0; i < 1000; i++) {
      expect(a.nextInt(97), b.nextInt(97));
    }
  });
}
