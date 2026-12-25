# World 2'nin diyar olaylarinin cizimleri:  python -X utf8 tools/build_events2.py [ad...]
# Cizim aleti pixel_lab.py'dir (ikinci nesil: hacim, isik, dither). Cikti: assets/sprites/td/ev_<ad>.png, kareler yan yana.
# Yeni sayfa eklersen PAGES'e ve scripts/td/td_event.gd SHEETS'e de yaz. Kare olcusu 1.5 kat cizilir, oyunda 2/3 basilir.
import math
import os
import sys
from multiprocessing import Pool

from pixel_lab import *

SKIN, SKIN2 = "eba878", "d98a5e"
RUST, STEEL, IRON, DARK = "a8562e", "9aa4bc", "5d647e", "343a52"
GOLD, BRASS, COPPER = "f4bf3a", "c98f3a", "cf7a42"
RED, ORANGE, GREEN, LEAF, TEAL = "d8433b", "ee8434", "63b84e", "3c8650", "35a99a"
BLUE, NAVY, PURPLE, PINK, CREAM = "4a86d8", "34447e", "8154b8", "ee82ae", "f1e4c8"
WOOD, PAPER, CHIP, CARD = "8f5b38", "f4ecdc", "2f7d58", "d9ab6e"
CYAN, LIME, WHITE = "5fe6f0", "8dff8a", "fffaf0"
SHRIMP = "ff8f6a"


def grin(s, x, y, w, h=2.4, bend=2.0):
    return maw(s, x, y, w, h, bend, 3)


# ---------------------------------------------------------------- 1. hurdalik

def hurda(f):
    """Yagan hurda: somun, disli, konserve, pil, altin tost, kuflu tost."""
    s = Lab(40, 40)
    if f == 0:
        s.poly([(math.cos(i * math.pi / 3) * 14, math.sin(i * math.pi / 3) * 14) for i in range(6)], STEEL, 3).grain(RUST, .3).cut()
        s.fe(0, 0, 6, 6, INK).fe(1, 1, 4.6, 4.6, "4a3a52").flat()
        eye(s, -6, -7, 2.6, (.3, .3), "4a86d8"); eye(s, 6, -7, 2.6, (-.3, .3), "4a86d8"); s.flat()
    elif f == 1:
        for i in range(8):
            a = i * math.pi / 4
            s.rod(math.cos(a) * 9, math.sin(a) * 9, math.cos(a) * 15, math.sin(a) * 15, COPPER, 3)
        s.ball(0, 0, 12, 12, COPPER, 0, .4).grain(RUST, .35).cut()
        eye(s, -4, -2, 3.4, (.4, .2), "f0b429"); eye(s, 5, -1, 2.6, (-.3, .3), "f0b429"); s.fr(-3, 5, 7, 1, INK).flat()
    elif f == 2:
        s.box(-10, -13, 20, 27, STEEL, 2, 2).cut().box(-10, -7, 20, 14, RED, 1, 0).cut()
        s.poly([(-10, -13), (10, -13), (14, -19), (-4, -18)], "c9d2e6", 1).cut()
        eye(s, -4, -2, 2.8, (0, .4), "63b84e"); eye(s, 4, -2, 2.8, (0, .4), "63b84e"); s.fr(-4, 3, 8, 2, INK).fr(-3, 3, 1, 1, WHITE).fr(1, 3, 1, 1, WHITE).flat()
    elif f == 3:
        s.box(-8, -12, 16, 27, "2f3a4c", 3, 2).cut().box(-8, -12, 16, 9, GOLD, 2, 1).cut().box(-4, -17, 8, 5, STEEL, 1, 1).cut()
        eye(s, -3, 3, 2.4, (.4, 0), "8dff8a"); eye(s, 4, 3, 2.4, (.4, 0), "8dff8a"); s.fl(-3, 9, 4, 8, "8dff8a").flat()
    else:
        c, crust = ((GOLD, "c98f3a"), ("a9c46a", "5f7a3a"))[f - 4]
        s.box(-13, -10, 26, 24, crust, 3, 4).ball(-6, -9, 10, 7, crust).ball(6, -9, 10, 7, crust).cut()
        s.box(-10, -9, 20, 20, c, 2, 4).dither().cut(False, False)
        if f == 4:
            eye(s, -5, -1, 3.4, (.2, -.3), "e07a1f"); eye(s, 5, -1, 3.4, (-.2, -.3), "e07a1f"); s.flat(); grin(s, 0, 6, 6)
            s.fr(-9, -8, 3, 2, "ffffff").fr(-9, -5, 1, 2, "ffffff").flat().glow(0, 0, 19, "ffe08a", .55)
        else:
            for x, y, r in ((-7, -7, 3.6), (7, 8, 4), (8, -8, 2.4), (-8, 8, 2.6)): s.ball(x, y, r, r * .9, "4f8f5a")
            s.grain("7fd08a", .3).cut(False, True)
            s.fl(-8, -5, -2, -3, INK, 2).fl(8, -5, 2, -3, INK, 2)
            eye(s, -4, 0, 2.8, (.4, .3), "d8433b"); eye(s, 4, 0, 2.8, (-.4, .3), "d8433b"); s.fr(-4, 6, 8, 2, INK).flat()
            s.glow(0, 0, 19, "9aff5a", .3)
        s.flat()
    return s.finish()


def kamyon(f):
    """Cop kamyonu geri geri gelir; ikinci karede kasasi kalkik ve ogurur."""
    s = Lab(206, 130)
    for x in (-58, -26, 46): s.ball(x, 46, 15, 15, "2a2436", 0, .6).cut().ball(x, 46, 7, 7, STEEL, 0, .5).cut()
    s.box(-76, 28, 152, 10, IRON, 3).cut()
    # Kasa: ikinci karede arkaya devrilir.
    body = [(-78, 28), (26, 28), (26, -34), (-58, -34)] if f == 0 else [(-84, 22), (22, 22), (54, -46), (-30, -58)]
    s.poly(body, TEAL, 5).dither(.3).grain(RUST, .22, 8).cut()
    for i in range(4):
        a, b = (body[0], body[3]), (body[1], body[2])
        t = .2 + i * .2
        s.fl(a[0][0] + (b[0][0] - a[0][0]) * t, a[0][1] + (b[0][1] - a[0][1]) * t - 5, a[1][0] + (b[1][0] - a[1][0]) * t, a[1][1] + (b[1][1] - a[1][1]) * t + 5, ramp(TEAL)[1], 2)
    s.flat()
    if f == 1:
        s.rod(10, 26, 26, -18, STEEL, 3.4).cut()
        # Kasanin agzi: icindekileri kusar.
        s.fp([(-84, 22), (-30, -58), (-44, -62), (-96, 14)], INK).flat()
        for x, y, r, c in ((-82, 10, 9, "3a4a5e"), (-66, -12, 8, "4f3a5e"), (-52, -34, 8, "3a4a5e"), (-88, 22, 7, "5e4a3a")): s.ball(x, y, r, r, c).cut()
    else:
        s.box(-86, -30, 14, 58, ORANGE, 3).cut()
        for i in range(4): s.fp([(-86, -24 + i * 14), (-72, -30 + i * 14), (-72, -24 + i * 14), (-86, -18 + i * 14)], INK)
        s.flat()
    # Kabin: yuzu var, gozleri uykusuz.
    s.box(30, -26, 46, 56, "e8a23a", 5, 4).dither().cut().box(38, -20, 34, 22, "26324a", 3, 3).cut()
    eye(s, 47, -9, 6.4, (-.6, .2), "4fd0a0", .3, "26324a"); eye(s, 63, -9, 5.4, (-.6, .2), "4fd0a0", .3, "26324a"); s.flat()
    if f == 1: cry(s, 56, 14, 11, 7)
    else: maw(s, 56, 13, 13, 4, 2, 3)
    s.flat().ball(76, 20, 4, 4, "ffe08a").cut().rod(70, -26, 70, -40, STEEL, 2).cut().ball(70, -43, 5, 4, ORANGE).cut()
    s.glow(70, -43, 14, ORANGE, .5)
    s.box(-20, -8 if f == 0 else -20, 34, 12, WHITE, 1).cut().text(-3, -5 if f == 0 else -17, "GERİ", RED).flat()
    return s.finish()


