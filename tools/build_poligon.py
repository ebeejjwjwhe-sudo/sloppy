"""Slop Poligonu'nun silahları • python -X utf8 tools/build_poligon.py [önizleme.png]

poligon_silah: 8 silah, 8 evrim, 6 bantlı, 3 son (hepsi sağa bakar; hem simge hem elde duran silah).
poligon_atis: 4 cins, 6 karışık, 4 çift özel atış. Sıra w3_poligon_dolap.gd içindeki sırayla aynıdır. Üretimden sonra Godot --import.
"""
import math
import sys

from PIL import Image

from build_piyango import GOLD, INK, N, WHITE, Pad, dark, lite, strip

CINS = {"keskin": "#7fe3ff", "seken": "#8ee05a", "sipsak": "#ffd23f", "patlak": "#ff6a3c"}
STEEL = "#c3cedd"
STEEL_DARK = "#66728c"
RED = "#e2483d"
BLUE = "#4f86d8"
NAVY = "#2f3650"
CREAM = "#e6dfcf"
TOAST = "#d99a52"
TAPE = "#d8b070"
PINK = "#ff9ad8"


def slab(p, x, y, w, h, c):
	"""Konturlu kutu: üstü açık, altı koyu."""
	p.rect(x, y, w, h, INK)
	p.rect(x + 1, y + 1, w - 2, h - 2, c)
	p.rect(x + 1, y + 1, w - 2, 1, lite(c))
	if h > 4:
		p.rect(x + 1, y + h - 2, w - 2, 1, dark(c, .3))


def grip(p, x=6, y=18, c=NAVY):
	"""Kabza ve tetik."""
	p.inked([(x, y), (x + 6, y), (x + 4, y + 9), (x - 2, y + 9)], c)
	p.d.arc((x + 4, y - 2, x + 11, y + 5), 0, 180, fill=INK, width=1)


def tape(p, x, y=8, h=12):
	p.rect(x, y, 5, h, dark(TAPE, .5)); p.rect(x + 1, y, 3, h, TAPE); p.rect(x + 1, y, 1, h, lite(TAPE))


def star(p, x, y, r, c, points=8, inner=.5, turn=0.0):
	dots = [(x + math.cos(turn + i * math.pi / points) * (r if i % 2 == 0 else r * inner), y + math.sin(turn + i * math.pi / points) * (r if i % 2 == 0 else r * inner)) for i in range(points * 2)]
	p.d.polygon(dots, fill=c, outline=INK)


def crown(p, x=7, y=1):
	p.inked([(x, y + 6), (x, y + 1), (x + 3, y + 3), (x + 5, y - 1), (x + 7, y + 3), (x + 10, y + 1), (x + 10, y + 6)], GOLD)


def disk(p, x, y, c=BLUE, s=9):
	p.rect(x, y, s, s, INK); p.rect(x + 1, y + 1, s - 2, s - 2, c)
	p.rect(x + 3, y + 1, s - 5, 2, STEEL); p.rect(x + 2, y + s - 4, s - 4, 3, WHITE)


def sheep(p, x, y, r=7, angry=False):
	for i in range(8):
		a = i * math.tau / 8
		p.disc(x + math.cos(a) * r * .7, y + math.sin(a) * r * .7, r * .48, INK)
	for i in range(8):
		a = i * math.tau / 8
		p.disc(x + math.cos(a) * r * .7, y + math.sin(a) * r * .7, r * .34, WHITE)
	p.disc(x, y, r * .75, WHITE)
	p.rect(int(x + r * .3), int(y - 3), 5, 6, INK); p.rect(int(x + r * .3) + 1, int(y - 2), 3, 4, "#5a4a60")
	p.rect(int(x + r * .3) + 2, int(y - 1), 1, 1, RED if angry else WHITE)


