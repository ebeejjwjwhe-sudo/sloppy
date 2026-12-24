# "Buluta Cikan Kule"nin yandan gorunen bes gokyuzu ve on plan seridi:  python -X utf8 tools/build_sky.py [id...]
# Cikti: assets/sprites/kule/sky_<id>.png (990x1380) ve near_<id>.png (990x1650, saydam). Resim = mantik olcusu x 1.5, her yanda 15 px tasma.
# Oyun once EN ALT 540 pikseli gosterir, her dalgada 90 px yukari kayar. Orta sutun (x 360..630) kulenindir: oraya belirgin esya koyma.
import math
import multiprocessing
import os
import random
import sys

from PIL import Image, ImageChops, ImageDraw
from pixel_lab import BAYER, INK, Lab, bolt, dead, eye, hashed, maw, mix, noise, ramp, rgb
from pixel_scene import Scene, big_text, done, field, puff, steps, tint, trim, turn

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "kule")
W, H, NEAR = 990, 1380, 1650


# ---------------------------------------------------------------- 1. hurdalik esyalari

def washer(kind=0, c="cfc6b6", seed=0):
    """Camasir makinesi: ucurumun tuglasi."""
    s = Lab(112, 112)
    s.box(-40, -44, 80, 90, c, 3, 3).grain("9a5a34", .24, 8, seed).dither(.16).cut()
    s.box(-36, -40, 72, 16, mix(c, INK, .14), 2).cut()
    s.ball(24, -32, 6, 6, "8a8698", 0, .4).cut().fl(24, -32, 27, -36, INK).fr(-31, -36, 22, 7, "2c2838").fr(-29, -34, 8, 2, "7ad08a" if seed % 3 == 0 else "6a5a5a")
    for i in range(3): s.fr(-4 + i * 6, -34, 4, 4, ["c8503a", "c9993f", "6a7a9a"][i])
    s.flat()
    s.ball(0, 10, 28, 28, mix(c, "6a6478", .55), 0, .3).cut()
    if kind == 1:
        s.ball(0, 10, 22, 22, "1a1420", 0, .9).cut()
        for x in (-8, 8): s.fe(x, 7, 5, 6, "f0dc90").fe(x + 1, 8, 2, 3, INK)
        s.flat()
    elif kind == 2:
        s.ball(0, 10, 22, 22, "241c2c", 0, .8).cut()
        s.tube([(-6, 14), (0, 24), (-4, 38), (3, 50)], "b8485a", 8, 6).cut(); s.tube([(8, 12), (14, 26), (12, 40)], "d8b860", 5, 4).cut()
        for i in range(3): s.fr(9, 24 + i * 6, 9, 2, "8a5a3a")
        s.flat()
    elif kind == 3:
        s.ball(0, 10, 22, 22, "2f5a68", 0, .6).cut().ball(-3, 17, 17, 12, "4a8a90", 0, .8).ball(6, 14, 6, 5, "d8d0c0").ball(-9, 18, 7, 4, "c05a5a").flat()
        s.fl(-13, 2, -4, -6, "a8d8d8", 3).fl(-15, 9, -13, 5, "a8d8d8", 2).flat()
    else:
        s.ball(0, 10, 22, 22, "26303c", 0, .7).cut().fl(-13, 4, -3, -6, "7a94a0", 3).fl(-10, 9, -7, 6, "7a94a0", 2).flat()
    if kind == 2: s.ball(42, 12, 7, 27, mix(c, "6a6478", .3), 0, .3).cut().ball(42, 12, 3, 20, "3a4a58", 0, .5).flat()
    for x in (-34, 28): s.box(x, 45, 8, 5, "3a3444", 1).cut()
    for i in range(4): s.fr(-36 + (seed * 13 + i * 21) % 68, 38 + i % 2 * 3, 2, 5, "8a4a2a")
    return s.flat()


