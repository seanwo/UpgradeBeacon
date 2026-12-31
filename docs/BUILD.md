# Building UpgradeBeacon

Use macOS with the Apple Command Line Tools and Swift 6. The current build
has been verified with Swift 6.4.4. Run these commands from the repository root.

## Test and run locally

```sh
swift test
scripts/build.sh
open dist/debug/UpgradeBeacon.app
```

The debug build targets the current architecture. Click the hollow circle and
dash in the menu bar to open the panel. Choose **Quit UpgradeBeacon** before
launching another build. The app allows one instance per user.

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
