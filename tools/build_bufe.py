"""Slop Büfe'nin mutfak hattı • python -X utf8 tools/build_bufe.py [önizleme.png]

bufe_tat: 4 tat, 6 lezzet, 4 çift, 3 tabak. bufe_alet: 8 alet, 8 evrim, 6 kaynaşma, 3 son.
Sıra w3_bufe_hat.gd içindeki sırayla aynıdır. Üretimden sonra Godot --import.
"""
import math
import sys

from PIL import Image

from build_piyango import GOLD, INK, N, WHITE, Pad, dark, lite, strip

TATS = {"aci": "#ff5a3c", "tatli": "#ff8fd0", "eksi": "#b8e04a", "tuzlu": "#8fd8ff"}
KEYS = list(TATS)
STEEL = "#c3cedd"
STEEL_DARK = "#66728c"
GLASS = "#9fc4d8"
BUN = "#d99a52"


def taste(p, tat, x, y, s=1.0):
	"""Bir tadın simgesi; x, y ortası, s boyu."""
	c = TATS[tat]
	if tat == "aci":  # biber
		body = [(x - 6 * s, y - 5 * s), (x + 1 * s, y - 7 * s), (x + 6 * s, y - 1 * s), (x + 5 * s, y + 5 * s), (x + 9 * s, y + 9 * s), (x, y + 7 * s), (x - 5 * s, y + 2 * s)]
		p.inked(body, c)
		p.line([(x - 2 * s, y - 4 * s), (x + 2 * s, y)], lite(c, .6), 1)
		p.line([(x - 3 * s, y - 6 * s), (x - 6 * s, y - 10 * s)], INK, 3)
		p.line([(x - 3 * s, y - 6 * s), (x - 6 * s, y - 10 * s)], "#5fae3a", 1)
	elif tat == "tatli":  # lolipop
		p.line([(x + 2 * s, y + 4 * s), (x + 6 * s, y + 11 * s)], INK, 4)
		p.line([(x + 2 * s, y + 4 * s), (x + 6 * s, y + 11 * s)], WHITE, 2)
		p.disc(x, y - 2 * s, 8 * s, INK); p.disc(x, y - 2 * s, 6.8 * s, c)
		for r in (5 * s, 2.4 * s):
			p.d.arc((x - r, y - 2 * s - r, x + r, y - 2 * s + r), 30, 300, fill=WHITE, width=1)
	elif tat == "eksi":  # misket limonu dilimi
		p.disc(x, y, 9 * s, INK); p.disc(x, y, 7.8 * s, dark(c, .3)); p.disc(x, y, 6.4 * s, "#f4ffd0")
		for i in range(6):
			a = i * math.tau / 6 + .3
			p.poly([(x, y), (x + math.cos(a - .38) * 5.6 * s, y + math.sin(a - .38) * 5.6 * s), (x + math.cos(a + .38) * 5.6 * s, y + math.sin(a + .38) * 5.6 * s)], c)
	else:  # tuz kristali
		p.inked([(x, y - 9 * s), (x + 8 * s, y - 4 * s), (x + 8 * s, y + 5 * s), (x, y + 10 * s), (x - 8 * s, y + 5 * s), (x - 8 * s, y - 4 * s)], c)
		p.poly([(x, y - 8 * s), (x + 7 * s, y - 4 * s), (x, y), (x - 7 * s, y - 4 * s)], WHITE)
		p.poly([(x, y), (x + 7 * s, y - 3 * s), (x + 7 * s, y + 4 * s), (x, y + 9 * s)], dark(c, .25))


def lone(tat):
	p = Pad()
	taste(p, tat, 15, 15, 1.3)
	return p.im


