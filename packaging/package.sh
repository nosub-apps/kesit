#!/usr/bin/env bash
# Derlenmis uygulamayi dagitim dosyalarina cevirir, dist/ klasorune yazar.
# Kullanim: packaging/package.sh <linux|windows|macos|apk> <surum>
# apk icin hem genel hem de islemciye gore bolunmus derleme gerekir:
#   flutter build apk --release && flutter build apk --release --split-per-abi
set -euo pipefail

target="$1"
version="$2"
root="$(cd "$(dirname "$0")/.." && pwd)"
base="kesit-$version"
mkdir -p "$root/dist"
cd "$root"

case "$target" in
  linux)
    tar -czf "dist/$base-linux-x64.tar.gz" -C build/linux/x64/release/bundle .
    packaging/linux/appimage.sh "$version" "dist/$base-linux-x86_64.AppImage"
    ;;
  windows)
    (cd build/windows/x64/runner/Release && 7z a "$root/dist/$base-windows-x64.zip" . >/dev/null)
    iscc="/c/Program Files (x86)/Inno Setup 6/ISCC.exe"
    if [ ! -x "$iscc" ]; then
      choco install innosetup -y --no-progress >/dev/null
    fi
    "$iscc" //Q "//DAppVersion=$version" "//DOutputName=$base-windows-x64-setup" packaging/windows/kesit.iss
    ;;
  macos)
    packaging/macos/dmg.sh "dist/$base-macos.dmg"
    ;;
  apk)
    out=build/app/outputs/flutter-apk
    cp "$out/app-release.apk" "dist/$base-android.apk"
    for abi in arm64-v8a armeabi-v7a x86_64; do
      cp "$out/app-$abi-release.apk" "dist/$base-android-$abi.apk"
    done
    ;;
  *)
    echo "Bilinmeyen hedef: $target (linux, windows, macos ya da apk)"; exit 1
    ;;
esac
ls -la dist
