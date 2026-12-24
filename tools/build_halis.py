# HALIS NASYON'u (Ana Model'in v0.1'i, World 2'nin anlaticisi) uretir:  python -X utf8 tools/build_halis.py
# Kare sirasi scripts/halis_art.gd'deki Mug ile aynidir. Alnindaki SICAKLIK DUGMESI ruh halidir:
# kirmizida atar tutar, sifirda ne dedigini bilir. Cizim araci pixel_lab.py'dir (ikinci nesil).
import math
import os
from multiprocessing import Pool

from pixel_lab import BAYER, INK, Lab, bolt, dead, eye, hashed, maw, mix, ramp, strip

CASE, CASE2, RUST = "d6c094", "a8946e", "a8562e"
RED, GOLD, NAVY, TAPE, GLOVE = "d8433b", "e8b03a", "323a68", "a9adbb", "f4f0ea"
HOSE, STEEL, WOOD, SHOE = "565070", "9aa4bc", "9a6238", "7a4630"
HOT, COLD = "ff8a3a", "58b4ff"

GOOF, GOOF_2, BLINK, TALK, SHOUT, LOCK, LOCK_TALK, SIDE, CALM, CALM_TALK, POKED, SNORT, FURY, FURY_TALK, DREAD, LICK = range(16)
# Gozler screen_shatter.gd'nin karanlikta parlattigi yerdedir; degistirme.
EYE_L, EYE_R = (-14, -39), (17, -37)


def dial(s, x, y, r, level, frost=False):
    """Sicaklik dugmesi: mavi-kirmizi kadran, ibre level (0-1) kadar doner."""
    s.fe(x, y, r + 4.6, r + 4.6, INK)
    for i in range(48):
        k = i / 47; a = math.radians(140 + 260 * k)
        c = mix("3f86ff", "7ad0f0", k * 3) if k < .33 else mix("7ad0f0", "ffd23f", (k - .33) * 3) if k < .66 else mix("ffd23f", "ff3a26", (k - .66) * 3)
        if k > level + .03: c = mix(c, INK, .42)
        s.fe(x + math.cos(a) * (r + 2.2), y + math.sin(a) * (r + 2.2), 1.9, 1.9, c)
    face = "9fc4e8" if frost else mix("4a4468", "f0481e", (level - .5) * 2.2) if level > .5 else "4a4468"
    s.flat().ball(x, y, r - .4, r - .4, face, 0, .35).cut()
    for i in range(12): s.fr(x + math.cos(i * .5236) * (r - 2) - .5, y + math.sin(i * .5236) * (r - 2) - .5, 1, 1, mix(face, INK, .45))
    a = math.radians(140 + 260 * level)
    s.fl(x + math.cos(a) * r * .1, y + math.sin(a) * r * .1, x + math.cos(a) * (r - 1.6), y + math.sin(a) * (r - 1.6), "ffffff", 2)
    s.fr(x - r * .5, y - r * .6, 2, 2, "ffe0c0" if level > .5 else "ffffff")
    return s.flat()


def glove(s, x, y, turn=-1.57, pose="wave", k=1.0, c=GLOVE):
    """Alti parmakli cizgi film eldiveni. turn: elin baktigi yon."""
    ux, uy = math.cos(turn), math.sin(turn)
    s.rod(x - ux * 9 - uy * 3.6, y - uy * 9 + ux * 3.6, x - ux * 9 + uy * 3.6, y - uy * 9 - ux * 3.6, c, 2.6).cut()
    if pose == "wave":
        for i in range(6):
            a = turn + (-1.24 + i * .46)
            size = (9, 12, 13.5, 13.5, 12, 9.5)[i] * k
            s.rod(x + math.cos(a) * 5, y + math.sin(a) * 5, x + math.cos(a) * (4 + size), y + math.sin(a) * (4 + size), c, 2.7, 2.9).cut()
    elif pose == "point":
        s.rod(x + ux * 4, y + uy * 4, x + ux * 17, y + uy * 17, c, 2.9).cut()
        for i in range(5):
            q = -5.4 + i * 2.7
            s.ball(x + ux * 6 - uy * q, y + uy * 6 + ux * q, 2.7, 2.7, c).cut()
    elif pose == "grip":
        for i in range(6):
            q = -6 + i * 2.4; far = 7.6 - abs(i - 2.5) * 1.1
            s.rod(x - uy * q, y + ux * q, x + ux * far - uy * q, y + uy * far + ux * q, c, 2.1).cut()
    s.ball(x, y, 7.6, 7, c, turn).cut()
    for q in (-3, 0, 3): s.fl(x - ux * 1 - uy * q, y - uy * 1 + ux * q, x - ux * 5 - uy * q, y - uy * 5 + ux * q, ramp(c)[1])
    return s.flat()


