# World 2. build_cast2.py üretir. Katlar 80x76, kesim 9-54, yüzler üst üste
# dizilince de görülsün diye kaş ile çene y=-15..12 arasında tutulur.
import math

from pixel_lab import Lab, INK, bolt, eye, dead, maw, cry, step, legs

WHITE, IRON, STEEL, DARK = "fffaf0", "586483", "a6bad5", "282642"
FIRE, SUN, AMBER, COPPER = "ec4128", "fff083", "ffad2a", "db7543"
ICE, WATER, MINT, POISON = "acf7ff", "218add", "26cec3", "b2f734"
PLASMA, VIOLET, MAGENTA = "7ffbff", "9751de", "fa5fad"


def stand(lv):
    s = Lab(80, 76)
    trim = [IRON, STEEL, "ffbd39"][lv - 1]
    s.box(-16, 6, 32, 21, IRON, 3).cut()
    s.ball(0, 25, 23, 6, DARK).cut().box(-21, 19, 42, 8, trim, 2, 3).cut()
    for i in range(lv):
        s.fr(7 * i - 3.5 * (lv - 1) - 2, 21, 4, 3, [AMBER, MINT, PLASMA][lv - 1])
    return s.flat(), trim


def grin(s, f, x, y, c, gap=7, r=5, kind="grin"):
    # Sağ göz duvar göz, sol göz hedefe kilitli. Hasarda bütün devreler gider.
    if f == 3:
        for k in (-gap, gap):
            dead(s, x + k, y, 3, WHITE if kind == "visor" else INK)
        return s.fr(x - 5, y + 8, 10, 2, INK).flat()
    if kind == "visor":
        s.box(x - gap - 6, y - 6, 2 * gap + 12, 12, DARK, 2, 4).cut()
        for d in (-1, 1):
            s.fl(x + d * (gap - 3), y + 1, x + d * (gap + 2), y - 2, c, 3)
            s.fr(x + d * gap - 1, y - 1, 2, 2, WHITE)
        s.glow(x, y, 16, c, .28)
    else:
        for d in (-1, 1):
            eye(s, x + gap * d, y, r - (d > 0) * (kind == "wild"),
                (.55 if d < 0 or kind != "wild" else -.85, .4 * (f == 1)), c,
                .4 if f == 1 and d < 0 else 0, IRON)
    s.flat()
    if f == 2:
        cry(s, x, y + r + 4, gap - 1, 4)
    else:
        maw(s, x, y + r + 4, gap + 1, 3, 2, 3, kind == "wild")
    return s.flat()


def flare(s, x, y, c, r):
    s.fp([(x + math.cos(i * math.pi / 4) * r * (.32 if i % 2 else 1),
           y + math.sin(i * math.pi / 4) * r * (.32 if i % 2 else 1)) for i in range(8)], c)
    return s.fe(x, y, r * .32, r * .32, WHITE).flat().glow(x, y, r * 2, c, .63)


def arc(s, pts, c):
    for col, width in [(c, 3), (WHITE, 1)]:
        for a, b in zip(pts, pts[1:]):
            s.fl(*a, *b, col, width)
    return s.cut(False, False)


def fire(s, x, y, h, f):
    p = [-.3, .3, .12, 0][f]
    for col, k in [(FIRE, 1), (AMBER, .72), (SUN, .42)]:
        s.fp([(x + u * k * h, y + v * k * h) for u, v in [
            (-.26, 0), (-.37, -.4), (-.33, -.7), (-.2, -.41),
            (p, -1), (.21, -.35), (.36, -.62), (.35, -.25), (.18, 0)]], col)
    s.cut().glow(x, y - h * .42, h, AMBER, .45)


def shard(s, x, y, r, c=ICE, tilt=0):
    s.poly([(x - r * .46, y), (x + tilt, y - r), (x + r * .46, y), (x, y + r * .28)], c, 2).cut()
    s.fp([(x - r * .36, y - 1), (x + tilt, y - r + 2), (x, y - 2)], WHITE).flat()


def puffs(s, x, y, d, c, f):
    for i in range(3 if f == 2 else 1):
        size = 4 + i - (f == 1) * 2
        s.ball(x + d * i * 5, y - i * 4 + f % 2, size, size, c)
    s.dither(.4).cut()


