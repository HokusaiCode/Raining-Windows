#!/usr/bin/env python3
"""Split the pictures of patterned windows into layers, so that the view behind
the glass can be replaced or blurred without losing the glass itself.

<id>-plain.jpg   the picture with the pattern smoothed out of the pressed panes
<id>-relief.jpg  the pattern: brightness relative to the smoothed picture, 100 = 1
<id>-grille.png  the iron bars outside a clear pane, white on black

Reads the panes from package/contents/ui/windows.js. Needs numpy and Pillow.
"""
import json
import re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
IMAGES = ROOT / "package/contents/images/windows"
SMOOTH = 45          # must be wider than one motif of the glass
WIDER = {"taiwan-begonia": 110}
SIZE = (2560, 1600)

# The bars in a clear pane, on a 1600x1000 grid. Bars: x where they start.
# Curls: x, y, which way they turn. Those before the sky are clean and serve as
# stamps for those before the trees.
GRILLES = {
    "taiwan-kitchen": {
        "rows": (110, 508), "sky": 255,
        "bars": [206, 277, 349, 422, 496, 569, 642, 715, 789, 862, 936, 1009, 1083, 1156, 1230, 1304, 1377, 1450],
        "rail": [(206, 386), (1452, 386)], "top": [(200, 108), (1460, 108)],
        "stamps": {"up": (569, 188, 1), "down": (569, 299, 1)},
        "curls": [(x, 188, "up", 1) for x in (277, 569, 862, 1156)] + [(x, 299, "down", 1) for x in (277, 569, 863, 1157)]
               + [(x, 327, "up", 1) for x in (422, 715, 1009, 1304)] + [(x, 444, "down", 1) for x in (422, 715, 1010, 1305)]
               + [(x, 469, "up", 1) for x in (277, 569, 863, 1158)],
    },
    "taiwan-kitchen-side": {
        "rows": (135, 545), "sky": 280,
        "bars": [137, 194, 251, 311, 376, 440, 506, 576, 649, 722, 801, 881, 966, 1051, 1143, 1239, 1339, 1441],
        "rail": [(137, 417), (1446, 384)], "top": [(125, 136), (1120, 40), (1520, 0)],
        "stamps": {"up": (725, 170, 1), "down": (725, 300, 1)},
        "curls": [(194, 212, "up", .76), (194, 325, "down", .76), (440, 192, "up", .87), (440, 315, "down", .87), (725, 170, "up", 1),
                  (725, 300, "down", 1), (1054, 142, "up", 1.17), (1056, 285, "down", 1.17), (311, 348, "up", .81), (312, 475, "down", .81),
                  (577, 338, "up", .94), (577, 472, "down", .94), (884, 328, "up", 1.08), (884, 471, "down", 1.08), (1241, 312, "up", 1.26),
                  (1243, 467, "down", 1.26), (194, 501, "up", .76), (441, 501, "up", .87), (726, 503, "up", 1), (1058, 502, "up", 1.15)],
    },
}


def box(a, r, axis):
    a = np.moveaxis(a, axis, 0)
    c = np.cumsum(np.concatenate([np.repeat(a[:1], r + 1, 0), a, np.repeat(a[-1:], r, 0)]), 0, dtype=np.float64)
    return np.moveaxis(((c[2 * r + 1:] - c[:-2 * r - 1]) / (2 * r + 1)).astype(np.float32), 0, axis)


def blur(a, sigma):
    r = max(1, round((np.sqrt(4 * sigma * sigma + 1) - 1) / 2))
    for _ in range(3):
        a = box(box(a, r, 0), r, 1)
    return a