def gun(kind, evo):
	p = Pad()
	if kind == "zimba":
		grip(p, 5, 18, "#a02834")
		slab(p, 3, 15, 25, 5, STEEL_DARK)
		p.inked([(2, 9), (26, 6), (28, 10), (28, 13), (3, 15)], RED); p.line([(4, 10), (25, 7)], lite(RED), 1)
		p.rect(26, 13, 3, 3, INK); p.rect(27, 13, 1, 3, STEEL)
		if evo:
			crown(p, 7, 2)
			for i in range(3):
				p.line([(15 + i * 5, 19), (15 + i * 5, 25), (18 + i * 5, 25), (18 + i * 5, 19)], INK, 2)
				p.line([(15 + i * 5, 19), (15 + i * 5, 24), (18 + i * 5, 24), (18 + i * 5, 19)], WHITE, 1)
	elif kind == "delgec":
		grip(p, 5, 18, BLUE)
		slab(p, 2, 16, 26, 5, NAVY)
		p.inked([(2, 8), (22, 5), (24, 9), (4, 13)], BLUE); p.line([(4, 9), (21, 6)], lite(BLUE), 1)
		slab(p, 19, 9, 6, 8, STEEL)
		p.rect(25, 17, 3, 3, WHITE)
		if evo:
			for i in range(3):
				slab(p, 8 + i * 7, 2, 6, 15, "#8f9dff"); p.rect(10 + i * 7, 14, 2, 3, STEEL)
			p.rect(4, 4, 25, 2, INK); p.rect(5, 4, 23, 1, GOLD)
	elif kind == "yazici":
		grip(p, 5, 19)
		p.rect(7, 2, 13, 8, INK); p.rect(8, 3, 11, 7, WHITE); p.rect(9, 5, 8, 1, STEEL_DARK); p.rect(9, 7, 6, 1, STEEL_DARK)
		slab(p, 2, 8, 22, 13, CREAM); slab(p, 20, 11, 9, 6, NAVY); p.rect(4, 12, 2, 2, "#5fd46a"); p.rect(7, 12, 2, 2, RED)
		p.rect(5, 16, 13, 2, INK)
		if evo:
			for x, y in ((20, 1), (24, 5), (21, 20), (14, 23), (25, 23)):
				p.rect(x, y, 6, 6, INK); p.rect(x + 1, y + 1, 4, 4, WHITE); p.rect(x + 2, y + 2, 2, 1, BLUE)
			p.rect(4, 12, 7, 2, RED); p.rect(4, 11, 3, 1, RED); p.rect(9, 11, 2, 1, RED)
	elif kind == "disket":
		grip(p, 5, 19)
		c = GOLD if evo else BLUE
		slab(p, 2, 9, 13, 12, NAVY); p.disc(8, 15, 4, INK); p.disc(8, 15, 3, STEEL); p.disc(8, 15, 1, INK)
		for i in range(3):
			disk(p, 13 + (i % 2) * 3, 4 + i * 7, c if evo else [BLUE, RED, "#5fb04a"][i])
		p.line([(24, 8), (29, 8)], c, 1); p.line([(27, 14), (29, 14)], c, 1); p.line([(24, 22), (29, 22)], c, 1)
		if evo:
			crown(p, 3, 2)
	elif kind == "faks":
		grip(p, 5, 19)
		slab(p, 2, 9, 22, 12, "#8b93a8")
		p.d.arc((3, 2, 17, 14), 180, 360, fill=INK, width=4); p.d.arc((4, 3, 16, 13), 180, 360, fill=NAVY, width=2)
		p.rect(2, 6, 5, 4, INK); p.rect(13, 6, 5, 4, INK)
		for y in range(3):
			for x in range(3):
				p.rect(5 + x * 3, 12 + y * 3, 2, 2, WHITE)
		for i in range(3):
			p.rect(21, 8 + i * 4, 8, 4, INK); p.rect(22, 9 + i * 4, 6, 2, WHITE)
		if evo:
			for x, y in ((20, 1), (24, 21)):
				p.rect(x, y, 6, 5, INK); p.rect(x + 1, y + 1, 4, 3, "#b8ff8a")
			p.line([(24, 5), (25, 9)], CINS["seken"], 1); p.line([(26, 19), (27, 22)], CINS["seken"], 1); p.rect(16, 12, 4, 6, "#8ee05a")
	elif kind == "modem":
		grip(p, 5, 19)
		c = "#8ff0ff" if evo else NAVY
		slab(p, 2, 11, 21, 10, "#3f5fb8" if evo else NAVY)
		for i in range(4):
			p.rect(5 + i * 4, 15, 2, 3, ["#5fd46a", GOLD, "#5fd46a", RED][i] if not evo else WHITE)
		for x in (6, 17):
			p.line([(x, 11), (x + 4, 2)], INK, 3); p.line([(x, 11), (x + 4, 3)], STEEL if not evo else "#8ff0ff", 1); p.disc(x + 4, 2, 1.5, RED if not evo else WHITE)
		slab(p, 21, 13, 7, 6, CINS["seken"] if not evo else "#8ff0ff")
		if evo:
			for i, t in enumerate((RED, GOLD, "#5fd46a", "#4aa8ff")):
				p.d.arc((18, 6 + i * 2, 34, 30 - i * 2), 200, 300, fill=t, width=1)
			p.line([(24, 22), (27, 24), (25, 26), (29, 29)], "#8ff0ff", 1)
	elif kind == "tost":
		grip(p, 5, 19)
		bread = "#4a3038" if evo else TOAST
		for x in (6, 14):
			p.rect(x, 3, 8, 9, INK); p.rect(x + 1, 4, 6, 8, bread); p.rect(x + 2, 5, 4, 5, dark(bread, .3) if evo else "#f4cf8a")
		slab(p, 2, 9, 23, 12, "#ff7a3c" if evo else STEEL); p.rect(4, 13, 12, 2, dark(STEEL, .4)); p.rect(4, 16, 12, 2, dark(STEEL, .4))
		slab(p, 23, 11, 6, 7, RED); p.disc(20, 15, 2, INK); p.disc(20, 15, 1, GOLD)
		if evo:
			p.inked([(8, 5), (6, 1), (10, 3), (12, 0), (14, 3), (18, 0), (19, 3), (23, 1), (21, 6)], "#ff5a2c"); p.poly([(10, 5), (12, 2), (15, 5), (18, 2), (19, 6)], "#ffd23f")
	else:
		grip(p, 5, 19, "#4a9be0")
		slab(p, 1, 9, 24, 12, "#f4f0f6"); slab(p, 23, 7, 6, 16, "#4a9be0")
		for i in range(4):
			p.disc(4 + i * 5, 9, 3.6, INK); p.disc(4 + i * 5, 9, 2.5, WHITE)
		p.rect(5, 14, 12, 3, "#c8bcd8")
		if evo:
			sheep(p, 9, 6, 5, True); sheep(p, 20, 6, 5, True); sheep(p, 22, 22, 6, True)
		else:
			p.rect(25, 11, 3, 8, INK); p.rect(26, 13, 1, 2, WHITE)
	return p.im


