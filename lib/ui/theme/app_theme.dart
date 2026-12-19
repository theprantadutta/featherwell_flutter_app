import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Every semantic color token, swapped between day (light) and night (dark).
@immutable
final class FeltColors extends ThemeExtension<FeltColors> {
  const FeltColors(this.tokens);

  final ColorTokens tokens;

  Color get bg => tokens.bg;
  Color get surface => tokens.surface;
  Color get surfaceRaised => tokens.surfaceRaised;
  Color get surfaceSunken => tokens.surfaceSunken;
  Color get surfaceEdge => tokens.surfaceEdge;
  Color get ink => tokens.ink;
  Color get inkMuted => tokens.inkMuted;
  Color get inkFaint => tokens.inkFaint;
  Color get stitch => tokens.stitch;
  Color get stitchOnColor => tokens.stitchOnColor;
  Color get primary => tokens.primary;
  Color get primaryEdge => tokens.primaryEdge;
  Color get onPrimary => tokens.onPrimary;
  Color get secondary => tokens.secondary;
  Color get secondaryEdge => tokens.secondaryEdge;
  Color get onSecondary => tokens.onSecondary;
  Color get success => tokens.success;
  Color get warning => tokens.warning;
  Color get danger => tokens.danger;
  Color get star => tokens.star;
  Color get starEdge => tokens.starEdge;
  Color get feather => tokens.feather;
  Color get focus => tokens.focus;
  Color get scrim => tokens.scrim;
  Color get shadow => tokens.shadow;

  static FeltColors of(BuildContext context) =>
      Theme.of(context).extension<FeltColors>()!;

  @override
  FeltColors copyWith({ColorTokens? tokens}) => FeltColors(tokens ?? this.tokens);

  @override
  FeltColors lerp(FeltColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// The type scale, already colored with the theme's ink.
@immutable
final class FeltTextStyles extends ThemeExtension<FeltTextStyles> {
  FeltTextStyles({
    required this.displayXl,
    required this.display,
    required this.title,
    required this.headline,
    required this.body,
    required this.bodyS,
    required this.button,
    required this.label,
    required this.caption,
    required this.overline,
    required this.number,
  });

  factory FeltTextStyles.from(ColorTokens c) => FeltTextStyles(
        displayXl: TypeTokens.displayXl.style(c.ink),
        display: TypeTokens.display.style(c.ink),
        title: TypeTokens.title.style(c.ink),
        headline: TypeTokens.headline.style(c.ink),
        body: TypeTokens.body.style(c.ink),
        bodyS: TypeTokens.bodyS.style(c.inkMuted),
        button: TypeTokens.button.style(c.ink),
        label: TypeTokens.label.style(c.ink),
        caption: TypeTokens.caption.style(c.inkMuted),
        overline: TypeTokens.overline.style(c.inkMuted),
        number: TypeTokens.number.style(c.ink),
      );

  final TextStyle displayXl;
  final TextStyle display;
  final TextStyle title;
  final TextStyle headline;
  final TextStyle body;
  final TextStyle bodyS;
  final TextStyle button;
  final TextStyle label;
  final TextStyle caption;
  final TextStyle overline;
  final TextStyle number;

  static FeltTextStyles of(BuildContext context) {
    final styles = Theme.of(context).extension<FeltTextStyles>()!;
    return switch (Localizations.maybeLocaleOf(context)?.languageCode) {
      'pl' || 'tr' || 'ru' => styles._nunitoHeadings,
      'hi' => styles._unspaced,
      _ => styles,
    };
  }

  /// Fredoka has no Polish, Turkish or Russian letters, and two fonts in one word look broken.
  late final FeltTextStyles _nunitoHeadings = _with(
      heading: (s) => s.copyWith(fontFamily: 'Nunito', fontWeight: FontWeight.w900));

  /// Letter spacing pulls apart the line that joins Devanagari letters.
  late final FeltTextStyles _unspaced = _with(
      heading: (s) => s, all: (s) => s.copyWith(letterSpacing: 0));

  FeltTextStyles _with({
    required TextStyle Function(TextStyle) heading,
    TextStyle Function(TextStyle)? all,
  }) {
    TextStyle text(TextStyle s) => all == null ? s : all(s);
    return FeltTextStyles(
      displayXl: text(heading(displayXl)),
      display: text(heading(display)),
      title: text(heading(title)),
      headline: text(headline),
      body: text(body),
      bodyS: text(bodyS),
      button: text(button),
      label: text(label),
      caption: text(caption),
      overline: text(overline),
      number: text(heading(number)),
    );
  }

  @override
  FeltTextStyles copyWith() => this;

  @override
  FeltTextStyles lerp(FeltTextStyles? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

abstract final class AppTheme {
  static ThemeData get light => _build(lightColors, Brightness.light);
  static ThemeData get dark => _build(darkColors, Brightness.dark);

  static ThemeData _build(ColorTokens c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      error: c.danger,
      onError: c.onPrimary,
      surface: c.surface,
      onSurface: c.ink,
    );
    final text = FeltTextStyles.from(c);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      fontFamily: 'Nunito',
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: TextTheme(
        displayLarge: text.displayXl,
        displayMedium: text.display,
        titleLarge: text.title,
        headlineSmall: text.headline,
        bodyLarge: text.body,
        bodyMedium: text.bodyS,
        labelLarge: text.button,
        labelMedium: text.label,
        bodySmall: text.caption,
        labelSmall: text.overline,
      ),
      extensions: [FeltColors(c), text],
    );
  }
}
