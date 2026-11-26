import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../birds/bird_preview.dart';
import '../../felt/felt_button.dart';
import '../../felt/instrument_tray.dart';
import '../../theme/app_theme.dart';

/// How to play: the three onboarding slides (02a–c), reachable from Settings.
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
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final steps = [
      (l10n.howToSortTitle, l10n.howToSortBody, const _SortArt()),
      (l10n.howToSingTitle, l10n.howToSingBody, const _SingArt()),
      (l10n.howToSongTitle, l10n.howToSongBody, const _SongArt()),
    ];
    final last = _page == _pages - 1;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  for (var i = 0; i < steps.length; i++)
                    SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                      child: Column(
                        children: [
                          SizedBox(height: 220, child: Center(child: steps[i].$3)),
                          const SizedBox(height: 24),
                          Text(l10n.howToStep(i + 1, _pages).toUpperCase(),
                              style: text.overline),
                          const SizedBox(height: 8),
                          Text(steps[i].$1,
                              style: text.displayXl.copyWith(fontSize: 32),
                              textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          Text(steps[i].$2,
                              style: text.body.copyWith(color: c.inkMuted),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    width: i == _page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page ? c.primary : c.surfaceSunken,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  if (!last) ...[
                    Expanded(
                      child: FeltButton(
                        label: l10n.howToSkip,
                        variant: FeltButtonVariant.quiet,
                        onPressed: _close,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FeltButton(
                      label: last ? l10n.howToGotIt : l10n.howToNext,
                      onPressed: _next,
                      expand: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortArt extends StatelessWidget {
  const _SortArt();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++)
            const BirdPreview(species: Species.robin, size: 72),
          Transform.translate(
            offset: const Offset(0, -24),
            child: const BirdPreview(species: Species.bluebird, size: 72),
          ),
        ],
      );
}

class _SingArt extends StatelessWidget {
  const _SingArt();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 4; i++)
            const BirdPreview(species: Species.bluebird, size: 72),
        ],
      );
}

class _SongArt extends StatelessWidget {
  const _SongArt();

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BirdPreview(species: Species.parakeet, size: 110),
          const SizedBox(height: 12),
          SizedBox(
            width: 300,
            child: InstrumentTray(
              lit: const {
                Species.robin,
                Species.bluebird,
                Species.finch,
                Species.parakeet,
              },
              semanticLabel: AppLocalizations.of(context).levelSongSemantics(4, 6),
            ),
          ),
        ],
      );
}
