#!/usr/bin/env python3
"""Regenerate the OOCS Livery icon kit.

Needs: python3, fonttools, brotli, pillow, and rsvg-convert (librsvg) on PATH.
Usage: python3 source/build.py            -> writes source/build-out/
       OOCS_KIT_OUT=/some/dir python3 ...  -> writes there (the directory is replaced)
Edit PRODUCTS / COL / GROUPS below to add a product or adjust a colour.

Build the OOCS Livery icon kit: outlined SVGs, PNGs, ICO, ICNS, app icons, headers, tokens."""
import io, json, os, shutil, struct, subprocess, tempfile
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = os.path.join(HERE, "..", "fonts")
OUT = os.environ.get("OOCS_KIT_OUT", os.path.join(HERE, "build-out"))
shutil.rmtree(OUT, ignore_errors=True)

def d(*p):
    path = os.path.join(OUT, *p)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    return path

# ------------------------------------------------------------------ brand
COL = {
    "ink": "#141416",
    "stripe-1": "#E8590C",      # orange
    "stripe-2": "#C8102E",      # red
    "stripe-3": "#7A1E3A",      # maroon
    "stripe-3-on-dark": "#B8476A",
    "plate-system": "#1B3A8C",  # OOCS umbrella: blue plate
    "plate-hardware": "#FBF8F1",# white plate
    "plate-software": "#141416",# black plate
    "plate-tools": "#F5C518",   # yellow plate
    "ground": "#EFE7D8",        # page cream
    "panel": "#F8F3E9",
    "border": "#D6C9B0",
    "text": "#1A1713",
    "text-muted": "#5A5145",
}
GROUPS = {
    "system":   dict(plate=COL["plate-system"],   fg="#FFFFFF", label="Umbrella (OOCS)"),
    "hardware": dict(plate=COL["plate-hardware"], fg=COL["ink"], label="Machines & cards"),
    "software": dict(plate=COL["plate-software"], fg="#FFFFFF", label="System software"),
    "tools":    dict(plate=COL["plate-tools"],    fg=COL["ink"], label="Tools"),
}
PRODUCTS = [
    # id, short, full name, group, plate text, master font size, description
    ("oocs",  "OOCS",     "One Off Computer System",   "system",   "OO",  34, "The whole family"),
    ("oo1",   "OO-1",     "One Off Micro Computer 1",  "hardware", "1",   38, "8-bit · 6502"),
    ("oo2",   "OO-2",     "One Off Micro Computer 2",  "hardware", "2",   38, "16-bit · 65816"),
    ("oo3",   "OO-3",     "One Off Micro Computer 3",  "hardware", "3",   38, "32-bit · future"),
    ("ooap",  "OOAP",     "One Off Array Processor",   "hardware", "AP",  30, "Array processor card"),
    ("oodos", "OODOS",    "One Off DOS",               "software", "DOS", 25, "Disk operating system"),
    ("oofs",  "OOFS",     "One Off FileSystem",        "software", "FS",  30, "File system"),
    ("oocc",  "OOCC",     "One Off C Compiler",        "tools",    "CC",  30, "C compiler"),
    ("ooe",   "OOE-6502", "One Off Emulator (6502)",   "tools",    "E",   36, "Emulator, 6502 family"),
]

# ------------------------------------------------------------------ fonts → outlines
F800 = TTFont(os.path.join(FONTS, "BarlowCondensed-ExtraBoldItalic.woff2"))
F700 = TTFont(os.path.join(FONTS, "BarlowCondensed-BoldItalic.woff2"))
FREG = TTFont(os.path.join(FONTS, "Barlow-Medium.woff2"))

