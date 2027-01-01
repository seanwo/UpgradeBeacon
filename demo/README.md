# UpgradeBeacon screenshots

Run the following from the repository root on a Mac with the [build tools](../docs/BUILD.md) and the WebP encoder `cwebp` on your PATH. The encoder is only needed for documentation.

```sh
demo/screenshots.sh --readme
```

The script compiles [screenshots.swift](screenshots.swift) with the app’s SwiftUI views, without the app entry point or debug controls. It renders two panels, six simulated menu bar indicators, and a sample approval notification offscreen at 2× in English with light and dark appearances. The script uses a temporary directory under `.build`, a disposable preferences suite, sample releases, and simulated permissions. It never launches an installed copy, requests permissions, or captures your desktop.

The script writes lossless WebP files to [docs/images](../docs/images). Each example has a light and dark version. GitHub selects the matching appearance.

The `menu-*.webp` previews use the app’s `TrackedDisplay` with simulated releases and freshness states. Each symbol occupies the same 12 × 12 point frame. Check that filled and hollow circles align and keep the same outer diameter in both themes. The pending and hold examples exercise the display code independently of the feed parser.

The [notification preview](NotificationPreview.swift) uses the app icon and the title and body from `ReleaseNotification`. The banner is simulated locally without sending a notification.

The example uses [Apple’s September 14, 2026 releases](https://support.apple.com/en-us/100100), macOS Tahoe 26.7 and macOS Golden Gate 27. The app displays the latter as 27.0. The screenshot renderer adds a thin outline so the panels stand out on GitHub.

Before committing, check both themes at normal size. Look for the Broadcast mark, verdict dots, working layout of switches and links, and the absence of the Debug row. Keep the screenshot pair free of marketing copy. See the [marketing guide](marketing/README.md) for promotional artwork.
