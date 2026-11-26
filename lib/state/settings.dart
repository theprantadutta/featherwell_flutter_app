import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'store.dart';

enum ThemeChoice { light, dark, system }

final class Settings {
  const Settings({
    this.theme = ThemeChoice.system,
    this.music = true,
    this.sound = true,
    this.haptics = true,
    this.reduceMotion = false,
    this.boldSilhouettes = false,
  });

  final ThemeChoice theme;
  final bool music;
  final bool sound;
  final bool haptics;
  final bool reduceMotion;
  final bool boldSilhouettes;

  Settings copyWith({
    ThemeChoice? theme,
    bool? music,
    bool? sound,
    bool? haptics,
    bool? reduceMotion,
    bool? boldSilhouettes,
  }) =>
      Settings(
        theme: theme ?? this.theme,
        music: music ?? this.music,
        sound: sound ?? this.sound,
        haptics: haptics ?? this.haptics,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        boldSilhouettes: boldSilhouettes ?? this.boldSilhouettes,
      );
}

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() => ref.read(appStoreProvider).snapshot.settings;

  void update(Settings Function(Settings) change) {
    state = change(state);
    ref.read(appStoreProvider).saveSettings(state);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