def kern_pairs(font):
    pairs = {}
    if "GPOS" not in font:
        return pairs
    for lookup in font["GPOS"].table.LookupList.Lookup:
        if lookup.LookupType not in (2, 9):
            continue
        for st in lookup.SubTable:
            if lookup.LookupType == 9:
                st = st.ExtSubTable
            if getattr(st, "Format", None) == 1 and hasattr(st, "PairSet"):
                cov = st.Coverage.glyphs
                for i, ps in enumerate(st.PairSet):
                    for rec in ps.PairValueRecord:
                        v = getattr(rec.Value1, "XAdvance", 0) or 0
                        pairs.setdefault((cov[i], rec.SecondGlyph), v)
            elif getattr(st, "Format", None) == 2:
                cov = st.Coverage.glyphs
                cd1 = st.ClassDef1.classDefs
                cd2 = st.ClassDef2.classDefs
                for g1 in cov:
                    c1 = cd1.get(g1, 0)
                    row = st.Class1Record[c1]
                    for g2, c2 in cd2.items():
                        v = getattr(row.Class2Record[c2].Value1, "XAdvance", 0) or 0
                        if v:
                            pairs.setdefault((g1, g2), v)
    return pairs

KERN = {id(F800): kern_pairs(F800), id(F700): kern_pairs(F700), id(FREG): kern_pairs(FREG)}

def text_path(text, font, size, x, y, anchor="start", tracking=0.0):
    """Return (svg path d, width) for text set at baseline y."""
    cmap = font.getBestCmap()
    gs = font.getGlyphSet()
    upm = font["head"].unitsPerEm
    s = size / upm
    names = [cmap[ord(c)] for c in text]
    kp = KERN[id(font)]
    adv = []
    for i, n in enumerate(names):
        a = gs[n].width
        if i + 1 < len(names):
            a += kp.get((n, names[i + 1]), 0)
            a += tracking * upm
        adv.append(a)
    width = sum(adv) * s
    x0 = x - (width / 2 if anchor == "middle" else width if anchor == "end" else 0)
    out = []
    cx = 0
    for n, a in zip(names, adv):
        pen = SVGPathPen(gs)
        tp = TransformPen(pen, (s, 0, 0, -s, x0 + cx * s, y))
        gs[n].draw(tp)
        out.append(pen.getCommands())
        cx += a
    return " ".join(out), width

def num(v):
    return f"{v:.2f}".rstrip("0").rstrip(".")

# ------------------------------------------------------------------ icon geometry (64-unit grid)
def stripes(small, group):
    ys, h = ((8, 13.5, 19), 4.2) if small else ((9, 14, 19), 3.6)
    c3 = COL["stripe-3-on-dark"] if group == "software" else COL["stripe-3"]
    s = ""
    for y, c in zip(ys, (COL["stripe-1"], COL["stripe-2"], c3)):
        s += (f'<rect x="9" y="{y}" width="46" height="{h}" rx="1" fill="{c}" '
              f'transform="skewX(-12) translate({num(y*0.21)} 0)"/>')
    return s

def icon_body(p, small, plate_rect=True, fullbleed=False):
    pid, short, full, group, txt, fs, _ = p
    g = GROUPS[group]
    s = ""
    if fullbleed:
        s += f'<rect x="0" y="0" width="64" height="64" fill="{g["plate"]}"/>'
    elif plate_rect:
        s += (f'<rect x="2" y="2" width="60" height="60" rx="{10 if small else 12}" fill="{g["plate"]}" '
              f'stroke="{COL["ink"]}" stroke-width="2"/>')
    s += stripes(small, group)
    if small:
        fs = fs + 4
    if pid == "ooe" and not small:
        d1, _ = text_path("E", F800, fs, 27, 55, "middle")
        d2, _ = text_path("6502", F700, 10, 37, 54)
        s += f'<path d="{d1}" fill="{g["fg"]}"/><path d="{d2}" fill="{g["fg"]}"/>'
    else:
        dd, _ = text_path(txt, F800, fs, 32, 57 if small else 55, "middle")
        s += f'<path d="{dd}" fill="{g["fg"]}"/>'
    return s

def svg_doc(inner, w, h, vb, title=None):
    t = f"<title>{title}</title>" if title else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{vb}" '
            f'role="img">{t}{inner}</svg>\n')

def write(path, text):
    with open(path, "w") as f:
        f.write(text)

def render(svg_path, png_path, w, h=None):
    subprocess.run(["rsvg-convert", "-w", str(w), "-h", str(h or w), "-o", png_path, svg_path], check=True)

