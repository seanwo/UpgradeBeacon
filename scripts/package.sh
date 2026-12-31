#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

scripts/build.sh release
cd dist/release
app=UpgradeBeacon.app
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
archive="UpgradeBeacon-v$version.zip"
ditto -c -k --keepParent "$app" "$archive"
shasum -a 256 "$archive" > "$archive.sha256"
shasum -a 256 -c "$archive.sha256"
