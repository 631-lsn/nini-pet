#!/bin/bash
set -eu
cd "$(dirname "$0")"
arch="${1:-$(uname -m)}"
case "$arch" in
  arm64) sha=4b70082b29acbb746d1a0d4f20290ca7f988f2c07a29a2082b2b3b88bac79b1e ;;
  x86_64|x64) arch=x64; sha=5f24b6b10fdc4c40ca1ff4927cc4f7f29a3743f63230a4970d10c282f5b8ab2f ;;
  *) exit 2;;
esac
cache="${NINI_CACHE:-$PWD/dist}"
mkdir -p "$cache"
file="electron-v45.8.2-darwin-$arch.zip"
if [[ ! -f "$cache/$file" ]]; then
  curl -fL --retry 2 "https://github.com/electron/electron/releases/download/v45.8.2/$file" -o "$cache/$file"
fi
[[ "$(shasum -a 256 "$cache/$file" | cut -c1-64)" = "$sha" ]]
stage="$(mktemp -d "${TMPDIR:-/tmp}/NiniBuild.XXXXXXXX")"
ditto -x -k "$cache/$file" "$stage"
bundle="$stage/小妮妮.app"
mv "$stage/Electron.app" "$bundle"
c="$bundle/Contents"
r="$c/Resources"
mv "$r/default_app.asar" "$stage/unused.asar"
cp -RX app "$r/app"
cp -X LICENSE "$r/NINI-LICENSE.txt"
cp -X NOTICE.md "$r/"
cp "$stage/LICENSE" "$stage/LICENSES.chromium.html" "$r/"
mkdir "$stage/Nini.iconset"
swift -module-cache-path "$cache/swift-modules" icon.swift "$stage/Nini.iconset"
iconutil -c icns "$stage/Nini.iconset" -o "$r/Nini.icns"
cp "$stage/Nini.iconset/icon_32x32.png" "$r/app/tray.png"
plutil -replace CFBundleIconFile -string Nini.icns "$c/Info.plist"
plutil -replace CFBundleIdentifier -string io.github.631-lsn.ninipet "$c/Info.plist"
plutil -replace CFBundleName -string 小妮妮 "$c/Info.plist"
plutil -replace CFBundleDisplayName -string 小妮妮 "$c/Info.plist"
plutil -replace CFBundleShortVersionString -string 1.0.0 "$c/Info.plist"
plutil -replace CFBundleVersion -string 1.0.0 "$c/Info.plist"
plutil -insert LSUIElement -bool YES "$c/Info.plist"
plutil -remove ElectronAsarIntegrity "$c/Info.plist"
xattr -rd com.apple.FinderInfo "$bundle" 2>/dev/null || true
xattr -rd com.apple.ResourceFork "$bundle" 2>/dev/null || true
codesign --force --deep --sign - "$bundle"
codesign --verify --deep --strict "$bundle"
ditto -c -k --norsrc --keepParent "$bundle" "$cache/Nini-Mac-$arch.zip"
echo "$bundle"
