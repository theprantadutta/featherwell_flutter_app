import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/model/level.dart';
import '../../../engine/model/phase.dart';
import '../../../engine/model/piece.dart';
import '../../../engine/model/species.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../services/audio/audio_service.dart';
import '../../../state/activity.dart';
import '../../../state/next_up.dart';
import '../../../state/review.dart';
import '../../../state/tuning.dart';
import '../../../state/analytics.dart';
import '../../../services/analytics/game_events.dart';
import '../../../state/autopilot.dart';
import '../../../state/day0.dart';
import '../../../state/game/level_telemetry.dart';
import '../../../state/debug_levels.dart';
import '../../../state/game/game_session.dart';
import '../../../data/levels/level_repository.dart';
import '../../../state/daily.dart';
import '../../../state/economy.dart';
import '../../../state/game/hints.dart';
import '../../../state/phase_rewards.dart';
import '../../../state/rules/feathers.dart';
import '../../../state/rules/hints.dart';
import '../../../state/store.dart';
import '../../../state/level_catalog.dart';
import '../../../state/progress.dart';
import '../../../state/rules/stars.dart';
import '../../../state/services.dart';
import '../../../state/settings.dart';
import '../../../data/cosmetics/catalog.dart';
import '../../asset_providers.dart';
import '../../birds/accessories.dart';
import '../../birds/bird_painter.dart';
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
import '../../felt/stitch_border.dart';
import '../../felt/svg_icon.dart';
import '../../routing/router.dart';
import '../../motion/motion_spec.dart';
import '../../motion/ui_clip.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../../../services/ads/ad_service.dart';
import '../../../state/ads.dart';
import '../../../state/purchases.dart';
import '../../ads/level_end_ad.dart';
import '../../ads/rewarded.dart';
import 'frame_stats.dart';
import 'game_ads.dart';
import 'level_complete_sheet.dart';
import 'phase_complete_sheet.dart';
import '../../common/phase_names.dart';
import '../../common/reminder_ask.dart';
import '../../../state/reminders/reminders_controller.dart';
import '../../common/locale_text.dart';
import 'pause_sheet.dart';

