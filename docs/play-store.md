# Google Play release kit

Everything Play Console asks for, ready to paste. In-app products: `docs/store-setup.md`. Art: `docs/store/`.

## App details

- App name (30 max): **Featherwell: Bird Sort Puzzle**
- Package: `com.pranta.featherwell`
- Default language: English (United States)
- App or game: Game. Category: **Puzzle**. Tags: Puzzle, Relaxing, Casual, Offline, Sorting.
- Free, contains ads, offers in-app purchases.
- Contact email: prantadutta1997@gmail.com. Website: https://featherwell.pranta.dev (serves `app-ads.txt` once the backend is live; pranta.dev already does).
- Privacy policy: https://legal.pranta.dev/featherwell/privacy

## Short description (80 max)

Calm bird sort puzzle: sort colorful birds and build a song. Relaxing, offline.

## Full description (4000 max)

Featherwell is a calm bird sort puzzle where every flock you complete adds an instrument to the song. Sort colorful birds onto their branches, clear the tree and listen to the music grow. It's a relaxing color sort game you can play offline, in short sessions or long cozy evenings.

HOW TO PLAY
• Tap a branch to lift the birds at its tip, then tap another branch to move them.
• Birds can land on an empty branch or on a bird of the same kind.
• Gather four of a kind and they sing, then fly away together.
• Clear every branch and the whole tree plays in harmony.
Simple to learn, satisfying to master: a sorting game that grows into a real logic puzzle and brain teaser as you go.

RELAX, NO PRESSURE
• No timers, no lives and no fail screens.
• Undo is free and unlimited, and you can restart any level at any time.
• Every level is proven solvable by our solver, so there's always a way through.
• Plays fully offline, on the train, on a plane or on the couch.

A SONG THAT GROWS WITH YOU
• Six birds, six instruments: flute, harp, glockenspiel, marimba, strings and clarinet.
• Each flock you complete layers its part into the melody, bar by bar.
• The Daily Song is a fresh puzzle every day. The order you solve it in becomes your own little music box, and a streak to keep.

150 LEVELS, SIX PHASES, THREE BIOMES
• Grow from Hatchling to Fledgling, Songbird, Chorus, Flock Leader and Maestro, with a feather chest and a themed outfit waiting at the end of each phase.
• Travel through Sunny Meadow, Blossom Grove and Autumn Woods, by day and by night.
• New twists arrive gently: thin twigs with less room, sleepy birds that wake when their neighbors sing, and eggs that hatch the moment they're free.

COLLECT AND DRESS UP
• Fill your Birdbook with real facts about every bird you meet.
• Earn feathers as you play and dress each bird in beanies, scarves, flower crowns, party hats and more.
• Outfits are purely for fun. Nothing you wear or buy changes a puzzle.

MADE FOR COMFORT
• Bold silhouettes for clearer birds, and a reduce-motion option.
• Smooth motion on 90 Hz and 120 Hz screens.
• Light and dark themes that follow your device.
• Hints when you want them, with free hints every day.
• Your progress saves on your device and can sync across devices when you sign in.

If you enjoy ball sort, water sort or color sorting puzzles and want something softer and more musical, Featherwell is made for you. Sort the birds, build the song, and take a calm minute for yourself.

Featherwell is free to play, with optional ads and optional purchases (Remove Ads and outfit packs). Nothing you buy makes a puzzle easier or harder.

## Keywords (Dec 2026, keywordtool.io Play autocomplete, Games, worldwide)
Volumes need a paid plan; these are what players type. Used naturally above, never stuffed, and no competitor names. Core: bird sort, bird sort puzzle, bird sort game, color sort, color sort puzzle (trending up), color sorting games, sort puzzle, sort puzzle games, sort puzzle offline. Angle: relaxing puzzle games, relaxing color sorting puzzle games, relaxing puzzle games for short sessions, zen, offline puzzle. Not usable: "no ads" (we show optional ads), "earn money", numbered sequels of other apps.

## Graphics