def ribbon(s, x, y, lift, flip=1):
    """Seritli kablodan biyik: iki kanat, uclari konektorlu."""
    for side in (-1, 1):
        pts = [(0, 0), (6, -2), (13, 1 - lift * .5), (20, .4 - lift * 1.2), (27, -4 - lift * 2)]
        for i in range(5):
            c = RED if i == 0 else ("dfe2ec", "a9aec4")[i % 2]
            for (ax, ay), (bx, by) in zip(pts, pts[1:]): s.fl(x + side * ax, y + ay + i, x + side * bx, y + by + i, c)
        s.cut()
        u, v = x + side * 29, y + pts[-1][1] + 2.5
        s.box(u - 3, v - 5, 6, 10, "2c2a3e", 1, 0).cut()
        for i in range(3): s.fr(u - 1 + side, v - 3 + i * 3, 2, 1, GOLD)
        s.flat()
    return s.ball(x, y + 1.5, 3.4, 3.4, "d8a05a").cut()


def webcam(s, x, y, f, look=(0, 0), lens="7a6ae0"):
    """Sag goz: bantla tutturulmus kamera."""
    s.poly([(x - 15, y - 5), (x + 15, y - 9), (x + 15, y - 3), (x - 15, y + 2)], TAPE, 1).cut()
    s.ball(x, y, 10, 10, "5a5e78", 0, .3).cut().ball(x, y, 7.4, 7.4, "c4c8d6", 0, .7).cut().fe(x, y, 6, 6, "100c1c").flat()
    if f == POKED: dead(s, x, y, 3, "ff5a4a"); return s.flat()
    if f == BLINK:
        s.fe(x, y, 6, 6, "3c3a52").fr(x - 6, y, 12, 1, INK)
        for i in range(4): s.fl(x + math.cos(i * 1.57 + .5) * 6, y + math.sin(i * 1.57 + .5) * 6, x + math.cos(i * 1.57 + 1.4) * 1.5, y + math.sin(i * 1.57 + 1.4) * 1.5, "6a6884")
        return s.flat()
    u, v = x + look[0] * 2, y + look[1] * 2
    s.fe(u, v, 4, 4, ramp(lens)[2]).fe(u, v + 1, 2.8, 2.4, ramp(lens)[4]).fe(u, v, 1.7, 1.7, INK).fr(u - 3, v - 3, 2, 2, "ffffff")
    return s.flat().ball(x + 8, y - 8, 2, 2, "ff4a3a" if f not in (LOCK, LOCK_TALK) else "6ae0ff").cut()