def mixed(key):
	p = Pad()
	if key == "keskin+seken":  # cetvel üstünde lazer
		grip(p, 4, 18)
		slab(p, 1, 12, 24, 8, "#f0c860")
		for i in range(7):
			p.rect(4 + i * 3, 13, 1, 4 if i % 2 == 0 else 2, INK)
		slab(p, 7, 5, 14, 7, NAVY); p.rect(9, 7, 5, 2, "#8ff0c8")
		p.poly([(21, 7), (29, 4), (29, 13), (21, 10)], "#4ab890"); p.line([(20, 8), (29, 8)], WHITE, 1)
		tape(p, 13, 5, 15)
	elif key == "keskin+sipsak":  # dikiş makinesi
		grip(p, 3, 19)
		slab(p, 1, 17, 27, 5, "#8a5a34")
		slab(p, 2, 5, 7, 13, NAVY); slab(p, 2, 4, 24, 7, NAVY); p.line([(4, 5), (22, 5)], GOLD, 1)
		p.disc(5, 8, 4, INK); p.disc(5, 8, 3, STEEL); p.disc(5, 8, 1, INK)
		slab(p, 20, 9, 6, 5, STEEL); p.line([(23, 13), (23, 19)], INK, 3); p.line([(23, 13), (23, 19)], WHITE, 1)
		p.rect(11, 0, 6, 5, INK); p.rect(12, 1, 4, 3, RED); p.line([(16, 2), (23, 11)], RED, 1); p.line([(23, 17), (29, 16)], RED, 1)
		tape(p, 13, 4, 7)
	elif key == "keskin+patlak":  # dosyadan torpil
		grip(p, 7, 19)
		p.inked([(1, 5), (6, 9), (6, 18), (1, 22)], RED)
		slab(p, 4, 8, 17, 12, "#e8b84a"); p.rect(8, 11, 9, 1, INK); p.rect(8, 14, 7, 1, INK)
		p.inked([(20, 7), (25, 9), (29, 14), (25, 18), (20, 20)], RED); p.rect(22, 11, 2, 2, WHITE)
		tape(p, 14)
	elif key == "seken+sipsak":  # top makinesi
		grip(p, 5, 19)
		slab(p, 2, 10, 18, 11, "#3f8a4a")
		p.inked([(4, 10), (1, 3), (19, 3), (16, 10)], STEEL)
		for x, y in ((6, 5), (11, 4), (15, 6), (9, 8)):
			p.disc(x, y, 2.6, INK); p.disc(x, y, 1.8, "#d6f04a")
		slab(p, 18, 11, 8, 8, NAVY); p.disc(26, 15, 4, INK); p.disc(26, 15, 3, "#d6f04a"); p.d.arc((24, 12, 31, 18), 100, 250, fill=WHITE, width=1)
		tape(p, 10)
	elif key == "seken+patlak":  # tuvalet pompası
		grip(p, 5, 18)
		p.rect(1, 12, 19, 5, INK); p.rect(2, 13, 17, 3, TOAST); p.rect(2, 13, 17, 1, "#f4cf8a")
		slab(p, 6, 9, 9, 10, STEEL_DARK)
		p.inked([(18, 12), (21, 6), (27, 3), (28, 3), (28, 26), (27, 26), (21, 22), (18, 17)], RED); p.line([(21, 9), (26, 5)], lite(RED), 2); p.rect(26, 4, 2, 22, dark(RED, .5))
		tape(p, 8, 9, 10)
	else:  # mısır patlatıcı
		grip(p, 5, 19)
		for x, y in ((6, 5), (11, 3), (16, 4), (20, 6), (9, 8), (14, 7)):
			p.disc(x, y, 3.6, INK); p.disc(x, y, 2.5, "#fff2c0"); p.rect(x, y, 1, 1, GOLD)
		slab(p, 2, 9, 21, 12, RED)
		for i in range(4):
			p.rect(4 + i * 5, 10, 2, 10, WHITE)
		slab(p, 21, 11, 8, 7, GOLD); p.rect(27, 13, 1, 3, INK)
		tape(p, 11, 9, 12)
	return p.im


