#!/usr/bin/env bash
set -euo pipefail

echo "============================================================"
echo "  Sanctuary Keys 88 v6.0.3 — Native Swift 3ms iOS .IPA Builder"
echo "============================================================"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "[1/4] Installing XcodeGen via Homebrew..."
  brew install xcodegen
fi

echo "[2/4] Validating Info.plist & LaunchScreen.storyboard..."
plutil -lint Resources/Info.plist
ibtool --compile /tmp/SanctuaryLSCheck.storyboardc Resources/LaunchScreen.storyboard
rm -rf /tmp/SanctuaryLSCheck.storyboardc

echo "[3/4] Generating SanctuaryKeys88.xcodeproj..."
xcodegen generate

echo "[4/4] Compiling Release Native iOS .IPA..."
BUILD_OUT="$PWD/build/Release-iphoneos"
xcodebuild \
  -project SanctuaryKeys88.xcodeproj \
  -scheme SanctuaryKeys88 \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  CONFIGURATION_BUILD_DIR="$BUILD_OUT" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

test -d "$BUILD_OUT/SanctuaryKeys88.app"
test -d "$BUILD_OUT/SanctuaryKeys88.app/LaunchScreen.storyboardc"

rm -rf Payload SanctuaryKeys88-v6.0.3-Native-3ms-unsigned.ipa
mkdir -p Payload
cp -R "$BUILD_OUT/SanctuaryKeys88.app" Payload/
zip -qry SanctuaryKeys88-v6.0.3-Native-3ms-unsigned.ipa Payload
shasum -a 256 SanctuaryKeys88-v6.0.3-Native-3ms-unsigned.ipa > SanctuaryKeys88-v6.0.3-Native-3ms-unsigned.ipa.sha256

echo ""
echo "[SUCCESS] Built SanctuaryKeys88-v6.0.3-Native-3ms-unsigned.ipa"
echo "To deploy signed via USB directly from Xcode: open SanctuaryKeys88.xcodeproj"
