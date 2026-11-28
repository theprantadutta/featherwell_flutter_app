import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/analytics/game_events.dart';
import 'analytics.dart';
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
    this.reminders = true,
  });

  final ThemeChoice theme;
  final bool music;
  final bool sound;
  final bool haptics;
  final bool reduceMotion;
  final bool boldSilhouettes;

  /// Local reminders (they also need the OS permission).
  final bool reminders;

  Settings copyWith({
    ThemeChoice? theme,
    bool? music,
    bool? sound,
    bool? haptics,
    bool? reduceMotion,
    bool? boldSilhouettes,
    bool? reminders,
  }) =>
      Settings(
        theme: theme ?? this.theme,
        music: music ?? this.music,
        sound: sound ?? this.sound,
        haptics: haptics ?? this.haptics,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        boldSilhouettes: boldSilhouettes ?? this.boldSilhouettes,
        reminders: reminders ?? this.reminders,
      );
}

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() => ref.read(appStoreProvider).snapshot.settings;

  void update(Settings Function(Settings) change) {
    final before = state;
    state = change(state);
    ref.read(appStoreProvider).saveSettings(state);
    for (final (name, old, now) in [
      ('theme', before.theme.name, state.theme.name),
      ('music', before.music, state.music),
      ('sound', before.sound, state.sound),
      ('haptics', before.haptics, state.haptics),
      ('reduce_motion', before.reduceMotion, state.reduceMotion),
      ('bold_silhouettes', before.boldSilhouettes, state.boldSilhouettes),
      ('reminders', before.reminders, state.reminders),
    ]) {
      if (old != now) {
        unawaited(ref.read(analyticsProvider).settingsChanged(setting: name, value: now));
      }
    }
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
