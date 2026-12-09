#!/bin/sh
# Builds and signs build/Pomodoro.app, then packs build/Pomodoro.dmg.
#   SIGN_ID="..."            signing identity (default: Developer ID Application if present, else Apple Development; "-" = ad-hoc)
#   NOTARY_PROFILE="name"    notarize + staple the DMG with a `xcrun notarytool store-credentials` profile
set -e
cd "$(dirname "$0")"
if [ -z "$SIGN_ID" ]; then
  if security find-identity -v -p codesigning | grep -q "Developer ID Application"; then
    SIGN_ID="Developer ID Application"
  else
    SIGN_ID="Apple Development"
  fi
fi
TS=--timestamp=none
[ -n "$NOTARY_PROFILE" ] && TS=--timestamp # notarization requires a secure timestamp
APP=build/Pomodoro.app
rm -rf build && mkdir -p "$APP/Contents/MacOS"
swiftc -parse-as-library -O Pomodoro.swift -o "$APP/Contents/MacOS/Pomodoro"
cp Info.plist "$APP/Contents/Info.plist"
mkdir -p "$APP/Contents/Resources" && cp AppIcon.icns "$APP/Contents/Resources/"
codesign --force --options runtime $TS --sign "$SIGN_ID" "$APP"
codesign --verify --verbose "$APP"

# DMG: app + /Applications shortcut for drag-to-install
mkdir -p build/dmg && cp -R "$APP" build/dmg/ && ln -s /Applications build/dmg/Applications
hdiutil create -quiet -volname Pomodoro -srcfolder build/dmg -format UDZO -ov build/Pomodoro.dmg
rm -rf build/dmg
codesign --force $TS --sign "$SIGN_ID" build/Pomodoro.dmg

if [ -n "$NOTARY_PROFILE" ]; then
  xcrun notarytool submit build/Pomodoro.dmg --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple build/Pomodoro.dmg
  xcrun stapler staple "$APP" # same ticket covers the app inside
  spctl -a -vv -t install build/Pomodoro.dmg
fi
echo "Built $APP and build/Pomodoro.dmg (signed: $SIGN_ID)"