def torba(f):
    """Cop torbasi: 0 saglam, 1 yirtik, 2 bosalmis."""
    s = Lab(50, 52); c = "4a5a78"
    if f == 2:
        s.ball(0, 18, 19, 5, c).tube([(-14, 16), (-6, 8), (2, 17), (10, 9), (16, 17)], c, 4, 2.4).cut()
        dead(s, -6, 17, 2.4, WHITE); dead(s, 6, 17, 2.4, WHITE); return s.flat().finish()
    s.ball(0, 7, 19, 16, c).ball(-9, 12, 11, 10, c).ball(10, 12, 11, 10, c).dither(.35).cut()
    s.poly([(-5, -9), (5, -9), (12, -20), (4, -15), (0, -23), (-5, -15), (-11, -19)], c, 1.5).cut().rod(-5, -9, 6, -9, RED, 2).cut()
    s.fl(-12, 0, -14, 8, ramp(c)[4]).fl(-9, -3, -11, 2, ramp(c)[5]).fl(9, 16, 12, 20, ramp(c)[1]).flat()
    eye(s, -6, 6, 4, (.2, .4), "f0b429", .35 if f == 0 else 0, c); eye(s, 6, 6, 3.4, (-.2, .4), "f0b429", .45 if f == 0 else 0, c); s.flat()
    if f == 1:
        s.fp([(-15, 10), (-8, 14), (-2, 11), (4, 16), (11, 12), (16, 15), (9, 22), (-6, 23)], INK)
        s.fr(-6, 16, 3, 3, GOLD).fr(3, 18, 4, 2, GREEN).fr(-1, 19, 2, 2, RED).flat()
    else: s.fr(-3, 13, 6, 2, INK).flat()
    return s.finish()


def miknatis(f):
    """Citir citir cildirmis miknatis."""
    s = Lab(96, 84)
    s.rod(0, -40, 0, -24, STEEL, 4).cut().box(-10, -34, 20, 8, IRON, 2, 2).cut()
    pts = [(-29, 30), (-29, 2), (-22, -16), (0, -24), (22, -16), (29, 2), (29, 30)]
    s.tube(pts, RED, 12).dither(.25).cut()
    for x in (-29, 29): s.box(x - 13, 18, 26, 16, "d5dae6", 3, 2).cut()
    if f == 0:
        eye(s, -11, -11, 7, (.2, .5), "5fe6f0"); eye(s, 11, -11, 6, (-.2, .5), "5fe6f0")
    else:
        for x in (-11, 11):
            for r, c in ((8, INK), (7, WHITE), (5.2, RED), (3.6, WHITE), (1.8, INK)): s.fe(x, -11, r, r, c)
    s.flat()
    for side in (-1, 1):
        for i in range(3): s.fl(side * 29 - 8 + i * 8, 37, side * 29 - 10 + i * 8 + (f * 4), 41, CYAN if i % 2 else WHITE, 1)
    s.flat().glow(-29, 30, 18, CYAN, .4).glow(29, 30, 18, CYAN, .4)
    return s.finish()


def araba(f):
    """Hurda araba: sahibi bayandi, sadece pazara gitti."""
    s = Lab(110, 62); c = ["5f8fb8", "b8a24a"][f]
    s.poly([(-26, -8), (-16, -24), (18, -24), (30, -8)], "26324a", 2).cut().poly([(-28, -9), (-18, -27), (20, -27), (33, -9), (28, -9), (17, -22), (-15, -22), (-22, -9)], c, 2).cut()
    s.box(-46, -10, 94, 22, c, 5, 5).grain(RUST, .38, 7).dither(.25).cut()
    for x in (-28, 28): s.ball(x, 13, 11, 11, "2a2436", 0, .6).cut().ball(x, 13, 5, 5, STEEL, 0, .5).cut()
    dead(s, -4, -16, 3.4, WHITE); dead(s, 10, -16, 3.4, WHITE); s.flat()
    s.ball(45, -3, 4, 4, "ffe08a").cut().box(38, 6, 12, 5, STEEL, 1).cut().fl(-40, 0, -14, 2, ramp(c)[1]).fl(4, -9, 5, 10, ramp(c)[1]).flat()
    s.box(-46, -20, 24, 9, WHITE, 1).cut().text(-34, -19, "34", INK).flat()
    return s.finish()


def terazi(f):
    """Su terazisi: kabarcigi oyun cizer."""
    s = Lab(190, 40)
    s.box(-92, -13, 184, 26, "e8a23a", 4, 3).dither().cut().box(-70, -7, 140, 14, INK, 1, 3).cut()
    s.box(-68, -5, 136, 10, "8dd86a", 3, 3).cut(False, False)
    for x in (-46, 46): s.box(x - 1, -7, 2, 14, INK, 0, 0)
    s.flat()
    for x in (-81, 81): s.ball(x, 0, 5, 5, STEEL, 0, .4).cut().fl(x - 3, -2, x + 3, 2, INK).flat()
    return s.finish()


# ---------------------------------------------------------------- 2. bataklik

def baloncuk(f):
    """Camur baloncugu: 0-1 sakin, 2 patlayacak, 3 sicrama."""
    s = Lab(60, 60); c = "4f8a52" if f < 2 else "8aa03c"
    if f == 3:
        for i in range(9):
            a = i * .698; r = 17 + 5 * (i % 2)
            s.rod(math.cos(a) * 9, math.sin(a) * 9, math.cos(a) * r, math.sin(a) * r, "4f8a52", 3, 1.6)
        return s.cut().ball(0, 0, 7, 7, "8ed46a").cut().finish()
    r = 22 + (f == 1) + 3 * (f == 2)
    s.ball(0, 0, r, r, c).dither(.3).cut()
    s.ball(0, 2, r * .72, r * .7, ramp(c)[4], 0, .5).flat()
    # Icinde birinin gozu yuzer.
    eye(s, -4 + f, 3, 7, (.3 - f * .4, .2), "f0b429" if f < 2 else "d8433b", .15 if f < 2 else 0, c); s.flat()
    s.fr(7, 8, 6, 3, GOLD).fr(8, 9, 2, 1, "ffffff").flat()
    s.fe(-r * .45, -r * .5, 4, 3, "eaffd8").fe(-r * .62, -r * .2, 1.6, 2, "eaffd8").flat()
    if f == 2: s.fl(-12, 14, -4, 10, INK).fl(-4, 10, 2, 16, INK).fl(10, -14, 6, -6, INK).flat()
    return s.finish()