def halis(f):
    s = Lab(150, 184)
    cold, calm, rage, dread = f in (LOCK, LOCK_TALK), f in (CALM, CALM_TALK), f in (FURY, FURY_TALK), f == DREAD
    level = {GOOF: .88, GOOF_2: .96, BLINK: .88, TALK: .92, SHOUT: 1, SIDE: .62, CALM: .5, CALM_TALK: .5, POKED: .3, SNORT: .38, FURY: 1, FURY_TALK: 1, LICK: .8}.get(f, 0)
    stiff = cold or calm or dread
    b = {GOOF_2: 2, TALK: -1, SHOUT: -3, POKED: 5, SNORT: -3, LICK: -1, SIDE: 1}.get(f, 0)
    hx = {GOOF: -2, GOOF_2: 2, BLINK: -2, TALK: 3, SHOUT: -3, POKED: 5, SIDE: 3, LICK: 3}.get(f, 0)
    k = hx * .5
    hot = not stiff and f != SNORT

    # Fis kuyrugu: prizde degil, yine de calisir
    s.tube([(-22, 40), (-38, 48), (-46, 62), (-38, 74), (-50, 78)], "3a3654", 2.2).cut().box(-61, 73, 11, 9, "3a3654", 2).fr(-65, 74, 4, 2, STEEL).fr(-65, 79, 4, 2, STEEL).cut()

    # Bacaklar: biri gercek ayakkabili, biri tuvalet pompasi
    s.rod(-13, 48, -17, 60, STEEL, 3).rod(-17, 60, -14, 71, STEEL, 3).cut().ball(-17, 60, 4, 4, RUST).cut()
    s.ball(-18, 75, 15, 6.4, SHOE).ball(-26, 74, 7.6, 6.4, SHOE).cut().fr(-32, 79, 29, 2, "e8dcc4").flat()
    for i in range(3): s.fl(-20 + i * 4, 70, -17 + i * 4, 74, "f0e4cc")
    s.flat()
    s.rod(13, 48, 15, 66, WOOD, 3.4).cut()
    s.fp([(4, 80), (6, 71), (11, 65), (19, 65), (24, 71), (27, 80)], INK)
    s.ball(15, 74, 10, 10, RED).cut().ball(15, 79, 13.4, 3.4, RED, 0, .3).cut()

    # Govde: paslanmis kasa. Yan yuzu gorunur, onde iki surucu yuvasi ve izgara
    s.poly([(25 + k, -7 + b), (33 + k, -2 + b), (35, 46), (27, 52)], mix(CASE, INK, .34), 2).grain(RUST, .34, 6, 3).cut()
    s.poly([(-26 + k, -5 + b), (25 + k, -7 + b), (27, 52), (-28, 53)], CASE, 3).grain(RUST, .27, 7, 11).dither(.16).cut()
    s.fr(-20 + k, 9 + b, 32, 7, "2a2436").fr(-18 + k, 12 + b, 22, 1, "6a647e").fr(7 + k, 11 + b, 3, 3, "7ad08a" if not cold else "6ae0ff").flat()
    # CD tepsisi dil gibi disarida
    s.box(-22 + k, 18 + b, 36, 7, CASE2, 1).cut()
    if hot: s.ball(-4 + k, 25 + b, 13, 3.6, "c8ccd8", 0, .7).cut().fe(-4 + k, 25 + b, 3, 1.2, INK).flat()
    s.ball(19 + k * .8, 13 + b, 3.4, 3.4, "7a7690", 0, .3).cut()
    for i in range(4): s.fr(-20 + k * .4, 38 + i * 3, 21, 1, ramp(CASE)[0])
    s.flat()
    for x, y in ((-23 + k, -1 + b), (21 + k, -3 + b), (-24, 48), (23, 47)): bolt(s, x, y)
    s.flat()
    # Koli bandi: capraz yama ve kose sargisi
    s.poly([(-29 + k * .6, 24 + b), (-23 + k * .6, 19 + b), (-7, 38), (-13, 43)], TAPE, 1).cut().poly([(-10, 23 + b), (-5, 28 + b), (-23, 43), (-28, 38)], TAPE, 1).cut()
    s.poly([(17, 44), (35, 40), (35, 48), (18, 52)], TAPE, 1).cut()
    # v0.1 etiketi
    s.poly([(0, 30 + b * .5), (25, 27 + b * .5), (26, 37 + b * .5), (1, 40 + b * .5)], "f7e27a", 1).cut().text(13, round(30 + b * .5), "v0.1", "9a2a32").flat()

    # Sol kol: hortum gibi ince, ucunda alti parmak
    reach = {GOOF: (-55, -14, -1.62), GOOF_2: (-53, -9, -2.0), BLINK: (-55, -14, -1.62), TALK: (-52, 2, -2.35), SHOUT: (-55, -31, -1.72), POKED: (-52, 18, 2.7), SIDE: (-37, 34, .5), LICK: (-52, 8, -2.2),
             SNORT: (-2, -62, .1), FURY: (-58, -18, -1.6), FURY_TALK: (-54, -26, -1.6)}.get(f)
    shoulder = (-26 + k, 5 + b)
    if f == SNORT: arm = None
    elif stiff:
        # Dogru durus: el gogsun ustunde
        s.tube([shoulder, (-42, 16), (-40, 28), (-24, 24)], HOSE, 3.4).cut()
        glove(s, -15, 20, -.25, "grip" if f != LOCK_TALK else "point"); arm = None
    else:
        x, y, a = reach
        s.tube([shoulder, (-40, 20 + b if y < 10 else 24), ((x - 40) / 2 - 4, (y + 28) / 2), (x - math.cos(a) * 9, y - math.sin(a) * 9)], HOSE, 3.2).cut()
        glove(s, x, y, a, "grip" if f in (SIDE, FURY) else "wave")
    # Sag kol: cubugu tutar (el ayri sayfadadir)
    s.tube([(28 + k, 5 + b), (41, 20 + b * .5), (48, 16), (47, 8)], HOSE, 3.4).cut()

    # Boyun: yay
    for i in range(4): s.rod(-7 + hx * .6, -4 + b - i * 2.4, 7 + hx * .6, -5.4 + b - i * 2.4, STEEL, 1.4).cut()
    # Papyon: egri takilmis, puanli
    t = 0 if stiff else .24 + .05 * hx
    def spin(x, y): return k + x * math.cos(t) - y * math.sin(t), -3 + b + x * math.sin(t) + y * math.cos(t)
    for side in (-1, 1): s.poly([spin(0, 0), spin(side * 17, -8), spin(side * 19, 0), spin(side * 17, 8)], RED, 2).cut()
    for x, y in ((-12, -2), (-14, 4), (12, -3), (14, 3), (8, 1), (-7, 1)): s.fr(*spin(x, y), 2, 2, "ffe0c8")
    s.flat().ball(*spin(0, 0), 4.4, 4.4, RED).cut()

    head(s, f, hx, b, level, cold, calm, rage, dread)
    if f == SNORT:
        # Dugmeyi kendi eliyle sifira ceviriyor
        s.tube([shoulder, (-52, -6), (-54, -38), (-38, -56), (-21, -62)], HOSE, 3.2).cut()
        glove(s, -13 + hx, -62 + b, .05, "grip")

    if dread:
        for spot, (c, d) in list(s.base.items()): s.base[spot] = (mix(c, "0a0612", .76), d)
        for x, y in (EYE_L, EYE_R): s.fe(x, y, 5, 5, "1a0408").fe(x, y, 2.4, 2.4, "ff3b2e").fr(x - 1, y - 1, 1, 1, "ffd0c0")
        s.fp([(-25, -24), (-12, -16), (14, -16), (28, -24), (22, -9), (2, -5), (-18, -9)], "0a0410")
        for i in range(10): s.fp([(-20 + i * 4.5, -20 + 3 * math.sin(i / 9 * math.pi)), (-16.5 + i * 4.5, -20 + 3 * math.sin(i / 9 * math.pi)), (-18 + i * 4.5, -11)], "c8bfa0")
        s.flat()
    if cold:
        for spot, (c, d) in list(s.base.items()): s.base[spot] = (mix(c, "4a8ae0", .17), d)
        s.glow(0, -34, 57, COLD, .24)
    elif hot:
        # Kizgin dugme cevresini de aydinlatir
        for (px, py), (c, d) in list(s.base.items()):
            far = math.hypot(px - 75 - 3 - hx, py - 92 + 65 - b)
            if 16 < far < 40:
                k = math.floor((40 - far) / 24 * 4 + BAYER[py % 4][px % 4] / 16) / 4
                s.base[px, py] = (mix(c, "ff5a1e", k * (.62 if rage or f == SHOUT else .42)), d)
        s.glow(3 + hx, -56 + b, 32, "ff4a1e" if rage else HOT, .5 if rage else .4)
    return s.finish()


