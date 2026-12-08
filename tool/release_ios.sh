#!/usr/bin/env bash
# Build the App Store IPA and upload its dSYMs to Crashlytics; --upload opens the IPA in Transporter to deliver.
# Usage: ./tool/release_ios.sh [--upload]
set -euo pipefail
cd "$(dirname "$0")/.."

UPLOAD=0
for arg in "$@"; do
  case "$arg" in
    --upload) UPLOAD=1 ;;
    *) echo "error: expected --upload, got '$arg'" >&2; exit 2 ;;
  esac
done

# Firebase config is gitignored; without it the app can't reach Firebase.
if [[ ! -f ios/Runner/GoogleService-Info.plist ]]; then
  echo "error: ios/Runner/GoogleService-Info.plist is missing (download it from the Firebase console)" >&2
  exit 1
fi

# .env ships inside the app; refuse anything that looks like a secret.
if [[ -f .env ]] && grep -qiE '^[[:space:]]*[A-Z_]*(SECRET|PRIVATE|AUTH_TOKEN|PASSWORD)[A-Z_]*[[:space:]]*=[[:space:]]*[^[:space:]]' .env; then
  echo "error: .env holds a secret-looking key; .env is bundled into the app" >&2
  exit 1
fi

# Debug-only defines must never reach a release.
for define in AUTOPILOT ADS_FORCE_LEVEL_END REMINDER_ASK_NOW CRASH_TEST SHOT_SEED; do
  if [[ "${FLUTTER_EXTRA_ARGS:-}" == *"$define"* ]]; then
    echo "error: $define must not be passed to a release build" >&2
    exit 1
  fi
done

SYMBOLS="build/symbols"
# Keep old symbols: an unchanged Dart build reuses its snapshot and writes none, and these still match it.
mkdir -p "$SYMBOLS"

flutter build ipa --release --obfuscate --split-debug-info="$SYMBOLS" --export-options-plist=ios/ExportOptions.plist
IPA=$(ls build/ios/ipa/*.ipa | head -1)

# Crashlytics reads iOS Dart frames from the archive's dSYMs (App.framework.dSYM); the CLI's symbols:upload is Android-only.
UPLOAD_SYMBOLS=build/ios/SourcePackages/checkouts/firebase-ios-sdk/Crashlytics/upload-symbols
if [[ -x "$UPLOAD_SYMBOLS" ]]; then
  "$UPLOAD_SYMBOLS" -gsp ios/Runner/GoogleService-Info.plist -p ios build/ios/archive/Runner.xcarchive/dSYMs
else
  echo "warning: $UPLOAD_SYMBOLS not found; upload build/ios/archive/Runner.xcarchive/dSYMs to Crashlytics by hand" >&2
fi

# Prove it's an App Store build: production push and the distribution certificate.
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
unzip -q "$IPA" -d "$TMP"
APP=$(ls -d "$TMP"/Payload/*.app)
APS=$(codesign -d --entitlements :- "$APP" 2>/dev/null | plutil -extract aps-environment raw -o - - 2>/dev/null || true)
SIGNER=$(codesign -dvv "$APP" 2>&1 | grep -m1 "^Authority=" || true)
if [[ "$APS" != production || "$SIGNER" != *"Distribution"* ]]; then
  echo "error: $IPA is not an App Store build (aps-environment=$APS, $SIGNER)" >&2
  exit 1
fi
echo "Built $IPA ($(du -h "$IPA" | cut -f1)), $SIGNER, push $APS"

if [[ "$UPLOAD" == 1 ]]; then
  open -a Transporter "$IPA"
  echo "Opened in Transporter: press Deliver; the build shows in TestFlight once processing finishes."
else
  echo "Upload it with Transporter, or rerun with --upload."
fi
