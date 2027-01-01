# UpgradeBeacon marketing style

**UpgradeBeacon** · Know when to upgrade macOS.

The approved [Broadcast SVG](upgradebeacon.svg) is the master artwork. Two lime signal waves radiate from a dot at the upper-right corner of the mint Command symbol. Preserve the transparent background, clear space, 14-unit Command stroke, and 12-unit waves in the 152-unit viewBox. Use the full-color mark on light or dark backgrounds. The menu bar status dot stays independent of the logo.

![UpgradeBeacon Broadcast](upgradebeacon.png)

## Palette

| Role | Color | Use |
| --- | --- | --- |
| Navy | `#112F3B` | macOS app icon and default marketing background |
| White | `#FFFFFF` | Headline on navy |
| Mist | `#B7CED6` | Supporting copy on navy |
| Mint | `#65E4BF` | Command symbol and headline accent |
| Lime | `#ADF456` | Signal dot and waves |
| Teal | `#00695C` | Accent on light backgrounds |
| Ink | `#153440` | Text on light backgrounds |
| Paper | `#F5F7F8` | Alternate light background |

## Marketing layouts

Use [brand.css](brand.css) for promotional artwork. Keep native macOS controls and screenshots in their original colors. Use the Mac system sans-serif font, sentence case, and one main idea per image.

- Use `ub-art ub-store` for a 1280 × 800 canvas with copy on the left and a proportional `ub-window` screenshot on the right.
- Use `ub-art ub-title-card` for a centered 1920 × 1080 title.
- Use `ub-headline`, `ub-copy`, and `ub-accent` inside either layout. Add `ub-light` for a light background.

## Public links

| Use | URL |
| --- | --- |
| Project website and App Store marketing URL | https://seanwolabs.com/upgradebeacon |
| Latest release download page | https://seanwolabs.com/upgradebeacon/download |
| Store link in promotional materials | https://seanwolabs.com/upgradebeacon/store |
| Issue reports and App Store support URL | https://seanwolabs.com/upgradebeacon/issues |
| Privacy policy and App Store privacy URL | https://seanwolabs.com/upgradebeacon/privacy |
| License | https://seanwolabs.com/upgradebeacon/license |
| Release history | https://seanwolabs.com/upgradebeacon/releases |

The store link points to the latest GitHub release until a Mac App Store listing is available. Verify public access before sharing links.

## Exports

The header and About screen use the transparent SVG directly. Only the macOS application icon uses a solid navy background. macOS supplies the corner mask.

Run `swift scripts/render-logo.swift --marketing` from the repository root to regenerate the transparent 1024 × 1024 PNG and the standard 1× and 2× PNGs in `.build/UpgradeBeacon.iconset`. Run `scripts/build.sh` to package the icon in the app. Keep edits in the SVG so all exports stay consistent.
