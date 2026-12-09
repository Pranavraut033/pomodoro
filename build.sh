#!/bin/sh
# Builds and signs build/Pomodoro.app. Override identity: SIGN_ID="..." ./build.sh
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
echo "Built $APP"
