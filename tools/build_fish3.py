# INDIRME GOLU'nun resimleri: 24 dosya baligi (boy basina bir sayfa), kanca simgeleri, goldeki seyler, kirintilar, batik esya.
#   python -X utf8 tools/build_fish3.py [onizleme klasoru]
# Bir baligin dort karesi: 0-1 yuzer, 2 agzi yari acik, 3 agzi acik. Sira w3_kat_gol.gd'deki DEX'in sheet/frame alanlariyla aynidir.
# B govdenin yari boyudur; kare 2.8 B genisligindedir. Agiz her balikta x = +0.72 B'dedir (oyunda da oyle).
import functools
import math
import sys
from multiprocessing import Pool
from pathlib import Path

from PIL import Image

from pixel_lab import INK, Lab, dead, eye, mix, strip

OUT = Path(__file__).resolve().parents[1] / "assets/sprites/w3"
WIDE = {1: 52, 2: 68, 3: 86, 4: 104, 5: 124, 6: 148, 7: 180, 8: 260}
WAG = (-1, 1, .3, -.3)
GAPE = (0, 0, .55, 1)


# ---------------------------------------------------------------- ortak parcalar

def tail(s, B, c, f, x=-.8, big=1.0, y=0.0):
    w = WAG[f] * .16
    s.poly([((x + .1) * B, (y - .12) * B), ((x - .42 * big) * B, (y - .46 * big + w) * B), ((x - .3 * big) * B, (y + w) * B), ((x - .42 * big) * B, (y + .46 * big + w) * B), ((x + .1) * B, (y + .14) * B)], c).cut()


def fin(s, B, c, x=-.1, y=-.5, tall=.4, lean=-.3):
    s.poly([((x - .24) * B, y * B), ((x + lean) * B, (y - tall) * B), ((x + .22) * B, (y + .04) * B)], c).cut()


def paw(s, B, c, f, x=.0, y=.3):
    k = WAG[f] * .1
    s.poly([((x + .12) * B, y * B), ((x - .22) * B, (y + .3 + k) * B), ((x - .12) * B, (y - .02) * B)], c).cut()


def mouth(s, B, f, lip, x=.72, y=.12, r=.42, teeth=True, tongue="e0567a", closed=INK):
    """Oyunun kalbi: kapaliyken bir cizgi, acikken koca bir delik."""
    g = GAPE[f]
    if g == 0:
        n = max(7, int(B * .5))
        for i in range(n):
            t = i / (n - 1)
            s.fr((x - .34 + .4 * t) * B, (y + .16 - .12 * (2 * t - 1) ** 2) * B, max(1, B * .05), max(1, B * .05), closed)
        s.flat()
        return
    w, h = r * (.55 + .35 * g) * B, r * (.5 + .62 * g) * B
    X, Y = x * B, y * B
    s.ball(X, Y, w + max(1.5, B * .08), h + max(1.5, B * .08), lip).cut()
    s.fe(X, Y, w, h, "2a0b22").fe(X + w * .15, Y + h * .05, w * .72, h * .74, "12040f")
    s.ball(X + w * .05, Y + h * .62, w * .6, h * .3, tongue)
    if teeth:
        n = 5 if B > 22 else 4
        for i in range(n):
            u = -.72 + 1.44 * i / (n - 1)
            edge = math.sqrt(max(0, 1 - u * u))
            t = h * (.34 if i % 2 else .22)
            q = w * .2
            for side in (-1, 1):
                s.fp([(X + u * w - q, Y + side * edge * h), (X + u * w + q, Y + side * edge * h), (X + u * w, Y + side * (edge * h - t))], "fff6e2")
    s.flat()


def look(s, B, f, x=.34, y=-.22, r=.17, iris="3f9a6a", lid=0, skin="d9a066"):
    q = max(2.2, r * B) * (1.12 if f == 3 else 1)
    x, y = x - .16 * GAPE[f], y - .16 * GAPE[f]
    eye(s, x * B, y * B, q, (.5, .1), iris, lid if f < 2 else 0, skin)
    s.flat()


def lines(s, B, x, y, w, rows, c, gap=.13):
    for i in range(rows):
        s.fr(x * B, (y + i * gap) * B, (w - .12 * (i % 3)) * B, max(1, B * .045), c)
    s.flat()


# ---------------------------------------------------------------- boy 1

def mp3(s, B, f):
    tail(s, B, "c65a1e", f)
    fin(s, B, "c65a1e")
    s.ball(0, 0, .86 * B, .6 * B, "ffa23a").cut()
    s.ball(.1 * B, .3 * B, .6 * B, .26 * B, "ffe0a0").flat()
    s.fr(-.36 * B, -.24 * B, .07 * B + 1, .42 * B, "5a2410").fr(-.08 * B, -.3 * B, .07 * B + 1, .42 * B, "5a2410").fr(-.36 * B, -.3 * B, .34 * B, .1 * B + 1, "5a2410").fe(-.4 * B, .2 * B, .12 * B, .1 * B, "5a2410").fe(-.12 * B, .14 * B, .12 * B, .1 * B, "5a2410").flat()
    s.tube([(.02 * B, -.42 * B), (.08 * B, -.74 * B), (.36 * B, -.84 * B), (.6 * B, -.6 * B)], "4a4a66", 1.6).cut()
    s.ball(.02 * B, -.3 * B, .15 * B, .2 * B, "e0453a").cut()
    look(s, B, f, .38)
    mouth(s, B, f, "e07a24")


def tmp(s, B, f):
    for i in range(4):
        x = -.62 + i * .2
        s.tube([(x * B, .1 * B), ((x - .16) * B, (.42 + .06 * WAG[f] * (1 if i % 2 else -1)) * B), ((x - .2) * B, .72 * B)], "8fd8f0", 1.6, 1)
    s.cut()
    s.ball(-.02 * B, -.06 * B, .82 * B, .58 * B, "a4ecff").cut()
    s.ball(-.2 * B, -.28 * B, .34 * B, .16 * B, "e8fbff").flat()
    x, y = -.3 * B, .02 * B
    s.fr(x - .2 * B, y - .28 * B, .4 * B, 2, "7a5232").fr(x - .2 * B, y + .24 * B, .4 * B, 2, "7a5232")
    s.fp([(x - .16 * B, y - .2 * B), (x + .18 * B, y - .2 * B), (x, y + .02 * B)], "ffd36a").fp([(x - .16 * B, y + .26 * B), (x + .18 * B, y + .26 * B), (x, y)], "e8a83a").flat()
    look(s, B, f, .3, -.2, .16, "6a4ad0")
    mouth(s, B, f, "6cc4e4", teeth=False)


