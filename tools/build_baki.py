# BAKI.BAK'i ve bes dalini (formunu) cizer:  python -X utf8 tools/build_baki.py [baki | baki_kart | baki_buyuk]
# Baki bir yedek kasetidir: makaralari gozu, sokulen bandi atkisidir. Heykel dili build_cast3.py ile aynidir.
#   baki        merdivendeki kucuk hali: her form icin 3 kare (dur, kirp, konus)
#   baki_kart   form kartindaki portre, baki_buyuk film ve donusum sahnesi
import functools
import math
import sys

import build_cast3 as cast
from build_cast3 import Lab3, turn3
from pixel_lab import INK

# kabuk, etiket, bant, goz isigi, koyu parca
FORMS = [
    ("sade", "8f9bb8", "f7eedb", "6a3f34", "7fe8ff", "3c4562"),
    ("istif", "f0b32c", "fff2c4", "8a4a1c", "fff27a", "7a4a1a"),
    ("hinc", "c8342e", "ffd9c4", "2c1a24", "ff7a3a", "4a1420"),
    ("uyku", "8d7be0", "e9e2ff", "4a5aa8", "b8c8ff", "3e3478"),
    ("kibir", "f1ecf6", "fffaf0", "b8264e", "ff9ad8", "8a7aa0"),
    ("obur", "6cb84a", "eaf7c8", "a83a5a", "d8ff5a", "2f5a34"),
]