/// Space reserved above and below the tree (public for tests).
// Sized for the phone's larger HUD buttons (60 tall); tablets keep 52 with a little extra room.
const gameHudHeight = 84.0;
const gameBottomHeight = 100.0;

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key, this.daily = false, this.levelId});

  /// Replays a specific campaign level (from the map) instead of the current one.
  final int? levelId;

  /// Plays today's Daily Song instead of the campaign level.
  final bool daily;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with SingleTickerProviderStateMixin, GameAds<GameScreen>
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
  late final LevelTelemetry _telemetry;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _telemetry = LevelTelemetry(ref.read(analyticsProvider));
    _lifecycle = AppLifecycleListener(
      onHide: () => _levelOrNull == null
          ? null
          : _telemetry.background(moves: _session.moves),
    );
    _ticker.start();
    initGameAds();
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
    if (_levelOrNull != null) _telemetry.leave(moves: _session.moves);
    _lifecycle.dispose();
    disposeGameAds();
    _volumeSub?.cancel();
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
    unawaited(
      audio.music.start(_level.biome.name).then((_) {
        final bpm = audio.music.manifest?.bpm ?? 100;
        _scene?.beatMs = 60000 / bpm;
      }),
    );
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

  final List<(Species, int)> _arrangement = [];
  final _clock = Stopwatch();

  /// Birdbook discovery: a species counts once it appears on a board.
  void _onLevelShown() {
    _arrangement.clear();
    _clock
      ..reset()
      ..start();
    ref
        .read(birdbookProvider.notifier)
        .discover(_level.board.pieces.map((p) => p.species));
    _telemetry.start(_level, daily: widget.daily);
    if (widget.daily) {
      unawaited(
        ref
            .read(analyticsProvider)
            .dailyStart(puzzleId: dailyPuzzleId(DateTime.now())),
      );
    }
    ref.read(day0Provider).onLevelStart(DateTime.now());
    _coachBranch = null;
    _coachTimer?.cancel();
    final progress = ref.read(progressProvider);
    if (!widget.daily &&
        _level.id == 1 &&
        !progress.completed(1) &&
        !kAutopilot) {
      unawaited(_coachFirstMove());
    }
    if (!widget.daily && !kAutopilot) unawaited(_maybeIntro());
    if (_level.id == 1) {
      unawaited(_checkVolume());
    } else {
      _hideSoundChip();
    }
  }

  int? _coachBranch;
  Timer? _coachTimer;

  /// Level 1 only: shown while the media volume is 0, hidden once it's raised.
  bool _soundChip = false;
  bool _soundChipDismissed = false;
  StreamSubscription<double>? _volumeSub;

  Future<void> _checkVolume() async {
    if (_soundChipDismissed || widget.daily || _level.id != 1) return;
    final source = ref.read(volumeSourceProvider);
    final volume = await source.current();
    if (!mounted || volume == null || volume > 0) return;
    setState(() => _soundChip = true);
    _volumeSub?.cancel();
    _volumeSub = source.changes().listen((v) {
      if (v > 0) _hideSoundChip();
    });
  }

  void _hideSoundChip({bool dismissed = false}) {
    _volumeSub?.cancel();
    _volumeSub = null;
    if (dismissed) _soundChipDismissed = true;
    if (mounted && _soundChip) setState(() => _soundChip = false);
  }

  /// First run: a pulsing ring on the bird to tap, then (after 5 s of
  /// hesitation) on the branch to drop it on. Never text over the board.
  Future<void> _coachFirstMove() async {
    final hint = await findHint(_session.board);
    if (!mounted || hint is! HintResolved || _session.moves > 0) return;
    setState(() => _coachBranch = hint.move.from);
  }

  void _coachAfterTap() {
    _coachTimer?.cancel();
    if (_level.id != 1 || ref.read(progressProvider).completed(1)) return;
    if (_session.moves > 0 && _session.selected == null) {
      setState(() => _coachBranch = null);
      return;
    }
    final selected = _session.selected;
    setState(() => _coachBranch = null);
    if (selected == null) return;
    _coachTimer = Timer(const Duration(seconds: 5), () async {
      final hint = await findHint(_session.board);
      if (!mounted || hint is! HintResolved || _session.selected != selected) {
        return;
      }
      setState(() => _coachBranch = hint.move.to);
    });
  }

  /// First time a mechanic appears: a short intro card (12a-c), once ever.
  Future<void> _maybeIntro() async {
    final board = _level.board;
    final (key, title, body, icon) =
        board.branches.any((b) => b.isTwig) &&
            !board.hasSleepers &&
            !board.pieces.any((p) => p is Egg)
        ? ('intro:twigs', 'twigs', 'twigs', 'twig')
        : board.pieces.any((p) => p is Egg)
        ? ('intro:eggs', 'eggs', 'eggs', 'egg')
        : board.hasSleepers
        ? ('intro:sleepy', 'sleepy', 'sleepy', 'sleep')
        : ('', '', '', '');
    if (key.isEmpty || ref.read(giftsProvider).contains(key)) return;
    ref.read(giftsProvider.notifier).claim(key, 0);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final (t, b) = switch (title) {
      'twigs' => (l10n.introTwigsTitle, l10n.introTwigsBody),
      'eggs' => (l10n.introEggsTitle, l10n.introEggsBody),
      _ => (l10n.introSleepyTitle, l10n.introSleepyBody),
    };
    await showFeltModal<void>(
      context,
      reduceMotion: _reduceMotion,
      builder: (c) {
        final text = FeltTextStyles.of(c);
        final colors = FeltColors.of(c);
        return FeltModalSheet(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                upperFor(context, l10n.introNew),
                style: text.overline.copyWith(color: colors.inkMuted),
              ),
              const SizedBox(height: 10),
              SvgIcon(icon, size: 56, color: colors.secondary),
              const SizedBox(height: 10),
              Text(t, style: text.title, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(b, style: text.body, textAlign: TextAlign.center),
              const SizedBox(height: 18),
              FeltButton(
                label: l10n.introGotIt,
                expand: true,
                onPressed: () => Navigator.of(c).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void onFlockTakeoff(Species species, int branch) {
    _arrangement.add((species, _audio?.clock.bar ?? _arrangement.length));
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
      case Moved(
        :final from,
        :final to,
        :final count,
        :final completed,
        :final woke,
        :final hatched,
      ):
        scene.move(
          from,
          to,
          count,
          completed: completed,
          woke: woke,
          hatched: hatched,
        );
        _telemetry.move();
        _afterMove();
      case Ignored():
        break;
    }
    if (_coachBranch != null || _coachTimer != null) _coachAfterTap();
  }

  void _undo() {
    if (!_session.undo()) return;
    _telemetry.undo();
    _checkSerial++;
    _solvableAt.removeWhere((k, _) => k > _session.moves);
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
    _telemetry.restart(moves: _session.moves);
    adsOnRestart();
    _checkSerial++;
    _solvableAt.clear();
    _arrangement.clear();
    _clock
      ..reset()
      ..start();
    _session = GameSession(_level);
    _scene?.resync(_session.board);
    _completing = false;
    _resyncSong();
    setState(() {});
  }

  /// A new level has a new tree, so the scene is rebuilt against its layout.
  void _loadLevel(LevelDef level) {
    if (_levelOrNull != null) _telemetry.leave(moves: _session.moves);
    final biomeChanged = level.biome != _levelOrNull?.biome;
    _levelOrNull = level;
    adsOnLevelLoaded();
    _onLevelShown();
    final audio = _audio;
    if (biomeChanged && audio != null) {
      unawaited(
        audio.music.start(level.biome.name).then((_) {
          final bpm = audio.music.manifest?.bpm;
          if (bpm != null) _scene?.beatMs = 60000 / bpm;
        }),
      );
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
    final l10n = AppLocalizations.of(context);
    final today = dailyPuzzleId(DateTime.now());
    final allowance = ref.read(hintAllowanceProvider.notifier);
    final used = allowance.usedOn(today);
    final perDay = ref.read(tuningProvider).freeHintsPerDay;
    final onboarding = !widget.daily && _level.id <= HintRules.freeThroughLevel;
    final free =
        onboarding ||
        freeHintsLeft(usedToday: used, removeAds: ref.read(removeAdsProvider), perDay: perDay) >
            0;
    _hintBusy = true;
    final outcome = await findHint(_session.board);
    _hintBusy = false;
    if (!mounted || outcome is! HintResolved) return;
    // Past the free allowance a hint is a rewarded video; with no video the
    // no-fill rule still gives up to 3 more a day on the house.
    var source = onboarding ? 'free' : 'allowance';
    if (!free) {
      _hintBusy = true;
      final ad = await offerHintVideo(reduceMotion: _reduceMotion);
      _hintBusy = false;
      if (!mounted || ad == null || ad == RewardedOutcome.dismissedEarly) {
        return;
      }
      if (ad == RewardedOutcome.unavailable) {
        if (used >= perDay + HintRules.noFillExtraPerDay) {
          _toast(l10n.noFreeHints);
          return;
        }
        source = 'house';
        _toast(l10n.hintOnUs);
      } else {
        source = 'video';
      }
    }
    if (!onboarding && source != 'video') allowance.use(today);
    _telemetry.hint(source);
    if (!onboarding) _session.recordHint();
    _scene
      ?..hintFrom = outcome.move.from
      ..hintTo = outcome.move.to
      ..ghostBranches = {outcome.move.to};
    setState(() {});
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  /// Solvability by move count along the current line (cleared on undo).
  final Map<int, bool> _solvableAt = {};
  int _checkSerial = 0;
  bool _softSheetOpen = false;

  /// After each move: a hard stuck sheet, or a background check for boards
  /// that still have moves but can no longer be finished.
  Future<void> _afterMove() async {
    if (_session.isComplete) return;
    if (_session.isStuck) {
      await _showStuck();
      return;
    }
    final serial = ++_checkSerial;
    final atMove = _session.moves;
    final board = _session.board;
    final ok = await checkSolvable(board);
    if (!mounted || serial != _checkSerial || ok == null) return;
    _solvableAt[atMove] = ok;
    if (!ok && !_completing && !_softSheetOpen) await _showSoftStuck();
  }

  /// Undoes back to the last state the solver confirmed (or the start).
  void _rewindToLastGood() {
    final before = _session.moves;
    while (_session.canUndo && _solvableAt[_session.moves] != true) {
      _session.undo();
    }
    _solvableAt.removeWhere((k, _) => k > _session.moves);
    _telemetry.rewind(before - _session.moves);
    _scene?.resync(_session.board);
    _resyncSong();
    setState(() {});
  }

  /// Offered only if the solver proves the board is finishable with it.
  Future<bool> _extraBranchHelps() async {
    if (_session.hasHelperBranch) return false;
    final ok = await checkSolvable(
      GameSession.withHelperBranch(_session.board),
    );
    return ok == true;
  }

  /// A rewarded video; with no video available it's on the house.
  Future<void> _addExtraBranch() async {
    final ad = await watchRewarded(
      context,
      ref,
      AdPlacement.extraBranch,
      quietNoFill: true,
    );
    if (!mounted ||
        ad == RewardedOutcome.dismissedEarly ||
        _session.hasHelperBranch) {
      return;
    }
    _session.addHelperBranch();
    _telemetry.extraBranchUsed();
    _scene?.syncBranchCount(_session.board.length);
    if (ad == RewardedOutcome.unavailable) {
      _toast(AppLocalizations.of(context).hintOnUs);
    }
    setState(() {});
  }

  /// After 3 restarts: a rewarded video clears the level with 1★ and no feathers.
  Future<void> _skipLevel() async {
    if (widget.daily || _completing) return;
    if (!await watchFor(AdPlacement.skipLevel) || !mounted) return;
    ref
        .read(progressProvider.notifier)
        .complete(
          _level.id,
          1,
          nextId: _catalog!.next(_level.id),
          levelSetVersion: _catalog!.levelSetVersion,
        );
    _loadLevel(_catalog!.level(ref.read(progressProvider).current));
  }

  Future<void> _showSoftStuck() async {
    _softSheetOpen = true;
    final helps = await _extraBranchHelps();
    if (!mounted) return;
    _telemetry.stuck('soft');
    if (helps) _telemetry.extraBranchOffered();
    final l10n = AppLocalizations.of(context);
    final choice = await showFeltModal<String>(
      context,
      reduceMotion: _reduceMotion,
      barrierDismissible: true,
      builder: (c) => FeltModalSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.softStuckTitle,
              style: FeltTextStyles.of(c).title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FeltButton(
              label: l10n.rewindLastGood,
              expand: true,
              onPressed: () => Navigator.of(c).pop('rewind'),
            ),
            if (helps) ...[
              const SizedBox(height: 10),
              FeltButton(
                label: l10n.extraBranch,
                variant: FeltButtonVariant.secondary,
                icon: 'branch-plus',
                expand: true,
                onPressed: () => Navigator.of(c).pop('branch'),
              ),
            ],
            if (canSkipLevel && !widget.daily) ...[
              const SizedBox(height: 10),
              FeltButton(
                label: l10n.skipLevel,
                variant: FeltButtonVariant.secondary,
                icon: 'video',
                expand: true,
                onPressed: () => Navigator.of(c).pop('skip'),
              ),
            ],
            const SizedBox(height: 10),
            FeltButton(
              label: l10n.keepTrying,
              variant: FeltButtonVariant.quiet,
              expand: true,
              onPressed: () => Navigator.of(c).pop(),
            ),
          ],
        ),
      ),
    );
    _softSheetOpen = false;
    if (!mounted) return;
    if (choice == 'rewind') _rewindToLastGood();
    if (choice == 'branch') unawaited(_addExtraBranch());
    if (choice == 'skip') unawaited(_skipLevel());
  }

  Future<void> _showStuck() async {
    final helps = await _extraBranchHelps();
    if (!mounted) return;
    _telemetry.stuck('hard');
    if (helps) _telemetry.extraBranchOffered();
    final l10n = AppLocalizations.of(context);
    final choice = await showFeltModal<String>(
      context,
      reduceMotion: _reduceMotion,
      builder: (c) => FeltModalSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.noMovesLeft, style: FeltTextStyles.of(c).title),
            const SizedBox(height: 6),
            Text(l10n.stuckBody, style: FeltTextStyles.of(c).body),
            const SizedBox(height: 16),
            if (helps) ...[
              FeltButton(
                label: l10n.extraBranch,
                variant: FeltButtonVariant.secondary,
                icon: 'branch-plus',
                expand: true,
                onPressed: () => Navigator.of(c).pop('branch'),
              ),
              const SizedBox(height: 10),
            ],
            FeltButton(
              label: l10n.undoLastMove,
              expand: true,
              onPressed: () => Navigator.of(c).pop('undo'),
            ),
            const SizedBox(height: 10),
            FeltButton(
              label: l10n.restartLevel,
              variant: FeltButtonVariant.quiet,
              expand: true,
              onPressed: () => Navigator.of(c).pop('restart'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'branch':
        unawaited(_addExtraBranch());
      case 'undo':
        _undo();
      case 'restart':
        _restart();
    }
  }

  Future<void> _complete() async {
    _completing = true;
    final audio = _audio;
    audio?.music.playFullArrangement();
    audio?.music.playSting();
    final stars = _session.stars;
    _telemetry.complete(moves: _session.moves, stars: stars);
    if (!widget.daily) {
      ref.read(day0Provider).onLevelComplete(_level.id, DateTime.now());
    }
    unawaited(ref.read(activityProvider).levelCleared());
    var feathers = 0;
    var gift = 0;
    var bonus = 0;
    PhaseChest? chest;
    final phase = widget.daily ? null : Phase.of(_level.id);
    if (widget.daily) {
      feathers = ref
          .read(dailyProvider.notifier)
          .complete(
            DailyRecord(
              puzzleId: dailyPuzzleId(DateTime.now()),
              moves: _session.moves,
              durationMs: _clock.elapsedMilliseconds,
              arrangement: List.of(_arrangement),
              completedAt: DateTime.now(),
            ),
            DateTime.now(),
          );
      ref.read(reviewControllerProvider).noteHappyMoment();
    } else if (!kAutopilot) {
      final progress = ref.read(progressProvider);
      final firstClear = !progress.completed(_level.id);
      feathers = featherPayout(
        birds: _level.board.pieces.length,
        stars: stars,
        firstClear: firstClear,
      );
      ref
          .read(walletProvider.notifier)
          .earn(feathers, reason: 'level', source: '${_level.id}');
      // Harder levels pay a little more on the first clear; it shows on its own line.
      bonus = firstClear ? difficultyBonus(_level.difficulty) : 0;
      ref
          .read(walletProvider.notifier)
          .earn(bonus, reason: 'difficulty_bonus', source: '${_level.id}');
      feathers += bonus;
      if (firstClear && phase != null && _level.id == phase.last) {
        unawaited(ref.read(analyticsProvider).phaseComplete(phase: phase.name, level: _level.id));
        chest = ref.read(phaseRewardsProvider).claim(phase);
      }
      // A happy moment: the review card may ask on the next Home visit.
      if (firstClear && (stars == 3 || chest != null)) ref.read(reviewControllerProvider).noteHappyMoment();
      if (_level.id == FeatherRules.starterGiftLevel &&
          ref
              .read(giftsProvider.notifier)
              .claim('level5', FeatherRules.starterGift)) {
        gift = FeatherRules.starterGift;
      }
    }
    if (!widget.daily) {
      ref
          .read(progressProvider.notifier)
          .complete(
            _level.id,
            stars,
            nextId: _catalog!.next(_level.id),
            moves: _session.moves,
            levelSetVersion: _catalog!.levelSetVersion,
          );
    }
    ref.read(adActionsProvider)
      ..warmUp()
      ..preload();
    unawaited(ref.read(remindersProvider).reschedule());
    final spec = ref.read(motionSpecProvider).value!;
    final l10n = AppLocalizations.of(context);
    final basePay = feathers;
    final goals = kAutopilot
        ? const <NextGoal>[]
        : currentNextGoals(ref, DateTime.now(), chestJustOpened: chest != null);
    if (goals.isNotEmpty) {
      unawaited(ref.read(analyticsProvider).nextUpShown(goals: goals.map((g) => g.kind.name).join(',')));
    }
    final choice = await showFeltModal<String>(
      context,
      reduceMotion: _reduceMotion,
      builder: (sheetContext) => LevelCompleteSheet(
        spec: spec,
        levelNumber: _level.id,
        stars: stars,
        moves: _session.moves,
        threeStarMoves: threeStarMoves(
          minMoves: _level.minMoves,
          levelId: _level.id,
        ),
        reduceMotion: _reduceMotion,
        feathers: feathers,
        giftFeathers: gift,
        difficultyBonus: bonus,
        phaseLine: phase == null
            ? null
            : l10n.levelCompletePhase(
                phaseName(l10n, phase), placeInPhase(phase, _level.id), phase.length),
        // No ads at all (no consent, unsupported): no offer, decided before the card lays out.
        onDoubleFeathers:
            kAutopilot || basePay <= 0 || !ref.read(adActionsProvider).enabled
            ? null
            : () => _doubleFeathers(basePay),
        doubleReady: ref.read(adActionsProvider).rewardedReady,
        title: widget.daily ? l10n.dailySongComplete : null,
        goals: goals,
        onOpenDaily: () => Navigator.of(sheetContext).pop('daily'),
        onStarThree: () => ref.read(hapticsProvider).levelComplete(),
        autoNextAfter: kAutopilot && kAutopilotChain
            ? const Duration(milliseconds: 3200)
            : null,
        onNext: () => Navigator.of(sheetContext).pop('next'),
        onReplay: () => Navigator.of(sheetContext).pop('replay'),
        onHome: kAutopilot
            ? null
            : () => Navigator.of(sheetContext).pop('home'),
      ),
    );
    // Swap the board only after the card's modal-out finishes, never under it.
    final outMs = _reduceMotion ? 160 : uiClipDurationMs(spec, 'modal-out');
    await Future<void>.delayed(Duration(milliseconds: outMs.round() + 20));
    if (!mounted) return;
    // A finished phase gets its own moment, and it takes this clear's ad slot.
    final celebrated =
        chest != null &&
        await showFeltModal<void>(
          context,
          reduceMotion: _reduceMotion,
          builder: (c) => PhaseCompleteSheet(
            chest: chest!,
            reduceMotion: _reduceMotion,
            onContinue: () => Navigator.of(c).pop(),
          ),
        ).then((_) => true);
    if (!mounted) return;
    // The reminder soft ask at a good moment replaces this clear's ad slot.
    final asked =
        !kAutopilot &&
        !celebrated &&
        (choice == 'home' || choice == 'next') &&
        (kReminderAskNow || widget.daily || (stars == 3 && _level.id >= 5)) &&
        await maybeAskForReminders(
          context,
          ref,
          source: widget.daily ? 'daily_song' : 'three_stars',
          reduceMotion: _reduceMotion,
        );
    if (!mounted) return;
    if (!kAutopilot && !asked && !celebrated && (choice == 'home' || choice == 'next')) {
      await runLevelEndAd(
        context,
        ref,
        daily: widget.daily,
        levelId: _level.id,
        afterRestartOrResume: attemptInterrupted,
        reduceMotion: _reduceMotion,
      );
      if (!mounted) return;
    }
    if (choice == 'daily') {
      unawaited(ref.read(analyticsProvider).nextUpTapped(goal: NextGoalKind.dailyToday.name));
      context.go(Routes.daily);
    } else if (choice == 'home' || (choice == 'next' && widget.daily)) {
      context.go(widget.daily ? Routes.daily : Routes.home);
    } else if (choice == 'next') {
      _loadLevel(_catalog!.level(ref.read(progressProvider).current));
    } else if (choice == 'replay') {
      _restart();
    }
  }

  /// Level complete: one rewarded video pays the clear's feathers again.
  Future<bool> _doubleFeathers(int amount) async {
    final placement = widget.daily
        ? AdPlacement.dailyDouble
        : AdPlacement.doubleFeathers;
    if (!await watchFor(placement)) return false;
    ref
        .read(walletProvider.notifier)
        .earn(amount, reason: 'ad', source: placement);
    return true;
  }

  Future<void> _pause() async {
    final result = await showFeltModal<Object>(
      context,
      reduceMotion: _reduceMotion,
      barrierDismissible: true,
      builder: (c) => PauseSheet(
        subtitle: widget.daily
            ? AppLocalizations.of(c).dailySongTitle
            : AppLocalizations.of(c).pausedLevel(
                _level.id,
                _biomeName(AppLocalizations.of(c), _level.biome),
              ),
        showStats: _showStats,
        canSkip: canSkipLevel && !widget.daily,
      ),
    );
    if (!mounted) return;
    switch (result) {
      case PauseAction.skipLevel:
        unawaited(_skipLevel());
      case PauseAction.restart:
        _restart();
      case PauseAction.home:
        context.go(Routes.home);
      case PauseAction.settings:
        unawaited(context.push(Routes.settings));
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

  Widget _coachRing(BoardScene scene, bool reduceMotion) {
    final b = _coachBranch!;
    final g = scene.layout.branches[b];
    final occupied = scene.spritesOn(b).length;
    final slot = _session.selected == null
        ? g.slots[(occupied - 1).clamp(0, g.slots.length - 1)]
        : g.slots[occupied.clamp(0, g.slots.length - 1)];
    final center = scene.layout.toScreen(slot - const Offset(0, 22));
    final r = 30 * scene.layout.scale;
    return Positioned(
      left: center.dx - r,
      top: center.dy - r,
      width: r * 2,
      height: r * 2,
      child: IgnorePointer(child: _CoachRing(reduceMotion: reduceMotion)),
    );
  }

  /// Every bird of a species wears that species' outfit from the wardrobe.
  Map<Species, BirdOutfit> _outfits(
    Map<Species, BirdPainter>? painters,
    double ppu,
    bool bold,
  ) {
    if (painters == null) return const {};
    final wardrobe = ref.watch(wardrobeProvider);
    final out = <Species, BirdOutfit>{};
    for (final species in Species.values) {
      final items = [
        for (final slot in AccessorySlot.values)
          ?wardrobe.wornBy(species, slot),
      ];
      if (items.isEmpty) continue;
      final outfit = ref
          .watch(
            outfitProvider((
              species: species,
              items: outfitItemsKey(items),
              pixelsPerUnit: ppu,
              bold: bold,
              rig: painters[species]!.atlas.rig,
            )),
          )
          .value;
      if (outfit != null) out[species] = outfit;
    }
    return out;
  }

  void _ensureImages(SceneArt art, Size size, BoardLayout layout, double dpr) {
    // The trunk is baked into the backdrop, so a tree of another height or position needs a new one.
    final key = (
      art,
      size,
      dpr,
      layout.scale,
      layout.origin,
      layout.designHeight,
    );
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
      final repo = catalog.repository;
      _levelOrNull = widget.daily && repo != null
          ? repo.dailyFor(DateTime.now())
          : catalog.level(widget.levelId ?? ref.read(progressProvider).current);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onLevelShown();
      });
    }
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final night = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = _reduceMotion;
    final spec = ref.watch(motionSpecProvider).value;
    final audioState = ref.watch(audioProvider);
    final art = ref
        .watch(
          sceneArtProvider((
            biome: _level.biome,
            night: night,
            phase: scenePhase(_level.id, _level.biome),
          )),
        )
        .value;
    final media = MediaQuery.of(context);
    final dpr = media.devicePixelRatio;

    if (spec != null && !audioState.isLoading) {
      _startMusic(audioState.value, spec);
    }

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final top = media.padding.top + gameHudHeight;
          final bottom = media.padding.bottom + gameBottomHeight;
          // Phones: bigger, wider HUD buttons pushed toward the corners; tablets keep the 52 buttons.
          final phone = size.width < 600;
          final hudInset = phone ? 8.0 : 16.0;
          final hudButton = phone ? const Size(66, 60) : const Size(52, 52);
          // Undo and hint stay slimmer on phones so the instrument tray keeps full-size chips.
          final trayButton = phone ? const Size(50, 54) : hudButton;
          final trayGap = phone ? 6.0 : 10.0;
          final area = Size(size.width, size.height - top - bottom);
          // iOS can lay out a zero-size window while opening or leaving; an image can't be drawn at 0×0.
          if (area.isEmpty) return ColoredBox(color: FeltColors.of(context).bg);
          final layout = BoardLayout.of(
            _session.board,
            area,
          ).shift(Offset(0, top));
          final birdPpu = quantizePixelsPerUnit(
            0.4 * layout.scale * dpr * 1.35,
          );
          final painters = spec == null
              ? null
              : ref
                    .watch(
                      birdPaintersProvider((
                        pixelsPerUnit: birdPpu,
                        bold: settings.boldSilhouettes,
                      )),
                    )
                    .value;
          if (art != null) _ensureImages(art, size, layout, dpr);
          final outfits = _outfits(painters, birdPpu, settings.boldSilhouettes);

          if (spec != null) {
            final phase = scenePhase(_level.id, _level.biome);
            final ambient = _ambient ??= AmbientParticles(
              spec: spec,
              biome: _level.biome,
              night: night,
              phase: phase,
              reduceMotion: reduceMotion,
            );
            ambient
              ..reconfigure(biome: _level.biome, night: night, phase: phase)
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
                              outfits: outfits,
                            ),
                          ),
                        ),
                      )
                    : ColoredBox(color: colors.bg),
              ),
              Positioned(
                top: media.padding.top + 8,
                left: hudInset,
                right: hudInset,
                child: Row(
                  children: [
                    FeltIconButton(
                      icon: 'pause',
                      semanticLabel: l10n.pause,
                      onPressed: _pause,
                      onPressDown: ref.read(hapticsProvider).press,
                      reduceMotion: reduceMotion,
                      width: hudButton.width,
                      height: hudButton.height,
                    ),
                    Expanded(
                      child: Center(
                        child: LevelPill(
                          title: widget.daily
                              ? l10n.dailySongTitle
                              : l10n.levelTitle(_level.id),
                          subtitle: upperFor(context, _hudSubtitle(l10n)),
                        ),
                      ),
                    ),
                    FeltIconButton(
                      icon: 'restart',
                      semanticLabel: l10n.restartLevel,
                      onPressed: _restart,
                      onPressDown: ref.read(hapticsProvider).press,
                      reduceMotion: reduceMotion,
                      width: hudButton.width,
                      height: hudButton.height,
                    ),
                  ],
                ),
              ),
              // Tray keeps a phone-like width on tablets instead of stretching.
              Positioned(
                left: math.max(phone ? 6.0 : hudInset, (size.width - 680) / 2),
                right: math.max(phone ? 6.0 : hudInset, (size.width - 680) / 2),
                bottom: media.padding.bottom + 16,
                child: Row(
                  children: [
                    FeltIconButton(
                      icon: 'undo',
                      semanticLabel: l10n.undo,
                      onPressed: _session.canUndo ? _undo : null,
                      onPressDown: ref.read(hapticsProvider).press,
                      reduceMotion: reduceMotion,
                      width: trayButton.width,
                      height: trayButton.height,
                    ),
                    SizedBox(width: trayGap),
                    Expanded(
                      child: InstrumentTray(
                        lit: _lit,
                        reduceMotion: reduceMotion,
                        semanticLabel: l10n.levelSongSemantics(
                          _lit.length,
                          Species.values.length,
                        ),
                      ),
                    ),
                    SizedBox(width: trayGap),
                    FeltIconButton(
                      icon: 'hint',
                      semanticLabel: l10n.hint,
                      onPressed: _hint,
                      onPressDown: ref.read(hapticsProvider).press,
                      reduceMotion: reduceMotion,
                      width: trayButton.width,
                      height: trayButton.height,
                    ),
                  ],
                ),
              ),
              // One banner at a time; the rest wait, and a waiting one makes the current banner hurry.
              for (final (species, serial) in _banners.take(1))
                Positioned(
                  key: ValueKey(serial),
                  top: top + 12,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Center(
                      child: JoinsTheSongBanner(
                        title: l10n.flockTitle(_speciesName(l10n, species)),
                        subtitle: l10n.joinsTheSong(
                          _instrumentName(l10n, species),
                        ),
                        chipColor: speciesPalettes[species.name]!.main,
                        chipIcon: instrumentIcons[species]!,
                        reduceMotion: reduceMotion,
                        hurry: _banners.length > 1,
                        onFinished: () => setState(
                          () => _banners.removeWhere((b) => b.$2 == serial),
                        ),
                      ),
                    ),
                  ),
                ),
              if (_coachBranch != null && scene != null)
                _coachRing(scene, reduceMotion),
              if (_soundChip)
                Positioned(
                  top: media.padding.top + gameHudHeight + 4,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _SoundChip(
                      label: l10n.bestWithSound,
                      dismissLabel: l10n.soundChipDismiss,
                      onDismiss: () => _hideSoundChip(dismissed: true),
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
        },
      ),
    );
  }
}

