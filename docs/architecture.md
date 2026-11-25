# Featherwell app: architecture plan (Phase 2)

Status: **draft for approval**. Decisions referenced here are recorded in `CLAUDE.md`.

## 1. Stack (latest stable at time of writing)

| Concern | Choice |
| --- | --- |
| SDK | Flutter 3.50 / Dart 3.14, `material_ui` (the app is already on it) |
| State + DI | `flutter_riverpod` 3.x, manual providers only |
| Persistence | `drift` 2.35 + `drift_flutter`; `build_runner` + `drift_dev` for Drift only |
| Navigation | `go_router` 18 with custom transitions from the motion spec |
| SVG | `flutter_svg` 2.5 (parts rasterized once at load) |
| Audio | `flutter_soloud` 5.x, `audio_session` for ambient / mix-with-others |
| Haptics | `haptic_feedback` (iOS notification types + Android), behind a service |
| Firebase | `firebase_core`, `firebase_analytics`, `firebase_crashlytics`, `firebase_auth` (anonymous), `firebase_messaging` |
| Ads | `google_mobile_ads` 9.x incl. UMP consent; `app_tracking_transparency` |
| IAP | `in_app_purchase` 3.x |
| Network | `dio` (backend is optional; nothing on the play path awaits it) |
| Misc | `flutter_dotenv`, `share_plus`, `package_info_plus`, `intl`, `flutter_localizations` + `gen-l10n` |

Every version is pinned to the latest stable when added (`flutter pub add`), and re-checked at each phase.

## 2. Layering

```
lib/
  engine/      pure Dart: dart:core + dart:math only
    model/     value types: Species, Bird, Egg, Slot, Branch, Board, Move, LevelDef
    rules/     legal moves, apply, wake (sleepers), hatch (eggs), completion
    solver/    A* search, canonical hashing, node budget, results
    generator/ deal → solve → keep; difficulty score
  data/        Drift database, repositories, level-asset decoder        (may import engine)
  services/    audio, music clock, haptics, analytics, ads, iap, api, share, crash
  state/       Riverpod providers + controllers (game session, progress,
               economy, hints, settings, daily, wardrobe)              (may import engine, data, services)
  ui/
    theme/     tokens (generated from tokens.json), felt painters, typography
    birds/     rig loader, part atlas, motion player, bird painter
    board/     board layout + CustomPainter, particles, tray, banner
    screens/   one folder per screen
    routing/   go_router config + transitions
tool/          CLIs: generate_levels, validate_levels, curve_report, import_design,
               check_layers, check_us_english, music/ (compose + render)
```

Rules, enforced by `tool/check_layers.dart` (exits non-zero; planted-violation tests prove it):
- `engine/` imports only `dart:core`, `dart:math` and other `engine/` files.
- `state/` may import `engine/`.
- `ui/` may import `engine/model/` (value types) and never `engine/rules|solver|generator`.
- `data/` and `services/` never import `ui/`.

## 3. Engine

**Model.** A board is an ordered list of branches. Each branch has a `capacity` (4, or 2/3 for twigs), a `side` (left/right), a `row`, and slots from the trunk outward. A slot holds a `Bird(species, asleep)` or an `Egg(species)`. The outer tip is the top. `neighbors` is stored per level but always derived from the fixed rule: same side, directly above or below. The validator checks every level matches.

**Rules.**
- A move takes the maximal run of same-species awake birds at the source tip. It can be blocked by a sleeper or an egg.
- The target must be empty, or its tip must match with free space. The run is truncated to the free space.
- After each move:
  1. An egg exposed at a tip hatches instantly into a normal bird.
  2. A full branch of 4 of one species completes and clears.
  3. Each completion wakes every sleeper on the neighboring branches.
  4. Clears can expose eggs, which hatch, which can complete branches. This loops until stable.

  The same deterministic resolution runs in the engine, the solver and the oracle.
- One move = one tap pair, regardless of run length. Undo is a snapshot stack in `state/`, not in the engine.

