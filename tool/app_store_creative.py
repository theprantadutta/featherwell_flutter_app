"""App Store creative assets: product page header (3840x1646) and search results art (3840x2560).

Felt sky, sun, clouds and hills fill the canvas; the icon, wordmark, tagline and the six birds stay inside
the centered safe area so devices can crop the sides. RGB, no alpha, no prices or URLs.
Run: python tool/app_store_creative.py  → docs/store/app-store-{header-3840x1646,search-results-3840x2560}.png
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONTS = ROOT / "assets" / "fonts"
BIRDS = ROOT / "docs" / "store" / "birds"
ICON = ROOT / "docs" / "store" / "app-store-icon-1024.png"
INK, INK_SOFT, ACCENT = (27, 42, 74), (62, 80, 118), (46, 143, 230)
ORDER = ["robin", "bluebird", "finch", "parakeet", "cardinal", "owl"]


def font(name: str, size: float) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / f"{name}.ttf"), round(size))


def stitched(size, draw_shape, color, width, dash, gap):
    # A dashed stitch line along any outline drawn by draw_shape(ImageDraw, width).
    ring = Image.new("L", size, 0)
    draw_shape(ImageDraw.Draw(ring), width)
    stripes = Image.new("L", size, 0)
    d = ImageDraw.Draw(stripes)
    w, h = size
    for x in range(-h, w + h, dash + gap):
        d.polygon([(x, 0), (x + dash, 0), (x + dash - h, h), (x - h, h)], fill=255)
    mask = Image.composite(ring, Image.new("L", size, 0), stripes)
    layer = Image.new("RGBA", size, color)
    out = Image.new("RGBA", size, (0, 0, 0, 0))
    out.paste(layer, (0, 0), mask)
    return out


def sky(w, h):
    top, bottom = (190, 223, 255), (238, 247, 255)
    g = Image.new("RGB", (1, h))
    for y in range(h):
        t = y / (h - 1)
        g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return g.resize((w, h)).convert("RGBA")


def cloud(c, cx, cy, s, alpha=235):
    layer = Image.new("RGBA", c.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for dx, dy, r in [(-60, 10, 38), (-15, -14, 52), (40, 0, 44), (78, 16, 30)]:
        d.ellipse((cx + (dx - r) * s, cy + (dy - r) * s, cx + (dx + r) * s, cy + (dy + r) * s), fill=(255, 255, 255, alpha))
    d.rounded_rectangle((cx - 98 * s, cy + 6 * s, cx + 108 * s, cy + 46 * s), round(20 * s), fill=(255, 255, 255, alpha))
    c.alpha_composite(layer)


def sun(c, cx, cy, r):
    glow = Image.new("RGBA", c.size, (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((cx - r * 2.3, cy - r * 2.3, cx + r * 2.3, cy + r * 2.3), fill=(255, 236, 150, 120))
    c.alpha_composite(glow.filter(ImageFilter.GaussianBlur(r * 0.9)))
    d = ImageDraw.Draw(c)
    for i in range(12):
        a = i * math.pi / 6
        d.line((cx + math.cos(a) * r * 1.35, cy + math.sin(a) * r * 1.35, cx + math.cos(a) * r * 1.72, cy + math.sin(a) * r * 1.72),
               fill=(255, 205, 64), width=round(r * 0.2))
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(255, 214, 74))
    inset = r * 0.2
    c.alpha_composite(stitched(c.size, lambda dd, w: dd.ellipse((cx - r + inset, cy - r + inset, cx + r - inset, cy + r - inset), outline=255, width=w),
                               (255, 240, 180, 255), round(r * 0.07), round(r * 0.2), round(r * 0.15)))


def hills(c, base, u):
    w, h = c.size
    d = ImageDraw.Draw(c)
    left = (-0.12 * w, base, 0.48 * w, base + 0.9 * w * 0.45)
    right = (0.42 * w, base + 30 * u, 1.14 * w, base + 30 * u + 0.9 * w * 0.45)
    d.ellipse(left, fill=(132, 206, 132))
    d.ellipse(right, fill=(108, 190, 112))
    for box, col in [(left, (196, 236, 190, 255)), (right, (178, 226, 176, 255))]:
        i = 14 * u
        c.alpha_composite(stitched(c.size, lambda dd, ww, b=box: dd.ellipse((b[0] + i, b[1] + i, b[2] - i, b[3] - i), outline=255, width=ww), col, round(3 * u), round(14 * u), round(10 * u)))
    d = ImageDraw.Draw(c)
    for fx, fy, col in [(0.05, 60, (255, 150, 180)), (0.2, 40, (255, 214, 74)), (0.8, 70, (255, 150, 180)), (0.94, 45, (255, 214, 74))]:
        x, y = fx * w, base + fy * u
        for dx, dy in [(-7, 0), (7, 0), (0, -7), (0, 7)]:
            d.ellipse((x + (dx - 6) * u, y + (dy - 6) * u, x + (dx + 6) * u, y + (dy + 6) * u), fill=col)
        d.ellipse((x - 4 * u, y - 4 * u, x + 4 * u, y + 4 * u), fill=(255, 250, 235))


def branch_with_birds(c, x0, x1, y, u, birds):
    d = ImageDraw.Draw(c)
    d.rounded_rectangle((x0, y + 6 * u, x1, y + 24 * u), round(9 * u), fill=(96, 62, 42))
    d.rounded_rectangle((x0, y, x1, y + 18 * u), round(9 * u), fill=(134, 88, 58))
    x = x0 + 16 * u
    while x < x1 - 27 * u:
        d.line((x, y + 9 * u, x + 11 * u, y + 9 * u), fill=(176, 128, 92), width=round(3 * u))
        x += 22 * u
    size = round(104 * u)
    step = (x1 - x0 - size) / max(1, len(birds) - 1) if len(birds) > 1 else 0
    for i, name in enumerate(birds):
        b = Image.open(BIRDS / f"{name}.png").convert("RGBA").resize((size, size), Image.LANCZOS)
        c.alpha_composite(b, (round(x0 + i * step), round(y - size + 14 * u)))


def note(d, nx, ny, u, col):
    d.ellipse((nx - 9 * u, ny + 20 * u, nx + 5 * u, ny + 31 * u), fill=col)
    d.ellipse((nx + 15 * u, ny + 16 * u, nx + 29 * u, ny + 27 * u), fill=col)
    d.line((nx + 4 * u, ny + 25 * u, nx + 4 * u, ny), fill=col, width=round(3 * u))
    d.line((nx + 28 * u, ny + 21 * u, nx + 28 * u, ny - 4 * u), fill=col, width=round(3 * u))
    d.polygon([(nx + 2 * u, ny - 2 * u), (nx + 30 * u, ny - 7 * u), (nx + 30 * u, ny + 1 * u), (nx + 2 * u, ny + 6 * u)], fill=col)


def brand(c, cx, top, u):
    # Icon + "Featherwell" centered on cx, subtitle under the name; returns the bottom y.
    d = ImageDraw.Draw(c)
    name_f, sub_f = font("Fredoka-700", 76 * u), font("Nunito-800", 26 * u)
    isz = round(110 * u)
    gap = 26 * u
    total = isz + gap + name_f.getlength("Featherwell")
    x = cx - total / 2
    icon = Image.open(ICON).convert("RGBA").resize((isz, isz), Image.LANCZOS)
    m = Image.new("L", icon.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, isz - 1, isz - 1), round(isz * 0.23), fill=255)
    shadow = Image.new("RGBA", c.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((x, top + 10 * u, x + isz, top + isz + 10 * u), round(isz * 0.23), fill=(27, 42, 74, 70))
    c.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(12 * u)))
    c.paste(icon, (round(x), round(top)), m)
    tx = x + isz + gap
    d.text((tx, top + isz * 0.42), "Featherwell", font=name_f, fill=INK, anchor="lm")
    d.text((tx + 4 * u, top + isz * 0.95), "Bird Sort Puzzle", font=sub_f, fill=ACCENT, anchor="lm")
    return top + isz


def header():
    w, h = 3840, 1646
    u = 3.0
    c = sky(w, h)
    sun(c, 3420, 300, 140)
    cloud(c, 420, 260, 2.2)
    cloud(c, 1500, 190, 1.4, 210)
    cloud(c, 2650, 250, 1.7, 220)
    hills(c, 1250, u)
    # Safe area (center): brand + tagline; birds sit on branches to either side and under it.
    bottom = brand(c, w / 2, 470, u)
    ImageDraw.Draw(c).text((w / 2, bottom + 70 * u), "Sort the birds. Build the song.", font=font("Fredoka-600", 38 * u), fill=INK_SOFT, anchor="ma")
    branch_with_birds(c, 120, 1020, 1060, u, ["robin", "bluebird", "finch"])
    branch_with_birds(c, 2820, 3720, 1060, u, ["parakeet", "cardinal", "owl"])
    d = ImageDraw.Draw(c)
    for nx, ny, col in [(560, 700, (255, 140, 66)), (3300, 680, (154, 92, 214)), (900, 560, (46, 143, 230)), (2950, 560, (84, 170, 92))]:
        note(d, nx, ny, u, col)
    return c


def search_results():
    w, h = 3840, 2560
    u = 3.4
    c = sky(w, h)
    sun(c, 3360, 380, 170)
    cloud(c, 470, 330, 2.4)
    cloud(c, 1900, 230, 1.5, 210)
    cloud(c, 2700, 520, 1.6, 200)
    hills(c, 1980, u)
    bottom = brand(c, w / 2, 620, u)
    ImageDraw.Draw(c).text((w / 2, bottom + 66 * u), "Sort the birds. Build the song.", font=font("Fredoka-600", 40 * u), fill=INK_SOFT, anchor="ma")
    bx0, bx1, by = 880, 2960, 1780
    branch_with_birds(c, bx0, bx1, by, u, ORDER)
    d = ImageDraw.Draw(c)
    for nx, ny, col in [(560, 1520, (255, 140, 66)), (330, 1280, (46, 143, 230)), (3180, 1500, (154, 92, 214)), (3420, 1260, (84, 170, 92))]:
        note(d, nx, ny, u, col)
    return c


def main():
    out = ROOT / "docs" / "store"
    for name, img in [("app-store-header-3840x1646.png", header()), ("app-store-search-results-3840x2560.png", search_results())]:
        img.convert("RGB").save(out / name, optimize=True)
        print(f"saved docs/store/{name}")


if __name__ == "__main__":
    main()
