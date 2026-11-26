/// Firebase Analytics naming rules: reserved names silently fail or throw.
abstract final class EventNames {
  static const maxNameLength = 40;
  static const maxValueLength = 100;

  static const reserved = {
    'ad_activeview', 'ad_click', 'ad_exposure', 'ad_impression', 'ad_query',
    'ad_reward', 'adunit_exposure', 'app_background', 'app_clear_data',
    'app_exception', 'app_remove', 'app_store_refund', 'app_store_subscription_cancel',
    'app_store_subscription_convert', 'app_store_subscription_renew', 'app_update',
    'app_upgrade', 'dynamic_link_app_open', 'dynamic_link_app_update',
    'dynamic_link_first_open', 'error', 'first_open', 'first_visit',
    'in_app_purchase', 'notification_dismiss', 'notification_foreground',
    'notification_open', 'notification_receive', 'os_update', 'screen_view',
    'session_start', 'session_start_with_rollout', 'user_engagement',
  };

  static const _reservedPrefixes = ['firebase_', 'google_', 'ga_'];
  static final _shape = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*$');

  /// Why [name] can't be an event or param name, or null when it's fine.
  static String? problem(String name, {bool isParam = false}) {
    if (!_shape.hasMatch(name)) return 'must start with a letter and use letters, digits, _';
    if (name.length > maxNameLength) return 'longer than $maxNameLength characters';
    if (_reservedPrefixes.any(name.startsWith)) return 'uses a reserved prefix';
    if (!isParam && reserved.contains(name)) return 'is reserved by Firebase';
    return null;
  }

  /// Firebase params take strings and numbers only; bools become 0/1, long text is cut.
  static Map<String, Object> clean(Map<String, Object> params) => {
        for (final e in params.entries)
          e.key: switch (e.value) {
            final bool b => b ? 1 : 0,
            final num n => n,
            final Object o => o.toString().length > maxValueLength
                ? o.toString().substring(0, maxValueLength)
                : o.toString(),
          },
      };
}
