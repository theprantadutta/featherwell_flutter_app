import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/content_width.dart';

import '../../../data/cosmetics/catalog.dart';
import '../../../engine/model/level.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../services/analytics/game_events.dart';
import '../../../state/analytics.dart';
import '../../../state/economy.dart';
import '../../../state/services.dart';
import '../../birds/bird_preview.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_card.dart';
import '../../felt/felt_pressable.dart';
import '../../felt/stitch_border.dart';
import '../../felt/svg_icon.dart';
import '../../routing/router.dart';
import '../../share/bird_card.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../wardrobe/item_names.dart';
import '../../common/locale_text.dart';
import 'screen_header.dart';
import 'fact_rotation.dart';
import 'species_text.dart';

/// One species: big animated bird in its outfit, personality, instrument
/// sample, a real-bird fact, outfits and the share card.
class SpeciesScreen extends ConsumerStatefulWidget {
  const SpeciesScreen({super.key, required this.species});

  final Species species;

  @override
  ConsumerState<SpeciesScreen> createState() => _SpeciesScreenState();
}

class _SpeciesScreenState extends ConsumerState<SpeciesScreen> {
  final _cardKey = GlobalKey();
  late final int _factIndex = FactRotation.take(widget.species, 10);
  Timer? _sampleTimer;
  bool _sampling = false;

  @override
  void dispose() {
    _sampleTimer?.cancel();
    if (_sampling) ref.read(audioProvider).value?.music.stop();
    super.dispose();
  }