def png_bytes(svg_text, w, h=None):
    with tempfile.NamedTemporaryFile("w", suffix=".svg", delete=False) as f:
        f.write(svg_text)
        fp = f.name
    out = subprocess.run(["rsvg-convert", "-w", str(w), "-h", str(h or w), fp], check=True, capture_output=True).stdout
    os.unlink(fp)
    return out

def write_ico(path, pngs):  # pngs: {size: bytes}
    sizes = sorted(pngs)
    hdr = struct.pack("<HHH", 0, 1, len(sizes))
    off = 6 + 16 * len(sizes)
    entries, data = b"", b""
    for sz in sizes:
        b = pngs[sz]
        entries += struct.pack("<BBBBHHII", sz % 256, sz % 256, 0, 0, 1, 32, len(b), off + len(data))
        data += b
    with open(path, "wb") as f:
        f.write(hdr + entries + data)

ICNS_TYPES = [("icp4", 16), ("icp5", 32), ("ic11", 32), ("ic12", 64), ("ic07", 128),
              ("ic13", 256), ("ic08", 256), ("ic14", 512), ("ic09", 512), ("ic10", 1024)]

def write_icns(path, png_for):
    body = b""
    for t, sz in ICNS_TYPES:
        b = png_for(sz)
        body += t.encode() + struct.pack(">I", 8 + len(b)) + b
    with open(path, "wb") as f:
        f.write(b"icns" + struct.pack(">I", 8 + len(body)) + body)

# macOS app icon: 1024 canvas, plate occupies the 824 px content box (Apple grid), soft shadow
MAC_SHADOW = ('<defs><filter id="sh" x="-10%" y="-10%" width="120%" height="125%">'
              '<feGaussianBlur in="SourceAlpha" stdDeviation="14"/><feOffset dy="12" result="b"/>'
              '<feComponentTransfer><feFuncA type="linear" slope="0.30"/></feComponentTransfer>'
              '<feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge></filter></defs>')

def mac_svg(p, small):
    k = 824 / 60
    o = 100 - 2 * k
    return svg_doc(f'{MAC_SHADOW}<g filter="url(#sh)"><g transform="translate({num(o)} {num(o)}) scale({num(k)})">'
                   f'{icon_body(p, small)}</g></g>', 1024, 1024, "0 0 1024 1024", p[2])

# ------------------------------------------------------------------ build per product
PNG_SIZES = [16, 24, 32, 48, 64, 128, 256, 512, 1024]
manifest = []
for p in PRODUCTS:
    pid, short, full, group, txt, fs, desc = p
    master = svg_doc(icon_body(p, False), 64, 64, "0 0 64 64", f"{short} — {full}")
    small = svg_doc(icon_body(p, True), 32, 32, "0 0 64 64", f"{short} — {full}")
    write(d("icons", "svg", f"{pid}.svg"), master)
    write(d("icons", "svg", f"{pid}-small.svg"), small)
    pngs = {}
    for sz in PNG_SIZES:
        src = small if sz <= 32 else master
        b = png_bytes(src, sz)
        pngs[sz] = b
        with open(d("icons", "png", pid, f"{pid}-{sz}.png"), "wb") as f:
            f.write(b)
    write_ico(d("icons", "ico", f"{pid}.ico"), {s: pngs[s] for s in (16, 24, 32, 48, 64, 128, 256)})

    # macOS
    mac_big, mac_small = mac_svg(p, False), mac_svg(p, True)
    write(d("icons", "macos", f"{pid}-macos.svg"), mac_big)
    cache = {}
    def macpng(sz, mb=mac_big, ms=mac_small):
        if sz not in cache:
            cache[sz] = png_bytes(ms if sz <= 32 else mb, sz)
        return cache[sz]
    write_icns(d("icons", "macos", f"{pid}.icns"), macpng)
    aset = d("icons", "macos", f"{pid}.appiconset", "Contents.json")
    imgs = []
    for base in (16, 32, 128, 256, 512):
        for scale in (1, 2):
            px = base * scale
            fn = f"icon_{base}x{base}{'@2x' if scale == 2 else ''}.png"
            with open(os.path.join(os.path.dirname(aset), fn), "wb") as f:
                f.write(macpng(px))
            imgs.append({"size": f"{base}x{base}", "idiom": "mac", "filename": fn, "scale": f"{scale}x"})
    write(aset, json.dumps({"images": imgs, "info": {"version": 1, "author": "oocs-livery-kit"}}, indent=2))

    # iOS / iPadOS: full-bleed, opaque, the OS applies the mask
    ios = svg_doc(icon_body(p, False, fullbleed=True), 1024, 1024, "0 0 64 64", full)
    write(d("icons", "ios", f"{pid}-ios.svg"), ios)
    im = Image.open(io.BytesIO(png_bytes(ios, 1024))).convert("RGB")
    im.save(d("icons", "ios", f"{pid}-ios-1024.png"))

    manifest.append({"id": pid, "short": short, "name": full, "group": group, "groupLabel": GROUPS[group]["label"],
                     "plateText": txt, "plateColor": GROUPS[group]["plate"], "textColor": GROUPS[group]["fg"],
                     "description": desc,
                     "files": {"svg": f"icons/svg/{pid}.svg", "svgSmall": f"icons/svg/{pid}-small.svg",
                               "png": {str(s): f"icons/png/{pid}/{pid}-{s}.png" for s in PNG_SIZES},
                               "ico": f"icons/ico/{pid}.ico", "icns": f"icons/macos/{pid}.icns",
                               "macAppIconSet": f"icons/macos/{pid}.appiconset", "macSvg": f"icons/macos/{pid}-macos.svg",
                               "ios1024": f"icons/ios/{pid}-ios-1024.png",
                               "retro": {"24": f"retro/{pid}-24.png", "32": f"retro/{pid}-32.png"}}})