/// Campaign levels show their phase and place in it; showcase boards keep the biome.
extension on _GameScreenState {
  String _hudSubtitle(AppLocalizations l10n) {
    final phase = Phase.of(_level.id);
    if (phase == null) return _biomeName(l10n, _level.biome);
    return l10n.hudPhase(phaseName(l10n, phase), placeInPhase(phase, _level.id), phase.length);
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

/// A soft pulsing stitched ring that shows the first tap (no text).
class _CoachRing extends StatefulWidget {
  const _CoachRing({required this.reduceMotion});
  final bool reduceMotion;

  @override
  State<_CoachRing> createState() => _CoachRingState();
}

class _CoachRingState extends State<_CoachRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reduceMotion) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = FeltColors.of(context).secondary;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_c.value);
        return CustomPaint(
          painter: _RingPainter(
            color: color,
            scale: widget.reduceMotion ? 1 : 0.75 + 0.25 * t,
            opacity: widget.reduceMotion ? 1 : 1 - 0.6 * t,
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.color,
    required this.scale,
    required this.opacity,
  });
  final Color color;
  final double scale;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 * scale;
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      r,
      Paint()..color = color.withValues(alpha: 0.18 * opacity),
    );
    canvas.drawPath(
      dashPath(
        Path()..addOval(Rect.fromCircle(center: c, radius: r - 2)),
        dash: 6,
        gap: 5,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3
        ..color = color.withValues(alpha: opacity),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.scale != scale || old.opacity != opacity || old.color != color;
}

/// "Best with sound": a small felt pill with a close button.
class _SoundChip extends StatelessWidget {
  const _SoundChip({
    required this.label,
    required this.dismissLabel,
    required this.onDismiss,
  });

  final String label;
  final String dismissLabel;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return Semantics(
      liveRegion: true,
      label: label,
      child: Container(
        padding: const EdgeInsets.only(left: 14),
        decoration: BoxDecoration(
          color: c.surfaceRaised,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(color: c.surfaceEdge, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon('sound', size: 20, color: c.secondary),
            const SizedBox(width: 8),
            Text(label, style: text.label.copyWith(color: c.ink)),
            IconButton(
              tooltip: dismissLabel,
              onPressed: onDismiss,
              icon: SvgIcon('close', size: 18, color: c.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}