def kova(f):
    """Lehim kovasi, 0-4 dolu. Dolunca sevinir."""
    s = Lab(56, 58); c = "7c8fb0"
    s.tube([(-19, -12), (-13, -25), (0, -28), (13, -25), (19, -12)], STEEL, 1.6).cut()
    s.poly([(-20, -12), (20, -12), (15, 22), (-15, 22)], c, 4).dither(.25).grain(RUST, .2, 6).cut()
    s.ball(0, -12, 20, 5, ramp(c)[1], 0, .8).cut()
    if f:
        s.ball(0, -12 + (4 - f), 17, 3 + f * .4, "e9eefc", 0, .3).flat()
        for i in range(f): s.ball(-10 + i * 7, -13 + (4 - f), 2.4, 2, "ffffff").flat()
    eye(s, -7, 2, 4.4, (.1, -.5), "4a86d8"); eye(s, 7, 2, 4.4, (-.1, -.5), "4a86d8"); s.flat()
    if f == 4:
        maw(s, 0, 12, 9, 3.4, 2.4, 3); s.flat().glow(0, -12, 26, "dfe8ff", .6)
    else: s.fr(-4, 11, 8, 2, INK).flat()
    return s.finish()


def damla(f):
    s = Lab(26, 36)
    s.poly([(0, -14), (6, 0), (-6, 0)], "dfe6f6", 1.5).ball(0, 4 + f, 7.4, 8 - f, "dfe6f6").cut()
    s.fr(-3, 1, 2, 4, "ffffff").flat()
    s.fr(-4, 3, 3, 3, INK).fr(2, 3, 3, 3, INK).fr(-2, 8, 5, 2, INK).flat().glow(0, 3, 12, "bcd0ff", .5)
    return s.finish()


def havya(f):
    """Tepeden sarkan havya: ucu akar."""
    s = Lab(60, 110)
    s.tube([(-6, -54), (6, -46), (-2, -38), (0, -30)], INK, 3).cut()
    s.rod(0, -30, 0, 2, BLUE, 11, 9).dither(.3).cut().box(-12, -2, 24, 8, STEEL, 2, 2).cut()
    s.rod(0, 6, 0, 28, COPPER, 6, 4).cut().poly([(-5, 27), (5, 27), (0, 44)], "ffb84a" if f else ORANGE, 1.5).cut()
    eye(s, -5, -18, 4.6, (.1, .6), "f0b429"); eye(s, 5, -18, 4, (-.1, .6), "f0b429"); s.flat().fr(-4, -9, 8, 2, INK).flat()
    s.ball(0, 44, 4 + f * 2, 4 + f * 2, "e9eefc").cut().glow(0, 38, 20, ORANGE, .5)
    return s.finish()


def davul(f):
    """Davulcunun davulu: ikinci kare vurulmus."""
    s = Lab(110, 84); d = 5 if f else 0
    s.poly([(-42, -18), (42, -18), (35, 30), (-35, 30)], RED, 5).dither(.3).cut()
    s.ball(0, 30, 35, 8, ramp(RED)[1], 0, .7).cut()
    for i in range(7):
        x = -36 + i * 12
        s.fl(x, -8, x * .84 + 4, 24, "f7d768", 2)
        if i < 6: s.fl(x * .84 + 4, 24, x + 12, -8, "f7d768", 2)
    s.flat().ball(0, -18, 43, 11, GOLD, 0, .6).cut().ball(0, -18 + d * .4, 37, 8 - d * .4, PAPER, 0, .7).cut()
    eye(s, -13, 6, 7, (.2, -.4), "35a99a"); eye(s, 13, 6, 7, (-.2, -.4), "35a99a"); s.flat()
    if f: cry(s, 0, 20, 9, 5); s.fe(0, -17, 14, 3, "ffe08a")
    else: maw(s, 0, 19, 10, 3, 2, 3)
    return s.flat().finish()


def nota(f):
    s = Lab(34, 38); c = [CYAN, "ffc93c", PINK][f]
    s.rod(-1, 10, -1, -12, c, 2).rod(11, 6, 11, -16, c, 2).rod(-1, -12, 11, -16, c, 3).cut().ball(-6, 11, 6, 5, c).ball(6, 7, 6, 5, c).cut()
    s.fr(-8, 10, 2, 2, INK).fr(-4, 10, 2, 2, INK).fr(4, 6, 2, 2, INK).fr(8, 6, 2, 2, INK).flat()
    return s.finish()


def av(f):
    """Camurdakiler: 0-1 karides, 2-3 altin karides, 4-5 alti parmak, 6 cizme."""
    s = Lab(56, 46); k = f % 2
    if f < 4:
        c = SHRIMP if f < 2 else GOLD
        for i in range(4): s.rod(-6 + i * 5, 6, -9 + i * 5 + k * 3, 14, ramp(c)[2], 1.4)
        s.cut()
        pts = [(18, -2 - k), (12, -10), (2, -12), (-8, -8), (-14, 0), (-15, 8)]
        s.tube(pts, c, 8, 4).dither(.2).cut()
        for x, y in ((8, -11), (0, -11), (-7, -7), (-12, -1)): s.fl(x, y - 6, x - 2, y + 7, ramp(c)[1])
        s.flat().poly([(-13, 7), (-22, 8 + k * 3), (-19, 14), (-15, 17 - k * 3), (-11, 11)], ramp(c)[2], 1).cut()
        s.tube([(20, -5), (25, -13), (18, -20)], ramp(c)[4], 1).tube([(21, -3), (27, -7), (25, -16)], ramp(c)[4], 1).cut(True, False)
        eye(s, 17, -4 - k, 4, (.4, .1), "26324a"); s.flat().fr(16, 3, 6, 1, INK).flat()
        if f > 1: s.glow(0, -2, 26, "ffe08a", .5).fr(-3, -15, 2, 4, "ffffff").fr(-4, -14, 4, 2, "ffffff").flat()
    elif f < 6:
        for i in range(6):
            x = -15 + i * 6
            s.tube([(x * .5, 6), (x * .85, -4), (x + k * 1.5, -14 - 3 * math.sin(i * .63))], SKIN, 3.6, 3).cut()
        s.ball(0, 8, 13, 9, SKIN).cut()
        eye(s, -4, 7, 3.6, (0, -.5), "8a5ad0"); eye(s, 5, 7, 3, (0, -.5), "8a5ad0"); s.flat().glow(0, 0, 25, RED, .35)
    else:
        s.poly([(-8, -18), (6, -18), (7, 4), (18, 8), (18, 16), (-8, 16)], WOOD, 3).dither(.3).cut().box(-9, 14, 28, 4, "2a2436", 1).cut()
        s.box(-9, -19, 16, 5, CREAM, 1).cut(); dead(s, -2, -6, 2.4, WHITE); s.flat()
    return s.finish()


def kanca(f):
    s = Lab(30, 40)
    s.rod(0, -18, 0, 4, STEEL, 2).cut().tube([(0, 4), (1, 11), (-5, 14), (-10, 9), (-9, 3)], STEEL, 2.6, 1.4).cut().ball(0, -15, 5, 4, RED).cut()
    eye(s, 0, -15, 2.6, (0, .6), "f0b429")
    return s.flat().finish()


# ---------------------------------------------------------------- 3. cip sehri

def sigorta(f):
    """Sigorta kutusu: 0 atik (uyur), 1 takili."""
    s = Lab(60, 72)
    s.box(-22, -28, 44, 56, "8d97b4", 4, 3).dither(.25).cut().box(-16, -22, 32, 32, "26324a", 2, 2).cut()
    if f:
        eye(s, -7, -8, 5, (.2, .1), "8dff8a"); eye(s, 7, -8, 5, (-.2, .1), "8dff8a"); s.flat(); grin(s, 0, 2, 7); s.flat()
    else:
        for x in (-7, 7): s.fl(x - 4, -8, x + 4, -7, "9ab0ff", 2)
        s.fr(-3, 1, 6, 2, "9ab0ff").flat()
    s.rod(0, 20, 0 if f else 0, 12 if f else 26, GREEN if f else RED, 4).cut().box(-9, 17, 18, 5, IRON, 1).cut()
    s.poly([(12, -38), (4, -26), (10, -26), (5, -16), (18, -30), (12, -30)], GOLD, 1).cut()
    s.glow(0, -6, 30, "8dff8a" if f else "ff5a4a", .5 if f else .28)
    return s.finish()