# ------------------------------------------------------------------ wordmark + lockups + headers
WORD = "One Off Computer System"
def wordmark(x, y, size, color):
    dd, w = text_path(WORD, F800, size, x, y)
    return f'<path d="{dd}" fill="{color}"/>', w

def lockup(color, name, word_color):
    # mark 64 high, gap 18, wordmark cap ~ 34px
    wm, w = wordmark(82, 45, 40, word_color)
    W = int(82 + w + 4)
    inner = f'<g>{icon_body(PRODUCTS[0], False)}</g>{wm}'
    write(d("brand", name), svg_doc(inner, W, 64, f"0 0 {W} 64", WORD))
    render(d("brand", name), d("brand", name.replace(".svg", "@4x.png")), W * 4, 256)

lockup(None, "lockup-horizontal-light-bg.svg", COL["ink"])
lockup(None, "lockup-horizontal-dark-bg.svg", "#FFFFFF")
wm, w = wordmark(0, 40, 48, COL["ink"])
write(d("brand", "wordmark-ink.svg"), svg_doc(wm, int(w) + 2, 50, f"0 -2 {int(w)+2} 52", WORD))
wm2, _ = wordmark(0, 40, 48, "#FFFFFF")
write(d("brand", "wordmark-white.svg"), svg_doc(wm2, int(w) + 2, 50, f"0 -2 {int(w)+2} 52", WORD))
# stripe rule
rule = "".join(f'<rect x="0" y="{i*8}" width="1200" height="6" fill="{c}"/>' for i, c in
               enumerate((COL["stripe-1"], COL["stripe-2"], COL["stripe-3"])))
write(d("brand", "stripe-rule.svg"), svg_doc(rule, 1200, 22, "0 0 1200 22", "OOCS stripes"))

