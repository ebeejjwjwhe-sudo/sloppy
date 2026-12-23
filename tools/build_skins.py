# Kozmetikleri ve kasa gosterisinin ucubelerini uretir:  python -X utf8 tools/build_skins.py [ad...]
# Karakter skini = build_cast.py'deki asil cizim + renk tablosu (PAINT) + ustune/altina eklenen parcalar.
# Kare duzeni asil sayfayla aynidir, oyun kodu yalnizca dosyayi degistirir. Katalog: scripts/skin_catalog.gd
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
PAD = 20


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


def bob(f, walk=4):
    return -abs(WALK[f % 4]) if f < walk else 0


def zombi(s, f):
    b = bob(f)
    s.e(1, -14 + b, 6, 4, PINK).cut().l(-2, -15 + b, 0, -13 + b, "c4567c").l(3, -16 + b, 3, -13 + b, "c4567c").flat()
    s.l(-9, 3 + b, -4, 6 + b, INK).l(-8, 2 + b, -8, 6 + b, INK).l(-6, 3 + b, -6, 7 + b, INK).r(5, 1 + b, 2, 5, RED).flat()


def vampir(s, f):
    b = bob(f)
    s.p([(-8, -10 + b), (-3, -12 + b), (0, -8 + b), (3, -12 + b), (8, -10 + b), (5, -15 + b), (-5, -15 + b)], INK).flat()
    s.p([(-4, 4 + b), (-1, 4 + b), (-3, 9 + b)], WHITE).p([(3, 4 + b), (6, 4 + b), (5, 9 + b)], WHITE).cut(True, False)


def yarasa(s, f):
    k = WALK[f % 4] * 3
    for side in (-1, 1):
        s.p([(side * 6, 0), (side * 22, -12 + k), (side * 24, 2 + k), (side * 17, 0), (side * 14, 7), (side * 9, 4)], "3b2352")
    s.cut()


def kaplica(s, f):
    if f == 5:
        return
    b = bob(f)
    s.e(0, -20 + b, 11, 5, WHITE).e(3, -25 + b, 7, 5, WHITE).cut().l(-6, -20 + b, 7, -22 + b, "bcd8ee", 2).flat()
    s.e(0, 14 + b, 27, 7, YELLOW).cut()
    s.e(-22, 6 + b, 6, 6, YELLOW).cut().r(-30, 6 + b, 5, 3, ORANGE).cut().r(-25, 3 + b, 2, 2, INK).flat()


def dondurmaci(s, f):
    b = bob(f)
    s.p([(15, -26 + b), (27, -26 + b), (21, -11 + b)], TAN).cut()
    s.e(21, -26 + b, 7, 4, PINK).e(21, -30 + b, 5, 3, PAPER).cut().e(22, -33 + b, 2, 2, RED).cut()
    for i in range(7):
        s.p([(-29 + i * 8, -13 + b), (-21 + i * 8, -13 + b), (-23 + i * 8, -8 + b), (-27 + i * 8, -8 + b)], RED if i % 2 else WHITE)
    s.cut()


def ordek(s, f):
    b = bob(f)
    s.e(0, -9 + b, 8, 3, YELLOW).e(1, -13 + b, 2, 3, YELLOW).cut()
    s.e(0, 3 + b, 5, 2, ORANGE).cut()
    s.p([(-7, 5 + b), (-13, 3 + b), (-8, 9 + b)], YELLOW).p([(7, 5 + b), (13, 3 + b), (8, 9 + b)], YELLOW).cut()


def korsan(s, f):
    b = bob(f)
    s.p([(-15, -9 + b), (15, -9 + b), (12, -17 + b), (4, -23 + b), (-4, -23 + b), (-12, -17 + b)], INK).cut()
    s.e(0, -16 + b, 3, 3, WHITE).r(-1, -14 + b, 3, 3, WHITE).r(-2, -17 + b, 1, 1, INK).r(1, -17 + b, 1, 1, INK).r(-14, -10 + b, 28, 1, YELLOW).flat()
    if f != 4:
        s.e(-4, -3 + b, 4, 4, INK).l(-8, -6 + b, 8, -8 + b, INK).flat()


