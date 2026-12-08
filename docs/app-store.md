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