def musteri(f):
    """Musteri: 'Biraz daha ferah olsun.' 0 ister, 1 begenir, 2 kopurur."""
    s = Lab(110, 124); b = f == 2; c = "e8957a" if b else SKIN
    s.poly([(-40, 60), (-34, 26), (-14, 18), (14, 18), (34, 26), (40, 60)], NAVY, 5).dither(.25).cut()
    s.poly([(-12, 18), (12, 18), (0, 44)], WHITE, 1).cut().poly([(-4, 20), (4, 20), (7, 46), (0, 54), (-7, 46)], RED, 1.5).cut()
    s.rod(0, 20, 0, 8, c, 9).cut().ball(0, -14, 27, 29, c).cut()
    # Tarak izli az sac, kulak, gozluk.
    s.ball(-28, -12, 5, 8, c).ball(28, -12, 5, 8, c).cut()
    s.poly([(-26, -20), (-22, -40), (0, -48), (24, -38), (26, -20), (16, -33), (-8, -36)], "3a2a3e", 2).cut()
    for x, r in ((-11, 9), (11, 9)):
        s.fe(x, -14, r + 2, r + 2, INK); eye(s, x, -14, r - 1, (.1, .1) if not b else (0, .5), "4a86d8" if not b else RED, .2 if f == 1 else 0, c)
    s.fr(-3, -15, 6, 2, INK).flat()
    if b:
        s.fl(-20, -30, -5, -24, INK, 3).fl(20, -30, 5, -24, INK, 3).flat(); cry(s, 0, 8, 15, 8); s.flat()
        for side in (-1, 1): s.poly([(side * 30, -38), (side * 38, -46), (side * 34, -34)], WHITE, 1).cut()
    elif f == 1:
        maw(s, 0, 5, 17, 5, 5, 3); s.flat()
    else:
        maw(s, 0, 6, 13, 3.4, -2, 4); s.flat()
    s.rod(34, 42, 42, 24, NAVY, 7, 6).cut().poly([(33, -6), (49, -6), (46, 18), (36, 18)], WHITE, 2).cut().box(31, -10, 20, 5, WOOD, 1, 1).cut()
    s.fr(37, 2, 9, 6, LEAF).flat().ball(41, 16, 8, 6, c).cut()
    for i in range(3): s.rod(35, 11 + i * 4, 46, 11 + i * 4, c, 1.8)
    s.cut()
    return s.finish()


def bardak(f):
    """Ters cevrilmis bardak: 0 kapali, 1 sasirmis."""
    s = Lab(66, 72)
    s.poly([(-15, -26), (15, -26), (24, 28), (-24, 28)], RED, 5).dither(.3).cut().box(-26, 24, 52, 7, WHITE, 2, 2).cut()
    s.ball(0, -26, 15, 4, ramp(RED)[4], 0, .8).cut()
    for i in range(3): s.fl(-20 + i, -8 + i * 11, 20 - i, -8 + i * 11, ramp(RED)[1])
    s.flat()
    if f: eye(s, -7, 2, 6, (0, -.6), "26324a"); eye(s, 8, 2, 6, (0, -.6), "26324a"); s.flat(); cry(s, 0, 15, 5, 4)
    else: eye(s, -7, 2, 5, (.4, .1), "26324a", .4, RED); eye(s, 8, 2, 5, (.4, .1), "26324a", .4, RED); s.flat().fr(-4, 13, 9, 2, INK)
    return s.flat().finish()


def cip(f):
    s = Lab(44, 40)
    for i in range(4):
        for side in (-1, 1): s.box(-12 + i * 7, side * 13 - 3, 3, 6, STEEL, 1, 0)
    s.cut().box(-15, -11, 30, 22, GOLD, 3, 2).dither().cut()
    eye(s, -5, -1, 4, (.2, .2), "e07a1f"); eye(s, 6, -1, 4, (-.2, .2), "e07a1f"); s.flat(); grin(s, 0, 6, 6); s.flat().glow(0, 0, 20, "ffe08a", .6)
    return s.finish()


def tezgah(f):
    """Bardakcinin kutusu."""
    s = Lab(260, 60)
    s.box(-124, -22, 248, 44, CARD, 4, 2).dither(.3).cut().box(-126, -27, 252, 9, "c08a4a", 3, 1).cut()
    s.poly([(-40, -16), (-10, -16), (-14, 20), (-44, 20)], "c9b98a", 1).cut()
    s.fl(-110, 4, -70, 4, ramp(CARD)[1], 2).fl(-110, 11, -80, 11, ramp(CARD)[1], 2).flat().text(52, -6, "KAYBEDEN YOK", "7a4a22").text(52, 6, "(KAZANAN DA)", "7a4a22").flat()
    return s.finish()


def mesaj(f):
    """Zincir mesaj: 0 yolda, 1 patlamak uzere, 2 ucuyor."""
    s = Lab(66, 58); c = [PAPER, "ffb39a", GOLD][f]
    s.box(-24, -13, 48, 32, c, 3, 2).dither(.15).cut().poly([(-24, -13), (24, -13), (0, 7)], ramp(c)[2], 1.5).cut()
    s.ball(0, 5, 5.5, 5.5, RED).cut()
    eye(s, -12, 9, 4, (.2, -.2), "8154b8"); eye(s, 12, 9, 4, (-.2, -.2), "8154b8"); s.flat()
    s.tube([(20, -13), (25, -19), (21, -25)], WOOD, 1.6).cut().ball(20, -26, 3 + f, 3 + f, "ffe08a").cut(False, False)
    s.glow(20, -26, 12, ORANGE, .7)
    for x in (-6, 0, 6): s.fr(x - 1, 14, 2, 3, INK)
    return s.flat().finish()


# ---------------------------------------------------------------- 4. gpu colu

def kum(f):
    """Katin ustune yigilan kum."""
    s = Lab(96, 52); c = "e0a860"
    s.poly([(-44, 22), (-38, 2), (-24, -10 - f * 3), (-6, -4), (10, -14 + f * 2), (28, -6), (40, 6), (45, 22)], c, 4).dither(.4).cut()
    for i in range(22): s.fr(-38 + hashed(i, 1) * 76, -2 + hashed(i, 2) * 20, 2, 1, ramp(c)[1 + 3 * (i % 2)])
    s.flat().tube([(20, -4), (21, -16)], LEAF, 3).tube([(20, -10), (26, -12), (26, -17)], LEAF, 2).cut()
    for side in (-1, 1): s.fr(side * 7 - 6, 6, 5, 2, INK)
    s.fr(-7, 12, 7, 1, INK)
    return s.flat().finish()