- App icon 512×512: `docs/store/google-play-icon-512.png`
- Feature graphic 1024×500: `docs/store/google-play-feature-graphic-1024x500.png`
- Screenshots: raw captures go to `screenshots/` (A24, 1080×2340) and `tablet_screenshots/` (Tab A9, 800×1340), named `NN-name.png`.
  - Build: `flutter build apk --release` (no debug ribbon, real backend), install on both, sign in as John Doe (premium, so no ad cards). `tool/shot.sh phone|tablet 01-home` captures. One UI ignores Android's demo mode, so the resize step crops the status and gesture bars instead.
  - Marketing frames: `python tool/store_screenshots.py` turns each raw capture into a store image (brand row, Fredoka headline, Nunito subline, the capture on a stitched felt card with a perched bird, biome-tinted sky) → `play_store_screenshots/` (1080×1920) and `tablet_play_store_screenshots/{7-inch-1080x1920,10-inch-1440x2560}/`. Copy lives in `CAPTIONS`, keyed by the file name after the number (`NN-<key>.png`); a capture without a caption is skipped. Status and gesture bars are cropped first. Light theme only, mid-game levels only (owner).
  - Scripted play for exact moments: `dart run tool/solve_level.dart <level|yyyy-MM-dd>` prints the branches and a shortest solution; on the Tab A9 branch i sits at y = 310 + 105·i (even left, odd right).
  - Tablet set (12): 01 home-autumn, 02 board-eggs, 03 flock-song, 04 board-blossom, 05 eggs-intro, 06 daily-board, 07 level-complete, 08 daily-leaderboard, 09 map-blossom, 10 birdbook, 11 bird-fact, 12 wardrobe. Play takes 8: 01, 03, 02, 08, 07, 11, 12, 09.

## App content answers

- **Privacy policy:** URL above.
- **Ads:** Yes, the app contains ads (AdMob rewarded and rewarded interstitial).
- **App access:** All functionality is available without special access (no login).
- **Content rating (IARC questionnaire):** Puzzle game; no violence, no fear, no sexual content, no profanity, no controlled substances, no gambling or simulated gambling, no user-generated content, no user-to-user communication (none in v1), no location sharing. Contains ads and in-app purchases. Expected rating: Everyone / PEGI 3.
- **Target audience:** 13+ and up (general audience, not designed for children). Answer "No" to "appeals to children". Not in the Families program.
- **News app:** No. **COVID-19 tracing:** No. **Government app:** No.
- **Financial features:** None.
- **Health:** None.
- **Advertising ID:** Yes, used for advertising and analytics (AdMob, Firebase). The manifest keeps `com.google.android.gms.permission.AD_ID` (merged from the SDKs).

## Data safety form

Data is encrypted in transit (HTTPS). Users can request deletion (Settings → Delete my data, the data deletion form on the listing, or email). No data is sold.

| Data type | Collected | Shared | Purpose | Optional | Source |
|---|---|---|---|---|---|
| Device or other IDs (advertising ID, Firebase installation/app instance ID, our random install ID for activity days) | Yes | Yes (Google, for ads) | Advertising, Analytics, Fraud prevention | No | AdMob, Firebase |
| App interactions (levels, hints, screens) | Yes | No | Analytics, App functionality | No | Firebase Analytics |
| Crash logs | Yes | No | App functionality (stability) | No | Crashlytics |
| Diagnostics (performance, ad load stats) | Yes | No | Analytics, App functionality | No | Firebase |
| Approximate location (derived from IP by the ads SDK) | Yes | Yes (Google, for ads) | Advertising | No | AdMob |
| Purchase history | Yes | No | App functionality (restore, verification) | No | Play Billing, our backend (Phase 11) |
| User IDs (account id) | Yes | No | App functionality (cloud save, leaderboard) | Yes | Firebase Auth, our backend |
| Name, email address (only when signed in) | Yes | No | App functionality (account) | Yes | Firebase Auth, our backend |
| Other app activity: push token + time zone | Yes | No | App functionality (reminders) | Yes | FCM, our backend |

Not collected: phone, address, precise location, contacts, photos, files, messages, health, financial info, web history, audio.

The live form lists name, email, user IDs, purchase history, approximate location, crash logs, diagnostics, app interactions and device IDs (checked 2026-12-19 against privacy policy 1.3; no change needed).

## Data deletion

- In-app: Settings → Delete my data.
- Web form: the Google Form linked from the listing (owner creates it; link only on the Play listing, never in the app).

## Release checklist

1. Bump `version:` in `pubspec.yaml` (build number must increase every upload).
2. `./tool/release_android.sh` builds the signed, obfuscated bundle, uploads Dart symbols to Crashlytics and verifies the upload key signature.
3. Upload `build/app/outputs/bundle/release/app-release.aab` to the Internal testing track first, then Closed testing.
4. Play App Signing: accept Google-managed signing on first upload. Upload key certificate: `C:\android-keys\featherwell\upload_certificate.pem`.
5. After Play App Signing is on, add the **app signing key** SHA-1/SHA-256 (Play Console → App integrity) to Firebase Project settings → Android app, alongside the upload key's (needed later for Google sign-in).
6. Release notes: "First release of Featherwell. Sort the birds, build the song."
