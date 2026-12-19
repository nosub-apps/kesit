#!/usr/bin/env bash
# Kullanim: packaging/linux/appimage.sh <surum> <cikti.AppImage>
# Once: flutter build linux --release
set -euo pipefail

version="$1"
output="$2"
root="$(cd "$(dirname "$0")/../.." && pwd)"
bundle="$root/build/linux/x64/release/bundle"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

if [ ! -x "$bundle/kesit" ]; then
  echo "Linux derlemesi bulunamadi: once 'flutter build linux --release' calistir."; exit 1
fi

appdir="$work/Kesit.AppDir"
mkdir -p "$appdir/usr/lib/kesit"
cp -a "$bundle/." "$appdir/usr/lib/kesit/"
cp "$root/packaging/linux/AppRun" "$appdir/AppRun"
cp "$root/packaging/linux/kesit.desktop" "$appdir/kesit.desktop"
cp "$root/linux/runner/app_icon.png" "$appdir/kesit.png"

tool="$work/appimagetool"
curl -fsSL -o "$tool" \
  https://github.com/AppImage/appimagetool/releases/download/1.9.0/appimagetool-x86_64.AppImage
chmod +x "$tool"

# CI makinelerinde FUSE olmayabilir; arac kendini acip calisir.
ARCH=x86_64 VERSION="$version" APPIMAGE_EXTRACT_AND_RUN=1 "$tool" --no-appstream "$appdir" "$output"
