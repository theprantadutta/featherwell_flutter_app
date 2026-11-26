import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:featherwell_flutter_app/data/cosmetics/catalog.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/ui/birds/accessories.dart';
import 'package:featherwell_flutter_app/ui/birds/accessory_atlas.dart';
import 'package:featherwell_flutter_app/ui/birds/bird_atlas.dart';
import 'package:featherwell_flutter_app/ui/birds/bird_painter.dart';
import 'package:featherwell_flutter_app/ui/motion/bird_animator.dart';
import 'package:featherwell_flutter_app/ui/motion/motion_spec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _grids = String.fromEnvironment('ACCESSORY_GRID_DIR');
const _cell = 96.0;
const _ppu = 2.0;

/// The silhouette cues color-blind players rely on (owner's hard rule), plus
/// the eyes: a hat must never cover a bird's face.
List<String> _markers(Species s) => [
      'tail',
      'eyes',
      if (s == Species.cardinal || s == Species.owl) 'crest-slot',
    ];

/// An equipped item must actually show: at least this many changed pixels
/// (bows are small by design).
int _minVisiblePixels(AccessoryShape shape) => shape == AccessoryShape.bow ? 35 : 80;

Future<Uint8List> _rgba(ui.Image image) async =>
    (await image.toByteData())!.buffer.asUint8List();

void main() {
  late MotionSpec spec;
  setUpAll(() {
    spec = MotionSpec.parse(File('assets/motion/motion-spec.json').readAsStringSync());
  });

  List<PartPose> restPoses(Species s, {String? only}) {
    final animator = BirdAnimator(
        spec: spec, autoSchedule: false, species: s.name, random: Random(7))
      ..tick(0);
    final poses = [for (final p in animator.poses) PartPose()..copyFrom(p)];
    if (only != null) {
      for (final part in BirdPart.values) {
        if (part.specName != only && part != BirdPart.root) poses[part.index].opacity = 0;
      }
    }
    return poses;
  }

  Future<ui.Image> render(BirdPainter painter, List<PartPose> poses, BirdOutfit? outfit) {
    final recorder = ui.PictureRecorder();
    painter.paint(Canvas(recorder), poses,
        feet: const Offset(_cell / 2, _cell - 8), unitScale: _cell / 130, outfit: outfit);
    return recorder.endRecording().toImage(_cell.toInt(), _cell.toInt());
  }

  testWidgets('every item × species shows and leaves markers and eyes visible',
      (tester) async {
    await tester.runAsync(() async {
      final failures = <String>[];
      for (final bold in [false, true]) {
        for (final species in Species.values) {
          final atlas = await BirdAtlas.build(species, pixelsPerUnit: _ppu, bold: bold);
          final painter = BirdPainter(atlas);
          final bare = await _rgba(await render(painter, restPoses(species), null));
          final masks = <String, Uint8List>{
            for (final m in _markers(species))
              m: await _rgba(await render(painter, restPoses(species, only: m), null)),
          };
          for (final item in cosmeticCatalog) {
            final outfit = await buildOutfit(atlas.rig, [item], pixelsPerUnit: _ppu, bold: bold);
            expect(outfit.pieces.single.$1.image.width, greaterThan(0));
            final dressed = await _rgba(await render(painter, restPoses(species), outfit));
            var changed = 0;
            for (var i = 0; i < bare.length; i += 4) {
              final d = (bare[i] - dressed[i]).abs() +
                  (bare[i + 1] - dressed[i + 1]).abs() +
                  (bare[i + 2] - dressed[i + 2]).abs() +
                  (bare[i + 3] - dressed[i + 3]).abs();
              if (d > 60) changed++;
            }
            if (changed < _minVisiblePixels(item.shape)) {
              failures.add('${species.name}: ${item.id} barely visible '
                  '($changed px)${bold ? ' (bold)' : ''}');
            }
            for (final entry in masks.entries) {
              var visible = 0, covered = 0;
              for (var i = 3; i < entry.value.length; i += 4) {
                if (entry.value[i] < 200) continue;
                visible++;
                final d = (bare[i - 3] - dressed[i - 3]).abs() +
                    (bare[i - 2] - dressed[i - 2]).abs() +
                    (bare[i - 1] - dressed[i - 1]).abs();
                if (d > 60) covered++;
              }
              final share = visible == 0 ? 0 : covered / visible;
              if (share > 0.05) {
                failures.add('${species.name} ${entry.key} ${(share * 100).round()}% '
                    'covered by ${item.id}${bold ? ' (bold)' : ''}');
              }
            }
          }
          atlas.dispose();
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('writes the item × species grid', (tester) async {
    if (_grids.isEmpty) return;
    await tester.runAsync(() async {
      for (final shape in AccessoryShape.values) {
        final items = [for (final i in cosmeticCatalog) if (i.shape == shape) i];
        final cols = Species.values.length * 2;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawRect(Rect.fromLTWH(0, 0, cols * _cell, items.length * _cell),
            Paint()..color = const Color(0xFFF6EEDF));
        for (var b = 0; b < 2; b++) {
          for (var s = 0; s < Species.values.length; s++) {
            final species = Species.values[s];
            final atlas = await BirdAtlas.build(species, pixelsPerUnit: _ppu, bold: b == 1);
            final painter = BirdPainter(atlas);
            for (var r = 0; r < items.length; r++) {
              final outfit = await buildOutfit(atlas.rig, [items[r]],
                  pixelsPerUnit: _ppu, bold: b == 1);
              canvas.save();
              canvas.translate((b * Species.values.length + s) * _cell, r * _cell);
              painter.paint(canvas, restPoses(species),
                  feet: const Offset(_cell / 2, _cell - 8),
                  unitScale: _cell / 130,
                  outfit: outfit);
              canvas.restore();
            }
          }
        }
        final image = await recorder
            .endRecording()
            .toImage((cols * _cell).toInt(), (items.length * _cell).toInt());
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_grids/accessory_grid_${shape.file}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  }, timeout: const Timeout(Duration(minutes: 5)));

  tearDownAll(AccessoryAtlas.clear);
}
