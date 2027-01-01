# UpgradeBeacon screenshots

Run the following from the repository root on a Mac with the [build tools](../docs/BUILD.md) and the WebP encoder `cwebp` on your PATH. The encoder is only needed for documentation.

```sh
demo/screenshots.sh --readme
```

The script compiles [screenshots.swift](screenshots.swift) with the app’s SwiftUI views, without the app entry point or debug controls. It renders the two panels offscreen at 2× in English with light and dark appearances. The script uses a temporary directory under `.build`, a disposable preferences suite, sample releases, and simulated permissions. It never launches an installed copy, requests permissions, or captures your desktop.

The four lossless WebP files in [docs/images](../docs/images) are the tracked README assets. Light mode uses `main.screenshot.webp` and `settings.screenshot.webp`. GitHub selects the corresponding `.dark.screenshot.webp` files for dark mode.

The example uses [Apple’s September 14, 2026 releases](https://support.apple.com/en-us/100100), macOS Tahoe 26.7 and macOS Golden Gate 27. The app displays the latter as 27.0. The screenshot renderer adds a thin outline so the panels stand out on GitHub.

Before committing, check both themes at normal size. Look for the Broadcast mark, verdict dots, working layout of switches and links, and the absence of the Debug row. Keep the screenshot pair free of marketing copy. See the [marketing guide](marketing/README.md) for promotional artwork.
