import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../state/economy.dart';
import '../../birds/bird_preview.dart';
import '../../felt/felt_card.dart';
import '../../felt/felt_pressable.dart';
import '../../routing/router.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import 'screen_header.dart';
import 'species_text.dart';
import 'thread_progress.dart';

/// Total Birdbook slots: six launch species + six coming in biome updates.
const birdbookSlots = 12;

/// Silhouette stand-ins for the future species (placeholder art).
const _comingSoon = [
  Species.finch,
  Species.bluebird,
  Species.parakeet,
  Species.robin,
  Species.cardinal,
  Species.owl,
];

class BirdbookScreen extends ConsumerWidget {
  const BirdbookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final found = ref.watch(birdbookProvider);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width < 380 ? 3 : 3;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: ScreenHeader(title: l10n.birdbookTitle)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: FeltCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.birdbookDiscovered(found.length, birdbookSlots),
                          style: text.headline),
                      const SizedBox(height: 10),
                      ThreadProgress(value: found.length / birdbookSlots),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid.count(
                crossAxisCount: columns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
                children: [
                  for (final s in Species.values)
                    found.contains(s)
                        ? _SpeciesTile(species: s)
                        : _SilhouetteTile(species: s, label: l10n.birdbookUnknown),
                  for (final s in _comingSoon)
                    _SilhouetteTile(species: s, label: l10n.birdbookComingSoon),
                ],
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _SpeciesTile extends ConsumerWidget {
  const _SpeciesTile({required this.species});
  final Species species;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final palette = speciesPalettes[species.name]!;
    return FeltPressable(
      semanticLabel: speciesName(l10n, species),
      reduceMotion: reduceMotionOf(context, ref),
      onPressed: () => context.push(Routes.species(species)),
      builder: (context, depth) => FeltCard(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: palette.light.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(Radii.sm),
                ),
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, box) => BirdPreview(
                      species: species,
                      size: box.biggest.shortestSide * 0.95,
                      animate: false,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(speciesName(l10n, species),
                style: text.label, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(instrumentName(l10n, species),
                style: text.caption.copyWith(color: c.inkMuted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _SilhouetteTile extends StatelessWidget {
  const _SilhouetteTile({required this.species, required this.label});
  final Species species;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Semantics(
      label: label,
      child: FeltCard(
        padding: const EdgeInsets.all(8),
        color: c.surfaceSunken,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: LayoutBuilder(
                  builder: (context, box) => ColorFiltered(
                    colorFilter: ColorFilter.mode(
                        c.inkFaint.withValues(alpha: 0.55), BlendMode.srcIn),
                    child: BirdPreview(
                      species: species,
                      size: box.biggest.shortestSide * 0.95,
                      animate: false,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: text.label.copyWith(color: c.inkFaint),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