def baki(f, zoom=1.0, w=96, h=100, poses=True):
    kind, pose = (f // 3, f % 3) if poses else (f, 0)
    name, shell, label, tape, eye, dark = FORMS[kind]
    s = Lab3(w, h, "7fd6ff", .45)
    s.zoom = zoom
    bob = 1.2 if pose == 2 else 0
    wide, tall = (31, 21) if name == "obur" else (27, 19)
    tilt = {"sade": -.07, "istif": .05, "hinc": .10, "uyku": -.2, "kibir": -.03, "obur": .04}[name]
    cy = -4 + bob

    # ---- arkadakiler
    if name == "istif":  # sirtinda cekmece yigini
        for i, (x, y, r) in enumerate(((-15, -31, -.12), (11, -29, .1), (-3, -40, .04))):
            s.fresh().brick(x, y, -14, 12, 7, 8, ("a8693c", "8a5a3a", "b87a44")[i], 1.5, turn3(0, 0, r)).egg(x, y, -5, 2, 2, 2, "ffe27a")
    if name == "kibir":  # CD hale ve pelerin
        s.fresh().disc3(0, cy - 13, -14, 31, 1.4, lambda x, y, z: ("bfeaff", "ffd0ee", "fff4b8", "d0c4ff")[int((math.atan2(y, x) + math.pi) * 2.6) % 4], .8)
        s.fresh().plate(0, 22, -11, [(-20, -20), (20, -20), (33, 23), (21, 19), (11, 24), (0, 19), (-11, 24), (-21, 19), (-33, 23)], 2, "a81e48", .8)
    if name == "hinc":  # kopuk banttan boynuzlar
        for d in (-1, 1): s.fresh().chain([(d * 17, cy - 15, -2), (d * 25, cy - 28, -3), (d * 21, cy - 40, -2)], tape, 5.5, .8, 2)
    s.bake(ao=.3).cut()

    # ---- bacaklar, arka kol
    for d in (-1, 1):
        fx = d * (13 if name != "uyku" else 15)
        s.fresh().bone((d * 9, cy + 15, -1), (fx, 33, 0), dark, 3.4, 3).egg(fx + d * 2, 36, 3, 7.5, 4.6, 7, dark, 2)
    s.bake().cut()

    # ---- govde
    m = turn3(.16, 0, tilt)
    s.at((0, cy, 0), m)
    s.fresh().brick(0, 0, 0, wide, tall, 8, shell, 4)
    if name == "obur": s.egg(0, 5, 0, 32, 23, 14, shell, 6)
    s.fresh().brick(0, -5, 8.4, wide - 6, 11, 1.4, label, 1.2)
    if name != "obur": s.fresh().plate(0, 14.5, 8, [(-15, -3.5), (15, -3.5), (18, 4.5), (-18, 4.5)], 2.6, dark, .8)
    for x, y in ((-wide + 4, -tall + 4), (wide - 4, -tall + 4), (-wide + 4, tall - 4), (wide - 4, tall - 4)):
        s.fresh().disc3(x, y, 8 if name != "obur" else 11, 1.6, 1, dark, .4)
    s.bake(ao=.35).cut()

    # ---- makara gozler
    shut = pose == 1
    for d in (-1, 1):
        r = 8.6 if name != "istif" or d < 0 else 10.2
        ex, ey = d * 11.5, -5
        s.fresh().disc3(ex, ey, 10.4, r, 1.8, dark, .8)
        s.fresh().disc3(ex, ey, 12.6, r - 2, .8, "181020", .3)
        s.bake(ao=0).cut()
        x, y, _ = s.P(ex, ey, 13.6)
        k = zoom
        if shut:
            s.fl(x - 5 * k, y, x + 5 * k, y + 1 * k, eye, max(1, 1.6 * k)).lamp().flat()
            continue
        # Alti disli gobek isildar; goz bebegi odur.
        turn = .3 + d * .35 + pose * .5
        for i in range(6):
            a = turn + i * math.tau / 6
            s.fl(x + math.cos(a) * 2.6 * k, y + math.sin(a) * 2.6 * k, x + math.cos(a) * 5.6 * k, y + math.sin(a) * 5.6 * k, eye, max(1, 1.5 * k))
        s.fe(x, y, 3.3 * k, 3.3 * k, eye).fe(x, y, 1.4 * k, 1.4 * k, "ffffff").lamp().flat()
        # Kas ve kapaklar huyu soyler
        if name in ("hinc", "uyku", "kibir", "istif"):
            lid = {"hinc": (-6.4, -.42 * d), "uyku": (-2.6, .06 * d), "kibir": (-4.4, -.12 * d), "istif": (-8.2, .16 * d)}[name]
            s.fresh().brick(ex, ey + lid[0], 14, 9.6, 3.6 if name != "uyku" else 5.4, 2, shell, 1.2, turn3(0, 0, lid[1])).bake(ao=0).cut()
    # ---- agiz
    x, y, _ = s.P(0, 14, 12); k = zoom
    if name == "obur":
        s.fe(x, y - 1 * k, 17 * k, (9 if pose != 2 else 11) * k, "2a0f1c")
        for i in range(-3, 4):
            s.fp([(x + i * 4.4 * k - 2 * k, y - 8.5 * k + abs(i) * .8 * k), (x + i * 4.4 * k + 2 * k, y - 8.5 * k + abs(i) * .8 * k), (x + i * 4.4 * k, y - 3 * k)], "fff8e8")
        s.fe(x + 2 * k, y + 4 * k, 9 * k, 4 * k, "e8607e")
    elif pose == 2:
        s.fe(x, y, 6 * k, 3.4 * k, "1a0c14").fe(x, y + 1.4 * k, 3.4 * k, 1.5 * k, "e8607e")
    elif name == "hinc":
        for i in range(-3, 3): s.fl(x + i * 3.2 * k, y + (i % 2) * 3 * k - 1 * k, x + (i + 1) * 3.2 * k, y + ((i + 1) % 2) * 3 * k - 1 * k, "ffe0c4", max(1, 1.4 * k))
    else:
        bend = {"sade": 2.4, "istif": 4.2, "uyku": .4, "kibir": 1.6}[name]
        side = 3 if name in ("kibir", "sade") else 0
        for i in range(-4, 4):
            q = lambda j: (x + j * 1.7 * k, y + (bend * (1 - (j / 4) ** 2) + side * j / 6 * -1 - 1) * k)
            s.fl(*q(i), *q(i + 1), "fff4e0", max(1, 1.4 * k))
    s.flat()
    # Kirik kose ve dikis: herkes bir kere bozulmustur
    pts = [s.P(wide - 13, -tall + .5, 9)[:2], s.P(wide - 9, -tall + 6, 9)[:2], s.P(wide - 4, -tall + 5, 9)[:2], s.P(wide - 1, -tall + 12, 9)[:2]]
    for p, q in zip(pts, pts[1:]): s.fl(*p, *q, eye if name == "hinc" else INK, max(1, 1.2 * k))
    if name == "hinc": s.lamp()
    s.flat()
    s.at()

    # ---- bant atki: boynunda dolanir, ucu savrulur
    low = cy + tall + (3 if name == "obur" else 0)
    s.fresh().chain([(-wide + 5, low - 2, 9), (-9, low + 3, 13), (9, low + 3, 13), (wide - 5, low - 2, 9)], tape, 3.4, 3.4, 1)
    s.fresh().chain([(wide - 6, low - 1, 8), (wide + 4, low + 3, 5), (wide + 9, low - 5, 2), (wide + 15, low - 1, 0)], tape, 3.2, 1.6, 1)
    s.fresh().chain([(-10, low + 3, 14), (-13, low + 11, 14), (-9, low + 18, 13)], tape, 3, 1.8, 1)
    s.bake(ao=.2).cut()

    # ---- kollar
    def arm(d, hand, c=dark):
        a = (d * (wide - 1), cy + 5, 3)
        mid = ((a[0] + hand[0]) / 2 + d * 3, (a[1] + hand[1]) / 2 + 4, 7)
        s.fresh().bone(a, mid, c, 3, 2.8).bone(mid, hand, c, 2.8, 2.6).egg(*hand, 5, 4.8, 4.6, label, 1)
    up = -5 if pose == 2 else 0
    if name == "sade": arm(-1, (-35, 13, 10)); arm(1, (33, -13 + up, 9))
    elif name == "istif": arm(-1, (-20, 17, 18)); arm(1, (20, 17, 18))
    elif name == "hinc": arm(-1, (-34, 14 + up, 12)); arm(1, (34, 14 + up, 12))
    elif name == "uyku": arm(-1, (-31, 21, 9)); arm(1, (31, 21, 9))
    elif name == "kibir": arm(-1, (-24, 18, 16)); arm(1, (35, -16 + up, 9))
    else: arm(-1, (-37, 10, 12)); arm(1, (37, 4 + up, 12))
    s.bake(ao=.2).cut()

    # ---- huyun esyasi
    if name == "sade":  # parmaginda geri sar oku
        x, y, _ = s.P(36, -23 + up, 9)
        for q in (0, 6): s.fp([(x + (q - 7) * k, y), (x + q * k - 1 * k, y - 5 * k), (x + q * k - 1 * k, y + 5 * k)], eye)
        s.lamp().cut()
    elif name == "istif":
        for i, (x, y) in enumerate(((-12, 15), (-4, 12), (5, 14), (13, 12), (0, 19), (-8, 20), (9, 20))):
            s.fresh().disc3(x, y, 20 + i * .4, 5, 1.6, "ffd84a", .7, turn3(.3 * (i % 3 - 1), .4, 0))
        s.fresh().ring3(-28, 25, 14, 5, 1.2, "c8ccd8").bone((-28, 30, 14), (-30, 38, 14), "ffd84a", 1.5).bone((-27, 30, 14), (-24, 37, 14), "c8ccd8", 1.5)
        s.bake(ao=.2).cut()
    elif name == "uyku":
        s.fresh().chain([(-14, cy - 17, 4), (0, cy - 30, 3), (16, cy - 31, 2), (27, cy - 20, 4)], "5a6ad8", 11, 2.4, 5).fresh().chain([(-22, cy - 11, 9), (-4, cy - 17, 12), (14, cy - 21, 9)], "f4f0ff", 3.6, 3.6, 2).fresh().egg(28, cy - 16, 6, 4.6, 4.6, 4.6, "f4f0ff").bake(ao=.25).cut()
    elif name == "kibir":
        s.fresh().plate(-3, cy - 25, 3, [(-13, 7), (-15, -7), (-7, 0), (0, -11), (7, 0), (15, -7), (13, 7)], 3, "ffcf3a", .8, turn3(0, 0, -.1)).egg(-4, cy - 33, 4, 2.6, 2.6, 2.6, "ff5a8a").bake(ao=.2).cut()
    elif name == "obur":
        s.fresh().plate(37, -7 + up, 13, [(-8, -10), (4, -10), (9, -5), (9, 10), (2, 7), (-3, 11), (-8, 8)], 1.6, "fff8e8", .5, turn3(0, 0, .2)).bake(ao=0).cut()
        x, y, _ = s.P(37, -7 + up, 15)
        for i in range(3): s.fr(x - 5 * k, y + (i * 4 - 5) * k, 9 * k, max(1, 1.4 * k), "7fb0e8")
        s.flat()
    return s


cast.PAGES3.update({
    "baki": (baki, 18),
    "baki_kart": (functools.partial(baki, zoom=1.42, w=138, h=142, poses=False), 6),
    "baki_buyuk": (functools.partial(baki, zoom=3.3, w=320, h=330, poses=False), 6),
})

if __name__ == "__main__":
    cast.build(sys.argv[1:] or ["baki", "baki_kart", "baki_buyuk"])
