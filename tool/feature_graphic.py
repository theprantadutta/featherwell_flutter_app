"""Google Play feature graphic (1024x500): sky, sun, clouds, hills and the six felt birds on a branch.

Run: python tool/feature_graphic.py  → docs/store/google-play-feature-graphic-1024x500.png (needs Pillow)
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONTS = ROOT / "assets" / "fonts"
BIRDS = ROOT / "docs" / "store" / "birds"
ICON = ROOT / "docs" / "store" / "google-play-icon-512.png"
OUT = ROOT / "docs" / "store" / "google-play-feature-graphic-1024x500.png"
INK, INK_SOFT = (27, 42, 74), (62, 80, 118)
S = 2  # Drawn at 2x, then downscaled for clean edges.
W, H = 1024 * S, 500 * S


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / f"{name}.ttf"), size * S)


def sky() -> Image.Image:
    top, bottom = (196, 226, 255), (238, 247, 255)
    g = Image.new("RGB", (1, H))
    for y in range(H):
        t = y / (H - 1)
        g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return g.resize((W, H)).convert("RGBA")


def dashed_ring(layer, box, color, width, dash=14, gap=10):
    # Dashed stitch outline of an ellipse, like the app's felt shapes.
    ring = Image.new("L", layer.size, 0)
    ImageDraw.Draw(ring).ellipse(box, outline=255, width=width * S)
    stripes = Image.new("L", layer.size, 0)
    d = ImageDraw.Draw(stripes)
    step = (dash + gap) * S
    for x in range(-H, W + H, step):
        d.polygon([(x, 0), (x + dash * S, 0), (x + dash * S - H, H), (x - H, H)], fill=255)
    layer.paste(color, (0, 0), Image.composite(ring, Image.new("L", layer.size, 0), stripes))


def cloud(canvas, cx, cy, s, alpha=235):
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for dx, dy, r in [(-60, 10, 38), (-15, -14, 52), (40, 0, 44), (78, 16, 30)]:
        d.ellipse(((cx + (dx - r) * s) * S, (cy + (dy - r) * s) * S, (cx + (dx + r) * s) * S, (cy + (dy + r) * s) * S), fill=(255, 255, 255, alpha))
    d.rounded_rectangle(((cx - 98 * s) * S, (cy + 6 * s) * S, (cx + 108 * s) * S, (cy + 46 * s) * S), int(20 * s * S), fill=(255, 255, 255, alpha))
    canvas.alpha_composite(layer)


def sun(canvas, cx, cy, r):
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    glow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse(((cx - r * 2.2) * S, (cy - r * 2.2) * S, (cx + r * 2.2) * S, (cy + r * 2.2) * S), fill=(255, 236, 150, 110))
    canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(40 * S)))
    import math
    for i in range(12):
        a = i * math.pi / 6
        x0, y0 = cx + math.cos(a) * r * 1.35, cy + math.sin(a) * r * 1.35
        x1, y1 = cx + math.cos(a) * r * 1.7, cy + math.sin(a) * r * 1.7
        d.line((x0 * S, y0 * S, x1 * S, y1 * S), fill=(255, 205, 64, 255), width=9 * S)
    d.ellipse(((cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S), fill=(255, 214, 74, 255))
    dashed_ring(layer, ((cx - r + 9) * S, (cy - r + 9) * S, (cx + r - 9) * S, (cy + r - 9) * S), (255, 240, 180, 255), 3, 9, 7)
    canvas.alpha_composite(layer)


def hills(canvas):
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse((-260 * S, 360 * S, 620 * S, 900 * S), fill=(132, 206, 132, 255))
    d.ellipse((380 * S, 380 * S, 1300 * S, 920 * S), fill=(108, 190, 112, 255))
    d.rectangle((0, 470 * S, W, H), fill=(108, 190, 112, 255))
    dashed_ring(layer, (-246 * S, 374 * S, 606 * S, 886 * S), (196, 236, 190, 255), 3)
    dashed_ring(layer, (394 * S, 394 * S, 1286 * S, 906 * S), (178, 226, 176, 255), 3)
    # A few felt flowers.
    for x, y, c in [(110, 452, (255, 150, 180)), (300, 430, (255, 214, 74)), (560, 470, (255, 150, 180)), (960, 448, (255, 214, 74))]:
        for dx, dy in [(-7, 0), (7, 0), (0, -7), (0, 7)]:
            d.ellipse(((x + dx - 6) * S, (y + dy - 6) * S, (x + dx + 6) * S, (y + dy + 6) * S), fill=c + (255,))
        d.ellipse(((x - 4) * S, (y - 4) * S, (x + 4) * S, (y + 4) * S), fill=(255, 250, 235, 255))
    canvas.alpha_composite(layer)


def branch(canvas, x0, x1, y):
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.rounded_rectangle((x0 * S, (y + 6) * S, x1 * S, (y + 24) * S), 9 * S, fill=(96, 62, 42, 120))
    d.rounded_rectangle((x0 * S, y * S, x1 * S, (y + 18) * S), 9 * S, fill=(134, 88, 58, 255))
    for x in range(x0 + 16, x1 - 16, 22):
        d.line((x * S, (y + 9) * S, (x + 11) * S, (y + 9) * S), fill=(176, 128, 92, 255), width=3 * S)
    # Leaves at the tip.
    for lx, ly, rot in [(x1 - 6, y - 10, 0), (x1 + 14, y + 2, 0)]:
        d.ellipse(((lx - 16) * S, (ly - 8) * S, (lx + 16) * S, (ly + 8) * S), fill=(84, 170, 92, 255))
    canvas.alpha_composite(layer.filter(ImageFilter.GaussianBlur(0.4 * S)))


def main():
    canvas = sky()
    sun(canvas, 930, 92, 46)
    cloud(canvas, 120, 70, 0.8)
    cloud(canvas, 700, 60, 0.6, 210)
    hills(canvas)

    # Brand: icon, name, tagline on the left.
    d = ImageDraw.Draw(canvas)
    icon = Image.open(ICON).convert("RGBA").resize((96 * S, 96 * S), Image.LANCZOS)
    m = Image.new("L", icon.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, icon.width - 1, icon.height - 1), 24 * S, fill=255)
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((64 * S, 122 * S, 160 * S, 218 * S), 24 * S, fill=(27, 42, 74, 60))
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(10 * S)))
    canvas.paste(icon, (64 * S, 114 * S), m)
    d.text((180 * S, 120 * S), "Featherwell", font=font("Fredoka-700", 76), fill=INK)
    d.text((184 * S, 214 * S), "Bird Sort Puzzle", font=font("Nunito-800", 26), fill=(46, 143, 230))
    d.text((64 * S, 262 * S), "Sort the birds. Build the song.", font=font("Fredoka-600", 38), fill=INK_SOFT)

    # The six felt birds on a branch, lower right.
    x0, x1, y = 470, 1010, 392
    branch(canvas, x0, x1, y)
    order = ["robin", "bluebird", "finch", "parakeet", "cardinal", "owl"]
    size = 104
    for i, name in enumerate(order):
        b = Image.open(BIRDS / f"{name}.png").convert("RGBA").resize((size * S, size * S), Image.LANCZOS)
        bx = x0 + 22 + i * 84
        canvas.alpha_composite(b, (bx * S, (y - size + 14) * S))

    # Music notes rising from the flock.
    for nx, ny, c in [(540, 240, (255, 140, 66)), (700, 218, (46, 143, 230)), (860, 240, (154, 92, 214))]:
        # A beamed pair of eighth notes.
        d.ellipse(((nx - 9) * S, (ny + 20) * S, (nx + 5) * S, (ny + 31) * S), fill=c)
        d.ellipse(((nx + 15) * S, (ny + 16) * S, (nx + 29) * S, (ny + 27) * S), fill=c)
        d.line(((nx + 4) * S, (ny + 25) * S, (nx + 4) * S, ny * S), fill=c, width=3 * S)
        d.line(((nx + 28) * S, (ny + 21) * S, (nx + 28) * S, (ny - 4) * S), fill=c, width=3 * S)
        d.polygon([((nx + 2) * S, (ny - 2) * S), ((nx + 30) * S, (ny - 7) * S), ((nx + 30) * S, (ny + 1) * S), ((nx + 2) * S, (ny + 6) * S)], fill=c)

    canvas.convert("RGB").resize((1024, 500), Image.LANCZOS).save(OUT, optimize=True)
    print(f"saved {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
