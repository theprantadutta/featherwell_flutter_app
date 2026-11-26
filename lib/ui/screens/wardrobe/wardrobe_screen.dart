import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/cosmetics/catalog.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../state/economy.dart';
import '../../birds/bird_preview.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_card.dart';
import '../../felt/felt_modal.dart';
import '../../felt/felt_pressable.dart';
import '../../felt/stitch_border.dart';
import '../../felt/svg_icon.dart';
import '../../routing/router.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../birdbook/screen_header.dart';
import '../birdbook/species_text.dart';
import 'item_names.dart';

const _colorwayDots = {
  Colorway.meadow: Color(0xFF5CC163),
  Colorway.blossom: Color(0xFFFF8DB8),
  Colorway.autumn: Color(0xFFE3672B),
  Colorway.night: Color(0xFF3B4688),
};

/// Dress the birds: preview, species picker, Hats / Scarves, item grid.
class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({super.key});

  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  Species _species = Species.robin;
  AccessorySlot _slot = AccessorySlot.hat;

  Map<AccessorySlot, CosmeticItem> _outfit(Wardrobe w) => {
        for (final slot in AccessorySlot.values) slot: ?w.wornBy(_species, slot),
      };

  Future<void> _tap(CosmeticItem item) async {
    final wardrobe = ref.read(wardrobeProvider);
    final notifier = ref.read(wardrobeProvider.notifier);
    if (wardrobe.owns(item)) {
      if (wardrobe.wornBy(_species, item.slot)?.id == item.id) {
        notifier.unequip(_species, item.slot);
      } else {
        notifier.equip(_species, item);
      }
      return;
    }
    if (item.pack != null) {
      context.push(Routes.store);
      return;
    }
    final bought = await showFeltModal<bool>(
      context,
      barrierDismissible: true,
      reduceMotion: reduceMotionOf(context, ref),
      builder: (_) => _BuySheet(item: item, species: _species),
    );
    if (bought == true && mounted) notifier.equip(_species, item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final wardrobe = ref.watch(wardrobeProvider);
    final reduce = reduceMotionOf(context, ref);
    final items = cosmeticCatalog.where((i) => i.slot == _slot).toList();
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ScreenHeader(
                  title: l10n.wardrobeTitle, trailing: const FeatherBalance()),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: FeltCard(
                  stitched: true,
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    height: width < 380 ? 180 : 230,
                    child: Center(
                      child: BirdPreview(
                        key: ValueKey(_species),
                        species: _species,
                        outfit: _outfit(wardrobe),
                        size: width < 380 ? 170 : 220,
                        animate: !reduce,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 64,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final s in Species.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _SpeciesChip(
                          species: s,
                          selected: s == _species,
                          onTap: () => setState(() => _species = s),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: _SlotTabs(
                  slot: _slot,
                  onChanged: (s) => setState(() => _slot = s),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid.count(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: width < 380 ? 0.72 : 0.8,
                children: [
                  for (final item in items)
                    _ItemTile(
                      item: item,
                      owned: wardrobe.owns(item),
                      wearing: wardrobe.wornBy(_species, item.slot)?.id == item.id,
                      onTap: () => _tap(item),
                    ),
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

class _SpeciesChip extends ConsumerWidget {
  const _SpeciesChip({required this.species, required this.selected, required this.onTap});

  final Species species;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = FeltColors.of(context);
    return Semantics(
      selected: selected,
      button: true,
      label: speciesName(AppLocalizations.of(context), species),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: c.surfaceRaised,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(
                color: selected ? c.secondary : c.surfaceEdge, width: selected ? 3 : 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.md - 2),
            child: BirdPreview(species: species, size: 56, animate: false),
          ),
        ),
      ),
    );
  }
}

class _SlotTabs extends StatelessWidget {
  const _SlotTabs({required this.slot, required this.onChanged});

  final AccessorySlot slot;
  final ValueChanged<AccessorySlot> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    Widget tab(AccessorySlot s, String label) {
      final on = s == slot;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          child: GestureDetector(
            onTap: () => onChanged(s),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: on
                  ? BoxDecoration(
                      color: c.surfaceRaised,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [BoxShadow(color: c.surfaceEdge, offset: const Offset(0, 3))],
                    )
                  : null,
              child: Text(label,
                  style: text.label.copyWith(color: on ? c.ink : c.inkMuted)),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: c.surfaceSunken, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        tab(AccessorySlot.hat, l10n.wardrobeTabHats),
        tab(AccessorySlot.neck, l10n.wardrobeTabScarves),
      ]),
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({
    required this.item,
    required this.owned,
    required this.wearing,
    required this.onTap,
  });

  final CosmeticItem item;
  final bool owned;
  final bool wearing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final pack = item.pack;
    final Widget status;
    if (wearing) {
      status = Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration:
            BoxDecoration(color: c.secondary, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const SvgIcon('check', size: 14, color: Color(0xFFFFFFFF)),
          const SizedBox(width: 4),
          Flexible(
            child: Text(l10n.wardrobeWearing,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.caption.copyWith(color: const Color(0xFFFFFFFF))),
          ),
        ]),
      );
    } else if (owned) {
      status = Text(l10n.wardrobeOwned, style: text.caption.copyWith(color: c.inkMuted));
    } else if (pack != null) {
      status = Row(mainAxisSize: MainAxisSize.min, children: [
        SvgIcon('lock', size: 14, color: c.inkFaint),
        const SizedBox(width: 3),
        Flexible(
          child: Text(packName(l10n, pack),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.caption.copyWith(color: c.inkFaint)),
        ),
      ]);
    } else {
      status = Row(mainAxisSize: MainAxisSize.min, children: [
        SvgIcon('feather', size: 16, color: c.feather),
        const SizedBox(width: 3),
        Text(NumberFormat.decimalPattern().format(item.price),
            style: text.number.copyWith(fontSize: 16)),
      ]);
    }
    final dot = _colorwayDots[item.colorway];
    return FeltPressable(
      semanticLabel: itemName(l10n, item),
      reduceMotion: reduceMotionOf(context, ref),
      onPressed: onTap,
      builder: (context, depth) => CustomPaint(
        foregroundPainter: wearing
            ? StitchBorderPainter(color: c.secondary, outerRadius: Radii.lg, inset: 3)
            : null,
        child: FeltCard(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
          color: pack != null && !owned ? c.surfaceSunken : null,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SvgPicture.asset('assets/birds/accessories/${item.shape.file}.svg',
                        height: 44, fit: BoxFit.contain),
                    if (dot != null)
                      Positioned(
                        right: 4,
                        top: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                        ),
                      ),
                  ],
                ),
              ),
              Text(itemName(l10n, item),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.label.copyWith(fontSize: 13)),
              const SizedBox(height: 4),
              status,
            ],
          ),
        ),
      ),
    );
  }
}

