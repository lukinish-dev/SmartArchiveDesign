#!/bin/bash
set -euo pipefail

compile() {
  xcodebuild -project SmartArchiveDesign.xcodeproj -target SmartArchiveDesign \
    -configuration Release -sdk iphoneos CODE_SIGNING_ALLOWED=NO \
    CONFIGURATION_BUILD_DIR="$PWD/build" CURRENT_PROJECT_VERSION="${GITHUB_RUN_NUMBER:-1}" build
}

package() {
  local app=build/SmartArchiveDesign.app
  test -x "$app/SmartArchiveDesign"
  plutil -lint "$app/Info.plist"
  test "$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")" = com.lukinish.smartarchdesign
  local stage
  stage=$(mktemp -d)
  mkdir "$stage/Payload"
  ditto "$app" "$stage/Payload/SmartArchiveDesign.app"
  ditto -c -k --keepParent "$stage/Payload" SmartArchiveDesign.ipa
  unzip -tq SmartArchiveDesign.ipa
  unzip -Z1 SmartArchiveDesign.ipa | grep -Fx Payload/SmartArchiveDesign.app/SmartArchiveDesign
}

case "${1:-all}" in
  compile) compile ;;
  package) package ;;
  all) compile; package ;;
  *) exit 2 ;;
esac