**Canonical hashing (deviation from the brief, flagged).** The brief says two boards are equal if their branches hold the same contents in any order. That's only true while no position-dependent mechanic is in play. Sleepers depend on neighbors, so:
- While any sleeper remains, the hash keeps branch positions.
- Once all sleepers are awake, branches are sorted by (capacity, contents) before hashing.

Eggs and twigs are position-independent, as long as capacity is part of the key.

**Solver.**
- A* over canonical states, with an admissible heuristic (lower bound on the moves still needed), a closed set, and a node budget.
- Returns `Unsolvable | Unknown(budget) | Solved(moves, optimal: bool)`.
- The generator only keeps levels where it can prove the minimum, so `minMoves` is exact.

**Oracle.** In `test/`, not shipped: a naive BFS with no canonicalization and no heuristic. On thousands of seeded small boards it must agree with the solver on solvability and minimum moves. Any mismatch fails the suite.

**Difficulty score.**
- A weighted sum of:
  - minimum moves
  - choice points along the optimal line (states with more than one non-dominated legal move)
  - inverse spare capacity
  - mechanics in play
  - a light bird-count term
- Weights live in one table.
- Test: a large self-playing board must score below a smaller board full of real decisions.

**Generator.**
- Seeded PCG32. It's our own PRNG because `dart:math Random` isn't guaranteed stable across SDKs.
- Deal → validate placement rules (no egg at a tip at start, v1 cap of 8 branches, one flock per species) → solve → keep or discard.
- It never shuffles backwards.
- Levels 1–15 are hand-tuned in a source file. Level 1's first flock completes in 1–2 moves.

## 4. Content pipeline (Phase 6)

- `tool/generate_levels.dart --seed <n>` (fixed default) writes:
  - `assets/levels/campaign.bin`: 150 levels, 30/50/70 by biome
  - `assets/levels/daily.bin`: ≥400 levels, own seed
- Format: compact custom binary (header, `levelSetVersion`, levels). It's deterministic, so a test regenerates and byte-compares against the committed file. The APK/IPA zip compresses it further.
- `tool/validate_levels.dart` checks:
  - every level is solvable, with the minimum proven
  - neighbor lists match the rule
  - placement rules hold
  - first-20 difficulty jumps stay ≤ a fixed limit
  - a breather about every 10 levels, inside a window below the running average (with a floor and a ceiling)
  - the feather pacing total
- `tool/curve_report.dart` writes `docs/curve.md` + `docs/curve.csv`: level, biome, species, branches, capacity, mechanics, minimum moves, difficulty, and feathers paid.
- The Daily Song is picked by the device's local date (puzzle ID = `yyyy-MM-dd`), and is a little below the campaign peak.

## 5. Birds: rig, rasterization, motion

- `import_design` copies `birds/<species>/*.svg` + `rig.json`, `accessories/`, `motion-spec.json` and `tokens.json` from the design package into `assets/`. The package itself is not committed.
- At load, each species' parts are rasterized with `flutter_svg` at the device pixel ratio × board scale (0.4 px/u) into **one atlas `ui.Image`**, packed with each part's pivot offsets. Bold silhouettes builds a second atlas:
  - the species' rim color is remapped to `#2B1C24` (an SVG color mapper)
  - each part also gets a dark outline that adds about 1.4 u, to reach the spec's 4 u
- **BirdPainter**: per bird, compose the node transforms (root → body-wrap → head → beak/eyes; head-back copies head) and `drawImageRect` each part from the atlas. That's 11 draws per bird and one texture. No paths at runtime.
- **MotionPlayer**:
  - Loads `motion-spec.json` directly: clips, tracks, keys and easing tokens become `Cubic` curves.
  - Per bird it keeps active clips and sums them per frame: translate and rotate add, scale multiplies, opacity replaces.
  - It supports looping, hold and phase offset.
  - Beat-synced clips (`sing-beat`, `sing-bar`) take their time from the music clock and are scaled by bpm.
