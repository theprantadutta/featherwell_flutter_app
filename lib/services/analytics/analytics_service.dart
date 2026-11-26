/// Gameplay and monetization events; Firebase in the app, a recorder in tests.
abstract interface class AnalyticsService {
  /// Event and param names: snake_case, never a Firebase reserved name.
  Future<void> log(String name, [Map<String, Object> params = const {}]);
}

/// Does nothing; the default until Firebase is wired, and in widget tests.
final class NoAnalytics implements AnalyticsService {
  const NoAnalytics();

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async {}
}

/// Keeps events in memory so tests can assert on them.
final class RecordingAnalytics implements AnalyticsService {
  final List<(String, Map<String, Object>)> events = [];

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async =>
      events.add((name, params));
}
