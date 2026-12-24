#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
dir=$(mktemp -d "${TMPDIR:-/tmp}/NiniNative.XXXXXXXX")
app="$dir/小妮妮 Swift.app"
c="$app/Contents"
r="$c/Resources"
mkdir -p "$r" "$c/MacOS" "$dir/Nini.iconset" dist
modules="${SWIFT_MODULE_CACHE_PATH:-$PWD/dist/cache}"
for arch in arm64 x86_64; do
 swiftc -O -module-cache-path "$modules" -target "$arch-apple-macos13.0" swift/main.swift swift/Watch.swift -o "$dir/$arch"
done
lipo -create "$dir/arm64" "$dir/x86_64" -output "$c/MacOS/NiniSwift"
swift -module-cache-path "$modules" icon.swift "$dir/Nini.iconset"
iconutil -c icns "$dir/Nini.iconset" -o "$r/Nini.icns"
cp -X "$dir/Nini.iconset/icon_32x32.png" "$r/tray.png"
cp -X duo/duo.webp app/pet/spritesheet.webp app/THIRD_PARTY.txt "$r/"
cp -X LICENSE "$r/NINI-LICENSE.txt"
cp -X NOTICE.md "$r/"
cp -X swift/Info.plist "$c/"
codesign -f -s - "$app"
codesign --verify --strict "$app"
ditto -c -k --norsrc --keepParent "$app" dist/Nini-Swift-Mac.zip
echo "$app"
