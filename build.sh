#!/bin/bash
set -euo pipefail
version="$(xcodebuild -version)"
echo "$version"
grep -Eq '^Xcode 26([.]|$)' <<< "$version"
command -v xcodegen >/dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install xcodegen
xcodegen generate
xcodebuild -project SmartArchiveDesign.xcodeproj -scheme SmartArchiveDesign \
  -configuration Release -destination 'generic/platform=iOS' -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO CURRENT_PROJECT_VERSION="${GITHUB_RUN_NUMBER:-1}" build
app=build/DerivedData/Build/Products/Release-iphoneos/SmartArchiveDesign.app
test -x "$app/SmartArchiveDesign"
plutil -lint "$app/Info.plist"
test "$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")" = com.lukinish.smartarchdesign
mkdir -p build/Payload
ditto "$app" build/Payload/SmartArchiveDesign.app
(cd build && zip -qr ../SmartArchiveDesign.ipa Payload)
unzip -tq SmartArchiveDesign.ipa
