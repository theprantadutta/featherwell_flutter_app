/// Gameplay and monetization events; Firebase in the app, a recorder in tests.
abstract interface class AnalyticsService {
  /// Event and param names: snake_case, never a Firebase reserved name.
  Future<void> log(String name, [Map<String, Object> params = const {}]);

  /// A screen view (route name).
  Future<void> screen(String name);

  /// A user property for slicing every report (null clears it).
  Future<void> userProperty(String name, Object? value);
}

/// Does nothing; the default until Firebase is wired, and in widget tests.
final class NoAnalytics implements AnalyticsService {
  const NoAnalytics();

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async {}

  @override
  Future<void> screen(String name) async {}

  @override
  Future<void> userProperty(String name, Object? value) async {}
}

/// Keeps events in memory so tests can assert on them.
final class RecordingAnalytics implements AnalyticsService {
  final List<(String, Map<String, Object>)> events = [];
  final List<String> screens = [];
  final Map<String, Object?> properties = {};

  /// Events named [name], in order.
  List<Map<String, Object>> named(String name) =>
      [for (final (n, p) in events) if (n == name) p];

  @override
  Future<void> log(String name, [Map<String, Object> params = const {}]) async =>
      events.add((name, params));

  @override
  Future<void> screen(String name) async => screens.add(name);

  @override
  Future<void> userProperty(String name, Object? value) async => properties[name] = value;
}
