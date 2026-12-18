#!/usr/bin/env bash
set -euo pipefail

echo "============================================================"
echo "  Sanctuary Keys 88 v7.7.1 — Local macOS iOS .IPA Builder"
echo "============================================================"

if ! command -v node >/dev/null 2>&1; then
  echo "[ERROR] Node.js (v22 or v24) is required. Install from https://nodejs.org"
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "[ERROR] Xcode Command Line Tools not found. Install Xcode from the Mac App Store."
  exit 1
fi

echo "[1/4] Installing Capacitor dependencies..."
npm install --no-fund

echo "[2/4] Generating and syncing iOS Xcode project..."
if [ ! -d "ios" ]; then
  npx cap add ios
fi
npx cap sync ios

echo "[3/4] Merging Background Audio & Bluetooth MIDI Info.plist settings..."
/usr/libexec/PlistBuddy -c "Merge ios-overrides/Info.plist" ios/App/App/Info.plist || true
python3 ios-overrides/patch-appdelegate-audio.py || true

echo "[4/4] Compiling Release iOS .IPA..."
pushd ios/App >/dev/null
BUILD_OUT="$PWD/build/Release-iphoneos"
if [ -d "App.xcworkspace" ]; then
  xcodebuild -workspace App.xcworkspace -scheme App -configuration Release -sdk iphoneos \
    CONFIGURATION_BUILD_DIR="$BUILD_OUT" \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
else
  xcodebuild -project App.xcodeproj -scheme App -configuration Release -sdk iphoneos \
    CONFIGURATION_BUILD_DIR="$BUILD_OUT" \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
fi

rm -rf Payload ../../SanctuaryKeys88-v7.7.1-unsigned.ipa
mkdir -p Payload
cp -R "$BUILD_OUT/App.app" Payload/
zip -qry ../../SanctuaryKeys88-v7.7.1-unsigned.ipa Payload
popd >/dev/null

shasum -a 256 SanctuaryKeys88-v7.7.1-unsigned.ipa > SanctuaryKeys88-v7.7.1-unsigned.ipa.sha256
echo ""
echo "[SUCCESS] Built: SanctuaryKeys88-v7.7.1-unsigned.ipa"
echo "Install via AltStore, SideStore, Sideloadly, or open ios/App/App.xcodeproj in Xcode to sign and deploy directly to iPhone/iPad."
