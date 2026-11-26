import 'dart:async';

import '../../../engine/model/level.dart';
import '../../../engine/model/species.dart';
import '../../../services/audio/audio_service.dart';

/// Replays a collected melody: the biome bed, then each instrument joining in
/// the player's recorded order, compressed to about [total].
final class MusicBox {
  MusicBox(this._audio, {this.total = const Duration(seconds: 20)});

  final AudioService? _audio;
  final Duration total;
  final List<Timer> _timers = [];
  bool _playing = false;

  bool get isPlaying => _playing;

  Future<void> play(Biome biome, List<Species> order,
      {void Function()? onDone}) async {
    await stop();
    final audio = _audio;
    _playing = true;
    if (audio != null) {
      await audio.music.start(biome.name);
      audio.music.setStems(const []);
    }
    final step = total ~/ (order.length + 1);
    for (var i = 0; i < order.length; i++) {
      final joined = [for (final s in order.take(i + 1)) s.name];
      _timers.add(Timer(step * (i + 1), () => audio?.music.setStems(joined)));
    }
    _timers.add(Timer(total + const Duration(seconds: 2), () {
      _playing = false;
      audio?.music.stop();
      onDone?.call();
    }));
  }

  Future<void> stop() async {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    if (_playing) await _audio?.music.stop();
    _playing = false;
  }
}