def kedi(s, B, f):
    tail(s, B, "d8742a", f)
    for x in (-.3, .28):
        s.poly([((x - .2) * B, -.36 * B), (x * B, -.86 * B), ((x + .22) * B, -.36 * B)], "ff9a4a").cut()
        s.fp([((x - .07) * B, -.44 * B), (x * B, -.68 * B), ((x + .1) * B, -.44 * B)], "ffc4b0").flat()
    s.ball(0, 0, .82 * B, .58 * B, "ff9a4a").cut()
    for x in (-.5, -.3, -.1):
        s.fr(x * B, -.46 * B, max(1, .08 * B), .3 * B, "b8521c")
    s.ball(.3 * B, .22 * B, .4 * B, .26 * B, "fff0dc").flat()
    for k in (-1, 0, 1):
        s.fl(.1 * B, .1 * B, -.34 * B, (.12 + .12 * k) * B, "fff6e8", 1)
    s.flat()
    look(s, B, f, .16, -.14, .15, "8ac43a")
    look(s, B, f, .5, -.16, .14, "8ac43a")
    mouth(s, B, f, "e07a38", y=.16, r=.38)


def txt(s, B, f):
    tail(s, B, "c8c0ac", f)
    b = .1 * WAG[f] * B
    s.poly([(-.78 * B, -.5 * B + b * .4), (.44 * B, -.56 * B), (.8 * B, -.2 * B), (.8 * B, .52 * B), (-.74 * B, .54 * B + b * .4)], "fbf6e6").cut()
    s.poly([(.44 * B, -.56 * B), (.8 * B, -.2 * B), (.46 * B, -.18 * B)], "c9bfa4").cut()
    lines(s, B, -.6, -.3, .74, 1, "9a92b4")
    lines(s, B, -.6, .3, .9, 1, "9a92b4")
    s.text(-.24 * B, -.12 * B, "TXT", "5a5480").flat()
    look(s, B, f, .3, -.14, .16, "4a86d8", .55, "e8e0c8")
    mouth(s, B, f, "ddd2b4", teeth=False)


# ---------------------------------------------------------------- boy 2

def gif(s, B, f):
    k = (3, -3, 2, -2)[f]
    for d, c in ((-k, "35d8e8"), (k, "f0e040")):
        s.ball(d, -d * .5, .84 * B, .56 * B, c).flat()
    tail(s, B, "d8489a", f)
    fin(s, B, "d8489a")
    s.ball(0, 0, .82 * B, .54 * B, "ff8fd0").cut()
    for i in range(3):
        x = (-.62 + i * .3) * B
        s.fr(x, -.2 * B, .25 * B, .36 * B, INK).fr(x + 1, -.2 * B + 1, .25 * B - 2, .36 * B - 2, ("8fe6ff", "ffe04a", "a6f04a")[(i + f) % 3])
        s.fr(x + .07 * B, (-.06 + .06 * ((i + f) % 3)) * B, .1 * B, .1 * B, "e0453a")
    s.flat()
    look(s, B, f, .4, -.24, .15, "d8489a")
    mouth(s, B, f, "e060a8")


def lnk(s, B, f):
    tail(s, B, "d8d4e8", f)
    for x in (-.4, .0):
        s.rod(x * B, .36 * B, (x + .06 * WAG[f]) * B, .72 * B, "4a4058", 2).cut()
    for x, y, r in ((-.5, .05, .36), (-.28, -.26, .36), (.06, -.32, .36), (-.2, .24, .36), (.12, .1, .42)):
        s.ball(x * B, y * B, r * B, r * B * .94, "f8f6ff")
    s.cut()
    s.ball(.5 * B, -.02 * B, .36 * B, .38 * B, "5a4c66").cut()
    s.ball(.2 * B, -.3 * B, .1 * B, .16 * B, "5a4c66", .7).cut()
    s.fr(-.72 * B, .14 * B, .42 * B, .42 * B, INK).fr(-.72 * B + 1, .14 * B + 1, .42 * B - 2, .42 * B - 2, "ffffff")
    s.fl(-.64 * B, .46 * B, -.42 * B, .26 * B, "2f6fd8", 2).fr(-.52 * B, .2 * B, .16 * B, 2, "2f6fd8").fr(-.4 * B, .2 * B, 2, .16 * B, "2f6fd8").flat()
    # Snorkel
    s.tube([(.52 * B, .22 * B), (.86 * B, .1 * B), (.84 * B, -.8 * B)], "ff7a4a", 1.6).cut() if f < 2 else None
    look(s, B, f, .46, -.18, .15, "f0b429")
    mouth(s, B, f, "7a6a88", x=.66, y=.16, r=.36)


def ttf(s, B, f):
    tail(s, B, "d09a1e", f)
    s.poly([(-.3 * B, -.44 * B), (-.12 * B, -.86 * B), (.06 * B, -.86 * B), (.2 * B, -.44 * B)], "e2483d").cut()
    s.ball(0, 0, .84 * B, .54 * B, "ffd23f").cut()
    # Koca bir A ile a
    x = -.36 * B
    s.fl(x - .22 * B, .28 * B, x, -.32 * B, "4a2c14", 3).fl(x, -.32 * B, x + .22 * B, .28 * B, "4a2c14", 3).fr(x - .14 * B, .06 * B, .3 * B, 2, "4a2c14")
    s.fe(.08 * B, .16 * B, .13 * B, .13 * B, "4a2c14").fe(.08 * B, .16 * B, .06 * B, .06 * B, "ffd23f").fr(.18 * B, .02 * B, 2, .28 * B, "4a2c14").flat()
    paw(s, B, "d09a1e", f, -.1, .42)
    look(s, B, f, .4, -.24, .16, "e2483d")
    mouth(s, B, f, "e0a828")


def demo(s, B, f):
    tail(s, B, "3f8a62", f)
    s.box(-.8 * B, -.5 * B, 1.5 * B, 1.04 * B, "7fd0a0", 3, 4).cut()
    s.fr(-.8 * B, -.06 * B, 1.5 * B, .16 * B, "e0453a").fr(-.34 * B, -.5 * B, .16 * B, 1.04 * B, "e0453a").flat()
    s.ball(-.26 * B, -.5 * B, .17 * B, .12 * B, "ff6a5a").ball(-.06 * B, -.56 * B, .15 * B, .11 * B, "ff6a5a").cut()
    s.fr(-.74 * B, .16 * B, .36 * B, .28 * B, "fff6e2").text(-.56 * B, .19 * B, "30", "c02a34").flat()
    look(s, B, f, .3, -.24, .17, "3f8a62", .45, "7fd0a0")
    mouth(s, B, f, "4fa878", y=.14)


