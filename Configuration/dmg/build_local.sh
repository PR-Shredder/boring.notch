#!/usr/bin/env bash
# Builds this fork for Intel and Apple Silicon: build/NotSoBoringNotch.dmg. Needs Xcode 26 or later.
# Signed "ad hoc", so no Apple account is needed or ends up in the app. macOS blocks the first launch.
set -euo pipefail
cd "$(dirname "$0")/../.."

# The hardened runtime refuses to load ad hoc signed frameworks, so it has to be off.
xcodebuild build -project boringNotch.xcodeproj -scheme boringNotch -configuration Release \
  -destination "generic/platform=macOS" -derivedDataPath build/xcode \
  -skipPackagePluginValidation -skipMacroValidation \
  ONLY_ACTIVE_ARCH=NO ENABLE_HARDENED_RUNTIME=NO \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=- "CODE_SIGN_IDENTITY[sdk=macosx*]=-" DEVELOPMENT_TEAM=

app="build/xcode/Build/Products/Release/Boring Notch.app"
codesign --verify --deep --strict "$app"
lipo "$app/Contents/MacOS/Boring Notch" -verify_arch arm64 x86_64

rm -rf build/dmg
mkdir -p build/dmg
ditto "$app" "build/dmg/Boring Notch.app"
ln -s /Applications build/dmg/Applications
hdiutil create -ov -volname NotSoBoringNotch -srcfolder build/dmg -format UDZO build/NotSoBoringNotch.dmg
