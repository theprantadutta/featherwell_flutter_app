# App Store previews

`app_store_previews/iphone-886x1920.mp4` (every iPhone size) and `ipad-1200x1600.mp4` (iPad 13"), 28 s each. The Play promo (`tool/promo/`) can't be used: App Store previews must be portrait and show only the iOS app.

1. Build: `flutter build ios --simulator --debug --dart-define=SHOT_SEED=true --dart-define=SHOT_SEED_LEVEL=35 --dart-define=AUTOPILOT=true --dart-define=AUTOPILOT_STEP_MS=330`. The solver plays level 35 by itself.
2. Fresh install on iPhone 17 Pro, then iPad Pro 13" (one at a time). Set the status bar with `xcrun simctl status_bar <UDID> override --time 2007-01-09T09:41:00.000+06:00 ...` and answer the tracking prompt before recording.
3. Record with `xcrun simctl io <UDID> recordVideo --codec h264 raw/iphone.mov` (or `ipad.mov`): Home, Birdbook → Owl, back twice, Play, then wait for the level complete card. If taps do nothing, `idb disconnect` and `idb connect` again.
4. Cut list: `scenes.json` (`a`/`b` in seconds, caption, height on screen, and which instrument joins when). A new recording needs new times.
5. Render: `python3 tool/app_previews/render.py <raw dir>`. Music is Blossom Grove's own bed and stems, each joining as its flock completes.
6. Rules: 15–30 s, 30 fps, app footage only, no prices, dates or "Coming soon". Outfits on screen need the "sold separately" line.
