import 'dart:io';

import 'package:audio_session/audio_session.dart';

/// Ambient, mix-with-others session: never pauses the player's own music or
/// podcast, honors the iOS silent switch, and never requests Android focus.
Future<void> configureAmbientSession() async {
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration(
    avAudioSessionCategory: AVAudioSessionCategory.ambient,
    avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
    avAudioSessionMode: AVAudioSessionMode.defaultMode,
    androidAudioAttributes: AndroidAudioAttributes(
      contentType: AndroidAudioContentType.sonification,
      usage: AndroidAudioUsage.game,
    ),
    androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
    androidWillPauseWhenDucked: false,
  ));
  // Activating requests audio focus on Android, so only iOS activates.
  if (Platform.isIOS) await session.setActive(true);
}