def flavor(key):
	p = Pad()
	if key == "karamel":  # akan karamel
		p.d.ellipse((3, 20, 27, 28), fill=INK); p.d.ellipse((4, 21, 26, 27), fill="#b8702a")
		p.inked([(8, 9), (22, 9), (25, 24), (5, 24)], "#ffd98a")
		p.inked([(7, 6), (23, 6), (25, 13), (22, 18), (19, 13), (15, 20), (12, 13), (8, 17), (5, 13)], "#d9822f")
		p.rect(10, 8, 7, 2, "#ffc07a")
	elif key == "yangin":  # alev
		p.inked([(15, 1), (21, 9), (24, 7), (26, 18), (21, 27), (9, 27), (4, 18), (8, 10), (11, 14)], "#ff5a2c")
		p.poly([(15, 9), (20, 17), (19, 24), (11, 24), (9, 18), (13, 18)], "#ffb03a")
		p.poly([(15, 16), (17, 21), (15, 25), (12, 22)], "#fff0a0")
	elif key == "su":  # bardak
		p.inked([(6, 5), (24, 5), (21, 28), (9, 28)], WHITE)
		p.poly([(8, 11), (22, 11), (20, 26), (10, 26)], "#4aa8ff")
		p.rect(10, 13, 2, 9, "#c8ecff"); p.line([(18, 12), (23, 0)], INK, 3); p.line([(18, 12), (23, 0)], "#ff6a5a", 1)
	elif key == "kriz":  # dönen gözler
		p.disc(15, 15, 13.5, INK); p.disc(15, 15, 12, "#ffd23f")
		for x in (10, 20):
			p.disc(x, 12, 4.6, WHITE); p.d.arc((x - 4, 8, x + 4, 16), 0, 290, fill="#ff4f9a", width=1); p.d.arc((x - 2, 10, x + 2, 14), 90, 380, fill="#ff4f9a", width=1)
		p.poly([(8, 19), (22, 19), (19, 25), (11, 25)], INK); p.rect(12, 22, 6, 3, "#ff6a8a")
	elif key == "bagim":  # kancalı kalp
		p.disc(10, 11, 7.4, INK); p.disc(20, 11, 7.4, INK); p.poly([(2, 13), (28, 13), (15, 28)], INK)
		p.disc(10, 11, 5.8, "#ff5f8f"); p.disc(20, 11, 5.8, "#ff5f8f"); p.poly([(5, 14), (25, 14), (15, 25)], "#ff5f8f")
		p.line([(15, 0), (15, 15)], INK, 4); p.line([(15, 0), (15, 15)], STEEL, 2); p.d.arc((10, 10, 20, 20), 0, 200, fill=INK, width=4); p.d.arc((11, 11, 19, 19), 0, 200, fill=STEEL, width=2)
	else:  # turşu
		p.inked([(9, 3), (18, 2), (24, 10), (23, 22), (16, 28), (8, 24), (5, 13)], "#6fae3a")
		for x, y in ((11, 7), (17, 6), (20, 13), (9, 14), (18, 21), (11, 21)):
			p.rect(x, y, 2, 2, "#a8dc6a")
		p.eyes(10, 12, 6); p.rect(13, 18, 5, 1, INK)
	return p.im


def twice(tat):
	p = Pad()
	taste(p, tat, 10, 11, .85)
	taste(p, tat, 19, 18, .95)
	return p.im


def dish(kind):
	p = Pad()
	p.d.ellipse((1, 14, 29, 28), fill=INK); p.d.ellipse((2, 15, 28, 26), fill="#eef2f6"); p.d.ellipse((6, 16, 24, 24), fill="#cfd8e4")
	if kind == "dort":
		for i, tat in enumerate(KEYS):
			p.disc(8 + i * 4.7, 15 - (i % 2) * 5, 4.4, INK); p.disc(8 + i * 4.7, 15 - (i % 2) * 5, 3.3, TATS[tat])
	elif kind == "saf":
		for i in range(4):
			p.rect(7, 16 - i * 4, 16, 5, INK); p.rect(8, 17 - i * 4, 14, 3, TATS["tatli"]); p.rect(9, 17 - i * 4, 5, 1, WHITE)
	else:
		for i, c in enumerate(["#ff5a3c", "#ffb03a", "#b8e04a", "#8fd8ff", "#ff8fd0"]):
			p.d.pieslice((4 + i * 2, 2 + i * 2, 26 - i * 2, 36 - i * 2), 180, 360, fill=INK if i == 0 else c)
			p.d.pieslice((5 + i * 2, 3 + i * 2, 25 - i * 2, 35 - i * 2), 180, 360, fill=c)
		p.disc(15, 18, 2.6, WHITE)
		p.inked([(10, 5), (9, 0), (13, 2), (15, -1), (17, 2), (21, 0), (20, 5)], GOLD)
	return p.im