def ressam(s, f):
    b = bob(f)
    for x, y, w, h in ((-21, -27, 42, 4), (-21, 20, 42, 5), (-21, -27, 4, 51), (17, -27, 4, 51)):
        s.r(x, y + b, w, h, "d9a33a")
    s.cut()
    s.e(3, -29 + b, 13, 5, RED).e(6, -34 + b, 2, 2, RED).cut()
    stache(s, 0, -12 + b, 6).flat()


def yilan(s, f):
    k = WALK[f % 4]
    for x, y in ((10, -8), (10, 0), (10, 8), (-7, -4), (-7, 4), (6, 4)):
        s.r(x - 1, y, 3, 3, YELLOW)
    s.flat()
    s.l(0, 6, 0, 11 + k, RED, 2).l(0, 11 + k, -3, 14 + k, RED).l(0, 11 + k, 3, 14 + k, RED).cut()


def piyango(s, f):
    b = bob(f)
    for i in range(9):
        lit = (i + f) % 2
        s.e(-23 + i * 6, -20 + b, 2.5, 2.5, YELLOW if lit else WHITE)
    s.cut()
    s.p([(0, -36 + b), (3, -29 + b), (10, -29 + b), (5, -25 + b), (7, -19 + b), (0, -23 + b), (-7, -19 + b), (-5, -25 + b), (-10, -29 + b), (-3, -29 + b)], YELLOW).cut()


def palyaco(s, f):
    if f == 0:
        return
    for side in (-1, 1):
        s.e(side * 20, -10, 7, 6, ORANGE).e(side * 24, -4, 5, 5, ORANGE).e(side * 17, -17, 6, 5, ORANGE)
    s.cut()
    s.e(0, 1, 5, 5, RED).cut().r(-2, -2, 2, 2, WHITE).flat()


def mum(s, f):
    k = WALK[f % 4]; b = -abs(k)
    s.r(-1, -19 + b, 2, 6, INK).flat()
    s.p([(-5, -20 + b), (5, -20 + b), (3 + k, -28 + b), (k, -34 + b), (-3 + k, -28 + b)], ORANGE).cut()
    s.p([(-2, -21 + b), (2, -21 + b), (k, -28 + b)], YELLOW).flat()
    for i in range(3):
        s.l(-9, 6 + i * 4 + b, 4, 1 + i * 4 + b, RED, 2)
    s.flat()


def hayalet(s, f):
    k = WALK[f]
    s.e(-9, -27 + k, 9, 3, YELLOW).e(-9, -27 + k, 6, 1, INK).cut()
    s.r(-14, 16, 5, 5, STEEL).e(-12, 24, 4, 4, SLATE).cut()


def buz(s, f):
    for i in range(6):
        s.p([(-23 + i * 9, 18), (-17 + i * 9, 18), (-20 + i * 9, 25 + (i + f) % 3)], "bff0ff")
    s.cut()
    s.r(-25, -11, 50, 3, WHITE).e(-14, -10, 6, 3, WHITE).e(8, -10, 8, 4, WHITE).cut()


def head_of(f):
    """build_cast.intern kafasinin o karedeki kaymasi."""
    return (bob(f) if f < 4 else 0) - (2 if f == 4 else 0) + (2 if f in (5, 6) else 0)


def fanus(s, f):
    h = head_of(f)
    s.r(-15, -10 + h, 4, 9, ORANGE).cut()
    s.e(-1, -12 + h, 17, 15, "bfe6f2").cut()


def astronot(s, f):
    h = head_of(f)
    s.l(-13, -17 + h, -9, -23 + h, WHITE, 2).r(8, -26 + h, 1, 6, STEEL).e(8, -27 + h, 2, 2, RED).flat()
    s.r(-5, 4 + bob(f), 4, 3, RED).r(0, 4 + bob(f), 3, 3, BLUE).flat()