def coin(f):
    """SLOPCOIN: 0 cikiyor, 1 aya gidiyor, 2 cakildi."""
    s = Lab(96, 96); c = GOLD if f < 2 else "9a8a7a"
    for side in (-1, 1): s.rod(side * 12, 28, side * 15, 38, WOOD, 3).cut().ball(side * 18, 40, 7, 3.4, WHITE).cut()
    s.ball(0, 0, 32, 32, ramp(c)[2], 0, .3).cut().ball(0, 0, 26, 26, c, 0, .72).dither(.2).cut(True, False)
    for i in range(24): s.fr(math.cos(i * .2618) * 29 - 1, math.sin(i * .2618) * 29 - 1, 2, 2, ramp(c)[1])
    s.flat()
    if f == 2:
        dead(s, -10, -6, 5); dead(s, 10, -6, 5); s.flat(); maw(s, 0, 12, 11, 3, -4, 4); s.flat().fl(-4, -26, 3, -12, INK, 2).fl(3, -12, -3, -2, INK, 2).flat()
    else:
        for x in (-10, 10):
            eye(s, x, -6, 8, (.1, -.3 if f else .2), "e07a1f")
            if f: s.poly([(x + math.cos(i * 1.2566 - 1.57) * 6, -6 + math.sin(i * 1.2566 - 1.57) * 6) for i in (0, 2, 4, 1, 3)], "ff5a3c", 0)
        s.flat(); maw(s, 0, 11, 15, 6 if f else 4, 4, 3, bool(f)); s.flat()
        if f: s.glow(0, 0, 46, "ffe08a", .6)
    return s.finish()


def borsa(f):
    """Ayakli ekran: egriyi oyun cizer."""
    s = Lab(240, 176)
    for side in (-1, 1): s.rod(side * 50, 56, side * 66, 84, IRON, 4).cut()
    s.box(-114, -84, 228, 144, "6a5648", 6, 5).dither(.25).grain(RUST, .12, 9).cut().box(-104, -74, 208, 116, "101a20", 3, 3).cut()
    s.box(-104, 44, 76, 12, WHITE, 1).cut().text(-66, 46, "SLOPCOIN", RED).flat()
    for i, c in enumerate((GREEN, GOLD, RED)): s.ball(88 - i * 13, 50, 4, 4, c).cut()
    return s.finish()


def dugme(f):
    """HEPSINI KABUL ET: 0 yukarida, 1 basili, 2 tutusmus."""
    s = Lab(150, 110); d = [0, 9, 4][f]; c = [GREEN, "8ed454", ORANGE][f]
    s.poly([(-66, 48), (-54, 10), (54, 10), (66, 48)], IRON, 5).dither(.25).cut()
    for i in range(6): s.fp([(-58 + i * 21, 40), (-48 + i * 21, 40), (-52 + i * 21, 48), (-62 + i * 21, 48)], GOLD)
    s.flat().ball(0, 10, 50, 13, DARK, 0, .6).cut()
    s.box(-44, -16 + d, 88, 26 - d, ramp(c)[2], 4, 4).ball(0, -16 + d, 44, 15, c, 0, .35).dither(.2).cut()
    if f == 2:
        dead(s, -14, -14, 5); dead(s, 14, -14, 5); s.flat(); cry(s, 0, -3, 10, 5)
        for x, h in ((-26, 20), (0, 28), (24, 22)): s.poly([(x - 8, -20), (x + 8, -20), (x + 3, -20 - h * .5), (x, -22 - h), (x - 4, -20 - h * .5)], "ff8129", 2)
        s.cut().glow(0, -26, 44, ORANGE, .5)
    else:
        eye(s, -15, -17 + d, 7, (0, -.2), "26324a", 0 if not f else .5, c, ry=6); eye(s, 15, -17 + d, 7, (0, -.2), "26324a", 0 if not f else .5, c, ry=6); s.flat(); maw(s, 0, -7 + d, 13, 3, 2.4, 3)
    s.flat().box(-34, 22, 68, 13, WHITE, 1).cut().text(0, 25, "KABUL ET", LEAF).flat()
    return s.finish()


def bomba(f):
    s = Lab(44, 56)
    s.poly([(-10, -12), (-15, -24), (15, -24), (10, -12)], IRON, 2).cut().ball(0, 4, 14, 18, "4f6a3a").dither(.3).cut()
    s.fp([(-14, 4), (14, 4), (13, 9), (-13, 9)], GOLD).flat()
    eye(s, -5, 13, 3.6, (0, .5), "d8433b"); eye(s, 5, 13, 3.6, (0, .5), "d8433b"); s.flat()
    if f: s.glow(0, 4, 24, RED, .6)
    return s.finish()


# ---------------------------------------------------------------- 5. tapinak

def goz(f):
    """Ana Model'in kapak altindaki gozu: 0 kapali, 1 aralik, 2 acik."""
    s = Lab(330, 190)
    s.ball(0, 0, 150, 78, "4a3a78", 0, .3).dither(.35).cut()
    for i in range(14):
        a = i * .4488
        s.rod(math.cos(a) * 146, math.sin(a) * 74, math.cos(a) * 160, math.sin(a) * 86, STEEL, 4, 2)
    s.cut()
    gap = [0, 20, 52][f]
    if gap:
        s.ball(0, 0, 112, gap + 3, INK).cut(False, False).ball(0, 0, 108, gap, "ece6fa").cut(False, False)
        for i in range(10):
            a = i * .628 + .2
            s.tube([(math.cos(a) * 104, math.sin(a) * gap * .94), (math.cos(a + .1) * 80, math.sin(a + .1) * gap * .8), (math.cos(a) * 62, math.sin(a) * gap * .5)], "d8607a", 1)
        s.flat()
        r = min(gap - 1, 44)
        for px, py, u, v in s._span(-46, -46, 46, 46):
            q = math.hypot(u, v)
            if q <= 44 and abs(v) < gap * math.sqrt(max(0, 1 - (u / 108) ** 2)):
                spoke = math.sin(math.atan2(v, u) * 18) * .16
                s._put(px, py, "a45ae0" if q > 38 else "6fd8f0", .2 + (1 - q / 44) * .7 + spoke if q > 18 else None)
                if q <= 18: s.cur[px, py] = (INK, None)
        s.cut(False, False).fe(-12, -min(14, gap * .5), 8, min(6, gap * .3), "ffffff").fr(10, 8, 5, 4, "cfe8ff").flat()
    # Kapaklar: metal petal.
    for side in (-1, 1):
        rim = [(x, side * (gap * math.sqrt(max(0, 1 - (x / 114) ** 2)))) for x in range(-114, 115, 12)]
        s.poly(rim + [(120, side * 12), (84, side * 56), (0, side * 71), (-84, side * 56), (-120, side * 12)], "7a62b8", 5).dither(.3).cut()
        for x in (-70, -35, 0, 35, 70):
            y0, y1 = side * (gap * math.sqrt(max(0, 1 - (x / 114) ** 2)) + 6), side * (66 - abs(x) * .22)
            if side * (y1 - y0) > 4: s.fl(x * .96, y0, x, y1, ramp("7a62b8")[1], 2)
        s.flat()
    if not f:
        s.fl(-108, 0, 108, 0, INK, 3).flat()
        for x in range(-90, 91, 30): s.fl(x, 2, x * 1.04, 12, INK, 2)
        s.flat()
    s.glow(0, 0, 160, "b48aff" if f < 2 else "ff5a7a", .3)
    return s.finish()


