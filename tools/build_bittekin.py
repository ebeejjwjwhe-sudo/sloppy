# Bittekin'i (Master of Bits), bit taragini ve gecmisindeki bitleri uretir:  python -X utf8 tools/build_bittekin.py
# Cizim araci build_cast.py'nin Sheet'idir. Kare sirasi scripts/bittekin_art.gd'deki Mug ile ayni olmali.
import math
import os
from PIL import Image
from build_cast import Sheet, INK, PAPER, WHITE, RED, ORANGE, YELLOW, GREEN, LEAF, BLUE, NAVY, PINK, GREY, SLATE, STEEL, WOOD, BROWN, RUST, dead_eye

FLESH, FLESH_DARK, FLESH_LIGHT = "cfc987", "a69c5c", "e6e2ab"
SNOT, SNOT_LIGHT = "a5d64c", "d9f59a"
TONGUE, TONGUE_DARK = "ee7f98", "c4506f"
TOWEL = "f08bb0"

SALAK_A, SALAK_B, BLINK, TALK, SHOUT, LOCK, LOCK_TALK, SIDE, CALM, CALM_TALK, POKED, SNORT, FURY, FURY_TALK, DREAD, LICK = range(16)


def ball(s, x, y, r, px, py, pupil, iris=None):
    """Patlak goz: damarli, istedigi yere bakar."""
    s.e(x, y, r + 1.5, r + 1.5, INK).e(x, y, r, r, "fff6e8")
    for a in (2.4, 3.3, 4.2):
        s.l(x + math.cos(a) * r * .95, y + math.sin(a) * r * .95, x + math.cos(a + .3) * r * .5, y + math.sin(a + .3) * r * .5, "e88a7a")
    if iris:
        s.e(x + px, y + py, pupil + 2, pupil + 2, iris)
    s.e(x + px, y + py, pupil, pupil, INK)
    s.r(x + px - pupil * .5, y + py - pupil * .6, 2, 2, WHITE)
    return s


def louse(s, x, y, c="8a5a3a"):
    """Sacinda yasayan minik bit."""
    s.e(x, y, 3, 2.5, c).r(x - 4, y + 2, 1, 2, INK).r(x + 3, y + 2, 1, 2, INK).r(x - 1, y - 1, 1, 1, WHITE).r(x + 1, y - 1, 1, 1, WHITE)
    return s


