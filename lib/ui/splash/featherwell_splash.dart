import 'dart:async';

import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// The brand splash over the first screen. Its first frame matches the native
/// splash (same background, bird 120 dp wide, centered), so removing the native
/// one is invisible. The bird hops, the wordmark fades up, then the overlay
/// fades away once [ready] completes and at least 900 ms have passed.
class FeatherwellSplash extends StatefulWidget {
  const FeatherwellSplash({
    super.key,
    required this.ready,
    required this.onDone,
    this.reduceMotion = false,
    this.removeNativeSplash = true,
  });

  final Future<void> ready;
  final VoidCallback onDone;
  final bool reduceMotion;

  /// False in tests, where no native splash is preserved.
  final bool removeNativeSplash;

  static const lightBackground = Color(0xFFEAF4FF);
  static const darkBackground = Color(0xFF1B2A4A);

  @override
  State<FeatherwellSplash> createState() => _FeatherwellSplashState();
}

class _FeatherwellSplashState extends State<FeatherwellSplash>
    with TickerProviderStateMixin {
  static const _feltOut = Cubic(0.16, 1.0, 0.3, 1.0);
  static const _feltIn = Cubic(0.55, 0.0, 0.75, 0.45);
  static const _plushSettle = Cubic(0.22, 1.25, 0.4, 1.0);

  late final _intro = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));
  late final _exit = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 300));

  // Bird lift in dp (negative is up).
  late final _hop = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 9),
    TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -18.0).chain(CurveTween(curve: _feltOut)), weight: 15),
    TweenSequenceItem(
        tween: Tween(begin: -18.0, end: 0.0).chain(CurveTween(curve: _feltIn)), weight: 12),
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 64),
  ]).animate(_intro);

  late final _sx = TweenSequence<double>([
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
  ]).animate(_intro);

  late final _sy = TweenSequence<double>([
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
  ]).animate(_intro);

  late final _word = CurvedAnimation(
      parent: _intro, curve: const Interval(0.28, 0.72, curve: _feltOut));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.removeNativeSplash) FlutterNativeSplash.remove();
      _intro.forward();
    });
    unawaited(_run());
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
    return FadeTransition(
      opacity: ReverseAnimation(_exit),
      child: ColoredBox(
        color: dark ? FeatherwellSplash.darkBackground : FeatherwellSplash.lightBackground,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _intro,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, reduce ? 0 : _hop.value),
                child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: reduce
                      ? Matrix4.identity()
                      : Matrix4.diagonal3Values(_sx.value, _sy.value, 1),
                  child: child,
                ),
              ),
              child: SvgPicture.asset('assets/brand/mark.svg', width: 120),
            ),
            // 116 dp below center: bird height 100 dp plus a 16 dp gap.
            AnimatedBuilder(
              animation: _word,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, 116 + (reduce ? 0 : 12 * (1 - _word.value))),
                child: Opacity(opacity: _word.value, child: child),
              ),
              child: Semantics(
                label: AppLocalizations.of(context).appTitle,
                child: SvgPicture.asset(
                  dark ? 'assets/brand/wordmark-dark.svg' : 'assets/brand/wordmark-light.svg',
                  width: 190,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
