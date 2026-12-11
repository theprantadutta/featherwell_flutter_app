import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/audio/audio_service.dart';
import '../services/audio/volume_source.dart';
import '../services/haptics/haptics_service.dart';
import 'settings.dart';

/// Initialized once; null if audio fails to start (the game still plays).
final audioProvider = FutureProvider<AudioService?>((ref) async {
  final audio = AudioService();
  try {
    await audio.init();
  } on Object {
    return null;
  }
  ref.onDispose(audio.dispose);
  // Nothing plays while the app is in the background.
  final state = WidgetsBinding.instance.lifecycleState;
  audio.setSuspended(state == AppLifecycleState.hidden || state == AppLifecycleState.paused);
  final lifecycle = AppLifecycleListener(
    onHide: () => audio.setSuspended(true),
    onShow: () => audio.setSuspended(false),
  );
  ref.onDispose(lifecycle.dispose);
  final settings = ref.read(settingsProvider);
  audio.setMusicEnabled(settings.music);
  audio.setSoundEnabled(settings.sound);
  ref.listen(settingsProvider, (_, next) {
    audio.setMusicEnabled(next.music);
    audio.setSoundEnabled(next.sound);
  });
  return audio;
});

final hapticsProvider = Provider<HapticsService>((ref) {
  final haptics = HapticsService(enabled: ref.read(settingsProvider).haptics);
  ref.listen(settingsProvider, (_, next) => haptics.enabled = next.haptics);
  return haptics;
});

/// The device media volume, for the "Best with sound" chip.
final volumeSourceProvider = Provider<VolumeSource>((ref) => DeviceVolumeSource());
