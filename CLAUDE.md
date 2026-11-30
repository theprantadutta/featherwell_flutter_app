# Featherwell: Bird Sort Puzzle (Flutter app)

Relaxing bird sort puzzle; the song builds as flocks complete. Android + iOS from day one. Plan: `docs/architecture.md`. Backend: `../featherwell-dotnet-api` (separate repo). Design package (source of truth for visuals and motion, not committed): `../featherwell-felt-design-package/featherwell/`; the motion spec wins over mockups.

## Non-negotiables
- Fully playable offline; no network call ever blocks gameplay. Backend is optional enrichment.
- No paid tools/runtimes. Birds are SVG parts animated in code with transforms only.
- Every level provably solvable; minimum moves proven by the solver.
- US English everywhere (code, identifiers, copy, docs). Check: `dart run tool/check_us_english.dart`.
- Under 40 MB per ABI.
- Latest stable version of every package; re-check when adding.
- Riverpod manual providers only. build_runner is allowed only for Drift.
- Layering (`dart run tool/check_layers.dart`): `engine/` imports only dart:core/dart:math; `ui/` may import `engine/model/` only.
- Fully on `material_ui` (Flutter 3.50): import `package:material_ui/material_ui.dart` (and `cupertino_ui`), never `package:flutter/material.dart`; use material_ui's `GlobalMaterialLocalizations.delegates` (no flutter_localizations); wrap with `MaterialUiCompatibilityBridge` only if a dependency still uses the legacy import.
- i18n: every user-facing string lives in `lib/l10n/app_en.arb` (gen-l10n, output `lib/l10n/generated/`, committed). English only for now; add a locale = add `app_<code>.arb` + the code in iOS `CFBundleLocalizations`. Use `appLocalizationsDelegates` from `main.dart` (never gen-l10n's own list). Format dates and numbers with `intl`, never by hand.
- go_router: every GoRoute needs an explicit `pageBuilder`, plus an `errorPageBuilder` (it can't detect material_ui's MaterialApp and silently drops transitions). Widget tests register `appLocalizationsDelegates`.
- Comments: one line where needed, no comment blocks.
- Write all code fresh for Featherwell; never copy another app's code into this repo.

## Git
- Own repo, branch `master`, commit regularly in meaningful units.
- No Co-Authored-By or similar trailers; never mention Claude, Anthropic or model names in commit messages.
- Gitignored: `.env`, Firebase config (`firebase.json`, `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`), signing keys.
- `.env` is a bundled asset: public values only. Android keeps it via `ignoreAssetsPattern` in `android/app/build.gradle.kts`.

## Game rules (decided)
- Tap a branch: the matching run at its tip lifts; tap a target: it moves if the target is empty or its tip matches, limited by space. One move per tap pair.
- Capacity 4; thin twigs 2 or 3. Four of a species sing and fly away. Clear every bird to win. Undo free and unlimited; restart always; no fail state.
- v1: max 8 branches, one flock per species (1 species = 1 flock = 1 instrument). Engine supports up to 12 via level data.
- Sleepy birds (code: `sleeping`): wake when a flock completes on the branch directly above or below on the same side. Fixed rule, never per level; neighbor lists stored in level data, always derived and validated. A sleeper can block birds beneath it.
- Eggs: tinted with their species; hatch the instant they're exposed at the tip; never at a tip at level start; a chick is a normal bird.
- Stars: 3★ ≤ min + 20% (≥ +2), 2★ ≤ +60%, else 1★; levels 1–15 use min + 50% for 3★. Any hint or extra branch caps at 2★. Undos never count. Move target shown only on level complete.
- Hints: 3 free/day (5 with Remove Ads); free in levels 1–15; ad no-fill gives up to 3 extra free/day; reward only when the hint resolves; never costs feathers.
- Extra branch: stuck screen only, once per attempt, only if the solver proves it helps; a helper twig in a reserved 9th spot; removed on restart. Soft-stuck detection offers "Rewind to your last good move".
- Feathers: 1 per bird (4 per flock, flying from the burst into the counter), +10 for 3★ on first clear; replays half, no bonus; daily 40; 7-day streak 100 + cosmetic; 100 gift at level 5. Double feathers = rewarded ad once per clear. Cosmetic-only.
- Biomes: Sunny Meadow 1–30 (twigs from 16), Blossom Grove 31–80 (sleepers from 31), Autumn Woods 81–150 (eggs from 81). Light theme = day, dark = night.
- Daily Song: device local date = puzzle ID; rotates biome songs; the collected melody is the player's arrangement (completion order + join bars), replayed as a ~20 s music box.
- First run: straight into level 1 (first flock in 1–2 moves), one coach hand, no prompts. Push permission after level 5 or the first daily; ATT just before the first possible ad.

## Brand and colors
- Brand kit: launcher icons, native + Flutter hand-off splash, notification icon `ic_stat_featherwell`, logo, store art in `docs/store/`.
- Light mode is pale sky `#EAF4FF` with white cards and navy ink `#1B2A4A` (owner chose it over the kit's cream). The same sky is the splash background; dark stays navy. The app icon (launcher, adaptive, iOS, web, store 512/1024) is the felt bluebird, centered, on deep navy with a soft blue glow and a stitched edge (owner's pick; the pale sky looked washed out among other icons): `python tool/make_icons.py`, then `dart run flutter_launcher_icons`. `tokens.dart`'s light palette overrides the design package: after `tool/import_design.dart`, re-apply it.
- Regenerating icons: `dart run flutter_launcher_icons`, then revert its edits to `ios/Runner.xcodeproj/project.pbxproj` and `ios/Runner/Info.plist` (it breaks a build setting and reformats the plist).
- Native splash is hand-authored; never run `flutter_native_splash:create` (the package stays only for `preserve`/`remove`). Sources: `assets/brand/splash_scene_{light,dark}.svg` (360×720 dp scene: clouds, sun or moon and stars, felt branch) plus `mark.svg` and the wordmarks, placed by `lib/ui/splash/splash_layout.dart`. Render every native asset after a change: `flutter test test/tool/render_splash_test.dart --dart-define=RENDER_SPLASH=true` (add `--dart-define=SPLASH_MOCKS=<dir>` for phone/iPad previews).
  - Android ≤11: `drawable/launch_background.xml` = gradient (`values[-night]/splash_colors.xml`) + centered `splash_scene.png` (`drawable[-night]-*dpi`, tablets `drawable-sw600dp-*` at 1.5×).
  - Android 12+: `values[-night]-v31/styles.xml`, flat `splash_android12` color, `splash_icon` (bird in a 240 dp canvas) on a `splash_halo` circle, `splash_branding` wordmark.
  - iOS: `LaunchScreen.storyboard` = `LaunchBackground` gradient stretched full-bleed + `LaunchScene` centered at natural size (iPad idiom 1.5×), light/dark via asset-catalog appearances.
  - `FeatherwellSplash` draws the same layers at the same positions, so its first frame matches the native one; on Android 12+ (SDK from the `featherwell/platform` channel in `MainActivity`) it starts as the system splash and crossfades into the scene.

## Audience and legal
- General audience: full Firebase Analytics, Crashlytics and AdMob (personalized ads with Google UMP consent; ATT on iOS). Not directed at children under 13; never add kids-mode restrictions.
- Legal pages: https://legal.pranta.dev/featherwell/privacy, /terms, /refund (source: `G:\Personal\MyProjects\privacy-project`, Projects/featherwell). The site doesn't auto-deploy; the owner redeploys it. Contact: prantadutta1997@gmail.com.
- Data deletion: Settings → Delete my data (local erase + `DELETE /api/v1/users/me` once the backend exists), a Google Form on the Play listing, or email.

## Monetization
- Two formats only (owner, until there are users): rewarded and rewarded interstitial. No banners, plain interstitials, app open or mediation adapters; the other unit ids sit unused in `lib/services/ads/ad_config.dart`. Release builds use Featherwell's units, debug/profile Google's test units.
- Rewarded (player-chosen, `AdPlacement`): hint past the free allowance, extra branch, double feathers, free feathers on Home (+20, 30 min), outfit trial (2 videos → 24 h), Daily Song streak saver, skip a level after 3 restarts. No fill: the hint (up to 3/day) and extra branch stay on the house.
- Rewarded interstitial after a level or Daily Song, behind our own 5 s intro card (+10 feathers): from level 10, every 2nd completion, 90 s apart, never after a restart or a trip to the background, never in the first session's first 5 levels. Remove Ads turns off only this.
- Tap guards: level-complete buttons 900 ms, intro card 500 ms, 0.7 s curtain before the video. UMP fails closed and runs only between levels (Home, level complete). Events: `rewarded_offer`, `level_end_ad`, `ad_load_stats`, `ad_revenue`.
- Device checks: `--dart-define=ADS_FORCE_LEVEL_END=true` (debug/profile only) skips the after-level caps when an ad is loaded.
- IAP: `remove_ads` $1.99, `pack_knits` / `pack_blooms` / `pack_party` $0.99, `supporter_bundle` $2.99 (all of them). Regional price tiers. Restore covers bundle contents.
- IAP flow (`lib/services/purchases/`, flutter_inapp_purchase): verify → deliver → finish. Unverified receipts are delivered and queued in the outbox (`kind = purchase`) until Phase 11's `POST purchases/verify`; a rejected one delivers nothing and stays unacknowledged on Android; pending payments never deliver until they clear (reconciled on every resume). Entitlements live in Drift; packs also unlock in the wardrobe. The bundle hides once part of it is owned. Store setup: `docs/store-setup.md`.
- Cosmetics: 6 shapes × colorways and stitched patterns (about 30 items); owned once, equipped per species; never cover a crest, ear tufts or tail.

## Notifications
- Status-bar icon `drawable/ic_stat_featherwell.xml`: one alpha-only white vector, 24dp canvas, art inside the 22dp live area, no detail thinner than ~2dp (Android tints it; from Android 17 the shade shows the launcher icon, the status bar still uses this).
- Local reminders now (`lib/state/reminders/`, flutter_local_notifications); FCM push comes with the backend (Phase 11). Icon `ic_stat_featherwell`, accent #2E8FE6, channel "Reminders", inexact alarms only (no exact-alarm permission).
- Soft ask, never at launch: after the first 3★ clear at level 5+ or the first Daily Song (it takes that clear's ad slot). "Not now" may ask once more after 7 days, then never; the OS prompt shows once. Settings has a Reminders toggle (opens system settings when blocked).
- Schedule, replanned on every open and completion: today's Daily Song at 18:30 if unplayed (19:30 "streak ends tonight" when the streak is 3+), the day-1 reminder the day after install, then days 1–3, every 3rd day to 14, weekly to 30, then nothing; never more than 3 in any 7 days. Payload `{screen, type}`, never a `route` key. Events: `notification_permission`, `push_opened` (kind local).
- Device checks: `--dart-define=REMINDER_ASK_NOW=true` (debug/profile only) makes the soft ask due on any completion.

## Backend (accounts, cloud save, push)
- API contract: `../featherwell-dotnet-api/docs/api-contract.md` (snake_case JSON). Debug/profile use `DEV_API_BACKEND_URL` (plain HTTP allowed only to the dev host via `src/{debug,profile}/res/xml/network_security_config.xml`), release `PROD_API_BACKEND_URL`; `--dart-define=API_URL=` overrides. Run the API locally from `src/Featherwell.Api` (`dotnet run --no-launch-profile --urls http://0.0.0.0:8394`).
- Session (`lib/state/session.dart`): every install signs in to Firebase anonymously in the background, then `auth/firebase` gives our JWT (secure storage, re-auth on 401, backoff 15 s → 15 min). Never blocks play. Google sign-in links the anonymous account in place (same uid); an existing Google account switches and the device's progress is seeded into it. "Sign in with email" exists only for the store review accounts (`test.user@` / `test.supporter@featherwell.pranta.dev`; passwords in the backend's gitignored `test-users.local.md`).
- Cloud save (`lib/state/sync.dart`): every store write queues an outbox op in the API's shape (`op_id`, `client_ts`, `data`); accepted/rejected leave, deferred stay. Pull merges stars up, moves down, last-write-wins settings, set unions; the server feather balance is adopted only when no feather events are waiting. Feather `event_id`s must stay ≤ 64 characters. A pending "Delete my data" blocks sync until the server deletion succeeds, then the device moves to a fresh account.
- Push: FCM token + IANA time zone go to `users/me/push-token` once notifications are allowed (the soft ask), and are removed on sign-out. Daily Song results queue in the outbox and post to `daily/{id}/result`; the Daily screen shows the leaderboard. `app-release/{platform}` drives the update banner.

## Audio
- No composer: music is composed as MIDI in `tool/music/`, rendered with FluidSynth + free licensed SoundFonts, encoded with ffmpeg. Contract: `docs/audio-contract.md`.
- Music, Sound, Haptics are separate toggles. Audio session is ambient / mix-with-others; never pause the player's audio.

## Analytics
- Firebase Analytics + Crashlytics behind `AnalyticsService`. `level_abandon` on backgrounding; `level_open_no_move` for zero-move exits.
- Every event and the GA4 custom definitions: `docs/analytics.md`. Check new names with `EventNames.problem` (Firebase silently reserves some, e.g. `app_update`, `error`). Autopilot builds send nothing.
- Crashlytics collects in profile/release only. Release builds use `--obfuscate --split-debug-info=build/symbols`, then `firebase crashlytics:symbols:upload` (see docs/analytics.md).

## Checking iOS on macOS
Nothing iOS-specific has run on a device or simulator yet; a macOS session should check it before release.
- Setup: `cd ios && pod install`, open `ios/Runner.xcworkspace` once to let Xcode settle signing (team, bundle id), copy the gitignored `GoogleService-Info.plist` into `ios/Runner/`, then `flutter run -d <id>`. List simulators: `xcrun simctl list devices available`.
- Launch screen: iOS caches it per install. Delete the app (or `xcrun simctl erase <id>` with the simulator shut down) before each check, then cold-launch. Check an iPhone SE, a Pro Max and an iPad, in light and dark (`xcrun simctl ui booted appearance dark|light`). The scene must stay centered and uncropped where it matters (bird, branch, wordmark), with the gradient full-bleed; compare with the mocks from `render_splash_test.dart`.
- Hand-off: the first Flutter frame must match the native launch screen exactly (no jump in the bird or wordmark), then the hop and fade.
- App icon: light, dark and tinted (Home Screen → Edit → Customize).
- Still unverified on iOS: ATT prompt and UMP consent order, AdMob test ads, StoreKit sandbox purchases and restore, local notifications permission and taps, edge-to-edge safe areas, audio session mixing.
- Google sign-in on iOS is NOT configured yet: add the `REVERSED_CLIENT_ID` from `GoogleService-Info.plist` as a URL scheme (CFBundleURLTypes) and `GIDClientID` in Info.plist, then test it on a simulator.
- App Store rule 4.8: an app that offers Google sign-in must also offer Sign in with Apple. Add it (firebase_auth Apple provider + the Sign in with Apple capability + Apple enabled in Firebase Auth) before submitting to the App Store; the backend already accepts any Firebase provider.
- Push on iOS: enable the Push Notifications capability and the remote-notification background mode, upload an APNs auth key in Firebase → Cloud Messaging, then check a real push on a device (simulators can't receive FCM).
- Website (backend repo, `src/Featherwell.Api/wwwroot`): its screenshots are Android placeholders. Capture iPhone and iPad screens on the simulators and replace the files in `wwwroot/public/images/screens/` (same names), switch the marketing page's "App Store / Coming soon" button to the real link, and use https://featherwell.pranta.dev/marketing and /support as the App Store Connect Marketing and Support URLs.
- Review accounts for App Store review: emails in the backend's `tools/manage-test-users.cs`, passwords in its gitignored `test-users.local.md`.

## Devices
- Galaxy A24 and Galaxy Tab A9 are attached via adb for testing and profiling.

## Verifying on device
- Autopilot (compile-time, tree-shaken from release): `flutter build apk --profile --target-platform android-arm64 --dart-define=AUTOPILOT=true --dart-define=AUTOPILOT_LEVEL=904 --dart-define=AUTOPILOT_CHAIN=true`. The solver plays through the real branch-tap handler; never pass these defines to release builds.
- Showcase levels 901-904 (twigs, sleepy, eggs, mixed) are also reachable from the pause sheet's developer section.
- Profile builds hide Flutter's debug errors: check overflow and assertions with a debug run (`flutter run --debug`) or the e2e widget tests in `test/ui/screens/`, which hook `FlutterError.onError`.
- Widget tests render text in the wide test font, so they over-report overflow; fix by making text scale down (FittedBox/Flexible), which also protects long translations.
- Build from a clean worktree when other work is in progress, and copy in the gitignored Firebase files and `.env`.

## Levels
- Campaign (150) and Daily Song pool (400) are bundled in `assets/levels/*.bin` (level set v1). Levels 1–15 are hand-tuned in `lib/data/levels/onboarding_levels.dart`; 16–150 and the dailies are generated.
- Regenerate: `dart run tool/generate_levels.dart [--only campaign|daily] [--workers 3]` (resumable via `tool/.cache/levels`; bump `generatorRevision` when generation logic changes). Verify from scratch: `--verify`. Validate: `dart run tool/validate_levels.dart`. Curve: `dart run tool/curve_report.dart` → `docs/curve.md`.
- Keep workers low (3–4): each worker holds solver searches; the machine is shared with other sessions. After a killed run, stop orphaned `generate_levels.dart` processes.
- Changing the schedule, scoring or seeds changes levels: bump `levelSetVersion` once the game has shipped.
- Watch `level_abandon` rates for levels 100–150 once there's real data (the curve plateaus around 40–48 there; new species in biome updates will extend the ramp).
- Daily Songs: unlock after level 15; core rules + thin twigs only (no sleepers/eggs until leaderboard data says otherwise); mean difficulty 28–32.
- Cosmetic prices: 100–200 feathers; don't tune until there's real spending data.