def bittekin(f):
    s = Sheet(150, 184)
    lock, calm = f in (LOCK, LOCK_TALK), f in (CALM, CALM_TALK)
    rage = f in (FURY, FURY_TALK, DREAD)
    stiff = lock or calm or rage
    b = {SALAK_B: 2, TALK: -1, SHOUT: -3, POKED: 5, SNORT: -4, LICK: -2}.get(f, 0)
    sway = {SALAK_A: 0, SALAK_B: 3, TALK: -3, SHOUT: 4}.get(f, 0)

    # Pelerin: banyo havlusu
    hem = 6 if lock else 0
    s.p([(-20, -8 + b), (20, -8 + b), (44 + hem, 58), (30, 53), (18, 62), (2, 55), (-14, 63), (-28, 54), (-42 - hem, 60)], TOWEL).cut()
    for y in (40, 47): s.r(-40, y, 82, 3, "fbd3e0")
    s.im.paste((0, 0, 0, 0), (0, 0, 1, 1))
    mask = s.base.load(); px = s.im.load()
    for y in range(s.h):
        for x in range(s.w):
            if px[x, y][3] and (mask[x, y][3] == 0 or mask[x, y][:3] == (27, 20, 32)): px[x, y] = (0, 0, 0, 0)
    s.flat()

    # Bacaklar: biri terlikli, biri cizmeli; ikisi de killi
    s.l(-13, 52, -15, 74, FLESH, 6).l(14, 52, 15, 70, FLESH, 6).cut()
    for y in (59, 63, 67): s.l(-18, y, -21, y + 2, INK).l(-11, y, -8, y + 1, INK).l(18, y - 2, 21, y, INK)
    s.flat()
    s.r(-26, 75, 20, 4, BLUE).cut().r(-22, 72, 9, 3, YELLOW).cut()
    s.e(-25, 74, 3, 3, FLESH).cut().r(-27, 73, 2, 1, YELLOW).flat()
    s.r(9, 62, 13, 16, GREEN).r(9, 73, 20, 6, GREEN).cut().r(9, 64, 13, 2, LEAF).e(25, 74, 2, 1, "a6e07a").flat()

    # Don: kalpli
    s.p([(-24, 40 + b), (24, 40 + b), (23, 57), (5, 57), (0, 51), (-5, 57), (-23, 57)], PAPER).cut()
    for x, y in ((-15, 49), (13, 50), (1, 45)): s.e(x - 1.5, y, 2, 2, RED).e(x + 1.5, y, 2, 2, RED).p([(x - 3, y + 1), (x + 3, y + 1), (x, y + 4)], RED)
    s.flat()

    # Gobek armut gibi, atlet yetismiyor
    s.e(0, 28 + b, 32, 24, FLESH).cut()
    s.e(-8, 36 + b, 15, 10, FLESH_LIGHT).flat()
    s.e(3, 38 + b, 4, 3, FLESH_DARK).e(3, 38 + b, 2, 2, INK)
    for a in range(0, 360, 45): s.l(3 + math.cos(a) * 5, 38 + b + math.sin(a) * 4, 3 + math.cos(a) * 8, 38 + b + math.sin(a) * 7, INK)
    s.flat()
    s.p([(-22, -6 + b), (22, -6 + b), (31, 24 + b), (18, 30 + b), (4, 27 + b), (-13, 31 + b), (-31, 23 + b)], PAPER).cut()
    s.e(-15, 19 + b, 5, 4, YELLOW).e(-12, 22 + b, 3, 2, ORANGE).e(18, 8 + b, 3, 4, "b98a4a").r(17, 12 + b, 2, 6, "b98a4a").flat()
    s.text(1, 10 + b, "8 BIT", NAVY).flat()
    if stiff:
        s.l(-14, 0, -3, 3, GREY).l(14, 0, 4, 3, GREY).flat()

    # Sol kol yerde surunecek kadar uzun, sag kol tarak tutar
    if stiff:
        s.l(-26, 2, -39, 22, FLESH, 9).l(-39, 22, -34, 40, FLESH, 8).cut().e(-33, 44, 7, 7, FLESH).cut()
        s.l(-37, 43, -30, 43, FLESH_DARK).l(-37, 46, -30, 46, FLESH_DARK).flat()
    else:
        s.l(-26, 2 + b, -42, 26, FLESH, 6).l(-42, 26, -44 + sway, 60, FLESH, 6).cut()
        s.e(-45 + sway, 65, 6, 6, FLESH).cut()
        for i in range(4): s.l(-50 + i * 4 + sway, 68, -52 + i * 5 + sway, 76, FLESH, 3)
        s.cut()
        for y in (34, 42, 50): s.l(-47, y, -50, y + 2, INK)
        s.flat()
    s.l(25, 3 + b, 40, 16 + b * .5, FLESH, 8).l(40, 16 + b * .5, 47, 8, FLESH, 7).cut()

    # Kulaklar
    y0 = -34 + b
    s.e(-37, y0 + 3, 9, 12, FLESH).cut().e(-38, y0 + 3, 5, 7, FLESH_DARK).l(-42, y0 + 2, -49, y0 - 1, INK).l(-42, y0 + 5, -49, y0 + 7, INK).flat()
    s.e(35, y0 - 6, 6, 6, FLESH).cut().e(36, y0 - 6, 3, 3, FLESH_DARK).flat()

    # Kafa: patates. Cenesi saga kacik, alninda yumru
    if lock:
        s.p([(-32, y0 - 20), (-20, y0 - 33), (12, y0 - 36), (32, y0 - 22), (35, y0 + 4), (30, y0 + 24), (15, y0 + 36), (-12, y0 + 36), (-29, y0 + 24), (-35, y0 + 4)], FLESH)
    else:
        s.e(-2, y0 - 6, 35, 28, FLESH).e(5, y0 + 15, 30, 19, FLESH).e(15, y0 - 27, 14, 11, FLESH)
    s.cut()
    # Sac: uc tel, ustunde sakinleri
    if lock:
        s.l(-14, y0 - 32, -34, y0 - 42, INK, 3).l(-4, y0 - 34, -24, y0 - 49, INK, 3).l(6, y0 - 35, -8, y0 - 51, INK, 3).flat()
    else:
        s.l(-10, y0 - 31, -16 + sway, y0 - 47, INK, 2).l(-2, y0 - 33, 1 + sway, y0 - 50, INK, 2).l(20, y0 - 36, 28 - sway, y0 - 48, INK, 2)
        louse(s, -16 + sway, y0 - 48).flat()
        louse(s, 28 - sway, y0 - 48, "c4703a").flat()
        s.e(24, y0 - 28, 4, 3, "dd8a6a").e(23, y0 - 29, 1.5, 1.5, "f7d7a0").flat()
    # Yanak sivilceleri, yara izi
    if not lock:
        for x, y in ((-26, 12), (-22, 17), (29, 14)): s.e(x, y0 + y, 2, 2, "dd8a6a").r(x - 1, y0 + y - 1, 1, 1, PAPER)
    s.l(20, y0 - 18, 28, y0 + 6, "b0705a", 2).l(20, y0 - 10, 27, y0 - 13, "b0705a").l(22, y0 - 3, 29, y0 - 6, "b0705a").flat()

    if lock:
        # Yuzun yarisi golgede, gozler parlar
        s.p([(-31, y0 - 20), (-19, y0 - 31), (12, y0 - 34), (31, y0 - 21), (33, y0 - 4), (4, y0 - 6), (0, y0 - 2), (-4, y0 - 6), (-33, y0 - 4)], "8a7f52").flat()
        for side in (-1, 1):
            s.p([(side * 4, y0 - 4), (side * 26, y0 - 11), (side * 27, y0 - 1), (side * 8, y0 + 3)], INK)
            s.p([(side * 7, y0 - 3), (side * 24, y0 - 8), (side * 24, y0 - 2), (side * 9, y0 + 1)], "eafcff")
            s.e(side * 15, y0 - 3, 4, 4, "39c8ff").e(side * 15, y0 - 3, 2, 2, INK).r(side * 15 - 1, y0 - 5, 2, 1, WHITE)
            s.p([(side * 1, y0 - 6), (side * 29, y0 - 18), (side * 30, y0 - 12), (side * 4, y0 - 1)], INK)
            s.l(side * 25, y0 + 12, side * 15, y0 + 21, FLESH_DARK, 2)
        s.flat()
        s.p([(-3, y0), (3, y0), (7, y0 + 12), (0, y0 + 15), (-7, y0 + 12)], FLESH_LIGHT).cut()
        if f == LOCK:
            s.r(-11, y0 + 22, 22, 2, INK).r(-7, y0 + 27, 14, 1, FLESH_DARK)
        else:
            s.r(-11, y0 + 19, 22, 8, INK).r(-9, y0 + 20, 18, 3, WHITE).r(-7, y0 + 29, 14, 1, FLESH_DARK)
        s.r(-1, y0 + 31, 2, 4, FLESH_DARK).flat()
        return s.finish()

    if rage:
        return fury(s, y0, f)

    # Gozler: biri portakal, biri nohut; ayri yerlere bakar
    if f == BLINK:
        s.e(-14, y0 - 7, 15, 15, INK).e(-14, y0 - 7, 13.5, 13.5, FLESH_DARK).r(-27, y0 - 6, 26, 2, INK)
        s.e(17, y0 - 2, 8, 8, INK).e(17, y0 - 2, 6.5, 6.5, FLESH_DARK).r(11, y0 - 2, 13, 2, INK)
    elif f == POKED:
        s.e(-14, y0 - 7, 15, 15, INK).e(-14, y0 - 7, 13.5, 13.5, FLESH_LIGHT); dead_eye(s, -14, y0 - 7, 7)
        s.e(17, y0 - 2, 8, 8, INK).e(17, y0 - 2, 6.5, 6.5, FLESH_LIGHT); dead_eye(s, 17, y0 - 2, 4)
    elif calm:
        # Sakin ama gozler dibine kadar acik
        ball(s, -14, y0 - 6, 14, 0, 0, 2); ball(s, 17, y0 - 4, 11, 0, 0, 1.5)
    elif f == SIDE:
        ball(s, -14, y0 - 7, 13.5, 7, 1, 3.5); ball(s, 17, y0 - 2, 6.5, 3, 0, 2)
        s.e(-14, y0 - 15, 14, 7, FLESH_DARK).r(-27, y0 - 10, 27, 2, INK).r(10, y0 - 9, 15, 5, FLESH_DARK).r(10, y0 - 4, 15, 2, INK)
    else:
        aim = {SALAK_A: (-6, 4, 2, -3), SALAK_B: (-5, -5, 3, 2), TALK: (4, 3, -3, -2), SHOUT: (0, -6, 0, 3), SNORT: (4, -8, -2, -4), LICK: (8, 7, -4, 4)}[f]
        ball(s, -14, y0 - 7, 13.5, aim[0], aim[1], 4); ball(s, 17, y0 - 2, 6.5, aim[2], aim[3], 2)
    s.flat()
    # Tek kas
    if calm:
        s.r(-28, y0 - 26, 26, 3, INK).r(8, y0 - 21, 20, 3, INK).flat()
        # Alinda damar
        s.l(16, y0 - 33, 20, y0 - 29, RED, 2).l(20, y0 - 29, 25, y0 - 31, RED, 2).l(20, y0 - 29, 19, y0 - 24, RED, 2).l(12, y0 - 28, 16, y0 - 26, RED, 2).flat()
    else:
        k = {SHOUT: -4, SNORT: -5, SIDE: 4, LICK: -4}.get(f, 0)
        s.p([(-31, y0 - 20 + k), (-14, y0 - 27 + k), (4, y0 - 17 + k), (17, y0 - 14 + k), (27, y0 - 9 + k), (26, y0 - 13 + k), (6, y0 - 22 + k), (-13, y0 - 31 + k)], "3a2520").flat()

    # Burun ve sumuk
    s.e(3, y0 + 6, 8, 7, FLESH_LIGHT).cut().e(0, y0 + 9, 2, 1.5, INK).e(7, y0 + 9, 2, 1.5, INK).flat()

    # Agiz
    m = y0 + 21
    if f == CALM:
        s.l(-12, m - 1, -8, m + 2, INK, 2).l(-8, m + 2, 14, m + 2, INK, 2).l(14, m + 2, 18, m - 1, INK, 2).flat()
    elif f == CALM_TALK:
        s.p([(-12, m - 2), (18, m - 2), (13, m + 6), (-7, m + 6)], INK).r(-9, m - 1, 24, 3, WHITE)
        for x in range(-6, 15, 4): s.r(x, m - 1, 1, 3, GREY)
        s.flat()
    elif f == SIDE:
        s.l(-8, m + 4, 4, m + 1, INK, 2).l(4, m + 1, 18, m + 5, INK, 2).flat()
    elif f == LICK:
        # Dil yukari kivrilir, sumugu burnundan alir
        s.p([(-19, m - 5), (27, m - 3), (21, m + 11), (6, m + 14), (-13, m + 10)], INK).r(-13, m - 4, 6, 7, "f4e6a2").r(16, m - 2, 4, 6, "c9a94e").flat()
        s.l(-2, m + 8, 13, m + 6, TONGUE, 10).l(13, m + 6, 15, m - 8, TONGUE, 9).l(15, m - 8, 8, m - 13, TONGUE, 7).cut()
        s.l(0, m + 8, 13, m + 6, TONGUE_DARK, 2).l(13, m + 6, 15, m - 7, TONGUE_DARK, 2).e(7, m - 12, 4, 3, SNOT).e(12, m - 5, 2, 3, SNOT).flat()
        return s.finish()
    elif f == SNORT:
        s.e(5, m + 3, 5, 6, INK).e(5, m + 5, 3, 3, TONGUE_DARK).flat()
    else:
        tall = {TALK: 9, SHOUT: 14, POKED: 7}.get(f, 6)
        s.p([(-19, m - 5), (27, m - 3), (21, m + tall - 1), (6, m + tall + 2), (-13, m + tall - 2)], INK)
        # Uc dis, uc ayri fikir
        s.r(-13, m - 4, 6, 7, "f4e6a2").r(2, m - 3, 7, 5, WHITE).r(16, m - 2, 4, 6, "c9a94e")
        s.flat()
        # Dil: agizdan tasar, sallanir
        drop = {SALAK_A: 17, SALAK_B: 21, BLINK: 17, TALK: 12, SHOUT: 9, POKED: 24}[f]
        x = -4 + sway
        s.p([(-9, m + 1), (5, m + 2), (x + 8, m + drop), (x + 4, m + drop + 4), (x - 3, m + drop + 4), (x - 7, m + drop)], TONGUE).cut()
        s.l(-2, m + 4, x + 1, m + drop, TONGUE_DARK, 2).flat()
        if f in (SALAK_A, SALAK_B, BLINK, POKED):
            s.r(x, m + drop + 6, 2, 4 + (f == SALAK_B) * 5, "a8e6f5").e(x + 1, m + drop + 12 + (f == SALAK_B) * 5, 2, 2, "a8e6f5").flat()
    if f == SNORT:
        s.r(-1, y0 + 9, 2, 3, SNOT).flat()
    elif not calm:
        long = {SALAK_A: 12, SALAK_B: 17, SIDE: 9, POKED: 20}.get(f, 13)
        s.r(6, y0 + 10, 4, long, SNOT).e(8, y0 + 10 + long, 3, 3, SNOT).cut().r(7, y0 + 11, 1, long - 1, SNOT_LIGHT).flat()
        if f in (SALAK_B, TALK, POKED):
            r = {SALAK_B: 6, TALK: 4, POKED: 8}[f]
            s.e(-3 - r * .6, y0 + 11 + r * .5, r, r, SNOT_LIGHT).cut().r(-5 - r * .6, y0 + 9 + r * .3, 2, 2, WHITE).flat()
    return s.finish()


