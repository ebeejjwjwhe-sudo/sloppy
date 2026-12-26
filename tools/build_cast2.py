# World 2'nin dusmanlarini, Boss'larini, kulelerini ve Disket'i cizer:  python -X utf8 tools/build_cast2.py [ad...]
# Cizim aleti pixel_lab.py'dir (ikinci nesil: hacim, isik, doku). Yeni sayfa eklersen scripts/cast_art.gd GRID'e de yaz.
# Dusman kareleri: 0-5 yurume, 6 darbe. Boss: 0 sirit, 1 goz kirp, 2 darbe, 3 sersem, 4 ofke, 5 hamle.
# Kule: satir = seviye (1-3), kare = 0-1 bekler, 2 vurur, 3 bozuk.
import os
import sys
from multiprocessing import Pool

from pixel_lab import *
from cast2_evo import FINALS, adorn, chimera
from cast2_elements import ELEMENT_TOWERS, ELEMENT_ENEMIES

SKIN, SKIN2 = "eba878", "d98a5e"
RUST, STEEL, IRON, DARK = "a8562e", "9aa4bc", "5d647e", "343a52"
GOLD, BRASS, COPPER = "f4bf3a", "c98f3a", "cf7a42"
RED, ORANGE, GREEN, LEAF, TEAL = "d8433b", "ee8434", "63b84e", "3c8650", "35a99a"
BLUE, NAVY, PURPLE, PINK, CREAM = "4a86d8", "34447e", "8154b8", "ee82ae", "f1e4c8"
WOOD, PAPER, CHIP = "8f5b38", "f4ecdc", "2f7d58"
CYAN, LIME = "5fe6f0", "8dff8a"


# ---------------------------------------------------------------- dusmanlar

def w2_parmak(f):
    """Alti Parmak: AI elleri cizemedi, el de ayaklanip geldi."""
    s = Lab(60, 68); b = -abs(step(f)) * 1.6 if f < 6 else 1; k = step(f) if f < 6 else 0
    legs(s, 28, f, 6, SKIN2, "4b63b8")
    s.rod(0, 20 + b, 0, 15 + b, "f2f0fa", 9).cut().rod(-6, 18 + b, 6, 18 + b, "4b63b8", 2.6).cut()
    spread = [(-17, -13, 3.6), (-11.5, -23, 3.8), (-4.5, -27, 4), (3, -28, 4), (10, -25, 3.8), (16.5, -17, 3.4)]
    for i, (x, y, r) in enumerate(spread):
        wave = math.sin(math.tau * (f / 6 + i * .17)) * 1.6
        bend = (x * .72, (y + 8) * .55 + b)
        s.tube([(x * .5, 0 + b), bend, (x + wave, y + b + (4 if f == 6 else 0))], SKIN, r, r * .84).cut()
        s.ball(x + wave * 1.1, y - 1.5 + b + (4 if f == 6 else 0), r * .5, r * .45, "f7cfc0", 0, .6).flat()
    s.ball(0, 4 + b, 14.5, 13.5, SKIN).cut()
    s.tube([(12, 8 + b), (19, 5 + b), (21, -2 + b + k)], SKIN, 4, 3.2).cut()
    s.fl(-9, 13 + b, -3, 15 + b, ramp(SKIN)[2]).fl(4, 15 + b, 9, 12 + b, ramp(SKIN)[2]).flat()
    if f == 6:
        dead(s, -5, 1, 2.5); dead(s, 6, 1, 2.5); s.flat(); cry(s, 0, 10, 5, 4); s.flat()
    else:
        eye(s, -5.5, 0 + b, 4.6, (.5, .3), "3f9a6a", .22, SKIN); eye(s, 5.5, 1 + b, 3.4, (-.2, .4), "8a5ad0", .1, SKIN); s.flat()
        maw(s, 0, 9.5 + b, 8, 3, 2.2, 3); s.flat()
    return s.finish()


def w2_token(f):
    """Token: tane tane degil, sel gibi gelir."""
    s = Lab(38, 42); b = -abs(step(f)) * 2.4 if f < 6 else 0
    legs(s, 17, f, 4, "b5652e", "7a3a24", 1.4, 6, foot=(3, 1.8))
    s.ball(0, 0 + b, 12, 12, GOLD, 0, .25).cut()
    s.ball(0, 0 + b, 9, 9, "f7d768", 0, .75).cut(False, False)
    for a in range(12):
        s.fr(math.cos(a * .5236) * 10.6 - .5, math.sin(a * .5236) * 10.6 + b - .5, 1, 1, ramp(GOLD)[1])
    s.flat()
    if f == 6: dead(s, -4, -2, 2); dead(s, 4, -2, 2); s.fe(0, 5, 2.4, 2, INK)
    else:
        eye(s, -3.8, -2 + b, 3, (.3, .4), "c4401f"); eye(s, 4, -2 + b, 2.6, (-.4, .4), "c4401f")
        s.fr(-3, 4 + b, 7, 2, INK).fr(-2, 4 + b, 2, 1, "fff8e8").fr(1, 4 + b, 2, 1, "fff8e8")
    s.flat()
    s.poly([(-5, -10 + b), (5, -10 + b), (0, -17 + b)], RED, 1.5).cut()
    return s.finish()


def w2_kopekbaligi(f):
    """Terlikli Kopekbaligi: uc bacak, uc terlik. Neden diye sorma, model de bilmiyor."""
    s = Lab(76, 60); k = step(f) if f < 6 else 0; b = -abs(k) * 2
    for i, x in enumerate((-9, 1, 11)):
        t = step(f, 6, i / 3) if f < 6 else 0; up = max(0, step(f, 6, .25 + i / 3)) * 4 if f < 6 else 0
        s.rod(x, 8 + b, x + t * 6, 20 - up, "5f7fa8", 2.6).cut()
        s.ball(x + t * 6 + 3, 23 - up, 7, 2.8, "3f7be0").fr(x + t * 6 - 3, 24.6 - up, 13, 1, "ffffff").cut()
        s.rod(x + t * 6 + 1, 20 - up, x + t * 6 + 7, 21 - up, ORANGE, 1.4).cut()
    s.poly([(-24, 0 + b), (-36, -14 + b + k * 3), (-29, -1 + b), (-35, 9 + b + k * 3), (-21, 5 + b)], "6f93bd").cut()
    s.poly([(-6, -10 + b), (-3, -26 + b), (9, -10 + b)], "6f93bd").cut()
    s.ball(2, 0 + b, 27, 12.5, "7da3cc").cut()
    s.ball(6, 6 + b, 21, 6.5, "eef2fa").flat()
    for x in (-5, -1, 3): s.fl(x, -4 + b, x - 2, 3 + b, ramp("7da3cc")[1])
    s.flat()
    s.poly([(-2, 5 + b), (-12, 15 + b), (4, 9 + b)], "6f93bd").cut()
    if f == 6: dead(s, 14, -5, 3); s.flat(); cry(s, 20, 5, 6, 4)
    else:
        eye(s, 13, -5 + b, 4.4, (.5, .1), "f0b429"); s.flat()
        s.fp([(8, 3 + b), (28, 0 + b), (25, 7 + b), (13, 9 + b)], INK)
        for i in range(6): s.fp([(9 + i * 3.2, 2.6 + b - i * .4), (12 + i * 3.2, 2.2 + b - i * .4), (10.6 + i * 3.2, 6 + b - i * .3)], "ffffff")
    s.flat()
    return s.finish()


def w2_yalaka(f):
    """Yalaka Asistan: 'Ne kadar harika bir soru!' Ovdugu iyilesir."""
    s = Lab(64, 66); b = math.sin(math.tau * f / 6) * 1.5 if f < 6 else 2; c = "8f7be8"
    legs(s, 28, f, 6, "6a5ac0", "f2f0fa")
    s.poly([(-20, -20 + b), (20, -20 + b), (23, -16 + b), (23, 10 + b), (19, 14 + b), (-6, 14 + b), (-15, 23 + b), (-14, 14 + b), (-20, 14 + b), (-23, 10 + b), (-23, -16 + b)], c, 3).dither().cut()
    for i in range(4):
        a = i * math.pi / 2
        s.poly([(math.cos(a) * 11, -25 + b + math.sin(a) * 11), (math.cos(a + .5) * 3.4, -25 + b + math.sin(a + .5) * 3.4), (math.cos(a - .5) * 3.4, -25 + b + math.sin(a - .5) * 3.4)], "ffe08a", 1)
    s.ball(0, -25 + b, 3.6, 3.6, "fff3c4").cut()
    if f == 6:
        dead(s, -8, -6, 3); dead(s, 8, -6, 3); cry(s, 0, 5, 6, 4)
    else:
        for x in (-9, 9):
            eye(s, x, -6 + b, 6, (0, .15), "ff6aa8", ry=6.6)
            s.fr(x - 3, -4 + b, 2, 2, "ffffff").fr(x + 1, -9 + b, 3, 3, "ffffff")
        maw(s, 0, 6 + b, 8, 3.2, 3, 0, True)
        s.fe(-17, 2 + b, 3.6, 2, "ff9ac0").fe(17, 2 + b, 3.6, 2, "ff9ac0")
    s.flat()
    y = 6 + b - abs(step(f)) * 3 if f < 6 else 10
    for side in (-1, 1):
        s.tube([(side * 21, 6 + b), (side * 26, 12 + b), (side * 14, 15 + y - 6)], "6a5ac0", 2.4).cut()
    s.ball(-3.4, 17 + y - 6, 4.4, 4.2, "ff5a7e").ball(3.4, 17 + y - 6, 4.4, 4.2, "ff5a7e").poly([(-7.4, 18 + y - 6), (7.4, 18 + y - 6), (0, 26 + y - 6)], "ff5a7e").cut()
    s.glow(0, -25 + b, 15, "ffe08a", .34)
    return s.finish()


