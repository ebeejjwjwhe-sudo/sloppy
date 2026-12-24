# Acilis filminin (scripts/opening_film.gd) cikartmalarini uretir:  python -X utf8 tools/build_opening.py [ad...]
# Elle cizilen dunya burada degil, scripts/opening_art.gd'dedir. Buradakiler sloplar: parlak, fazla renkli, fazla parmakli.
# Teknik build_cast.py ile aynidir (1. nesil duz cikartma). Cikti: assets/sprites/opening/
import math
import os
import sys
from PIL import Image
from build_cast import (Sheet, eye, grin, shout, swirl, stache, rgb, lid_color, INK, PAPER, WHITE, BROWN, RUST, TAN, SKIN, RED, ORANGE,
                        YELLOW, GREEN, LEAF, TEAL, BLUE, NAVY, PURPLE, PINK, GREY, SLATE, STEEL, WOOD)
from build_font import cells

HOT, CYAN, LIME, LILA = "ff3fa4", "2fe0f0", "a6f23c", "b06bff"


def big(s, x, y, word, c, k):
    """Buyutulmus piksel yazi; x ortasi, y ustu."""
    width = (sum(cells(ch)[1] for ch in word) - 1) * k
    x -= width // 2
    for ch in word:
        dots, step = cells(ch)
        for dx, dy in dots:
            s.r(x + dx * k, y + dy * k, k, k, c)
        x += step * k
    return s


def shine(s, x, y, w=10, h=4):
    """Plastik parlama."""
    s.e(x, y, w, h, WHITE).e(x + w + 4, y + h, 2, 2, WHITE); return s


def star(s, x, y, r, c=WHITE):
    s.p([(x, y - r), (x + r * .28, y - r * .28), (x + r, y), (x + r * .28, y + r * .28), (x, y + r), (x - r * .28, y + r * .28), (x - r, y), (x - r * .28, y - r * .28)], c); return s


def hand(s, x, y, side, n, c, reach=9, spread=1.5, turn=-1.57):
    """Fazla parmakli el."""
    for i in range(n):
        a = turn + (i / (n - 1) - .5) * spread * 2
        s.l(x, y, x + math.cos(a) * reach, y + math.sin(a) * reach, c, 4)
    s.e(x, y, 6, 5, c); return s


def teeth(s, x, y, w, h, n=9):
    """Reklam gulusu: cok fazla, cok beyaz dis."""
    s.p([(x - w, y - h * .7), (x + w, y - h * .7), (x + w * .82, y + h * .5), (x + w * .4, y + h), (x - w * .4, y + h), (x - w * .82, y + h * .5)], INK)
    s.p([(x - w + 2, y - h * .7 + 2), (x + w - 2, y - h * .7 + 2), (x + w * .74, y + h * .4), (x + w * .36, y + h - 2), (x - w * .36, y + h - 2), (x - w * .74, y + h * .4)], WHITE)
    for i in range(1, n):
        px = x - w + 2 * w * i / n
        s.l(px, y - h * .7 + 2, x + (px - x) * .72, y + h - 3, GREY)
    s.l(x - w + 3, y + h * .1, x + w - 4, y + h * .1, GREY); return s


def doll(s, x, y, r, look=0, c=CYAN):
    """Kocaman, bos, parlak goz."""
    s.e(x, y, r + 1, r + 1, INK).e(x, y, r, r, WHITE).e(x + look, y + 1, r * .72, r * .72, c).e(x + look, y + 1, r * .42, r * .42, INK)
    s.e(x + look - r * .3, y - r * .3, r * .26, r * .26, WHITE).e(x + look + r * .3, y + r * .3, max(1, r * .14), max(1, r * .14), WHITE); return s


# ---------------------------------------------------------------- kamyon (0 gulumser, 1 korna)

