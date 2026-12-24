# World 2'nin bes haritasini cizer: assets/sprites/maps/<id>.png. Yerlesim tools/world2_boards.py'den gelir.
# Resim oyunun mantik olcusunun 1.5 katidir ve sarsintida kenar gorunmesin diye her yandan PAD kadar tasar.
# Kullanim: python -X utf8 tools/build_maps2.py [id...]
import math
import multiprocessing
import os
import random
import sys

from PIL import Image, ImageDraw
from pixel_lab import BAYER, INK, Lab, bolt, dead, eye, hashed, maw, mix, noise, ramp, rgb
from world2_boards import BOARDS, layout, smooth

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "maps")
K = 1.5
PAD = 15
W, H = 960 + PAD * 2, 540 + PAD * 2
ROAD = 17.0
KINDS = ["a9a2b4", "f7c331", "4fc8f0", "b67af0"]


def at(p):
    return p[0] * K + PAD, p[1] * K + PAD


# ---------------------------------------------------------------- esyalar: hepsi Lab, yere alttan basar

def gear(r, c, teeth=9):
    s = Lab(r * 2 + 14, r * 2 + 14)
    for i in range(teeth):
        a = math.tau * i / teeth
        s.rod(math.cos(a) * r * .8, math.sin(a) * r * .8, math.cos(a) * r, math.sin(a) * r, c, r * .17)
    s.ball(0, 0, r * .84, r * .84, c, 0, .6).grain("8a4a2a", .3, 6, r).cut()
    return s.ball(0, 0, r * .42, r * .42, mix(c, INK, .4), 0, .5).cut().fe(0, 0, r * .2, r * .2, INK).flat()


def tire(r=15):
    s = Lab(r * 2 + 8, r * 2 + 4)
    s.ball(0, 0, r, r * .8, "4a4658", 0, .35)
    s.cut()
    for i in range(16):
        a = math.tau * i / 16
        s.fr(math.cos(a) * r * .84, math.sin(a) * r * .66, 2, 2, "2c2838")
    return s.flat().ball(0, 0, r * .5, r * .38, "8c8a9c", 0, .5).cut().fe(0, 0, r * .3, r * .2, INK).flat()


def tires():
    s = Lab(54, 62)
    for i in range(4):
        s.ball(-i % 2 * 3, 18 - i * 11, 20, 11, "4a4658", 0, .3).grain("7a5a4a", .22, 5, i).cut()
    return s.fe(0, -15, 11, 5, INK).flat().fe(-1, -14, 8, 3, "2c2838").flat()


def heap(seed, w=58, c=("8a5a3a", "6d7488", "a8663a", "54607a", "c9993f")):
    """Hurda tepesi: yigilmis levha, boru, disli."""
    rng = random.Random(seed)
    s = Lab(w * 2 + 24, w + 46)
    base = w * .5
    s.ball(0, base * .75, w, base * .55, "5a4034").grain("8a5a3a", .4, 7, seed).cut()
    for row in range(5):
        n = 7 - row
        for i in range(n):
            x = (i - (n - 1) / 2) * w * .25 + rng.uniform(-4, 4)
            y = base * .75 - row * w * .17 + rng.uniform(-3, 3)
            k, size, col = rng.randrange(5), rng.uniform(7, 12), rng.choice(c)
            if k == 0:
                a = rng.uniform(-.6, .6); ca, sa = math.cos(a), math.sin(a)
                s.poly([(x + u * ca - v * sa, y + u * sa + v * ca) for u, v in ((-size, -size * .6), (size, -size * .6), (size, size * .6), (-size, size * .6))], col)
            elif k == 1: s.rod(x - size * 1.2, y + rng.uniform(-6, 6), x + size * 1.2, y + rng.uniform(-6, 6), col, 3)
            elif k == 2: s.ball(x, y, size, size * .8, col, 0, .5)
            elif k == 3: s.box(x - size, y - size * .7, size * 2, size * 1.4, col)
            else: s.ball(x, y, size * .9, size * .8, "4a4658", 0, .4)
            s.grain("8a4a2a", .3, 5, rng.randrange(99)).cut()
            if k == 4: s.fe(x, y, size * .35, size * .3, INK).flat()
            if k == 3 and rng.random() < .6: s.fr(x - size * .6, y - size * .35, size * 1.2, size * .7, "1c3a3a").fr(x - 3, y - 1, 2, 2, "8dff8a").fr(x + 2, y - 1, 2, 2, "8dff8a").flat()
    return s


def monitor(face="dead", c="d8cba8", glow="8dff8a"):
    s = Lab(58, 56)
    s.poly([(-9, 14), (9, 14), (14, 22), (-14, 22)], mix(c, INK, .2)).cut()
    s.poly([(-24, -20), (22, -23), (25, 12), (-22, 15)], c, 3).grain("8a7a5a", .25, 6, len(face)).cut()
    s.poly([(-18, -14), (16, -17), (19, 7), (-17, 9)], "16282c", 2).cut()
    if face == "dead": dead(s, -8, -4, 4, glow); dead(s, 8, -5, 4, glow); s.fr(-5, 3, 11, 2, glow)
    elif face == "smile":
        s.fr(-9, -8, 4, 5, glow).fr(6, -9, 4, 5, glow).fl(-8, 1, 0, 4, glow, 2).fl(0, 4, 9, 0, glow, 2)
    elif face == "eye": eye(s, 0, -4, 8, (.4, .3), "d84a4a")
    else: s.text(1, -7, face, glow)
    return s.flat()


def fridge_pc(c="b8b2a2", seed=1):
    s = Lab(44, 70)
    s.poly([(-15, -26), (8, -29), (17, -23), (17, 26), (-6, 30), (-15, 25)], c, 2).grain("8a5a3a", .28, 6, seed).cut()
    s.fr(-12, -21, 16, 5, "3a3448").fr(-10, -19, 9, 1, "77738a").fr(-12, -13, 16, 7, "3a3448").fr(-10, -11, 12, 2, "d8d2c2").flat()
    for i in range(5): s.fr(-11, 4 + i * 4, 14, 2, "5a5262")
    return s.fr(0, -3, 3, 3, "8dff8a").flat()


