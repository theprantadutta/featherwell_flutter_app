import 'package:flutter_soloud/flutter_soloud.dart';

/// A loaded sound, opaque to callers.
abstract interface class AudioClip {}

/// A playing voice (or voice group), opaque to callers.
abstract interface class AudioVoice {}

/// The thin layer over the audio engine; tests use a fake.
abstract interface class AudioBackend {
  Future<void> init();
  Future<AudioClip> loadAsset(String path);
  AudioVoice play(AudioClip clip,
      {double volume = 1, bool looping = false, bool paused = false});
  AudioVoice group(List<AudioVoice> voices);
  void setPaused(AudioVoice voice, bool paused);
  void setVolume(AudioVoice voice, double volume);
  void fadeVolume(AudioVoice voice, double to, Duration over);
  void setSpeed(AudioVoice voice, double ratio);
  Duration position(AudioVoice voice);
  void stop(AudioVoice voice);
  void stopAfter(AudioVoice voice, Duration delay);
}

final class _SoLoudClip implements AudioClip {
  _SoLoudClip(this.source);
  final AudioSource source;
}

final class _SoLoudVoice implements AudioVoice {
  _SoLoudVoice(this.handle);
  final SoundHandle handle;
}

/// flutter_soloud implementation: 48 kHz, low latency.
final class SoLoudBackend implements AudioBackend {
  SoLoud get _s => SoLoud.instance;

  @override
  Future<void> init() async {
    if (_s.isInitialized) return;
    await _s.init(sampleRate: 48000, bufferSize: 1024);
    _s.setMaxActiveVoiceCount(32);
  }

  @override
  Future<AudioClip> loadAsset(String path) async =>
      _SoLoudClip(await _s.loadAsset(path));

  @override
  AudioVoice play(AudioClip clip,
          {double volume = 1, bool looping = false, bool paused = false}) =>
      _SoLoudVoice(_s.play((clip as _SoLoudClip).source,
          volume: volume, looping: looping, paused: paused));

  @override
  AudioVoice group(List<AudioVoice> voices) {
    final g = _s.createVoiceGroup();
    _s.addVoicesToGroup(g, [for (final v in voices) (v as _SoLoudVoice).handle]);
    return _SoLoudVoice(g);
  }

  @override
  void setPaused(AudioVoice voice, bool paused) =>
      _s.setPause((voice as _SoLoudVoice).handle, paused);

  @override
  void setVolume(AudioVoice voice, double volume) =>
      _s.setVolume((voice as _SoLoudVoice).handle, volume);

  @override
  void fadeVolume(AudioVoice voice, double to, Duration over) =>
      _s.fadeVolume((voice as _SoLoudVoice).handle, to, over);

  @override
  void setSpeed(AudioVoice voice, double ratio) =>
      _s.setRelativePlaySpeed((voice as _SoLoudVoice).handle, ratio);

  @override
  Duration position(AudioVoice voice) =>
      _s.getPosition((voice as _SoLoudVoice).handle);

  @override
  void stop(AudioVoice voice) => _s.stop((voice as _SoLoudVoice).handle);

  @override
  void stopAfter(AudioVoice voice, Duration delay) =>
      _s.scheduleStop((voice as _SoLoudVoice).handle, delay);
}