def w2_rezistans(f, lv):
    s, trim = stand(lv)
    y = [-17, -15, -26, -11][f]
    # İki dilim ekmek sıçrar, son kademede alev bacaları açılır.
    for d in (-1, 1):
        if lv > 1:
            s.box(d * 25 - 4, -13, 8, 25, trim, 2).cut()
            if lv == 3 and f != 3:
                fire(s, 25 * d, -12, [13, 9, 19][f], f)
        s.box(d * 9 - 7, y, 14, 16, COPPER, 2, 2).ball(d * 9, y, 8.2, 4.4, COPPER).cut()
        s.box(d * 9 - 5, y, 10, 11, "ffd478").ball(d * 9, y, 6, 2.7, "ffd478").flat()
    s.box(-23, -13, 46, 30, FIRE, 4, 6).dither().cut()
    s.box(-21, -14, 42, 4, trim).cut().fr(-17, -13, 34, 1, SUN).flat()
    s.rod(24, -5, 24, 9, DARK, 2).cut().box(21, y + 16, 11, 5, trim).cut()
    grin(s, f, 0, -3, AMBER, 8, 5.6, "wild")
    if f == 2:
        fire(s, 0, -15, 20, f)
    return s.finish()


def w2_damacana(f, lv):
    s, trim = stand(lv)
    y = -18 + [0, 1, -3, 2][f]
    s.box(-15, y - 9, 30, 19, WATER, 4, 6).ball(0, y + 6, 14, 6, WATER).cut()
    s.fr(-11, y - 6, 3, 11, ICE).fr(-6, y - 7, 6, 2, ICE).flat()
    for i in range(lv):
        s.fe(i * 5 - 2, y + 4 - (i * 4 + 4 * f) % 11, 1.6, 1.6, ICE)
    s.flat()
    for d in (-1, 1):
        if lv >= 2:
            s.tube([(12 * d, 9), (23 * d, 5), (23 * d, -9)], trim, 3).cut()
            s.ball(23 * d, -11, 4, 4, WATER).cut()
            if lv == 3:
                shard(s, 25 * d, -17, 10, PLASMA, 3 * d)
    s.box(-18, -10, 36, 32, "e0ebfa", 3, 4).cut()
    grin(s, f, 0, -3, WATER, 6, 4.6)
    for d in (-1, 1):
        x = d * 13
        s.rod(x, 7, x + d * 3, 11, trim, 3).cut().box(x - 3, 5, 7, 4, FIRE if d < 0 else WATER).cut()
        if f == 2:
            s.tube([(x + 3 * d, 11), (25 * d, 1), (32 * d, 4)], WATER, 3, 2).cut()
            s.fe(35 * d, 6, 2, 2, ICE).flat().glow(29 * d, 3, 10, PLASMA)
        elif f != 3:
            s.ball(x + d * 3, 15 + 3 * f, 2, 3, WATER).cut()
    return s.finish()


def w2_aku(f, lv):
    s, trim = stand(lv)
    s.tube([(-23, 2), (-31, -14), (-20, -23), (19, -23), (29, 5)], DARK, 2).cut()
    for d in (-1, 1):
        x = 14 * d
        s.box(x - 5, -22, 10, 13, FIRE if d > 0 else IRON).cut()
        s.fr(x - 3, -19, 6, 2, WHITE)
        if d > 0:
            s.fr(x - 1, -21, 2, 6, WHITE)
        s.flat()
        if lv > 1:
            s.box(d * 27 - 4, -9, 8, 22, trim, 2, 2).cut()
            for i in range(lv):
                s.fr(d * 27 - 2, 7 - 6 * i, 4, 3, SUN)
            s.flat()
    s.box(-24, -11, 48, 28, "ffbf18", 3, 2).cut().box(-25, -13, 50, 4, DARK).cut()
    grin(s, f, 0, -2, VIOLET, 8, 5.5, "wild")
    if f != 3:
        arc(s, [(-14, -23), (-4, -26 - f * 2), (-6, -18), (14, -25)], SUN)
        if f == 2 or lv == 3:
            for d in (-1, 1):
                flare(s, 14 * d, -23, SUN, 9 if f == 2 else 5)
    return s.finish()


