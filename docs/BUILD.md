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

Each build recreates the app bundle in the selected `dist` directory. It copies the transparent [Broadcast SVG](../demo/marketing/upgradebeacon.svg) into the app for the panel and About screen. AppKit renders the system icon on navy, and iconutil packages all ten sizes as `UpgradeBeacon.icns`. See the [marketing guide](../demo/marketing/README.md) for palette and export instructions.

## Check the universal package

```sh
scripts/package.sh
cd dist/release
shasum -a 256 -c UpgradeBeacon-v*.zip.sha256
```

The packaging script builds for Apple silicon and Intel, verifies the
architectures, signs the app ad hoc, and creates a ZIP and checksum locally.
Before signing, release builds strip debugging symbols from the staged executable
and stop if it still contains a `/Users/` path. Debug builds retain their symbols.
The version comes from `Sources/UpgradeBeacon/Resources/Info.plist`.
The package is unnotarized. Building it does not publish a release.

## Verify a download

Save the release ZIP and its matching `.sha256` file in Downloads. Before extracting the app, run these commands in Terminal. Replace `1.0.0` with the version you downloaded.

```sh
cd ~/Downloads
shasum -a 256 -c UpgradeBeacon-v1.0.0.zip.sha256
```

Look for `UpgradeBeacon-v1.0.0.zip: OK`. If verification fails, stop and check that both files came from the same release and kept their original names. A matching checksum confirms that the ZIP matches the published file. It cannot independently verify the publisher’s identity.

## README screenshots

See the [screenshot guide](../demo/README.md) to regenerate both appearances using the app’s SwiftUI views.

## Troubleshooting a generic notification icon

On macOS 27.3.1, notification banners showed a generic icon even though Finder
and System Settings showed the correct artwork. Reinstalling UpgradeBeacon and
resetting its notification permissions did not help.

On the affected Mac, quitting UpgradeBeacon, clearing the user's
`com.apple.iconservices` and `com.apple.iconservicesagent` caches, restarting
the user's IconServices agent and Notification Center, and rebooting restored
the icon. A fresh test notification confirmed the fix with the original
`com.seanwolabs.UpgradeBeacon` bundle ID and the same installed build.

The exact cause is unknown. These caches are shared across apps in the user
account. Keep this recovery step out of routine builds and installations.
