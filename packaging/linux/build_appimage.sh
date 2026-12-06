#!/usr/bin/env bash
# Packages build/linux/x64/release/bundle as an AppImage.
#   packaging/linux/build_appimage.sh /path/to/appimagetool-x86_64.AppImage [out-dir]
set -euo pipefail
TOOL="${1:-}"
[ -n "$TOOL" ] && [ -x "$TOOL" ] || { echo "error: appimagetool not found or not executable: ${TOOL:-<none>}" >&2; exit 1; }
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${2:-$ROOT/installation files}"
VERSION="$(grep '^version:' "$ROOT/pubspec.yaml" | sed 's/version: *//; s/+.*//')"
BUNDLE="$ROOT/build/linux/x64/release/bundle"
[ -x "$BUNDLE/sysarch" ] || { echo "Build the Linux release bundle first"; exit 1; }
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APPDIR="$WORK/Sysarch.AppDir"
mkdir -p "$APPDIR"
cp -a "$BUNDLE/." "$APPDIR/"
cp "$ROOT/packaging/linux/dev.sysarch.app.desktop" "$APPDIR/"
cp "$ROOT/packaging/linux/dev.sysarch.app.svg" "$APPDIR/"
cp "$ROOT/packaging/linux/dev.sysarch.app.svg" "$APPDIR/.DirIcon"
cat > "$APPDIR/AppRun" <<'RUN'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/sysarch" "$@"
RUN
chmod +x "$APPDIR/AppRun"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)" # absolute: the next line changes directory
cd "$WORK"
APPIMAGE_EXTRACT_AND_RUN=1 ARCH=x86_64 "$TOOL" --no-appstream "$APPDIR" "$OUT/Sysarch-${VERSION}-x86_64.AppImage"
