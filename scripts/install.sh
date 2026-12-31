#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -gt 1 || ! ${1-debug} =~ ^(debug|release)$ ]]; then
    echo "Usage: $0 [debug|release]" >&2
    exit 2
fi
configuration=${1-debug}
app=UpgradeBeacon.app
destination="/Applications/$app"
sourceApp="dist/$configuration/$app"
identifier=$(plutil -extract CFBundleIdentifier raw Sources/UpgradeBeacon/Resources/Info.plist)

bundle_id() {
    plutil -extract CFBundleIdentifier raw "$1/Contents/Info.plist"
}

if [[ -L "$destination" || ( -e "$destination" && $(bundle_id "$destination") != "$identifier" ) ]]; then
    echo "Refusing to replace $destination. Expected a regular app bundle with ID $identifier." >&2
    exit 1
fi

scripts/build.sh "$configuration"
staging=$(mktemp -d /Applications/.UpgradeBeacon.XXXXXXXX)
previous="$staging/Previous.app"
cleanup() {
    if [[ -e "$previous" ]]; then
        if [[ -e "$destination" ]]; then
            echo "Previous app retained at $previous" >&2
            return
        fi
        mv "$previous" "$destination" || return
    fi
    rm -rf "$staging"
}
trap cleanup EXIT

ditto "$sourceApp" "$staging/$app"
codesign --verify --strict --all-architectures "$staging/$app"
[[ $(bundle_id "$staging/$app") == "$identifier" ]]

# Quit by bundle ID so an instance running from dist/ releases its lock too.
pids=$(osascript -l JavaScript - "$identifier" <<'JXA'
ObjC.import("AppKit")
function run(argv) {
    const apps = $.NSRunningApplication.runningApplicationsWithBundleIdentifier(argv[0])
    const pids = []
    for (let i = 0; i < apps.count; i++) {
        const app = apps.objectAtIndex(i)
        pids.push(app.processIdentifier)
        if (!app.terminate) throw Error("UpgradeBeacon declined to quit.")
    }
    return pids.join(" ")
}
JXA
)
for pid in $pids; do
    for attempt in {1..50}; do
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.1
    done
    if kill -0 "$pid" 2>/dev/null; then
        echo "UpgradeBeacon is still running. Quit it and retry." >&2
        exit 1
    fi
done

if [[ -e "$destination" ]]; then mv "$destination" "$previous"; fi
mv "$staging/$app" "$destination"
if ! open "$destination"; then
    mv "$destination" "$staging/$app"
    exit 1
fi
if [[ -e "$previous" ]]; then rm -rf "$previous"; fi
echo "Launched $destination ($configuration)"