def w2_dondurucu(f, lv):
    s, trim = stand(lv)
    for d in (-1, 1):
        if lv > 1:
            shard(s, 21 * d, -2, 15, "649de9", d * 8)
        if lv == 3:
            shard(s, 25 * d, 9, 15, ICE, d * 9)
    s.box(-19, -23, 38, 46, "669dd9", 4, 4).dither().cut()
    s.box(-16, -20, 32, 30, ICE, 3, 3).cut()
    s.box(-21, -11, 5, 17, trim).cut().fr(-15, 12, 30, 2, DARK).flat()
    s.rod(-17, -21, 16, -21, WHITE, 4).cut()
    for x in [-15, -10, 11, 14]:
        s.rod(x, -21, x, -13 + f % 2 - (x % 4), ICE, 3, .7).flat()
    grin(s, f, 0, -6, WATER)
    for i in range(lv):
        s.rod(-7 + i * 8, -23, -4 + i * 8, -29, WHITE, 2, .8).cut()
    if f == 2:
        for d in (-1, 1):
            flare(s, 23 * d, -13, ICE, 10)
    return s.finish()


def w2_asit(f, lv):
    s, trim = stand(lv)
    s.box(-8, -21, 16, 17, "9beed1", 3).cut()
    s.poly([(-8, -13), (8, -13), (23, 10), (21, 16), (-21, 16), (-23, 10)], "97eabd", 3).cut()
    s.poly([(-12, -7), (12, -7), (21, 10), (19, 14), (-19, 14), (-21, 10)], "8ee42d").dither().flat()
    s.box(-11, -24, 22, 6, trim).cut().fr(-7, -23, 14, 2, POISON).flat()
    for d in (-1, 1):
        if lv >= 2:
            s.tube([(d * 16, 10), (d * 24, 0), (d * 23, -12)], trim, 3).cut()
            s.ball(23 * d, -13, 4, 5, POISON).cut()
        if lv == 3:
            puffs(s, 23 * d, -19, d, "9fff43", f)
    for i in range(lv + 1):
        x = -8 + i * 6
        y = -25 - (3 * i + 2 * f) % 7
        s.ball(x, y, 2.6, 2.6, POISON).cut()
    grin(s, f, 0, 0, VIOLET, 6, 4.6, "wild")
    if f == 2:
        for d in (-1, 1):
            s.rod(0, -23, 13 * d, -31, POISON, 3, 1.4).cut()
        s.glow(0, -23, 20, POISON)
    return s.finish()


def w2_miknatis(f, lv):
    s, trim = stand(lv)
    s.tube([(-17, -19), (-17, 0), (-10, 9), (10, 9), (17, 0), (17, -19)], VIOLET, 8).cut()
    for d in (-1, 1):
        x = d * 17
        s.box(x - 8, -24, 16, 10, trim, 2, 2).cut().fr(x - 6, -21, 12, 3, FIRE if d > 0 else PLASMA).flat()
        for i in range(lv - 1):
            s.rod(x - 8, -10 + i * 5, x + 8, -10 + i * 5, COPPER, 1.6).cut()
        s.ball((25 - 6 * f) * d, -27 + f % 2, 3, 3, STEEL).cut()
        if lv == 3 or f == 2:
            arc(s, [(x, -24), (x + 7 * d, -30), (x - d, -29), (7 * d, -25)], MAGENTA)
    s.ball(0, 2, 16, 13, "b654df").cut()
    grin(s, f, 0, -1, PLASMA, 7, 5, "visor")
    if f == 2:
        flare(s, 0, -20, MAGENTA, 11)
    return s.finish()


# ---------------------------------------------------------------- kaynasma katlari: iki malzemenin govdesi tek ucubede

def w2_kazan(f, lv):
    """Buhar Kazani: rezistans + damacana. Dudugu calinca kacacaksin."""
    s, trim = stand(lv)
    b = [0, -1, 2, 3][f]
    for d in (-1, 1):
        s.tube([(16 * d, 10), (28 * d, 8), (28 * d, -10)], COPPER, 3.4).cut()
        s.box(28 * d - 6, -14, 12, 5, trim).cut()
        if f != 3:
            puffs(s, 28 * d, -20, d, WHITE, f)
    s.ball(0, 1 + b, 23, 19, COPPER).dither().cut()
    s.box(-24, 7 + b, 48, 5, trim, 2, 2).cut()
    for i in range(5):
        s.fr(-20 + i * 9, 8 + b, 2, 2, DARK)
    s.flat()
    s.ball(0, -18 + b, 10, 5, trim).cut().rod(0, -20 + b, 0, -25 + b, DARK, 2.4).cut()
    grin(s, f, 0, -4 + b, FIRE, 8, 5.4)
    if f == 2:
        fire(s, 0, 24, 13, f)
    return s.finish()