def kolili(s, f):
    h = head_of(f)
    s.p([(-14, -21 + h), (-20, -25 + h), (-13, -25 + h)], TAN).p([(12, -21 + h), (19, -25 + h), (12, -25 + h)], TAN).cut()
    s.r(-14, -22 + h, 27, 21, "cf9a5c").cut().r(-3, -22 + h, 5, 6, "ecd9a0").flat()
    if f == 6:
        s.r(-9, -12 + h, 6, 1, INK).r(2, -12 + h, 6, 1, INK)
    elif f in (4, 5):
        s.l(-9, -15 + h, -4, -12 + h, INK, 2).l(8, -15 + h, 3, -12 + h, INK, 2)
    else:
        s.r(-8, -15 + h, 3, 4, INK).r(3, -15 + h, 3, 4, INK)
    s.l(-6, -7 + h, 0, -5 + h, INK, 2).l(0, -5 + h, 5, -8 + h, INK, 2).flat()


def ninja(s, f):
    h, k = head_of(f), WALK[f % 4]
    s.p([(-11, -19 + h), (-24, -23 + h + k * 2), (-22, -18 + h + k * 2)], RED).p([(-11, -17 + h), (-22, -14 + h - k * 2), (-18, -11 + h - k * 2)], RED).cut()
    s.r(-13, -20 + h, 25, 4, RED).cut().r(-2, -20 + h, 6, 4, STEEL).flat()


def ari(s, f):
    s.r(-12, 5, 24, 1, INK)
    for side in (-1, 1):
        s.l(side * 4, -18, side * 9, -25, INK, 2).e(side * 9, -26, 2, 2, YELLOW)
    s.cut()
    s.p([(-3, 17), (3, 17), (0, 25)], INK).flat()


def ari_kanat(s, f):
    k = 4 if f % 2 else 0
    for side in (-1, 1):
        s.e(side * 17, 2 - k, 9, 5, "cfeffa").e(side * 15, 8 - k, 6, 4, "cfeffa")
    s.cut()


def guvercin(s, f):
    s.p([(-3, -7), (5, -7), (1, 0)], ORANGE).cut().r(-2, -8, 6, 2, WHITE).flat()
    s.e(-6, 3, 4, 2, "57b89a").e(6, 3, 4, 2, "9a6cc9").flat()


def guvercin_kanat(s, f):
    k = 6 if f % 2 else 0
    for side in (-1, 1):
        s.p([(side * 8, 3), (side * 26, -6 + k), (side * 25, 1 + k), (side * 22, 5 + k), (side * 17, 9), (side * 9, 12)], "8f96a8")
    s.cut()


def faks(s, f):
    s.r(-12, -17, 24, 5, SLATE).cut().r(-8, -16, 3, 2, "8dff8a").r(4, -16, 5, 2, INK).flat()
    s.r(-7, 0, 14, 9 + (4 if f == 2 else f % 2), WHITE).cut()
    for i in range(3):
        s.r(-5, 2 + i * 2, 9 - i * 2, 1, GREY)
    s.flat()


def dayi_h(f):
    return (1 if f in (1, 3) else 0) + (-2 if f in (5, 6) else 0)


def plaj(s, f):
    h, b = dayi_h(f), 1 if f in (1, 3) else 0
    for x, y in ((-10, -3), (-7, 5), (9, 1), (8, 9), (-12, 3)):
        s.r(x, y + b, 3, 1, YELLOW).r(x + 1, y - 1 + b, 1, 3, YELLOW)
    s.flat()
    s.e(2, -27 + h, 20, 4, "ecd08a").e(1, -31 + h, 11, 7, "ecd08a").cut().r(-10, -30 + h, 23, 3, RED).flat()
    s.r(-4, -23 + h, 7, 5, INK).r(5, -23 + h, 7, 5, INK).r(-10, -23 + h, 22, 1, INK).r(-3, -22 + h, 2, 1, WHITE).r(6, -22 + h, 2, 1, WHITE).flat()


