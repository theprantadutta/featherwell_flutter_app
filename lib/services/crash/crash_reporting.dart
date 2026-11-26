import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Crashlytics: collection off in debug, on in profile and release.
abstract final class CrashReporting {
  static Future<void> init() async {
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crashlytics.recordError(error, stack, fatal: true));
      return true;
    };
    try {
      final info = await PackageInfo.fromPlatform();
      await crashlytics.setCustomKey('app_version', '${info.version}+${info.buildNumber}');
    } on Object catch (_) {}
  }

  static bool get _ready => Firebase.apps.isNotEmpty;

  static void key(String name, Object value) {
    if (!_ready) return;
    try {
      unawaited(FirebaseCrashlytics.instance.setCustomKey(name, value));
    } on Object catch (_) {}
  }

  /// A handled problem worth seeing in Crashlytics.
  static void nonFatal(Object error, StackTrace? stack, {String? reason}) {
    if (!_ready) return;
    try {
      unawaited(FirebaseCrashlytics.instance.recordError(error, stack, reason: reason));
    } on Object catch (_) {}
  }
}
