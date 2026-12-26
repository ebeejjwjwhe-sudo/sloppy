"""ZİP Madeni'nin piksel manzarası, vinci, kazı aracı ve blokları.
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


def crawler():
    p = Pixels(4*36, 32)
    for i in range(4):
        x = 36*i+18
        p.plate(x-12, 22, 24, 8)
        for u in (-8, 0, 8):
            p.disk(x+u, 25, 4, INK)
            p.disk(x+u, 25, 3, STEEL)
            p.disk(x+u, 25, 2, IRON)
            p.box(x+u, 25, 1, 1, RIM)
        for u in range(-11, 10, 4):
            p.box(x+u+i, 29, 2, 2, STEEL)
        p.plate(x-13, 12, 4, 10)
        p.plate(x-14, 11, 6, 3, RUST, AMBER)
        p.plate(x-11, 15, 23, 8, COPPER, AMBER)
        p.box(x-10, 20, 21, 2, RUST)
        p.plate(x-6, 16, 12, 6, AMBER, LIGHT)
        for u in range(-3, 6, 4):
            p.line(x+u, 17, x+u-2, 20, INK, 2)
        p.plate(x+9, 14, 5, 6, BLUE, CYAN)
        p.box(x+11, 15, 3, 3, LIGHT)
        p.box(x-9, 17, 2, 2, LIGHT if i in (1, 2) else RUST)
    p.save("palet")


if __name__ == "__main__":
    skyline()
    station()
    terrain()
    crawler()
