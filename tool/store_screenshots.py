"""Fits raw captures to Play sizes: python tool/store_screenshots.py (needs Pillow)."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
# Status and gesture bar heights in px (A24 77/42, Tab A9 40/20), cropped so no clock or battery shows.
BARS = {"screenshots": (77, 42), "tablet_screenshots": (40, 20)}
JOBS = [
    ("screenshots", "play_store_screenshots", (1080, 1920)),
    ("tablet_screenshots", "tablet_play_store_screenshots/7-inch-1080x1920", (1080, 1920)),
    ("tablet_screenshots", "tablet_play_store_screenshots/10-inch-1440x2560", (1440, 2560)),
]


def fit(src: Image.Image, size: tuple[int, int]) -> Image.Image:
    # Scale the capture to fit, then stretch its outermost pixels into the margins.
    w, h = size
    scale = min(w / src.width, h / src.height)
    shot = src.resize((round(src.width * scale), round(src.height * scale)), Image.LANCZOS)
    x, y = (w - shot.width) // 2, (h - shot.height) // 2
    canvas = Image.new("RGB", size)
    canvas.paste(shot, (x, y))
    if y:
        canvas.paste(shot.crop((0, 0, shot.width, 1)).resize((shot.width, y)), (x, 0))
        canvas.paste(shot.crop((0, shot.height - 1, shot.width, shot.height)).resize((shot.width, h - y - shot.height)), (x, y + shot.height))
    if x:
        canvas.paste(shot.crop((0, 0, 1, shot.height)).resize((x, shot.height)), (0, y))
        canvas.paste(shot.crop((shot.width - 1, 0, shot.width, shot.height)).resize((w - x - shot.width, shot.height)), (x + shot.width, y))
    return canvas


for src_dir, out_dir, size in JOBS:
    shots = sorted((ROOT / src_dir).glob("*.png"))
    out = ROOT / out_dir
    out.mkdir(parents=True, exist_ok=True)
    for p in shots:
        img = Image.open(p).convert("RGB")
        top, bottom = BARS[src_dir]
        fit(img.crop((0, top, img.width, img.height - bottom)), size).save(out / p.name, optimize=True)
    print(f"{len(shots)} -> {out_dir} {size[0]}x{size[1]}")