# ---------------------------------------------------------------- boy 3

def avi(s, B, f):
    tail(s, B, "3a4684", f)
    s.ball(0, .06 * B, .86 * B, .54 * B, "6a78bc").cut()
    for side in (-.28, .36):
        s.fr(-.62 * B, side * B, 1.0 * B, .14 * B, "20264c")
        for i in range(7):
            s.fr((-.58 + i * .14 + .03 * WAG[f]) * B, (side + .035) * B, .07 * B, .07 * B, "f2f0ff")
    s.flat()
    # Klaket: agizla birlikte acilir
    a = -.12 - .42 * GAPE[f]
    x0, y0 = -.62 * B, -.5 * B
    x1, y1 = x0 + 1.24 * B * math.cos(a), y0 + 1.24 * B * math.sin(a)
    s.rod(x0, y0, x1, y1, "f4f4fc", .1 * B).cut()
    for i in range(5):
        t = .12 + i * .19
        s.fl(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t - .07 * B, x0 + (x1 - x0) * (t + .07), y0 + (y1 - y0) * (t + .07) + .07 * B, "1c1c30", 3)
    s.flat()
    s.box(-.62 * B, -.5 * B, 1.16 * B, .16 * B, "2c2c48", 1).cut()
    look(s, B, f, .4, -.1, .16, "e8b84a")
    mouth(s, B, f, "4c5aa0", y=.2)


def zip_(s, B, f):
    tail(s, B, "b8842a", f)
    s.box(-.8 * B, -.66 * B, .62 * B, .3 * B, "d8a038", 2, 3).cut()
    s.box(-.82 * B, -.48 * B, 1.58 * B, 1.04 * B, "f2c450", 3, 4).cut()
    y = .12 * B
    s.fr(-.78 * B, y - .06 * B, 1.3 * B, .13 * B, "5a4a3a")
    for i in range(12):
        s.fr((-.76 + i * .105) * B, y - (.1 if i % 2 else .0) * B, .055 * B, .1 * B, "e8ecf4")
    s.flat()
    px = (.2 - .3 * GAPE[f]) * B
    s.box(px, y - .12 * B, .16 * B, .24 * B, "c0c8d8", 1, 1).cut()
    s.rod(px + .08 * B, y + .1 * B, px + .02 * B, y + .4 * B, "e2483d", 2).cut()
    look(s, B, f, .32, -.26, .16, "7a4a1a")
    mouth(s, B, f, "d09a30", y=.12)


def doc(s, B, f):
    tail(s, B, "2f5cb0", f)
    s.poly([(-.8 * B, -.62 * B), (.4 * B, -.66 * B), (.78 * B, -.28 * B), (.78 * B, .6 * B), (-.78 * B, .62 * B)], "5a94f4").cut()
    s.poly([(.4 * B, -.66 * B), (.78 * B, -.28 * B), (.42 * B, -.26 * B)], "bcd4ff").cut()
    s.fr(-.66 * B, -.46 * B, .8 * B, .9 * B, "f6f8ff")
    lines(s, B, -.58, -.36, .62, 5, "9ab0dc")
    s.fr(-.6 * B, .16 * B, .5 * B, .22 * B, "e2483d").text(-.35 * B, .18 * B, "V2", "fff6e2").flat()
    s.rod(-.5 * B, -.56 * B, -.24 * B, -.98 * B, "ffd23f", .07 * B).cut()
    s.ball(-.23 * B, -1.0 * B, .08 * B, .08 * B, "ff8fa0").cut()
    look(s, B, f, .42, -.12, .16, "2f5cb0")
    mouth(s, B, f, "3f74d0", y=.22)


def torrent(s, B, f):
    pts = [((.45 - i * .19) * B, (.2 * math.sin(i * .95 + WAG[f] * .8) * (.4 + i * .1)) * B) for i in range(9)]
    for i in range(8, 0, -1):
        s.ball(pts[i][0], pts[i][1], (.3 - i * .018) * B, (.27 - i * .018) * B, "62d67a" if i % 2 else "3a9c56").cut()
    s.poly([(pts[8][0], pts[8][1] - 3), (pts[8][0] - .3 * B, pts[8][1] - .26 * B), (pts[8][0] - .24 * B, pts[8][1]), (pts[8][0] - .3 * B, pts[8][1] + .26 * B), (pts[8][0], pts[8][1] + 3)], "2c7a44").cut()
    for i in range(1, 7):
        s.fr(pts[i][0] - .09 * B, pts[i][1] - .06 * B, .17 * B, .13 * B, "e8ffe8" if i != 5 else "e2483d")
    s.flat()
    s.ball(.42 * B, 0, .44 * B, .4 * B, "6ee086").cut()
    s.poly([(.2 * B, -.34 * B), (.34 * B, -.74 * B), (.5 * B, -.36 * B)], "e2483d").cut()
    look(s, B, f, .42, -.18, .15, "f0b429")
    mouth(s, B, f, "42b060", y=.12)


# ---------------------------------------------------------------- boy 4

def crack(s, B, f):
    tail(s, B, "5a34a0", f, big=1.15)
    s.poly([(-.3 * B, -.44 * B), (-.28 * B, -.96 * B), (.2 * B, -.46 * B)], "7a4cd0").cut()
    s.poly([(-.86 * B, 0), (-.4 * B, -.46 * B), (.3 * B, -.52 * B), (.86 * B, -.14 * B), (.82 * B, .24 * B), (.2 * B, .5 * B), (-.5 * B, .34 * B)], "9a66ec", 4).dither().cut()
    s.poly([(-.5 * B, .22 * B), (.3 * B, .24 * B), (.74 * B, .26 * B), (.2 * B, .48 * B)], "efe0ff").flat()
    # Catlaklar ve kurukafa
    for x, y in ((-.66, -.1), (-.1, -.44), (.12, .3)):
        s.fl(x * B, y * B, (x + .1) * B, (y + .13) * B, INK, 2).fl((x + .1) * B, (y + .13) * B, (x + .02) * B, (y + .26) * B, INK, 2)
    s.fe(-.26 * B, -.1 * B, .19 * B, .17 * B, "f7e27a").fr(-.36 * B, .02 * B, .2 * B, .1 * B, "f7e27a").fe(-.33 * B, -.1 * B, .055 * B, .06 * B, INK).fe(-.18 * B, -.1 * B, .055 * B, .06 * B, INK).fr(-.3 * B, .04 * B, 1.5, .08 * B, INK).fr(-.22 * B, .04 * B, 1.5, .08 * B, INK).flat()
    paw(s, B, "5a34a0", f, .1, .34)
    s.fl(.1 * B, -.5 * B, .7 * B, -.02 * B, INK, 3).fe(.36 * B, -.24 * B, .16 * B, .15 * B, INK).flat()
    look(s, B, f, .56, -.2, .12, "ff4a4a")
    mouth(s, B, f, "7a48c8", y=.14)


