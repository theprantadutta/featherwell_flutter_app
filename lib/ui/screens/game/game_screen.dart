import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/model/level.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../services/audio/audio_service.dart';
import '../../../state/autopilot.dart';
import '../../../state/debug_levels.dart';
import '../../../state/game/game_session.dart';
import '../../../state/game/hints.dart';
import '../../../state/level_catalog.dart';
import '../../../state/progress.dart';
import '../../../state/rules/stars.dart';
import '../../../state/services.dart';
import '../../../state/settings.dart';
import '../../asset_providers.dart';
import '../../board/ambient_particles.dart';
import '../../board/board_layout.dart';
import '../../board/board_painter.dart';
import '../../board/board_scene.dart';
import '../../board/scene_art.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../felt/instrument_tray.dart';
import '../../felt/joins_the_song_banner.dart';
import '../../felt/pills.dart';
import '../../motion/motion_spec.dart';
import '../../motion/ui_clip.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import 'frame_stats.dart';
import 'level_complete_sheet.dart';
import 'pause_sheet.dart';

/// Space reserved above and below the tree (public for tests).
const gameHudHeight = 76.0;
const gameBottomHeight = 92.0;

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, this.daily = false});

  /// Plays today's Daily Song instead of the campaign level.
  final bool daily;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin
    implements BoardSceneListener {
  LevelDef? _levelOrNull;
  LevelDef get _level => _levelOrNull!;
  LevelCatalog? _catalog;
  late GameSession _session = GameSession(_level);
  BoardScene? _scene;
  AmbientParticles? _ambient;
  late final Ticker _ticker = createTicker(_onTick);
  final _stats = FrameStats();
  bool _showStats = false;

  BoardImages? _images;
  Object? _imagesKey;
  bool _buildingImages = false;

  final Set<Species> _lit = {};
  final List<(Species, int)> _banners = [];
  int _bannerSerial = 0;
  bool _completing = false;
  bool _hintBusy = false;
  bool _musicStarted = false;
  StreamSubscription<int>? _beats;
  Timer? _fallbackBeats;

  AudioService? _audio;

  @override
  void initState() {
    super.initState();
    _ticker.start();
    if (kAutopilot) _autopilotLoop();
  }

  Future<void> _autopilotLoop() async {
    const step = Duration(milliseconds: kAutopilotStepMs);
    while (mounted) {
      await Future<void>.delayed(step);
      final scene = _scene;
      if (!mounted || scene == null || _completing || !scene.isIdle) continue;
      if (_session.isComplete) continue;
      final hint = await findHint(_session.board);
      if (!mounted || hint is! HintResolved) continue;
      _tapBranch(hint.move.from);
      await Future<void>.delayed(step);
      if (mounted) _tapBranch(hint.move.to);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _beats?.cancel();
    _fallbackBeats?.cancel();
    _stats.dispose();
    _images?.dispose();
    _scene?.dispose();
    unawaited(_audio?.music.stop());
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final now = elapsed.inMicroseconds / 1000;
    final scene = _scene;
    if (scene == null) return;
    _ambient?.tick(now, sleeperHeads: scene.sleeperHeads);
    scene.tick(now);
  }

  bool get _reduceMotion =>
      ref.read(settingsProvider).reduceMotion ||
      MediaQuery.of(context).disableAnimations;

  void _startMusic(AudioService? audio, MotionSpec spec) {
    if (_musicStarted) return;
    _musicStarted = true;
    _audio = audio;
    if (audio == null) {
      _fallbackBeats = Timer.periodic(const Duration(milliseconds: 600), (t) {
        _scene?.onBeat(barStart: t.tick % 4 == 0);
      });
      return;
    }
    unawaited(audio.music.start(_level.biome.name).then((_) {
      final bpm = audio.music.manifest?.bpm ?? 100;
      _scene?.beatMs = 60000 / bpm;
    }));
    _beats = audio.clock.onBeat.listen((_) {
      _scene?.onBeat(barStart: audio.clock.beatInBar == 0);
    });
  }

  // Board scene events.

  @override
  void onBirdsLifted(Species species) {
    ref.read(hapticsProvider).select();
    _chirp(species);
  }

  @override
  void onBirdLanded(Species species, {required bool first}) {
    if (!first) return;
    ref.read(hapticsProvider).land();
    _chirp(species);
  }

  @override
  void onInvalid() {
    ref.read(hapticsProvider).invalid();
    _audio?.sfx.play('invalid');
  }

  @override
  void onFlockTakeoff(Species species, int branch) {
    ref.read(hapticsProvider).flock();
    _audio?.sfx.play('flyoff_whoosh');
    _audio?.music.join(species.name);
    Future<void>.delayed(const Duration(milliseconds: 240), () {
      if (!mounted) return;
      setState(() => _banners.add((species, _bannerSerial++)));
    });
    Future<void>.delayed(const Duration(milliseconds: 340), () {
      if (mounted) setState(() => _lit.add(species));
    });
  }

  @override
  void onHatch(Species species) {
    ref.read(hapticsProvider).land();
    _audio?.sfx.play('egg_crack');
    _audio?.sfx.play('hatch_peep');
  }

  @override
  void onWake() => _audio?.sfx.play('wake_stretch');

  @override
  void onFlockGone(Species species) {
    if (_session.isComplete && !_completing) _complete();
  }

  void _chirp(Species species) {
    final audio = _audio;
    final scale = audio?.music.manifest?.scale;
    if (audio != null && scale != null) audio.sfx.chirp(species.name, scale);
  }

  // Input.

  void _onTapDown(TapDownDetails details) {
    if (kAutopilot) return;
    final scene = _scene;
    if (scene == null) return;
    _tapBranch(scene.layout.branchAt(details.localPosition));
  }

  /// The single entry point for branch taps (real taps and the autopilot).
  void _tapBranch(int? branch) {
    final scene = _scene;
    if (scene == null || _completing) return;
    if (branch == null) {
      final selected = _session.selected;
      if (selected != null) {
        _session.cancelSelection();
        scene.deselect(selected);
      }
      return;
    }
    switch (_session.tap(branch)) {
      case Selected(:final branch, :final count):
        scene.select(branch, count, ghosts: _session.ghostTargets(branch));
      case Deselected(:final branch):
        scene.deselect(branch);
      case Rejected(:final from, :final to):
        scene.reject(from, to);
      case Moved(:final from, :final to, :final count, :final completed,
          :final woke, :final hatched):
        scene.move(from, to, count,
            completed: completed, woke: woke, hatched: hatched);
        if (_session.isStuck) _showStuck();
      case Ignored():
        break;
    }
  }

  void _undo() {
    if (!_session.undo()) return;
    _scene?.resync(_session.board);
    _resyncSong();
    setState(() {});
  }

  void _resyncSong() {
    _lit
      ..clear()
      ..addAll(_session.songOrder);
    final music = _audio?.music;
    if (music == null) return;
    music.resetStems();
    for (final s in _session.songOrder) {
      music.join(s.name);
    }
  }

  void _restart() {
    _session = GameSession(_level);
    _scene?.resync(_session.board);
    _completing = false;
    _resyncSong();
    setState(() {});
  }

  /// A new level has a new tree, so the scene is rebuilt against its layout.
  void _loadLevel(LevelDef level) {
    final biomeChanged = level.biome != _levelOrNull?.biome;
    _levelOrNull = level;
    final audio = _audio;
    if (biomeChanged && audio != null) {
      unawaited(audio.music.start(level.biome.name).then((_) {
        final bpm = audio.music.manifest?.bpm;
        if (bpm != null) _scene?.beatMs = 60000 / bpm;
      }));
    }
    _session = GameSession(level);
    _scene?.dispose();
    _scene = null;
    _completing = false;
    _resyncSong();
    setState(() {});
  }

  Future<void> _hint() async {
    if (_hintBusy || _completing) return;
    _hintBusy = true;
    final outcome = await findHint(_session.board);
    _hintBusy = false;
    if (!mounted) return;
    if (outcome is HintResolved) {
      if (_level.id > 15) _session.recordHint();
      _scene
        ?..hintFrom = outcome.move.from
        ..hintTo = outcome.move.to
        ..ghostBranches = {outcome.move.to};
      setState(() {});
    }
  }

  Future<void> _showStuck() async {
    final l10n = AppLocalizations.of(context);
    await showFeltModal<void>(
      context,
      reduceMotion: _reduceMotion,
      builder: (context) => FeltModalSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.noMovesLeft, style: FeltTextStyles.of(context).title),
            const SizedBox(height: 6),
            Text(l10n.stuckBody, style: FeltTextStyles.of(context).body),
            const SizedBox(height: 16),
            FeltButton(
              label: l10n.undoLastMove,
              expand: true,
              onPressed: () {
                Navigator.of(context).pop();
                _undo();
              },
            ),
            const SizedBox(height: 10),
            FeltButton(
              label: l10n.restartLevel,
              variant: FeltButtonVariant.quiet,
              expand: true,
              onPressed: () {
                Navigator.of(context).pop();
                _restart();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _complete() async {
    _completing = true;
    final audio = _audio;
    audio?.music.playFullArrangement();
    audio?.music.playSting();
    final stars = _session.stars;
    ref
        .read(progressProvider.notifier)
        .complete(_level.id, stars, nextId: _catalog!.next(_level.id));
    final spec = ref.read(motionSpecProvider).value!;
    final choice = await showFeltModal<String>(
      context,
      reduceMotion: _reduceMotion,
      builder: (sheetContext) => LevelCompleteSheet(
        spec: spec,
        levelNumber: _level.id,
        stars: stars,
        moves: _session.moves,
        threeStarMoves:
            threeStarMoves(minMoves: _level.minMoves, levelId: _level.id),
        reduceMotion: _reduceMotion,
        onStarThree: () => ref.read(hapticsProvider).levelComplete(),
        autoNextAfter: kAutopilot && kAutopilotChain
            ? const Duration(milliseconds: 3200)
            : null,
        onNext: () => Navigator.of(sheetContext).pop('next'),
        onReplay: () => Navigator.of(sheetContext).pop('replay'),
      ),
    );
    // Swap the board only after the card's modal-out finishes, never under it.
    final outMs = _reduceMotion ? 160 : uiClipDurationMs(spec, 'modal-out');
    await Future<void>.delayed(Duration(milliseconds: outMs.round() + 20));
    if (!mounted) return;
    if (choice == 'next') {
      _loadLevel(_catalog!.level(ref.read(progressProvider).current));
    } else if (choice == 'replay') {
      _restart();
    }
  }

  Future<void> _pause() async {
    final result = await showFeltModal<Object>(
      context,
      reduceMotion: _reduceMotion,
      barrierDismissible: true,
      builder: (context) => PauseSheet(
        levelNumber: _level.id,
        showStats: _showStats,
      ),
    );
    if (!mounted) return;
    switch (result) {
      case PauseAction.restart:
        _restart();
      case PauseAction.toggleStats:
        setState(() => _showStats = !_showStats);
        _showStats ? _stats.start() : _stats.stop();
      case PauseAction.stressTest:
        _loadLevel(stressLevel());
      case OpenLevel(:final id):
        ref.read(progressProvider.notifier).goTo(id);
        _loadLevel(_catalog!.level(id));
      case PauseAction.resume || null:
        break;
      default:
        break;
    }
  }

  // Building.

  void _ensureImages(SceneArt art, Size size, BoardLayout layout, double dpr) {
    final key = (art, size, dpr, layout.scale);
    if (key == _imagesKey || _buildingImages) return;
    _buildingImages = true;
    final ppu = layout.scale * dpr;
    Future<void>(() async {
      final backdrop = await art.renderBackdrop(size, dpr, layout);
      final pieces = {
        for (final p in TreePiece.values) p: await art.renderPiece(p, ppu),
      };
      if (!mounted) return;
      final old = _images;
      setState(() {
        _images = BoardImages(backdrop: backdrop, pieces: pieces, dpr: dpr);
        _imagesKey = key;
      });
      old?.dispose();
    }).whenComplete(() => _buildingImages = false);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(levelCatalogProvider).value;
    if (catalog == null) {
      return Scaffold(body: ColoredBox(color: FeltColors.of(context).bg));
    }
    if (_catalog == null) {
      _catalog = catalog;
      _levelOrNull = catalog.level(ref.read(progressProvider).current);
    }
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final night = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = _reduceMotion;
    final spec = ref.watch(motionSpecProvider).value;
    final audioState = ref.watch(audioProvider);
    final art =
        ref.watch(sceneArtProvider((biome: _level.biome, night: night))).value;
    final media = MediaQuery.of(context);
    final dpr = media.devicePixelRatio;

    if (spec != null && !audioState.isLoading) {
      _startMusic(audioState.value, spec);
    }

    return Scaffold(
      body: LayoutBuilder(builder: (context, constraints) {
        final size = constraints.biggest;
        final top = media.padding.top + gameHudHeight;
        final bottom = media.padding.bottom + gameBottomHeight;
        final area = Size(size.width, size.height - top - bottom);
        final layout =
            BoardLayout.of(_session.board, area).shift(Offset(0, top));
        final painters = spec == null
            ? null
            : ref
                .watch(birdPaintersProvider((
                  pixelsPerUnit: quantizePixelsPerUnit(
                      0.4 * layout.scale * dpr * 1.35),
                  bold: settings.boldSilhouettes,
                )))
                .value;
        if (art != null) _ensureImages(art, size, layout, dpr);

        if (spec != null) {
          final ambient = _ambient ??= AmbientParticles(
            spec: spec,
            biome: _level.biome,
            night: night,
            reduceMotion: reduceMotion,
          );
          ambient
            ..reconfigure(biome: _level.biome, night: night)
            ..reduceMotion = reduceMotion;
        }
        if (spec != null && _scene == null) {
          _scene = BoardScene(
            spec: spec,
            layout: layout,
            board: _session.board,
            listener: this,
            reduceMotion: reduceMotion,
          );
          final bpm = _audio?.music.manifest?.bpm;
          if (bpm != null) _scene!.beatMs = 60000 / bpm;
        }
        final scene = _scene;
        if (scene != null) {
          if (scene.layout.scale != layout.scale ||
              scene.layout.origin != layout.origin ||
              scene.layout.branches.length != layout.branches.length) {
            scene.relayout(layout);
          }
          scene.reduceMotion = reduceMotion;
        }
        final ready = scene != null && painters != null && _images != null;
        final colors = FeltColors.of(context);

        return Stack(
          children: [
            Positioned.fill(
              child: ready
                  ? GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: _onTapDown,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: BoardPainter(
                            scene: scene,
                            images: _images!,
                            birds: painters,
                            spec: spec!,
                            danger: colors.danger,
                            ghost: colors.inkFaint,
                            ambient: _ambient,
                            pillFill: colors.surfaceRaised,
                            pillInk: colors.ink,
                            bold: settings.boldSilhouettes,
                          ),
                        ),
                      ),
                    )
                  : ColoredBox(color: colors.bg),
            ),
            Positioned(
              top: media.padding.top + 8,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  FeltIconButton(
                    icon: 'pause',
                    semanticLabel: l10n.pause,
                    onPressed: _pause,
                    onPressDown: ref.read(hapticsProvider).press,
                    reduceMotion: reduceMotion,
                  ),
                  Expanded(
                    child: Center(
                      child: LevelPill(
                        title: l10n.levelTitle(_level.id),
                        subtitle: _biomeName(l10n, _level.biome).toUpperCase(),
                      ),
                    ),
                  ),
                  FeltIconButton(
                    icon: 'restart',
                    semanticLabel: l10n.restartLevel,
                    onPressed: _restart,
                    onPressDown: ref.read(hapticsProvider).press,
                    reduceMotion: reduceMotion,
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: media.padding.bottom + 16,
              child: Row(
                children: [
                  FeltIconButton(
                    icon: 'undo',
                    semanticLabel: l10n.undo,
                    onPressed: _session.canUndo ? _undo : null,
                    onPressDown: ref.read(hapticsProvider).press,
                    reduceMotion: reduceMotion,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InstrumentTray(
                      lit: _lit,
                      reduceMotion: reduceMotion,
                      semanticLabel: l10n.levelSongSemantics(
                          _lit.length, Species.values.length),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FeltIconButton(
                    icon: 'hint',
                    semanticLabel: l10n.hint,
                    onPressed: _hint,
                    onPressDown: ref.read(hapticsProvider).press,
                    reduceMotion: reduceMotion,
                  ),
                ],
              ),
            ),
            for (final (species, serial) in _banners)
              Positioned(
                key: ValueKey(serial),
                top: top + 12,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: JoinsTheSongBanner(
                      title: l10n.flockTitle(_speciesName(l10n, species)),
                      subtitle: l10n.joinsTheSong(_instrumentName(l10n, species)),
                      chipColor: speciesPalettes[species.name]!.main,
                      chipIcon: instrumentIcons[species]!,
                      reduceMotion: reduceMotion,
                      onFinished: () => setState(() =>
                          _banners.removeWhere((b) => b.$2 == serial)),
                    ),
                  ),
                ),
              ),
            if (_showStats)
              Positioned(
                left: 8,
                top: media.padding.top + gameHudHeight + 4,
                child: FrameStatsOverlay(stats: _stats),
              ),
          ],
        );
      }),
    );
  }
}

String _biomeName(AppLocalizations l10n, Biome biome) => switch (biome) {
      Biome.meadow => l10n.biomeMeadow,
      Biome.blossom => l10n.biomeBlossom,
      Biome.autumn => l10n.biomeAutumn,
    };

String _speciesName(AppLocalizations l10n, Species s) => switch (s) {
      Species.robin => l10n.speciesRobin,
      Species.bluebird => l10n.speciesBluebird,
      Species.finch => l10n.speciesFinch,
      Species.parakeet => l10n.speciesParakeet,
      Species.cardinal => l10n.speciesCardinal,
      Species.owl => l10n.speciesOwl,
    };

String _instrumentName(AppLocalizations l10n, Species s) => switch (s) {
      Species.robin => l10n.instrumentFlute,
      Species.bluebird => l10n.instrumentHarp,
      Species.finch => l10n.instrumentGlockenspiel,
      Species.parakeet => l10n.instrumentMarimba,
      Species.cardinal => l10n.instrumentStrings,
      Species.owl => l10n.instrumentClarinet,
    };