def robodayi(s, f):
    h = dayi_h(f)
    s.r(-5, -24 + h, 18, 6, INK).cut().r(-3 + (f * 3) % 9, -22 + h, 5, 2, "ff3b3b").flat()
    s.r(-9, -15 + h, 2, 2, SLATE).r(-7, -12 + h, 2, 2, SLATE).l(-4, -36 + h, -8, -43 + h, STEEL, 2).e(-8, -44 + h, 2, 2, RED).cut()


def noel(s, f):
    h, b = dayi_h(f), 1 if f in (1, 3) else 0
    s.r(-4, -8 + b, 5, 17, WHITE).cut()
    if f not in (5, 6):
        s.p([(-7, -14 + h), (11, -14 + h), (9, -4 + h), (3, 1 + h), (-4, -4 + h)], WHITE).cut()
        stache(s, 4, -14 + h, 8, STEEL).r(1, -9 + h, 6, 1, RED).flat()
    s.p([(-12, -26 + h), (13, -26 + h), (4, -37 + h), (-13, -41 + h), (-18, -33 + h)], RED).cut()
    s.e(-18, -31 + h, 4, 4, WHITE).e(-10, -25 + h, 5, 4, WHITE).e(0, -26 + h, 7, 4, WHITE).e(10, -25 + h, 5, 4, WHITE).cut()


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
}


def look(name):
    base, paint, over, under = LOOKS[name]
    draw, frames, rows = bc.CAST[base]
    sheet, bc.Sheet, bc.rgb = bc.Sheet, Costume, painted
    lines = []
    for v in range(rows):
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
    s.l(6, 20, 19, 9, TAN, 3).cut()
    for x, y, c in ((5, 6, RED), (8, 9, LEAF), (7, 13, RED), (12, 9, RED), (10, 13, GREEN), (4, 4, GREEN)): s.r(x, y, 2, 2, c)
    return s.flat()


def cur_sineklik():
    s = Grid(24, 24)
    s.l(11, 11, 21, 21, WOOD, 2).cut()
    s.p([(1, 4), (5, 1), (13, 8), (8, 13)], RED).cut()
    for i in range(3): s.l(4 + i * 3, 4 + i * 2, 5 + i * 2, 5 + i * 2, INK)
    s.r(5, 7, 1, 1, INK).r(7, 4, 1, 1, INK).r(9, 9, 1, 1, INK)
    return s.flat()


def cur_erimis():
    s = Grid(24, 24)
    s.p([(1, 1), (1, 13), (14, 13)], PINK).e(8, 17, 7.5, 4, PINK).r(3, 11, 3, 6, PINK).r(8, 11, 4, 5, PINK).cut()
    s.r(3, 5, 1, 5, WHITE).r(5, 17, 4, 1, WHITE).e(18, 20, 1.5, 1.5, PINK)
    return s.flat()


def cur_kontrol():
    s = Grid(24, 24)
    s.l(2, 2, 9, 9, STEEL, 2).cut()
    s.l(9, 9, 18, 18, "ff9d4a", 5).cut()
    s.l(11, 11, 15, 15, "ffe98a", 1).l(12, 11, 16, 15, RED, 1).flat()
    s.r(17, 17, 5, 5, NAVY).cut()
    return s


def cur_hamsi():
    s = Grid(24, 24)
    s.p([(14, 14), (22, 15), (15, 22)], TEAL).cut()
    s.p([(1, 1), (11, 3), (17, 16), (15, 17), (3, 11)], "5f9fc0").cut()
    s.p([(2, 4), (4, 11), (14, 16)], STEEL).e(5, 5, 2, 2, WHITE).r(5, 5, 1, 1, INK).l(9, 5, 7, 9, NAVY).l(12, 9, 10, 12, NAVY)
    return s.flat()