def header(W, H, dark, with_nav):
    bg = COL["ink"] if dark else COL["panel"]
    fg = "#FFFFFF" if dark else COL["text"]
    mut = "#C9C1B4" if dark else COL["text-muted"]
    pad = 56
    mark = H * 0.56
    k = mark / 64
    y0 = (H - 18 - mark) / 2
    s = f'<rect width="{W}" height="{H}" fill="{bg}"/>'
    s += f'<g transform="translate({pad} {num(y0)}) scale({num(k)})">{icon_body(PRODUCTS[0], False)}</g>'
    tx = pad + mark + 32
    ws = H * 0.22
    wmd, ww = text_path(WORD, F800, ws, tx, y0 + mark * 0.52)
    s += f'<path d="{wmd}" fill="{fg}"/>'
    tag, _ = text_path("Homebuilt micros, the software that runs them, and the tools that build it.", FREG, H * 0.068, tx, y0 + mark * 0.52 + H * 0.15)
    s += f'<path d="{tag}" fill="{mut}"/>'
    if with_nav:
        n = 46
        gap = 16
        x = W - pad - (8 * n + 7 * gap)
        for q in PRODUCTS[1:]:
            yy = (H - 18) / 2 - n / 2 - 9
            s += f'<g transform="translate({x} {num(yy)}) scale({n/64})">{icon_body(q, False)}</g>'
            lab, _ = text_path(q[1], FREG, 12, x + n / 2, yy + n + 17, "middle")
            s += f'<path d="{lab}" fill="{mut}"/>'
            x += n + gap
    for i, c in enumerate((COL["stripe-1"], COL["stripe-2"], COL["stripe-3"] if not dark else COL["stripe-3-on-dark"])):
        s += f'<rect x="0" y="{H-18+i*6}" width="{W}" height="6" fill="{c}"/>'
    return svg_doc(s, W, H, f"0 0 {W} {H}", WORD)

for W, H, nav in ((1600, 240, True), (1200, 200, False), (1920, 280, True)):
    for dark in (False, True):
        nm = f"header-{W}x{H}{'-nav' if nav else ''}-{'dark' if dark else 'light'}.svg"
        write(d("web", nm), header(W, H, dark, nav))
        render(d("web", nm), d("web", nm.replace(".svg", ".png")), W, H)
        render(d("web", nm), d("web", nm.replace(".svg", "@2x.png")), W * 2, H * 2)

# favicons / touch icons
shutil.copy(d("icons", "svg", "oocs-small.svg"), d("web", "favicon.svg"))
shutil.copy(d("icons", "ico", "oocs.ico"), d("web", "favicon.ico"))
with open(d("web", "apple-touch-icon.png"), "wb") as f:
    f.write(png_bytes(svg_doc(icon_body(PRODUCTS[0], False, fullbleed=True), 180, 180, "0 0 64 64"), 180))
for sz in (192, 512):
    with open(d("web", f"icon-{sz}.png"), "wb") as f:
        f.write(png_bytes(svg_doc(icon_body(PRODUCTS[0], False), sz, sz, "0 0 64 64"), sz))
with open(d("web", "icon-maskable-512.png"), "wb") as f:
    # maskable: full-bleed with content inside the 80% safe zone
    f.write(png_bytes(svg_doc(f'<rect width="64" height="64" fill="{COL["plate-system"]}"/><g transform="translate(6.4 6.4) scale(0.8)">{icon_body(PRODUCTS[0], False, plate_rect=False)}</g>', 512, 512, "0 0 64 64"), 512))

# ------------------------------------------------------------------ retro (indexed, 16 colours)
PAL = [(0, 0, 0)] + [tuple(int(c[i:i+2], 16) for i in (1, 3, 5)) for c in (
    COL["ink"], COL["plate-hardware"], COL["plate-tools"], COL["plate-system"], COL["stripe-1"], COL["stripe-2"],
    COL["stripe-3"], COL["stripe-3-on-dark"], "#FFFFFF", "#8A847A", "#4A4740", "#C9C1B4", "#806A12", "#5C6FA8", "#D49A5C")]
# index 0 = transparent key
def quantize(img):
    img = img.convert("RGBA")
    out = Image.new("P", img.size, 0)
    flat = []
    for c in PAL:
        flat += list(c)
    flat += [0] * (768 - len(flat))
    out.putpalette(flat)
    px = out.load()
    src = img.load()
    for yy in range(img.size[1]):
        for xx in range(img.size[0]):
            r, g, b, a = src[xx, yy]
            if a < 128:
                px[xx, yy] = 0
                continue
            # composite partial alpha over ink (the plate edge)
            if a < 255:
                f = a / 255
                r, g, b = [int(v * f + 0x14 * (1 - f)) for v in (r, g, b)]
            best = min(range(1, len(PAL)), key=lambda i: (PAL[i][0]-r)**2*3 + (PAL[i][1]-g)**2*4 + (PAL[i][2]-b)**2*2)
            px[xx, yy] = best
    return out

