"""Renders every phase scene (day over night) into one contact sheet: python tool/scenery/preview.py out.png"""
import io
import sys
from pathlib import Path

import resvg_py
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent.parent
PHASES = ["hatchling", "fledgling", "songbird", "chorus", "flockLeader", "maestro"]
LAYERS = ["0-sky", "1-far", "2-mid", "3-near", "4-glow"]


def scene(phase, time, w=390, h=844):
    base = None
    for layer in LAYERS:
        path = ROOT / "assets" / "backgrounds" / "phases" / phase / time / f"{layer}.svg"
        png = resvg_py.svg_to_bytes(svg_path=str(path), width=w, height=h)
        im = Image.open(io.BytesIO(bytes(png))).convert("RGBA")
        base = im if base is None else Image.alpha_composite(base, im)
    return base.convert("RGB")


def main():
    out = Image.new("RGB", (195 * len(PHASES), 422 * 2), "white")
    for i, p in enumerate(PHASES):
        for j, t in enumerate(["day", "night"]):
            out.paste(scene(p, t).resize((195, 422)), (i * 195, j * 422))
    out.save(sys.argv[1])


if __name__ == "__main__":
    main()
