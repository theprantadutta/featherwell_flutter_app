import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:material_ui/material_ui.dart';

import 'data/db/drift_app_store.dart';
import 'services/auth/auth_gateway.dart';
import 'services/auth/secret_store.dart';
import 'services/push/push_messaging.dart';
import 'state/online.dart';
import 'state/session.dart';
import 'state/sync.dart';
import 'ui/common/home_prompts.dart';
import 'ui/common/app_update_banner.dart';
import 'services/analytics/analytics_service.dart';
import 'services/analytics/firebase_analytics_service.dart';
import 'services/crash/crash_reporting.dart';
import 'state/activity.dart';
import 'state/analytics.dart';
import 'state/autopilot.dart';
import 'state/display.dart';
import 'state/daily.dart';
import 'state/economy.dart';
import 'state/level_catalog.dart';
import 'state/progress.dart';
import 'state/purchases.dart';
import 'firebase_options.dart';
import 'l10n/generated/app_localizations.dart';
import 'state/ads.dart';
import 'state/ads_google.dart';
import 'state/settings.dart';
import 'state/screenshot_seed.dart';
import 'state/store.dart';
import 'ui/routing/router.dart';
import 'ui/routing/screen_names.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/licenses.dart';
import 'ui/splash/featherwell_splash.dart';
import 'services/analytics/game_events.dart';
import 'services/notifications/notification_service.dart';
import 'state/reminders/reminders_controller.dart';

Future<void> main() async {
  // The native splash stays up through startup; FeatherwellSplash takes over on the first frame.
  FlutterNativeSplash.preserve(widgetsBinding: WidgetsFlutterBinding.ensureInitialized());
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  // Portrait only: the tree and the map are tall layouts (iPad multitasking may still rotate).
  unawaited(SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]));
  registerFontLicenses();
  await dotenv.load(fileName: '.env', isOptional: true);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await CrashReporting.init();
  // --dart-define=CRASH_TEST=true sends one non-fatal to prove the pipeline (compiled out otherwise).
  if (const bool.fromEnvironment('CRASH_TEST')) {
    CrashReporting.nonFatal(StateError('Crashlytics pipeline test'), StackTrace.current, reason: 'CRASH_TEST');
  }
  // Autopilot runs are robots: keep them out of the numbers.
  final AnalyticsService analytics =
      kAutopilot ? const NoAnalytics() : FirebaseAnalyticsService();
  final store = await _openStore();
  if (kShotSeed) await seedForScreenshots(store);
  runApp(ProviderScope(
    overrides: [
      appStoreProvider.overrideWithValue(store),
      analyticsProvider.overrideWithValue(analytics),
      adsProvider.overrideWith(createGoogleAds),
      notificationsProvider.overrideWithValue(
          kAutopilot ? const NoNotifications() : DeviceNotifications()),
      // Autopilot runs stay offline: no accounts, no pushes.
      if (!kAutopilot) ...[
        authGatewayProvider.overrideWithValue(FirebaseAuthGateway()),
        secretStoreProvider.overrideWithValue(const SecureSecretStore()),
        pushProvider.overrideWithValue(FirebasePush()),
      ],
    ],
    child: FeatherwellApp(
      splash: true,
      // First run goes straight into level 1; returning players land on Home.
      initialLocation:
          store.snapshot.levels.isEmpty ? Routes.play : Routes.home,
    ),
  ));
}

/// Transparent edge-to-edge bars whose icons follow the theme.
SystemUiOverlayStyle systemBarsFor(Brightness theme) {
  final icons = theme == Brightness.dark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    systemNavigationBarColor: const Color(0x00000000),
    systemNavigationBarDividerColor: const Color(0x00000000),
    systemNavigationBarContrastEnforced: false,
    statusBarIconBrightness: icons,
    statusBarBrightness: theme,
    systemNavigationBarIconBrightness: icons,
  );
}

/// Saved progress on device; an in-memory store keeps the game playable if
/// the database can't open.
Future<AppStore> _openStore() async {
  try {
    return await DriftAppStore.open();
  } on Object catch (e) {
    debugPrint('Falling back to in-memory store: $e');
    return MemoryAppStore();
  }
}

/// Hand-built so gen-l10n's deprecated flutter_localizations delegates are never used.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

class FeatherwellApp extends ConsumerStatefulWidget {
  const FeatherwellApp({super.key, this.initialLocation = Routes.play, this.splash = false});

  final String initialLocation;

  /// Shows the brand splash over the first screen (only from main()).
  final bool splash;

  @override
  ConsumerState<FeatherwellApp> createState() => _FeatherwellAppState();
}

class _FeatherwellAppState extends ConsumerState<FeatherwellApp> {
  late final _router = buildRouter(initialLocation: widget.initialLocation);
  String? _screen;
  late bool _splash = widget.splash;

