#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# != 1 || $1 != --readme ]]; then
    echo "Usage: demo/screenshots.sh --readme" >&2
    exit 2
fi
command -v cwebp >/dev/null || { echo "README screenshots require cwebp." >&2; exit 1; }

mkdir -p .build docs/images
work=$(mktemp -d "$PWD/.build/screenshots.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
cp demo/marketing/upgradebeacon.svg "$work/UpgradeBeacon.svg"

swift scripts/render-logo.swift
cp .build/UpgradeBeacon.iconset/icon_128x128.png "$work/AppIcon.png"

# Compile the real panels without the production entry point or DEBUG controls.
swiftc -swift-version 6 -parse-as-library \
    Sources/UpgradeBeacon/{Greenlight,Models,Notifications,Refresh,Services,Storage,Tracking,UI}/*.swift \
    demo/screenshots.swift demo/NotificationPreview.swift -o "$work/screenshots"
(cd "$work" && ./screenshots -AppleLanguages '(en)' -AppleLocale en_US)
for image in "$work"/*.screenshot.png "$work"/menu-*.png "$work"/notification*.png; do
    cwebp -quiet -lossless "$image" -o "${image%.png}.webp"
done
cp "$work"/*.webp docs/images/
