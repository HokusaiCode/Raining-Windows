#!/usr/bin/env python3
"""Make <id>-pane.png for windows with a wooden lattice before the glass: opaque
where there is bare glass, transparent where wood or an object stands in front.

The wood is told from the view by its colour, inside the outlines of "glass" in
package/contents/ui/windows.js. WINDOWS helps where colour is not enough, on a
1600x1000 grid: "open" is surely glass, "solid" surely is not, "lines" are twigs
(width, points), and "leaves" are places where bright leaves hang in front.

Needs numpy and Pillow. Usage: make-lattice-masks.py [id ...]
"""
import json
import re
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
IMAGES = ROOT / "package/contents/images/windows"
S = 1.6

WINDOWS = {
    "japanese-tea": {
        "wood": "pale", "open": [
            [(824, 132), (1213, 50), (1213, 644), (824, 584)], [(1316, 34), (1410, 14), (1410, 672), (1316, 660)],
            [(1233, 52), (1251, 48), (1251, 648), (1233, 645)], [(1273, 44), (1295, 38), (1295, 655), (1273, 651)],
            [(352, 228), (438, 208), (438, 530), (352, 517)], [(494, 198), (624, 166), (624, 560), (494, 536)]],
        "solid": [[(319, 388), (345, 383), (361, 396), (361, 410), (345, 413), (325, 404)]],
        "lines": [
            (7, (290, 531), (318, 503), (345, 473)), (5, (345, 473), (384, 455), (424, 433)),
            (3, (424, 433), (456, 419), (509, 423), (537, 420), (556, 411), (601, 420), (651, 440), (686, 454), (711, 470)),
            (3, (424, 433), (459, 439), (484, 430), (495, 420)), (3, (345, 473), (356, 433), (376, 401), (435, 337), (449, 322)),
            (2, (356, 433), (349, 416)), (2, (435, 337), (459, 328), (476, 334), (507, 353), (520, 359), (538, 386), (556, 411))],
        "leaves": [[(300, 335), (372, 335), (372, 420), (300, 420)],
                   [(395, 260), (515, 260), (560, 340), (745, 400), (745, 490), (560, 450), (470, 445), (400, 520), (300, 525), (300, 455), (395, 420)]],
        "leaf": (.38, .5, 110)},
    "japanese-night": {
        "wood": None,
        "solid": [[(960, 649), (1600, 701), (1600, 725), (960, 665)], [(960, 693), (1600, 768), (1600, 792), (960, 711)]],
        "lines": [
            (7, (250, 332), (264, 325), (345, 285), (397, 263), (506, 208)), (7, (250, 348), (345, 304), (373, 292), (506, 232)),
            (7, (250, 594), (343, 601), (506, 614)), (7, (250, 614), (343, 623), (506, 643)),
            *[(5, (x, 220), (x - 1, 690)) for x in (264, 271.5, 278, 345, 353.5, 361.5, 370)],
            (9, (546, 170), (606, 141), (837, 30), (915, -5)), (9, (546, 196), (606, 167), (837, 63), (936, 19), (985, -2)),
            (11, (546, 618), (611, 623), (840, 642), (965, 656)), (11, (546, 651), (611, 658), (840, 686), (965, 701)),
            (7, (567, 60), (566.5, 740)), (8, (588.5, 60), (589, 740)), (10, (610, 60), (610, 740)),
            *[(16, (x, -5), (x + .7, 830)) for x in (841, 868.5, 900, 932)]]},
    "japanese-bamboo": {
        "wood": "pale", "open": [
            [(0, 0), (826, 0), (824, 402), (48, 846), (0, 690)], [(190, 905), (476, 740), (486, 862), (275, 992), (200, 992)],
            [(622, 655), (824, 525), (826, 635), (626, 770)], [(634, 800), (822, 672), (822, 704), (636, 836)],
            [(842, 650), (862, 640), (862, 676), (842, 692)], [(884, 625), (902, 612), (900, 640), (884, 655)],
            [(350, 985), (488, 888), (494, 936), (420, 990)], [(1490, 0), (1543, 0), (1537, 24), (1490, 48)],
            [(1478, 80), (1524, 52), (1520, 68), (1476, 95)], [(1466, 124), (1512, 96), (1498, 166), (1458, 191)],
            [(1455, 212), (1495, 188), (1493, 210), (1452, 236)]],
        # The faces of the rails that catch the sky are as pale as the mist.
        "solid": [
            [(48, 850), (450, 622), (697, 478), (826, 403), (826, 424), (450, 650), (52, 876)],
            [(296, 1000), (490, 880), (494, 897), (326, 1003)], [(120, 899), (393, 752), (550, 654), (650, 587), (825, 486), (825, 514), (450, 733), (140, 915)],
            [(1085, 274), (1307, 155), (1540, 27), (1540, 40), (1307, 168), (1085, 287)],
            [(1078, 332), (1298, 206), (1540, 66), (1540, 80), (1298, 220), (1078, 346)],
            [(1300, 293), (1438, 208), (1500, 172), (1500, 182), (1438, 220), (1300, 305)]]},
    "chinese-pavilion": {
        "wood": "dark", "open": [[(300, 245), (935, 0), (1268, 0), (1268, 683), (430, 588), (300, 573)]],
        "solid": [[(313, 553), (325, 540), (350, 535), (368, 525), (395, 522), (410, 540), (405, 575), (400, 592), (405, 610),
                   (428, 630), (432, 655), (415, 690), (420, 720), (282, 720), (280, 690), (300, 665), (285, 625), (290, 595), (318, 575)]]},
    "chinese-study": {
        "wood": "dark", "grow": 11, "open": [
            [(212, 0), (300, 0), (838, 300), (838, 570), (800, 630), (291, 627), (288, 590), (225, 585), (222, 555), (190, 500), (190, 75), (212, 72)],
            [(28, 449), (66, 440), (88, 408), (98, 408), (116, 440), (116, 490), (55, 500)],
            [(68, 516), (112, 507), (112, 572), (82, 575), (60, 556)], [(154, 300), (192, 300), (192, 484), (188, 486), (144, 480), (149, 405)],
            [(189, 488), (224, 488), (224, 553), (189, 553)], [(142, 502), (165, 503), (165, 533), (161, 533), (161, 521), (142, 521)],
            [(159, 550), (189, 550), (189, 555), (159, 555)], [(2, 392), (50, 385), (51, 400), (56, 422), (2, 434)],
            [(2, 470), (14, 478), (38, 512), (40, 534), (2, 531)], [(213, 648), (328, 649), (328, 666), (213, 665)],
            [(100, 362), (118, 342), (121, 404), (98, 372)]]},
    "chinese-bonsai": {
        "wood": "deep", "open": [
            [(620, 45), (860, 5), (960, 0), (1490, 310), (1545, 350), (1545, 560), (1515, 600), (1515, 650), (1100, 730), (870, 775),
             (870, 640), (700, 560), (625, 515), (562, 510), (565, 240), (615, 60)]],
        "solid": [
            [(228, 290), (240, 282), (259, 272), (292, 265), (294, 274), (249, 284)],
            [(165, 470), (211, 440), (240, 430), (304, 421), (318, 424), (240, 440), (190, 460), (170, 476)],
            [(248, 648), (270, 622), (350, 570), (440, 526), (452, 535), (360, 582), (258, 652)],
            [(155, 695), (215, 662), (235, 662), (165, 698)], [(158, 318), (160, 302), (178, 300), (200, 292), (175, 310)]],
        "leaves": [[(520, 700), (520, 675), (560, 640), (600, 600), (680, 565), (800, 580), (870, 660), (865, 692), (800, 690), (745, 700), (785, 735), (770, 745), (715, 735), (690, 705), (640, 712), (590, 712)],
                   [(505, 850), (530, 770), (590, 715), (690, 690), (685, 735), (625, 765), (610, 800), (680, 830), (680, 860), (505, 860)]],
        "leaf": (.1, .2, 0)},
}


