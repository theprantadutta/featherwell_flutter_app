import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/content_width.dart';

import '../../../data/cosmetics/catalog.dart';
import '../../../data/purchases/products.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../services/purchases/purchase_controller.dart';
import '../../../state/analytics.dart';
import '../../../state/economy.dart';
import '../../../state/purchases.dart';
import '../../birds/bird_preview.dart';
import '../../common/felt_snack.dart';
import '../../common/links.dart';
import '../../common/open_link.dart';
import '../../common/screen_header.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_card.dart';
import '../../felt/pills.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../../common/locale_text.dart';
import 'purchase_feedback.dart';

/// Store (19): Remove Ads, the Supporter Bundle and three outfit packs.
class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  StreamSubscription<PurchaseEvent>? _events;

  @override
  void initState() {
    super.initState();
    final controller = ref.read(purchaseControllerProvider);
    _events = controller.events.listen((event) {
      if (!mounted) return;
      final message = purchaseMessage(AppLocalizations.of(context), event);
      if (message != null) showFeltSnack(context, message);
    });
    unawaited(ref.read(analyticsProvider).log('store_viewed'));
    unawaited(controller.loadProducts());
  }

  @override
  void dispose() {
    unawaited(_events?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final feathers = ref.watch(walletProvider);
    final owned = ref.watch(entitlementsProvider);
    final store = ref.watch(storeStateProvider);
    final controller = ref.read(purchaseControllerProvider);

    void buy(String productId) {
      if (!store.available) {
        showFeltSnack(context, l10n.storeUnavailable);
        return;
      }
      unawaited(controller.buy(productId));
    }

    String price(String id) =>
        store.comingSoon.contains(id) ? l10n.storeComingSoon : store.prices[id]!;

    final bundleOwned = owned.containsAll(ProductIds.bundleContents);
    // Buying the bundle on top of a pack would charge again for it; buy the rest singly.
    final showBundle =
        bundleOwned || owned.intersection(ProductIds.bundleContents).isEmpty;

    return Scaffold(
      backgroundColor: c.bg,
      body: ContentWidth(child: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: l10n.storeTitle,
              trailing: CounterPill(
                value: NumberFormat.decimalPattern().format(feathers),
                semanticLabel: l10n.homeFeathers('$feathers'),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  FeltCard(
                    stitched: true,
                    color: _heroColor(context),
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(upperFor(context, l10n.storeOneTime),
                                      style: text.overline.copyWith(color: c.primary)),
                                  const SizedBox(height: 4),
                                  Text(l10n.storeRemoveAds, style: text.title),
                                  const SizedBox(height: 6),
                                  Text(l10n.storeRemoveAdsBody,
                                      style: text.bodyS.copyWith(color: c.inkMuted)),
                                ],
                              ),
                            ),
                            const BirdPreview(species: Species.cardinal, size: 96),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (owned.contains(ProductIds.removeAds))
                          Center(
                            child: Text(l10n.storeOwned,
                                style: text.label.copyWith(color: c.success)),
                          )
                        else
                          FeltButton(
                            label: store.comingSoon.contains(ProductIds.removeAds)
                                ? l10n.storeComingSoon
                                : l10n.storeRemoveAdsButton(price(ProductIds.removeAds)),
                            expand: true,
                            busy: store.busy.contains(ProductIds.removeAds),
                            onPressed: () => buy(ProductIds.removeAds),
                          ),
                      ],
                    ),
                  ),
                  if (showBundle) ...[
                    const SizedBox(height: 14),
                    _BundleCard(
                      price: price(ProductIds.supporterBundle),
                      saves: store.bundleSaves,
                      owned: bundleOwned,
                      busy: store.busy.contains(ProductIds.supporterBundle),
                      onBuy: () => buy(ProductIds.supporterBundle),
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 22, 6, 10),
                    child: Text(l10n.storeOutfitPacks, style: text.headline),
                  ),
                  for (final (pack, title, body, tint, species) in [
                    (OutfitPack.knits, l10n.storeKnits, l10n.storeKnitsBody,
                        _pastel(Species.robin), const [Species.robin, Species.owl]),
                    (OutfitPack.blooms, l10n.storeBlooms, l10n.storeBloomsBody,
                        _pastel(Species.cardinal), const [Species.cardinal, Species.finch]),
                    (OutfitPack.party, l10n.storeParty, l10n.storePartyBody,
                        _pastel(Species.bluebird), const [Species.parakeet, Species.bluebird]),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PackCard(
                        pack: pack,
                        title: title,
                        body: body,
                        tint: tint,
                        species: species,
                        price: price(ProductIds.forPack(pack)),
                        owned: owned.contains(ProductIds.forPack(pack)),
                        busy: store.busy.contains(ProductIds.forPack(pack)),
                        onBuy: () => buy(ProductIds.forPack(pack)),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => restorePurchases(context, ref),
                      icon: SvgIcon('restore', size: 20, color: c.secondary),
                      label: Text(l10n.storeRestore,
                          style: text.label.copyWith(color: c.secondary, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  _LegalLinks(
                    onPrivacy: () => openLink(context, ref, privacyPolicyUrl),
                    onTerms: () => openLink(context, ref, termsOfServiceUrl),
                  ),
                ],
              ),
            ),
          ],
        ),
      )),
    );
  }
}

