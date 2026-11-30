"""Renders the 1920x1080 promo video (Play listing + YouTube) from the raw tablet clips.

Record first with tool/promo/record.sh (clips land in tool/promo/raw/, not committed).
Run: python tool/promo/render.py [out.mp4]   (needs Pillow and imageio_ffmpeg)
Layout: the tablet screen on a stitched felt card, left of center; caption title + subline on the right;
intro and outro cards with the icon and name. Music: the game's own biome song (bed + all six stems).
"""
import json
import subprocess
import sys
from pathlib import Path

import imageio_ffmpeg
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
FONTS = ROOT / "assets" / "fonts"
WORK = HERE / "work"
FF = imageio_ffmpeg.get_ffmpeg_exe()
W, H, FPS = 1920, 1080, 30
INK, SOFT, BLUE = (27, 42, 74), (70, 86, 120), (46, 143, 230)
INTRO, OUTRO, FADE = 3.0, 4.0, 0.35
# Screen card: the 800x1340 capture (status/gesture bars cropped) scaled to fit this height.
CROP_TOP, CROP_BOTTOM = 40, 20
SCREEN_H = 940
SCREEN_W = round(800 * SCREEN_H / (1340 - CROP_TOP - CROP_BOTTOM))
SX, SY = 300, (H - SCREEN_H) // 2


def font(name, size):
    return ImageFont.truetype(str(FONTS / f"{name}.ttf"), size)


def sky():
    g = Image.new("RGB", (1, H))
    for y in range(H):
        t = y / (H - 1)
        g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip((206, 232, 255), (240, 248, 255))))
    im = g.resize((W, H)).convert("RGBA")
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for cx, cy, s in [(1500, 150, 1.4), (1800, 860, 1.1), (140, 960, 1.0)]:
        for dx, dy, r in [(-60, 10, 38), (-15, -14, 52), (40, 0, 44), (78, 16, 30)]:
            d.ellipse((cx + (dx - r) * s, cy + (dy - r) * s, cx + (dx + r) * s, cy + (dy + r) * s), fill=(255, 255, 255, 190))
        d.rounded_rectangle((cx - 98 * s, cy + 6 * s, cx + 108 * s, cy + 46 * s), int(20 * s), fill=(255, 255, 255, 190))
    im.alpha_composite(layer)
    return im


def background():
    im = sky()
    pad = 22
    box = (SX - pad, SY - pad, SX + SCREEN_W + pad, SY + SCREEN_H + pad)
    shadow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((box[0], box[1] + 22, box[2], box[3] + 22), 56, fill=(27, 42, 74, 70))
    im.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(30)))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle(box, 56, fill=(255, 255, 255))
    # Felt stitch inside the card edge.
    ring = Image.new("L", im.size, 0)
    ImageDraw.Draw(ring).rounded_rectangle((box[0] + 10, box[1] + 10, box[2] - 10, box[3] - 10), 46, outline=255, width=4)
    stripes = Image.new("L", im.size, 0)
    sd = ImageDraw.Draw(stripes)
    for p in range(-H, W + H, 34):
        sd.polygon([(p, 0), (p + 20, 0), (p + 20 + H, H), (p + H, H)], fill=255)
    im.paste((198, 214, 238, 255), (0, 0), Image.composite(ring, Image.new("L", im.size, 0), stripes))
    # Brand row, top right.
    icon = Image.open(ROOT / "docs" / "store" / "google-play-icon-512.png").convert("RGBA").resize((72, 72), Image.LANCZOS)
    m = Image.new("L", icon.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, 71, 71), 18, fill=255)
    im.paste(icon, (1010, 90), m)
    d.text((1098, 126), "Featherwell", font=font("Fredoka-600", 46), fill=INK, anchor="lm")
    return im.convert("RGB")


def mask():
    m = Image.new("L", (SCREEN_W, SCREEN_H), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, SCREEN_W - 1, SCREEN_H - 1), 34, fill=255)
    return m


def wrap(text, f, width):
    lines, line = [], ""
    for w in text.split():
        t = f"{line} {w}".strip()
        if f.getlength(t) <= width or not line:
            line = t
        else:
            lines.append(line)
            line = w
    return lines + [line]


def caption(i, seg):
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    x, y = 1010, 360
    tf, sf = font("Fredoka-700", 84), font("Nunito-700", 40)
    for line in wrap(seg["title"], tf, 840):
        d.text((x, y), line, font=tf, fill=INK)
        y += 98
    y += 18
    for line in wrap(seg["sub"], sf, 800):
        d.text((x, y), line, font=sf, fill=SOFT)
        y += 54
    path = WORK / f"cap{i:02d}.png"
    im.save(path)
    return path


def card(name, title, sub):
    im = sky()
    d = ImageDraw.Draw(im)
    icon = Image.open(ROOT / "docs" / "store" / "google-play-icon-512.png").convert("RGBA").resize((260, 260), Image.LANCZOS)
    m = Image.new("L", icon.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, 259, 259), 62, fill=255)
    shadow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((830, 188, 1090, 448), 62, fill=(27, 42, 74, 70))
    im.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(20)))
    im.paste(icon, (830, 170), m)
    # The six felt birds on a branch along the bottom.
    d.rounded_rectangle((360, 980, 1560, 1010), 15, fill=(140, 92, 60))
    for i, species in enumerate(["robin", "bluebird", "finch", "parakeet", "cardinal", "owl"]):
        b = Image.open(ROOT / "docs" / "store" / "birds" / f"{species}.png").convert("RGBA").resize((170, 170), Image.LANCZOS)
        im.alpha_composite(b, (420 + i * 185, 830))
    d.text((W / 2, 510), title, font=font("Fredoka-700", 112), fill=INK, anchor="ma")
    d.text((W / 2, 650), sub, font=font("Nunito-800", 44), fill=BLUE, anchor="ma")
    path = WORK / f"{name}.png"
    im.convert("RGB").save(path)
    return path


