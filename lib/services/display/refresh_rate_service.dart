import 'dart:io';

import 'package:refresh_rate/refresh_rate.dart';

/// The display's refresh rate: Android takes our vote, other platforms decide alone.
abstract interface class DisplayRate {
  /// True when the screen can go faster than 60 Hz and we can ask it to.
  Future<bool> canGoFaster();
  Future<void> apply({required bool high});
}

final class NoDisplayRate implements DisplayRate {
  const NoDisplayRate();
  @override
  Future<bool> canGoFaster() async => false;
  @override
  Future<void> apply({required bool high}) async {}
}

final class PluginDisplayRate implements DisplayRate {
  @override
  Future<bool> canGoFaster() async {
    if (!Platform.isAndroid) return false;
    try {
      final info = await RefreshRate.refresh();
      return info.maxRate > 61;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> apply({required bool high}) async {
    if (!Platform.isAndroid) return;
    try {
      await (high ? RefreshRate.preferMax() : RefreshRate.preferDefault());
    } catch (_) {}
  }
}