def fan_wheel(p, x, y, r, c):
	p.disc(x, y, r + 1, INK); p.disc(x, y, r, "#2f3546")
	for i in range(5):
		a = i * math.tau / 5
		p.poly([(x, y), (x + math.cos(a) * r, y + math.sin(a) * r), (x + math.cos(a + .7) * r, y + math.sin(a + .7) * r)], c)
	p.disc(x, y, max(1.2, r * .25), WHITE)


def tool(kind, evo):
	p = Pad()
	if kind == "kart":  # ekran kartında tost
		if evo:
			for i in range(3):
				p.rect(2, 9 + i * 7, 26, 6, INK); p.rect(3, 10 + i * 7, 24, 4, "#3a4258")
				for x in (7, 15, 23):
					fan_wheel(p, x, 11.5 + i * 7, 2, "#ff7a3c")
			p.rect(4, 14, 22, 1, "#ff5a2c"); p.rect(4, 21, 22, 1, "#ff5a2c")
		else:
			p.rect(8, 3, 14, 12, INK); p.rect(9, 4, 12, 10, BUN); p.rect(11, 6, 8, 6, "#f4cf8a")
			p.rect(2, 13, 26, 13, INK); p.rect(3, 14, 24, 11, "#3a4258"); p.rect(3, 24, 24, 1, "#5fd46a")
			fan_wheel(p, 9, 19, 4, "#ff7a3c"); fan_wheel(p, 20, 19, 4, "#ff7a3c")
			p.rect(6, 26, 14, 2, GOLD)
	elif kind == "tup":  # yangın tüpü
		p.rect(9, 9, 13, 20, INK); p.rect(10, 10, 11, 18, "#e2483d"); p.rect(11, 11, 2, 15, "#ff9a86"); p.rect(11, 16, 9, 7, WHITE)
		p.poly([(15, 16), (18, 20), (16, 22), (13, 21)], "#ff5a3c")
		p.rect(13, 5, 5, 5, INK); p.rect(14, 6, 3, 3, STEEL); p.line([(17, 6), (24, 5), (25, 12)], INK, 3); p.line([(12, 6), (7, 3)], INK, 3)
		if evo:
			p.inked([(25, 9), (29, 13), (29, 20), (25, 24), (23, 17)], "#ff7a2c"); p.rect(25, 15, 2, 5, "#fff0a0")
			p.eyes(11, 11, 5, "#fff0a0"); p.rect(12, 24, 2, 3, WHITE); p.rect(17, 24, 2, 3, WHITE)
	elif kind == "kavanoz":  # çerez kavanozu
		p.rect(5, 8, 20, 21, INK); p.rect(6, 9, 18, 19, GLASS)
		for x, y in ((10, 24), (16, 25), (21, 23), (12, 18), (18, 18)) + (((9, 13), (15, 12), (21, 13)) if evo else ()):
			p.disc(x, y, 3.6, INK); p.disc(x, y, 2.7, BUN if not evo else GOLD); p.rect(x - 1, y - 1, 1, 1, INK); p.rect(x + 1, y + 1, 1, 1, INK)
		p.rect(7, 10, 2, 15, WHITE); p.rect(4, 5, 22, 5, INK); p.rect(5, 6, 20, 3, "#ff8fd0" if not evo else GOLD)
	elif kind == "fan":  # pamuk şeker fanı
		puff = ((8, 9), (15, 6), (22, 9), (24, 16), (20, 22), (10, 22), (6, 16)) if evo else ((9, 9), (15, 6), (21, 9))
		for x, y in puff:
			p.disc(x, y, 6, INK)
		if not evo:
			p.rect(4, 9, 22, 20, INK); p.rect(5, 10, 20, 18, STEEL_DARK)
		fan_wheel(p, 15, 18 if not evo else 15, 7.5, "#ffd0ea")
		for x, y in puff:
			if evo and 9 < x < 21:
				continue
			p.disc(x, y, 4.8, "#ff9fd8"); p.rect(int(x) - 2, int(y) - 2, 2, 1, WHITE)
		if evo:
			p.line([(15, 23), (15, 29)], INK, 5); p.line([(15, 23), (15, 29)], WHITE, 3)
	elif kind == "blender":
		p.inked([(7, 3), (23, 3), (20, 19), (10, 19)], GLASS); p.poly([(8, 8), (22, 8), (20, 18), (10, 18)], TATS["eksi"])
		p.rect(9, 4, 2, 9, WHITE); p.rect(6, 1, 18, 3, INK); p.rect(7, 19, 16, 10, INK); p.rect(8, 20, 14, 8, "#4a5470")
		p.rect(10, 23, 3, 3, "#ff5a3c"); p.rect(15, 23, 5, 1, STEEL); p.rect(15, 25, 5, 1, STEEL)
		if evo:
			for w in (5, 3):
				p.d.ellipse((8, 9, 15, 16), outline=INK if w == 5 else WHITE, width=w // 2); p.d.ellipse((14, 9, 21, 16), outline=INK if w == 5 else WHITE, width=w // 2)
	elif kind == "fare":  # limondan fare
		p.line([(15, 7), (13, 3), (18, 1)], INK, 3); p.line([(15, 7), (13, 3), (18, 1)], STEEL, 1)
		p.d.ellipse((5, 6, 25, 29), fill=INK); p.d.ellipse((6, 7, 24, 28), fill="#d8e84a"); p.d.ellipse((8, 9, 15, 17), fill="#f2ff9a")
		p.line([(15, 7), (15, 16)], INK, 1); p.line([(6, 16), (24, 16)], INK, 1); p.rect(14, 10, 3, 5, INK); p.rect(15, 11, 1, 3, "#ff5a3c")
		if evo:
			for x, y in ((8, 19), (13, 19), (18, 19), (8, 23), (13, 23), (18, 23)):
				p.rect(x, y, 4, 3, INK); p.rect(x + 1, y + 1, 2, 1, "#ff5a3c")
		else:
			p.eyes(10, 19, 6)
	elif kind == "buzluk":
		p.rect(6, 4, 18, 25, INK); p.rect(7, 5, 16, 23, "#d5ecfa"); p.rect(7, 13, 16, 1, INK); p.rect(20, 7, 2, 4, STEEL_DARK); p.rect(20, 16, 2, 6, STEEL_DARK)
		p.rect(8, 6, 2, 6, WHITE)
		if evo:
			for x, h in ((6, 6), (11, 9), (16, 5), (21, 8)):
				p.inked([(x - 1, 14), (x + 4, 14), (x + 1, 14 + h)], "#8fd8ff")
			p.inked([(2, 29), (6, 21), (10, 29)], "#8fd8ff"); p.inked([(20, 29), (25, 19), (29, 29)], "#8fd8ff")
		else:
			p.line([(13, 17), (13, 25)], "#4aa8ff", 1); p.line([(9, 19), (17, 23)], "#4aa8ff", 1); p.line([(17, 19), (9, 23)], "#4aa8ff", 1)
	else:  # fiş yazıcısı
		p.rect(8, 1 if evo else 3, 14, 14, INK); p.rect(9, 2 if evo else 4, 12, 13, WHITE)
		for y in (5, 8, 11):
			p.rect(11, y, 8 - (y % 2) * 3, 1, "#8a94a8")
		p.rect(3, 13, 24, 14, INK); p.rect(4, 14, 22, 12, STEEL); p.rect(4, 22, 22, 4, STEEL_DARK); p.rect(7, 15, 16, 2, INK); p.rect(21, 19, 3, 2, "#5fd46a")
		if evo:
			for x, y in ((0, 18), (22, 20), (11, 23)):
				p.rect(x, y, 8, 9, INK); p.rect(x + 1, y + 1, 6, 7, WHITE); p.rect(x + 2, y + 3, 4, 1, "#8a94a8"); p.rect(x + 2, y + 5, 3, 1, "#ff5a3c")
	if evo:
		p.crown() if kind not in ("tup", "blender", "yazici") else p.inked([(1, 9), (0, 2), (4, 5), (6, 1), (8, 5), (12, 2), (11, 9)], GOLD)
	return p.im


def fused(a, b):
	p = Pad()
	p.rect(1, 4, 28, 25, GOLD); p.rect(2, 5, 26, 23, INK)
	p.rect(3, 6, 12, 21, dark(TATS[a], .45)); p.rect(15, 6, 12, 21, dark(TATS[b], .45))
	key = a + "+" + b
	if key == "aci+tatli":  # çikolata volkanı
		p.inked([(3, 28), (11, 12), (19, 12), (27, 28)], "#6a3a26"); p.poly([(11, 12), (19, 12), (21, 18), (17, 16), (15, 23), (12, 16), (9, 19)], "#ff8a3c")
		for x, y in ((9, 6), (15, 3), (21, 6)):
			p.disc(x, y, 3, INK); p.disc(x, y, 2, "#ff8fd0" if x != 15 else "#ff5a3c")
	elif key == "aci+eksi":  # mikrodalga
		p.rect(2, 7, 26, 19, INK); p.rect(3, 8, 24, 17, STEEL); p.rect(5, 10, 14, 13, INK); p.rect(6, 11, 12, 11, "#ffd23f")
		p.disc(12, 17, 4, INK); p.disc(12, 17, 3, TATS["eksi"]); p.eyes(9, 15, 4)
		for y in (11, 15, 19):
			p.rect(22, y, 3, 2, "#ff5a3c")
	elif key == "aci+tuzlu":  # şarjlı tuzluk
		p.inked([(9, 11), (21, 11), (24, 28), (6, 28)], "#dff2ff"); p.d.pieslice((8, 3, 22, 19), 180, 360, fill=INK); p.d.pieslice((9, 4, 21, 18), 180, 360, fill=STEEL)
		for x in (12, 15, 18):
			p.rect(x, 7, 1, 2, INK)
		p.poly([(17, 12), (9, 21), (14, 21), (12, 28), (21, 18), (16, 18)], INK); p.poly([(16, 14), (11, 20), (16, 20), (14, 25), (19, 19), (15, 19)], "#ff7a3c")
	elif key == "tatli+eksi":  # jöle trambolin
		p.inked([(4, 27), (6, 14), (12, 8), (18, 8), (24, 14), (26, 27)], "#a8f07a"); p.rect(8, 14, 3, 7, "#e8ffd0"); p.eyes(12, 15, 5); p.rect(14, 21, 4, 2, INK)
		p.d.ellipse((7, 1, 23, 7), fill=INK); p.d.ellipse((8, 2, 22, 6), fill=WHITE); p.rect(6, 25, 19, 2, "#ff8fd0")
	elif key == "tatli+tuzlu":  # mısır.zip
		p.inked([(6, 12), (24, 12), (22, 28), (8, 28)], WHITE)
		for x in (8, 14, 20):
			p.rect(x, 13, 3, 14, "#ff6a9a")
		p.rect(14, 13, 2, 14, INK); p.rect(13, 19, 4, 4, GOLD)
		for x, y in ((8, 9), (14, 7), (20, 9), (11, 4), (18, 3)):
			p.disc(x, y, 3.8, INK); p.disc(x, y, 2.8, "#fff2c0"); p.rect(x, y, 1, 1, "#ffc83a")
	else:  # turşu mührü
		p.rect(11, 3, 8, 13, INK); p.inked([(11, 4), (15, 1), (19, 4), (19, 14), (11, 14)], "#6fae3a"); p.rect(13, 6, 2, 2, "#a8dc6a"); p.eyes(12, 8, 4)
		p.rect(5, 15, 20, 7, INK); p.rect(6, 16, 18, 5, "#8a5a3a"); p.rect(4, 24, 22, 4, WHITE); p.rect(6, 25, 18, 2, "#e2483d")
	return p.im


def last(kind):
	p = Pad()
	if kind == "sef":  # yapay şef
		p.disc(9, 7, 5.5, INK); p.disc(21, 7, 5.5, INK); p.disc(15, 5, 6, INK); p.disc(9, 7, 4.3, WHITE); p.disc(21, 7, 4.3, WHITE); p.disc(15, 5, 4.8, WHITE)
		p.rect(7, 9, 16, 4, INK); p.rect(8, 9, 14, 3, WHITE)
		p.rect(4, 12, 22, 14, INK); p.rect(5, 13, 20, 12, "#4a5a86"); p.rect(7, 15, 16, 7, INK)
		p.rect(9, 16, 4, 4, "#7dff8a"); p.rect(17, 16, 4, 4, "#ff5a3c"); p.rect(11, 22, 8, 1, "#7dff8a")
		for i, tat in enumerate(KEYS):
			p.rect(5 + i * 5, 26, 5, 3, INK); p.rect(6 + i * 5, 26, 3, 2, TATS[tat])
	elif kind == "yanardag":
		p.rect(2, 12, 26, 17, INK); p.rect(3, 13, 24, 15, "#8a3a2c"); p.rect(7, 16, 16, 9, INK); p.rect(8, 17, 14, 7, "#ff7a2c"); p.rect(10, 20, 10, 4, "#ffe07a")
		p.inked([(7, 12), (11, 5), (19, 5), (23, 12)], "#6a3a26")
		for x, y, c in ((9, 3, "#ff8fd0"), (15, 2, "#ff5a2c"), (21, 3, "#ffb03a")):
			p.disc(x, y, 2.8, INK); p.disc(x, y, 1.9, c)
		p.rect(5, 26, 20, 1, GOLD)
	else:  # kara buzdolabı
		p.rect(5, 1, 20, 28, INK); p.rect(6, 2, 18, 26, "#2c2440"); p.rect(8, 4, 14, 22, "#0a0510")
		for r, c in ((7, "#5a3a9a"), (5, "#8fd8ff"), (3, "#d8f0ff")):
			p.d.ellipse((15 - r, 15 - r * 1.3, 15 + r, 15 + r * 1.3), outline=c)
		p.disc(15, 15, 1.6, WHITE); p.rect(23, 10, 3, 8, STEEL); p.rect(6, 2, 18, 1, "#7a6aa8")
		for x, y in ((3, 6), (27, 22), (2, 24)):
			p.rect(x, y, 2, 2, "#8fd8ff")
	return p.im


TOOLS = ["kart", "tup", "kavanoz", "fan", "blender", "fare", "buzluk", "yazici"]
PAIRS = [("aci", "tatli"), ("aci", "eksi"), ("aci", "tuzlu"), ("tatli", "eksi"), ("tatli", "tuzlu"), ("eksi", "tuzlu")]
FLAVORS = ["karamel", "yangin", "su", "kriz", "bagim", "tursu"]

if __name__ == "__main__":
	one = strip([lone(t) for t in KEYS] + [flavor(f) for f in FLAVORS] + [twice(t) for t in KEYS] + [dish(d) for d in ("dort", "saf", "hepsi")], "bufe_tat")
	two = strip([tool(k, False) for k in TOOLS] + [tool(k, True) for k in TOOLS] + [fused(*p) for p in PAIRS] + [last(k) for k in ("sef", "yanardag", "dolap")], "bufe_alet")
	if len(sys.argv) > 1:
		out = Image.new("RGBA", (N * 13, N * 4), "#5a3a34")
		for i in range(17):
			out.alpha_composite(one.crop((i * N, 0, i * N + N, N)), (i % 13 * N, i // 13 * N))
		for i in range(25):
			out.alpha_composite(two.crop((i * N, 0, i * N + N, N)), (i % 13 * N, (2 + i // 13) * N))
		out.resize((out.width * 4, out.height * 4), 0).save(sys.argv[1])