def barrel(c="6aa84a", leak="8ed46a", tag="!"):
    s = Lab(48, 54)
    if leak: s.ball(6, 20, 17, 5, leak, 0, .6).cut()
    s.box(-13, -16, 26, 36, c, 2, 3).ball(0, 20, 13, 5, c).grain("5a4034", .25, 6, 3).cut()
    s.ball(0, -16, 13, 5, mix(c, "ffffff", .15), 0, .8).cut()
    s.fr(-13, -5, 26, 2, mix(c, INK, .5)).fr(-13, 9, 26, 2, mix(c, INK, .5)).flat()
    return s.ball(0, 2, 6, 6, "f7c331", 0, .8).cut().text(1, -1, tag, INK).flat()


def capacitor(r=11, tall=26, c="3b5a9e"):
    s = Lab(r * 2 + 12, tall + r * 2 + 12)
    y = tall / 2
    s.box(-r, -y, r * 2, tall, c, 2, 0).ball(0, y, r, r * .5, c).cut()
    s.fr(r * .35, -y + 2, max(2, r * .3), tall, "d5dae6").flat()
    s.ball(0, -y, r, r * .52, "c9cede", 0, .85).cut()
    return s.fl(-r * .5, -y, r * .5, -y, "7c8296").fl(0, -y - r * .25, 0, -y + r * .25, "7c8296").flat()


def mushroom(seed=0):
    """Kapasitor mantari."""
    c = ["d8563a", "b04ad0", "e0a030"][seed % 3]
    s = Lab(62, 66)
    for x, y, k in ((-14, 12, .6), (13, 14, .5), (0, 6, 1)):
        s.rod(x, y + 16 * k, x + 1, y - 6 * k, "e8dcc0", 5 * k, 4 * k).cut()
        s.ball(x, y - 10 * k, 19 * k, 13 * k, c).cut()
        for i in range(5): s.fe(x + math.cos(i * 1.3 + 3.4) * 11 * k, y - 12 * k + math.sin(i * 1.9) * 6 * k, 2.4 * k, 1.8 * k, "fff0d0")
        s.flat()
    eye(s, -5, 4, 2.6, (0, .3)); eye(s, 5, 4, 2.6, (0, .3))
    return s.flat().fr(-3, 11, 7, 1, INK).flat()


def reeds(seed=0):
    s = Lab(50, 64)
    rng = random.Random(seed)
    for i in range(7):
        x = -14 + i * 4.6; tall = rng.uniform(26, 48); lean = rng.uniform(-7, 7)
        c = ["3f8a5a", "4fae62", "2f6f66", "d8563a"][rng.randrange(4)]
        s.tube([(x, 26), (x + lean * .3, 26 - tall * .5), (x + lean, 26 - tall)], c, 1.7, 1.3).cut()
        s.ball(x + lean, 23 - tall, 2.6, 5, "d8a066").cut()
        s.fr(x + lean - .5, 16 - tall, 1, 3, "f0e2c0").flat()
    return s


def dead_tree(c="6a4a5a"):
    s = Lab(110, 112)
    s.tube([(0, 50), (-3, 24), (4, 0), (-2, -18)], c, 9, 5)
    s.tube([(2, 6), (20, -8), (30, -30), (42, -36)], c, 5, 1.6).tube([(-2, 14), (-22, 0), (-30, -20), (-44, -22)], c, 5, 1.6)
    s.tube([(-2, -16), (-12, -32), (-8, -48)], c, 4, 1.4).tube([(0, -16), (14, -34), (12, -50)], c, 4, 1.4)
    s.tube([(-6, 40), (-22, 50)], c, 5, 2).tube([(6, 42), (24, 51)], c, 5, 2).grain("3f8a5a", .3, 6, 2).cut()
    s.fe(1, 16, 5, 7, INK).flat(); eye(s, 1, 16, 4, (.2, 0), "f7c331"); s.flat()
    for x, y, k in ((42, -36, 0), (-44, -22, 1), (30, -28, 2), (-8, -48, 1)):
        s.fl(x, y, x, y + 12, "2c2838").flat()
        s.box(x - 4, y + 12, 9, 7, ["d84a4a", "4a86d8", "f7c331"][k]).cut()
    return s


def shrimp_statue():
    """Batakliktaki karides heykeli: ucsuz bucaksiz begeni alir."""
    c = "8fa39a"
    s = Lab(110, 132)
    s.box(-34, 36, 68, 22, "6d7f80", 3).grain("4fae62", .35, 6, 1).cut().text(1, 43, "31M ♥" if False else "31M", "e8f0d8").flat()
    pts = [(math.cos(a) * 26 + 2, math.sin(a) * 30 - 2) for a in [1.9 - i * .42 for i in range(11)]]
    for i, (x, y) in enumerate(pts):
        r = 17 - i * .6 if i < 7 else 13 - (i - 7) * 2.4
        s.ball(x, y, r, r * .86, c).grain("4fae62", .24, 5, i).cut()
    for i in range(5): s.rod(6 - i * 6, 14 - i * 5, 12 - i * 5, 20 - i * 6, c, 1.6).cut()
    x, y = pts[-3]
    eye(s, x - 5, y - 2, 5, (-.2, .5), "8dff8a"); eye(s, x + 7, y - 1, 5, (-.2, .5), "8dff8a"); s.flat()
    return s.tube([(x, y - 9), (x - 12, y - 24), (x - 28, y - 26)], c, 1.8, 1).tube([(x + 4, y - 9), (x + 20, y - 26), (x + 36, y - 22)], c, 1.8, 1).cut()


def hand(c="d9a066", metal=False):
    """Topraktan cikan alti parmakli dev el: bu diyarda anatomi serbesttir."""
    s = Lab(120, 126)
    s.rod(0, 60, 0, 26, c, 19, 21)
    for i in range(6):
        a = -2.62 + i * .42
        x, y = math.cos(a) * 25, math.sin(a) * 25 + 16
        if i in (2, 3): y -= 4
        tall = [18, 27, 33, 34, 28, 19][i]
        s.cut(); s.tube([(x * .8, y + 6), (x + math.cos(a) * tall * .5, y + math.sin(a) * tall * .6), (x + math.cos(a) * tall * .62, y + math.sin(a) * tall)], c, 6.6, 5)
        if metal: s.grain("8a4a2a", .3, 5, i)
        s.cut().ball(x + math.cos(a) * tall * .62, y + math.sin(a) * tall - 1, 3, 3, mix(c, "ffffff", .45), 0, .6).flat()
    s.ball(0, 20, 27, 24, c)
    if metal: s.grain("8a4a2a", .3, 7, 9)
    s.cut(); eye(s, 0, 20, 10, (.2, -.1), "5fd0f0")
    return s.flat().fl(-20, 36, -8, 41, mix(c, INK, .4)).fl(8, 41, 20, 35, mix(c, INK, .4)).flat()


