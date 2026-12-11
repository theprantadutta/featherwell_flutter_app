import 'dart:math' as math;

import 'package:featherwell_flutter_app/services/audio/audio_manifest.dart';
import 'package:featherwell_flutter_app/services/audio/music_clock.dart';
import 'package:featherwell_flutter_app/services/audio/music_engine.dart';
import 'package:featherwell_flutter_app/services/audio/sfx_player.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_backend.dart';

void main() {
  late FakeBackend backend;
  late FakeScheduler scheduler;
  late MusicEngine engine;

  setUp(() async {
    backend = FakeBackend();
    scheduler = FakeScheduler();
    engine = MusicEngine(backend, diskLoader, scheduler: scheduler.call);
    await engine.start('meadow');
  });

  test('all layers start paused together and unpause as one group', () {
    expect(backend.voices.length, 8);
    expect(backend.voices.every((v) => v.looping && !v.paused), isTrue);
    expect(backend.voiceFor('robin.ogg').volume, 0);
    expect(backend.voiceFor('bed.ogg').volume, greaterThan(0));
    expect(backend.voiceFor('ambience.ogg').volume, greaterThan(0));
  });

  test('a stem joins on the next bar line and fades over one bar', () {
    backend.now = const Duration(milliseconds: 500);
    final wait = engine.join('bluebird');
    expect(wait!.inMicroseconds, closeTo(1900000, 1));
    expect(scheduler.queued.single.$1, wait);
    expect(backend.voiceFor('bluebird.ogg').fades, isEmpty);
    scheduler.runAll();
    final fade = backend.voiceFor('bluebird.ogg').fades.single;
    expect(fade.$1, closeTo(1, 1e-9));
    expect(fade.$2, const Duration(milliseconds: 2400));
  });

  test('joining twice is a no-op', () {
    expect(engine.join('robin'), isNotNull);
    expect(engine.join('robin'), isNull);
    expect(engine.joined, {'robin'});
  });

  test('full arrangement joins every remaining stem on one bar line', () {
    engine.join('owl');
    scheduler.runAll();
    engine.playFullArrangement();
    expect(scheduler.queued.length, 5);
    expect(scheduler.queued.map((q) => q.$1).toSet().length, 1);
  });

  test('sting starts one pickup beat before the next bar line', () {
    backend.now = const Duration(milliseconds: 500);
    final wait = engine.playSting();
    expect(wait!.inMicroseconds, closeTo(1300000, 1));
    scheduler.runAll();
    expect(backend.voices.last.clip!.path, endsWith('sting.ogg'));
    expect(backend.voices.last.looping, isFalse);
  });

  test('music toggle silences joined stems and keeps them joined', () {
    engine.join('finch');
    scheduler.runAll();
    engine.setMusicEnabled(false);
    expect(backend.voiceFor('finch.ogg').fades.last.$1, 0);
    expect(backend.voiceFor('bed.ogg').fades.last.$1, 0);
    expect(backend.voiceFor('ambience.ogg').fades, isEmpty);
    engine.setMusicEnabled(true);
    expect(backend.voiceFor('finch.ogg').fades.last.$1, closeTo(1, 1e-9));
  });

  test('a stem scheduled while music is off stays silent', () {
    engine.setMusicEnabled(false);
    engine.join('parakeet');
    scheduler.runAll();
    expect(backend.voiceFor('parakeet.ogg').fades.where((f) => f.$1 > 0), isEmpty);
  });

  test('reset cancels pending joins', () {
    engine.join('cardinal');
    engine.resetStems();
    expect(scheduler.queued, isEmpty);
    expect(engine.joined, isEmpty);
  });

  test('clock reports beats and bars from the bed position', () {
    final clock = MusicClock(engine, stopwatch: Stopwatch());
    backend.now = const Duration(milliseconds: 3000);
    expect(clock.beat, 5);
    expect(clock.bar, 1);
    expect(clock.beatInBar, 1);
    expect(clock.beatPhase, closeTo(0, 1e-6));
  });

  test('chirps play pitched within the pentatonic, and mute with Sound', () async {
    final sfx = SfxPlayer(backend, diskLoader, random: math.Random(1));
    await sfx.load();
    final scale = engine.manifest!.scale;
    for (var i = 0; i < 20; i++) {
      final shift = sfx.chirp('robin', scale)!;
      expect([-5, -3, 0, 2, 4, 7], contains(shift));
      expect(backend.voices.last.paused, isFalse);
      expect(backend.voices.last.speed, closeTo(math.pow(2, shift / 12), 1e-9));
    }
    expect(sfx.play('star'), isTrue);
    sfx.soundEnabled = false;
    expect(sfx.chirp('owl', scale), isNull);
    expect(sfx.play('star'), isFalse);
    expect(stemSpecies.every((s) => sfx.chirp(s, scale) == null), isTrue);
  });

  test('stem calls during a biome switch are safe no-ops', () async {
    engine.join('robin');
    await engine.stop();
    expect(engine.manifest, isNull);
    expect(engine.resetStems, returnsNormally);
    expect(() => engine.setStems(['robin']), returnsNormally);
    expect(engine.join('finch'), isNull);
    expect(() => engine.setMusicEnabled(false), returnsNormally);
    await engine.start('blossom');
    expect(engine.manifest!.bpm, isNot(100));
    expect(engine.join('finch'), isNotNull);
  });

  test('hiding the app pauses every layer and the sting; showing resumes', () async {
    engine.setSuspended(true);
    expect(backend.voices.every((v) => v.paused), isTrue);
    final before = backend.voices.length;
    engine.playSting();
    scheduler.runAll();
    expect(backend.voices.length, before);
    engine.setSuspended(false);
    expect(backend.voices.every((v) => !v.paused), isTrue);
  });

  test('a biome started while hidden stays paused until shown', () async {
    engine.setSuspended(true);
    await engine.start('blossom');
    final layers = backend.voices.where((v) => !v.stopped).toList();
    expect(layers, isNotEmpty);
    expect(layers.every((v) => v.paused), isTrue);
    engine.setSuspended(false);
    expect(layers.every((v) => !v.paused), isTrue);
  });

  test('no sound effects start while the app is hidden', () async {
    final sfx = SfxPlayer(backend, diskLoader, random: math.Random(1));
    await sfx.load();
    sfx.suspended = true;
    expect(sfx.chirp('robin', engine.manifest!.scale), isNull);
    expect(sfx.play('star'), isFalse);
    sfx.suspended = false;
    expect(sfx.play('star'), isTrue);
  });
}