def iso(s, B, f):
    tail(s, B, "7c8cae", f)
    fin(s, B, "7c8cae", 0, -.7, .3)
    s.ball(0, 0, .82 * B, .78 * B, "d6e0f0", 0, .55).cut()
    for i, c in enumerate(("ff8fd0", "ffd23f", "8ed454", "6fd6ff", "b77dff")):
        a = 2.2 + i * .22 + .3 * f
        for k in range(12):
            r = (.32 + k * .036) * B
            for d in (0, math.pi):
                s.fr(math.cos(a + d) * r, math.sin(a + d) * r * .95, 2.4, 2.4, c)
    s.flat()
    s.ball(0, 0, .24 * B, .23 * B, "f8fbff").fe(0, 0, .1 * B, .1 * B, INK).flat()
    s.text(-.1 * B, .44 * B, "4,7 GB", "5a6688").flat()
    look(s, B, f, .42, -.34, .16, "3a6ad0")
    mouth(s, B, f, "a4b4d0", y=.1)


def cerez(s, B, f):
    tail(s, B, "8a5428", f)
    s.ball(-.02 * B, .04 * B, .8 * B, .66 * B, "d89a52").grain("b87838", .4, 4, 3).cut()
    for x, y, r in ((-.5, -.1, .1), (-.24, .32, .11), (-.2, -.3, .09), (.12, .06, .1), (.2, .42, .08), (-.52, .3, .07), (.02, -.42, .07)):
        s.ball(x * B, y * B, r * B, r * B * .9, "5a2c1a")
    s.cut()
    # Takip eden iki goz, sapli
    for x, lean in ((.06, -.06), (.44, .08)):
        s.rod(x * B, -.44 * B, (x + lean) * B, -.78 * B, "b87838", 2.4).cut()
        look(s, B, f, x + lean, -.84, .17, "c4401f")
    mouth(s, B, f, "a8682c", y=.1)


# ---------------------------------------------------------------- boy 5

def readme(s, B, f):
    for i in range(11):
        a = math.tau * i / 11 + .2
        s.poly([(math.cos(a - .13) * .74 * B, math.sin(a - .13) * .7 * B), (math.cos(a) * 1.0 * B, math.sin(a) * .94 * B), (math.cos(a + .13) * .74 * B, math.sin(a + .13) * .7 * B)], "d8c48c")
    s.cut()
    tail(s, B, "c8b47c", f, big=.8)
    s.ball(0, 0, .82 * B, .78 * B, "faf0d0").cut()
    for i in range(8):
        y = -.44 + i * .125
        half = math.sqrt(max(0, .6 - y * y)) * .82
        s.fr(-half * B, y * B, (half + .1 - .08 * (i % 3)) * B, max(1, .035 * B), "a89c80")
    s.flat()
    s.fr(-.56 * B, -.1 * B, .74 * B, .24 * B, "2f5cb0").text(-.19 * B, -.06 * B, "BENİ OKU", "ffffff").flat()
    paw(s, B, "d8c48c", f, .0, .6)
    look(s, B, f, .42, -.34, .16, "6a5a3a")
    mouth(s, B, f, "e0cc98", y=.12, teeth=False)


def dll(s, B, f):
    for side in (-1, 1):
        for i in range(3):
            x = side * (.3 + i * .14)
            s.tube([(x * B, .3 * B), ((x + side * .22) * B, (.44 + .04 * WAG[f]) * B), ((x + side * .2) * B, .74 * B)], "b04424", 2.6, 1.6).cut()
    for i in range(10):
        a = math.tau * i / 10 + .1 * f
        s.poly([(math.cos(a - .14) * .6 * B, -.02 * B + math.sin(a - .14) * .5 * B), (math.cos(a - .1) * .82 * B, -.02 * B + math.sin(a - .1) * .68 * B), (math.cos(a + .1) * .82 * B, -.02 * B + math.sin(a + .1) * .68 * B), (math.cos(a + .14) * .6 * B, -.02 * B + math.sin(a + .14) * .5 * B)], "c4522c")
    s.cut()
    s.ball(0, 0, .68 * B, .54 * B, "f0743e").cut()
    s.fe(-.24 * B, .04 * B, .22 * B, .2 * B, "8a3218").text(-.24 * B, -.02 * B, "DLL", "ffe0b0").flat()
    # Arka kiskac
    k = .06 * WAG[f]
    s.tube([(-.56 * B, -.1 * B), (-.86 * B, (-.3 + k) * B)], "d85c30", 4).cut()
    s.ball(-.96 * B, (-.46 + k) * B, .22 * B, .2 * B, "f0743e").cut()
    s.fp([(-.98 * B, (-.5 + k) * B), (-1.06 * B, (-.72 + k) * B), (-.86 * B, (-.7 + k) * B)], INK).flat()
    for x in (.12, .4):
        s.rod(x * B, -.4 * B, (x + .03) * B, -.72 * B, "d85c30", 2.4).cut()
        look(s, B, f, x + .03, -.76, .13, "f0b429")
    mouth(s, B, f, "c4522c", y=.08)


def yazici(s, B, f):
    tail(s, B, "5c6880", f, big=.9)
    s.poly([(-.5 * B, -.3 * B), (-.6 * B, -1.0 * B), (.1 * B, -1.04 * B), (.12 * B, -.3 * B)], "fbf8ee").cut()
    lines(s, B, -.46, -.9, .44, 4, "a8a4b8")
    s.box(-.82 * B, -.46 * B, 1.56 * B, 1.06 * B, "aab8cc", 4, 6).dither(.12).cut()
    s.box(-.7 * B, -.34 * B, .7 * B, .3 * B, "2a3040", 1).cut()
    s.text(-.35 * B, -.27 * B, "YOK" if f % 2 else "KAĞIT", "ff6a5a").flat()
    for i, c in enumerate(("8ed454", "ffc93a", "e2483d")):
        s.fr((-.68 + i * .14) * B, .06 * B, .08 * B, .08 * B, c)
    s.fr(-.7 * B, .3 * B, .7 * B, .06 * B, "5c6880").flat()
    look(s, B, f, .34, -.2, .16, "3a6ad0", .5, "aab8cc")
    mouth(s, B, f, "7c8ca4", y=.16, tongue="fbf8ee")


# ---------------------------------------------------------------- boy 6

