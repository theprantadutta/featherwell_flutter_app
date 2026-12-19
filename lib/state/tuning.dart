import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api/api_client.dart';
import '../services/tuning/tuning.dart';
import 'activity.dart';
import 'analytics.dart';
import 'autopilot.dart';
import 'session.dart';

/// The settings in force: built in, then the last document seen, then a fresh one.
/// Never waited for; an unreachable server plays the built-in game.
class TuningNotifier extends Notifier<Tuning> {
  static const documentKey = 'tuning_document';
  static const groupsKey = 'tuning_groups';

  var _groups = <String, String>{};

  @override
  Tuning build() => const Tuning();

  /// Once at launch, after the activity log has marked today.
  Future<void> start({DateTime? now}) async {
    if (kAutopilot) return;
    final secrets = ref.read(secretStoreProvider);
    _groups = (_decode(await secrets.read(groupsKey)) ?? const {}).map((k, v) => MapEntry(k, '$v'));
    final cached = _decode(await secrets.read(documentKey));
    if (cached != null) await _apply(cached, now ?? DateTime.now());
    await refresh(now: now);
  }

  Future<void> refresh({DateTime? now}) async {
    try {
      final r = await ref.read(apiClientProvider).get('tuning', auth: false);
      final document = r.json['document'];
      if (!r.ok || document is! Map<String, dynamic>) return;
      await ref.read(secretStoreProvider).write(documentKey, jsonEncode(document));
      await _apply(document, now ?? DateTime.now());
    } on ApiUnavailable {
      return;
    } on Object catch (e) {
      debugPrint('Tuning refresh failed: $e');
    }
  }

  Future<void> _apply(Map<String, dynamic> document, DateTime now) async {
    final activity = ref.read(activityProvider);
    final result = resolveTuning(
      document,
      installId: await ref.read(installIdProvider.future),
      platform: Platform.isIOS ? 'ios' : 'android',
      isNew: activity.isNewInstall(now),
      enrolled: _groups,
    );
    state = result.tuning;
    if (!mapEquals(_groups, result.enrolled)) {
      _groups = result.enrolled;
      await ref.read(secretStoreProvider).write(groupsKey, jsonEncode(_groups));
    }
    await activity.joined(_groups, now);
    final playing = [for (final MapEntry(:key, :value) in _groups.entries) if (value.isNotEmpty) '$key:$value'];
    unawaited(ref.read(analyticsProvider).userProperty('experiment', playing.isEmpty ? null : playing.last));
  }

  static Map<String, dynamic>? _decode(String? raw) {
    try {
      return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    } on Object {
      return null;
    }
  }
}

final tuningProvider = NotifierProvider<TuningNotifier, Tuning>(TuningNotifier.new);
