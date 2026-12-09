#!/bin/sh
# ./build.sh            -> build/Pomodoro.app + build/Pomodoro.dmg (Developer ID, for direct download)
# ./build.sh appstore   -> build/appstore/Pomodoro.pkg (sandboxed, for Mac App Store upload)
#   SIGN_ID="..."            signing identity (default: Developer ID Application if present, else Apple Development; "-" = ad-hoc)
#   NOTARY_PROFILE="name"    notarize + staple the DMG with a `xcrun notarytool store-credentials` profile
#   PROFILE=path             App Store provisioning profile (default: Pomodoro_AppStore.provisionprofile)
set -e
cd "$(dirname "$0")"

compile() { # universal binary (Apple silicon + Intel)
  mkdir -p "$1/Contents/MacOS" "$1/Contents/Resources"
  for a in arm64 x86_64; do
    swiftc -parse-as-library -O -Xlinker -dead_strip -target $a-apple-macos26.0 Pomodoro.swift -o build/Pomodoro-$a
    strip -x -S build/Pomodoro-$a # drop debug + local symbols (~55% of the binary)
  done
  lipo -create build/Pomodoro-arm64 build/Pomodoro-x86_64 -output "$1/Contents/MacOS/Pomodoro"
  rm build/Pomodoro-arm64 build/Pomodoro-x86_64
  cp Info.plist "$1/Contents/Info.plist"
  cp AppIcon.icns "$1/Contents/Resources/"
}

if [ "$1" = appstore ]; then
  PROFILE="${PROFILE:-Pomodoro_AppStore.provisionprofile}"
  [ -f "$PROFILE" ] || { echo "Missing provisioning profile: $PROFILE"; exit 1; }
  APP=build/appstore/Pomodoro.app
  rm -rf build/appstore && mkdir -p build/appstore
  compile "$APP"
  cp "$PROFILE" "$APP/Contents/embedded.provisionprofile"
  codesign --force --options runtime --timestamp --entitlements AppStore.entitlements \
    --sign "${SIGN_ID:-Apple Distribution}" "$APP"
  codesign --verify --strict --verbose "$APP"
  productbuild --component "$APP" /Applications \
    --sign "${INSTALLER_ID:-3rd Party Mac Developer Installer}" build/appstore/Pomodoro.pkg
  echo "Built build/appstore/Pomodoro.pkg"
  exit 0
fi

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
rm -rf "$APP" build/Pomodoro.dmg build/Pomodoro.zip
compile "$APP"
codesign --force --options runtime $TS --sign "$SIGN_ID" "$APP"
codesign --verify --verbose "$APP"

# DMG: app + /Applications shortcut for drag-to-install
mkdir -p build/dmg && cp -R "$APP" build/dmg/ && ln -s /Applications build/dmg/Applications
hdiutil create -quiet -volname Pomodoro -srcfolder build/dmg -format ULMO -ov build/Pomodoro.dmg
rm -rf build/dmg
codesign --force $TS --sign "$SIGN_ID" build/Pomodoro.dmg

if [ -n "$NOTARY_PROFILE" ]; then
  xcrun notarytool submit build/Pomodoro.dmg --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple build/Pomodoro.dmg
  xcrun stapler staple "$APP" # same ticket covers the app inside
  spctl -a -vv -t install build/Pomodoro.dmg
fi
echo "Built $APP and build/Pomodoro.dmg (signed: $SIGN_ID)"
