"""Dev Madeni'nin bütün resimleri: ağzın dışı, dişler, simgeler, matkap, yutulmuş eşyalar, yaratıklar, kalp. Et resim değildir: w3_maden.gdshader çizer.
python -X utf8 tools/build_mine3.py [önizleme klasörü]
Kare sayıları W3Art.FRAMES, sıralar w3_maden_zemin.gd (SWALLOW) ile aynıdır.
"""
from math import cos, pi, sin
from pathlib import Path
from random import Random
from PIL import Image, ImageChops, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parents[1] / "assets/sprites/w3"
INK, IRON, STEEL, RIM = "#171329", "#343152", "#656186", "#b0b7c9"
RUST, COPPER, AMBER, LIGHT = "#77344a", "#df6240", "#ffb13b", "#fff1ad"
GUM = ("#8f2f55", "#c04a72", "#e56a8c", "#ff93a8", "#ffc4cc")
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

    def solid(self, paint, base, light, dark, depth=2, ink=INK):
        """paint(kalem) ile verilen biçimi hacimli boyar: üst sol ışık, alt sağ gölge, mürekkep çerçeve."""
        mask = Image.new("L", self.im.size)
        paint(ImageDraw.Draw(mask))
        if ink:
            self.im.paste(ink, (0, 0), mask.filter(ImageFilter.MaxFilter(3)))
        self.im.paste(base, (0, 0), mask)
        for way, tint in ((-depth, dark), (depth, light)):
            self.im.paste(tint, (0, 0), ImageChops.subtract(mask, ImageChops.offset(mask, way, way)))
        self.pen = ImageDraw.Draw(self.im)

    def save(self, name):
        self.im.save(OUT / ("maden_" + name + ".png"))


def sheet(name, size, draws):
    page = Image.new("RGBA", (size[0]*len(draws), size[1]))
    for n, draw in enumerate(draws):
        p = Pixels(*size)
        draw(p)
        page.paste(p.im, (n*size[0], 0))
    page.save(OUT / ("maden_" + name + ".png"))


def big_tooth(p, x, w, top, low, up, seed):
    """up: üst çeneden sarkar. Yapay zekâ dişi: hiçbiri ötekine benzemez."""
    r = Random(seed)
    lean, cut = r.randint(-4, 4), r.randint(7, 13)
    if up:
        pts = [(x, top), (x+w, top), (x+w-2+lean, low-cut), (x+w-cut+lean, low), (x+cut+lean, low), (x+2+lean, low-cut)]
    else:
        pts = [(x+2+lean, top+cut), (x+cut+lean, top), (x+w*0.5+lean, top+r.randint(2, 5)), (x+w-cut+lean, top), (x+w-2+lean, top+cut), (x+w, low), (x, low)]
    tone = r.choice([("#f3ead2", "#fffdf0", "#c9b795"), ("#efe2bd", "#fff8dc", "#bfa679"), ("#f7f1e4", "#ffffff", "#cbbfae")])
    p.solid(lambda d: d.polygon(pts, fill=255), *tone, 3)
    for k in range(3):
        a = x+w*(0.25+0.25*k)+lean
        p.line(a, top+16, a+r.randint(-2, 2), low-16, tone[2], 1)
    if r.random() < 0.3:
        p.disk(x+w*0.6, (top+low)/2, 4, "#6b4a3c")
        p.disk(x+w*0.6, (top+low)/2, 2, "#35202c")


def eyes(p, x, y, gap, mood=0):
    for side in (0, gap):
        p.box(x+side, y, 3, 4, INK); p.box(x+side, y, 1, 1, "#ffffff")
    if mood:
        p.line(x-1, y-3, x+3, y-1, INK); p.line(x+gap+3, y-3, x+gap-1, y-1, INK)


def molar(p, tone, box=(5, 6, 30, 22), roots=((7, 30), (15, 31), (23, 30))):
    a, b, c, d = box

    def shape(pen):
        pen.rounded_rectangle((a, b+2, c, d), 5, fill=255)
        for k in range(3):
            x = a+1+k*(c-a-2)/3
            pen.ellipse((x, b-2, x+(c-a)/3, b+8), fill=255)
        for x, y in roots:
            pen.polygon([(x-3, d-3), (x+6, d-3), (x+3, y), (x, y)], fill=255)
    p.solid(shape, *tone)
    for k in range(2):
        x = a+(k+1)*(c-a)/3
        p.line(x, b+1, x, b+5, tone[2])


