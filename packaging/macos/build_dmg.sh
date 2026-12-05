#!/usr/bin/env bash
# Packages build/macos/Build/Products/Release/Sysarch.app as a DMG.
#   flutter build macos --release && packaging/macos/build_dmg.sh [out-dir]
# Optional signing (Developer ID, decision D8):
#   MACOS_SIGN_IDENTITY="Developer ID Application: Name (TEAMID)"
# Optional notarization (needs signing):
#   APPLE_ID, APPLE_TEAM_ID, APPLE_APP_PASSWORD (app-specific password)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${1:-$ROOT/installation files}"
VERSION="$(grep '^version:' "$ROOT/pubspec.yaml" | sed 's/version: *//; s/+.*//')"
APP="$ROOT/build/macos/Build/Products/Release/Sysarch.app"
[ -d "$APP" ] || { echo "Build the macOS release app first"; exit 1; }

if [ -n "${MACOS_SIGN_IDENTITY:-}" ]; then
  codesign --deep --force --options runtime --timestamp \
    --entitlements "$ROOT/macos/Runner/Release.entitlements" \
    --sign "$MACOS_SIGN_IDENTITY" "$APP"
  codesign --verify --deep --strict "$APP"
else
  echo "MACOS_SIGN_IDENTITY not set: the DMG will be unsigned (Gatekeeper warns)."
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
mkdir -p "$OUT"
DMG="$OUT/Sysarch-${VERSION}.dmg"
rm -f "$DMG"
hdiutil create -volname "Sysarch" -srcfolder "$STAGE" -ov -format UDZO "$DMG"

if [ -n "${MACOS_SIGN_IDENTITY:-}" ]; then
  codesign --force --timestamp --sign "$MACOS_SIGN_IDENTITY" "$DMG"
  if [ -n "${APPLE_ID:-}" ] && [ -n "${APPLE_TEAM_ID:-}" ] && [ -n "${APPLE_APP_PASSWORD:-}" ]; then
    xcrun notarytool submit "$DMG" --apple-id "$APPLE_ID" \
      --team-id "$APPLE_TEAM_ID" --password "$APPLE_APP_PASSWORD" --wait
    xcrun stapler staple "$DMG"
  else
    echo "Apple notarization variables not set: skipping notarization."
  fi
fi
echo "Wrote $DMG"
