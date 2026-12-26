"""ZİP Madeni'nin piksel manzarası, vinci, blokları, eşyaları, asansörü, dükkânı ve hayaleti.
python -X utf8 tools/build_mine3.py
"""
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / "assets/sprites/w3"
INK, IRON, STEEL, RIM = "#171329", "#343152", "#656186", "#b0b7c9"
RUST, COPPER, AMBER, LIGHT = "#77344a", "#df6240", "#ffb13b", "#fff1ad"
BLUE, CYAN = "#177b93", "#7bffeb"
W, H = 504, 224


def blend(a, b, v):
    return tuple(round(int(a[i:i+2], 16)*(1-v)+int(b[i:i+2], 16)*v) for i in (1, 3, 5))


class Pixels:
    def __init__(self, w, h):
        self.im = Image.new("RGBA", (w, h))
        self.pen = ImageDraw.Draw(self.im)

    def box(self, x, y, w, h, color):
        self.pen.rectangle((x, y, x+w-1, y+h-1), fill=color)

    def disk(self, x, y, r, color):
        self.pen.ellipse((x-r, y-r, x+r, y+r), fill=color)

    def line(self, x, y, u, v, color, width=1):
        self.pen.line((x, y, u, v), fill=color, width=width)

    def plate(self, x, y, w, h, color=IRON, shine=STEEL):
        self.box(x-1, y-1, w+2, h+2, INK)
        self.box(x, y, w, h, color)
        self.box(x, y, w, 1, shine)
        self.box(x, y+h-1, w, 1, INK)

    def save(self, name):
        self.im.save(OUT / ("maden_" + name + ".png"))