def fury(s, y0, f):
    """Sahici ofke. DREAD: karanlikta yalnizca goz bebekleri ve disler."""
    dark = f == DREAD
    if dark:
        s.e(-2, y0 - 6, 34, 27, "4a4630").e(5, y0 + 15, 29, 18, "4a4630").flat()
    else:
        s.p([(-33, y0 - 18), (-14, y0 - 32), (22, y0 - 34), (32, y0 - 16), (28, y0 - 1), (3, y0 - 4), (-24, y0 - 1)], FLESH_DARK).flat()
    for x, y, r in ((-14, y0 - 5, 13), (17, y0 - 3, 11)):
        s.e(x, y, r + 1.5, r + 1.5, INK).e(x, y, r, r, "0c080c" if dark else "f2d8cc")
        if not dark:
            for a in range(0, 360, 40):
                q = math.radians(a + 13)
                s.l(x + math.cos(q) * r * .95, y + math.sin(q) * r * .95, x + math.cos(q + .35) * r * .45, y + math.sin(q + .35) * r * .45, "c93a32")
            s.e(x, y, 4, 4, "b3201c")
        s.e(x, y, 2, 2, "ff3b2e" if dark else INK)
    s.flat()
    if not dark:
        for side, x in ((-1, -14), (1, 17)):
            s.p([(x + side * 17, y0 - 25), (x + side * 18, y0 - 18), (x - side * 13, y0 - 3), (x - side * 14, y0 - 10)], "2a1614")
        s.flat()
        s.l(16, y0 - 34, 20, y0 - 30, RED, 2).l(20, y0 - 30, 26, y0 - 32, RED, 2).l(20, y0 - 30, 18, y0 - 25, RED, 2).l(-26, y0 - 22, -22, y0 - 18, RED, 2).l(-22, y0 - 18, -24, y0 - 13, RED, 2).flat()
        s.l(-3, y0 - 9, -2, y0 - 3, INK).l(4, y0 - 9, 4, y0 - 3, INK).flat()
        s.e(3, y0 + 7, 8, 6, FLESH_LIGHT).cut().e(-1, y0 + 9, 3, 2, INK).e(8, y0 + 9, 3, 2, INK).flat()
    m = y0 + 18
    if dark:
        s.p([(-27, m - 7), (-12, m + 2), (18, m + 2), (32, m - 7), (24, m + 9), (4, m + 14), (-18, m + 9)], INK)
        for i in range(9): s.p([(-20 + i * 5.4, m + (0 if 1 < i < 7 else -2)), (-16 + i * 5.4, m + (0 if 1 < i < 7 else -2)), (-18 + i * 5.4, m + 7)], "d8cfa8")
        s.flat()
    else:
        tall = 14 if f == FURY_TALK else 8
        s.p([(-16, m - 2), (22, m - 2), (27, m + tall + 2), (3, m + tall + 4), (-21, m + tall + 2)], INK)
        for i in range(8):
            s.r(-14 + i * 4.5, m, 4, 4, "f0e2b0").r(-16 + i * 5, m + tall - 3, 4, 4, "dcc98a")
        s.flat()
        s.l(-23, m - 6, -26, m + 6, FLESH_DARK, 2).l(29, m - 6, 32, m + 6, FLESH_DARK, 2).flat()
    return s.finish()


