"""Renders the App Store previews (iPhone 886x1920, iPad 1200x1600) from simulator recordings; see README.md.

Run: python3 tool/app_previews/render.py <raw dir> [iphone|ipad]   (needs Pillow and ffmpeg)
"""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
OUT = ROOT / "app_store_previews"
FPS, FADE = 30, 0.3
INK, SOFT = (27, 42, 74), (70, 86, 120)


def font(name, size):
    return ImageFont.truetype(str(ROOT / "assets" / "fonts" / f"{name}.ttf"), size)


def caption(seg, w, h, scale, path):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    tf, sf = font("Fredoka-700", round(50 * scale)), font("Nunito-700", round(26 * scale))
    sub = seg.get("sub")
    pw = round(max(tf.getlength(seg["title"]), sf.getlength(sub) if sub else 0) + 76 * scale)
    ph = round((132 if sub else 92) * scale)
    x, y = (w - pw) // 2, round(seg["y"] * h) - ph // 2
    box = (x, y, x + pw, y + ph)
    shadow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((x, y + 8, x + pw, y + ph + 8), 40, fill=(27, 42, 74, 90))
    im.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(12)))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle(box, round(40 * scale), fill=(255, 255, 255, 255))
    d.text((w / 2, y + round((48 if sub else 46) * scale)), seg["title"], font=tf, fill=INK, anchor="mm")
    if sub:
        d.text((w / 2, y + round(98 * scale)), sub, font=sf, fill=SOFT, anchor="mm")
    im.save(path)


def render(device, spec, music, raw):
    w, h = spec["size"]
    segs = spec["segments"]
    total = sum(s["b"] - s["a"] for s in segs)
    assert 15 <= total <= 30, f"{device}: {total:.1f} s, the App Store takes 15 to 30"
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        inputs = ["-i", str(raw / f"{device}.mov")]
        n = len(segs)
        f = [f"[0:v]fps={FPS},split={n}" + "".join(f"[p{i}]" for i in range(n))]
        for i, s in enumerate(segs):
            dur = s["b"] - s["a"]
            caption(s, w, h, spec["scale"], tmp / f"cap{i}.png")
            inputs += ["-loop", "1", "-framerate", str(FPS), "-t", str(dur), "-i", str(tmp / f"cap{i}.png")]
            f.append(f"[p{i}]trim={s['a']}:{s['b']},setpts=PTS-STARTPTS,scale={w}:{h}:flags=lanczos,setsar=1[v{i}]")
            f.append(f"[{i + 1}:v]format=rgba,fade=t=in:st=0:d={FADE}:alpha=1,fade=t=out:st={dur - FADE}:d={FADE}:alpha=1[c{i}]")
            f.append(f"[v{i}][c{i}]overlay=0:0:shortest=1,format=yuv420p[s{i}]")
        f.append("".join(f"[s{i}]" for i in range(n)) + f"concat=n={n}:v=1:a=0,fade=t=in:d=0.3,fade=t=out:st={total - 0.4}:d=0.4[v]")
        # Each instrument joins when its flock completes on screen, like in the game.
        joins = {"bed": 0.0}
        at = 0.0
        for s in segs:
            if "stem" in s:
                joins[s["stem"]] = at + s["join"]
            at += s["b"] - s["a"]
        for k, (stem, start) in enumerate(joins.items()):
            inputs += ["-stream_loop", "-1", "-i", str(ROOT / music / f"{stem}.ogg")]
            f.append(f"[{n + 1 + k}:a]atrim=0:{total},asetpts=PTS-STARTPTS,volume='min(1,max(0,(t-{start})/0.2+{int(start == 0)}))':eval=frame[a{k}]")
        f.append("".join(f"[a{k}]" for k in range(len(joins))) +
                 f"amix=inputs={len(joins)}:normalize=0,volume=0.9,alimiter=limit=0.95,afade=t=in:d=0.5,afade=t=out:st={total - 2}:d=2,aformat=channel_layouts=stereo[a]")
        OUT.mkdir(exist_ok=True)
        out = OUT / f"{device}-{w}x{h}.mp4"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *inputs, "-filter_complex", ";".join(f),
                        "-map", "[v]", "-map", "[a]", "-t", str(total), "-c:v", "libx264", "-profile:v", "high", "-level", "4.0",
                        "-preset", "slow", "-crf", "20", "-maxrate", "6M", "-bufsize", "12M", "-pix_fmt", "yuv420p", "-r", str(FPS),
                        "-c:a", "aac", "-b:a", "256k", "-ar", "48000", "-movflags", "+faststart", str(out)], check=True)
        print(f"saved {out} ({total:.1f} s, {out.stat().st_size / 1e6:.1f} MB)")


def main():
    raw = Path(sys.argv[1])
    scenes = json.loads((HERE / "scenes.json").read_text(encoding="utf-8"))
    for device, spec in scenes["devices"].items():
        if len(sys.argv) < 3 or sys.argv[2] == device:
            render(device, spec, scenes["music"], raw)


if __name__ == "__main__":
    main()
