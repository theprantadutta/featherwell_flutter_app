"""Builds the icon sources on the sunny gold background (owner's pick over the pale sky).

The bird comes from assets/icon/adaptive_foreground.png (already padded to the adaptive safe zone).
Writes: assets/icon/{app_icon,adaptive_background,web_icon}.png and docs/store/{google-play-icon-512,app-store-icon-1024}.png.
Then: dart run flutter_launcher_icons -f flutter_launcher_icons.yaml (and revert its pbxproj/Info.plist edits).
Run: python tool/make_icons.py   (needs Pillow)
"""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ICON = ROOT / "assets" / "icon"
STORE = ROOT / "docs" / "store"
TOP, BOTTOM = (255, 214, 90), (255, 166, 60)
FULL_SCALE = 1.38  # The full-bleed icon's bird is this much larger than the adaptive one.


def gradient(n: int = 1024) -> Image.Image:
    g = Image.new("RGB", (1, n))
    for y in range(n):
        t = y / (n - 1)
        g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(TOP, BOTTOM)))
    return g.resize((n, n))


def main():
    bird = Image.open(ICON / "adaptive_foreground.png").convert("RGBA")
    gradient().save(ICON / "adaptive_background.png", optimize=True)

    full = gradient().convert("RGBA")
    big = bird.resize((round(1024 * FULL_SCALE),) * 2, Image.LANCZOS)
    off = (1024 - big.width) // 2
    full.alpha_composite(big, (off, off + 2))
    full = full.convert("RGB")
    for path in (ICON / "app_icon.png", ICON / "web_icon.png", STORE / "app-store-icon-1024.png"):
        full.save(path, optimize=True)
    full.resize((512, 512), Image.LANCZOS).save(STORE / "google-play-icon-512.png", optimize=True)
    print("icons written")


if __name__ == "__main__":
    main()