/// Day: a warm star tint; night: the owl's purple, as in 19-store-dark.
Color _heroColor(BuildContext context) {
  final c = FeltColors.of(context);
  final night = Theme.of(context).brightness == Brightness.dark;
  final tint = night
      ? speciesPalettes['owl']!.main.withValues(alpha: 0.28)
      : c.star.withValues(alpha: 0.18);
  return Color.alphaBlend(tint, c.surface);
}

/// Pack pictures stay light pastels in both themes (the mockup's felt swatches).
Color _pastel(Species s) => Color.alphaBlend(
    speciesPalettes[s.name]!.light.withValues(alpha: 0.42), const Color(0xFFFFFBF5));

/// Small privacy and terms links under the store.
class _LegalLinks extends StatelessWidget {
  const _LegalLinks({required this.onPrivacy, required this.onTerms});
  final VoidCallback onPrivacy;
  final VoidCallback onTerms;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final style = FeltTextStyles.of(context)
        .caption
        .copyWith(color: c.inkMuted, decoration: TextDecoration.underline);
    Widget link(String label, VoidCallback onTap) => TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          child: Text(label, style: style),
        );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        link(l10n.storePrivacy, onPrivacy),
        Text('·', style: style.copyWith(decoration: TextDecoration.none)),
        link(l10n.storeTerms, onTerms),
      ],
    );
  }
}

class _BundleCard extends StatelessWidget {
  const _BundleCard({
    required this.price,
    required this.saves,
    required this.owned,
    required this.busy,
    required this.onBuy,
  });
  final String price;
  final String saves;
  final bool owned;
  final bool busy;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return FeltCard(
      stitched: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (saves.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: c.success,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(l10n.storeBestValue(saves),
                  style: text.label.copyWith(color: c.onSecondary)),
            ),
            const SizedBox(height: 8),
          ],
          Text(l10n.storeBundle, style: text.title),
          const SizedBox(height: 4),
          Text(l10n.storeBundleBody, style: text.bodyS.copyWith(color: c.inkMuted)),
          const SizedBox(height: 12),
          if (owned)
            Center(child: Text(l10n.storeOwned, style: text.label.copyWith(color: c.success)))
          else
            FeltButton(
              label: price,
              variant: FeltButtonVariant.secondary,
              expand: true,
              busy: busy,
              onPressed: onBuy,
            ),
        ],
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  const _PackCard({
    required this.pack,
    required this.title,
    required this.body,
    required this.tint,
    required this.species,
    required this.price,
    required this.owned,
    required this.busy,
    required this.onBuy,
  });

  final OutfitPack pack;
  final String title;
  final String body;
  final Color tint;
  final List<Species> species;
  final String price;
  final bool owned;
  final bool busy;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final items = cosmeticCatalog.where((i) => i.pack == pack).toList();
    final buy = owned
        ? Text(l10n.storeOwned, style: text.label.copyWith(color: c.success))
        : FeltButton(
            label: price,
            size: FeltButtonSize.small,
            variant: FeltButtonVariant.secondary,
            busy: busy,
            onPressed: onBuy,
          );
    // Small phones: long names and local prices don't fit side by side.
    final narrow = MediaQuery.sizeOf(context).width < 400;
    return FeltCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 132,
            height: 76,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < species.length && i < items.length; i++)
                  BirdPreview(
                    species: species[i],
                    size: 60,
                    animate: false,
                    outfit: {items[i].slot: items[i]},
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.headline),
                Text(body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyS.copyWith(color: c.inkMuted)),
                if (narrow) ...[const SizedBox(height: 8), buy],
              ],
            ),
          ),
          if (!narrow) ...[const SizedBox(width: 8), buy],
        ],
      ),
    );
  }
}
