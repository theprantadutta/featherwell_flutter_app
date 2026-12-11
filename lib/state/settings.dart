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
    this.highRefreshRate = true,
  });

  final ThemeChoice theme;
  final bool music;
  final bool sound;
  final bool haptics;
  final bool reduceMotion;
  final bool boldSilhouettes;

  /// Local reminders (they also need the OS permission).
  final bool reminders;

  /// Ask the display for its fastest rate (Android); device-only, never synced.
  final bool highRefreshRate;

  Settings copyWith({
    ThemeChoice? theme,
    bool? music,
    bool? sound,
    bool? haptics,
    bool? reduceMotion,
    bool? boldSilhouettes,
    bool? reminders,
    bool? highRefreshRate,
  }) =>
      Settings(
        theme: theme ?? this.theme,
        music: music ?? this.music,
        sound: sound ?? this.sound,
        haptics: haptics ?? this.haptics,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        boldSilhouettes: boldSilhouettes ?? this.boldSilhouettes,
        reminders: reminders ?? this.reminders,
        highRefreshRate: highRefreshRate ?? this.highRefreshRate,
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
      ('high_refresh_rate', before.highRefreshRate, state.highRefreshRate),
    ]) {
      if (old != now) {
        unawaited(ref.read(analyticsProvider).settingsChanged(setting: name, value: now));
      }
    }
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