def kisi(f):
    """0 kese kagidi, 1 insan cikti, 2 robot cikti."""
    s = Lab(96, 104); c = [CARD, SKIN, STEEL][f]
    s.poly([(-36, 50), (-28, 26), (-10, 20), (10, 20), (28, 26), (36, 50)], ["6a5a8a", GREEN, IRON][f], 4).dither(.25).cut()
    if f == 0:
        s.poly([(-26, 26), (-28, -30), (-20, -36), (-12, -31), (-2, -38), (8, -32), (18, -37), (27, -30), (26, 26)], c, 4).dither(.3).cut()
        s.fl(-20, -20, -16, 18, ramp(c)[1]).fl(18, -24, 21, 16, ramp(c)[1]).flat()
        s.fe(-10, -6, 7, 6, INK).fe(10, -6, 7, 6, INK).fe(-9, -5, 2.6, 2.6, WHITE).fe(9, -5, 2.6, 2.6, WHITE).flat().fr(-7, 9, 14, 2, INK).fr(-3, 11, 6, 1, INK).flat()
    elif f == 1:
        s.rod(0, 24, 0, 10, c, 8).cut().ball(0, -8, 24, 26, c).cut().ball(-24, -6, 4, 7, c).ball(24, -6, 4, 7, c).cut()
        for i in range(9): s.rod(-22 + i * 5.5, -22, -26 + i * 6.5, -34 - 5 * hashed(i, 4), "4a2e22", 4, 2)
        s.ball(0, -26, 22, 10, "4a2e22").cut()
        for x in (-9, 9): eye(s, x, -6, 6, (0, .1), "6a4a2a", .35, c); s.fl(x - 5, 3, x + 5, 4, ramp(c)[1], 2)
        s.flat().tube([(-7, 12), (0, 14), (7, 11)], INK, 1).cut(False, False).fr(-14, 8, 2, 1, ramp(c)[1]).flat()
    else:
        s.rod(0, 24, 0, 10, DARK, 6).cut().box(-26, -34, 52, 46, c, 5, 4).dither(.25).cut().box(-20, -26, 40, 28, "101a28", 3, 3).cut()
        eye(s, -9, -13, 7, (.2, 0), "ff5a4a"); eye(s, 9, -13, 7, (-.2, 0), "ff5a4a"); s.flat().fr(-14, -1, 28, 2, "ff5a4a").flat()
        s.rod(0, -34, 0, -44, IRON, 2).cut().ball(0, -46, 4, 4, RED).cut()
        # Kese kagidindan kalan parca.
        s.poly([(-28, 0), (-20, 6), (-12, 1), (-4, 8), (-6, 22), (-28, 24)], CARD, 2).cut()
    return s.finish()


def cizim(f):
    """Oyuncunun ilk hayatindaki cizimleri: kedi, ev, gunes, balik, ailesiz bir el."""
    s = Lab(70, 62); c = "fbf6e6"
    s.poly([(-29, -24), (28, -26), (30, 23), (-27, 25)], c, 2).cut(); p = "3a3a48"
    if f == 0:
        s.fe(0, 2, 13, 8, p).fe(0, 2, 11.5, 6.5, "f0a24a").fe(12, -7, 7, 6, p).fe(12, -7, 5.6, 4.6, "f0a24a").fl(7, -11, 8, -17, p).fl(8, -17, 12, -12, p).fl(13, -12, 18, -17, p).fl(18, -17, 18, -10, p)
        for i in range(6): s.fl(-11 + i * 4, 8, -12 + i * 4, 16, p)
        s.fr(10, -9, 2, 2, p).fr(15, -9, 2, 2, p).fl(-12, -1, -20, -10, p)
    elif f == 1:
        s.fl(-13, 16, -13, -3, p, 2).fl(13, 16, 13, -3, p, 2).fl(-14, 16, 14, 16, p, 2).fl(-17, -2, 0, -17, RED, 2).fl(17, -2, 0, -17, RED, 2).fr(-4, 5, 8, 11, "6a4a2a").fr(4, -2, 6, 5, "7ab8e8").fl(9, -15, 9, -20, p, 2).fl(12, -21, 17, -22, "9a9aa8")
    elif f == 2:
        s.fe(0, 0, 10, 10, "ffc93c")
        for i in range(10): s.fl(math.cos(i * .628) * 13, math.sin(i * .628) * 13, math.cos(i * .628) * 19, math.sin(i * .628) * 19, ORANGE, 2)
        s.fr(-5, -3, 2, 3, p).fr(3, -3, 2, 3, p).fl(-5, 4, 0, 6, p).fl(0, 6, 5, 4, p)
    elif f == 3:
        s.fe(-2, 0, 14, 9, "4a86d8").fp([(10, 0), (21, -9), (21, 9)], "4a86d8").fe(-9, -2, 2, 2, p).fl(0, -7, 0, 6, "8ec0ff", 2).fl(5, -6, 5, 5, "8ec0ff", 2)
        for i in range(3): s.fe(-19 - (i % 2) * 3, -8 - i * 5, 2, 2, "8ec0ff")
    else:
        s.fp([(-12, 17), (-10, 0), (10, 0), (12, 17)], "f7c9a0")
        for i in range(5): s.fl(-9 + i * 4.5, 0, -13 + i * 6.5, -14 - 4 * (i in (1, 2, 3)), "f7c9a0", 3)
        s.fl(-9, 9, 6, 7, "e08a7a").text(17, 12, "5", RED)
    s.flat().box(-8, -30, 16, 8, "e8d27a", 1).cut()
    return s.finish()


def pence(f):
    """Ana Model'in kol kancasi: 1 kavramis."""
    s = Lab(66, 84); w = [17, 10][f]
    s.rod(0, -40, 0, -10, STEEL, 4).cut().box(-9, -30, 18, 10, "7a62b8", 2, 2).cut().ball(0, -6, 12, 10, "7a62b8").dither().cut()
    for side in (-1, 1): s.tube([(side * 8, 0), (side * (w + 4), 10), (side * w, 26), (side * (w - 7), 32)], STEEL, 4, 2).cut()
    eye(s, 0, -6, 6, (0, .5), "ff5a7a"); s.flat().glow(0, -6, 18, "ff5a7a", .4)
    return s.finish()


# ---------------------------------------------------------------- ortak olaylar

def bosalt(f):
    """KUTUYU BOSALT dugmesi: 0-3 catlar, 4 parcalanir."""
    s = Lab(190, 140); d = min(f, 3) * 2
    s.poly([(-84, 60), (-74, -6), (74, -6), (84, 60)], "f0b429", 5).dither(.2).cut()
    for i in range(7): s.fp([(-80 + i * 24, 59), (-73 + i * 23, 46), (-62 + i * 23, 46), (-68 + i * 24, 59)], INK)
    s.flat().ball(0, -4, 62, 17, DARK, 0, .6).cut()
    if f < 4:
        s.box(-54, -34 + d, 108, 32 - d, ramp(RED)[2], 5, 5).ball(0, -34 + d, 54, 19, RED, 0, .35).dither(.2).cut()
        eye(s, -18, -34 + d, 8, (.2, .3), "f0b429", .3 if f < 2 else 0, RED, ry=7); eye(s, 18, -34 + d, 8, (-.2, .3), "f0b429", .3 if f < 2 else 0, RED, ry=7); s.flat()
        if f < 2: maw(s, 0, -20 + d, 17, 4, 3, 3)
        else: cry(s, 0, -19 + d, 11, 6)
        s.flat()
        for i in range(f):
            for a, b in (((-40 + i * 34, -44), (-30 + i * 32, -30)), ((-30 + i * 32, -30), (-38 + i * 30, -18)), ((-30 + i * 32, -30), (-20 + i * 30, -24))): s.fl(a[0], a[1] + d, b[0], b[1] + d, INK, 2)
        s.flat()
    else:
        for i in range(11):
            a = math.pi + i * .314
            s.poly([(math.cos(a) * 20, -8 + math.sin(a) * 8), (math.cos(a) * 58, -8 + math.sin(a) * 50), (math.cos(a + .2) * 46, -8 + math.sin(a + .2) * 44)], RED, 2).cut()
        s.glow(0, -20, 60, ORANGE, .6)
    s.box(-60, 12, 120, 26, WHITE, 2, 2).cut().text(0, 15, "KUTUYU", RED).text(0, 26, "BOŞALT", RED).flat()
    return s.finish()