def cur_kurdan():
    s = Grid(24, 24)
    s.l(1, 1, 21, 21, TAN, 2).cut()
    s.e(9, 9, 4.5, 4.5, "8a9a3a").cut().e(10, 8, 1.5, 1.5, RED).flat()
    s.r(13, 13, 6, 6, "fff0b0").cut().r(15, 15, 1, 1, ORANGE).flat()
    return s


def cur_protez():
    s = Grid(24, 24); c = "8fce5a"
    s.r(7, 10, 13, 11, c).cut()
    s.l(3, 3, 11, 13, c, 5).cut()
    s.p([(1, 1), (5, 2), (3, 6)], "e9ffd0").flat()
    for y in (12, 15, 18): s.r(14, y, 7, 2, c).cut()
    s.l(6, 9, 10, 6, YELLOW, 2).r(8, 5, 3, 3, "7fe9ff").cut()
    s.e(12, 17, 2.5, 2.5, WHITE).r(12, 17, 1, 1, INK)
    return s.flat()


def cur_bordro():
    s = Grid(24, 24)
    s.p([(1, 1), (22, 9), (12, 12)], WHITE).cut()
    s.p([(1, 1), (12, 12), (9, 22)], PAPER).cut()
    s.p([(1, 1), (12, 12), (10, 17)], GREY).flat()
    s.l(9, 5, 16, 8, BLUE).l(5, 9, 8, 17, RED).r(17, 17, 2, 1, STEEL).r(20, 20, 2, 1, STEEL)
    return s.flat()


def cur_ucube():
    s = Grid(24, 24)
    for x0, y0, x1, y1 in ((4, 14, 2, 20), (8, 16, 7, 22), (13, 12, 18, 16), (12, 10, 20, 11)): s.l(x0, y0, x1, y1, "5a2d7a", 2)
    s.cut()
    s.p(ARROW[:3] + [(9, 15), (15, 12)], PURPLE).cut()
    s.e(4.5, 7, 2.5, 2.5, WHITE).r(4, 7, 2, 2, INK).e(9, 10.5, 1.6, 1.6, YELLOW).r(9, 10, 1, 1, INK)
    s.r(3, 11, 7, 2, INK).r(4, 11, 1, 1, WHITE).r(6, 11, 1, 1, WHITE).r(8, 12, 1, 1, WHITE)
    return s.flat()


# ---------------------------------------------------------------- prizler (96x48, yuvalar x=20,41,62)

def strip_body(c, foot, plug=True):
    s = Grid(96, 48)
    if plug: s.r(3, 20, 90, 8, SLATE).cut()
    s.r(8, 11, 80, 28, c).r(10, 9, 76, 32, c).cut()
    s.r(10, 36, 76, 5, foot).flat()
    return s


def sockets(s, rim=SLATE, face="b9bcc9", eyes=INK):
    for x in (12, 33, 54):
        s.r(x, 15, 17, 18, INK).r(x + 1, 14, 15, 20, INK).r(x + 2, 16, 13, 16, rim).r(x + 3, 18, 11, 12, face)
        s.r(x + 4, 21, 3, 6, eyes).r(x + 10, 21, 3, 6, eyes)
    return s.flat()


def switch(s, c=RED):
    s.r(75, 15, 9, 18, INK).r(77, 17, 5, 14, c).r(77, 17, 5, 5, WHITE)
    return s.flat()


def prz_sardalya():
    s = Grid(96, 48)
    s.e(48, 26, 44, 17, STEEL).cut().e(48, 25, 38, 12, "6f7a92").flat()
    for i, x in enumerate((14, 35, 56)):
        s.e(x + 9, 25, 10, 6, "8fb6cc").p([(x + 17, 25), (x + 22, 20), (x + 22, 30)], "8fb6cc")
        s.cut()
        s.r(x + 3, 22, 3, 6, INK).r(x + 9, 22, 3, 6, INK).r(x + 5, 19, 6, 1, WHITE)
    s.flat()
    s.p([(60, 8), (90, 2), (93, 10), (66, 13)], GREY).cut().e(88, 7, 2, 2, INK).flat()
    s.r(38, 38, 20, 5, RED).cut().text(48, 38, "SKT", WHITE)
    return s.flat()