  Future<void> _playSample() async {
    final audio = ref.read(audioProvider).value;
    if (audio == null) return;
    setState(() => _sampling = true);
    if (!audio.music.isPlaying) await audio.music.start(Biome.meadow.name);
    audio.music.setStems([widget.species.name]);
    _sampleTimer?.cancel();
    _sampleTimer = Timer(const Duration(seconds: 5), () {
      audio.music.stop();
      if (mounted) setState(() => _sampling = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final s = widget.species;
    final wardrobe = ref.watch(wardrobeProvider);
    final outfit = <AccessorySlot, CosmeticItem>{
      for (final slot in AccessorySlot.values) slot: ?wardrobe.wornBy(s, slot),
    };
    final owned = cosmeticCatalog.where(wardrobe.owns).toList();
    final shown = _outfitChoices(wardrobe, outfit);
    final reduce = reduceMotionOf(context, ref);
    final palette = speciesPalettes[s.name]!;

    return Scaffold(
      backgroundColor: c.bg,
      body: ContentWidth(child: SafeArea(
        child: Stack(
          children: [
            Positioned(
              left: -1000,
              top: 0,
              child: RepaintBoundary(
                key: _cardKey,
                child: Theme(
                  data: Theme.of(context),
                  child: BirdCard(species: s, outfit: outfit),
                ),
              ),
            ),
            ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                ScreenHeader(
                  title: '',
                  trailing: FeltIconButton(
                    icon: 'share',
                    round: true,
                    semanticLabel: l10n.shareButton,
                    reduceMotion: reduce,
                    onPressed: () {
                      unawaited(ref.read(analyticsProvider).shareBirdCard(species: s.name));
                      shareBirdCard(_cardKey, species: s, l10n: l10n);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AspectRatio(
                    aspectRatio: 1.32,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors:
                              Theme.of(context).brightness == Brightness.dark
                              ? [
                                  palette.light.withValues(alpha: 0.32),
                                  palette.light.withValues(alpha: 0.16),
                                ]
                              : [
                                  Color.lerp(
                                    palette.light,
                                    c.surfaceRaised,
                                    0.25,
                                  )!,
                                  Color.lerp(
                                    palette.light,
                                    c.surfaceRaised,
                                    0.6,
                                  )!,
                                ],
                        ),
                        borderRadius: BorderRadius.circular(Radii.xl),
                        boxShadow: Elevations.e1.shadows(
                          c.surfaceEdge,
                          c.shadow,
                        ),
                      ),
                      child: CustomPaint(
                        foregroundPainter: StitchBorderPainter(
                          color: c.stitch,
                          outerRadius: Radii.xl,
                          inset: 8,
                        ),
                        child: Center(
                          child: LayoutBuilder(
                            builder: (context, box) => BirdPreview(
                              species: s,
                              outfit: outfit,
                              size: box.biggest.shortestSide * 0.92,
                              animate: !reduce,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(speciesName(l10n, s), style: text.display),
                            Text(
                              l10n.birdbookPersonalityHome(
                                speciesPersonality(l10n, s),
                                biomeName(l10n, Biome.meadow),
                              ),
                              style: text.body.copyWith(color: c.inkMuted),
                            ),
                          ],
                        ),
                      ),
                      FeltButton(
                        label: instrumentName(l10n, s),
                        icon: _sampling ? 'sound' : 'play',
                        size: FeltButtonSize.small,
                        variant: FeltButtonVariant.secondary,
                        reduceMotion: reduce,
                        onPressed: _playSample,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: FeltCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgIcon('info', size: 26, color: c.secondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                upperFor(context, l10n.birdbookFactTitle),
                                style: text.overline.copyWith(
                                  color: c.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(speciesFacts(l10n, s)[_factIndex], style: text.body),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l10n.birdbookOutfits, style: text.title),
                      ),
                      Text(
                        l10n.birdbookOutfitCount(
                          owned.length,
                          cosmeticCatalog.length,
                        ),
                        style: text.headline.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.92,
                    children: [
                      for (final item in shown)
                        _OutfitTile(
                          species: s,
                          item: item,
                          owned: wardrobe.owns(item),
                          wearing: outfit[item.slot]?.id == item.id,
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: FeltButton(
                    label: l10n.birdbookOpenWardrobe,
                    icon: 'hanger',
                    variant: FeltButtonVariant.quiet,
                    size: FeltButtonSize.small,
                    expand: true,
                    reduceMotion: reduce,
                    onPressed: () => context.push(Routes.wardrobeFor(s)),
                  ),
                ),
              ],
            ),
          ],
        ),
      )),
    );
  }
}

/// Worn items first, then owned ones, then a few to unlock (up to six).
List<CosmeticItem> _outfitChoices(
  Wardrobe wardrobe,
  Map<AccessorySlot, CosmeticItem> outfit,
) {
  final out = <CosmeticItem>[...outfit.values];
  for (final item in cosmeticCatalog) {
    if (out.length >= 6) break;
    if (wardrobe.owns(item) && !out.contains(item)) out.add(item);
  }
  for (final item in cosmeticCatalog) {
    if (out.length >= 3) break;
    if (!out.contains(item) && item.colorway == Colorway.classic) out.add(item);
  }
  return out;
}

/// One outfit on this species; tap to wear it (or take it off), or open the
/// wardrobe when it isn't owned yet.
class _OutfitTile extends ConsumerWidget {
  const _OutfitTile({
    required this.species,
    required this.item,
    required this.owned,
    required this.wearing,
  });

  final Species species;
  final CosmeticItem item;
  final bool owned;
  final bool wearing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final notifier = ref.read(wardrobeProvider.notifier);
    final bird = LayoutBuilder(
      builder: (context, box) => BirdPreview(
        species: species,
        outfit: {item.slot: item},
        size: box.biggest.shortestSide,
        animate: false,
      ),
    );
    return FeltPressable(
      semanticLabel: itemName(l10n, item),
      reduceMotion: reduceMotionOf(context, ref),
      onPressed: () {
        if (!owned) {
          context.push(Routes.wardrobeFor(species));
        } else if (wearing) {
          notifier.unequip(species, item.slot);
        } else {
          notifier.equip(species, item);
        }
      },
      builder: (context, depth) => CustomPaint(
        foregroundPainter: wearing
            ? StitchBorderPainter(
                color: c.secondary,
                outerRadius: Radii.lg,
                inset: 3,
              )
            : null,
        child: FeltCard(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
          color: owned ? null : c.surfaceSunken,
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: owned
                        ? bird
                        : Opacity(
                            opacity: 0.5,
                            child: ColorFiltered(
                              colorFilter: const ColorFilter.matrix(_greyscale),
                              child: bird,
                            ),
                          ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      itemName(l10n, item),
                      maxLines: 1,
                      style: text.label.copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
              if (!owned)
                Positioned(
                  right: 2,
                  top: 0,
                  child: SvgIcon('lock', size: 18, color: c.inkFaint),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

const _greyscale = <double>[
  0.33, 0.33, 0.33, 0, 0, //
  0.33, 0.33, 0.33, 0, 0, //
  0.33, 0.33, 0.33, 0, 0, //
  0, 0, 0, 1, 0, //
];