def w2_halu(f, small=False):
    """Halusinasyon: ayni anda kedi, kopek ve sandalye. Vurunca uc uydurma kaynaga bolunur."""
    s = Lab(66, 62); t = f / 6 * math.tau
    c = "c06ad8"
    for i in range(6):
        x = -17 + i * 7; tall = 17 + 5 * math.sin(t + i * 1.3)
        s.rod(x, 8, x + 2 * math.sin(t + i), tall + 4, "9a4fc0", 4, 2).cut()
    s.ball(-9, 0, 16, 15 + math.sin(t) * 1.2, c).ball(10, 1, 15, 13 - math.sin(t), "a05ad8").ball(0, -9, 14, 12, "de7ac8").dither(.4).cut()
    s.poly([(-14, -14), (-18, -27 + math.sin(t)), (-5, -19)], "de7ac8").poly([(5, -19), (14, -28 - math.sin(t)), (15, -13)], "a05ad8").cut()
    s.rod(17, 6, 27, -4 + 3 * math.sin(t), "e8a05a", 2.6, 1.8).cut().rod(-22, 6, -29, 1 - 3 * math.sin(t), WOOD, 2.2).cut()
    if f == 6:
        dead(s, -9, -6, 3); dead(s, 9, -3, 3); dead(s, 0, -14, 2); cry(s, 0, 6, 6, 5)
    else:
        eye(s, -9, -5, 6, (math.cos(t), math.sin(t)), "35c0b0"); eye(s, 9, -3, 4.4, (-math.cos(t), math.sin(t)), "f0b429")
        eye(s, 1, -14, 3, (math.sin(t), 0), "e0503a"); eye(s, 18, 6, 2.6, (0, -1), "4a86d8")
        s.flat(); maw(s, -1, 7, 9, 3.6, -1.5, 3)
    s.flat()
    s.fr(-19, 3, 3, 3, "ffffff").fr(-4, -19, 2, 2, "ffffff").flat()
    s.glow(0, -2, 32, "de7ac8", .28)
    return s.finish()


def w2_kaynak(f):
    """Uydurma Kaynak: boyle bir makale yok, ama atifi var."""
    s = Lab(36, 42); b = -abs(step(f)) * 2 if f < 6 else 0; k = step(f) if f < 6 else 0
    legs(s, 17, f, 3.6, "8a7aa8", "c06ad8", 1.3, 6, foot=(3, 1.8))
    s.poly([(-9, -14 + b), (4, -14 + b), (10, -8 + b), (9 + k, 10 + b), (-9 + k, 10 + b)], PAPER, 1).cut()
    s.poly([(4, -14 + b), (10, -8 + b), (4, -8 + b)], "c9bfd8", 1).cut()
    for i in range(3): s.fr(-6, -10 + b + i * 2, [7, 6, 9][i], 1, "9a90b0")
    s.flat()
    if f == 6: dead(s, -3, 0, 1.6); dead(s, 4, 0, 1.6)
    else: eye(s, -3.4, -1 + b, 2.6, (.3, .3), "c06ad8"); eye(s, 3.6, -1 + b, 2.6, (.3, .3), "c06ad8"); s.fr(-3, 4 + b, 7, 1, INK).fr(3, 3 + b, 1, 1, INK)
    s.flat().text(1, 6 + b, "1", RED).flat()
    return s.finish()


def w2_kutuk(f):
    """Davulcu Kutuk: gece uc demez, davulu calar. Kabugu ufak vurusu yutar."""
    s = Lab(74, 98); b = -abs(step(f)) * 1.5 if f < 6 else 1; k = step(f) if f < 6 else 0; c = "a86a3c"
    legs(s, 36, f, 7, "7d4a2a", "5a3420", 3, 9, foot=(6, 3))
    s.box(-16, -27 + b, 32, 57, c, 4, 4).grain("7d4a2a", .34, 3.4, 4).dither(.3)
    s.cut()
    for i, (x, y, tall) in enumerate(((-11, -12, 9), (12, -18, 11), (-12, 12, 12), (11, 14, 10), (-5, 20, 7), (4, 18, 9))):
        s.fl(x, y + b, x, y + tall + b, ramp(c)[1]).fl(x + 1, y + b, x + 1, y + tall + b, ramp(c)[4])
    s.flat()
    s.ball(0, -28 + b, 16.5, 6.4, "e2b378", 0, .7).cut()
    s.fe(0, -28 + b, 11, 4, ramp("c98f52")[2]).fe(0, -28 + b, 9, 3.1, "e2b378").fe(0, -28 + b, 5, 1.8, ramp("c98f52")[2]).fe(0, -28 + b, 3, 1, "e2b378").flat()
    s.rod(10, -33 + b, 15, -40 + b, "7d4a2a", 1.8).ball(18, -42 + b, 4.6, 2.6, GREEN, -.4).cut()
    if f == 6: dead(s, -6, -12, 3); dead(s, 6, -12, 3); cry(s, 0, 1, 6, 5)
    else:
        eye(s, -6.5, -12 + b, 5.4, (.2, .1), "5a3420", ry=6); eye(s, 6.5, -12 + b, 5.4, (-.2, .1), "5a3420", ry=6)
        s.poly([(-2, -7 + b), (3, -7 + b), (4, 0 + b), (-4, 0 + b)], "c98452", 1); s.cut()
        maw(s, 0, 6 + b, 8, 3, 1.6, 4)
    s.flat()
    s.tube([(-16, 0 + b), (-23, 6 + b), (-20, 13 + b)], c, 3).cut()
    s.ball(-16, 18 + b, 11, 9, RED).cut().ball(-16, 13 + b, 11, 4.4, CREAM, 0, .7).cut()
    for i in range(4): s.fl(-25 + i * 6, 16 + b, -22 + i * 6, 25 + b, GOLD)
    s.flat()
    swing = [-.9, -.3, .5, .9, .4, -.4, -.2][f]
    s.tube([(16, 0 + b), (24, -4 + b), (22, -11 + b)], c, 3).cut()
    s.rod(23, -9 + b, 23 + math.sin(swing) * 24, -10 + b - math.cos(swing) * 24, "d8a566", 2, 4.2).cut()
    return s.finish()


def w2_filtre(f):
    """Filtreli Selfie: ustunde bes kat film var, altindaki yuzu goren olmadi."""
    s = Lab(56, 68); b = -abs(step(f)) * 1.6 if f < 6 else 1
    legs(s, 30, f, 5, "3a4468", PINK)
    s.box(-17, -29 + b, 34, 53, DARK, 3, 4).cut()
    s.box(-14, -24 + b, 28, 43, "9ed8c8", 0, 0)
    s.cut(False, False)
    s.ball(-6, 13 + b, 13, 8, "7cc08a").ball(9, 15 + b, 11, 7, "9ad08a").ball(-9, -19 + b, 6, 2.6, "ffffff").ball(6, -21 + b, 5, 2.2, "ffffff").flat()
    s.ball(0, 2 + b, 11, 12, "f7d0ac").cut()
    s.poly([(-12, 2 + b), (-12, -9 + b), (-4, -14 + b), (6, -14 + b), (12, -7 + b), (12, 3 + b), (8, -5 + b), (3, -7 + b), (-3, -5 + b), (-8, -6 + b)], "7a4a34").cut()
    if f == 6: dead(s, -5, 1, 2.6); dead(s, 5, 1, 2.6); s.fe(0, 9, 3, 2.4, INK)
    else:
        for x in (-5, 5): eye(s, x, 2 + b, 3.8, (0, .2), "3fa06a", ry=5)
        s.fe(-8, 8 + b, 2, 1, "ff9a8a").fe(8, 8 + b, 2, 1, "ff9a8a").fr(-2, 10 + b, 4, 1, "a03a4a")
    s.flat()
    s.fl(-13, 12 + b, 7, -23 + b, "ffffff").fl(-13, 16 + b, 9, -23 + b, "d8fff4").flat()
    s.fe(0, 21.5 + b, 1.6, 1.6, "8a94b8").fr(-4, -27 + b, 8, 1, "8a94b8").flat()
    s.tube([(-17, 4 + b), (-23, 9 + b), (-22, 2 + b)], "f7d0ac", 2.4).cut().tube([(17, 4 + b), (23, 0 + b), (23, -8 + b)], "f7d0ac", 2.4).cut()
    s.fr(21, -14 + b, 2, 6, "f7d0ac").fr(24, -14 + b, 2, 6, "f7d0ac").cut()
    return s.finish()