def yakin(f):
    """Ekrani kaplayan yuz (320x180). Goz bebeklerini screen_shatter.gd cizer: imleci izlerler. 1: agzi acik."""
    s = Sheet(320, 180)
    s.r(-160, -90, 320, 180, FLESH).flat()
    s.p([(-160, -90), (160, -90), (160, -24), (92, -34), (24, 4), (-24, 4), (-92, -34), (-160, -24)], "8a7f52").flat()
    for x, y, r in ((-120, 62, 7), (-136, 40, 4), (128, 56, 6), (112, 74, 4)):
        s.e(x, y, r, r, "dd8a6a").e(x - 1, y - 1, r * .4, r * .4, "f7d7a0")
    s.l(96, -60, 122, 66, "a35c4a", 4).l(94, -44, 118, -50, "a35c4a", 3).l(108, 44, 132, 38, "a35c4a", 3).flat()
    for x, y, r in ((-76, -8, 48), (74, -4, 42)):
        s.e(x, y, r + 9, r + 7, "5c4a34").flat()
        s.e(x, y, r + 3, r + 3, INK).e(x, y, r, r, "f4ddd0")
        for a in range(0, 360, 24):
            q, k = math.radians(a + 7), .5 + .13 * (a % 5)
            x1, y1, x2, y2 = x + math.cos(q) * r * .97, y + math.sin(q) * r * .97, x + math.cos(q + .2) * r * k, y + math.sin(q + .2) * r * k
            s.l(x1, y1, x2, y2, "cf4038", 2).l(x2, y2, x + math.cos(q + .5) * r * (k - .12), y + math.sin(q + .5) * r * (k - .12), "cf4038").l(x2, y2, x + math.cos(q - .05) * r * (k - .12), y + math.sin(q - .05) * r * (k - .12), "cf4038")
        s.flat()
        s.l(x - r, y + r + 5, x + r * .6, y + r + 9, FLESH_DARK, 3).flat()
    for side in (-1, 1):
        s.p([(side * 146, -72), (side * 150, -50), (side * 24, 2), (side * 14, -16), (side * 60, -40)], "2a1614").cut()
        for i in range(9): s.l(side * (36 + i * 12), -18 - i * 5, side * (42 + i * 12), -30 - i * 5, "2a1614", 2)
    s.flat()
    for x in (-7, 0, 7): s.l(x, -34, x * .8, -12, "5c4a34", 3)
    s.l(96, -88, 104, -74, RED, 4).l(104, -74, 122, -80, RED, 4).l(104, -74, 98, -62, RED, 4).l(-120, -88, -112, -76, RED, 3).l(-112, -76, -122, -66, RED, 3).flat()
    s.e(0, 30, 28, 19, FLESH_LIGHT).cut().e(-13, 36, 8, 6, INK).e(13, 36, 8, 6, INK).flat()
    s.l(-34, 40, -62, 66, FLESH_DARK, 4).l(34, 40, 62, 66, FLESH_DARK, 4).flat()
    top, low = (56, 88) if f == 0 else (52, 104)
    s.p([(-66, top), (66, top), (82, low), (-82, low)], INK)
    for i in range(9):
        s.r(-62 + i * 14, top + 2, 12, 13 + (i * 7) % 4, ("f0e2b0", "e2cf92", "c9a94e")[i % 3])
        s.r(-72 + i * 16, low - 15 + (i * 5) % 4, 13, 18, ("dcc98a", "f0e2b0", "b98f3c")[i % 3])
    s.flat()
    return s.finish()