def car():
    """Ezilmis slop kamyonunun abisi."""
    s = Lab(122, 78)
    s.poly([(-50, 4), (-30, -4), (-20, -20), (16, -22), (28, -4), (50, 2), (52, 20), (-50, 22)], "c0503a", 3).grain("7a4a34", .42, 7, 4).cut()
    s.poly([(-24, -3), (-16, -16), (-2, -17), (-2, -3)], "2c4a5a", 2).cut().poly([(3, -3), (3, -17), (14, -18), (22, -4)], "2c4a5a", 2).cut()
    s.fl(-20, -6, -12, -14, "8fd8f2").fl(6, -14, 14, -6, "0e2028").fl(8, -8, 16, -14, "0e2028").flat()
    for x in (-32, 32): s.ball(x, 22, 12, 11, "4a4658", 0, .4).cut().ball(x, 22, 5, 5, "8c8a9c", 0, .4).cut()
    s.ball(-47, 9, 4, 4, "fff0b0").cut().fr(40, 8, 8, 4, "d84a4a").flat()
    return s.box(-14, 5, 28, 9, "efe6d8", 1).cut().text(1, 6, "34 AI", INK).flat()


def sign(word, c="e8dcc0", ink="8a2a3a", post="6a4a3a", neon=False):
    wide = max(20, len(word) * 6 + 12)
    s = Lab(wide + 16, 54)
    s.box(-wide * .3, 0, 4, 25, post, 1, 0).box(wide * .3 - 4, 0, 4, 25, post, 1, 0).cut()
    s.box(-wide / 2, -18, wide, 19, c, 2)
    if not neon: s.grain("8a5a3a", .16, 6, len(word))
    s.cut().text(1, -12, word, ink).flat()
    if neon: s.fr(-wide / 2 + 2, -16, wide - 4, 1, ink).fr(-wide / 2 + 2, -2, wide - 4, 1, ink).flat().glow(0, -8, wide * .62, ink, .3)
    else: bolt(s, -wide / 2 + 2, -16); bolt(s, wide / 2 - 4, -16); s.flat()
    return s


def tower_block(w, tall, c, light="ffd870", seed=0, sign_=None):
    """Cip binasi: ustu cip, yani pencere dolu."""
    s = Lab(w + 30, tall + 44)
    y = tall / 2 + 8
    s.box(-w / 2, y - tall, w, tall, c, 2, 0).cut()
    s.poly([(-w / 2, y - tall), (-w / 2 + 8, y - tall - 12), (w / 2 + 8, y - tall - 12), (w / 2, y - tall)], mix(c, "ffffff", .16), 1).cut()
    s.poly([(w / 2, y - tall), (w / 2 + 8, y - tall - 12), (w / 2 + 8, y - 10), (w / 2, y)], mix(c, INK, .34), 1).cut()
    for i in range(int(tall / 9) - 1):
        for j in range(int(w / 8)):
            k = hashed(i, j, seed)
            s.fr(-w / 2 + 4 + j * 8, y - tall + 6 + i * 9, 4, 5, light if k > .55 else (mix(c, INK, .55) if k > .12 else "7af0ff"))
    s.flat()
    for j in range(int(w / 8)): s.box(-w / 2 + 3 + j * 8, y, 4, 6, "e0b050", 1, 0)
    s.cut()
    if sign_:
        word, ink = sign_
        wide = len(word) * 6 + 8
        s.box(-wide / 2, y - tall * .62, wide, 14, "241c38", 1).cut().text(1, round(y - tall * .62) + 3, word, ink).flat()
    else:
        s.rod(4, y - tall - 12, 4, y - tall - 22, "9aa0b8", 1).cut().ball(4, y - tall - 22, 2.4, 2.4, "ff5a5a").cut()
    return s


def heatsink(c="aeb6c8", n=7):
    s = Lab(n * 7 + 20, 58)
    w = n * 7
    s.box(-w / 2, 10, w, 10, mix(c, INK, .2)).cut()
    for i in range(n): s.box(-w / 2 + i * 7 + 1, -20, 4.6, 32, c, 1, 0).cut()
    return s


def lamp(c="7af0ff"):
    s = Lab(36, 72)
    s.rod(0, 30, 0, -18, "6a7490", 2).cut().box(-6, 26, 12, 6, "4a5270", 2).cut()
    s.ball(0, -20, 6, 8, c).cut()
    return s.fe(-2, -23, 1.6, 2.4, "ffffff").flat().glow(0, -20, 17, c, .5)


def satellite():
    s = Lab(74, 76)
    s.rod(-10, 32, 0, 6, "8088a0", 2.5).rod(12, 32, 0, 6, "8088a0", 2.5).cut()
    s.ball(0, -6, 26, 21, "d8dce8", -.5, .2).cut().ball(3, -8, 18, 13, "9aa4bc", -.5, .6).flat()
    s.rod(2, -8, 18, -24, "6a7490", 1.4).cut().ball(18, -24, 4, 4, "ff5a5a").cut()
    return s


def gpu(c="4a4260", fans=2, buried=True, name="RTX 9099"):
    """Kuma saplanmis ekran karti."""
    w = fans * 34 + 14
    s = Lab(w + 24, 86)
    s.box(-w / 2, -26, w, 46, c, 3, 3).cut()
    s.fr(-w / 2 + 3, -23, w - 6, 2, "8dff8a").flat()
    for i in range(fans):
        x = (i - (fans - 1) / 2) * 34
        s.ball(x, 0, 15, 15, "2a2438", 0, .8).cut()
        for j in range(7):
            a = math.tau * j / 7 + i
            s.fl(x, 0, x + math.cos(a) * 12, math.sin(a) * 12, "7a7490", 3)
        s.flat().ball(x, 0, 5, 5, "c9ccd6").cut()
    s.fr(-w / 2 + 6, -34, 4, 8, "c9ccd6").cut()
    if name: s.box(-len(name) * 3 - 3, -36, len(name) * 6 + 6, 12, "8dff8a", 1).cut().text(1, -34, name, INK).flat()
    if buried: s.ball(0, 28, w * .62, 11, "d89a5e", 0, .2).ball(-w * .28, 22, w * .24, 9, "d89a5e").cut(False)
    return s