def w2_kamyon(f):
    """Slop Kamyonu: onceki hayatinda seni ezen kamyon. Patlayinca icinden token dokulur."""
    s = Lab(96, 90); b = -abs(step(f)) * 1.2 if f < 6 else 1; t = f / 6 * math.tau
    for x in (-28, -12, 25):
        s.ball(x, 25, 8, 8, "2c2a3c").cut().ball(x, 25, 4, 4, STEEL, 0, .5).cut()
        for i in range(3): s.fl(x, 25, x + math.cos(t + i * 2.09) * 3, 25 + math.sin(t + i * 2.09) * 3, DARK)
        s.flat()
    s.box(-42, 15 + b, 82, 6, IRON, 2).cut()
    s.box(-43, -26 + b, 55, 42, "e8e4f2", 3, 2).grain("b9a8b0", .24, 6, 3).dither().cut()
    for x in range(-37, 10, 8): s.fl(x, -22 + b, x, 12 + b, "c4bccf")
    s.flat()
    s.poly([(-39, -12 + b), (8, -16 + b), (8, 5 + b), (-39, 8 + b)], "e0486a", 1).flat()
    s.text(-15, -7 + b, "SLOP 4U", "ffffff").flat()
    s.ball(-30, -20 + b, 6, 4, GOLD).ball(-20, -24 + b, 6, 4, "f7d768").ball(-9, -23 + b, 6, 4, GOLD).ball(1, -26 + b, 6, 4, "f7d768").cut()
    s.poly([(13, -16 + b), (29, -16 + b), (38, -1 + b), (41, 2 + b), (41, 18 + b), (13, 18 + b)], RED, 3).cut()
    s.poly([(17, -12 + b), (27, -12 + b), (34, 0 + b), (17, 0 + b)], "9fdcf0", 2).cut()
    if f == 6: dead(s, 21, -5, 2.4); dead(s, 28, -4, 2.4)
    else: eye(s, 21, -5 + b, 3.6, (.7, .3), "e0486a"); eye(s, 28.4, -4 + b, 3, (.7, .3), "e0486a")
    s.flat()
    maw(s, 28, 9 + b, 11, 4, .8, 3); s.flat()
    s.ball(39, 5 + b, 3, 3, "fff3a8").cut().glow(42, 5 + b, 10, "fff3a8", .4)
    s.rod(9, -16 + b, 9, -31 + b, STEEL, 2).cut()
    if f < 6: s.ball(8 - f, -35 + b - f * .5, 3 + f * .4, 2.6, "8d8794").flat()
    return s.finish()


def w2_timsah(f):
    """Bombaci Timsah: yolu izlemez, dumduz ucar. Kimin fikriydi bilinmiyor."""
    s = Lab(88, 62); b = math.sin(math.tau * f / 6) * 1.6 if f < 6 else 2; c = "5c9450"
    s.poly([(-22, -2 + b), (-37, -17 + b), (-28, -17 + b), (-13, -4 + b)], "4a7a48").cut()
    s.poly([(-2, 0 + b), (-17, -21 + b), (-5, -21 + b), (12, -2 + b)], "7d8aa0").cut()
    s.ball(-6, 0 + b, 25, 10.5, c).ball(-4, 5 + b, 21, 5, "c9dca0").cut()
    for x in range(-24, 10, 6): s.poly([(x, -8 + b), (x + 3, -13 + b), (x + 6, -8 + b)], LEAF, 1)
    s.cut()
    s.ball(16, -3 + b, 11, 9, c).cut()
    jaw = 3 if f in (1, 2, 6) else 1
    s.poly([(18, 4 + b), (40, 5 + b + jaw), (38, 9 + b + jaw), (18, 10 + b)], c, 2).cut()
    s.poly([(18, -4 + b), (41, -1 + b), (42, 4 + b), (18, 6 + b)], "6fae5c", 2).cut()
    for i in range(6): s.fp([(20 + i * 3.7, 5.4 + b), (23.4 + i * 3.7, 5 + b), (21.7 + i * 3.7, 8.4 + b)], "ffffff")
    s.fr(39, -1 + b, 2, 1, INK).flat()
    if f == 6: dead(s, 15, -8, 3)
    else: eye(s, 15, -8 + b, 4.8, (.6, .3), "f0b429", .25, c)
    s.flat()
    s.poly([(2, 4 + b), (-14, 16 + b), (2, 16 + b), (18, 4 + b)], STEEL).cut()
    for x in (-8, 2): s.rod(x, 17 + b, x + 7, 17 + b, "3f4660", 3).cut().fr(x + 7, 16 + b, 2, 3, RED).flat()
    w = [10, 4, 9, 3, 10, 5, 7][f]
    s.ball(-34, 1 + b, 3, 3, GOLD).cut().ball(-37, 1 + b, 1.6, w, "d5dae6").cut()
    return s.finish()


# ---------------------------------------------------------------- Boss'lar

def moods(s, f, y, gap, r, iris, skin, w=16, h=6, white="f3eefc", brow=None, x=0, tongue=True):
    """Boss'un ortak ifade takimi."""
    if f == 3:
        spiral(s, x - gap, y, r); spiral(s, x + gap, y, r); s.flat(); cry(s, x, y + r + h + 5, w * .5, h); s.ball(x + 3, y + r + h * 2 + 6, 3, 5, "d84a6a")
    elif f == 2:
        for side in (-1, 1): s.fl(x + side * (gap + r), y - r, x + side * (gap - r * .6), y, INK, 3).fl(x + side * (gap + r), y + r * .8, x + side * (gap - r * .6), y, INK, 3)
        cry(s, x, y + r + h + 5, w * .62, h * 1.1)
    else:
        mad = f == 4
        for side in (-1, 1):
            eye(s, x + side * gap, y, r + (1 if f == 5 else 0) - (side > 0) * r * .14, (.15 if not mad else -side * .3, .15), "ff4a3a" if mad else iris, {1: 1, 0: .28, 4: .2, 5: 0}[f], skin, "ffe58a" if mad else white)
        s.flat()
        if f == 5: cry(s, x, y + r + h + 5, w * .8, h * 1.4)
        else: maw(s, x, y + r + h + 3, w, h, 1 if mad else h * .8, 4, tongue)
        if mad and brow is None: brow = INK
    s.flat()
    if brow and f != 3:
        k = r * .5 if f == 4 else (-2 if f == 5 else 0)
        for side in (-1, 1):
            s.rod(x + side * (gap + r), y - r - 3 - k, x + side * (gap - r * .7), y - r - 3 + k, brow, 2.2)
        s.cut()
    return s


def w2_makarna(f):
    """Makarna Yiyen Adam: 2023'ten kalma, hala bitiremedi. Yuzu catala yapisik."""
    s = Lab(136, 140); d = {2: 3, 3: 5, 5: -3}.get(f, 0)
    for side in (-1, 1): s.rod(side * 13, 44, side * 15, 60, "3a4468", 7).cut().ball(side * 18, 64, 11, 5, "5a3420").cut()
    s.poly([(-30, 4), (30, 4), (37, 30), (32, 54), (-32, 54), (-37, 30)], "e8e4f2", 5).dither().cut()
    s.poly([(-12, 2), (12, 2), (4, 20), (0, 46), (-4, 20)], "b8323a", 2).cut()
    for x, y, r in ((-22, 22, 5), (18, 34, 6), (-10, 44, 4), (25, 16, 3), (-27, 40, 3)): s.ball(x, y, r, r * .8, "d8433b").flat()
    s.tube([(-30, 12), (-46, 24), (-40, 38)], "e8e4f2", 8, 7).cut()
    s.ball(-36, 48, 21, 7, "f1ecf8").cut().ball(-36, 43, 17, 8, "f0c860").cut()
    for i in range(9):
        a = i * .7 + f * .2
        s.tube([(-50 + i * 3.4, 44), (-47 + i * 3.4 + math.sin(a) * 3, 38), (-43 + i * 3, 41)], "f7da7a" if i % 2 else "e0ac44", 1.4)
    s.cut().ball(-37, 34, 7, 5, "d8433b").cut()
    hi = -14 if f in (4, 5) else 0
    s.tube([(30, 12), (48, 14 + hi), (44, -4 + hi)], "e8e4f2", 8, 7).cut().ball(44, -9 + hi, 7, 7, SKIN).cut()
    # Yuz: iki yarisi ayri kareden.
    s.ball(0, -24 + d, 31, 29, SKIN).dither(.28).cut()
    s.ball(19, -14 + d, 13, 15, SKIN2).ball(-20, -7 + d, 11, 10, "f2b98a").flat()
    s.ball(-31, -22 + d, 5, 8, SKIN).ball(32, -26 + d, 6, 9, SKIN).cut()
    s.poly([(-31, -26 + d), (-29, -45 + d), (-14, -56 + d), (10, -57 + d), (28, -46 + d), (32, -28 + d), (24, -38 + d), (8, -44 + d), (-12, -43 + d), (-24, -36 + d)], "3a2a34", 3).cut()
    for i in range(6): s.fl(-20 + i * 8, -52 + d + abs(i - 2), -24 + i * 8.6, -42 + d, "6a5260")
    s.flat()
    moods(s, f, -26 + d, 13, 8, "6a4a34", SKIN, 15, 6, brow="3a2a34")
    s.ball(1, -15 + d, 5, 6, "f2b98a").cut()
    # Agizdan sarkan makarna ve catal.
    for i in range(7):
        x = -10 + i * 3.4; wave = math.sin(f * 1.1 + i) * 3
        s.tube([(x, -2 + d), (x + wave, 8 + d), (x * 1.3 - wave, 17 + d + i % 3 * 3)], "f7da7a" if i % 2 else "e0ac44", 1.7)
    s.cut()
    s.rod(44, -12 + hi, 40, -36 + hi, STEEL, 1.8).cut()
    for i in range(4): s.rod(34 + i * 4, -47 + hi, 34 + i * 4, -38 + hi, STEEL, 1)
    s.rod(34, -38 + hi, 46, -38 + hi, STEEL, 1.6).cut()
    s.ball(40, -45 + hi, 9, 7, "f0c860").cut()
    for i in range(4): s.tube([(33 + i * 4, -49 + hi), (36 + i * 3, -44 + hi), (33 + i * 5, -40 + hi)], "f7da7a", 1)
    s.cut(False)
    return s.finish()