def kapak(f):
    """Kutunun kapagi: ekranin tepesine iner."""
    s = Lab(330, 66)
    s.box(-160, -40, 320, 52, "7d8aa8", 6, 4).dither(.3).grain("6a7694", .3, 9).cut().box(-150, 10, 300, 10, IRON, 3, 2).cut()
    for i in range(10): s.box(-140 + i * 29, 18, 18, 9, "e8e2d0", 2, 1)
    s.cut()
    for x in (-60, 60): eye(s, x, -8, 11, (0, .6), "ff5a4a", .35, "7d8aa8"); s.flat()
    for i in range(3):
        a = i * 2.094 - 1.57
        s.tube([(math.cos(a) * 14, -10 + math.sin(a) * 12), (math.cos(a + 1.3) * 15, -10 + math.sin(a + 1.3) * 13)], GREEN, 3.4, 2.6).cut()
        s.poly([(math.cos(a + 1.3 + j) * r, -10 + math.sin(a + 1.3 + j) * r * .86) for j, r in ((-.1, 8), (.0, 21), (.5, 14))], GREEN, 1).cut()
    return s.finish()


def el(f):
    """Alti parmakli hirsiz: 0 acik, 1 kavramis, 2 cani yandi."""
    s = Lab(150, 170)
    s.poly([(-26, 84), (-22, 40), (22, 40), (26, 84)], WHITE, 4).cut()
    for i in range(3): s.fp([(-25 + i * .6, 80 - i * 14), (25 - i * .6, 80 - i * 14), (24 - i * .6, 73 - i * 14), (-24 + i * .6, 73 - i * 14)], INK)
    s.flat().box(-26, 34, 52, 11, "2a2436", 3, 3).cut()
    c = SKIN if f < 2 else "ff8a7a"
    for i in range(6):
        x = -40 + i * 16; long_ = 34 + 13 * math.sin(i * .628)
        if f == 1: pts = [(x * .6, 4), (x * .98, -14), (x * .92, -30), (x * .6, -34)]
        elif f == 2: pts = [(x * .6, 4), (x, -14), (x * 1.3 + (6 if i % 2 else -6), -long_ + 6)]
        else: pts = [(x * .6, 4), (x * .95, -16), (x * 1.12, -long_ - 6)]
        s.tube(pts, c, 9, 7.4).cut()
        tip = pts[-1]
        if f != 1: s.ball(tip[0] * 1.02, tip[1] - 3, 4.4, 4, "f7cfc0", 0, .6).flat()
    s.ball(0, 14, 34, 27, c).dither(.18).cut()
    s.box(-32, 2, 64, 17, "2a2436", 2, 6).cut()
    if f == 2: dead(s, -14, 10, 5, WHITE); dead(s, 14, 10, 5, WHITE); s.flat(); cry(s, 0, 28, 9, 6)
    else: eye(s, -14, 10, 7, (.4, -.3), "f0b429"); eye(s, 14, 10, 6, (.4, -.3), "f0b429"); s.flat(); grin(s, 0, 28, 12, 3.4, 3)
    return s.flat().finish()


def reklam(f):
    """Reklam pencereleri; X'i oyun cizer."""
    s = Lab(204, 210); c = ["d8433b", "35a99a", "8154b8"][f]
    s.box(-98, -100, 196, 200, CREAM, 4, 3).cut().box(-94, -96, 188, 18, c, 3, 1).cut().text(-30, -92, ["VİRÜS BULUNDU", "SENİ SEVEN VAR", "ZENGİN OL"][f], WHITE).flat()
    s.box(-88, -72, 176, 112, ["2a1a2e", "12333a", "2a1e4a"][f], 3, 2).dither(.5).cut()
    if f == 0:
        for i in range(9): s.ball(-70 + (i * 53) % 146, -58 + (i * 37) % 84, 7, 6, "63b84e").cut()
        s.ball(0, -16, 34, 30, "63b84e").dither(.3).cut()
        for i in range(8): s.rod(math.cos(i * .785) * 32, -16 + math.sin(i * .785) * 28, math.cos(i * .785) * 44, -16 + math.sin(i * .785) * 39, "63b84e", 3, 5)
        s.cut(); eye(s, -11, -22, 9, (.3, .3), RED); eye(s, 12, -22, 8, (-.3, .3), RED); s.flat(); maw(s, 0, -2, 17, 6, 3, 3); s.flat()
        words = ("KULENDE 37 VİRÜS VAR", "38 OLDU")
    elif f == 1:
        pts = [(34, -34), (20, -52), (-4, -56), (-28, -44), (-42, -20), (-38, 8), (-20, 22)]
        s.tube(pts, SHRIMP, 20, 9).dither(.2).cut()
        for x, y in ((14, -54), (-6, -56), (-26, -45), (-39, -24), (-40, -2)): s.fl(x + 4, y - 14, x - 2, y + 14, ramp(SHRIMP)[1], 2)
        s.flat(); eye(s, 32, -36, 10, (.1, 0), "26324a"); s.flat().fr(27, -20, 16, 3, "d84a6a").flat()
        for i in range(5): s.fl(30 + i * 4, -47, 33 + i * 5, -54, INK, 1)
        s.flat().ball(56, -4, 9, 8, "ff5a7e").ball(70, -4, 9, 8, "ff5a7e").poly([(47, -1), (79, -1), (63, 17)], "ff5a7e").cut()
        words = ("BU KARİDES 2 KM", "UZAĞINDA VE BEKAR")
    else:
        for i in range(7): s.ball(-60 + i * 20, 26 - 5 * (i % 2), 14, 7, GOLD, 0, .5).cut()
        s.ball(0, -18, 27, 28, SKIN).cut().poly([(-28, -28), (28, -28), (20, -50), (-20, -50)], "26324a", 3).cut().box(-34, -31, 68, 6, "26324a", 2, 2).cut()
        for x in (-10, 10): eye(s, x, -18, 7, (0, 0), "63b84e"); s.text(x, -21, "$", INK)
        s.flat(); maw(s, 0, -3, 18, 5, 4, 3); s.flat()
        words = ("3 KAT AL 5 ÖDE", "SON 4 SANİYE (2019)")
    s.box(-88, 48, 176, 44, WHITE, 2, 2).cut().text(0, 54, words[0], c).text(0, 68, words[1], INK).flat()
    s.box(-34, 79, 68, 11, c, 2, 2).cut().text(0, 81, "TIKLAMA", WHITE).flat()
    return s.finish()


def carpi(f):
    """Reklamin kacan X'i: bacaklari var."""
    s = Lab(50, 54); k = [-3, 3, 0][f]
    for side in (-1, 1): s.rod(side * 6, 12, side * 7 + k * side, 21, INK, 2).cut().ball(side * 8 + k * side, 22, 4.6, 2.4, WHITE).cut()
    s.box(-17, -20, 34, 33, RED, 4, 3).dither(.2).cut()
    s.fl(-9, -13, 9, 5, WHITE, 4).fl(9, -13, -9, 5, WHITE, 4).flat()
    if f == 2: s.fe(-6, -11, 3, 3, WHITE).fe(6, -11, 3, 3, WHITE).fr(-7, -11, 3, 1, INK).fr(5, -11, 3, 1, INK).fe(0, 7, 4, 3, INK)
    else: eye(s, -6, -11, 4, (.5, 0), "26324a"); eye(s, 6, -11, 4, (.5, 0), "26324a")
    return s.flat().finish()


