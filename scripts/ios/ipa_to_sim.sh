#!/usr/bin/env bash
# Turns a prebuilt iOS app into a Simulator .app, without rebuilding it.
# Usage: bash scripts/ios/ipa_to_sim.sh <input> <output dir>
#   <input>: a .ipa (device build), a .zip / .tar.gz holding a .app, or a .app folder.
# A Simulator .app is used as is. A device (iPhoneOS) build is converted: every
# arm64 Mach-O is re-tagged for the iOS Simulator platform (vtool), extra slices
# are dropped, and the bundle is re-signed ad hoc. This works on Apple Silicon
# Macs for release / profile (AOT) Flutter builds. It is best effort: a debug
# Flutter build, an App Store (encrypted) build or a binary without an arm64
# slice cannot run this way, and features that need real entitlements (push,
# Sign in with Apple, keychain groups) may fail on the Simulator.
# Prints the path of the resulting .app on the last line.
set -euo pipefail
IN=$1; OUT=$2
mkdir -p "$OUT"; WORK=$(mktemp -d)
case "$IN" in
  *.ipa|*.zip) unzip -q "$IN" -d "$WORK" ;;
  *.tar.gz|*.tgz) tar xzf "$IN" -C "$WORK" ;;
  *.app) cp -R "$IN" "$WORK/" ;;
  *) echo "::error::Unsupported iOS app file: $IN (use .ipa, .zip, .tar.gz or .app)" >&2; exit 1 ;;
esac
APP=$(find "$WORK" -maxdepth 3 -name '*.app' -type d | head -1)
[ -n "$APP" ] || { echo "::error::No .app inside $IN" >&2; exit 1; }
PL="$APP/Info.plist"
PLATFORMS=$(plutil -extract CFBundleSupportedPlatforms json -o - "$PL" 2>/dev/null || echo '[]')

if ! echo "$PLATFORMS" | grep -q iPhoneOS; then
  echo "Simulator build: used as is" >&2
else
  echo "Device build: converting it for the Simulator" >&2
  if [ -f "$APP/Frameworks/App.framework/flutter_assets/kernel_blob.bin" ]; then
    echo "::error::This is a Flutter DEBUG device build: it cannot run on the Simulator. Upload a release or profile IPA, or a Simulator .app" >&2; exit 1
  fi
  MINOS=$(plutil -extract MinimumOSVersion raw -o - "$PL" 2>/dev/null || echo 15.0)
  SDK=$(xcrun --sdk iphonesimulator --show-sdk-version)
  # Every Mach-O file of the bundle (app binary, frameworks, dylibs, extensions)
  while IFS= read -r -d '' f; do
    file -b "$f" | grep -q 'Mach-O' || continue
    if lipo -info "$f" 2>/dev/null | grep -q 'are:'; then   # fat: keep arm64 only
      lipo "$f" -thin arm64 -output "$f.thin" 2>/dev/null || { echo "::error::No arm64 slice in ${f#" >&2$APP"/}"; exit 1; }
      mv "$f.thin" "$f"
    fi
    if otool -l "$f" | grep -q LC_ENCRYPTION_INFO_64 && otool -l "$f" | grep -A4 LC_ENCRYPTION_INFO_64 | grep -q 'cryptid 1'; then
      echo "::error::${f#" >&2$APP"/} is encrypted (App Store build): upload an Ad Hoc / Development IPA instead"; exit 1
    fi
    xcrun vtool -set-build-version iossim "$MINOS" "$SDK" -replace -output "$f" "$f" >/dev/null 2>&1 \
      || { echo "::error::vtool could not convert ${f#" >&2$APP"/}"; exit 1; }
  done < <(find "$APP" -type f -print0)
  # Simulator platform, no device-only keys
  plutil -replace CFBundleSupportedPlatforms -json '["iPhoneSimulator"]' "$PL"
  plutil -remove UIRequiredDeviceCapabilities "$PL" 2>/dev/null || true
  rm -f "$APP/embedded.mobileprovision"
  # Re-sign ad hoc, innermost first (frameworks and extensions, then the app)
  find "$APP" -name _CodeSignature -type d -prune -exec rm -rf {} +
  find "$APP" -depth \( -name '*.framework' -o -name '*.dylib' -o -name '*.appex' \) -print0 \
    | while IFS= read -r -d '' b; do codesign -f -s - "$b" >/dev/null 2>&1 || true; done
  codesign -f -s - "$APP" >/dev/null
fi
rm -rf "$OUT/$(basename "$APP")"; mv "$APP" "$OUT/"; rm -rf "$WORK"
echo "$OUT/$(basename "$APP")"