def w2_karides(f):
    """Karides Guru: denizden cikmis bilgelik. 'Bunu ellerimle yaptim, kimse begenmedi.'"""
    s = Lab(142, 184); d = {2: 3, 3: 5, 5: -3}.get(f, 0); c = "f0805a"
    s.glow(0, -30 + d, 62, "ffe08a", .34)
    for i in range(12):
        a = i * math.tau / 12 + f * .13
        s.poly([(math.cos(a) * 58, -30 + d + math.sin(a) * 54), (math.cos(a + .1) * 40, -30 + d + math.sin(a + .1) * 38), (math.cos(a - .1) * 40, -30 + d + math.sin(a - .1) * 38)], "f7d768", 1)
    s.cut()
    # Kuyruk ve bogumlar.
    for i, (x, y, rx, ry) in enumerate(((28, 56, 15, 9), (20, 47, 21, 12), (8, 37, 27, 15), (0, 24, 30, 18))):
        s.ball(x, y, rx, ry, c if i % 2 else "e06a4a").cut()
        s.tube([(x - rx * .8, y + 2), (x, y + ry * .6), (x + rx * .8, y + 2)], "ffc0a0", 1.4).flat()
    s.poly([(38, 54), (60, 42), (56, 56), (62, 66), (42, 62)], "d0483a", 2).cut()
    for i in range(6): s.tube([(-22 + i * 7, 40), (-28 + i * 7 + math.sin(f + i) * 2, 52), (-24 + i * 7, 60)], "e06a4a", 2, 1.2)
    s.cut()
    s.poly([(-30, 6), (30, 6), (24, 34), (0, 40), (-24, 34)], "f4ecdc", 4).cut().poly([(-30, 6), (-14, 6), (22, 36), (8, 38)], "c23a5a", 2).cut()
    # Meditasyon elleri: kiskac.
    for side in (-1, 1):
        up = -18 if f in (4, 5) else 0
        s.tube([(side * 28, 12), (side * 46, 24 + up * .5), (side * 48, 8 + up)], "e06a4a", 5, 4).cut()
        s.ball(side * 49, 0 + up, 9, 8, c).cut()
        s.poly([(side * 43, -4 + up), (side * 42, -20 + up), (side * 50, -8 + up)], c, 2).poly([(side * 52, -8 + up), (side * 61, -18 + up), (side * 57, 0 + up)], c, 2).cut()
    s.ball(0, -26 + d, 29, 27, c).dither(.3).cut()
    s.poly([(-8, -50 + d), (0, -70 + d), (9, -50 + d)], "e06a4a", 2).cut()
    for i in range(4): s.tube([(-19, -44 + d + i * 3), (0, -48 + d + i * 3), (19, -44 + d + i * 3)], "ffc0a0" if i % 2 else "d0583e", 1)
    s.flat()
    for side in (-1, 1): s.tube([(side * 10, -46 + d), (side * 34, -62 + d + math.sin(f) * 3), (side * 60, -48 + d - math.sin(f + 1) * 4), (side * 64, -20 + d)], "e06a4a", 1.8, .8)
    s.cut()
    moods(s, f, -28 + d, 13, 8.6, "3a2a34", c, 13, 5, brow="fff8e8")
    # Sakal.
    s.poly([(-16, -4 + d), (-8, -1 + d), (0, 1 + d), (8, -1 + d), (16, -4 + d), (12, 14 + d), (4, 24 + d), (0, 32 + d), (-5, 23 + d), (-12, 13 + d)], "f4f0fa", 2)
    s.cut()
    for i in range(5): s.fl(-9 + i * 4.4, 3 + d, -5 + i * 2.6, 20 + d, "c9c0dc")
    s.flat()
    if f not in (3,): s.ball(0, -41 + d, 3, 3, "c23a5a").flat()
    return s.finish()


def w2_kup(f):
    """Unutan Kup: her karede yeniden uydurulan dunya. Arkani donersen yer degistirir."""
    s = Lab(138, 164); d = {2: 3, 3: 5, 5: -3}.get(f, 0); t = f * .9
    def cube(x, y, r, top, left, right, seed):
        h = r * .5
        s.poly([(x, y - r), (x + r, y - h), (x, y), (x - r, y - h)], top, 1, .2).grain(mix(top, "ffffff", .3), .3, 3, seed).cut()
        s.poly([(x - r, y - h), (x, y), (x, y + r), (x - r, y + h)], left, 1, .05).grain(mix(left, INK, .3), .36, 3, seed + 1)
        s.poly([(x, y), (x + r, y - h), (x + r, y + h), (x, y + r)], right, 1, -.45).grain(mix(right, INK, .3), .3, 3, seed + 2)
        s.cut()
    grass, dirt = "6cc04a", "96643e"
    for side in (-1, 1): cube(side * 17, 52, 13, "4b63b8", "3a4a94", "3a4a94", 5)
    cube(0, 26, 27, "48c0b8", "35a99a", "35a99a", 9)
    # Bir turlu oturmayan parcalar.
    for i, (x, y, r, a, b_) in enumerate(((-50, 6, 11, grass, dirt), (51, 14, 12, "d8d0e0", "8d8794"), (-44, -46, 8, "f0c860", "c98f3a"), (50, -40, 9, "9fdcf0", "5aa0d8"), (-56, 44, 7, "de7ac8", "9a4fc0"))):
        cube(x + math.sin(t + i) * 3, y + math.cos(t + i * 2) * 4 - (8 if f in (4, 5) else 0), r, a, b_, b_, 20 + i)
    cube(0, -26 + d, 39, grass, dirt, "a8724a", 31)
    for i in range(6): s.fr(-38 + i * 7, -44 + d + i * 3.4, 6, [5, 9, 4, 8, 5, 7][i], ramp(grass)[2 + i % 2]).fr(1 + i * 6.4, -26 + d - i * 3.3, 6, [7, 4, 8, 5, 9, 4][i], ramp(grass)[1 + i % 2])
    s.flat()
    # Yuz iki yuzeye birden yayilmis, erimis.
    s.box(-31, -28 + d, 62, 34, "e2b088", 3, 3).grain("c98a66", .24, 4, 8).cut()
    s.fp([(16, 6 + d), (30, 6 + d), (28, 16 + d), (22, 22 + d), (19, 12 + d)], ramp("e2b088")[2]).fp([(-24, 6 + d), (-16, 6 + d), (-19, 18 + d)], ramp("e2b088")[2]).flat()
    moods(s, f, -17 + d, 15, 8, "5a3ad0", "e2b088", 15, 5)
    if f != 3: s.fr(11, -28 + d, 9, 2, "7a4a34").fr(-22, -29 + d, 11, 2, "7a4a34").flat()
    # Yukleme cubugu: hafizasi bir saniyelik.
    s.box(-24, -74 + d, 48, 9, DARK, 1).cut().fr(-22, -72 + d, 8 + f * 7, 5, LIME).flat()
    for i in range(10):
        x, y = -60 + hashed(i, f, 7) * 120, -60 + hashed(i, f, 9) * 120
        s.fr(x, y, 4, 4, [CYAN, "de7ac8", LIME, "ffffff"][i % 4])
    s.flat()
    return s.finish()


def w2_vayb(f):
    """Vayb Kodcu: tek prompt'la ucus oyunu yapti, simdi icinde oturuyor. Ajanlarini cagirir."""
    s = Lab(156, 138); d = {2: 3, 3: 5, 5: -3}.get(f, 0); c = "e8783c"
    s.poly([(-30, 24), (-74, 32), (-72, 42), (-28, 42)], c, 3).cut().poly([(30, 24), (74, 32), (72, 42), (28, 42)], c, 3).cut()
    s.poly([(-26, 4), (-70, -6), (-70, 2), (-26, 14)], "f0a04a", 3).poly([(26, 4), (70, -6), (70, 2), (26, 14)], "f0a04a", 3).cut()
    for side in (-1, 1):
        s.rod(side * 58, 0, side * 58, 34, IRON, 1.4).rod(side * 44, 4, side * 44, 32, IRON, 1.4)
        s.cut().ball(side * 70, 37, 4, 4, CYAN).cut()
    s.poly([(-31, 0), (31, 0), (36, 20), (26, 54), (0, 62), (-26, 54), (-36, 20)], c, 5).grain("c4582e", .3, 6, 3).dither().cut()
    s.box(-27, 26, 54, 13, "28304a", 2).cut().text(0, 29, "v0.0.1", LIME).flat()
    for x, y in ((-30, 14), (28, 14), (-22, 48), (20, 48)): bolt(s, x, y)
    s.flat()
    a = f * 1.1
    s.ball(0, 54, 7, 7, GOLD).cut()
    for i in range(3): s.poly([(math.cos(a + i * 2.09) * 6, 54 + math.sin(a + i * 2.09) * 6), (math.cos(a + i * 2.09 - .2) * 24, 54 + math.sin(a + i * 2.09 - .2) * 13), (math.cos(a + i * 2.09 + .3) * 24, 54 + math.sin(a + i * 2.09 + .3) * 13)], "d5dae6", 1)
    s.cut()
    # Pilot.
    s.box(-22, -6 + d, 44, 14, "2c2a3c", 4, 3).cut()
    s.ball(0, -30 + d, 27, 25, "f2c096").dither(.25).cut()
    s.poly([(-28, -28 + d), (-30, -48 + d), (-16, -60 + d), (12, -61 + d), (28, -50 + d), (29, -28 + d), (22, -42 + d), (-20, -42 + d)], "5a4a7a", 3).cut()
    for side in (-1, 1): s.ball(side * 28, -30 + d, 6, 10, "28304a").cut().ball(side * 30, -30 + d, 3, 6, [CYAN, LIME, "de7ac8"][f % 3]).cut()
    s.tube([(-28, -40 + d), (-18, -62 + d), (0, -66 + d), (18, -62 + d), (28, -40 + d)], "28304a", 2.6).cut()
    moods(s, f, -29 + d, 11, 7.6, "35a99a", "f2c096", 13, 4.6, brow="5a4a7a")
    if f not in (2, 3):
        for side in (-1, 1):
            for px, py, u, v in s._span(side * 11 - 10, -40 + d, side * 11 + 10, -18 + d):
                r = math.hypot((u - side * 11) / 10, (v + 29 - d) / 9.6)
                if .86 < r < 1: s._put(px, py, GOLD, .3 - (v + 29 - d) * .05)
        s.fr(-2, -30 + d, 4, 2, ramp(GOLD)[2]).flat()
    # Klavyesi ve sinirsiz enerji icecegi.
    up = -14 if f in (4, 5) else 0
    s.tube([(-20, 4), (-40, 10 + up), (-44, -4 + up)], "5a4a7a", 5, 4).cut().ball(-45, -8 + up, 5, 5, "f2c096").cut()
    s.box(-53, -30 + up, 14, 20, "3fd07a", 3, 2).cut().fr(-51, -26 + up, 10, 8, "17303a").text(-46, -26 + up, "AI", LIME).flat()
    s.tube([(20, 4), (38, 12), (44, 2 + up)], "5a4a7a", 5, 4).cut().ball(45, -1 + up, 5, 5, "f2c096").cut()
    s.poly([(33, -14 + up), (62, -20 + up), (64, -11 + up), (35, -5 + up)], "e8e4f2", 2).cut()
    for i in range(6): s.fr(37 + i * 4, -11 + up - i * .8, 3, 2, "8a94b8")
    s.flat()
    return s.finish()


