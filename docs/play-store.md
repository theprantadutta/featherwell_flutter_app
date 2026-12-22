# Google Play release kit

Everything Play Console asks for, ready to paste. In-app products: `docs/store-setup.md`. Art: `docs/store/`.

## App details

- App name (30 max): **Featherwell: Bird Sort Puzzle**
- Package: `com.pranta.featherwell`
- Default language: English (United States)
- App or game: Game. Category: **Puzzle**. Tags: Puzzle, Logic puzzle, Brain teaser, Casual (Play has no sorting or relaxing tag).
- Free, contains ads, offers in-app purchases.
- Contact email: prantadutta1997@gmail.com. Website: https://featherwell.pranta.dev (serves `app-ads.txt` once the backend is live; pranta.dev already does).
- Privacy policy: https://legal.pranta.dev/featherwell/privacy

## Store text (Dec 22, 2026)

`docs/store/listing/<Play language code>.txt`, one file per language: line 1 is the app name (30 max), line 2 the short description (80 max), and the full description (4000 max) starts after the blank line. English, plus the app's nine other languages (`es-419` and `es-ES` share one text).

To update Play: put every file in one text file with language, app name, short and full description headings, then Store listings > Default listing > Import a file. Compare each field afterwards, because the import uses AI. Screenshots are English for every language.

## Keywords (Dec 22, 2026)

Free sources: Play search suggestions (US and each language's main country), Google autocomplete, Google Trends, and the listings of the top bird sort games. They show what players type, not search volumes.

- Used: bird sort puzzle, bird sort color puzzle, sorting games (no timer, offline, for adults), color sort puzzle, relaxing puzzle, cozy puzzle, cute bird, music puzzle, logic puzzle, puzzle games for adults, no wifi.
- Google Trends, worldwide web search, average over 12 months: offline games 77, cozy games 13, water sort 11, color sort 6, bird sort 2.
- Rank on Dec 22, 2026 (US): first for "featherwell"; not in the first 30 results for the 16 other searches that loaded. Check again a few weeks after the new text goes live.
- Not usable: "no ads" (we show optional ads), "earn money", other apps' names or numbered sequels, and word lists (against Google's metadata policy).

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