def last(key):
	p = Pad()
	if key == "ofis":  # her şey bantlı
		grip(p, 4, 20)
		sheep(p, 7, 6, 5)
		p.rect(12, 1, 8, 9, INK); p.rect(13, 2, 6, 7, TOAST); p.rect(14, 3, 4, 5, "#f4cf8a")
		slab(p, 1, 9, 20, 7, CREAM); slab(p, 3, 15, 18, 7, "#8b93a8")
		p.inked([(18, 7), (28, 5), (29, 9), (19, 12)], RED); slab(p, 19, 11, 10, 5, NAVY); disk(p, 20, 15, BLUE, 8)
		p.rect(4, 11, 2, 2, "#5fd46a"); p.rect(5, 18, 2, 2, WHITE); p.rect(8, 18, 2, 2, WHITE)
		tape(p, 11, 8, 15); tape(p, 16, 9, 13)
	elif key == "projektor":
		grip(p, 5, 19)
		p.poly([(23, 10), (29, 3), (29, 24), (23, 18)], "#fff2b0"); p.poly([(23, 12), (29, 9), (29, 18), (23, 16)], WHITE)
		slab(p, 2, 8, 19, 13, "#5a6078"); p.rect(4, 11, 8, 1, INK); p.rect(4, 13, 8, 1, INK); p.rect(4, 15, 8, 1, INK); p.rect(5, 18, 2, 1, "#5fd46a")
		p.disc(19, 14, 6, INK); p.disc(19, 14, 4.6, "#9fc4d8"); p.disc(19, 14, 3, WHITE); p.rect(6, 5, 8, 3, INK); p.rect(7, 6, 6, 2, GOLD)
	else:  # süpürge: hortum ağzı sağda
		grip(p, 9, 19)
		p.disc(8, 13, 8, INK); p.disc(8, 13, 7, "#8a5fd0"); p.disc(6, 10, 2.4, "#d8c0ff"); p.disc(8, 13, 3, INK); p.disc(8, 13, 2, GOLD)
		for i in range(4):
			p.disc(16 + i * 2, 12 + (i % 2), 3.4, INK); p.disc(16 + i * 2, 12 + (i % 2), 2.3, STEEL_DARK)
		p.inked([(21, 9), (28, 3), (29, 3), (29, 23), (28, 23), (21, 16)], "#c79aff"); p.rect(27, 5, 2, 16, INK)
		for y in (8, 12, 16):
			p.rect(27, y, 2, 2, WHITE)
	return p.im


