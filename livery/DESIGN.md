# OOCS Livery — design guide

The One Off Computer System (OOCS) uses one visual system, **Livery**. Every product looks
like a racing number plate, following the VINTAGE FAST stamp in the OO-1 boot splash.
Every plate has the same three stripes. The plate colour gives the product's group, and the
big italic number or letters say which product it is.

This guide is for people and coding agents who put the artwork into OOCS projects.
Use the files in this kit as they are. Don't redraw or re-letter them.

---

## 1. The family

| Product | Plate text | Group | Plate | Text colour |
|---|---|---|---|---|
| OOCS: One Off Computer System | `OO` | Umbrella | Blue `#1B3A8C` | White |
| OO-1: 8-bit (6502) | `1` | Machines & cards | White `#FBF8F1` | Ink `#141416` |
| OO-2: 16-bit (65816) | `2` | Machines & cards | White | Ink |
| OO-3: 32-bit | `3` | Machines & cards | White | Ink |
| OOAP: One Off Array Processor | `AP` | Machines & cards | White | Ink |
| OODOS: One Off DOS | `DOS` | System software | Black `#141416` | White |
| OOFS: One Off FileSystem | `FS` | System software | Black | White |
| OOCC: One Off C Compiler | `CC` | Tools | Yellow `#F5C518` | Ink |
| OOE-6502: One Off Emulator | `E` + `6502` | Tools | Yellow | Ink |

The plate colours come from motorcycle racing number plates (white, black, yellow), plus
blue for the umbrella mark. **A plate's colour always means its group.** Never recolour one
plate to tell a product apart. Products in a group differ only by their plate text.

The **OOCS mark** (blue plate, `OO`) stands for the whole system. Use it for the website,
the project's org avatar, installers and favicons. Use a product's own plate for that
product's app, binary, docs page or repository.

## 2. Construction (64-unit grid)

All icons are drawn on a 64 × 64 grid. See `icons/svg/*.svg`.

- **Plate:** a rounded square at x/y 2 to 62 (60 × 60). Corner radius is 12 (10 on the
  small version). Outline is 2 units of Ink `#141416`, on every plate, including black ones.
- **Stripes:** three bars 46 units wide, slanted −12°, at y = 9 / 14 / 19, each 3.6 high.
  The small version has heavier bars: y = 8 / 13.5 / 19, each 4.2 high. Colours, top to
  bottom:
  - Orange `#E8590C`
  - Red `#C8102E`
  - Maroon `#7A1E3A`. On the black plates the maroon becomes `#B8476A` so it stays visible.
- **Plate text:** Barlow Condensed ExtraBold Italic (800), centred on x = 32, with the
  baseline at y = 55 (57 small). Sizes by text length:
  - 1 character: 38
  - 2 characters: 30–34
  - 3 characters: 25
  - Small versions: +4
- **OOE:** a big `E` with `6502` set small (Barlow Condensed Bold Italic, 10) beside it,
  sharing its baseline. The small version drops `6502`.

All text in the SVGs is **converted to outlines**, so no file in `icons/` needs a font installed.

## 3. Sizes: which file to use

| Use | File |
|---|---|
| ≤ 32 px (desktop icons, toolbars, favicons, the 640×480 OO desktop) | `icons/svg/<id>-small.svg` or `icons/png/<id>/<id>-{16,24,32}.png` |
| ≥ 48 px (docs, web, cards, about boxes) | `icons/svg/<id>.svg` or `icons/png/<id>/<id>-{48…1024}.png` |
| Windows | `icons/ico/<id>.ico` (16, 24, 32, 48, 64, 128, 256; small art ≤ 32) |
| macOS app | `icons/macos/<id>.icns` or the drop-in `icons/macos/<id>.appiconset` (Xcode) |
| iOS / iPadOS app | `icons/ios/<id>-ios-1024.png`: full-bleed, opaque. The OS applies the corner mask. |
| OO-1 / OO-2 native UI (palette video) | `retro/oocs-icons.inc` (ca65 `.byte` data) + `retro/<id>-{24,32}.png` |
| Website | `web/` (headers, favicon.svg/.ico, apple-touch-icon, PWA icons) |

Rules:
- **Switch to the small art at 32 px and below.** The small version has heavier stripes and
  a larger plate number, and it drops the `6502` detail.
- **Never draw an icon below 16 px.**
- **Use whole-pixel sizes,** and don't scale a PNG up. Render from the SVG at the size you
  need instead.
- The macOS files put the plate on Apple's 824/1024 grid with a soft drop shadow. The
  plain `.svg`/`.png` files are flat with no shadow; use those everywhere else.

## 4. Colour tokens

These are in `tokens/colors.json` and `tokens/tokens.css`.

