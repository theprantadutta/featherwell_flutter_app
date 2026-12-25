import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../birds/bird_preview.dart';
import '../../felt/felt_button.dart';
import '../../felt/instrument_tray.dart';
import '../../felt/joins_the_song_banner.dart';
import '../../felt/stitch_border.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../../common/locale_text.dart';

/// How to play (02a–c): illustrated slides with the copy on a felt sheet.
class HowToPlayScreen extends StatefulWidget {
  const HowToPlayScreen({super.key});

  @override
  State<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends State<HowToPlayScreen> {
  static const _pages = 3;
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => context.canPop() ? context.pop() : context.go('/');

  void _next() {
    if (_page == _pages - 1) return _close();
    final reduce = MediaQuery.of(context).disableAnimations;
    _controller.animateToPage(
      _page + 1,
      duration: Duration(milliseconds: reduce ? 1 : 360),
      curve: MotionCurves.feltOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final night = Theme.of(context).brightness == Brightness.dark;
    final reduce = MediaQuery.of(context).disableAnimations;
    final steps = [
      (l10n.howToSortTitle, l10n.howToSortBody),
      (l10n.howToSingTitle, l10n.howToSingBody),
      (l10n.howToSongTitle, l10n.howToSongBody),
    ];
    final last = _page == _pages - 1;
    final media = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/backgrounds/meadow/${night ? 'night' : 'day'}/0-sky.svg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          PageView(
            controller: _controller,
            onPageChanged: (p) => setState(() => _page = p),
            children: [
              for (var i = 0; i < _pages; i++)
                Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: media.padding.top),
                        child: _Scene(
                          step: i,
                          night: night,
                          reduceMotion: reduce,
                        ),
                      ),
                    ),
                    _Sheet(
                      minHeight: media.size.height * 0.36,
                      bottomInset: media.padding.bottom,
                      eyebrow: upperFor(context, l10n.howToStep(i + 1, _pages)),
                      title: steps[i].$1,
                      body: steps[i].$2,
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            left: 26,
            right: 22,
            bottom: media.padding.bottom + 22,
            child: Row(
              children: [
                for (var i = 0; i < _pages; i++)
                  AnimatedContainer(
                    duration: Duration(milliseconds: reduce ? 0 : 200),
                    margin: const EdgeInsets.only(right: 8),
                    width: i == _page ? 26 : 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: i == _page ? c.primary : c.surfaceSunken,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                Expanded(
                  child: last
                      ? const SizedBox.shrink()
                      : Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: TextButton(
                              onPressed: _close,
                              child: Text(
                                l10n.howToSkip,
                                style: text.label.copyWith(
                                  color: c.inkMuted,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 10),
                FeltButton(
                  label: last ? l10n.howToGotIt : l10n.howToNext,
                  onPressed: _next,
                  reduceMotion: reduce,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The felt bottom sheet with the step copy (controls overlay its bottom).
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.minHeight,
    required this.bottomInset,
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  final double minHeight;
  final double bottomInset;
  final String eyebrow;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final titleSize = (MediaQuery.sizeOf(context).width * 0.1).clamp(
      30.0,
      40.0,
    );
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(26, 26, 26, 92 + bottomInset),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radii.xl + 8),
        ),
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow, style: text.overline.copyWith(color: c.primary)),
          const SizedBox(height: 10),
          Text(
            title,
            style: text.displayXl.copyWith(
              color: c.ink,
              fontSize: titleSize,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: text.body.copyWith(color: c.inkMuted, fontSize: 17),
          ),
        ],
      ),
    );
  }
}

/// One scene: birds on a meadow branch (02a/b) or the banner over the tray (02c).
class _Scene extends StatelessWidget {
  const _Scene({
    required this.step,
    required this.night,
    required this.reduceMotion,
  });

  final int step;
  final bool night;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        final bird = (w / 4.6).clamp(64.0, 96.0);
        final unit = bird / 120;
        final perch = h * 0.66;
        final xs = [0.17, 0.39, 0.61, 0.83];
        Positioned perched(Species s, int i, {double lift = 0}) => Positioned(
          left: w * xs[i] - bird / 2,
          top: perch - bird + 10 * unit - lift,
          width: bird,
          height: bird,
          child: BirdPreview(species: s, size: bird),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (step < 2) ...[
              Positioned(
                left: 0,
                right: 0,
                top: perch - 30,
                height: 50,
                child: CustomPaint(painter: _BranchPainter(night: night)),
              ),
            ],
            ...switch (step) {
              0 => [
                perched(Species.robin, 0),
                perched(Species.robin, 1),
                Positioned(
                  left: w * xs[2] - bird * 0.8,
                  top: perch - bird * 0.2,
                  width: bird * 1.6,
                  height: bird * 0.4,
                  child: const _Glow(),
                ),
                perched(Species.bluebird, 2, lift: bird * 0.18),
                perched(Species.robin, 3),
              ],
              1 => [
                for (var i = 0; i < 4; i++) perched(Species.bluebird, i),
                for (var i = 0; i < 4; i++)
                  Positioned(
                    left: w * xs[i] + (i.isEven ? -bird * 0.36 : bird * 0.12),
                    top: perch - bird * (1.25 + (i % 2) * 0.18),
                    child: Transform.rotate(
                      angle: (i.isEven ? -0.2 : 0.25),
                      child: SvgIcon(
                        'note',
                        size: bird * 0.34,
                        color: speciesPalettes['bluebird']!.shade,
                      ),
                    ),
                  ),
              ],
              _ => [
                Positioned(
                  left: 16,
                  right: 16,
                  top: h * 0.14,
                  child: Center(
                    child: _LoopingBanner(reduceMotion: reduceMotion),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  top: h * 0.14 + 118,
                  child: InstrumentTray(
                    lit: const {
                      Species.robin,
                      Species.bluebird,
                      Species.finch,
                      Species.parakeet,
                    },
                    reduceMotion: reduceMotion,
                    semanticLabel: AppLocalizations.of(context)
                        .levelSongSemantics(4, 6),
                  ),
                ),
                for (final (i, s) in const [
                  (0, Species.robin),
                  (1, Species.bluebird),
                  (2, Species.finch),
                  (3, Species.parakeet),
                ])
                  Positioned(
                    left: w * xs[i] - bird / 2,
                    top: h * 0.14 + 200,
                    width: bird,
                    height: bird,
                    child: BirdPreview(species: s, size: bird),
                  ),
              ],
            },
          ],
        );
      },
    );
  }
}

/// A felt meadow branch: tapered bark, stitched highlight, two leaves at the tip.
class _BranchPainter extends CustomPainter {
  _BranchPainter({required this.night});
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final biome = biomeTokens['meadow']!;
    final p = night ? biome.night : biome.day;
    final w = size.width * 0.97;
    const y = 30.0;
    final bark = Path()
      ..moveTo(-10, y - 5)
      ..lineTo(w - 8, y - 4)
      ..quadraticBezierTo(w + 2, y, w - 8, y + 5)
      ..lineTo(-10, y + 9)
      ..close();
    canvas.drawPath(bark.shift(const Offset(0, 3)), Paint()..color = p.trunk2);
    canvas.drawPath(bark, Paint()..color = p.trunk);
    canvas.drawPath(
      dashPath(
        Path()
          ..moveTo(4, y - 1)
          ..lineTo(w - 20, y - 0.5),
        dash: 7,
        gap: 6,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6
        ..color = p.stitch.withValues(alpha: 0.7),
    );
    for (final (dx, angle, color) in [
      (w - 46.0, -0.5, p.leaf),
      (w - 22.0, 0.35, p.leaf2),
    ]) {
      canvas.save();
      canvas.translate(dx, y - 8);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, 0)
        ..cubicTo(5, -11, 18, -12, 24, -2)
        ..cubicTo(16, 8, 4, 8, 0, 0)
        ..close();
      canvas.drawPath(leaf, Paint()..color = color);
      canvas.drawPath(
        Path()
          ..moveTo(3, -1)
          ..lineTo(20, -3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = p.stitch.withValues(alpha: 0.6),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BranchPainter old) => old.night != night;
}

/// The soft selection glow under a lifted bird.
class _Glow extends StatelessWidget {
  const _Glow();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.rectangle,
      borderRadius: BorderRadius.circular(999),
      gradient: RadialGradient(
        colors: [
          const Color(0xFFFFE066).withValues(alpha: 0.85),
          const Color(0xFFFFE066).withValues(alpha: 0),
        ],
      ),
    ),
  );
}

/// The example "Parakeet flock!" banner, replayed in a gentle loop.
class _LoopingBanner extends StatefulWidget {
  const _LoopingBanner({required this.reduceMotion});
  final bool reduceMotion;

  @override
  State<_LoopingBanner> createState() => _LoopingBannerState();
}

class _LoopingBannerState extends State<_LoopingBanner> {
  int _cycle = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 110,
      child: JoinsTheSongBanner(
        key: ValueKey(_cycle),
        title: l10n.howToSongBanner,
        subtitle: l10n.howToSongChip,
        chipColor: speciesPalettes['parakeet']!.main,
        chipIcon: instrumentIcons[Species.parakeet]!,
        reduceMotion: widget.reduceMotion,
        onFinished: () {
          if (mounted) setState(() => _cycle++);
        },
      ),
    );
  }
}
