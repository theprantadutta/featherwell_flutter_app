import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'analytics_service.dart';
import 'event_names.dart';

/// Firebase Analytics; invalid names assert in debug and are dropped in release.
final class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService([FirebaseAnalytics? analytics])
      : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async {
    final problem = EventNames.problem(name) ??
        params.keys.map((k) => EventNames.problem(k, isParam: true)).nonNulls.firstOrNull;
    if (problem != null) {
      assert(false, 'Analytics event "$name": $problem');
      return;
    }
    try {
      await _analytics.logEvent(name: name, parameters: EventNames.clean(params));
    } on Object catch (e) {
      debugPrint('analytics: $name failed: $e');
    }
  }

  @override
  Future<void> screen(String name) async {
    try {
      await _analytics.logScreenView(screenName: name);
    } on Object catch (_) {}
  }

  @override
  Future<void> userProperty(String name, Object? value) async {
    try {
      await _analytics.setUserProperty(name: name, value: value?.toString());
    } on Object catch (_) {}
  }
}
