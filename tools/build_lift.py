# Hurda asansoru, celik halati ve vinc pencesini cizer:  python -X utf8 tools/build_lift.py
# lift.png 990x120 (mantik 660x80): yurunen yuzey tam y=9'dadir. lift_rope.png 24x96 dikeyde dongulu. hook.png 2 kare 72x84 (acik, kapali), halat ust ortada.
import math
import os

from PIL import Image
from pixel_lab import INK, Lab, bolt, eye, hashed, noise, ramp, rgb, strip
from pixel_scene import steps

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "kule")
W, H = 990, 120
# Halatlarin baglandigi mapalar (resim x'i); mantikta 40 ve 600.
RINGS = (75, 915)


def deck(s):
    """Ust yuzey: birbirine kaynatilmis kalaslar. Her parca baska hayattan gelme."""
    kinds = ["wood", "plate", "wood", "sign", "wood", "pcb", "plate", "wood", "keys", "wood", "plate", "sign", "wood", "pcb", "wood", "plate", "wood", "keys", "wood"]
    x, i = -500, 0
    while x < 500:
        kind = kinds[i % len(kinds)]
        w = {"wood": 64, "plate": 74, "sign": 58, "pcb": 54, "keys": 60}[kind] + int(hashed(i, 2) * 14)
        c = {"wood": ("96663e", "84583a", "a4764a")[i % 3], "plate": ("77809a", "8a6a5a")[i % 2], "sign": ("b8483e", "3f6aa8")[i // 4 % 2], "pcb": "3a7a5a", "keys": "a49c90"}[kind]
        lean = (x + w / 2) / 500 * 7      # kacis noktasi ortada: derinlik hissi
        s.poly([(x + lean * .2, -51), (x + w + lean * .2, -51), (x + w + lean, -32), (x + lean, -32)], c, 1, .12)
        s.grain("8a4a2a" if kind != "wood" else "5f3a28", .26, 7, i).cut(False, False)
        if kind == "wood":
            for j in range(3): s.fl(x + 4 + lean * .4, -46 + j * 5, x + w - 6 + lean * .4, -46 + j * 5 + hashed(i, j) * 2 - 1, ramp(c)[2 if j % 2 else 4])
            s.fe(x + w * .4, -41, 3, 1.6, ramp(c)[1])
        elif kind == "plate":
            for a in range(int(w / 9)):
                for b in range(3): s.fl(x + 6 + a * 9 + b % 2 * 4, -47 + b * 5, x + 9 + a * 9 + b % 2 * 4, -46 + b * 5, ramp(c)[4])
        elif kind == "sign": s.fp([(x + 10, -48), (x + 22, -48), (x + 34, -35), (x + 20, -35)], "e8e0d0").fp([(x + 34, -48), (x + 46, -48), (x + 58, -35), (x + 44, -35)], "e8e0d0")
        elif kind == "pcb":
            for a in range(4): s.fl(x + 6 + a * 12, -48, x + 10 + a * 12, -36, "c8b050").fr(x + 9 + a * 12, -43, 5, 4, "26282e")
        else:
            for a in range(int(w / 8) - 1):
                for b in range(3): s.fr(x + 5 + a * 8 + b, -48 + b * 5, 6, 4, "e0dace" if hashed(a, b, i) > .15 else "c85a4a").fr(x + 5 + a * 8 + b, -45 + b * 5, 6, 1, "8a8478")
        s.fl(x + w + lean * .2, -51, x + w + lean, -33, INK, 2)
        for u in (x + 3, x + w - 6): bolt(s, u + lean * .6, -37)
        s.flat()
        x += w; i += 1
    s.fr(-495, -51, 990, 1, "f0dcb8").fr(-495, -50, 990, 1, "c8a880").flat()


def lift():
    s = Lab(W, H)
    # Alt kafes: koyu, arayuz cubugunun arkasinda kalir
    for i in range(17):
        x = -520 + i * 64
        s.fl(x, 14, x + 32, 58, "4a4252", 5).fl(x + 32, 58, x + 64, 14, "4a4252", 5)
    s.cut()
    s.box(-500, 49, 1000, 9, "5a5264", 2, 0).grain("7a4430", .35, 9, 4).cut()
    # Alin: uyari seritli sac
    s.box(-500, -31, 1000, 9, "7c7688", 2, 0).grain("9a5230", .42, 9, 5).cut()
    s.box(-500, -22, 1000, 35, "bc903a", 3, 0).grain("8a4a2c", .20, 11, 6)
    for (x, y), (c, d) in list(s.cur.items()):
        if (x + y) % 44 < 22: s.cur[x, y] = ("37303e", d)
    s.cut()
    s.box(-500, 12, 1000, 8, "6a6274", 2, 0).grain("9a5230", .35, 9, 7).cut()
    for i in range(33): bolt(s, -490 + i * 31, -28); bolt(s, -478 + i * 31, 14)
    s.flat()
    # Yamalar
    for i, (x, w, c) in enumerate(((-392, 70, "8a5a44"), (-168, 96, "68708a"), (96, 58, "9a6a48"), (214, 84, "5f7a72"), (440, 60, "7a4a52"))):
        s.poly([(x - w / 2, -20), (x + w / 2, -23), (x + w / 2 + 3, 11), (x - w / 2 - 2, 14)], c, 2).grain("9a5230", .3, 7, i).cut()
        for u in (-w / 2 + 3, w / 2 - 5): bolt(s, x + u, -17); bolt(s, x + u, 7)
        for j in range(int(w / 7)): s.fr(x - w / 2 + j * 7, 11 + hashed(j, i) * 2, 5, 3, "c8b8a8" if j % 2 else "8a7f88")
        s.flat()
    s.box(-204, -14, 72, 19, "e0d8c8", 2, 2).cut().text(-168, -8, "34 HURDA", INK).flat()
    s.poly([(64, -15), (130, -17), (131, 3), (65, 6)], "d8ccb0", 1).cut().text(98, -10, "MAX 1 TON", "9a3030").flat()
    s.fl(68, -6, 128, -8, "9a3030", 2).flat().text(214, -10, "KAPAĞA", "d8e8d8").text(214, 0, "ÇIKAR", "d8e8d8").flat()
    # Koli bandi carpi
    for q in (((-296, -24), (-282, -25), (-262, 14), (-276, 16)), ((-262, -25), (-276, -24), (-296, 14), (-282, 16))): s.poly(list(q), "c0a878", 1).cut(False)
    # Lastik tamponlar
    for i, x in enumerate((-448, -330, -236, -76, 28, 152, 368, 470)):
        r = 23 + i % 3 * 2; y = 25 + i % 2 * 4
        for d in (-9, 9): s.fl(x + d, -12, x + d * .5, y - r + 5, "9a96a8", 2)
        s.cut().ball(x, y, r, r, "4a4660", 0, .2).cut()
        for j in range(20): s.fr(x + math.cos(j * .314) * r * .90 - 1, y + math.sin(j * .314) * r * .90 - 1, 3, 3, "262236")
        s.flat().ball(x, y, r * .55, r * .55, "2c2438", 0, .7).cut()
        if i % 3 == 0: s.ball(x, y, r * .5, r * .5, "8a8698", 0, .5).grain("9a5230", .4, 5, i).cut().ball(x, y, 4, 4, "3a3448").cut()
    deck(s)
    # Halat mapalari
    for x in RINGS:
        u = x - W / 2
        s.box(u - 17, -33, 34, 40, "8c8698", 3, 2).grain("9a5230", .3, 6, x).cut()
        s.ball(u, -36, 11, 11, "a8a2b4", 0, .3).cut().ball(u, -36, 5, 5, "241c2c", 0, .8).cut()
        for a in (-12, 9):
            for b in (-20, 0): bolt(s, u + a, b)
        s.flat()
    # Kumanda kutusu ve kol
    u = 300
    s.box(u - 34, -29, 68, 50, "6a7a5a", 3, 3).grain("9a5230", .22, 7, 9).cut()
    s.box(u - 28, -23, 30, 26, "2c2838", 2, 1).cut().fr(u - 15, -20, 4, 20, "0e0a16").flat()
    s.rod(u - 13, -3, u - 20, -32, "b0acbc", 3).cut().ball(u - 21, -36, 8, 8, "d8433b").cut()
    for i, c in enumerate(("63b84e", "d8b03a", "d8433b")): s.ball(u + 12 + i % 2 * 11, -18 + i // 2 * 12, 4, 4, c, 0, .4).cut()
    s.ball(u + 23, -6, 5, 5, "d8d0c0", 0, .8).cut().fl(u + 23, -6, u + 26, -9, "c03030").flat()
    s.box(u - 27, 7, 54, 11, "e0d8c8", 1).cut().text(u + 1, 8, "YUKARI!", "8a2a30").flat()
    # Sarkan ivir zivir
    for x, c in ((-128, "a8483a"), (-20, "3f6aa8"), (420, "a8883a")): s.tube([(x, 12), (x + 6, 26), (x - 4, 38), (x + 3, 50)], c, 2.4, 1.8).cut()
    im = s.finish(rim=False, border=False)
    # Alt 40 piksel karanliga batar
    dark = Image.new("L", (1, H)); dark.putdata([int(255 * max(0, min(.66, (y - 52) / 78))) for y in range(H)])
    body = im.convert("RGB")
    body.paste(rgb("120c1c"), (0, 0), steps(dark.resize((W, H)), 8))
    a = im.getchannel("A")
    out = Image.merge("RGBA", (*body.split(), a))
    # Ust kenar dumduzdur: y=8 murekkep, y=9 ilk kalas pikseli
    px = out.load()
    for x in range(W):
        px[x, 8] = rgb(INK) + (255,)
        for y in range(9, 90):
            if px[x, y][3] == 0: px[x, y] = rgb("1c1626") + (255,)
        ring = any(abs(x - q) < 14 for q in RINGS)
        for y in range(8):
            if not ring: px[x, y] = (0, 0, 0, 0)
    return out


def rope():
    """Burgulu celik halat: 12 piksellik adim 96'da tam doner."""
    im = Image.new("RGBA", (24, 96)); px = im.load()
    for y in range(96):
        for x in range(24):
            u = (x + .5 - 12) / 7
            if abs(u) > 1.16: continue
            if abs(u) > 1: px[x, y] = rgb(INK) + (255,); continue
            phase = (y + x * 1.0 + 3 * math.sin(u * 1.5)) % 12 / 12
            d = .95 - abs(u + .35) * .9 - (abs(phase - .5) * 2) ** 3 * .75
            c, tone = "767a8e", 1 if phase < .10 else 2 if d < .25 else 3 if d < .62 else 4 if d < .86 else 5
            # Gres lekeleri dongu sinirinda da birlesir
            if noise(x / 5, 40 + 6 * math.sin(math.tau * y / 96), 3) * .6 + noise(x / 4 + 9, 40 + 5 * math.cos(math.tau * y / 96), 4) * .5 > .66: c, tone = "4a3a30", max(1, tone - 1)
            px[x, y] = ramp(c)[tone] + (255,)
    s = Lab(24, 96)
    s.poly([(-9, 8), (9, 4), (9, 22), (-9, 25)], "94845e", 2).cut().fl(-8, 13, 8, 10, "74663f").fl(-8, 19, 8, 16, "74663f").poly([(6, 21), (11, 24), (8, 30), (4, 25)], "94845e", 1).cut()
    s.rod(-6, -30, 6, -24, "a8562e", 1.4).cut()
    tape = s.finish(rim=False); im.paste(tape, (0, 0), tape)
    return im


def hook(f):
    """Hurda pence: govde eski hoparlor, parmaklar bukulmus catal. 0 acik, 1 kapali."""
    s = Lab(72, 84)
    s.rod(0, -46, 0, -30, "8f93a6", 3.4)
    s.cut()
    for i in range(4): s.fl(-3, -40 + i * 4, 3, -42 + i * 4, "4a4e62")
    s.flat()
    s.ball(0, -30, 7, 6, "c8b078", 0, .5).cut()
    wide = (1, .0)[f]
    # Arka parmak
    s.tube([(0, -4), (0, 14 + 4 * f), (0, 26 + 6 * f)], "6a6478", 4, 2.2).cut()
    for side in (-1, 1):
        if f == 0: pts = [(side * 13, -6), (side * 27, 4), (side * 30, 18), (side * 20, 32)]
        else: pts = [(side * 12, -6), (side * 20, 6), (side * 17, 22), (side * 2, 34)]
        s.tube(pts, "a0a4b6", 5, 3).grain("9a5230", .3, 5, side + 3).cut()
        s.ball(*pts[1], 4, 4, "c8a03a", 0, .4).cut().ball(*pts[1], 1.4, 1.4, INK).flat()
        s.poly([(pts[3][0] - 3, pts[3][1] - 4), (pts[3][0] + 3, pts[3][1] - 4), (pts[3][0] - side * 6, pts[3][1] + 5)], "d8dce8", 1).cut()
    s.poly([(-20, -26), (20, -26), (25, -14), (18, -2), (-18, -2), (-25, -14)], "c86a34", 3).grain("8a4a2a", .3, 6, 2).dither().cut()
    s.box(-15, -4, 30, 8, "6a6478", 2, 2).cut()
    for i in range(4): s.fp([(-22 + i * 11, -9), (-17 + i * 11, -9), (-20 + i * 11, -3), (-25 + i * 11, -3)], "2c2430")
    s.flat()
    eye(s, 0, -17, 7, ((0, .4), (0, .7))[f], "f0b429", (.12, .4)[f], "c86a34"); s.flat()
    s.poly([(12, -27), (20, -25), (16, -12), (9, -14)], "c8b078", 1).cut()
    return s.finish()


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    lift().save(os.path.join(OUT, "lift.png"), optimize=True)
    rope().save(os.path.join(OUT, "lift_rope.png"), optimize=True)
    strip([hook(0), hook(1)]).save(os.path.join(OUT, "hook.png"), optimize=True)
    print("lift", "lift_rope", "hook")
