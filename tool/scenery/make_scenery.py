"""Generates the per-phase board scenery: assets/backgrounds/phases/<phase>/<day|night>/{0-sky,1-far,2-mid,3-near,4-glow}.svg.

Felt look: soft shapes with a dashed stitch line just inside each edge. Dashes are emitted as explicit
path segments because flutter_svg has no stroke-dasharray. Layers share the 390x844 design space:
the sky is top-anchored, the rest bottom-anchored (see SceneArt.renderBackdrop), so ground lines stay
where the tree stands (top of the near ground around y 660-700).
Run: python tool/scenery/make_scenery.py
"""
import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
OUT = ROOT / "assets" / "backgrounds" / "phases"
W, H = 390, 844


def f(v):
    return f"{v:.1f}".rstrip("0").rstrip(".")


def svg(body, defs=""):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">'
            f'{"<defs>" + defs + "</defs>" if defs else ""}{body}</svg>')


def dashes(points, dash=5.0, gap=3.5):
    """Splits a polyline into dash segments: 'M..L..' runs."""
    out, carry, drawing, seg = [], 0.0, True, []
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        d = math.hypot(x1 - x0, y1 - y0)
        t = 0.0
        while t < d:
            left = (dash if drawing else gap) - carry
            step = min(left, d - t)
            ax, ay = x0 + (x1 - x0) * t / d, y0 + (y1 - y0) * t / d
            bx, by = x0 + (x1 - x0) * (t + step) / d, y0 + (y1 - y0) * (t + step) / d
            if drawing:
                if not seg:
                    seg.append((ax, ay))
                seg.append((bx, by))
            t += step
            carry += step
            if carry >= (dash if drawing else gap) - 1e-6:
                if drawing and len(seg) > 1:
                    out.append("M" + " L".join(f"{f(x)},{f(y)}" for x, y in seg))
                seg = []
                drawing = not drawing
                carry = 0.0
    if drawing and len(seg) > 1:
        out.append("M" + " L".join(f"{f(x)},{f(y)}" for x, y in seg))
    return " ".join(out)


def stitch_line(points, color, width=1.3, opacity=0.6, dash=5, gap=3.5):
    d = dashes(points, dash, gap)
    return (f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" '
            f'stroke-linecap="round" opacity="{opacity}"/>') if d else ""


