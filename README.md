# UpgradeBeacon

**Know when to upgrade macOS.**

UpgradeBeacon is a native macOS menu bar app that shows [Greenlight](https://greenlightpush.com/) deployment recommendations for macOS updates and upgrades.

With **Track Major Upgrades** on, UpgradeBeacon tracks **Minor Updates** until a newer macOS generation appears in Greenlight, then switches to the latest major upgrade. Turn it off to keep tracking minor updates for your installed generation, including security and patch releases.

## Notifications and launch at login

The first successful check is silent. After that, UpgradeBeacon can notify you when Greenlight approves the release you’re tracking, including a new release approved while your Mac was offline. Pending and hold verdicts are silent. If Greenlight withdraws approval and later approves the same release again, you can receive another alert.

Click a notification to open the original report. You can change **Notifications** and **Launch at login** in UpgradeBeacon’s Settings. Both features respect macOS permissions.

When you enable **Launch at login**, macOS may ask for your password. macOS handles authentication directly. If you cancel, UpgradeBeacon won’t retry automatically.

## Development installation

Run `scripts/install.sh` from the repository root to build, install, and launch the debug app. The script replaces the existing copy of UpgradeBeacon in `/Applications`.

Use **`/Applications/UpgradeBeacon.app`** for everyday testing. On macOS 27, launching from a build directory can result in a separate saved menu bar position and inconsistent placement in Bartender.

See [Building UpgradeBeacon](docs/BUILD.md) for prerequisites, testing, and universal builds.

UpgradeBeacon is an independent seanwo labs project. Powered by Greenlight.