def usta(f):
    """Tekin'in ustasi: ak sakalli berber. 1: gozleri sararmis, sirtindan bacak cikiyor."""
    s = Sheet(110, 120); skin, robe = "e0b08a", "6a5a8a"
    if f == 1:
        for side in (-1, 1):
            for i in range(3): s.l(side * 12, -6 + i * 12, side * 34, -26 + i * 18, "8a5a3a", 4).l(side * 34, -26 + i * 18, side * 44, 2 + i * 18, "8a5a3a", 4)
        s.cut()
    s.p([(-15, -20), (15, -20), (22, 50), (-22, 50)], robe).cut().r(-18, 20, 36, 4, YELLOW).flat()
    s.l(14, -14, 27, 4, robe, 9).l(27, 4, 30, 12, skin, 7).cut()
    s.r(28, -6, 3, 22, "e9c65a").r(23, -14, 13, 9, "f7e08a").cut()
    s.e(0, -34, 13, 14, skin).cut()
    s.p([(-13, -32), (13, -32), (9, -4), (0, 8), (-9, -4)], WHITE).cut()
    s.e(0, -45, 14, 6, "5a3a2a").cut().r(-11, -37, 9, 2, WHITE).r(3, -37, 9, 2, WHITE)
    if f == 0: s.r(-8, -33, 5, 1, INK).r(4, -33, 5, 1, INK)
    else:
        for x in (-6, 6): s.e(x, -33, 4, 4, "ffe05a").r(x - 1, -36, 2, 6, INK)
        s.l(-5, -47, -11, -58, "8a5a3a", 3).l(5, -47, 11, -58, "8a5a3a", 3)
    s.flat()
    return s.finish()


