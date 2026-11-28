import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/purchases/products.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../services/purchases/purchase_controller.dart';
import '../../../state/purchases.dart';
import '../../common/felt_snack.dart';

String productName(AppLocalizations l10n, String productId) => switch (productId) {
      ProductIds.removeAds => l10n.storeRemoveAds,
      ProductIds.packKnits => l10n.storeKnits,
      ProductIds.packBlooms => l10n.storeBlooms,
      ProductIds.packParty => l10n.storeParty,
      ProductIds.supporterBundle => l10n.storeBundle,
      _ => productId,
    };

/// The toast for a purchase outcome; null when nothing should show (a cancel).
String? purchaseMessage(AppLocalizations l10n, PurchaseEvent event) => switch (event) {
      PurchaseDelivered(:final productId) =>
        l10n.storeThanks(productName(l10n, productId)),
      PurchasePending() => l10n.storePending,
      PurchaseCanceled() => null,
      PurchaseFailed(:final reason) when reason == 'unavailable' => l10n.storeUnavailable,
      PurchaseFailed(:final reason) when reason.startsWith('unavailable:') =>
        l10n.storeItemUnavailable,
      PurchaseFailed() => l10n.storeFailed,
    };

/// Restore from the Store or Settings, with a toast for the result.
Future<void> restorePurchases(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final result = await ref.read(purchaseControllerProvider).restore();
  if (!context.mounted) return;
  showFeltSnack(context, switch (result) {
    RestoreResult.restored => l10n.storeRestored,
    RestoreResult.nothingToRestore => l10n.storeNothingToRestore,
    RestoreResult.unavailable => l10n.storeUnavailable,
    RestoreResult.failed => l10n.storeRestoreFailed,
  });
}
