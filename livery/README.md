# OOCS Livery kit

Artwork for the One Off Computer System family: OOCS, OO-1, OO-2, OO-3, OOAP, OODOS, OOFS,
OOCC and OOE-6502. `preview.png` shows the whole set.

**Agents: read `DESIGN.md` before placing any artwork.** Then use `manifest.json` to look
up the files: it lists every product's id, name, group, colours and the path of every format.

## Layout

```
manifest.json              every product → group, colours, file paths (machine-readable)
DESIGN.md                  the rules: construction, sizes, colours, type, do/don't, adding products
preview.png / .svg         contact sheet
icons/svg/<id>.svg         master art, 64-unit grid, text outlined   (use at ≥ 48 px)
icons/svg/<id>-small.svg   small-size art                            (use at ≤ 32 px)
icons/png/<id>/            16 · 24 · 32 · 48 · 64 · 128 · 256 · 512 · 1024
icons/ico/<id>.ico         Windows, 16–256
icons/macos/<id>.icns      macOS icon, Apple 824/1024 grid with shadow
icons/macos/<id>.appiconset/  drop into an Xcode asset catalog as AppIcon
icons/ios/<id>-ios-1024.png   iOS/iPadOS 1024, full-bleed and opaque
brand/                     horizontal lockups, wordmarks, stripe rule
web/                       page headers (light/dark, 1x/2x), favicon.svg/.ico,
                           apple-touch-icon, PWA 192/512 and maskable icons
retro/                     16-colour indexed 24/32 px icons + ca65 .inc + palette, for OO-1/OO-2 UIs
tokens/                    colors.json, tokens.css (CSS custom properties, stripe rule class)
fonts/                     Barlow Condensed ExtraBold/Bold Italic + Barlow (woff2, OFL) + fonts.css
source/build.py            regenerates everything; edit PRODUCTS to add a product
```

Product ids: `oocs`, `oo1`, `oo2`, `oo3`, `ooap`, `oodos`, `oofs`, `oocc`, `ooe`.

## Quick recipes

- **Website:**
  - Copy `web/favicon.svg`, `web/favicon.ico` and `web/apple-touch-icon.png` to the site root.
  - Put `web/header-1600x240-nav-light.svg` at the top of the page, or build the header in
    HTML with `tokens/tokens.css`, `fonts/fonts.css` and `brand/lockup-horizontal-light-bg.svg`.
- **Mac app:** copy `icons/macos/<id>.appiconset` into `Assets.xcassets` and rename it
  `AppIcon.appiconset`.
- **iOS app:** use `icons/ios/<id>-ios-1024.png` as the single-size app icon.
- **Windows / cross-platform binary:** use `icons/ico/<id>.ico`.
- **README badges and docs:** use `icons/png/<id>/<id>-64.png` or `-128.png`, or the master SVG.
- **OO-1 native UI (OOUI, 640×480):** `.include "oocs-icons.inc"` and blit `icon_<id>_32`
  or `icon_<id>_24`; `oocs_palette` holds the 16 colours, and index 0 is transparent.
