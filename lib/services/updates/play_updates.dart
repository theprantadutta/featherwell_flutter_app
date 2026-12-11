import 'dart:async';

import 'package:in_app_update/in_app_update.dart';

/// What Play reported for this install (Android builds installed from Play only).
final class PlayUpdateInfo {
  const PlayUpdateInfo({
    required this.available,
    required this.priority,
    required this.immediateAllowed,
    required this.flexibleAllowed,
    required this.downloaded,
  });

  final bool available;

  /// 0–5, set per release through the Play Developer API (console uploads are 0).
  final int priority;
  final bool immediateAllowed;
  final bool flexibleAllowed;

  /// A flexible download from an earlier session is waiting to install.
  final bool downloaded;
}

/// Result of Play's own full-screen update.
enum PlayUpdateResult { success, denied, failed }

/// Play's in-app update API behind a seam; tests and iOS use [NoPlayUpdates].
abstract interface class PlayUpdates {
  /// Null when Play can't answer (offline, sideloaded, timeout).
  Future<PlayUpdateInfo?> check();

  /// Play downloads, installs and restarts the app; the app can't be used meanwhile.
  Future<PlayUpdateResult> immediate();

  /// Background download; true if it started.
  Future<bool> flexible();

  /// Installs a finished flexible download and restarts the app.
  Future<void> completeFlexible();
}

final class NoPlayUpdates implements PlayUpdates {
  const NoPlayUpdates();
  @override
  Future<PlayUpdateInfo?> check() async => null;
  @override
  Future<PlayUpdateResult> immediate() async => PlayUpdateResult.failed;
  @override
  Future<bool> flexible() async => false;
  @override
  Future<void> completeFlexible() async {}
}

final class GooglePlayUpdates implements PlayUpdates {
  const GooglePlayUpdates();

  @override
  Future<PlayUpdateInfo?> check() async {
    try {
      final i = await InAppUpdate.checkForUpdate().timeout(const Duration(seconds: 5));
      return PlayUpdateInfo(
        available: i.updateAvailability == UpdateAvailability.updateAvailable,
        priority: i.updatePriority,
        immediateAllowed: i.immediateUpdateAllowed,
        flexibleAllowed: i.flexibleUpdateAllowed,
        downloaded: i.installStatus == InstallStatus.downloaded,
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<PlayUpdateResult> immediate() async {
    try {
      return switch (await InAppUpdate.performImmediateUpdate()) {
        AppUpdateResult.success => PlayUpdateResult.success,
        AppUpdateResult.userDeniedUpdate => PlayUpdateResult.denied,
        AppUpdateResult.inAppUpdateFailed => PlayUpdateResult.failed,
      };
    } on Object {
      return PlayUpdateResult.failed;
    }
  }

  @override
  Future<bool> flexible() async {
    try {
      return await InAppUpdate.startFlexibleUpdate() == AppUpdateResult.success;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> completeFlexible() async {
    try {
      await InAppUpdate.completeFlexibleUpdate();
    } on Object {
      return;
    }
  }
}
