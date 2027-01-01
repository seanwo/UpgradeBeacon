# UpgradeBeacon

*macOS Update & Upgrade Tracking*

**Know when to upgrade macOS.**

UpgradeBeacon puts [Greenlight’s](https://greenlightpush.com/about) recommendations in your Mac’s menu bar. See which release you’re tracking, read the verdict, and get a notification when Greenlight recommends installing it.

![macOS — Alpha](docs/images/status/alpha.svg)

## How it works

Click the menu bar dot to see your installed version and the latest releases. The row marked **✓ Tracking** controls the menu bar indicator and notifications.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/main.dark.screenshot.webp">
    <img src="docs/images/main.screenshot.webp" width="48%" align="top" alt="UpgradeBeacon tracking an approved major upgrade while the installed macOS version is up to date on its current release line">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/settings.dark.screenshot.webp">
    <img src="docs/images/settings.screenshot.webp" width="48%" align="top" alt="UpgradeBeacon Settings with notifications and the menu bar version enabled, and launch at login off">
  </picture>
</p>

*Example with macOS 26.7 installed and macOS 27.0 available. Verdicts are simulated.*

With **Track Major Upgrades** on, UpgradeBeacon follows the newest major version when one is available. Until then, it tracks **Minor Updates** for your installed version. Turn the switch off to track only updates for your current major version.

For example, if you’re running macOS 26, you can follow updates to macOS 26 even when macOS 27 is available. After you install a new major version, **Track Major Upgrades** turns back on.

### Menu bar indicators

These examples are simulated. Turn off **Show version in menu bar** in Settings to see just the circle.

| Menu bar | Status | What it means |
| --- | --- | --- |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/menu-approved.dark.webp"><img src="docs/images/menu-approved.webp" width="72" alt="Green dot, 27.0"></picture> | **Approved** | Greenlight recommends installing the tracked release. |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/menu-pending.dark.webp"><img src="docs/images/menu-pending.webp" width="72" alt="Yellow dot, 27.0"></picture> | **Pending** | Greenlight hasn’t issued a final verdict. |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/menu-hold.dark.webp"><img src="docs/images/menu-hold.webp" width="72" alt="Red dot, 27.0"></picture> | **Not recommended** | Greenlight recommends waiting. |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/menu-current.dark.webp"><img src="docs/images/menu-current.webp" width="72" alt="Gray dot, 26.7"></picture> | **Up to date** | You’re running the latest release on the tracked line. |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/menu-cached.dark.webp"><img src="docs/images/menu-cached.webp" width="72" alt="Hollow circle, 27.0"></picture> | **Last known release** | The version is cached. UpgradeBeacon can’t confirm its current verdict. |
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/menu-unavailable.dark.webp"><img src="docs/images/menu-unavailable.webp" width="72" alt="Hollow circle, dash"></picture> | **Unavailable** | UpgradeBeacon has no version to show yet or can’t interpret the verdict. |

*Pending and Not recommended are previews. Their Greenlight feed formats haven’t been verified, so unrecognized verdicts appear as Unavailable.*

Choose **View Verdict** to read Greenlight’s reasoning. When the tracked release is approved or you’re up to date, the Mac window icon beside the gear opens **System Settings → General → Software Update**. Check there for updates available to your Mac. You decide whether to install them.

UpgradeBeacon checks at launch, about once an hour, and after waking or reconnecting. Click the circular arrow beside the last check time to refresh. If a check fails, the panel labels cached results **Last known releases**.

### Approval notifications

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/notification.dark.webp">
    <img src="docs/images/notification.webp" width="360" alt="macOS 27.0 approved. Greenlight now recommends this upgrade.">
  </picture>
  <br>
  <em>Simulated notification. Click the alert to read Greenlight’s verdict.</em>
</p>

## Install

UpgradeBeacon requires **macOS 14 Sonoma or later** and supports Apple silicon and Intel Macs.

1. Download the **UpgradeBeacon ZIP** and matching `.sha256` file from the [latest release](https://github.com/seanwo/UpgradeBeacon/releases/latest). The app archive is named `UpgradeBeacon-vX.Y.Z.zip`.
2. [Verify the download](docs/BUILD.md#verify-a-download), extract the ZIP, and drag **UpgradeBeacon.app** to **Applications**.
3. Open UpgradeBeacon from Applications. Look for the dot in the menu bar. The app has no Dock icon.

The app is ad hoc signed and hasn’t been notarized by Apple. If macOS can’t verify the developer, follow [Apple’s guidance for opening a trusted app](https://support.apple.com/en-us/102445). Only proceed if you trust the source and have verified the download. After trying to open the app, go to **System Settings → Privacy & Security → Open Anyway** and confirm. If macOS reports damage or malware, stop. On a managed Mac, contact your administrator if approval is unavailable.

## Settings

Click the gear to open Settings. Hover over an ⓘ for help or click it to expand the explanation.

- **Notifications** — Allow notifications in macOS to receive approval alerts. The first successful check is silent. After that, a newly approved release can trigger an alert even if it first appeared while your Mac was offline. Click the alert to read the verdict.
- **Launch at login** — Choose whether UpgradeBeacon opens when you sign in. macOS may ask you to authenticate. You can change your choice at any time.
- **Show version in menu bar** — Turn this off to show just the dot.

## Update or uninstall

To update UpgradeBeacon itself, check **Settings → About → Release History**. Quit UpgradeBeacon, replace the copy in Applications, and reopen it. Your preferences and cached releases stay on your Mac. UpgradeBeacon doesn’t check for or install app updates automatically.

To uninstall, turn off **Launch at login**, choose **Settings → Quit UpgradeBeacon**, and move the app to the Trash. You can also [remove saved preferences and cached releases](PRIVACY.md#your-choices-and-data-deletion).

## Privacy & Security

UpgradeBeacon reads your macOS version locally and checks Greenlight’s public feed directly. No account is required. The app has no analytics, advertising, or tracking. See the [Privacy Policy](PRIVACY.md) for details about network requests, local storage, and your choices.

## Reporting issues

Report bugs or suggest improvements through [GitHub Issues](https://github.com/seanwo/UpgradeBeacon/issues). Include your macOS version and the UpgradeBeacon version shown in **Settings → About**. Remove personal information from screenshots and logs before sharing them.

## Contact

For development and licensing questions, contact [developer@seanwolabs.com](mailto:developer@seanwolabs.com). You can encrypt your email using our [public key](docs/seanwolabs.asc).

**Fingerprint**

```text
380C B64B C364 AA0F 15A3  DD75 1FEC 22AB 4187 E3E5
```

[View on keys.openpgp.org](https://keys.openpgp.org/vks/v1/by-fingerprint/380CB64BC364AA0F15A3DD751FEC22AB4187E3E5)

## License

UpgradeBeacon is available under the [MIT License](https://opensource.org/license/mit) with the [Commons Clause v1.0](https://commonsclause.com/). You need [separate permission](mailto:developer@seanwolabs.com) to sell UpgradeBeacon or offer a paid product or service whose value comes entirely or substantially from its functionality.

See [LICENSE](LICENSE) for the full terms. The license covers UpgradeBeacon’s code. It excludes Greenlight’s recommendations and reports.

---

**Powered by [Greenlight](https://greenlightpush.com/about).** UpgradeBeacon is an independent project and is not affiliated with or endorsed by Greenlight.