- The ambient scheduler and blink timing use the spec's weights and ranges.
- **Reduce motion** follows the OS setting OR the in-game toggle. The JSON describes reduce-motion behavior as prose, so it's ported to a small Dart table (`reduce_motion.dart`) with one entry per clip.
- **Spec quirk:** `branch-reject` says 420 ms but its tint keyframes run to 520 ms; the keyframes win.
- Accessories are drawn at the species socket with per-species offset and scale. They never cover a crest, ear tufts or tail; a test renders the grid of items × species.
- **Board renderer**: a single `CustomPainter` repainted by a `Ticker`, for the background parallax, tree, birds, particles and branch tints. Plain Flutter by default. Phase 4 runs a short CustomPainter-vs-Flame spike and I'll report the numbers; Flame only if it clearly wins.

## 6. Board layout

- Central trunk, branches alternating left and right in a zigzag. Up to 8 branches, plus a reserved 9th spot for the helper twig (extra branch).
- Branch length and slot spacing scale from a 40 × 64 px slot hit area, with a 48 px minimum touch target.
- Golden tests cover 360×640, 390×844, 430×932 and the Tab A9. A full 8 + 1 board must fit on the smallest.
- A rows-layout fallback is designed but not built unless the tree fails at 360 px. Its neighbor rule is directly above or below in the same column.

## 7. Audio

- The contract is in `docs/audio-contract.md` (written in Phase 4).
- Per biome: `ambience.ogg`, `bed.ogg`, 6 stems and `sting.ogg`, plus a `manifest.json` with `contractVersion`.
- Shared files: 6 root chirps and the SFX set.
- **MusicEngine**:
  - Starts the bed and all six stems together at volume 0, looping in lockstep from one start call.
  - A stem joins by fading up over one bar, starting at the next bar line computed from the bed voice's stream position. Because every file is exactly `loopSamples` long, the stems can't drift.
- **MusicClock**: exposes beat and bar from the bed position, as a stream plus a synchronous getter for painters.
- Chirps are pitched to a random note of the manifest's pentatonic scale, within ±7 semitones.
- **Toggles**: Music controls bed, stems and sting; Sound controls ambience, chirps and SFX; Haptics is separate.
- **Audio session**:
  - iOS: `ambient` + `mixWithOthers`, which honors the silent switch.
  - Android: no audio focus request.
  - Verified on device that a podcast keeps playing.
- **Production** (no composer; I compose): `tool/music/` holds the MIDI arrangements, a FluidSynth render with free commercially licensed SoundFonts, reverb, and ffmpeg encoding with loop tails wrapped. Rebuilding from source is one command.

## 8. State and persistence

- **Drift tables**:
  - `level_progress` (level_id, set_version, stars, best_moves, completions, updated_at)
  - `daily_results` (puzzle_id, moves, duration_ms, arrangement JSON, completed_at)
  - `feather_ledger` (delta, reason, ref, at); the balance is the sum, cached
  - `cosmetics_owned`, `cosmetics_equipped` (species, slot, item)
  - `birdbook`, `streak`
  - `allowances` (date, free_hints_used, nofill_hints_used, nofill_branches_used)
  - `entitlements` (product, owned, token)
  - `settings` (key, value, updated_at), last-write-wins later
  - `sync_outbox`, for the backend phase
- **Controllers**:
  - `GameSession` is the engine board plus a snapshot undo stack, move count, timers, assists used (hint or extra branch caps the level at 2 stars), and the soft-stuck state.
  - `HintController` runs the solver in `Isolate.run` with a budget. It returns `HintOutcome = Resolved(move) | Unavailable`. The rewarded-ad API only accepts `Resolved`, so a reward is never granted for a hint that didn't resolve.
  - A background solvability check runs after each move. Unsolvable but still with legal moves shows "This board can't be finished from here", with **Rewind to your last good move** and the extra-branch offer (only if the solver proves the board is finishable with it).
- **Economy rules** (stars, feathers, hint allowances, interstitial policy) are pure functions in `state/rules/` with unit tests.

## 9. Screens and theme

- `tool/import_design.dart` generates `lib/ui/theme/tokens.dart` from `tokens.json`. It's a one-off script, committed output, not build_runner.
- Light = day biomes and dark = night biomes through a token swap, with the setting light / dark / system.
- Felt primitives: `StitchBorderPainter` (2 px stroke, 6 dash / 5 gap, round caps, inset 6), `FeltButton` (edge, press/release motion, light haptic), card, toggle, segmented control, chip, thread progress, instrument tray, banner, modal sheet, level pill, counter pill.
- Screens, in the package's order:
  - splash, game boards
  - overlays: invalid move, flock complete, level complete, stuck, soft-stuck, intro cards, pause
  - home map (with the biome travel moment), Daily Song + collected melodies (music-box replay), Birdbook + species page (share card), wardrobe, settings (incl. How to play), store, loading and empty states
