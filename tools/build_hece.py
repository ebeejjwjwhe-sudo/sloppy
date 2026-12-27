"""HECE HACZİ • python -X utf8 tools/build_hece.py"""
from pathlib import Path
from math import sin
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / "assets/sprites/w3"
K, W, L = "#171329", "#fff9df", "#ffef94"
GOLD = ("#bb4824", "#f69621", "#ffcf35", "#fff693")
BLUE = ("#323485", "#3164cc", "#58beff", "#b9faff")
PINK = ("#942365", "#db356d", "#ff7496", "#ffd2be")
RED = ("#802046", "#cd2846", "#ff5846", "#ffa273")
MINT = ("#164466", "#008795", "#35e2c3", "#b8ffd5")
VIOLET = ("#552799", "#8b55d1", "#c18afa", "#f5d6ff")
COLORS = [GOLD, BLUE, PINK, RED, MINT, VIOLET]


def sheet(name, w, h, count, paint):
    page = Image.new("RGBA", (w * count, h))
    for i in range(count):
        cell = Image.new("RGBA", (w, h))
        paint(ImageDraw.Draw(cell), i)
        page.paste(cell, (w * i, 0))
    page.save(ROOT / ("hece_" + name + ".png"))


def box(d, rect, c, r=3, edge=K, width=2):
    d.rounded_rectangle(rect, r, c, edge, width)


