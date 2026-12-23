# Dusman, Boss, bot ve Dayi karelerini uretir:  python -X utf8 tools/build_cast.py
# Her karakter bir fonksiyondur; f = kare numarasi. Koordinatin (0,0) noktasi sahnedeki konumdur.
# Parcalar katman katman eklenir: her katman kendi murekkep cizgisini alir, en sonda beyaz cikartma kenari eklenir.
import math
import os
import sys
from multiprocessing import Pool
from PIL import Image, ImageDraw
from build_font import cells

INK = "1b1420"
PAPER = "f6ecd6"
WHITE = "ffffff"
BROWN, RUST, TAN, SKIN = "a8542c", "7a3520", "e3a35c", "f2b98a"
RED, ORANGE, YELLOW, GREEN, LEAF = "d8433b", "ef8432", "f7c331", "5bb450", "2f7d43"
TEAL, BLUE, NAVY, PURPLE, PINK = "2fa39a", "4a86d8", "2b3a73", "8154b8", "f08bb0"
GREY, SLATE, STEEL, WOOD = "a9adb8", "5c6070", "d5dae6", "8a5a3a"


def rgb(c):
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


class Sheet:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.base = Image.new("RGBA", (w, h))
        self._new()

    def _new(self):
        self.im = Image.new("RGBA", (self.w, self.h))
        self.d = ImageDraw.Draw(self.im)

    def _pt(self, x, y):
        return (round(x + self.w / 2), round(y + self.h / 2))

    def e(self, x, y, rx, ry, c):
        a, b = self._pt(x - rx, y - ry), self._pt(x + rx, y + ry)
        self.d.ellipse([*a, b[0] - 1, b[1] - 1], fill=rgb(c)); return self

    def r(self, x, y, w, h, c):
        a = self._pt(x, y)
        self.d.rectangle([*a, a[0] + round(w) - 1, a[1] + round(h) - 1], fill=rgb(c)); return self

    def l(self, x1, y1, x2, y2, c, w=1):
        a, b = self._pt(x1, y1), self._pt(x2, y2)
        if w <= 1:
            self.d.line([a, b], fill=rgb(c)); return self
        steps = max(abs(a[0] - b[0]), abs(a[1] - b[1]), 1)
        for i in range(steps + 1):
            x, y = a[0] + (b[0] - a[0]) * i / steps, a[1] + (b[1] - a[1]) * i / steps
            x0, y0 = round(x - w / 2), round(y - w / 2)
            self.d.rectangle([x0, y0, x0 + w - 1, y0 + w - 1], fill=rgb(c))
        return self

    def p(self, pts, c):
        self.d.polygon([self._pt(*p) for p in pts], fill=rgb(c)); return self

    def text(self, x, y, word, c):
        width = sum(cells(ch)[1] for ch in word) - 1
        x -= width // 2
        for ch in word:
            dots, step = cells(ch)
            for dx, dy in dots:
                self.r(x + dx, y + dy, 1, 1, c)
            x += step
        return self

    def cut(self, outline=True, shade=True):
        """Katmani kapatir: ustu aydinlat, alti koyult, murekkep cizgisi cek."""
        src = self.im.load()
        out = self.im.copy(); px = out.load()
        solid = lambda x, y: 0 <= x < self.w and 0 <= y < self.h and src[x, y][3] > 0
        for y in range(self.h):
            for x in range(self.w):
                if solid(x, y):
                    if shade:
                        c = src[x, y]
                        if not solid(x, y - 1): px[x, y] = tuple(int(v + (255 - v) * .35) for v in c[:3]) + (255,)
                        elif not solid(x, y + 2): px[x, y] = tuple(int(v * .74) for v in c[:3]) + (255,)
                elif outline and any(solid(x + i, y + j) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    px[x, y] = rgb(INK)
        self.base.alpha_composite(out)
        self._new(); return self

    def flat(self):
        return self.cut(False, False)

    def finish(self, border=2):
        src = self.base.load()
        out = Image.new("RGBA", (self.w, self.h)); px = out.load()
        ring = [(i, j) for i in range(-border, border + 1) for j in range(-border, border + 1) if i * i + j * j <= border * border + 1]
        for y in range(self.h):
            for x in range(self.w):
                if src[x, y][3] == 0 and any(0 <= x + i < self.w and 0 <= y + j < self.h and src[x + i, y + j][3] for i, j in ring):
                    px[x, y] = rgb("fffaf0")
        out.alpha_composite(self.base)
        return out


# ---------------------------------------------------------------- yuz parcalari

def eye(s, x, y, r, px=0, py=0, lid=0, white=WHITE):
    s.e(x, y, r + 1, r + 1, INK).e(x, y, r, r, white)
    k = max(1, r * .45)
    s.e(x + px, y + py, k, k, INK)
    if lid > r * 1.5:
        s.e(x, y, r + 1, r + 1, lid_color[0]).r(x - r, y + 2, r * 2, 2, INK)
    elif lid:
        s.r(x - r, y - r, r * 2, lid, lid_color[0])
    return s


lid_color = [RUST]


def dead_eye(s, x, y, r):
    s.l(x - r, y - r, x + r - 1, y + r - 1, INK, 2).l(x + r - 1, y - r, x - r, y + r - 1, INK, 2); return s


def swirl(s, x, y, r):
    s.e(x, y, r + 1, r + 1, INK).e(x, y, r, r, WHITE).e(x, y, r * .7, r * .7, INK).e(x + 1, y, r * .45, r * .45, WHITE); return s


def grin(s, x, y, w, h, tilt=0):
    """Siritma: ucu kulaklara giden agiz ve dis sirasi."""
    s.p([(x - w, y - h + tilt), (x + w, y - h - tilt), (x + w * .7, y + h * .6), (x, y + h), (x - w * .7, y + h * .6)], INK)
    s.p([(x - w + 2, y - h + 1 + tilt), (x + w - 2, y - h + 1 - tilt), (x + w * .55, y + h * .3), (x, y + h * .55), (x - w * .55, y + h * .3)], WHITE)
    for i in range(-int(w) + 4, int(w) - 1, 4):
        s.l(x + i, y - h + 1, x + i, y + h * .3, GREY)
    return s


def shout(s, x, y, w, h):
    s.e(x, y, w, h, INK).e(x, y + h * .45, w * .6, h * .4, RED).r(x - w * .5, y - h + 1, w, 2, WHITE); return s


def stache(s, x, y, w, c="3a2520"):
    s.p([(x, y - 1), (x + w, y - 1), (x + w + 2, y + 3), (x + w * .5, y + 4), (x, y + 2), (x - w * .5, y + 4), (x - w - 2, y + 3), (x - w, y - 1)], c); return s


def feelers(s, x, y, sway, c=RUST, reach=9, spread=6):
    for side in (-1, 1):
        s.l(x + side * 3, y, x + side * spread + sway, y - reach * .6, c, 2).l(x + side * spread + sway, y - reach * .6, x + side * (spread + 3) + sway * 2, y - reach, c, 2)
    return s


WALK = [0, 1, 0, -1]


def feet(s, y, f, gap, c, shoe=None, lift=2):
    for side in (-1, 1):
        k = max(0, WALK[f % 4] * side) * lift if f < 4 else 0
        s.l(side * gap, y - 5, side * gap, y - k, c, 3)
        if shoe:
            s.r(side * gap - 2 - (side < 0), y - k - 1, 6, 3, shoe)
    return s.cut()


# ---------------------------------------------------------------- bocekler (0-3 yurume, 4 darbe, 5 ozel)

def roach_normal(f):
    """Kira odemeyen kiraci: atlet, cizgili pijama, elinde odenmemis fatura."""
    s = Sheet(44, 50); b = -abs(WALK[f % 4]) if f < 4 else 0; lid_color[0] = BROWN
    feelers(s, 0, -14 + b, WALK[f % 4], reach=8).cut()
    feet(s, 20, f, 5, BLUE, "c9563f")
    s.e(0, 2 + b, 11, 15, BROWN).cut()
    s.r(-8, 9 + b, 16, 7, BLUE)
    for x in (-5, 0, 5): s.r(x, 9 + b, 1, 7, STEEL)
    s.cut()
    s.p([(-7, -1 + b), (7, -1 + b), (9, 10 + b), (-9, 10 + b)], PAPER).cut()
    s.r(-2, 4 + b, 3, 2, YELLOW).r(3, 7 + b, 2, 1, ORANGE).flat()
    s.l(-9, 2 + b, -14, 8 + b if f != 5 else -6, BROWN, 3).l(9, 2 + b, 13, 0 + b, BROWN, 3).cut()
    s.r(10, -10 + b, 9, 12, WHITE).cut().r(12, -8 + b, 5, 1, RED).r(12, -5 + b, 5, 1, GREY).r(12, -3 + b, 3, 1, GREY).flat()
    if f == 4:
        dead_eye(s, -4, -7 + b, 2); dead_eye(s, 4, -7 + b, 2); shout(s, 0, -1 + b, 3, 3)
    elif f == 5:
        eye(s, -4, -8 + b, 4, 0, 0, white=YELLOW); eye(s, 4, -8 + b, 4, 0, 0, white=YELLOW); shout(s, 0, -1, 2, 2)
    else:
        eye(s, -4, -7 + b, 3, 1, 1, 2); eye(s, 4, -7 + b, 3, 1, 1, 2); grin(s, 0, -1 + b, 6, 3, 1)
    s.flat()
    return s.finish()


def roach_fast(f):
    """Kanat acan psikopat: esofman ustu pelerin, biri kucuk biri dev goz."""
    s = Sheet(52, 44); k = WALK[f % 4]; b = -abs(k)
    if f == 5:
        for side in (-1, 1): s.e(side * 14, -8, 10, 6, "f8dfa0").l(side * 6, -4, side * 21, -11, TAN)
        s.cut()
    s.p([(-3, -3 + b), (3, -3 + b), (15, 8 + k * 2), (9, 13 - k), (3, 10)], RED).cut()
    feelers(s, 0, -10 + b, k * 2, ORANGE, 9, 7).cut()
    for side in (-1, 1): s.l(side * 4, 9 + b, side * 8 + k * 4 * side, 17 - max(0, k * side) * 3, RUST, 3)
    s.cut()
    s.e(0, 1 + b, 9, 12, ORANGE).cut()
    s.e(0, 6 + b, 5, 5, TAN).flat()
    s.r(-9, -1 + b, 18, 2, WHITE).flat()
    s.l(-8, 3 + b, -14, -2 - k * 2, ORANGE, 3).l(8, 3 + b, 14, -2 + k * 2, ORANGE, 3).cut()
    if f == 4:
        dead_eye(s, -4, -5, 2); dead_eye(s, 4, -5, 2); shout(s, 0, 2, 3, 3)
    else:
        eye(s, -4, -6 + b, 5, -k, 0); eye(s, 5, -5 + b, 2, 0, 0); grin(s, 0, 3 + b, 7, 3, -1)
        s.r(1, 5 + b, 2, 4, PINK)
    s.flat()
    return s.finish()


def roach_tank(f):
    """Raid icen dayi: dev gobek, biyik, elinde pipetli bocek spreyi. 5: olu taklidi."""
    s = Sheet(68, 66); b = -abs(WALK[f % 4]) if f < 4 else 0; c = "6d5a78"; lid_color[0] = c
    if f == 5:
        for side in (-1, 1):
            s.l(side * 9, 4, side * 13, -12, "4d3f57", 4).l(side * 3, 2, side * 4, -14, "4d3f57", 4)
        s.cut()
        s.e(0, 12, 24, 14, c).cut().e(0, 7, 17, 8, PAPER).cut()
        s.e(0, 5, 2, 2, INK).flat()
        s.e(-24, 14, 6, 6, c).cut()
        dead_eye(s, -26, 12, 2); s.r(-27, 18, 3, 5, PINK).flat()
        s.r(16, -20, 2, 13, WOOD).e(17, -22, 4, 4, YELLOW).e(17, -22, 2, 2, RED).cut()
        return s.finish()
    feelers(s, 0, -20 + b, WALK[f % 4], "4d3f57", 8, 8).cut()
    feet(s, 28, f, 10, SKIN, "3f78c9", 3)
    s.e(0, 6 + b, 22, 20, c).cut()
    s.e(0, 10 + b, 18, 16, PAPER).cut()
    s.r(-12, 20 + b, 24, 5, NAVY).cut()
    s.e(0, 16 + b, 2, 2, INK)
    for x, y in ((-6, 5), (-3, 7), (2, 5), (5, 8), (0, 3), (-8, 9), (8, 6)): s.r(x, y + b, 1, 2, SLATE)
    s.r(-9, 12 + b, 3, 2, ORANGE).flat()
    s.e(0, -10 + b, 13, 11, c).cut()
    s.l(-19, 4 + b, -25, 12 + b, c, 4).l(19, 4 + b, 23, -2 + b, c, 4).cut()
    s.r(20, -14 + b, 8, 15, RED).r(22, -17 + b, 4, 3, STEEL).cut().r(20, -9 + b, 8, 4, YELLOW).l(24, -17 + b, 15, -5 + b, WHITE).flat()
    if f == 4:
        dead_eye(s, -5, -12, 2); dead_eye(s, 5, -12, 2); shout(s, 0, -3, 4, 3)
    else:
        eye(s, -5, -12 + b, 4, 1, 1, 3); eye(s, 5, -12 + b, 4, 1, 1, 3)
        s.r(-10, -18 + b, 20, 2, INK)
    stache(s, 0, -6 + b, 8); s.flat()
    return s.finish()


def roach_carrier(f):
    """Bocek dolmusu: bacakli minibus. Patlamadan once 5 yanip soner."""
    s = Sheet(72, 56); k = WALK[f % 4]; b = -abs(k); hot = f == 5
    for i, x in enumerate((-18, -6, 7, 19)):
        up = max(0, k * (1 if i % 2 else -1)) * 3 if f < 4 else 0
        s.l(x, 13, x + 2, 23 - up, RUST, 3).r(x, 22 - up, 6, 2, INK)
    s.cut()
    s.r(-29, -13 + b, 56, 29, RED if hot else "f3e3b0").r(27, -1 + b, 3, 17, RED if hot else "f3e3b0").cut()
    s.r(-29, 6 + b, 59, 4, BLUE if not hot else YELLOW).flat()
    s.r(-20, -20 + b, 36, 8, NAVY).cut().text(-2, -20 + b, "DOLU" if f % 4 < 2 else "UZAR", YELLOW).flat()
    for i, x in enumerate((-26, -14, -2)):
        s.r(x, -9 + b, 10, 11, INK).r(x + 1, -8 + b, 8, 9, "bfe6f2")
        s.e(x + 5, -1 + b + (k if i % 2 else -k), 4, 5, BROWN)
        s.r(x + 2, -3 + b + (k if i % 2 else -k), 2, 2, WHITE).r(x + 6, -3 + b + (k if i % 2 else -k), 2, 2, WHITE)
        s.r(x + 3, -2 + b + (k if i % 2 else -k), 1, 1, INK).r(x + 6, -2 + b + (k if i % 2 else -k), 1, 1, INK)
    s.r(-27, 1 + b, 35, 1, INK).flat()
    s.r(11, -10 + b, 17, 13, INK).r(12, -9 + b, 15, 11, "bfe6f2").e(19, -2 + b, 6, 6, BROWN).flat()
    eye(s, 17, -4 + b, 2, 1, 0); eye(s, 22, -4 + b, 2, 1, 0); stache(s, 20, 0 + b, 3); s.flat()
    s.r(26, 9 + b, 4, 4, YELLOW).r(-29, 11 + b, 3, 3, ORANGE).cut()
    if f == 4: s.l(12, -9, 20, -3, WHITE).l(20, -3, 17, 1, WHITE).flat()
    return s.finish()


def roach_baby(f):
    s = Sheet(30, 32); k = WALK[f % 4]; b = -abs(k)
    feelers(s, 0, -7 + b, k, BROWN, 5, 4).cut()
    feet(s, 11, f, 3, RUST, None, 2)
    s.e(0, 6 + b, 5, 4, WHITE).cut()
    s.e(0, -2 + b, 8, 7, TAN).cut()
    if f == 4:
        dead_eye(s, -3, -3, 2); dead_eye(s, 4, -3, 2); shout(s, 0, 2, 2, 2)
    else:
        eye(s, -3, -3 + b, 3, 0, 1); eye(s, 4, -3 + b, 3, 0, 1)
        s.e(0, 3 + b, 3, 2, BLUE).e(0, 3 + b, 1, 1, YELLOW)
    s.flat()
    return s.finish(1)


def roach_sniper(f):
    """Raid Sniper: mutfak suzgecinden migfer, bahce tabancasi. 5: nisan alir."""
    s = Sheet(56, 48); k = WALK[f % 4]; b = -abs(k) if f < 4 else 0; c = "6f8a4a"; lid_color[0] = c
    feet(s, 19, f, 5, "4d6233", INK)
    s.e(0, 4 + b, 11, 13, c).cut().e(3, 9 + b, 3, 2, "4d6233").e(-5, 11 + b, 3, 2, "4d6233").e(-4, 5 + b, 2, 2, "8fa866").flat()
    s.r(-9, 7 + b, 18, 3, WOOD).cut()
    if f == 4:
        dead_eye(s, -4, -3, 2); dead_eye(s, 4, -3, 2); shout(s, 0, 3, 3, 2)
    elif f == 5:
        s.r(-7, -3, 6, 2, INK); eye(s, 5, -2, 4, 1, 0); s.r(-4, 4, 6, 1, INK)
    else:
        eye(s, -4, -3 + b, 3, 1, 0, 2); eye(s, 4, -3 + b, 3, 1, 0, 2); s.r(-3, 3 + b, 7, 1, INK).r(3, 2 + b, 1, 1, INK)
    s.flat()
    s.p([(-12, -7 + b), (12, -7 + b), (8, -15 + b), (3, -18 + b), (-3, -18 + b), (-8, -15 + b)], STEEL).r(12, -8 + b, 7, 2, STEEL).cut()
    for x, y in ((-6, -11), (-2, -13), (2, -11), (6, -11), (-3, -9), (4, -14)): s.r(x, y + b, 1, 1, SLATE)
    s.flat()
    y = 4 if f == 5 else 6
    s.r(3, y + b, 20, 4, BLUE).r(6, y + 3 + b, 4, 6, BLUE).r(14, y - 4 + b, 7, 4, "bfe6f2").r(23, y + 1 + b, 3, 2, RED).cut()
    s.l(-8, 5 + b, 6, 9 + b, c, 3).cut()
    return s.finish()


def roach_splat(f):
    """Ezilmis bocek: gozleme gibi, ustunde terlik izi."""
    s = Sheet(56, 34)
    for a in range(0, 360, 45):
        x, y = math.cos(math.radians(a)), math.sin(math.radians(a))
        s.l(x * 12, y * 6, x * 23, y * 11, RUST, 2)
    s.cut()
    s.e(0, 0, 20, 10, "b7cf4a").e(-17, 5, 5, 3, "b7cf4a").e(16, -5, 6, 3, "b7cf4a").cut()
    s.e(0, 0, 14, 7, BROWN).cut()
    swirl(s, -6, -2, 4); swirl(s, 6, -2, 4); s.r(-3, 4, 7, 1, INK).r(1, 4, 3, 4, PINK).flat()
    return s.finish(1)


# ---------------------------------------------------------------- slop dusmanlari (0-3 yurume, 4 darbe)

def captcha(f):
    """Kareler oyunda cizilir. Kaslari ve kibirli gozleri var."""
    s = Sheet(66, 66); k = WALK[f % 4]; b = -abs(k)
    feet(s, 28, f, 8, SLATE, RED, 3)
    for side in (-1, 1): s.l(side * 17, 2 + b, side * 23, 8 + b - k * side, SKIN, 5).l(side * 23, 8 + b - k * side, side * 21, 0 + b - k * side, SKIN, 5)
    s.cut()
    s.r(-18, -24 + b, 36, 46, PAPER).cut()
    s.r(-18, -24 + b, 36, 15, BLUE).flat()
    lid_color[0] = BLUE
    if f == 4: dead_eye(s, -6, -17, 3); dead_eye(s, 6, -17, 3)
    else: eye(s, -6, -17 + b, 4, 1, 1, 3); eye(s, 6, -17 + b, 4, 1, 1, 3)
    s.flat()
    return s.finish()


def clippy(f):
    """Atas: goz bebekleri oyunda fareyi izler."""
    s = Sheet(44, 58); k = WALK[f % 4]
    wire = [(6, -8), (6, 11), (2, 16), (-3, 16), (-7, 11), (-7, -13), (-3, -19), (5, -19), (10, -13), (10, 14), (5, 21), (-1, 22 + k)]
    for a, b in zip(wire, wire[1:]): s.l(*a, *b, GREY, 4)
    s.cut()
    for x in (-5, 6): s.e(x, -7, 6, 6, INK).e(x, -7, 5, 5, WHITE)
    up = 2 if f in (1, 2) else 0
    s.l(-10, -15 - up, -2, -16, INK, 2).l(3, -16, 11, -15 - up, INK, 2)
    if f == 4: shout(s, 0, 4, 4, 3)
    else: s.l(-3, 3, 0, 5, INK, 2).l(0, 5, 4, 3, INK, 2)
    s.flat()
    s.l(12, 2, 17, -3 - k, GREY, 2).e(17, -5 - k, 2, 2, GREY).cut()
    s.p([(-4, 9), (0, 11), (4, 9), (4, 14), (0, 12), (-4, 14)], RED).cut()
    return s.finish()


def popup(f):
    """Reklam penceresi: orta serit bos, yazi oyunda gelir."""
    s = Sheet(66, 58); k = WALK[f % 4]; b = -abs(k)
    feet(s, 25, f, 9, SKIN, YELLOW, 4)
    for side in (-1, 1): s.l(side * 23, 0 + b, side * 28, -8 + b + k * side * 2, SKIN, 3).e(side * 28, -10 + b + k * side * 2, 3, 3, SKIN)
    s.cut()
    s.r(-24, -18 + b, 48, 38, "ffe14a").cut()
    s.r(-24, -18 + b, 48, 8, RED).r(15, -17 + b, 7, 6, WHITE).l(16, -16 + b, 20, -12 + b, INK).l(20, -16 + b, 16, -12 + b, INK).flat()
    s.r(-22, 0 + b, 44, 10, WHITE).flat()
    if f == 4: dead_eye(s, -8, -5, 2); dead_eye(s, 4, -5, 2)
    else: eye(s, -9, -5 + b, 4, k, 0); eye(s, 3, -5 + b, 4, k, 0)
    s.r(-9, 13 + b, 18, 5, GREEN).r(-7, 15 + b, 14, 1, WHITE)
    s.flat()
    return s.finish()


def deepfake(f):
    """Orb'un ustune binen kilik. 0: gizli (ayak ucu), 1-2: gozluk+biyik dustu, kosuyor, 4: darbe."""
    s = Sheet(52, 56)
    if f == 0:
        s.r(-7, 17, 4, 2, INK).r(4, 17, 4, 2, INK).flat(); return s.finish(0)
    k = 1 if f == 1 else -1
    for side in (-1, 1): s.l(side * 6, 14, side * (8 + k * side * 2), 23 - max(0, k * side) * 4, SKIN, 3).r(side * 8 - 3, 22 - max(0, k * side) * 4, 6, 3, RED)
    for side in (-1, 1): s.l(side * 15, 3, side * 21, -4 + k * side * 3, SKIN, 3)
    s.cut()
    if f == 4: dead_eye(s, -6, -5, 3); dead_eye(s, 6, -5, 3)
    else: eye(s, -6, -5, 4, k, 0); eye(s, 6, -5, 4, k, 0)
    s.l(-12, -13, -2, -10, INK, 2).l(12, -13, 2, -10, INK, 2)
    s.e(0, 1, 3, 4, SKIN); stache(s, 0, 5, 7); shout(s, 0, 11, 5, 3); s.flat()
    return s.finish()


# ---------------------------------------------------------------- ozel dusmanlar (0-3)

def capacitor(f):
    """Asiri dolu kondansator: sac dik, kablo bacak."""
    s = Sheet(44, 54); k = WALK[f]; b = -abs(k)
    for side in (-1, 1): s.l(side * 4, 12, side * 5, 22 - max(0, k * side) * 3, STEEL, 2)
    s.cut()
    for i, x in enumerate((-7, -3, 1, 5)): s.p([(x, -12 + b), (x + 4, -12 + b), (x + 2 + (k if i % 2 else -k), -23 + b - (i % 2) * 2)], YELLOW)
    s.cut()
    s.r(-10, -13 + b, 20, 28, TEAL).cut().r(-10, -13 + b, 20, 3, STEEL).r(5, -10 + b, 4, 24, "bff0e6")
    for y in (-5, 2, 9): s.r(6, y + b, 2, 1, INK)
    s.flat()
    s.l(-10, 2 + b, -16, -3 + k * 2, STEEL, 2).l(10, 2 + b, 16, -3 - k * 2, STEEL, 2).cut()
    eye(s, -5, -4 + b, 4, k, 0); eye(s, 3, -4 + b, 4, -k, 0); grin(s, -2, 5 + b, 6, 3); s.flat()
    return s.finish()


def null_pointer(f):
    """Nereyi gosterdigini unutmus fare oku."""
    s = Sheet(50, 54); k = WALK[f]
    s.p([(-10, -20), (-10, 12), (-3, 6), (3, 18 + k), (8, 16 + k), (3, 4), (13, 4)], PURPLE).cut()
    s.p([(-8, -14), (-8, 6), (-4, 2)], "b48ae0").flat()
    s.r(-9, 14 + k, 4, 2, PURPLE).r(-13, 19 - k, 3, 2, PURPLE).cut()
    eye(s, -5, -5, 4, -1, k); eye(s, 3, -2, 3, 1, -k); s.l(-4, 4, 3, 3 + k, INK, 2).flat()
    s.text(13, -16 + k, "?", YELLOW).cut()
    return s.finish()


def firewall(f):
    """Apartman yoneticisi duvar: 'gecis yasak' tabelasi ve alevden sac."""
    s = Sheet(64, 58); k = WALK[f]
    for i in range(7):
        x = -21 + i * 7; h = 9 + (i * 5 + f * 4) % 8
        s.p([(x - 4, -8), (x + 4, -8), (x + (f + i) % 3 - 1, -8 - h)], ORANGE)
    s.cut()
    for i in range(5):
        x = -14 + i * 7; h = 4 + (i * 3 + f * 5) % 5
        s.p([(x - 2, -9), (x + 2, -9), (x, -9 - h)], YELLOW)
    s.flat()
    for side in (-1, 1): s.r(side * 13 - 3, 17 - max(0, k * side) * 2, 7, 5, INK)
    s.cut()
    s.r(-24, -9, 48, 27, "c25036").cut()
    for y in range(4):
        s.r(-24, -3 + y * 6, 48, 1, "7f2f22")
        for x in range(-20 + (y % 2) * 6, 24, 12): s.r(x, -9 + y * 6, 1, 6, "7f2f22")
    s.flat()
    lid_color[0] = "c25036"
    eye(s, -7, -2, 5, k, 1, 3); eye(s, 7, -2, 5, k, 1, 3); s.r(-13, -8, 26, 2, INK); stache(s, 0, 5, 9); s.flat()
    s.r(-14, 10, 28, 9, WHITE).cut().text(0, 11, "YASAK", RED).flat()
    return s.finish()


# ---------------------------------------------------------------- bizimkiler

SHIRTS = [BLUE, ORANGE, GREEN, PINK, YELLOW]


def intern(f, row=0):
    """Stajyer: 0-3 kosu, 4 klavyeyi kaldir, 5 indir, 6 uyku. Sirt cantasi, yaka karti, tup monitor kafa."""
    s = Sheet(56, 52); k = WALK[f % 4] if f < 4 else 0; b = -abs(k)
    s.r(-11, -2 + b, 7, 11, WOOD).cut()
    for side in (-1, 1):
        s.l(side * 3, 9, side * 3 + k * side * 3, 16 - max(0, k * side) * 2, NAVY, 3).r(side * 3 + k * side * 3 - 2, 16 - max(0, k * side) * 2, 5, 2, WHITE)
    s.cut()
    s.r(-6, -3 + b, 13, 13, SHIRTS[row]).cut()
    s.l(-3, -3 + b, 0, 3 + b, RED).l(3, -3 + b, 0, 3 + b, RED).r(-2, 3 + b, 5, 4, WHITE).r(-1, 4 + b, 2, 2, SKIN).flat()
    arm = {4: (4, -20), 5: (18, 7), 6: (12, 10)}.get(f, (14, -2 + b))
    if f == 4:
        s.l(6, 0, 8, -10, SHIRTS[row], 3).cut()
    else:
        s.l(5, 1 + b, 11, 3 + b, SHIRTS[row], 3).cut()
    head = b - (2 if f == 4 else 0) + (2 if f in (5, 6) else 0)
    s.r(-12, -19 + head, 23, 17, "d9ceb2").r(-8, -21 + head, 14, 2, "d9ceb2").cut()
    s.r(-9, -17 + head, 17, 12, "16302a").flat()
    lit = "8dff8a"
    if f == 6: s.r(-6, -11 + head, 4, 1, lit).r(2, -11 + head, 4, 1, lit).r(-1, -8 + head, 2, 2, lit)
    elif f == 4: s.l(-7, -15, -3, -12, lit).l(5, -15, 1, -12, lit).r(-4, -10, 7, 3, lit).r(-2, -9, 3, 1, "16302a")
    elif f == 5: s.l(-6, -13 + head, -3, -13 + head, lit).l(-6, -11 + head, -3, -12 + head, lit).l(2, -13 + head, 5, -13 + head, lit).l(2, -12 + head, 5, -11 + head, lit).r(-3, -9 + head, 5, 2, lit)
    else: s.r(-6, -14 + head, 3, 4, lit).r(2, -14 + head, 3, 4, lit).l(-4, -8 + head, 3, -8 + head, lit).r(3, -9 + head, 1, 1, lit)
    s.r(7, -5 + head, 2, 1, RED).flat()
    if f == 4: s.r(-4, -25, 24, 6, PAPER).cut(); y0, x0 = -25, -4
    elif f == 5: s.r(8, 6, 18, 6, PAPER).cut(); y0, x0 = 6, 8
    else: s.l(10, 6 + b, 21, -7 + b, PAPER, 6).cut(); y0 = None
    if y0 is not None:
        for x in range(2, 16, 3): s.r(x0 + x, y0 + 1, 2, 1, SLATE).r(x0 + x, y0 + 3, 2, 1, SLATE)
    else:
        for i in range(4): s.r(11 + i * 3, 3 - i * 4 + b, 2, 1, SLATE)
    s.flat()
    return s.finish()


def reply_bot(f):
    """Reply-All muduru: vantilatorle ucar, kulaklik, laptop. 0-1 ucus, 2 GONDER, 3 pisman."""
    s = Sheet(58, 60)
    w = 15 if f % 2 == 0 else 6
    s.r(-1, -26, 3, 7, SLATE).cut().e(-w / 2 - 1, -26, w / 2 + 1, 2, STEEL).e(w / 2 + 1, -26, w / 2 + 1, 2, STEEL).cut()
    s.l(-4, 14, -5, 21 + f % 2, NAVY, 3).l(4, 14, 5, 22 - f % 2, NAVY, 3).r(-9, 21 + f % 2, 6, 3, INK).r(3, 22 - f % 2, 6, 3, INK).cut()
    s.e(0, 8, 13, 9, NAVY).cut()
    s.p([(-4, 0), (4, 0), (0, 9)], WHITE).p([(-1, 1), (2, 1), (3, 9), (0, 12), (-2, 9)], RED).flat()
    s.e(0, -9, 11, 10, SKIN).cut()
    s.e(-9, -9, 3, 4, SLATE).e(10, -9, 3, 4, SLATE).l(-9, -3, -4, 0, SLATE).cut()
    s.p([(-9, -15), (-6, -20), (2, -20), (5, -18), (-3, -16)], "3a2520").cut()
    lid_color[0] = SKIN
    if f == 2:
        s.r(-7, -12, 5, 2, INK).r(2, -12, 5, 2, INK).l(-8, -15, -2, -13, INK, 2).l(7, -15, 2, -13, INK, 2); grin(s, 0, -4, 7, 3)
    elif f == 3:
        eye(s, -4, -10, 4, 0, -1); eye(s, 5, -10, 4, 0, -1); shout(s, 0, -3, 2, 2); s.r(9, -17, 2, 4, "8fd8f2")
    else:
        eye(s, -4, -10, 3, 0, 1, 2); eye(s, 5, -10, 3, 0, 1, 2); s.r(-3, -4, 7, 1, INK).r(3, -5, 1, 1, INK)
    s.flat()
    s.p([(-13, 6), (13, 6), (15, 16), (-15, 16)], GREY if f != 2 else YELLOW).cut().e(0, 11, 2, 2, WHITE).flat()
    s.e(-13, 12, 3, 3, SKIN).e(13, 12 - (4 if f == 2 else 0), 3, 3, SKIN).cut()
    return s.finish()


def guard(f):
    """Site guvenligi dayi: 0-1 nefes, 2-3 cay yudumu, 4 geril, 5 firlat, 6 bagir."""
    s = Sheet(76, 74); b = 1 if f in (1, 3) else 0
    # Plastik sandalye
    s.r(-20, -8, 4, 36, WHITE).r(-20, 11, 34, 4, WHITE).r(9, 14, 4, 14, WHITE).r(-20, 1, 26, 3, WHITE).cut()
    # Bacaklar, coraplar, tek terlik
    s.l(0, 9, 14, 10, NAVY, 7).l(14, 11, 15, 21, NAVY, 6).cut()
    s.r(12, 21, 6, 4, WHITE).cut().r(11, 25, 11, 3, WOOD).r(14, 23, 5, 2, YELLOW).cut()
    # Govde ve gobek
    s.e(-3, 1 + b, 13, 13, "8fb4e8").e(3, 5 + b, 11, 9, "8fb4e8").cut()
    s.p([(-3, -10 + b), (2, -10 + b), (3, 2 + b), (0, 5 + b), (-3, 2 + b)], NAVY).r(4, -5 + b, 6, 5, YELLOW).r(5, -3 + b, 4, 1, WOOD).e(9, 7 + b, 1, 1, NAVY).r(-13, 10, 26, 3, INK).r(2, 10, 5, 3, YELLOW).flat()
    # Kafa
    h = b + (-2 if f in (5, 6) else 0); lid_color[0] = SKIN
    s.e(-9, -18 + h, 3, 4, SKIN).e(0, -19 + h, 11, 11, SKIN).cut()
    s.e(7, -16 + h, 5, 4, "e8936a").cut()
    s.r(-11, -21 + h, 3, 6, GREY).flat()
    if f in (5, 6):
        eye(s, 0, -21 + h, 3, 1, 0); eye(s, 7, -21 + h, 3, 1, 0); s.l(-4, -27 + h, 2, -25 + h, INK, 2).l(11, -27 + h, 5, -25 + h, INK, 2); shout(s, 4, -8 + h, 5, 4)
    elif f == 4:
        s.r(-3, -21 + h, 5, 2, INK).r(5, -21 + h, 5, 2, INK).r(-4, -25 + h, 15, 2, INK)
    else:
        eye(s, 0, -21 + h, 3, 1, 1, 3); eye(s, 7, -21 + h, 3, 1, 1, 3); s.r(-4, -26 + h, 6, 2, SLATE).r(5, -26 + h, 6, 2, SLATE)
    stache(s, 4, -12 + h, 8, "4a4650"); s.flat()
    # Sapka
    s.e(0, -29 + h, 13, 6, NAVY).r(-11, -28 + h, 24, 4, INK).p([(6, -25 + h), (18, -25 + h), (15, -22 + h), (6, -23 + h)], INK).cut().e(2, -31 + h, 3, 3, YELLOW).flat()
    # Kol
    if f == 4:
        s.l(-7, -4, -17, -13, "8fb4e8", 6).l(-17, -13, -14, -23, SKIN, 5).cut().r(-19, -34, 7, 13, WOOD).r(-19, -30, 7, 4, YELLOW).cut()
    elif f == 5:
        s.l(-5, -4, 10, -9, "8fb4e8", 6).l(10, -9, 23, -13, SKIN, 5).e(24, -13, 4, 3, SKIN).cut()
    elif f == 6:
        s.l(-6, -4, 7, 0, "8fb4e8", 6).l(7, 0, 17, -6, SKIN, 5).l(17, -6, 21, -10, SKIN, 3).cut()
    else:
        up = f >= 2
        hand = (15, -8) if up else (14, 1)
        s.l(-6, -3 + b, 4, 4 + b, "8fb4e8", 6).l(4, 4 + b, *hand, SKIN, 5).cut()
        x, y = hand
        s.p([(x, y - 9), (x + 8, y - 9), (x + 6, y - 5), (x + 7, y), (x + 1, y), (x + 2, y - 5)], "c4401f").cut().r(x, y - 9, 8, 1, WHITE).r(x + 2, y - 4, 1, 3, ORANGE).flat()
        s.r(x - 1, y + 1, 10, 2, WHITE).cut()
        if not up: s.r(x + 3, y - 14 - f, 1, 3, WHITE).r(x + 5, y - 16 + f, 1, 3, WHITE).flat()
    return s.finish()


# ---------------------------------------------------------------- Boss (satir = surum; 0 sirit, 1 goz kirp, 2 darbe, 3 sersem, 4 ofke, 5 kahkaha)

def boss(f, v, rage=False):
    """rage: %50'nin altindaki ikinci form; kabuk kizarir, kiyafet dagilir."""
    s = Sheet(136, 132)
    shell = [BROWN, "5f6f9a", "9a7346", "8a4f9c", "9aa3b5"][v]
    dark = [RUST, "3f4a70", "6d4e2c", "5f3270", "5f687c"][v]
    belly = [TAN, "aab6d8", "d3ab74", "d9a0dc", "dfe6f2"][v]
    if rage:
        shell = ["b8341c", "a23a56", "5f7a2c", "b02a8a", "3d4a6e"][v]
        dark = ["6e1a12", "5c1f38", "36491a", "621450", "1f2942"][v]
        belly = ["ef9a5a", "e8a0a8", "a9c45a", "f3a0dc", "7fd8e8"][v]
    lid_color[0] = shell
    drop = {2: 2, 3: 4, 5: -2}.get(f, 0)
    # Antenler, sirt kabugu
    s.l(-9, -44 + drop, -20, -58 + drop, dark, 4).l(-20, -58 + drop, -30, -55 - drop, dark, 3).l(9, -44 + drop, 20, -58 + drop, dark, 4).l(20, -58 + drop, 31, -53 + drop, dark, 3).cut()
    s.e(0, 6, 42, 42, dark).cut()
    if v == 2:  # Truva: karton kutu
        s.r(-36, -6, 72, 48, "c99a5b").cut().r(-36, 8, 72, 2, WOOD).r(-5, -6, 10, 48, "e0bd84").text(-21, 14, "KURU", RUST).text(20, 14, "YEMIS", RUST).flat()
        s.r(-24, 26, 48, 13, WHITE).cut().text(0, 29, "FIDYE" if rage else "GUVENLI", RED if rage else GREEN).flat()
        if rage:  # kutu patladi: kapaklar disari, icinden yesil isik
            s.p([(-36, -6), (-52, -18), (-44, 4)], "c99a5b").p([(36, -6), (52, -18), (44, 4)], "c99a5b").cut()
            s.p([(-30, 6), (-22, 12), (-28, 20), (-18, 26), (-32, 24)], INK).p([(30, 2), (24, 10), (31, 16), (22, 24), (33, 22)], INK).flat()
        s.e(-24, 45, 7, 7, INK).e(24, 45, 7, 7, INK).cut().e(-24, 45, 3, 3, GREY).e(24, 45, 3, 3, GREY).flat()
    else:
        s.e(0, 14, 35, 33, belly).cut()
        for i, y in enumerate((24, 32, 40)): s.l(-26 + i * 5, y, 26 - i * 5, y, shell, 2)
        s.flat()
    if v == 0:  # Davetsiz misafir: atlet, kalpli baksor
        s.p([(-20, -12), (20, -12), (30, 14), (30, 28), (-30, 28), (-30, 14)], PAPER).cut()
        s.e(8, 12, 4, 3, ORANGE).e(-12, 20, 3, 2, RED).e(0, 24, 2, 2, INK)
        for x, y in ((-6, -6), (-2, -3), (3, -7), (6, -4), (-9, -2)): s.r(x, y, 1, 3, SLATE)
        s.flat()
        if rage:  # atlet yirtildi
            s.p([(-20, -12), (-8, -12), (-15, 4), (-6, 14), (-16, 28), (-30, 28), (-30, 14)], shell).cut()
            s.p([(20, -12), (13, -12), (18, 6), (11, 16), (17, 28), (30, 28), (30, 14)], shell).cut()
        s.p([(-31, 28), (31, 28), (26, 42), (4, 47), (-4, 47), (-26, 42)], WHITE).cut()
        for x, y in ((-20, 33), (-8, 38), (6, 33), (17, 38)): s.r(x - 3, y, 3, 1, RED).r(x + 1, y, 3, 1, RED).r(x - 3, y + 1, 7, 2, RED).r(x - 2, y + 3, 5, 1, RED).r(x - 1, y + 4, 3, 1, RED).r(x, y + 5, 1, 1, RED)
        s.flat()
    elif v == 1:  # CEO
        s.p([(-22, -12), (22, -12), (36, 18), (30, 42), (-30, 42), (-36, 18)], "2f3550").cut()
        s.p([(-12, -12), (12, -12), (0, 24)], WHITE).flat()
        if not rage: s.p([(-4, -10), (4, -10), (6, 14), (0, 22), (-6, 14)], RED).flat()
        s.r(14, 8, 14, 9, WHITE).cut().text(21, 9, "CEO", BLUE).flat()
        s.e(0, 32, 2, 2, YELLOW).flat()
    elif v == 3:  # IV. Hamam: pestemal
        s.p([(-36, 14), (36, 14), (30, 46), (-30, 46)], RED).cut()
        for i in range(-34, 34, 8): s.r(i, 16, 2, 29, PAPER)
        for y in (20, 28, 36): s.r(-33, y, 66, 2, PAPER)
        s.flat()
        s.r(-35, 12, 70, 4, YELLOW).cut()
        for x, y in ((-8, 0), (0, 3), (8, 0)): s.r(x, y, 1, 4, dark)
        s.flat()
    elif v == 4:  # AGI
        s.r(-20, 6, 40, 26, "26304a").cut()
        for i in range(6): s.r(-16 + i * 6, 26 - (i * 7 + f * 5) % 15, 4, 3 + (i * 7 + f * 5) % 15, GREEN if f != 4 else RED)
        s.flat()
        s.r(14, 30, 26, 11, YELLOW).cut().text(27, 32, "SON" if rage else "BETA", RED if rage else INK).flat()
    # Kafa
    y = -24 + drop
    s.e(0, y, 30, 23, shell).cut()
    s.e(-13, y - 13, 10, 4, belly).flat()
    if v == 4:
        s.p([(2, y - 22), (22, y - 15), (29, y), (24, y + 13), (8, y + 21), (4, y + 2)], STEEL).cut()
        for a, b in (((8, y - 14), (14, y - 10)), ((20, y + 10), (12, y + 14))): s.l(*a, *b, SLATE)
        s.flat()
    ex, ey = 11, y - 5
    if rage:  # alin damarlari
        for side in (-1, 1): s.l(side * 24, y - 12, side * 17, y - 8, RED, 2).l(side * 17, y - 8, side * 20, y - 2, RED, 2)
        s.flat()
    if f == 3:
        swirl(s, -ex, ey, 8); swirl(s, ex, ey, 8); shout(s, 0, y + 12, 9, 5); s.r(2, y + 13, 6, 11, PINK).r(4, y + 13, 1, 9, RED)
    elif f == 2:
        s.l(-ex - 7, ey - 5, -ex + 4, ey, INK, 3).l(-ex - 7, ey + 5, -ex + 4, ey, INK, 3).l(ex + 6, ey - 5, ex - 5, ey, INK, 3).l(ex + 6, ey + 5, ex - 5, ey, INK, 3); shout(s, 0, y + 12, 12, 6)
    elif f == 5:
        for side in (-1, 1): s.l(side * ex - 6, ey + 3, side * ex, ey - 4, INK, 3).l(side * ex, ey - 4, side * ex + 6, ey + 3, INK, 3)
        s.p([(-19, y + 4), (19, y + 4), (13, y + 18), (0, y + 21), (-13, y + 18)], INK).r(-15, y + 5, 30, 4, WHITE).e(0, y + 17, 8, 3, RED)
    else:
        white = YELLOW if f == 4 or rage else WHITE
        eye(s, -ex, ey, 9, 2, 1 if f != 4 else 0, 5 if f == 0 else (15 if f == 1 else 0), white); eye(s, ex, ey, 7 if f == 4 else 9, 2, 1 if f != 4 else 0, 5 if f == 0 else (15 if f == 1 else 0), RED if v == 4 else white)
        if f == 4: s.p([(-17, y + 5), (17, y + 5), (12, y + 17), (-12, y + 17)], INK).r(-13, y + 6, 26, 3, WHITE).r(-10, y + 14, 20, 3, WHITE).r(-8, y + 10, 16, 3, RED)
        else: grin(s, 1, y + 12, 18, 7, 2)
    if f != 3:
        k = 4 if f == 4 or rage else 0
        s.p([(-21, ey - 11 - k), (0, ey - 8 + k), (21, ey - 11 - k), (21, ey - 7 - k), (0, ey - 3 + k), (-21, ey - 7 - k)], INK)
    s.flat()
    # Baslik
    t = y - 18
    if rage and v == 0:  # tac tutustu
        s.p([(-19, t - 2), (-22, t - 18), (-13, t - 10), (-8, t - 24), (0, t - 12), (7, t - 25), (13, t - 10), (22, t - 18), (18, t - 2)], ORANGE).cut()
        s.p([(-11, t - 3), (-9, t - 13), (-3, t - 7), (3, t - 15), (9, t - 7), (12, t - 3)], YELLOW).flat()
    if v == 0:  # sac tac + parti sapkasi
        s.p([(-17, t), (-19, t - 13), (-10, t - 6), (-1, t - 16), (8, t - 6), (17, t - 13), (16, t)], YELLOW).cut().r(-9, t - 4, 3, 3, RED).r(-1, t - 5, 3, 3, BLUE).r(7, t - 4, 3, 3, RED).flat()
        s.r(20, 0, 15, 12, WHITE).cut().text(28, 2, "?!", RED).flat()
    elif v == 1:
        s.p([(-22, t + 6), (-18, t - 6), (4, t - 9), (22, t - 3), (24, t + 5), (6, t - 1)], INK).cut().l(-14, t - 3, 8, t - 6, SLATE).flat()
        if rage:  # kravat kafada
            s.r(-27, y - 17, 54, 6, RED).p([(25, y - 17), (40, y - 10), (46, y + 8), (38, y + 14), (33, y - 2)], RED).cut()
        elif f not in (2, 3): s.r(-22, ey - 5, 20, 11, INK).r(2, ey - 5, 20, 11, INK).r(-2, ey - 3, 4, 2, INK).l(-18, ey - 3, -13, ey + 2, GREY).l(6, ey - 3, 11, ey + 2, GREY).flat()
        s.r(-47, 20, 18, 14, WOOD).r(-42, 17, 8, 3, WOOD).cut().text(-38, 23, "KPI", YELLOW).flat()
    elif v == 2:
        s.p([(-13, t + 2), (-16, t - 12), (-7, t - 5)], "c99a5b").p([(13, t + 2), (16, t - 12), (7, t - 5)], "c99a5b").e(0, t + 1, 14, 6, "c99a5b").cut()
        for i in range(-10, 11, 5): s.l(i, t - 4, i + 2, t - 12, RUST, 3)
        s.cut()
    elif v == 3:  # hamam tasi ve tac
        s.p([(-17, t + 2), (17, t + 2), (12, t - 10), (-12, t - 10)], STEEL).r(-20, t + 1, 40, 3, STEEL).cut().e(0, t - 4, 3, 3, SLATE).flat()
        s.p([(-9, t - 10), (-11, t - 18), (-5, t - 14), (0, t - 21), (5, t - 14), (11, t - 18), (9, t - 10)], YELLOW).cut()
        s.r(38, -20, 4, 56, WOOD).cut().e(40, -24, 7, 7, PURPLE).cut().e(38, -26, 2, 2, WHITE).flat()
        stache(s, 0, y + 5, 14, INK); s.flat()
        if rage:  # kopuk tasti
            for x, h, r in ((-32, 10, 8), (-24, 2, 6), (32, 12, 8), (25, 3, 6), (-38, 20, 6), (37, 22, 6), (-16, 44, 8), (0, 47, 9), (17, 44, 8)): s.e(x, h, r, r, WHITE)
            s.cut()
    else:
        s.r(-3, t - 8, 5, 10, STEEL).cut().e(0, t - 10, 5, 5, RED if f == 4 else GREEN).cut()
    return s.finish()


def wing(f):
    s = Sheet(72, 60)
    s.p([(-32, 6), (-14, -20), (14, -26), (32, -14), (28, 4), (8, 14), (-20, 14)], "f6d98a").cut()
    s.l(-30, 5, 26, -12, TAN, 2).l(-16, 1, 10, -20, TAN).l(-10, 2, 14, 8, TAN).flat()
    return s.finish()


def slipper(f):
    s = Sheet(20, 32)
    s.e(0, -6, 6, 7, WOOD).e(0, 6, 5, 7, WOOD).r(-5, -6, 10, 12, WOOD).cut().p([(-6, -7), (6, -7), (6, 0), (-6, 0)], YELLOW).cut().e(0, 8, 2, 2, RUST).flat()
    return s.finish(1)


def ghost(f):
    """Ezilen bocegin ruhu."""
    s = Sheet(24, 30)
    s.e(0, -11, 6, 2, YELLOW).cut()
    s.e(0, 0, 7, 8, WHITE).r(-7, 0, 14, 7, WHITE).p([(-7, 6), (-7, 11), (-3, 7), (0, 11), (3, 7), (6, 11), (6, 6)], WHITE).cut()
    s.r(-4, -2, 2, 3, INK).r(2, -2, 2, 3, INK).r(-1, 3, 3, 2, INK).flat()
    return s.finish(0)


def boss_rage(f, v):
    return boss(f, v, True)


# ---------------------------------------------------------------- Boss esyalari ve gardiyanlar

def boss_item(f, v):
    """Boss'un firlattigi esya: terlik, evrak cantasi, kargo kutusu, hamam tasi, ekran karti."""
    s = Sheet(44, 44)
    if v == 0:
        s.e(0, -7, 8, 9, BLUE).e(0, 8, 7, 8, BLUE).r(-6, -7, 13, 15, BLUE).cut()
        s.p([(-9, -8), (9, -8), (8, 1), (-8, 1)], YELLOW).cut().e(0, 10, 3, 3, NAVY).flat()
    elif v == 1:
        s.r(-5, -14, 10, 6, INK).r(-3, -12, 6, 4, "d9b38a").cut()
        s.r(-16, -10, 32, 22, WOOD).cut().r(-16, 0, 32, 2, "5a3520").r(-3, -2, 6, 6, YELLOW).r(-13, -7, 4, 2, YELLOW).r(9, -7, 4, 2, YELLOW).flat()
        s.r(4, -15, 9, 6, WHITE).cut()
    elif v == 2:
        s.r(-14, -14, 28, 28, "c99a5b").cut().r(-14, -3, 28, 5, "e0bd84").r(-3, -14, 5, 28, "e0bd84").flat()
        s.r(-12, 4, 11, 8, WHITE).cut(); dead_eye(s, 7, -8, 3); s.r(4, 7, 8, 2, RED).flat()
    elif v == 3:
        s.e(0, 0, 16, 16, STEEL).cut().e(0, 0, 11, 11, GREY).cut().e(0, 0, 5, 5, YELLOW).cut()
        for a in range(0, 360, 45): s.r(13 * math.cos(math.radians(a)) - 1, 13 * math.sin(math.radians(a)) - 1, 2, 2, SLATE)
        s.flat()
    else:
        s.r(-17, -10, 34, 20, "2a3348").r(-19, -12, 3, 24, STEEL).cut()
        for x in (-7, 8):
            s.e(x, 0, 7, 7, INK).e(x, 0, 6, 6, SLATE)
            s.l(x - 5, 0, x + 4, 0, "5dfaff", 2).l(x, -5, x, 4, "5dfaff", 2).e(x, 0, 2, 2, INK)
        s.r(-10, 10, 16, 3, YELLOW).flat()
    return s.finish()


def boss_prop(f, v):
    """Yuvarlanan ve kovalayan seyler: cop poseti, virus, kopuk."""
    s = Sheet(48, 48)
    if v == 0:
        s.p([(-5, -10), (-9, -19), (0, -14), (8, -19), (5, -10)], "2f3440").cut().e(0, 3, 15, 14, "2f3440").cut()
        s.l(-7, -5, -10, 3, SLATE, 2).r(3, 5, 8, 5, YELLOW).e(-4, 10, 3, 2, LEAF).l(-9, -10, 8, -10, RED, 2).flat()
    elif v == 1:
        for a in range(0, 360, 45):
            x, y = math.cos(math.radians(a)), math.sin(math.radians(a))
            s.l(x * 9, y * 9, x * 16, y * 16, LEAF, 3).e(x * 17, y * 17, 2.5, 2.5, RED)
        s.cut().e(0, 0, 12, 12, GREEN).cut()
        eye(s, -4, -2, 4, 1, 1); eye(s, 5, -2, 3, 0, 1); grin(s, 0, 6, 6, 3); s.flat()
    else:
        for x, y, r in ((-9, 4, 9), (8, 5, 9), (0, -5, 10), (-3, 9, 8), (11, -5, 6), (-12, -6, 6)): s.e(x, y, r, r, "dff3fb")
        s.cut().e(-3, -8, 3, 2, WHITE).e(8, 2, 2, 2, WHITE).e(-10, 2, 2, 2, "9fd4ec").e(3, 8, 3, 3, "9fd4ec").flat()
    return s.finish()


def guardian(f, v):
    """Satir = surum x 2 + sira. 0-1 nefes, 2 hareketten once, 3 darbe."""
    s = Sheet(84, 88); b = f % 2; up = 7 if f == 2 else 0
    shell = [BROWN, "b5653a", "6f7ea8", "4f5a80", "5f8a4a", "a9803f", "a85a9c", "c78ab8", "59647c", "c9ccd6"][v]
    dark = [RUST, "7a3f22", "454f73", "2f3754", "36542a", "6d4e2c", "6a3464", "865479", "343c50", "80869a"][v]
    lid_color[0] = shell
    # Kollar esyanin arkasinda ya da onunde degil, govdeyle birlikte cizilir.
    if v == 8:  # Robot supurge: yassi disk
        s.e(0, 14, 30, 17, dark).cut().e(0, 8, 30, 16, shell).cut().e(0, 5, 21, 10, "7d8aa8").cut()
        s.r(-26, 10, 52, 4, "5dfaff" if f != 2 else RED).flat()
        for side in (-1, 1): s.l(side * 24, 22, side * (33 + b * 3), 27 - b * 3, YELLOW, 2)
        s.cut()
        s.l(-5, -6, -11, -18, dark, 3).l(5, -6, 11, -18, dark, 3).cut()
        hy, gap = 3, 8
    elif v == 9:  # Tost makinesi
        s.r(-12, -27 - up, 10, 18, "d99a4c").r(3, -29 - up + b, 10, 18, "d99a4c").cut()
        s.r(-24, -12, 48, 36, shell).cut().r(-20, -12, 40, 3, INK).r(20, -4 + up, 8, 5, RED).flat()
        s.r(-18, 14, 36, 6, dark).r(-15, 16, 5, 2, ORANGE).r(-7, 16, 5, 2, ORANGE).r(1, 16, 5, 2, YELLOW).flat()
        for side in (-1, 1): s.r(side * 14 - 4, 24, 9, 5, INK)
        s.cut()
        hy, gap = -1, 8
    else:
        feelers(s, 0, -26 + b, b, dark, 11, 9).cut()
        for side in (-1, 1): s.l(side * 7, 20, side * 8, 30, dark, 5).r(side * 8 - 4, 29, 9, 4, [BLUE, PINK, INK, INK, WHITE, WOOD, WOOD, YELLOW][v])
        s.cut()
        s.e(0, 8 + b, 17, 18, shell).cut()
        hy, gap = -12 + b, 6
        cloth = [NAVY, PINK, RED, "20263a", INK, WHITE, None, None][v]
        if cloth:
            s.p([(-13, -2 + b), (13, -2 + b), (17, 16 + b), (12, 23 + b), (-12, 23 + b), (-17, 16 + b)], cloth).cut()
        if v == 0: s.r(-3, 0 + b, 2, 20, YELLOW).r(4, 4 + b, 8, 5, WHITE).flat()
        elif v == 1:
            for x, y in ((-9, 4), (0, 9), (8, 3), (-4, 16), (9, 15)): s.e(x, y + b, 2, 2, WHITE).r(x, y + b, 1, 1, YELLOW)
            s.flat()
        elif v == 2: s.r(-9, 3 + b, 18, 9, WHITE).text(0, 4 + b, "IK", RED).flat()
        elif v == 3: s.p([(-6, -2 + b), (6, -2 + b), (0, 14 + b)], WHITE).p([(-2, 0 + b), (2, 0 + b), (0, 12 + b)], PURPLE).flat()
        elif v == 4: s.text(0, 4 + b, "1337", "7dff5a").r(-11, 13 + b, 22, 2, "7dff5a").flat()
        elif v == 5:  # toolbar yigini
            for i, c in enumerate((BLUE, GREEN, RED, YELLOW)): s.r(-13, 0 + i * 6 + b, 26, 4, c).r(-11, 1 + i * 6 + b, 12, 2, WHITE)
            s.flat()
        elif v in (6, 7):  # pestemal
            s.p([(-17, 10 + b), (17, 10 + b), (15, 26 + b), (-15, 26 + b)], RED if v == 6 else TEAL).cut()
            for x in range(-13, 14, 6): s.r(x, 12 + b, 2, 12, PAPER)
            s.flat()
        s.e(0, hy - 2, 16, 13, shell).cut()
    # Yuz
    if f == 3:
        dead_eye(s, -gap, hy - 3, 4); dead_eye(s, gap, hy - 3, 4); shout(s, 0, hy + 6, 5, 4)
    else:
        angry = f == 2
        eye(s, -gap, hy - 3, 5, 1, 1, 0 if angry else 3, YELLOW if angry else WHITE); eye(s, gap, hy - 3, 5, 1, 1, 0 if angry else 3, YELLOW if angry else WHITE)
        s.l(-gap - 6, hy - 11, -gap + 4, hy - 7, INK, 3).l(gap + 5, hy - 11, gap - 4, hy - 7, INK, 3)
        if angry: shout(s, 0, hy + 6, 7, 4)
        else: grin(s, 0, hy + 6, 8, 4)
    s.flat()
    # Aksesuar ve esya
    if v == 0:  # kasket, paspas
        s.r(-14, hy - 17, 28, 7, NAVY).r(-17, hy - 11, 34, 3, INK).cut()
        s.l(24, 28 - up, 24, -24 - up, WOOD, 3).cut()
        for i in range(5): s.l(18 + i * 3, 26 - up, 16 + i * 4, 34 - up, STEEL, 3)
        s.cut()
    elif v == 1:  # bigudi, elde terlik
        for x in (-11, -1, 9): s.r(x - 3, hy - 19, 8, 7, GREEN).cut()
        s.e(24, -4 - up * 2, 5, 6, BLUE).e(24, 5 - up * 2, 4, 5, BLUE).r(20, -4 - up * 2, 9, 9, BLUE).cut().r(19, -6 - up * 2, 11, 5, YELLOW).cut()
    elif v == 2:  # topuz, dev kase
        s.e(0, hy - 18, 8, 7, "3a2520").cut()
        s.r(18, 4 - up * 2, 16, 7, RED).r(24, -8 - up * 2, 5, 12, WOOD).cut().text(26, 5 - up * 2, "RET", WHITE).flat()
    elif v == 3:  # peruk, dosya
        for x, y in ((-14, -10), (-16, -3), (-15, 4), (14, -10), (16, -3), (15, 4), (-7, -15), (0, -16), (7, -15)): s.e(x, hy + y, 4, 4, "ece6d6")
        s.cut()
        s.r(19, -6 - up, 15, 19, WHITE).cut()
        for y in (-3, 0, 3, 6): s.r(21, y - up, 11, 1, SLATE)
        s.r(27, 9 - up, 5, 2, RED).flat()
    elif v == 4:  # kapuson, klavyeli synth
        s.p([(-19, hy + 6), (-17, hy - 13), (0, hy - 20), (17, hy - 13), (19, hy + 6), (13, hy - 8), (0, hy - 13), (-13, hy - 8)], INK).cut()
        s.r(-24, 17 - up, 48, 9, "2a3348").cut()
        for x in range(-22, 22, 4): s.r(x, 19 - up, 3, 6, WHITE)
        s.flat()
    elif v == 5:  # kafada arama cubugu
        s.r(-24, hy - 23, 48, 10, WHITE).cut().e(-18, hy - 18, 3, 3, SLATE).e(-18, hy - 18, 1.5, 1.5, WHITE).text(4, hy - 22, "ARA...", GREY).flat()
    elif v == 6:  # biyik, kese
        stache(s, 0, hy + 2, 9, INK); s.flat()
        s.r(20, -2 - up * 2, 11, 14, ORANGE).cut().r(20, 9 - up * 2, 11, 2, RED).flat()
    elif v == 7:  # kopuk sac
        for x, y, r in ((-10, -13, 7), (0, -18, 9), (10, -13, 7), (-16, -6, 5), (16, -6, 5)): s.e(x, hy + y, r, r, WHITE)
        s.cut()
        s.e(24, 8 - up, 8, 7, "bfe6f2").cut().e(22, 5 - up, 2, 2, WHITE).flat()
    return s.finish()


def boss_icon(f, v):
    """Boss barinda yuruyen kafa."""
    s = Sheet(40, 40); shell = [BROWN, "5f6f9a", "9a7346", "8a4f9c", "9aa3b5"][v]; lid_color[0] = shell
    feelers(s, 0, -8, 0, shell, 8, 7).cut()
    s.e(0, 2, 13, 11, shell).cut()
    if v == 1: s.r(-10, -4, 9, 6, INK).r(2, -4, 9, 6, INK).r(-2, -3, 4, 1, INK)
    else: eye(s, -5, -1, 4, 1, 1, 2); eye(s, 6, -1, 4, 1, 1, 2, RED if v == 4 else WHITE); s.r(-10, -7, 21, 2, INK)
    grin(s, 0, 8, 7, 3); s.flat()
    s.p([(-7, -8), (-8, -15), (-3, -11), (0, -16), (3, -11), (8, -15), (7, -8)], YELLOW).cut()
    return s.finish()


def heart(f):
    s = Sheet(34, 34); k = f
    s.e(-5, -3, 6 + k, 6 + k, RED).e(5, -3, 6 + k, 6 + k, RED).p([(-11 - k, -1), (11 + k, -1), (0, 12 + k)], RED).cut()
    s.r(-3, -3, 2, 3, INK).r(3, -3, 2, 3, INK).l(-3, 3, 3, 3 + f, INK, 1).r(-8, -6, 3, 2, WHITE).flat()
    return s.finish()


# ---------------------------------------------------------------- orblar (0 sakin, 1 goz kirpma, 2 endiseli, 3 darbe)

def orb_face(s, x, y, f, gap=6, r=3, mouth="grin", w=5):
    if f == 3:
        dead_eye(s, x - gap, y, r - 1); dead_eye(s, x + gap, y, r - 1); shout(s, x, y + r + 5, w * .7, 4)
    elif f == 1:
        for side in (-1, 1): s.r(x + side * gap - r, y, r * 2, 2, INK)
    elif f == 2:
        eye(s, x - gap, y, r + 1, 0, 1); eye(s, x + gap, y, r + 1, 0, 1)
        s.l(x - gap - r, y - r - 2, x - gap + r - 1, y - r - 4, INK, 2).l(x + gap + r - 1, y - r - 2, x + gap - r, y - r - 4, INK, 2)
    else:
        eye(s, x - gap, y, r, 1, 0, r); eye(s, x + gap, y, r, 1, 0, r)
    if f == 2:
        for i in range(-w + 1, w - 1, 2): s.r(x + i, y + r + 4 + (i // 2 % 2), 2, 2, INK)
    elif f != 3:
        if mouth == "grin": grin(s, x, y + r + 5, w, 3)
        elif mouth == "smirk": s.l(x - w + 1, y + r + 4, x + w - 2, y + r + 4, INK, 2).r(x + w - 2, y + r + 2, 2, 2, INK)
        else: s.l(x - w + 1, y + r + 5, x + w - 2, y + r + 5, INK, 2)
    return s


def orb_disket(f):
    s = Sheet(54, 54); c = "5f86cf"; lid_color[0] = PAPER
    s.p([(-21, -21), (15, -21), (21, -15), (21, 21), (-21, 21)], c).cut()
    s.r(-11, -21, 23, 12, STEEL).cut().r(4, -19, 5, 8, INK).flat()
    s.r(-16, -4, 33, 25, PAPER).cut().r(-16, -4, 33, 4, RED).flat()
    orb_face(s, 0, 6, f, 7, 4, "smirk", 6); return s.flat().finish()


def orb_usb(f):
    s = Sheet(54, 54); c = "7280a6"; lid_color[0] = c
    s.r(-8, -23, 16, 12, STEEL).cut().r(-5, -19, 4, 4, INK).r(2, -19, 4, 4, INK).flat()
    s.r(-13, -12, 26, 34, c).cut()
    s.r(-13, 13, 26, 6, YELLOW).cut()
    for x in (-10, -2, 6): s.l(x, 18, x + 4, 14, INK, 2)
    s.flat(); s.r(9, -10, 2, 2, "6dff8a" if f != 1 else GREEN).flat()
    s.l(-14, 0, -20, 6 if f != 3 else -7, c, 3).l(13, 0, 19, -6, c, 3).cut()
    orb_face(s, 0, -3, f, 5, 3, "grin", 5); return s.flat().finish()


def orb_cay(f):
    s = Sheet(54, 54); c = "c8431f"; lid_color[0] = c
    s.e(0, 19, 22, 5, WHITE).cut().e(0, 18, 14, 2, RED).flat()
    s.p([(-15, -16), (15, -16), (11, -3), (14, 9), (9, 18), (-9, 18), (-14, 9), (-11, -3)], "e9f4f7").cut()
    s.p([(-12, -10), (12, -10), (9, -3), (12, 9), (8, 16), (-8, 16), (-12, 9), (-9, -3)], c).flat()
    s.r(-12, -10, 24, 2, "f08a3c").r(-11, -14, 2, 5, WHITE).r(9, 5, 2, 6, "f08a3c").flat()
    k = f % 2 * 2
    s.l(-6, -19, -4 - k, -23, STEEL, 2).l(4, -19, 6 - k, -23, STEEL, 2).flat()
    orb_face(s, 0, -1, f, 5, 3, "smirk", 5); return s.flat().finish()


def orb_cd(f):
    s = Sheet(54, 54); lid_color[0] = "dfe6f2"
    s.e(0, 0, 22, 22, "dfe6f2").cut()
    for a, col in ((-.55, "f6a8c8"), (-.2, "f8e08a"), (.15, "a8ecc0"), (.5, "9fc6f8")):
        for base in (a, a + math.pi):
            s.p([(8 * math.cos(base), 8 * math.sin(base)), (20 * math.cos(base), 20 * math.sin(base)), (20 * math.cos(base + .34), 20 * math.sin(base + .34)), (8 * math.cos(base + .34), 8 * math.sin(base + .34))], col)
    s.flat()
    s.l(-15, 12, -5, 17, WHITE, 5).cut().r(-12, 13, 2, 2, TEAL).r(-8, 15, 2, 2, TEAL).flat()
    r = 7 if f == 3 else 5
    s.e(0, 6, r + 1, r + 1, INK).e(0, 6, r - 1, r - 1, "2a2230").r(-3, 6 - r + 1, 6, 2, WHITE).e(0, 6 + r * .5, 3, 2, RED).flat()
    if f == 3: dead_eye(s, -7, -7, 3); dead_eye(s, 7, -7, 3)
    elif f == 1: s.r(-11, -6, 8, 2, INK).r(3, -6, 8, 2, INK)
    else: eye(s, -7, -7, 5, 0, 1 if f == 2 else 0); eye(s, 7, -7, 5 if f == 2 else 4, 0, 1 if f == 2 else 0)
    return s.flat().finish()


def orb_tost(f):
    s = Sheet(54, 54); crust, c = "b8702f", "f2cf8e"; lid_color[0] = c
    s.e(-9, -11, 13, 11, crust).e(9, -11, 13, 11, crust).r(-19, -11, 38, 32, crust).cut()
    s.e(-8, -10, 10, 8, c).e(8, -10, 10, 8, c).r(-15, -10, 30, 28, c).flat()
    for i in range(3): s.l(-13 + i * 9, 17, -7 + i * 9, 11, "d99a4c", 2)
    s.p([(10, -21), (16, -17), (21, 0), (15, -4), (11, -10)], YELLOW).cut()
    s.r(-19, 8, 12, 11, WHITE).cut().r(-17, 10, 8, 6, STEEL).text(-13, 9, "A", INK).flat()
    orb_face(s, 0, -7, f, 6, 4, "grin", 6); return s.flat().finish()


def orb_kumanda(f):
    s = Sheet(54, 54); c = "3f918b"; lid_color[0] = c
    s.r(-12, -22, 24, 44, c).cut().r(5, -20, 4, 3, RED).flat()
    for y in (5, 10, 15):
        for i, x in enumerate((-8, -2, 4)): s.r(x, y, 4, 3, [YELLOW, STEEL, RED][(i + y) % 3] if y == 5 else STEEL)
    s.flat()
    s.p([(-17, -4), (-12, -7), (-12, 1)], "cfeaf5").p([(17, 14), (12, 10), (12, 19)], "cfeaf5").cut()
    for y in (-14, 3, 19): s.l(-12, y, 11, y - 5, "aac4d6")
    s.r(-10, -19, 2, 14, "dff3fb").flat()
    orb_face(s, 0, -11, f, 5, 3, "flat", 5); return s.flat().finish()


def orb_mp3(f):
    s = Sheet(54, 54); c = "54c46a"; lid_color[0] = "d8f5c4"; k = [0, 0, 2, -5][f]
    s.l(-11, -14, -20, -18 + k, WHITE, 2).l(-20, -18 + k, -21, -8 + k, WHITE, 2).l(11, -14, 20, -18 + k, WHITE, 2).l(20, -18 + k, 21, -8 + k, WHITE, 2).cut()
    s.e(-20, -7 + k, 3, 4, WHITE).e(20, -7 + k, 3, 4, WHITE).cut()
    s.r(-14, -22, 28, 44, c).cut()
    s.r(-11, -18, 22, 21, INK).r(-10, -17, 20, 19, "d8f5c4").flat()
    s.e(0, 12, 8, 8, WHITE).cut().e(0, 12, 3, 3, c).r(-6, 11, 2, 2, SLATE).r(5, 11, 2, 2, SLATE).flat()
    orb_face(s, 0, -11, f, 5, 3, "grin", 6); return s.flat().finish()


def orb_kaset(f):
    s = Sheet(54, 54); c = "ef8432"; lid_color[0] = WHITE
    s.l(-14, 20, 16, -21, YELLOW, 4).cut().l(15, -20, 17, -23, PINK, 4).flat()
    s.r(-23, -14, 46, 30, c).cut()
    s.r(-19, -11, 38, 20, PAPER).cut().r(-19, -11, 38, 3, RED).flat()
    s.p([(-12, 16), (-9, 10), (9, 10), (12, 16)], "c4621f").cut()
    for side in (-1, 1):
        x = side * 9
        if f == 3: s.e(x, -1, 6, 6, INK); s.e(x, -1, 5, 5, WHITE); dead_eye(s, x, -1, 3)
        elif f == 1: s.e(x, -1, 6, 6, INK).e(x, -1, 5, 5, WHITE).r(x - 5, -2, 10, 2, INK)
        else: eye(s, x, -1, 5, -1 if f == 0 else 0, 0 if f == 0 else 2)
    if f == 3: shout(s, 0, 5, 3, 3)
    elif f == 2: s.l(-3, 6, 3, 5, INK, 2)
    else: s.l(-4, 4, 3, 6, INK, 2)
    s.l(-20, 14, -23, 20, "5a3524", 2).l(-23, 20, -17, 22, "5a3524", 2).flat()
    return s.finish()


def orb_fare(f):
    s = Sheet(54, 54); c = "e6dcc2"; lid_color[0] = c
    s.l(0, -16, 5, -21, SLATE, 2).l(5, -21, 14, -20, SLATE, 2).l(14, -20, 18, -24, SLATE, 2).cut()
    s.e(0, 3, 17, 20, c).cut()
    s.l(0, -16, 0, -6, INK).l(-16, -4, 15, -4, INK).r(-2, -14, 4, 7, SLATE).flat()
    s.e(-13, -13, 6, 6, c).e(13, -13, 6, 6, c).cut().e(-13, -13, 3, 3, PINK).e(13, -13, 3, 3, PINK).flat()
    s.e(16, 16, 6, 6, GREY).cut()
    orb_face(s, 0, 4, f, 6, 4, "smirk", 5)
    s.l(-8, 12, -16, 10, INK).l(-8, 14, -16, 15, INK); return s.flat().finish()


def orb_ram(f):
    s = Sheet(54, 54); c = "2f9d57"; lid_color[0] = c
    s.p([(-23, -12), (23, -12), (23, 12), (3, 12), (3, 9), (-2, 9), (-2, 12), (-23, 12)], c).cut()
    for x in range(-21, 21, 4):
        if not -5 < x < 3: s.r(x, 8, 3, 5, YELLOW)
    for x in (-21, 14): s.r(x, -8, 7, 12, "22242e").r(x + 1, -7, 2, 1, GREY)
    s.flat()
    s.p([(-15, -12), (-9, -21), (0, -17), (9, -21), (15, -12)], "2a2230").cut().e(0, -15, 2, 2, WHITE).r(-1, -13, 3, 2, WHITE).flat()
    s.l(-4, 13, -7, 21, c, 3).l(4, 13, 7, 21, c, 3).cut()
    orb_face(s, 0, -4, f, 6, 4, "grin", 6)
    if f != 3: s.e(-6, -4, 5, 5, INK).l(-14, -11, 14, -8, INK)
    return s.flat().finish()


def orb_modem(f):
    s = Sheet(54, 54); c = "4b5bb0"; lid_color[0] = c; k = [0, 0, -4, 5][f]
    for side in (-1, 1): s.l(side * 14, -4, side * (17 + k), -21, "2b3060", 4)
    s.cut()
    s.p([(-20, -6), (20, -6), (23, 14), (-23, 14)], c).cut()
    s.r(-18, 14, 7, 4, INK).r(11, 14, 7, 4, INK).flat()
    for i, x in enumerate((-19, -15, 13, 17)): s.r(x, 9, 3, 3, ["6dff8a", YELLOW, "ff6a5c", "6dff8a"][(i + f) % 4])
    s.flat()
    if f != 3:
        for r in (4, 8): s.l(-r, -13 - r * .3, 0, -14 - r, "8fe3ff", 2).l(0, -14 - r, r, -13 - r * .3, "8fe3ff", 2)
        s.flat()
    orb_face(s, 0, 0, f, 7, 4, "smirk", 6); return s.flat().finish()


def orb_tup(f):
    s = Sheet(54, 54); c = "9a6238"; lid_color[0] = "cfd8e3"
    s.l(-2, -14, -11, -23, STEEL, 2).l(2, -14, 9, -22, STEEL, 2).cut()
    s.r(-23, -14, 46, 32, c).cut().r(-16, 18, 6, 4, "5b3820").r(10, 18, 6, 4, "5b3820").cut()
    s.r(-20, -11, 31, 26, INK).r(-19, -10, 29, 24, "cfd8e3").flat()
    for i in range(34):
        s.r(-19 + (i * 37 + f * 11) % 27, -10 + (i * 53 + f * 17) % 23, 2, 1, "8f9db0")
    s.r(14, -9, 6, 6, INK).r(15, -8, 4, 4, YELLOW).r(14, 0, 6, 6, INK).r(15, 1, 4, 4, YELLOW)
    for y in (9, 12): s.r(13, y, 8, 1, INK)
    s.flat()
    orb_face(s, -5, -2, f, 6, 4, "grin", 6); return s.flat().finish()


def orb_bsod(f):
    s = Sheet(54, 54); c = "1f6fe0"
    s.r(-5, 13, 10, 6, SLATE).r(-12, 18, 24, 4, SLATE).cut()
    s.r(-23, -20, 46, 35, "d9d3c4").cut()
    s.r(-20, -17, 40, 27, INK).r(-19, -16, 38, 25, c if f != 3 else WHITE).flat()
    ink = WHITE if f != 3 else c
    if f == 3: dead_eye(s, -8, -8, 3); dead_eye(s, 8, -8, 3); s.e(0, 3, 6, 5, c)
    else:
        for x in (-8, 8):
            if f == 1: s.r(x - 3, -8, 6, 2, ink)
            else: s.r(x - 2, -11, 5, 7, ink).r(x - (0 if f == 0 else 1), -8, 2, 3, INK)
        s.l(-8, 5, -4, 1, ink, 2).l(-4, 1, 4, 1, ink, 2).l(4, 1, 8, 5, ink, 2)
        if f == 2: s.p([(13, -8), (16, -2), (10, -2)], "8fe3ff").e(13, -1, 3, 3, "8fe3ff")
    s.r(15, 11, 3, 2, RED).flat()
    return s.finish()


def orb_sunucu(f):
    s = Sheet(54, 54); c = "566079"; lid_color[0] = c
    s.r(-17, -22, 34, 43, c).cut()
    for y in (-19, 9, 15): s.r(-14, y, 28, 4, INK).r(-12, y + 1, 9, 1, SLATE).r(8, y + 1, 2, 2, "6dff8a" if (y + f) % 2 else "ff6a5c").r(11, y + 1, 2, 2, YELLOW)
    s.flat()
    s.r(-20, -15, 40, 4, RED).cut().p([(17, -14), (23, -19), (22, -8)], RED).cut()
    if f in (0, 2): s.p([(20, -6), (22, -1), (18, -1)], "8fe3ff").e(20, 0, 2, 2, "8fe3ff").flat()
    orb_face(s, 0, -5, f, 7, 4, "grin", 7); return s.flat().finish()


def orb_kavanoz(f):
    s = Sheet(54, 54); c = "f39ab4"; lid_color[0] = c; b = [0, 1, 2, -2][f]
    s.r(-15, -14, 30, 35, "a9e6d2").cut()
    s.r(-13, -22, 26, 8, RED).cut()
    for x in range(-11, 12, 4): s.r(x, -20, 1, 5, "a83028")
    s.flat()
    for x, y, r in ((-6, -5, 6), (0, -7, 7), (6, -5, 6), (-7, 1, 6), (7, 1, 6), (0, 2, 9)): s.e(x, y + b, r, r, c)
    s.cut()
    s.l(-6, -9 + b, -3, -6 + b, "d56c8c", 2).l(1, -11 + b, 1, -7 + b, "d56c8c", 2).l(6, -9 + b, 4, -6 + b, "d56c8c", 2)
    s.e(-9, 15, 1.5, 1.5, WHITE).e(9, 12 - f * 2, 1.5, 1.5, WHITE).r(-13, -11, 2, 26, "dffaf0").flat()
    s.r(-9, 15, 18, 6, PAPER).cut().text(0, 14, "AI", INK).flat()
    orb_face(s, 0, -1 + b, f, 5, 4, "smirk", 5); return s.flat().finish()


ORBS = [orb_disket, orb_usb, orb_cay, orb_cd, orb_tost, orb_kumanda, orb_mp3, orb_kaset, orb_fare, orb_ram, orb_modem, orb_tup, orb_bsod, orb_sunucu, orb_kavanoz]


# ad: (cizim, kare sayisi, satir sayisi)
CAST = {
    "roach_normal": (roach_normal, 6, 1), "roach_fast": (roach_fast, 6, 1), "roach_tank": (roach_tank, 6, 1),
    "roach_carrier": (roach_carrier, 6, 1), "roach_baby": (roach_baby, 6, 1), "roach_sniper": (roach_sniper, 6, 1),
    "roach_splat": (roach_splat, 1, 1), "ghost": (ghost, 1, 1),
    "captcha": (captcha, 5, 1), "clippy": (clippy, 5, 1), "popup": (popup, 5, 1), "deepfake": (deepfake, 5, 1),
    "capacitor": (capacitor, 4, 1), "null_pointer": (null_pointer, 4, 1), "firewall": (firewall, 4, 1),
    "intern": (intern, 7, 5), "reply_bot": (reply_bot, 4, 1), "guard": (guard, 7, 1), "slipper": (slipper, 1, 1),
    "boss": (boss, 6, 5), "boss_rage": (boss_rage, 6, 5), "guardian": (guardian, 4, 10), "boss_item": (boss_item, 1, 5), "boss_prop": (boss_prop, 1, 3), "boss_icon": (boss_icon, 1, 5), "heart": (heart, 2, 1), "wing": (wing, 1, 1),
}
CAST.update({draw.__name__: (draw, 4, 1) for draw in ORBS})

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "cast")


def render(name):
    draw, frames, rows = CAST[name]
    grid = [[draw(f, v) if rows > 1 else draw(f) for f in range(frames)] for v in range(rows)]
    w, h = grid[0][0].size
    strip = Image.new("RGBA", (w * frames, h * rows))
    for v, line in enumerate(grid):
        for f, im in enumerate(line):
            strip.paste(im, (f * w, v * h))
    strip.save(os.path.join(ROOT, name + ".png"))


if __name__ == "__main__":
    os.makedirs(ROOT, exist_ok=True)
    with Pool(4) as pool:
        pool.map(render, sys.argv[1:] or CAST, chunksize=1)
    print(len(sys.argv[1:] or CAST), "karakter sayfasi")