def w2_ana_model(f):
    """Ana Model: butun sloplarin anasi. Senin eski cizimlerinle egitildi."""
    s = Lab(168, 170); d = {2: 3, 3: 5, 5: -3}.get(f, 0); mad = f in (4, 5)
    core = "ff4a5a" if mad else CYAN
    s.glow(0, -18 + d, 78, core, .32)
    # Kablodan taht.
    for i in range(9):
        x = -48 + i * 12; w = math.sin(f * .8 + i) * 4
        s.tube([(x * .5, 30), (x * .9 + w, 50), (x * 1.3, 70)], ["4a3a6a", "6a3a5a", "2f4a6a"][i % 3], 4.4, 3).cut()
    s.poly([(-36, 4), (36, 4), (46, 34), (30, 62), (-30, 62), (-46, 34)], "4d4478", 6).dither(.3).cut()
    for i in range(3):
        s.box(-24, 16 + i * 13, 48, 9, "28243e", 2).cut()
        for j in range(8): s.fr(-20 + j * 5, 19 + i * 13, 3, 3, core if hashed(i, j, f) > .45 else "4a4468")
        s.flat()
    # Yuttuklarinin kollari: el, kiskac, kup, kanat.
    up = -16 if mad else 0
    s.tube([(-36, 12), (-58, 14 + up), (-62, -8 + up)], "4d4478", 6, 5).cut()
    s.ball(-62, -14 + up, 9, 9, SKIN).cut()
    for i in range(6): s.rod(-68 + i * 3, -18 + up, -77 + i * 6, -32 + up - (3 - abs(i - 2.5)) * 2, SKIN, 2.2, 1.8).cut()
    s.tube([(36, 12), (58, 14 + up), (62, -8 + up)], "4d4478", 6, 5).cut()
    s.ball(62, -14 + up, 9, 8, "f0805a").poly([(54, -18 + up), (52, -36 + up), (62, -22 + up)], "f0805a", 2).poly([(64, -22 + up), (76, -34 + up), (71, -12 + up)], "f0805a", 2).cut()
    s.tube([(-30, 32), (-56, 42), (-66, 34)], "6a5ca0", 5, 4).cut().poly([(-78, 26), (-62, 22), (-58, 36), (-74, 40)], "6cc04a", 3).cut()
    s.tube([(30, 32), (56, 42), (64, 36)], "6a5ca0", 5, 4).cut().poly([(58, 36), (80, 22), (78, 40), (62, 44)], "e8783c", 3).cut()
    # Bas: catlak porselen maske, arkasinda ekranlar.
    for x, y, w, h, c in ((-46, -52, 26, 20, "9fdcf0"), (22, -54, 26, 20, "de7ac8"), (-52, -28, 20, 16, "f0c860"), (34, -30, 20, 16, "8dff8a")):
        s.box(x, y + d, w, h, "28243e", 3).cut().box(x + 3, y + 3 + d, w - 6, h - 6, c, 0, 0).dither(.8).flat()
        s.fr(x + 5, y + 5 + d, 4, 2, "ffffff").fr(x + 6, y + h - 7 + d, w - 14, 1, INK).flat()
    s.ball(0, -30 + d, 33, 34, "efe6f4").dither(.26).cut()
    s.poly([(4, -64 + d), (33, -52 + d), (33, -18 + d), (20, -4 + d), (24, -22 + d), (12, -32 + d), (18, -44 + d)], "4d4478", 2).cut()
    for i in range(7):
        s.fr(21 + hashed(i, 1, 3) * 9, -46 + d + i * 5, 3, 2, core)
    s.fl(4, -64 + d, 12, -50 + d, INK).fl(12, -32 + d, 2, -26 + d, INK).fl(2, -26 + d, 5, -18 + d, INK).flat()
    moods(s, f, -32 + d, 13, 9.4, "8154b8", "efe6f4", 17, 6, brow="8154b8" if not mad else None)
    if f in (0, 1, 4):
        s.fe(-20, -19 + d, 4, 2, "f0a0c0").flat()
    # Tac: takipci rozetleri.
    for i in range(5):
        x = -24 + i * 12
        s.poly([(x - 6, -60 + d + abs(i - 2) * 3), (x, -78 + d + abs(i - 2) * 4), (x + 6, -60 + d + abs(i - 2) * 3)], GOLD, 2).ball(x, -78 + d + abs(i - 2) * 4, 2.6, 2.6, core)
    s.rod(-28, -57 + d, 28, -57 + d, GOLD, 3).cut()
    s.text(0, -60 + d, "NO 1", "5a3420").flat()
    return s.finish()


# ---------------------------------------------------------------- Disket ve gonderiler

def w2_disket(f):
    """Disket: sen. Yolun sonunda, soketine takili. 0 serin, 1 ilik, 2 yaniyor, 3 darbe, 4 silindi."""
    s = Lab(98, 100)
    for i in range(-24, 25, 8):
        s.rod(i, -33, i, 41, GOLD, 1.7).rod(-39, i + 4, 39, i + 4, GOLD, 1.7)
    s.cut()
    s.box(-34, -29, 68, 66, CHIP, 4, 3).grain("276a4a", .3, 6, 2).dither().cut()
    for x, y in ((-31, -26), (28, -26), (-31, 32), (28, 32)): bolt(s, x, y)
    s.flat()
    s.box(-28, -23, 56, 54, "1d4a38", 2).cut()
    body = ["3f62c8", "6a5ac0", "c04a5a", "8fa8f0", "3a4a94"][f]
    s.poly([(-25, -35), (20, -35), (26, -29), (26, 25), (-25, 25)], body, 4).dither().cut()
    s.box(-13, -34, 28, 16, "cdd6e8", 2).cut().fr(5, -31, 6, 10, "28304a").flat()
    s.fr(-11, -30, 12, 1, "f4f8ff").flat()
    s.box(-19, 5, 39, 20, PAPER, 1).cut(True, False)
    if f == 4:
        s.fr(-15, 9, 30, 1, RED).fr(-15, 13, 30, 1, RED).fr(-15, 17, 30, 1, RED).flat()
        spiral(s, -9, -7, 6); spiral(s, 10, -7, 6); s.flat()
    else:
        s.text(0, 9, "1.44", "8f3a34").fr(-15, 19, 30, 1, "b9a8d8").flat()
        if f == 3: dead(s, -9, -7, 4); dead(s, 10, -7, 4); s.flat(); cry(s, 0, 3, 5, 3)
        else:
            eye(s, -9, -7, 7, (.1, .1), "f0b429", [.34, .1, 0][f], body); eye(s, 10, -7, 7, (.1, .1), "f0b429", [.34, .1, 0][f], body); s.flat()
            if f == 0: s.fl(-5, 2, 4, 2, INK, 2).fr(5, 0, 2, 2, INK)
            elif f == 1: s.fr(-5, 1, 11, 2, INK)
            else: cry(s, 0, 3, 7, 3.4)
            s.flat()
            for side in (-1, 1): s.rod(side * 15 + .5, -18 + (3 if f == 2 else 0), side * 4 + .5, -15 - (2 if f == 2 else 0), INK, 1.4)
            s.flat()
        if f in (1, 2): s.ball(22, -18, 2.4, 4, CYAN).cut()
        if f == 2: s.ball(-22, -14, 2.4, 4, CYAN).cut()
    # Bandana: tek kisilik direnis.
    if f != 4:
        s.poly([(-27, -24), (27, -24), (27, -17), (-27, -17)], RED, 1.5).cut().poly([(26, -22), (39, -28), (35, -20), (40, -13), (27, -18)], RED, 1.5).cut()
        s.poly([(-27, -24), (27, -24), (27, -17), (-27, -17)], RED, 1.5).flat()
        for x in (-20, -6, 8, 20): s.fr(x, -21, 2, 2, "ffd8c8")
        s.flat()
    return s.finish()


