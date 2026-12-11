import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/analytics/game_events.dart';
import '../services/updates/play_updates.dart';
import 'analytics.dart';
import 'autopilot.dart';
import 'session.dart';

/// Real Play updates only on Android release/profile builds installed from Play.
final playUpdatesProvider = Provider<PlayUpdates>(
    (ref) => Platform.isAndroid && !kDebugMode && !kAutopilot ? const GooglePlayUpdates() : const NoPlayUpdates());

/// What Home should do with Play's answer.
enum PlayUpdateFlow { none, offer, urgent, installDownloaded }

/// Release priority 4+ is an emergency: Play's blocking update, no "Later".
const urgentPriority = 4;
const playUpdateSnooze = Duration(hours: 24);

/// Routine updates get our own "Update now / Later" offer; a finished flexible
/// download installs on Home; anything unknown shows nothing.
PlayUpdateFlow decidePlayUpdate(PlayUpdateInfo? info, {required DateTime now, DateTime? snoozedUntil}) {
  if (info == null) return PlayUpdateFlow.none;
  if (info.downloaded) return PlayUpdateFlow.installDownloaded;
  if (!info.available) return PlayUpdateFlow.none;
  if (info.priority >= urgentPriority && info.immediateAllowed) return PlayUpdateFlow.urgent;
  if (!info.immediateAllowed && !info.flexibleAllowed) return PlayUpdateFlow.none;
  if (snoozedUntil != null && now.isBefore(snoozedUntil)) return PlayUpdateFlow.none;
  return PlayUpdateFlow.offer;
}

/// Play's updates for this session: one check on Home, the offer's answers, and
/// the backend's required-update fallback.
final class PlayUpdateController {
  PlayUpdateController(this._ref);
  final Ref _ref;
  static const _snoozeKey = 'play-update-snoozed-until';
  Future<PlayUpdateFlow>? _check;
  PlayUpdateInfo? _info;

  PlayUpdates get _play => _ref.read(playUpdatesProvider);

  /// Once per session; urgent and downloaded updates are handled here, an offer is
  /// returned for Home to show.
  Future<PlayUpdateFlow> checkOnce({DateTime? now}) => _check ??= _run(now ?? DateTime.now());

  Future<PlayUpdateFlow> _run(DateTime now) async {
    _info = await _play.check();
    final until = DateTime.tryParse(await _ref.read(secretStoreProvider).read(_snoozeKey) ?? '');
    final flow = decidePlayUpdate(_info, now: now, snoozedUntil: until);
    switch (flow) {
      case PlayUpdateFlow.installDownloaded:
        _log('auto_completed', 'home');
        await _play.completeFlexible();
      case PlayUpdateFlow.urgent:
        _log('urgent');
        _log('immediate_result', (await _play.immediate()).name);
      case PlayUpdateFlow.offer || PlayUpdateFlow.none:
        break;
    }
    return flow;
  }

  void offered() => _log('offered');

  /// "Update now": Play's full-screen update, or a background download when Play
  /// won't allow that. A backed-out update counts as "Later".
  Future<void> accept({DateTime? now}) async {
    _log('accepted');
    final info = _info;
    if (info != null && !info.immediateAllowed && info.flexibleAllowed) {
      _log('flexible_fallback');
      await _play.flexible();
      return;
    }
    final result = await _play.immediate();
    _log('immediate_result', result.name);
    if (result != PlayUpdateResult.success) await snooze(now: now, log: false);
  }

  /// "Later", outside tap or back: no offer for 24 hours (device-only).
  Future<void> snooze({DateTime? now, bool log = true}) async {
    if (log) _log('snoozed');
    final until = (now ?? DateTime.now()).add(playUpdateSnooze);
    await _ref.read(secretStoreProvider).write(_snoozeKey, until.toIso8601String());
  }

  /// The backend says this build is no longer supported: Play's update if it can,
  /// false when the caller should open the store page instead.
  Future<bool> required() async {
    _log('required');
    final info = _info ?? await _play.check();
    if (info == null || !info.available || !info.immediateAllowed) return false;
    final result = await _play.immediate();
    _log('immediate_result', result.name);
    return result == PlayUpdateResult.success;
  }

  void _log(String stage, [String? result]) =>
      unawaited(_ref.read(analyticsProvider).playUpdate(stage: stage, result: result));
}

final playUpdateControllerProvider = Provider<PlayUpdateController>(PlayUpdateController.new);
