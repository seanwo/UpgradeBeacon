# UpgradeBeacon Privacy Policy

Last updated December 31, 2026

UpgradeBeacon is a macOS menu bar app from seanwo labs. It compares the macOS version on your Mac with public recommendations from Greenlight. You can use the app without an account. We don’t run a backend for UpgradeBeacon, sell personal information, track you across apps or websites, or include analytics, ads, or third-party tracking SDKs.

## What stays on your Mac

- **macOS version.** UpgradeBeacon reads your installed version to identify relevant releases. It remembers the last major version so it can reset major upgrade tracking after an upgrade.
- **Preferences.** The app remembers your tracking, notification, and menu bar choices and whether it has offered to open at login. macOS manages notification permissions and login items.
- **Release information.** The app caches the last successful check, including versions, recommendations, report links, the check time, and a feed identifier (ETag). It keeps a history of the last known recommendations by version to avoid duplicate alerts.
- **Notifications.** If you allow them, macOS can display the recommended version and keep the notification and its report link in Notification Center. Alerts are generated locally.

UpgradeBeacon does not upload your preferences, verdict history, or list of installed apps. It does not add your installed version or a personal identifier to the feed URL.

## Network requests and links

UpgradeBeacon requests the same [public Greenlight feed](https://greenlightpush.com/feed.xml) for everyone over HTTPS. It checks on launch, normally once an hour, and when you refresh. It also checks after waking or reconnecting and retries failed requests. It may return the feed’s ETag to check for changes. The app disables cookies and stored credentials for these requests.

[Greenlight](https://greenlightpush.com/about) receives your IP address and ordinary request details, which may include the time, requested URL, and system or app version in HTTP headers. Greenlight may keep server logs. We don’t receive those logs or control their retention.

Opening a report or clicking a notification opens Greenlight in your browser. The report URL identifies the release you chose. The developer link opens seanwolabs.com. The project, license, release history, issue tracker, and privacy links open GitHub. Information you post to a public issue is visible to others. Your browser may send cookies or use an existing sign-in. Each site handles those visits under its own practices. See the [GitHub Privacy Statement](https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement).

**Open Software Update** opens Apple’s System Settings. macOS handles its own update checks and any installation you choose.

## Your choices and data deletion

- Turn off **Notifications** or **Launch at login** in UpgradeBeacon’s Settings. You can also revoke notification permission in System Settings → Notifications, remove the app from Login Items, and clear delivered alerts in Notification Center.
- Quit UpgradeBeacon to stop feed requests. Turn off launch at login to keep it from restarting when you sign in.
- Each successful check replaces the cached snapshot. Preferences and verdict history persist across launches and app updates until changed or cleared. Removing the app alone may leave these files behind.

To clear all UpgradeBeacon preferences and verdict history, quit the app and run `defaults delete com.seanwolabs.UpgradeBeacon` in Terminal. In Finder, choose **Go → Go to Folder**, enter `~/Library/Application Support/com.seanwolabs.UpgradeBeacon/`, and delete `releases-v1.json` to remove the cached feed. Opening the app again creates fresh local data and may show the login prompt again.

## Contact

If you email us, we receive your email address, message, and any attachments you choose to send. We use them to respond and follow up. We keep correspondence as needed to resolve your request and meet legal obligations. Our email provider processes these messages. Please leave out passwords, private keys, and other sensitive information.

For privacy questions or to request access to or deletion of correspondence, contact [privacy@seanwolabs.com](mailto:privacy@seanwolabs.com). You can encrypt your email using our [public key](docs/seanwolabs.asc).

**Fingerprint**

```text
380C B64B C364 AA0F 15A3  DD75 1FEC 22AB 4187 E3E5
```

[View on keys.openpgp.org](https://keys.openpgp.org/vks/v1/by-fingerprint/380CB64BC364AA0F15A3DD751FEC22AB4187E3E5)
