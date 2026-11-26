import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/content_width.dart';

import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../state/economy.dart';
import '../../birds/bird_preview.dart';
import '../../felt/felt_card.dart';
import '../../felt/felt_pressable.dart';
import '../../felt/instrument_tray.dart';
import '../../felt/stitch_border.dart';
import '../../felt/svg_icon.dart';
import '../../routing/router.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import 'future_silhouette.dart';
import 'screen_header.dart';
import 'species_text.dart';
import 'thread_progress.dart';

/// Total Birdbook slots: six launch species + six coming in biome updates.
const birdbookSlots = 12;

/// Birdbook (15): discovered species, launch species not yet seen, and the
/// six coming-soon species as placeholder silhouettes.
class BirdbookScreen extends ConsumerWidget {
  const BirdbookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final found = ref.watch(birdbookProvider);
    final share = found.length / birdbookSlots;
    return Scaffold(
      backgroundColor: c.bg,
      body: ContentWidth(child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: ScreenHeader(title: l10n.birdbookTitle)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: FeltCard(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.birdbookDiscovered(
                                found.length,
                                birdbookSlots,
                              ),
                              style: text.headline,
                            ),
                          ),
                          Text(
                            NumberFormat.percentPattern().format(share),
                            style: text.label.copyWith(color: c.inkMuted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ThreadProgress(value: share),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid.count(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.74,
                children: [
                  for (final s in Species.values)
                    found.contains(s)
                        ? _SpeciesTile(species: s)
                        : _LockedTile(
                            label: l10n.birdbookUnknown,
                            art: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                c.inkFaint.withValues(alpha: 0.55),
                                BlendMode.srcIn,
                              ),
                              child: LayoutBuilder(
                                builder: (context, box) => BirdPreview(
                                  species: s,
                                  size: box.biggest.shortestSide,
                                  animate: false,
                                ),
                              ),
                            ),
                          ),
                  for (
                    var i = 0;
                    i < birdbookSlots - Species.values.length;
                    i++
                  )
                    _LockedTile(
                      label: l10n.birdbookUnknown,
                      hint: l10n.birdbookComingSoon,
                      art: FutureSilhouette(
                        index: i,
                        color: c.inkFaint.withValues(alpha: 0.75),
                      ),
                    ),
                ],
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      )),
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
    return FeltPressable(
      semanticLabel: speciesName(l10n, species),
      reduceMotion: reduceMotionOf(context, ref),
      onPressed: () => context.push(Routes.species(species)),
      builder: (context, depth) => FeltCard(
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 10),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => BirdPreview(
                  species: species,
                  size: box.biggest.shortestSide,
                  animate: false,
                ),
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                speciesName(l10n, species),
                maxLines: 1,
                style: text.headline.copyWith(fontSize: 16),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgIcon(
                    instrumentIcons[species]!,
                    size: 14,
                    color: c.inkMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    instrumentName(l10n, species),
                    maxLines: 1,
                    style: text.caption.copyWith(
                      color: c.inkMuted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Not discovered yet: a sunken card with a dashed stitched border.
class _LockedTile extends StatelessWidget {
  const _LockedTile({required this.label, required this.art, this.hint});
  final String label;
  final String? hint;
  final Widget art;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Semantics(
      label: hint == null ? label : '$label, $hint',
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceSunken,
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
        child: CustomPaint(
          foregroundPainter: StitchBorderPainter(
            color: c.stitch,
            outerRadius: Radii.lg,
            inset: 2,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 14, 8, 10),
            child: Column(
              children: [
                Expanded(child: SizedBox.expand(child: art)),
                Text(
                  label,
                  style: text.headline.copyWith(
                    fontSize: 16,
                    color: c.inkFaint,
                  ),
                ),
                if (hint != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      hint!,
                      maxLines: 1,
                      style: text.caption.copyWith(
                        color: c.inkFaint,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