def terlik(f):
    s = Sheet(36, 20)
    s.p([(-15, 3), (14, 3), (15, 7), (-14, 7)], "4a86d8").cut().r(-1, -4, 11, 8, YELLOW).cut().r(1, -2, 7, 1, WHITE)
    return s.flat().finish()


def el(f):
    """Taragi kavrayan el; tarak ile govdenin ustune biner."""
    s = Sheet(20, 20)
    s.e(0, 0, 7, 6, FLESH).cut()
    for i in range(3): s.r(-6, -4 + i * 3, 9, 2, FLESH_LIGHT).r(-6, -2 + i * 3, 9, 1, FLESH_DARK)
    return s.flat().finish()


def tarak(f):
    """Kutsal bit taragi: pembe plastik, tuvalet fircasi sapi, koli bandi. 1: gecmisteki gorkemli hali."""
    s = Sheet(58, 128)
    if f == 0:
        s.r(-3, -10, 6, 66, WOOD).cut().e(0, 57, 5, 5, RED).cut()
        s.r(-24, -52, 48, 14, PINK).cut()
        s.text(0, -49, "BIT-O", WHITE).flat()
        for i in range(12):
            x = -23 + i * 4
            if i == 7: continue
            bend = {3: 3, 9: -3}.get(i, 0)
            s.l(x, -39, x + bend, -20 - (6 if i == 4 else 0), PINK, 2)
        s.cut()
        s.r(-6, -40, 12, 34, "d9c49a").cut()
        for y in (-34, -26, -18, -10): s.l(-6, y, 5, y - 3, "b89f6c")
        s.flat()
        louse(s, 17, -26); s.r(-20, -30, 5, 2, SNOT).flat()
        s.r(-4, 20, 8, 4, STEEL).cut()
    else:
        s.r(-3, -36, 6, 86, "e9c65a").cut().e(0, 53, 6, 6, "39c8ff").cut()
        s.p([(-26, -44), (-20, -58), (20, -58), (26, -44), (22, -38), (-22, -38)], "f7e08a").cut()
        s.e(0, -48, 5, 5, "39c8ff").cut()
        for i in range(9): s.p([(-22 + i * 5, -39), (-18 + i * 5, -39), (-20 + i * 5, -14 - abs(i - 4) * 2)], STEEL)
        s.cut()
        s.p([(-13, -10), (13, -10), (6, -4), (-6, -4)], "f7e08a").cut()
    return s.finish()


