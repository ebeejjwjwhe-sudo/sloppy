# Kozmetikleri ve kasa gosterisinin ucubelerini uretir:  python -X utf8 tools/build_skins.py [ad...]
# Karakter skini = build_cast.py'deki asil cizim + renk tablosu (PAINT) + ustune/altina eklenen parcalar.
# Karakter sayfasi: asil sayfanin satirlari alt alta PHASES kez tekrarlanir (her tekrar bir hareket karesi).
# Imlec, priz, aksesuar: yan yana PHASES kare. Katalog: scripts/skin_catalog.gd
import math
import os
import sys
from multiprocessing import Pool
from PIL import Image
import build_cast as bc
from build_cast import (BLUE, BROWN, GREEN, GREY, INK, LEAF, NAVY, ORANGE, PAPER, PINK, PURPLE, RED, RUST, SKIN, SLATE,
                        STEEL, TAN, TEAL, WALK, WHITE, WOOD, YELLOW, Sheet, dead_eye, eye, grin, shout, stache, swirl)

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites")

# ---------------------------------------------------------------- karakter skinleri

_rgb = bc.rgb
PAINT, OVER, UNDER = {}, [None], [None]
PAD = 28


def painted(c):
    return _rgb(PAINT.get(c, c))


class Costume(Sheet):
    """Asil cizim bitince parcalari ekleyen tuval. Sapka sigsin diye her yandan paylidir."""

    def __init__(self, w, h):
        super().__init__(w + PAD, h + PAD)

    def finish(self, border=2):
        paint = dict(PAINT)
        PAINT.clear()   # Ek parcalar kendi rengiyle cizilir.
        if UNDER[0]:
            top, self.base = self.base, Image.new("RGBA", (self.w, self.h))
            UNDER[0](self)
            self.base.alpha_composite(top)
        if OVER[0]:
            OVER[0](self)
        PAINT.update(paint)
        return super().finish(border)


# Hareket: her kozmetik PHASES karelik bir dongudur. T[0] o anki kare; karakterin pozundan (f) bagimsizdir.
PHASES = 6
T = [0]


def w(amp, k=0.0):
    """Dongude bir kez salinan tam sayi: k (0-1) gecikmedir."""
    return round(amp * math.sin(math.tau * (T[0] / PHASES + k)))


def limb(s, x, y, dx, dy, c, width=4, amp=3, k=0.0):
    """Dokunac, bant, solucan: dalga kokten uca yurur. Ucun yerini dondurur."""
    size = math.hypot(dx, dy); nx, ny = -dy / size, dx / size
    last = (x, y); n = max(4, round(size / 3))
    for i in range(1, n + 1):
        u = i / n; off = amp * u * math.sin(math.tau * (T[0] / PHASES + k - u * .8))
        spot = (x + dx * u + nx * off, y + dy * u + ny * off)
        s.l(*last, *spot, c, max(2, round(width * (1 - u * .55)))); last = spot
    return last


def peek(s, x, y, r, k=0.0, white=WHITE):
    """Etrafa bakinan goz."""
    return eye(s, x, y, r, w(r * .45, k), w(r * .3, k + .25), white=white)


def orbit(rx, ry, k=0.0):
    a = math.tau * (T[0] / PHASES + k)
    return rx * math.cos(a), ry * math.sin(a)


def rise(i, count, span):
    """Yukselen (buhar) ya da dusen (kar, damla) parcanin aldigi yol."""
    return (T[0] / PHASES + i / count) % 1.0 * span


def brain(s, x, y, rx, ry, c=PINK, line="c4567c"):
    k = w(1)
    s.e(x - rx * .45, y, rx * .6 + k, ry, c).e(x + rx * .45, y, rx * .6 + k, ry, c).e(x, y - 1, rx * .7, ry + k, c).cut()
    s.l(x, y - ry + 2, x, y + ry - 2, line)
    for side in (-1, 1): s.l(x + side * rx * .3, y - ry * .3, x + side * rx * .75, y - ry * .5, line).l(x + side * rx * .3, y + ry * .4, x + side * rx * .8, y + ry * .2, line)
    return s.flat()


