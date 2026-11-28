import 'dart:ui';

/// One source of truth for the native splash and its Flutter hand-off: the
/// scene is a 360×720 dp box centered on screen over a vertical sky gradient.
abstract final class SplashLayout {
  static const sceneSize = Size(360, 720);

  /// Tablets (shortest side ≥ 600 dp, iPad) show the scene 1.5× larger.
  static const tabletScale = 1.5;
  static double scaleFor(Size screen) => screen.shortestSide >= 600 ? tabletScale : 1;

  /// Brand mark (viewBox 170×142) standing on the branch.
  static const bird = Rect.fromLTWH(120, 245, 120, 120 * 142 / 170);

  /// Wordmark (viewBox 583.82×128) under the branch.
  static const wordmark = Rect.fromLTWH(96, 398, 168, 168 * 128 / 583.82);

  static const lightTop = Color(0xFFF6FAFF);
  static const lightBottom = Color(0xFFCFE3F8);
  static const darkTop = Color(0xFF101A33);
  static const darkBottom = Color(0xFF2B2A5C);

  /// Android 12+ system splash: flat background, icon with a baked-in glow
  /// (no icon background, so the maker's mask shape never shows), branding.
  static const android12Light = Color(0xFFE3EFFC);
  static const android12Dark = Color(0xFF1D2347);
  static const glowLight = Color(0xD9FFFFFF);
  static const glowDark = Color(0x8C3E5190);

  /// The system icon canvas is 288 dp; only a 192 dp circle shows.
  static const systemCanvas = 288.0;
  static const systemGlowRadius = 88.0;
  static const systemBirdWidth = 120.0;

  /// Android 12+ branding image: 200×80 dp, wordmark 150 dp wide.
  static const brandingSize = Size(200, 80);
  static const brandingWordmarkWidth = 150.0;

  /// Where Android draws the branding (measured on a Galaxy Tab A9): its
  /// center sits this far above the bottom edge.
  static const brandingCenterFromBottom = 104.0;
}