def prz_kaset():
    s = strip_body("3a3650", "262238"); s.r(13, 11, 70, 20, PAPER).r(13, 13, 70, 3, RED).r(13, 27, 70, 3, BLUE).flat()
    for x in (18, 39, 60):
        s.e(x + 9, 22, 8, 8, WHITE).cut().e(x + 9, 22, 5.5, 5.5, SLATE).r(x + 6, 20, 2, 5, INK).r(x + 10, 20, 2, 5, INK).flat()
    s.p([(26, 41), (30, 34), (66, 34), (70, 41)], SLATE).cut()
    s.l(70, 40, 80, 44, "8a5a3a", 2).l(80, 44, 91, 38, "8a5a3a", 2)
    return s.flat()


def prz_tost():
    s = strip_body("c8cedb", SLATE)
    for x in (13, 34, 55):
        s.r(x, 3, 15, 14, "e0a85c").cut().r(x + 2, 5, 11, 9, "f6d694").flat()
    s.r(9, 13, 78, 25, "c8cedb").cut().r(10, 36, 76, 3, SLATE).flat()
    for x in (13, 34, 55):
        s.r(x, 18, 15, 13, INK).r(x + 1, 19, 13, 11, ORANGE).r(x + 3, 21, 3, 6, INK).r(x + 9, 21, 3, 6, INK)
    s.flat(); s.r(76, 16, 4, 18, INK).r(74, 20, 9, 5, RED)
    return s.flat()


def prz_timsah():
    s = Grid(96, 48); c = GREEN
    s.p([(80, 20), (95, 12), (92, 30), (82, 34)], c).cut()
    for x in (16, 66): s.r(x, 36, 10, 8, LEAF)
    s.cut()
    s.r(6, 14, 80, 24, c).r(3, 20, 8, 16, c).cut()
    for i in range(7): s.p([(24 + i * 8, 14), (32 + i * 8, 14), (28 + i * 8, 8)], LEAF)
    s.cut()
    s.e(12, 12, 5, 5, WHITE).cut().e(11, 12, 2, 2.5, INK).flat()
    sockets(s, LEAF, "c9e8a0")
    s.r(4, 35, 72, 2, INK)
    for i in range(12): s.p([(5 + i * 6, 35), (10 + i * 6, 35), (7 + i * 6, 40)], WHITE)
    s.cut(True, False)
    return s


def prz_ucube():
    s = Grid(96, 48); c = "b5527e"
    for x, k in ((14, 3), (30, -3), (50, 3), (68, -2), (80, 4)): s.l(x, 34, x + k, 45, "7c3357", 4)
    s.cut()
    s.r(8, 12, 80, 26, c).e(12, 24, 9, 12, c).e(84, 24, 9, 12, c).e(30, 12, 12, 5, c).e(66, 12, 14, 6, c).cut()
    for x, look_at in ((20, -2), (41, 1), (62, 2)):
        s.e(x + 1, 21, 9, 8, WHITE).cut().e(x + 1 + look_at, 21, 3.5, 4.5, TEAL).e(x + 1 + look_at, 21, 1.5, 3.5, INK).l(x - 7, 18, x - 4, 20, RED).flat()
    s.r(14, 31, 66, 5, INK)
    for i in range(11): s.p([(15 + i * 6, 31), (19 + i * 6, 31), (17 + i * 6, 35)], WHITE)
    s.flat(); s.r(44, 34, 9, 10, PINK).e(48, 43, 4.5, 3, PINK).cut().r(48, 36, 1, 6, "c4567c")
    s.e(80, 20, 4, 4, YELLOW).e(80, 20, 1.5, 2.5, INK)
    return s.flat()