def fatura(s, B, f):
    tail(s, B, "8a2030", f, big=1.25)
    s.poly([(-.26 * B, -.42 * B), (-.34 * B, -.98 * B), (-.1 * B, -.98 * B), (.24 * B, -.44 * B)], "b02c38").cut()
    s.poly([(-.9 * B, -.02 * B), (-.44 * B, -.42 * B), (.26 * B, -.54 * B), (.9 * B, -.2 * B), (.84 * B, .26 * B), (.24 * B, .5 * B), (-.5 * B, .34 * B)], "dc4048", 5).dither().cut()
    s.poly([(-.56 * B, .18 * B), (.3 * B, .2 * B), (.8 * B, .24 * B), (.22 * B, .48 * B), (-.44 * B, .33 * B)], "ffe8e0").flat()
    for i in range(3):
        s.fl((.12 + i * .09) * B, -.2 * B, (.08 + i * .09) * B, .1 * B, "7a1826", 2)
    s.flat()
    # Karnina yapismis fatura
    x, y = -.5 * B, -.26 * B
    pts = [(x, y), (x + .5 * B, y), (x + .5 * B, y + .52 * B)] + [(x + (.5 - i * .0625) * B, y + (.52 + (.07 if i % 2 else 0)) * B) for i in range(1, 9)]
    s.poly(pts, "fffaf0", 1).cut()
    lines(s, B, -.44, -.2, .3, 2, "a8a0b0", .09)
    s.text(-.25 * B, -.02 * B, "BORÇ", "c02a34").text(-.25 * B, .12 * B, "₺999", "c02a34").flat()
    paw(s, B, "8a2030", f, .02, .38)
    look(s, B, f, .5, -.24, .13, "ffd23f")
    s.fl(.34 * B, -.44 * B, .62 * B, -.32 * B, INK, 3).flat()
    mouth(s, B, f, "b02c38", y=.14, r=.46)


def foto(s, B, f):
    for i in range(5):
        x = -.76 + i * .3
        s.ball(x * B, (.62 + .06 * WAG[f] * (1 if i % 2 else -1)) * B, .17 * B, .26 * B, "c8e4ff")
    s.cut()
    s.box(-.84 * B, -.76 * B, 1.58 * B, 1.44 * B, "f2faff", 3, 5).cut()
    s.fr(-.72 * B, -.64 * B, 1.0 * B, .92 * B, "8ab8e0").fr(-.72 * B, .02 * B, 1.0 * B, .26 * B, "6a9a5a").fe(-.5 * B, -.44 * B, .1 * B, .1 * B, "ffe04a").flat()
    # Karedeki eski sen
    s.ball(-.2 * B, -.14 * B, .2 * B, .24 * B, "f4c9a0").cut()
    s.ball(-.2 * B, -.34 * B, .22 * B, .11 * B, "6a3a2a").flat()
    dead(s, -.28 * B, -.14 * B, .04 * B).fl(-.2 * B - .04 * B, -.18 * B, -.2 * B + .16 * B, -.1 * B, INK, 1)
    s.fr(-.28 * B, .0, .16 * B, 2, INK).flat()
    s.text(-.26 * B, .42 * B, "SİLİNDİ", "7a9ac8").flat()
    look(s, B, f, .5, -.42, .16, "6fd6ff")
    mouth(s, B, f, "a8d0f0", y=.12, r=.44)


