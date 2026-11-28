import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'splash_layout.dart';

/// The brand splash over the first screen. Its first frame is the native splash
/// (sky gradient, bird on a felt branch, wordmark; see [SplashLayout]), so the
/// switch is invisible; on Android 12+ it starts as the simpler system splash
/// and crossfades into the scene. The bird hops, then the overlay fades once
/// [ready] completes and the intro has played (at least 900 ms).
class FeatherwellSplash extends StatefulWidget {
  const FeatherwellSplash({
    super.key,
    required this.ready,
    required this.onDone,
    this.reduceMotion = false,
    this.removeNativeSplash = true,
    this.fromSystemSplash,
  });

  final Future<void> ready;
  final VoidCallback onDone;
  final bool reduceMotion;

  /// False in tests, where no native splash is preserved.
  final bool removeNativeSplash;

  /// Whether the native frame is Android 12+'s system splash; null detects it.
  final bool? fromSystemSplash;

  @override
  State<FeatherwellSplash> createState() => _FeatherwellSplashState();
}

class _FeatherwellSplashState extends State<FeatherwellSplash>
    with TickerProviderStateMixin {
  static const _feltOut = Cubic(0.16, 1.0, 0.3, 1.0);
  static const _feltIn = Cubic(0.55, 0.0, 0.75, 0.45);
  static const _plushSettle = Cubic(0.22, 1.25, 0.4, 1.0);
  static const _channel = MethodChannel('featherwell/platform');

  late final _intro = AnimationController(vsync: this);
  late final _exit = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 300));

  /// Null until known; the native splash stays up until then.
  bool? _system;
  final _resolved = Completer<void>();
  final _introDone = Completer<void>();

  // Bird lift in dp (negative is up), over the hop's own 0..1.
  static final _hop = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 9),
    TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -18.0).chain(CurveTween(curve: _feltOut)), weight: 15),
    TweenSequenceItem(
        tween: Tween(begin: -18.0, end: 0.0).chain(CurveTween(curve: _feltIn)), weight: 12),
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 64),
  ]);

  static final _sx = TweenSequence<double>([
    TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.10).chain(CurveTween(curve: _feltIn)), weight: 9),
    TweenSequenceItem(
        tween: Tween(begin: 1.10, end: 0.92).chain(CurveTween(curve: _feltOut)), weight: 12),
    TweenSequenceItem(tween: Tween(begin: 0.92, end: 1.0), weight: 15),
    TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.14).chain(CurveTween(curve: _feltOut)), weight: 6),
    TweenSequenceItem(
        tween: Tween(begin: 1.14, end: 1.0).chain(CurveTween(curve: _plushSettle)), weight: 16),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 42),
  ]);

  static final _sy = TweenSequence<double>([
    TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.88).chain(CurveTween(curve: _feltIn)), weight: 9),
    TweenSequenceItem(
        tween: Tween(begin: 0.88, end: 1.10).chain(CurveTween(curve: _feltOut)), weight: 12),
    TweenSequenceItem(tween: Tween(begin: 1.10, end: 1.0), weight: 15),
    TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.84).chain(CurveTween(curve: _feltOut)), weight: 6),
    TweenSequenceItem(
        tween: Tween(begin: 0.84, end: 1.0).chain(CurveTween(curve: _plushSettle)), weight: 16),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 42),
  ]);

  // The Android 12+ path: crossfade first, then the hop.
  static const _cross = Interval(0, 0.42, curve: Curves.easeInOutCubic);
  static const _wordIn = Interval(0.24, 0.56, curve: Curves.easeOut);
  static const _hopAfterCross = Interval(0.44, 1);

  @override
  void initState() {
    super.initState();
    _intro.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_introDone.isCompleted) _introDone.complete();
    });
    unawaited(_resolveStart());
    unawaited(_run());
  }

  Future<void> _resolveStart() async {
    var system = widget.fromSystemSplash ?? false;
    if (widget.fromSystemSplash == null) {
      if (!kIsWeb && Platform.isAndroid) {
        try {
          system = (await _channel.invokeMethod<int>('sdkInt') ?? 0) >= 31;
        } on Object {
          // An unknown platform level starts from the full scene.
        }
      }
    }
    // Decode the scene before the native splash goes, so the first animated
    // frame already has it (otherwise the crossfade's start is lost).
    if (widget.removeNativeSplash) {
      await _precache().timeout(const Duration(seconds: 1), onTimeout: () {});
    }
    if (!mounted) return;
    setState(() => _system = system);
    _resolved.complete();
    _intro.duration = Duration(milliseconds: system ? 1450 : 900);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.removeNativeSplash) {
        FlutterNativeSplash.remove();
        // The first frames rasterize slowly; hold the native-matching frame
        // until they're on screen so the crossfade plays in full.
        await WidgetsBinding.instance.endOfFrame;
        await WidgetsBinding.instance.endOfFrame;
      }
      if (mounted) unawaited(_intro.forward());
    });
  }

  static Future<void> _precache() async {
    try {
      await Future.wait([
        for (final path in const [
          'assets/brand/mark.svg',
          'assets/brand/splash_scene_light.svg',
          'assets/brand/splash_scene_dark.svg',
          'assets/brand/wordmark-light.svg',
          'assets/brand/wordmark-dark.svg',
        ])
          () {
            final loader = SvgAssetLoader(path);
            return svg.cache.putIfAbsent(loader.cacheKey(null), () => loader.loadBytes(null));
          }(),
      ]);
    } on Object {
      // A missing asset just draws late.
    }
  }

  Future<void> _run() async {
    // A real Future<void>: [ready] may be a typed future, and the splash must
    // leave even if it fails or never completes.
    final ready = () async {
      try {
        await widget.ready;
      } on Object {
        // The first screen shows its own error or fallback.
      }
    }();
    await Future.wait<void>([
      ready.timeout(const Duration(seconds: 4), onTimeout: () {}),
      Future<void>.delayed(const Duration(milliseconds: 900)),
    ]);
    // Android 12+ lets its crossfade and hop finish first.
    if (!_resolved.isCompleted) await _resolved.future;
    if (_system == true && !_introDone.isCompleted) {
      await _introDone.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    }
    if (!mounted) return;
    await _exit.forward();
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The platform brightness, like the native splash it replaces.
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final reduce = widget.reduceMotion || MediaQuery.of(context).disableAnimations;
    final system = _system ?? false;
    final scene = dark ? 'assets/brand/splash_scene_dark.svg' : 'assets/brand/splash_scene_light.svg';
    final word = dark ? 'assets/brand/wordmark-dark.svg' : 'assets/brand/wordmark-light.svg';
    return FadeTransition(
      opacity: ReverseAnimation(_exit),
      child: LayoutBuilder(builder: (context, box) {
        final size = box.biggest;
        final t = SplashLayout.scaleFor(size);
        final origin = Offset((size.width - SplashLayout.sceneSize.width * t) / 2,
            (size.height - SplashLayout.sceneSize.height * t) / 2);
        Rect place(Rect r) => Rect.fromLTWH(
            origin.dx + r.left * t, origin.dy + r.top * t, r.width * t, r.height * t);
        final birdRect = place(SplashLayout.bird);
        const sysW = SplashLayout.systemBirdWidth;
        final sysBird = Rect.fromCenter(
            center: size.center(Offset.zero), width: sysW, height: sysW * 142 / 170);
        return AnimatedBuilder(
          animation: _intro,
          builder: (context, _) {
            final v = _intro.value;
            final cross = system ? _cross.transform(v) : 1.0;
            final wordOpacity = system ? _wordIn.transform(v) : 1.0;
            final hopT = system ? _hopAfterCross.transform(v) : v;
            final lift = reduce ? 0.0 : _hop.transform(hopT);
            final sx = reduce ? 1.0 : _sx.transform(hopT);
            final sy = reduce ? 1.0 : _sy.transform(hopT);
            final bird = (system && !reduce) ? Rect.lerp(sysBird, birdRect, cross)! : birdRect;
            Widget birdAt(Rect r, double opacity) => Positioned.fromRect(
                  rect: r.shift(Offset(0, lift)),
                  child: Opacity(
                    opacity: opacity,
                    child: Transform(
                      alignment: Alignment.bottomCenter,
                      transform: Matrix4.diagonal3Values(sx, sy, 1),
                      child: SvgPicture.asset('assets/brand/mark.svg', fit: BoxFit.fill),
                    ),
                  ),
                );
            return Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: dark
                            ? const [SplashLayout.darkTop, SplashLayout.darkBottom]
                            : const [SplashLayout.lightTop, SplashLayout.lightBottom],
                      ),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: place(Offset.zero & SplashLayout.sceneSize),
                  child: Opacity(
                    opacity: cross,
                    child: SvgPicture.asset(scene, fit: BoxFit.fill),
                  ),
                ),
                if (system && cross < 1) ..._systemFrame(size, dark, 1 - cross, word),
                if (system && reduce) ...[
                  birdAt(sysBird, 1 - cross),
                  birdAt(birdRect, cross),
                ] else
                  birdAt(bird, 1),
                Positioned.fromRect(
                  rect: place(SplashLayout.wordmark),
                  child: Opacity(
                    opacity: wordOpacity,
                    child: Semantics(
                      label: AppLocalizations.of(context).appTitle,
                      child: SvgPicture.asset(word, fit: BoxFit.fill),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }),
    );
  }

  /// Android 12+'s system splash: flat sky and the icon's soft glow, fading out.
  List<Widget> _systemFrame(Size size, bool dark, double opacity, String word) {
    final glow = dark ? SplashLayout.glowDark : SplashLayout.glowLight;
    return [
      Positioned.fill(
        child: Opacity(
          opacity: opacity,
          child: ColoredBox(
              color: dark ? SplashLayout.android12Dark : SplashLayout.android12Light),
        ),
      ),
      Positioned.fromRect(
        rect: Rect.fromCircle(
            center: size.center(Offset.zero), radius: SplashLayout.systemGlowRadius),
        child: Opacity(
          opacity: opacity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [glow, glow.withValues(alpha: 0)]),
            ),
          ),
        ),
      ),
      Positioned.fromRect(
        rect: Rect.fromCenter(
          center: Offset(size.width / 2, size.height - SplashLayout.brandingCenterFromBottom),
          width: SplashLayout.brandingWordmarkWidth,
          height: SplashLayout.brandingWordmarkWidth * 128 / 583.82,
        ),
        child: Opacity(
          opacity: opacity,
          child: SvgPicture.asset(word, fit: BoxFit.fill),
        ),
      ),
    ];
  }
}