def mark(p, cins, x, y, s=1.0):
	c = CINS[cins]
	if cins == "keskin":  # delik nişan
		p.inked([(x - 9 * s, y + 9 * s), (x - 3 * s, y - 3 * s), (x + 9 * s, y - 9 * s), (x + 3 * s, y + 3 * s)], c)
		p.line([(x - 7 * s, y + 7 * s), (x + 7 * s, y - 7 * s)], WHITE, 1)
	elif cins == "seken":  # seken top ve yolu
		p.line([(x - 9 * s, y - 6 * s), (x - 3 * s, y + 8 * s), (x + 4 * s, y - 3 * s)], INK, 4)
		p.line([(x - 9 * s, y - 6 * s), (x - 3 * s, y + 7 * s), (x + 4 * s, y - 3 * s)], WHITE, 2)
		p.disc(x + 4 * s, y - 3 * s, 5.6 * s, INK); p.disc(x + 4 * s, y - 3 * s, 4.4 * s, c); p.disc(x + 2.6 * s, y - 4.6 * s, 1.2 * s, WHITE)
	elif cins == "sipsak":  # şimşek
		p.inked([(x + 2 * s, y - 10 * s), (x - 7 * s, y + 2 * s), (x - 1 * s, y + 2 * s), (x - 3 * s, y + 10 * s), (x + 7 * s, y - 3 * s), (x + 1 * s, y - 3 * s), (x + 5 * s, y - 10 * s)], c)
	else:  # patlama
		star(p, x, y, 10 * s, c, 8, .55, .2); star(p, x, y, 5 * s, "#ffe08a", 6, .5)


def lone(cins):
	p = Pad()
	mark(p, cins, 15, 15, 1.25)
	return p.im


