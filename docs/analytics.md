# Analytics and crash reporting

Firebase Analytics (`FirebaseAnalyticsService`) and Crashlytics (`CrashReporting`), wired in `lib/main.dart`. Everything goes through `analyticsProvider` (`AnalyticsService.log`), so widget tests use `NoAnalytics` or `RecordingAnalytics`. Autopilot builds send nothing.

- Names are checked by `EventNames.problem`: letters, digits and `_`, at most 40 characters, no `firebase_`/`google_`/`ga_` prefix, never a Firebase reserved event name (`app_update`, `error`, `session_start`, `screen_view`, `ad_impression`, `notification_*`, … see `event_names.dart`). Bad names assert in debug and are dropped in release.
- Param values: bools are sent as 1/0, text is cut to 100 characters.
- GA4 adds `ga_session_id` and `ga_session_number` to every event, so there's no session param of our own.
- Ad events (`rewarded_offer`, `level_end_ad`, `ad_load_stats`, `ad_revenue`) belong to the ad service; see `docs/monetization-plan.md`.

## Gameplay events (`lib/services/analytics/game_events.dart`)

| Event | Params | Fired |
|---|---|---|
| `level_start` | level, biome, attempt, twigs, sleepers, eggs, daily | Every level shown, and on restart (attempt counts per level per launch) |
| `first_move` | level, seconds_to_first_move | First move of an attempt |
| `level_complete` | level, moves, min_moves, stars, seconds, undos, hints, extra_branch, attempt, daily | Last flock flies off |
| `level_restart` | level, moves | Restart before finishing |
| `level_abandon` | level, moves, seconds, reason (background or exit) | App backgrounded mid-level (once per attempt), or leaving mid-level |
| `level_open_no_move` | level, seconds | Leaving a level without a move |
| `hint_used` | level, source (free, allowance, house; ad once ads land) | Hint resolved |
| `stuck_shown` | level, kind (hard, soft) | Stuck sheet shown |
| `extra_branch_offered` | level | The solver proved the extra branch helps and the sheet offers it |
| `extra_branch_used` | level | Extra branch added |
| `rewind_used` | level, moves_undone | "Rewind to your last good move" |
| `daily_start` | puzzle_id | Daily Song opened |
| `daily_complete` | puzzle_id, moves, seconds, streak | First completion of a day's song |
| `bird_discovered` | species | A species appears on a board for the first time |
| `feathers_earned` | amount, source (level, daily, gift, …) | Wallet credit |
| `feathers_spent` | amount, item | Wallet debit |
| `cosmetic_bought` | item, price | Feather purchase |
| `cosmetic_equipped` | item, species | Item put on |
| `gift_claimed` | gift, feathers | One-time gift with feathers (flags with 0 feathers aren't logged) |
| `phase_complete` | phase, level | First clear of a phase's last level (hatchling, fledgling, songbird, chorus, flockLeader, maestro) |
| `phase_chest_claimed` | phase, feathers, item | The phase chest paid out once (item is `none` when the themed outfit was already owned) |
| `settings_changed` | setting, value | Each changed setting (theme, music, sound, haptics, reduce_motion, bold_silhouettes, reminders, high_refresh_rate) |
| `share_bird_card` | species | Share button on a species page |
| `share_app` | none | Settings → Share Featherwell (link source `settings`) |
| `next_up_shown` | goals | Level complete with the "Next up" rows: comma-separated `dailyToday`, `dailyTomorrow`, `dailyUnlock`, `phaseChest`, `outfit` |
| `next_up_tapped` | goal | Today's Daily Song opened from that card |
| `contact_us` | none | Contact us opened |
| `delete_data` | none | Delete my data confirmed (sent before the erase) |
| `day0_levels` | levels | Levels completed on the install day; sent once, at the first level start on a later day |
| `play_update` | stage, result | Android in-app update (`lib/state/updates.dart`). stage: `offered` (our offer on screen), `accepted`, `snoozed`, `urgent` (priority 4+), `flexible_fallback`, `immediate_result` (result: `success` / `denied` / `failed`), `auto_completed` (result: `home`), `required` (backend minimum build). Never name it `app_update`: Firebase reserves that and drops it silently |

Screen views: `home`, `game`, `daily`, `daily_game`, `birdbook`, `species`, `wardrobe`, `settings`, `how_to_play`, `store` (from the router).

User properties: `highest_level`, `biome`, `bold_silhouettes`, `reduce_motion`, `has_remove_ads`, `experiment` (the latest `key:variant` this install plays in).

Retention is read on our dashboard (`active_day` telemetry, not Firebase).

## GA4 custom definitions (created 2026-11-28, property 565830637)

Each param needs a custom definition before it shows in reports, and it only collects from the day it's created, so create these before release.

Custom dimensions (event scope): `biome`, `reason`, `source`, `kind`, `species`, `item`, `setting`, `value`, `gift`, `puzzle_id`, `daily`, `twigs`, `sleepers`, `eggs`, `extra_branch`.

To create (phases, Dec 2026): event-scoped dimension `phase`; `level`, `feathers` and `item` already exist.

To create (in-app updates, Dec 2026): event-scoped dimensions `stage` and `result`.

To create (Next up and experiments, Dec 2026): event-scoped dimensions `goals` and `goal`; user-scoped dimension `experiment`.

The review card sends no event: the stores never say whether it showed.

Custom metrics (event scope): `level`, `attempt`, `moves`, `min_moves`, `stars`, `seconds`, `seconds_to_first_move`, `undos`, `hints`, `moves_undone`, `streak`, `amount`, `price`, `feathers`, `levels`.

Custom dimensions (user scope): `highest_level`, `biome` (named "user biome", since display names must be unique), `bold_silhouettes`, `reduce_motion`, `has_remove_ads`.

All 35 exist in GA4 (metrics use the Standard unit). A new param needs its own definition before it shows in reports.

GA4 allows 50 event-scoped custom dimensions and 50 custom metrics on a standard property, so this leaves room for the ad events.

## Crashlytics

- Collection is off in debug builds and on in profile and release.
- Flutter errors go to `recordFlutterFatalError`; uncaught async errors to `recordError(fatal: true)`.
- Custom keys: `app_version`, `current_level`, `level_set_version`.
- Handled problems worth seeing: `CrashReporting.nonFatal(error, stack, reason: ...)`.
- Android applies the `com.google.firebase.crashlytics` Gradle plugin (3.0.8). For readable Dart stack traces from obfuscated release builds, build with `--obfuscate --split-debug-info=build/symbols` and upload the symbols: `firebase crashlytics:symbols:upload --app=<android app id> build/symbols`.

## Checking on a device

```
adb shell setprop debug.firebase.analytics.app com.pranta.featherwell
adb logcat -s FA FA-SVC FirebaseCrashlytics
```

Events then show in Firebase → Analytics → DebugView within seconds. Turn it off with `adb shell setprop debug.firebase.analytics.app .none.`.
