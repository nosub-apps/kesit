#!/usr/bin/env bash
# Kullanim: packaging/macos/dmg.sh <cikti.dmg>
# Once: flutter build macos --release
set -euo pipefail

output="$1"
root="$(cd "$(dirname "$0")/../.." && pwd)"
app="$root/build/macos/Build/Products/Release/Kesit.app"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

if [ ! -d "$app" ]; then
  echo "macOS derlemesi bulunamadi: once 'flutter build macos --release' calistir."; exit 1
fi

# Kullanici uygulamayi yanindaki Applications kisayoluna surukleyerek kurar.
ditto "$app" "$work/Kesit.app"
ln -s /Applications "$work/Applications"
hdiutil create -volname Kesit -srcfolder "$work" -fs HFS+ -format UDZO -ov "$output"