  @override
  void initState() {
    super.initState();
    _router.routerDelegate.addListener(_onRoute);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onRoute();
      // The view is attached now, so Android takes the refresh-rate vote.
      ref.read(refreshRateSyncProvider);
    });
    _reportProperties();
    unawaited(_startReminders());
    _lifecycle = AppLifecycleListener(
      onResume: () {
        unawaited(ref.read(remindersProvider).reschedule());
        unawaited(ref.read(onlineProvider).onResumed());
      },
      // Upload what's queued before the OS may stop the app.
      onPause: () {
        unawaited(ref.read(syncEngineProvider).run(pull: false));
        unawaited(ref.read(activityProvider).flush());
      },
    );
    // Starts billing now (unfinished purchases are delivered at launch) and reconciles on every resume.
    final purchases = ref.read(purchaseControllerProvider);
    _purchaseLifecycle = AppLifecycleListener(onResume: purchases.onResumed);
  }

  late final AppLifecycleListener _lifecycle;
  late final AppLifecycleListener _purchaseLifecycle;

  /// Taps open the reminder's screen; every open replans the schedule.
  Future<void> _startReminders() async {
    final notes = ref.read(notificationsProvider);
    await notes.init(_openFromNotification);
    final launch = await notes.launchTap();
    if (launch != null && mounted) _openFromNotification(launch);
    await ref.read(remindersProvider).reschedule();
    // The background session never blocks play; pushes tap through the same way as reminders.
    await ref.read(onlineProvider).start(onTap: _openFromNotification);
    // Every change that queues an upload wakes sync (a kick only pushes, so a pull's reload can't loop).
    void kick(_, _) => ref.read(syncEngineProvider).kick();
    ref
      ..listenManual(progressProvider, kick)
      ..listenManual(dailyProvider, kick)
      ..listenManual(walletProvider, kick)
      ..listenManual(wardrobeProvider, kick)
      ..listenManual(birdbookProvider, kick)
      ..listenManual(settingsProvider, kick);
  }

  void _openFromNotification(NoteTap tap) {
    unawaited(ref.read(analyticsProvider).pushOpened(type: tap.type));
    _router.go(tap.screen == 'daily' ? Routes.daily : Routes.home);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _purchaseLifecycle.dispose();
    _router.routerDelegate.removeListener(_onRoute);
    super.dispose();
  }

  void _onRoute() {
    final name = screenNameFor(_router.routeInformationProvider.value.uri.path);
    if (name == _screen) return;
    _screen = name;
    unawaited(ref.read(analyticsProvider).screen(name));
    if (name == 'home') unawaited(_homePrompts());
  }

  bool _prompting = false;

  /// Play's update offer or the review card, one per Home visit (never over gameplay).
  Future<void> _homePrompts() async {
    final navigator = _router.routerDelegate.navigatorKey;
    if (_prompting || kAutopilot || navigator.currentContext == null) return;
    _prompting = true;
    try {
      await runHomePrompts(
        () => navigator.currentContext!,
        ref,
        stillHome: () => mounted && _screen == 'home' && navigator.currentContext != null,
        reduceMotion: ref.read(settingsProvider).reduceMotion,
      );
    } finally {
      _prompting = false;
    }
  }

  /// User properties and crash keys that slice every report.
  void _reportProperties() {
    final analytics = ref.read(analyticsProvider);
    void progress(Progress p) {
      unawaited(analytics.userProperty('highest_level', p.highestCompleted));
      CrashReporting.key('current_level', p.current);
    }

    void settings(Settings s) {
      unawaited(analytics.userProperty('bold_silhouettes', s.boldSilhouettes));
      unawaited(analytics.userProperty('reduce_motion', s.reduceMotion));
    }

    progress(ref.read(progressProvider));
    settings(ref.read(settingsProvider));
    unawaited(analytics.userProperty('has_remove_ads', ref.read(removeAdsProvider)));
    ref.listenManual(progressProvider, (_, p) => progress(p));
    ref.listenManual(settingsProvider, (_, s) => settings(s));
    ref.listenManual(removeAdsProvider,
        (_, v) => unawaited(analytics.userProperty('has_remove_ads', v)));
    ref.listenManual(levelCatalogProvider, (_, c) {
      final catalog = c.value;
      if (catalog == null) return;
      CrashReporting.key('level_set_version', catalog.levelSetVersion);
      final level = catalog.level(ref.read(progressProvider).current);
      unawaited(analytics.userProperty('biome', level.biome.name));
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(settingsProvider.select((s) => s.theme));
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (theme) {
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
        ThemeChoice.system => ThemeMode.system,
      },
      routerConfig: _router,
      builder: (context, child) {
        // Dates and numbers follow the language the app is shown in.
        Intl.defaultLocale = Localizations.localeOf(context).toString();
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: systemBarsFor(Theme.of(context).brightness),
          child: Stack(
            children: [
              Positioned.fill(child: child ?? const SizedBox.shrink()),
              const Positioned.fill(child: AppUpdateBanner()),
              if (_splash)
                Positioned.fill(
                  child: FeatherwellSplash(
                    // The first screen builds underneath while the level data loads.
                    ready: ref.read(levelCatalogProvider.future),
                    reduceMotion: ref.read(settingsProvider).reduceMotion,
                    onDone: () => setState(() => _splash = false),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