class _BuySheet extends ConsumerWidget {
  const _BuySheet({required this.item, required this.species});

  final CosmeticItem item;
  final Species species;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final balance = ref.watch(walletProvider);
    final price = item.price ?? 0;
    final short = price - balance;
    final reduce = reduceMotionOf(context, ref);
    return FeltModalSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(itemName(l10n, item), style: text.title, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          BirdPreview(
              species: species, outfit: {item.slot: item}, size: 140, animate: !reduce),
          const SizedBox(height: 8),
          Row(mainAxisSize: MainAxisSize.min, children: [
            SvgIcon('feather', size: 20, color: c.feather),
            const SizedBox(width: 4),
            Text(NumberFormat.decimalPattern().format(price), style: text.number),
          ]),
          if (short > 0) ...[
            const SizedBox(height: 6),
            Text(l10n.wardrobeNeedMore(short),
                textAlign: TextAlign.center,
                style: text.bodyS.copyWith(color: c.inkMuted)),
          ],
          const SizedBox(height: 16),
          FeltButton(
            label: l10n.wardrobeBuy,
            expand: true,
            reduceMotion: reduce,
            onPressed: short > 0
                ? null
                : () {
                    final ok = ref.read(wardrobeProvider.notifier).buy(item);
                    Navigator.of(context).pop(ok);
                  },
          ),
          const SizedBox(height: 10),
          FeltButton(
            label: l10n.wardrobeCancel,
            variant: FeltButtonVariant.quiet,
            expand: true,
            reduceMotion: reduce,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
