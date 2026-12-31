# UpgradeBeacon

**Know when to upgrade macOS.**

UpgradeBeacon is a native macOS menu bar app that shows [Greenlight](https://greenlightpush.com/) deployment recommendations for macOS updates and upgrades.

With **Track Major Upgrades** on, UpgradeBeacon tracks **Minor Updates** until a newer macOS generation appears in Greenlight, then switches to the latest major upgrade. Turn it off to keep tracking minor updates for your installed generation, including security and patch releases.

Choose **View Verdict** to read Greenlight’s recommendation for a release. When you’re up to date or Greenlight approves a newer release you’re tracking, the Mac window icon beside the gear opens **Software Update** in System Settings. Apple determines availability and compatibility. You decide whether to install.

Click the circular arrow beside the last check time to refresh Greenlight. Hover over the ⓘ beside a switch for help, or click it to show the explanation below the switch.

## Notifications and launch at login

The first successful check is silent. After that, UpgradeBeacon can notify you when Greenlight approves the release you’re tracking, including a new release approved while your Mac was offline. Pending and hold verdicts are silent. If Greenlight withdraws approval and later approves the same release again, you can receive another alert.

Click a notification to view Greenlight’s verdict for that release. You can change **Notifications** and **Launch at login** in UpgradeBeacon’s Settings. Both features respect macOS permissions.

When you enable **Launch at login**, macOS may ask for your password. macOS handles authentication directly. If you cancel, UpgradeBeacon won’t retry automatically.

## Development installation

Run `scripts/install.sh` from the repository root to build, install, and launch the debug app. The script replaces the existing copy of UpgradeBeacon in `/Applications`.

Use **`/Applications/UpgradeBeacon.app`** for everyday testing. On macOS 27, launching from a build directory can result in a separate saved menu bar position and inconsistent placement in Bartender.

See [Building UpgradeBeacon](docs/BUILD.md) for prerequisites, testing, and universal builds.

## Privacy and contact

Read the [Privacy Policy](PRIVACY.md) for details about local data, network requests, and how to contact us about privacy.

For help with UpgradeBeacon, contact [support@seanwolabs.com](mailto:support@seanwolabs.com). For development and licensing questions, contact [developer@seanwolabs.com](mailto:developer@seanwolabs.com). You can encrypt your email using our [public key](docs/seanwolabs.asc).

**Fingerprint**

```text
380C B64B C364 AA0F 15A3  DD75 1FEC 22AB 4187 E3E5
```

[View on keys.openpgp.org](https://keys.openpgp.org/vks/v1/by-fingerprint/380CB64BC364AA0F15A3DD751FEC22AB4187E3E5)

## License

UpgradeBeacon’s code is available under the [MIT License with Commons Clause v1.0](LICENSE). Greenlight’s recommendations and supporting content are excluded from this license.

---

UpgradeBeacon is an independent seanwo labs project. Powered by Greenlight.
