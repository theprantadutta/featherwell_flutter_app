import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/display/refresh_rate_service.dart';
import 'autopilot.dart';
import 'settings.dart';

final displayRateProvider = Provider<DisplayRate>(
  (ref) => kAutopilot ? const NoDisplayRate() : PluginDisplayRate(),
);

/// Whether Settings shows the smooth-motion toggle (a 90/120 Hz Android screen).
final canGoFasterProvider = FutureProvider<bool>((ref) => ref.read(displayRateProvider).canGoFaster());

/// Keeps the display's rate in step with the setting, and reapplies it on resume.
final refreshRateSyncProvider = Provider<void>((ref) {
  final display = ref.read(displayRateProvider);
  void apply() => display.apply(high: ref.read(settingsProvider).highRefreshRate);
  ref.listen(settingsProvider.select((s) => s.highRefreshRate), (_, high) => display.apply(high: high),
      fireImmediately: true);
  final lifecycle = AppLifecycleListener(onResume: apply);
  ref.onDispose(lifecycle.dispose);
});
