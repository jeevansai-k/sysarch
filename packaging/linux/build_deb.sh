#!/usr/bin/env bash
# Packages build/linux/x64/release/bundle as a .deb.
#   flutter build linux --release && packaging/linux/build_deb.sh <out-dir>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${1:-$ROOT/installation files}"
VERSION="$(grep '^version:' "$ROOT/pubspec.yaml" | sed 's/version: *//; s/+.*//')"
BUNDLE="$ROOT/build/linux/x64/release/bundle"
[ -x "$BUNDLE/sysarch" ] || { echo "Build the Linux release bundle first"; exit 1; }
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/DEBIAN" "$STAGE/opt/sysarch" "$STAGE/usr/bin" \
  "$STAGE/usr/share/applications" "$STAGE/usr/share/icons/hicolor/scalable/apps"
cp -a "$BUNDLE/." "$STAGE/opt/sysarch/"
ln -s /opt/sysarch/sysarch "$STAGE/usr/bin/sysarch"
cp "$ROOT/packaging/linux/dev.sysarch.app.desktop" "$STAGE/usr/share/applications/"
cp "$ROOT/packaging/linux/dev.sysarch.app.svg" "$STAGE/usr/share/icons/hicolor/scalable/apps/"
chmod -R u=rwX,go=rX "$STAGE"
SIZE_KB="$(du -sk "$STAGE/opt" | cut -f1)"
cat > "$STAGE/DEBIAN/control" <<CONTROL
Package: sysarch
Version: $VERSION
Section: education
Priority: optional
Architecture: amd64
Installed-Size: $SIZE_KB
Depends: libgtk-3-0t64 | libgtk-3-0, libglib2.0-0t64 | libglib2.0-0, libblkid1, liblzma5, libstdc++6
Maintainer: Sysarch Project <noreply@users.noreply.github.com>
Homepage: https://github.com/donnemartin/system-design-primer
Description: Offline system design learning app
 Lessons, spaced-repetition review cards and interview practice adapted
 from The System Design Primer by Donne Martin (CC BY 4.0).
CONTROL
mkdir -p "$OUT"
dpkg-deb --build --root-owner-group "$STAGE" "$OUT/sysarch_${VERSION}_amd64.deb"