def w2_bobin(f, lv):
    """Tesla Bobini: damacana + aku. Saci hep dik."""
    s, trim = stand(lv)
    s.rod(0, 4, 0, -18, COPPER, 7).cut()
    for i in range(5):
        s.rod(-9, 2 - i * 4, 9, 0 - i * 4, "f09a55", 1.7).cut()
    s.ball(0, -21, 21, 6.5, trim).cut().ball(0, -22, 13, 3, "e8f4ff").flat()
    s.ball(0, 2, 18, 13, WATER).cut()
    s.fr(-13, -4, 3, 8, ICE).flat()
    grin(s, f, 0, 0, SUN, 7, 5, "wild")
    if f != 3:
        k = [4, -4, 9, 0][f]
        for d in (-1, 1):
            arc(s, [(20 * d, -21), (26 * d, -14 + k), (22 * d, -6), (31 * d, 2 + k)], PLASMA)
            if lv == 3 or f == 2:
                flare(s, 24 * d, -24, PLASMA, 9 if f == 2 else 6)
    return s.finish()


def w2_ark(f, lv):
    """Ark Ocagi: rezistans + aku. Kaynak maskesini kimse takmadi."""
    s, trim = stand(lv)
    for d in (-1, 1):
        s.tube([(17 * d, 10), (27 * d, 2), (24 * d, -12), (10 * d, -22)], DARK, 3.4).cut()
        s.rod(12 * d, -21, 4 * d, -25, trim, 2.6, 1.4).cut()
    s.box(-20, -13, 40, 30, "7c3a4c", 4, 5).dither().cut()
    s.box(-22, -15, 44, 5, trim, 2, 2).cut()
    grin(s, f, 0, -2, "ffb45e", 8, 5, "visor")
    if f != 3:
        flare(s, 0, -25, [AMBER, SUN, WHITE][f], [8, 6, 13][f])
    for i in range(lv + 1):
        s.fl(-18 + i * 12, 14, -14 + i * 12, 14, SUN, 2)
    return s.finish()


def w2_dolu(f, lv):
    """Dolu Topu: dondurucu + damacana. Yaz tatilini iptal eder."""
    s, trim = stand(lv)
    y = [0, 1, 5, 2][f]
    s.rod(0, 8, 0, -17 + y, "5e86c8", 13, 11).cut()
    s.ball(0, -21 + y, 14, 5.5, trim).cut().ball(0, -22 + y, 10, 3.2, DARK).flat()
    if f != 3:
        s.ball(0, -24 + y - (9 if f == 2 else 0), 6.5, 6.5, ICE).cut()
    for d in (-1, 1):
        s.ball(22 * d, 12, 8, 8, "4867a4").cut().ball(22 * d, 12, 3, 3, trim).cut()
        for i in range(lv):
            shard(s, (16 + 6 * i) * d, 3 - i * 5, 9, ICE, 3 * d)
    grin(s, f, 0, -4 + y, WATER, 6, 5)
    return s.finish()