- First run goes straight to level 1, with a single coach hand and the "Best with sound" chip.
- Level complete: a tap during the sequence skips it. **Next** only responds to a tap that starts after the sequence has finished or been skipped.

## 10. Analytics, ads, IAP

- `AnalyticsService` interface → Firebase implementation (plus a no-op for tests).
- Events: everything in the brief, plus `extra_branch_offered/used`, `hint_no_fill`, `biome_reached`, `share_opened`, `push_prompt_result`, `att_result`, and first-run funnel markers.
- `level_abandon` fires on app pause/detach (lifecycle observer); a pause with zero moves logs `level_open_no_move` instead.
- Crashlytics: Flutter and platform errors, with breadcrumbs on navigation.
- **Ads**:
  - Rewarded placements: hint, extra branch, double feathers.
  - Interstitials:
    - only after a level completes, never before level 15, never on restart or resume
    - frequency cap + cooldown, suppressed by `remove_ads`
    - placed away from the Next button's tap area
  - UMP consent on first ad eligibility; ATT just before the first possible ad.
- **IAP**: `remove_ads`, `pack_knits`, `pack_blooms`, `pack_party`, `supporter_bundle`. The bundle expands into its contents locally and on restore.
- `docs/ids-template.md` lists every AdMob and IAP ID slot, its format, and whether it goes in native config or Dart.

## 11. Assets and size

- **Fonts**: Fredoka 400–700 + Nunito 400–900 TTF, plus OFL texts registered via `LicenseRegistry`.
- **Backgrounds**: SVG layers rasterized once on biome entry. That's chosen over the @3x PNGs for size; it falls back to PNG if the low-end load time is bad.
- **Icons**: the package's Android `res/` and iOS `AppIcon.appiconset` are dropped in; notification icon `ic_stat_featherwell`.
- **Estimate**: about 12 MB audio, 3 MB art, 2 MB fonts and levels, plus engine and plugins. That should land under 40 MB per ABI; measured each phase with `--analyze-size`.

## 12. Checks

- `tool/check_layers.dart` (with planted-violation tests).
- `tool/check_us_english.dart`: greps `lib/`, `tool/`, `test/`, the ARB files and docs for UK spellings, excluding imported design assets.
- `flutter analyze`, the full test suite, and solver/oracle agreement on a large seeded batch. All run before every commit that touches the area.
- Frame timing overlay (`addTimingsCallback`, p95/p99 build and raster) in profile builds. Measured on the A24 and Tab A9 when we profile.

## 13. Phase breakdown (each ends with a review)

3. Engine: model → rules (twigs, sleepers, eggs) → solver → oracle agreement → difficulty → layer check.
4. Vertical slice: design import, theme basics, robin rig + motion, Sunny Meadow day/night board, 10 levels, a two-stem placeholder song with layering, haptics, the CustomPainter/Flame spike. **Kill-or-continue gate.**
5. All six birds and three biomes, Bold silhouettes, reduce motion.
6. Generator CLI, 150 levels, daily pool, validator, curve report.
7. All screens, Birdbook, wardrobe, feathers, settings, first-run flow.
8. Analytics, ads and IAP against test IDs; DebugView verification.
9. Store prep: listing text, privacy policy, data safety, real IDs.
10–12. Backend (see `featherwell-dotnet-api/docs/architecture.md`) and app wiring.

## 14. Risks

- **Frame time on low-end Android** with many animated birds: mitigated by the single atlas, transform-only drawing, and measuring early.
- **Proving optimal solutions** for the hardest combined-mechanic boards within the budget: the generator discards levels where it can't prove the minimum.
- **Music quality from MIDI + SoundFonts**: judged at the Phase 4 gate.
- **Canonical hashing with sleepers** (see section 3).