def kahraman(f):
    """Eski hayati: cene kaslari olan bir efsane. 0 durus, 1 kesis, 2 diz cokus."""
    s = Sheet(120, 116); skin, hair, plate = "e8b184", "3a2520", "56607e"
    if f == 2:
        s.p([(-14, -8), (8, -10), (30, 48), (-34, 50)], "a8322c").cut()
        s.l(-4, 26, -20, 34, plate, 11).l(-20, 34, -18, 48, plate, 10).l(8, 28, 22, 44, plate, 11).cut()
        s.p([(-18, -6), (14, -8), (11, 26), (-12, 26)], plate).cut()
        s.l(12, 0, 24, 14, skin, 8).l(24, 14, 34, 6, skin, 7).cut()
        s.e(-6, -16, 11, 12, skin).cut()
        s.p([(-19, -20), (-8, -32), (8, -26), (7, -16), (-4, -20), (-12, -6), (-22, 4)], hair).cut()
        s.r(-1, -14, 6, 2, INK).r(5, -10, 2, 7, "8fe3ff").flat()
        return s.finish()
    lean = 14 if f == 1 else 0
    wind = [(-18, -22), (10, -22), (4, 20), (-20, 38), (-34, 30), (-54, 36), (-46, 8)] if f == 0 else [(-10, -20), (12, -20), (-10, 14), (-36, 18), (-56, 6), (-40, -6)]
    s.p(wind, "a8322c").cut()
    if f == 0:
        s.l(-7, 18, -13, 50, plate, 11).l(8, 18, 14, 50, plate, 11).cut().r(-21, 46, 15, 7, INK).r(8, 46, 16, 7, INK).cut()
    else:
        s.l(-4, 18, -34, 40, plate, 11).l(8, 18, 30, 30, plate, 11).l(30, 30, 30, 48, plate, 10).cut().r(-43, 38, 13, 7, INK).r(25, 46, 16, 7, INK).cut()
    s.p([(-21 + lean, -22), (21 + lean, -22), (11 + lean * .4, 20), (-10 + lean * .4, 20)], plate).cut()
    s.r(-9 + lean * .4, 15, 20, 4, "e9c65a").text(1 + lean * .6, -10, "BIT", "e9c65a").flat()
    s.l(-19 + lean, -16, -29 + lean, 4, skin, 9).l(-29 + lean, 4, -20 + lean, 14, skin, 8).cut()
    s.l(19 + lean, -16, 31 + lean * .6, -4, skin, 9).l(31 + lean * .6, -4, 40 + lean * .4, -14, skin, 8).cut()
    s.p([(-20 + lean, -44), (-34, -30), (-28, -22), (-10 + lean, -26)], hair).cut()
    s.p([(-11 + lean, -50), (11 + lean, -50), (13 + lean, -32), (6 + lean, -23), (-6 + lean, -23), (-12 + lean, -32)], skin).cut()
    s.p([(-15 + lean, -40), (-13 + lean, -54), (4 + lean, -57), (15 + lean, -49), (12 + lean, -44), (-6 + lean, -46)], hair).cut()
    s.r(-7 + lean, -41, 6, 2, INK).r(3 + lean, -41, 7, 2, INK).r(-5 + lean, -39, 3, 2, "39c8ff").r(5 + lean, -39, 3, 2, "39c8ff")
    s.r(-3 + lean, -29, 9, 2, INK).r(1 + lean, -26, 1, 2, "b9835c").flat()
    return s.finish()


