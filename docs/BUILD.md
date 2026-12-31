# Building UpgradeBeacon

Use macOS with the Apple Command Line Tools and Swift 6. The current build
has been verified with Swift 6.4.4. Run these commands from the repository root.

## Test and run locally

```sh
swift test
scripts/install.sh
```

The installer builds for the current architecture in `dist/debug`, verifies the
staged app, asks any running copy to quit, replaces `/Applications/UpgradeBeacon.app`,
and launches it. Your account needs permission to write to `/Applications`.
The installer leaves preferences and cached releases in place.

Use the installed copy consistently. On macOS 27, switching between the build
directory and `/Applications` can change the position macOS remembers for the
menu bar item. The same behavior can affect Bartender layouts.

Use `scripts/install.sh release` to install the universal build from `dist/release`.
To build without installing or launching, use `scripts/build.sh` or
`scripts/build.sh release`. Choose **Settings → Quit UpgradeBeacon** to quit manually.

In debug builds, use **Settings → Debug → Send Test Notification** to test delivery and the verdict link without changing tracking history. Enable notifications first. Release builds omit the Debug page.

The build copies the transparent [Broadcast SVG](../demo/marketing/upgradebeacon.svg) into the app for the panel and About screen. AppKit renders the system icon on navy, and iconutil packages all ten sizes as UpgradeBeacon.icns. See the [marketing guide](../demo/marketing/README.md) for palette and export instructions.

## Check the universal package

```sh
scripts/package.sh
cd dist/release
shasum -a 256 -c UpgradeBeacon-v*.zip.sha256
```

The packaging script builds for Apple silicon and Intel, verifies the
architectures, signs the app ad hoc, and creates a ZIP and checksum locally.
The version comes from `Sources/UpgradeBeacon/Resources/Info.plist`.
The package is unnotarized. Building it does not publish a release.