def skyline():
    p, r = Pixels(W, H), Random(71)
    stops = [(0, "#211745"), (52, "#392352"), (88, "#853667"),
             (127, "#e56064"), (154, "#ffb75a"), (224, "#cf5059")]
    for (a, top), (b, bottom) in zip(stops, stops[1:]):
        for y in range(a, b):
            p.box(0, y, W, 1, blend(top, bottom, ((y-a)//3)*3/(b-a)))
    for _ in range(135):
        x, y = r.randrange(W), r.randrange(110)
        p.box(x, y, 1, 1, r.choice(["#aa7197", "#db8593", LIGHT]))
    for _ in range(33):
        x, y = r.randrange(W), r.randrange(83, 149)
        p.box(x, y, r.randrange(10, 90), r.randrange(1, 3), r.choice(["#e57578", "#d96170"]))
    for y in range(-34, 35):
        if y > 2 and y % 5 == 0:
            continue
        dx = round((34*34-y*y)**.5)
        p.box(353-dx, 114+y, dx*2+1, 1, blend("#fffacc", "#ffb848", (y+34)/68))
    # Ötede dağlar, üstlerinde işlemci kuleleri ve asma hatlar.
    for layer, (base, color, edge) in enumerate([(164, "#a84563", "#f77a69"),
                                                  (183, "#683464", "#b4506b"),
                                                  (211, "#39264e", "#78375b")]):
        x = -55
        while x < W:
            w, height = r.randrange(19, 62), r.randrange(20, 64)
            for i in range(0, w*2, 3):
                y = int(base-height*(1-abs(i-w)/w)) + r.randint(-3, 3)
                p.box(x+i, y, 3, H-y, color)
                if i > w:
                    p.box(x+i, y, 3, r.randrange(1, 5), edge)
            x += w+r.randrange(9, 30)
        for _ in range(18):
            x, y, w = r.randrange(W), base-r.randrange(14, 68), r.randint(7, 22)
            p.box(x, y, w, H-y, color)
            p.box(x+1, y-3, w-4, 3, color)
            p.box(x+w-2, y+1, 2, 14, edge)
            for j in range(4):
                p.box(x+1, y+3+j*4, r.randrange(2, w-2), 1, r.choice([edge, color, edge]))
            if r.randrange(3) == 0:
                p.box(x+3, y-18, 1, 16, color)
                p.box(x+3, y-19, 1, 2, AMBER)
    for x, y in [(7, 111), (160, 132), (313, 158), (427, 124), (487, 101)]:
        for k in range(2):
            p.box(x+k*9, y, 4, H-y, "#291f40")
            p.box(x+k*9+2, y+2, 1, H-y-2, "#54305a")
        for yy in range(y+6, H, 14):
            p.line(x+3, yy, x+9, yy+7, "#291f40", 2)
            p.line(x+9, yy+7, x+3, yy+14, "#291f40", 2)
        p.plate(x-4, y, 21, 4)
        p.plate(x+3, y-6, 7, 6, RUST, COPPER)
        p.box(x+5, y-9, 3, 3, AMBER)
    p.save("ufuk")


def station():
    p = Pixels(W, H)
    posts = [(-10, 104), (13, 112), (166, 133), (252, 106), (319, 159), (433, 125), (493, 102), (518, 124)]
    for a, b in zip(posts, posts[1:]):
        for x in range(a[0], b[0]):
            f = (x-a[0]) / (b[0]-a[0])
            y = round(a[1]+(b[1]-a[1])*f + f*(1-f)*92)
            p.box(x, y, 1, 2, INK)
            p.box(x, y+6, 1, 1, IRON)
            if (x-16) % 24 == 0:
                p.box(x-1, y, 3, 5, INK)
                p.box(x-1, y+4, 3, 3, AMBER)
                p.box(x, y+5, 1, 2, LIGHT)
    # Borular, bağlantı kelepçeleri, kablo makaraları.
    for x, h in [(0, 26), (125, 14), (160, 34), (304, 18), (457, 44), (476, 31)]:
        p.plate(x, H-h, 14, h)
        p.box(x+3, H-h, 3, h, STEEL)
        for y in range(H-h, H, 13):
            p.plate(x-2, y, 18, 4, RUST, COPPER)
    for x in [23, 148, 184, 314, 488]:
        for r, c in [(14, INK), (12, IRON), (10, STEEL), (8, IRON), (5, INK), (3, RUST)]:
            p.disk(x, 218, r, c)
    # Kantarcının sundurması.
    p.plate(43, 157, 96, 67)
    for x in range(45, 140, 8):
        p.box(x, 164, 2, 58, INK)
    p.plate(49, 177, 50, 33, INK, STEEL)
    p.box(52, 180, 44, 26, "#ff9751")
    p.box(53, 184, 42, 22, "#ffda80")
    for x in (55, 91):
        p.box(x, 180, 2, 26, RUST)
    p.plate(46, 205, 57, 6, RUST, AMBER)
    p.plate(107, 177, 25, 47)
    p.plate(110, 180, 19, 43, RUST, COPPER)
    for x in (113, 118, 123):
        p.box(x, 183, 3, 10, AMBER)
    p.box(124, 201, 3, 2, LIGHT)
    p.plate(36, 151, 110, 16, RUST, AMBER)
    for i in range(11):
        x = 37+i*10
        p.box(x, 153, 9, 10, COPPER if i%2 else "#ffd893")
        p.box(x, 154, 9, 2, AMBER if i%2 else LIGHT)
        p.plate(x, 164, 9, 6, RUST if i%2 else "#d48750", COPPER if i%2 else AMBER)
    for x in (39, 137):
        p.plate(x, 169, 5, 55)
        p.plate(x-2, 212, 9, 12, RUST, COPPER)
    # Üçgen makaslı vinç. Tambur ve halat oyunda döner.
    for side in (-1, 1):
        for k in range(5):
            x = 252+side*(16+6*k)
            y = 119+20*k
            p.line(x, y, x+side*20, y+20, INK, 5)
            p.line(x, y, x+side*20, y+20, RUST, 3)
            p.line(x+side*14, y, x+side*6, y+20, INK, 4)
            p.line(x+side*14, y, x+side*6, y+20, COPPER, 2)
        for dx in (0, 15):
            for width, hue in [(8, INK), (5, RUST), (3, COPPER), (1, AMBER)]:
                p.line(252+side*(15+dx), 115, 252+side*(47+dx), H, hue, width)
        p.plate(252+side*54-14, 210, 28, 14)
        for j in range(3):
            x = 252+side*54-6+j*8
            p.line(x, 213, x-4, 218, AMBER, 3)
    for y, w in [(107, 72), (143, 85), (173, 101)]:
        p.plate(252-w//2, y, w, 8)
        for x in range(256-w//2, 250+w//2, 7):
            p.box(x, y+2, 3, 2, STEEL)
    p.plate(237, 87, 30, 38, RUST, AMBER)
    for x in (222, 276):
        p.plate(x, 101, 6, 6, AMBER, LIGHT)
    # Satış bandı ve yükleme sandığı.
    for x in (318, 354, 392):
        p.plate(x, 210, 6, 14)
    p.plate(305, 205, 110, 10)
    for x in range(311, 414, 10):
        p.disk(x, 209, 3, INK)
        p.disk(x, 209, 2, STEEL)
    p.plate(413, 188, 53, 36, RUST, COPPER)
    for y in range(191, 221, 8):
        p.box(415, y, 49, 6, "#b85537")
        p.box(415, y, 49, 1, "#ff9243")
    for x in (416, 458):
        p.plate(x, 188, 5, 36)
    p.plate(410, 186, 59, 6, COPPER, AMBER)
    p.plate(432, 195, 14, 20, INK, STEEL)
    for i in range(5):
        p.box(434+4*(i%2), 198+3*i, 6, 2, AMBER)
    p.plate(0, 221, W, 3, IRON, RIM)
    p.save("vinc")


# Sırasıyla karton, eski indirmeler, yedek, şifre ve çekirdek.
STRATA = [
    ("#502f41", "#7c423f", "#99513e", "#b56a45", "#e79856"),
    ("#312342", "#4b3463", "#63417c", "#855894", "#b885b7"),
    ("#182438", "#233e50", "#275769", "#357379", "#5ea489"),
    ("#381c36", "#57253e", "#782d48", "#963c4d", "#c8615c"),
    ("#16182d", "#242642", "#373656", "#4f4861", "#81707a"),
]


def terrain():
    r = Random(542)
    sheet = Pixels(24*12, 24*5)
    for band, palette in enumerate(STRATA):
        for variant in range(12):
            back = variant >= 8
            dark, shade, mid, lit, rim = [blend(c, "#0d0c21", .69) if back else c for c in palette]
            p = Pixels(24, 24)
            p.box(0, 0, 24, 24, dark)
            p.box(1, 1, 22, 21, shade)
            p.box(1, 1, 22, 19, mid)
            p.box(2, 0, 19, 2, lit)
            p.box(0, 2, 2, 14, lit)
            p.box(1, 1, 5, 1, rim)
            p.box(22, 2, 2, 14, shade)
            for k in range(14):
                x, y = r.randrange(2, 21), r.randrange(3, 20)
                w, h = r.randrange(2, 7), r.randrange(2, 5)
                p.box(x, y, min(w, 23-x), min(h, 21-y), r.choice([shade, mid, mid, lit]))
            for k in range(5):
                x, y = r.randrange(1, 20), r.randrange(3, 19)
                p.box(x, y, 3, 2, shade)
                p.box(x, y, 2, 1, dark)
                p.box(x, y+2, 2, 1, lit)
            if not back and variant in (2, 6):
                if band == 0:
                    p.box(4, 4, 16, 10, shade)
                    p.box(5, 5, 14, 8, lit)
                    for y in (7, 9, 11):
                        p.box(7, y, 7 if y == 11 else 10, 1, shade)
                elif band == 1:
                    for y in range(2, 22, 3):
                        p.box(8+y%2*3, y, 5, 2, rim)
                elif band == 2:
                    for i in range(4):
                        p.box(4+i*4, 5, 3, 12, shade)
                        p.box(4+i*4, 5, 1, 9, rim)
                elif band == 3:
                    for i in range(3):
                        p.box(4+i*6, 7, 5, 9, dark)
                        if r.randint(0, 1):
                            p.box(5+i*6, 8, 3, 7, mid)
                else:
                    for x in (6, 12, 18):
                        p.line(x, 2, x, 14, rim)
                        p.line(x, 14, x-4, 18, rim)
                        p.box(x-5, 17, 3, 3, COPPER)
            if back and variant == 10:
                p.box(0, 5, 24, 6, INK)
                p.box(0, 6, 24, 3, shade)
                p.box(0, 6, 24, 1, rim)
                p.box(15, 4, 4, 7, lit)
            sheet.im.paste(p.im, (variant*24, band*24))
    sheet.save("katman")


def items():
    """24x24 karolar; sıra w3_maden_zemin.gd içindeki ITEM_* sabitleriyle aynıdır."""
    r, page = Random(9), Pixels(24*16, 24)

    def cell(n, draw):
        p = Pixels(24, 24)
        draw(p)
        page.im.paste(p.im, (n*24, 0))

    def rock(p):
        for y in range(1, 23):
            cut = max(0, 5-y)+max(0, y-19)
            p.box(1+cut, y, 22-cut*2, 1, INK)
            if 2 < y < 21:
                p.box(3+cut, y, 18-cut*2, 1, "#a9aec4" if y < 7 else "#7d8299" if y < 15 else "#575b75")
                p.box(3+cut, y, 2, 1, "#c8cde0")
        for x, y, w, h in ((8, 8, 4, 1), (11, 9, 1, 4), (15, 13, 4, 1), (15, 11, 1, 2), (6, 15, 3, 1)):
            p.box(x, y, w, h, "#3b3d55")

    def gas(p):
        p.box(0, 0, 24, 24, "#1d3a2c")
        for _ in range(9):
            p.disk(r.randrange(4, 20), r.randrange(4, 20), r.randrange(2, 5), r.choice(["#3f8a4a", "#6fd45c", "#58b04f"]))
        for x, y in ((7, 8), (15, 6), (12, 15)):
            p.disk(x, y, 2, "#c9ff8f")
            p.box(x-1, y-1, 1, 1, "#ffffff")

    def hot(p):
        p.box(0, 0, 24, 24, "#2a1626")
        for k in range(3, 22, 6):
            p.box(k, 0, 2, 3, "#d9a441"); p.box(k, 21, 2, 3, "#d9a441")
            p.box(0, k, 3, 2, "#d9a441"); p.box(21, k, 3, 2, "#d9a441")
        p.plate(4, 4, 16, 16, "#7a2430", "#d1483f")
        p.box(7, 7, 10, 10, "#ff7a2e"); p.box(9, 9, 6, 6, "#ffd45a")

    def core(p):
        p.box(0, 0, 24, 24, "#3a2a10")
        p.box(1, 1, 22, 22, "#d98e1f"); p.box(1, 1, 22, 3, "#fff0a0")
        for y in range(2, 24, 4):
            p.box(8 if y % 8 == 2 else 12, y, 5, 3, INK); p.box(8 if y % 8 == 2 else 12, y, 4, 1, "#fff6cf")

    def steel(p):
        p.plate(1, 1, 22, 22, "#4b5274", RIM)
        p.box(3, 9, 18, 5, "#3a4060")
        for x in range(3, 21, 6):
            p.line(x, 13, x+3, 9, AMBER, 2)
        for x, y in ((4, 4), (19, 4), (4, 19), (19, 19)):
            p.disk(x, y, 1, RIM)

    def spike(p):
        for k in range(4):
            x = k*6
            for y in range(13):
                w = 1+y*5//12
                p.box(x+3-w//2-1, 11+y, w+2, 1, INK); p.box(x+3-w//2, 11+y, w, 1, "#dff6ff" if y < 5 else ["#8fdcff", "#c98bff", "#9fe8c0", "#ff9ac0"][k])

    def printer(p):
        p.plate(1, 3, 22, 20, "#b9b3c9", "#f2f0ff")
        p.box(1, 17, 22, 5, "#8a84a3")
        p.box(3, 8, 18, 7, INK); p.box(5, 10, 14, 3, "#ff5a4f")
        p.box(6, 10, 3, 3, "#fff1ad"); p.box(15, 10, 3, 3, "#fff1ad")
        p.box(6, 0, 12, 4, INK); p.box(7, 0, 10, 3, "#fffaf0")
        p.box(4, 5, 2, 2, "#54d67a")

    def chest(p):
        p.plate(2, 5, 20, 17, "#b5722e", "#ffc06a")
        p.box(2, 11, 20, 2, INK)
        for x in (5, 16):
            p.box(x, 5, 3, 17, "#8d94b8"); p.box(x, 5, 1, 17, RIM)
        p.plate(9, 9, 6, 7, AMBER, LIGHT); p.box(11, 11, 2, 3, INK)

    def key(p):
        p.disk(8, 9, 6, INK); p.disk(8, 9, 5, "#ffd23f"); p.disk(8, 9, 2, INK)
        p.box(11, 8, 11, 5, INK); p.box(12, 9, 9, 2, "#ffd23f"); p.box(17, 10, 2, 5, INK); p.box(20, 10, 2, 5, INK)

    def tnt(p):
        p.plate(6, 7, 12, 15, "#e0403f", "#ff9a8a"); p.box(6, 12, 12, 4, "#fff1ad"); p.box(8, 13, 8, 1, INK)
        p.line(12, 6, 15, 2, "#c9b48a", 2); p.box(15, 0, 3, 3, AMBER)

    def cube(p):
        p.plate(3, 4, 18, 17, "#ffd04a", LIGHT); p.box(3, 17, 18, 4, "#d9912a")
        for y in range(4, 19, 3):
            p.box(10 if y % 2 else 12, y, 3, 2, INK)
        p.box(10, 17, 5, 5, INK); p.box(11, 18, 3, 3, RIM)

    def idol(p):
        p.disk(12, 9, 8, INK); p.disk(12, 9, 7, "#ffd23f"); p.box(8, 5, 5, 2, "#fffbe0")
        p.box(8, 8, 3, 3, INK); p.box(14, 8, 3, 3, INK); p.box(9, 13, 7, 2, INK); p.box(11, 13, 2, 1, "#fffbe0")
        p.plate(7, 17, 10, 5, "#d98e1f", "#ffe88a")

    def rocket(p):
        for x in (4, 13):
            p.plate(x, 4, 6, 13, "#dfe4f5", "#ffffff"); p.box(x, 10, 6, 3, "#ff5a4f"); p.box(x+1, 18, 4, 3, AMBER); p.box(x+2, 21, 2, 2, LIGHT)
        p.box(9, 8, 5, 4, INK)

    def heart(p):
        for grow, tint in ((1, INK), (0, "#ff4f6d")):
            p.disk(8, 9, 5+grow, tint); p.disk(16, 9, 5+grow, tint)
            for y in range(10):
                p.box(3+y-grow, 10+y, 19-2*y+2*grow, 1+grow, tint)
        p.box(6, 6, 3, 3, "#ffd0d8")

    def battery(p):
        p.box(9, 2, 6, 3, INK); p.box(10, 3, 4, 2, RIM); p.plate(6, 5, 12, 17, "#2f9c56", "#8dffb0")
        p.box(12, 8, 2, 5, LIGHT); p.box(9, 12, 6, 2, LIGHT); p.box(10, 13, 2, 5, LIGHT)

    def licence(p):
        p.plate(3, 4, 18, 14, "#fffaf0", "#ffffff"); p.box(5, 7, 14, 1, "#8d86a8"); p.box(5, 10, 10, 1, "#8d86a8")
        p.disk(16, 15, 4, INK); p.disk(16, 15, 3, "#ff5a4f"); p.box(14, 18, 2, 5, "#ff5a4f"); p.box(17, 18, 2, 5, "#ff5a4f")

    for n, draw in enumerate((rock, gas, hot, core, steel, spike, printer, chest, key, tnt, cube, idol, rocket, heart, battery, licence)):
        cell(n, draw)
    page.save("esya")


def lift():
    p = Pixels(72, 48)
    p.box(4, 0, 2, 46, INK); p.box(66, 0, 2, 46, INK)
    for y in range(0, 46, 6):
        p.line(5, y, 8, y+3, STEEL); p.line(66, y, 63, y+3, STEEL)
    p.plate(12, 2, 48, 5, COPPER, AMBER)
    p.box(14, 7, 44, 39, "#15112a")
    for x in range(16, 58, 6):
        p.box(x, 8, 1, 37, "#3b3760")
    for y in range(12, 46, 8):
        p.box(14, y, 44, 1, "#2c2850")
    p.plate(12, 7, 3, 39); p.plate(57, 7, 3, 39)
    p.plate(28, 9, 16, 8, "#1c1830", STEEL)
    p.box(35, 10, 2, 5, "#6dff9e"); p.box(33, 12, 6, 1, "#6dff9e"); p.box(34, 11, 4, 1, "#6dff9e")
    for x in (9, 62):
        p.disk(x, 5, 2, INK); p.disk(x, 5, 1, LIGHT)
    p.save("asansor")


def stall():
    """Korsan CD'cinin tentesi."""
    p = Pixels(192, 60)
    for x in (4, 184):
        p.plate(x, 10, 4, 50, "#7a4526", "#c98a4a")
    for k in range(16):
        tint = "#c93a56" if k % 2 else "#fff1d0"
        p.box(k*12, 4, 12, 11, INK); p.box(k*12, 5, 12, 8, tint); p.disk(k*12+6, 13, 5, INK); p.disk(k*12+6, 12, 4, tint)
    for k in range(9):
        x, y = 22+k*18, 20+(k % 3)*2
        p.disk(x, y, 4, INK); p.disk(x, y, 3, ["#8fdcff", "#c98bff", "#9fe8c0"][k % 3]); p.box(x-2, y-2, 2, 1, "#ffffff"); p.box(x, y, 1, 1, INK)
    p.save("tente")


def trial():
    """Deneme süresi hayaleti: 4 kare 60x52, dişli bir açılır pencere."""
    sheet = Pixels(240, 52)
    for f in range(4):
        p, gape = Pixels(60, 52), (0, 3, 6, 3)[f]
        for k in range(6):
            x = 6+k*8
            p.disk(x+4, 42+(k+f) % 3*2, 5, INK); p.disk(x+4, 41+(k+f) % 3*2, 4, "#c9d6f2")
        p.plate(4, 3, 52, 38, "#eef2ff", "#ffffff")
        p.box(4, 3, 52, 8, "#3f7bff"); p.box(4, 3, 52, 1, "#a9c6ff"); p.box(47, 4, 7, 6, "#ff5a4f"); p.line(49, 5, 52, 8, "#ffffff"); p.line(52, 5, 49, 8, "#ffffff")
        p.box(7, 6, 22, 2, "#dbe6ff")
        for x in (14, 36):
            p.box(x, 14, 11, 9, INK); p.box(x+3+(f % 2), 17, 4, 4, "#ff3b4e")
            p.line(x-1, 12 if x == 14 else 15, x+11, 15 if x == 14 else 12, INK, 2)
        p.box(11, 27, 39, 5+gape, INK)
        for k in range(6):
            p.box(13+k*6, 27, 4, 3, "#ffffff"); p.box(15+k*6, 29+gape, 4, 3, "#ffffff")
        sheet.im.paste(p.im, (f*60, 0))
    sheet.save("deneme")


def boulder():
    p, r = Pixels(48, 48), Random(4)
    p.disk(24, 24, 23, INK); p.disk(24, 24, 21, "#5b6484"); p.disk(21, 20, 16, "#7d88ad")
    for _ in range(13):
        a, b = r.randrange(9, 39), r.randrange(9, 39)
        if (a-24)**2+(b-24)**2 < 250:
            p.disk(a, b, 6, INK); p.disk(a, b, 5, r.choice(["#8fdcff", "#c98bff", "#ff9ac0", "#ffe36b", "#c9d2e8"])); p.disk(a, b, 1, INK)
    p.save("gulle")


def pickaxe():
    p = Pixels(28, 28)
    p.line(4, 24, 19, 9, INK, 5); p.line(4, 24, 19, 9, "#a8693c", 3); p.line(4, 23, 18, 9, "#dd9b57", 1)
    for off, tint in ((0, INK), (1, "#93a0c4"), (2, "#e8edff")):
        p.pen.line([(8+off, 3+off), (17, 4+off), (23-off, 10), (24-off, 19-off)], fill=tint, width=5-off*2 if off < 2 else 1)
    p.save("kazma")


if __name__ == "__main__":
    skyline()
    station()
    terrain()
    items()
    lift()
    stall()
    trial()
    boulder()
    pickaxe()
