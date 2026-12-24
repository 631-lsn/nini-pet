#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
for script in Install*.command build.sh swift/build.sh; do bash -n "$script"; done
plutil -lint swift/Info.plist
for file in app/*.js app/*.cjs; do node --check "$file"; done
node tests/test.mjs
mkdir -p dist
swiftc -module-cache-path "$PWD/dist/test-cache" tests/native.swift swift/Watch.swift -o dist/native-test
dist/native-test