def cactus(seed=0):
    """Kablo kaktusu, tepesinde fis."""
    c = ["3f8a5a", "4a9a7a"][seed % 2]
    s = Lab(74, 88)
    s.tube([(0, 38), (0, -20)], c, 9, 8).tube([(0, 14), (-20, 10), (-21, -10)], c, 6, 5).tube([(0, 4), (19, 0), (20, -22)], c, 6, 5).cut()
    for i in range(9):
        for x, k in ((-3, 0), (3, 3)): s.fr(x, 32 - i * 6 - k, 1, 3, "f0e2b0")
    s.flat()
    for x, y in ((0, -28), (-21, -15), (20, -27)):
        s.box(x - 5, y - 5, 10, 8, "e8e2d8").cut().fr(x - 3, y - 10, 2, 5, "c9ccd6").fr(x + 2, y - 10, 2, 5, "c9ccd6").cut()
    eye(s, -3, 0, 3, (.3, 0)); eye(s, 4, 0, 3, (-.3, 0))
    return s.flat().fr(-2, 7, 5, 2, INK).flat()


def skull():
    """Kurumus robot kafasi."""
    s = Lab(84, 66)
    s.tube([(-18, -10), (-32, -14), (-36, -26)], "d8cba8", 5, 1.6).tube([(18, -10), (32, -14), (36, -26)], "d8cba8", 5, 1.6).cut()
    s.poly([(-20, -20), (20, -20), (22, 2), (12, 10), (10, 24), (-10, 24), (-12, 10), (-22, 2)], "e8dcc0", 3).grain("b8955a", .25, 6, 2).cut()
    s.fe(-10, -5, 6, 7, INK).fe(10, -5, 6, 7, INK).fr(-1.5, 6, 4, 5, INK).fr(-9, -6, 2, 2, "ff5a5a").fr(11, -6, 2, 2, "ff5a5a")
    for i in range(5): s.fr(-8 + i * 4, 18, 1, 6, INK)
    return s.flat()


def windmill():
    s = Lab(96, 124)
    s.poly([(-5, -20), (5, -20), (13, 54), (-13, 54)], "8a6a5a", 2).grain("5a4034", .3, 6, 1).cut()
    for i in range(5): s.fl(-6 - i * 1.4, -6 + i * 13, 6 + i * 1.4, -6 + i * 13, "4a3438", 2)
    s.flat()
    for i in range(6):
        a = math.tau * i / 6 + .25
        x, y = math.cos(a), math.sin(a)
        s.poly([(x * 7 - y * 2, y * 7 - 22 + x * 2), (x * 38 - y * 9, y * 38 - 22 + x * 9), (x * 40 + y * 4, y * 40 - 22 - x * 4), (x * 7 + y * 3, y * 7 - 22 - x * 3)], "d8b080", 1.6).cut()
    return s.ball(0, -22, 7, 7, "c0503a").cut()


def rack(seed=0, c="4a4470", led="5fe0f0"):
    s = Lab(56, 104)
    s.poly([(-20, -38), (-13, -45), (24, -45), (18, -38)], mix(c, "ffffff", .15), 1).cut().poly([(18, -38), (24, -45), (24, 34), (18, 42)], mix(c, INK, .35), 1).cut()
    s.box(-20, -38, 38, 80, c, 2, 0).cut()
    for i in range(8):
        s.fr(-17, -34 + i * 9, 32, 7, "1c1830").fr(-15, -32 + i * 9, 14, 1, "4a4470").fr(-15, -30 + i * 9, 14, 1, "4a4470")
        for j in range(5):
            k = hashed(i, j, seed)
            if k > .35: s.fr(2 + j * 3, -32 + i * 9, 2, 2, led if k > .5 else ("ff5a9a" if k > .42 else "f7c331"))
    return s.flat().glow(0, 0, 24, led, .14)


def column(c="6a5a9a", led="5fe0f0"):
    s = Lab(58, 122)
    s.box(-20, 42, 40, 12, c, 2).cut().box(-13, -38, 26, 80, mix(c, "ffffff", .06), 2, 0).cut()
    for i in range(3): s.fr(-8 + i * 7, -32, 2, 70, mix(c, INK, .4))
    s.flat()
    for i in range(6): s.fr(-1, -28 + i * 12, 2, 4, led)
    s.flat().box(-22, -50, 44, 13, c, 3).cut()
    eye(s, 0, -44, 5, (0, .4), "ff5a9a")
    return s.flat()


def picture(kind=0):
    """Kahramanin calinmis eski cizimleri; Ana Model bunlarla egitildi."""
    s = Lab(58, 66)
    s.box(-2, 14, 4, 16, "4a3a60", 1, 0).cut().box(-23, -26, 46, 42, "e0a840", 3).cut().fr(-18, -21, 36, 32, "f6eedc").flat()
    pen = "3a5ad0"
    if kind == 0: s.fe(0, -12, 5, 5, pen).fe(0, -12, 4, 4, "f6eedc").fl(0, -7, 0, 3, pen).fl(-7, -3, 7, -3, pen).fl(0, 3, -5, 9, pen).fl(0, 3, 5, 9, pen).fr(-2, -13, 1, 1, pen).fr(2, -13, 1, 1, pen)
    elif kind == 1: s.fr(-10, -5, 20, 13, pen).fr(-9, -4, 18, 11, "f6eedc").fl(-13, -5, 0, -17, "d84a4a").fl(0, -17, 13, -5, "d84a4a").fr(-2, 1, 5, 7, "d84a4a")
    else: s.fe(0, -5, 9, 9, "f7c331").fr(-4, -8, 2, 3, INK).fr(3, -8, 2, 3, INK).fr(-4, 0, 9, 1, INK)
    return s.flat()


def jar(c="8dff8a"):
    s = Lab(46, 68)
    s.box(-15, 18, 30, 11, "5a5080", 2).cut().box(-13, -20, 26, 38, mix(c, INK, .45), 2, 4).cut()
    s.ball(0, 2, 9, 8, "f09ab0").cut().fl(-6, 0, 6, 1, "b04a70").fl(0, -5, -2, 8, "b04a70").fl(4, -4, 5, 6, "b04a70").flat()
    eye(s, -3, 6, 2.6, (0, 0)); eye(s, 4, 6, 2.6, (0, 0)); s.flat()
    s.fr(-10, -16, 2, 28, "e8ffe8").flat().box(-15, -27, 30, 8, "8078a8", 2).cut()
    return s.glow(0, 0, 21, c, .3)