def w2_gonderi(f):
    """Karides Guru'nun savurdugu slop gonderileri (5 cesit)."""
    s = Lab(96, 74)
    s.box(-43, -32, 86, 64, "f7f4fc", 2, 3).cut()
    s.box(-39, -21, 78, 40, ["9fdcf0", "f0b48a", "c9e08a", "de9ac8", "8f9ad8"][f], 0, 0).dither(.7).flat()
    if f == 0:  # plastik siseden ucak
        for i in range(5): s.rod(-24 + i * 11, 0, -17 + i * 11, 0, "6cc0a0", 6)
        s.cut().poly([(-6, -2), (-18, -17), (-6, -17), (8, -2)], "4a9a8a", 2).cut().poly([(-6, 4), (-18, 16), (-6, 16), (8, 4)], "4a9a8a", 2).cut()
        eye(s, 26, -2, 3, (.3, 0)); s.flat()
    elif f == 1:  # 127 yasinda pasta
        s.box(-20, 0, 40, 17, "f1e4c8", 3).cut().box(-15, -11, 30, 12, PINK, 3).cut()
        for i in range(5): s.rod(-11 + i * 5.5, -18, -11 + i * 5.5, -12, CYAN, 1).fr(-12 + i * 5.5, -20, 2, 2, "ffb020")
        s.cut()
    elif f == 2:  # lahana bebek
        for i in range(7): s.ball(math.cos(i * .9) * 14, 4 + math.sin(i * .9) * 8, 9, 8, "7cc05a" if i % 2 else "5aa048").cut()
        s.ball(0, 0, 9, 9, SKIN).cut(); eye(s, -4, -1, 3); eye(s, 4, -1, 3); s.flat(); maw(s, 0, 5, 4, 1.4, 1, 0); s.flat()
    elif f == 3:  # karides
        for i in range(6): s.ball(-16 + i * 6, -6 + abs(i - 2) * 4, 8, 7, "f0805a" if i % 2 else "e06a4a").cut()
        eye(s, -18, -4, 3); s.flat()
    else:  # sekiz parmakli dua
        for i in range(8): s.rod(-16 + i * 4.6, 6, -20 + i * 5.8, -15 + abs(i - 3.5) * 2, SKIN, 2.2).cut()
        s.ball(0, 9, 17, 8, SKIN).cut()
    s.fr(-39, -30, 78, 8, "f7f4fc").text(-4, -30, ["ELIMLE YAPTM", "127 YASINDA", "BAHCEDEN", "BUNU PAYLAS", "GERCEKTIR"][f], "4a3a6a").flat()
    s.fr(-39, 20, 78, 9, "f7f4fc").ball(-34, 24, 3, 3, BLUE).text(-10, 21, ["9M", "4M", "7M", "12M", "31M"][f], "8a80a8").flat()
    s.box(31, -34, 14, 14, RED, 2, 2).cut().fl(35, -30, 40, -25, "ffffff", 2).fl(40, -30, 35, -25, "ffffff", 2).flat()
    return s.finish()


# ---------------------------------------------------------------- kuleler: lv 1 hurda, 2 yamali, 3 cip takili usta

def pad(s, lv, y=26, w=22):
    """Kulenin kaidesi seviyeyle zenginlesir."""
    c = [RUST, IRON, "4d4478"][lv - 1]
    s.ball(0, y, w, 7, c, 0, .5)
    if lv == 1: s.grain("6a3a2a", .4, 3, 2)
    s.cut().ball(0, y - 2, w - 4, 5, [IRON, STEEL, GOLD][lv - 1], 0, .8).cut()
    if lv > 1:
        for i in range(5): s.fr(-w * .7 + i * w * .35 - 1, y + 3 - abs(i - 2) * .7, 2, 2, [CYAN, LIME][lv - 2] if lv == 3 else GOLD)
        s.flat()
    return s


def faces(s, f, x, y, gap, r, iris, skin, w=6, h=2.4, lid=.3):
    k = "ffd8c8" if skin == "1d1830" else INK
    if f == 3: dead(s, x - gap, y, r * .7, k); dead(s, x + gap, y, r * .7, k); s.fr(x - w * .6, y + r + 3, w * 1.2, 2, k)
    elif f == 2: eye(s, x - gap, y, r, (.4, 0), iris, .3, skin); eye(s, x + gap, y, r, (.4, 0), iris, .3, skin); cry(s, x, y + r + h + 2, w * .8, h * 1.3)
    else: eye(s, x - gap, y, r, (.3, .1), iris, lid, skin); eye(s, x + gap, y, r, (.3, .1), iris, lid, skin); maw(s, x, y + r + h + 1, w, h, h * .7, 3)
    return s.flat()


def w2_dayi(f, lv):
    """Hurdaci Dayi: sezlongunda bekler, giren cikana terlik."""
    s = Lab(82, 92); b = [0, 1, -1, 2][f]; pad(s, lv, 30, 24)
    for x in (-8, 8): s.rod(x, 14, x, 25, NAVY, 4).cut().ball(x + 2, 27, 6, 3, "5a3420").cut()
    vest = ["b8763c", "e0843a", "7a4ab0"][lv - 1]
    s.ball(0, 6 + b, 16, 15, "d8d4e6").cut()
    s.poly([(-16, -4 + b), (-4, -6 + b), (-6, 19 + b), (-16, 14 + b)], vest).poly([(16, -4 + b), (4, -6 + b), (6, 19 + b), (16, 14 + b)], vest).cut()
    s.fr(-15, 6 + b, 9, 2, "ffe58a").fr(6, 6 + b, 9, 2, "ffe58a").flat()
    s.ball(0, -13 + b, 15, 14, SKIN).cut()
    if f == 3: dead(s, -6, -14, 3); dead(s, 6, -14, 3)
    else: eye(s, -6, -14 + b, 4, (.4, .1), "5a3420", .1 if f == 2 else .4, SKIN); eye(s, 6, -14 + b, 4, (.4, .1), "5a3420", .1 if f == 2 else .4, SKIN)
    s.flat()
    if f == 2: cry(s, 0, -1 + b, 5, 3.4); s.flat()
    s.ball(1, -9 + b, 4, 4, SKIN2).cut()
    for side in (-1, 1): s.tube([(side * 1, -6 + b), (side * 8, -5 + b), (side * 14, -9 + b)], "3a2a34", 2.8, 1)
    s.cut()
    s.ball(0, -24 + b, 15, 7, [WOOD, IRON, GOLD][lv - 1]).cut().rod(-3, -20 + b, 18, -20 + b, [WOOD, IRON, GOLD][lv - 1], 2.2).cut()
    if lv == 3: s.box(-5, -31 + b, 10, 8, CHIP, 1).cut().fr(-2, -29 + b, 4, 4, CYAN).flat()
    s.tube([(-15, 0 + b), (-23, 8 + b), (-17, 13 + b)], "d8d4e6", 4).cut()
    hand = (27, -22) if f == 2 else (22, 2 + b)
    s.tube([(15, 0 + b), (24, 2 + b if f != 2 else -8), hand], "d8d4e6", 4).cut()
    for i in range(2 if lv == 3 else 1):
        s.ball(hand[0] + 3 + i * 5, hand[1] - 7 - i * 3, 5, 9, "4a86d8", .3).cut().tube([(hand[0] - 1 + i * 5, hand[1] - 9 - i * 3), (hand[0] + 4 + i * 5, hand[1] - 6 - i * 3), (hand[0] + 7 + i * 5, hand[1] - 10 - i * 3)], ORANGE, 1.5).cut()
    return s.finish()


def w2_fan(f, lv):
    """Hurda Fan: disi eksik, kablosu bantli."""
    s = Lab(76, 90); pad(s, lv, 29, 23)
    s.rod(0, 26, 0, 12, IRON, 5).cut()
    c = ["8a5a46", "5d6a88", "4d4478"][lv - 1]
    s.box(-26, -31, 52, 50, c, 4, 5)
    if lv == 1: s.grain(RUST, .5, 5, 7)
    s.dither().cut()
    s.ball(0, -6, 21, 21, "231d33", 0, .8).cut()
    n = [5, 7, 9][lv - 1]
    for i in range(n):
        if lv == 1 and i == 2: continue
        a = f * .5 + i * math.tau / n
        s.poly([(0, -6), (math.cos(a) * 20, -6 + math.sin(a) * 20), (math.cos(a + .55) * 19, -6 + math.sin(a + .55) * 19)], RED if i == 1 else ["9aa4bc", "b9c4dc", CYAN][lv - 1], 2).cut()
    s.ball(0, -6, 11, 11, [BRASS, GOLD, GOLD][lv - 1]).cut()
    if f == 3: dead(s, -4, -8, 2); dead(s, 4, -8, 2); s.fr(-3, -1, 6, 1, INK)
    else:
        eye(s, -4.4, -8, 3.2, (.2, .1), "4a86d8", .3 if f != 2 else 0, GOLD); eye(s, 4.4, -8, 3.2, (.2, .1), "4a86d8", .3 if f != 2 else 0, GOLD)
        if f == 2: cry(s, 0, -.5, 3.6, 2.6)
        else: s.fl(-3, -1, 3, -1, INK).fr(3, -2, 1, 1, INK)
    s.flat()
    for x, y in ((-23, -28), (20, -28), (-23, 14), (20, 14)): bolt(s, x, y)
    s.flat()
    if lv < 3: s.box(-30, 2, 12, 7, "d8d4e6", 1).cut()
    if lv == 3:
        for x in (-20, 20): s.rod(x, -33, x, -38, STEEL, 2).ball(x, -39, 3, 3, CYAN)
        s.cut().glow(0, -6, 30, CYAN, .22)
    return s.finish()


