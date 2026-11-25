import 'dart:io';

import 'package:featherwell_flutter_app/services/audio/audio_backend.dart';
import 'package:featherwell_flutter_app/services/audio/music_engine.dart';

final class FakeClip implements AudioClip {
  FakeClip(this.path);
  final String path;
}

final class FakeVoice implements AudioVoice {
  FakeVoice(this.clip, this.volume, {required this.looping, required this.paused});
  final FakeClip? clip;
  double volume;
  final bool looping;
  bool paused;
  double speed = 1;
  bool stopped = false;
  final List<FakeVoice> members = [];
  final List<(double to, Duration over)> fades = [];
}

/// Records every call; [now] drives position().
final class FakeBackend implements AudioBackend {
  final List<FakeVoice> voices = [];
  Duration now = Duration.zero;

  @override
  Future<void> init() async {}

  @override
  Future<AudioClip> loadAsset(String path) async => FakeClip(path);

  @override
  AudioVoice play(AudioClip clip,
      {double volume = 1, bool looping = false, bool paused = false}) {
    final v = FakeVoice(clip as FakeClip, volume, looping: looping, paused: paused);
    voices.add(v);
    return v;
  }

  @override
  AudioVoice group(List<AudioVoice> members) =>
      FakeVoice(null, 1, looping: false, paused: true)
        ..members.addAll(members.cast<FakeVoice>());

  @override
  void setPaused(AudioVoice voice, bool paused) {
    final v = voice as FakeVoice;
    v.paused = paused;
    for (final m in v.members) {
      m.paused = paused;
    }
  }

  @override
  void setVolume(AudioVoice voice, double volume) =>
      (voice as FakeVoice).volume = volume;

  @override
  void fadeVolume(AudioVoice voice, double to, Duration over) =>
      (voice as FakeVoice).fades.add((to, over));

  @override
  void setSpeed(AudioVoice voice, double ratio) => (voice as FakeVoice).speed = ratio;

  @override
  Duration position(AudioVoice voice) => now;

  @override
  void stop(AudioVoice voice) => (voice as FakeVoice).stopped = true;

  @override
  void stopAfter(AudioVoice voice, Duration delay) =>
      (voice as FakeVoice).stopped = true;

  FakeVoice voiceFor(String suffix) =>
      voices.lastWhere((v) => v.clip!.path.endsWith(suffix));
}

/// Collects scheduled actions so tests run them deliberately.
final class FakeScheduler {
  final List<(Duration, void Function())> queued = [];

  void Function() call(Duration delay, void Function() action) {
    final entry = (delay, action);
    queued.add(entry);
    return () => queued.remove(entry);
  }

  void runAll() {
    final now = [...queued];
    queued.clear();
    for (final (_, a) in now) {
      a();
    }
  }
}

/// Reads the real generated assets from disk.
TextLoader diskLoader = (path) async => File(path).readAsString();

