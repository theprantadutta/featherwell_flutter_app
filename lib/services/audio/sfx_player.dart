import 'dart:convert';
import 'dart:math' as math;

import 'audio_backend.dart';
import 'audio_manifest.dart';
import 'music_engine.dart';
import 'music_math.dart';

/// Sound effects and pitched chirps; all follow the Sound toggle.
final class SfxPlayer {
  SfxPlayer(this._backend, this._loadText, {math.Random? random})
      : _random = random ?? math.Random();

  final AudioBackend _backend;
  final TextLoader _loadText;
  final math.Random _random;
  SfxManifest? _manifest;
  final Map<String, AudioClip> _chirps = {};
  final Map<String, AudioClip> _sfx = {};
  bool soundEnabled = true;

  /// True while the app is hidden: no new sounds start.
  bool suspended = false;

  Future<void> load() async {
    const root = 'assets/audio/sfx';
    final m = SfxManifest.fromJson(
        jsonDecode(await _loadText('$root/manifest.json')) as Map<String, dynamic>);
    for (final e in m.chirps.entries) {
      _chirps[e.key] = await _backend.loadAsset('$root/${e.value}');
    }
    for (final e in m.sfx.entries) {
      _sfx[e.key] = await _backend.loadAsset('$root/${e.value}');
    }
    _manifest = m;
  }

  /// Plays [species]' chirp on a random note of [scale] within the allowed shift.
  /// Returns the semitone shift used, or null if muted or not loaded.
  int? chirp(String species, List<int> scale, {double volume = 1}) {
    final m = _manifest;
    final clip = _chirps[species];
    if (!soundEnabled || suspended || m == null || clip == null) return null;
    final shifts = chirpShifts(scale, m.chirpRootMidi, m.maxShiftSemitones);
    final shift = shifts.isEmpty ? 0 : shifts[_random.nextInt(shifts.length)];
    final voice = _backend.play(clip, volume: volume, paused: true);
    _backend.setSpeed(voice, pitchRatio(shift));
    _backend.setPaused(voice, false);
    return shift;
  }

  /// Plays a named effect (see docs/audio-contract.md); false if muted or unknown.
  bool play(String name, {double volume = 1}) {
    final clip = _sfx[name];
    if (!soundEnabled || suspended || clip == null) return false;
    _backend.play(clip, volume: volume);
    return true;
  }
}
