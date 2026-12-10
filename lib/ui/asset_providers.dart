import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/model/level.dart';
import '../engine/model/phase.dart';
import '../engine/model/species.dart';
import 'birds/bird_atlas.dart';
import 'birds/bird_painter.dart';
import 'board/scene_art.dart';
import 'motion/motion_spec.dart';

final motionSpecProvider = FutureProvider<MotionSpec>(
  (ref) => MotionSpec.load(),
);

/// Atlases for every species at a quantized resolution so resizes rarely rebuild.
final birdPaintersProvider =
    FutureProvider.family<
      Map<Species, BirdPainter>,
      ({double pixelsPerUnit, bool bold})
    >((ref, key) async {
      final painters = <Species, BirdPainter>{};
      for (final species in Species.values) {
        final atlas = await BirdAtlas.build(
          species,
          pixelsPerUnit: key.pixelsPerUnit,
          bold: key.bold,
        );
        painters[species] = BirdPainter(atlas);
      }
      ref.onDispose(() {
        for (final p in painters.values) {
          p.atlas.dispose();
        }
      });
      return painters;
    });

final sceneArtProvider =
    FutureProvider.family<SceneArt, ({Biome biome, bool night, Phase? phase})>((
      ref,
      key,
    ) async {
      final art = await SceneArt.load(
        key.biome,
        night: key.night,
        phase: key.phase,
      );
      ref.onDispose(art.dispose);
      return art;
    });

/// Rounds atlas resolution up to 0.5 px/u steps.
double quantizePixelsPerUnit(double value) => (value * 2).ceil() / 2;