def kutu(f):
    """Indirim bandinda gecen kutu; 1 altin etiketli."""
    s = Lab(120, 112)
    s.box(-54, -50, 108, 100, CARD, 5, 2).dither(.3).cut().box(-48, -44, 96, 58, ["3a3358", "6a3a28"][f], 3, 2).cut()
    s.box(-48, 18, 96, 26, WHITE, 1, 1).cut()
    s.fr(-6, -50, 12, 6, "c9b98a").flat()
    return s.finish()


def etiket(f):
    s = Lab(60, 44); c = [RED, GREEN][f]
    s.poly([(-26, 0), (-14, -15), (26, -15), (26, 15), (-14, 15)], c, 3).dither(.2).cut().fe(-15, 0, 3, 3, INK).flat().text(7, -3, ["-%99", "-%120"][f], WHITE).flat()
    return s.finish()


def tugla(f):
    s = Lab(76, 52)
    s.box(-32, -18, 64, 38, "c4583a", 4, 2).grain("a84428", .4, 5).dither(.2).cut()
    for x in (-16, 2, 20): s.fe(x - 2, -14, 5, 2.4, INK)
    s.flat(); eye(s, -11, 0, 6, (.3, 0), "f0b429", .4, "c4583a"); eye(s, 10, 0, 6, (-.3, 0), "f0b429", .4, "c4583a"); s.flat().fr(-8, 11, 17, 2, INK).flat()
    return s.finish()


def karo(f):
    """Captcha kareleri: 0-3 karides var, 4-7 yok."""
    s = Lab(60, 60); back = ["3a7a8a", "8a5a3a", "4a3a78", "3a7a4a", "3a6a9a", "8a7a3a", "7a3a5a", "4a5a6a"][f]
    s.box(-28, -28, 56, 56, back, 2, 0).dither(.5).cut(False, False)
    if f < 4:
        flip = -1 if f in (1, 3) else 1
        k = [1, .9, .62, 1][f]; ox, oy = [(0, 2), (0, 0), (10, 8), (-2, 6)][f]
        P = lambda x, y: (ox + x * flip * k, oy + y * k)
        s.tube([P(18, -4), P(12, -14), P(0, -17), P(-12, -11), P(-17, 1), P(-14, 13)], SHRIMP, 9 * k, 4 * k).cut()
        for x, y in ((8, -15), (-2, -16), (-11, -11), (-16, -2)): s.fl(*P(x + 1, y - 6), *P(x - 1, y + 6), ramp(SHRIMP)[1])
        s.flat(); eye(s, *P(16, -6), 4 * k + .6, (.3 * flip, 0), "26324a"); s.flat()
        if f == 3: s.rod(-20, -9, 6, -14, "3a3050", 2.6).cut().poly([(-14, -11), (-13, -23), (-1, -25), (1, -14)], "3a3050", 2).cut().fl(-13, -13, 0, -16, "d8504a", 2)
        if f == 2: s.ball(-14, -8, 10, 9, "c9a24a").cut()
    elif f == 4:
        s.ball(0, 6, 15, 14, "f0a24a").poly([(-14, -2), (-15, -18), (-4, -8)], "f0a24a").poly([(14, -2), (15, -18), (4, -8)], "f0a24a").cut(); eye(s, -6, 3, 4, (0, 0), "63b84e"); eye(s, 6, 3, 4, (0, 0), "63b84e"); s.flat().fr(-2, 10, 4, 2, INK).flat()
    elif f == 5:
        s.tube([(-17, -10), (-10, 6), (4, 13), (18, 10)], "f7d13a", 7, 5).cut(); eye(s, -6, 5, 3.4, (0, 0), "8a5a3a"); eye(s, 4, 9, 3, (0, 0), "8a5a3a"); s.flat()
    elif f == 6:
        s.poly([(-10, 20), (-12, -8), (0, -20), (12, -8), (10, 20)], "4a86d8", 4).cut().tube([(-9, 0), (0, -10), (9, 0)], WHITE, 3).cut()
    else:
        s.rod(-15, 8, 15, -8, "d8604a", 8).cut().tube([(-12, 2), (-4, 6), (2, -4), (12, -8)], "f7d13a", 2).cut(); eye(s, 9, -9, 3, (0, 0), "26324a"); s.flat()
    return s.finish(False)


def hakim(f):
    """Yapay hakim: 0 dinler, 1 tokmagi indirir, 2 uydurma ictihat okur."""
    s = Lab(150, 130)
    s.poly([(-44, 60), (-38, 14), (-16, 4), (16, 4), (38, 14), (44, 60)], "3a2a4a", 5).dither(.25).cut()
    s.poly([(-10, 6), (10, 6), (6, 30), (0, 24), (-6, 30)], WHITE, 1).cut()
    s.box(-26, -46, 52, 48, STEEL, 5, 5).dither(.2).cut().box(-20, -36, 40, 26, "101a28", 3, 3).cut()
    # Bukleli peruk.
    for side in (-1, 1):
        for i in range(5): s.ball(side * (27 + 2 * math.sin(i)), -42 + i * 11, 8, 7, "e8e2d6").cut()
    for i in range(5): s.ball(-20 + i * 10, -50, 8, 7, "f4eee2").cut()
    iris = "5fe6f0"
    if f == 2: s.text(0, -28, "404", iris).flat()
    else: eye(s, -9, -24, 6, (0, .3 if f == 0 else 0), iris); eye(s, 9, -24, 6, (0, .3 if f == 0 else 0), iris); s.flat()
    if f == 1: cry(s, 0, -4, 8, 4)
    else: s.fr(-8, -6, 16, 2, INK)
    s.flat()
    a, b = ((44, 30), (56, -22)) if f != 1 else ((44, 30), (62, 32))
    s.rod(36, 24, *a, "3a2a4a", 7).cut().rod(*a, *b, WOOD, 3).cut()
    if f != 1: s.rod(b[0] - 11, b[1] - 3, b[0] + 11, b[1] + 3, WOOD, 7).cut()
    else: s.rod(b[0], b[1] - 11, b[0] + 2, b[1] + 11, WOOD, 7).cut()
    s.box(-70, 44, 140, 18, WOOD, 4, 2).dither(.3).cut().box(48, 40, 22, 6, "6a4028", 2, 1).cut()
    return s.finish()


PAGES = {"hurda": 6, "kamyon": 2, "torba": 3, "miknatis": 2, "araba": 2, "terazi": 1, "baloncuk": 4, "kova": 5, "damla": 2, "havya": 2, "davul": 2, "nota": 3, "av": 7, "kanca": 1,
         "sigorta": 2, "musteri": 3, "bardak": 2, "cip": 1, "tezgah": 1, "mesaj": 3, "kum": 2, "coin": 3, "borsa": 1, "dugme": 3, "bomba": 2, "goz": 3, "kisi": 3, "cizim": 5, "pence": 2,
         "bosalt": 5, "kapak": 1, "el": 3, "reklam": 3, "carpi": 3, "kutu": 2, "etiket": 2, "tugla": 1, "karo": 8, "hakim": 3}
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "td")


def render(name):
    page = strip([globals()[name](f) for f in range(PAGES[name])])
    page.save(os.path.join(OUT, "ev_%s.png" % name))
    return name, page.size


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with Pool(8) as pool:
        for name, size in pool.imap_unordered(render, sys.argv[1:] or list(PAGES)):
            print(name, size)