def yok404(s, B, f):
    tail(s, B, "a83a34", f, big=.9)
    k = (3, -3, 2, -4)[f]
    s.box(-.82 * B, -.62 * B, 1.56 * B, 1.24 * B, "f6f2f6", 3, 2).cut()
    s.fr(-.8 * B, -.6 * B, 1.52 * B, .2 * B, "e2483d").fr(.5 * B, -.56 * B, .12 * B, .12 * B, "ffffff").fr(-.74 * B, -.54 * B, .5 * B, .07 * B, "ffb0a0").flat()
    # 4-0-4
    for x, zero in ((-.6, 0), (-.28, 1), (.04, 0)):
        X, Y, t = x * B, -.26 * B, max(2, .07 * B)
        if zero:
            s.fr(X, Y, .24 * B, .42 * B, "3a2a3c").fr(X + t, Y + t, .24 * B - 2 * t, .42 * B - 2 * t, "f6f2f6")
        else:
            s.fr(X, Y, t, .24 * B, "3a2a3c").fr(X, Y + .18 * B, .24 * B, t, "3a2a3c").fr(X + .16 * B, Y, t, .42 * B, "3a2a3c")
    s.flat()
    lines(s, B, -.6, .32, .7, 2, "b0a8b8", .1)
    # Kayip parcalar ve kayan seritler
    for (x, y), v in list(s.base.items()):
        u, w = x - s.w / 2, y - s.h / 2
        if -.96 * B < u < -.6 * B and .3 * B < w and (int(u // 6) + int(w // 6)) % 2:
            del s.base[x, y]
    for band in (-.08, .24):
        y0 = int(s.h / 2 + band * B)
        for y in range(y0, y0 + max(3, int(.07 * B))):
            row = {x: s.base.pop((x, y)) for x in range(s.w) if (x, y) in s.base}
            for x, v in row.items():
                if 0 <= x + k < s.w:
                    s.base[x + k, y] = v
    look(s, B, f, .46, -.22, .15, "e2483d")
    mouth(s, B, f, "d8ccd8", y=.18, r=.44)


# ---------------------------------------------------------------- boy 7

def flac(s, B, f):
    k = WAG[f] * .1
    s.tube([(-.7 * B, 0), (-1.0 * B, (-.16 + k) * B), (-1.16 * B, k * B)], "4a4058", 4).cut()
    s.box(-1.32 * B, (-.1 + k) * B, .2 * B, .2 * B, "d8dce8", 2).cut()
    s.poly([(-.72 * B, -.16 * B), (-1.12 * B, (-.6 + k) * B), (-.86 * B, 0), (-1.12 * B, (.5 + k) * B), (-.72 * B, .2 * B)], "d09a1e").cut()
    s.ball(-.02 * B, .02 * B, .86 * B, .64 * B, "ffd64a").dither().cut()
    s.ball(.16 * B, .4 * B, .6 * B, .24 * B, "fff4c0").flat()
    # Dalga: hic kesilmemis
    for i in range(15):
        h = abs(math.sin(i * .9 + f * .8)) * .24 + .04
        s.fr((-.68 + i * .058) * B, (-.06 - h) * B, max(1.5, .03 * B), 2 * h * B, "a8560e")
    s.flat()
    s.poly([(-.3 * B, -.56 * B), (-.36 * B, -.92 * B), (-.2 * B, -.74 * B), (-.06 * B, -.98 * B), (.08 * B, -.74 * B), (.24 * B, -.92 * B), (.18 * B, -.56 * B)], "ffe88a").cut()
    for x, c in ((-.2, "e2483d"), (-.06, "6fd6ff"), (.08, "e2483d")):
        s.ball(x * B, -.64 * B, .045 * B, .045 * B, c)
    s.flat()
    paw(s, B, "d09a1e", f, .0, .48)
    look(s, B, f, .42, -.24, .13, "8a5a1a", .3, "ffd64a")
    mouth(s, B, f, "e0a828", y=.12, r=.46)


def rar(s, B, f):
    tail(s, B, "6a3a1c", f, big=1.1)
    open_ = .12 * GAPE[f]
    for i, (c, d) in enumerate((("4f9a5a", .3), ("3f6ad0", -.04), ("a84ab0", -.38 - open_))):
        s.box(-.84 * B, d * B, 1.6 * B, .36 * B, c, 3, 5).cut()
        s.fr(-.74 * B, (d + .08) * B, .5 * B, .05 * B, "ffe9a0").fr(-.74 * B, (d + .2) * B, .3 * B, .04 * B, "ffe9a0")
        s.fr(.2 * B, (d + .06) * B, .5 * B, .24 * B, "f8f0dc").fr(.2 * B, (d + .13) * B, .5 * B, 1, "c8b890").fr(.2 * B, (d + .2) * B, .5 * B, 1, "c8b890").flat()
    s.box(-.2 * B, (-.42 - open_) * B, .2 * B, (1.12 + open_) * B, "8a5028", 2, 1).cut()
    s.tube([(-.2 * B, .1 * B), (-.2 * B, -.08 * B), (-.1 * B, -.16 * B), (0, -.08 * B), (0, .1 * B)], "d8dce8", 2.4).cut()
    s.box(-.28 * B, .06 * B, .36 * B, .32 * B, "ffc93a", 3, 3).cut()
    s.fe(-.1 * B, .18 * B, .05 * B, .05 * B, INK).fr(-.12 * B, .2 * B, .05 * B, .12 * B, INK).flat()
    s.text(-.52 * B, .46 * B, "****", "ffffff").flat()
    look(s, B, f, .36, -.3 - open_, .15, "e2483d", .35, "a84ab0")
    mouth(s, B, f, "7a4424", y=.14, r=.48)


# ---------------------------------------------------------------- boy 8

def internet(s, B, f):
    k = WAG[f] * .08
    s.poly([(-.7 * B, -.14 * B), (-1.2 * B, (-.62 + k) * B), (-1.02 * B, k * B), (-1.2 * B, (.56 + k) * B), (-.7 * B, .2 * B)], "2c4a94").cut()
    s.poly([(-.44 * B, -.52 * B), (-.5 * B, -.94 * B), (-.2 * B, -.78 * B), (.0, -.98 * B), (.14 * B, -.62 * B)], "35579f").cut()
    s.ball(0, .02 * B, .88 * B, .68 * B, "4f86ea").dither().cut()
    # Kitalar
    for x, y, rx, ry, r in ((-.42, -.2, .24, .16, .4), (-.2, .28, .26, .14, -.3), (.16, -.38, .2, .1, .1), (-.62, .22, .12, .16, 0)):
        s.ball(x * B, y * B, rx * B, ry * B, "62c46a", r)
    s.flat()
    for r in (.3, .62):
        for i in range(70):
            a = math.tau * i / 70
            if i % 2:
                s.fr(math.cos(a) * r * .86 * B, .02 * B + math.sin(a) * .66 * B, 1.4, 1.4, "bfe0ff")
    s.fr(-.84 * B, .0, 1.4 * B, 1.4, "bfe0ff").flat()
    # Uzerine yapismis pencereler
    for x, y, w, h, c in ((-.66, -.42, .34, .24, "ff8fd0"), (-.36, .06, .32, .24, "ffc93a"), (-.08, -.2, .26, .2, "8ed454"), (-.7, .1, .24, .2, "ff6a5a")):
        s.box(x * B, y * B, w * B, h * B, "f4f2fa", 1).cut()
        s.fr(x * B + 1, y * B + 1, w * B - 2, .06 * B, c).fr((x + .04) * B, (y + .11) * B, (w - .12) * B, 1.6, "a8a4b8").fr((x + .04) * B, (y + .16) * B, (w - .18) * B, 1.6, "a8a4b8").flat()
    # Alnindaki kablosuz yem
    s.tube([(.12 * B, -.6 * B), (.3 * B, -.96 * B), (.66 * B, -.92 * B), (.84 * B, -.66 * B)], "35579f", 3).cut()
    s.glow(.86 * B, -.6 * B, .26 * B, "ffe04a", .5)
    s.ball(.86 * B, -.6 * B, .08 * B, .08 * B, "fff2a0").cut()
    paw(s, B, "2c4a94", f, -.1, .54)
    for x, y, r in ((.4, -.28, .15), (.62, -.36, .08), (.22, -.44, .07)):
        look(s, B, f, x, y, r, "e2483d")
    mouth(s, B, f, "35579f", x=.66, y=.16, r=.54)


SHOAL = {1: (mp3, tmp, kedi, txt), 2: (gif, lnk, ttf, demo), 3: (avi, zip_, doc, torrent), 4: (crack, iso, cerez), 5: (readme, dll, yazici), 6: (fatura, foto, yok404), 7: (flac, rar), 8: (internet,)}


def one(job):
    tier, n, f = job
    w = WIDE[tier]
    s = Lab(w, round(w * .82))
    SHOAL[tier][n](s, w / 2.8, f)
    return s.finish()


# ---------------------------------------------------------------- goldeki seyler (72 x 72)

def mine(f):
    s = Lab(72, 72)
    for i in range(10):
        a = math.tau * i / 10
        s.rod(math.cos(a) * 14, math.sin(a) * 14, math.cos(a) * 26, math.sin(a) * 26, "8a94a8", 2.4, 1.6)
    s.cut()
    s.ball(0, 0, 19, 19, "8e3fae").dither().cut()
    s.ball(-5, -6, 6, 4, "c88ae0").flat()
    eye(s, -5, -1, 5, (.3, .2), "8ed454"); eye(s, 7, -2, 4, (-.3, .2), "8ed454"); s.flat()
    for i in range(7):
        s.fr(-9 + i * 3, 8 + (i % 2) * 2, 3, 2, INK)
    s.flat()
    if f:
        s.glow(0, 0, 34, "ff4a4a", .5)
    return s.finish()


def drone(f):
    """Karantina robotu: kucuk, titiz, elinde kavanoz."""
    s = Lab(72, 72)
    for side in (-1, 1):
        s.rod(side * 12, -12, side * 22, -20, "8a94a8", 2).cut()
        s.ball(side * 22, -22, 10 if f else 5, 2.4, "cfe8ff").cut()
    s.box(-15, -14, 30, 24, "f2f6ff", 3, 5).cut()
    s.box(-10, -9, 20, 11, "20304a", 1, 2).cut()
    s.fr(-7, -6, 4, 4, "6fffb0").fr(3, -6, 4, 4, "6fffb0").fr(-3, -1, 6, 1.5, "6fffb0").flat()
    s.fr(-3, 4, 6, 2, "e2483d").fr(-1, 2, 2, 6, "e2483d").flat()
    s.tube([(-10, 10), (-14, 18), (-6, 24)], "8a94a8", 2).tube([(10, 10), (14, 18), (6, 24)], "8a94a8", 2).cut()
    s.ball(0, 23, 9, 8, "a8f0d0", 0, .5).cut()
    s.fr(-8, 13, 16, 4, "e8b84a").flat()
    return s.finish()


def gull(f):
    s = Lab(72, 72)
    s.poly([(-22, 2), (-32, -4), (-30, 8)], "d8dce8").cut()
    up = -20 if f else 12
    s.poly([(-8, -2), (-16, up), (-2, up * 1.2), (10, 0)], "c0c8dc").cut()
    s.ball(-2, 2, 20, 11, "ffffff").cut()
    s.ball(16, -8, 9, 9, "ffffff").cut()
    s.poly([(23, -10), (34, -5), (23, -3)], "ffa23a").cut()
    eye(s, 17, -10, 3.4, (.4, 0), "e2483d"); s.flat()
    s.fl(12, -16, 21, -13, INK, 2)
    for x in (-4, 4):
        s.fl(x, 12, x + 2, 20, "ffa23a", 2)
    s.flat()
    return s.finish()


def plug(f):
    s = Lab(72, 72)
    for i in range(5):
        s.ball(0, -30 + i * 6, 3.4, 3, "c0c8d8").fe(0, -30 + i * 6, 1.4, 1.2, INK)
    s.cut()
    s.ball(0, 4, 27, 8, "f0545c").cut()
    s.poly([(-26, 5), (26, 5), (20, 28), (-20, 28)], "d8343f", 3).cut()
    s.fr(-22, 13, 44, 3, "8a1a28").flat()
    eye(s, -8, 17, 5, (0, -.4), "3a6ad0", .3, "d8343f"); eye(s, 9, 17, 5, (0, -.4), "3a6ad0", .3, "d8343f"); s.flat()
    s.fr(-4, 25, 8, 2, INK).flat()
    return s.finish()


def lure(f):
    """Rakip olta kancasi, ucunda solucan."""
    s = Lab(72, 72)
    s.rod(0, -34, 0, 8, "d8dce8", 1.6).tube([(0, 8), (-2, 18), (-12, 18), (-14, 8)], "d8dce8", 2.2).cut()
    s.poly([(-18, 10), (-14, 2), (-10, 10)], "f4f6ff").cut()
    s.tube([(-14, 12), (-6, 20), (4, 14), (12, 22), (18, 16)], "ff8fa0", 4, 3).cut()
    eye(s, 18, 15, 3, (.3, 0), "3a6ad0"); s.flat()
    s.box(-5, -36, 10, 8, "e2483d", 1, 2).cut()
    return s.finish()


THINGS = [(mine, 0), (mine, 1), (drone, 0), (drone, 1), (gull, 0), (gull, 1), (plug, 0), (lure, 0)]


# ---------------------------------------------------------------- tezgah simgeleri (48 x 48)

def reel(s):
    s.ball(0, 0, 18, 18, "3a4460", 0, .5).cut(); s.ball(0, 0, 13, 13, "6fd6ff", 0, .3).cut()
    for i in range(6):
        s.fl(-10 + i * 4, -9, -10 + i * 4 - 2, 9, "3a94c8", 1)
    s.flat(); s.ball(0, 0, 5, 5, "d8dce8").cut(); s.rod(14, 10, 20, 18, "c98a4b", 2.6).cut(); s.ball(20, 19, 3.5, 3.5, "e2483d").cut()


def honey(s):
    s.rod(6, -20, 6, 4, "d8dce8", 2.2).tube([(6, 4), (4, 14), (-6, 15), (-10, 6)], "d8dce8", 2.6).cut()
    s.ball(-6, 8, 9, 9, "ffb52e").ball(-6, 18, 3.4, 5, "ffb52e").ball(2, 14, 5, 6, "ffb52e").cut()
    s.ball(-9, 5, 3, 2, "fff0a8").flat()


def deep(s):
    s.box(-19, -18, 38, 36, "2c6fb0", 2, 4).cut()
    for i, c in enumerate(("6fc8f0", "2f86b8", "4a4a9c", "2a1a48")):
        s.fr(-16, -15 + i * 8, 32, 7, c)
    s.flat(); s.rod(0, -20, 0, 8, "ffffff", 1.2).cut(); s.poly([(-8, 5), (8, 5), (0, 15)], "ffc93a").cut()


def belly(s):
    s.tube([(-10, -20), (-8, -8)], "e0708a", 4).cut(); s.ball(0, 3, 17, 14, "ff93a8").cut(); s.ball(4, 6, 10, 7, "a6f04a").flat()
    for x, y in ((0, 4), (8, 6), (4, 10)):
        s.ball(x, y, 2.2, 2.2, "e8ffb0")
    s.flat(); eye(s, -7, -1, 3, (.2, .2), "3a6ad0"); eye(s, 3, -3, 3, (-.2, .2), "3a6ad0"); s.flat()


# ---------------------------------------------------------------- kirintilar (16 x 16): yemek degil, veri

def crumb(n):
    s = Lab(16, 16)
    if n == 0: s.ball(0, 0, 4, 4, "8ed454").cut()
    elif n == 1: s.box(-3, -3, 7, 7, "ffc93a", 2, 1).cut()
    elif n == 2: s.fr(-1, -4, 3, 3, "ff8fd0").fr(-1, 1, 3, 3, "ff8fd0").fr(-2, 4, 2, 2, "ff8fd0").cut()
    elif n == 3: s.poly([(-4, -4), (5, -1), (-1, 5)], "ff9a4a", 1).cut()
    elif n == 4: s.text(0, -3, "0", "6fffd0").cut()
    else: s.text(0, -3, "1", "6fffd0").cut()
    return s.finish()


# ---------------------------------------------------------------- batik esya (112 x 112)

def window(s):
    s.box(-46, -34, 92, 68, "d8dcec", 3, 2).cut(); s.fr(-44, -32, 88, 12, "3f74d0").fr(32, -30, 8, 8, "e2483d").flat()
    lines(s, 40, -.95, -.3, 1.4, 5, "9aa0b8"); s.fl(-10, -34, 6, -6, INK, 2).fl(6, -6, -4, 10, INK, 2).flat()


def monitor(s):
    s.box(-10, 22, 20, 14, "8a8270", 2).cut(); s.box(-26, 34, 52, 8, "a89f88", 2, 2).cut(); s.box(-42, -40, 84, 64, "c8bfa4", 4, 5).cut(); s.box(-33, -32, 66, 46, "2a5a9c", 2, 3).cut()
    s.text(0, -18, ":(", "ffffff"); lines(s, 40, -.5, .0, .9, 2, "bfe0ff"); s.fr(26, 17, 5, 3, "8ed454").flat()


def rack(s):
    s.box(-28, -54, 56, 108, "3a4058", 4, 3).cut()
    for i in range(7):
        s.box(-22, -47 + i * 14, 44, 10, "232840", 1).cut(); s.fr(-18, -43 + i * 14, 3, 3, ("8ed454", "ffc93a", "e2483d")[i % 3]).fr(-12, -43 + i * 14, 3, 3, "6fd6ff").fr(0, -43 + i * 14, 18, 1.5, "5a6488").flat()


def keyboard(s):
    s.box(-50, -16, 100, 36, "b8b0a0", 3, 3).cut()
    for r in range(3):
        for i in range(10):
            if (r, i) not in ((0, 6), (1, 2), (2, 8)):
                s.box(-45 + i * 9, -11 + r * 9, 8, 8, "e8e2d4", 1).cut()


def chest(s):
    s.box(-34, -6, 68, 36, "8a5a34", 3, 2).cut(); s.poly([(-36, -6), (-30, -26), (30, -26), (36, -6)], "a8703f", 3).cut(); s.fr(-34, -8, 68, 5, "ffc93a").fr(-6, -12, 12, 16, "ffc93a").fr(-2, -5, 4, 6, INK).flat()


def cable(s):
    for x, h, c in ((-22, 78, "2f9a86"), (-6, 98, "e0703f"), (12, 70, "ffc93a"), (26, 88, "3f8ad0")):
        pts = [(x + math.sin(i * .9 + x) * 6, 54 - h * i / 7) for i in range(8)]
        s.tube(pts, c, 3.4, 2.4).cut(); s.box(pts[7][0] - 5, pts[7][1] - 8, 10, 9, "d8dce8", 1, 1).cut()


def coral(s):
    for x, y, u, v, r in ((0, 54, 0, 10, 7), (0, 22, -26, -10, 5), (0, 16, 24, -22, 5), (-14, 4, -36, 6, 4), (14, -4, 38, -2, 4), (0, 12, 2, -40, 5), (-26, -10, -30, -36, 4), (24, -22, 20, -48, 3.6)):
        s.rod(x, y, u, v, "3fa06a", r, r * .7)
    s.cut()
    for x, y in ((-26, -10), (24, -22), (-36, 6), (38, -2), (2, -40), (-30, -36), (20, -48)):
        s.ball(x, y, 5, 5, "ffc93a")
    s.cut()


def mouse(s):
    s.tube([(-4, -24), (-14, -44), (6, -52), (20, -42)], "5a5870", 2.4).cut(); s.ball(0, 6, 22, 32, "d8d2c4").cut(); s.fl(0, -24, 0, 0, INK, 2).fl(-20, 0, 20, 0, INK, 2).flat(); s.box(-3, -18, 6, 11, "5a5870", 1, 1).cut(); dead(s, -8, 14, 3); dead(s, 8, 14, 3); s.flat()


def skull(s):
    s.ball(0, -8, 34, 30, "e8e0d0").cut(); s.box(-18, 14, 36, 20, "d8ccb8", 2, 3).cut(); s.fe(-13, -6, 9, 10, INK).fe(13, -6, 9, 10, INK).fp([(0, 4), (-5, 13), (5, 13)], INK)
    for i in range(5):
        s.fr(-14 + i * 7, 20, 2, 14, INK)
    s.fr(-10, -34, 20, 6, "3f74d0").flat()


def disk(s):
    s.box(-34, -34, 68, 68, "4d5d8f", 4, 4).cut(); s.box(-18, -34, 36, 22, "a8b0c8", 2).cut(); s.fr(4, -31, 8, 16, "3a4460").flat(); s.box(-24, 0, 48, 32, "e8e2d4", 1).cut(); lines(s, 40, -.5, .12, .9, 3, "9a92b4", .18)


DECOR = (window, monitor, rack, keyboard, chest, cable, coral, mouse, skull, disk)


def small(job):
    kind, n = job
    if kind == "sey": return THINGS[n][0](THINGS[n][1])
    if kind == "kirinti": return crumb(n)
    size, draws = {"kanca": (48, (reel, honey, deep, belly)), "dekor": (112, DECOR)}[kind]
    s = Lab(size, size)
    draws[n](s)
    return s.finish()


def main():
    fish = [(t, n, f) for t in SHOAL for n in range(len(SHOAL[t])) for f in range(4)]
    rest = [("sey", n) for n in range(len(THINGS))] + [("kanca", n) for n in range(4)] + [("kirinti", n) for n in range(6)] + [("dekor", n) for n in range(len(DECOR))]
    with Pool(6) as pool:
        shoal = pool.map(one, fish, 1)
        others = pool.map(small, rest, 1)
    pages = {}
    for job, im in zip(fish, shoal):
        pages.setdefault("gol_b%d" % job[0], []).append(im)
    for job, im in zip(rest, others):
        pages.setdefault("gol_" + job[0], []).append(im)
    for name, frames in pages.items():
        strip(frames).save(OUT / (name + ".png"))
        print(name, len(frames), frames[0].size)
    if len(sys.argv) > 1:
        rows = []
        for t in SHOAL:
            rows.append(strip([im for job, im in zip(fish, shoal) if job[0] == t]))
        rows += [strip(pages["gol_" + n]) for n in ("sey", "kanca", "kirinti", "dekor")]
        page = Image.new("RGBA", (max(r.width for r in rows), sum(r.height + 4 for r in rows)), "#2a6a9a")
        y = 0
        for r in rows:
            page.alpha_composite(r, (0, y)); y += r.height + 4
        page.resize((page.width * 2, page.height * 2), Image.NEAREST).save(Path(sys.argv[1]) / "golsayfa.png")


if __name__ == "__main__":
    main()