def crushed(c="a8483a", seed=0):
    """Presten cikmis araba: pide gibi."""
    rng = random.Random(seed)
    s = Lab(196, 68)
    top = [(-86 + i * 19, -12 - (9 if 2 < i < 7 else 0) + rng.uniform(-4, 4)) for i in range(10)]
    low = [(88 - i * 19, 17 + rng.uniform(-3, 4)) for i in range(10)]
    s.poly(top + low, c, 3).grain("7a4630", .36, 9, seed).dither(.2).cut()
    a = [(-34, -9), (-24, -19), (-4, -18), (-6, -8)]; b = [(0, -8), (3, -18), (28, -18), (40, -8)]
    for q in (a, b):
        s.poly([(x, y + rng.uniform(-1, 1)) for x, y in q], "27333f", 2).cut()
    s.fl(-24, -11, -16, -17, "8ab0b8", 2).fl(8, -16, 16, -10, "10181f").fl(10, -10, 20, -17, "10181f").flat()
    for i in range(5):
        x = -74 + i * 34 + rng.uniform(-6, 6)
        s.fl(x, -4 + rng.uniform(-3, 3), x + 20, 4 + rng.uniform(-5, 5), ramp(c)[1], 2).fl(x, -6, x + 18, 2, ramp(c)[4])
    s.flat()
    for x in (-54, 50):
        s.ball(x, 17, 15, 8, "3c3848", 0, .3).cut().ball(x, 17, 6, 3.4, "8a8698", 0, .4).cut()
    s.ball(-82, 2, 4, 5, "e8d898").cut().box(76, -2, 9, 6, "c0402f", 1).cut()
    if seed % 2 == 0: s.box(-16, 6, 32, 10, "ded4c0", 1).cut().text(1, 7, ["34 AI", "06 ??"][seed // 2 % 2], INK).flat()
    return s


def crt(face="off", c="b8ac90", seed=0):
    s = Lab(82, 74)
    s.box(-34, -30, 68, 56, c, 3, 3).grain("7a5a44", .22, 7, seed).dither(.16).cut()
    s.poly([(-27, -24), (18, -25), (20, 16), (-28, 17)], "2a2434", 2).cut()
    glass = {"off": "26303a", "snow": "7a8088", "bars": "3a3a4a", "blue": "2f4f9a"}.get(face, "18302c")
    s.ball(-4, -4, 24, 20, glass, 0, .75).fr(-24, -20, 40, 33, glass)
    s.flat()
    if face == "off": s.fl(-20, -6, -8, -18, "5f7480", 3).fl(-18, 0, -14, -4, "5f7480", 2).flat()
    elif face == "snow":
        for y in range(33):
            for x in range(40):
                k = hashed(x // 2, y, seed + 4)
                if k > .55: s.fr(-24 + x, -20 + y, 1, 1, "c8ccd0" if k > .8 else "4a5058")
        s.flat()
    elif face == "bars":
        for i, q in enumerate(("a8a8a0", "a8a050", "50a0a0", "509a58", "9a509a", "9a4848", "4a50a0")): s.fr(-24 + i * 6, -20, 6 if i < 6 else 4, 26, q).fr(-24 + i * 6, 6, 6 if i < 6 else 4, 7, ("26262e", "c0c0b8")[i == 2])
        s.flat()
    elif face == "blue": s.text(-3, -14, ":(", "c8d8f0").fr(-19, 0, 26, 2, "8aa0d8").fr(-19, 5, 18, 2, "8aa0d8").flat()
    elif face == "smile": s.fr(-14, -13, 5, 7, "7ad890").fr(3, -13, 5, 7, "7ad890").fl(-15, 0, -4, 6, "7ad890", 2).fl(-4, 6, 8, 0, "7ad890", 2).flat()
    elif face == "dead": dead(s, -12, -9, 4, "7ad890"); dead(s, 5, -9, 4, "7ad890"); s.fr(-10, 4, 13, 2, "7ad890").flat()
    elif face == "eye": eye(s, -4, -4, 12, (.5, .3), "c8483a", .2, "18302c"); s.flat()
    else: s.text(-3, -8, face, "7ad890").flat()
    for i in range(3): s.ball(27, -18 + i * 9, 3, 3, "5a5464", 0, .3).cut(False)
    for i in range(4): s.fr(23, 9 + i * 3, 8, 1, ramp(c)[1])
    s.fr(26, 21, 3, 2, "7ad890" if face != "off" else "6a3434").flat()
    if seed % 3 == 0: s.fl(-14, -31, -24, -44, "8a8698", 1).fl(-8, -31, 4, -46, "8a8698", 1).cut()
    return s


def fridge(c="b9c4b4", seed=0):
    s = Lab(82, 142)
    s.box(-29, -62, 58, 124, c, 3, 4).grain("8a5230", .28, 9, seed).dither(.18).cut()
    s.fr(-29, -22, 58, 2, ramp(c)[0]).flat().box(17, -48, 5, 18, "8a8698", 1).box(17, -12, 5, 30, "8a8698", 1).cut()
    s.box(-20, -50, 13, 10, "d8b850", 1).cut(False).ball(-4, -36, 4, 4, "c0503a", 0, .5).cut(False).text(-14, -48, "6", INK).flat()
    return s.fl(-22, 10, -4, 36, ramp(c)[1], 2).flat()


def tyre(r=22):
    s = Lab(r * 2 + 8, r * 2 + 8)
    s.ball(0, 0, r, r, "46425a", 0, .25).cut()
    for i in range(18): s.fr(math.cos(i * .349) * r * .88 - 1, math.sin(i * .349) * r * .88 - 1, 3, 3, "262234")
    return s.flat().ball(0, 0, r * .56, r * .56, "7c7888", 0, .4).grain("8a4a2a", .4, 5, r).cut().ball(0, 0, r * .3, r * .3, "2a2434", 0, .5).cut()


def tyre_pile(n=5):
    s = Lab(64, n * 13 + 28)
    for i in range(n): s.ball((i * 7 % 5) - 2, n * 6.5 - i * 13, 25, 10, "46425a", 0, .2).grain("6a5448", .25, 6, i).cut()
    return s


def gear(r=20, c="8a6a52", teeth=9):
    s = Lab(r * 2 + 16, r * 2 + 16)
    for i in range(teeth):
        a = math.tau * i / teeth
        s.rod(math.cos(a) * r * .8, math.sin(a) * r * .8, math.cos(a) * r, math.sin(a) * r, c, r * .17)
    s.ball(0, 0, r * .84, r * .84, c, 0, .6).grain("8a4a2a", .34, 6, r).cut()
    return s.ball(0, 0, r * .4, r * .4, mix(c, INK, .4), 0, .5).cut().fe(0, 0, r * .18, r * .18, INK).flat()


def scrap(kind, c, seed=0):
    """Yigin dolgusu: levha, boru, yay, klavye, el, lavabo..."""
    rng = random.Random(seed * 17 + kind)
    s = Lab(92, 76)
    if kind == 0: s.poly([(-34, -12), (22, -20), (34, 8), (-26, 18)], c, 2).grain("9a5230", .34, 7, seed).cut(); bolt(s, -26, -8); bolt(s, 18, -14); bolt(s, 22, 6); s.flat()
    elif kind == 1: s.rod(-34, 8, 32, -10, c, 6).cut().ball(33, -10, 4, 7, "241c2c", -.3, .8).cut()
    elif kind == 2:
        for i in range(8): s.rod(-20 + i * 6, -12, -17 + i * 6, 12, c, 2).cut()
    elif kind == 3:
        s.poly([(-32, -10), (28, -16), (33, 6), (-28, 14)], "a8a294", 2).cut()
        for j in range(3):
            for i in range(9): s.fr(-26 + i * 6 + j, -7 + j * 6 - i * .6, 4, 4, "d8d0c0" if hashed(i, j, seed) > .16 else "3a3444")
        s.flat()
    elif kind == 4: s.box(-24, -18, 48, 34, c, 3, 2).grain("8a4a2a", .3, 6, seed).cut().fr(-17, -11, 34, 5, "2a2434").fr(-17, -2, 34, 5, "2a2434").fr(12, 8, 4, 3, "c8503a").flat()
    elif kind == 5: s.ball(0, 0, 21, 17, c, .3, .5).grain("8a4a2a", .3, 6, seed).cut().ball(2, 0, 9, 7, "2a2434", .3, .6).cut()
    elif kind == 6: s.tube([(-30, 10), (-14, -14), (4, 12), (20, -12), (34, 4)], c, 3.4).cut()
    elif kind == 7:
        # Alti parmakli vitrin mankeni eli
        s.rod(-26, 14, -4, 4, "c8a088", 7, 6).cut()
        for i in range(6): s.rod(0, 0, 22 + (2 - abs(i - 2.4)) * 4, -17 + i * 6, "c8a088", 3, 2.4).cut()
        s.ball(0, 1, 10, 10, "c8a088").cut()
    elif kind == 8: s.poly([(-26, -14), (26, -14), (18, 14), (-18, 14)], "c8c4c0", 4).cut().ball(0, -13, 22, 5, "6a6878", 0, .7).cut().rod(14, -16, 14, -26, "9a96a8", 2.4).rod(14, -26, 4, -26, "9a96a8", 2.4).cut()
    else:
        s.box(-20, -26, 40, 52, "b0a894", 2, 1).grain("7a4a34", .25, 6, seed).cut()
        for i in range(3): s.fr(-15, -20 + i * 9, 30, 6, "2a2434").fr(-12, -18 + i * 9, 14, 1, "6a6478")
        s.fr(9, 14, 4, 4, "7ad08a" if rng.random() < .5 else "c8503a").flat()
    return s


SCRAP = ["8a5a42", "5f6880", "9a6a44", "4c5670", "a8854a", "6a4a5a", "4f6a66"]


def crane(c="b98a3a", flip=False):
    """Kafes kule vinc; kolun ucundan sarkan ne varsa sen asarsin."""
    s = Lab(380, 660)
    d = mix(c, INK, .42)
    for y in range(-250, 320, 34):
        s.fl(72, y, 108, y + 34, d, 3).fl(108, y, 72, y + 34, d, 3).fl(72, y, 108, y, d, 2)
    s.cut()
    s.box(68, -262, 6, 590, c, 2, 0).box(106, -262, 6, 590, c, 2, 0).grain("8a4a2a", .3, 9, 2).cut()
    for i in range(9):
        x = -170 + i * 28
        s.fl(x, -262, x + 14, -288, d, 3).fl(x + 14, -288, x + 28, -262, d, 3)
    s.cut()
    s.box(-176, -264, 350, 7, c, 2, 0).box(-164, -292, 240, 5, c, 2, 0).grain("8a4a2a", .3, 9, 3).cut()
    s.poly([(82, -318), (98, -318), (108, -262), (72, -262)], c, 2).cut().rod(90, -314, -150, -290, "3a3444", 1).rod(90, -314, 170, -262, "3a3444", 1).cut()
    s.box(120, -256, 48, 42, "6a6478", 3).cut().text(145, -240, "1T?", "c8b890").flat()
    s.box(52, -250, 44, 44, c, 3, 3).cut().box(56, -246, 26, 22, "3a5a68", 2).cut().fl(60, -230, 70, -244, "a8c8c8", 2).flat()
    return s


def junk_mountain(sc, pts, seed, haze, light, size=1.0, step=26, junk=None, c="3a2836"):
    """pts: tepe profili [(x, y)...]. Icini hurda parcalariyla arkadan one doldurur."""
    rng = random.Random(seed)
    sc.shape([(pts[0][0], H)] + pts + [(pts[-1][0], H)], c, haze)
    kit = junk or [done(scrap(k % 10, SCRAP[(k * 3 + seed) % 7], k + seed)) for k in range(18)] + [done(gear(r, "7a6458")) for r in (13, 19)] + [done(tyre(18))]
    spots = []
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        for x in range(int(ax), int(bx), step):
            top = ay + (by - ay) * (x - ax) / (bx - ax)
            y = top + 14
            while y < min(H + 40, top + 620):
                spots.append((y + rng.uniform(-9, 9), x + rng.uniform(-13, 13)))
                y += step * rng.uniform(.8, 1.15)
    for y, x in sorted(spots):
        im = turn(rng.choice(kit), rng.choice((0, 0, 0, 90, -18, 18, -34, 30)))
        if size != 1: im = im.resize((max(4, int(im.width * size)), max(4, int(im.height * size))), Image.NEAREST)
        sc.put(im, x, y, haze, .34, False, light)


def slipper():
    """Telde asili ev terligi, yandan. Bittekin'inki."""
    s = Lab(104, 60)
    s.poly([(-44, 7), (-38, 14), (40, 14), (45, 8), (43, 3), (0, 6)], "3f6fc0", 3).cut().fr(-38, 11, 77, 2, "dfe4f0").flat()
    s.poly([(-2, 5), (43, 3), (41, -1), (8, 0)], "8fb0e0", 1).cut()
    s.poly([(-44, 7), (-45, -1), (-38, -11), (-22, -18), (-4, -19), (6, -14), (10, 5)], "3f6fc0", 5).cut()
    s.poly([(-26, 7), (-22, -17), (-8, -19), (-9, 6)], "e0b040", 3).cut()
    s.ball(5, -5, 5, 10, "1a1428", -.15, .8).cut().ball(-16, -7, 5, 5, "c8483a").cut()
    return s


def crow(c="2a2030"):
    s = Lab(30, 26)
    s.ball(0, 0, 7, 5, c).poly([(-5, -1), (-13, 3), (-5, 3)], c, 1).ball(6, -5, 4, 3.6, c).cut().poly([(9, -6), (14, -4), (9, -3)], "b98a3a", 1).cut()
    return s.fr(6, -7, 2, 2, "e8dcc0").fr(-1, 5, 1, 4, "8a6a4a").fr(2, 5, 1, 4, "8a6a4a").flat()


def neon_board(word, wide, k, c="5a3030", face="e8c878", side="7a2a2a", legs=0, bulbs=True, shine="fff0c0", off=None):
    """Buyuk tabela; ampullerin bir kismi yanmaz."""
    s = Lab(wide + 30, 26 + k * 12 + legs + 20)
    y = -(legs + 10) / 2
    tall = k * 11
    if legs:
        for x in (-wide * .34, wide * .34):
            s.box(x - 4, y + tall / 2 - 4, 8, legs + 10, "5a4a4a", 2, 0).cut()
        s.fl(-wide * .34, y + tall / 2, wide * .34, y + tall / 2 + legs, "3a2c34", 3).fl(wide * .34, y + tall / 2, -wide * .34, y + tall / 2 + legs, "3a2c34", 3).cut()
    s.box(-wide / 2, y - tall / 2, wide, tall, c, 3, 3).grain("2f2028", .3, 9, len(word)).dither(.2).cut()
    big_text(s, 0, y - k * 3.5 - (k if any(ch in "ŞÇ" for ch in word) else 0), word, k, face, side, shine).flat()
    if bulbs:
        for i in range(int(wide / 13)):
            for v in (y - tall / 2 + 3, y + tall / 2 - 6):
                on = hashed(i, int(v), len(word)) > .38
                s.fr(-wide / 2 + 7 + i * 13, v, 3, 3, "ffe6a0" if on else "4a3038")
        s.flat()
    return s


def hurdalik():
    sc = Scene(W, H, 11)
    sc.sky([(0, "2c4238"), (110, "424a3c"), (240, "5e4840"), (400, "86503c"), (560, "985c3c"), (720, "8a4e40"), (880, "704048"), (1040, "523248"), (1240, "36243a"), (1380, "281c30")], 60, 26)
    # Safak: gunes sol yigin arkasindan cikar
    sc.glow(262, 880, 330, "e08a4a", .55, .8)
    sc.disc(262, 880, 62, "e8b068", "c8604a", .12)
    sc.air = sc.im.copy()
    for y, h in ((842, 5), (868, 7), (896, 10), (922, 14)): sc.band("7a4650", y, y + h * 3, 1.3, y, 26, 7, 2, .2)
    # Duman bulutlari: yukarida turuncu, asagida mor
    for i, (y, c, k) in enumerate(((150, "5a5248", .45), (300, "8a5a44", .35), (455, "b8744a", .3), (640, "a05c48", .35))):
        sc.band(c, y, y + 190, .9, 20 + i, 74, 3.4, 5, .42, .55)
    for i, (x, y, w, c) in enumerate(((-30, 330, 300, "a0603f"), (720, 250, 330, "7a5044"), (740, 560, 300, "b06a48"), (-60, 640, 260, "9a5a4c"))):
        sc.bank([(x, y + 26), (x + w * .3, y), (x + w * .7, y + 8), (x + w, y + 34)], c, 30, i, 3, .34, tones=(1, 2, 3))
    sc.air = Image.blend(sc.air, sc.im, .5)

    # Uzak: bacalar, vincler, tepeler
    for x, top, w in ((150, 760, 22), (196, 830, 16), (700, 730, 20), (742, 800, 16), (912, 700, 26)):
        c = done(Lab(w + 16, 440).box(-w / 2, -210, w, 420, "6a4a50", 3, 0).cut().fr(-w / 2, -198, w, 7, "a05048").fr(-w / 2, -182, w, 7, "a05048").flat(), False)
        sc.smoke(x, top, 430, "8a5a50", 9, 34, .32 if x < 500 else -.18, .5, x)
        sc.put(c, x, top + 420, .62)
    sc.ridge(1065, 120, 74, "5a3c4c", 4, .62, bend=70, jag=5)
    far = tint(done(crane("a07840"), False), "b08080", .6).resize((190, 330), Image.NEAREST)
    sc.put(far.transpose(Image.FLIP_LEFT_RIGHT), 330, 1120, .70); sc.put(far, 640, 1150, .76)
    sc.band("8a5450", 930, 1110, .8, 5, 60, 5, 5, .3)
    light = ("d8a088", .55)
    junk_mountain(sc, [(-10, 1010), (90, 960), (210, 1030), (330, 1130), (420, 1190)], 3, .46, light, 1, 30)
    junk_mountain(sc, [(590, 1190), (670, 1110), (790, 1010), (900, 950), (1000, 960)], 4, .46, light, 1, 30)
    sc.band("7a4a50", 1010, 1200, .75, 6, 60, 5, 5, .32, .3)

    # Elektrik direkleri ve teller
    def pylon(tall=420):
        s = Lab(170, tall + 10); c = "4a3440"
        for k in range(9):
            y0, y1 = -tall / 2 + 60 + k * (tall - 70) / 9, -tall / 2 + 60 + (k + 1) * (tall - 70) / 9
            a, b = 6 + k * 3.6, 6 + (k + 1) * 3.6
            s.fl(-a, y0, b, y1, c, 2).fl(a, y0, -b, y1, c, 2).fl(-a, y0, -b, y1, c, 3).fl(a, y0, b, y1, c, 3).fl(-a, y0, a, y0, c, 2)
        s.fl(-6, -tall / 2 + 60, 0, -tall / 2 + 4, c, 3).fl(6, -tall / 2 + 60, 0, -tall / 2 + 4, c, 3)
        for y, w in ((-tall / 2 + 34, 60), (-tall / 2 + 68, 76)):
            s.fl(-w, y, w, y, c, 3).fl(-w, y, 0, y - 13, c, 2).fl(w, y, 0, y - 13, c, 2)
            for x in (-w, w): s.fr(x - 1, y, 4, 11, "8a7a78")
        s.flat()
        return done(s, False)
    pole = pylon()
    sc.put(pole, 118, 790, .30); sc.put(pole, 902, 740, .34)
    lines = []
    for (ax, ay), (bx, by), sag in (((58, 415), (842, 365), 74), ((178, 415), (962, 365), 82), ((42, 449), (826, 399), 90), ((194, 449), (978, 399), 96)):
        lines.append(sc.wire((ax, ay), (bx, by), sag, "3a2834", 2, .30))
    for (ax, ay), (bx, by) in (((-20, 400), (58, 415)), ((-20, 430), (42, 449)), ((962, 365), (1010, 380)), ((978, 399), (1010, 412))): sc.wire((ax, ay), (bx, by), 6, "3a2834", 2, .3)
    birds = [done(crow()), done(crow()).transpose(Image.FLIP_LEFT_RIGHT)]
    for line, t, k in ((0, .16, 0), (0, .21, 1), (0, .25, 0), (3, .88, 1), (3, .92, 0), (1, .08, 1)):
        x, y = lines[line](t); sc.put(birds[k], x, y + 3, .16)
    x, y = lines[2](.84)
    ImageDraw.Draw(sc.im).line([(x - 3, y), (x + 2, y + 34), (x + 7, y)], fill=rgb("8a6a30"), width=2)
    sc.put(turn(done(slipper()), 32), x - 8, y + 92, .06)

    # Yakin sol: ezilmis arabalardan egik kule, onunde camasir makinesi ucurumu
    paint = ["a8483a", "5a7a8a", "b0883a", "6a8a5a", "8a5a80", "c0a890", "a05a34", "4a6a90"]
    cars = [done(crushed(paint[i % 8], i)) for i in range(8)]
    warm = ("e0a890", .45)
    for i in range(11):
        y = 1130 - i * 44
        sc.put(cars[(i * 3) % 8] if (i * 3) % 8 % 2 == 0 else cars[(i * 3) % 8].transpose(Image.FLIP_LEFT_RIGHT), 92 + math.sin(i * 1.7) * 13 + i * 2.2, y, .16 + i * .006, .4, light=warm)
    sc.put(done(tyre(20)), 128, 652, .2, .3, light=warm)
    boxes = [done(washer(k, c, i)) for i, (k, c) in enumerate(((0, "c9bfae"), (3, "b2bcba"), (1, "c8b890"), (2, "bcb4b8"), (0, "a8b0a0"), (3, "c8b0a0"), (0, "b8a890")))]
    rows = [(1010, (30, 122)), (1098, (-6, 88, 184)), (1186, (32, 126, 222)), (1274, (-8, 84, 180, 276)), (1362, (40, 134, 230, 326))]
    k = 0
    for y, line in rows:
        for x in line:
            sc.put(turn(boxes[k * 5 % 7], (0, -4, 0, 5, 3, 0, -6)[k % 7]), x + math.sin(k * 2.1) * 5, y + math.sin(k) * 4, .06, .45, light=warm)
            k += 1
    sc.put(done(tyre_pile(4)), 258, 1192, .06, .4, light=warm)

    # Yakin sag: olu CRT duvari, ustunde HURDACI, arkasinda vinc
    hoist = done(crane("b0803a"), False)
    sc.put(hoist, 836, 1190, .24, light=("d0a090", .4))
    for x, tall in ((672, 150),):
        ImageDraw.Draw(sc.im).line([(x, 574), (x, 574 + tall)], fill=rgb("4a3440"), width=2)
        sc.put(done(Lab(70, 34).box(-28, -11, 56, 20, "8a4438", 3, 4).cut().fr(-24, -5, 48, 3, "c8a050").flat()), x, 574 + tall + 18, .2)
        sc.put(turn(cars[4], 7), x, 574 + tall + 74, .2)
    faces = ["off", "snow", "off", "dead", "bars", "off", "404", "off", "smile", "off", "blue", "off", "snow", "eye", "off", "off", "NAN", "off"]
    tubes = [done(crt(f, ["b0a488", "8f8a98", "a8907a", "7f8a80"][i % 4], i)) for i, f in enumerate(faces)]
    k = 0
    for y, line in ((1036, (760, 834, 908, 980)), (1100, (722, 798, 872, 946)), (1164, (690, 764, 838, 912, 986)), (1228, (664, 740, 814, 890, 962)), (1292, (640, 716, 790, 866, 940)), (1356, (612, 690, 766, 842, 916, 990))):
        for x in line:
            sc.put(tubes[k * 7 % 18], x + math.sin(k * 1.9) * 4, y + math.sin(k * 2.7) * 3, .07, .45, light=("d8b0b0", .4))
            k += 1
    for x, y, c in ((740, 1010, "8ad0a0"), (872, 1075, "a0b8d8"), (912, 1140, "8ad0a0"), (740, 1205, "a0b0c8")): sc.glow(x, y, 60, c, .22)
    sign = done(neon_board("HURDACI", 276, 6, "4a2c34", "e8b45a", "7a3028", 44))
    sc.put(sign, 838, 975, .04, .4)
    sc.glow(838, 905, 190, "e8a050", .26, .5)
    sc.put(done(fridge("a8b4a8", 4)), 640, 1330, .08, .4, light=warm)

    # On zemin: karanlik hurda, asansorun arkasinda kalir
    junk_mountain(sc, [(-10, 1290), (160, 1270), (360, 1262), (500, 1276), (650, 1262), (840, 1280), (1000, 1290)], 9, .0, ("8a6070", .8), 1, 34, c="2a1c2a")
    sc.band("4a3040", 1200, 1330, .7, 9, 40, 5, 4, .35)
    # Tepe: bir sonraki diyarin alti gorunur; yesil lehim damlar
    drips(sc, "2a3630", "8fd860", 70, 5)
    sc.settle("2c1c2e", .19, .10).calm("3a2838", .34).edge("241826", .42)
    for x, y, r, c, a in ((838, 905, 170, "ffb050", .34), (150, 560, 330, "f08a3a", .30), (850, 480, 330, "f08a3a", .26), (908, 250, 60, "8fd860", .4), (70, 215, 60, "8fd860", .4)): sc.glow(x, y, r, c, a, .6)
    sc.accents = ("8fe060", "ffd890", "e8503a", "8ad0a0", "3f6fc0", "7aa0dc", "e0b040")
    return sc


def drips(sc, mud, glow, deep, seed):
    """Bir ust diyarin camurlu alti: kokler, kirik borular, yandan sizan lehim. Orta sutun bos kalir."""
    rng = random.Random(seed)
    def low(x): return deep * (.10 + 1.0 * min(1, abs(x - W / 2) / 430) ** 1.7) * (1 + .22 * math.sin(x * .05) + .12 * math.sin(x * .13 + 2))
    pts = [(x, low(x)) for x in range(0, W + 1, 6)]
    sc.shape([(0, 0)] + [(x, y + 7) for x, y in pts] + [(W, 0)], mix(mud, INK, .4), .1)
    sc.shape([(0, 0)] + pts + [(W, 0)], mud, .1, (field(W, H, 26, seed), mix(mud, INK, .5), .5, 3))
    pen = ImageDraw.Draw(sc.im)
    for i in range(54):
        x = rng.randrange(W)
        side = min(1, abs(x - W / 2) / 430)
        if side < .5: continue
        y, tall = low(x) - 8, rng.uniform(12, 74) * side
        c, lean = mix(mud, rng.choice(("7a6a50", "120e18", "5a7a50")), rng.uniform(.2, .6)), rng.uniform(-12, 12)
        for j in range(5): pen.line([(x + lean * (j / 5) ** 2 + math.sin(j * 1.7 + i) * 3, y + tall * j / 5), (x + lean * ((j + 1) / 5) ** 2 + math.sin(j * 1.7 + 1.7 + i) * 3, y + tall * (j + 1) / 5)], fill=c, width=max(1, 5 - j))
    for i, (x, tall) in enumerate(((70, 120), (232, 66), (760, 60), (908, 132))):
        y = int(low(x)) - 34
        s = Lab(74, 90)
        s.rod(0, -34, 0, 24, ["6a5a5a", "7a5a48"][i % 2], 15).grain("9a5230", .35, 7, i).cut().box(-20, 12, 40, 13, "5a5464", 3, 2).cut().ball(0, 27, 14, 4, "17201c", 0, .8).cut()
        # Akan lehim: ustu genis, altta damla
        t = Lab(40, tall + 60)
        t.poly([(-9, -tall / 2 - 14), (9, -tall / 2 - 14), (5, -tall * .1), (3, tall / 2), (-3, tall / 2), (-5, -tall * .16)], glow, 2).ball(0, tall / 2 + 3, 6, 8, glow).cut().fr(-3, -tall / 2 - 6, 2, tall * .6, mix(glow, "ffffff", .7)).fr(-2, tall / 2, 2, 4, "ffffff").flat()
        sc.put(done(t), x, y + 72 + tall, 0)
        sc.put(done(s), x, y + 66, .06, light=("a8c090", .5))
        sc.glow(x, y + 66 + tall, 70, glow, .5); sc.glow(x, y + 80, 46, glow, .3)
        for k in range(3): sc.put(done(Lab(12, 14).ball(0, 0, 2.6 - k * .5, 3.8 - k * .8, glow).cut()), x + (k - 1) * 2, y + 112 + tall + k * 24 + i * 5, .1)


# ---------------------------------------------------------------- 2. bataklik esyalari

def iron(c="3f6fb0", tall=330, bend=1, face=False, hot="ffb050"):
    """Camura saplanmis dev havya: bu bataklikta agac niyetine. Lehim teli dal, damlasi yaprak."""
    s = Lab(300, tall + 60)
    g = tall / 2
    s.tube([(-18, -g * .12), (-52, -g * .34), (-60, -g * .62), (-88, -g * .70)], "8a94a0", 5, 2.4).cut()
    s.tube([(8, -g * .2), (44, -g * .30), (62, -g * .16), (88, -g * .24)], "8a94a0", 4, 2).cut()
    for x, y in ((-88, -g * .70), (-60, -g * .56), (88, -g * .24), (56, -g * .20)):
        s.rod(x, y, x, y + 12, "a8d870", 1.6).ball(x, y + 15, 4, 6, "a8d870").cut()
    pts = [(0, g * .2), (0, -g * .28), (10 * bend, -g * .52), (34 * bend, -g * .74), (64 * bend, -g * .84)]
    s.tube(pts, "78808e", 11, 8).grain("8a4a2a", .34, 7, tall).cut()
    s.tube([(64 * bend, -g * .84), (84 * bend, -g * .88), (104 * bend, -g * .84)], hot, 7, 2).cut()
    s.box(-20, g * .10, 40, 14, "a0a4b0", 3, 3).cut()
    s.poly([(-16, g * .18), (16, g * .18), (22, g * .42), (17, g * .7), (22, g + 14), (-22, g + 14), (-17, g * .7), (-22, g * .42)], c, 7).grain("4a5a4a", .22, 9, tall).dither().cut()
    for i in range(5): s.fr(-17, g * .46 + i * 11, 34, 3, ramp(c)[1])
    s.flat()
    if face:
        eye(s, -8, g * .3, 7, (.3, .3), "c8a030", .45, c); eye(s, 9, g * .3, 6, (.3, .3), "c8a030", .5, c); s.flat().fr(-6, g * .42, 14, 2, INK).flat()
    return s.glow(100 * bend, -g * .85, 30, hot, .5)


def cap_shroom(r=20, tall=40, c="4a5a9a", stripe="b8c4cc", eyes=False):
    """Kapasitor mantari: govde aluminyum kutu, sapka sisik havalandirma."""
    s = Lab(r * 3 + 18, tall + r * 2 + 26)
    y = tall / 2 + 4
    s.rod(-r * .3, y + 2, -r * .4, y + 12, "a8acb8", 1.6).rod(r * .3, y + 2, r * .4, y + 9, "a8acb8", 1.6).cut()
    s.box(-r * .62, y - tall, r * 1.24, tall, "a8a890", 2, 0).ball(0, y, r * .62, r * .22, "a8a890").grain("6a8a5a", .3, 6, r).cut()
    s.fr(r * .14, y - tall, r * .3, tall, "4a5058").flat()
    for i in range(int(tall / 9)): s.fr(r * .2, y - tall + 8 + i * 9, max(2, r * .16), 2, stripe)
    s.flat()
    s.ball(0, y - tall, r * 1.32, r * .78, c).cut()
    s.ball(0, y - tall + r * .42, r * 1.28, r * .30, mix(c, "f0e0c0", .45), 0, .6).cut()
    for a, b, k in ((-.7, -.28, .2), (.1, -.5, .26), (.72, -.2, .17), (-.2, -.08, .13)): s.fe(a * r, y - tall + b * r, k * r, k * r * .7, mix(c, "f8f0d0", .7))
    s.fl(-r * .5, y - tall - r * .56, r * .4, y - tall - r * .58, ramp(c)[1]).fl(-r * .06, y - tall - r * .74, -r * .06, y - tall - r * .34, ramp(c)[1]).flat()
    if eyes:
        # Uyuyan mantar: gozu kapali, yoksa dusman sanilir
        for u in (-.32, .26): s.fl((u - .16) * r, y - tall * .46, (u + .16) * r, y - tall * .46, INK, 2).fr((u - .1) * r, y - tall * .46 + 2, 2, 2, INK).fr((u + .1) * r, y - tall * .46 + 2, 2, 2, INK)
        s.fe(-r * .04, y - tall * .26, 3, 2, INK).flat()
    return s


def elbow(wide=150, flip=False, drip="9fe060"):
    """Kenardan cikan pasli boru, vanasi var, ucu damlatir."""
    s = Lab(wide * 2 + 20, 130)
    s.tube([(-wide, -20), (-24, -20), (-6, -14), (0, 2), (0, 14)], "7a5a4a", 15).grain("a8562e", .4, 8, wide).dither().cut()
    for x in (-wide * .72, -wide * .30): s.box(x - 7, -39, 14, 38, "68687a", 3, 3).cut()
    s.box(-19, 10, 38, 12, "68687a", 3, 3).cut().ball(0, 24, 13, 4, "141e18", 0, .8).cut()
    s.rod(-wide * .5, -36, -wide * .5, -52, "68687a", 3).cut()
    for i in range(6): s.rod(-wide * .5, -54, -wide * .5 + math.cos(i * 1.047) * 15, -54 + math.sin(i * 1.047) * 5, "a83a34", 2)
    s.cut().ball(-wide * .5, -54, 3, 3, "d8b050").cut()
    s.poly([(-6, 24), (6, 24), (3, 44), (-3, 44)], drip, 2).ball(0, 47, 5, 7, drip).cut()
    im = done(s)
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def post_sign(rows, c="b8a884", ink="6a2a34", tall=46):
    wide = max(len(r) for r in rows) * 6 + 16
    s = Lab(wide + 20, tall * 2 + len(rows) * 14 + 20)
    y = -tall / 2 - len(rows) * 6
    s.box(-3, y, 7, tall + 30, "5a4a40", 2, 0).cut()
    s.poly([(-wide / 2, y - 1), (wide / 2, y - 5), (wide / 2 + 2, y + len(rows) * 12 + 2), (-wide / 2 + 1, y + len(rows) * 12 + 6)], c, 2).grain("5a6a4a", .10, 6, wide).cut()
    for i, row in enumerate(rows): s.text(1, round(y + 4 + i * 12), row, ink)
    return s.flat()


def shrimp_god():
    """Sisin icindeki karides aniti: isik saciyor, begeni topluyor."""
    c = "b8705a"
    s = Lab(330, 400)
    for i in range(16):
        a = math.tau * i / 16
        k = 104 if i % 2 else 126
        s.poly([(math.cos(a - .05) * 78, -92 + math.sin(a - .05) * 78), (math.cos(a) * k, -92 + math.sin(a) * k), (math.cos(a + .05) * 78, -92 + math.sin(a + .05) * 78)], "c8a85a", 2)
    s.cut().ball(0, -92, 72, 72, "a88a4a", 0, .8).cut().ball(0, -92, 63, 63, "3a4a44", 0, .9).cut()
    for i in range(9): s.ball(math.cos(1.9 + i * .34) * 18 + 8, 40 + i * 13, 44 - i * 2.8, 17, c).grain("5a7a5a", .22, 8, i).dither().cut()
    s.poly([(-20, 142), (-66, 176), (-34, 180), (-26, 196), (6, 168)], c, 4).cut()
    for side in (-1, 1):
        s.tube([(side * 34, 14), (side * 78, 10), (side * 96, -34)], c, 11, 8).cut()
        s.poly([(side * 86, -34), (side * 82, -66), (side * 98, -44), (side * 116, -62), (side * 108, -30)], c, 4).cut()
        for i in range(3): s.tube([(side * 34, 52 + i * 16), (side * 58, 62 + i * 16), (side * 52, 78 + i * 16)], c, 3.4, 2).cut()
    s.poly([(-42, 2), (42, 2), (34, 74), (0, 88), (-34, 74)], "c8c0a8", 4).grain("5a7a5a", .22, 8, 3).cut().poly([(-42, 2), (-22, 0), (34, 66), (22, 80)], "8a3a4a", 3).cut()
    s.ball(0, -44, 46, 50, c).grain("5a7a5a", .2, 9, 5).dither().cut()
    s.poly([(-17, -86), (0, -150), (17, -86)], c, 4).cut()
    for side in (-1, 1): s.tube([(side * 14, -84), (side * 60, -128), (side * 104, -112), (side * 120, -70)], c, 3.4, 1.6).cut()
    eye(s, -17, -52, 12, (0, -.2), "d8c050", .3, c); eye(s, 17, -52, 12, (0, -.2), "d8c050", .3, c); s.flat()
    maw(s, 0, -22, 22, 6, 4, 4); s.flat()
    return s


def ledge(sc, side, reach, y, deep, seed, haze=.04, glow="a4e868", mud="3a4438", pool=(.2, .85)):
    """Camur raf: yandan uzanir, ustunde lehim golu durur, altindan kok sarkar. Rafin ucunun x'ini dondurur."""
    rng = random.Random(seed)
    def fx(u): return u if side < 0 else W - u
    under = []
    for i in range(int(reach / 14) + 1):
        u = reach - i * 14
        bulge = deep * (1 - (u / reach) ** 2.2) ** .6
        under.append((fx(u + rng.uniform(-5, 5)), y + 12 + bulge + rng.uniform(-7, 9)))
    top = [(fx(u), y + rng.uniform(-3, 2) + (5 if u > reach - 12 else 0)) for u in range(0, int(reach) + 1, 13)]
    shape = [(fx(-10), y)] + top + [(fx(reach + 4), y + 9)] + under + [(fx(-10), y + deep)]
    grain = field(W, H, 22, seed, 3, 1.6)
    # Kokler rafin arkasindan sarkar
    pen = ImageDraw.Draw(sc.im)
    for i in range(int(reach / 15)):
        u = rng.uniform(8, reach * .92)
        base = y + deep * (1 - (u / reach) ** 2.2) ** .6
        tall = rng.uniform(18, 66)
        c = mix(mix(mud, rng.choice(("a8764a", "20181c", "7a9a5a", "8a4a3a")), .4), sc.air.getpixel((int(max(0, min(W - 1, fx(u)))), int(min(H - 1, base)))), haze)
        sway = rng.uniform(-14, 14)
        for j in range(6): pen.line([(fx(u) + sway * (j / 6) ** 2, base - 6 + tall * j / 6), (fx(u) + sway * ((j + 1) / 6) ** 2, base - 6 + tall * (j + 1) / 6)], fill=c, width=max(2, 5 - j))
    sc.shape([(x, v + 5) for x, v in shape], mix(mud, INK, .62), haze)
    rough = grain.point([int(max(0, min(1, (v - 92) / 70)) * 255) for v in range(256)])
    sc.shape(shape, mix(mud, "8a9a68", .16), haze, (rough, mix(mud, INK, .5), .9, 4))
    # Camura gomulu cipler
    for i in range(int(reach / 60)):
        u = rng.uniform(20, reach * .72)
        chip = Lab(46, 34).box(-14, -9, 28, 17, "2c3040", 2).cut().fr(-10, -5, 9, 2, "6a7480")
        for k in range(4): chip.fr(-12 + k * 7, 9, 3, 5, "a8acb8").fr(-12 + k * 7, -14, 3, 5, "a8acb8")
        sc.put(turn(done(chip.flat()), rng.uniform(-40, 40)), fx(u), y + deep * .55, haze + .12, foot=False)
    # Aydinlik ust kenar, sonra gol
    pen = ImageDraw.Draw(sc.im)
    sky_ = sc.air.getpixel((int(max(0, min(W - 1, fx(reach * .6)))), min(H - 1, y)))
    moss = [mix(ramp("6a9a4a")[i], sky_, haze) for i in (1, 2, 3)]
    for i in range(0, int(reach) + 2, 2):
        long_ = 5 + 13 * noise(i / 9, y, seed) ** 2 + (5 if hashed(i, y, seed) > .9 else 0)
        for k, (c, part) in enumerate(zip(moss, (1, .66, .34))): pen.line([(fx(i), y - 1), (fx(i), y + 1 + long_ * part)], fill=c, width=2)
    if pool:
        a, b = sorted((fx(reach * pool[0]), fx(reach * pool[1])))
        im = Image.new("RGBA", (int(b - a), 17)); px = im.load()
        for i in range(im.width):
            k = abs(i / im.width - .5) * 2
            cut = int(13 * (1 - k ** 5)) + int(1.5 * math.sin(i * .3))
            for j in range(im.height):
                if j < cut:
                    shine = noise(i / 11, j / 2.2, seed)
                    px[i, j] = ramp(glow)[4 if j < 2 or shine > .74 else 3 if shine > .4 and j < 8 else 2] + (255,)
        sc.im.paste(Image.blend(im.convert("RGB"), sc.air.crop((int(a), y, int(a) + im.width, y + 17)), haze), (int(a), y - 1), im.getchannel("A"))
        for i in range(int((b - a) / 34)):
            r = rng.uniform(2.5, 7)
            sc.put(done(Lab(22, 22).ball(0, 0, r, r * .8, glow).cut()), rng.uniform(a + 12, b - 12), y + 6, haze)
        sc.glow((a + b) / 2, y - 6, (b - a) * .62, glow, .34, .42)
    return fx(reach)


def solderfall(sc, x, y0, y1, w=18, haze=.04, glow="a4e868", seed=0):
    """Raftan dokulen lehim selalesi."""
    tall = int(y1 - y0)
    im = Image.new("RGBA", (w + 14, tall)); px = im.load()
    for j in range(tall):
        t = j / tall
        half = w / 2 * (1 - .34 * min(1, t * 3)) + 2.2 * math.sin(j * .06 + seed) + 1.2 * math.sin(j * .21)
        for i in range(im.width):
            u = i - im.width / 2 + .5
            if abs(u) < half:
                k = noise(i / 2.6, j / 34 - seed, seed + 3)
                tone = 5 if k > .78 and abs(u) < half * .7 else 4 if k > .58 else 3 if k > .3 else 2
                if abs(u) > half - 2: tone = 2 if u < 0 else 1
                px[i, j] = ramp(glow)[tone] + (255,)
    sc.glow(x, (y0 + y1) / 2, max(50, tall * .5), glow, .22, 1.3)
    sc.put(im, x, y1, haze)
    rng = random.Random(seed)
    for i in range(9):
        r = rng.uniform(3, 8)
        sc.put(done(Lab(24, 24).ball(0, 0, r, r * .8, glow).cut()), x + rng.uniform(-w, w), y1 + rng.uniform(-3, 7), haze)
    sc.glow(x, y1, 56, glow, .5, .7)


def bataklik():
    sc = Scene(W, H, 22)
    sc.sky([(0, "161a34"), (160, "1a2440"), (330, "22384a"), (520, "2e5248"), (700, "3a6448"), (880, "3f6a46"), (1040, "325640"), (1200, "1e3a34"), (1380, "122420")], 54, 30, 2)
    sc.glow(740, 700, 380, "a8d070", .36, .8); sc.glow(210, 960, 330, "90c860", .30, .8)
    for i, y in enumerate((420, 600, 780, 930)): sc.band("7a9a68", y, y + 200, .62, 40 + i, 84, 3.6, 5, .44, .5)
    sc.air = sc.im.copy()
    # Uzakta orman: havya siluetleri sisin icinde
    trees = [done(iron(c, t, b)) for c, t, b in (("3f6fb0", 330, 1), ("a8823a", 290, -1), ("9a4a3a", 360, 1), ("3f7a5a", 250, -1))]
    for i, (x, y, k) in enumerate(((60, 1130, .80), (190, 1100, .84), (286, 1150, .80), (690, 1150, .82), (790, 1090, .84), (930, 1120, .80), (120, 760, .84), (890, 640, .86), (262, 690, .88), (716, 900, .86))):
        sc.put(trees[i % 4], x, y, k)
    sc.ridge(1110, 60, 90, "24443a", 8, .5, bend=46, jag=4)
    sc.band("8ab074", 960, 1150, .8, 50, 66, 5, 5, .3, .3)
    for i, (x, y, k) in enumerate(((236, 1170, .58), (706, 1190, .55), (955, 900, .6), (40, 860, .62))): sc.put(trees[(i + 1) % 4], x, y, k)
    sc.ridge(1190, 44, 70, "1c342c", 9, .28, bend=30, jag=5)
    # Zemin golu
    sc.shape([(0, 1212), (W, 1212), (W, H), (0, H)], "1f4434", .06, (field(W, H, 20, 5, 3, 5), "7ab858", .62, 5))
    for x, y in ((120, 1225), (860, 1228)): sc.glow(x, y, 230, "9ad860", .4, .3)
    sc.band("6a9060", 1140, 1280, .7, 60, 46, 6, 5, .34, .35)

    green = ("90b088", .7)
    shrooms = [done(cap_shroom(*a)) for a in ((26, 56, "8a4a80"), (17, 34, "4a6a9a"), (32, 74, "a0603a"), (13, 24, "8a4a80"), (22, 44, "3f8a80"), (38, 92, "4a5a9a", "8a94a0", True))]
    def grow(x, y, *kinds, haze=.10):
        for dx, k in kinds: sc.put(shrooms[k], x + dx, y + 7, haze, .3, light=green)

    # Sisin icindeki anit: sag ust, arkadan isikli
    sc.glow(846, 380, 230, "e8d890", .36)
    ledge(sc, 1, 290, 610, 74, 31, .30, pool=None)
    sc.put(done(Lab(210, 90).box(-74, 6, 148, 30, "6a7a70", 4).cut().box(-56, -26, 112, 34, "7a8a7c", 4).grain("5a7a4a", .3, 8, 2).cut()), 846, 616, .34)
    sc.put(done(shrimp_god()), 846, 562, .46, light=("a8c898", .4))
    sc.band("9ab884", 500, 640, .9, 61, 50, 5, 5, .30, .2)
    sc.put(done(neon_board("9M", 92, 4, "2c3a34", "d8e8a0", "4a6a3a", 0, False)), 846, 602, .22)

    # Selaleler rafların arkasindan
    solderfall(sc, 128, 470, 716, 15, .16, seed=1)
    ledge(sc, -1, 178, 452, 62, 32, .14, pool=(.34, .95))
    solderfall(sc, 236, 716, 958, 17, .10, seed=2)
    solderfall(sc, 792, 826, 1046, 18, .08, seed=3)
    sc.put(trees[2], 60, 716, .16, light=green)
    ledge(sc, -1, 262, 706, 76, 33, .09, pool=(.42, .96))
    grow(0, 706, (22, 1), (58, 0), (96, 3), haze=.1)
    sc.put(done(post_sign(["YÜZMEK", "YASAK"], tall=36)), 214, 712, .06, .3, light=green)
    ledge(sc, 1, 232, 816, 70, 34, .06, pool=(.3, .96))
    grow(0, 816, (944, 4), (980, 1), (902, 3), haze=.07)
    solderfall(sc, 316, 962, 1236, 20, .05, seed=4)
    ledge(sc, -1, 338, 950, 92, 35, .04, pool=(.5, .97))
    sc.put(trees[0], 74, 958, .05, .3, light=green)
    grow(0, 950, (22, 3), (128, 5), (170, 1), (2, 2))
    solderfall(sc, 700, 1046, 1236, 21, .04, seed=5)
    ledge(sc, 1, 312, 1036, 96, 36, .03, pool=(.40, .97))
    sc.put(trees[1], 936, 1046, .04, .3, light=green)
    grow(0, 1036, (880, 2), (838, 1), (972, 0), (858, 3))
    sc.put(done(post_sign(["KURBAĞA", "DEĞİL O"], "a8b884", "2a4a34", 34)), 794, 1044, .03, .3, light=green)
    sc.put(elbow(104), 62, 1120, .04, .3, light=green)
    # Karanlikta bakan gozler
    for x, y in ((40, 1030), (92, 1052), (930, 1118), (962, 1106), (884, 1132), (32, 560), (956, 872)):
        for d in (0, 11): ImageDraw.Draw(sc.im).ellipse([x + d, y, x + d + 5, y + 6], fill=rgb("d8f08a")); ImageDraw.Draw(sc.im).rectangle([x + d + 2, y + 2, x + d + 3, y + 5], fill=rgb(INK))
    # On kiyi
    ledge(sc, -1, 230, 1222, 170, 37, .0, mud="222c26", pool=None); ledge(sc, 1, 250, 1214, 170, 38, .0, mud="222c26", pool=None)
    grow(0, 1222, (36, 4), (92, 0), (140, 3), (196, 1)); grow(0, 1214, (800, 3), (856, 5), (916, 4), (966, 2))
    sc.band("5a8058", 1190, 1330, .6, 62, 40, 6, 4, .38, .3)
    # Ust bosluk: sehirden sarkan lehim makarasi
    s = Lab(120, 130)
    s.fl(0, -64, 0, -34, "8a94a0", 2).box(-34, -36, 68, 10, "a84a3a", 3).cut().box(-26, -26, 52, 58, "a8b0bc", 2, 2).cut()
    for i in range(9): s.fr(-26, -23 + i * 6, 52, 2, "6a7484")
    s.flat().poly([(-22, -12), (22, -14), (22, 12), (-22, 14)], "c8bc98", 1).cut().text(1, -4, "60/40", "8a2a3a").flat()
    s.box(-34, 32, 68, 10, "a84a3a", 3).cut().tube([(20, 20), (36, 34), (30, 50), (42, 60)], "b8c0cc", 2).cut()
    sc.put(turn(done(s), 7), 206, 262, .22, light=green)
    ImageDraw.Draw(sc.im).line([(198, 40), (199, 136)], fill=rgb("4a6a70"), width=2)
    for x, y, r in ((330, 300, 7), (96, 352, 9), (300, 420, 5), (690, 470, 6), (668, 240, 8), (60, 250, 6), (720, 170, 5)):
        sc.put(done(Lab(26, 26).ball(0, 0, r, r, "8ac868", 0, .3).cut().fr(-r * .5, -r * .5, 2, 2, "f0ffd8").flat()), x, y, .34); sc.glow(x, y, 26, "a4e868", .3)
    board_belly(sc, 41)
    sc.settle("14261f", .16, .08).calm("1c3630", .32).edge("0c1a1c", .42)
    for x, y, r in ((128, 712, 60), (236, 954, 70), (316, 1230, 80), (792, 1042, 70), (700, 1230, 80), (262, 954, 110), (770, 1040, 100)): sc.glow(x, y, r, "a8f060", .34, .5)
    sc.accents = ("a4e868", "e8f8a8", "ffb050", "d86a4a", "8a4a80", "5a7ac0", "ffd870")
    return sc


def board_belly(sc, seed):
    """Sehrin alti: devre karti levhasi, asagi sarkan ayaklar, kablolar, ilk pencere isiklari."""
    rng = random.Random(seed)
    def low(x): return 16 + 74 * min(1, max(0, abs(x - W / 2) - 110) / 330) ** 1.4 // 18 * 18
    pts = []
    for x in range(0, W + 1, 30): pts += [(x, low(x + 15)), (x + 30, low(x + 15))]
    for x in range(8, W, 15):
        side = abs(x - W / 2) / (W / 2)
        if side < .34: continue
        y, tall = low(x), 12 + int(hashed(x, 1, seed) * 4) * 4
        s = Lab(14, tall + 8); s.poly([(-3, -tall / 2), (3, -tall / 2), (3, tall * .1), (1.4, tall / 2), (-1.4, tall / 2), (-3, tall * .1)], "8a90a8", 1).cut()
        sc.put(done(s), x, y + tall - 3, .22)
    for x, tall, c in ((38, 170, "a84a4a"), (150, 96, "4a6aa8"), (262, 56, "a8863a"), (742, 74, "4a8a6a"), (846, 128, "a84a4a"), (948, 200, "4a6aa8")):
        s = Lab(40, tall + 44)
        s.tube([(0, -tall / 2 - 14), (4, -tall * .2), (-4, tall * .2), (0, tall / 2)], c, 2.2).cut().box(-7, tall / 2 - 2, 14, 10, "c0bcc8", 2).fr(-4, tall / 2 + 8, 2, 6, "d8c060").fr(3, tall / 2 + 8, 2, 6, "d8c060").cut()
        sc.put(done(s), x, low(x) + tall + 8, .2)
    sc.shape([(0, 0)] + pts + [(W, 0)], "1f3a44", .12, (field(W, H, 40, seed), "16283a", .8, 4))
    pen = ImageDraw.Draw(sc.im)
    pen.line(pts, fill=rgb("8a7a4a"), width=3); pen.line([(x, y - 4) for x, y in pts], fill=rgb("35606a"), width=2)
    for i in range(46):
        x = rng.randrange(W // 12) * 12; y = rng.randrange(1, 6) * 12
        if y < low(x) - 10:
            pen.line([(x, y), (x + 24, y), (x + 36, y + 12 if y + 12 < low(x) - 6 else y)], fill=rgb("3a6a70"), width=2); pen.rectangle([x - 2, y - 2, x + 2, y + 2], fill=rgb("a89050"))
    for i in range(26):
        x = rng.randrange(W); y = low(x) - 14
        if abs(x - W / 2) > 170: pen.rectangle([x, y, x + 3, y + 4], fill=rgb(rng.choice(("e8c878", "7ad0d8", "e8c878"))))


# ---------------------------------------------------------------- 3. sehir esyalari

def chip_flat(w, tall, c, seed=0, name="", glow="f0c060", pins=True, share=.34, art="", cell=(22, 27)):
    """Entegre apartman: govde seramik kilif, yanlarda bacaklar, on yuzde pencereler. art: kil (acik silikon), yuz, afis."""
    s = Lab(w + 56, tall + 30)
    y = -tall / 2
    if pins:
        for i in range(int((tall - 18) / 24)):
            v = y + 16 + i * 24
            for side in (-1, 1):
                s.poly([(side * (w / 2 - 2), v), (side * (w / 2 + 9), v), (side * (w / 2 + 14), v + 5), (side * (w / 2 + 14), v + 14), (side * (w / 2 + 9), v + 14), (side * (w / 2 + 8), v + 7), (side * (w / 2 - 2), v + 7)], "868aa2", 1)
        s.cut()
    s.box(-w / 2, y, w, tall, c, 5, 3).dither(.14).cut()
    s.fe(0, y + 1, 11, 9, ramp(c)[0]).fe(0, y - 1, 9, 8, "141028").flat().ball(-w / 2 + 13, y + 14, 4, 4, ramp(c)[1], 0, .7).flat()
    top = 26
    if name:
        s.text(1, round(y + 27), name, mix(c, "d8d8e8", .62)).fr(-w / 2 + 12, y + 39, w - 24, 1, mix(c, "d8d8e8", .3)).flat(); top = 48
    sx, sy = cell
    cols, rows = int((w - 12) / sx), int((tall - top - 12) / sy)
    x0 = -(cols * sx - (sx - 13)) / 2
    skip = {"kil": range(1, 5), "yuz": range(1, 5), "afis": range(2, 5)}.get(art, range(0))
    for j in range(rows):
        if j in skip: continue
        for i in range(cols):
            x, v, k = x0 + i * sx, y + top + j * sy, hashed(i, j, seed)
            on = k < share
            tone_ = (glow, "8ad0d8", glow, "d88ab0")[int(k * 97) % 4] if on else None
            s.fr(x - 1, v - 1, 15, 18, ramp(c)[0]).fr(x, v, 13, 16, tone_ or mix(c, "0c0a20", .56))
            if on:
                s.fr(x, v, 13, 3, mix(tone_, "ffffff", .35))
                who = int(k * 311) % 7
                if who == 0: s.fe(x + 6, v + 7, 2.8, 2.8, INK).fr(x + 2, v + 11, 9, 5, INK)
                elif who == 1: s.fr(x, v, 5, 16, mix(tone_, "8a2a4a", .6))
                elif who == 2: s.fr(x + 2, v + 7, 9, 7, "26405a").fr(x + 3, v + 8, 7, 4, "a8f0e0")
                elif who == 3: s.fr(x + 1, v + 11, 4, 5, "3a7a4a").fr(x + 8, v + 9, 3, 7, "3a7a4a")
            s.fr(x + 6, v, 1, 16, ramp(c)[1]).fr(x - 2, v + 16, 17, 2, ramp(c)[4])
            if k > .92: s.fr(x + 1, v + 8, 11, 9, "7a7e94").fr(x + 2, v + 10, 9, 1, "4a4e64").fr(x + 2, v + 13, 9, 1, "4a4e64")
    s.flat()
    v = y + top + sy * (skip[0] if skip else 0)
    if art == "kil":
        s.box(-w * .36, v, w * .72, sy * 4 - 12, "c0a050", 2).cut().fr(-w * .36 + 4, v + 4, w * .72 - 8, sy * 4 - 20, "2a2050").flat()
        for i in range(int(w * .72 - 12) // 7):
            for j in range(int(sy * 4 - 24) // 7):
                q = hashed(i // 2, j // 2, seed + 8)
                s.fr(-w * .36 + 6 + i * 7, v + 6 + j * 7, 6, 6, ("4a3a8a", "3a6a8a", "8a4a8a", "3f7a78", "5a4a9a")[int(hashed(i // 4, j // 3, seed + 5) * 5)])
                if q > .8: s.fr(-w * .36 + 8 + i * 7, v + 8 + j * 7, 2, 2, "b8f0e8")
        s.flat()
    elif art == "yuz":
        for x, r in ((-w * .2, 17), (w * .2, 14)): eye(s, x, v + 24, r, (.3, .3), "c89a3a", .36, c)
        s.flat().fp([(-w * .24, v + 58), (w * .28, v + 54), (w * .2, v + 74), (-w * .16, v + 76)], INK)
        for i in range(5): s.fr(-w * .19 + i * w * .085, v + 58 - i * .5, w * .07, 7, (glow, "5a4a3a", glow, glow, "5a4a3a")[i])
        s.flat()
    elif art == "afis":
        s.poly([(-w * .34, v), (w * .34, v - 2), (w * .33, v + sy * 3 - 12), (-w * .35, v + sy * 3 - 10)], "b8a890", 2).cut()
        for i, row in enumerate(("KAYIP", "YETENEK")): s.text(1, round(v + 6 + i * 11), row, "7a2a3a")
        s.fe(0, v + 44, 9, 9, "8a7a70").text(0, round(v + 40), "?", "f0e8d8").flat()
    for i in range(int(tall / 60)):
        if hashed(i, 5, seed) > .5: s.tube([(w / 2 - 6, y + 30 + i * 60), (w / 2 - 9, y + 50 + i * 60), (w / 2 - 5, y + 74 + i * 60)], ("a84a4a", "4a6aa8", "2a2a40")[i % 3], 1.6)
    return s.cut()


def roof_bits(kind):
    s = Lab(96, 110)
    if kind == 0:
        for x in (-16, 14): s.box(x, 24, 4, 26, "4a4a68", 1, 0)
        s.cut().box(-22, -22, 44, 48, "3f5a94", 3, 0).ball(0, 26, 22, 6, "3f5a94").cut().fr(8, -20, 8, 48, "a8b0c4").flat()
        for i in range(4): s.fr(10, -14 + i * 11, 4, 2, "2c3a5a")
        s.flat().ball(0, -22, 22, 7, "a0a8bc", 0, .8).cut().fl(-10, -22, 10, -22, "5a6078").fl(0, -26, 0, -18, "5a6078").flat()
    elif kind == 1:
        s.box(-36, 36, 72, 14, "6a7088", 2).cut()
        for i in range(8): s.box(-35 + i * 9, -4, 6, 42, "8a90a8", 1, 0).cut()
    elif kind == 2:
        s.rod(-8, 48, 0, 20, "6a6e88", 2.4).rod(12, 48, 0, 20, "6a6e88", 2.4).cut().ball(0, 2, 26, 20, "a8acc0", -.5, .2).cut().ball(3, 0, 18, 13, "6a7090", -.5, .6).flat().rod(2, 0, 20, -18, "6a6e88", 1.4).cut().ball(20, -18, 4, 4, "e05a5a").cut()
    else:
        s.rod(0, 50, 0, -44, "7a7e98", 2, 1)
        for i in range(4): s.fl(-14 + i * 3, 10 - i * 14, 14 - i * 3, 10 - i * 14, "7a7e98", 2)
        s.cut().ball(0, -46, 4, 4, "ff5a5a").cut().glow(0, -46, 20, "ff5a5a", .5)
    return s


def wash_line(sc, a, b, sag, seed, haze=.05):
    """Kabloya asilmis camasir: corap, don, alti parmakli eldiven, fis."""
    spot = sc.wire(a, b, sag, "8a7aa0", 2, .2)
    n = max(2, int(math.dist(a, b) / 31))
    for i in range(n):
        t = (i + .6) / (n + .2); x, y = spot(t)
        k, c = (i * 3 + seed) % 7, ["a84a5a", "5a7ab0", "b8b0c0", "b8904a", "5a9a7a", "9a6ab0", "c8b8a0"][(i * 2 + seed) % 7]
        s = Lab(50, 56)
        if k in (0, 6): s.poly([(-16, -20), (-7, -20), (0, -16), (7, -20), (16, -20), (20, -9), (12, -5), (12, 18), (-12, 18), (-12, -5), (-20, -9)], c, 2).cut().text(1, -5, ["AI", "6"][seed % 2], "f0e8f0").flat()
        elif k == 1: s.poly([(-12, -20), (12, -20), (14, -4), (4, -4), (0, -10), (-4, -4), (-14, -4)], "c8c0c8", 2).cut().fe(-6, -13, 2, 2, "c84a5a").fe(6, -13, 2, 2, "c84a5a").flat()
        elif k in (2, 5):
            for d in (-8, 7): s.poly([(d - 4, -20), (d + 4, -20), (d + 4, 2), (d + 9, 8), (d + 3, 12), (d - 4, 6)], c, 2).cut().fr(d - 4, -16, 8, 2, "e8e0e8").flat()
        elif k == 3:
            for j in range(6): s.rod(-9 + j * 3.6, 0, -13 + j * 5.2, 15 - abs(j - 2.5) * 2, "d0c8d0", 2.2)
            s.ball(0, -5, 10, 9, "d0c8d0").box(-8, -20, 16, 10, "a84a5a", 2).cut()
        else: s.rod(0, -20, 0, 0, "3a3a50", 2).cut().box(-7, 0, 14, 12, "d0ccd4", 2).cut().fr(-4, 12, 2, 7, "b8b0a0").fr(3, 12, 2, 7, "b8b0a0").cut()
        for d in (-7, 7): s.fr(d, -23, 2, 6, "d8a85a")
        s.flat()
        im = done(s); im = im.resize((int(im.width * .68), int(im.height * .68)), Image.NEAREST)
        sc.put(im, x, y + im.height - 3, haze)


def ai_letters(s, x, y, n, k, c, seed):
    """Yapay zeka yazisi: harfe benzer ama degildir."""
    for i in range(n):
        for j in range(4):
            a = (hashed(i, j, seed) * 3 // 1 * 2, hashed(i, j, seed + 1) * 4 // 1 * 2); b = (hashed(i, j, seed + 2) * 3 // 1 * 2, hashed(i, j, seed + 3) * 4 // 1 * 2)
            if j % 2: b = (a[0], b[1])
            else: b = (b[0], a[1])
            s.fl(x + (i * 7 + a[0]) * k, y + a[1] * k, x + (i * 7 + b[0]) * k, y + b[1] * k, c, max(1, k + .4))
    return s


def hand_board():
    """Alti parmakli el reklami."""
    s = Lab(220, 190)
    s.box(-60, 70, 7, 24, "4a4666", 1, 0).box(52, 70, 7, 24, "4a4666", 1, 0).cut()
    s.box(-96, -84, 192, 156, "2a2444", 4, 3).cut().fr(-88, -76, 176, 140, "3a2f66").flat()
    for i in range(9): s.fr(-88, -76 + i * 9, 176, 9, mix("5a3a7a", "2a3a6a", i / 8))
    s.flat()
    for i in range(6):
        a = -2.5 + i * .36
        s.tube([(-36 + math.cos(a) * 12, 8 + math.sin(a) * 12), (-36 + math.cos(a) * 36, 8 + math.sin(a) * 36), (-36 + math.cos(a + (i - 2.5) * .06) * (54 + (6 if i in (2, 3) else 0)), 8 + math.sin(a) * (54 + (6 if i in (2, 3) else 0)))], "c89a80", 7.4, 5.4).cut()
    s.rod(-36, 20, -36, 58, "c89a80", 16, 15).ball(-36, 16, 24, 22, "c89a80").cut()
    s.tube([(-18, 26), (2, 16), (10, 4)], "c89a80", 7, 5).cut(); eye(s, -36, 16, 9, (.2, 0), "3f9a9a"); s.flat()
    ai_letters(s, 18, -58, 4, 2, "ff8ad0", 5); ai_letters(s, 18, -28, 6, 1.4, "8ae8f0", 9); s.flat()
    s.poly([(20, 24), (82, 18), (84, 46), (22, 50)], "d8b04a", 2).cut().text(53, 30, "%600", "5a1a3a").flat()
    for i in range(12): s.fr(-90 + i * 16, 66, 4, 3, "ffe6a0" if i % 3 else "5a4a6a")
    return s.flat().glow(0, 0, 105, "c06ad8", .2)


def blade_sign(word, c, ink, seed=0):
    """Dikey neon tabela; bos word ise yazi uydurmadir."""
    n = len(word) or 5
    s = Lab(56, n * 17 + 30)
    y = -n * 8.5
    s.box(-16, y - 6, 32, n * 17 + 8, c, 3, 3).cut()
    for i in range(n):
        if word: big_text(s, 1, round(y + i * 17), word[i], 2, ink, mix(ink, INK, .6))
        else: ai_letters(s, -6, y + i * 17, 1, 2, ink, seed + i)
    return s.flat().glow(0, 0, 52, ink, .26)


def cube(c, top, size=22, melt=0, seed=0):
    """Es olculu kup; melt kadar asagi akar."""
    s = Lab(size * 2 + 12, size * 2 + melt + 30)
    y = -melt / 2 - 4
    a, b = size, size * .5
    lf, rt = [(-a, y - b), (0, y), (0, y + size), (-a, y + size - b)], [(0, y), (a, y - b), (a, y + size - b), (0, y + size)]
    s.poly(lf, c, 1).cut(False).poly(rt, mix(c, INK, .36), 1).cut(False)
    if melt:
        for i in range(6):
            x = -a + 4 + i * (2 * a - 8) / 5; tall = melt * (.3 + .7 * hashed(i, 3, seed)); foot = y + size - abs(x) * .5 - 2
            s.rod(x, foot, x, foot + tall, c if x < 0 else mix(c, INK, .36), 3, 2)
        s.cut(False)
    s.poly([(0, y - size), (a, y - b), (0, y), (-a, y - b)], top, 1).cut(False)
    for i in range(int(size * 1.6)):
        u, v = hashed(i, 1, seed) * 2 - 1, hashed(i, 2, seed)
        s.fr(u * a, y - b + abs(u) * -b * .1 + v * size * .8 + (0 if abs(u) < .8 else -4), 2, 2, ramp(c if v > .3 else top)[2 if hashed(i, 4, seed) > .5 else 4])
    return s.flat()


def melting_hill(sc, x, y, haze):
    """Kendini unutan kup dunyasi: tepeden erir."""
    kit = {}
    def get(kind, melt=0, seed=0):
        key = kind, melt, seed
        if key not in kit:
            c, top = {"cim": ("7a5236", "5a9a48"), "tas": ("70748a", "8a8ea2"), "kum": ("b89a60", "d0b478"), "su": ("3a6ac0", "5a90e0"), "yok": ("c04ac0", "e070e0")}[kind]
            kit[key] = done(cube(c, top, 22, melt, seed))
        return kit[key]
    tops = {}
    for gx in range(-3, 4):
        for gy in range(-3, 4):
            r = math.hypot(gx, gy)
            if r < 3.7: tops[gx, gy] = int(3.9 - r * 1.05 + hashed(gx, gy, 8) * .9)
    for (gx, gy), top in sorted(tops.items(), key=lambda q: q[0][0] + q[0][1]):
        for gz in range(-1, top + 1):
            px, py = x + (gx - gy) * 22, y + (gx + gy) * 11 - gz * 22
            if gz == -1 and (hashed(gx, gy, 9) < .35): continue
            edge = gz == -1
            kind = "cim" if gz == top and top > 0 else "su" if gz == top and hashed(gx, gy, 3) > .6 else "kum" if gz == top else "tas" if hashed(gx, gy + gz, 4) > .5 else "cim"
            if hashed(gx * 3, gy + gz, 6) > .94: kind = "yok"
            im = get(kind, int(20 + 70 * hashed(gx, gy, 5)) if edge else 0, (gx + gy) % 3)
            sc.put(im, px, py + 33 + (im.height - 44 if edge else 0), haze)
    # Tepede kup agac
    px, py = x, y - tops[0, 0] * 22 - 20
    trunk, leaf = done(cube("6a4a34", "8a6a44", 13)), done(cube("3a6e3c", "4f9248", 22))
    for i in range(3): sc.put(trunk, px, py - i * 13 + 4, haze)
    for dx, dy in ((0, -11), (-22, 0), (22, 0), (0, 11), (0, -22)): sc.put(leaf, px + dx, py + dy - 26, haze)


def sehir():
    sc = Scene(W, H, 33)
    sc.sky([(0, "5a3436"), (110, "4c3040"), (260, "34284c"), (460, "1e2048"), (700, "1c2450"), (900, "2a2c62"), (1080, "44366e"), (1230, "3a2a5a"), (1380, "1c1836")], 56, 24, 3)
    pen = ImageDraw.Draw(sc.im); rng = sc.rng
    for i in range(170):
        x, y = rng.randrange(W), rng.randrange(210, 900)
        if abs(x - W / 2) < 150 and i % 3: continue
        pen.rectangle([x, y, x + (i % 9 == 0), y + (i % 9 == 0)], fill=rgb(("8a8ac0", "6a70b0", "b0a8d0")[i % 3]))
    # Ay niyetine dugme pil
    sc.glow(262, 640, 210, "a8b0e8", .36)
    sc.disc(262, 640, 66, "c8cce0", "8a8cb4", .10); sc.disc(262, 640, 55, "b4b8d0", "9a9cc0", .10)
    s = Lab(130, 130); s.fl(-9, -34, 9, -34, "74789c", 5).fl(0, -43, 0, -25, "74789c", 5); s.text(1, -8, "SLOP", "74789c").text(1, 5, "3V", "74789c").flat()
    for i in range(26): s.fr(math.cos(i * .2417) * 61 - 1, math.sin(i * .2417) * 61 - 1, 3, 3, "8084a8")
    sc.put(done(s.flat(), False), 262, 641, .12, foot=False)
    for i, (y, c) in enumerate(((330, "4a3a62"), (560, "343c74"), (780, "4a4484"), (960, "6a4a8c"))): sc.band(c, y, y + 190, .7, 70 + i, 80, 3.6, 5, .44, .4)
    sc.glow(170, 1190, 330, "c86a9a", .32, .6); sc.glow(830, 1190, 330, "5aa0c8", .30, .6)
    sc.air = sc.im.copy()

    # Uzak silue
    tones = ["3a3f78", "4a3a70", "2f4a78", "50406a"]
    far = [done(chip_flat(w, tall, c, i + 3, "", "d8a860", False, .30, "", (17, 22))) for i, (w, tall, c) in enumerate(((62, 260, tones[0]), (84, 210, tones[1]), (56, 330, tones[2]), (72, 180, tones[3])))]
    for i, (x, y, k) in enumerate(((-6, 1290, .66), (62, 1330, .62), (140, 1270, .66), (214, 1310, .64), (292, 1300, .70), (356, 1360, .78), (420, 1390, .84), (492, 1410, .86), (566, 1396, .84), (636, 1370, .78), (700, 1300, .70), (772, 1330, .64), (846, 1280, .66), (920, 1310, .62), (986, 1290, .66))): sc.put(far[(i * 3) % 4], x, y, k)
    sc.band("7a5a9a", 1010, 1240, .7, 77, 60, 5, 5, .32, .2)
    mid = [done(chip_flat(w, tall, c, i + 9, n, "f0c060", True, .42)) for i, (w, tall, c, n) in enumerate(((88, 420, "3f4a8a", "CPU 13"), (104, 330, "5a4080", "EV-555"), (74, 500, "2f5a80", "NE555")))]
    for i, (x, y, k) in enumerate(((190, 1300, .40), (24, 1220, .42), (300, 1370, .46), (716, 1330, .42), (840, 1240, .44), (962, 1200, .40))): sc.put(mid[(i + 1) % 3], x, y, k)
    sc.band("5a4a8a", 1150, 1330, .7, 78, 50, 5, 5, .34, .3)
    # Eriyen kup dunyasi sag ustte asili
    sc.glow(846, 470, 210, "8ad0a0", .24)
    melting_hill(sc, 846, 505, .27)

    # Kapasitor zeplin: reklam havada da var
    s = Lab(250, 120)
    s.poly([(84, -20), (112, -40), (112, 32), (84, 12)], "6a4a8a", 2).cut().ball(0, -4, 98, 34, "4a5a9a").dither().cut()
    s.poly([(-74, -26), (-60, -31), (-60, 24), (-74, 19)], "a8b0c4", 1).cut(False)
    for i in range(4): s.fr(-70, -20 + i * 11, 6, 2, "2c3a5a")
    s.flat().box(-48, -17, 118, 25, "1c1a34", 2).cut().text(12, -12, "DAHA ÇOK SLOP", "8aff9a").text(12, -2, "ÜCRETSİZ (DEĞİL)", "f0c060").flat()
    s.box(-24, 30, 46, 15, "8a7060", 3, 4).cut().fr(-18, 34, 8, 6, "f0d890").fr(-6, 34, 8, 6, "f0d890").fr(6, 34, 8, 6, "f0d890").flat()
    sc.glow(196, 350, 130, "8a8ae0", .24); sc.put(done(s), 196, 400, .20)

    cool = ("b0a8d8", .5)
    def flat_(x, y, *a, haze=.07): sc.put(done(chip_flat(*a)), x, y, haze, .4, light=cool)
    # Sol sira
    sc.put(done(roof_bits(3)), 58, 548, .14); sc.put(done(roof_bits(0)), 104, 562, .12, light=cool)
    flat_(76, 860, 112, 306, "4a3f7a", 21, "GECE-01", "f0c060", True, .3, "", haze=.11)
    wash_line(sc, (134, 742), (244, 794), 20, 1)
    sc.put(done(roof_bits(1)), 40, 858, .09, light=cool)
    flat_(66, 1400, 152, 548, "34447c", 22, "KT-1974", "f0c060", True, .3, "yuz")
    sc.put(done(roof_bits(2)), 216, 1022, .08, light=cool)
    flat_(236, 1400, 126, 386, "5a3a6a", 23, "SLOP-8", "f0c060", True, .3, "afis")
    sc.put(done(hand_board()), 250, 962, .16, .4, light=cool)
    sc.put(done(blade_sign("KİRALIK", "2a2040", "ff8ad0")), 152, 1206, .04, .3)
    # Sag sira
    sc.put(done(roof_bits(2)).transpose(Image.FLIP_LEFT_RIGHT), 946, 752, .12, light=cool); sc.put(done(roof_bits(3)), 872, 752, .14)
    flat_(910, 960, 124, 216, "3a5a78", 24, "RAM ABLA", "f0c060", True, .3, "", haze=.10)
    flat_(928, 1400, 158, 452, "44407e", 25, "HAN 741", "f0c060", True, .3, "kil")
    sc.put(done(roof_bits(0)), 712, 1064, .08, light=cool); sc.put(done(roof_bits(1)), 788, 1060, .08, light=cool)
    flat_(752, 1400, 138, 344, "2f5f72", 26, "APT 404", "f0c060", True, .3, "")
    sc.put(done(blade_sign("", "1c2a40", "8af0d8", 4)), 838, 1176, .04, .3)
    sc.put(done(neon_board("SLOP TV", 150, 3, "2a2444", "8aff9a", "2a5a4a", 26, True, "d8ffd8")), 906, 936, .05, .4)
    wash_line(sc, (736, 1000), (846, 978), 16, 4); wash_line(sc, (298, 1096), (346, 1104), 7, 2); wash_line(sc, (650, 1190), (690, 1180), 7, 0)
    wash_line(sc, (176, 1262), (298, 1258), 9, 3); wash_line(sc, (852, 1204), (1000, 1196), 10, 5); wash_line(sc, (-6, 1108), (136, 1104), 10, 1)
    # Kurye dronlari
    for x, y, c in ((330, 560, "a84a5a"), (684, 640, "4a8ab0"), (330, 222, "b8904a"), (700, 270, "5a9a6a")):
        s = Lab(66, 56)
        s.fl(-22, -14, 22, -14, "6a6e88", 3).rod(-22, -14, -22, -19, "6a6e88", 2).rod(22, -14, 22, -19, "6a6e88", 2).cut().ball(-22, -20, 11, 2, "b8bcd0").ball(22, -20, 11, 2, "b8bcd0").cut().ball(0, -11, 11, 7, c).cut()
        eye(s, 0, -10, 4, (.2, .4), "3a2a5a"); s.flat().fl(-4, -4, -7, 4, "8a8ea4").fl(4, -4, 7, 4, "8a8ea4").box(-10, 4, 20, 15, "b08a5a", 2).cut().fr(-2, 4, 4, 15, "d8c090").flat()
        sc.put(done(s), x, y, .16, light=cool); sc.glow(x, y - 30, 34, "ff6a6a", .22)
    sand_belly(sc, 51)
    sc.settle("14122e", .13, .08).calm("1c1c40", .30).edge("100c26", .36)
    sc.accents = ("f0c060", "8ad0d8", "ff8ad0", "8aff9a", "ff5a5a", "5a9a48", "e8a050", "c89a80")
    return sc


def sand_belly(sc, seed):
    """Colun alti: kum dokulur, sicak turuncu isik sizar."""
    rng = random.Random(seed)
    def low(x): return 10 + 86 * min(1, max(0, abs(x - W / 2) - 60) / 430) ** 1.5 * (1 + .3 * math.sin(x * .031) + .12 * math.sin(x * .09))
    sc.glow(W / 2, -20, 620, "e07a4a", .40, .42)
    for x, tall, w in ((58, 330, 17), (188, 190, 11), (300, 110, 7), (704, 130, 8), (806, 240, 13), (934, 370, 19)):
        im = Image.new("RGBA", (w * 3, tall)); px = im.load()
        for j in range(tall):
            for i in range(w * 3):
                u = abs(i - w * 1.5) / (w * (.5 + .9 * j / tall))
                if u < 1 and hashed(i, j // 3, x) > .18 + .62 * j / tall + u * .25: px[i, j] = ramp("d89a5e")[2 + int(hashed(i // 2, j // 6, x) * 3)] + (255,)
        sc.put(im, x, low(x) + tall - 6, .12)
    pts = [(x, low(x)) for x in range(0, W + 1, 5)]
    sc.shape([(0, 0)] + [(x, y + 6) for x, y in pts] + [(W, 0)], "4a2830", .1)
    sc.shape([(0, 0)] + pts + [(W, 0)], "9a5e42", .1, (field(W, H, 30, seed, 3, 4), "5a3238", .9, 5))


# ---------------------------------------------------------------- 4. col esyalari

def shade(c, d, x, y, strength=.2):
    d += (BAYER[y % 4][x % 4] / 15 - .5) * strength
    r = ramp(c)
    return r[1] if d < .22 else r[2] if d < .48 else r[3] if d < .82 else r[4] if d < 1.05 else r[5]


def card(w=210, fans=2, c="4a4260", trim_="7ac07a", seed=0, name="", h=76):
    """Yan yatmis ekran karti: colun kaya katmani. Ustte petekler, onde fanlar, altta altin disler."""
    s = Lab(w + 40, h + 44)
    g, r = h / 2, h * .40
    # Petek ve kart
    s.box(-w / 2 + 14, -g - 8, w - 34, 14, "8a8494", 1, 0).cut()
    for i in range(int((w - 40) / 5)): s.fr(-w / 2 + 17 + i * 5, -g - 7, 2, 12, "3a3444")
    s.flat()
    s.box(-w / 2 + 6, g - 4, w - 16, 9, "2f6a54", 1, 0).cut().fr(-w * .32, g + 4, w * .4, 7, "d0a850").flat()
    for i in range(int(w * .4 / 5)): s.fr(-w * .32 + i * 5 + 3, g + 4, 1, 7, "7a5a34")
    s.flat()
    k = seed % 3
    cap = [(-w / 2 + 16, -g), (w / 2 - 26, -g), (w / 2, -g + 18)] if k == 0 else [(-w / 2 + 6, -g + 4), (-w * .12, -g + 4), (-w * .04, -g - 3), (w / 2 - 10, -g - 3), (w / 2, -g + 8)] if k == 1 else [(-w / 2 + 4, -g), (w / 2 - 4, -g)]
    s.poly([(-w / 2, -g + 10)] + cap + [(w / 2, g - 12), (w / 2 - 16, g), (-w / 2 + 10, g), (-w / 2, g - 9)], c, 4).grain("a8784a", .16, 9, seed).dither(.16).cut()
    dark = ramp(c)[1]
    if k == 0: s.fl(-w / 2 + 16, -g + 6, w / 2 - 30, -g + 6, trim_, 3).fl(w / 2 - 30, -g + 6, w / 2 - 7, -g + 21, trim_, 3)
    elif k == 1: s.fp([(-w * .06, -g + 4), (w * .02, -g + 4), (-w * .02, g - 4), (-w * .10, g - 4)], trim_)
    else:
        for x in (-w / 2 + 8, w / 2 - 20): s.fp([(x, -g + 6), (x + 11, -g + 6), (x + 5, g - 8), (x - 3, g - 8)], trim_)
    s.fl(-w / 2 + 6, g - 7, w / 2 - 20, g - 7, dark, 2).flat()
    for i in range(fans):
        x = (i - (fans - 1) / 2) * (w - 34) / fans
        s.ball(x, 0, r + 3, r + 3, mix(c, "a8a0b8", .3), 0, .7).cut().ball(x, 0, r, r, "1c1828", 0, .85).cut()
        for j in range(9):
            a = math.tau * j / 9 + seed + i * .7
            s.fp([(x + math.cos(a) * 6, math.sin(a) * 6), (x + math.cos(a + .05) * (r - 3), math.sin(a + .05) * (r - 3)), (x + math.cos(a + .48) * (r - 3), math.sin(a + .48) * (r - 3)), (x + math.cos(a + .5) * 7, math.sin(a + .5) * 7)], ("7c7698", "605a7c")[j % 2])
        s.flat().ball(x, 0, 8, 8, "b8b0c4").cut().ball(x, 0, 4, 4, trim_, 0, .8).flat()
    s.box(-w / 2 - 7, -g - 6, 7, h + 18, "a8a8b8", 1, 0).cut()
    for i in range(3): s.fr(-w / 2 - 5, -g + 8 + i * 17, 3, 10, "2a2434")
    s.flat()
    if name: s.box(-len(name) * 3 - 6, -8, len(name) * 6 + 11, 15, "d8cca8", 2).cut().text(1, -4, name, INK).flat()
    return s


def mound(w, h, c="b8845a", seed=1):
    """Cizgisiz kum tumsegi; alti duz, uste biner."""
    s = Lab(int(w) + 6, int(h) * 2 + 6)
    s.ball(0, h, w / 2, h * 1.5, c, 0, .15).grain("9a6a48", .4, 6, seed).dither(.3)
    for spot in [q for q in s.cur if q[1] > h * 2 - 1 + hashed(q[0] // 3, 1, seed) * 3]: del s.cur[spot]
    return trim(s.flat().finish(rim=False, border=False))


def cable_cactus(tall=100, seed=0, face=True, c="4a8a5a"):
    s = Lab(150, tall + 60)
    g = tall / 2
    arms = [((0, g * .3), (-30, g * .2), (-34, -g * .35)), ((0, -g * .1), (28, -g * .16), (32, -g * .7))]
    s.tube([(0, g + 10), (0, -g * .8)], c, 14, 11).cut()
    for arm in arms: s.tube(list(arm), c, 8, 7).cut()
    s.tube([(0, g + 6), (0, -g * .8)], c, 14, 11).cut(False)
    for i in range(int(tall / 9)):
        for x in (-7, 0, 6): s.fr(x, g - i * 9 - x % 3 * 2, 2, 4, ramp(c)[1 if x == 6 else 4])
    s.flat()
    for x, y in ((0, -g * .8 - 8), (-34, -g * .35 - 7), (32, -g * .7 - 7)):
        s.box(x - 9, y - 7, 18, 13, "d8d0c4", 2, 2).cut().fr(x - 5, y - 14, 3, 7, "b8b0a0").fr(x + 3, y - 14, 3, 7, "b8b0a0").cut()
    if face: eye(s, -5, -g * .3, 4.4, (.3, .1), "8a5a2a", .3, c); eye(s, 6, -g * .3, 3.6, (.3, .1), "8a5a2a", .2, c); s.flat().fr(-3, -g * .3 + 9, 8, 2, INK).flat()
    return s


def vayb_plane():
    """Uc saatte kodlanan ucak: kanadi klavye, burnu mouse, pilotu kulaklikli."""
    s = Lab(250, 150)
    s.poly([(-86, -10), (-108, -46), (-88, -46), (-62, -14)], "c8703a", 3).cut().poly([(-98, 2), (-116, -4), (-112, 8), (-88, 10)], "a85a34", 2).cut()
    s.poly([(-98, -8), (-60, -20), (40, -22), (72, -10), (78, 6), (62, 22), (-30, 26), (-88, 10)], "d07a3e", 5).grain("8a4a34", .2, 9, 3).dither().cut()
    s.fr(-56, -2, 94, 4, "f0d8a0").text(-28, 6, "v0.0.1", "5a2a2a").flat()
    s.poly([(4, -22), (14, -44), (34, -44), (50, -20)], "8ab8c8", 3).cut()
    s.ball(-10, -40, 15, 16, "d8a07a").cut().poly([(-26, -42), (-24, -56), (-8, -62), (6, -54), (5, -48), (-10, -52)], "4a3a6a", 3).cut()
    s.tube([(-18, -44), (-16, -60), (-4, -64), (4, -52)], "2c3048", 2.4).cut().ball(-12, -40, 6, 8, "5ac0c8").cut()
    eye(s, 2, -42, 4, (.5, 0), "3f9a7a"); s.flat().fr(-2, -33, 9, 2, INK).fr(0, -33, 5, 1, "f8f0e0").flat()
    s.poly([(-34, 4), (30, 4), (10, 36), (-56, 36)], "b8b4c0", 3).cut()
    for j in range(3):
        for i in range(8): s.fr(-32 + i * 7 - j * 7, 9 + j * 8, 5, 5, "e8e4ec" if hashed(i, j, 3) > .14 else "c85a4a")
    s.flat()
    s.ball(80, -1, 7, 9, "d8d4e0").cut().ball(88, -26, 2.6, 21, "e8dcc0", .12, .4).ball(88, 24, 2.6, 21, "e8dcc0", -.12, .4).cut(False).ball(87, -1, 4, 4, "c85a4a").cut()
    for x in (-20, 26): s.fl(x, 26, x + 2, 42, "4a4458", 3).ball(x + 2, 46, 7, 7, "3a3648").cut()
    return s


def mirage(sc, x, y, haze):
    """Serap: veri merkezi. Satirlari kayar, altinda yansimasi titrer."""
    page = Image.new("RGBA", (300, 230))
    for i, (u, tall) in enumerate(((40, 96), (84, 120), (128, 134), (172, 128), (216, 112), (256, 90))):
        s = Lab(48, tall + 8); s.box(-20, -tall / 2, 40, tall, "4a5a8a", 2, 0).cut()
        for j in range(int(tall / 10) - 1):
            s.fr(-16, -tall / 2 + 6 + j * 10, 32, 6, "1f2a4a")
            for k in range(6):
                if hashed(j, k, i) > .4: s.fr(-14 + k * 5, -tall / 2 + 8 + j * 10, 3, 2, "8af0f0" if hashed(j, k, i + 9) > .3 else "f0a0c8")
        im = done(s.flat()); page.paste(im, (u - 20, 140 - im.height), im)
    low = page.crop((0, 44, 300, 140)).transpose(Image.FLIP_TOP_BOTTOM)
    page.paste(low, (0, 142), low)
    out = Image.new("RGBA", page.size)
    for v in range(230):
        k = 1 if v < 118 else 1 + (v - 118) / 14
        if v > 142 and v % 5 == 0 or 60 < v < 142 and v % 17 == 0: continue
        out.paste(page.crop((0, v, 300, v + 1)), (int(math.sin(v * .21) * 1.3 * k + math.sin(v * .57) * .7 * k), v))
    a = out.getchannel("A"); fade = Image.new("L", (1, 230)); fade.putdata([255 if v < 140 else int(255 * max(0, 1 - (v - 140) / 84)) for v in range(230)])
    out.putalpha(ImageChops.multiply(a, steps(fade.resize(a.size), 6)))
    sc.put(out, x, y, haze)


def dune(sc, y0, amp, seed, c, haze=0.0, tall=300, sink=60, ripple=.15):
    """Kumul: sirtin sola bakan yuzu aydinlik, saga bakani golgede, uzerinde ruzgar cizgisi."""
    def crest(x):
        side = max(0, 1 - abs(x - W / 2) / 430)
        return y0 + sink * side ** 1.3 - amp * (.55 * math.sin(x * .0082 + seed) + .3 * math.sin(x * .019 + seed * 2.1) + .15 * math.sin(x * .041 + seed * .7))
    salt = int(seed * 10)
    im = Image.new("RGBA", (W, tall)); px = im.load(); top0 = int(min(crest(x) for x in range(0, W, 4))) - 2
    for x in range(W):
        top = crest(x); slope = (crest(x + 4) - crest(x - 4)) / 8
        for y in range(max(0, int(top)), min(H, top0 + tall)):
            deep = y - top
            d = .60 - slope * 1.15 * max(.25, 1 - deep / 130) - deep / 640 + ripple * math.sin((deep + 10 * noise(x / 46, y / 30, salt)) / 3.1 + x * .02) * min(1, deep / 26)
            if deep < 3: d += .24
            px[x, y - top0] = shade(c, d + (hashed(x, y, salt) > .992) * .4, x, y, .18) + (255,)
    a = im.getchannel("A")
    body = im.convert("RGB")
    box = (0, top0, W, top0 + tall)
    if haze: body = Image.blend(body, sc.air.crop(box), haze)
    sc.im.paste(body, (0, top0), a)
    return crest


def shimmer(sc, y0, y1, power=2.0):
    """Sicak hava: satirlar yana kayar."""
    old = sc.im.copy()
    for y in range(y0, y1):
        k = power * math.sin(math.pi * (y - y0) / (y1 - y0))
        d = int(round(k * math.sin(y * .29) + k * .6 * math.sin(y * .83)))
        if d: sc.im.paste(old.crop((max(0, d), y, min(W, W + d), y + 1)), (max(0, -d), y))


def col():
    sc = Scene(W, H, 44)
    sc.sky([(0, "5a3c66"), (150, "74465e"), (340, "8e5450"), (560, "a4683f"), (760, "ab7244"), (930, "9a6244"), (1080, "7a4a42"), (1250, "54303c"), (1380, "3a2030")], 54, 22, 4)
    sc.glow(744, 640, 400, "f0c070", .46, .9)
    sc.disc(744, 640, 84, "f0d8a0", "d88a50", .14)
    for y in range(612, 726, 17): sc.band("a86a44", y, y + 14, 1.5, y, 20, 9, 2, .12)
    for i, (y, c) in enumerate(((210, "a0607a"), (360, "b06a58"), (520, "b87a4c"), (820, "c08a58"))): sc.band(c, y, y + 170, .62, 90 + i, 60, 6, 5, .46, .5)
    sc.air = sc.im.copy()
    # Uzak masa daglar: hepsi ust uste ekran karti
    kinds = (("5a5480", "7ad08a", ""), ("8a4048", "e8c860", ""), ("4a7480", "e07a9a", "RTX 9099"), ("a09a98", "c85a4a", ""), ("4f7a54", "8ad0d8", "4090 TL"), ("6a4a7a", "e8a050", ""))
    cards = {w: [done(card(w, 2 if w < 220 else 3, c, q, i, n)) for i, (c, q, n) in enumerate(kinds)] for w in (150, 206, 262)}
    small = [im.resize((int(im.width * .5), int(im.height * .5)), Image.NEAREST) for im in cards[206] + cards[150][:3]]
    def stack_(x, y, widths, haze, seed, light=None, shadow=.45, kit=None):
        """Kartlari ust uste dizer; acikta kalan omuza kum birikir. Her kartin (sol, sag, ust) yerini dondurur."""
        spots = []
        for i, w in enumerate(widths):
            pick = (i * 5 + seed) % 6 if not kit else int(hashed(i, 1, seed) * len(kit))
            im = kit[pick] if kit else cards[w][pick]
            if hashed(i, 2, seed) > .5 and pick not in (2, 4) and not kit: im = im.transpose(Image.FLIP_LEFT_RIGHT)   # yazili kart ters donmez
            u = x + (hashed(i, 3, seed) - .5) * (30 if not kit else 14)
            sc.put(im, u, y, haze, shadow, light=light)
            y -= int(im.height * .80)
            spots.append((u - im.width / 2 + 8, u + im.width / 2 - 8, y - im.height * .02))
        if not kit:
            for (a, b, top), over in zip(spots, spots[1:] + [(9999, 9999, 0)]):
                for u, v in ((a, min(b, over[0])), (max(a, over[1]), b)):
                    if v - u > 16:
                        sc.put(mound(v - u + 4, min(15, (v - u) * .26), seed=seed), (u + v) / 2, top + 13, haze, light=light)
        return spots
    for x, n, k, q in ((40, 15, .70, 1), (140, 11, .68, 2), (236, 7, .68, 3), (930, 14, .72, 4), (826, 9, .69, 5), (318, 4, .78, 6), (704, 5, .73, 7)): stack_(x, 1140, [0] * n, k, q, None, 0, small)
    dune(sc, 1090, 26, 2.2, "a8744c", .55, 260, 24, .08)
    mirage(sc, 268, 1106, .50)
    shimmer(sc, 780, 1130, 3.2)
    sc.band("d09a68", 960, 1120, .6, 97, 46, 7, 5, .32, .2)
    dune(sc, 1140, 30, 4.4, "a86e48", .30, 260, 34, .11)

    warm = ("e8b898", .55)
    # Sol sutun kaya: karttan peribacasi
    a = stack_(66, 1330, (262, 262, 206, 262, 206, 206, 150, 206, 150, 150), .09, 11, warm)
    def plant(im, x, y, haze, wide):
        sc.put(im, x, y, haze, .3, light=warm); sc.put(mound(wide, wide * .17), x + 2, y + 3, haze, light=warm)
    plant(done(cable_cactus(84, 1)), a[3][1] - 26, a[3][2] + 14, .10, 66)
    plant(done(cable_cactus(64, 2, True, "5a8a4a")), 40, a[9][2] + 14, .16, 76)
    # Sag: mantar kaya, tepesinde dengede duran genis kart
    b = stack_(908, 1340, (262, 262, 206, 150, 150, 150, 262), .09, 14, warm)
    plant(done(cable_cactus(104, 3, True, "4a8a6a")), b[1][0] + 30, b[1][2] + 14, .10, 74)
    s = Lab(90, 130)
    s.poly([(-4, -10), (4, -10), (9, 60), (-9, 60)], "8a6a5a", 2).cut()
    for i in range(8): s.ball(math.cos(i * .785 + .2) * 26, -14 + math.sin(i * .785 + .2) * 26, 13, 6, "c8a070", i * .785 + .2, .3).cut()
    s.ball(0, -14, 7, 7, "a84a3a").cut()
    sc.put(done(s), 938, b[6][2] + 14, .15, light=warm)
    # Raftan dokulen kum
    for x, a, b in ((206, 1010, 1215), (772, 1080, 1215)):
        im = Image.new("RGBA", (30, b - a)); px = im.load()
        for j in range(b - a):
            for i in range(30):
                u = abs(i - 15) / (5 + 9 * j / (b - a))
                if u < 1 and hashed(i, j // 3, x) > .1 + .5 * j / (b - a) + u * .2: px[i, j] = ramp("c89260")[2 + int(hashed(i // 2, j // 7, x) * 3)] + (255,)
        sc.put(im, x, b, .08)
    # Ucak: arkasinda kod izi
    for i in range(26):
        x = 128 - i * 7
        sc.put(puff(5 + i // 5, "c09a90", 2, 4), x, 412 + math.sin(i * .5) * 5, min(.9, .3 + i * .024), foot=False)
    sc.put(turn(done(vayb_plane()), 5), 216, 470, .10, light=("e8c0a0", .4))
    s = Lab(130, 54); s.poly([(-56, -14), (56, -18), (54, 14), (-58, 18)], "d8c8a8", 2).cut().text(1, -10, "%100 VAYB", "7a2a3a").text(1, 2, "TEST YOK", "7a2a3a").flat()
    sc.put(done(s), 62, 440, .14, light=("e8c0a0", .4))
    for x, y, f in ((700, 330, 0), (742, 356, 1), (842, 310, 0), (330, 610, 1)):
        s = Lab(56, 30); c = "3a2436"
        s.poly([(0, 2), (-12, -8), (-24, -5), (-12, -2)], c, 1).poly([(0, 2), (12, -8), (24, -5), (12, -2)], c, 1).ball(0, 1, 6, 3, c).cut()
        sc.put(done(s), x, y, .34)
    # On kumullar ve gomulu isler
    top = dune(sc, 1212, 24, 1.1, "9a6244", .06, 200, 34)
    sc.put(done(post_sign(["STOK YOK"], "c8a878", "6a2a34", 40)), 296, 1240, .05, .3, light=warm)
    s = Lab(120, 90)
    s.tube([(-26, -8), (-44, -14), (-50, -30)], "c8b898", 6, 2).tube([(26, -8), (44, -14), (50, -30)], "c8b898", 6, 2).cut()
    s.poly([(-29, -26), (29, -26), (32, 4), (17, 14), (14, 34), (-14, 34), (-17, 14), (-32, 4)], "d0c0a0", 4).grain("9a7a50", .25, 7, 2).cut()
    s.fe(-14, -5, 9, 10, INK).fe(14, -5, 9, 10, INK).fr(-2, 9, 5, 7, INK).fr(-13, -6, 3, 3, "ff6a4a").fr(16, -6, 3, 3, "ff6a4a")
    for i in range(5): s.fr(-11 + i * 5, 25, 2, 9, INK)
    sc.put(done(s.flat()), 700, 1252, .05, .3, light=warm)
    sc.put(done(post_sign(["SERAP:", "VRAM"], "c8a878", "6a2a34", 34)), 640, 1236, .10, .3, light=warm)
    dune(sc, 1272, 20, 3.3, "74463a", .0, 140, 10)
    sc.put(done(cable_cactus(56, 5)), 40, 1300, .0, light=("a87860", .7)); sc.put(mound(80, 14, "74463a"), 42, 1304); sc.put(turn(cards[206][2], 24), 930, 1346, .0, light=("a87860", .7))
    dune(sc, 1330, 14, 5.1, "5a3434", .0, 90, 0)
    cloud_belly(sc, 61)
    sc.settle("3a2030", .18, .10).calm("5a3638", .38).edge("341c2c", .36)
    sc.accents = ("4a8a5a", "8ad0d8", "7ac08a", "e8c860", "d87a9a", "d07a3e", "f0e0b0", "c85a4a")
    return sc


def cloud_belly(sc, seed):
    """Bulutun alti: pembe topaklar ve asagi sarkan kablo kokleri."""
    rng = random.Random(seed)
    def low(x): return 84 * min(1, max(0, abs(x - W / 2) - 90) / 400) ** 1.2 - 14
    for i in range(30):
        x = rng.choice((rng.uniform(0, 310), rng.uniform(690, W))); y = low(x) + 8
        tall = rng.uniform(40, 190) * min(1, abs(x - W / 2) / 420); c = rng.choice(("4a5a9a", "8a4a7a", "3a2c50", "4a8a8a"))
        s = Lab(56, int(tall) + 30); g = tall / 2; k = rng.uniform(-9, 9)
        s.tube([(0, -g - 8), (k, -g * .4), (-k, g * .3), (k * .4, g)], c, 2.6, 1.8).cut()
        if i % 3 == 0: s.box(k * .4 - 5, g - 3, 11, 9, "c8c0cc", 2).fr(k * .4 - 3, g + 6, 2, 5, "d8c060").fr(k * .4 + 3, g + 6, 2, 5, "d8c060").cut()
        im = done(s); sc.put(im, x, y + im.height - 12, .24)
    sc.bank([(x, low(x) - 34) for x in range(-20, W + 40, 70)], "8a5a9a", 34, seed, 3, .10, .5, (1, 2, 3))
    sc.bank([(x, low(x) - 60) for x in range(-20, W + 40, 70)], "b878a8", 30, seed + 1, 2, .05, .4, (2, 3, 4))


# ---------------------------------------------------------------- 5. bulut esyalari

PEN = "4a5a9a"


def sketch(kind, seed=0, w=46):
    """Kahramanin calinmis cizimleri: cocuksu, tek kalem, bantla tutturulmus."""
    s = Lab(w + 16, 74)
    s.box(-w / 2, -26, w, 54, "dcd2c0", 1, 0).cut()
    r = "c0504a"
    def ring(x, y, a, b, c):
        for i in range(30): s.fr(x + math.cos(i * .21) * a, y + math.sin(i * .21) * b, 1, 1, c)
    if kind == 0: ring(0, -12, 5, 5, PEN); s.fl(0, -7, 0, 8, PEN).fl(-9, -4, 9, -1, PEN).fl(0, 8, -6, 19, PEN).fl(0, 8, 6, 19, PEN).fr(-2, -13, 1, 2, PEN).fr(2, -13, 1, 2, PEN).fl(-2, -9, 2, -9, PEN)
    elif kind == 1: s.fl(-12, 0, 0, -13, r).fl(0, -13, 13, 0, r).fl(-11, 0, -11, 18, PEN).fl(12, 0, 12, 18, PEN).fl(-11, 18, 12, 18, PEN).fl(-3, 18, -3, 8, PEN).fl(-3, 8, 4, 8, PEN).fl(4, 8, 4, 18, PEN); ring(14, -17, 4, 4, "c89a3a")
    elif kind == 2:
        ring(0, 0, 9, 9, "c89a3a"); [s.fl(math.cos(i * .785) * 12, math.sin(i * .785) * 12, math.cos(i * .785) * 17, math.sin(i * .785) * 17, "c89a3a") for i in range(8)]
        s.fr(-4, -3, 2, 2, PEN).fr(3, -3, 2, 2, PEN).fl(-4, 3, 0, 5, PEN).fl(0, 5, 4, 3, PEN)
    elif kind == 3: ring(0, 2, 11, 9, PEN); s.fl(-10, -3, -9, -14, PEN).fl(-9, -14, -3, -7, PEN).fl(10, -3, 9, -14, PEN).fl(9, -14, 3, -7, PEN).fr(-5, 0, 2, 2, PEN).fr(4, 0, 2, 2, PEN).fr(0, 4, 2, 1, r).fl(-16, 2, -9, 4, PEN).fl(16, 2, 9, 4, PEN).fl(-16, 7, -9, 6, PEN).fl(16, 7, 9, 6, PEN)
    elif kind == 4:
        # Bes parmakli el: elle cizilmis, sayisi dogru
        for i, (x, tall) in enumerate(((-9, 13), (-4, 18), (1, 19), (6, 16))): s.fl(x - 2, 0, x - 2, -tall, PEN).fl(x + 2, 0, x + 2, -tall, PEN).fl(x - 2, -tall, x + 2, -tall, PEN)
        s.fl(-11, 0, -9, 16, PEN).fl(-9, 16, 7, 16, PEN).fl(7, 16, 9, 6, PEN).fl(9, 6, 16, -3, PEN).fl(8, 0, 13, -6, PEN).fl(13, -6, 16, -3, PEN)
    elif kind == 5: s.fl(0, 19, 0, 0, "4a8a5a").fl(0, 10, 7, 5, "4a8a5a"); [ring(math.cos(i * 1.257) * 6, -7 + math.sin(i * 1.257) * 6, 3, 3, r) for i in range(5)]; s.fr(-1, -8, 3, 3, "c89a3a")
    elif kind == 6: s.fl(0, 14, -13, 0, r).fl(0, 14, 13, 0, r).fl(-13, 0, -13, -6, r).fl(13, 0, 13, -6, r).fl(-13, -6, -7, -11, r).fl(13, -6, 7, -11, r).fl(-7, -11, 0, -4, r).fl(7, -11, 0, -4, r).text(1, -3, "ANNE", PEN)
    else: ring(0, -2, 13, 8, PEN); s.fl(12, -2, 19, -9, PEN).fl(19, -9, 19, 5, PEN).fl(19, 5, 12, -2, PEN).fr(-7, -5, 2, 2, PEN).fl(-3, -7, -1, 3, PEN); ring(-17, -14, 2, 2, PEN); ring(-14, -20, 1, 1, PEN)
    s.flat()
    s.poly([(-9, -31), (9, -29), (8, -22), (-10, -24)], "c8b880", 1).cut(False, True)
    return s


def pillar(tall, c="4a4480", led="5fd8e0", seed=0):
    """Sunucu kabini sutunu: baslikli, kaideli."""
    s = Lab(118, tall + 20)
    y = -tall / 2
    s.box(-34, y + 26, 68, tall - 50, c, 3, 0).dither(.12).cut()
    for i in range(int((tall - 66) / 15)):
        v = y + 34 + i * 15; k = hashed(i, 0, seed)
        s.fr(-28, v, 56, 12, "1c1836").fr(-28, v, 56, 1, "0e0a20")
        if k > .86: s.fr(-26, v + 2, 52, 8, "2a2450").fr(-20, v + 5, 40, 1, "5a5490")
        else:
            for j in range(3): s.fr(-24, v + 3 + j * 3, 22, 1, "3f3a6a")
            for j in range(7):
                q = hashed(i, j + 1, seed)
                if q > .44: s.fr(2 + j * 4, v + 4, 2, 2, led if q > .62 else ("e070b0" if q > .5 else "e8b84a"))
                if hashed(i, j + 9, seed) > .6: s.fr(2 + j * 4, v + 8, 2, 1, "6a64a0")
    s.flat()
    s.box(-46, y + 12, 92, 16, mix(c, "c8a0d8", .22), 3).cut().box(-52, y, 104, 13, mix(c, "c8a0d8", .32), 3, 2).cut()
    for x in (-44, 43): s.ball(x, y + 22, 9, 9, mix(c, "c8a0d8", .3), 0, .3).cut().ball(x, y + 22, 4, 4, "241c44", 0, .5).cut()
    s.box(-44, tall / 2 - 26, 88, 13, mix(c, "c8a0d8", .22), 3).cut().box(-52, tall / 2 - 14, 104, 14, mix(c, "c8a0d8", .3), 3).cut()
    return s


def big_face():
    """Ana Model'in kendisi. Gozleri kulenin iki yaninda kalsin diye yuz cok genistir; ortasi bostur."""
    s = Lab(800, 720)
    c = "8078b4"
    # Tac: kafanin egrisine oturur
    def brow(x): return 20 - 272 * math.sqrt(max(0, 1 - (x / 350) ** 2))
    for i in range(7):
        x = (i - 3) * 72; y = brow(x); lean = (i - 3) * 9; tall = 62 + (10 if i % 2 else 0)
        s.poly([(x - 33, y + 26), (x - 30, y - 8), (x - 9 + lean * .7, y - tall * .7), (x + lean, y - tall), (x + 9 + lean * .7, y - tall * .7), (x + 30, y - 8), (x + 33, y + 26)], "b8863a", 5).cut().ball(x + lean, y - tall - 4, 10, 10, "5ac8d8").cut()
    s.ball(0, 20, 350, 272, c).dither(.18).cut()
    # Sag yani maske: altindan sunucu cikar
    s.ball(0, 20, 350, 272, "3a3470").dither(.18)
    for (x, y), v in list(s.cur.items()):
        if x - 400 < 168 + 16 * (hashed(0, y // 22, 5) > .5) + 26 * (hashed(1, y // 40, 6) > .5): del s.cur[x, y]
    panel = set(s.cur)
    s.cut(False)
    for i in range(150):
        x, y = 200 + int(hashed(i, 1, 5) * 16) * 9, -170 + int(hashed(i, 2, 5) * 40) * 9
        if (x + 400, y + 360) in panel and (x + 407, y + 367) in panel: s.fr(x, y, 5, 5, ("5fe0f0", "3a7a9a", "2a5a8a", "e070b0")[i % 4])
    s.flat()
    s.tube([(x, brow(x) + 16) for x in range(-248, 249, 31)], "b8863a", 13).cut()
    for i in range(8): s.ball(-217 + i * 62, brow(-217 + i * 62) + 16, 6, 6, ("e05a9a", "5ac8d8")[i % 2]).cut()
    # Goz cukurlari
    s.ball(-236, -30, 90, 84, "5a5290", 0, .7).ball(236, -26, 74, 74, "2c2658", 0, .7).flat()
    for x, y, r, lid, look in ((-236, -30, 72, .10, (.34, .30)), (236, -26, 63, .46, (-.40, .34))):
        eye(s, x, y, r, look, "b04ae0", lid, "6a62a4", "d8d0ec")
        s.flat()
        u, v = x + look[0] * r * .34, y + look[1] * r * .34
        for i in range(26):
            a = i * .2417
            s.fl(u + math.cos(a) * r * .34, v + math.sin(a) * r * .34, u + math.cos(a) * r * .56, v + math.sin(a) * r * .56, "e08af0" if i % 2 else "7a3ab0", 2)
        s.fe(u, v, r * .30, r * .32, INK).fe(u, v, r * .12, r * .13, "f0d8ff").fr(u - r * .42, v - r * .46, r * .24, r * .24, "ffffff").flat()
        if lid > .3:
            for px, py, a, b in s._span(x - r - 2, y - r - 2, x + r + 2, y - r + r * 2 * lid * .82):
                if ((a - x) / (r + 1)) ** 2 + ((b - y) / (r + 1)) ** 2 <= 1: s._put(px, py, "6a62a4" if b < y - r + r * 2 * lid * .82 - 4 else INK, .5 if b < y - r + r * 2 * lid * .82 - 4 else None)
            s.flat()
    # Kaslar
    s.poly([(-330, -118), (-250, -146), (-160, -128), (-158, -108), (-250, -122), (-326, -96)], "5a3a9a", 6).cut()
    s.poly([(150, -112), (240, -132), (322, -98), (318, -78), (240, -108), (152, -92)], "5a3a9a", 6).cut()
    # Siritmanin yalniz uclari bulutun ustunde kalir
    s.fp([(-262, 84), (-248, 76), (-170, 156), (-60, 200), (60, 200), (170, 156), (252, 70), (266, 80), (206, 196), (0, 262), (-200, 196)], INK)
    for i in range(22):
        k = -1 + 2 * (i + .5) / 22; x = k * 246
        top = 200 - 122 * abs(k) ** 2.1; tall = 40 * (1 - abs(k) ** 3) + 6
        s.fp([(x - 9, top), (x + 9, top - 4 * k), (x + 8, top + tall), (x - 8, top + tall)], "d0c8d8" if i % 5 else "a89ab0")
    return s.flat()


def tapinak():
    sc = Scene(W, H, 55)
    sc.sky([(0, "140e30"), (200, "20174a"), (430, "33225f"), (650, "4a2f72"), (840, "643c80"), (1010, "704a8c"), (1180, "54498c"), (1380, "342e68")], 56, 26, 5)
    pen = ImageDraw.Draw(sc.im); rng = sc.rng
    for i in range(150):
        x, y = rng.randrange(W), rng.randrange(0, 620)
        pen.rectangle([x, y, x + (i % 11 == 0), y + (i % 11 == 0)], fill=rgb(("8a80c0", "5fb0c8", "b080c0")[i % 3]))
    sc.glow(W / 2, 300, 560, "9a5ad8", .34, .8)
    sc.air = sc.im.copy()
    face = done(big_face(), False)
    sc.put(face, W / 2, 640, .34)
    sc.glow(259, 312, 190, "d070f0", .50); sc.glow(731, 316, 170, "d070f0", .40)
    for i, (y, c) in enumerate(((560, "8a5aa8"), (760, "a06ab0"), (930, "6a7ac0"))): sc.band(c, y, y + 190, .62, 110 + i, 76, 3.6, 5, .44, .4)
    # Yuzu yari orten bulutlar: ortada alcak, yanlarda yuksek
    sc.bank([(-30, 434), (120, 486), (250, 520), (380, 556), (500, 566), (620, 556), (740, 522), (870, 486), (1020, 430)], "7a4f94", 44, 1, 4, .16, .55, (1, 2, 3))
    sc.bank([(-30, 518), (120, 566), (260, 594), (400, 618), (600, 618), (740, 594), (880, 562), (1020, 512)], "9a62a4", 40, 2, 4, .22, .5, (1, 2, 3))
    sc.air = Image.blend(sc.air, sc.im, .4)

    posts = [done(pillar(t, c, l, i)) for i, (t, c, l) in enumerate(((420, "4a4480", "5fd8e0"), (360, "54407c", "f08ac0"), (520, "3f4a84", "5fd8e0"), (300, "4a4480", "8ae89a")))]
    papers = [done(sketch(k)) for k in range(8)]
    def root(x, y, n, spread, haze, seed):
        """Bulutun altina inen kablo kokleri."""
        r2 = random.Random(seed)
        for i in range(n):
            u, tall, k = x + r2.uniform(-spread, spread), r2.uniform(50, 170), r2.uniform(-16, 16)
            s = Lab(80, int(tall) + 20); g = tall / 2
            s.tube([(0, -g), (k, -g * .4), (-k * .5, g * .2), (k, g)], r2.choice(("4a5a9a", "7a3f74", "2a2448", "3f7a88")), 3.2, 1.4).cut()
            im = done(s); sc.put(im, u, y + im.height, haze)
    # Uzak sutunlar
    for i, (x, y, k) in enumerate(((330, 1240, .66), (404, 1290, .78), (586, 1290, .78), (664, 1230, .66), (150, 1170, .52), (848, 1160, .52))): sc.put(posts[(i + 1) % 4], x, y, k)
    sc.band("a070b0", 1040, 1240, .7, 116, 56, 5, 5, .32, .2)
    # Ust kat: kenarlarda ikinci sira
    root(70, 742, 9, 120, .2, 3); root(930, 716, 9, 110, .2, 4)
    sc.put(posts[1], 58, 728, .16, .3); sc.put(posts[3], 940, 700, .16, .3); sc.put(posts[3], 172, 742, .24, .3)
    sc.put(papers[4], 58, 560, .12, .3); sc.put(turn(papers[2], 6), 944, 552, .12, .3); sc.put(turn(papers[6], -5), 172, 600, .18, .3); sc.put(turn(papers[1], -4), 60, 640, .12, .3)
    sc.bank([(-40, 716), (60, 702), (170, 716), (262, 742)], "a86aa8", 38, 5, 4, .12, .5, (1, 2, 3)); sc.bank([(804, 724), (900, 692), (1020, 684)], "a86aa8", 38, 6, 4, .12, .5, (1, 2, 3))
    # Alt kat
    root(90, 1290, 8, 100, .1, 7); root(900, 1290, 8, 100, .1, 8)
    sc.put(posts[1], 306, 1320, .22, .3); sc.put(posts[0], 706, 1310, .22, .3)
    sc.put(posts[2], 206, 1330, .10, .4); sc.put(posts[2].transpose(Image.FLIP_LEFT_RIGHT), 806, 1320, .10, .4)
    sc.put(posts[2], 60, 1330, .05, .4); sc.put(posts[2], 934, 1320, .05, .4)
    # Kiris ve alinlik
    s = Lab(330, 120)
    s.poly([(-150, -8), (0, -52), (150, -8)], "6a5a9c", 5).cut().poly([(-112, -13), (0, -44), (112, -13)], "2c2456", 3).cut()
    eye(s, 0, -24, 11, (.3, .2), "b04ae0", .2, "5a4a8a"); s.flat()
    s.box(-156, -8, 312, 26, "5a4f94", 3).cut().text(1, 0, "VERİN BİZDE", "8ae0e8").flat()
    for i in range(11): s.fr(-148 + i * 28, 12, 14, 4, "e070b0" if i % 3 else "5fd8e0")
    beam = done(s.flat())
    sc.put(beam, 134, 818, .08, .4)
    s = Lab(330, 70); s.box(-120, -14, 240, 28, "5a4f94", 3).cut().text(1, -4, "ÇİZİMİN BİZDE", "f0a0c8").flat()
    for i in range(9): s.fr(-112 + i * 27, 7, 13, 4, "5fd8e0" if i % 3 else "e070b0")
    sc.put(done(s.flat()), 870, 808, .08, .4)
    for x, y, k, a in ((206, 1010, 0, 4), (62, 1040, 3, -5), (206, 1120, 7, -3), (62, 1170, 5, 6), (306, 1110, 1, 0), (806, 980, 6, -4), (934, 960, 4, 5), (806, 1100, 2, 3), (934, 1090, 0, -6), (706, 1090, 5, 4), (934, 1210, 7, 2), (206, 1236, 2, 5), (806, 1220, 3, -4)):
        sc.put(turn(papers[k], a), x, y + 34, .06, .4)
    # Ipe dizili ve ucusan kagitlar
    for x, y, k, a in ((318, 800, 5, 22), (690, 860, 0, -28), (742, 660, 3, 14), (300, 668, 7, -18), (664, 742, 1, 34)): sc.put(turn(papers[k], a), x, y, .22)
    sc.bank([(-40, 1240), (60, 1222), (190, 1236), (300, 1262), (420, 1300)], "b070a8", 42, 9, 4, .08, .5, (1, 2, 3)); sc.bank([(580, 1300), (690, 1262), (800, 1236), (930, 1216), (1030, 1230)], "b070a8", 42, 10, 4, .08, .5, (1, 2, 3))
    sc.bank([(-40, 1310), (160, 1300), (340, 1322), (500, 1330), (660, 1322), (840, 1300), (1030, 1310)], "5a78b0", 38, 11, 3, .05, .6, (1, 2, 3))
    sc.settle("1c1440", .13, .06).calm("2a2050", .36).edge("180f38", .36)
    sc.accents = ("5fe0f0", "f08ac0", "e08af0", "8ae89a", "dcd2c0", "c89a3a", "ffffff", "b04ae0")
    return sc


# ---------------------------------------------------------------- on plan: yalniz iki kenar, koyu siluet

def chain(s, x, y0, y1, c, r=4):
    """Zincir: bir bakla yandan, bir bakla onden."""
    y, i = y0, 0
    while y < y1:
        if i % 2: s.rod(x, y, x, y + r * 1.7, c, r * .42)
        else:
            s.ball(x, y + r, r, r * 1.35, c, 0, .3).cut().fe(x, y + r, r * .4, r * .7, INK).flat()
        s.cut(); y += r * 1.9; i += 1
    return s


def side_strip(side, theme, seed):
    """130x1650 kenar seridi. x: 0 dis kenar, 120 en ic nokta (tasima icin ayrilmis)."""
    s = Lab(130, NEAR)
    rng = random.Random(seed)
    def fx(u): return (u - 65) * (1 if side < 0 else -1)
    def fy(y): return y - NEAR / 2
    c, c2, hot = theme["c"], theme["c2"], theme["hot"]
    kind = theme["kind"]
    if kind == "iskele":
        for x in (16, 58): s.box(fx(x) - 5, fy(0), 10, NEAR, c, 2, 0).grain("5a3428", .4, 9, x).cut()
        for i in range(11):
            y = i * 152 + (0 if side < 0 else 60)
            s.fl(fx(16), fy(y), fx(58), fy(y + 76), c2, 4).fl(fx(58), fy(y + 76), fx(16), fy(y + 152), c2, 4).cut()
            s.box(min(fx(4), fx(70)), fy(y) - 4, 66, 8, c, 2, 0).cut()
            for x in (16, 58): bolt(s, fx(x) - 1, fy(y) - 1)
            s.flat()
            if i % 4 == 1: s.box(min(fx(0), fx(92)), fy(y) - 12, 92, 9, "4a3634", 2, 0).cut()
        chain(s, fx(96), fy(210), fy(420), c, 5); s.ball(fx(96), fy(446), 20, 20, c2, 0, .2).cut().ball(fx(96), fy(446), 9, 9, INK, 0, .8).cut()
        chain(s, fx(88), fy(980), fy(1130), c, 4); s.tube([(fx(88), fy(1130)), (fx(88), fy(1160)), (fx(76), fy(1172)), (fx(70), fy(1160))], c, 4).cut()
    elif kind == "boru":
        for x, r, y0, y1 in ((14, 17, 0, 700), (14, 17, 940, NEAR), (48, 9, 300, 1240)):
            s.rod(fx(x), fy(y0 - 30), fx(x), fy(y1), c, r).grain("4a5a34", .34, 9, x).cut()
            for y in range(int(y0) + 60, int(y1) - 20, 170): s.box(fx(x) - r - 4, fy(y), r * 2 + 8, 14, c2, 3, 2).cut()
            if y1 < NEAR: s.tube([(fx(x), fy(y1)), (fx(x + 14), fy(y1 + 24)), (fx(x + 36), fy(y1 + 26))], c, r).cut().rod(fx(x + 40), fy(y1 + 30), fx(x + 40), fy(y1 + 66), hot, 3, 2).ball(fx(x + 40), fy(y1 + 72), 5, 7, hot).cut()
        for i in range(16):
            y = i * 108 + rng.uniform(-30, 30); tall = rng.uniform(40, 120)
            s.tube([(fx(rng.uniform(4, 40)), fy(y)), (fx(rng.uniform(40, 70)), fy(y + tall * .5)), (fx(rng.uniform(56, 88)), fy(y + tall))], c2, 3.6, 1.6).cut()
            if i % 3 == 0: s.ball(fx(70), fy(y + tall * .4), 13, 8, c2).cut()
    elif kind == "cip":
        s.box(fx(10) - 14, fy(0), 28, NEAR, c, 3, 0).dither(.2).cut()
        for i in range(int(NEAR / 33)):
            y = i * 33 + 8
            s.poly([(fx(22), fy(y)), (fx(46), fy(y)), (fx(58), fy(y + 8)), (fx(58), fy(y + 20)), (fx(48), fy(y + 20)), (fx(46), fy(y + 11)), (fx(22), fy(y + 11))], c2, 2)
        s.cut()
        for y0, y1, x, k in ((120, 760, 74, 0), (520, 1240, 84, 1), (1000, 1640, 70, 2)):
            pts = [(fx(x + 9 * math.sin(j * .9 + k)), fy(y0 + (y1 - y0) * j / 12)) for j in range(13)]
            s.tube([(fx(20), fy(y0 - 30))] + pts + [(fx(20), fy(y1 + 30))], ("2a2448", "3a2a4a", "24304a")[k], 4).cut()
        for i, y in enumerate((300, 880, 1420)):
            s.box(min(fx(20), fx(92)), fy(y), 72, 46, c, 3, 2).cut().ball(fx(56), fy(y + 23), 18, 18, INK, 0, .8).cut()
            for j in range(5): s.fl(fx(56), fy(y + 23), fx(56) + math.cos(j * 1.257 + i) * 15, fy(y + 23) + math.sin(j * 1.257 + i) * 15, c2, 4)
            s.flat().fr(fx(82) - 2, fy(y + 6), 4, 4, hot).flat()
    elif kind == "kablo":
        s.box(fx(8) - 10, fy(0), 20, NEAR, c, 2, 0).grain("7a5038", .3, 9, 1).cut()
        for i in range(int(NEAR / 60)): s.box(fx(8) - 6, fy(i * 60 + 12), 12, 34, INK, 1, 2).cut(False)
        for k in range(5):
            y0, x, tall = k * 330 + rng.uniform(0, 90), rng.uniform(46, 78), rng.uniform(210, 330)
            pts = [(fx(x * min(1, j / 3 + .2) + 10 * math.sin(j * 1.1 + k)), fy(y0 + tall * j / 10)) for j in range(11)]
            s.tube(pts, (c, c2, "4a2a3a")[k % 3], 6, 4).cut()
            u, v = pts[-1]
            s.box(u - 10, v, 20, 16, "7a6a62", 2, 3).cut().fr(u - 6, v + 16, 3, 9, "8a7a5a").fr(u + 4, v + 16, 3, 9, "8a7a5a").cut()
            s.tube([(fx(4), fy(y0 + 150)), (fx(40), fy(y0 + 190)), (fx(44), fy(y0 + 260)), (fx(4), fy(y0 + 310))], c2, 4).cut()
    else:
        for k in range(3): s.tube([(fx(8 + k * 13 + 5 * math.sin(j * .7 + k * 2)), fy(NEAR * j / 26)) for j in range(27)], (c, c2, "2a2458")[k], 5).cut()
        for i in range(12): s.box(min(fx(0), fx(46)), fy(i * 141 + 40), 46, 10, "5a4a8a", 2, 1).cut()
        chain(s, fx(74), fy(0), fy(300), c2, 5); chain(s, fx(74), fy(820), fy(1130), c2, 5)
        for y in (318, 1148): s.box(fx(74) - 15, fy(y), 30, 36, c, 3, 2).cut().fr(fx(74) - 9, fy(y + 8), 18, 3, hot).fr(fx(74) - 9, fy(y + 16), 12, 3, "e070b0").flat()
    return s.finish(border=True)


NEARS = {"hurdalik": dict(kind="iskele", c="4a3a44", c2="38283a", hot="e0a050", dark="1c1220"), "bataklik": dict(kind="boru", c="33483c", c2="263a34", hot="7ab850", dark="0c1a18"),
         "sehir": dict(kind="cip", c="2c2a50", c2="4a4c70", hot="ff8ad0", dark="0e0c24"), "col": dict(kind="kablo", c="5a3a3a", c2="6a4438", hot="e0a050", dark="24121e"),
         "tapinak": dict(kind="demet", c="3f3670", c2="4a4080", hot="5fe0f0", dark="140e30")}


def near(name):
    """Oyuncuya en yakin serit: golgede kaldigi icin koyulasir, ortasi bostur."""
    page = Image.new("RGBA", (W, NEAR))
    theme = NEARS[name]
    for side, x in ((-1, 0), (1, W - 130)):
        im = side_strip(side, theme, 7 if side < 0 else 8)
        body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb(theme["dark"])), .42)
        body.putalpha(im.getchannel("A")); page.paste(body, (x, 0), body)
    return page


ZONES = {"hurdalik": hurdalik, "bataklik": bataklik, "sehir": sehir, "col": col, "tapinak": tapinak}


def draw(name):
    os.makedirs(OUT, exist_ok=True)
    sc = ZONES[name]()
    sc.finish(accents=sc.accents).save(os.path.join(OUT, f"sky_{name}.png"), optimize=True)
    near(name).save(os.path.join(OUT, f"near_{name}.png"), optimize=True)
    return name


if __name__ == "__main__":
    picks = [z for z in ZONES if len(sys.argv) < 2 or z in sys.argv[1:]]
    with multiprocessing.Pool(min(4, len(picks))) as pool:
        for name in pool.imap_unordered(draw, picks): print(name)