def music(total, out):
    folder = ROOT / json.loads((HERE / "scenes.json").read_text(encoding="utf-8"))["music"]
    stems = ["bed", "robin", "bluebird", "finch", "parakeet", "cardinal", "owl"]
    inputs, mix = [], []
    for i, s in enumerate(stems):
        inputs += ["-stream_loop", "-1", "-i", str(folder / f"{s}.ogg")]
        # The song builds like the game: the bed first, then one instrument joins every few seconds.
        start = 0 if i == 0 else 2.5 + (i - 1) * 6.5
        mix.append(f"[{i}:a]atrim=0:{total},asetpts=PTS-STARTPTS,volume='if(lt(t,{start}),0,1)':eval=frame[s{i}]")
    graph = ";".join(mix) + ";" + "".join(f"[s{i}]" for i in range(len(stems)))
    graph += f"amix=inputs={len(stems)}:normalize=0,volume=0.9,afade=t=in:d=1,afade=t=out:st={total - 2.5}:d=2.5[a]"
    subprocess.run([FF, "-y", "-loglevel", "error", *inputs, "-filter_complex", graph, "-map", "[a]",
                    "-ar", "48000", "-c:a", "pcm_s16le", str(out)], check=True)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "featherwell-promo-1920x1080.mp4"
    WORK.mkdir(exist_ok=True)
    segs = json.loads((HERE / "scenes.json").read_text(encoding="utf-8"))["segments"]
    bg = WORK / "bg.png"
    background().save(bg)
    mk = WORK / "mask.png"
    mask().save(mk)
    intro = card("intro", "Featherwell", "Sort the birds. Build the song.")
    outro = card("outro", "Featherwell", "Free on Google Play")

    inputs = ["-loop", "1", "-t", str(INTRO), "-i", str(intro), "-loop", "1", "-i", str(bg), "-i", str(mk)]
    clips = sorted({s["src"] for s in segs})
    for c in clips:
        inputs += ["-i", str(HERE / "raw" / f"{c}.mp4")]
    caps = [caption(i, s) for i, s in enumerate(segs)]
    for p in caps:
        inputs += ["-loop", "1", "-i", str(p)]
    inputs += ["-loop", "1", "-t", str(OUTRO), "-i", str(outro)]
    cap0 = 3 + len(clips)
    outro_idx = cap0 + len(caps)

    f = [f"[2:v]format=gray,scale={SCREEN_W}:{SCREEN_H}[mk]", f"[mk]split={len(segs)}" + "".join(f"[m{i}]" for i in range(len(segs)))]
    for i, s in enumerate(segs):
        src = 3 + clips.index(s["src"])
        dur = s["b"] - s["a"]
        f.append(f"[{src}:v]fps={FPS},trim={s['a']}:{s['b']},setpts=PTS-STARTPTS,"
                 f"crop=800:{1340 - CROP_TOP - CROP_BOTTOM}:0:{CROP_TOP},scale={SCREEN_W}:{SCREEN_H},format=rgba[c{i}]")
        f.append(f"[c{i}][m{i}]alphamerge[r{i}]")
        f.append(f"[1:v]trim=0:{dur},setpts=PTS-STARTPTS,fps={FPS}[b{i}]")
        f.append(f"[b{i}][r{i}]overlay={SX}:{SY}[v{i}]")
        f.append(f"[{cap0 + i}:v]trim=0:{dur},setpts=PTS-STARTPTS,fps={FPS},format=rgba,"
                 f"fade=t=in:st=0:d={FADE}:alpha=1,fade=t=out:st={dur - FADE}:d={FADE}:alpha=1[t{i}]")
        f.append(f"[v{i}][t{i}]overlay=0:0,format=yuv420p,setsar=1[s{i}]")
    f.append(f"[0:v]fps={FPS},format=yuv420p,setsar=1,fade=t=out:st={INTRO - 0.4}:d=0.4[in]")
    f.append(f"[{outro_idx}:v]fps={FPS},format=yuv420p,setsar=1,fade=t=in:d=0.4[out]")
    f.append("[in]" + "".join(f"[s{i}]" for i in range(len(segs))) + f"[out]concat=n={len(segs) + 2}:v=1:a=0[v]")

    total = INTRO + OUTRO + sum(s["b"] - s["a"] for s in segs)
    wav = WORK / "music.wav"
    music(total, wav)
    inputs += ["-i", str(wav)]
    audio_idx = outro_idx + 1
    subprocess.run([FF, "-y", "-loglevel", "error", *inputs, "-filter_complex", ";".join(f),
                    "-map", "[v]", "-map", f"{audio_idx}:a", "-c:v", "libx264", "-preset", "medium", "-crf", "19",
                    "-pix_fmt", "yuv420p", "-r", str(FPS), "-c:a", "aac", "-b:a", "192k", "-shortest",
                    "-movflags", "+faststart", str(out)], check=True)
    print(f"saved {out} ({total:.1f} s)")


if __name__ == "__main__":
    main()
