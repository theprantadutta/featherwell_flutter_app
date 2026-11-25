import 'dart:io';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/ui/birds/bird_atlas.dart';
import 'package:featherwell_flutter_app/ui/birds/bird_painter.dart';
import 'package:featherwell_flutter_app/ui/motion/bird_animator.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<int> _opaquePixels(ui.Image image) async {
  final data = await image.toByteData();
  var n = 0;
  for (var i = 3; i < data!.lengthInBytes; i += 4) {
    if (data.getUint8(i) > 0) n++;
  }
  return n;
}

void main() {
  testWidgets('every species builds normal and bold atlases and paints',
      (tester) async {
    await tester.runAsync(() async {
      final spec = MotionSpec.parse(
          File('assets/motion/motion-spec.json').readAsStringSync());
      for (final species in Species.values) {
        final plain = await BirdAtlas.build(species, pixelsPerUnit: 2);
        final bold = await BirdAtlas.build(species, pixelsPerUnit: 2, bold: true);
        final crestEmpty = plain.rig.nodes['crest-slot']!.empty;
        expect(plain.parts.length, crestEmpty ? 10 : 11);

        Future<int> paintWith(BirdAtlas atlas) async {
          final recorder = ui.PictureRecorder();
          final animator = BirdAnimator(
              spec: spec, autoSchedule: false, species: species.name)
            ..tick(0);
          BirdPainter(atlas).paint(Canvas(recorder), animator.poses,
              feet: const Offset(80, 140), unitScale: 1);
          final image = await recorder.endRecording().toImage(160, 160);
          return _opaquePixels(image);
        }

        final plainPixels = await paintWith(plain);
        final boldPixels = await paintWith(bold);
        expect(plainPixels, greaterThan(3000), reason: '$species drew');
        expect(boldPixels, greaterThan(plainPixels), reason: 'bold rim grows');
        plain.dispose();
        bold.dispose();
      }
    });
  });
}