def special(key):
	p = Pad()
	if key == "bilardo":
		p.line([(1, 27), (11, 6), (18, 22), (27, 8)], INK, 4); p.line([(1, 27), (11, 6), (18, 22), (27, 8)], CINS["keskin"], 2)
		p.disc(20, 12, 8, INK); p.disc(20, 12, 6.8, NAVY); p.disc(20, 12, 3.6, WHITE); p.rect(19, 10, 2, 5, INK); p.rect(18, 11, 1, 1, INK)
	elif key == "igne":
		for i in range(5):
			x = 4 + i * 5; y = (i * 7) % 11
			p.line([(x, y), (x, y + 16)], INK, 3); p.line([(x, y), (x, y + 15)], [CINS["keskin"], CINS["sipsak"]][i % 2], 1); p.rect(x - 1, y, 3, 2, WHITE)
	elif key == "koridor":
		p.inked([(12, 1), (18, 1), (28, 28), (2, 28)], "#8f2440")
		for y, r in ((5, 2.4), (12, 4), (21, 6.5)):
			star(p, 15, y, r, CINS["patlak"], 7, .55)
	elif key == "pinpon":
		for x, y, r in ((8, 9, 5), (20, 7, 4), (23, 19, 5), (10, 21, 4)):
			p.disc(x, y, r + 1, INK); p.disc(x, y, r, "#ffb44a"); p.disc(x - 1, y - 1, r * .35, WHITE)
	elif key == "fisek":
		for i in range(10):
			a = i * math.tau / 10
			p.line([(15 + math.cos(a) * 4, 12 + math.sin(a) * 4), (15 + math.cos(a) * 11, 12 + math.sin(a) * 11)], [CINS["seken"], CINS["patlak"], GOLD][i % 3], 2)
		p.disc(15, 12, 3, WHITE); p.line([(15, 18), (15, 29)], INK, 3); p.line([(15, 18), (15, 29)], GOLD, 1)
	elif key == "catapat":
		for x, y in ((7, 20), (15, 14), (23, 20), (15, 25)):
			p.disc(x, y, 4, INK); p.disc(x, y, 3, RED); p.line([(x, y - 3), (x + 2, y - 7)], INK, 1)
		star(p, 9, 8, 6, CINS["sipsak"], 6, .5); star(p, 22, 7, 5, CINS["patlak"], 6, .5)
	elif key == "sansur":
		p.disc(15, 15, 12, INK); p.disc(15, 15, 10.6, "#f2c8a0"); p.rect(10, 21, 10, 2, INK); p.rect(1, 9, 28, 8, CINS["keskin"]); p.rect(1, 10, 28, 6, INK)
	elif key == "herkese":
		p.inked([(1, 15), (11, 6), (11, 11), (20, 11), (20, 4), (28, 4), (28, 19), (11, 19), (11, 24)], CINS["seken"]); p.rect(12, 13, 14, 1, lite(CINS["seken"]))
	elif key == "mola":
		p.d.ellipse((4, 23, 26, 29), fill=INK); p.d.ellipse((5, 24, 25, 28), fill=WHITE)
		p.inked([(9, 7), (21, 7), (18, 16), (21, 25), (9, 25), (12, 16)], "#c8401c"); p.rect(9, 7, 13, 3, "#ffe0c0"); p.rect(12, 11, 1, 5, "#ff9a70")
		p.line([(12, 4), (13, 1)], WHITE, 1); p.line([(17, 4), (18, 0)], WHITE, 1)
	else:  # karpuz
		p.disc(15, 15, 13.5, INK); p.disc(15, 15, 12.2, "#3f9a3a"); p.disc(15, 15, 10, "#d8f0b0"); p.disc(15, 15, 8.8, "#ff4a5a")
		for x, y in ((12, 11), (18, 12), (14, 17), (19, 18), (10, 16)):
			p.rect(x, y, 1, 2, INK)
	return p.im


GUNS = ["zimba", "delgec", "yazici", "disket", "faks", "modem", "tost", "koyun"]
MIXES = ["keskin+seken", "keskin+sipsak", "keskin+patlak", "seken+sipsak", "seken+patlak", "sipsak+patlak"]
LASTS = ["ofis", "projektor", "supurge"]
SPECIALS = ["bilardo", "igne", "koridor", "pinpon", "fisek", "catapat", "sansur", "herkese", "mola", "karpuz"]

if __name__ == "__main__":
	sheets = [
		strip([gun(k, False) for k in GUNS] + [gun(k, True) for k in GUNS] + [mixed(k) for k in MIXES] + [last(k) for k in LASTS], "poligon_silah"),
		strip([lone(k) for k in CINS] + [special(k) for k in SPECIALS], "poligon_atis"),
	]
	if len(sys.argv) > 1:
		wide = 9
		cells = [s.crop((i * N, 0, i * N + N, N)) for s in sheets for i in range(s.width // N)]
		page = Image.new("RGBA", (wide * (N + 2), -(-len(cells) // wide) * (N + 2)), "#4a3558")
		for i, cell in enumerate(cells):
			page.alpha_composite(cell, (i % wide * (N + 2) + 1, i // wide * (N + 2) + 1))
		page.resize((page.width * 4, page.height * 4), Image.NEAREST).save(sys.argv[1])
