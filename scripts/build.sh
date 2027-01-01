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
icon=$(plutil -extract CFBundleIconFile raw "$plist")
swift scripts/render-logo.swift
# Rebuild only the generated bundle so obsolete resources cannot survive a rebuild.
if [[ -L dist || -L "dist/$configuration" ]]; then
    echo "Refusing to replace a build through a symlink." >&2
    exit 1
fi
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp demo/marketing/upgradebeacon.svg "$app/Contents/Resources/UpgradeBeacon.svg"
iconutil -c icns .build/UpgradeBeacon.iconset -o "$app/Contents/Resources/$icon"
cp "$plist" "$app/Contents/Info.plist"
executable="$app/Contents/MacOS/UpgradeBeacon"
cp "$binary" "$executable"
if [[ "$configuration" == release ]]; then
    # Remove debug paths from the staged copy before signing the bundle.
    xcrun strip -S "$executable"
    if LC_ALL=C grep -aFq '/Users/' "$executable"; then
        echo "Release executable contains a local user path. Build stopped." >&2
        exit 1
    else
        # Only grep's no-match status is safe to accept.
        [[ $? == 1 ]] || exit 1
    fi
fi
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --all-architectures "$app"
echo "Built $app"
