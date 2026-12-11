import 'package:flutter/services.dart' show rootBundle;

import 'audio_backend.dart';
import 'audio_session_setup.dart';
import 'music_clock.dart';
import 'music_engine.dart';
import 'sfx_player.dart';

/// Entry point for all game audio: init once, then use [music], [clock] and [sfx].
final class AudioService {
  AudioService({AudioBackend? backend, TextLoader? loadText})
      : _backend = backend ?? SoLoudBackend(),
        _loadText = loadText ?? rootBundle.loadString {
    music = MusicEngine(_backend, _loadText);
    clock = MusicClock(music);
    sfx = SfxPlayer(_backend, _loadText);
  }

  final AudioBackend _backend;
  final TextLoader _loadText;
  late final MusicEngine music;
  late final MusicClock clock;
  late final SfxPlayer sfx;
  bool _ready = false;

  bool get isReady => _ready;

  /// Configures the ambient session, starts the engine and loads SFX.
  Future<void> init({bool configureSession = true}) async {
    if (_ready) return;
    if (configureSession) await configureAmbientSession();
    await _backend.init();
    await sfx.load();
    _ready = true;
  }

  /// Music toggle: bed, stems and sting.
  void setMusicEnabled(bool on) => music.setMusicEnabled(on);

  /// Sound toggle: ambience, chirps and effects.
  void setSoundEnabled(bool on) {
    music.setSoundEnabled(on);
    sfx.soundEnabled = on;
  }

  /// App hidden (background, app switcher, locked): pause music, start no sounds.
  void setSuspended(bool suspended) {
    music.setSuspended(suspended);
    sfx.suspended = suspended;
  }

  Future<void> dispose() async {
    await music.stop(fade: Duration.zero);
    clock.dispose();
  }
}