def closing(a, n, axis):
    def extreme(a, pick):
        p, o = np.pad(a, ((n // 2, n // 2), (0, 0)), "edge"), a.copy()
        for i in range(n):
            o = pick(o, p[i:i + len(a)])
        return o
    return np.moveaxis(extreme(extreme(np.moveaxis(a, axis, 0), np.maximum), np.minimum), 0, axis)


def polygons(panes):
    m = Image.new("L", SIZE, 0)
    for p in panes:
        ImageDraw.Draw(m).polygon([(x * SIZE[0], y * SIZE[1]) for x, y in p], fill=255)
    return np.asarray(m, np.float32) / 255


def relief(window, a):
    inside = polygons([window["glass"][i] for i in window["pattern"]])
    sigma = WIDER.get(window["id"], SMOOTH)
    weight = blur(inside, sigma) + 1e-4
    smooth = np.stack([blur(a[..., k] * inside, sigma) / weight for k in range(3)], -1)
    grey = np.array([.299, .587, .114], np.float32)
    # Warm lamps shine through the glass; they belong to the view, not to the
    # pattern. They hardly show in the blue channel.
    warm = np.clip((blur(a[..., 0], 7) - blur(a[..., 2], 7) - 18) / 40, 0, 1) if window["id"] == "taiwan-hearts" else 0
    ratio = a @ grey / np.maximum(smooth @ grey, 1)
    blue = a[..., 2] / np.maximum(smooth[..., 2], 1)
    ratio = np.where(inside > .5, ratio * (1 - warm) + blue * warm, 1)
    return np.where(inside[..., None] > .5, smooth, a), ratio


def grille(window, a):
    g, s = GRILLES[window["id"]], SIZE[0] / 1600
    red = blur(a[..., 0], 1)
    dark = np.maximum(closing(red, 45, 0), closing(red, 45, 1)) - a[..., 0]
    key = np.clip((dark - 28) / 50, 0, 1)
    h, w = key.shape
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    out = np.zeros_like(key)
    sky = int(g["sky"] * s)

    # Above the first rail there is only sky: take the rings as they are.
    line = np.interp(np.arange(w), [x * s for x, _ in g["top"]], [y * s for _, y in g["top"]])
    out = np.where(yy < line[None], key, 0)

    # A straight bar: find its line, then give it its own average profile.
    def bar(image, start, rows, limit):
        centres, ys, r = [], [], 11
        x = start
        for y in range(rows[0], rows[1] - 24, 24):
            band = image[y:y + 24, int(x) - r:int(x) + r + 1].mean(0)
            if band.max() > .35 and band.sum() < r * 1.6:
                x = .5 * x + .5 * (int(x) - r + (band * np.arange(2 * r + 1)).sum() / band.sum())
                centres.append(x), ys.append(y + 12)
        slope, zero = np.polyfit(ys, centres, 1)
        rr = np.arange(rows[0], limit)
        at = np.round(zero + slope * rr).astype(int)
        profile = np.stack([image[rr, at + d] for d in range(-r, r + 1)]).mean(1)
        profile = np.clip(profile / max(profile[r - 2:r + 3].max(), .3) * 1.15 - .1, 0, 1)
        return zero, slope, profile, r

    def draw(target, image, start, rows, limit, along, across, start_at):
        zero, slope, profile, r = bar(image, start, rows, limit)
        d = across - (zero + slope * along)
        np.maximum(target, np.where((along >= start_at) & (along <= rows[1]),
                                    np.interp(d, np.arange(-r, r + 1), profile, 0, 0), 0), out=target)

    top, bottom = int(g["rows"][0] * s), int(g["rows"][1] * s) + 16
    for x in g["bars"]:
        draw(out, key, x * s, (top, bottom), sky, yy, xx, line[None] - 8)
    (x0, y0), (x1, y1) = [(x * s, y * s) for x, y in g["rail"]]
    # The rail may run uphill, so level it before looking for it.
    shift = np.round((np.arange(w) - x0) * (y1 - y0) / (x1 - x0)).astype(int)
    rows = np.clip(np.arange(h)[:, None] + shift[None], 0, h - 1)
    level = np.take_along_axis(key, rows, 0)
    flat = np.zeros_like(key)
    draw(flat.T, level.T, y0, (int(x0), int(x1)), int(x1), xx.T, yy.T, int(x0))
    back = np.clip(np.arange(h)[:, None] - shift[None], 0, h - 1)
    out = np.maximum(out, np.take_along_axis(flat, back, 0))

    half = (int(40 * s), int(22 * s))
    def patch(x, y):
        return key[int(y * s) - half[1]:int(y * s) + half[1], int(x * s) - half[0]:int(x * s) + half[0]]
    stamps = {k: patch(x, y) for k, (x, y, _) in g["stamps"].items()}
    for x, y, kind, scale in g["curls"]:
        size = (round(half[0] * 2 * scale), round(half[1] * 2 * scale))
        stamp = np.asarray(Image.fromarray((stamps[kind] * 255).astype("uint8")).resize(size), np.float32) / 255
        # Settle on the best match near the given place.
        best = None
        for dy in range(-12, 13, 2):
            for dx in range(-12, 13, 2):
                l, t = int(x * s) - size[0] // 2 + dx, int(y * s) - size[1] // 2 + dy
                score = (key[t:t + size[1], l:l + size[0]] * (stamp - stamp.mean())).sum()
                if best is None or score > best[0]:
                    best = (score, l, t)
        _, l, t = best
        np.maximum(out[t:t + size[1], l:l + size[0]], stamp, out=out[t:t + size[1], l:l + size[0]])
        if y + 30 < g["sky"]:
            view = np.s_[t:t + size[1], l:l + size[0]]
            out[view] = np.maximum(out[view], key[view])
    # The square rivets on the bars.
    for x, y in rivets(window["id"]):
        r = (11 * s * (.75 + .5 * x / 1600 if "side" in window["id"] else .9))
        out = np.where((abs(xx - x * s) < r * .85) & (abs(yy - y * s) < r), 1, out)
    clear = polygons([p for i, p in enumerate(window["glass"]) if i not in window["pattern"]])
    return np.clip(out, 0, 1) * clear


def rivets(name):
    if name == "taiwan-kitchen":
        return [(x, 242) for x in (277, 569, 862, 1156)] + [(x, 386) for x in (422, 715, 1010, 1306)]
    return [(194, 268), (440, 251), (724, 233), (1054, 211), (312, 413), (578, 406), (884, 400), (1243, 390)]


def make(window):
    name = IMAGES / window["id"]
    a = np.asarray(Image.open(f"{name}.jpg").convert("RGB"), np.float32)
    plain, ratio = relief(window, a)
    Image.fromarray(plain.clip(0, 255).round().astype("uint8")).save(f"{name}-plain.jpg", quality=93, subsampling=0)
    Image.fromarray((ratio * 100).clip(0, 255).round().astype("uint8")).save(f"{name}-relief.jpg", quality=90)
    if window.get("grille"):
        Image.fromarray((grille(window, a) * 255).round().astype("uint8")).save(f"{name}-grille.png", optimize=True)
    return window["id"]


if __name__ == "__main__":
    source = (ROOT / "package/contents/ui/windows.js").read_text()
    windows = json.loads(re.search(r"const all = (\[.*?\n\])", source, re.S).group(1))
    with ThreadPoolExecutor(4) as pool:
        print(*pool.map(make, [w for w in windows if "pattern" in w]))
