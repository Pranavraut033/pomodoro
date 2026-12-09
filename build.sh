#!/bin/sh
# Builds and signs build/Pomodoro.app, then packs build/Pomodoro.dmg. Override identity: SIGN_ID="..." ./build.sh
set -e
cd "$(dirname "$0")"
SIGN_ID="${SIGN_ID:-Apple Development}"
APP=build/Pomodoro.app
rm -rf build && mkdir -p "$APP/Contents/MacOS"
swiftc -parse-as-library -O Pomodoro.swift -o "$APP/Contents/MacOS/Pomodoro"
cp Info.plist "$APP/Contents/Info.plist"
mkdir -p "$APP/Contents/Resources" && cp AppIcon.icns "$APP/Contents/Resources/"
codesign --force --options runtime --timestamp=none --sign "$SIGN_ID" "$APP"
codesign --verify --verbose "$APP"
# DMG: app + /Applications shortcut for drag-to-install
mkdir -p build/dmg && cp -R "$APP" build/dmg/ && ln -s /Applications build/dmg/Applications
hdiutil create -quiet -volname Pomodoro -srcfolder build/dmg -format UDZO -ov build/Pomodoro.dmg
rm -rf build/dmg
codesign --force --timestamp=none --sign "$SIGN_ID" build/Pomodoro.dmg
echo "Built $APP and build/Pomodoro.dmg"