inc = ["; OOCS Livery icons — palette-indexed, generated by oocs-livery-kit",
       "; index 0 is transparent. Palette entries are RGB888; scale to your video card's DAC as needed.",
       "", "oocs_palette:"]
for i, c in enumerate(PAL):
    inc.append(f"        .byte ${c[0]:02X},${c[1]:02X},${c[2]:02X}   ; {i:2d}")
for p in PRODUCTS:
    pid = p[0]
    for sz in (24, 32):
        # render 4x then box-downsample for cleaner small edges
        big = Image.open(io.BytesIO(png_bytes(open(d("icons", "svg", f"{pid}-small.svg")).read(), sz * 4)))
        img = big.convert("RGBA").resize((sz, sz), Image.Resampling.BOX)
        q = quantize(img)
        q.save(d("retro", f"{pid}-{sz}.png"), transparency=0)
        inc.append("")
        inc.append(f"icon_{pid}_{sz}:   ; {sz}x{sz}, one byte per pixel")
        data = list(q.get_flattened_data()) if hasattr(q, 'get_flattened_data') else list(q.getdata())
        for yy in range(sz):
            row = data[yy*sz:(yy+1)*sz]
            inc.append("        .byte " + ",".join(f"${v:X}" for v in row))
write(d("retro", "oocs-icons.inc"), "\n".join(inc) + "\n")
write(d("retro", "palette.json"), json.dumps([{"index": i, "hex": "#%02X%02X%02X" % c, "transparent": i == 0} for i, c in enumerate(PAL)], indent=2))

# ------------------------------------------------------------------ tokens + manifest
write(d("tokens", "colors.json"), json.dumps({"color": COL, "groups": {k: {"plate": v["plate"], "text": v["fg"], "label": v["label"]} for k, v in GROUPS.items()}}, indent=2))
css = [":root {"] + [f"  --oocs-{k}: {v};" for k, v in COL.items()]
css += ["", "  /* type */",
        "  --oocs-font-display: 'Barlow Condensed', 'Arial Narrow', sans-serif; /* italic 800 */",
        "  --oocs-font-body: 'Barlow', 'Helvetica Neue', Arial, sans-serif;",
        "  --oocs-radius: 6px;",
        "  --oocs-stripe-h: 6px;",
        "}", "",
        "/* the three stripes as a rule, e.g. under a page header */",
        ".oocs-stripes { height: 18px; background: linear-gradient(var(--oocs-stripe-1) 0 6px, var(--oocs-stripe-2) 6px 12px, var(--oocs-stripe-3) 12px 18px); }",
        ".oocs-display { font-family: var(--oocs-font-display); font-style: italic; font-weight: 800; line-height: 1; }",
        ""]
write(d("tokens", "tokens.css"), "\n".join(css))
write(d("manifest.json"), json.dumps({"kit": "oocs-livery", "version": "1.0.0", "grid": 64, "products": manifest}, indent=2))

# ------------------------------------------------------------------ preview sheet
cells = ""
for i, p in enumerate(PRODUCTS):
    x = 40 + i * 150
    cells += f'<g transform="translate({x} 60) scale(2)">{icon_body(p, False)}</g>'
    cells += f'<g transform="translate({x + 24} 220) scale(0.5)">{icon_body(p, True)}</g>'
    cells += f'<g transform="translate({x + 72} 224) scale(0.375)">{icon_body(p, True)}</g>'
    lab, _ = text_path(p[1], F800, 20, x + 64, 290, "middle")
    cells += f'<path d="{lab}" fill="{COL["text"]}"/>'
    lab2, _ = text_path(GROUPS[p[3]]["label"], FREG, 11, x + 64, 308, "middle")
    cells += f'<path d="{lab2}" fill="{COL["text-muted"]}"/>'
sheet = svg_doc(f'<rect width="1410" height="340" fill="{COL["ground"]}"/>{cells}', 1410, 340, "0 0 1410 340", "OOCS Livery preview")
write(d("preview.svg"), sheet)
render(d("preview.svg"), d("preview.png"), 2820, 680)
print("built", OUT)
