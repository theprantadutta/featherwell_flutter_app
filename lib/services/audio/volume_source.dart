import 'dart:async';
import 'dart:io';

import 'package:flutter_volume_controller/flutter_volume_controller.dart';

/// The device's media volume (0..1), for the "Best with sound" chip.
abstract interface class VolumeSource {
  /// Null when the platform can't tell.
  Future<double?> current();

  /// Volume changes; listen only while the chip is visible.
  Stream<double> changes();
}

/// Android reads the media stream with a change listener. iOS polls the output
/// volume instead: removing the plugin's iOS listener deactivates the audio
/// session, which would cut the game's own sound.
final class DeviceVolumeSource implements VolumeSource {
  @override
  Future<double?> current() async {
    try {
      return await FlutterVolumeController.getVolume(stream: AudioStream.music);
    } on Object {
      return null;
    }
  }

  @override
  Stream<double> changes() {
    if (Platform.isAndroid) {
      late StreamController<double> controller;
      controller = StreamController<double>(
        onListen: () {
          try {
            FlutterVolumeController.addListener(
              controller.add,
              stream: AudioStream.music,
              emitOnStart: false,
            );
          } on Object {
            controller.close();
          }
        },
        onCancel: FlutterVolumeController.removeListener,
      );
      return controller.stream;
    }
    return Stream<void>.periodic(const Duration(seconds: 2))
        .asyncMap((_) => current())
        .where((v) => v != null)
        .cast<double>()
        .distinct();
  }
}
