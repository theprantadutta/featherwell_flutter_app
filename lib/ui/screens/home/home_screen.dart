import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/cosmetics/catalog.dart';
import '../../../engine/model/level.dart';
import '../../../engine/model/phase.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../state/daily.dart';
import '../../../state/ads.dart';
import '../../../state/economy.dart';
import '../../../state/level_catalog.dart';
import '../../../state/progress.dart';
import '../../../state/services.dart';
import '../../../state/settings.dart';
import '../../birds/bird_preview.dart';
import '../../common/felt_snack.dart';
import '../../common/phase_names.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_card.dart';
import '../../felt/felt_star.dart';
import '../../felt/pills.dart';
import '../../felt/svg_icon.dart';
import '../../routing/router.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import 'free_feathers_pill.dart';
import 'home_ambience.dart';
import 'home_map.dart';
import 'phase_banner.dart';

/// Launch species plus the coming-soon Birdbook slots.
const birdbookTotal = 12;

/// Home (03): the forest map with the level path, cards and Play.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();
  int? _scrolledFor;
  bool _musicStarted = false;
  Biome? _travelTo;
  Timer? _travelTimer;

  @override
  void initState() {
    super.initState();
    // Home is between levels: a safe moment for consent and ad preloads.
    final ads = ref.read(adActionsProvider)..warmUp();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ads.expireOutfitTrials();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _travelTimer?.cancel();
    super.dispose();
  }

  bool get _reduce =>
      ref.read(settingsProvider).reduceMotion ||
      MediaQuery.of(context).disableAnimations;

  void _scrollTo(double offset, {bool animate = false}) {
    if (!_scroll.hasClients) return;
    final target = offset.clamp(0.0, _scroll.position.maxScrollExtent);
    if (animate && !_reduce) {
      _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 1400),
        curve: MotionCurves.feltInout,
      );
    } else {
      _scroll.jumpTo(target);
    }
  }

  void _maybeTravel(Biome current, HomeMapGeometry geometry, double viewport) {
    // Persisted once per biome, so it survives restarts.
    final first = ref
        .read(giftsProvider.notifier)
        .claim('map-biome:${current.name}', 0);
    if (!first || current == Biome.meadow) return;
    setState(() => _travelTo = current);
    final from = geometry.bandStart(current) - viewport * 0.9;
    _scrollTo(from);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollTo(
        geometry.scrollOffsetFor(ref.read(progressProvider).current, viewport),
        animate: true,
      );
    });
    _travelTimer?.cancel();
    _travelTimer = Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _travelTo = null);
    });
  }

  void _startMusic(Biome biome) {
    final audio = ref.read(audioProvider).value;
    if (audio == null || _musicStarted) return;
    _musicStarted = true;
    unawaited(
      audio.music.start(biome.name).then((_) {
        if (mounted) audio.music.setStems(const ['robin', 'bluebird']);
      }),
    );
  }

  void _play() => context.push(Routes.play);

  HomeScene? _scene;

  /// Scenery is rebuilt only when the size, theme, progress or flock changes.
  HomeScene _sceneFor(HomeMapGeometry geometry, bool night, int current) {
    final discovered = ref.watch(birdbookProvider);
    final old = _scene;
    if (old != null &&
        old.geometry.width == geometry.width &&
        old.geometry.height == geometry.height &&
        old.night == night &&
        old.current == current &&
        identical(old.discovered, discovered)) {
      return old;
    }
    return _scene = HomeScene(
      geometry: geometry,
      night: night,
      current: current,
      discovered: discovered,
    );
  }

  /// Toasts float above the card row and the Play button.
  static const _cardsTop = 16.0 + 64 + 12 + 104 + 12;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final night = Theme.of(context).brightness == Brightness.dark;
    final progress = ref.watch(progressProvider);
    final feathers = ref.watch(walletProvider);
    final found = ref.watch(birdbookProvider).length;
    final daily = ref.watch(dailyProvider);
    final length = ref.watch(levelCatalogProvider).value?.campaignLength ?? 150;
    final current = progress.current.clamp(1, length);
    final biome = biomeOfLevel(current);
    final reduce =
        ref.watch(settingsProvider.select((s) => s.reduceMotion)) ||
        MediaQuery.of(context).disableAnimations;
    if (ref.watch(audioProvider).hasValue) _startMusic(biome);
    final media = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final viewport = constraints.maxHeight;
          final geometry = HomeMapGeometry(
            width: width,
            levels: length,
            // Room for the top row and the phase banner under it.
            topPad: media.padding.top + 200,
            bottomPad: media.padding.bottom + 250,
          );
          final scene = _sceneFor(geometry, night, current);
          final first = _scrolledFor == null;
          // A cloud pull or account switch can move the current level by many; follow it.
          if (first || (current - _scrolledFor!).abs() > 1) {
            _scrolledFor = current;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _scrollTo(geometry.scrollOffsetFor(current, viewport));
              if (first) _maybeTravel(biome, geometry, viewport);
            });
          }
          return Stack(
            children: [
              Positioned.fill(
                child: HomeSky(
                  scene: scene,
                  scroll: _scroll,
                  topInset: media.padding.top,
                ),
              ),
              // The map dissolves under the top bar and phase banner instead of being sliced by their edges.
              Positioned.fill(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) {
                    final clear = media.padding.top + 150;
                    final solid = media.padding.top + 240;
                    return LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: const [Color(0x00000000), Color(0xFF000000)],
                      stops: [clear / bounds.height, solid / bounds.height],
                    ).createShader(bounds);
                  },
                  child: SingleChildScrollView(
                    controller: _scroll,
                    reverse: true,
                    child: SizedBox(
                      width: width,
                      height: geometry.height,
                      child: Stack(
                        children: [
                          Positioned.fill(child: HomeMapScenery(scene: scene)),
                          for (final perch in scene.perches)
                            Positioned(
                              left: perch.at.dx - 22,
                              top: perch.at.dy - 40,
                              child: IgnorePointer(
                                child: BirdPreview(
                                  species: perch.species,
                                  size: 44,
                                  animate: false,
                                  facesLeft: perch.facesLeft,
                                ),
                              ),
                            ),
                          for (final b in Biome.values)
                            _biomeSign(context, geometry, b, scene.locked(b)),
                          // Phases that start mid-biome get their own smaller sign.
                          for (final p in Phase.values)
                            if (p.first != HomeMapGeometry.firstLevel(p.biome))
                              _phaseSign(
                                context,
                                geometry,
                                p,
                                locked: current < p.first,
                              ),
                          for (var id = 1; id <= length; id++)
                            _node(context, geometry, id, current, progress),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: HomeAmbience(
                    scroll: _scroll,
                    geometry: geometry,
                    night: night,
                    reduceMotion: reduce,
                  ),
                ),
              ),
              Positioned(
                top: media.padding.top + 12,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    // Counters take the spare width, so the buttons sit flush top right.
                    Expanded(
                      child: Row(
                        children: [
                          CounterPill(
                            value: NumberFormat.decimalPattern('en_US')
                                .format(feathers),
                            semanticLabel: l10n.homeFeathers('$feathers'),
                            reduceMotion: reduce,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: FreeFeathersPill(
                                reduceMotion: reduce,
                                toastBottom: _cardsTop,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    FeltIconButton(
                      icon: 'bag',
                      round: true,
                      semanticLabel: l10n.homeStore,
                      reduceMotion: reduce,
                      onPressed: () => context.push(Routes.store),
                    ),
                    const SizedBox(width: 10),
                    FeltIconButton(
                      icon: 'settings',
                      round: true,
                      semanticLabel: l10n.homeSettings,
                      reduceMotion: reduce,
                      onPressed: () => context.push(Routes.settings),
                    ),
                  ],
                ),
              ),
              // The journey at a glance: phase, progress and the chest at its end.
              Positioned(
                top: media.padding.top + 12 + 52 + 10,
                left: math.max(16, (width - 640) / 2),
                right: math.max(16, (width - 640) / 2),
                child: PhaseBanner(
                  current: current,
                  highestCompleted: progress.highestCompleted,
                  claimedChests: ref.watch(giftsProvider),
                ),
              ),
              // Cards and Play stay phone-width on tablets.
              Positioned(
                left: math.max(16, (width - 640) / 2),
                right: math.max(16, (width - 640) / 2),
                bottom: media.padding.bottom + 16,
                child: Column(
                  children: [
                    SizedBox(
                      height: 104,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _HomeCard(
                              icon: progress.dailyUnlocked
                                  ? 'calendar'
                                  : 'lock',
                              iconTint: c.star,
                              title: l10n.homeDailySong,
                              subtitle: progress.dailyUnlocked
                                  ? l10n.homeStreak(
                                      daily.streakOn(DateTime.now()),
                                    )
                                  : l10n.homeDailyLocked,
                              locked: !progress.dailyUnlocked,
                              onTap: () => progress.dailyUnlocked
                                  ? context.push(Routes.daily)
                                  : showFeltSnack(
                                      context,
                                      l10n.homeDailyLocked,
                                      bottom: _cardsTop,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 5,
                            child: _HomeCard(
                              icon: 'book',
                              iconTint: c.secondary,
                              title: l10n.homeBirdbook,
                              subtitle: l10n.homeBirdbookCount(
                                found,
                                birdbookTotal,
                              ),
                              onTap: () => context.push(Routes.birdbook),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 4,
                            child: _HomeCard(
                              icon: 'hanger',
                              iconTint: c.primary,
                              vertical: true,
                              title: l10n.homeWardrobe,
                              onTap: () => context.push(Routes.wardrobe),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    FeltButton(
                      label: l10n.homePlayLevel(current),
                      icon: 'play',
                      expand: true,
                      reduceMotion: reduce,
                      onPressed: _play,
                    ),
                  ],
                ),
              ),
              if (_travelTo != null)
                Positioned(
                  top: media.padding.top + 90,
                  left: 24,
                  right: 24,
                  child: IgnorePointer(
                    child: _TravelBanner(
                      text: l10n.homeNewBiome(biomeName(l10n, _travelTo!)),
                      reduceMotion: reduce,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Map<AccessorySlot, CosmeticItem> _bluebirdOutfit() {
    final wardrobe = ref.watch(wardrobeProvider);
    return {
      for (final slot in AccessorySlot.values)
        slot: ?wardrobe.wornBy(Species.bluebird, slot),
    };
  }

  Widget _biomeSign(
    BuildContext context,
    HomeMapGeometry geometry,
    Biome b,
    bool locked,
  ) {
    final l10n = AppLocalizations.of(context);
    final first = HomeMapGeometry.firstLevel(b);
    final node = geometry.nodeCenter(first);
    // Sit on the side away from the nearby nodes.
    final nearby = [
      for (var id = first - 1; id <= first + 2; id++)
        geometry.nodeCenter(id.clamp(1, geometry.levels)).dx,
    ];
    final pathX = nearby.reduce((a, b) => a + b) / nearby.length;
    const signWidth = 220.0;
    final room = (geometry.width - geometry.pathSpan) / 2;
    final x =
        (pathX > geometry.width / 2
                ? room + 12
                : geometry.width - room - signWidth - 12)
            .clamp(12.0, geometry.width - signWidth - 12);
    final y = b == Biome.meadow
        ? geometry.yTop(node.dy) - 150
        : geometry.yTop(geometry.bandStart(b)) - 40;
    return Positioned(
      left: x,
      top: y,
      width: signWidth,
      child: Center(
        child: _BiomeSign(
          name: biomeName(l10n, b),
          locked: locked,
          unlockText: l10n.homeBiomeUnlocks(first),
          phaseLine: _phaseLine(l10n, Phase.of(first)!),
        ),
      ),
    );
  }

  String _phaseLine(AppLocalizations l10n, Phase p) =>
      '${l10n.phaseSignNumber(p.index + 1)} · ${phaseName(l10n, p)}';

  /// A small felt sign beside the first node of a phase that starts mid-biome.
  Widget _phaseSign(
    BuildContext context,
    HomeMapGeometry geometry,
    Phase p, {
    required bool locked,
  }) {
    final l10n = AppLocalizations.of(context);
    final node = geometry.nodeCenter(p.first);
    const signWidth = 170.0;
    // Opposite side of the path from this node, clear of the swing.
    final onRight = node.dx < geometry.width / 2;
    final room = (geometry.width - geometry.pathSpan) / 2;
    final x = (onRight ? geometry.width - room - signWidth - 4 : room + 4)
        .clamp(8.0, geometry.width - signWidth - 8);
    return Positioned(
      left: x,
      top: geometry.yTop(node.dy) - 34,
      width: signWidth,
      child: Center(
        child: _BiomeSign(
          name: phaseName(l10n, p),
          locked: locked,
          unlockText: l10n.homeBiomeUnlocks(p.first),
          phaseLine: l10n.phaseSignNumber(p.index + 1),
          small: true,
        ),
      ),
    );
  }

  Widget _node(
    BuildContext context,
    HomeMapGeometry geometry,
    int id,
    int current,
    Progress progress,
  ) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final center = geometry.nodeCenter(id);
    final isCurrent = id == current;
    final done = progress.completed(id) && !isCurrent;
    final near = id > current && id <= current + 3;
    final milestone = id % 10 == 0;
    final size = isCurrent ? 76.0 : (milestone ? 60.0 : 50.0);
    final ring = milestone && !isCurrent
        ? Border.all(color: c.star, width: 3)
        : null;
    Widget body;
    if (isCurrent) {
      body = Container(
        decoration: BoxDecoration(
          color: c.primary,
          shape: BoxShape.circle,
          border: Border.all(color: c.surface.withValues(alpha: 0.7), width: 6),
          boxShadow: Elevations.e2.shadows(c.primaryEdge, c.shadow),
        ),
        alignment: Alignment.center,
        child: Text(
          '$id',
          style: text.number.copyWith(color: c.onPrimary, fontSize: 28),
        ),
      );
    } else if (done || near || id < current) {
      body = Container(
        decoration: BoxDecoration(
          color: c.surfaceRaised.withValues(alpha: near ? 0.85 : 1),
          shape: BoxShape.circle,
          border: ring,
          boxShadow: Elevations.e1.shadows(c.surfaceEdge, c.shadow),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              '$id',
              style: text.number.copyWith(
                fontSize: 18,
                color: near ? c.inkFaint : c.ink,
              ),
            ),
          ),
        ),
      );
    } else {
      body = Container(
        decoration: BoxDecoration(
          color: c.surfaceSunken,
          shape: BoxShape.circle,
          border: ring == null
              ? null
              : Border.all(color: c.star.withValues(alpha: 0.5), width: 3),
          boxShadow: Elevations.e1.shadows(c.surfaceEdge, c.shadow),
        ),
        alignment: Alignment.center,
        child: SvgIcon('lock', size: 18, color: c.inkFaint),
      );
    }
    final stars = progress.starsOn(id);
    return Positioned(
      left: center.dx - size / 2,
      top: geometry.yTop(center.dy) - size / 2,
      width: size,
      height: size + (done ? 16 : 0),
      child: Semantics(
        button: isCurrent || done,
        label: isCurrent || done
            ? '${l10n.levelTitle(id)}${done ? ', ${l10n.homeLevelStars(stars)}' : ''}'
            : l10n.homeLocked,
        child: GestureDetector(
          onTap: isCurrent
              ? _play
              : done
              ? () => context.push(Routes.playLevel(id))
              : null,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox(
                width: size,
                height: size,
                child: isCurrent
                    ? _Pulse(reduceMotion: _reduce, child: body)
                    : body,
              ),
              if (done)
                Positioned(
                  top: size - 4,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var s = 0; s < 3; s++)
                        FeltStar(earned: s < stars, size: 14),
                    ],
                  ),
                ),
              if (isCurrent)
                Positioned(
                  left: 4,
                  top: -58,
                  child: BirdPreview(
                    species: Species.bluebird,
                    size: 68,
                    outfit: _bluebirdOutfit(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Biome biomeOfLevel(int id) =>
    id <= 30 ? Biome.meadow : (id <= 80 ? Biome.blossom : Biome.autumn);

String biomeName(AppLocalizations l10n, Biome b) => switch (b) {
  Biome.meadow => l10n.biomeMeadow,
  Biome.blossom => l10n.biomeBlossom,
  Biome.autumn => l10n.biomeAutumn,
};

/// A felt signboard at the start of each biome; locked ones say when they open.
class _BiomeSign extends StatelessWidget {
  const _BiomeSign({
    required this.name,
    required this.locked,
    required this.unlockText,
    this.phaseLine,
    this.small = false,
  });
  final String name;
  final bool locked;
  final String unlockText;

  /// "Phase 2 · Fledgling": which phase starts here.
  final String? phaseLine;

  /// Phase signs inside a biome are a size down from the biome signs.
  final bool small;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final post = Container(
      width: 6,
      height: 18,
      decoration: BoxDecoration(
        color: const Color(0xFF8B5A3C),
        borderRadius: BorderRadius.circular(3),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FeltCard(
          stitched: true,
          radius: 16,
          color: c.surfaceRaised,
          padding: const EdgeInsets.fromLTRB(16, 9, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (locked) ...[
                    SvgIcon('lock', size: 16, color: c.inkMuted),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        name,
                        maxLines: 1,
                        style: text.headline.copyWith(
                          fontSize: small ? 15 : 17,
                          color: c.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (phaseLine != null)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    phaseLine!,
                    maxLines: 1,
                    style: text.caption.copyWith(
                      color: c.feather,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (locked)
                Text(
                  unlockText,
                  style: text.caption.copyWith(color: c.inkMuted),
                ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [post, const SizedBox(width: 40), post],
        ),
      ],
    );
  }
}

/// The current level's node breathes gently (still in reduce motion).
class _Pulse extends StatefulWidget {
  const _Pulse({required this.child, required this.reduceMotion});
  final Widget child;
  final bool reduceMotion;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_Pulse old) {
    super.didUpdateWidget(old);
    if (widget.reduceMotion) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween(
      begin: 1.0,
      end: 1.06,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.icon,
    required this.iconTint,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.locked = false,
    this.vertical = false,
  });

  final String icon;
  final Color iconTint;
  final String title;
  final String? subtitle;
  final bool locked;

  /// Icon above the title (narrow cards); otherwise icon left of the text.
  final bool vertical;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final iconBox = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: locked ? c.surfaceSunken : iconTint.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      alignment: Alignment.center,
      child: SvgIcon(icon, size: 24, color: locked ? c.inkFaint : iconTint),
    );
    Widget words(bool stacked) => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            maxLines: 1,
            style: text.headline.copyWith(
              fontSize: 15,
              color: locked ? c.inkMuted : c.ink,
            ),
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: stacked ? TextAlign.center : TextAlign.start,
            style: text.caption.copyWith(color: c.inkMuted, height: 1.2),
          ),
      ],
    );
    return Semantics(
      button: true,
      label: [title, ?subtitle].join(', '),
      child: GestureDetector(
        onTap: onTap,
        child: FeltCard(
          color: locked ? c.surfaceRaised : c.surface,
          stitched: locked,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          // Icon left of the text when there's room (as in 03-home), stacked otherwise.
          child: LayoutBuilder(
            builder: (context, box) {
              final stacked = vertical || box.maxWidth < 132;
              return stacked
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        iconBox,
                        const SizedBox(height: 6),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: box.maxWidth,
                              child: words(true),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        iconBox,
                        const SizedBox(width: 8),
                        Expanded(child: words(false)),
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }
}

/// The "Welcome to" biome banner: pops in, holds, fades (crossfade in reduce motion).
class _TravelBanner extends StatefulWidget {
  const _TravelBanner({required this.text, required this.reduceMotion});
  final String text;
  final bool reduceMotion;

  @override
  State<_TravelBanner> createState() => _TravelBannerState();
}

class _TravelBannerState extends State<_TravelBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value * 2400;
        final opacity = t < 300 ? t / 300 : (t > 2000 ? (2400 - t) / 400 : 1.0);
        final scale = widget.reduceMotion
            ? 1.0
            : (t < 420 ? 0.8 + 0.28 * math.sin(t / 420 * math.pi / 2) : 1.0);
        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: Center(
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 14),
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: Elevations.e2.shadows(c.primaryEdge, c.shadow),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.text,
              maxLines: 1,
              style: text.title.copyWith(color: c.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
