#!/usr/bin/env bash
# Build the signed Play release and upload its Dart symbols to Crashlytics in one go.
# Usage: ./tool/release_android.sh [appbundle|apk]   (appbundle is the Play artifact)
set -euo pipefail
cd "$(dirname "$0")/.."

TARGET="${1:-appbundle}"
[[ "$TARGET" == appbundle || "$TARGET" == apk ]] || { echo "error: expected appbundle or apk" >&2; exit 2; }

# The upload key must be wired, or Gradle quietly signs with the debug key.
if [[ ! -f android/key.properties ]]; then
  echo "error: android/key.properties is missing (copy it from C:\\android-keys\\featherwell\\)" >&2
  exit 1
fi

# .env ships inside the app; refuse anything that looks like a secret.
if [[ -f .env ]] && grep -qiE '^[[:space:]]*[A-Z_]*(SECRET|PRIVATE|AUTH_TOKEN|PASSWORD)[A-Z_]*[[:space:]]*=[[:space:]]*[^[:space:]]' .env; then
  echo "error: .env holds a secret-looking key; .env is bundled into the app" >&2
  exit 1
fi

# Debug-only defines must never reach a release.
for define in AUTOPILOT ADS_FORCE_LEVEL_END REMINDER_ASK_NOW CRASH_TEST; do
  if [[ "${FLUTTER_EXTRA_ARGS:-}" == *"$define"* ]]; then
    echo "error: $define must not be passed to a release build" >&2
    exit 1
  fi
done

ANDROID_APP_ID="1:728832664130:android:47563db07e95d7316143db"
SYMBOLS="build/symbols"
# Keep old symbols: an unchanged Dart build reuses its snapshot and writes none, and these still match it.
mkdir -p "$SYMBOLS"

if [[ "$TARGET" == appbundle ]]; then
  flutter build appbundle --release --obfuscate --split-debug-info="$SYMBOLS"
  ARTIFACT="build/app/outputs/bundle/release/app-release.aab"
else
  flutter build apk --release --split-per-abi --obfuscate --split-debug-info="$SYMBOLS"
  ARTIFACT="build/app/outputs/flutter-apk/app-arm64-v8a-release.apk"
fi

# Readable Dart stack traces in Crashlytics need these symbols for this exact build.
if [[ -n "$(ls -A "$SYMBOLS" 2>/dev/null)" ]]; then
  firebase crashlytics:symbols:upload --app="$ANDROID_APP_ID" "$SYMBOLS"
else
  echo "no new Dart symbols (unchanged Dart code reuses the last build's snapshot; its symbols are already uploaded)"
fi

# Prove it's signed with the upload key, not the debug key.
SIGNER=$(keytool -printcert -jarfile "$ARTIFACT" 2>/dev/null | grep -m1 "Owner:" || true)
if [[ "$SIGNER" != *"PRANTA Dutta"* ]]; then
  echo "error: $ARTIFACT is not signed with the Featherwell upload key ($SIGNER)" >&2
  exit 1
fi

echo "Built $ARTIFACT ($(du -h "$ARTIFACT" | cut -f1)), signed by: $SIGNER"