def crystal(c="5fe0f0", seed=0):
    s = Lab(62, 68)
    rng = random.Random(seed)
    for x, tall, lean in ((-14, 24, -8), (13, 28, 8), (0, 44, rng.uniform(-3, 3))):
        s.poly([(x - 7, 26), (x - 6 + lean * .7, 26 - tall * .7), (x + lean, 26 - tall), (x + 6 + lean * .7, 26 - tall * .74), (x + 7, 26)], c, 3).cut()
        s.fl(x + lean, 26 - tall + 3, x + 1, 24, mix(c, "ffffff", .6)).flat()
    return s.glow(0, 4, 29, c, .3)


def mask_head():
    """Colde yatan dev, erimis yuz."""
    s = Lab(142, 104)
    s.ball(0, 6, 56, 42, "d8a878").grain("b07a50", .34, 9, 5).cut()
    s.ball(-44, 14, 10, 14, "d8a878").ball(48, 10, 10, 14, "d8a878").cut()
    eye(s, -20, -4, 13, (.4, .2), "5fd0f0", .25, "d8a878"); eye(s, 21, -8, 10, (-.5, .1), "f7c331", 0, "d8a878"); s.flat()
    s.ball(2, 9, 8, 11, "e0b48a").cut()
    maw(s, 2, 27, 23, 6, 3, 4); s.flat()
    for x, y, t in ((-34, 22, 14), (38, 18, 18), (-8, 34, 10)): s.rod(x, y, x + 1, y + t, "d8a878", 4, 3)
    s.cut(True, False)
    return s.ball(0, 48, 64, 13, "d89a5e", 0, .2).cut(False)


# Kucuk yer suslemeleri
def debris(seed, c):
    rng = random.Random(seed)
    s = Lab(26, 20)
    k = seed % 7
    if k == 0: s.box(-6, -4, 12, 8, "3a3648", 1); s.cut(); [s.fr(-5 + i * 4, 4, 1, 3, "c9ccd6") or s.fr(-5 + i * 4, -6, 1, 2, "c9ccd6") for i in range(3)]; s.flat()
    elif k == 1: s.rod(-7, 2, 7, -2, "e0c08a", 3).cut().fr(-3, -2, 2, 4, "d84a4a").fr(1, -3, 2, 4, "3b5a9e").flat()
    elif k == 2: s.ball(0, 0, 7, 5, "c8d0e8", 0, .8).cut().fe(0, 0, 2, 1.4, INK).fl(-5, -2, -2, 0, "ff8ad0").fl(2, 1, 5, 2, "8dffd0").flat()
    elif k == 3: s.ball(0, 0, 4, 3.4, "b9bdc9", 0, .5).cut().fl(-2, -1, 2, 1, "4a4658").flat()
    elif k == 4: s.poly([(-7, 3), (-3, -5), (6, -3), (7, 4)], c, 2).cut()
    elif k == 5: s.tube([(-8, 2), (-3, -3), (3, 3), (8, -2)], rng.choice(["d84a4a", "f7c331", "4a86d8"]), 1.4).cut()
    else: s.box(-5, -5, 9, 9, "e8e2d8", 1).cut().text(0, -4, rng.choice("AWSD?!"), INK).flat()
    return s


# ---------------------------------------------------------------- zemin: (renk, isik) dondurur

