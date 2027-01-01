# UpgradeBeacon Privacy Policy

Last updated December 31, 2026

UpgradeBeacon compares your installed macOS version with Greenlight’s recommendations on your Mac. We receive no data from the app’s routine checks. The app has no accounts, analytics, advertising, or user tracking.

## What UpgradeBeacon saves on your Mac

- **macOS major version.** At startup and on each refresh, the app checks the installed version against the saved major version number. A major upgrade turns **Track Major Upgrades** back on.
- **Preferences.** The app remembers your choices for major upgrades, notifications, and the menu bar display, and whether it has offered to open at login.
- **Release information.** Each successful check replaces the cached versions, verdicts, links, check time, and feed identifier. The app keeps the last known verdict for each release to prevent duplicate alerts.

## What leaves your Mac

UpgradeBeacon retrieves release recommendations directly from [Greenlight](https://greenlightpush.com/about) over HTTPS. Greenlight receives your IP address and standard web request information.

Opening a verdict or clicking an alert tells Greenlight which release you selected. Links to Greenlight, GitHub, and seanwolabs.com open in your browser, where each site’s privacy practices apply.

## Your choices and data deletion

- **Feed checks.** Quit UpgradeBeacon to stop requests. Turn off **Launch at login** in the app’s Settings to keep it from restarting at sign-in.
- **Notifications.** Alerts are generated on your Mac. Revoke permission in **System Settings → Notifications → UpgradeBeacon** and clear existing alerts in Notification Center.
- **Local data.** Saved settings and verdicts remain until changed or cleared. Removing the app may leave its data behind.

To delete the app’s local data, quit UpgradeBeacon and follow both steps.

1. In Terminal, run `defaults delete com.seanwolabs.UpgradeBeacon` to clear settings, the saved major version, and verdict history.
2. In Finder, choose **Go → Go to Folder**, enter `~/Library/Application Support/com.seanwolabs.UpgradeBeacon/`, and delete `releases-v1.json`.

## Contact

If you email us, we receive your address, message, and any attachments through our email provider. We use and retain them only as long as needed to handle your request and meet legal obligations.

For privacy questions or to request access to or deletion of correspondence, contact [privacy@seanwolabs.com](mailto:privacy@seanwolabs.com). You can encrypt your email using our [public key](docs/seanwolabs.asc).

**Fingerprint**

```text
380C B64B C364 AA0F 15A3  DD75 1FEC 22AB 4187 E3E5
```

[View on keys.openpgp.org](https://keys.openpgp.org/vks/v1/by-fingerprint/380CB64BC364AA0F15A3DD751FEC22AB4187E3E5)
