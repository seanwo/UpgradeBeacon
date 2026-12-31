#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

configuration=${1:-debug}
case "$configuration" in
    debug) architectures=("$(uname -m)") ;;
    release) architectures=(arm64 x86_64) ;;
    *) echo "Usage: $0 [debug|release]" >&2; exit 2 ;;
esac

plist=Sources/UpgradeBeacon/Resources/Info.plist
plutil -lint "$plist"
options=(-c "$configuration")
for arch in "${architectures[@]}"; do
    options+=(--arch "$arch")
done
swift build "${options[@]}"
binary="$(swift build "${options[@]}" --show-bin-path)/UpgradeBeacon"
for arch in "${architectures[@]}"; do
    lipo "$binary" -verify_arch "$arch"
done

app="dist/$configuration/UpgradeBeacon.app"
mkdir -p "$app/Contents/MacOS"
cp "$plist" "$app/Contents/Info.plist"
cp "$binary" "$app/Contents/MacOS/UpgradeBeacon"
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --all-architectures "$app"
echo "Built $app"
