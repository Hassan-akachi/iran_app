#!/usr/bin/env bash
# Builds the demo: the web app (for Firebase Hosting) and an Android APK to keep or share.
#
#   ./scripts/build_demo.sh                 # against the Render backend
#   API_URL=https://api.example.com ./scripts/build_demo.sh
#   DEPLOY=1 ./scripts/build_demo.sh        # also publish the web app to Firebase Hosting
#
# Output: dist/iran-<version>.apk and build/web/
set -euo pipefail
cd "$(dirname "$0")/.."

API_URL="${API_URL:-https://iran-9y74.onrender.com}"
VERSION="$(grep '^version:' pubspec.yaml | awk '{print $2}' | tr '+' '-')"
echo "▸ Ìran $VERSION against $API_URL"

flutter pub get
flutter test

echo "▸ Web"
flutter build web --release --dart-define=API_URL="$API_URL"

echo "▸ Android APK"
# One APK that runs on every phone (bigger). For smaller per-phone files: add --split-per-abi.
flutter build apk --release --dart-define=API_URL="$API_URL"
mkdir -p dist
cp build/app/outputs/flutter-apk/app-release.apk "dist/iran-$VERSION.apk"
echo "✓ dist/iran-$VERSION.apk"

if [[ "${DEPLOY:-0}" == "1" ]]; then
  echo "▸ Publishing the web app"
  firebase deploy --only hosting
fi
