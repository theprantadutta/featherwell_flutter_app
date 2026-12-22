# App Store (iOS)

## Identifiers
- App Store Connect: "Featherwell: Bird Sort Puzzle", Apple ID 6844372274, SKU `featherwell-ios`. Listing: https://apps.apple.com/app/id6844372274 (live once approved).
- Bundle ID `com.pranta.featherwell`, team 9M6X7M798T. Capabilities: Push Notifications, Sign in with Apple (`ios/Runner/Runner.entitlements`).
- Firebase iOS app `1:728832664130:ios:e138f0382d3e90856143db`; APNs auth key uploaded in Firebase → Cloud Messaging. Apple is enabled as a Firebase Auth provider.

## In-app purchases
App Store product IDs are unique per developer account, so iOS uses the shared IDs prefixed with the bundle ID: `com.pranta.featherwell.remove_ads` ($1.99), `.pack_knits`, `.pack_blooms`, `.pack_party` ($0.99 each), `.supporter_bundle` ($2.99). All non-consumable, all territories. `InappBillingClient` adds and strips the prefix, so the rest of the app (and the backend) only sees the plain IDs. The review screenshot for each is `docs/store/iap-review-store-ipad.png`. The first IAPs must be submitted together with an app version.

## Listing
- Category Games (Puzzle, Casual), secondary Entertainment; age rating 4+; price free.
- Support URL https://featherwell.pranta.dev/support, Marketing URL https://featherwell.pranta.dev/marketing, Privacy https://legal.pranta.dev/featherwell/privacy.
- Keywords: `sort,color,relaxing,calm,offline,logic,brain,match,music,casual,zen,birds,tree,daily,stack,cozy,song`.
- Promotional text, description and App Review notes live in App Store Connect (the notes explain that no account is needed, where the Store and Settings are, the ad formats and the ATT order).
- App Review: sign-in not required (every feature works signed out). The owner fills in the review contact.
- Encryption: `ITSAppUsesNonExemptEncryption` is false (HTTPS only).

## Art
- Screenshots: App Store Connect wants iPhone "medium display" (1206×2622) and iPad 13" (2064×2752); smaller sizes scale down from these. Framed sets in `app_store_screenshots/`, rendered by `python3 tool/store_screenshots.py` from raw simulator captures in `iphone_screenshots/` and `ipad_screenshots/` (gitignored; iPhone 17 Pro Max and iPad Pro 13" simulators). 04-board-blossom is not uploaded (10 max).
- Header (3840×1646) and search results (3840×2560) images: `python3 tool/app_store_creative.py` → `docs/store/`. Key art stays inside the centered safe area.
- Seeded progress for captures (debug only, compiled out of release): `flutter run --debug --dart-define=SHOT_SEED=true [--dart-define=SHOT_SEED_LEVEL=113]` on a fresh install.

## Build and upload
- Signing: Release signs manually (Apple Distribution + profile "Featherwell App Store", so no Xcode account is needed); export with `ios/ExportOptions.plist` (copy in `~/Certificates & Documents/Apple Signing/Featherwell.mobileprovision`).
- `./tool/release_ios.sh` builds the obfuscated IPA, uploads the archive's dSYMs to Crashlytics (that is how iOS Dart frames get symbolicated; `firebase crashlytics:symbols:upload` only handles Android) and checks the IPA has production push and a distribution signature. `--upload` opens the IPA in Transporter; press Deliver.
- Bump `version:` in `pubspec.yaml` for every upload (the build number must grow).

## Next Mac session: release 1.0.3 (4)
Android 1.0.3 (4) was built on Windows on 2026-12-11. To ship the same version on iOS:

Status 2026-12-13: steps 1–3 done (simulator checks on iPhone 17 Pro Max and 17e; reframed screenshots, header and search results art uploaded with the version); 1.0.3 (4) is waiting for review with automatic release. 1.0.1 (2) was approved. Left: step 4, then step 5.
1. `git pull` on master, then `flutter pub get`. New plugins since 1.0.2 (3): `in_app_review` and `refresh_rate` (both Swift Package Manager, so Xcode resolves them; no CocoaPods), and `in_app_update` (Android only; iOS skips it).
2. Check on a simulator or device before uploading:
   - The App icon is now the flat bluebird on navy (changed in 1.0.2). The App Store screenshots still show the old icon: regenerate `app_store_screenshots/` (see Art above) and upload them with this version.
   - Settings → Help → "Rate Featherwell" opens the App Store page (`openStoreListing`, id 6844372274).
   - Settings must not show "Smooth motion" on iOS (Android-only toggle; ProMotion already runs at 120 Hz through `CADisableMinimumFrameDurationOnPhone`).
   - The game screen's bottom bar on iPhone SE and Pro Max: slimmer undo and hint, instrument chips fill the tray, nothing overflows.
   - The review card (`requestReview`) only shows on Home after a happy moment, with 5+ levels cleared and a day since install. TestFlight never displays it; in debug it shows Apple's test sheet.
   - Music stops when the app goes to the background and resumes on return.
3. `./tool/release_ios.sh --upload`, then Deliver in Transporter. What's new: smoother animation on high refresh rate screens, a rate button in Settings, a bigger instrument tray, and bug fixes.
4. After 1.0.3 (4) is live on the App Store **and** 100% rolled out on Play, the dashboard's App release page can raise the iOS `latest_build` to 4 (iOS players on 3 then see the update notice). Leave `min_supported_build` alone unless a build must be forced.
5. Delete this section once 1.0.3 (4) is live on iOS.

## Next Mac session: release 1.2.1 (7)
Skip 1.1.0 (5) and 1.2.0 (6) on iOS; 1.2.1 (7) holds all of it, plus the fix for the iPhone crash when the board is drawn before the window has a size. Android 1.2.1 (7) was built on Windows on 2026-12-22. New since 1.0.3:
- "Next up" goals on level complete, from level 3.
- Nine more languages (Settings > Apps > Featherwell > Language). Check the iPhone shows all ten there.
- The rating card after 3 levels with no one-day wait (`review_min_*_ios`). iOS simulators always show the card; TestFlight never does.
- Retention and game tuning from our server. Check a fresh install adds a row to the dashboard's Retention page.
- Settings > Help > "Share Featherwell" (on iPad the sheet opens centered) and a show/hide eye on the email sign-in password.

Then `./tool/release_ios.sh --upload`. What's new: play in nine more languages, see your next goal after every level, share Featherwell with friends, and small fixes. App Privacy in App Store Connect must match privacy policy 1.3 (email and name when signed in, device ID for activity days).