def head(s, f, hx, b, level, cold, calm, rage, dread):
    """Tost makinesi ile tupler ekranin karisimi."""
    def p(pts): return [(x + hx, y + b) for x, y in pts]
    # Ust yarikta tost
    up = {SHOUT: -7, POKED: -13, FURY: -6, FURY_TALK: -9, GOOF_2: -2}.get(f, 0)
    if not dread:
        s.poly(p([(20, -58 + up), (20, -74 + up), (24, -79 + up), (36, -78 + up), (39, -73 + up), (38, -58 + up)]), "5a3a30" if rage else "d09a52", 2).cut()
        s.poly(p([(23, -60 + up), (23, -73 + up), (26, -76 + up), (34, -75 + up), (36, -72 + up), (35, -60 + up)]), "7a5a48" if rage else "f0c882", 1).flat()
    # Yan kol
    s.fr(40 + hx, -52 + b, 5, 26, INK).flat().box(39 + hx, -36 + b if cold or calm else -50 + b, 9, 7, RED, 2, 2).cut()
    # Kasa: koseleri siskin
    s.box(-41 + hx, -66 + b, 83, 60, CASE, 5, 9).grain(RUST, .25, 8, 21).dither(.16).cut()
    s.fr(16 + hx, -65 + b, 26, 3, INK).flat()
    for i in range(5): s.fr(-39 + hx, -50 + b + i * 5, 3, 2, ramp(CASE)[0])
    for x, y in ((-37, -61), (-37, -13), (36, -13)): bolt(s, x + hx, y + b)
    s.flat()
    # Ekran
    s.box(-35 + hx, -55 + b, 72, 46, "5a5064", 3, 9).cut()
    glass = {True: "1c3f78"}.get(cold, "8a2420" if rage else "2c4a58" if calm else "6a3440" if f == SNORT else "8a3a34")
    s.box(-32 + hx, -52 + b, 66, 40, glass, 1, 9)
    for (x, y), (c, d) in list(s.cur.items()): s.cur[x, y] = (c, .42 if y % 3 == 0 else .66)
    s.cut(False, False)
    if f in (POKED, SHOUT, FURY_TALK):
        for i in range(4): s.fr(-31 + hx, -48 + b + i * 9 + hashed(i, f) * 4, 64, 2, mix(glass, "ffffff", .22))
        s.flat()
    # Yuvarlak cizgi film yuzu
    skin = "a8c8f0" if cold else "e8cf86" if calm else "f0784a" if rage else "f4c25a"
    s.ball(1 + hx, -31 + b, 29, 20.4, skin, 0, .25)
    screen = {(int(x + 75 + hx), int(y + 92 + b)) for x in range(-32, 34) for y in range(-52, -12)}
    for spot in list(s.cur):
        if spot not in screen: del s.cur[spot]
    s.cut(True, False)
    if not cold and not calm: s.fe(-22 + hx, -24 + b, 4, 2.4, "f0885a").fe(24 + hx, -24 + b, 4, 2.4, "f0885a").flat()
    s.fr(-29 + hx, -49 + b, 9, 2, mix(skin, "ffffff", .7)).fr(-29 + hx, -47 + b, 3, 5, mix(skin, "ffffff", .7)).flat()

    # Sol goz ekrandadir, sag goz kamera
    ex, ey, cx, cy = EYE_L[0] + hx, EYE_L[1] + b, EYE_R[0] + hx, EYE_R[1] + b
    look = {GOOF: (-.6, .3), GOOF_2: (.5, -.4), TALK: (.4, .3), SHOUT: (0, -.5), SIDE: (.9, .2), LOCK: (0, .25), LOCK_TALK: (0, .15), CALM: (0, 0), CALM_TALK: (0, 0), SNORT: (.7, -.9), LICK: (.8, .7)}.get(f, (0, 0))
    if f == BLINK: s.fe(ex, ey, 9.4, 9.4, INK).fe(ex, ey, 8.4, 8.4, ramp(skin)[2]).fr(ex - 8, ey + 1, 17, 2, INK).fl(ex - 7, ey + 3, ex - 9, ey + 6, INK).fl(ex + 7, ey + 3, ex + 9, ey + 6, INK).flat()
    elif f == POKED: s.fe(ex, ey, 9.4, 9.4, INK).fe(ex, ey, 8.4, 8.4, "fff3dc"); dead(s, ex, ey, 4); s.flat()
    elif calm: eye(s, ex, ey, 10, look, "c8a030"); s.fe(ex, ey, 2, 2, INK).flat()
    elif rage:
        eye(s, ex, ey, 9.4, (.2, .1), "ff3a26", 0, skin, "ffe0c0"); s.flat()
        for i in range(5): s.fl(ex + math.cos(i * 1.1 + 2) * 9, ey + math.sin(i * 1.1 + 2) * 9, ex + math.cos(i * 1.1 + 2.3) * 5.4, ey + math.sin(i * 1.1 + 2.3) * 5.4, "d8433b")
        s.flat()
    elif cold: eye(s, ex, ey, 9, look, "3f7ae0", .40, ramp(skin)[2]); s.flat().fl(ex - 7, ey + 11, ex + 5, ey + 12, ramp(skin)[1]).flat()
    elif f == SIDE: eye(s, ex, ey, 9, look, "3f9a6a", .46, ramp(skin)[2]); s.flat()
    else: eye(s, ex, ey, 9.6, look, "3f9a6a", 0, skin); s.flat()
    if not dread: webcam(s, cx, cy, f, look, "58c8ff" if cold else "ff5a3a" if rage else "7a6ae0")
    if cold or f == SIDE:
        # Kameranin kapagi yarim inik
        for px, py, u, v in s._span(cx - 7, cy - 7, cx + 7, cy - 1):
            if (u - cx) ** 2 + (v - cy) ** 2 <= 49: s._put(px, py, "3c3a52" if v < cy - 2 else INK, None)
        s.flat()
    # Kaslar: elektrik bandi
    lift = {SHOUT: -4, SNORT: -4, SIDE: 3, LICK: -2, GOOF_2: -1}.get(f, 0)
    if rage: left, right = [(-26, -57), (-3, -47)], [(7, -46), (30, -56)]
    elif cold: left, right = [(-25, -48), (-5, -54)], [(9, -52), (28, -46)]
    elif calm: left, right = [(-26, -55), (-4, -55)], [(8, -52), (28, -52)]
    else: left, right = [(-26, -50 + lift), (-4, -55 + lift)], [(9, -53 - lift * .4), (27, -50 - lift)]
    for (ax, ay), (bx, by) in (left, right): s.fl(ax + hx, ay + b, bx + hx, by + b, "2a2438", 4)
    s.cut()

    # Agiz biyigin altinda
    mx, my = 1 + hx, -17 + b
    if f == LOCK: s.fl(mx - 9, my + 1, mx - 5, my - 1, INK, 2).fl(mx - 5, my - 1, mx + 6, my - 1, INK, 2).fl(mx + 6, my - 1, mx + 10, my + 1, INK, 2).flat()
    elif f == LOCK_TALK: s.fe(mx, my, 7, 3.4, INK).fr(mx - 5, my - 3, 10, 2, "e8f0ff").flat()
    elif f == CALM: s.fl(mx - 13, my - 4, mx - 9, my, INK, 2).fl(mx - 9, my, mx + 10, my, INK, 2).fl(mx + 10, my, mx + 14, my - 4, INK, 2).flat()
    elif f == CALM_TALK: s.fp([(mx - 14, my - 4), (mx + 15, my - 4), (mx + 10, my + 4), (mx - 9, my + 4)], INK).fr(mx - 10, my - 3, 22, 3, "fff8e8"); [s.fr(mx - 7 + i * 4, my - 3, 1, 3, "b8a890") for i in range(5)]; s.flat()
    elif f == SIDE: s.fl(mx - 7, my + 2, mx + 3, my, INK, 2).fl(mx + 3, my, mx + 12, my + 3, INK, 2).flat()
    elif f == SNORT: s.fe(mx, my + 1, 4, 4, INK).flat()
    elif rage:
        tall = 5 if f == FURY_TALK else 3
        s.fp([(mx - 18, my - 5), (mx + 19, my - 5), (mx + 22, my + tall), (mx - 21, my + tall)], INK)
        for i in range(8): s.fr(mx - 16 + i * 4.3, my - 4, 3, 3, "fff0d0").fr(mx - 18 + i * 4.8, my + tall - 3, 3, 3, "d8c090")
        s.flat()
    elif f == LICK:
        s.fp([(mx - 17, my - 6), (mx + 19, my - 6), (mx + 10, my + 4), (mx - 8, my + 4)], INK).flat()
        # Dil fis kagidindan; kendi kamerasini yalar
        s.tube([(mx + 4, my), (mx + 22, my + 1), (mx + 31, my - 10), (cx + 6, cy + 4)], "ee7f98", 4.4, 5).cut()
        s.fl(mx + 8, my, mx + 22, my, "b8456a").fl(mx + 22, my, mx + 29, my - 10, "b8456a").flat()
    elif not dread:
        w, h, bend = {GOOF: (21, 5.4, 6), GOOF_2: (22, 5.8, 7), BLINK: (21, 5.4, 6), TALK: (15, 6.4, 2), SHOUT: (21, 7.4, 4), POKED: (14, 5, -3)}[f]
        maw(s, mx, my - 1, w, h, bend, 5, f in (TALK, SHOUT)); s.flat()
        # Altin dis
        s.fr(mx + 5, my - 4, 3, 3, GOLD).flat()
    lift = {GOOF: 1, GOOF_2: 3, TALK: 0, SHOUT: 4, POKED: 5, FURY: 3, FURY_TALK: 5, LOCK: -2, LOCK_TALK: -2, SIDE: -1, LICK: 2}.get(f, 1)
    ribbon(s, 1 + hx, -29 + b, lift)

    # Mezuniyet kepi: yan takilmis, puskulu sallanir
    if cold: q, w, tip = (-18, -70), 0, (-44, -52)
    else: q, w, tip = (-22, -69), -.30, (-50 - hx, -50)
    def c(x, y): return q[0] + hx + x * math.cos(w) - y * math.sin(w), q[1] + b + x * math.sin(w) + y * math.cos(w)
    s.poly([c(-14, -5), c(14, -5), c(15, 6), c(-15, 6)], NAVY, 2).cut()
    s.poly([c(-29, -9), c(-2, -16), c(28, -9), c(1, -2)], NAVY, 2, .14).cut().poly([c(-29, -9), c(1, -2), c(1, 0), c(-29, -7)], mix(NAVY, INK, .4), 1).poly([c(1, -2), c(28, -9), c(28, -7), c(1, 0)], mix(NAVY, INK, .5), 1).cut(False)
    s.ball(*c(0, -9), 2.4, 1.8, GOLD).cut()
    x0, y0 = c(-27, -8)
    s.fl(*c(0, -9), x0, y0, GOLD, 2).fl(x0, y0, tip[0] + hx, tip[1] + b, GOLD, 2).cut()
    s.poly([(tip[0] + hx - 3, tip[1] + b), (tip[0] + hx + 3, tip[1] + b), (tip[0] + hx + 4, tip[1] + b + 10), (tip[0] + hx - 4, tip[1] + b + 10)], GOLD, 1).cut()

    # Sicaklik dugmesi alnin ortasinda
    dial(s, 3 + hx, -65 + b, 12, level, cold)
    if cold:
        for x, y, t in ((-2, -53, 5), (4, -52, 8), (10, -53, 5), (-34, -7, 7), (-27, -7, 4), (30, -7, 6)): s.poly([(x + hx - 2, y + b), (x + hx + 2, y + b), (x + hx, y + b + t)], "c8ecff", 1)
        s.cut()
    elif rage or f == SHOUT:
        for side, x in ((-1, -46), (1, 52)):
            for i in range(3 if rage else 2): s.ball(x + hx + side * i * 6, -56 + b - i * 5, 5 - i, 4 - i * .8, "e8e0e8")
        s.cut()


