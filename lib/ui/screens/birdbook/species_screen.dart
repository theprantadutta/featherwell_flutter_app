import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/cosmetics/catalog.dart';
import '../../../engine/model/level.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../state/economy.dart';
import '../../../state/services.dart';
import '../../birds/bird_preview.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_card.dart';
import '../../felt/svg_icon.dart';
import '../../routing/router.dart';
import '../../share/bird_card.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../wardrobe/item_names.dart';
import 'screen_header.dart';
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
      for (final slot in AccessorySlot.values)
        slot: ?wardrobe.wornBy(s, slot),
    };
    final owned = cosmeticCatalog.where(wardrobe.owns).toList();
    final reduce = reduceMotionOf(context, ref);
    final palette = speciesPalettes[s.name]!;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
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
                    onPressed: () =>
                        shareBirdCard(_cardKey, species: s, l10n: l10n),
                  ),
                ),
                Container(
                  height: 230,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: palette.light.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(Radii.xl),
                  ),
                  child: Center(
                    child: BirdPreview(
                        species: s, outfit: outfit, size: 210, animate: !reduce),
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
                                  biomeName(l10n, Biome.meadow)),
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
                    stitched: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.birdbookFactTitle.toUpperCase(),
                            style: text.overline.copyWith(color: c.primary)),
                        const SizedBox(height: 6),
                        Text(speciesFact(l10n, s), style: text.body),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    children: [
                      Expanded(child: Text(l10n.birdbookOutfits, style: text.title)),
                      Text(l10n.birdbookOutfitCount(owned.length, cosmeticCatalog.length),
                          style: text.headline.copyWith(color: c.inkMuted)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FeltCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (outfit.isEmpty)
                          Text(l10n.birdbookNoOutfit,
                              style: text.bodyS.copyWith(color: c.inkMuted))
                        else
                          for (final item in outfit.values)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  SvgIcon('check', size: 18, color: c.success),
                                  const SizedBox(width: 8),
                                  Expanded(
                                      child: Text(itemName(l10n, item),
                                          style: text.label)),
                                ],
                              ),
                            ),
                        const SizedBox(height: 10),
                        FeltButton(
                          label: l10n.birdbookOpenWardrobe,
                          icon: 'hanger',
                          variant: FeltButtonVariant.quiet,
                          size: FeltButtonSize.small,
                          reduceMotion: reduce,
                          onPressed: () => context.push(Routes.wardrobe),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
