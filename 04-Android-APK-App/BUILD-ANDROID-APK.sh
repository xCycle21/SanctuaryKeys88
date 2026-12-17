#!/usr/bin/env bash
set -euo pipefail

echo "=================================================================="
echo "  Sanctuary Keys 88 v7.1.0 - Building Android .APK (macOS / Linux)"
echo "=================================================================="

npm install --no-fund --no-audit
if [ ! -d "android" ]; then
  npx cap add android
fi
npx cap sync android

pushd android >/dev/null
chmod +x ./gradlew
./gradlew assembleDebug
popd >/dev/null

mkdir -p dist
cp android/app/build/outputs/apk/debug/app-debug.apk dist/SanctuaryKeys88-v7.1.0-Android.apk
shasum -a 256 dist/SanctuaryKeys88-v7.1.0-Android.apk > dist/SanctuaryKeys88-v7.1.0-Android.apk.sha256 2>/dev/null || sha256sum dist/SanctuaryKeys88-v7.1.0-Android.apk > dist/SanctuaryKeys88-v7.1.0-Android.apk.sha256

echo "[SUCCESS] Built dist/SanctuaryKeys88-v7.1.0-Android.apk"
