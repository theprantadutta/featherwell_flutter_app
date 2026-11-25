import 'package:haptic_feedback/haptic_feedback.dart';

/// Haptic moments from the motion spec; all no-ops when disabled.
class HapticsService {
  HapticsService({this.enabled = true});

  bool enabled;

  Future<void> _play(HapticsType type) async {
    if (!enabled) return;
    try {
      await Haptics.vibrate(type);
    } on Object {
      // Devices without a vibrator just stay silent.
    }
  }

  Future<void> press() => _play(HapticsType.light);
  Future<void> select() => _play(HapticsType.selection);
  Future<void> land() => _play(HapticsType.soft);
  Future<void> invalid() => _play(HapticsType.warning);
  Future<void> flock() => _play(HapticsType.medium);

  /// Celebration: success, then two light taps.
  Future<void> levelComplete() async {
    await _play(HapticsType.success);
    await Future<void>.delayed(const Duration(milliseconds: 140));
    await _play(HapticsType.light);
    await Future<void>.delayed(const Duration(milliseconds: 110));
    await _play(HapticsType.light);
  }
}