def kamyon(f):
    s = Sheet(236, 224); b = f
    # Kasa
    s.r(-94, -96, 188, 150, "f4f0ff").cut()
    s.r(-88, -90, 176, 66, HOT).cut()
    s.p([(-88, -90), (-40, -90), (-74, -25), (-88, -25)], "ff6fbd").p([(-22, -90), (-8, -90), (-42, -25), (-56, -25)], "ff6fbd").flat()
    big(s, 3, -80, "SLOP", INK, 7); big(s, 0, -83, "SLOP", YELLOW, 7); s.flat()
    for x in (-84, -50, -17, 17, 50, 84):
        s.e(x, -98, 4, 4, YELLOW if (x // 17 + f) % 2 else CYAN)
    s.cut()
    # Aynalar: el sallayan, cok parmakli kollar
    for side in (-1, 1):
        s.l(side * 84, -4, side * 101, -14 - b * 3, "e8303a", 6).cut()
        hand(s, side * 104, -20 - b * 4, side, 7, SKIN, 13, 1.35, -1.57 + side * .25).cut()
    # Kabin
    s.p([(-82, -24), (82, -24), (90, 14), (90, 78), (-90, 78), (-90, 14)], "f0303a").cut()
    s.r(-90, 30, 180, 5, "ff8a5a").flat()
    # On cam: bos bakan iki goz
    s.p([(-74, -18), (74, -18), (80, 22), (-80, 22)], "bff4ff").cut()
    s.p([(-60, -18), (-44, -18), (-60, 22), (-77, 22)], WHITE).flat()
    r = 21 if f else 18
    doll(s, -33, 4, r, 3, LIME); doll(s, 33, 4, r - 3, -3, HOT)
    for side in (-1, 1):
        for i in range(4): s.l(side * (22 + i * 9), -14 - (1 if i in (1, 2) else 0), side * (20 + i * 11), -21 - (2 if i in (1, 2) else 0), INK, 2)
    s.flat()
    s.e(0, 26, 3, 3, INK).flat()
    # Izgara: dis reklami
    if f:
        s.e(0, 56, 46, 25, INK).cut()
        s.r(-38, 36, 76, 9, WHITE).r(-32, 66, 64, 9, WHITE).e(0, 62, 22, 9, HOT)
        for i in range(-36, 38, 8): s.l(i, 36, i, 44, GREY).l(i * .84, 66, i * .84, 74, GREY)
        s.flat()
    else:
        teeth(s, 0, 52, 54, 21, 15); s.flat()
    s.e(-58, 40, 5, 3, PINK).e(58, 40, 5, 3, PINK).flat()
    # Farlar
    for side in (-1, 1):
        s.e(side * 72, 56, 15, 15, STEEL).cut().e(side * 72, 56, 11, 11, "fff7b0" if not f else WHITE).cut()
        star(s, side * 72 - 3, 52, 6 if not f else 10); s.flat()
    # Tampon ve kamyon arkasi yazisi
    s.r(-98, 78, 196, 17, STEEL).cut()
    s.r(-66, 80, 132, 12, YELLOW).cut().text(0, 82, "HATALIYSAM BEĞEN", INK).flat()
    s.r(-21, 90, 42, 11, WHITE).cut().text(1, 92, "31 M 31", INK).flat()
    for side in (-1, 1): s.r(side * 70 - 14, 95, 28, 14, INK)
    s.cut()
    return s.finish(3)


# ---------------------------------------------------------------- Ucube'nin slop hali (0 sirit, 1 goz kirp, 2 kahkaha)

def slop_ucube(f):
    s = Sheet(132, 144); b = [0, 1, -2][f]
    s.p([(-28, -36), (-44, -66), (-37, -69), (-14, -44)], HOT).e(-41, -66, 8, 8, HOT).p([(14, -44), (30, -64), (38, -60), (28, -34)], HOT).e(35, -62, 7, 7, HOT).cut()
    s.e(-41, -66, 4, 4, YELLOW).e(35, -62, 3, 3, YELLOW).flat()
    # Bacak: iki farkli ayakkabi, ayri ayaklar
    s.l(-14, 44, -18, 60, HOT, 8).l(14, 44, 16, 60, HOT, 8).l(0, 46, 0, 58, HOT, 6).cut()
    s.r(-29, 58, 17, 7, CYAN).r(9, 58, 18, 7, LIME).r(-5, 57, 11, 6, YELLOW).cut()
    # Kol: kasli, yedi parmak
    s.l(-32, 4 + b, -50, -6 + b, HOT, 10).l(-50, -6 + b, -47, -24 + b, HOT, 7).l(32, 4 + b, 49, -4 + b, HOT, 10).l(49, -4 + b, 48, -20 + b, HOT, 7).cut()
    hand(s, -47, -28 + b, -1, 7, "ff7fc4", 12, 1.3).cut(); hand(s, 48, -24 + b, 1, 6, "ff7fc4", 12, 1.3).cut()
    s.e(0, 4, 37, 44, HOT).cut()
    s.e(0, 22, 24, 22, "ffb0dc").flat()
    for side in (-1, 1):
        for y in (12, 21, 30): s.e(side * 7, y, 6, 4, "ff8fcc")
    s.flat()
    shine(s, -20, -28, 9, 5); s.flat()
    # Gokkusagi atki
    for i, c in enumerate((RED, YELLOW, LIME, CYAN)): s.p([(-36, -2 + i * 3), (0, 6 + i * 3), (36, -2 + i * 3), (36, 1 + i * 3), (0, 9 + i * 3), (-36, 1 + i * 3)], c)
    s.cut()
    # Uc goz, reklam gulusu
    if f == 1:
        for x, y in ((-16, -18), (15, -17), (0, -33)): s.r(x - 8, y, 16, 3, INK)
    else:
        doll(s, -16, -18, 11, 2, CYAN); doll(s, 15, -17, 9, -1, LIME); doll(s, 0, -33, 6, 0, YELLOW)
    s.flat()
    if f == 2: s.e(0, -1, 17, 11, INK).r(-13, -9, 26, 5, WHITE).e(0, 5, 9, 4, RED)
    else: teeth(s, 0, 0, 20, 8, 9)
    s.flat()
    s.e(-29, -8, 4, 3, YELLOW).e(29, -8, 4, 3, YELLOW).flat()
    for x, y, r in ((-54, -50, 6), (54, -48, 7), (50, 34, 5), (-52, 32, 6)): star(s, x, y, r, YELLOW)
    s.cut()
    return s.finish(3)


# ---------------------------------------------------------------- yigin: 8 slop, 2 kare

def _el(s, f):
    """Yedi parmakli, yuzuklu, gulen el."""
    for i, (x, h) in enumerate(((-26, -8), (-18, -26), (-10, -34), (-2, -37), (7, -34), (15, -27), (23, -12))):
        s.l(x * .7, 6, x + (f if i % 2 else -f), h, "ffb27a", 8)
    s.cut().e(0, 14, 22, 20, "ffb27a").r(-13, 28, 26, 12, CYAN).cut()
    for x, y, c in ((-15, -10, YELLOW), (5, -14, LIME), (19, -6, HOT)): s.r(x - 5, y, 10, 4, c)
    s.cut(); doll(s, -8, 8, 7, 1, HOT); doll(s, 9, 8, 6, 1, CYAN); teeth(s, 0, 23, 13, 6, 7); s.flat()


def _kedi(s, f):
    """Pazulu kedi."""
    c = "ff9a2e"
    s.l(-18, 6, -33, -4 - f, c, 12).l(-33, -4 - f, -28, -22 - f, c, 9).l(18, 6, 33, -4 - f, c, 12).l(33, -4 - f, 28, -22 - f, c, 9).cut()
    s.p([(-22, -4), (22, -4), (14, 34), (-14, 34)], c).cut()
    for side in (-1, 1):
        s.e(side * 8, 5, 8, 6, "ffc46e")
        for y in (15, 22, 29): s.e(side * 5, y, 5, 3, "ffc46e")
    s.flat().r(-14, 32, 28, 8, HOT).cut()
    s.p([(-20, -20), (-20, -40), (-7, -31)], c).p([(20, -20), (20, -40), (7, -31)], c).e(0, -18, 20, 15, c).cut()
    doll(s, -8, -21, 7, 1, LIME); doll(s, 9, -21, 7, -1, LIME); teeth(s, 0, -9, 13, 5, 9); s.flat()


def _muz(s, f):
    """Spor ayakkabili muz."""
    s.l(-8, 24, -13, 36, YELLOW, 5).l(8, 24, 13, 36 - f * 2, YELLOW, 5).r(-24, 33, 17, 7, HOT).r(8, 33 - f * 2, 17, 7, HOT).cut()
    s.p([(-6, -40), (4, -41), (17, -20), (20, 4), (13, 22), (-2, 30), (-16, 26), (-8, 10), (-6, -10)], "ffe03a").r(-6, -44, 9, 7, WOOD).cut()
    s.l(18, 0, 32, -8 + f * 3, "ffe03a", 5).l(-8, 4, -24, 0 - f * 3, "ffe03a", 5).cut()
    hand(s, 34, -10 + f * 3, 1, 6, WHITE, 8, 1.2).cut(); hand(s, -26, -2 - f * 3, -1, 6, WHITE, 8, 1.2).cut()
    s.r(-7, -21, 27, 9, INK).e(0, -17, 6, 5, INK).e(14, -17, 6, 5, INK).l(-3, -19, 1, -15, GREY).flat()
    teeth(s, 6, -3, 11, 6, 7); s.flat()


def _nine(s, f):
    """127 yasinda, pastasini kendi yapti."""
    s.e(0, 30, 28, 18, LILA).cut().e(0, -8, 22, 21, "ffd0a8").cut()
    for x, y, r in ((-18, -20, 9), (-8, -29, 10), (7, -30, 10), (18, -21, 9)): s.e(x, y, r, r, "e9e6f5")
    s.cut().e(0, -38, 8, 7, "e9e6f5").cut()
    doll(s, -8, -10, 8, 1, CYAN); doll(s, 9, -10, 8, -1, CYAN); s.flat()
    teeth(s, 0, 5, 13, 6, 9); s.flat()
    s.r(-25, 20, 50, 18, WHITE).cut().r(-25, 20, 50, 5, HOT).r(-25, 31, 50, 3, YELLOW).flat()
    for i in range(7): s.r(-22 + i * 7, 12 - (i + f) % 2, 3, 8, LIME if i % 2 else CYAN).e(-20 + i * 7, 10 - (i + f) % 2, 2, 2, ORANGE)
    s.cut()


def _bebek(s, f):
    """CEO bebek."""
    s.p([(-24, 12), (24, 12), (28, 40), (-28, 40)], NAVY).cut().p([(-8, 12), (8, 12), (0, 30)], WHITE).p([(-3, 14), (3, 14), (5, 30), (0, 36), (-5, 30)], RED).flat()
    s.e(-22, -8, 6, 7, "ffc09a").e(22, -8, 6, 7, "ffc09a").e(0, -12, 24, 25, "ffc09a").cut()
    s.l(0, -36, 5 + f, -42, WOOD, 3).l(5 + f, -42, 0, -43, WOOD, 2).flat()
    doll(s, -10, -13, 9, 2, BLUE); doll(s, 10, -13, 9, -2, BLUE); s.flat()
    s.l(-18, -26, -6, -23, INK, 2).l(18, -26, 6, -23, INK, 2).flat()
    teeth(s, 0, 4, 14, 6, 11); s.flat(); s.r(11, 22, 12, 9, YELLOW).cut().text(17, 23, "CEO"[0], INK).flat()


def _gunes(s, f):
    """Dudakli gunes."""
    for i in range(12):
        a = i * math.tau / 12 + f * .13
        s.p([(math.cos(a - .16) * 24, math.sin(a - .16) * 24), (math.cos(a) * (40 - 3 * (i % 2)), math.sin(a) * (40 - 3 * (i % 2))), (math.cos(a + .16) * 24, math.sin(a + .16) * 24)], "ff8a1e")
    s.cut().e(0, 0, 27, 27, "ffd21e").cut()
    s.r(-22, -11, 44, 4, INK).e(-10, -6, 10, 8, INK).e(10, -6, 10, 8, INK).l(-15, -9, -9, -3, CYAN, 2).l(5, -9, 11, -3, CYAN, 2).flat()
    s.p([(-15, 9), (-6, 5), (0, 7), (6, 5), (15, 9), (7, 18), (-7, 18)], HOT).cut().r(-9, 9, 18, 4, WHITE).flat()


def _kalp(s, f):
    """31 milyonun kendisi."""
    k = f * 2
    s.e(-14, -12, 18 + k, 18 + k, "ff2a4a").e(14, -12, 18 + k, 18 + k, "ff2a4a").p([(-32 - k, -6), (32 + k, -6), (0, 32 + k)], "ff2a4a").cut()
    shine(s, -18, -20, 6, 4); s.flat()
    doll(s, -10, -7, 8, 1, YELLOW); doll(s, 11, -7, 8, 1, YELLOW); teeth(s, 0, 9, 15, 7, 9); s.flat()
    s.r(-16, 26, 33, 13, YELLOW).cut().text(1, 29, "31M", INK).flat()


def _bulut(s, f):
    """Agliyormus gibi yapan bulut; gokkusagi kusar."""
    for i, c in enumerate((RED, ORANGE, YELLOW, LIME, CYAN)): s.r(-10 + i * 4, 8, 4, 28 + (i + f) % 2 * 3, c)
    s.cut()
    for x, y, r in ((-22, 0, 13), (-9, -13, 15), (10, -14, 16), (24, -1, 13), (0, 3, 18)): s.e(x, y, r, r, "f4fbff")
    s.cut()
    for side in (-1, 1): s.r(side * 11 - 2, -2, 4, 14 + f * 2, CYAN)
    s.flat(); doll(s, -11, -9, 8, 1, LILA); doll(s, 11, -9, 8, 1, LILA); s.flat()
    s.e(0, 7, 11, 6, INK).r(-8, 3, 16, 3, WHITE).flat()


PILE = [_el, _kedi, _muz, _nine, _bebek, _gunes, _kalp, _bulut]


def yigin(f, v):
    s = Sheet(92, 96); PILE[v](s, f); return s.finish(3)


# ---------------------------------------------------------------- makinenin deneme parcalari (orblarla ayni 54x54 kare, kesim cizgisi y=27)

def _dokuz(s):
    """Dokuz parmakli el."""
    for i in range(9):
        x = -20 + i * 5; h = -23 + abs(i - 4) * 2 + (i % 2) * 2
        s.l(x * .8, 4, x, h, SKIN if i % 2 else "ffcfa4", 4)
    s.cut().e(0, 10, 17, 13, SKIN).cut().r(-8, 12, 16, 2, INK).flat()


def _bes(s):
    """Bes gozlu jole."""
    s.p([(-21, 21), (-23, -4), (-12, -20), (10, -21), (22, -6), (21, 21)], LIME).cut()
    lid_color[0] = LEAF
    for x, y, r in ((-13, -8, 5), (0, -13, 6), (13, -8, 5), (-6, 0, 3), (7, 0, 4)): eye(s, x, y, r, 1, 1)
    s.flat(); s.r(-8, 9, 16, 3, INK).flat()


def _telif(s):
    """Gozu bantli, mozaikli biri. Kim oldugunu soyleyemeyiz."""
    tones = ["e88a5a", "f2b98a", "c9563f", "4a86d8", "f7c331", "8154b8"]
    for y in range(-3, 4):
        for x in range(-3, 4):
            if x * x + y * y < 13: s.r(x * 7 - 3, y * 7 - 3, 7, 7, tones[(x * 5 + y * 3 + 30) % 6])
    s.cut().r(-22, -12, 44, 9, INK).flat().text(1, -11, "BİP", WHITE).flat()


PARTS = [_dokuz, _bes, _telif]


def parca(f):
    s = Sheet(54, 54); PARTS[f](s); return s.finish()


# ---------------------------------------------------------------- yeni bedenin: disket (0 kapali goz, 1 uzgun, 2 kirpma, 3 asagi bakar, 4 kararli, 5 saskin)

def kahraman(f):
    s = Sheet(108, 108); c = "5f86cf"; lid_color[0] = c
    s.p([(-44, -45), (32, -45), (44, -33), (44, 45), (-44, 45)], c).cut()
    s.r(-44, 38, 88, 6, "4568ad").r(-43, -44, 3, 82, "86a8e6").flat()
    s.r(-24, -45, 48, 21, STEEL).cut().r(9, -42, 10, 15, INK).r(-22, -43, 44, 2, WHITE).flat()
    s.r(-40, 34, 5, 5, NAVY).r(35, 34, 5, 5, NAVY).flat()
    # Etiket: bos, bir cizim bekliyor
    s.r(-31, 11, 62, 34, PAPER).cut().r(-31, 11, 62, 5, RED).flat()
    y = -8
    if f == 0:
        for x in (-16, 16): s.r(x - 9, y, 18, 3, INK).r(x - 8, y + 3, 2, 2, INK).r(x + 6, y + 3, 2, 2, INK)
        s.r(-5, 5, 10, 2, INK)
    elif f == 2:
        for x in (-16, 16): s.r(x - 9, y + 1, 18, 3, INK)
        s.r(-5, 6, 10, 2, INK)
    else:
        px, py, r = {1: (0, 2, 9), 3: (0, 5, 9), 4: (1, 1, 9), 5: (0, 0, 11)}[f]
        for x in (-16, 16): eye(s, x, y, r, px, py, 0 if f == 5 else (5 if f == 4 else 3)); s.e(x + px - 2, y + py - 2, 1.5, 1.5, WHITE)
        if f == 4:
            s.p([(-28, y - 13), (-6, y - 6), (-6, y - 2), (-28, y - 9)], INK).p([(28, y - 13), (6, y - 6), (6, y - 2), (28, y - 9)], INK)
            s.r(-8, 5, 16, 2, INK).r(7, 4, 2, 2, INK)
        elif f == 5:
            s.e(0, 6, 3, 3, INK)
        else:
            s.l(-27, y - 9, -9, y - 13, INK, 3).l(27, y - 9, 9, y - 13, INK, 3)
            s.l(-6, 8, -3, 5, INK, 2).l(-3, 5, 2, 5, INK, 2).l(2, 5, 5, 8, INK, 2)
    s.flat()
    if f in (1, 3): s.p([(27, y + 5), (30, y + 11), (27, y + 14), (24, y + 11)], "bfeeff").cut()
    return s.finish(2)


def makas(f):
    s = Sheet(60, 48); k = [.42, .08][f]
    for side in (-1, 1):
        a = side * k
        tip = (28 * math.cos(a), 28 * math.sin(a)); back = (-14 * math.cos(a), -14 * math.sin(a))
        s.l(0, 0, *tip, STEEL, 4).cut()
        s.e(back[0] - 6, back[1] - side * 2, 9, 7, RED).cut().e(back[0] - 6, back[1] - side * 2, 4, 3, INK).flat()
    s.e(0, 0, 3, 3, YELLOW).cut()
    return s.finish()


# ad: (cizim, kare, satir)
SHEETS = {"kamyon": (kamyon, 2, 1), "slop_ucube": (slop_ucube, 3, 1), "yigin": (yigin, 2, 8), "parca": (parca, 3, 1), "kahraman": (kahraman, 6, 1), "makas": (makas, 2, 1)}
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "opening")


def render(name):
    draw, frames, rows = SHEETS[name]
    grid = [[draw(f, v) if rows > 1 else draw(f) for f in range(frames)] for v in range(rows)]
    w, h = grid[0][0].size
    strip = Image.new("RGBA", (w * frames, h * rows))
    for v, line in enumerate(grid):
        for f, im in enumerate(line):
            strip.paste(im, (f * w, v * h))
    strip.save(os.path.join(ROOT, name + ".png"))


if __name__ == "__main__":
    os.makedirs(ROOT, exist_ok=True)
    for name in sys.argv[1:] or SHEETS:
        render(name)
    print(len(sys.argv[1:] or SHEETS), "cikartma sayfasi")
