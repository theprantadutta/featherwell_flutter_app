import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/levels/level_repository.dart';
import '../services/api/api_client.dart';
import 'autopilot.dart';
import 'economy.dart';
import 'progress.dart';
import 'session.dart';

/// Which local days this install was open and how many levels it cleared on each, sent to
/// our API as `active_day` (the Retention page). Works offline and without an account.
final class ActivityLog {
  ActivityLog(this._ref);
  final Ref _ref;

  static const storageKey = 'activity_log';
  static const _maxDays = 60;

  String? _firstDay;
  var _sawFirstDay = false;
  Map<String, String> experiments = const {};
  Map<String, int> _levels = {};
  final Set<String> _unsent = {};
  Future<void>? _loading;
  Future<void>? _sending;

  /// The install's first day is [now]'s day, and this version was there to see it.
  bool isNewInstall(DateTime now) => _sawFirstDay && _firstDay == dailyPuzzleId(now);

  Future<void> _load(DateTime now) => _loading ??= () async {
        final raw = await _ref.read(secretStoreProvider).read(storageKey);
        try {
          if (raw != null) {
            final j = jsonDecode(raw) as Map<String, dynamic>;
            _firstDay = j['first_day'] as String;
            _sawFirstDay = j['new'] as bool? ?? false;
            _levels = (j['levels'] as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int));
            _unsent.addAll((j['unsent'] as List).cast<String>());
            return;
          }
        } on Object {
          _levels = {};
          _unsent.clear();
        }
        final known = _knownInstallDay();
        final played = _ref.read(progressProvider).highestCompleted > 0;
        final today = dailyPuzzleId(now);
        _firstDay = known ?? today;
        // Progress without a saved log means an older build was here first.
        _sawFirstDay = !played && (known == null || known == today);
        // An older build's player with no install flag: never let today pass for their first day.
        if (played && _firstDay == today) _firstDay = dailyPuzzleId(now.subtract(const Duration(days: 1)));
      }();

  String? _knownInstallDay() {
    for (final f in _ref.read(giftsProvider)) {
      if (f.startsWith('install:')) return f.substring('install:'.length);
    }
    return null;
  }

  Future<void> _save() => _ref.read(secretStoreProvider).write(
      storageKey,
      jsonEncode({
        'first_day': _firstDay,
        'new': _sawFirstDay,
        'levels': _levels,
        'unsent': _unsent.toList(),
      }));

  /// At launch and on every resume: marks today as active.
  Future<void> opened([DateTime? at]) => _mark(at ?? DateTime.now(), 0);

  Future<void> levelCleared([DateTime? at]) => _mark(at ?? DateTime.now(), 1);

  /// The groups this install plays in; today is resent when they change.
  Future<void> joined(Map<String, String> groups, [DateTime? at]) async {
    if (mapEquals(groups, experiments)) return;
    experiments = groups;
    await _mark(at ?? DateTime.now(), 0, force: true);
  }

  Future<void> _mark(DateTime now, int cleared, {bool force = false}) async {
    if (kAutopilot) return;
    await _load(now);
    final day = dailyPuzzleId(now);
    if (cleared == 0 && !force && _levels.containsKey(day)) return;
    _levels[day] = (_levels[day] ?? 0) + cleared;
    _unsent.add(day);
    final days = _levels.keys.toList()..sort();
    for (final old in days.take(days.length > _maxDays ? days.length - _maxDays : 0)) {
      _levels.remove(old);
      _unsent.remove(old);
    }
    await _save();
  }

  /// Sends the days that changed; anything unsent waits for the next try.
  Future<void> flush() => _sending ??= _flush().whenComplete(() => _sending = null);

  Future<void> _flush() async {
    if (kAutopilot || _loading == null) return;
    await _loading;
    final batch = {for (final d in _unsent.take(50)) d: _levels[d] ?? 0};
    if (batch.isEmpty) return;
    final groups = [for (final MapEntry(:key, :value) in experiments.entries) if (value.isNotEmpty) '$key:$value'];
    try {
      final r = await _ref.read(apiClientProvider).post('telemetry/batch', {
        'events': [
          for (final MapEntry(key: day, value: levels) in batch.entries)
            {
              'name': 'active_day',
              'payload': {
                'first_day': _firstDay,
                'day': day,
                'levels': levels,
                if (groups.isNotEmpty) 'experiments': groups.join(','),
              },
            },
        ],
      }, auth: false);
      if (!r.ok && !r.permanent) return;
      // A level cleared while this was in flight keeps its day queued.
      _unsent.removeWhere((d) => batch[d] == _levels[d]);
      await _save();
    } on ApiUnavailable {
      return;
    } on Object catch (e) {
      debugPrint('Activity upload failed: $e');
    }
  }

  /// "Delete my data": past days go; the install day stays so this device isn't counted as new.
  Future<void> forget() async {
    await _loading;
    _levels = {};
    _unsent.clear();
    _sawFirstDay = false;
    if (_firstDay != null) await _save();
  }
}

final activityProvider = Provider<ActivityLog>(ActivityLog.new);