# ---------------------------------------------------------------- aksesuarlar
# Sapkalar 26 px'lik kafaya gore cizilir ve alt kenarindan oturur; gozlukler ortasindan goz hizasina gelir.

def acc_baret():
    s = Sheet(34, 20)
    s.e(0, 4, 13, 11, YELLOW).r(-16, 4, 32, 4, YELLOW).cut().r(-2, -7, 4, 11, ORANGE).r(-16, 8, 32, 12, WHITE).flat()
    return erase(s, 17)


def acc_pervane():
    s = Sheet(34, 26)
    s.e(0, 8, 13, 10, BLUE).cut().p([(-4, -2), (4, -2), (6, 9), (-6, 9)], RED).p([(8, 1), (12, 8), (12, 10), (6, 10)], YELLOW).flat()
    s.r(-1, -8, 2, 7, SLATE).e(-7, -9, 7, 2.5, ORANGE).e(7, -9, 7, 2.5, GREEN).cut()
    return erase(s, 22)


def acc_parti():
    s = Sheet(26, 34)
    s.p([(-9, 13), (9, 13), (0, -11)], PINK).cut().l(-6, 7, 5, 3, YELLOW, 2).l(-4, 1, 3, -2, TEAL, 2).r(-5, 10, 2, 2, WHITE).r(3, 8, 2, 2, WHITE).flat()
    s.e(0, -12, 3.5, 3.5, YELLOW).cut()
    return s


def acc_bitki():
    s = Sheet(30, 34)
    s.l(0, 5, -8, -6, LEAF, 2).l(0, 5, 8, -7, LEAF, 2).l(0, 5, 0, -11, LEAF, 2)
    s.e(-9, -7, 4, 5, GREEN).e(9, -8, 4, 5, GREEN).e(0, -11, 4, 5, GREEN).cut()
    s.p([(-8, 4), (8, 4), (6, 15), (-6, 15)], "c4623a").r(-9, 3, 18, 4, "c4623a").cut()
    return s


def acc_piksel_gozluk():
    s = Sheet(34, 14)
    s.r(-15, -4, 30, 3, INK).r(-12, -1, 11, 3, INK).r(-10, 2, 7, 2, INK).r(2, -1, 11, 3, INK).r(4, 2, 7, 2, INK)
    for x in (-10, 4): s.r(x, -2, 2, 2, WHITE).r(x + 2, 0, 2, 2, WHITE)
    return s.flat()


def acc_hale():
    s = Sheet(38, 16)
    s.e(0, 0, 16, 5, YELLOW).cut()
    for x in range(-10, 11): s.base.paste((0, 0, 0, 0), (19 + x, 8 - (1 if abs(x) > 7 else 2), 20 + x, 8 + (1 if abs(x) > 7 else 2)))
    return s


def acc_huni():
    s = Sheet(30, 34)
    s.r(-12, 11, 24, 4, "e8702a").cut().p([(-8, 11), (8, 11), (2, -13), (-2, -13)], "ef7a30").cut()
    s.p([(-6, 5), (6, 5), (5, 0), (-5, 0)], WHITE).p([(-4, -4), (4, -4), (3, -8), (-3, -8)], WHITE)
    return s.flat()


def acc_tencere():
    s = Sheet(48, 24)
    s.l(10, -1, 19, -4, INK, 3).cut()
    s.r(-12, -7, 24, 15, "9aa3b5").r(-10, -9, 20, 2, "9aa3b5").r(-14, 6, 28, 3, "9aa3b5").cut().r(-9, -5, 3, 9, WHITE).e(4, -1, 3, 2, "7a8398").e(-2, 4, 1, 1, "7a8398")
    return s.flat()