def el(f):
    """Cubugu kavrayan alti parmakli eldiven; govdenin ustune biner."""
    s = Lab(26, 26)
    s.ball(1, 0, 8, 7.4, GLOVE).cut()
    for i in range(6): s.rod(-7, -6.4 + i * 2.5, 2, -6.8 + i * 2.5, GLOVE, 1.7).cut()
    return s.finish(border=False)


def cubuk(f):
    """0: sahte diplomali isaret cubugu. 1: hayalindeki altin asa."""
    s = Lab(58, 128)
    if f == 0:
        s.rod(0, 56, 0, -14, WOOD, 2.8, 2.2).cut().ball(0, 58, 4, 4, RED).cut()
        s.poly([(-4, 12), (4, 10), (4, 16), (-4, 18)], TAPE, 1).cut()
        # Rulo diploma: ucunda sarmal, ortasinda kurdele ve muhur
        s.rod(0, -14, 0, -50, "f0e2bc", 10).cut()
        s.ball(0, -53, 10.4, 5, "f8f0d4", 0, .8).cut()
        for i in range(26): s.fr(math.cos(i * .5) * (9 - i * .3), -53 + math.sin(i * .5) * (4 - i * .13), 1.4, 1, "b89a64")
        s.flat()
        for y in (-44, -40, -20, -16): s.fl(-6, y, 5, y + 1, "c8b07a")
        s.flat().box(-11, -35, 22, 8, RED, 2, 0).cut().ball(3, -31, 6.4, 6.4, GOLD, 0, .4).cut().text(4, -34, "6", "7a2a20").flat()
        s.poly([(-2, -26), (3, -26), (-1, -11), (-6, -13)], RED, 1).poly([(4, -26), (9, -26), (12, -12), (7, -13)], RED, 1).cut()
    else:
        s.rod(0, 56, 0, -20, GOLD, 3.4).cut().ball(0, 57, 4.6, 4.6, "58c8ff").cut()
        for i in range(12):
            a = math.tau * i / 12
            s.poly([(math.cos(a - .16) * 15, -38 + math.sin(a - .16) * 15), (math.cos(a) * 25, -38 + math.sin(a) * 25), (math.cos(a + .16) * 15, -38 + math.sin(a + .16) * 15)], "ffd86a", 1)
        s.cut().ball(0, -38, 15, 15, GOLD, 0, .3).cut().ball(0, -38, 10, 10, "f8f0d4", 0, .7).cut().text(1, -41, "100", "9a2a32").flat()
        s.box(-13, -18, 26, 6, GOLD, 2, 2).cut().glow(0, -38, 28, "ffe08a", .4)
    return s.finish(border=f == 1)