def w2_termit(f, lv):
    """Termit Firini: miknatis + rezistans. Demiri corba yapar."""
    s, trim = stand(lv)
    s.poly([(-24, -20), (24, -20), (17, 17), (-17, 17)], "5a4156", 4).dither().cut()
    s.poly([(-21, -21), (21, -21), (18, -14), (-18, -14)], AMBER).flat()
    s.box(-26, -24, 52, 5, trim, 2, 2).cut()
    for d in (-1, 1):
        x = 19 * d
        drop = [4, 10, 16, 2][f]
        s.rod(x, -19, x - 2 * d, -12 + drop, FIRE, 3.4, 2.4).cut().fr(x - 1, -18, 2, 7 + drop // 2, SUN).flat()
        if lv == 3 and f != 3:
            fire(s, 13 * d, -23, 11 + f % 2 * 3, f)
    if f != 3:
        fire(s, 0, -22, [11, 13, 20][f], f)
    grin(s, f, 0, -4, FIRE, 7, 5.2, "wild")
    return s.finish()


def w2_ray(f, lv):
    """Ray Topu: miknatis + aku. Ucu iki yana bakar, karar veremedi."""
    s, trim = stand(lv)
    back = 4 if f == 2 else 0
    for d in (-1, 1):
        for y in (-13, -3):
            s.box(min(0, 34 * d) - back * d, y, 34, 5, trim, 2).cut()
        for i in range(lv + 1):
            s.box((13 + i * 7) * d - 2 - back * d, -15, 4, 19, VIOLET, 2).cut()
        if f != 3:
            s.fr(min(8 * d, 33 * d), -7, 25, 2, WHITE if f == 2 else PLASMA).flat()
            flare(s, 34 * d, -6, PLASMA, 11 if f == 2 else 4 + f)
    s.ball(0, -3, 15, 16, "4b3f86").cut()
    grin(s, f, 0, -6, PLASMA, 6, 4.6, "visor")
    return s.finish()


def w2_pas(f, lv):
    """Pas Ogutucu: miknatis + asit. Disleri var, disciden kacmis."""
    s, trim = stand(lv)
    turn = f * .26
    for r, c in ((24, "8c4a28"), (18, "b86a35")):
        for i in range(10):
            a = i * math.tau / 10 + (turn if r == 24 else -turn)
            s.poly([(math.cos(a - .2) * (r - 5), -4 + math.sin(a - .2) * (r - 5) * .82), (math.cos(a) * (r + 2), -4 + math.sin(a) * (r + 2) * .82),
                    (math.cos(a + .2) * (r - 5), -4 + math.sin(a + .2) * (r - 5) * .82)], c, 1)
        s.ball(0, -4, r - 3, (r - 3) * .82, c).dither(.5).cut()
    for i in range(lv + 2):
        s.fe(-16 + i * 9, -17 + i * 7 % 13, 2.2, 1.6, POISON)
    s.flat().ball(0, -3, 14, 12, trim).cut()
    grin(s, f, 0, -5, POISON, 6, 4.8, "wild")
    return s.finish()


def w2_azot(f, lv):
    """Azot Tupu: dondurucu + asit. Dokunma, cam olursun."""
    s, trim = stand(lv)
    for d in ((-1, 1) if lv > 1 else (1,)):
        s.rod(23 * d, 12, 23 * d, -10, "3d9a94", 6).cut().box(23 * d - 3, -20, 6, 5, trim).cut()
        if lv == 3:
            shard(s, 31 * d, 8, 13, MINT, 4 * d)
    s.rod(0, 12, 0, -12, "3fc0ae", 17).dither().cut()
    s.box(-17, 9, 34, 4, WHITE).flat()
    s.box(-6, -32, 12, 6, trim, 2, 2).cut().rod(-9, -28, 9, -28, FIRE, 1.8).cut()
    for i in range(4):
        s.rod(-13 + i * 9, -20, -13 + i * 9, -14 + (i + f) % 3 * 2, WHITE, 2.4, .8)
    s.flat()
    grin(s, f, 0, -5, MINT, 7, 5)
    if f == 2:
        for d in (-1, 1):
            puffs(s, 20 * d, -24, d, "d8fff6", f)
    return s.finish()


def w2_sis(f, lv):
    """Zehirli Sis: asit + damacana. Oda parfumu diye satiliyordu."""
    s, trim = stand(lv)
    t = f * 1.3
    for i in range(5 + lv):
        a = i * math.tau / (5 + lv) + t * .3
        s.ball(math.cos(a) * 21, -5 + math.sin(a) * 13, 9 + math.sin(t + i), 8, "6fa04c" if i % 2 else "8cc25a")
    s.dither(.45).cut()
    s.ball(0, -3, 19, 15, "a5d667").cut()
    s.box(-7, -26, 14, 7, trim, 2, 2).cut().fr(-3, -28 - (2 if f == 2 else 0), 6, 2, FIRE).flat()
    grin(s, f, 0, -5, VIOLET, 7, 5, "wild")
    if f != 3:
        for i in range(3 + lv):
            s.fl(-24 + i * 10, 12 + (i * 5 + f * 4) % 8, -26 + i * 10, 17 + (i * 5 + f * 4) % 8, POISON, 2)
        s.flat()
    return s.finish()


# ---------------------------------------------------------------- uzaktan vuran ve ise karisan sloplar (0-5 yurume, 6 darbe)

def _face(s, f, x, y, c, gap=6, r=4.4, skin="d9a066"):
    if f == 6:
        dead(s, x - gap, y, 2.8)
        dead(s, x + gap, y, 2.8)
        s.flat()
        return cry(s, x, y + 9, 5, 4).flat()
    eye(s, x - gap, y, r, (.5, .2), c, .2, skin)
    eye(s, x + gap, y, r - .8, (.5, .3), c, .05, skin)
    s.flat()
    return maw(s, x, y + 9, gap + 1, 3, 2, 3).flat()


def w2_havan(f):
    """Teneke Havan: konserve kutusundan top. Saga bakar."""
    s = Lab(68, 68); b = -abs(step(f)) * 1.6 if f < 6 else 1
    legs(s, 27, f, 8, IRON, "7b3a2a")
    s.rod(4, 2 + b, 22, -18 + b, "8a93a8", 8.5, 10).cut()
    s.ball(23, -19 + b, 9, 9, STEEL).cut().ball(24, -20 + b, 6, 6, DARK).flat()
    s.box(-20, -8 + b, 34, 28, "c4483a", 4, 5).dither().cut()
    s.box(-21, -10 + b, 36, 4, STEEL).cut().box(-21, 16 + b, 36, 4, STEEL).cut()
    s.tube([(-19, -8 + b), (-25, -18 + b), (-17, -22 + b)], AMBER, 1.6).cut()
    _face(s, f, -3, 0 + b, AMBER)
    if f != 6:
        flare(s, -17, -23 + b, SUN, 5 + f % 2)
    return s.finish()


def w2_buyucu(f):
    """Tuplu Buyucu: sapkasi huni, asasi floresan."""
    s = Lab(64, 78); b = -abs(step(f)) * 1.4 if f < 6 else 1; k = step(f) if f < 6 else 0
    legs(s, 32, f, 5, "3a2f6e", DARK)
    s.poly([(-9, 0 + b), (9, 0 + b), (17, 26 + b), (-17, 26 + b)], "5b4bb4", 3).dither().cut()
    s.fl(-15, 23 + b, 15, 23 + b, SUN, 2).flat()
    s.ball(0, -2 + b, 13, 12, "8fd0c0").cut()
    s.poly([(-17, -10 + b), (17, -10 + b), (4, -34 + b), (-1 + k * 3, -36 + b)], "7a62e0", 3).cut()
    s.box(-19, -12 + b, 38, 5, "4a3a9c", 2, 2).cut().fr(-3, -23 + b, 5, 5, SUN).flat()
    s.rod(20, 26 + b, 23, -20 + b, "dfe8f4", 2.6).cut()
    s.tube([(10, 8 + b), (17, 10 + b), (21, 6 + b)], "8fd0c0", 3).cut()
    if f != 6:
        flare(s, 23, -23 + b, PLASMA, 8 + f % 2 * 2)
    _face(s, f, 0, -3 + b, PLASMA, 5, 4.2, "8fd0c0")
    return s.finish()


def w2_kaynakci(f):
    """Seyyar Kaynakci: tank kaynatir, faturasi yok. Saga bakar."""
    s = Lab(68, 68); b = -abs(step(f)) * 1.5 if f < 6 else 1
    legs(s, 28, f, 6, "4a5a86", "6a3a28")
    s.rod(-19, 12 + b, -19, -10 + b, "3f9a6a", 6).cut().box(-22, -20 + b, 6, 5, STEEL).cut()
    s.box(-14, 0 + b, 28, 21, "e08a34", 4, 4).dither().cut()
    s.fr(-12, 12 + b, 24, 3, WHITE).flat()
    s.ball(0, -9 + b, 15, 14, "50617f").cut()
    if f == 6:
        dead(s, -4, -9, 3, WHITE); dead(s, 7, -9, 3, WHITE); s.flat()
    else:
        s.box(-7, -15 + b, 21, 10, DARK, 2, 3).cut().fr(-4, -13 + b, 15, 5, MINT).fr(-3, -12 + b, 4, 1, WHITE).flat()
        s.fl(-5, 0 + b, 8, -1 + b, INK, 2).flat()
    s.tube([(-19, -14 + b), (-6, 9 + b), (13, 11 + b)], FIRE, 1.7).cut()
    s.rod(12, 10 + b, 25, 6 + b, STEEL, 2.6, 1.6).cut()
    if f != 6:
        flare(s, 28, 5 + b, AMBER if f % 2 else SUN, 6 + f % 3 * 2)
    return s.finish()


def w2_ayna(f):
    """Ayna Kalkan: tuvalet aynasi. Attigini geri yollar, bir de sac duzeltir."""
    s = Lab(62, 74); b = -abs(step(f)) * 1.5 if f < 6 else 1; g = (f * 7) % 26
    legs(s, 31, f, 6, "a06a2e", "5a3420")
    s.ball(0, -4 + b, 22, 27, "e0a33a").cut().ball(0, -4 + b, 17, 22, "a9dcf0", 0, .85).cut()
    s.fp([(-13 + g * .4, -16 + b), (-7 + g * .4, -19 + b), (-13 + g * .4, 12 + b), (-16 + g * .4, 7 + b)], WHITE).flat()
    s.ball(0, -31 + b, 5, 4, "ff8fc0").cut()
    for d in (-1, 1):
        s.ball(21 * d, -4 + b, 3.4, 5, "c47a28").cut()
    _face(s, f, 0, -6 + b, "c8559a", 7, 5, "a9dcf0")
    if f == 6:
        s.fl(-8, -22, 2, -8, INK, 2).fl(2, -8, -5, 6, INK, 2).fl(2, -8, 13, -13, INK, 2).flat()
    return s.finish()


def w2_varil(f):
    """Kizgin Varil: ustunde 'yanici degildir' yazar, yalan."""
    s = Lab(62, 74); b = -abs(step(f)) * 2 if f < 6 else 1
    legs(s, 30, f, 7, DARK, "6b2a22")
    s.rod(0, 14 + b, 0, -10 + b, "d8402f", 19).dither().cut()
    for y in (-14, 2, 17):
        s.box(-21, y + b, 42, 4, "7e2420", 2, 2).cut()
    s.ball(0, -25 + b, 15, 4, DARK).cut()
    s.poly([(0, 6 + b), (8, 17 + b), (-8, 17 + b)], SUN, 1).cut().fr(-1, 10 + b, 2, 4, INK).flat()
    _face(s, f, 0, -9 + b, FIRE, 7, 5, "d8402f")
    if f != 6:
        fire(s, 0, -24 + b, 10 + f % 3 * 2, f % 3)
    return s.finish()


def w2_termos(f):
    """Celik Termos: ici 1998'den beri sicak. Soguga aldirmaz."""
    s = Lab(66, 88); b = -abs(step(f)) * 1.2 if f < 6 else 1; k = step(f) if f < 6 else 0
    legs(s, 37, f, 8, IRON, DARK, 3)
    s.rod(0, 17 + b, 0, -12 + b, "8c9ab4", 21).cut()
    for i in range(4):
        s.fl(-12 + i * 8, -20 + b, -12 + i * 8, 26 + b, "71809c")
    s.flat()
    s.box(-22, 14 + b, 44, 8, "2f8f86", 2, 2).cut().box(-22, -24 + b, 44, 6, "2f8f86", 2, 2).cut()
    s.box(-13, -40 + b, 26, 15, "c9d3e4", 3, 4).cut().box(-15, -29 + b, 30, 4, "2f8f86").cut()
    s.tube([(20, -12 + b), (30, -8 + b + k), (30, 8 + b + k), (21, 11 + b)], "2f8f86", 3).cut()
    for x, y in ((-17, -14), (17, -14), (-17, 9), (17, 9)):
        s.fe(x, y + b, 1.6, 1.6, "e8eef8")
    s.flat()
    _face(s, f, 0, -6 + b, FIRE, 8, 5.4, "8c9ab4")
    return s.finish()


ELEMENT_TOWERS = [w2_rezistans, w2_damacana, w2_aku, w2_dondurucu, w2_asit, w2_miknatis, w2_kazan, w2_bobin, w2_ark, w2_dolu, w2_termit, w2_ray, w2_pas, w2_azot, w2_sis]
ELEMENT_ENEMIES = [w2_havan, w2_buyucu, w2_kaynakci, w2_ayna, w2_varil, w2_termos]