def dirt(x, y):
    v = noise(x / 90, y / 70, 3) * .5 + noise(x / 26, y / 20, 4) * .32 + hashed(x, y, 5) * .18
    track = abs(math.sin((y + math.sin(x / 70) * 26) / 58) ) if noise(x / 160, y / 60, 9) > .62 else 1
    c = "6a4a40" if v < .42 else ("7d5a46" if v < .62 else "8f6a4e")
    if noise(x / 34, y / 24, 12) > .80: c = "3a3040"
    return c, .55 + (v - .5) * .5 - (.22 if track < .16 and (x // 4) % 2 else 0) + (.25 if hashed(x // 2, y // 2, 8) > .988 else 0)


def swamp(x, y):
    v = noise(x / 82, y / 60, 21) * .72 + noise(x / 22, y / 17, 22) * .28
    if v < .47:
        wave = math.sin((y + math.sin(x / 26) * 5) / 4.6 + noise(x / 30, y / 12, 24) * 7)
        deep = .5 + (v - .40) * 2
        return ("4a9a5a" if v < .44 else "7ac05a"), deep + (.30 if wave > .90 else 0)
    if v < .50: return "c8d870" if v < .482 else "2c4038", .5
    tuft = noise(x / 7, y / 5, 25)
    return ("31564e" if v < .62 else "3d6a52"), .5 + (tuft - .5) * .5 + (.35 if hashed(x, y // 2, 26) > .985 else 0)


def pcb(x, y):
    v = noise(x / 110, y / 90, 31)
    cell = 46
    street = x % cell < 3 or y % cell < 3
    c = "1f4a56" if (x // cell + y // cell) % 2 else "235260"
    return ("2f6a72" if street else c), .5 + (v - .5) * .5 + (.10 if y % 4 == 0 else 0)


def dunes(x, y):
    warp = noise(x / 120, y / 60, 41) * 9 + noise(x / 40, y / 30, 42) * 2.2
    v = math.sin(y / 11 + warp)
    c = "c98a56" if v < .2 else "d89a5e"
    if noise(x / 90, y / 46, 44) > .72: c = "b8744e"
    return c, .5 + v * .24 + (hashed(x, y, 43) - .5) * .16


def marble(x, y):
    row = y // 40
    a, b = (x + row % 2 * 28) % 56, y % 40
    k = hashed((x + row % 2 * 28) // 56, row, 51)
    c = ["3a2f5e", "342a54", "41356a"][int(k * 3)]
    edge = .24 if b < 2 or a < 2 else (-.4 if b > 37 or a > 53 else 0)
    crack = abs(noise(x / 26, y / 26, 53) - .5) < .012 and k > .55
    return c, .5 + edge + (noise(x / 9, y / 9, 52) - .5) * .2 - (.45 if crack else 0)


# ---------------------------------------------------------------- yol: s boydan, n enden (-17..17)

def plates(s, n, x, y):
    i, u = int(s // 30), s % 30
    c = ["7a8096", "8a7466", "6a7088", "96684a"][int(hashed(i, 3, 61) * 4)]
    d = .62 + (hashed(x, y, 62) - .5) * .12
    if u < 1.6: d = .95
    elif u > 28.4: return "2a2434", .3
    elif abs(n) > 14.6: d = .84 if n < 0 else .15
    elif (u - 4) ** 2 + (abs(n) - 11.5) ** 2 < 3 or (u - 26) ** 2 + (abs(n) - 11.5) ** 2 < 3: d = .92
    elif int((s + n) // 4 + (s - n) // 4) % 2 and int(s // 2) % 3 == 0: d = .82
    if noise(x / 13, y / 11, 63) > .66: c, d = "a05a34", d - .1
    return c, d


def planks(s, n, x, y):
    i, u = int(s // 11), s % 11
    end = 15.2 + (hashed(i, 1, 64) - .5) * 4
    if abs(n) > end: return None
    if 11.4 < abs(n) < 13.6: return "e8c070", .5 if int(s) % 6 < 3 else .9
    if u > 9.6: return "1c2c2c", .2
    c = ["b8683a", "c87a44", "a85a3a", "8a7a50"][int(hashed(i, 2, 65) * 4)]
    return c, (.92 if u < 1.5 else .58) + (noise(x / 14, y / 3, 66) - .5) * .4


def copper(s, n, x, y):
    if abs(n) > 14.4: return "ffe08a", .9 if n < 0 else .3
    if abs(n) > 12.2: return "7a4a2c", .5
    if abs(n) < 1 and s % 18 < 9: return "fff0b8", .8
    return "d88a4a", .60 + (noise(x / 18, y / 18, 67) - .5) * .3 + (.16 if int(n + 20) % 5 == 0 else 0)


def fins(s, n, x, y):
    u = s % 6
    if abs(n) > 14: return "6a7088", .85 if n < 0 else .2
    if noise(x / 20, y / 14, 68) > .73: return "d89a5e", .55 + hashed(x, y, 69) * .3
    return ("a8aec4", .92 if u < 1.4 else .62) if u < 3.8 else ("4a4a62", .3)


def glass(s, n, x, y):
    if abs(n) > 15: return "9af4ff", None
    if abs(n) > 13: return "2f8ab0", None
    u = s % 24
    if abs(n) < 12 and u < 1: return "3a5a9a", None
    if hashed(int(s // 4), int((n + 20) // 4), 70) > .93: return "5a86d8", None
    return "1a1638", .6 + (.2 if (x + y) % 23 < 3 else 0)


THEMES = {
    "hurdalik": dict(signs=["PROMPT YASAK", "6 PARMAK BERBER", "ELLEME", "SON: 5TL", "HURDACI GELDİ HANIM"], look=(), ground=dirt, road=plates, arrow="ffd870", portal="8dff8a", light="ffc880", dark="2a1838",
        big=[lambda: hand("8a90a6", True), car, lambda: heap(5, 62), lambda: heap(9, 48)],
        mid=[tires, lambda: monitor("dead"), fridge_pc, lambda: barrel("c0803a", "", "1"), lambda: heap(21, 32), lambda: monitor("404", "b8b2c2", "ff8a8a"),
             lambda: gear(19, "9a7a5a"), tire, lambda: capacitor(13, 30), lambda: heap(33, 28), lambda: gear(14, "7a86a0", 8), lambda: monitor("smile")], junk="8a6a5a"),
    "bataklik": dict(signs=["YÜZMEK YASAK", "ÇAMUR %100 AI", "BATAN GEMİ: V2", "KURBAĞA DEĞİL O"], look=("c8d8a0", "2a5a3a"), ground=swamp, road=planks, arrow="fff0a0", portal="d8ff7a", light="c8ff9a", dark="101a30",
        big=[shrimp_statue, dead_tree, dead_tree, lambda: heap(14, 44, ("3f8a5a", "5a6a7a", "8a5a3a", "4a7a6a"))],
        mid=[lambda: mushroom(0), lambda: reeds(1), lambda: barrel(), lambda: mushroom(1), lambda: reeds(2), lambda: capacitor(10, 24, "6a4a9a"), lambda: mushroom(2),
             lambda: reeds(3), lambda: barrel("b04ad0", "d88af0", "?"), lambda: monitor("eye", "8a9a7a"), lambda: reeds(4), tire, lambda: capacitor(13, 20, "2f7a6a")], junk="4a7a6a"),
    "sehir": dict(signs=["AI KAHVE", "EV YOK", "BOTLARA %50", "VAYB KREŞİ", "SLOP MARKET"], look=("241c38", "7af0ff", "6a4a3a", True), ground=pcb, road=copper, arrow="ffffff", portal="7af0ff", light="9af0ff", dark="0c1030",
        big=[lambda: tower_block(46, 92, "4a4a8a", "ffd870", 1, ("KIRALIK", "ff8ad0")), lambda: tower_block(38, 76, "3a6a8a", "ffb060", 2), lambda: tower_block(54, 66, "6a3f7a", "9affc8", 3, ("SLOP TV", "8dff8a")), lambda: tower_block(34, 104, "37508a", "ffd870", 4)],
        mid=[lambda: tower_block(30, 48, "5a5a9a", "ffd870", 5), lamp, lambda: heatsink(), lambda: capacitor(12, 34), lambda: tower_block(38, 36, "3f7a7a", "ffd870", 6), satellite, lambda: lamp("ff8ad0"),
             lambda: capacitor(9, 22, "a03a5a"), lambda: tower_block(30, 60, "7a4a6a", "9affc8", 7), lambda: heatsink("c8a070", 5), lambda: lamp("8dff8a")], junk="5a7a9a"),
    "col": dict(signs=["SERAP: VRAM", "STOK YOK", "SU YOK FAN VAR", "SON FAN 90 KM"], look=(), ground=dunes, road=fins, arrow="ff7a4a", portal="ffd870", light="ffe0a0", dark="4a1c3a",
        big=[mask_head, lambda: gpu(fans=3), windmill, lambda: hand("e0b48a"), lambda: gpu("7a3a4a", 2, True, "4090 TL")],
        mid=[lambda: cactus(0), skull, lambda: gpu("3a5a7a", 1, True, ""), lambda: cactus(1), lambda: heatsink("c0b0a8", 6), lambda: monitor("dead", "c8a888", "ffb060"), lambda: cactus(2), lambda: gpu("5a4a3a", 2, True, ""),
             lambda: capacitor(12, 24, "a84a3a"), lambda: skull(), lambda: cactus(3)], junk="a87a5a"),
    "tapinak": dict(signs=["VERİN BİZDE", "SUNUCU TOK", "ÇİZİM GİRİŞİ", "ONAY YOK"], look=("241c38", "ff7ac0", "6a4a3a", True), ground=marble, road=glass, arrow="ff7ac0", portal="ff5ac8", light="b89aff", dark="0a0620",
        big=[column, lambda: rack(1), lambda: rack(2, led="ff7ac0"), column, lambda: rack(3), lambda: rack(4, "5a3f70", "8dff8a")],
        mid=[lambda: picture(0), jar, lambda: crystal(), lambda: picture(1), lambda: crystal("ff7ac0", 1), lambda: picture(2), lambda: jar("ff8ad0"), lambda: crystal("b89aff", 2), lambda: lamp("b89aff"),
             lambda: jar("5fe0f0"), lambda: picture(0), lambda: lamp("ff7ac0")], junk="6a5a9a"),
}


# ---------------------------------------------------------------- birlestirme

def road_map(paths):
    """Piksel -> (yol boyu, yol eni, yon). Sonraki yol yalnizca acikca daha yakinsa yazar, ortak kisimda desen bozulmaz."""
    found = {}
    for path in paths:
        line, gone, last = [at(p) for p in smooth(path)], 0.0, None
        for a, b in zip(line, line[1:]):
            size = math.dist(a, b)
            if not size: continue
            turn = math.atan2(b[1] - a[1], b[0] - a[0])
            hx, hy = math.cos(turn), math.sin(turn)
            walk = [(a[0] + hx * i / 2, a[1] + hy * i / 2, hx, hy, gone + i / 2) for i in range(int(size * 2) + 1)]
            if last is not None:
                # Kose yelpazesi: iki parcanin arasinda disarida kalan ucgen dolar.
                gap = (turn - last + math.pi) % math.tau - math.pi
                walk += [(a[0], a[1], math.cos(last + gap * i / 14), math.sin(last + gap * i / 14), gone) for i in range(1, 14)]
            last = turn
            for px, py, hx, hy, s in walk:
                for j in range(-44, 45):
                    n = j / 2
                    spot = int(px - hy * n), int(py + hx * n)
                    if 0 <= spot[0] < W and 0 <= spot[1] < H and (spot not in found or abs(n) < abs(found[spot][1]) - .75):
                        found[spot] = (s, n, hx, hy)
            gone += size
    return found


def shade(c, d, x, y, strength=.20):
    if d is None: return rgb(c)
    d += (BAYER[y % 4][x % 4] / 15 - .5) * strength
    r = ramp(c)
    return r[1] if d < .22 else r[2] if d < .48 else r[3] if d < .82 else r[4] if d < 1.05 else r[5]


def socket(kind):
    c, up = KINDS[kind], 13 if kind == 3 else 6
    s = Lab(74, 84)
    y = 4 - up + 6
    s.box(-26, y - 18, 52, 40 + up, mix(c, INK, .45), 2, 3).cut()
    if kind == 3:
        for i in range(5): s.fr(-21 + i * 10, y + 24, 3, up - 5, mix(c, INK, .7))
        s.flat()
    s.box(-26, y - 22, 52, 43, c, 3, 3).grain(mix(c, "8a5a3a", .4), .2, 6, kind).cut()
    s.box(-19, y - 16, 38, 31, mix(c, INK, .72), 2, 2).cut()
    for i in range(6):
        for j in range(5): s.fr(-15 + i * 6, y - 12 + j * 6, 2, 2, "e8c878" if kind != 2 else "d8f0ff")
    s.flat()
    for x in (-24, 21): bolt(s, x, y - 20); bolt(s, x, y + 16)
    s.flat()
    if kind: s.glow(0, y, 36, c, .34)
    return s, y


def portal(c):
    s = Lab(86, 66)
    s.ball(0, 0, 38, 28, mix(c, INK, .55), 0, .5).cut().fe(0, 0, 32, 23, "160c24").flat()
    for i in range(150):
        a, k = i * .17, i / 150
        s.fe(math.cos(a) * 31 * k, math.sin(a) * 22 * k, 1 + 1.4 * k, 1 + k, mix(c, "160c24", .75 - .7 * k))
    return s.flat().glow(0, 0, 42, c, .5)


def nest(theme):
    """Disket'in oturdugu kaide."""
    s = Lab(150, 130)
    s.fe(0, 7, 60, 47, mix(theme["dark"], INK, .4)).fe(0, 0, 60, 47, mix(theme["junk"], INK, .25)).cut()
    s.fe(0, -1, 57, 44, mix(theme["junk"], "ffffff", .18)).fe(0, 0, 55, 42, mix(theme["junk"], theme["dark"], .35)).fe(0, 0, 45, 34, mix(theme["junk"], theme["dark"], .7))
    for i in range(28):
        a = math.tau * i / 28
        s.fr(math.cos(a) * 50 - 1, math.sin(a) * 38 - 1, 3, 2, theme["portal"] if i % 2 else "f7c331")
    return s.flat().glow(0, 0, 74, theme["light"], .3)

def draw(b):
    theme = THEMES[b["id"]]
    paths, cpu, spots, kinds = layout(b)
    rng = random.Random(b["id"])
    page = Image.new("RGB", (W, H))
    px = page.load()
    roads = road_map(paths)
    for y in range(H):
        for x in range(W):
            c, d = theme["ground"](x, y)
            px[x, y] = shade(c, d, x, y)
    pen = ImageDraw.Draw(page)
    if b["id"] == "sehir":
        for i in range(150):
            x, y = rng.randrange(W // 6) * 6, rng.randrange(H // 6) * 6
            c = rng.choice(["2f7a7a", "3a8a80", "2a6a78"])
            u, v = rng.choice([(1, 0), (-1, 0), (0, 1), (0, -1)])
            k, m = rng.randrange(4, 14) * 6, rng.randrange(1, 5) * 6
            line = [(x, y), (x + u * k, y + v * k), (x + u * (k + m) + abs(v) * m, y + v * (k + m) + abs(u) * m)]
            pen.line(line, fill=rgb(c), width=2)
            for q in (line[0], line[-1]): pen.ellipse([q[0] - 3, q[1] - 3, q[0] + 3, q[1] + 3], fill=rgb("e0b050"), outline=rgb("16323a"))
    if b["id"] == "tapinak":
        for r in (150, 210, 214, 300):
            x, y = at(cpu)
            pen.ellipse([x - r, y - r * .72, x + r, y + r * .72], outline=rgb("6a4fb0"), width=2)

    # Yol: once dusen golge, sonra murekkep kenar, sonra desen.
    def edge(q): return abs(q[1])
    for (x, y), q in roads.items():
        if edge(q) < 21 and (x + 3, y + 6) not in roads or edge(q) > 17:
            for i, j in ((2, 4), (3, 7)):
                if x + i < W and y + j < H and roads.get((x + i, y + j), (0, 99))[1] and abs(roads.get((x + i, y + j), (0, 99))[1]) > 18:
                    if (x + y + j) % 2 or j == 4: px[x + i, y + j] = mix(px[x + i, y + j], theme["dark"], .34)
    for (x, y), (s, n, hx, hy) in roads.items():
        if abs(n) > 18.6: continue
        if abs(n) > ROAD: px[x, y] = rgb(INK); continue
        side = n if (-hy + hx) >= 0 else -n   # isik sol ustten: ust kenar hep parlak
        got = theme["road"](s, side, x, y)
        if got: px[x, y] = shade(*got, x, y, .16)
        if abs(n) < 7.5 and s > 40 and 0 <= (s + abs(n)) % 75 < 3.6 and got:
            px[x, y] = mix(px[x, y], theme["arrow"], .72)

    items = []  # (taban y, resim, sol ust)
    solid = Image.new("L", (W, H), 0)
    mask = solid.load()
    for (x, y), q in roads.items():
        if abs(q[1]) <= 21: mask[x, y] = 1
    block = ImageDraw.Draw(solid)
    for spot in spots:
        x, y = at(spot)
        block.rectangle([x - 33, y - 32, x + 33, y + 36], fill=1)
    x, y = at(cpu)
    block.rectangle([x - 78, y - 66, x + 78, y + 64], fill=1)

    def paste(lab, x, y, ground=False):
        image = lab.finish(rim=not ground)
        if not ground:
            image = image.crop(image.getbbox())
            x, y = x - image.width / 2, y - image.height
        else:
            x, y = x - image.width / 2, y - image.height / 2
        items.append((-1 if ground else y + image.height, image, (int(x), int(y)), ground))

    for path in paths:
        a, c = at(path[0]), at(path[1])
        k = 34 / math.dist(a, c)
        paste(portal(theme["portal"]), a[0] + (c[0] - a[0]) * k, max(48, a[1] + (c[1] - a[1]) * k), True)
    paste(nest(theme), *at(cpu), ground=True)
    pads = []
    for spot, kind in zip(spots, kinds):
        lab, y = socket(kind)
        pads.append((lab.finish(), at(spot), y))

    # Bos yer arama: tam alan taramasi, tumlev gorselle hizli.
    def free(x0, y0, x1, y1):
        box = solid.crop((max(0, int(x0)), max(0, int(y0)), min(W, int(x1)), min(H, int(y1))))
        return box.width > 6 and box.height > 6 and box.getextrema()[1] == 0

    def scatter(makers, tries, gap, shrink=1.0, whole=False):
        for make in makers:
            lab = make()
            image = lab.finish()
            image = image.crop(image.getbbox())
            w, h = image.size
            for _ in range(tries):
                x, y = rng.uniform(-w * .2, W + w * .2), rng.uniform(h * .7 + 24, 500)
                if whole: x, y = rng.uniform(w / 2 + PAD + 4, W - w / 2 - PAD - 4), rng.uniform(h + 46, 486)
                if free(x - w / 2 - gap, y - h * shrink - gap, x + w / 2 + gap, y + gap + 2):
                    items.append((y, image, (int(x - w / 2), int(y - h)), False))
                    block.rectangle([x - w / 2, y - h * shrink, x + w / 2, y], fill=1)
                    break
    scatter(theme["big"], 900, 2, .9)
    scatter([lambda w=w: sign(w, *theme["look"]) for w in theme["signs"]], 900, 4, 1, True)
    scatter(theme["mid"] * 2, 260, 4)
    small = [lambda i=i: debris(i, theme["junk"]) for i in range(70)]
    scatter(small, 14, 3)

    def shadow(x, y, rx, ry):
        for v in range(int(y - ry), int(y + ry) + 1):
            for u in range(int(x - rx), int(x + rx) + 1):
                q = ((u - x) / rx) ** 2 + ((v - y) / ry) ** 2
                if 0 <= u < W and 0 <= v < H and q < 1 and (q < .6 or (u + v) % 2):
                    px[u, v] = mix(px[u, v], theme["dark"], .45)

    for _, image, spot, ground in sorted(items, key=lambda i: i[0]):
        if not ground:
            w, h = image.size
            shadow(spot[0] + w * .55, spot[1] + h - 2, w * .54, max(3, min(11, w * .16)))
        page.paste(image, spot, image)
    for image, (x, y), dy in pads:
        shadow(x + 3, y + 25, 32, 9)
        page.paste(image, (int(x - image.width / 2), int(y - image.height / 2)), image)

    # Isik: sol ustten sicak, kenarlar koyu; gecis dama desenli.
    light, dark = rgb(theme["light"]), rgb(theme["dark"])
    for y in range(H):
        for x in range(W):
            far = math.hypot((x - W * .46) / (W * .60), (y - H * .44) / (H * .66))
            step = (far - .62) * 1.15 + (BAYER[y % 4][x % 4] / 15 - .5) * .10
            if step > 0:
                px[x, y] = mix(px[x, y], dark, min(.62, math.ceil(step * 6) / 9))
            elif step < -.42:
                px[x, y] = mix(px[x, y], light, .06)
    os.makedirs(OUT, exist_ok=True)
    page.save(os.path.join(OUT, b["id"] + ".png"), optimize=True)


if __name__ == "__main__":
    # Her harita ayri islemde: hepsi en yavasi kadar surer.
    with multiprocessing.Pool(3) as pool:
        pool.map(draw, [b for b in BOARDS if len(sys.argv) < 2 or b["id"] in sys.argv[1:]])