def dev_bit(f):
    """Dev bas biti. 0-1 yurur, 2 korkar, 3 aglar."""
    s = Sheet(84, 72); k = [2, -2, 0, 0][f]; c, d = "b98a4a", "8a5a3a"
    for side in (-1, 1):
        for i in range(3):
            up = k * (1 if i % 2 else -1) * side
            s.l(side * 14, -2 + i * 7, side * 28, -8 + i * 10 + up, d, 4).l(side * 28, -8 + i * 10 + up, side * 33, 10 + i * 8 + up, d, 4)
    s.cut()
    s.e(0, 12, 22, 20, c).cut()
    for y in (4, 12, 20): s.l(-17, y, 17, y, d, 2)
    s.e(4, 14, 8, 8, "c9483d").flat()
    s.e(0, -13, 17, 13, c).cut()
    s.l(-8, -24, -13, -33, d, 3).l(8, -24, 13, -33, d, 3).cut()
    if f < 2:
        for side in (-1, 1): s.e(side * 7, -15, 5, 5, INK).e(side * 7, -15, 4, 4, "ffe05a").r(side * 7 - 1, -17, 2, 5, INK).l(side * 2, -20, side * 13, -24, INK, 2)
        s.p([(-9, -8), (9, -8), (6, -2), (3, -6), (0, -1), (-3, -6), (-6, -2)], INK)
    else:
        for side in (-1, 1):
            s.e(side * 7, -15, 6, 6, INK).e(side * 7, -15, 5, 5, WHITE).e(side * 7, -13 if f == 3 else -15, 2, 2, INK)
            if f == 3: s.r(side * 9, -9, 3, 9, "8fe3ff")
        s.e(0, -5, 4, 2 if f == 3 else 4, INK)
    s.flat()
    return s.finish()


SHEETS = {"bittekin": (bittekin, 16), "bittekin_el": (el, 1), "bittekin_tarak": (tarak, 2), "bittekin_kahraman": (kahraman, 3), "dev_bit": (dev_bit, 4), "bittekin_yakin": (yakin, 2), "usta": (usta, 2), "terlik": (terlik, 1)}
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "bittekin")

if __name__ == "__main__":
    os.makedirs(ROOT, exist_ok=True)
    for name, (draw, count) in SHEETS.items():
        cells = [draw(f) for f in range(count)]
        w, h = cells[0].size
        strip = Image.new("RGBA", (w * count, h))
        for f, im in enumerate(cells):
            strip.paste(im, (f * w, 0))
        strip.save(os.path.join(ROOT, name + ".png"))
        print(name, w, h, count)
