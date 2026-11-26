import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/model/species.dart';
import '../screens/birdbook/birdbook_screen.dart';
import '../screens/birdbook/species_screen.dart';
import '../screens/daily/daily_screen.dart';
import '../screens/game/game_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/how_to_play/how_to_play_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/store/store_screen.dart';
import '../screens/wardrobe/wardrobe_screen.dart';
import '../theme/tokens.dart';

abstract final class Routes {
  static const home = '/';
  static const play = '/play';
  static String playLevel(int id) => '/play?level=$id';
  static const daily = '/daily';
  static const dailyPlay = '/daily/play';
  static const birdbook = '/birdbook';
  static String species(Species s) => '/birdbook/${s.name}';
  static const wardrobe = '/wardrobe';
  static String wardrobeFor(Species s) => '/wardrobe?species=${s.name}';
  static const settings = '/settings';
  static const howToPlay = '/settings/how-to-play';
  static const store = '/store';
}

/// Every route has an explicit pageBuilder (go_router can't detect a
/// material_ui MaterialApp and would silently drop transitions).
GoRouter buildRouter({required String initialLocation}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: Routes.home,
      pageBuilder: (c, s) => feltPage(s, const HomeScreen()),
    ),
    GoRoute(
      path: Routes.play,
      pageBuilder: (c, s) => feltPage(
        s,
        GameScreen(levelId: int.tryParse(s.uri.queryParameters['level'] ?? '')),
      ),
    ),
    GoRoute(
      path: Routes.daily,
      pageBuilder: (c, s) => feltPage(s, const DailyScreen()),
    ),
    GoRoute(
      path: Routes.dailyPlay,
      pageBuilder: (c, s) => feltPage(s, const GameScreen(daily: true)),
    ),
    GoRoute(
      path: Routes.birdbook,
      pageBuilder: (c, s) => feltPage(s, const BirdbookScreen()),
    ),
    GoRoute(
      path: '/birdbook/:species',
      pageBuilder: (c, s) => feltPage(
        s,
        SpeciesScreen(
          species: Species.values.firstWhere(
            (x) => x.name == s.pathParameters['species'],
            orElse: () => Species.robin,
          ),
        ),
      ),
    ),
    GoRoute(
      path: Routes.wardrobe,
      pageBuilder: (c, s) => feltPage(
        s,
        WardrobeScreen(
          initialSpecies: Species.values
              .where((x) => x.name == s.uri.queryParameters['species'])
              .firstOrNull,
        ),
      ),
    ),
    GoRoute(
      path: Routes.settings,
      pageBuilder: (c, s) => feltPage(s, const SettingsScreen()),
    ),
    GoRoute(
      path: Routes.howToPlay,
      pageBuilder: (c, s) => feltPage(s, const HowToPlayScreen()),
    ),
    GoRoute(
      path: Routes.store,
      pageBuilder: (c, s) => feltPage(s, const StoreScreen()),
    ),
  ],
  errorPageBuilder: (c, s) => feltPage(s, const HomeScreen()),
);

/// Spec screen-push-in/out: incoming slides 24 px and fades in 360 ms
/// (felt-out); outgoing scales to 0.98 and fades (felt-in). Back plays it
/// mirrored. Reduce motion: a 200 ms crossfade.
CustomTransitionPage<void> feltPage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondary, child) {
        if (MediaQuery.of(context).disableAnimations) {
          return FadeTransition(opacity: animation, child: child);
        }
        final incoming = CurvedAnimation(
          parent: animation,
          curve: MotionCurves.feltOut,
        );
        final outgoing = CurvedAnimation(
          parent: secondary,
          curve: MotionCurves.feltIn,
        );
        return FadeTransition(
          opacity: Tween<double>(begin: 1, end: 0).animate(outgoing),
          child: ScaleTransition(
            scale: Tween<double>(begin: 1, end: 0.98).animate(outgoing),
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: const Interval(0, 240 / 360, curve: Curves.easeOut),
              ),
              child: AnimatedBuilder(
                animation: incoming,
                builder: (context, child) => Transform.translate(
                  offset: Offset(24 * (1 - incoming.value), 0),
                  child: child,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
