import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/analytics/analytics_service.dart';

/// Overridden in main.dart with the Firebase implementation.
final analyticsProvider = Provider<AnalyticsService>((ref) => const NoAnalytics());