def toy(d, rect, colors, edge=2):
    x, y, u, v = rect
    a, b, c, light = colors
    d.ellipse(rect, a, K, edge)
    d.ellipse((x+edge, y+edge, u-edge, v-edge-2), b)
    d.ellipse((x+edge+1, y+edge, u-edge-1, v-edge-5), c)
    d.ellipse((x+edge+4, y+edge+2, (x+u)//2+1, y+edge+4), light)


def studio(d, _):
    # Koyu yayın stüdyosu, camın ardında pikselli şehir.
    d.rectangle((0, 0, 639, 279), "#17152c")
    for i in range(10):
        x = i*72 - 9
        box(d, (x, 17, x+69, 215), "#342855", 6, "#13132a", 3)
        for n, c in enumerate(["#282248", "#2e2752", "#342959", "#3e2c60", "#473163", "#533669"]):
            d.rectangle((x+5, 27+n*30, x+64, 56+n*30), c)
        d.polygon([(x+5, 28), (x+49, 28), (x+5, 100)], "#352c58")
        d.line((x+5, 114, x+58, 28), "#392e5d", 3)
        for j in range(4):
            p = x+5+j*15
            top = int(153 + 31*sin(i*12+j*2))
            d.rectangle((p, top, p+14, 211), "#2a2450")
            for y in range(top+5, 206, 8):
                for xx in [p+3, p+9]:
                    if (y+xx) % 5 < 2:
                        d.rectangle((xx, y, xx+2, y+3), "#5a4273")
    for y in (0, 205):
        d.rectangle((0, y, 639, y+14), "#221b38")
        d.line((0, y+2, 639, y+2), "#514068", 2)
        for x in range(6, 638, 16):
            d.rectangle((x, y+6, x+10, y+8), "#316181" if x%64<48 else "#4e9eac")
    d.rectangle((0, 220, 639, 279), "#292443")
    for x in range(-600, 1280, 68):
        d.line(((x+320)//2, 220, x, 279), "#43335d", 2)
    for y in (224, 233, 249, 275):
        d.line((0, y, 639, y), "#49365d", 2)
    for x in (23, 142, 263, 384, 505, 624):
        box(d, (x-19, -4, x+19, 17), "#433862", 6)
        box(d, (x-14, 9, x+14, 20), "#567092", 3)
        d.line((x-11, 17, x+11, 17), "#a7ced2", 3)


def host(d, i):
    # Eli papyonlu, kırık antenli spiker. Ağız merkezi (101, 117).
    d.line((42, 55, 26, 23, 37, 23, 29, 10), K, 7)
    d.line((42, 55, 26, 23, 37, 23, 29, 10), "#96b9d5", 3)
    d.line((62, 52, 86, 14), K, 6)
    d.line((62, 52, 86, 14), W, 2)
    toy(d, (20, 2, 36, 18), GOLD)
    toy(d, (79, 5, 95, 21), RED if i%2 else GOLD)
    box(d, (12, 140, 97, 212), "#443678", 18, K, 4)
    d.polygon([(29, 153), (79, 153), (58, 203)], W)
    for x in [10, 79]:
        box(d, (x, 168, x+21, 208), "#684f9e", 7, K, 3)
    for x in [34, 58]:
        box(d, (x, 160, x+22, 180), RED[2], 5, K, 3)
    toy(d, (46, 161, 66, 179), RED)
    box(d, (3, 41, 116, 161), "#3e365d", 16, K, 4)
    box(d, (17, 42, 121, 157), "#746290", 15, K, 3)
    box(d, (20, 45, 118, 150), "#aba4cd", 11, None)
    box(d, (25, 51, 116, 141), MINT[0], 10, K, 4)
    box(d, (31, 57, 112, 134), "#102e4d", 9, None)
    for y in range(60, 134, 4):
        d.line((34, y, 110, y), "#1b4156")
    for y in range(65, 121, 8):
        box(d, (8, y, 14, y+4), K, 1, None)
    for j in range(4):
        d.rectangle((35+j*8, 144, 40+j*8, 147), COLORS[j][2])
    for x, off in [(61, 1), (93, -3)]:
        y = 81 + off
        if i == 3:
            d.line((x-9, y-4, x+8, y, x-9, y+4), MINT[3], 4)
        else:
            d.ellipse((x-12, y-13, x+11, y+13), MINT[2], K, 2)
            d.ellipse((x-9, y-11, x+9, y+9), W)
            box(d, (x+1, y-5+i, x+8, y+6+i), K, 2, None)
            d.rectangle((x+2, y-4+i, x+4, y-2+i), W)
    d.line((46, 62, 70, 67), MINT[2], 4)
    d.line((81, 64, 102, 60), MINT[2], 4)
    d.line((33, 104, 49, 104), PINK[2], 3)
    h = (8, 12, 20, 16)[i]
    box(d, (66, 117-h, 126, 117+h), RED[2], 8, K, 3)
    box(d, (71, 121-h, 123, 113+h), K, 4, None)
    for x in range(78, 119, 11):
        box(d, (x, 121-h, x+9, 124-h), W, 1, None)
    # Masa ve krom mikrofon.
    box(d, (-10, 193, 137, 222), "#392c52", 5, K, 4)
    d.line((0, 199, 132, 199), "#9b7092", 3)
    for y in (206, 211):
        d.line((7, y, 129, y), "#644b71", 2)
    d.line((107, 194, 116, 177), K, 8)
    toy(d, (101, 151, 127, 181), BLUE)
    for y in range(160, 173, 4):
        d.line((107, y, 121, y), K, 2)


def tip(d, i):
    n = i % 4
    closed = i >= 4
    if n == 0:
        # Dört parmak ve kıvrılmış başparmak.
        for j, length in enumerate([52, 59, 56, 49]):
            y = 10+j*10
            x = length if not closed else 46
            box(d, (18, y, x, y+12), GOLD[1], 6)
            box(d, (20, y+2, x-3, y+8), GOLD[2], 3, None)
            d.line((26, y+3, x-6, y+3), GOLD[3], 2)
        toy(d, (7, 13, 41, 53), GOLD)
        toy(d, (15, 6 if not closed else 17, 39, 24 if not closed else 37), GOLD)
        box(d, (3, 16, 15, 48), "#fff8d9", 5, K, 3)
        d.line((10, 21, 10, 43), "#f79935", 3)
    elif n == 1:
        toy(d, (6, 12, 59, 51), BLUE)
        toy(d, (3, 28, 33, 52), BLUE)
        for x in (14, 39):
            d.ellipse((x, 38, x+9, 46), K)
        d.arc((27, 19, 53, 40), 270, 345, W, 3)
    elif n == 2:
        toy(d, (2, 15, 60, 49), PINK)
        d.line((5, 32, 34, 31, 40, 33), PINK[0], 2)
        d.line((40, 21, 48, 24), W, 3)
        for x in (16, 23, 30):
            d.point((x, 39), PINK[1])
    else:
        y = 22 if closed else 4
        box(d, (3, y, 58, 63-y), RED[2], 10, K, 3)
        box(d, (9, y+5, 57, 58-y), "#491834", 5, None)
        if not closed:
            d.ellipse((14, 35, 47, 51), PINK[2])
        for x in range(14, 54, 10):
            for a, b in ((y+5, y+12), (51-y, 58-y)):
                box(d, (x, a, x+9, b), W, 2, K, 1)
        d.line((15, y+3, 36, y+3), "#ffb696", 2)


def hybrid(d, i):
    """Tek gövde üzerinde iki işlev. Altı çiftin açık ve kapalı halleri."""
    n = i % 6
    shut = i >= 6
    if n in (0, 1, 2):
        tip(d, 4 if shut else 0)
    else:
        tip(d, 1 if n in (3, 4) else 2)
    if n == 0:
        toy(d, (23, 21, 60, 47), BLUE)
        for x in (33, 46):
            d.ellipse((x, 35, x+5, 41), K)
    elif n in (1, 3):
        toy(d, (20, 31, 61, 51 if shut else 58), PINK)
        d.line((27, 43, 48, 45), PINK[0], 2)
        d.line((40, 36, 51, 39), W, 2)
    else:
        # Üçü de ısırır. Parmaklar, burun delikleri ve dil ucu görünür kalır.
        x = 12 if n == 2 else 23
        y = 17 if n == 2 else 29 if n == 4 else 21
        h = 15 if shut else 28
        box(d, (x, y, x+31, y+h), RED[2], 6, K, 2)
        box(d, (x+4, y+3, x+28, y+h-3), "#4f1946", 3, None)
        if not shut:
            d.ellipse((x+7, y+13, x+24, y+23), PINK[2])
        for j in range(3):
            p = x+5+j*8
            for a in (y+3, y+h-9):
                box(d, (p, a, p+6, a+6), W, 1, K, 1)


def critter(d, i):
    n, f = divmod(i, 4)
    col = COLORS[n]
    y = (1, 0, 1, 2)[f]
    for j in range(2):
        x = 10+j*12 + (f-1)*(1-2*j)*2
        box(d, (x, 24, x+8, 33 if (f+j)%2 else 31), col[1], 3)
    if n in (0, 3):
        for x in (7, 22):
            toy(d, (x, y, x+12, y+16), col)
    elif n in (1, 4):
        d.line((17, 13, 18+f, 5, 25+f, 3), K, 3)
        d.ellipse((22+f, 0, 28+f, 6), RED[2], K)
    else:
        box(d, (11, y, 29, y+16), col[2], 3)
    toy(d, (4, 6+y, 35, 29+y), col)
    for x in ([11] if n%2 else [7, 19]):
        box(d, (x, 11+y, x+10, 21+y), W, 4)
        d.rectangle((x+2, 14+y, x+5, 18+y), K)
    d.line((14, 24+y, 18, 23+y, 22, 24+y), K, 2)
    if n == 5:
        d.line((9, 6, 4, 2, 5, 9), L, 3)
        d.line((31, 6, 35, 2, 34, 9), L, 3)


def badge(d, i):
    n = i % 4
    if i == 27:
        # İlk hamlenin el işareti.
        box(d, (7, 11, 25, 27), W, 3)
        box(d, (7, 2, 14, 20), W, 3)
        box(d, (3, 15, 10, 23), W, 3)
        d.rectangle((9, 14, 20, 22), W)
        d.line((16, 13, 16, 17), K, 1)
        d.line((20, 13, 20, 17), K, 1)
        return
    pairs = [(0,1), (0,2), (0,3), (1,2), (1,3), (2,3)]
    if 4 <= i < 10 or 18 <= i < 24:
        n, b = pairs[i-4 if i<10 else i-18]
        toy(d, (0, 3, 23, 26), COLORS[n])
        toy(d, (10, 9, 31, 29), COLORS[b])
    else:
        toy(d, (2, 3, 29, 29), COLORS[n])
        if i in range(10, 14):
            toy(d, (14, 10, 31, 27), COLORS[n])
        if i >= 24:
            d.polygon([(6, 12), (4, 2), (12, 7), (16, 0), (20, 7), (28, 2), (26, 12)], L, K)
    box(d, (9, 13, 22, 22), K, 3)
    d.rectangle((12, 14, 18, 16), W)
    if 14 <= i < 24:
        d.line((23, 1, 23, 11), W, 3)
        d.line((18, 6, 28, 6), W, 3)


if __name__ == "__main__":
    sheet("studyo", 640, 280, 1, studio)
    sheet("spiker", 140, 224, 4, host)
    sheet("uc", 64, 64, 8, tip)
    sheet("cift", 64, 64, 12, hybrid)
    sheet("av", 40, 36, 24, critter)
    sheet("rozet", 32, 32, 28, badge)
