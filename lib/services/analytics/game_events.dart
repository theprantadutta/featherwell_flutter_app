import 'analytics_service.dart';

/// Typed gameplay and retention events (docs/analytics.md lists every param).
extension GameEvents on AnalyticsService {
  Future<void> levelStart({
    required int level,
    required String biome,
    required int attempt,
    required bool twigs,
    required bool sleepers,
    required bool eggs,
    bool daily = false,
  }) =>
      log('level_start', {
        'level': level,
        'biome': biome,
        'attempt': attempt,
        'twigs': twigs,
        'sleepers': sleepers,
        'eggs': eggs,
        'daily': daily,
      });

  Future<void> firstMove({required int level, required double seconds}) =>
      log('first_move', {'level': level, 'seconds_to_first_move': _round(seconds)});

  Future<void> levelComplete({
    required int level,
    required int moves,
    required int minMoves,
    required int stars,
    required double seconds,
    required int undos,
    required int hints,
    required bool extraBranch,
    required int attempt,
    bool daily = false,
  }) =>
      log('level_complete', {
        'level': level,
        'moves': moves,
        'min_moves': minMoves,
        'stars': stars,
        'seconds': _round(seconds),
        'undos': undos,
        'hints': hints,
        'extra_branch': extraBranch,
        'attempt': attempt,
        'daily': daily,
      });

  Future<void> levelRestart({required int level, required int moves}) =>
      log('level_restart', {'level': level, 'moves': moves});

  /// Left mid-level: [reason] is background or exit.
  Future<void> levelAbandon({
    required int level,
    required int moves,
    required double seconds,
    required String reason,
  }) =>
      log('level_abandon', {
        'level': level,
        'moves': moves,
        'seconds': _round(seconds),
        'reason': reason,
      });

  Future<void> levelOpenNoMove({required int level, required double seconds}) =>
      log('level_open_no_move', {'level': level, 'seconds': _round(seconds)});

  /// [source]: free (levels 1–15), allowance, house or ad.
  Future<void> hintUsed({required int level, required String source}) =>
      log('hint_used', {'level': level, 'source': source});

  /// [kind]: hard (no moves) or soft (unsolvable from here).
  Future<void> stuckShown({required int level, required String kind}) =>
      log('stuck_shown', {'level': level, 'kind': kind});

  Future<void> extraBranchOffered({required int level}) =>
      log('extra_branch_offered', {'level': level});

  Future<void> extraBranchUsed({required int level}) =>
      log('extra_branch_used', {'level': level});

  Future<void> rewindUsed({required int level, required int movesUndone}) =>
      log('rewind_used', {'level': level, 'moves_undone': movesUndone});

  Future<void> dailyStart({required String puzzleId}) =>
      log('daily_start', {'puzzle_id': puzzleId});

  Future<void> dailyComplete({
    required String puzzleId,
    required int moves,
    required double seconds,
    required int streak,
  }) =>
      log('daily_complete', {
        'puzzle_id': puzzleId,
        'moves': moves,
        'seconds': _round(seconds),
        'streak': streak,
      });

  Future<void> birdDiscovered({required String species}) =>
      log('bird_discovered', {'species': species});

  Future<void> feathersEarned({required int amount, required String source}) =>
      log('feathers_earned', {'amount': amount, 'source': source});

  Future<void> feathersSpent({required int amount, required String item}) =>
      log('feathers_spent', {'amount': amount, 'item': item});

  Future<void> cosmeticBought({required String item, required int price}) =>
      log('cosmetic_bought', {'item': item, 'price': price});

  Future<void> cosmeticEquipped({required String item, required String species}) =>
      log('cosmetic_equipped', {'item': item, 'species': species});

  Future<void> giftClaimed({required String gift, required int feathers}) =>
      log('gift_claimed', {'gift': gift, 'feathers': feathers});

  /// First clear of a phase's last level.
  Future<void> phaseComplete({required String phase, required int level}) =>
      log('phase_complete', {'phase': phase, 'level': level});

  Future<void> phaseChestClaimed({required String phase, required int feathers, String? item}) =>
      log('phase_chest_claimed', {'phase': phase, 'feathers': feathers, 'item': item ?? 'none'});

  Future<void> settingsChanged({required String setting, required Object value}) =>
      log('settings_changed', {'setting': setting, 'value': value.toString()});

  Future<void> shareBirdCard({required String species}) =>
      log('share_bird_card', {'species': species});

  Future<void> shareApp() => log('share_app');

  /// [goals]: the goals on the level-complete card, comma-separated.
  Future<void> nextUpShown({required String goals}) => log('next_up_shown', {'goals': goals});

  Future<void> nextUpTapped({required String goal}) => log('next_up_tapped', {'goal': goal});

  Future<void> deleteData() => log('delete_data');

  Future<void> contactUs() => log('contact_us');

  /// Levels completed on the install day; sent once, on a later day.
  Future<void> day0Levels({required int levels}) => log('day0_levels', {'levels': levels});

  /// The soft ask's result: [outcome] is granted, denied or later.
  Future<void> notificationPermission({required String outcome, required String source}) =>
      log('notification_permission', {'outcome': outcome, 'source': source});

  /// A tapped reminder; [kind] is local until push arrives with the backend.
  Future<void> pushOpened({required String type, String kind = 'local'}) =>
      log('push_opened', {'type': type, 'kind': kind});

  /// Play's in-app update: [stage] offered/accepted/snoozed/urgent/flexible_fallback/
  /// immediate_result/auto_completed/required (not `app_update`: Firebase reserves it).
  Future<void> playUpdate({required String stage, String? result}) =>
      log('play_update', {'stage': stage, 'result': ?result});
}

double _round(double seconds) => (seconds * 10).roundToDouble() / 10;