def yakin(f):
    """Ekrani kaplayan yuz (320x180). Goz bebekleri disaridan cizilir: merkezler (-76,-8) ve (74,-4). 1: agzi acik."""
    s = Lab(320, 180)
    s.box(-160, -90, 320, 180, CASE, 6, 0).grain(RUST, .3, 14, 5).dither().cut(False)
    s.box(-150, -72, 300, 168, "4a4054", 5, 18).cut().box(-142, -64, 284, 156, "7a201c", 2, 18)
    for (x, y), (c, d) in list(s.cur.items()): s.cur[x, y] = (c, .36 if y % 4 < 1 else .62)
    s.cut(False, False).ball(0, 14, 138, 84, "e8884a", 0, .25).dither().cut()
    s.ball(-76, -8, 58, 56, ramp("e8884a")[2], 0, .6).flat()
    s.fe(-76, -8, 51, 51, INK).ball(-76, -8, 48, 48, "f4ddd0", 0, .35).flat()
    for a in range(0, 360, 24):
        q, k = math.radians(a + 7), .56 + .10 * (a % 5)
        x1, y1, x2, y2 = -76 + math.cos(q) * 47, -8 + math.sin(q) * 47, -76 + math.cos(q + .2) * 48 * k, -8 + math.sin(q + .2) * 48 * k
        s.fl(x1, y1, x2, y2, "cf4038", 2).fl(x2, y2, -76 + math.cos(q + .5) * 48 * (k - .12), -8 + math.sin(q + .5) * 48 * (k - .12), "cf4038")
    s.flat()
    s.poly([(10, -34), (150, -60), (150, -40), (12, -14)], TAPE, 2).cut()
    s.ball(74, -4, 54, 54, "5a5e78", 0, .3).cut().ball(74, -4, 46, 46, "b8bccc", 0, .7).cut().fe(74, -4, 41, 41, "150c1a").flat()
    for r, c in ((36, "2a1430"), (28, "3a1836")): s.fe(74, -4, r, r, c)
    s.fe(56, -24, 9, 6, "8a7ab0").flat().ball(120, -50, 6, 6, "ff3a26").cut()
    for side in (-1, 1): s.poly([(side * 138, -74), (side * 142, -56), (side * 20, -14), (side * 14, -32)], "241c30", 3).cut()
    dial(s, 0, -72, 22, 1)
    top, low = (62, 86) if f == 0 else (56, 95)
    s.fp([(-74, top), (74, top), (92, low), (-92, low)], INK)
    for i in range(10):
        s.fr(-70 + i * 14, top + 2, 12, 13 + i * 7 % 4, ("f0e2b0", "e2cf92", GOLD)[i % 3]).fr(-80 + i * 16, low - 15 + i * 5 % 4, 13, 18, ("dcc98a", "f0e2b0", "b98f3c")[i % 3])
    s.flat()
    for side in (-1, 1):
        pts = [(0, 40), (30, 34), (62, 42), (96, 38), (124, 22)]
        for i in range(8):
            c = RED if i == 0 else ("dfe2ec", "a9aec4")[i % 2]
            for (ax, ay), (bx, by) in zip(pts, pts[1:]): s.fl(side * ax, ay + i * 2.6, side * bx, by + i * 2.6, c, 3)
        s.cut().box(side * 130 - 9, 16, 18, 34, "2c2a3e", 2, 0).cut()
        for i in range(5): s.fr(side * 131 - 2, 20 + i * 6, 5, 3, GOLD)
        s.flat()
    return s.ball(0, 46, 14, 12, "d8904a").cut().finish(border=False)


SHEETS = {"halis": (halis, 16), "halis_el": (el, 1), "halis_cubuk": (cubuk, 2), "halis_yakin": (yakin, 2)}
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "halis")


def job(task):
    name, f = task
    return SHEETS[name][0](f)


if __name__ == "__main__":
    os.makedirs(ROOT, exist_ok=True)
    tasks = [(name, f) for name, (_, count) in SHEETS.items() for f in range(count)]
    with Pool(4) as pool: cells = dict(zip(tasks, pool.map(job, tasks)))
    for name, (_, count) in SHEETS.items():
        page = strip([cells[name, f] for f in range(count)])
        page.save(os.path.join(ROOT, name + ".png"), optimize=True)
        print(name, *cells[name, 0].size, count)