def w2_stajyer(f, lv):
    """Stajyer: 0-3 kosu, 4 bekler, 5 vurur, 6 uyur. Sigortasi yok, klavyesi var."""
    s = Lab(72, 88); run = f < 4; b = -abs(math.sin(math.tau * f / 4)) * 2 if run else (2 if f == 6 else 0)
    shell = ["7f9a78", "5a9ab8", "8a6ad0"][lv - 1]
    for side in (-1, 1):
        k = math.sin(math.tau * (f / 4 + (.5 if side > 0 else 0))) * 6 if run else 0
        s.rod(side * 5, 14 + b, side * 5 + k, 26, IRON, 2.4).cut().ball(side * 5 + k + 2, 28, 5.4, 2.8, "3a3450").cut()
    s.box(-11, -1 + b, 22, 18, "f2f0fa", 3, 2).cut().poly([(-2, 0 + b), (3, 0 + b), (5, 12 + b), (0, 16 + b), (-4, 12 + b)], [RED, BLUE, GOLD][lv - 1], 1).cut()
    s.box(-17, -29 + b, 34, 28, shell, 4, 4).dither()
    if lv == 1: s.grain(RUST, .3, 5, 4)
    s.cut()
    s.box(-13, -25 + b, 26, 19, "17303a", 1).cut()
    g = [LIME, CYAN, "ffe08a"][lv - 1]
    if f == 6: s.fl(-9, -17 + b, -3, -17 + b, g, 2).fl(3, -17 + b, 9, -17 + b, g, 2).fr(-2, -11 + b, 4, 1, g)
    elif f == 5: s.fl(-9, -21, -3, -17, g, 2).fl(9, -21, 3, -17, g, 2).fr(-5, -13, 10, 4, g).fr(-3, -12, 6, 2, "17303a")
    else: s.fr(-9, -20 + b, 5, 5, g).fr(4, -20 + b, 5, 5, g).fr(-7, -18 + b, 2, 2, "17303a").fr(6, -18 + b, 2, 2, "17303a").fl(-5, -11 + b, 4, -11 + b, g).fr(5, -12 + b, 1, 1, g)
    s.flat()
    s.rod(0, -30 + b, 3, -37 + b, STEEL, 1).ball(4, -39 + b, 2.6, 2.6, g).cut()
    if lv == 3: s.poly([(-14, -30 + b), (14, -30 + b), (17, -36 + b), (-11, -37 + b)], "28304a", 2).cut().rod(14, -33 + b, 17, -26 + b, GOLD, 1).cut()
    s.rod(-11, 4 + b, -17, 12 + b, "f2f0fa", 3).cut()
    if f == 5: s.rod(11, 4, 20, -4, "f2f0fa", 3).cut().poly([(16, -18), (31, -2), (25, 5), (10, -11)], "d8d4e6", 2).cut().fl(16, -11, 25, -1, "8a94b8", 2).fl(19, -14, 28, -4, "8a94b8", 2).flat()
    else: s.rod(11, 4 + b, 18, 8 + b, "f2f0fa", 3).cut().poly([(14, 4 + b), (23, -14 + b), (30, -10 + b), (21, 8 + b)], "d8d4e6", 2).cut().fl(18, 2 + b, 24, -10 + b, "8a94b8", 2).fl(21, 4 + b, 27, -8 + b, "8a94b8", 2).flat()
    return s.finish()


def w2_bot(f, lv):
    """Reply-All Botu: posta kutusundan bozma bobin."""
    s = Lab(78, 106); pad(s, lv, 32, 22)
    for i in range(4 + lv): s.ball(0, 26 - i * 4, 11 - i * .6, 3.4, COPPER if i % 2 else BRASS, 0, .3).cut()
    y = -4 - lv * 2
    s.box(-20, y - 14, 40, 26, [RED, "d88a2c", "8154b8"][lv - 1], 4, 3)
    if lv == 1: s.grain(RUST, .34, 5, 9)
    s.dither().cut()
    s.poly([(-20, y - 12), (0, y - 24), (20, y - 12), (0, y - 2)], ["b83a34", "f0a84a", "a07ae0"][lv - 1], 3).cut()
    faces(s, f, 0, y - 3, 8, 4.2, "c4401f", [RED, "d88a2c", "8154b8"][lv - 1], 8, 2.4, .2)
    s.poly([(-15, y + 5), (-24, y - 2), (-28, y + 9), (-18, y + 13)], PAPER, 1).cut().fl(-26, y + 1, -21, y + 6, RED).flat()
    top = y - 27
    s.rod(0, y - 20, 0, top, STEEL, 2.4).cut().ball(0, top - 3, 5 + lv, 5 + lv, [BRASS, GOLD, CYAN][lv - 1]).cut()
    s.glow(0, top - 3, 12 + lv * 3 + (8 if f == 2 else 0), "ffe58a" if lv < 3 else CYAN, .55 if f == 2 else .3)
    if f != 3:
        for i in range(2 + (f == 2) * 3):
            a = f * 2.1 + i * 1.7; r = 11 + (f == 2) * 5
            x1, y1 = math.cos(a) * 7, top - 3 + math.sin(a) * 6; x2, y2 = math.cos(a + .4) * r, top - 3 + math.sin(a + .4) * (r - 2)
            s.fl(x1, y1, (x1 + x2) / 2 + 2, (y1 + y2) / 2 - 2, "ffffff").fl((x1 + x2) / 2 + 2, (y1 + y2) / 2 - 2, x2, y2, "fff3a8")
        s.flat()
    if lv > 1: s.rod(20, y - 2, 27, y - 10, STEEL, 1.4).cut().poly([(26, y - 18), (36, y - 14), (26, y - 9)], LIME, 1).cut()
    return s.finish()


def w2_macun(f, lv):
    """Termal Macun: kapagi kayip, dibi sikilmis."""
    s = Lab(68, 92); q = 3 if f == 2 else 0; pad(s, lv, 31, 20)
    c = ["c9d0e0", "e6eaf6", "b8f0e8"][lv - 1]
    s.poly([(-14 + q, 26), (14 - q, 26), (17, -8 + q), (-17, -8 + q)], c, 4).dither().cut()
    s.box(-16 + q, 22, 32 - q * 2, 8, [IRON, NAVY, GOLD][lv - 1], 2).cut()
    for i in range(6): s.fl(-12 + i * 5, 24, -12 + i * 5, 28, INK)
    s.flat()
    s.poly([(-14.5, 8), (14.5, 8), (13, 19), (-13, 19)], [RED, BLUE, PURPLE][lv - 1], 1).cut(False).text(0, 10, ["MX", "MX2", "MAX"][lv - 1], "ffffff").flat()
    s.box(-10, -14 + q, 20, 8, IRON, 2).cut().box(-6, -21 + q, 12, 8, STEEL, 2).cut()
    top = -30 if f == 2 else -25 - f % 2
    s.ball(0, top + 4 + q, 10, 6, "dfe4f0").ball(3, top - 2 + q, 7, 5, "dfe4f0").ball(5, top - 7 + q, 3, 4, "dfe4f0").cut()
    if f == 2: s.ball(-20, -28, 4, 4, "dfe4f0").ball(21, -24, 4, 5, "dfe4f0").ball(16, -36, 3, 3, "dfe4f0").cut()
    faces(s, f, 0, -2 + q * .5, 7, 4, "35a99a", c, 6, 1.8, .4)
    if lv == 3: s.tube([(16, 14), (26, 8), (25, -14), (12, -18)], CYAN, 2).cut()
    elif lv == 1: s.poly([(6, 1), (16, 3), (15, 7), (5, 5)], "e0c08a", 1).cut()
    return s.finish()


def w2_yazici(f, lv):
    """Yazici: siyah beyaz basmak icin sari ister."""
    s = Lab(88, 88); pad(s, lv, 31, 26); c = ["c9bfa8", "dcdfee", "57508a"][lv - 1]
    s.poly([(-15, -14), (15, -14), (19, -36), (-11, -36)], PAPER, 1).cut()
    for i in range(3): s.fl(-7 - i, -31 + i * 5, 13 - i, -31 + i * 5, "b9b0c8")
    s.flat()
    s.box(-32, -16, 64, 38, c, 5, 4)
    if lv == 1: s.grain("a08a6a", .36, 6, 5)
    s.dither().cut()
    s.box(-32, 4, 64, 6, [IRON, NAVY, GOLD][lv - 1], 2).cut()
    s.box(15, -12, 13, 9, "17303a", 1).cut().fr(17, -10, 9, 4, RED if f == 3 else LIME).flat()
    s.ball(18, 0, 2, 2, GREEN).ball(25, 0, 2, 2, RED).flat()
    s.box(-21, 11, 42, 8, "231d33", 1).cut()
    if f == 2: s.poly([(-17, 13), (17, 13), (26, 35), (-9, 35)], "ffffff", 1).cut().text(6, 22, "FATURA", RED).flat()
    elif f == 3: s.poly([(-16, 12), (-9, 23), (-4, 14), (3, 26), (8, 13), (15, 22), (17, 12)], "ffffff", 1).cut()
    if f == 3: dead(s, -19, -7, 4); dead(s, -2, -7, 4); s.fr(-15, 0, 10, 2, INK)
    else:
        eye(s, -19, -7, 6, (.5, .2), "e0a020", .42 if f != 2 else .2, c); eye(s, -2, -7, 6, (.5, .2), "e0a020", .42 if f != 2 else .2, c)
        s.flat(); maw(s, -10, 1.6, 6, 1.6, 1, 3)
    s.flat()
    if lv > 1: s.rod(-26, -16, -26, -30, STEEL, 2).cut().ball(-26, -33, 5, 5, [0, GOLD, CYAN][lv - 1]).cut().fe(-26, -33, 2, 2, INK).flat()
    if lv == 3: s.rod(26, 14, 40, 14, IRON, 4).cut().ball(39, 14, 3, 4, CYAN).cut()
    return s.finish()


