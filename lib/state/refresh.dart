import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'daily.dart';
import 'economy.dart';
import 'progress.dart';
import 'purchases.dart';
import 'settings.dart';

/// Rebuilds every notifier from the store's snapshot (after an erase or a cloud merge).
void reloadStateFromStore(Ref ref) => ref
  ..invalidate(settingsProvider)
  ..invalidate(progressProvider)
  ..invalidate(walletProvider)
  ..invalidate(giftsProvider)
  ..invalidate(birdbookProvider)
  ..invalidate(wardrobeProvider)
  ..invalidate(hintAllowanceProvider)
  ..invalidate(dailyProvider)
  ..invalidate(entitlementsProvider);