def fangs(s, x, y, width, size, c=WHITE, step=5):
    """Bir sira ucgen dis; size eksi ise yukari bakar."""
    for i in range(int(width // step)): s.p([(x + i * step, y), (x + i * step + step - 1, y), (x + i * step + step / 2 - .5, y + size)], c)
    return s


def bob(f, walk=4):
    return -abs(WALK[f % 4]) if f < walk else 0


def zombi(s, f):
    b = bob(f)
    brain(s, 1, -14 + b, 7, 4)
    s.l(-9, 3 + b, -4, 6 + b, INK).l(-8, 2 + b, -8, 6 + b, INK).l(-6, 3 + b, -6, 7 + b, INK).r(5, 1 + b, 2, 4 + w(2), RED).flat()
    x, y = orbit(15, 5)
    s.e(x, y - 17, 2, 2, INK).r(x - 2, y - 20 + T[0] % 2, 5, 1, STEEL).flat()


def vampir(s, f):
    b = bob(f)
    s.p([(-8, -10 + b), (-3, -12 + b), (0, -8 + b), (3, -12 + b), (8, -10 + b), (5, -15 + b), (-5, -15 + b)], INK).flat()
    s.p([(-4, 4 + b), (-1, 4 + b), (-3, 9 + b)], WHITE).p([(3, 4 + b), (6, 4 + b), (5, 9 + b)], WHITE).cut(True, False)
    s.r(-3, 9 + b + rise(0, 1, 7), 2, 2, RED).flat()


def yarasa(s, f):
    k = w(6)
    for side in (-1, 1):
        s.p([(side * 6, 0), (side * 22, -10 + k), (side * 26, 3 + k), (side * 18, 1 + k // 2), (side * 14, 8), (side * 9, 4)], "3b2352")
    s.cut()


def kaplica(s, f):
    if f == 5:
        return
    b = bob(f)
    for i in range(3):
        up = rise(i, 3, 12); s.e(-12 + i * 12 + w(2, i / 3), -25 - up + b, 3 - up / 6, 3 - up / 6, STEEL)
    s.flat()
    s.e(0, -20 + b, 11, 5, WHITE).e(3, -25 + b, 7, 5, WHITE).cut().l(-6, -20 + b, 7, -22 + b, "bcd8ee", 2).flat()
    k = b + w(2)
    s.e(0, 14 + b, 27, 7, YELLOW).cut()
    s.e(-22, 6 + k, 6, 6, YELLOW).cut().r(-30, 6 + k, 5, 2 + T[0] % 2, ORANGE).cut().r(-25, 3 + k, 2, 2, INK).flat()


def dondurmaci(s, f):
    b = bob(f); k = w(2)
    s.p([(15, -26 + b), (27, -26 + b), (21, -11 + b)], TAN).cut()
    s.r(16, -25 + b, 2, 3 + rise(0, 1, 9), PINK)
    s.e(21, -26 + b, 7, 4, PINK).e(21 + k, -30 + b, 5, 3, PAPER).cut().e(22 + k * 2, -33 + b, 2, 2, RED).cut()
    for i in range(7):
        y = w(1.4, i / 6)
        s.p([(-29 + i * 8, -13 + b), (-21 + i * 8, -13 + b), (-23 + i * 8, -8 + b + y), (-27 + i * 8, -8 + b + y)], RED if i % 2 else WHITE)
    s.cut()


def ordek(s, f):
    b = bob(f); k = w(3)
    s.e(0, -9 + b, 8, 3, YELLOW).e(1 + w(1), -13 + b, 2, 3, YELLOW).cut()
    s.e(0, 5 + b, 4, 1 + max(0, k) * .7, RED).e(0, 3 + b, 5, 2, ORANGE).cut()
    s.p([(-7, 5 + b), (-14, 4 + b - k), (-8, 9 + b)], YELLOW).p([(7, 5 + b), (14, 4 + b - k), (8, 9 + b)], YELLOW).cut()


def korsan(s, f):
    b = bob(f)
    limb(s, 9, -18 + b, 14, -10, RED, 5, 4); s.cut()
    s.p([(-15, -9 + b), (15, -9 + b), (12, -17 + b), (4, -23 + b), (-4, -23 + b), (-12, -17 + b)], INK).cut()
    s.e(0, -16 + b, 3, 3, WHITE).r(-1, -14 + b + max(0, w(1)), 3, 3, WHITE).r(-2, -17 + b, 1, 1, INK).r(1, -17 + b, 1, 1, INK).r(-14, -10 + b, 28, 1, YELLOW).flat()
    if f != 4:
        s.e(-4, -3 + b, 4, 4, INK).l(-8, -6 + b, 8, -8 + b, INK).flat()


def ressam(s, f):
    b = bob(f)
    for x, y, wide, h in ((-21, -27, 42, 4), (-21, 20, 42, 5), (-21, -27, 4, 51), (17, -27, 4, 51)):
        s.r(x, y + b, wide, h, "d9a33a")
    s.cut()
    s.e(3, -29 + b, 13, 5, RED).e(6 + w(1), -34 + b, 2, 2, RED).cut()
    stache(s, 0, -12 + b + w(1), 6).flat()
    x, y = orbit(4, 7)
    s.l(27 + x * .5, 9 + y + b, 21 + x, -4 + y + b, WOOD, 2).cut().e(20 + x, -6 + y + b, 3, 3, (RED, BLUE, GREEN)[T[0] // 2]).cut()


def yilan(s, f):
    k = WALK[f % 4]; out = w(3)
    for i, (x, y) in enumerate(((10, -8), (10, 0), (10, 8), (-7, -4), (-7, 4), (6, 4))):
        s.r(x - 1, y + w(1, i / 6), 3, 3, YELLOW)
    s.flat()
    s.l(0, 6, 0, 11 + k + out, RED, 2).l(0, 11 + k + out, -3 + w(1), 15 + k + out, RED).l(0, 11 + k + out, 3 + w(1), 15 + k + out, RED).cut()
    limb(s, -2, 22, -14, 4, GREEN, 4, 4); s.cut()


def piyango(s, f):
    b = bob(f); g = w(2)
    for i in range(9):
        s.e(-23 + i * 6, -20 + b, 2.5, 2.5, YELLOW if (i + T[0]) % 3 else RED)
    s.cut()
    s.p([(0, -36 - g + b), (3, -29 + b), (10 + g, -29 + b), (5, -25 + b), (7 + g, -19 + b), (0, -23 + b), (-7 - g, -19 + b), (-5, -25 + b), (-10 - g, -29 + b), (-3, -29 + b)], YELLOW).cut()
    for i in range(4):
        s.r(-22 + i * 14, -30 + rise(i * 3 % 4, 4, 48), 3, 3, (PINK, GREEN, BLUE, ORANGE)[i])
    s.flat()


def palyaco(s, f):
    if f == 0:
        return
    for side in (-1, 1):
        s.e(side * 20 + w(1), -10 + w(2, .2), 7, 6, ORANGE).e(side * 24, -4 + w(2), 5, 5, ORANGE).e(side * 17, -17 + w(2, .5), 6, 5, ORANGE)
    s.cut()
    r = 5 + w(1)
    s.e(0, 1, r, r, RED).cut().r(-2, -2, 2, 2, WHITE).flat()


def mum(s, f):
    b = -abs(WALK[f % 4]); k = w(3)
    s.r(-1, -19 + b, 2, 6, INK).flat()
    s.p([(-5, -20 + b), (5, -20 + b), (3 + k, -28 + b), (k, -34 + b + w(1, .3)), (-3 + k, -28 + b)], ORANGE).cut()
    s.p([(-2, -21 + b), (2, -21 + b), (k, -28 + b)], YELLOW).flat()
    for i in range(3):
        s.l(-9, 6 + i * 4 + b, 4, 1 + i * 4 + b, RED, 2)
    s.flat()
    s.r(-9, -12 + b, 3, 5 + rise(0, 1, 9), WHITE).r(5, -12 + b, 3, 4 + rise(1, 2, 7), WHITE).cut()


def hayalet(s, f):
    k = WALK[f] + w(2); d = w(4)
    s.e(-9, -27 + k, 9, 3, YELLOW).e(-9, -27 + k, 6, 1, INK).cut()
    s.l(-12, 14, -12 + d // 2, 20, STEEL, 2).e(-12 + d, 24, 4, 4, SLATE).cut()


def buz(s, f):
    for i in range(6):
        s.p([(-23 + i * 9, 18), (-17 + i * 9, 18), (-20 + i * 9, 25 + w(1.5, i / 6))], "bff0ff")
    s.cut()
    s.r(-25, -11, 50, 3, WHITE).e(-14, -10, 6, 3, WHITE).e(8, -10, 8, 4, WHITE).cut()
    for i in range(5): s.r(-26 + i * 13 + w(2, i / 5), -34 + rise(i * 2 % 5, 5, 58), 2, 2, WHITE)
    s.flat()


def head_of(f):
    """build_cast.intern kafasinin o karedeki kaymasi."""
    return (bob(f) if f < 4 else 0) - (2 if f == 4 else 0) + (2 if f in (5, 6) else 0)


def fanus(s, f):
    h = head_of(f); x, y = orbit(22, 6)
    s.r(-15, -10 + h, 4, 9, ORANGE).cut()
    if y < 0: s.e(x, y - 14, 4, 4, YELLOW).cut()
    s.e(-1, -12 + h, 17, 15, "bfe6f2").cut()


def astronot(s, f):
    h = head_of(f); x, y = orbit(22, 6)
    s.l(-13, -17 + h, -9, -23 + h, WHITE, 2).r(8, -26 + h, 1, 6, STEEL).e(8, -27 + h, 2, 2, RED if T[0] % 2 else YELLOW).flat()
    s.r(-5, 4 + bob(f), 4, 3, RED).r(0, 4 + bob(f), 3, 3, BLUE).flat()
    if y >= 0: s.e(x, y - 14, 4, 4, YELLOW).cut().l(x - 6, y - 13, x + 5, y - 15, ORANGE).flat()


def kolili(s, f):
    h = head_of(f); k = w(4)
    for i in range(3): s.r(-10 + i * 8, -25 + h - abs(w(9, i / 6)), 4, 3, WHITE)
    s.cut()
    s.p([(-14, -21 + h), (-21, -24 + h - k), (-13, -25 + h)], TAN).p([(12, -21 + h), (20, -24 + h - k), (12, -25 + h)], TAN).cut()
    s.r(-14, -22 + h, 27, 21, "cf9a5c").cut().r(-3, -22 + h, 5, 6, "ecd9a0").flat()
    if f == 6:
        s.r(-9, -12 + h, 6, 1, INK).r(2, -12 + h, 6, 1, INK)
    elif f in (4, 5):
        s.l(-9, -15 + h, -4, -12 + h, INK, 2).l(8, -15 + h, 3, -12 + h, INK, 2)
    else:
        s.r(-8 + w(1), -15 + h, 3, 4, INK).r(3 + w(1), -15 + h, 3, 4, INK)
    s.l(-6, -7 + h, 0, -5 + h, INK, 2).l(0, -5 + h, 5, -8 + h, INK, 2).flat()


def ninja(s, f):
    h = head_of(f)
    limb(s, -11, -17 + h, -20, 7, "a52c26", 5, 5, .35); s.cut()
    limb(s, -11, -18 + h, -24, -5, RED, 6, 6); s.cut()
    s.r(-13, -20 + h, 25, 4, RED).cut().r(-2, -20 + h, 6, 4, STEEL).r(-2 + T[0], -20 + h, 1, 4, WHITE).flat()


def ari(s, f):
    s.r(-12, 5, 24, 1, INK)
    for side in (-1, 1):
        s.l(side * 4, -18, side * 9 + w(2), -25, INK, 2).e(side * 9 + w(2), -26 + w(1, .3), 2, 2, YELLOW)
    s.cut()
    s.p([(-3, 17), (3, 17), (w(3), 26)], INK).flat()


def ari_kanat(s, f):
    k = 5 if T[0] % 2 else 0
    for side in (-1, 1):
        s.e(side * 17, 2 - k, 9, 5, "cfeffa").e(side * 15, 8 - k, 6, 4, "cfeffa")
    s.cut()


def guvercin(s, f):
    k = max(0, w(2))
    s.p([(-3, -7), (5, -7), (1, k)], ORANGE).cut().r(-2, -8, 6, 2, WHITE).flat()
    s.e(-6, 3, 4, 2, "57b89a").e(6, 3, 4, 2, "9a6cc9").flat()
    s.r(15, 2 + w(3), 13, 9, PAPER).cut().l(15, 2 + w(3), 21, 7 + w(3), RED).l(21, 7 + w(3), 27, 2 + w(3), RED).flat()


def guvercin_kanat(s, f):
    k = w(7)
    for side in (-1, 1):
        s.p([(side * 8, 3), (side * 26, -4 + k), (side * 28, 3 + k), (side * 23, 6 + k), (side * 17, 9 + k // 2), (side * 9, 12)], "8f96a8")
    s.cut()


def faks(s, f):
    s.r(-12, -17, 24, 5, SLATE).cut().r(-8, -16, 3, 2, "8dff8a" if T[0] % 3 else RED).r(4, -16, 5, 2, INK).flat()
    long = 9 + T[0] * 2
    s.r(-7, 0, 14, long, WHITE).cut()
    for i in range(long // 2 - 1):
        s.r(-5, 2 + i * 2, 9 - (i * 5 + 1) % 6, 1, GREY)
    s.flat()


def dayi_h(f):
    return (1 if f in (1, 3) else 0) + (-2 if f in (5, 6) else 0)


def plaj(s, f):
    h, b = dayi_h(f), 1 if f in (1, 3) else 0
    for x, y in ((-10, -3), (-7, 5), (9, 1), (8, 9), (-12, 3)):
        s.r(x, y + b, 3, 1, YELLOW).r(x + 1, y - 1 + b, 1, 3, YELLOW)
    s.flat()
    s.e(2, -27 + h, 20, 4, "ecd08a").e(1, -31 + h, 11, 7, "ecd08a").cut().r(-10, -30 + h, 23, 3, RED).flat()
    limb(s, -10, -29 + h, -13, 6, RED, 4, 4); s.cut()
    s.r(-4, -23 + h, 7, 5, INK).r(5, -23 + h, 7, 5, INK).r(-10, -23 + h, 22, 1, INK).r(-3 + T[0] % 5, -22 + h, 2, 2, WHITE).r(6 + T[0] % 5, -22 + h, 2, 2, WHITE).flat()
    # Omuzdaki yengec
    s.e(-15, -11 + b, 5, 3, RED).cut()
    for side in (-1, 1): s.e(-15 + side * 7, -15 + b + w(2, side * .25), 2.5, 2.5, RED)
    s.cut().r(-17, -13 + b, 1, 2, INK).r(-13, -13 + b, 1, 2, INK).flat()


def robodayi(s, f):
    h = dayi_h(f)
    s.r(-5, -24 + h, 18, 6, INK).cut().r(1 + w(5), -22 + h, 5, 2, "ff3b3b").flat()
    s.r(-9, -15 + h, 2, 2, SLATE).r(-7, -12 + h, 2, 2, SLATE).l(-4, -36 + h, -8, -43 + h, STEEL, 2).e(-8, -44 + h, 2, 2, RED if T[0] % 2 else YELLOW).cut()
    if T[0] in (1, 2):
        s.l(-12, -15 + h, -17, -18 + h, YELLOW).l(-17, -18 + h, -16, -13 + h, YELLOW).l(-16, -13 + h, -22, -15 + h, YELLOW).flat()


def noel(s, f):
    h, b = dayi_h(f), 1 if f in (1, 3) else 0; k = w(3)
    s.r(-4, -8 + b, 5, 17, WHITE).cut()
    if f not in (5, 6):
        s.p([(-7, -14 + h), (11, -14 + h), (9 + w(1), -4 + h), (3 + w(2), 1 + h), (-4, -4 + h)], WHITE).cut()
        stache(s, 4, -14 + h, 8, STEEL).r(1, -9 + h, 6, 1, RED).flat()
    s.p([(-12, -26 + h), (13, -26 + h), (4, -37 + h), (-13, -41 + h + k // 2), (-18 + k, -33 + h)], RED).cut()
    s.e(-18 + k, -31 + h + abs(k) // 2, 4, 4, WHITE).e(-10, -25 + h, 5, 4, WHITE).e(0, -26 + h, 7, 4, WHITE).e(10, -25 + h, 5, 4, WHITE).cut()
    for i in range(6): s.r(-38 + i * 14 + w(2, i / 6), -42 + rise(i * 5 % 6, 6, 80), 2, 2, WHITE)
    s.flat()


# -------------------- ucube robotlar

def ahtapot(s, f):
    h = head_of(f); c = "8154b8"
    for i in range(5): limb(s, -11 + i * 5, -9 + h, (i - 2) * 2.5, 17, c, 5, 4, i / 5)
    s.cut()
    s.e(-1, -19 + h, 16, 13, c).cut()
    for x, y in ((-10, -25), (6, -28), (11, -21), (-3, -30)): s.e(x, y + h, 2, 1.5, "b48ae0")
    s.flat()
    if f == 6: s.r(-10, -16 + h, 7, 2, INK).r(2, -16 + h, 7, 2, INK).flat()
    else: peek(s, -7, -17 + h, 5); peek(s, 5, -17 + h, 4, .4, YELLOW); s.flat()


def tekgoz(s, f):
    h = head_of(f)
    limb(s, -12, -10 + h, -16, 5, "e0937c", 5, 5); s.cut()
    s.e(0, -14 + h, 17, 16, "fff7ee").cut()
    for side in (-1, 1): s.l(side * 15, -17 + h, side * 10, -20 + h, RED).l(side * 14, -8 + h, side * 9, -6 + h, RED).l(side * 10, -6 + h, side * 7, -2 + h, RED)
    s.flat()
    if f == 6: s.e(0, -14 + h, 17, 16, "e0937c").cut().r(-13, -12 + h, 26, 2, INK).flat(); return
    x, y = orbit(4, 3); r = 5 if f in (4, 5) else 8
    s.e(x, y - 14 + h, 10, 10, INK).e(x, y - 14 + h, 9, 9, TEAL).e(x, y - 14 + h, r - 2, r - 2, INK).r(x - 5, y - 19 + h, 4, 4, WHITE).flat()


def solucan(s, f):
    h = head_of(f)
    for i in range(5):
        x, y = limb(s, -9 + i * 4.5, -15 + h, (i - 2) * 3, -15 - i % 2 * 4, (PINK, "e0937c")[i % 2], 5, 5, i / 5); s.cut()
        s.r(x - 1, y, 1, 2, INK).r(x + 2, y, 1, 2, INK).flat()
    s.r(-13, -18 + h, 25, 18, STEEL).cut().r(-13, -13 + h, 25, 10, RED).flat()
    if f == 6: s.r(-7, -9 + h, 4, 1, WHITE).r(3, -9 + h, 4, 1, WHITE).flat()
    else: s.r(-8, -11 + h, 5, 5, WHITE).r(3, -11 + h, 5, 5, WHITE).r(-7 + w(1), -10 + h, 3, 3, INK).r(4 + w(1), -10 + h, 3, 3, INK).l(-4, -5 + h, 4, -5 + h, WHITE).flat()


def kavanoz_beyin(s, f):
    s.e(0, -11, 15, 13, "bfeedd").cut()
    brain(s, 0, -15, 10, 6)
    for i in range(3): s.e(-10 + i * 10, -2 - rise(i, 3, 18), 1.5, 1.5, WHITE)
    s.flat()
    if f == 2: s.r(-8, -7, 6, 2, INK).r(3, -7, 6, 2, INK); grin(s, 0, -1, 6, 2)
    else: peek(s, -5, -5, 4); peek(s, 6, -5, 3, .5, YELLOW)
    s.flat().r(-13, 1, 26, 4, SLATE).cut()


def medusa_kol(s, f):
    for i in range(6): limb(s, -13 + i * 5, 12, (i - 2.5) * 2, 22 - i % 2 * 5, (PINK, "c79af0")[i % 2], 4, 5, i / 6)
    s.cut()


def medusa(s, f):
    k = w(1.5)
    s.e(0, -14, 18 + k, 13 - k, PINK).cut()
    for i in range(6): s.e(-15 + i * 6, -3 + w(1.5, i / 6), 4, 4, "f7c3dc")
    s.cut()
    s.e(-9, -20, 4, 2, WHITE).e(9, -22, 2, 2, WHITE).flat()
    if f in (2, 3): shout(s, 0, -7, 5, 4); eye(s, -7, -14, 4); eye(s, 7, -14, 4)
    else: peek(s, -7, -13, 4); peek(s, 7, -13, 4); s.r(-2, -8, 5, 1, INK)
    s.flat()


def melek_kanat(s, f):
    for i, (y, long) in enumerate(((-20, 24), (-4, 30), (12, 24))):
        k = w(5, i / 3)
        for side in (-1, 1): s.p([(side * 5, y + 5), (side * long, y - 7 + k), (side * (long + 3), y + k), (side * (long - 8), y + 8 + k // 2), (side * 8, y + 11)], (WHITE, PAPER, WHITE)[i])
        s.cut()
        for side in (-1, 1): peek(s, side * (long - 9), y + 1 + k // 2, 3, i / 3)
        s.flat()


def melek(s, f):
    s.e(0, -11, 11, 11, "ffe9b8").cut()
    if f == 2: shout(s, 0, -11, 8, 7)
    else: x, y = orbit(2, 2); s.e(0, -11, 8, 7, INK).e(0, -11, 7, 6, WHITE).e(x, y - 11, 4, 4, BLUE).e(x, y - 11, 2, 2, INK)
    s.flat()
    for i in range(24): x, y = math.cos(math.tau * i / 24), math.sin(math.tau * i / 24); s.r(x * 25 - 1, y * 8 - 12, 3, 3, YELLOW) if y > -.3 or abs(x) > .5 else None
    s.cut()
    for i in range(6):
        a = math.tau * (i + T[0] / PHASES) / 6; x, y = 25 * math.cos(a), 8 * math.sin(a) - 11
        if math.sin(a) > -.3 or abs(math.cos(a)) > .5: s.e(x, y, 4, 4, INK).e(x, y, 3, 3, WHITE).r(x - 1, y - 1, 2, 2, RED)
    s.flat()


def kalamar(s, f):
    h = dayi_h(f); c = "5f9e74"
    for i in range(6): limb(s, -5 + i * 3.6, -13 + h, (i - 2) * 1.8, 17 - i % 2 * 4, (c, "7fc08f")[i % 2], 4, 4, i / 6)
    s.cut()
    for x, k in ((-7, 0), (2, .3), (11, .6)): peek(s, x, -30 + h, 3, k, YELLOW)
    s.flat()


def mantar(s, f):
    h, b = dayi_h(f), 1 if f in (1, 3) else 0; k = w(1.5)
    s.p([(-20 - k, -25 + h), (22 + k, -25 + h), (18, -33 + h), (9, -40 + h - k), (-7, -40 + h - k), (-16, -33 + h)], RED).cut()
    s.r(-14, -25 + h, 30, 3, PAPER).cut()
    for x, y, r in ((-9, -33, 4), (4, -36, 3), (12, -30, 3), (-1, -29, 2)): s.e(x, y + h, r, r, WHITE)
    s.flat()
    for x, y, r, d in ((-17, -5, 5, 0), (-12, 3, 4, .3), (9, 10, 4, .6)): s.r(x - 1, y + b, 3, 5, PAPER).e(x, y + b, r + w(1, d), 3, PURPLE).cut()
    for i in range(6): s.r(-24 + i * 10 + w(3, i / 6), -20 - rise(i * 5 % 6, 6, 26) + h, 2, 2, "c8e86a")
    s.flat()


def cift_kafa(s, f):
    b = 1 if f in (1, 3) else 0
    x, y = limb(s, -12, -6 + b, -13, -14, SKIN, 8, 5); s.cut()
    y -= 5
    s.e(x, y, 10, 9, SKIN).cut().e(x + 3, y + 1, 3, 3, "e8936a").flat()
    peek(s, x - 4, y - 3, 3); peek(s, x + 4, y - 3, 2, .5, YELLOW)
    if T[0] % 3: shout(s, x, y + 5, 4, 2 + T[0] % 3)
    else: s.r(x - 4, y + 5, 8, 1, INK)
    s.flat().e(x, y - 8, 9, 3, RED).r(x + 6, y - 7, 6, 2, RED).cut()


# -------------------- ucube dusmanlar

def karinagiz(s, f):
    b = bob(f); k = 5 + w(3)
    s.e(0, 7 + b, 10, k + 2, "5c2f73").cut().e(0, 7 + b, 8, k, "7a1526").flat()
    fangs(s, -7, 7 - k + b, 15, 4); fangs(s, -7, 7 + k + b, 15, -4); s.flat()
    limb(s, 2, 8 + b, 5, 14, RED, 5, 4); s.cut()
    peek(s, 0, -14 + b, 3, .3, YELLOW); s.flat()


def sapgoz(s, f):
    b = bob(f)
    for i, (dx, dy) in enumerate(((-15, -14), (0, -20), (15, -13))):
        x, y = limb(s, (i - 1) * 4, -8 + b, dx, dy, "5a8f34", 4, 4, i / 3); s.cut()
        peek(s, x, y, 4 + (i == 1), i / 3, (WHITE, YELLOW, WHITE)[i]); s.cut(True, False)
    s.r(4, 6 + b, 2, 3 + rise(0, 1, 8), "c8e86a").flat()


def sumuk(s, f):
    b = bob(f); c = "9ad04a"
    if f == 5:
        for i in range(3): s.e(-12 + i * 12, 8 - rise(i, 3, 14), 2, 2, c)
        s.cut(); return
    # Gobekte yutulmus kilcik
    x = w(3)
    s.l(-9 + x, 10 + b, 6 + x, 10 + b, WHITE, 2).p([(6 + x, 6 + b), (13 + x, 10 + b), (6 + x, 14 + b)], WHITE)
    for i in range(3): s.l(-6 + i * 4 + x, 6 + b, -6 + i * 4 + x, 14 + b, WHITE)
    s.r(8 + x, 9 + b, 2, 2, INK).flat()
    s.e(0, -20 + b, 12, 4, c)
    for i in range(6): s.r(-11 + i * 4, -20 + b, 3, 5 + abs(w(7, i / 6)), c)
    s.cut()
    for i in range(3): s.e(-15 + i * 15, 26 - rise(i, 3, 26) + b, 2.5, 2.5, "d6f08a")
    s.cut()


def salyangoz(s, f):
    b = bob(f); c = "c27a3f"
    s.e(-4, 25, 34 + w(2), 3, "bfe88a").cut()
    s.e(-10, -21 + b, 19, 15, c).cut()
    for i in range(30):
        a = i * .5 + T[0] * math.tau / PHASES; r = 13 * (1 - i / 32)
        s.r(-10 + r * math.cos(a) - 1, -21 + b + r * .8 * math.sin(a) - 1, 2, 2, "6d3a1c")
    s.flat()
    for i, dx in enumerate((3, 10)):
        x, y = limb(s, 20 + i * 5, -11 + b, dx - 4, -15, "d9b27a", 4, 4, i / 4); s.cut(); peek(s, x, y, 4, i / 3); s.cut(True, False)


def kavanoz(s, f):
    b = bob(f)
    for side in (-1, 1): s.r(side * 14 - 1, -13, 2, 29, "dff6f0")
    s.r(-14, 15, 29, 3, "bfe6dc").cut()
    s.r(-11, -9, 2, 14, WHITE).flat()
    s.r(-13, -18, 27, 5, ORANGE).cut()
    for i in range(4): s.e(-9 + i * 6 + w(1, i / 4), 13 - rise(i * 3 % 4, 4, 23), 1.5, 1.5, "bff0ff")
    s.flat()
    limb(s, 0, 4 + b, 11, 8, "e0937c", 3, 4); s.cut()


def goz_migfer(s, f):
    b = bob(f)
    for i in range(7): a = math.pi * (1.08 + i * .14); limb(s, 11 * math.cos(a), -13 + b + 9 * math.sin(a), 10 * math.cos(a), 9 * math.sin(a), "7a2338", 3, 3, i / 7)
    s.cut()
    s.e(0, -13 + b, 14, 11, "fff3ea").cut()
    s.l(-12, -13 + b, -7, -15 + b, RED).l(12, -11 + b, 7, -10 + b, RED).l(-6, -22 + b, -4, -18 + b, RED)
    x, y = orbit(3, 2)
    s.e(x + 1, y - 13 + b, 7, 7, INK).e(x + 1, y - 13 + b, 6, 6, ORANGE).e(x + 1, y - 13 + b, 2, 5, INK).flat()


def disli(s, f):
    b = bob(f); k = 3 + w(3)
    for i, (x, y) in enumerate(((-18, -14), (-18, 12), (18, -14), (18, 12))): limb(s, x, y + b, 12 if x > 0 else -12, -5 + i % 2 * 9, "a33a6a", 5, 4, i / 4)
    s.cut()
    s.r(-17, -31 + b - k, 34, 8, "a33a6a").cut()
    s.r(-15, -25 + b - k, 30, 4 + k, INK).flat()
    fangs(s, -15, -25 + b - k, 30, 4); fangs(s, -15, -20 + b, 30, -4); s.flat()
    limb(s, 9, -22 + b, 12, 16, RED, 5, 4); s.cut()


def kirkayak(s, f):
    for i in range(6):
        y = -12 + i * 6
        limb(s, 11, y, 10, 3, "7a2f22", 3, 4, i / 6)
        limb(s, -8, y, -10, 3, "7a2f22", 3, 4, i / 6 + .5)
    s.cut()
    for side in (-1, 1):
        limb(s, 1 + side * 4, -20, side * 9, -10, "7a2f22", 3, 3, .25 * side)
        s.l(side * 4, 8, side * (5 - w(2)), 13, YELLOW, 3)
    s.cut()


def etten(s, f):
    b = bob(f)
    for i, dx in enumerate((-9, 1, 10)):
        x, y = limb(s, -14 + i * 14, -17 + b, dx, -11 - i % 2 * 4, "c25a6a", 5, 4, i / 3); s.cut(); peek(s, x, y, 4, i / 3, (YELLOW, WHITE, WHITE)[i]); s.cut(True, False)
    s.l(-23, -8 + b, -17, -3 + b, "8f2f3f").l(-23, -3 + b, -18, -3 + b, "8f2f3f").l(22, -8 + b, 15, -5 + b, "8f2f3f").l(18, -6 + b, 13, -9 + b, "8f2f3f").flat()
    s.r(-20, 12 + b, 40, 4 + abs(w(4)), INK).flat(); fangs(s, -20, 12 + b, 40, 5); s.flat()
    for i, x in enumerate((-15, 3, 14)): s.r(x, 19 + b, 3, 3 + rise(i, 3, 8), "f3b0b8")
    s.cut()


def dokunac_yuz(s, f):
    if f == 0:
        return
    for i in range(7): limb(s, -15 + i * 5, -15 + abs(i - 3), (i - 3) * 4, -13 + abs(i - 3) * 2, ("5a7fb8", "7fa8d8")[i % 2], 5, 5, i / 7)
    s.cut()
    for i, (x, y, r) in enumerate(((0, -13, 4), (-14, 4, 3), (14, 5, 3))): peek(s, x, y, r, i / 3, YELLOW)
    s.flat()
    for i in range(4): limb(s, -7 + i * 5, 14, (i - 1.5) * 2, 9, "5a7fb8", 3, 3, i / 4)
    s.cut()


def goz_kulesi(s, f):
    b = -abs(WALK[f % 4])
    for i, (dx, dy) in enumerate(((-13, -12), (-3, -19), (12, -14))):
        x, y = limb(s, -5 + i * 5, -12 + b, dx, dy, "c25a8a", 4, 4, i / 3); s.cut(); peek(s, x, y, 4, i / 3, (WHITE, YELLOW, WHITE)[i]); s.cut(True, False)
    for i, (x, y) in enumerate(((-7, 11), (0, 12), (6, 10))): s.e(x, y + b, 3, 3, INK).e(x, y + b, 2, 2, YELLOW).r(x - 1 + w(1, i / 3), y - 1 + b, 2, 2, INK)
    s.flat()


def parazit(s, f):
    for i, (x, y, dx, dy) in enumerate(((-8, -10, -14, -6), (-7, 6, -14, 5), (9, 1, 13, -7), (4, 12, 13, 5))):
        tx, ty = limb(s, x, y, dx, dy, PINK, 5, 5, i / 4); s.cut(); s.r(tx - 1, ty - 1, 1, 2, INK).r(tx + 1, ty - 1, 1, 2, INK).flat()
    for x, y in ((-6, -11), (7, 2), (-7, 7)): s.e(x, y, 2 + w(1), 2, INK)
    s.flat()


def agiz_duvar(s, f):
    for i in range(7): limb(s, -21 + i * 7, -9, (i - 3) * 1.5, -17 + i % 2 * 4, ("7a3fa0", "a860c8")[i % 2], 5, 5, i / 7)
    s.cut()
    k = w(3)
    s.r(-19, 4 - max(0, k), 38, 15 + max(0, k), INK).cut(True, False)
    fangs(s, -18, 4 - max(0, k), 36, 6, step=6); fangs(s, -18, 18, 36, -5, step=6); s.flat()
    limb(s, -3, 13, 10, 15, RED, 7, 4); s.cut()


# dosya: (asil sayfa, renk tablosu, ust parca, alt parca)
LOOKS = {
    "roach_normal_zombi": ("roach_normal", {BROWN: "7ba05a", RUST: "4d6b3c", BLUE: "6b5f86", PAPER: "cfc6a8", STEEL: "4a4160"}, zombi, None),
    "roach_fast_vampir": ("roach_fast", {ORANGE: "b9a3d6", TAN: "e6daf2", RED: "2a1c38", RUST: "4b3568", "f8dfa0": "7b5aa6"}, vampir, yarasa),
    "roach_tank_kaplica": ("roach_tank", {"6d5a78": "d98a6a", "4d3f57": "8f4d3a", PAPER: "f3c3a6", NAVY: TEAL, SLATE: "a86248", RED: BLUE}, kaplica, None),
    "roach_carrier_dondurmaci": ("roach_carrier", {"f3e3b0": "f7b6d0", BLUE: "8fe3d2", NAVY: "c2417c", RUST: "a8506e"}, dondurmaci, None),
    "roach_baby_ordek": ("roach_baby", {TAN: YELLOW, BROWN: ORANGE, RUST: ORANGE, BLUE: ORANGE}, ordek, None),
    "roach_sniper_korsan": ("roach_sniper", {"6f8a4a": "a8542c", "4d6233": "6b3320", "8fa866": "cf7d4a", BLUE: "5c6070", STEEL: INK, SLATE: INK}, korsan, None),
    "captcha_ressam": ("captcha", {BLUE: "3c6e71", SLATE: INK, RED: WOOD}, ressam, None),
    "clippy_yilan": ("clippy", {GREY: GREEN, RED: LEAF}, yilan, None),
    "popup_piyango": ("popup", {"ffe14a": "a45be0", RED: "f0397b", GREEN: ORANGE, YELLOW: PINK}, piyango, None),
    "deepfake_palyaco": ("deepfake", {RED: BLUE, SKIN: "fbe3d6"}, palyaco, None),
    "capacitor_mum": ("capacitor", {TEAL: PAPER, STEEL: TAN, "bff0e6": "fff6df", YELLOW: PAPER}, mum, None),
    "null_pointer_hayalet": ("null_pointer", {PURPLE: "dfe9f5", "b48ae0": WHITE, YELLOW: TEAL}, hayalet, None),
    "firewall_buz": ("firewall", {ORANGE: "6cc6ee", YELLOW: "e4fbff", "c25036": "5a9fd8", "7f2f22": "2f6aa6", RED: NAVY}, buz, None),
    "intern_astronot": ("intern", {BLUE: "e8edf5", ORANGE: "dfe4f0", GREEN: "e8edf5", PINK: "dfe4f0", YELLOW: "e8edf5", NAVY: "c9d1e0", WOOD: SLATE, "8dff8a": "7fe9ff", "16302a": "14263f"}, astronot, fanus),
    "intern_kolili": ("intern", {NAVY: "8a5a3a"}, kolili, None),
    "intern_ninja": ("intern", {BLUE: "2d2a3c", ORANGE: "35283a", GREEN: "263438", PINK: "3a2836", YELLOW: "38342a", NAVY: "211d2c", WHITE: "4a465c", "d9ceb2": "35324a", "8dff8a": "ff6a5c", "16302a": "120f1a"}, ninja, None),
    "reply_bot_ari": ("reply_bot", {NAVY: YELLOW, SKIN: "ffd95e", "3a2520": INK, WHITE: "fff6cf", RED: INK}, ari, ari_kanat),
    "reply_bot_guvercin": ("reply_bot", {NAVY: "6f7690", SKIN: "a6acbd", "3a2520": "7d8499", RED: PINK, WHITE: "e8ebf2"}, guvercin, guvercin_kanat),
    "reply_bot_faks": ("reply_bot", {NAVY: "77705f", SKIN: "e2d9bd", "3a2520": "b8ad8c", RED: SLATE}, faks, None),
    "guard_plaj": ("guard", {"8fb4e8": "2fb5a0", NAVY: "f07a4a"}, plaj, None),
    "guard_robodayi": ("guard", {SKIN: "aeb7c8", "e8936a": "8590a6", "8fb4e8": "5c6b8a", NAVY: "39455f", "4a4650": "2b3142"}, robodayi, None),
    "guard_noel": ("guard", {"8fb4e8": RED, NAVY: "a52c26", "4a4650": WHITE}, noel, None),
    "intern_ahtapot": ("intern", {NAVY: "4b2768"}, ahtapot, None),
    "intern_tekgoz": ("intern", {NAVY: "6e1a2a", WHITE: "ffe0d6"}, tekgoz, None),
    "intern_solucan": ("intern", {NAVY: "6b4a2a", WOOD: "7a5030"}, solucan, None),
    "reply_bot_beyin": ("reply_bot", {NAVY: "2f5f58", RED: "8dff8a", GREY: "9ac8bc"}, kavanoz_beyin, None),
    "reply_bot_medusa": ("reply_bot", {NAVY: "7a4fb0", SKIN: "f7c3dc", GREY: "d8b8f0"}, medusa, medusa_kol),
    "reply_bot_melek": ("reply_bot", {NAVY: "f3e3b0", SKIN: "ffe9b8", GREY: YELLOW, INK: "5a4320"}, melek, melek_kanat),
    "guard_kalamar": ("guard", {SKIN: "6fae7a", "e8936a": "4f8a62", "8fb4e8": "4a5f86", "4a4650": "4f8a62"}, kalamar, None),
    "guard_mantar": ("guard", {"8fb4e8": "a9b86a", NAVY: "5f6b3a", SKIN: "e8d6b0", "e8936a": "c9a070"}, mantar, None),
    "guard_ciftkafa": ("guard", {"8fb4e8": "d88a9a", NAVY: "7a3048"}, cift_kafa, None),
    "roach_normal_karinagiz": ("roach_normal", {BROWN: "8f5fb0", RUST: "5c2f73", PAPER: "c9a0dc", BLUE: "3b2352"}, karinagiz, None),
    "roach_fast_sapgoz": ("roach_fast", {ORANGE: "7fc04a", TAN: "c8e86a", RED: "7a3fa0", RUST: "3f6b24", "f8dfa0": "d6f08a"}, sapgoz, None),
    "roach_tank_sumuk": ("roach_tank", {"6d5a78": "6f9a3a", "4d3f57": "44661f", PAPER: "b8dc6a", NAVY: "44661f", SKIN: "8fb84a"}, sumuk, None),
    "roach_carrier_salyangoz": ("roach_carrier", {"f3e3b0": "e0bd84", BLUE: "a86a34", NAVY: "6d3a1c", RUST: "b08a50"}, salyangoz, None),
    "roach_baby_kavanoz": ("roach_baby", {TAN: "f0b8a0", BROWN: "d08a78", RUST: "d08a78"}, kavanoz, None),
    "roach_sniper_tekgoz": ("roach_sniper", {"6f8a4a": "b04a5c", "4d6233": "7a2338", "8fa866": "e08a90", STEEL: "7a2338", BLUE: "5a7a3a"}, goz_migfer, None),
    "captcha_disli": ("captcha", {BLUE: "a33a6a", PAPER: "f3c3cc", SKIN: "a33a6a", SLATE: "7a2338"}, disli, None),
    "clippy_kirkayak": ("clippy", {GREY: "c2553d", RED: "7a2f22"}, kirkayak, None),
    "popup_etten": ("popup", {"ffe14a": "e08a8a", RED: "8f2f3f", GREEN: INK, YELLOW: "8f2f3f", SKIN: "e08a8a"}, etten, None),
    "deepfake_dokunac": ("deepfake", {RED: "5a7fb8", SKIN: "7fa8d8", "3a2520": "2b3a73"}, dokunac_yuz, None),
    "capacitor_gozkulesi": ("capacitor", {TEAL: "a33a6a", "bff0e6": "f0a0c0", YELLOW: "c25a8a", STEEL: "7a2338"}, goz_kulesi, None),
    "null_pointer_parazit": ("null_pointer", {PURPLE: "9fc24a", "b48ae0": "d6f08a", YELLOW: PINK}, parazit, None),
    "firewall_agiz": ("firewall", {ORANGE: "7a3fa0", YELLOW: "c79af0", "c25036": "8f4a78", "7f2f22": "5a2348", WHITE: PAPER}, agiz_duvar, None),
}


def look(name):
    base, paint, over, under = LOOKS[name]
    draw, frames, rows = bc.CAST[base]
    sheet, bc.Sheet, bc.rgb = bc.Sheet, Costume, painted
    lines = []
    for row in range(rows * PHASES):
        T[0], v = divmod(row, rows)
        line = []
        for f in range(frames):
            PAINT.clear(); PAINT.update(paint)
            OVER[0] = (lambda s, f=f: over(s, f)) if over else None
            UNDER[0] = (lambda s, f=f: under(s, f)) if under else None
            line.append(draw(f, v) if rows > 1 else draw(f))
        lines.append(line)
    PAINT.clear()
    bc.Sheet, bc.rgb = sheet, _rgb
    return lines


# ---------------------------------------------------------------- imlecler (24x24, uc sol ustte)

class Grid(Sheet):
    """Sol ustu (0,0) olan tuval."""

    def _pt(self, x, y):
        return (round(x), round(y))


ARROW = [(1, 1), (1, 16), (5, 13), (8, 20), (11, 19), (9, 12), (14, 12)]


def cur_lahmacun():
    s = Grid(24, 24)
    s.p([(1, 1), (6, 20), (19, 8)], ORANGE).cut()
    s.r(12, 12, 2, 3 + rise(0, 1, 6), YELLOW).r(16, 9, 2, 3 + rise(1, 2, 7), YELLOW).cut()
    s.l(6, 20, 19, 9, TAN, 3).cut()
    for i, (x, y, c) in enumerate(((5, 6, RED), (8, 9, LEAF), (7, 13, RED), (12, 9, RED), (10, 13, GREEN), (4, 4, GREEN))): s.r(x, y + (w(1, i / 6) if i else 0), 2, 2, c)
    return s.flat()


def cur_sineklik():
    s = Grid(24, 24)
    s.l(11, 11, 21, 21, WOOD, 2).cut()
    s.p([(1, 4), (5, 1), (13, 8), (8, 13)], RED).cut()
    for i in range(3): s.l(4 + i * 3, 4 + i * 2, 5 + i * 2, 5 + i * 2, INK)
    s.r(5, 7, 1, 1, INK).r(7, 4, 1, 1, INK).r(9, 9, 1, 1, INK).flat()
    x, y = orbit(4, 3)
    return s.r(17 + x, 5 + y, 3, 2, INK).r(16 + x + T[0] % 2 * 2, 3 + y, 3, 1, STEEL).flat()


def cur_erimis():
    s = Grid(24, 24); k = w(1.5)
    s.p([(1, 1), (1, 13), (14, 13)], PINK).e(8, 17, 7.5 + k * .5, 4, PINK).r(3, 11, 3, 6, PINK).r(8, 11, 4, 5, PINK).cut()
    s.r(3, 5 + k, 1, 5, WHITE).r(5 + k, 17, 4, 1, WHITE).e(18, 14 + rise(0, 1, 8), 1.5, 1.5, PINK).r(12, 13 + rise(1, 2, 6), 2, 3, PINK)
    return s.flat()


def cur_kontrol():
    s = Grid(24, 24); lit = T[0] in (1, 2, 4)
    s.l(2, 2, 9, 9, STEEL, 2).cut()
    s.l(9, 9, 18, 18, "ff9d4a", 5).cut()
    s.l(11, 11, 15, 15, "fffbd0" if lit else "a8642c", 2).l(12, 11, 16, 15, RED, 1).flat()
    s.r(17, 17, 5, 5, NAVY).cut()
    if lit: s.l(5, 1, 8, 0, YELLOW).l(1, 5, 0, 8, YELLOW).l(6, 4, 9, 3, YELLOW).flat()
    return s


def cur_hamsi():
    s = Grid(24, 24); k = w(2.5)
    s.p([(14, 14), (22, 15 - k), (15 + k, 22)], TEAL).cut()
    s.p([(1, 1), (11, 3), (17, 16), (15, 17), (3, 11)], "5f9fc0").cut()
    s.p([(2, 4), (4, 11), (14, 16)], STEEL).e(5, 5, 2, 2, WHITE).r(5 + w(1), 5, 1, 1, INK).l(9, 5, 7, 9, NAVY).l(12, 9, 10, 12, NAVY).flat()
    y = 9 - rise(0, 1, 8)
    return s.e(17, y, 1.5, 1.5, "bff0ff").e(20, (y + 4) % 9 + 1, 1, 1, "bff0ff").flat()


def cur_kurdan():
    s = Grid(24, 24); k = w(1)
    s.l(1, 1, 21, 21, TAN, 2).cut()
    s.e(9 + k, 9 + k, 4.5, 4.5, "8a9a3a").cut().e(10 + k + w(1, .2), 8 + k + w(1, .45), 1.5, 1.5, RED).flat()
    s.r(13 - k, 13 - k, 6, 6, "fff0b0").cut().r(14 - k, 15 - k, 1, 1, ORANGE).r(17 - k, 15 - k, 1, 1, ORANGE).flat()
    return s


def cur_protez():
    s = Grid(24, 24); c = "8fce5a"
    s.r(7, 10, 13, 11, c).cut()
    s.l(3, 3, 11, 13, c, 5).cut()
    s.p([(1, 1), (5, 2), (3, 6)], "e9ffd0").flat()
    for i, y in enumerate((12, 15, 18)): s.r(14, y, 7 + w(1.6, i / 4), 2, c).cut()
    s.l(6, 9, 10, 6, YELLOW, 2).r(8, 5, 3, 3, "7fe9ff" if T[0] % 3 else WHITE).cut()
    return s.e(12, 17, 2.5, 2.5, WHITE).r(12 + w(1), 17 + w(1, .25), 1, 1, INK).flat()


def cur_bordro():
    s = Grid(24, 24); k = w(2)
    s.p([(1, 1), (22, 9 + k), (12, 12)], WHITE).cut()
    s.p([(1, 1), (12, 12), (9 + k, 22)], PAPER).cut()
    s.p([(1, 1), (12, 12), (10, 17)], GREY).flat()
    s.l(9, 5, 16, 8 + k // 2, BLUE).l(5, 9, 8, 17, RED)
    d = T[0] % 3
    return s.r(15 + d, 15 + d, 2, 1, STEEL).r(19 + d, 19 + d, 2, 1, STEEL).r(20 - d, 15, 2, 1, STEEL).flat()


def cur_ucube():
    s = Grid(24, 24)
    for i, (x, y, dx, dy) in enumerate(((4, 14, -2, 7), (8, 16, 0, 7), (12, 14, 6, 4), (12, 10, 9, 1))): limb(s, x, y, dx, dy, "5a2d7a", 3, 3, i / 4)
    s.cut()
    s.p(ARROW[:3] + [(9, 15), (15, 12)], PURPLE).cut()
    s.e(4.5, 7, 2.5, 2.5, WHITE).r(4 + w(1), 7 + w(1, .25), 2, 2, INK).e(9, 10.5, 1.6, 1.6, YELLOW).r(9, 10 + w(1), 1, 1, INK)
    k = max(0, w(1.5))
    s.r(3, 11, 7, 2 + k, INK).r(4, 11, 1, 1, WHITE).r(6, 11, 1, 1, WHITE).r(8, 12, 1, 1, WHITE).r(5, 11 + k, 1, 1, WHITE)
    return s.flat()


# Ilk 15 kozmetik: durgun asil dosya yerinde kalir, hareketi ustune eklenip skins/.../anim_*.png yazilir.

def still(path, w_=24, h_=24):
    s = Grid(w_, h_); s.base = Image.open(os.path.join(ROOT, path)).convert("RGBA"); return s


def cells_of(s):
    px = s.base.load()
    for y in range(s.h):
        for x in range(s.w):
            if px[x, y][3] > 0: yield px, x, y, px[x, y]


def glint(s, speed=1, wide=2):
    """Capraz gecen parilti."""
    line = 4 + T[0] * (s.w + s.h) / PHASES * speed
    for px, x, y, c in cells_of(s):
        if sum(c[:3]) > 220 and 0 <= x + y - line < wide: px[x, y] = tuple(int(v + (255 - v) * .75) for v in c[:3]) + (255,)
    return s


def slide(s, top, bottom, dx):
    """Satir bandini yana kaydirir."""
    band = s.base.crop((0, top, s.w, bottom)); s.base.paste((0, 0, 0, 0), (0, top, s.w, bottom)); s.base.paste(band, (dx, top)); return s


def old_eksik_cur():
    s = still("cursors/eksik_cur.png")
    pink, dark = (224, 64, 251, 255), (20, 14, 26, 255)
    for px, x, y, c in cells_of(s):
        if 3 < x < 15 and (x + y) // 4 % 3 == T[0] // 2 and s.base.getpixel((x, y))[0] > 150: px[x, y] = dark
        elif 4 < x < 12 and 6 < y < 17 and (x + y) // 4 % 3 == T[0] // 2: px[x, y] = pink
    return s


def old_terminal_cursor():
    s = still("cursors/terminal_cursor.png")
    if T[0] >= 3: s.r(11, 12, 7, 3, "11121c")
    return s.r(6 + T[0] * 2, 5, 2, 1, "7fe9ff").flat()


def old_clr_cmos():
    s = glint(still("cursors/clr_cmos.png"))
    if T[0] % 2: s.l(7, 2, 9, 0, YELLOW).l(2, 8, 0, 10, YELLOW).l(8, 5, 11, 4, "7fe9ff").r(4, 4, 2, 2, WHITE)
    return s.flat()


def old_yedi_parmak():
    s = still("cursors/yedi_parmak.png")
    for g in range(5):   # Parmaklar masada davul calar.
        if (T[0] + g) % 3 == 0:
            x = 8 + g * 3; box = (x, 1, x + 3, 9); tip = s.base.crop(box); s.base.paste((0, 0, 0, 0), box); s.base.paste(tip, (x, 2), tip)
    return slide(s, 13, 16, w(1))


def old_end_task():
    s = still("cursors/end_task.png"); k = (0, .2, .5, .7, .5, .2)[T[0]]
    for px, x, y, c in cells_of(s):
        if c[0] > 180 and c[1] < 90: px[x, y] = tuple(int(v + (255 - v) * k) for v in c[:3]) + (255,)
    return s.r(19, 21 + T[0] % 3, 1, 2, RED).flat()


def old_kum_saati():
    s = still("skins/cursors/skin_kum_saati.png")
    return slide(s, 2, 24, 0 if T[0] < 4 else (1 if T[0] == 4 else 0)).r(13, 9 + T[0], 1, 2, WHITE).r(11 + T[0] % 3, 16 - T[0] % 2, 1, 1, "fff0b0").flat()


def old_oem_ok():
    s = glint(still("skins/cursors/skin_oem_ok.png"), wide=3)
    return s.r(16, 2 + w(1), 4, 4, (RED, GREEN, BLUE)[T[0] // 2]).r(17, 3 + w(1), 2, 2, WHITE).flat()


def old_raid_ok():
    s = still("skins/cursors/skin_raid_ok.png")
    s.r(3, 8, 2, 1 + T[0], "a8ff3a").r(6, 7, 1, 1 + (T[0] + 3) % 6, "a8ff3a").flat()
    for i in range(3): s.e(17 + i * 2 + w(1, i / 3), 9 - rise(i, 3, 8), 1.5, 1.5, "c8f08a")
    return s.flat()


def old_ibeam():
    s = still("skins/cursors/skin_ibeam.png")
    slide(s, 9, 14, w(1.4)); return glint(s)


def old_bsod_ok():
    s = still("skins/cursors/skin_bsod_ok.png")
    for px, x, y, c in cells_of(s):
        if 2 < x < 9 and 6 < y < 14 and min(c[:3]) > 200 and T[0] in (4, 5): px[x, y] = (20, 92, 255, 255)
        elif y == 3 + T[0] * 3 and c[2] > 200: px[x, y] = (130, 200, 255, 255)
    return s


def old_missingno():
    s = still("skins/cursors/skin_missingno.png")
    for i, y in enumerate(range(6, 22, 4)): slide(s, y, y + 2, w(2, i / 4))
    return s


# ---------------------------------------------------------------- prizler (96x48, yuvalar x=20,41,62)

def strip_body(c, foot, plug=True):
    s = Grid(96, 48)
    if plug: s.r(3, 20, 90, 8, SLATE).cut()
    s.r(8, 11, 80, 28, c).r(10, 9, 76, 32, c).cut()
    s.r(10, 36, 76, 5, foot).flat()
    return s


def sockets(s, rim=SLATE, face="b9bcc9", eyes=INK):
    for i, x in enumerate((12, 33, 54)):
        s.r(x, 15, 17, 18, INK).r(x + 1, 14, 15, 20, INK).r(x + 2, 16, 13, 16, rim).r(x + 3, 18, 11, 12, face)
        shut = T[0] == i * 2
        s.r(x + 4, 24 if shut else 21, 3, 2 if shut else 6, eyes).r(x + 10, 24 if shut else 21, 3, 2 if shut else 6, eyes)
    return s.flat()


def wink(s, xs=(16, 37, 58), y=21, gap=7):
    """Eski prizlerde yuvalar sirayla goz kirpar."""
    for i, x in enumerate(xs):
        if T[0] == i * 2:
            face = "%02x%02x%02x" % s.base.getpixel((x + 5, y + 3))[:3]
            s.r(x, y - 1, 3, 8, face).r(x + gap, y - 1, 3, 8, face).r(x, y + 3, 3, 2, INK).r(x + gap, y + 3, 3, 2, INK)
    return s.flat()


def star(s, x, y, r, c=WHITE):
    return s.r(x - r, y, r * 2 + 1, 1, c).r(x, y - r, 1, r * 2 + 1, c)


def old_uclu():
    s = still("uclu_priz.png", 96, 48)
    for i, y in enumerate((11, 21, 31)):
        for x in (2, 91): s.r(x, y, 3, 3, ("6dff8a", ORANGE, "2b3a3a")[(i + T[0] // 2) % 3])
    return s.flat()


def old_tekli():
    s = wink(still("skins/base/skin_tekli_priz.png", 96, 48), (16,))
    limb(s, 72, 32, 6, 12, STEEL, 4, 4); s.cut(); limb(s, 34, 32, -5, 12, STEEL, 4, 4, .4); return s.cut()


def old_pasli():
    s = wink(still("skins/base/skin_pasli_priz.png", 96, 48))
    x, y = ((24, 14), (24, 14), (45, 32), (45, 32), (66, 15), (66, 15))[T[0]]
    star(s, x, y, 3 - T[0] % 2, YELLOW).flat()
    for i in range(3): s.r(20 + i * 25, 36 + rise(i, 3, 10), 2, 2, RUST)
    return s.flat()


def old_ups():
    s = wink(still("skins/base/skin_ups_priz.png", 96, 48))
    for i in range(7):
        if i > T[0] + 1: s.r(36 + i * 3, 35, 2, 3, "1c3a44")
    for i in range(3): s.r(77, 16 + i * 3, 5, 2, "39e06a" if T[0] // 2 >= 2 - i else "233a30")
    return s.flat()


def old_altin():
    s = glint(still("skins/base/skin_altin_priz.png", 96, 48), wide=6)
    for i, (x, y) in enumerate(((14, 10), (34, 34), (52, 11), (70, 36), (84, 12))): star(s, x, y, max(0, w(3, i / 5)))
    return wink(s.flat())


def prz_sardalya():
    s = Grid(96, 48)
    s.e(48, 26, 44, 17, STEEL).cut().e(48, 25, 38, 12, "6f7a92").flat()
    for i, x in enumerate((14, 35, 56)):
        k = w(3, i / 3); y = w(1, i / 3)
        s.e(x + 9, 25 + y, 10, 6, "8fb6cc").p([(x + 17, 25 + y), (x + 22, 20 + y + k), (x + 22, 30 + y + k)], "8fb6cc")
        s.cut()
        s.r(x + 3, 22 + y, 3, 6, INK).r(x + 9, 22 + y, 3, 6, INK).r(x + 5, 19 + y, 6, 1, WHITE)
    s.flat()
    k = w(2)
    s.p([(60, 9), (90, 3 - k), (93, 10 - k), (66, 13)], GREY).cut().e(88, 7 - k, 2, 2, INK).flat()
    s.r(38, 38, 20, 5, RED).cut().text(48, 38, "SKT", WHITE)
    return s.flat()


def prz_kaset():
    s = strip_body("3a3650", "262238"); s.r(13, 11, 70, 20, PAPER).r(13, 13, 70, 3, RED).r(13, 27, 70, 3, BLUE).flat()
    for x in (18, 39, 60):
        s.e(x + 9, 22, 8, 8, WHITE).cut().e(x + 9, 22, 5.5, 5.5, SLATE)
        for i in range(3):   # Makaralar doner.
            a = math.tau * (i + T[0] / PHASES) / 3; s.r(x + 8 + 6.5 * math.cos(a), 21 + 6.5 * math.sin(a), 2, 2, INK)
        s.r(x + 6, 20, 2, 5, INK).r(x + 10, 20, 2, 5, INK).flat()
    s.p([(26, 41), (30, 34), (66, 34), (70, 41)], SLATE).cut()
    limb(s, 68, 40, 24, 2, "8a5a3a", 4, 5); s.cut(True, False)
    return s


def prz_tost():
    s = strip_body("c8cedb", SLATE)
    for i, x in enumerate((13, 34, 55)):
        y = 6 - abs(w(5, i / 6))
        s.r(x, y, 15, 14, "e0a85c").cut().r(x + 2, y + 2, 11, 9, "f6d694").r(x + 4, y + 3, 2, 2, INK).r(x + 9, y + 3, 2, 2, INK).flat()
    s.r(9, 13, 78, 25, "c8cedb").cut().r(10, 36, 76, 3, SLATE).flat()
    for i, x in enumerate((13, 34, 55)):
        s.r(x, 18, 15, 13, INK).r(x + 1, 19, 13, 11, (ORANGE, YELLOW, RED)[(T[0] // 2 + i) % 3]).r(x + 3, 21, 3, 6, INK).r(x + 9, 21, 3, 6, INK)
    s.flat(); s.r(76, 16, 4, 18, INK).r(74, 20 + max(0, w(4)), 9, 5, RED)
    return s.flat()


def prz_timsah():
    s = Grid(96, 48); c = GREEN; k = w(4); jaw = abs(w(3))
    s.p([(80, 20), (95, 12 + k), (92, 28 + k // 2), (82, 34)], c).cut()
    for i, x in enumerate((16, 66)): s.r(x + w(2, i / 2), 36, 10, 8, LEAF)
    s.cut()
    s.r(6, 14, 80, 24, c).r(3, 20, 8, 16, c).cut()
    for i in range(7): s.p([(24 + i * 8, 14), (32 + i * 8, 14), (28 + i * 8, 8 + w(1.5, i / 7))], LEAF)
    s.cut()
    s.e(12, 12, 5, 5, WHITE).cut().e(11 + w(2), 12, 2, 2.5, INK).flat()
    sockets(s, LEAF, "c9e8a0")
    s.r(4, 35, 72, 2 + jaw, INK)
    for i in range(12): s.p([(5 + i * 6, 35 + jaw), (10 + i * 6, 35 + jaw), (7 + i * 6, 40 + jaw)], WHITE)
    s.cut(True, False)
    return s


def prz_ucube():
    s = Grid(96, 48); c = "b5527e"
    for i, (x, k) in enumerate(((14, 3), (30, -3), (50, 3), (68, -2), (80, 4))): limb(s, x, 33, k, 13, "7c3357", 6, 4, i / 5)
    s.cut()
    s.r(8, 12, 80, 26, c).e(12, 24, 9, 12, c).e(84, 24, 9, 12, c).e(30, 12, 12, 5 + w(1), c).e(66, 12, 14, 6 + w(1, .5), c).cut()
    for i, x in enumerate((20, 41, 62)):
        dx, dy = orbit(3, 2, i / 3)
        s.e(x + 1, 21, 9, 8, WHITE).cut().e(x + 1 + dx, 21 + dy, 3.5, 4.5, TEAL).e(x + 1 + dx, 21 + dy, 1.5, 3.5, INK).l(x - 7, 18, x - 4, 20, RED).flat()
    s.r(14, 31, 66, 5, INK)
    for i in range(11): s.p([(15 + i * 6, 31), (19 + i * 6, 31), (17 + i * 6, 35)], WHITE)
    s.flat(); limb(s, 48, 33, 2, 13, PINK, 9, 5); s.cut()
    s.e(80, 20, 4, 4, YELLOW).e(80 + w(2), 20, 1.5, 2.5, INK)
    return s.flat()


# ---------------------------------------------------------------- aksesuarlar
# Sapkalar 26 px'lik kafaya gore cizilir ve alt kenarindan oturur; gozlukler ortasindan goz hizasina gelir.

def acc_baret():
    s = Sheet(34, 24); lit = T[0] < 3
    s.e(0, 6, 13, 11, YELLOW).r(-16, 6, 32, 4, YELLOW).cut().r(-16, 10, 32, 12, WHITE).flat()
    s.r(-3, -7, 7, 6, STEEL).cut().r(-1, -6, 3, 4, WHITE if lit else ORANGE).flat()
    if lit: s.l(-6, -6, -9, -8, "fff0a0").l(6, -6, 9, -8, "fff0a0").r(0, -11, 1, 3, "fff0a0").flat()
    return erase(s, 21)


def acc_pervane():
    s = Sheet(34, 26); r = (7, 5, 2, 3, 6, 7)[T[0]]
    s.e(0, 8, 13, 10, BLUE).cut().p([(-4, -2), (4, -2), (6, 9), (-6, 9)], RED).p([(8, 1), (12, 8), (12, 10), (6, 10)], YELLOW).flat()
    s.r(-1, -8, 2, 7, SLATE).e(-r, -9, r, 2.5, ORANGE if T[0] < 3 else GREEN).e(r, -9, r, 2.5, GREEN if T[0] < 3 else ORANGE).cut()
    return erase(s, 22)


def acc_parti():
    s = Sheet(30, 36); k = w(2)
    s.p([(-9, 14), (9, 14), (k, -9)], PINK).cut().l(-6, 8, 5, 4, YELLOW, 2).l(-4, 2, 3, -1, TEAL, 2).r(-5, 11, 2, 2, WHITE).r(3, 9, 2, 2, WHITE).flat()
    s.e(k * 1.5, -11, 3.5, 3.5, YELLOW).cut()
    for i in range(4): s.r(-12 + i * 7, -15 + rise(i * 3 % 4, 4, 22), 2, 2, (RED, BLUE, GREEN, ORANGE)[i])
    return s.flat()


def acc_bitki():
    s = Sheet(32, 34)
    tips = [limb(s, 0, 5, dx, dy, LEAF, 3, 4, i / 3) for i, (dx, dy) in enumerate(((-9, -11), (9, -12), (0, -16)))]
    for x, y in tips: s.e(x, y, 4, 5, GREEN)
    s.cut()
    s.p([(-8, 4), (8, 4), (6, 15), (-6, 15)], "c4623a").r(-9, 3, 18, 4, "c4623a").cut()
    return s


def acc_piksel_gozluk():
    s = Sheet(34, 14); d = T[0]
    s.r(-15, -4, 30, 3, INK).r(-12, -1, 11, 3, INK).r(-10, 2, 7, 2, INK).r(2, -1, 11, 3, INK).r(4, 2, 7, 2, INK)
    for x in (-12, 2): s.r(x + d, -2, 2, 2, WHITE).r(x + min(d + 2, 8), 0, 2, 2, WHITE)
    return s.flat()


def acc_hale():
    s = Sheet(38, 16)
    s.e(0, 0, 16, 5, YELLOW).cut()
    for x in range(-10, 11): s.base.paste((0, 0, 0, 0), (19 + x, 8 - (1 if abs(x) > 7 else 2), 20 + x, 8 + (1 if abs(x) > 7 else 2)))
    for i in range(3): x, y = orbit(14, 3.5, i / 3); star(s, x, y, 1 + (i == 0))
    return s.flat()


def acc_huni():
    s = Sheet(34, 36); k = w(2); lit = T[0] < 3
    s.r(-12, 12, 24, 4, "e8702a").cut().p([(-8, 12), (8, 12), (2 + k, -10), (-2 + k, -10)], "ef7a30").cut()
    s.p([(-6, 6), (6, 6), (5 + k // 2, 1), (-5 + k // 2, 1)], WHITE).p([(-4 + k // 2, -3), (4 + k // 2, -3), (3 + k, -7), (-3 + k, -7)], WHITE).flat()
    s.e(k, -12, 3, 3, RED if lit else "7a2320").cut()
    if lit: s.l(k - 6, -12, k - 9, -13, YELLOW).l(k + 5, -12, k + 8, -13, YELLOW).flat()
    return s


def acc_tencere():
    s = Sheet(48, 32); up = abs(w(3))
    for i in range(3): s.r(-6 + i * 6 + w(1, i / 3), -6 - rise(i, 3, 9), 2, 3, WHITE)
    s.flat()
    s.r(-11, 0, 22, 4, PAPER).cut()
    s.l(10, 3, 19, 0, INK, 3).cut()
    s.r(-12, 2, 24, 10, "9aa3b5").r(-14, 11, 28, 3, "9aa3b5").cut().r(-9, 4, 3, 5, WHITE).flat()
    return s.r(-13, -4 - up, 26, 4, "7a8398").r(-2, -7 - up, 5, 3, RED).cut()


def acc_kovboy():
    s = Sheet(44, 24); k = w(2)
    s.p([(-19, 1 - k), (-14, 7), (14, 7), (19, 1 - k), (12, 3), (-12, 3)], WOOD).cut()
    s.p([(-9, 5), (9, 5), (8, -7), (3, -9), (0, -6), (-3, -9), (-8, -7)], WOOD).cut().r(-9, 1, 19, 3, RED).flat()
    return star(s.r(-2, 1, 4, 3, YELLOW), 0, 2, max(0, w(3))).flat()


def acc_burun():
    s = Sheet(16, 16); r = 5 + w(1)
    return s.e(0, 0, r, r, RED).cut().r(-3, -3, 2, 2, WHITE).flat()


def acc_uc_d():
    s = Sheet(34, 16); d = T[0]; a, b = (RED, "3fc4f0") if d < 3 else ("3fc4f0", RED)
    s.r(-15, -5, 30, 10, WHITE).cut().r(-12, -3, 10, 6, a).r(2, -3, 10, 6, b)
    for x in (-12, 2): s.l(x + d + 2, -3, x + d, 2, WHITE)
    return s.flat()


def acc_hedef():
    s = Sheet(56, 28); k = w(2)
    s.r(-1, 2, 2, 11, WOOD).cut()
    s.p([(-25, -10 + k), (25, -10 - k), (25, 4 - k), (-25, 4 + k)], PAPER).cut().text(0, -7, "BANA VUR", RED if T[0] < 3 else INK)
    return s.flat()


# Ucube aksesuarlar

def acc_beyin():
    s = Sheet(36, 26)
    brain(s, 0, 1, 14, 9)
    s.r(-13, 8, 26, 3, "d9ceb2").cut()
    for side in (-1, 1): s.r(side * 12 - 1, -5, 3, 6, STEEL).cut()
    if T[0] % 2: s.l(-12, -8, -6, -11, YELLOW).l(-6, -11, 0, -8, YELLOW).l(0, -8, 6, -11, YELLOW).l(6, -11, 12, -8, YELLOW).flat()
    return s


def acc_ahtapot():
    s = Sheet(56, 36); c = "e0567a"
    for i in range(6): limb(s, -12 + i * 5, 4, (i - 2.5) * 3.5, 11, c, 5, 4, i / 6)
    s.cut()
    s.e(0, -4, 14, 12, c).cut().e(-7, -10, 3, 2, "f5a0b5").e(5, -12, 2, 1, "f5a0b5").flat()
    peek(s, -5, -2, 4); peek(s, 6, -2, 3, .4, YELLOW)
    return s.flat()


def acc_sapgoz():
    s = Sheet(60, 42)
    for i, (dx, dy) in enumerate(((-14, -14), (0, -21), (14, -15))):
        x, y = limb(s, (i - 1) * 5, 16, dx, dy, "7fc04a", 4, 5, i / 3); s.cut(); peek(s, x, y, 5 - (i == 2), i / 3, (WHITE, YELLOW, WHITE)[i]); s.cut(True, False)
    s.e(0, 16, 12, 4, "5a8f34").cut()
    return s


def acc_tavuk():
    s = Sheet(42, 34); k = w(2); beak = max(0, w(2, .3))
    s.p([(-10, 2), (-19, -6 + k), (-16, 5)], WHITE).cut()
    s.e(-1, 6, 13, 9, WHITE).cut().e(-3, 5 + k // 2, 6, 4, STEEL).flat()
    s.r(7, -7 + k, 7, 13, WHITE).e(11, -7 + k, 5, 5, WHITE).cut()
    s.e(9, -13 + k, 2, 2, RED).e(12, -13 + k, 2, 2, RED).r(12, -1 + k, 2, 4, RED).p([(15, -8 + k), (20, -6 + k + beak), (15, -4 + k)], ORANGE).cut()
    return s.r(12, -9 + k, 2, 2, INK).flat()


def acc_mimik():
    s = Sheet(42, 38); k = abs(w(5))
    s.r(-9, -15 - k // 2, 18, 17, "3a2a4c").cut().r(-9, -2 - k // 2, 18, 3, RED).flat()
    s.r(-16, 2 - k // 2, 32, 4, "3a2a4c").cut()
    s.r(-13, 6 - k // 2, 26, 5 + k // 2, INK).flat()
    fangs(s, -13, 6 - k // 2, 26, 5); fangs(s, -13, 14, 26, -4); s.flat()
    s.r(-14, 13, 28, 3, "3a2a4c").cut()
    limb(s, 8, 10 - k // 2, 9, 6, RED, 5, 4); s.cut()
    peek(s, -4, -8 - k // 2, 3); peek(s, 4, -8 - k // 2, 4, .5, YELLOW)
    return s.flat()


def acc_yayli_goz():
    s = Sheet(40, 34); s.r(-13, -4, 26, 7, INK).cut()
    for side in (-1, 1):
        far = 5 + w(4, .25 * side); x = side * 7
        for i in range(4): s.l(x - 2, i * far / 4, x + 2, (i + .5) * far / 4, STEEL)
        s.flat(); peek(s, x, far, 5, .25 * side); s.cut(True, False)
    return s


def acc_tirtil():
    s = Sheet(44, 22); c = "8fce5a"
    for i in range(5):
        x, y = -14 + i * 6, 5 - abs(w(5, i / 10))
        s.r(x - 2, y + 3, 2, 3, INK).r(x + 2, y + 3, 2, 3, INK).e(x, y, 4.5, 4.5, (c, "5b9a3a")[i % 2]).cut()
    y = 3 - abs(w(5, .5))
    s.l(12, y - 4, 10 + w(1), y - 9, INK).l(16, y - 4, 18 + w(1), y - 9, INK).e(14, y, 6, 6, RED).cut()
    peek(s, 12, y - 1, 2); peek(s, 17, y - 1, 2)
    return s.flat()


def acc_ufo():
    s = Sheet(48, 34)
    if T[0] < 4: s.p([(-5, 0), (5, 0), (12, 15), (-12, 15)], "d9ff8a").flat()
    s.e(0, -9, 8, 7, "bfe6f2").cut().e(0, -8, 4, 4, "8fce5a").r(-2 + w(1), -9, 1, 2, INK).r(1 + w(1), -9, 1, 2, INK).flat()
    s.e(0, -3, 20, 5, STEEL).cut()
    for i in range(5): s.r(-15 + i * 7, -3, 3, 2, (RED, YELLOW, "6dff8a")[(i + T[0] // 2) % 3])
    return s.flat()


def acc_fener():
    s = Sheet(46, 40)
    s.e(0, 16, 9, 4, "3b4a6b").cut()
    x, y = limb(s, 0, 14, 12, -22, "3b4a6b", 5, 5); s.cut()
    r = 5 + w(1)
    s.e(x, y, r + 2, r + 2, "ffe98a").flat().e(x, y, r, r, "d9ff5a").cut()
    peek(s, x, y, 2)
    for i in range(4): dx, dy = orbit(11, 9, i / 4); s.r(x + dx, y + dy, 2, 2, "fff7b0")
    return s.flat()


def acc_yilan_sac():
    s = Sheet(66, 34)
    for i in range(6):
        c = (GREEN, LEAF, "8fce5a")[i % 3]
        x, y = limb(s, -11 + i * 4.5, 13, (i - 2.5) * 5, -17 + abs(i - 2.5) * 3, c, 5, 5, i / 6); s.cut()
        s.e(x, y, 4, 3, c).cut().r(x - 2, y - 1, 1, 2, YELLOW).r(x + 1, y - 1, 1, 2, YELLOW)
        if (T[0] + i) % 3 == 0: s.r(x, y + 3, 1, 4, RED)
        s.flat()
    return s.e(0, 14, 13, 3, LEAF).cut()


def acc_parazit():
    s = Sheet(54, 40); c = "e8c49a"
    for i in range(4):
        for side in (-1, 1): limb(s, side * 5, -4 + i * 3, side * 14, -6 + i * 4, c, 3, 3, i / 4 + (side > 0) * .5)
    s.cut()
    limb(s, 0, 5, 9, 11, c, 5, 5); s.cut()
    s.e(0, 0, 9, 7, c).cut().l(0, -5, 0, 4, "b88a5c").flat()
    peek(s, -4, -1, 3); peek(s, 4, -1, 2, .5, YELLOW); peek(s, 1, 4, 1.5)
    return s.flat()


def chatter(s, x, y, k, wide=20):
    """Takir takir takma dis."""
    h = wide / 2
    s.r(x - h, y - 6 - k, wide, 5, "e0567a").r(x - h, y + 2, wide, 5, "e0567a").cut()
    for i in range(int(wide // 4)): s.r(x - h + 1 + i * 4, y - 2 - k, 3, 3, WHITE).r(x - h + 1 + i * 4, y, 3, 3, WHITE)
    return s.cut(True, False)


def acc_takma_dis():
    s = Sheet(34, 30); k = abs(w(5))
    for side in (-1, 1): s.r(side * 5 - 3, 11 - (2 if T[0] % 2 == (side > 0) else 0), 6, 4, YELLOW)
    s.cut()
    return chatter(s, 0, 3, k, 24)


def acc_dil():
    s = Sheet(34, 48)
    s.e(0, 0, 6, 3, INK).flat()
    x, y = limb(s, 0, 1, 2, 17, RED, 8, 7); s.cut()
    return s.r(x - 1, y + 2 + T[0] % 3, 2, 2, "bff0ff").flat()


def acc_boynuz():
    s = Sheet(48, 34)
    for side in (-1, 1):
        x = side * 16; k = w(2, side * .25)
        s.p([(x - 5, -3), (x + 5, -3), (x + 3 + k, -10), (x + k, -15), (x - 3 + k, -9)], ORANGE).p([(x - 2, -3), (x + 3, -3), (x + k, -9)], YELLOW).cut()
        s.p([(side * 4, 14), (side * 12, 14), (side * 19, 3), (side * 17, -4), (side * 12, 4)], "7a2338").cut()
    return s.r(-9, 11, 18, 4, INK).cut()


def acc_orumcek_goz():
    s = Sheet(42, 28)
    for i, (x, y, r) in enumerate(((-7, 1, 6), (7, 1, 6), (-14, -5, 3), (14, -5, 3), (0, -7, 3), (0, 8, 2))):
        if T[0] == i: s.e(x, y, r + 1, r + 1, INK).e(x, y, r, r, "7a2338").r(x - r, y, r * 2, 1, INK)
        else: peek(s, x, y, r, i / 6, (WHITE, YELLOW)[i % 2])
    return s.cut(True, False)


# Imlec aksesuarlari

def charm_nazar():
    s = Sheet(16, 16); x, y = orbit(1.5, 1.5)
    return s.e(0, 0, 6, 6, "2456c8").cut().e(0, 0, 4, 4, WHITE).e(x, y, 2.5, 2.5, "5fc4f0").e(x, y, 1, 1, INK).flat()


def charm_cay():
    s = Sheet(16, 24); k = w(1.5)
    s.p([(-5, -4), (5, -4), (3, 1), (5, 8), (-5, 8), (-3, 1)], "f0d8c8").cut()
    s.p([(-3, -2 + k), (4, -2 - k), (2, 1), (4, 7), (-4, 7), (-2, 1)], "c4401f").r(-2, 0, 1, 6, ORANGE).flat()
    for i in range(2): s.r(-2 + i * 4 + w(1, i / 2), -6 - rise(i, 2, 5), 1, 3, WHITE)
    s.r(0, -12, 1, 9, WHITE).cut()
    return s.r(-6, 9, 12, 2, WHITE).cut()


def charm_disko():
    s = Sheet(18, 18)
    s.e(0, 0, 7, 7, STEEL).cut()
    for i, (x, y) in enumerate(((-4, -4), (0, -5), (3, -3), (-6, 0), (-2, -1), (2, 1), (5, 0), (-4, 3), (0, 4), (3, 4))): s.r(x, y, 2, 2, (PINK, "7fe9ff", YELLOW, WHITE, GREEN, ORANGE)[(i + T[0]) % 6])
    return s.flat()


def charm_balon():
    s = Sheet(20, 24); k = w(1)
    s.e(0, -2, 7 + k * .5, 8 - k * .5, RED).p([(-2, 6), (2, 6), (0, 4)], RED).cut().r(-4, -6, 2, 4, WHITE)
    if T[0] == 5: s.r(-3, 0, 2, 1, INK).r(2, 0, 2, 1, INK)
    else: s.r(-2, -1, 1, 2, INK).r(2, -1, 1, 2, INK).r(-2, 1 + T[0], 1, 2, "8fd8f2")
    return s.r(-1, 3 + max(0, k), 3, 1, INK).flat()


def charm_sinek():
    s = Sheet(18, 16); up = T[0] % 2
    if up: s.e(-4, -4, 3, 3.5, "cfeffa").e(4, -4, 3, 3.5, "cfeffa")
    else: s.e(-5, -1, 4, 1.5, "cfeffa").e(5, -1, 4, 1.5, "cfeffa")
    s.cut().e(0, 1, 4, 3, "3a3650").cut().r(-3, 0, 2, 2, RED).r(1, 0, 2, 2, RED).r(-2, 5, 1, 1 + up, INK).r(1, 5, 1, 2 - up, INK)
    return s.flat()


def charm_silindir():
    s = Sheet(22, 28); up = max(0, w(4))
    if up:   # Selam verince icindeki tavsan gorunur.
        for side in (-1, 1): s.r(side * 2 - 1, 0, 2, 7, WHITE)
        s.e(0, 8, 4, 4, WHITE).cut().r(-2, 7, 1, 2, RED).r(1, 7, 1, 2, RED).flat()
    return s.r(-8, 9 - up * 2, 16, 3, "2a2536").cut().r(-5, -1 - up * 2, 10, 10, "2a2536").cut().r(-5, 6 - up * 2, 10, 2, RED).flat()


def charm_goz():
    s = Sheet(22, 24)
    limb(s, 0, -10, 0, 6, RED, 4, 1); s.cut()
    s.e(0, 2, 8, 8, "fff7ee").cut().l(-7, 0, -4, -1, RED).l(6, 4, 3, 5, RED).l(-3, 9, -2, 6, RED)
    x, y = orbit(3, 2.5)
    return s.e(x, 2 + y, 4, 4, INK).e(x, 2 + y, 3, 3, GREEN).e(x, 2 + y, 1, 1, INK).flat()


def charm_ahtapot():
    s = Sheet(32, 30); c = "4a86d8"
    for i in range(5): limb(s, -6 + i * 3, 0, (i - 2) * 2.5, 10, c, 3, 3, i / 5)
    s.cut().e(0, -4, 8, 7, c).cut()
    peek(s, -3, -3, 2); peek(s, 4, -3, 3, .4, YELLOW)
    return s.flat()


def charm_takma_dis():
    s = Sheet(22, 24); k = abs(w(4))
    s.r(0, -12, 1, 10 - k, WHITE).cut()
    return chatter(s, 0, 2, k, 16)


def charm_beyin():
    s = Sheet(26, 24); brain(s, 0, -2, 9, 7)
    peek(s, -3, 1, 2); peek(s, 4, 1, 2)
    return s.p([(-2, 9), (2, 9), (0, 5)], "c4567c").flat()


def charm_yarasa():
    s = Sheet(34, 22); k = w(6); c = "6a3f8a"
    for side in (-1, 1): s.p([(side * 3, -1), (side * 10, -5 + k), (side * 15, k), (side * 11, 2 + k // 2), (side * 7, 5), (side * 3, 4)], c)
    s.cut().p([(-4, -3), (-4, -8), (0, -4), (4, -8), (4, -3)], c).e(0, 0, 5, 5, c).cut()
    peek(s, 0, -1, 3, 0, YELLOW)
    return s.p([(-3, 4), (-1, 4), (-2, 7)], WHITE).p([(1, 4), (3, 4), (2, 7)], WHITE).flat()


def charm_pirana():
    s = Sheet(30, 22); k = abs(w(3)); t = w(3)
    s.p([(5, 0), (13, -6 + t), (13, 6 + t)], RED).cut()
    s.e(0, 0, 8, 7, TEAL).cut().p([(-9, 1 - k), (-1, 2), (-9, 3 + k)], INK).flat()
    s.r(-8, 1 - k, 2, 2, WHITE).r(-5, 1 - k // 2, 2, 2, WHITE).r(-8, 1 + k, 2, 2, WHITE).r(-5, 2 + k // 2, 2, 2, WHITE).flat()
    peek(s, -1, -3, 2)
    return s.flat()


def charm_solucan():
    s = Sheet(24, 26)
    x, y = limb(s, 0, 11, 2, -16, PINK, 6, 5); s.cut()
    s.e(x, y, 4, 4, PINK).cut()
    peek(s, x - 2, y - 1, 1.5); peek(s, x + 3, y - 1, 1.5, .5)
    return s.flat().e(0, 11, 6, 2, WOOD).cut()


def charm_el():
    s = Sheet(30, 26); c = "b7cf9a"
    for i in range(4): s.l(-6 + i * 4, 3, -8 + i * 5 + w(1.5, i / 5), -8 + abs(w(4, i / 8)), c, 3)
    s.l(6, 6, 10, 1 + w(1), c, 3).cut()
    s.r(-7, 1, 14, 9, c).cut().r(-5, 9, 10, 3, WHITE).cut()
    peek(s, 0, 5, 3)
    return s.flat()


def erase(s, y):
    """Sapkanin kafanin icinde kalan altini keser."""
    s.base.paste((0, 0, 0, 0), (0, y, s.w, s.h)); return s


# ---------------------------------------------------------------- kasa gosterisi

def kasa(f):
    """Tozlu Kasa'nin kendisi. 0 sakin, 1 goz kirp, 2 korku, 3 aci, 4 bogaz dolu, 5 agzi acik, 6 bayilmis. Bebekler oyunda cizilir."""
    s = Sheet(132, 124); c = "cdbf9c"; dark = "9c8d6c"; bc.lid_color[0] = dark
    puff = 6 if f == 4 else 0
    for side in (-1, 1):
        s.l(side * 24, 40, side * 28, 54, "4a4458", 5).r(side * 28 - 8 - (3 if side < 0 else 0), 52, 19, 7, RED if side < 0 else BLUE)
    s.cut()
    up = {2: -26, 3: -30, 5: -34, 4: -6}.get(f, 14)
    for side in (-1, 1):
        s.l(side * 38, 4, side * 52, 10, "4a4458", 4).l(side * 52, 10, side * 57, up, "4a4458", 4).r(side * 57 - 5, up - 8, 10, 9, SLATE).r(side * 57 - 4, up - 12, 2, 5, STEEL).r(side * 57 + 2, up - 12, 2, 5, STEEL)
    s.cut()
    s.r(-40 - puff, -44, 80 + puff * 2, 88, c).cut()
    s.r(-40 - puff, 38, 80 + puff * 2, 6, dark).flat()
    # Toz, orumcek agi, etiket
    s.e(-20, -45, 17, 5, "8d8790").e(12, -46, 22, 6, "8d8790").e(32, -44, 9, 4, "8d8790").cut()
    s.l(38, -40, 22, -40, WHITE).l(38, -40, 38, -24, WHITE).l(38, -40, 27, -29, WHITE).l(30, -40, 33, -34, WHITE).l(33, -34, 38, -32, WHITE).flat()
    # Disket surucu kas
    s.r(-34, -37, 40, 6, dark).r(-32, -35, 36, 2, INK).r(-2, -33, 5, 2, GREEN).flat()
    # Gozler: biri buyuk biri kucuk
    big, small = (-15, -14, 14), (18, -13, 9)
    for x, y, r in (big, small):
        if f == 1:
            s.e(x, y, r + 1, r + 1, INK).e(x, y, r, r, dark).r(x - r, y + 2, r * 2, 2, INK)
        elif f == 3:
            s.e(x, y, r + 1, r + 1, dark); dead_eye(s, x, y, r - 3)
        elif f == 6:
            swirl(s, x, y, r); s.e(x, y, 2, 2, INK)
        else:
            s.e(x, y, r + 2, r + 2, INK).e(x, y, r, r, "fff7dd")
            s.l(x - r + 1, y + 3, x - r + 5, y + 1, RED).l(x + r - 2, y + 4, x + r - 6, y + 2, RED)
            if f == 0:
                s.r(x - r, y - r, r * 2, r * .7, dark)
    s.flat()
    if f == 2:
        s.l(-30, -32, -8, -38, INK, 3).l(28, -30, 14, -34, INK, 3).e(33, -4, 3, 5, "8fd8f2").flat()
    # Agiz = kasa kapagi
    if f == 5:
        s.e(0, 23, 33, 21, INK).e(0, 32, 20, 10, "a52c26").e(0, 36, 13, 6, PINK)
        for i in range(7): s.p([(-27 + i * 8, 6 + abs(i - 3) * 1.5), (-20 + i * 8, 6 + abs(i - 3) * 1.5), (-24 + i * 8, 15 + abs(i - 3))], WHITE)
        for i in range(5): s.p([(-20 + i * 9, 42 - abs(i - 2)), (-13 + i * 9, 42 - abs(i - 2)), (-17 + i * 9, 34 - abs(i - 2))], WHITE)
    elif f == 4:
        s.e(-40, 20, 10, 12, "e0937c").e(39, 20, 10, 12, "e0937c").e(0, 20, 30, 8, INK)
        for i in range(8): s.r(-25 + i * 6.5, 15, 5, 9, WHITE)
        s.r(-26, 19, 52, 1, INK)
    elif f == 6:
        s.r(-24, 16, 48, 4, INK).r(4, 18, 14, 18, PINK).e(11, 36, 7, 4, PINK).r(11, 20, 1, 14, "c4567c")
    elif f in (2, 3):
        pts = [(-26 + i * 6.5, 16 + (i % 2) * 7) for i in range(9)]
        for a, b in zip(pts, pts[1:]): s.l(*a, *b, INK, 4)
    else:
        s.p([(-30, 12), (30, 10), (26, 26), (0, 32), (-26, 27)], INK)
        for i in range(8): s.p([(-27 + i * 7, 12), (-21 + i * 7, 12), (-24 + i * 7, 20)], WHITE)
        for i in range(6): s.p([(-20 + i * 7, 28), (-14 + i * 7, 28), (-17 + i * 7, 21)], WHITE)
        s.r(14, 11, 6, 7, YELLOW)
    s.flat()
    if f == 3: s.l(-36, -28, -24, -20, INK, 2).l(-24, -20, -30, -8, INK, 2).l(34, 0, 24, 8, INK, 2).l(24, 8, 32, 14, INK, 2).flat()
    return s.finish()


def surungen(f):
    """Hacklenmis imlec: 0-1 kosar, 2 cigirir (isin), 3 sersem."""
    s = Sheet(38, 44); k = 2 if f == 1 else -2; c = "8f56c9"
    for i, (x, y) in enumerate(((-8, 8), (-2, 10), (5, 5), (8, 2))): s.l(x, y, x + (3 if i > 1 else -3) + (k if i % 2 else -k), y + 9, "4b2768", 2)
    s.cut()
    s.p([(-13, -17), (-13, 10), (-6, 5), (0, 13), (4, 5), (12, 5)], c).cut().p([(-11, -10), (-11, 5), (-8, 2)], "c79af0").flat()
    if f == 3: dead_eye(s, -7, -3, 2); dead_eye(s, 1, 0, 2)
    else: eye(s, -7, -4, 4, -1, -1); eye(s, 2, 0, 3, 0, 0, white=YELLOW)
    if f == 2: s.e(-4, 6, 5, 4, INK).r(-7, 3, 2, 2, WHITE).r(-3, 3, 2, 2, WHITE).r(-6, 7, 5, 2, RED)
    else: s.r(-9, 4, 11, 3, INK).r(-8, 4, 2, 1, WHITE).r(-4, 5, 2, 1, WHITE).r(-1, 4, 2, 1, WHITE)
    return s.flat().finish(1)


def dev_imlec(f):
    """Kasanin kustugu dev imlec: oduluh kabugu. 0 dikilir, 1 catlar."""
    s = Sheet(96, 118); c = "8f56c9"; dark = "4b2768"
    for x, y, dx in ((-26, 24, -10), (-12, 34, -5), (12, 26, 7), (24, 20, 12)): s.l(x, y, x + dx, y + 18, dark, 5).r(x + dx - 4, y + 16, 9, 5, PINK)
    s.cut()
    s.p([(-34, -50), (-34, 32), (-15, 15), (2, 44), (16, 37), (4, 13), (31, 13)], c).cut()
    s.p([(-30, -38), (-30, 20), (-24, 14)], "c79af0").flat()
    for x, y, r in ((-20, -20, 2), (-6, -8, 3), (12, 6, 2), (-12, 24, 3), (4, 30, 2)): s.e(x, y, r, r, dark)
    s.flat()
    eye(s, -18, -6, 9, 2, 2); eye(s, 2, 0, 6, 0, 2, white=YELLOW); s.flat()
    s.l(-28, -20, -10, -15, INK, 3).p([(-28, 8), (12, 10), (2, 18), (-20, 18)], INK)
    for i in range(5): s.p([(-25 + i * 7, 9), (-19 + i * 7, 9), (-22 + i * 7, 15)], WHITE)
    s.flat()
    if f:
        pts = [(-34, -26), (-22, -30), (-16, -18), (-4, -24), (-2, -10), (12, -8), (8, 4), (22, 8)]
        for a, b in zip(pts, pts[1:]): s.l(*a, *b, INK, 4)
        s.flat()
        for a, b in zip(pts, pts[1:]): s.l(*a, *b, WHITE, 2)
        s.flat()
    return s.finish()


SINGLES = {}
for prefix, folder in (("cur_", "skins/cursors/skin_"), ("prz_", "skins/base/skin_"), ("old_", "skins/cursors/anim_"), ("acc_", "skins/acc/acc_"), ("charm_", "skins/acc/charm_")):
    for key, draw in list(globals().items()):
        if key.startswith(prefix):
            SINGLES[key] = (draw, folder + key[len(prefix):] + (".png" if prefix != "prz_" else "_priz.png"))
for key in ("old_uclu", "old_tekli", "old_pasli", "old_ups", "old_altin"):
    SINGLES[key] = (SINGLES[key][0], "skins/base/anim_%s_priz.png" % key[4:])
SHEETS = {"kasa": (kasa, 7), "surungen": (surungen, 4), "dev_imlec": (dev_imlec, 2)}


def paste(lines, path):
    w, h = lines[0][0].size
    strip = Image.new("RGBA", (w * len(lines[0]), h * len(lines)))
    for v, line in enumerate(lines):
        for f, im in enumerate(line):
            strip.paste(im, (f * w, v * h))
    path = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    strip.save(path)


def render(name):
    if name in LOOKS:
        paste(look(name), "skins/cast/%s.png" % name)
    elif name in SHEETS:
        draw, frames = SHEETS[name]
        paste([[draw(f) for f in range(frames)]], "case/%s.png" % name)
    else:
        draw, path = SINGLES[name]
        line = []
        for T[0] in range(PHASES):
            made = draw(); line.append(made.finish(1) if name.startswith("acc_") else made.base)
        paste([line], path)


if __name__ == "__main__":
    names = sys.argv[1:] or [*LOOKS, *SHEETS, *SINGLES]
    with Pool(os.cpu_count()) as pool:
        pool.map(render, names, chunksize=1)
    print(len(names), "kozmetik gorseli")