def acc_kovboy():
    s = Sheet(44, 24)
    s.p([(-19, 1), (-14, 7), (14, 7), (19, 1), (12, 3), (-12, 3)], WOOD).cut()
    s.p([(-9, 5), (9, 5), (8, -7), (3, -9), (0, -6), (-3, -9), (-8, -7)], WOOD).cut().r(-9, 1, 19, 3, RED).r(-2, 1, 4, 3, YELLOW)
    return s.flat()


def acc_burun():
    s = Sheet(14, 14)
    return s.e(0, 0, 5, 5, RED).cut().r(-3, -3, 2, 2, WHITE).flat()


def acc_uc_d():
    s = Sheet(34, 16)
    s.r(-15, -5, 30, 10, WHITE).cut().r(-12, -3, 10, 6, RED).r(2, -3, 10, 6, "3fc4f0").r(-10, -2, 3, 1, WHITE).r(4, -2, 3, 1, WHITE)
    return s.flat()


def acc_hedef():
    s = Sheet(56, 26)
    s.r(-1, 2, 2, 10, WOOD).cut()
    s.r(-25, -11, 50, 14, PAPER).cut().text(0, -8, "BANA VUR", RED)
    return s.flat()


def charm_nazar():
    s = Sheet(16, 16)
    return s.e(0, 0, 6, 6, "2456c8").cut().e(0, 0, 4, 4, WHITE).e(0, 0, 2.5, 2.5, "5fc4f0").e(0, 0, 1, 1, INK).flat()


def charm_cay():
    s = Sheet(16, 18)
    s.p([(-5, -7), (5, -7), (3, -2), (5, 5), (-5, 5), (-3, -2)], "c4401f").cut().r(-5, -7, 10, 2, "f0c8b0").r(-2, -4, 1, 7, ORANGE).flat()
    return s.r(-6, 6, 12, 2, WHITE).cut()


def charm_disko():
    s = Sheet(18, 18)
    s.e(0, 0, 7, 7, STEEL).cut()
    for i, (x, y) in enumerate(((-4, -4), (0, -5), (3, -3), (-6, 0), (-2, -1), (2, 1), (5, 0), (-4, 3), (0, 4), (3, 4))): s.r(x, y, 2, 2, (PINK, "7fe9ff", YELLOW, WHITE)[i % 4])
    return s.flat()


def charm_balon():
    s = Sheet(20, 24)
    s.e(0, -2, 7, 8, RED).p([(-2, 6), (2, 6), (0, 4)], RED).cut().r(-4, -6, 2, 4, WHITE).r(-2, -1, 1, 2, INK).r(2, -1, 1, 2, INK).r(-1, 3, 3, 1, INK)
    return s.flat()


def charm_sinek():
    s = Sheet(16, 14)
    s.e(-3, -3, 3.5, 2.5, "cfeffa").e(3, -3, 3.5, 2.5, "cfeffa").cut().e(0, 1, 4, 3, "3a3650").cut().r(-3, 0, 2, 2, RED).r(1, 0, 2, 2, RED)
    return s.flat()


def charm_silindir():
    s = Sheet(20, 18)
    return s.r(-8, 4, 16, 3, "2a2536").cut().r(-5, -6, 10, 10, "2a2536").cut().r(-5, 1, 10, 2, RED).flat()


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
for prefix, folder in (("cur_", "skins/cursors/skin_"), ("prz_", "skins/base/skin_"), ("acc_", "skins/acc/acc_"), ("charm_", "skins/acc/charm_")):
    for key, draw in list(globals().items()):
        if key.startswith(prefix):
            SINGLES[key] = (draw, folder + key[len(prefix):] + (".png" if prefix != "prz_" else "_priz.png"))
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
        made = draw()
        paste([[made.finish(1) if name.startswith("acc_") else made.base]], path)


if __name__ == "__main__":
    names = sys.argv[1:] or [*LOOKS, *SHEETS, *SINGLES]
    with Pool(4) as pool:
        pool.map(render, names, chunksize=1)
    print(len(names), "kozmetik gorseli")
