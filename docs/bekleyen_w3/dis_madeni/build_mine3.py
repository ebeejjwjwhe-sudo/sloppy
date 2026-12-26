"""Diş Madeni'nin bütün resimleri: ağzın içi, et katmanları, dişler, eşyalar, asansör, peri, hastalar, yirmilik.
python -X utf8 tools/build_mine3.py
Sıralar scripts/w3/kat/w3_maden_zemin.gd ve w3_maden_cizim.gd içindeki sabitlerle aynıdır.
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


# ---------------------------------------------------------------- yüzey: ağzın içinden dışarı bakış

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


# ---------------------------------------------------------------- et katmanları

STRATA = [
    ("#8a2f56", "#b8456e", "#dc6284", "#f07f98", "#ffb3bf"),   # diş eti
    ("#6b4a24", "#94692c", "#bb8c3b", "#d8ad55", "#f6db92"),   # tartar kabuğu
    ("#2a1a2e", "#432a40", "#5e3b4c", "#785058", "#a87c68"),   # çürük
    ("#1b2455", "#29397c", "#3a52a0", "#4e6cba", "#8fb4ee"),   # sinir ağı
    ("#8d8478", "#b5aa96", "#d6cbb2", "#ece3cb", "#fffbe8"),   # çene kemiği
]


def terrain():
    r = Random(542)
    page = Image.new("RGBA", (24*12, 24*5))
    for band, palette in enumerate(STRATA):
        for variant in range(12):
            back = variant >= 8
            dark, shade, mid, lit, rim = ["#%02x%02x%02x" % blend(c, ("#3a1030", "#24160f", "#0b0712", "#070b26", "#2a2536")[band], .72) if back else c for c in palette]
            p = Pixels(24, 24)
            p.box(0, 0, 24, 24, mid)
            for _ in range(9 if band != 4 else 5):
                x, y, a = r.randrange(24), r.randrange(24), r.randint(2, 6)
                p.pen.ellipse((x-a, y-a*.6, x+a, y+a*.6), fill=r.choice([shade, mid, lit]))
            if band == 0:      # nemli et: kabarcık ve damar
                for _ in range(5):
                    x, y = r.randint(3, 20), r.randint(3, 20)
                    p.disk(x, y, 1, lit); p.box(x-1, y-1, 1, 1, rim)
                if variant % 3 == 1:
                    y = r.randint(6, 18)
                    for x in range(24):
                        p.box(x, y+round(2*sin(x*.5+variant)), 1, 2, shade)
            elif band == 1:    # kabuk kabuk
                for y in range(1, 24, 5):
                    for x in range(-3, 24, 8):
                        o = (y//5 % 2)*4
                        p.pen.arc((x+o, y-3, x+o+8, y+4), 10, 170, fill=dark); p.box(x+o+2, y-1, 3, 1, rim)
            elif band == 2:    # oyuk oyuk
                for _ in range(4):
                    x, y, a = r.randint(3, 20), r.randint(3, 20), r.randint(1, 3)
                    p.disk(x, y, a+1, lit); p.disk(x, y+1, a, dark)
            elif band == 3:    # lif ve ince sinir
                for k in range(3):
                    y = 4+k*8
                    for x in range(24):
                        p.box(x, y+round(2*sin(x*.4+k*2+variant)), 1, 1, dark if k % 2 else shade)
                if variant in (2, 6):
                    p.line(3, 0, 11, 12, rim); p.line(11, 12, 20, 23, rim); p.line(11, 12, 23, 9, lit); p.disk(11, 12, 2, rim)
            else:              # süngerimsi kemik
                for _ in range(6):
                    x, y, a = r.randint(2, 21), r.randint(2, 21), r.randint(1, 2)
                    p.pen.ellipse((x-a, y-a*.7, x+a, y+a*.7), fill=shade); p.box(x-a+1, y+a, a, 1, rim)
            p.box(0, 0, 24, 1, lit); p.box(0, 0, 1, 24, lit); p.box(0, 23, 24, 1, shade); p.box(23, 0, 1, 24, shade)
            page.paste(p.im, (variant*24, band*24))
    page.save(OUT / "maden_katman.png")


# ---------------------------------------------------------------- dişler (36x36)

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


# ---------------------------------------------------------------- 24x24 eşya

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


# ---------------------------------------------------------------- kişiler

def lift():
    p = Pixels(30, 36)
    p.box(13, 0, 4, 6, INK); p.box(14, 0, 2, 6, RIM)
    p.plate(3, 5, 24, 5, "#ff6f7f", "#ffc0c4"); p.box(4, 10, 22, 21, "#15112a80")
    for x in (3, 24):
        p.plate(x, 9, 3, 22, "#c98a4a", "#f2c37a")
    p.plate(2, 30, 26, 5, STEEL, RIM)
    for x in range(5, 25, 5):
        p.box(x, 32, 2, 1, INK)
    p.save("asansor")


def fairy():
    """Diş Perisi: bıyıklı, kerpetenli, vergi levhası asılı. 0-3 uçar, 4-5 kızgın."""
    def pose(f):
        def draw(p):
            angry, flap = f > 3, (0, 3, 6, 3, 1, 6)[f]
            for s in (-1, 1):
                p.solid(lambda d: d.polygon([(22, 20), (22+s*18, 6+flap*2), (22+s*19, 18+flap), (22+s*9, 26)], fill=255), "#c8f0ff" if not angry else "#ffb0a0", "#ffffff", "#7fb8dc" if not angry else "#c04a5a", 1)
            p.solid(lambda d: d.ellipse((12, 17, 32, 38), fill=255), "#ff9ad0" if not angry else "#e0353f", "#ffd8ee" if not angry else "#ff9a8a", "#b8488a" if not angry else "#7a1534")
            p.solid(lambda d: d.ellipse((13, 5, 31, 22), fill=255), "#f2c49a" if not angry else "#ff8a6a", "#ffe6cc", "#b87a50")
            p.box(13, 5, 18, 3, INK); p.box(14, 3, 16, 3, "#ffd23f"); p.box(15, 1, 2, 3, "#ffd23f"); p.box(21, 0, 2, 4, "#ffd23f"); p.box(27, 1, 2, 3, "#ffd23f")
            for x in (17, 24):
                p.box(x, 11, 4, 4, "#ffffff"); p.box(x+1, 12, 2, 3, INK)
                if angry:
                    p.line(x-1, 9 if x == 17 else 11, x+4, 11 if x == 17 else 9, INK, 2)
            p.box(15, 16, 14, 3, INK); p.box(14, 17, 3, 3, INK); p.box(27, 17, 3, 3, INK)
            if angry:
                p.box(18, 19, 8, 3, INK); p.box(19, 19, 2, 1, "#ffffff"); p.box(23, 19, 2, 1, "#ffffff")
            p.line(31, 28, 38, 22-flap//2, INK, 5); p.line(31, 28, 38, 22-flap//2, RIM, 2); p.disk(38, 20-flap//2, 3, INK); p.disk(38, 20-flap//2, 1, RIM)
            for x in (17, 24):
                p.box(x, 37, 4, 4, INK); p.box(x+1, 37, 2, 3, "#7a4526")
        return draw
    sheet("peri", (44, 42), [pose(f) for f in range(6)])


def patients():
    """Koltuktaki hastalar: ağız yeri boştur, dişlerini oyun çizer."""
    def head(skin, extra):
        def draw(p):
            p.solid(lambda d: d.rounded_rectangle((14, 36, 48, 62), 8, fill=255), *skin[1])
            p.solid(lambda d: d.ellipse((8, 4, 54, 48), fill=255), *skin[0])
            extra(p)
            p.pen.ellipse((15, 24, 47, 44), fill=INK); p.pen.ellipse((17, 26, 45, 42), fill="#7a1f3c"); p.pen.ellipse((22, 34, 40, 43), fill="#ff7f98")
        return draw

    def look(p, y=14, a=(20, 35), size=4, tint="#ffffff"):
        for k, x in enumerate(a):
            p.disk(x+2, y+2, size+1, INK); p.disk(x+2, y+2, size, tint); p.disk(x+3-k*2, y+3, 1, INK)

    def boss(p):
        look(p); p.box(16, 6, 32, 3, INK); p.box(18, 2, 28, 6, "#3a3352"); p.box(12, 8, 38, 2, INK)

    def granny(p):
        for x in (12, 22, 32, 42):
            p.disk(x+4, 6, 6, INK); p.disk(x+4, 6, 5, "#d8d4ea")
        look(p, 15, (18, 36), 6, "#d8f4ff"); p.line(26, 17, 35, 17, INK, 2)

    def shark(p):
        p.solid(lambda d: d.polygon([(24, 8), (31, -6), (40, 9)], fill=255), "#6f9ac0", "#b8dcf2", "#3f6a94"); look(p, 13, (14, 41), 3)

    def robot(p):
        p.box(30, 0, 2, 6, INK); p.disk(31, 1, 2, "#ff5a4f"); p.plate(16, 10, 30, 11, "#15112a", STEEL); p.box(20, 13, 6, 4, "#6dff9e"); p.box(36, 13, 6, 4, "#6dff9e")

    def baby(p):
        look(p, 14, (18, 35), 5); p.pen.arc((26, 0, 38, 10), 90, 330, fill=INK, width=2); p.disk(14, 25, 2, "#ff93a8"); p.disk(48, 25, 2, "#ff93a8")
    coat = ("#5b7ad8", "#a8c0ff", "#33458a")
    sheet("hasta", (62, 62), [
        head((("#f2b07a", "#ffdcb8", "#b06a3f"), coat), boss),
        head((("#e8a8b8", "#ffd8e0", "#a85a78"), ("#8a5ac0", "#cfa8ff", "#523080")), granny),
        head((("#7fb0d8", "#c8e6fa", "#4a78a4"), ("#e0503c", "#ff9a8a", "#8a2434")), shark),
        head((("#a9b0c9", "#eef0ff", "#666c8e"), ("#565c7e", "#8d94b8", "#343152")), robot),
        head((("#ffd29a", "#fff0d0", "#c98a4a"), ("#7ae0a8", "#d0ffe0", "#3a8f62")), baby)])


def wisdom():
    """Yirmilik: 0 uyur, 1 uyanır, 2 bağırır. 96x96, tacı üstte."""
    def pose(f):
        def draw(p):
            def shape(d):
                d.rounded_rectangle((12, 16, 84, 62), 16, fill=255)
                for k in range(4):
                    d.ellipse((12+k*18, 6, 32+k*18, 32), fill=255)
                for x, y in ((16, 92), (40, 88), (62, 94)):
                    d.polygon([(x-2, 54), (x+18, 54), (x+12, y), (x+4, y)], fill=255)
            p.solid(shape, "#efe0b8", "#fffdf0", "#ab8f5c", 5)
            p.disk(70, 22, 6, "#6b4a3c"); p.disk(70, 22, 4, "#2a1a2e")
            for x in (28, 56):
                if f == 0:
                    p.pen.arc((x, 30, x+14, 42), 0, 180, fill=INK, width=3)
                else:
                    p.disk(x+7, 35, 8, INK); p.disk(x+7, 35, 7, "#ffffff"); p.disk(x+7, 37, 3, "#e0353f" if f == 2 else INK)
                    p.line(x-3 if x == 28 else x, 24 if x == 28 else 29, x+14 if x == 28 else x+17, 29 if x == 28 else 24, INK, 4)
            if f == 2:
                p.pen.ellipse((34, 46, 62, 62), fill=INK)
                for k in range(4):
                    p.box(38+k*6, 47, 4, 4, "#ffffff")
            else:
                p.box(38, 50, 20, 3, INK)
        return draw
    sheet("yirmilik", (96, 96), [pose(f) for f in range(3)])


def candy():
    p = Pixels(48, 48)
    p.disk(24, 24, 23, INK); p.disk(24, 24, 21, "#ffffff")
    for k in range(6):
        a = k*pi/3
        p.pen.polygon([(24, 24)] + [(24+21*cos(a+j*.1+k*0), 24+21*sin(a+j*.1)) for j in range(6)], fill=["#ff4f6d", "#4fd07a", "#ffb13b"][k % 3])
    p.disk(24, 24, 5, "#ffffff"); p.disk(16, 14, 4, "#ffffff")
    p.save("gulle")


def stall():
    p = Pixels(192, 60)
    for x in (4, 184):
        p.plate(x, 10, 4, 50, "#e0559a", "#ffc8e6")
    for k in range(16):
        tint = "#ff7fc0" if k % 2 else "#ffffff"
        p.box(k*12, 4, 12, 11, INK); p.box(k*12, 5, 12, 8, tint); p.disk(k*12+6, 13, 5, INK); p.disk(k*12+6, 12, 4, tint)
    for k in range(9):
        x, y = 24+k*18, 21+(k % 3)*2
        p.disk(x, y, 3, INK); p.disk(x, y, 2, ["#fff6e2", "#ffd23f", "#8fdcff"][k % 3])
    p.save("tente")


def pickaxe():
    p = Pixels(28, 28)
    p.line(4, 24, 19, 9, INK, 5); p.line(4, 24, 19, 9, "#a8693c", 3); p.line(4, 23, 18, 9, "#dd9b57", 1)
    for off, tint in ((0, INK), (1, "#93a0c4"), (2, "#e8edff")):
        p.pen.line([(8+off, 3+off), (17, 4+off), (23-off, 10), (24-off, 19-off)], fill=tint, width=5-off*2 if off < 2 else 1)
    p.save("kazma")


def preview():
    """Bakmak için: bütün sayfalar tek resimde, 3 kat büyük."""
    names = ["dis", "esya", "peri", "hasta", "yirmilik", "katman"]
    ims = [Image.open(OUT / ("maden_%s.png" % n)).convert("RGBA") for n in names]
    page = Image.new("RGBA", (max(i.width for i in ims), sum(i.height+4 for i in ims)), "#4a3a5c")
    y = 0
    for im in ims:
        page.alpha_composite(im, (0, y)); y += im.height+4
    return page.resize((page.width*3, page.height*3), Image.NEAREST)


if __name__ == "__main__":
    import sys
    for job in (skyline, station, terrain, teeth, items, lift, fairy, patients, wisdom, candy, stall, pickaxe):
        job()
    if len(sys.argv) > 1:
        folder = Path(sys.argv[1])
        preview().save(folder / "sayfalar.png")
        top = Image.open(OUT / "maden_ufuk.png").convert("RGBA")
        top.alpha_composite(Image.open(OUT / "maden_kule.png"))
        top.resize((W*2, H*2), Image.NEAREST).save(folder / "yuzey.png")