| Token | Hex | Use |
|---|---|---|
| `ink` | `#141416` | Plate outlines, text on light plates, the black software plate |
| `stripe-1` / `-2` / `-3` | `#E8590C` / `#C8102E` / `#7A1E3A` | The stripes, always in this order (top to bottom, or left to right) |
| `stripe-3-on-dark` | `#B8476A` | The third stripe on black/dark grounds |
| `plate-system` | `#1B3A8C` | The OOCS umbrella plate |
| `plate-hardware` | `#FBF8F1` | Machines & cards |
| `plate-software` | `#141416` | System software |
| `plate-tools` | `#F5C518` | Tools |
| `ground` | `#EFE7D8` | Page background (warm cream) |
| `panel` | `#F8F3E9` | Cards and header bands on `ground` |
| `border` | `#D6C9B0` | Hairlines on cream |
| `text` / `text-muted` | `#1A1713` / `#5A5145` | Body copy on cream. Both pass 4.5:1 on `ground` and `panel`. |

Dark surfaces use `ink` as the ground, white text and `#C9C1B4` for muted text.

**The three stripes are the system's signature.** Reuse them as a rule under page headers,
on splash screens, on the edges of title bars, and on packaging. Each stripe is 6 px tall,
with no gaps between them; use the `.oocs-stripes` class in `tokens.css`. Don't add a fourth
stripe, reorder them, or swap in other colours.

## 5. Typography

The fonts are in `fonts/` (SIL Open Font License, see `fonts/OFL.txt`), with `@font-face`
rules in `fonts/fonts.css`.

- **Display:** Barlow Condensed **ExtraBold Italic** (800), for product names, headings
  and plate numbers. Keep it tight (no added letter-spacing) and set line-height to 1.
- **Body:** Barlow Regular, Medium or SemiBold (400/500/600), upright, for everything else.
- Write product names the way they appear here: `OO-1`, `OO-2`, `OO-3`, `OODOS`, `OOFS`,
  `OOAP`, `OOCC`, `OOE-6502`, and the full name "One Off Computer System". Don't write
  "Oo-1", "OO1" or "OO DOS".
- Fallbacks: display text → `'Arial Narrow', sans-serif`; body text →
  `'Helvetica Neue', Arial, sans-serif`.

## 6. Lockups and headers

- `brand/lockup-horizontal-{light,dark}-bg.svg`: the OOCS mark with the wordmark "One Off
  Computer System".
- `brand/wordmark-{ink,white}.svg`: the wordmark on its own.
- `brand/stripe-rule.svg`: the three stripes as a rule.
- `web/header-*`: ready-made page headers in three sizes (1200×200, 1600×240 with the
  product row, 1920×280 with the product row), each in light and dark, as SVG, PNG and @2x PNG.

**Clear space:** keep at least one plate-stripe height (about 10% of the mark's height)
clear on every side of a mark, and half the mark's height between the mark and any
neighbouring logo. **Minimum sizes:** the lockup at 24 px tall, a single plate at 16 px.

## 7. Do and don't

**Do**
- Use the supplied SVGs and PNGs as they are.
- Show icons on their own plate on any background. The ink outline keeps them visible on
  white, cream, grey or black.
- Line products up in the family order used above: OOCS, OO-1, OO-2, OO-3, OOAP, OODOS,
  OOFS, OOCC, OOE.

**Don't**
- Recolour a plate, or give one product a plate colour from another group.
- Remove, recolour, straighten or reorder the stripes.
- Retype a plate number in another font, or set it upright.
- Add gradients, glows, bevels or extra drop shadows. The macOS icon's shadow is the only
  shadow in the system.
- Stretch, rotate or crop a plate. Don't put photos or textures inside one.
- Use the large art below 32 px, or the small art above 64 px.

## 8. Adding a product

The system is meant to grow, for example to OO-4, a new card, or another OOE target.

1. Pick its group (machines & cards / system software / tools); that sets the plate colour.
   Ask the owner before you add a new group.
2. Pick its plate text:
   - a machine gets its number;
   - anything else gets a 1–3 letter abbreviation of what it is (`DOS`, `FS`, `AP`, `CC`);
   - a variant can carry a small secondary tag, the way `E` carries `6502`.
3. Add a row to `PRODUCTS` in `source/build.py` and run it. It writes every format again
   (SVG, PNG, ICO, ICNS, appiconset, iOS, retro, manifest). It needs `fonttools`, `brotli`,
   `pillow` and `rsvg-convert`.
4. Check the new plate at 24 px next to its siblings before you ship it.

## 9. The 640 × 480 desktop (OO-1 / OO-2)

`retro/oocs-icons.inc` holds every icon at 24×24 and 32×32 as one palette index per byte,
one `.byte` row per scanline, plus `oocs_palette` as 16 RGB888 entries. Index 0 is
transparent. `retro/palette.json` holds the same palette.

These were quantized from the small art automatically. They are a starting point: a pass
by hand on the plate numbers at 24 px will tighten them. Scale the palette to the video
card's DAC depth when you load it.