def circle_pts(cx, cy, r, a0=0, a1=2 * math.pi, n=48):
    return [(cx + r * math.cos(a0 + (a1 - a0) * i / n), cy + r * math.sin(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]


def felt_circle(cx, cy, r, fill, stitch, op=0.55, inset=3.2):
    return (f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="{fill}"/>'
            + (stitch_line(circle_pts(cx, cy, r - inset, math.pi, 2 * math.pi), stitch, 1.2, op) if r > 9 else ""))


def ridge(y_base, amp, waves, phase, step=6):
    """Top contour of a hill band across the full width."""
    pts = []
    for x in range(-10, W + 11, step):
        y = y_base
        for a, w, p in zip(amp, waves, phase):
            y += a * math.sin(2 * math.pi * x / w + p)
        pts.append((x, y))
    return pts


def band(pts, fill, stitch=None, op=0.5, inset=7):
    d = "M" + " L".join(f"{f(x)},{f(y)}" for x, y in pts) + f" L{W + 10},{H + 4} L-10,{H + 4} Z"
    s = f'<path d="{d}" fill="{fill}"/>'
    if stitch:
        s += stitch_line([(x, y + inset) for x, y in pts], stitch, 1.4, op)
    return s


def cloud(cx, cy, s, fill, stitch, op=0.5, opacity=1.0):
    parts = [(-26, 6, 17), (-6, -6, 23), (17, 0, 19), (34, 8, 13)]
    body = "".join(f'<circle cx="{f(cx + dx * s)}" cy="{f(cy + dy * s)}" r="{f(r * s)}"/>' for dx, dy, r in parts)
    body += f'<rect x="{f(cx - 42 * s)}" y="{f(cy + 2 * s)}" width="{f(88 * s)}" height="{f(20 * s)}" rx="{f(10 * s)}"/>'
    st = stitch_line([(cx - 36 * s, cy + 14 * s), (cx + 40 * s, cy + 14 * s)], stitch, 1.1, op)
    return f'<g fill="{fill}" opacity="{opacity}">{body}</g>{st}'


def sun(cx, cy, r, core, ray, halo, rays_n=12, ray_len=14):
    s = f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r * 2.6)}" fill="url(#{halo})"/>'
    for i in range(rays_n):
        a = i * 360 / rays_n
        s += (f'<g transform="translate({f(cx)} {f(cy)}) rotate({f(a)})">'
              f'<path d="M-4.5,{f(-r - 6)} Q0,{f(-r - 6 - ray_len)} 4.5,{f(-r - 6)} Z" fill="{ray}"/></g>')
    s += f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="{core}"/>'
    s += stitch_line(circle_pts(cx, cy, r - 4), "#FFF3C4", 1.3, 0.8)
    return s


def moon(cx, cy, r, core, halo, craters="#E8D9A8", crescent=None):
    s = f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r * 2.4)}" fill="url(#{halo})"/>'
    s += f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="{core}"/>'
    if crescent:
        s += f'<circle cx="{f(cx + r * 0.42)}" cy="{f(cy - r * 0.18)}" r="{f(r * 0.92)}" fill="{crescent}"/>'
    else:
        for dx, dy, cr in [(-0.3, -0.2, 0.18), (0.25, 0.25, 0.13), (0.1, -0.35, 0.09)]:
            s += f'<circle cx="{f(cx + dx * r)}" cy="{f(cy + dy * r)}" r="{f(cr * r)}" fill="{craters}" opacity="0.8"/>'
        s += stitch_line(circle_pts(cx, cy, r - 4), "#FFFBEA", 1.2, 0.6)
    return s


def stars(rnd, n, ymax, color="#FFF6D8", big=6):
    s = ""
    for _ in range(n):
        x, y = rnd.uniform(6, W - 6), rnd.uniform(8, ymax)
        r = rnd.choice([0.8, 1.0, 1.2, 1.5])
        s += f'<circle cx="{f(x)}" cy="{f(y)}" r="{r}" fill="{color}" opacity="{rnd.uniform(0.5, 1):.2f}"/>'
    for _ in range(big):
        x, y = rnd.uniform(20, W - 20), rnd.uniform(20, ymax * 0.8)
        s += (f'<path d="M{f(x)},{f(y - 5)} L{f(x + 1.4)},{f(y - 1.4)} L{f(x + 5)},{f(y)} L{f(x + 1.4)},{f(y + 1.4)} '
              f'L{f(x)},{f(y + 5)} L{f(x - 1.4)},{f(y + 1.4)} L{f(x - 5)},{f(y)} L{f(x - 1.4)},{f(y - 1.4)} Z" fill="{color}"/>')
    return s


def tree_round(x, y, s, leaf, leaf2, trunk, stitch):
    out = f'<rect x="{f(x - 3 * s)}" y="{f(y - 18 * s)}" width="{f(6 * s)}" height="{f(20 * s)}" rx="{f(2 * s)}" fill="{trunk}"/>'
    out += felt_circle(x - 9 * s, y - 24 * s, 12 * s, leaf2, stitch, 0.45)
    out += felt_circle(x + 9 * s, y - 25 * s, 12 * s, leaf2, stitch, 0.45)
    out += felt_circle(x, y - 33 * s, 15 * s, leaf, stitch, 0.5)
    return out


def tree_blossom(x, y, s, leaf, leaf2, trunk, stitch, dots="#FFFFFF"):
    out = tree_round(x, y, s, leaf, leaf2, trunk, stitch)
    rnd = random.Random(int(x * 13 + y))
    for _ in range(5):
        out += f'<circle cx="{f(x + rnd.uniform(-16, 16) * s)}" cy="{f(y - rnd.uniform(18, 42) * s)}" r="{f(1.8 * s)}" fill="{dots}" opacity="0.85"/>'
    return out


def tree_pine(x, y, s, leaf, leaf2, trunk, stitch):
    out = f'<rect x="{f(x - 2.5 * s)}" y="{f(y - 10 * s)}" width="{f(5 * s)}" height="{f(12 * s)}" fill="{trunk}"/>'
    for i, (w, h, c) in enumerate([(20, 22, leaf2), (16, 20, leaf), (11, 16, leaf)]):
        top = y - (14 + i * 11) * s - h * s
        base = y - (8 + i * 11) * s
        out += f'<path d="M{f(x)},{f(top)} L{f(x + w * s)},{f(base)} L{f(x - w * s)},{f(base)} Z" fill="{c}"/>'
    out += stitch_line([(x - 13 * s, y - 11 * s), (x + 13 * s, y - 11 * s)], stitch, 1, 0.5, 3, 2.5)
    return out


def flower(x, y, s, petal, center, stem):
    out = f'<path d="M{f(x)},{f(y)} L{f(x)},{f(y + 9 * s)}" stroke="{stem}" stroke-width="{f(1.4 * s)}" stroke-linecap="round"/>'
    for i in range(5):
        a = i * 2 * math.pi / 5
        out += f'<circle cx="{f(x + math.cos(a) * 3.2 * s)}" cy="{f(y + math.sin(a) * 3.2 * s)}" r="{f(2.6 * s)}" fill="{petal}"/>'
    out += f'<circle cx="{f(x)}" cy="{f(y)}" r="{f(1.8 * s)}" fill="{center}"/>'
    return out


def lantern(x, y, s, body):
    """A hanging lantern on a short post; its glow goes in the glow layer."""
    out = f'<path d="M{f(x)},{f(y)} L{f(x)},{f(y - 34 * s)} L{f(x + 9 * s)},{f(y - 34 * s)}" fill="none" stroke="#3A3046" stroke-width="{f(2 * s)}" stroke-linecap="round"/>'
    out += f'<rect x="{f(x + 4 * s)}" y="{f(y - 32 * s)}" width="{f(10 * s)}" height="{f(13 * s)}" rx="{f(2.5 * s)}" fill="{body}"/>'
    return out


def glow(x, y, r, gid, opacity=1.0):
    return f'<circle cx="{f(x)}" cy="{f(y)}" r="{f(r)}" fill="url(#{gid})" opacity="{opacity}"/>'


def radial(gid, color, a0=0.7, mid=0.25):
    return (f'<radialGradient id="{gid}" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="{color}" stop-opacity="{a0}"/>'
            f'<stop offset="0.45" stop-color="{color}" stop-opacity="{mid}"/><stop offset="1" stop-color="{color}" stop-opacity="0"/></radialGradient>')


def linear(gid, stops, x2=0, y2=1):
    parts = []
    for o, c, a in stops:
        op = "" if a is None else f' stop-opacity="{a}"'
        parts.append(f'<stop offset="{o}" stop-color="{c}"{op}/>')
    return f'<linearGradient id="{gid}" x1="0" y1="0" x2="{x2}" y2="{y2}">{"".join(parts)}</linearGradient>'


def sky_rect(gid):
    return f'<rect width="{W}" height="{H}" fill="url(#{gid})"/>'


_ids = [0]


def _gid(prefix):
    _ids[0] += 1
    return f"{prefix}{_ids[0]}"


def rays(cx, cy, color, n=7, spread=70, length=520, opacity=0.18, a0=95):
    """Soft light shafts from the sun: wide wedges that fade out along their length."""
    gid = _gid("ray")
    s = (f'<defs><radialGradient id="{gid}" cx="{f(cx)}" cy="{f(cy)}" r="{f(length)}" gradientUnits="userSpaceOnUse">'
         f'<stop offset="0" stop-color="{color}" stop-opacity="{min(1, opacity * 2.2):.2f}"/>'
         f'<stop offset="1" stop-color="{color}" stop-opacity="0"/></radialGradient></defs>')
    count = max(4, n // 2 + 1)
    for i in range(count):
        a = math.radians(a0 + (i - (count - 1) / 2) * spread / count)
        w = math.radians(spread / count * 0.32)
        x1, y1 = cx + length * math.cos(a - w), cy + length * math.sin(a - w)
        x2, y2 = cx + length * math.cos(a + w), cy + length * math.sin(a + w)
        s += f'<path d="M{f(cx)},{f(cy)} L{f(x1)},{f(y1)} L{f(x2)},{f(y2)} Z" fill="url(#{gid})"/>'
    return s


def mist(y, color, opacity, height=34):
    """A soft band of mist that fades in and out vertically, never a hard bar."""
    gid = _gid("mist")
    return (f'<defs><linearGradient id="{gid}" x1="0" y1="0" x2="0" y2="1">'
            f'<stop offset="0" stop-color="{color}" stop-opacity="0"/>'
            f'<stop offset="0.5" stop-color="{color}" stop-opacity="{opacity}"/>'
            f'<stop offset="1" stop-color="{color}" stop-opacity="0"/></linearGradient></defs>'
            f'<rect x="-10" y="{f(y - height)}" width="{W + 20}" height="{height * 2}" fill="url(#{gid})"/>')


def petal(x, y, a, color):
    return (f'<g transform="translate({f(x)} {f(y)}) rotate({f(a)})"><path d="M0,0 C-3.2,-2.4 -2.6,-6.4 0,-7 C2.6,-6.4 3.2,-2.4 0,0 Z" '
            f'fill="{color}"/></g>')


def leaf(x, y, a, color):
    return f'<g transform="translate({f(x)} {f(y)}) rotate({f(a)})"><path d="M0,-6 Q5,-1 0,6 Q-5,-1 0,-6 Z" fill="{color}"/></g>'


# ---------------------------------------------------------------- phases

def hatchling(night):
    rnd = random.Random(11 + night)
    defs = sky = far = mid = near = glw = ""
    if not night:
        defs += linear("sky", [(0, "#B9D3F2", None), (0.45, "#F8D7D4", None), (0.75, "#FFE6C9", None), (1, "#FFF3DC", None)])
        defs += radial("halo", "#FFC98A", 0.85, 0.35) + radial("dew", "#FFFFFF", 0.9, 0.3)
        sky += sky_rect("sky") + rays(88, 470, "#FFE2B0", 8, 110, 700, 0.12, -62)
        sky += sun(88, 470, 30, "#FFC66B", "#FFB04F", "halo", 12, 12)
        sky += cloud(250, 150, 0.9, "#FFF4EC", "#F2D6CF", 0.5, 0.9) + cloud(95, 250, 0.6, "#FFF4EC", "#F2D6CF", 0.5, 0.75)
        sky += cloud(320, 330, 0.55, "#FFEFE6", "#F2D6CF", 0.45, 0.7)
        far += band(ridge(575, [10, 6], [260, 120], [0.5, 1.2]), "#C9E5C2", "#EEF8EA", 0.45)
        far += mist(575, "#FFFFFF", 0.45, 30)
        mid += band(ridge(625, [12, 5], [300, 140], [2.1, 0.4]), "#A6D79E", "#E3F4DD", 0.55)
        for x in (40, 330):
            mid += tree_round(x, 630, 1.1, "#8FCB86", "#7DBD74", "#9A7556", "#E7F6E2")
        near += band(ridge(690, [9, 4], [340, 110], [0.3, 2.0]), "#86C77C", "#DFF2D9", 0.6)
        for _ in range(18):
            x, y = rnd.uniform(8, W - 8), rnd.uniform(715, 830)
            near += flower(x, y, 0.75, rnd.choice(["#FFD1DC", "#FFFFFF", "#FFE59A"]), "#FFB84D", "#5FA85A")
        for _ in range(22):
            x, y = rnd.uniform(6, W - 6), rnd.uniform(700, 840)
            glw += glow(x, y, 4.5, "dew", 0.9) + f'<circle cx="{f(x)}" cy="{f(y)}" r="1.4" fill="#FFFFFF"/>'
    else:
        defs += linear("sky", [(0, "#1B1F45", None), (0.6, "#2C3366", None), (1, "#4A4F86", None)])
        defs += radial("halo", "#FFF0C8", 0.55, 0.18) + radial("fly", "#FFE58A", 0.95, 0.35)
        sky += sky_rect("sky") + stars(rnd, 28, 420, big=4)
        sky += moon(300, 120, 26, "#FFF2C8", "halo", crescent="#232A57")
        sky += cloud(110, 230, 0.6, "#3B4380", "#5A64A8", 0.45, 0.6)
        far += band(ridge(575, [10, 6], [260, 120], [0.5, 1.2]), "#24414F", "#3E6271", 0.45)
        mid += band(ridge(625, [12, 5], [300, 140], [2.1, 0.4]), "#1F3B3F", "#3B5F60", 0.5)
        for x in (40, 330):
            mid += tree_round(x, 630, 1.1, "#244A43", "#1E3F3A", "#3A2E2A", "#3E6762")
        near += band(ridge(690, [9, 4], [340, 110], [0.3, 2.0]), "#1A3236", "#36575A", 0.55)
        for _ in range(16):
            x, y = rnd.uniform(20, W - 20), rnd.uniform(470, 760)
            glw += glow(x, y, 10, "fly", 0.85) + f'<circle cx="{f(x)}" cy="{f(y)}" r="1.6" fill="#FFF8DC"/>'
    return defs, sky, far, mid, near, glw


def fledgling(night):
    rnd = random.Random(22 + night)
    defs = sky = far = mid = near = glw = ""
    if not night:
        defs += linear("sky", [(0, "#5FB8F0", None), (0.55, "#9ED7F7", None), (1, "#DDF3FC", None)])
        defs += radial("halo", "#FFE27A", 0.85, 0.3)
        sky += sky_rect("sky") + rays(318, 110, "#FFF6C9", 9, 120, 640, 0.09, 112)
        sky += sun(318, 110, 30, "#FFD54A", "#FFC23A", "halo")
        for cx, cy, s in [(90, 120, 0.8), (210, 240, 1.0), (70, 360, 0.6), (300, 400, 0.7)]:
            sky += cloud(cx, cy, s, "#FFFFFF", "#CFE6F5", 0.55)
        kx, ky = 132, 300
        sky += f'<path d="M{kx},{ky - 26} L{kx + 18},{ky} L{kx},{ky + 30} L{kx - 18},{ky} Z" fill="#FF6F61"/>'
        sky += f'<path d="M{kx},{ky - 26} L{kx},{ky + 30} M{kx - 18},{ky} L{kx + 18},{ky}" stroke="#FFE1DC" stroke-width="1.2" opacity="0.8"/>'
        tail = [(kx + i * 9, ky + 30 + 14 * math.sin(i * 0.9) + i * 9) for i in range(14)]
        sky += f'<path d="M{" L".join(f"{f(x)},{f(y)}" for x, y in tail)}" fill="none" stroke="#5B6B8C" stroke-width="1.2"/>'
        for i in (3, 7, 11):
            x, y = tail[i]
            c = ["#FFD54A", "#7BC86C", "#5AA9F0"][i % 3]
            sky += f'<path d="M{f(x - 5)},{f(y - 3)} L{f(x + 5)},{f(y + 3)} M{f(x - 5)},{f(y + 3)} L{f(x + 5)},{f(y - 3)}" stroke="{c}" stroke-width="3" stroke-linecap="round"/>'
        far += band(ridge(585, [8, 5], [240, 110], [0.9, 0.2]), "#A6DDB0", "#E6F6E8", 0.45)
        mid += band(ridge(632, [12, 4], [280, 130], [1.6, 2.2]), "#7DC883", "#DDF2DE", 0.55)
        for x, s in ((30, 1.2), (360, 1.0)):
            mid += tree_round(x, 640, s, "#66B96B", "#55A95B", "#8D6A4C", "#DDF3DD")
        near += band(ridge(692, [8, 4], [320, 100], [0.4, 1.4]), "#5DB463", "#D6F0D6", 0.6)
        for _ in range(34):
            x, y = rnd.uniform(6, W - 6), rnd.uniform(710, 836)
            near += flower(x, y, rnd.uniform(0.7, 1.05), rnd.choice(["#FF7A8A", "#FFD54A", "#FFFFFF", "#B98BF0", "#FF9D5C"]), "#FFF2B3", "#3F9447")
    else:
        defs += linear("sky", [(0, "#16203F", None), (0.6, "#24336A", None), (1, "#3B4C8A", None)])
        defs += radial("halo", "#FFF3D0", 0.6, 0.2) + radial("lamp", "#FFC56B", 0.9, 0.35)
        sky += sky_rect("sky") + stars(rnd, 40, 470, big=5)
        sky += moon(310, 116, 28, "#FFF3CF", "halo")
        sky += cloud(90, 210, 0.7, "#2E3D78", "#4C5DA0", 0.45, 0.7)
        far += band(ridge(585, [8, 5], [240, 110], [0.9, 0.2]), "#22424A", "#3D636B", 0.45)
        mid += band(ridge(632, [12, 4], [280, 130], [1.6, 2.2]), "#1D3B3E", "#39605F", 0.5)
        near += band(ridge(692, [8, 4], [320, 100], [0.4, 1.4]), "#183134", "#34575A", 0.55)
        for x, y, s in [(52, 700, 1.1), (300, 712, 1.2), (176, 760, 0.9)]:
            near += lantern(x, y, s, "#FFD98A")
            glw += glow(x + 9 * s, y - 25 * s, 46 * s, "lamp")
        for _ in range(10):
            x, y = rnd.uniform(14, W - 14), rnd.uniform(730, 836)
            near += flower(x, y, 0.75, rnd.choice(["#C7A6E0", "#9FB4E6", "#E3C6D8"]), "#FFE9A6", "#2E5A47")
    return defs, sky, far, mid, near, glw


def songbird(night):
    rnd = random.Random(33 + night)
    defs = sky = far = mid = near = glw = ""
    if not night:
        defs += linear("sky", [(0, "#F9C9DC", None), (0.55, "#FFE0EA", None), (1, "#FFF2F5", None)])
        defs += radial("halo", "#FFE08A", 0.8, 0.3)
        sky += sky_rect("sky") + rays(300, 132, "#FFF7E0", 7, 110, 600, 0.1, 116)
        sky += sun(300, 132, 27, "#FFD86A", "#FFC85A", "halo", 10)
        for cx, cy, s in [(80, 140, 0.8), (230, 260, 0.75), (110, 380, 0.55)]:
            sky += cloud(cx, cy, s, "#FFFFFF", "#F6D3E0", 0.5)
        far += band(ridge(580, [9, 5], [250, 120], [0.2, 1.7]), "#F3C8D8", "#FFEFF4", 0.45)
        for x in (60, 150, 250, 340):
            far += tree_blossom(x, 590, 0.75, "#F7B5CC", "#EFA2BE", "#B07A6A", "#FFEEF4")
        mid += band(ridge(630, [11, 5], [290, 130], [1.0, 0.6]), "#A9DA9A", "#E6F5DF", 0.55)
        for x, s in ((34, 1.25), (352, 1.1)):
            mid += tree_blossom(x, 640, s, "#F49AB8", "#E886A8", "#A06A58", "#FFE8F0")
        near += band(ridge(690, [9, 4], [330, 110], [2.4, 0.9]), "#8ACB7E", "#DDF2D7", 0.6)
        for _ in range(26):
            near += petal(rnd.uniform(6, W - 6), rnd.uniform(705, 838), rnd.uniform(0, 360), rnd.choice(["#F7B5CC", "#FFFFFF", "#F49AB8"]))
    else:
        defs += linear("sky", [(0, "#241A47", None), (0.6, "#3A2B66", None), (1, "#5A4683", None)])
        defs += radial("halo", "#FFF0D8", 0.65, 0.22) + radial("pet", "#FFC6DA", 0.75, 0.25)
        sky += sky_rect("sky") + stars(rnd, 34, 450, big=5)
        sky += moon(196, 150, 40, "#FFF2D4", "halo")
        far += band(ridge(580, [9, 5], [250, 120], [0.2, 1.7]), "#3B2C5C", "#5A4882", 0.45)
        for x in (60, 150, 250, 340):
            far += tree_blossom(x, 590, 0.75, "#7A4F86", "#6A4578", "#3A2B40", "#9C77A8", "#E7B8D4")
        mid += band(ridge(630, [11, 5], [290, 130], [1.0, 0.6]), "#25403F", "#41615E", 0.5)
        for x, s in ((34, 1.25), (352, 1.1)):
            mid += tree_blossom(x, 640, s, "#8C5A92", "#7A4E82", "#3A2B40", "#B18BBD", "#F4C6DC")
        near += band(ridge(690, [9, 4], [330, 110], [2.4, 0.9]), "#1D3436", "#395A5A", 0.55)
        for _ in range(14):
            glw += glow(rnd.uniform(10, W - 10), rnd.uniform(560, 830), 7, "pet", 0.8)
    return defs, sky, far, mid, near, glw


def chorus(night):
    rnd = random.Random(44 + night)
    defs = sky = far = mid = near = glw = ""
    river = [(195 + 70 * math.sin(i / 3.2) - (i - 12) * 2, 600 + i * 10) for i in range(25)]

    def river_path(widen):
        left = [(x - (4 + i * widen), y) for i, (x, y) in enumerate(river)]
        right = [(x + (4 + i * widen), y) for i, (x, y) in enumerate(river)][::-1]
        return "M" + " L".join(f"{f(x)},{f(y)}" for x, y in left + right) + " Z"

    if not night:
        defs += linear("sky", [(0, "#9FC7E6", None), (0.5, "#CDE6F2", None), (1, "#F1F8F6", None)])
        defs += radial("halo", "#FFF0B0", 0.7, 0.25) + radial("spark", "#FFFFFF", 0.95, 0.3)
        sky += sky_rect("sky")
        for i, c in enumerate(["#FF8A8A", "#FFB86B", "#FFE07A", "#8FD48A", "#7FB8F0", "#A99AE8"]):
            r = 260 - i * 9
            sky += f'<path d="M{f(195 - r)},540 A{r},{r} 0 0 1 {f(195 + r)},540" fill="none" stroke="{c}" stroke-width="9" opacity="0.55"/>'
        sky += sun(330, 96, 22, "#FFE27A", "#FFD25A", "halo", 10, 10)
        for cx, cy, s in [(70, 120, 0.95), (240, 180, 0.8), (130, 270, 0.6)]:
            sky += cloud(cx, cy, s, "#F4F8FB", "#C9DAE6", 0.5, 0.95)
        far += band(ridge(588, [8, 5], [230, 120], [1.2, 0.3]), "#B4DCC4", "#EAF6EF", 0.45)
        mid += band(ridge(630, [10, 4], [270, 130], [0.6, 1.9]), "#93D0A0", "#E1F3E5", 0.55)
        mid += f'<path d="{river_path(1.6)}" fill="#7CC3E8"/>'
        mid += stitch_line([(x - 2, y) for x, y in river], "#E9F6FD", 1.2, 0.7)
        for x, s in ((40, 1.15), (352, 1.05)):
            mid += tree_blossom(x, 640, s, "#F7B5CC", "#EFA2BE", "#A06A58", "#FFEEF4")
        near += band(ridge(694, [8, 4], [320, 100], [1.1, 0.2]), "#7EC383", "#DAF0DA", 0.6)
        for _ in range(10):
            x, y = rnd.uniform(20, W - 20), rnd.uniform(722, 830)
            near += f'<ellipse cx="{f(x)}" cy="{f(y)}" rx="{f(rnd.uniform(9, 16))}" ry="3.5" fill="#A8DCF3" opacity="0.85"/>'
        for _ in range(18):
            glw += glow(rnd.uniform(10, W - 10), rnd.uniform(560, 830), 4, "spark", 0.9)
    else:
        defs += linear("sky", [(0, "#14223F", None), (0.6, "#22365F", None), (1, "#33507E", None)])
        defs += radial("halo", "#FFF3D0", 0.55, 0.2) + radial("lamp", "#FFB05A", 0.95, 0.35)
        sky += sky_rect("sky") + stars(rnd, 36, 480, big=4)
        sky += moon(72, 110, 22, "#FFF1CC", "halo", crescent="#1B2A4A")
        far += band(ridge(588, [8, 5], [230, 120], [1.2, 0.3]), "#203B4B", "#3C5D6E", 0.45)
        mid += band(ridge(630, [10, 4], [270, 130], [0.6, 1.9]), "#1C3540", "#38585F", 0.5)
        mid += f'<path d="{river_path(1.6)}" fill="#2B4D74"/>'
        mid += stitch_line([(x - 2, y) for x, y in river], "#5C84B0", 1.2, 0.7)
        near += band(ridge(694, [8, 4], [320, 100], [1.1, 0.2]), "#183036", "#33545A", 0.55)
        for i in range(7, 24, 3):
            x, y = river[i]
            x += rnd.uniform(-8, 8)
            mid += f'<path d="M{f(x - 7)},{f(y + 4)} L{f(x + 7)},{f(y + 4)} L{f(x + 5)},{f(y - 6)} L{f(x - 5)},{f(y - 6)} Z" fill="#FFCF7A"/>'
            glw += glow(x, y, 26, "lamp", 0.9) + glow(x, y + 14, 14, "lamp", 0.5)
    return defs, sky, far, mid, near, glw


def flock_leader(night):
    rnd = random.Random(55 + night)
    defs = sky = far = mid = near = glw = ""
    if not night:
        defs += linear("sky", [(0, "#F6C477", None), (0.5, "#FBD9A0", None), (1, "#FFEFCF", None)])
        defs += radial("halo", "#FFC060", 0.85, 0.35)
        sky += sky_rect("sky") + rays(110, 420, "#FFE6B8", 8, 110, 700, 0.11, -68)
        sky += sun(110, 420, 32, "#FFB648", "#FF9F3A", "halo", 12, 13)
        for cx, cy, s in [(270, 140, 0.85), (300, 280, 0.6)]:
            sky += cloud(cx, cy, s, "#FFF3E0", "#F2D3A8", 0.5, 0.9)
        far += band(ridge(582, [9, 5], [250, 120], [0.7, 2.0]), "#E9B77C", "#FBE4C6", 0.45)
        for x in (50, 140, 240, 330):
            far += tree_round(x, 592, 0.7, rnd.choice(["#E58C4A", "#D96E3E", "#E8A84E"]), "#C9653A", "#8A5A3C", "#FBE2C6")
        mid += band(ridge(630, [11, 5], [290, 130], [2.6, 0.5]), "#D9984F", "#F8DDB8", 0.55)
        for x, s, kind in ((36, 1.2, 0), (352, 1.1, 1)):
            mid += (tree_round if kind == 0 else tree_pine)(x, 640, s, "#D9653A", "#C85530", "#7A4E33", "#FBD9B8")
        near += band(ridge(692, [9, 4], [330, 110], [0.2, 1.5]), "#C47E3E", "#F3D3AD", 0.6)
        for _ in range(30):
            near += leaf(rnd.uniform(6, W - 6), rnd.uniform(708, 838), rnd.uniform(0, 360), rnd.choice(["#E5653A", "#F2A23E", "#C9452E", "#E8C24E"]))
        for x, y in [(70, 740), (300, 760), (200, 800)]:
            near += f'<rect x="{f(x - 2)}" y="{f(y - 8)}" width="4" height="9" fill="#FFF3E0"/><path d="M{f(x - 8)},{f(y - 8)} Q{f(x)},{f(y - 18)} {f(x + 8)},{f(y - 8)} Z" fill="#D9453A"/>'
    else:
        defs += linear("sky", [(0, "#1E1A33", None), (0.6, "#33284A", None), (1, "#4F3B55", None)])
        defs += radial("halo", "#FFB45E", 0.7, 0.25)
        sky += sky_rect("sky") + stars(rnd, 30, 420, big=4)
        sky += moon(270, 150, 44, "#FFB867", "halo", craters="#E9964A")
        far += band(ridge(582, [9, 5], [250, 120], [0.7, 2.0]), "#3E2B3E", "#5D4459", 0.45)
        far += mist(600, "#C9B6D8", 0.22, 30)
        mid += band(ridge(630, [11, 5], [290, 130], [2.6, 0.5]), "#33283A", "#544357", 0.5)
        for x, s, kind in ((36, 1.2, 0), (352, 1.1, 1)):
            mid += (tree_round if kind == 0 else tree_pine)(x, 640, s, "#5C3A3E", "#4E3236", "#2E2228", "#7D5A5E")
        mid += mist(655, "#D7C7E3", 0.2, 26)
        near += band(ridge(692, [9, 4], [330, 110], [0.2, 1.5]), "#2B2230", "#4A3D4E", 0.55)
        glw += mist(712, "#E4D8EE", 0.16, 34)
    return defs, sky, far, mid, near, glw


def maestro(night):
    rnd = random.Random(66 + night)
    defs = sky = far = mid = near = glw = ""

    def bandstand(x, y, s, roof, post, floor):
        out = f'<rect x="{f(x - 30 * s)}" y="{f(y - 4 * s)}" width="{f(60 * s)}" height="{f(6 * s)}" rx="{f(2 * s)}" fill="{floor}"/>'
        for dx in (-24, -8, 8, 24):
            out += f'<rect x="{f(x + dx * s - 1.5 * s)}" y="{f(y - 30 * s)}" width="{f(3 * s)}" height="{f(27 * s)}" fill="{post}"/>'
        out += f'<path d="M{f(x - 36 * s)},{f(y - 29 * s)} Q{f(x)},{f(y - 60 * s)} {f(x + 36 * s)},{f(y - 29 * s)} Z" fill="{roof}"/>'
        out += f'<circle cx="{f(x)}" cy="{f(y - 50 * s)}" r="{f(3 * s)}" fill="{roof}"/>'
        return out

    def note(x, y, s, c):
        return (f'<ellipse cx="{f(x)}" cy="{f(y)}" rx="{f(4 * s)}" ry="{f(3 * s)}" fill="{c}"/>'
                f'<path d="M{f(x + 3.6 * s)},{f(y)} L{f(x + 3.6 * s)},{f(y - 14 * s)} Q{f(x + 10 * s)},{f(y - 10 * s)} {f(x + 9 * s)},{f(y - 6 * s)}" '
                f'fill="none" stroke="{c}" stroke-width="{f(1.6 * s)}" stroke-linecap="round"/>')

    if not night:
        defs += linear("sky", [(0, "#8D7BC9", None), (0.4, "#E59AB3", None), (0.7, "#FFB98A", None), (1, "#FFE0A8", None)])
        defs += radial("halo", "#FFB070", 0.85, 0.35)
        sky += sky_rect("sky") + rays(195, 540, "#FFE0B8", 9, 130, 700, 0.09, -90)
        sky += sun(195, 540, 38, "#FF9F5A", "#FF8A4A", "halo", 14, 12)
        for cx, cy, s in [(80, 170, 0.8), (300, 230, 0.7), (180, 330, 0.55)]:
            sky += cloud(cx, cy, s, "#FFD9C8", "#E8A8B8", 0.5, 0.85)
        for x, y, c in [(120, 400, "#FFF1E0"), (270, 380, "#FFF1E0"), (205, 300, "#FFE4D2")]:
            sky += note(x, y, 1.2, c)
        far += band(ridge(588, [8, 5], [240, 120], [1.4, 0.6]), "#B57A8A", "#E7B9C2", 0.45)
        mid += band(ridge(626, [16, 4], [390, 140], [-1.2, 1.0]), "#9A6A5E", "#D9A99A", 0.55)
        mid += bandstand(300, 618, 1.0, "#E8624E", "#FFF1E0", "#C98A6A")
        mid += tree_round(40, 640, 1.15, "#D9653A", "#C85530", "#6E4A33", "#FBD9B8")
        near += band(ridge(694, [8, 4], [320, 110], [0.9, 1.9]), "#8A5A45", "#D9A991", 0.6)
        for _ in range(16):
            x, y = rnd.uniform(6, W - 6), rnd.uniform(712, 838)
            near += flower(x, y, 0.8, rnd.choice(["#FFB98A", "#FFE0A8", "#E59AB3"]), "#FFF4D6", "#5B4A3A")
    else:
        defs += linear("sky", [(0, "#0B1430", None), (0.55, "#14234A", None), (1, "#24356A", None)])
        defs += linear("aur1", [(0, "#5BF0C0", 0.0), (0.5, "#5BF0C0", 0.55), (1, "#5BF0C0", 0.0)], x2=1, y2=0)
        defs += linear("aur2", [(0, "#9E7BFF", 0.0), (0.5, "#9E7BFF", 0.45), (1, "#9E7BFF", 0.0)], x2=1, y2=0)
        defs += radial("halo", "#FFF3D0", 0.5, 0.18) + radial("lamp", "#FFC56B", 0.9, 0.35)
        sky += sky_rect("sky") + stars(rnd, 70, 560, big=8)
        for gid, y0, amp, th in (("aur1", 150, 40, 46), ("aur2", 220, 32, 36), ("aur1", 290, 26, 24)):
            top = [(x, y0 + amp * math.sin(x / 70 + y0)) for x in range(-10, W + 11, 10)]
            bot = [(x, y + th + 10 * math.sin(x / 40)) for x, y in top][::-1]
            sky += f'<path d="M{" L".join(f"{f(x)},{f(y)}" for x, y in top + bot)} Z" fill="url(#{gid})"/>'
        sky += moon(330, 80, 18, "#FFF1CC", "halo", crescent="#0E1838")
        far += band(ridge(588, [8, 5], [240, 120], [1.4, 0.6]), "#1D2C4A", "#36486A", 0.45)
        mid += band(ridge(626, [16, 4], [390, 140], [-1.2, 1.0]), "#192640", "#33445F", 0.5)
        mid += bandstand(300, 618, 1.0, "#4A3A6A", "#B9A9D8", "#3A3150")
        glw += glow(300, 600, 54, "lamp", 0.75)
        near += band(ridge(694, [8, 4], [320, 110], [0.9, 1.9]), "#151F36", "#2F3D58", 0.55)
    return defs, sky, far, mid, near, glw


PHASES = {
    "hatchling": hatchling,
    "fledgling": fledgling,
    "songbird": songbird,
    "chorus": chorus,
    "flockLeader": flock_leader,
    "maestro": maestro,
}


def main():
    total = 0
    for name, build in PHASES.items():
        for night in (False, True):
            _ids[0] = 0
            defs, sky, far, mid, near, glw = build(night)
            d = OUT / name / ("night" if night else "day")
            d.mkdir(parents=True, exist_ok=True)
            for file, body in (("0-sky", sky), ("1-far", far), ("2-mid", mid), ("3-near", near), ("4-glow", glw)):
                text = svg(body, defs)
                (d / f"{file}.svg").write_text(text, encoding="utf-8")
                total += len(text)
    print(f"wrote {len(PHASES) * 2} scenes, {total / 1024:.0f} KB")


if __name__ == "__main__":
    main()
