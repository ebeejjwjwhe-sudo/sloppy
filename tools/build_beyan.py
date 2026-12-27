"""Beyan Esastır için özgün piksel parçaları. python -X utf8 tools/build_beyan.py"""
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw, ImageColor

ROOT = Path(__file__).resolve().parents[1] / 'assets/sprites/w3'
INK = '#211a32'
MILK = '#fff5d7'
GOLD = '#ffc443'
PALETTE = ['#65deb0', '#72caff', '#ffbb45', '#ff807e', '#c090ec', '#9bdc4b', '#fba66c', '#65d4e5']


def tone(c, v):
    return tuple(min(255, max(0, round(ch * v))) for ch in ImageColor.getrgb(c))


def strip(name, count, size, draw):
    sheet = Image.new('RGBA', (size * count, size))
    for n in range(count):
        tile = Image.new('RGBA', (size, size))
        draw(ImageDraw.Draw(tile), n)
        sheet.paste(tile, (n * size, 0))
    sheet.save(ROOT / ('beyan_' + name + '.png'))


def head(d, i):
    c = PALETTE[i]
    r = [13, 6, 18, 9][i % 4]
    if i % 2:
        for x in [10, 37]:
            d.polygon([(x, 19), (x+1, 3), (x+12, 18)], c, INK, 2)
            d.polygon([(x+3, 14), (x+3, 9), (x+7, 15)], '#f07e75')
    else:
        d.line((27, 17, 25, 7, 31, 4), INK, 3)
        d.ellipse((29, 1, 36, 7), GOLD, INK, 2)
    d.rounded_rectangle((6, 11, 49, 52), r, tone(c, .58), INK, 2)
    d.rounded_rectangle((8, 13, 46, 46), r-2, c)
    d.line((14, 16, 24, 16), tone(c, 1.3), 2)
    d.line((11, 19, 11, 22), tone(c, 1.23), 2)
    d.rounded_rectangle((7, 41, 48, 53), 6, '#424265', INK, 2)
    d.rectangle((11, 43, 43, 45), '#70648b')
    d.polygon([(16, 42), (27, 50), (38, 42)], MILK)
    d.polygon([(25, 43), (30, 43), (31, 51), (27, 54), (24, 51)], '#f65356', INK)
    d.rectangle((36, 47, 43, 49), GOLD)
    for x in [12, 39]:
        d.rectangle((x, 34, x+4, 35), '#ee8b76')
    if i % 3 == 0:
        d.rounded_rectangle((20, 33, 35, 39), 3, INK)
        d.rectangle((24, 36, 31, 38), '#ed6868')
        d.rectangle((22, 33, 25, 35), MILK)
    elif i % 3 == 1:
        d.line((22, 35, 26, 37, 33, 34), INK, 2)
    else:
        d.ellipse((24, 33, 31, 39), INK)
    if i >= 4:
        d.rounded_rectangle((9, 7, 45, 14), 4, '#314966', INK, 2)
        d.rectangle((16, 12, 48, 15), INK)
        d.rectangle((24, 8, 30, 12), GOLD)


def part(d, n):
    rect = d.rounded_rectangle
    if n == 0:
        rect((0, 9, 14, 17), 3, '#54648b', INK, 2)
        rect((9, 7, 14, 19), 2, GOLD, INK)
        rect((11, 5, 22, 17), 4, MILK, INK, 2)
        rect((12, 2, 17, 11), 2, MILK, INK)
        d.line((17, 9, 20, 9), '#97859b')
        d.line((17, 12, 20, 12), '#97859b')
    elif n == 1:
        d.ellipse((1, 1, 22, 22), MILK, INK, 2)
        d.ellipse((5, 4, 18, 18), '#349cb6', INK)
        d.ellipse((8, 5, 16, 16), INK)
        d.rectangle((7, 6, 10, 9), 'white')
    elif n == 2:
        rect((5, 1, 14, 16), 3, '#8dbcc8', INK, 2)
        rect((3, 10, 21, 21), 4, '#f7714e', INK, 2)
        d.line((6, 18, 18, 18), MILK, 2)
        d.line((12, 12, 15, 12), MILK, 2)
    elif n == 3:
        rect((7, 2, 16, 10), 2, '#b08142', INK, 2)
        rect((0, 6, 23, 21), 4, '#b05038', INK, 2)
        d.rectangle((2, 8, 20, 13), '#e48444')
        for x in (5, 16):
            d.rectangle((x, 7, x+2, 19), GOLD, INK)
        d.rectangle((10, 11, 13, 15), MILK, INK)
    elif n == 4:
        d.polygon([(1, 9), (12, 1), (22, 9)], '#f76952', INK, 2)
        d.rectangle((3, 9, 20, 21), '#ffe4a9', INK, 2)
        for x in (6, 11, 16):
            d.rectangle((x, 11, x+1, 18), '#196576')
        d.rectangle((1, 20, 22, 22), INK)
    else:
        d.ellipse((2, 2, 21, 21), GOLD, INK, 2)
        d.ellipse((6, 6, 17, 17), '#ffc431', '#cc682a', 2)
        d.rectangle((10, 8, 13, 15), MILK)


