# World 2'nin evrim ve kaynaşma çizimleri. build_cast2.py üretir.
# Evrim: katın kendi karesine elementin parçaları takılır (Sv.2 az, Sv.3 çok ve fazladan göz).
# Özel madde: iki evrimli kat ortadan yarılıp birbirine dikilir. Son kaynaşmalar (en altta) elle çizilir.
import math

from PIL import Image
from pixel_lab import Lab, INK, eye, dead, maw, cry, rgb
from cast2_elements import AMBER, DARK, FIRE, ICE, PLASMA, POISON, STEEL, SUN, WATER, WHITE, fire, flare, shard

TINT = {"rezistans": FIRE, "damacana": WATER, "aku": "ffdc47", "dondurucu": ICE, "asit": POISON}
W, H, TOP, LOW = 108, 80, 22, 60
PAD = 12


def spread(im, top, low):
    """Görünen kuşakta gövdenin yarı genişliği."""
    px, mid, far = im.load(), im.width / 2, []
    for y in range(top + 4, low - 3):
        row = [abs(x + .5 - mid) for x in range(im.width) if px[x, y][3] > 200]
        if row: far.append(max(row))
    far.sort()
    return far[len(far) * 2 // 3] if far else 14


def parts(back, front, element, d, x, y, lv, f):
    """Bir yana takılan element parçası. back gövdenin arkasında, front önünde kalır."""
    big = lv > 2
    if element == "rezistans":
        fire(back, x + 2 * d, y + 14, 17 + 7 * big + f % 2 * 2, f)
        if big: fire(back, x + 8 * d, y + 15, 14, (f + 1) % 4)
        front.fe(x - 3 * d, y + 9, 1.4, 1.4, SUN).fe(x - 6 * d, y + 12, 1, 1, AMBER).flat()
    elif element == "dondurucu":
        for i in range(2 + big):
            v = y + 11 - i * 9
            r = 11 + 4 * big - i * 2
            back.poly([(x - 4 * d, v - 4), (x + r * d, v - 3 - i * 2), (x - 4 * d, v + 4)], ICE, 2).cut()
            back.fl(x, v - 2, x + (r - 4) * d, v - 3 - i * 2, WHITE).flat()
        front.fr(x - 4 * d, y + 3, 2, 5, ICE).fr(x - 7 * d, y + 5, 1, 4, WHITE).flat()
    elif element == "aku":
        k = 2 if f % 2 else -2
        for v in (-7, 8) if big else (0,):
            pts = [(x - 2 * d, y + v), (x + 5 * d, y + v - 4 + k), (x + 4 * d, y + v + 3), (x + 12 * d, y + v - 1 - k)]
            for a, b in zip(pts, pts[1:]): back.rod(*a, *b, TINT[element], 1.7, 1.2)
            back.cut()
        if big: back.ball(x + 13 * d, y - 8 - k, 2.6, 2.6, WHITE).cut()
        front.fr(x - 4 * d, y - 1, 2, 3, SUN).fr(x - 6 * d, y + 7, 3, 1, SUN).flat()
    elif element == "damacana":
        for i in range(2 + big):
            a = f * .9 + i * 2.1
            back.ball(x + (4 + i * 3) * d, y + 10 - i * 8 + math.sin(a) * 2, 4.4 - i * .6, 5 - i * .6, WATER).cut()
            back.fr(x + (3 + i * 3) * d, y + 8 - i * 8 + math.sin(a) * 2, 1, 2, WHITE).flat()
        front.rod(x - 4 * d, y - 4, x - 4 * d, y + 2 + f % 2 * 2, WATER, 1.3, 2.1).cut()
    elif element == "asit":
        for i in range(2 + big):
            back.ball(x + (3 + i * 3.4) * d, y + 9 - i * 8 - (f % 2) * 1.5, 3.8 - i * .5, 3.8 - i * .5, POISON).cut()
        front.rod(x - 3 * d, y - 6, x - 3 * d, y + 4 + f % 2 * 2, POISON, 1.6, 2.6).cut()
        front.rod(x - 7 * d, y + 2, x - 7 * d, y + 8, POISON, 1.2, 2).cut()


def tinted(im, c, share):
    c, px = rgb(c), im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            light = (r * 3 + g * 6 + b) / 2550
            if a and light > .14:
                px[x, y] = tuple(round(v * (1 - share) + min(255, w * (.35 + light)) * share) for v, w in zip((r, g, b), c)) + (a,)
    return im


def adorn(im, element, lv, cut, f):
    """Katın karesine evrimini giydirir. Parçalar sığsın diye her kare iki yandan genişler."""
    page = Image.new("RGBA", (im.width + 2 * PAD, im.height))
    page.paste(im, (PAD, 0))
    im = page
    if lv < 2: return im
    top, low = cut
    y = (top + low) / 2 - im.height / 2
    x = min(spread(im, top, low), im.width / 2 - 15)
    back, front = Lab(im.width, im.height), Lab(im.width, im.height)
    if f != 3:
        for d in (-1, 1): parts(back, front, element, d, x * d, y, lv, f)
        back.glow(0, y, x + 14, TINT[element], .22 + .1 * (lv - 2) + .1 * (f == 2))
    if lv > 2:
        for d in (-1, 1):
            u, v = x - 1 if d > 0 else 1 - x, y - 5 if d > 0 else y + 5
            if f == 3: dead(front, u, v, 2)
            else: eye(front, u, v, 3.6, (.6 * d, .2 - .5 * (f == 1)), TINT[element], .35 * (f == 0), STEEL)
            front.flat()
    out = back.finish(False)
    out.alpha_composite(tinted(im.copy(), TINT[element], .10 + .12 * (lv - 2)))
    out.alpha_composite(front.finish(False, False))
    return out


def chimera(a, b, tint, lv, f):
    """a ve b: (kare, kesim, boy). Soldaki yarı a, sağdaki b; ortada dikiş."""
    out, halves = Image.new("RGBA", (W, H)), []
    for im, (top, low), zoom in (a, b):
        if zoom > 1.05: im = im.resize((round(im.width * zoom), round(im.height * zoom)), Image.NEAREST); low = round(low * zoom)
        page = Image.new("RGBA", (W, H))
        page.paste(im, (W // 2 - im.width // 2, LOW - low))
        halves.append(tinted(page, tint, .2).load())
    px, seam = out.load(), []
    for y in range(H):
        mid = W // 2 + [0, 1, 2, 3, 2, 1, 0, -1, -2, -1][y % 10]
        for x in range(W): px[x, y] = halves[x >= mid][x, y]
        if y < LOW and any(px[x, y][3] > 200 for x in range(mid - 3, mid + 3)): seam.append((mid, y))
    back, front = Lab(W, H), Lab(W, H)
    # Element parçaları ana babanın evriminden gelir.
    if f != 3:
        back.glow(0, 0, 38, tint, .34 + .16 * (f == 2))
    for i, (u, v) in enumerate(seam):
        front.fr(u - W / 2 - 1, v - H / 2, 2, 1, tint if f != 3 else DARK)
        if i % 5 == 2: front.fl(u - W / 2 - 4, v - H / 2 - 1, u - W / 2 + 3, v - H / 2 + 1, INK).fr(u - W / 2 - 4, v - H / 2, 7, 1, WHITE)
    front.flat()
    for i in range(lv):
        u = (i - (lv - 1) / 2) * 9
        front.ball(u, 15, 2.6, 2.6, tint).cut().fr(u - 1, 14, 1, 1, WHITE).flat()
    if lv > 2:
        if f == 3: dead(front, 1, -13, 3)
        else: eye(front, 1, -13, 4.6, (0, -.5 if f == 1 else .3), tint, 0, STEEL)
        front.flat()
    page = back.finish(False)
    page.alpha_composite(out)
    page.alpha_composite(front.finish(False, False))
    return page


# ---------------------------------------------------------------- son kaynaşmalar: 92x84, kesim satırı 60 (y=18)

def face(s, f, x, y, c, gap, r, wide, tall, skin, lid=0):
    if f == 3:
        dead(s, x - gap, y, r * .7); dead(s, x + gap, y, r * .7); s.fr(x - wide * .6, y + r + 4, wide * 1.2, 2, INK)
    else:
        for d in (-1, 1): eye(s, x + d * gap, y, r + (d < 0), (.5 * d * (f == 1), .3), c, lid, skin)
        if f == 2: cry(s, x, y + r + tall + 2, wide * .8, tall * 1.6)
        else: maw(s, x, y + r + tall + 1, wide, tall, tall * .8, 3, True)
    return s.flat()


def w2_kiyamet(f, lv):
    """Ağzı Olan Delik: ışığı yer, gözü doymaz."""
    s = Lab(92, 84)
    for i in range(3 + lv):
        a = i * math.tau / (3 + lv) + f * .5
        r = 30 + 3 * (i % 2)
        s.tube([(math.cos(a + k * .3) * (r - k * 5), math.sin(a + k * .3) * (r - k * 5) * .62) for k in range(5)], ["9a6aff", PLASMA, "ff6ae0"][i % 3], 1.2, 3).cut()
    s.ball(0, 0, 25, 20, "2a1450", 0, .6).cut().ball(0, 0, 20, 16, "0e0620", 0, .9).cut()
    face(s, f, 0, -7, ["b06aff", "ff5ab0", "7ffbff"][lv - 1], 9, 5, 14, 4, "2a1450")
    for i in range(lv + 2):
        a = -i * 1.7 - f * .8
        s.ball(math.cos(a) * 34, math.sin(a) * 15, 2.6, 2.6, [STEEL, AMBER, "ff6ae0"][i % 3]).cut()
    return s.glow(0, 0, 42, "7a3aff", .5 if f == 2 else .32).finish()


def w2_kusan(f, lv):
    """Lazer Kusan Surat: midesi reaktör."""
    s = Lab(92, 84)
    for d in (-1, 1):
        s.tube([(16 * d, 12), (28 * d, 8), (31 * d, -4), (26 * d, -13)], "4a7a2a", 4, 2.6).cut().ball(26 * d, -15, 5, 5, "9cff2a").cut()
    s.ball(0, 2, 24, 21, "6ab03a").grain("3e7a34", .4, 5, 4).dither().cut()
    for i in range(3 + lv): s.ball(-18 + i * 36 / (2 + lv), 12 + i % 2 * 3, 2.4, 2, "d8ff6a").cut()
    if f == 3: face(s, 3, 0, -8, FIRE, 10, 6, 12, 4, "6ab03a")
    else:
        for d in (-1, 1): eye(s, 10 * d, -9, 6.5 + (d > 0), (-.5 * d, .5), "ff4a6a", .25, "6ab03a", "ffe8b0")
        s.fe(0, 5, 14, 6 + 3 * (f == 2), INK).fe(0, 6, 11, 4 + 3 * (f == 2), "9cff2a").fe(0, 7, 7, 2.4 + 2 * (f == 2), WHITE)
        for i in range(5): s.fr(-11 + i * 5, 0 - 2 * (f == 2), 2, 3, "fff8e8")
        s.flat().rod(-4, 11, -4, 17 + f % 2 * 2, "c8ff5a", 2, 2.8).cut().rod(5, 11, 5, 15, "c8ff5a", 1.6, 2.4).cut()
    for i in range(lv): s.poly([(-9 + i * 9 - 3, -17), (-9 + i * 9, -27), (-9 + i * 9 + 3, -17)], "d8ff6a", 1).cut()
    return s.glow(0, 4, 40, "9cff2a", .5 if f == 2 else .3).finish()


def w2_yumruk(f, lv):
    """Kolu Çıkan Buzdolabı: kapağı kapanmıyor, eli rahat durmuyor."""
    s = Lab(92, 84); up = f == 2
    for d in (-1, 1):
        far = (33 * d, -20 if up else 2 + (f == 1) * 2)
        s.tube([(17 * d, 0), (28 * d, 6 if not up else -6), far], "a07a6a", 5.4, 4.6).cut().ball(far[0], far[1], 8.5, 8, "d8a07a").cut()
        for i in range(4): s.fr(far[0] - 6 + i * 3.4, far[1] - 1, 1, 5, INK)
        s.flat()
    s.box(-20, -24, 40, 43, "c8d4ff", 4, 4).dither().cut().box(-20, -8, 40, 3, "7a86b8", 1).cut().box(13, -19, 3, 8, DARK).box(13, -2, 3, 9, DARK).cut()
    face(s, f, -2, -15, FIRE, 8, 4.6, 0.1, .1, "c8d4ff", .3 if f < 2 else 0)
    if f == 3: s.fr(-10, 4, 18, 2, INK).flat()
    else: maw(s, -2, 4, 14, 5 + 3 * up, 3, 3, True); s.flat()
    for i in range(lv + 1): s.box(-17 + i * 8, 13, 6, 4, [POISON, SUN, PLASMA, FIRE][i], 1).cut()
    if lv > 2: s.ball(0, -26, 12, 3, "ffbd39", 0, .6).cut()
    return s.glow(0, 0, 40, "8aa8ff", .42 if up else .22).finish()


def w2_bulamac(f, lv):
    """Evrenin Çorbası: tarifi kimse bilmiyor, kaşık da bilmiyor."""
    s = Lab(92, 84); b = [0, 1, -2, 2][f]
    for d in (-1, 1): s.tube([(20 * d, 2), (30 * d, 0), (30 * d, 9), (21 * d, 10)], DARK, 3).cut()
    s.ball(0, 4, 24, 17, "5a4a8a").grain("7a3a8a", .35, 5, 3).cut()
    s.ball(0, -9, 24, 7, "3a2a5a", 0, .7).cut().ball(0, -10, 20, 5, "ff5ac8", 0, .8).cut()
    for i in range(3 + lv):
        a = i * 2.3 + f * .6
        s.ball(math.cos(a) * 15, -11 + math.sin(a) * 3 - (4 if f == 2 else 0), 3 + i % 2, 3 + i % 2, ["ff9ae8", PLASMA, SUN][i % 3]).cut()
    s.rod(10, -12 + b, 26, -28 + b, "c9a24a", 2).cut()
    for d in (-1, 1): eye(s, 9 * d - 5, -17 + b * (1 if d > 0 else -1), 4.4, (.4 * d, .2), "26cec3", 0, "ff5ac8") if f != 3 else dead(s, 9 * d - 5, -15, 3)
    s.flat()
    if f == 3: s.fr(-9, 6, 18, 2, INK)
    else: maw(s, 0, 5, 15, 4.5 + 3 * (f == 2), 5, 4, True)
    s.flat()
    for i in range(lv): s.rod(-16 + i * 15, 0, -16 + i * 15, 9 + (i + f) % 2 * 3, "ff5ac8", 1.8, 2.8).cut()
    return s.glow(0, -8, 38, "ff5ac8", .5 if f == 2 else .3).finish()


def w2_yosun(f, lv):
    """Nefes Alan Apartman: tuğlası et, kirası kan."""
    s = Lab(92, 84); g = [0, 1.5, 3, -1][f]
    for d in (-1, 1):
        s.tube([(18 * d, 12), (30 * d, 14), (34 * d, 4 - g), (29 * d, -5)], "c85a6a", 4, 2).cut()
        for i in range(lv): s.ball((26 + i * 3) * d, 12 - i * 7, 2.2, 2.2, "ffd0d0").cut()
    s.box(-21 - g / 2, -23, 42 + g, 43, "d8707a", 5, 6).grain("8a3a4a", .35, 6, 9).dither().cut()
    for i, (x, y) in enumerate([(-14, -18), (7, -18), (-14, 9), (7, 9)]):
        s.box(x, y, 8, 7, DARK, 1).cut().fr(x + 1, y + 1, 6, 5, SUN if (i + f) % 3 else "ff9a5a").fr(x + 4, y + 1, 1, 5, DARK).flat()
    face(s, f, 0, -6, "ffcf3a", 9, 5, 13, 3.6, "d8707a", .3)
    s.tube([(-22, -23), (-8, -26 - g), (8, -25 - g), (22, -23)], "8a8a9a", 3).cut()
    for i in range(lv): s.ball(-12 + i * 12, -27 - g, 4, 4, "ff9aa8").cut().fr(-13 + i * 12, -29 - g, 2, 2, WHITE).flat()
    return s.glow(0, 0, 38, "ff8a9a", .4 if f == 2 else .2).finish()


def w2_muteahhit(f, lv):
    """Yıkılmayan Müteahhit: projesi yok, elması var."""
    s = Lab(92, 84); b = [0, 1, -2, 2][f]
    for d in (-1, 1):
        for i in range(lv + 1): shard(s, (21 + i * 5) * d, 14 - i * 5, 17 - i * 2, "7affea", 5 * d)
    s.poly([(-24, 19), (-22, -6), (-10, -20), (10, -20), (22, -6), (24, 19)], "4ac8c0", 4).cut()
    s.fp([(-20, -5), (-9, -17), (-4, -17), (-13, -4)], "c8fff6").fl(-13, -4, -17, 16, "a8f8ec").fl(12, -5, 17, 16, "2a8a90").flat()
    s.ball(0, -22 + b, 17, 9, "ffcf3a").cut().rod(-20, -17 + b, 20, -17 + b, "ffb02a", 2.4).cut().box(-3, -31 + b, 6, 12, "ffe07a", 1).cut()
    face(s, f, 0, -7 + b, FIRE, 9, 5, 12, 3.8, "4ac8c0", .35)
    s.tube([(-9, 0 + b), (0, -2 + b), (9, 0 + b)], "3a2a34", 2.4).cut()
    hand = (31, -18) if f == 2 else (30, 4)
    s.tube([(20, 4), (27, 7), hand], "4ac8c0", 4).cut().rod(hand[0] - 5, hand[1] + 4, hand[0] + 5, hand[1] - 9, "a8693c", 1.8).cut().box(hand[0], hand[1] - 14, 10, 7, STEEL, 2).cut()
    if lv > 2: flare(s, -20, -14, WHITE, 8)
    return s.glow(0, 0, 42, "7affea", .45 if f == 2 else .25).finish()


FINALS = [w2_kiyamet, w2_kusan, w2_yumruk, w2_bulamac, w2_yosun, w2_muteahhit]
