"""Builds every app icon source: the felt bluebird, centered, on deep navy with a soft blue glow (owner's pick).

The bird is assembled from the app's own SVG parts (assets/birds/bluebird) and centered by its outline.
Writes: assets/icon/{app_icon,adaptive_background,adaptive_foreground,adaptive_monochrome,web_icon}.png and
docs/store/{google-play-icon-512,app-store-icon-1024}.png.
Then: dart run flutter_launcher_icons -f flutter_launcher_icons.yaml (and revert its pbxproj/Info.plist edits).
Run: python tool/make_icons.py [--preview out.png]   (needs Pillow and resvg_py)
"""
import io
import json
import math
import re
import sys
from pathlib import Path

import resvg_py
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
BIRD = ROOT / "assets" / "birds" / "bluebird"
ICON = ROOT / "assets" / "icon"
STORE = ROOT / "docs" / "store"
N = 1024
CENTER, EDGE = (40, 70, 140), (16, 28, 64)
GLOW, STITCH = (90, 170, 255, 90), (80, 110, 180, 255)


def bird(size: int) -> Image.Image:
    rig = json.loads((BIRD / "rig.json").read_text(encoding="utf-8"))
    skip = {"shadow", "crest-slot", "eyes-closed"}
    parts = sorted((p for p in rig["parts"] if p.get("type") == "art" and p["name"] not in skip), key=lambda p: p["z"])
    inner = []
    for p in parts:
        f = BIRD / p["file"]
        if f.exists():
            s = f.read_text(encoding="utf-8")
            inner.append(re.sub(r"</svg>\s*$", "", re.sub(r"^.*?<svg[^>]*>", "", s, flags=re.S)))
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">{"".join(inner)}</svg>'
    im = Image.open(io.BytesIO(bytes(resvg_py.svg_to_bytes(svg_string=svg, width=size, height=size)))).convert("RGBA")
    return im.crop(im.getbbox())


def background(with_stitch: bool) -> Image.Image:
    im = Image.new("RGB", (N, N))
    px = im.load()
    for y in range(N):
        for x in range(N):
            d = min(1, math.hypot(x - N * 0.45, y - N * 0.35) / (N * 0.85))
            px[x, y] = tuple(round(a + (b - a) * d) for a, b in zip(CENTER, EDGE))
    im = im.convert("RGBA")
    glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((170, 170, 854, 854), fill=GLOW)
    im.alpha_composite(glow.filter(ImageFilter.GaussianBlur(80)))
    if with_stitch:
        # Dashed felt stitch just inside the edge (full-bleed icons only; adaptive masks would cut it).
        ring = Image.new("L", im.size, 0)
        ImageDraw.Draw(ring).rounded_rectangle((70, 70, N - 70, N - 70), 190, outline=255, width=10)
        stripes = Image.new("L", im.size, 0)
        d = ImageDraw.Draw(stripes)
        for p in range(-N, 2 * N, 76):
            d.polygon([(p, 0), (p + 46, 0), (p + 46 + N, N), (p + N, N)], fill=255)
        im.paste(STITCH, (0, 0), Image.composite(ring, Image.new("L", im.size, 0), stripes))
    return im


def centered(canvas: Image.Image, b: Image.Image) -> Image.Image:
    canvas.alpha_composite(b, ((N - b.width) // 2, (N - b.height) // 2))
    return canvas


def main():
    full = centered(background(True), bird(700)).convert("RGB")
    if "--preview" in sys.argv:
        full.save(sys.argv[sys.argv.index("--preview") + 1])
        return
    for path in (ICON / "app_icon.png", ICON / "web_icon.png", STORE / "app-store-icon-1024.png"):
        full.save(path, optimize=True)
    full.resize((512, 512), Image.LANCZOS).save(STORE / "google-play-icon-512.png", optimize=True)
    background(False).convert("RGB").save(ICON / "adaptive_background.png", optimize=True)
    # Adaptive foreground: the bird inside the 66/108 safe zone, transparent around it.
    centered(Image.new("RGBA", (N, N), (0, 0, 0, 0)), bird(650)).save(ICON / "adaptive_foreground.png", optimize=True)
    # Android 13+ themed icon: the same bird as a single-color silhouette (the system tints it).
    fg = Image.open(ICON / "adaptive_foreground.png").convert("RGBA")
    # Dark outlines and eyes become gaps, so the wing, eye and tail still read in one color.
    lum = fg.convert("L").point(lambda v: max(0, min(255, (v - 70) * 4)))
    alpha = Image.composite(lum, Image.new("L", fg.size, 0), fg.getchannel("A"))
    mono = Image.new("RGBA", fg.size, (255, 255, 255, 0))
    mono.putalpha(alpha)
    mono.save(ICON / "adaptive_monochrome.png", optimize=True)
    print("icons written")


if __name__ == "__main__":
    main()