def stamp(d, i):
    a, b = PAIRS[i]
    c = PALETTE[a]
    base = PALETTE[b]
    d.rounded_rectangle((11, 8, 20, 22), 3, tone(c, .7), INK, 2)
    d.rounded_rectangle((6, 2, 25, 14), 6, c, INK, 2)
    d.rectangle((10, 5, 16, 6), MILK)
    d.rounded_rectangle((3, 18, 28, 28), 3, base, INK, 2)
    d.rectangle((5, 24, 26, 27), tone(base, .64))
    d.rectangle((2, 27, 29, 30), INK)
    d.rectangle((5, 29, 26, 29), base)
    if i >= 14:
        for x in [3, 23]:
            d.polygon([(x, 16), (x-3, 7), (x+5, 13), (x+4, 18)], GOLD, INK)
    if i >= 24:
        d.polygon([(8, 9), (6, 0), (13, 5), (16, 0), (20, 5), (25, 0), (23, 9)], GOLD, INK)
    d.rectangle((13, 19, 18, 24), INK)
    d.rectangle((14, 20, 17, 23), MILK)


# Gece vardiyası. Camın ardında aralıklı ışıklar, aşağıda bant ve ahşap gişe.
def station():
    rng = Random(133)
    bg = Image.new('RGB', (640, 338), '#1a2031')
    d = ImageDraw.Draw(bg)
    r = d.rectangle
    for y in range(170):
        r((0, y, 639, y), (22 + y//3, 49 + y//2, 78 + y//3))
    for _ in range(120):
        x, y = rng.randrange(640), rng.randrange(140)
        r((x, y, x+1, y+1), '#9adad8')
    for z, col in enumerate(['#285573', '#253852', '#212c42']):
        for x in range(-10, 640, 24):
            h = 42 + 26*z + rng.randrange(63)
            r((x, h, x+23, 180), col)
            r((x+6, h-4, x+16, h), col)
            d.line((x+9, h-4, x+9, h-12), col)
            for yy in range(h+4, 165, 9):
                for xx in range(x+3, x+21, 6):
                    if rng.random() < .36:
                        r((xx, yy, xx+2, yy+3), rng.choice(['#5595a9', '#ffbd68', '#447088']))
    for x in range(12, 670, 100):
        r((x-6, 0, x+4, 170), INK)
        r((x-3, 0, x+2, 170), '#3b4c62')
        r((x-4, 0, x-3, 170), '#677b82')
        d.line((x, 37, x+32, 5), '#3b4c62', 5)
    for y in [0, 145]:
        r((0, y, 640, y+8), INK)
        r((0, y+1, 640, y+4), '#40596a')
    for x in [56, 396, 572]:
        r((x, 0, x+2, 21), INK)
        d.polygon([(x-22, 25), (x-9, 14), (x+11, 14), (x+23, 25)], '#478181', INK, 2)
        r((x-20, 25, x+21, 28), '#ffd68b')
        r((x-14, 26, x+15, 29), MILK)
    r((0, 176, 640, 202), '#172032')
    r((0, 179, 640, 182), '#526378')
    r((0, 185, 640, 186), INK)
    r((0, 199, 640, 337), '#754839')
    for y in range(202, 338, 21):
        r((0, y, 640, y+18), '#9d5b40')
        r((0, y, 640, y+1), '#d38b52')
        for _ in range(60):
            x, m = rng.randrange(640), rng.randrange(y+3, y+19)
            d.line((x, m, x+rng.randrange(3, 32), m), rng.choice(['#874536', '#af6b43']))
    bg.save(ROOT / 'beyan_gise.png')


PAIRS = [(i, i) for i in range(4)] + [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]
PAIRS += [(i, i) for i in range(4)] * 2 + PAIRS[4:10] + [(1,4),(2,5),(3,6)]
if __name__ == '__main__':
    strip('yolcu', 8, 56, head)
    strip('parca', 6, 24, part)
    strip('kase', 27, 32, stamp)
    station()