def w2_cayci(f, lv):
    """Cayci: semaver govde, askili tepsi. Demlik hic sogumaz."""
    s = Lab(76, 88); b = f % 2; pad(s, lv, 33, 22); c = [COPPER, "d8a84a", "c9d0e4"][lv - 1]
    s.ball(0, 27, 10, 4, IRON).cut()
    s.ball(0, 10 + b, 19, 18, c).dither(.3).cut()
    if lv == 1: s.ball(-9, 16, 6, 5, RUST).flat()
    for side in (-1, 1): s.tube([(side * 17, 2 + b), (side * 25, 6 + b), (side * 18, 14 + b)], WOOD, 2.4).cut()
    s.box(-4, 18 + b, 8, 5, BRASS, 1).rod(0, 23 + b, 0, 27 + b, BRASS, 1.6).cut()
    faces(s, f, 0, 4 + b, 8, 4.6, "7a3520", c, 7, 2.2, .3)
    for side in (-1, 1): s.tube([(0, 10 + b), (side * 7, 11 + b), (side * 12, 8 + b)], "3a2a34", 2.4, 1)
    s.cut()
    s.box(-12, -14 + b, 24, 8, BRASS, 2).cut()
    s.ball(0, -21 + b, 12, 9, ["c4401f", "e8e4f2", PURPLE][lv - 1]).cut().rod(11, -20 + b, 19, -26 + b, ["c4401f", "e8e4f2", PURPLE][lv - 1], 2.4, 1.6).cut().ball(0, -31 + b, 3, 2.6, GOLD).cut()
    if lv > 1: s.ball(-4, -21 + b, 2, 2, RED).ball(4, -19 + b, 2, 2, RED).flat()
    if f != 3:
        for i in range(2 + lv // 2): s.ball(19 + math.sin(f * 1.6 + i) * 3, -31 - i * 5 + b, 2.6 + i * .4, 2, "f2f0fa").flat()
    y = -6 if f == 2 else 2
    s.rod(-22, 8 + b, -31, y, SKIN, 2).cut().ball(-30, y - 1, 7, 2.4, STEEL, 0, .5).cut()
    for i in range(1 + lv // 2): s.poly([(-34 + i * 6, y - 9), (-28 + i * 6, y - 9), (-29 + i * 6, y - 2), (-33 + i * 6, y - 2)], "c4401f", 1).cut()
    return s.finish()


def w2_psu(f, lv):
    """Guc Kaynagi: ustunde 750W yaziyor. Yaziyor."""
    s = Lab(82, 96); hot = f == 2; pad(s, lv, 31, 25); c = ["5a5560", "3f4660", "4d4478"][lv - 1]
    s.box(-28, -22, 56, 46, c, 5, 3)
    if lv == 1: s.grain(RUST, .36, 6, 8)
    s.dither().cut()
    s.ball(0, -4, 19, 17, "1d1830", 0, .8).cut()
    for r in (17, 13):
        for i in range(28): s.fr(math.cos(i * .2244) * r - .5, -4 + math.sin(i * .2244) * r * .9 - .5, 1, 1, "ffd84a" if hot else "6a6a90")
    s.flat()
    faces(s, f, 0, -7, 8, 5.4, "ff8129" if hot else "f0b429", "1d1830", 8, 3, .3)
    s.poly([(-27, 12), (8, 12), (8, 22), (-27, 22)], GOLD, 1).cut().text(-9, 14, ["750W", "1000W", "9000W"][lv - 1], INK).flat()
    for i, k in enumerate((RED, GOLD, ORANGE, "3a3450")): s.tube([(12 + i * 4, 20), (15 + i * 5, 28), (12 + i * 6, 33)], k, 1.6).cut()
    for side in (-1, 1):
        s.rod(side * 13, -22, side * 13, -31, STEEL, 3).cut().ball(side * 13, -33, 4 + lv * .6, 4 + lv * .6, RED if side > 0 else [IRON, BLUE, CYAN][lv - 1]).cut()
    if hot:
        s.glow(0, -28, 30, "ffd84a", .6)
        pts = [(-13, -36), (-6, -41), (-2, -34), (5, -42), (13, -36)]
        for a, b_ in zip(pts, pts[1:]): s.fl(*a, *b_, "ffffff", 2)
        s.flat()
    if lv == 3: s.box(-34, -14, 7, 28, GOLD, 2).box(27, -14, 7, 28, GOLD, 2).cut()
    return s.finish()


def w2_gpu(f, lv):
    """RTX: coksun diye altina kalem kondu. Baktikca isinir."""
    s = Lab(96, 84); hot = f == 2; pad(s, lv, 31, 28); c = ["4a5048", "2f3a4c", "3a3064"][lv - 1]
    s.rod(-14, 28, -10, 10, STEEL, 2.4).cut().rod(16, 28, 16, 10, "e0a83a", 2.4).cut().rod(16, 28, 16, 25, PINK, 2.4).cut()
    s.box(-39, -21, 78, 34, c, 4, 3).dither().cut()
    s.poly([(-39, 5), (39, 5), (39, 13), (-39, 13)], RED if hot else [LEAF, GREEN, CYAN][lv - 1], 2).cut()
    for i, x in enumerate((-25, 0, 25)):
        s.ball(x, -7, 12, 12, "1d1830", 0, .7).cut()
        for j in range(6): s.fl(x, -7, x + math.cos(f * .6 + j * 1.047) * 10, -7 + math.sin(f * .6 + j * 1.047) * 10, "4a5272", 2)
        s.flat()
    glow = "ff5a3c" if hot else ["b8e08a", LIME, CYAN][lv - 1]
    for x in (-25, 25):
        if f == 3: dead(s, x, -7, 5, "ffd8c8")
        else: eye(s, x, -7, 7, (.3, .1), glow, .25 if f != 2 else 0, c)
    s.flat()
    if f == 3: s.fr(-6, -6, 12, 2, "ffd8c8").flat()
    elif hot: cry(s, 0, -6, 9, 7); s.flat()
    else: maw(s, 0, -7, 9, 3.4, 2.6, 3); s.flat()
    s.box(-44, -27, 7, 44, STEEL, 2).cut().fr(-42, -20, 3, 4, INK).fr(-42, -10, 3, 4, INK).flat()
    s.box(-28, -35, 66, 13, "f7f4fc", 1).cut().text(5, -32, ["36 TAKSIT", "24 TAKSIT", "PESIN!"][lv - 1], RED).flat()
    if lv > 1:
        for x in (-32, -16, 8, 32): s.fr(x, 15, 4, 3, GOLD)
        s.cut()
    s.glow(0, 9, 40, glow, .22 if not hot else .42)
    return s.finish()


ENEMIES = [w2_parmak, w2_token, w2_kopekbaligi, w2_yalaka, w2_halu, w2_kaynak, w2_kutuk, w2_filtre, w2_kamyon, w2_timsah] + ELEMENT_ENEMIES
BOSSES = [w2_makarna, w2_karides, w2_kup, w2_vayb, w2_ana_model]
TOWERS = [w2_dayi, w2_fan, w2_bot, w2_macun, w2_yazici, w2_cayci, w2_psu, w2_gpu] + ELEMENT_TOWERS
PAGES = {d.__name__: (d, 7, 0) for d in ENEMIES} | {d.__name__: (d, 6, 0) for d in BOSSES} | {d.__name__: (d, 5, 0) for d in (w2_disket, w2_gonderi)} | {d.__name__: (d, 4, 3) for d in TOWERS} | {"w2_stajyer": (w2_stajyer, 7, 3)}


def table(name):
    """Evrim ve kaynasma tablosu tek yerde durur: build_world2.py. Dosya calistirilmadan metin olarak okunur."""
    source = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build_world2.py"), encoding="utf-8").read()
    return source.split("\n%s = \"\"\"\n" % name)[1].split('\n"""')[0].splitlines()


OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "cast")


EVOS = {row.split("|")[0]: row.split("|") for row in table("EVOS")}
FLOORS = {row.split("|")[0]: row.split("|") for row in table("FLOORS")}
MATTERS = {row.split("|")[0]: row.split("|") for row in table("MATTERS")}
SLOPS = [i for i in EVOS if FLOORS[i][2] == "slop"]
PAGES |= {d.__name__: (d, 4, 3) for d in FINALS}
PAGES |= {"k2_" + i: (PAGES["w2_" + i][0], 7, 3) for i in SLOPS} | {"w2_" + i: (None, 4, 3) for i, v in MATTERS.items() if v[5][0] != "@"}


def shape(i):
    """Katin kesimi ve boyu."""
    return tuple(map(int, FLOORS[i][11].split("-"))), float(FLOORS[i][12])


def evolved(i, f, lv):
    """Katin f karesi (0 1 durur, 2 vurur, 3 susar), evrimi giydirilmis."""
    draw = PAGES["w2_" + i][0]
    if i in SLOPS: im = draw([0, 1, 2, 6][f])
    elif i == "stajyer": im = draw([4, 4, 5, 6][f], lv)
    else: im = draw(f, lv)
    return adorn(im, EVOS[i][1], lv, shape(i)[0], f)


def render(name):
    draw, frames, rows = PAGES[name]
    who = name[3:]
    if name.startswith("k2_"):
        # Slop kat: dusmanin kareleri, 2. ve 3. satirda evrimi ustunde.
        draw = lambda f, lv: adorn(PAGES["w2_" + who][0](f), EVOS[who][1], lv, shape(who)[0], 3 if f == 6 else 2 if f == 2 else f % 2)
    elif draw is None:
        v = MATTERS[who]
        draw = lambda f, lv: chimera((evolved(v[5], f, 3), *shape(v[5])), (evolved(v[6], f, 3), *shape(v[6])), v[3], lv, f)
    elif who in EVOS and rows:
        plain = draw
        draw = lambda f, lv: adorn(plain(f, lv), EVOS[who][1], lv, shape(who)[0], f if who != "stajyer" else {5: 2, 6: 3}.get(f, f % 2))
    page = stack([strip([draw(f, lv + 1) for f in range(frames)]) for lv in range(rows)]) if rows else strip([draw(f) for f in range(frames)])
    page.save(os.path.join(OUT, name + ".png"))
    return name, page.size


if __name__ == "__main__":
    with Pool(8) as pool:
        for name, size in pool.imap_unordered(render, sys.argv[1:] or list(PAGES)):
            print(name, size)