def skyline():
    p, r = Pixels(W, H), Random(71)
    for y in range(H):
        p.box(0, y, W, 1, blend("#5ba7f2", "#dff6ff", min(1.0, (y//4)*4/150)))
    # Dudakların arasından masaüstü görünür: tepeler, simgeler.
    for x, y, w in ((60, 74, 60), (210, 62, 90), (380, 80, 70)):
        for k in range(4):
            p.disk(x+k*w/4, y+(k % 2)*4, 9+(k*7) % 6, "#ffffff")
    for base, amp, c in ((134, 14, "#8fd06a"), (146, 10, "#66b24e")):
        for x in range(0, W, 2):
            y = int(base+amp*sin(x*0.013+base)+4*sin(x*0.05))
            p.box(x, y, 2, H-y, c)
    for x, y, c in ((30, 96, "#ffcf52"), (128, 104, "#ffffff"), (318, 98, "#ffcf52"), (452, 100, "#ff7a6a")):
        p.plate(x, y, 18, 15, c, "#ffffff")
        p.box(x, y-3, 8, 3, c)
        p.box(x-2, y+18, 22, 3, "#eaf6ff")
    # Üst çene
    x, n = -14, 0
    while x < W:
        w = r.randint(34, 58)
        big_tooth(p, x, w, 18, r.randint(58, 80), True, 100+n)
        x, n = x+w+r.randint(-3, 2), n+1
    for x in range(0, W, 2):
        y = int(24+7*abs(sin(x*0.064+0.6))+3*sin(x*0.02))
        p.box(x, 0, 2, y, GUM[2]); p.box(x, y-5, 2, 3, GUM[3]); p.box(x, y, 2, 2, GUM[0]); p.box(x, 0, 2, 10, GUM[1])
    # Alt çene
    x, n = -20, 0
    while x < W:
        w = r.randint(38, 66)
        big_tooth(p, x, w, r.randint(136, 158), H, False, 300+n)
        x, n = x+w+r.randint(-4, 3), n+1
    for x in range(0, W, 2):
        y = int(194+6*sin(x*0.09)+3*sin(x*0.031+2))
        p.box(x, y-2, 2, 2, GUM[0]); p.box(x, y, 2, 3, GUM[4]); p.box(x, y+3, 2, 9, GUM[3]); p.box(x, y+12, 2, H-y, GUM[2])
    for _ in range(70):
        x, y = r.randrange(W), r.randrange(207, H)
        p.box(x, y, r.randint(2, 6), 1, r.choice([GUM[1], GUM[3], GUM[4]]))
    # Tükürük ipleri
    for x, y, h in ((92, 30, 128), (296, 28, 96), (420, 30, 140)):
        p.box(x, y, 1, h, "#e4fbff"); p.box(x-1, y+h//2, 3, 6, "#e4fbff"); p.box(x, y+h//2+1, 1, 3, "#ffffff")
    p.save("ufuk")


def station():
    """Diş tozu kasabası: hasta koltuğu, asansör kulesi, tartı ve kavanoz."""
    p = Pixels(W, H)
    # Koltuk
    p.plate(66, 214, 60, 10); p.plate(90, 196, 12, 18, STEEL, RIM)
    p.solid(lambda d: d.rounded_rectangle((60, 184, 126, 197), 5, fill=255), "#3fa7b8", "#8fe6ea", "#22677c")
    p.solid(lambda d: d.polygon([(56, 142), (70, 138), (78, 186), (64, 190)], fill=255), "#3fa7b8", "#8fe6ea", "#22677c")
    p.solid(lambda d: d.rounded_rectangle((50, 128, 72, 145), 5, fill=255), "#3fa7b8", "#8fe6ea", "#22677c")
    p.box(132, 128, 4, 92, INK); p.box(133, 128, 2, 92, RIM)
    p.line(134, 130, 108, 112, INK, 5); p.line(134, 130, 108, 112, RIM, 3)
    p.solid(lambda d: d.polygon([(94, 104), (118, 108), (112, 122), (92, 116)], fill=255), "#f2f4ff", "#ffffff", "#9aa3c4")
    p.plate(128, 170, 24, 5, STEEL, RIM); p.disk(140, 166, 5, INK); p.disk(140, 166, 4, "#8fe6ff")
    # Kapı tabelası
    p.plate(8, 150, 42, 20, "#fff4dc", "#ffffff"); p.box(27, 170, 4, 54, INK); p.box(28, 170, 2, 54, "#c98a4a")
    p.solid(lambda d: (d.ellipse((14, 153, 25, 163), fill=255), d.rectangle((15, 160, 18, 167), fill=255), d.rectangle((21, 160, 24, 167), fill=255)), "#ffffff", "#ffffff", "#c9d2e8", 1)
    p.line(31, 160, 43, 160, "#e0403f", 3); p.line(37, 154, 37, 166, "#e0403f", 3)
    # Asansör kulesi: iki kürdan kule, tepede makara
    for side in (-1, 1):
        a, b = 252+side*32, 252+side*15
        p.line(a, 224, b, 124, INK, 8); p.line(a, 224, b, 124, "#c98a4a", 5); p.line(a-1, 224, b-1, 124, "#f2c37a", 2)
    for y, w in ((206, 54), (178, 44), (150, 36)):
        p.plate(252-w//2, y, w, 5, "#c98a4a", "#f2c37a")
    p.plate(228, 116, 48, 9, STEEL, RIM)
    # Tartı, bant, kavanoz
    for x in (322, 360, 396):
        p.plate(x, 210, 6, 14)
    p.plate(308, 204, 104, 10)
    for x in range(314, 410, 10):
        p.disk(x, 209, 3, INK); p.disk(x, 209, 2, STEEL)
    p.solid(lambda d: d.rounded_rectangle((420, 150, 478, 222), 9, fill=255), "#a9d6e8", "#f2feff", "#6fa6c4", 3)
    p.box(426, 158, 46, 58, "#cdeefa"); p.box(429, 160, 4, 50, "#ffffff")
    p.plate(416, 143, 66, 10, "#ff6f7f", "#ffc0c4")
    p.plate(430, 176, 38, 16, "#fff4dc", "#ffffff"); p.box(436, 182, 26, 1, "#8d86a8"); p.box(436, 186, 18, 1, "#8d86a8")
    # Dev fırça: tarla çiti gibi
    p.solid(lambda d: d.rounded_rectangle((486, 92, 497, 222), 5, fill=255), "#7ad0ff", "#d6f5ff", "#3f86b8")
    for k in range(9):
        p.box(476, 96+k*5, 10, 4, INK); p.box(477, 97+k*5, 9, 2, "#ffffff" if k % 2 else "#9fe8c0")
    p.save("kule")


def teeth():
    def milk(p):
        def shape(d):
            d.rounded_rectangle((9, 9, 26, 22), 6, fill=255)
            d.polygon([(10, 19), (16, 19), (14, 28), (11, 28)], fill=255); d.polygon([(19, 19), (25, 19), (24, 28), (21, 28)], fill=255)
        p.solid(shape, "#fff6e2", "#ffffff", "#dcc6a4")
        eyes(p, 13, 14, 7); p.box(17, 19, 2, 1, INK); p.box(11, 18, 2, 1, "#ffb3bf"); p.box(23, 18, 2, 1, "#ffb3bf")

    def cutter(p):
        p.solid(lambda d: (d.polygon([(8, 5), (27, 5), (28, 10), (25, 21), (21, 31), (15, 31), (11, 21), (7, 10)], fill=255)), "#dcebff", "#ffffff", "#93aed8")
        p.line(13, 8, 14, 18, "#ffffff", 2); p.line(22, 8, 21, 20, "#b6cbea"); p.box(8, 5, 20, 2, "#ffffff")

    def fang(p):
        p.solid(lambda d: d.polygon([(11, 3), (24, 3), (27, 9), (25, 18), (19, 33), (16, 33), (11, 19), (8, 9)], fill=255), "#ffe39a", "#fffbe0", "#d09a45")
        p.line(14, 7, 16, 22, "#ffffff", 2); p.box(10, 4, 16, 2, "#ff93a8"); p.box(11, 3, 14, 1, "#ffc4cc")

    def grinder(p):
        molar(p, ("#f0b57a", "#ffe0b8", "#a8693c"))
        p.box(14, 9, 8, 4, "#8d94b8"); p.box(14, 9, 8, 1, "#dfe4f5"); eyes(p, 11, 15, 11, 1)

    def gold(p):
        molar(p, ("#ffc62e", "#fff6b0", "#c07a12"))
        for x, y in ((11, 11), (24, 8)):
            p.line(x-3, y, x+3, y, "#ffffff"); p.line(x, y-3, x, y+3, "#ffffff")

    def gem(p):
        pts = [(18, 2), (30, 10), (27, 24), (18, 33), (9, 24), (6, 10)]
        p.solid(lambda d: d.polygon(pts, fill=255), "#58d8f2", "#d8fdff", "#2383b8")
        for a in pts:
            p.line(18, 13, *a, "#b8f6ff")
        p.pen.polygon([(18, 2), (30, 10), (18, 13)], fill="#f2ffff"); p.pen.polygon([(18, 13), (6, 10), (9, 24)], fill="#3fb2d8")
        p.line(18, 13, 18, 33, "#ffffff")

    def king(p):
        molar(p, ("#c98bff", "#f2dcff", "#7a3fb8"), (4, 11, 31, 25), ((6, 33), (15, 34), (24, 33)))
        p.solid(lambda d: d.polygon([(6, 12), (5, 2), (12, 7), (18, 0), (24, 7), (31, 2), (30, 12)], fill=255), "#ffd23f", "#fff6b0", "#c98a1a", 1)
        for x in (10, 18, 26):
            p.box(x-1, 8, 2, 2, "#ff4f6d")
        eyes(p, 11, 17, 11, 1); p.box(15, 23, 6, 1, INK)

    def joker(p):
        p.solid(lambda d: d.pieslice((3, 6, 33, 36), 180, 360, fill=255), "#ff7f98", "#ffc4cc", "#b83f64")
        for k in range(5):
            p.box(6+k*5, 17, 4, 6, INK); p.box(6+k*5, 17, 4, 5, "#ffffff" if k != 2 else "#ffd23f")
        p.solid(lambda d: d.rounded_rectangle((5, 24, 31, 30), 3, fill=255), "#ff7f98", "#ffc4cc", "#b83f64", 1)
        for k in range(5):
            p.box(7+k*5, 23, 3, 3, "#ffffff")

    def rotten(p):
        molar(p, ("#7a5a3c", "#a88a5a", "#3f2a2a"))
        p.disk(20, 14, 5, INK); p.disk(20, 14, 3, "#5f8a2a"); p.disk(10, 18, 2, INK)
        for x in (8, 26):
            p.line(x, 5, x+2, 2, "#9fd04a"); p.line(x+2, 2, x, 0, "#9fd04a")

    def lullaby(p):
        p.plate(5, 10, 26, 17, "#6f5ad8", "#b8a8ff"); p.box(8, 12, 20, 6, "#fff4dc")
        p.disk(13, 22, 3, INK); p.disk(23, 22, 3, INK); p.box(13, 22, 1, 1, RIM); p.box(23, 22, 1, 1, RIM)
        p.disk(18, 15, 2, "#ffd23f"); p.disk(19, 14, 2, "#fff4dc")
        p.line(26, 7, 26, 1, "#ffffff", 2); p.line(26, 1, 31, 3, "#ffffff", 2); p.disk(24, 7, 2, "#ffffff")

    def relic(p):
        p.solid(lambda d: (d.line((11, 25, 25, 11), fill=255, width=6), [d.ellipse((x-4, y-4, x+4, y+4), fill=255) for x, y in ((8, 24), (12, 28), (24, 8), (28, 12))]), "#ffe9c4", "#ffffff", "#c9a878")
    sheet("dis", (36, 36), [lambda p: None, milk, cutter, fang, grinder, gold, gem, king, joker, rotten, lullaby, relic])


def items():
    r = Random(9)

    def rock(p):
        p.solid(lambda d: d.polygon([(4, 3), (15, 1), (22, 7), (22, 17), (16, 22), (6, 22), (1, 15), (2, 7)], fill=255), "#cbb27a", "#f6e6b4", "#8a6a3a", 3)
        for x, y in ((8, 8), (15, 12), (9, 16)):
            p.disk(x, y, 1, "#8a6a3a")
        p.line(12, 4, 14, 9, "#8a6a3a"); p.line(14, 9, 11, 13, "#8a6a3a")

    def cola(p):
        p.box(0, 0, 24, 24, "#3a1620")
        for _ in range(12):
            x, y, a = r.randrange(3, 21), r.randrange(3, 21), r.randrange(2, 5)
            p.disk(x, y, a, r.choice(["#7a2f2a", "#a8482f", "#5a2028"])); p.box(x-1, y-a+1, 1, 1, "#ffd8b0")
        for x, y in ((7, 6), (17, 10), (10, 17)):
            p.disk(x, y, 2, "#ffe0c0"); p.disk(x, y, 1, "#a8482f")

    def nerve(p):
        p.box(0, 0, 24, 24, "#1b2455")
        for pts in ([(0, 12), (7, 10), (12, 12), (18, 15), (23, 12)], [(12, 0), (10, 6), (12, 12), (14, 18), (12, 23)]):
            p.pen.line(pts, fill="#12183a", width=7); p.pen.line(pts, fill="#f2c33a", width=5); p.pen.line(pts, fill="#fff6a8", width=2)
        p.disk(12, 12, 5, "#f2c33a"); p.disk(12, 12, 3, "#ffffff")

    def fill(p):
        p.plate(1, 1, 22, 22, "#b9d8e4", "#ffffff"); p.box(2, 19, 20, 3, "#7fa6bc"); p.box(19, 3, 3, 18, "#93b8cc")
        p.box(5, 6, 8, 2, "#ffffff"); p.line(6, 15, 11, 12, "#93b8cc"); p.line(11, 12, 16, 15, "#93b8cc")

    def steel(p):
        p.plate(1, 1, 22, 22, "#7d88ad", "#e8edff")
        for y in range(5, 21, 5):
            p.line(2, y, 21, y-2, "#4b5274", 2); p.line(2, y+1, 21, y-1, "#b8c2e2")
        for x, y in ((4, 4), (19, 4), (4, 19), (19, 19)):
            p.disk(x, y, 1, INK)

    def spike(p):
        for k, (h, lean) in enumerate(((14, -1), (18, 1), (12, 0), (16, 1))):
            x = 3+k*6
            p.pen.polygon([(x-3, 24), (x+3, 24), (x+lean, 23-h)], fill=INK); p.pen.polygon([(x-1, 24), (x+2, 24), (x+lean, 25-h)], fill="#f2d49a"); p.line(x, 23, x+lean, 27-h, "#fff6d8")

    def trap(p):
        p.plate(1, 2, 22, 20, "#e0503c", "#ffb0a0"); p.box(4, 6, 16, 10, INK)
        for k in range(4):
            p.box(6+k*4, 8, 2, 6, "#f2d49a"); p.box(6+k*4, 8, 1, 3, "#fff6d8")
        p.box(3, 18, 18, 2, "#fff1ad")

    def chest(p):
        p.solid(lambda d: d.rounded_rectangle((2, 5, 21, 21), 3, fill=255), "#4fb8c9", "#b8f2f2", "#25707f")
        p.box(2, 11, 20, 2, INK); p.plate(9, 9, 6, 6, AMBER, LIGHT)
        p.disk(6, 8, 1, "#ffffff"); p.disk(18, 8, 1, "#ffffff")

    def can(p):
        p.plate(7, 5, 11, 17, "#e0353f", "#ff9a9a"); p.box(7, 11, 11, 4, "#ffffff"); p.box(8, 3, 9, 3, RIM); p.box(16, 6, 2, 15, "#8f1f34")
        p.box(12, 1, 2, 2, "#ffe0c0"); p.box(15, 0, 1, 2, "#ffe0c0"); p.box(9, 12, 7, 1, "#e0353f")

    def heart(p):
        def shape(d):
            d.ellipse((3, 4, 12, 13), fill=255); d.ellipse((11, 4, 20, 13), fill=255); d.polygon([(3, 10), (20, 10), (12, 20), (11, 20)], fill=255)
        p.solid(shape, "#ff4f6d", "#ffc0cc", "#a8204a"); p.box(6, 7, 2, 2, "#ffffff")

    def night(p):
        p.plate(3, 6, 18, 13, "#6f5ad8", "#b8a8ff"); p.box(5, 8, 14, 4, "#fff4dc"); p.disk(8, 15, 2, INK); p.disk(16, 15, 2, INK)

    def bucket(p):
        p.plate(5, 8, 14, 13, "#8d94b8", "#dfe4f5"); p.box(4, 6, 16, 4, INK); p.box(5, 6, 14, 3, "#d8f4ff"); p.pen.arc((5, 0, 18, 13), 180, 360, fill=INK, width=2)

    def crown(p):
        p.solid(lambda d: d.polygon([(3, 20), (2, 6), (8, 11), (12, 3), (16, 11), (22, 6), (21, 20)], fill=255), "#ffd23f", "#fffbe0", "#c98a1a")
        for x in (7, 12, 17):
            p.disk(x, 16, 1, "#ff4f6d")

    def chip(p):   # zil: durak lambası
        p.disk(12, 12, 9, INK); p.disk(12, 12, 8, "#4fd07a"); p.disk(10, 10, 4, "#c8ffd8")

    def drill(p):
        p.plate(2, 8, 11, 8, "#ff8f3a", "#ffd8a0"); p.box(5, 16, 4, 6, INK); p.box(6, 16, 2, 5, "#c0562a")
        p.pen.polygon([(13, 5), (23, 12), (13, 19)], fill=INK); p.pen.polygon([(14, 7), (21, 12), (14, 17)], fill=RIM); p.line(15, 8, 17, 16, "#ffffff"); p.line(18, 10, 19, 14, "#ffffff")

    def bubble(p):
        p.disk(12, 11, 10, INK); p.disk(12, 11, 9, "#ff7fc0"); p.disk(9, 8, 4, "#ffc8e6"); p.box(7, 6, 2, 2, "#ffffff"); p.box(10, 20, 5, 3, INK); p.box(11, 20, 3, 2, "#e0559a")

    def fluor(p):
        p.solid(lambda d: d.polygon([(6, 2), (18, 2), (20, 16), (15, 18), (15, 22), (9, 22), (9, 18), (4, 16)], fill=255), "#7ae0d0", "#e0fff8", "#2f8f94"); p.box(7, 7, 10, 5, "#ffffff"); p.box(9, 9, 6, 1, "#2f8f94"); p.box(9, 19, 6, 3, "#ff6f7f")

    def needle(p):
        p.line(3, 21, 17, 7, INK, 5); p.line(3, 21, 17, 7, RIM, 3); p.line(4, 19, 17, 6, "#ffffff", 1); p.pen.arc((12, 1, 22, 11), 160, 60, fill=INK, width=4); p.pen.arc((13, 2, 21, 10), 160, 60, fill="#fff4dc", width=2)

    def pliers(p):
        for s in (-1, 1):
            p.line(12+s*6, 22, 12-s*2, 10, INK, 6); p.line(12+s*6, 22, 12-s*2, 10, "#e0403f", 3)
            p.pen.arc((4, 0, 20, 14), 200 if s < 0 else 290, 250 if s < 0 else 340, fill=INK, width=6); p.pen.arc((5, 1, 19, 13), 200 if s < 0 else 290, 250 if s < 0 else 340, fill=RIM, width=3)
        p.disk(12, 11, 3, INK); p.disk(12, 11, 1, AMBER)

    # Buradan sonrası yalnız tezgâh ve katalog simgesi.
    def mirror(p):
        p.line(3, 21, 11, 13, INK, 5); p.line(3, 21, 11, 13, RIM, 3); p.disk(15, 8, 8, INK); p.disk(15, 8, 7, STEEL); p.disk(15, 8, 5, "#9fe0ff"); p.disk(13, 6, 2, "#ffffff")

    def tongue(p):
        def shape(d):
            d.rounded_rectangle((6, -6, 18, 18), 6, fill=255); d.ellipse((4, 9, 20, 23), fill=255)
        p.solid(shape, "#ff6f8c", "#ffc0cc", "#b83a5e"); p.line(12, 2, 12, 16, "#b83a5e"); p.box(8, 14, 2, 2, "#ffffff")

    def pick(p):
        p.line(4, 21, 16, 8, INK, 5); p.line(4, 21, 16, 8, "#dd9b57", 2)
        p.pen.line([(6, 3), (15, 4), (20, 9), (21, 18)], fill=INK, width=6); p.pen.line([(7, 3), (15, 5), (19, 10), (21, 17)], fill="#e8edff", width=3)

    def reel(p):
        p.plate(3, 5, 14, 16, "#4fc0d8", "#c0f4ff"); p.disk(10, 13, 5, INK); p.disk(10, 13, 4, "#e9fff4"); p.disk(10, 13, 1, "#4fc0d8")
        p.pen.line([(16, 8), (21, 6), (20, 13), (22, 20)], fill=INK, width=4); p.pen.line([(16, 8), (21, 6), (20, 13), (22, 20)], fill="#ffffff", width=2)

    def grub(p):
        for n, (x, y) in enumerate(((4, 17), (7, 13), (11, 11), (15, 12))):
            p.disk(x, y, 4, INK); p.disk(x, y, 3, "#d8c48a" if n % 2 else "#c0a66a")
        p.disk(18, 14, 5, INK); p.disk(18, 14, 4, "#ecd99c"); p.box(17, 12, 2, 2, INK); p.box(20, 12, 2, 2, INK); p.box(17, 17, 5, 2, "#ffffff")

    def balloon(p):
        p.line(12, 17, 14, 23, "#e9fff4"); p.disk(12, 9, 9, INK); p.disk(12, 9, 8, "#a8322f"); p.disk(9, 6, 3, "#ff9a7a"); p.box(8, 4, 2, 2, "#ffffff")
        for x, y in ((14, 12), (17, 8), (11, 14)):
            p.disk(x, y, 1, "#ffd8b0")
    sheet("esya", (24, 24), [rock, cola, nerve, fill, steel, spike, trap, chest, can, heart, night, bucket, crown, chip, drill, bubble, fluor, needle, pliers, mirror, tongue, pick, reel, grub, balloon])


# ---------------------------------------------------------------- matkap ve yaratıklar

def drill():
    """Dişçi matkabı, sağa bakar. Dört karede ucu döner."""
    def pose(f):
        def draw(p):
            p.solid(lambda d: d.rounded_rectangle((8, 13, 38, 33), 6, fill=255), "#38b8b4", "#b4fff0", "#1a6a78", 3)
            p.solid(lambda d: d.rounded_rectangle((3, 17, 13, 29), 3, fill=255), "#565c7e", "#aab0d0", "#343152")
            for y in (20, 23, 26):
                p.box(5, y, 6, 1, INK)
            p.box(15, 28, 18, 3, "#ff6f7f"); p.box(15, 28, 18, 1, "#ffc0c4")
            p.disk(24, 21, 5, INK); p.disk(24, 21, 4, "#fff1ad"); p.box(23, 18, 2, 6, "#e0353f"); p.box(21, 20, 6, 2, "#e0353f")
            p.solid(lambda d: d.rectangle((36, 8, 41, 38), fill=255), "#8d94b8", "#eef0ff", "#4b5274")
            cone = [(41, 6), (41, 40), (63, 23)]
            p.solid(lambda d: d.polygon(cone, fill=255), "#d8dcf0", "#ffffff", "#7d84a8", 2)
            mask = Image.new("L", p.im.size); ImageDraw.Draw(mask).polygon([(42, 9), (42, 37), (60, 23)], fill=255)
            swirl = Image.new("RGBA", p.im.size); s = ImageDraw.Draw(swirl)
            for k in range(-1, 5):
                x = 41+k*7+f*7/4
                s.line((x, 4, x+7, 42), fill="#6a7096", width=2); s.line((x+2, 4, x+9, 42), fill="#ffffff", width=1)
            p.im.paste(swirl, (0, 0), ImageChops.multiply(mask, swirl.getchannel("A"))); p.pen = ImageDraw.Draw(p.im)
        return draw
    sheet("matkap", (66, 46), [pose(f) for f in range(4)])


def eye(p, x, y, r=4, look=1, tint="#ffffff"):
    p.disk(x, y, r+1, INK); p.disk(x, y, r, tint); p.disk(x+look, y+1, max(1, r//2), INK)


def creatures():
    """0-3 mikrop (yüzer), 4-7 antikor (kızgın beyaz küre), 8-9 sinir topu, 10 tenya başı, 11 tenya boğumu, 12 tenya kuyruğu, 13-14 uçan makas."""
    def germ(f):
        def draw(p):
            for k in range(8):
                a = k*pi/4+f*.2; r = 15+(k+f) % 2*2
                p.line(20, 20, 20+cos(a)*r, 20+sin(a)*r, INK, 5); p.line(20, 20, 20+cos(a)*(r-1), 20+sin(a)*(r-1), "#6fcf4a", 3); p.disk(20+cos(a)*r, 20+sin(a)*r, 2, "#c8ff8a")
            p.solid(lambda d: d.ellipse((9, 9, 31, 31), fill=255), "#7fdc52", "#e0ffb0", "#3a8a3a", 3)
            eye(p, 16, 18, 4); eye(p, 25, 18, 3)
            p.pen.arc((14, 20, 27, 29), 20, 160, fill=INK, width=2); p.box(18, 26, 3, 3, "#ffffff")
        return draw

    def guard(f):
        def draw(p):
            for k in range(6):
                a = k*pi/3+f*pi/12
                x, y = 20+cos(a)*15, 20+sin(a)*15
                p.line(20, 20, x, y, INK, 5); p.line(20, 20, x, y, "#cfe6ff", 3)
                for s in (-.5, .5):
                    p.line(x, y, x+cos(a+s)*5, y+sin(a+s)*5, INK, 3); p.line(x, y, x+cos(a+s)*4, y+sin(a+s)*4, "#ffffff", 1)
            p.solid(lambda d: d.ellipse((9, 9, 31, 31), fill=255), "#e8f2ff", "#ffffff", "#8fa8d8", 3)
            p.disk(16, 19, 3, "#e0353f"); p.disk(25, 19, 3, "#e0353f"); p.disk(17, 20, 1, INK); p.disk(24, 20, 1, INK)
            p.line(12, 13, 19, 16, INK, 2); p.line(29, 13, 22, 16, INK, 2); p.box(16, 25, 9, 2, INK)
        return draw

    def nerve(f):
        def draw(p):
            r = Random(4+f)
            for k in range(7):
                a = k*pi*2/7; x, y = 20, 20
                for n in range(4):
                    u, v = 20+cos(a+r.uniform(-.35, .35))*(n+1)*4.6, 20+sin(a+r.uniform(-.35, .35))*(n+1)*4.6
                    p.line(x, y, u, v, INK, 5); p.line(x, y, u, v, "#ffe97a", 2); x, y = u, v
            p.solid(lambda d: d.ellipse((11, 11, 29, 29), fill=255), "#ffc83a", "#fffbe0", "#c0701a", 3)
            eye(p, 17, 19, 3); eye(p, 24, 19, 3); p.box(17, 24, 7, 3, INK); p.box(18, 24, 2, 1, "#ffffff"); p.box(21, 24, 2, 1, "#ffffff")
        return draw

    def head(p):
        p.solid(lambda d: d.ellipse((4, 6, 36, 34), fill=255), "#ffb0c8", "#fff0f4", "#c05a86", 4)
        eye(p, 20, 14, 5, 2); eye(p, 30, 15, 4, 2)
        p.pen.chord((17, 18, 38, 34), 0, 180, fill=INK); p.box(20, 26, 3, 3, "#ffffff"); p.box(25, 26, 3, 4, "#ffffff"); p.box(30, 26, 3, 3, "#ffffff")

    def ring(p):
        p.solid(lambda d: d.ellipse((7, 7, 33, 33), fill=255), "#ff9abc", "#ffe0ea", "#b84a78", 4); p.pen.arc((12, 9, 28, 31), 90, 270, fill="#d86a94", width=2)

    def tail(p):
        p.solid(lambda d: d.polygon([(34, 12), (34, 28), (6, 20)], fill=255), "#ff9abc", "#ffe0ea", "#b84a78", 3)

    def scissors(open_by):
        def draw(p):
            for s in (-1, 1):
                a = s*open_by
                tip = (20+cos(a)*17, 20+sin(a)*17); grip = (20-cos(a)*9, 20-sin(a)*9)
                p.line(*grip, *tip, INK, 6); p.line(*grip, *tip, "#e8edff", 3)
                c = (20-cos(a)*13, 20-sin(a)*13)
                p.pen.ellipse((c[0]-6, c[1]-6, c[0]+6, c[1]+6), outline=INK, width=5); p.pen.ellipse((c[0]-5, c[1]-5, c[0]+5, c[1]+5), outline="#ff4f6d", width=3)
            p.disk(20, 20, 2, INK); p.disk(20, 20, 1, AMBER)
        return draw
    sheet("yaratik", (40, 40), [germ(f) for f in range(4)]+[guard(f) for f in range(4)]+[nerve(0), nerve(1), head, ring, tail, scissors(.55), scissors(.12)])


def heart():
    """Taş kalp: 0 üç kabuklu, 1 iki, 2 bir, 3 çıplak ve atan altın kalp. 136x120"""
    def shape(d, cx, cy, s):
        d.ellipse((cx-s, cy-s*.86, cx+s*.08, cy+s*.2), fill=255); d.ellipse((cx-s*.08, cy-s*.86, cx+s, cy+s*.2), fill=255)
        d.polygon([(cx-s*.95, cy-s*.12), (cx+s*.95, cy-s*.12), (cx+s*.1, cy+s*.92), (cx-s*.1, cy+s*.92)], fill=255)

    def pose(f):
        def draw(p):
            r = Random(3)
            tone = (("#6f6a86", "#b8b4d0", "#3a3552"), ("#8a5a6e", "#d8a4b4", "#4a2440"), ("#c0465a", "#ff9aa0", "#6a1a3a"), ("#ffb92e", "#fff4b8", "#c0641a"))[f]
            size = (62, 56, 50, 44)[f]
            p.solid(lambda d: shape(d, 68, 62, size), *tone, 6)
            if f < 3:
                for k in range(9-f*2):
                    x, y = 68+r.randrange(-size+16, size-16), 50+r.randrange(-24, 34)
                    for n in range(3):
                        u, v = x+r.randrange(-9, 10), y+r.randrange(3, 10)
                        p.line(x, y, u, v, tone[2], 2); x, y = u, v
            for x in (50, 86):
                if f == 0:
                    p.pen.arc((x-9, 46, x+9, 60), 0, 180, fill=INK, width=3)
                else:
                    p.disk(x, 52, 9, INK); p.disk(x, 52, 8, "#ffffff"); p.disk(x+(2 if x < 68 else -2), 54, 4, "#e0353f" if f == 2 else INK); p.disk(x-2, 50, 1, "#ffffff")
            if f in (1, 2):
                p.line(38, 38, 58, 44, INK, 4); p.line(98, 38, 78, 44, INK, 4)
            if f == 3:
                p.pen.chord((56, 60, 80, 80), 0, 180, fill=INK); p.disk(68, 77, 4, "#ff6f8c")
            else:
                p.line(58, 72, 78, 72, INK, 3)
        return draw
    sheet("kalp", (136, 120), [pose(f) for f in range(4)])


# ---------------------------------------------------------------- yutulmuş dev eşyalar (sıra: SWALLOW)

def swallowed():
    def toast(p):
        p.solid(lambda d: d.rounded_rectangle((24, 34, 72, 68), 8, fill=255), "#e0503c", "#ffb8a0", "#8f2434", 4)
        for x in (33, 52):
            p.solid(lambda d: d.rounded_rectangle((x, 20, x+12, 40), 4, fill=255), "#d89a4a", "#ffe0a0", "#9a5a28")
        p.box(28, 38, 40, 3, INK); p.disk(64, 56, 4, INK); p.disk(64, 56, 3, LIGHT); eye(p, 38, 52, 5); eye(p, 51, 52, 5); p.box(40, 60, 10, 2, INK); p.box(28, 68, 7, 4, INK); p.box(60, 68, 7, 4, INK)

    def tv(p):
        p.line(40, 22, 30, 6, INK, 4); p.line(40, 22, 30, 6, RIM, 2); p.line(52, 22, 64, 8, INK, 4); p.line(52, 22, 64, 8, RIM, 2)
        p.solid(lambda d: d.rounded_rectangle((16, 20, 80, 74), 7, fill=255), "#a8663a", "#f0b878", "#6a3a24", 4)
        p.plate(23, 28, 38, 36, "#2ad0c0", "#c0fff0")
        for k, c in enumerate(("#ffffff", "#ffe34a", "#4fe0e0", "#6fe04a", "#ff6fd0", "#ff4a4a", "#4a5aff")):
            p.box(24+k*5, 29, 5, 24, c)
        p.box(23, 54, 38, 10, "#1a1a3a"); p.box(28, 57, 22, 3, "#ffffff"); p.disk(70, 34, 4, INK); p.disk(70, 34, 3, LIGHT); p.disk(70, 46, 4, INK); p.disk(70, 46, 3, LIGHT)
        for y in (54, 58, 62):
            p.box(66, y, 9, 2, INK)
        p.box(24, 74, 8, 6, INK); p.box(64, 74, 8, 6, INK)

    def toilet(p):
        p.solid(lambda d: d.rounded_rectangle((26, 12, 66, 44), 4, fill=255), "#e8f0ff", "#ffffff", "#9aaad0", 4); p.box(54, 18, 8, 3, "#8d94b8")
        p.solid(lambda d: d.polygon([(26, 52), (74, 52), (64, 74), (56, 86), (32, 86), (34, 74)], fill=255), "#e8f0ff", "#ffffff", "#9aaad0", 4)
        p.solid(lambda d: d.ellipse((22, 42, 78, 60), fill=255), "#ffffff", "#ffffff", "#a8b6d8", 2); p.pen.ellipse((30, 46, 70, 57), fill=INK); p.pen.ellipse((32, 49, 68, 57), fill="#5ac0f0"); p.pen.ellipse((40, 51, 52, 54), fill="#c0f0ff")

    def fridge(p):
        p.solid(lambda d: d.rounded_rectangle((26, 4, 70, 90), 6, fill=255), "#7fd0d8", "#e0ffff", "#3a7f94", 5); p.box(26, 34, 44, 3, INK); p.box(32, 14, 3, 14, INK); p.box(33, 14, 1, 13, "#ffffff"); p.box(32, 44, 3, 22, INK); p.box(33, 44, 1, 21, "#ffffff")
        p.box(48, 44, 12, 12, "#fff1ad"); p.box(48, 44, 12, 2, "#ff6f7f"); p.line(50, 50, 57, 50, INK); p.line(50, 53, 55, 53, INK); p.disk(56, 18, 4, "#ff5a4f"); p.disk(62, 24, 3, "#ffd23f"); p.disk(50, 25, 3, "#6fe04a"); p.box(28, 90, 8, 4, INK); p.box(60, 90, 8, 4, INK)

    def piano(p):
        p.solid(lambda d: d.polygon([(8, 34), (28, 10), (88, 10), (88, 34)], fill=255), "#3a3352", "#8a7fc0", "#1f1a34", 4)
        p.solid(lambda d: d.rounded_rectangle((6, 32, 90, 62), 4, fill=255), "#4a4168", "#9a8fd0", "#241e3c", 4)
        p.box(12, 44, 72, 13, INK)
        for k in range(12):
            p.box(13+k*6, 45, 5, 11, "#fffdf0")
        for k in range(11):
            if k % 7 not in (2, 6):
                p.box(17+k*6, 45, 3, 7, INK)
        for x in (14, 76):
            p.solid(lambda d: d.rectangle((x, 62, x+7, 84), fill=255), "#4a4168", "#9a8fd0", "#241e3c")
        p.box(40, 18, 18, 12, "#fff1ad"); p.line(43, 22, 54, 22, INK); p.line(43, 26, 52, 26, INK)

    def booth(p):
        p.solid(lambda d: d.rounded_rectangle((26, 8, 70, 92), 4, fill=255), "#e0353f", "#ff9a8a", "#8a1a34", 5); p.box(30, 13, 36, 9, "#fff4dc"); p.box(34, 16, 28, 3, INK)
        for y in (27, 43, 59):
            for x in (32, 50):
                p.box(x, y, 14, 13, INK); p.box(x+1, y+1, 12, 11, "#8fd8f0"); p.line(x+3, y+9, x+9, y+3, "#ffffff", 2)
        p.box(30, 76, 36, 12, "#a8203a"); p.disk(48, 5, 4, INK); p.disk(48, 5, 3, AMBER)

    def taxi(p):
        p.solid(lambda d: d.polygon([(26, 44), (36, 26), (66, 26), (78, 44)], fill=255), "#ffc62e", "#fff3b0", "#c07a1a", 3)
        p.solid(lambda d: d.rounded_rectangle((6, 42, 92, 64), 7, fill=255), "#ffc62e", "#fff3b0", "#c07a1a", 4)
        p.pen.polygon([(32, 43), (39, 30), (50, 30), (50, 43)], fill="#8fe0ff"); p.pen.polygon([(54, 43), (54, 30), (64, 30), (72, 43)], fill="#8fe0ff"); p.line(36, 41, 43, 31, "#ffffff", 2)
        p.plate(42, 18, 18, 8, "#fff4dc", "#ffffff"); p.box(45, 21, 12, 2, INK)
        for k in range(14):
            p.box(10+k*6, 52+(k % 2)*3, 3, 3, INK)
        for x in (26, 74):
            p.disk(x, 65, 10, INK); p.disk(x, 65, 5, RIM); p.disk(x, 65, 2, INK)
        p.disk(90, 49, 3, "#fffbe0"); p.box(6, 47, 4, 5, "#e0353f")

    def dentist(p):
        p.solid(lambda d: d.rounded_rectangle((18, 58, 78, 74), 6, fill=255), "#3aa8a4", "#a8fff0", "#1a5a68", 4); p.solid(lambda d: d.polygon([(16, 14), (34, 12), (40, 60), (22, 62)], fill=255), "#3aa8a4", "#a8fff0", "#1a5a68", 4); p.box(40, 74, 14, 14, INK); p.box(28, 86, 38, 6, INK)
        p.solid(lambda d: d.rounded_rectangle((36, 36, 60, 62), 6, fill=255), "#f4f8ff", "#ffffff", "#a8b4d0", 3)
        p.solid(lambda d: d.ellipse((34, 10, 62, 38), fill=255), "#f4ead0", "#ffffff", "#b8a878", 3)
        for x in (42, 54):
            p.disk(x, 23, 4, INK)
        p.pen.polygon([(47, 31), (49, 27), (51, 31)], fill=INK); p.box(40, 34, 16, 3, INK)
        for k in range(4):
            p.box(41+k*4, 34, 3, 2, "#ffffff")
        p.disk(48, 10, 6, INK); p.disk(48, 10, 5, "#d8f4ff"); p.line(58, 48, 80, 34, INK, 6); p.line(58, 48, 80, 34, "#f4ead0", 3); p.line(80, 34, 88, 26, RIM, 3)

    def ufo(p):
        p.solid(lambda d: d.ellipse((26, 14, 70, 58), fill=255), "#9ff0d8", "#ffffff", "#4a9a94", 4); p.solid(lambda d: d.ellipse((40, 24, 56, 46), fill=255), "#6fe04a", "#d8ffb0", "#2f8a3a"); p.disk(44, 34, 3, INK); p.disk(52, 34, 3, INK)
        p.solid(lambda d: d.ellipse((4, 38, 92, 68), fill=255), "#a8aed0", "#ffffff", "#5a5f88", 5)
        for k, c in enumerate(("#ff5a4f", "#ffd23f", "#6fe04a", "#4fe0ff", "#ff7fd0")):
            p.disk(18+k*15, 53+(2-abs(k-2))*3, 4, INK); p.disk(18+k*15, 53+(2-abs(k-2))*3, 3, c)

    def dino(p):
        bone = ("#f2e6c4", "#fffdf0", "#b09a68", 3)
        p.solid(lambda d: d.polygon([(6, 10), (40, 6), (50, 16), (50, 30), (28, 34), (8, 26)], fill=255), *bone); p.disk(36, 16, 5, INK); p.box(9, 26, 26, 3, INK)
        for k in range(6):
            p.box(10+k*4, 25, 3, 4, "#fffdf0")
        p.solid(lambda d: d.polygon([(12, 32), (34, 34), (30, 42), (14, 40)], fill=255), *bone)
        for k in range(8):
            t = k/7; p.solid(lambda d: d.ellipse((46+t*34, 26+t*36, 57+t*34, 37+t*36), fill=255), *bone)
        for k in range(4):
            p.pen.arc((36+k*8, 34+k*7, 66+k*7, 74+k*4), 60, 200, fill=INK, width=6); p.pen.arc((37+k*8, 35+k*7, 65+k*7, 73+k*4), 62, 198, fill="#f2e6c4", width=3)
        for x in (48, 74):
            p.line(x, 66, x-6, 88, INK, 9); p.line(x, 66, x-6, 88, "#f2e6c4", 5); p.box(x-16, 86, 14, 5, INK); p.box(x-15, 87, 12, 2, "#f2e6c4")

    def clock(p):
        p.solid(lambda d: d.polygon([(30, 22), (48, 4), (66, 22)], fill=255), "#8a4a2e", "#e09a5a", "#4a2418", 3)
        p.solid(lambda d: d.rounded_rectangle((28, 20, 68, 92), 3, fill=255), "#a85a34", "#f0a868", "#5a2c1c", 4); p.disk(48, 38, 15, INK); p.disk(48, 38, 13, "#fff4dc")
        for k in range(12):
            p.disk(48+cos(k*pi/6)*10, 38+sin(k*pi/6)*10, 0, INK)
        p.line(48, 38, 48, 30, INK, 2); p.line(48, 38, 54, 42, INK, 2); p.box(36, 58, 24, 28, INK); p.box(38, 60, 20, 24, "#4a2418"); p.line(48, 58, 52, 74, "#ffd23f", 2); p.disk(52, 76, 5, "#ffd23f"); p.disk(51, 75, 2, "#fffbe0")

    def ship(p):
        p.line(48, 8, 48, 62, INK, 5); p.line(48, 8, 48, 62, "#a8693c", 2)
        p.solid(lambda d: d.polygon([(45, 14), (45, 50), (14, 50), (22, 28)], fill=255), "#fff0d0", "#ffffff", "#c8a878", 3); p.solid(lambda d: d.polygon([(52, 18), (52, 50), (82, 50), (72, 32)], fill=255), "#fff0d0", "#ffffff", "#c8a878", 3)
        p.disk(66, 40, 5, INK); p.box(64, 38, 2, 2, "#ffffff"); p.box(67, 38, 2, 2, "#ffffff")
        p.pen.polygon([(48, 6), (64, 10), (48, 14)], fill="#e0353f")
        p.solid(lambda d: d.polygon([(4, 56), (92, 56), (80, 84), (20, 84)], fill=255), "#9a5a34", "#e8a868", "#55301e", 4); p.box(10, 62, 76, 3, "#ffd23f")
        for x in (26, 42, 58, 74):
            p.disk(x, 72, 4, INK); p.disk(x, 72, 2, "#ffe9a0")

    def house(p):
        p.solid(lambda d: d.rectangle((16, 42, 80, 88), fill=255), "#ffe0a8", "#fff8e0", "#c8965a", 4); p.solid(lambda d: d.polygon([(6, 46), (48, 8), (90, 46)], fill=255), "#e0503c", "#ffb098", "#8a2434", 4); p.solid(lambda d: d.rectangle((66, 10, 76, 28), fill=255), "#a85a4a", "#e8a090", "#5a2c2c")
        p.plate(40, 62, 16, 26, "#7a4a9a", "#c8a0f0"); p.disk(52, 76, 1, AMBER)
        for x in (22, 62):
            p.plate(x, 54, 13, 13, "#8fe0ff", "#ffffff"); p.box(x+6, 54, 1, 13, INK); p.box(x, 60, 13, 1, INK)
        p.disk(48, 32, 6, INK); p.disk(48, 32, 5, "#8fe0ff")

    def moon(p):
        p.solid(lambda d: d.ellipse((6, 6, 90, 90), fill=255), "#f6e27a", "#fffce0", "#b8903a", 7)
        for x, y, r in ((30, 28, 8), (64, 22, 5), (72, 58, 9), (26, 66, 6), (50, 78, 4)):
            p.disk(x, y, r, "#cfae4e"); p.pen.arc((x-r, y-r, x+r, y+r), 20, 200, fill="#fffce0", width=2)
        eye(p, 40, 46, 7, 2); eye(p, 62, 44, 7, -2); p.pen.arc((40, 52, 62, 68), 20, 160, fill=INK, width=3)
    sheet("yutulan", (96, 96), [toast, tv, toilet, fridge, piano, booth, taxi, dentist, ufo, dino, clock, ship, house, moon])


def preview():
    """Bakmak için: bütün sayfalar tek resimde."""
    ims = []
    for n, per in (("dis", 12), ("esya", 25), ("matkap", 4), ("yaratik", 15), ("yutulan", 7), ("kalp", 4)):
        im = Image.open(OUT / ("maden_%s.png" % n)).convert("RGBA")
        if n == "yutulan":
            half = im.width//2
            both = Image.new("RGBA", (half, im.height*2)); both.paste(im.crop((0, 0, half, im.height))); both.paste(im.crop((half, 0, im.width, im.height)), (0, im.height)); im = both
        ims.append(im)
    page = Image.new("RGBA", (max(i.width for i in ims), sum(i.height+4 for i in ims)), "#8a4a6c")
    y = 0
    for im in ims:
        page.alpha_composite(im, (0, y)); y += im.height+4
    return page.resize((page.width*2, page.height*2), Image.NEAREST)


if __name__ == "__main__":
    import sys
    for job in (skyline, station, teeth, items, drill, creatures, heart, swallowed):
        job()
    if len(sys.argv) > 1:
        preview().save(Path(sys.argv[1]) / "sayfalar.png")
