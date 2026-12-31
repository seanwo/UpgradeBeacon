# UpgradeBeacon

**Know when to upgrade macOS.**

UpgradeBeacon is a native macOS menu bar app that shows [Greenlight](https://greenlightpush.com/) deployment recommendations for macOS updates and upgrades.

## Development installation

Run `scripts/install.sh` from the repository root to build, install, and launch the debug app. The script replaces the existing copy of UpgradeBeacon in `/Applications`.

Use **`/Applications/UpgradeBeacon.app`** for everyday testing. On macOS 27, launching from a build directory can result in a separate saved menu bar position and inconsistent placement in Bartender.

See [Building UpgradeBeacon](docs/BUILD.md) for prerequisites, testing, and universal builds.

UpgradeBeacon is an independent seanwo labs project. Powered by Greenlight.
