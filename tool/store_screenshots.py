"""Builds the store screenshots: headline + subline + the capture on a felt card.

Raw captures: screenshots/ (A24), tablet_screenshots/ (Tab A9), iphone_screenshots/ (iPhone 17 Pro Max)
and ipad_screenshots/ (iPad Pro 13-inch), named NN-name.png.
Output: play_store_screenshots/ (1080x1920), tablet_play_store_screenshots/{7-inch-1080x1920,10-inch-1440x2560}/,
app_store_screenshots/iphone-6.3in-1206x2622/ and app_store_screenshots/ipad-13in-2064x2752/.
Run: python tool/store_screenshots.py   (needs Pillow)
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FONTS = ROOT / "assets" / "fonts"
BIRDS = ROOT / "docs" / "store" / "birds"
ICON = ROOT / "docs" / "store" / "google-play-icon-512.png"
INK, INK_SOFT, WHITE = (27, 42, 74), (70, 86, 120), (255, 255, 255)

# Status and gesture bar heights in px (A24 77/42, Tab A9 40/20, iPhone 17 Pro Max 186/102, iPad Pro 13" 48/40),
# cropped so no clock or battery shows.
BARS = {"screenshots": (77, 42), "tablet_screenshots": (40, 20), "iphone_screenshots": (186, 102), "ipad_screenshots": (48, 40)}
JOBS = [
    ("screenshots", "play_store_screenshots", (1080, 1920)),
    ("tablet_screenshots", "tablet_play_store_screenshots/7-inch-1080x1920", (1080, 1920)),
    ("tablet_screenshots", "tablet_play_store_screenshots/10-inch-1440x2560", (1440, 2560)),
    ("iphone_screenshots", "app_store_screenshots/iphone-6.3in-1206x2622", (1206, 2622)),
    ("ipad_screenshots", "app_store_screenshots/ipad-13in-2064x2752", (2064, 2752)),
]
THEMES = {
    "sky": ((234, 244, 255), (196, 225, 255)),
    "blossom": ((255, 238, 245), (250, 205, 224)),
    "autumn": ((255, 243, 226), (250, 214, 168)),
}
# Matched by the name after the number (NN-<key>.png): headline, subline, theme, perched bird, bird on the left.
CAPTIONS = {
    "home-autumn": ("Sort the birds.\nBuild the song.", "A calm puzzle that sings as you play.", "autumn", "bluebird", False),
    "board-eggs": ("150 levels to unwind", "Three biomes, by day and by night.", "autumn", "owl", False),
    "flock-song": ("Every flock sings", "Six birds, six instruments, one song.", "blossom", "robin", True),
    "board-blossom": ("Gentle new twists", "Sleepy birds, surprise eggs and thin twigs.", "blossom", "cardinal", False),
    "eggs-intro": ("Surprise eggs!", "Free an egg and it hatches a new bird.", "autumn", "finch", True),
    "daily-board": ("A new song every day", "The Daily Song turns your solve into music.", "blossom", "parakeet", False),
    "level-complete": ("No timers. No stress.", "Free undo, no fail screens, plays offline.", "blossom", "finch", True),
    "daily-leaderboard": ("Keep your streak", "Climb the Daily Song leaderboard.", "sky", "robin", False),
    "map-blossom": ("Wander three biomes", "Sunny Meadow, Blossom Grove, Autumn Woods.", "sky", "parakeet", True),
    "birdbook": ("Fill your Birdbook", "Meet every bird and its instrument.", "sky", "owl", True),
    "bird-fact": ("Real bird facts", "Learn something new with every bird.", "sky", "cardinal", False),
    "wardrobe": ("Dress up your flock", "Beanies, scarves, flower crowns and more.", "sky", "bluebird", False),
}

W, H = 1440, 2560  # Designed 1440 wide; H follows each output's aspect ratio (set per job), then scaled.


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / f"{name}.ttf"), size)


def gradient(top, bottom) -> Image.Image:
    g = Image.new("RGB", (1, H))
    for y in range(H):
        t = y / (H - 1)
        g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return g.resize((W, H))


def felt_card(canvas: Image.Image, box, radius: int, inset: int):
    # White felt with a dashed stitch line just inside the edge.
    d = ImageDraw.Draw(canvas)
    d.rounded_rectangle(box, radius, fill=WHITE)
    x0, y0, x1, y1 = (round(v) for v in (box[0] + inset, box[1] + inset, box[2] - inset, box[3] - inset))
    ring = Image.new("L", (x1 - x0 + 1, y1 - y0 + 1), 0)
    ImageDraw.Draw(ring).rounded_rectangle((0, 0, ring.width - 1, ring.height - 1), radius - inset, outline=255, width=5)
    stripes = Image.new("L", ring.size, 0)
    sd = ImageDraw.Draw(stripes)
    for p in range(-ring.height, ring.width + ring.height, 44):
        sd.polygon([(p, 0), (p + 26, 0), (p + 26 + ring.height, ring.height), (p + ring.height, ring.height)], fill=255)
    stitches = Image.composite(ring, Image.new("L", ring.size, 0), stripes)
    canvas.paste((198, 214, 238, 255), (x0, y0), stitches)


def cloud(canvas: Image.Image, cx: int, cy: int, s: float, alpha: int):
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for dx, dy, r in [(-110, 20, 70), (-30, -25, 95), (70, 0, 80), (140, 30, 55)]:
        d.ellipse((cx + (dx - r) * s, cy + (dy - r) * s, cx + (dx + r) * s, cy + (dy + r) * s), fill=(255, 255, 255, alpha))
    d.rounded_rectangle((cx - 180 * s, cy + 10 * s, cx + 195 * s, cy + 85 * s), round(38 * s), fill=(255, 255, 255, alpha))
    canvas.alpha_composite(layer)


def wrap(text: str, f: ImageFont.FreeTypeFont, max_w: int) -> list[str]:
    lines = []
    for para in text.split("\n"):
        line = ""
        for w in para.split():
            trial = f"{line} {w}".strip()
            if f.getlength(trial) <= max_w or not line:
                line = trial
            else:
                lines.append(line)
                line = w
        lines.append(line)
    return lines


def frame(shot: Image.Image, key: str) -> Image.Image:
    headline, subline, theme, bird, bird_left = CAPTIONS[key]
    canvas = gradient(*THEMES[theme]).convert("RGBA")
    cloud(canvas, 230, 470, 1.0, 150)
    cloud(canvas, 1250, 330, 0.8, 130)
    cloud(canvas, 1290, H - 180, 1.1, 120)
    d = ImageDraw.Draw(canvas)

    # Brand row: icon + name.
    icon = Image.open(ICON).convert("RGBA").resize((92, 92), Image.LANCZOS)
    m = Image.new("L", icon.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, 91, 91), 24, fill=255)
    brand = font("Fredoka-600", 54)
    x = round((W - (92 + 22 + brand.getlength("Featherwell"))) / 2)
    canvas.paste(icon, (x, 96), m)
    d.text((x + 114, 142), "Featherwell", font=brand, fill=INK, anchor="lm")

    # Headline and subline.
    # Wide canvases (iPad 4:3) get a tighter header so the capture keeps its size.
    compact = H < 2200
    hf = font("Fredoka-700", 100 if compact else 124)
    y = 226 if compact else 236
    for line in wrap(headline, hf, W - 120):
        d.text((W / 2, y), line, font=hf, fill=INK, anchor="ma")
        y += 114 if compact else 140
    sf = font("Nunito-700", 46 if compact else 52)
    y += 12 if compact else 18
    for line in wrap(subline, sf, W - 220):
        d.text((W / 2, y), line, font=sf, fill=INK_SOFT, anchor="ma")
        y += 58 if compact else 66

    # The capture on a stitched felt card, fitted into the space left.
    # Room above the card for the perched bird; the card sits centered in what's left.
    top, pad, bottom_margin = y + (150 if compact else 190), 30, 60 if compact else 90
    scale = min((1220 - 2 * pad) / shot.width, (H - top - bottom_margin - 2 * pad) / shot.height)
    sw, sh = round(shot.width * scale), round(shot.height * scale)
    cx0 = (W - sw) // 2 - pad
    top += (H - bottom_margin - top - sh - 2 * pad) // 2
    card = (cx0, top, cx0 + sw + 2 * pad, top + sh + 2 * pad)
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((card[0], card[1] + 26, card[2], card[3] + 26), 70, fill=(27, 42, 74, 70))
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(34)))
    felt_card(canvas, card, 70, 13)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    sm = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(sm).rounded_rectangle((0, 0, sw - 1, sh - 1), 44, fill=255)
    canvas.paste(shot, (card[0] + pad, card[1] + pad), sm)

    # A bird perched on the card's top corner.
    b = Image.open(BIRDS / f"{bird}.png").convert("RGBA").resize((230, 230), Image.LANCZOS)
    if bird_left:
        b = b.transpose(Image.FLIP_LEFT_RIGHT)
    canvas.alpha_composite(b, (card[0] - 40 if bird_left else card[2] - 190, card[1] - 178))
    return canvas.convert("RGB")


def main():
    global H
    for src_dir, out_dir, size in JOBS:
        if not (ROOT / src_dir).is_dir():
            continue
        H = round(W * size[1] / size[0])
        out = ROOT / out_dir
        out.mkdir(parents=True, exist_ok=True)
        for old in out.glob("*.png"):
            old.unlink()
        made = 0
        for p in sorted((ROOT / src_dir).glob("*.png")):
            key = p.stem.split("-", 1)[1] if "-" in p.stem else p.stem
            if key not in CAPTIONS:
                print(f"  skipped {p.name}: no caption for '{key}'")
                continue
            img = Image.open(p).convert("RGB")
            top, bottom = BARS[src_dir]
            frame(img.crop((0, top, img.width, img.height - bottom)), key).resize(size, Image.LANCZOS).save(out / p.name, optimize=True)
            made += 1
        print(f"{made} -> {out_dir} {size[0]}x{size[1]}")


if __name__ == "__main__":
    main()