def ramp(v, low, high):
    return np.clip((v - low) / (high - low), 0, 1)


def wood(a, kind):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    top = a.max(-1) + 1
    light = a @ np.array([.3, .59, .11], np.float32)
    if kind is None:
        return np.zeros_like(light)
    if kind == "pale":
        hue = np.where(r >= b, (g - b) / (r - b + 1e-3), -9)
        return ramp((r - g) / top, .06, .12) * ramp((r - b) / top, .16, .26) * ramp(hue, .25, .38)
    if kind == "dark":
        return ramp((r - b) / top, 0, .1) * ramp((r - g) / top, 0, .08)
    return np.maximum(ramp(150 - light, 0, 40) * ramp((r - g) / top, -.01, .05), ramp(150 - light, 0, 30) * ramp((r - b) / top, .03, .09) * ramp((r - g) / top, -.03, .01))


def area(shapes):
    m = Image.new("L", (2560, 1600), 0)
    for p in shapes:
        ImageDraw.Draw(m).polygon([(x * S, y * S) for x, y in p], fill=255)
    return m


def make(window):
    extra = WINDOWS[window["id"]]
    picture = Image.open(IMAGES / f"{window['id']}.jpg").convert("RGB")
    a = np.asarray(picture.filter(ImageFilter.BoxBlur(1)), np.float32)
    k = wood(a, extra["wood"])
    k = np.where(np.asarray(area(extra.get("open", []))) > 127, 0, k)
    k = Image.fromarray((k * 255).astype("uint8"))
    # Specks are not wood; then cover the soft rim of the wood as well.
    k = k.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(extra.get("grow", 7)))
    draw = ImageDraw.Draw(k)
    for width, *points in extra.get("lines", []):
        draw.line([(x * S, y * S) for x, y in points], fill=255, width=round(width * S), joint="curve")
    k = np.maximum(np.asarray(k), np.asarray(area(extra.get("solid", []))))
    if "leaves" in extra:
        r, g, b = a[..., 0], a[..., 1], a[..., 2]
        low, high, bright = extra["leaf"]
        leaf = ramp((g - b) / (g + 1), low, high) * ramp(g, bright - 1, bright + 20)
        leaf = Image.fromarray((leaf * 255).astype("uint8")).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(5))
        k = np.maximum(k, np.minimum(np.asarray(leaf), np.asarray(area(extra["leaves"]))))
    pane = np.asarray(area([[(x * 1600, y * 1000) for x, y in p] for p in window["glass"]]), np.float32) * (1 - k / 255)
    alpha = Image.fromarray(pane.astype("uint8")).filter(ImageFilter.GaussianBlur(.7))
    out = Image.new("LA", alpha.size, 255)
    out.putalpha(alpha)
    out.save(IMAGES / f"{window['id']}-pane.png", optimize=True)
    return window["id"]


if __name__ == "__main__":
    source = (ROOT / "package/contents/ui/windows.js").read_text()
    windows = json.loads(re.search(r"const all = (\[.*?\n\])", source, re.S).group(1))
    with ThreadPoolExecutor(4) as pool:
        print(*pool.map(make, [w for w in windows if w["id"] in WINDOWS and w["id"] in (sys.argv[1:] or WINDOWS)]))
