import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'data/db/drift_app_store.dart';
import 'firebase_options.dart';
import 'l10n/generated/app_localizations.dart';
import 'state/ads.dart';
import 'state/ads_google.dart';
import 'state/settings.dart';
import 'state/store.dart';
import 'ui/routing/router.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  // Portrait only: the tree and the map are tall layouts (iPad multitasking may still rotate).
  unawaited(SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]));
  registerFontLicenses();
  await dotenv.load(fileName: '.env', isOptional: true);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final store = await _openStore();
  runApp(ProviderScope(
    overrides: [
      appStoreProvider.overrideWithValue(store),
      adsProvider.overrideWith(createGoogleAds),
    ],
    child: FeatherwellApp(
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
  const FeatherwellApp({super.key, this.initialLocation = Routes.play});

  final String initialLocation;

  @override
  ConsumerState<FeatherwellApp> createState() => _FeatherwellAppState();
}

class _FeatherwellAppState extends ConsumerState<FeatherwellApp> {
  late final _router = buildRouter(initialLocation: widget.initialLocation);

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
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: systemBarsFor(Theme.of(context).brightness),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
