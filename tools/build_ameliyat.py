"""14. kat ÇİFT TIK AMELİYATI resimleri • python -X utf8 tools/build_ameliyat.py [ic|yuz|organ|esya|simge|sey|önizleme.png]

am_ic: 6 hastanın içi + Disket'in içi, 640x338.   am_yuz: 7 hasta x (uyur, şaşkın, mutlu), 96x96.
am_organ: 4 organ x (durur, çalışır, evrimleşmiş), sonra 6 asistan, 96x96.   am_esya: 14 parça, 6 dert, 4 olay eşyası, 96x96.
am_simge: 27 simge 64x64 (4 organ, 6 karışım, 4 çift, 4 evrim, 6 asistan, 3 son).   am_sey: işlerin görüntüsü, 12 kare 96x96.
Sıralar scripts/w3/kat/w3_kat_ameliyat.gd ve w3_ameliyat_organ.gd ile aynıdır.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, rgb, tone
from build_gulle import face, lit, orb

LUNG, HEART, GUT, EYE = "#ff9fc0", "#f0485a", "#a8d84a", "#7fd0ff"
TINT = (LUNG, HEART, GUT, EYE)
STEEL = "#b8c4d8"
CX, CY, RX, RY = 167, 87, 118, 67


def oval(k=1.0, n=72):
	"""Karın boşluğunun kenarı: köşesi yuvarlak dörtgen (kattaki f = |x|^4 + |y|^4 ile aynı)."""
	dots = []
	for i in range(n):
		t = i / n * math.tau; c, s = math.cos(t), math.sin(t); r = (abs(c) ** 4 + abs(s) ** 4) ** -.25
		dots.append((CX + c * r * RX * k, CY + s * r * RY * k))
	return dots


# hastanın teni, içinin iki rengi, örtü
SKIN = (("#f2b98f", "#f08fa0", "#d86a88", "#4fb8a8"), ("#f0a04a", "#ffb0b8", "#e08a98", "#6a8fd8"), ("#d8a860", "#f4dc8c", "#dcb860", "#8a6fc8"), ("#a8b4c8", "#4a5a88", "#38446c", "#e08a5a"), ("#ffc8b0", "#ffd0e0", "#f0a8c8", "#5fb0e0"), ("#8fd86a", "#6fc8b0", "#4aa090", "#b86ab0"), ("#3a5ac8", "#2c3a78", "#222c60", "#c84a6a"))


def ic(n):
	p = Pen(320, 169); d = p.d; r = random.Random(n + 9); skin, a, b, cloth = SKIN[n]
	p.flat(0, 0, 320, 169, cloth)
	for x in range(-169, 320, 14): p.line([(x, 0), (x + 169, 169)], tone(cloth, -.08), 5)
	for y in range(6, 169, 16):
		for x in range(6 + (y // 16 % 2) * 10, 320, 20): p.flat(x, y, 2, 2, tone(cloth, .3)); p.flat(x - 1, y + 1, 4, 1, tone(cloth, .2))
	# Gövde örtünün altından görünür.
	d.polygon([(x + 3, y + 5) for x, y in oval(1.17)], fill=tone(cloth, -.4)); p.poly(oval(1.15), skin); p.poly(oval(1.12), tone(skin, .22), None); p.poly(oval(1.09), skin, None)
	p.poly(oval(1.03), INK); p.poly(oval(1.0), tone(b, -.35), None); p.poly(oval(.965), b, None); p.poly(oval(.9), a, None)
	inside = Image.new("L", p.im.size); ImageDraw.Draw(inside).polygon(oval(.9), fill=255)
	art = Pen(320, 169); q = art.d; dark = tone(a, -.13); pale = tone(a, .3)
	if n == 0:  # müdür: kravatlı kaburga, dosya çekmecesi
		for i in range(5):
			for s in (-1, 1): q.arc((CX - 66 if s < 0 else CX + 2, 26 + i * 24, CX - 2 if s < 0 else CX + 66, 58 + i * 24), 200 if s < 0 else 250, 290 if s < 0 else 340, fill=pale, width=5)
		art.poly([(CX - 5, 20), (CX + 5, 20), (CX + 9, 118), (CX, 134), (CX - 9, 118)], dark, None)
		for i in range(5): art.poly([(CX - 8, 34 + i * 20), (CX + 8, 28 + i * 20), (CX + 8, 34 + i * 20), (CX - 8, 40 + i * 20)], tone(a, -.25), None)
	elif n == 1:  # kedi: yün yumağı ve balık kılçığı
		for x, y, k in ((92, 56, 15), (246, 120, 19), (226, 48, 12), (104, 124, 13)):
			art.ball(x, y, k, k, dark, None); [q.arc((x - k + i * 3, y - k + i, x + k - i, y + k - i * 3), 20 * i, 170 + 30 * i, fill=pale) for i in range(5)]
		art.line([(140, 88), (196, 88)], pale, 3); [art.line([(x, 78), (x + 3, 98)], pale, 2) for x in range(148, 188, 9)]; art.poly([(196, 78), (212, 88), (196, 98)], pale, None)
	elif n == 2:  # patates: içi yine patates
		for _ in range(34): x, y, k = r.randrange(60, 276), r.randrange(24, 150), r.randrange(4, 12); art.ball(x, y, k, k * .7, dark, None); art.ball(x - 1, y - 1, k * .5, k * .3, pale, None)
		face(art, CX, 74, 12, 6, 0, 0); q.arc((CX - 10, 84, CX + 10, 98), 20, 160, fill=tone(a, -.5), width=2)
	elif n == 3:  # süpürge robotu: dişli ve kablo
		for x, y, k in ((96, 54, 21), (238, 118, 25), (232, 48, 14), (116, 124, 15), (168, 88, 18)):
			for t in range(10): c, s = math.cos(t * .628), math.sin(t * .628); art.line([(x, y), (x + c * (k + 5), y + s * (k + 5))], pale, 5)
			art.ball(x, y, k, k, pale, None); art.ball(x, y, k * .72, k * .72, dark, None); art.ball(x, y, k * .3, k * .3, pale, None)
		for c, y in ((RED, 34), (GOLD, 96), ("#5fd8a0", 142)): art.line([(x, y + 6 * math.sin(x * .07)) for x in range(44, 292, 6)], tone(c, -.35), 3)
	elif n == 4:  # dev bebek: küpler, yıldızlar
		for x, y, c in ((88, 50, "#ffe08a"), (242, 56, "#a8d8ff"), (110, 124, "#b8f0b0"), (232, 126, "#ffc0a0"), (168, 86, "#d8c0ff")): art.box(x - 13, y - 13, 26, 26, tone(c, -.06), 3, dark); art.ball(x, y, 6, 6, tone(c, .5), None); art.flat(x - 10, y - 10, 20, 2, WHITE)
		for _ in range(26): x, y = r.randrange(56, 280), r.randrange(24, 150); art.flat(x - 2, y, 5, 1, WHITE); art.flat(x, y - 2, 1, 5, WHITE)
	elif n == 5:  # bataklık canavarı: içi akvaryum
		for i in range(9): x = 62 + i * 27; art.line([(x + 5 * math.sin(k * .8 + i), 154 - k * 8) for k in range(5 + i * 3 % 5)], tone(a, -.3), 4)
		for _ in range(22): x, y, k = r.randrange(56, 280), r.randrange(24, 140), r.randrange(2, 7); art.ball(x, y, k, k, None, pale)
		for x, y in ((112, 60), (222, 96)): art.ball(x, y, 11, 6, pale, None); art.poly([(x - 9, y), (x - 17, y - 6), (x - 17, y + 6)], pale, None); art.flat(x + 5, y - 2, 2, 2, INK)
	else:  # Disket'in içi: devre
		for i in range(26):
			x, y = r.randrange(5, 28) * 10, r.randrange(2, 15) * 10; k = r.choice((-1, 1)); art.line([(x, y), (x + 20 * k, y), (x + 30 * k, y + 10), (x + 30 * k, y + 30)], pale if i % 3 else "#4f8ff0", 2); art.ball(x, y, 3, 3, GOLD if i % 4 == 0 else pale, None)
		art.box(CX - 24, 66, 48, 40, dark, 3, pale); [art.flat(CX - 30 + 54 * (i % 2), 71 + i // 2 * 8, 6, 3, pale) for i in range(8)]; face(art, CX, 82, 8, 5, 0, 0); art.d.arc((CX - 6, 90, CX + 6, 100), 200, 340, fill=pale, width=2)
	p.im.paste(art.im, (0, 0), Image.composite(art.im.getchannel("A"), Image.new("L", p.im.size), inside))
	# Kenardaki mandallar.
	for t in (.5, 1.1, 2.05, 2.65, 3.65, 4.25, 5.2, 5.8):
		c, s = math.cos(t), math.sin(t); k = (abs(c) ** 4 + abs(s) ** 4) ** -.25; x, y = CX + c * k * RX * 1.07, CY + s * k * RY * 1.09; p.box(int(x) - 5, int(y) - 4, 11, 8, STEEL, 2); p.flat(int(x) - 3, int(y) - 2, 7, 1, WHITE)
	return p.im.resize((640, 338), 0)


def yuz(n):
	who, mood = n // 3, n % 3; p = Pen(); d = p.d; skin = SKIN[who][0]
	def look(x, y, gap, r):
		if mood == 0: [d.arc((x + s * gap - r, y - r, x + s * gap + r, y + r), 10, 170, fill=INK, width=2) for s in (-1, 1)]
		elif mood == 1: p.eye(x - gap, y, r + 1); p.eye(x + gap, y, r + 1); p.ball(x, y + r + 8, 4, 4, "#7a1f3c")
		else: [d.arc((x + s * gap - r, y - r + 2, x + s * gap + r, y + r + 2), 190, 350, fill=INK, width=2) for s in (-1, 1)]; d.pieslice((x - 7, y + r - 1, x + 7, y + r + 11), 0, 180, fill="#7a1f3c", outline=INK); p.flat(x - 5, y + r + 5, 10, 2, WHITE)
	if who == 0: orb(p, 24, 24, 18, 19, skin); p.poly([(5, 20), (8, 6), (24, 2), (40, 6), (43, 20), (36, 12), (12, 12)], "#6a4a3a"); [p.box(x, 27, 5, 8, skin, 2) for x in (2, 41)]; look(24, 22, 7, 4); p.poly([(20, 43), (28, 43), (26, 47), (22, 47)], RED); p.flat(17, 28, 14, 3, "#6a4a3a")
	elif who == 1:
		for x, s in ((13, 11), (34, 12)):
			p.poly([(x - 10, 18), (x - 8, 4), (x - 1, 12)], skin); p.poly([(x + 10, 18), (x + 8, 4), (x + 1, 12)], skin); orb(p, x, 23, s, s, skin); [p.line([(x - 12, 26 + i * 3), (x - 5, 26 + i)], INK) for i in range(2)]; [p.flat(x - 3 + i * 3, 12, 1, 4, tone(skin, -.4)) for i in range(3)]; look(x, 21, 4, 3)
		p.box(9, 36, 30, 10, skin, 4); p.box(12, 35, 24, 4, RED, 1); p.ball(24, 40, 3, 3, GOLD)
	elif who == 2: p.poly([(8, 12), (22, 3), (38, 7), (45, 24), (39, 41), (22, 46), (6, 38), (3, 22)], skin); [p.ball(x, y, 2, 1, tone(skin, -.4), None) for x, y in ((11, 16), (36, 13), (39, 33), (12, 37), (27, 42))]; p.line([(24, 4), (26, -1)], "#5fb85a", 2); look(24, 21, 8, 4)
	elif who == 3: p.ball(24, 26, 21, 19, "#6a7690"); orb(p, 24, 23, 21, 18, skin); p.box(15, 5, 18, 7, RED, 2); p.ball(24, 8, 2, 2, GOLD); p.box(8, 14, 32, 22, "#2c3a5a", 5); look(24, 21, 8, 4); [p.line([(x, 42), (x + 2, 47)], INK, 2) for x in (10, 17, 30, 37)]
	elif who == 4: orb(p, 24, 25, 21, 20, skin); d.arc((19, -1, 30, 11), 90, 340, fill="#8a5a3a", width=2); [p.ball(x, 31, 4, 3, "#ff9fa8", None) for x in (9, 39)]; look(24, 23, 9, 4); p.box(17, 38, 14, 7, "#7fd0ff", 3) if mood == 0 else None
	elif who == 5: orb(p, 24, 27, 20, 18, skin); [p.line([(x, 12), (x + s, 3)], INK, 4) or p.line([(x, 12), (x + s, 3)], skin, 2) or p.ball(x + s, 4, 5, 5, skin) or p.eye(x + s, 4, 3) for x, s in ((14, -3), (34, 3))]; look(24, 25, 8, 4); [p.poly([(x, 42), (x + 4, 42), (x + 2, 46)], WHITE) for x in (15, 29)]; p.poly([(2, 24), (-2, 34), (8, 32)], "#4aa090")
	else: lit(p, 5, 4, 38, 40, skin, 3); p.box(14, 5, 20, 12, STEEL, 1); p.flat(26, 7, 5, 8, INK); p.box(10, 20, 28, 20, WHITE, 1); look(24, 26, 7, 4)
	if mood == 0: [p.line([(38 + i * 4, 10 - i * 4), (42 + i * 3, 10 - i * 4), (38 + i * 4, 14 - i * 4), (42 + i * 3, 14 - i * 4)], WHITE) for i in range(2)]
	return p.out()


def organ(n):
	p = Pen(); d = p.d
	if n >= 12: return asistan(n - 12)
	what, st = n // 3, n % 3; on, evo = st == 1, st == 2; c = TINT[what]; m = 2 if on else 1
	if what == 0:
		c = "#c88fff" if evo else c; g = 3 if on else 0
		p.box(21, 1, 7, 15, "#ffe0e8", 3); [p.flat(22, y, 5, 1, tone(LUNG, -.3)) for y in (4, 8, 12)]
		for s in (-1, 1): x = 24 + s * (11 + g // 2); p.ball(x, 28, 10 + g, 16 + g // 2, c); d.arc((x - 8, 14, x + 8, 42), 190, 270, fill=WHITE, width=2); p.line([(24, 15), (24 + s * 6, 22)], tone(c, -.35), 2); [p.line([(x, y), (x + s * 5, y + 4)], tone(c, -.2)) for y in (36, 39)]
		face(p, 24, 26, 9, 4, 0, m)
		if evo: [p.line([(24 + s * 14, 6 + i * 3), (24 + s * 22, 3 + i * 3)], WHITE, 2) for s in (-1, 1) for i in range(2)]; p.poly([(12, 44), (24, 40), (36, 44), (24, 48)], GOLD)
	elif what == 1:
		c = "#ff7a2c" if evo else c; g = 3 if on else 0
		p.box(14, 1, 7, 13, "#5f8ff0", 2); p.box(26, 0, 8, 13, tone(c, -.15), 2)
		for q, col in ((0, INK), (-1, c)): p.ball(15, 20, 12 + g + q, 11 + g + q, col, None); p.ball(33, 20, 12 + g + q, 11 + g + q, col, None); p.poly([(3 - g - q, 24), (45 + g + q, 24), (24, 47 + q)], col, None)
		p.flat(8, 14, 6, 3, WHITE); p.flat(7, 18, 3, 3, WHITE); face(p, 24, 22, 7, 4, 0, m)
		if evo: [p.box(x, 34, 6, 10, STEEL, 1) for x in (6, 36)]; p.poly([(9, 44), (6, 48), (12, 48)], "#ffe27a"); p.poly([(39, 44), (36, 48), (42, 48)], "#ffe27a")
	elif what == 2:
		c = "#7a4ab8" if evo else c
		p.box(27, 0, 8, 14, c, 2); p.ball(25, 26, 19, 16, c); p.ball(13, 35, 10, 9, c); p.poly([(12, 28), (30, 26), (24, 42)], c, None); d.arc((9, 13, 41, 40), 190, 260, fill=WHITE, width=2); p.line([(6, 40), (1, 46)], INK, 5); p.line([(6, 40), (1, 46)], c, 3)
		if on: p.eye(18, 18, 4); p.eye(32, 18, 4); p.ball(25, 31, 11, 8, "#5a1f3c"); [p.poly([(x, 24), (x + 5, 24), (x + 2, 28)], WHITE, None) for x in (17, 23, 29)]
		else: face(p, 25, 23, 8, 4, 0, 1)
		if evo: [p.ball(x, y, 2, 2, "#ffd0ff", None) for x, y in ((12, 30), (38, 32), (30, 38), (20, 38))]; d.arc((14, 28, 36, 40), 10, 170, fill=GOLD, width=2)
	else:
		p.line([(24, 30), (18, 40), (26, 46)], INK, 6); p.line([(24, 30), (18, 40), (26, 46)], "#ff8fa8", 3); orb(p, 24, 21, 19, 19, WHITE); [p.line([(24 + math.cos(t) * 18, 21 + math.sin(t) * 18), (24 + math.cos(t + .2) * 13, 21 + math.sin(t + .2) * 13)], "#ff9fb0") for t in (.4, 1.2, 2.4, 3.6, 5.2)]
		k = 12 if on else 10; p.ball(24, 21, k, k, "#ff4f5a" if evo else EYE); p.ball(24, 21, k - 5, k - 5, INK, None); p.ball(20, 17, 3, 3, WHITE, None)
		if evo: [p.line([(24 + math.cos(t) * 19, 21 + math.sin(t) * 19), (24 + math.cos(t) * 24, 21 + math.sin(t) * 24)], RED, 3) for t in [i * math.pi / 4 for i in range(8)]]
		elif not on: d.pieslice((5, 2, 43, 40), 200, 340, fill="#ffc8b0", outline=INK)
	return p.out()


PAIRS = ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3))


def mini(what, st=0, size=30): return organ(what * 3 + st).resize((size, size), Image.BOX)


def dikis(p, y0, y1, x):
	for y in range(y0, y1, 5): p.line([(x - 3, y), (x + 3, y + 3)], INK, 3); p.line([(x - 3, y), (x + 3, y + 3)], WHITE, 1)


def asistan(k):
	"""Kaynaşmış iki organ: hemşire önlüğü, iki bacak."""
	a, b = PAIRS[k]; p = Pen()
	[p.line([(x, 36), (x, 44)], INK, 4) or p.box(x - 4, 43, 9, 5, RED, 2) for x in (17, 31)]
	left, right = mini(a, 1, 32), mini(b, 1, 32); p.im.paste(left, (0, 8), left); p.im.paste(right, (17, 8), right); p.d = ImageDraw.Draw(p.im)
	dikis(p, 14, 38, 24); p.box(13, 0, 22, 9, WHITE, 2); p.flat(22, 1, 4, 7, RED); p.flat(20, 3, 8, 3, RED)
	return p.out()


def esya(n):
	p = Pen(); d = p.d
	if n == 0: lit(p, 9, 13, 24, 22, WHITE, 4); p.box(33, 17, 9, 4, STEEL); p.box(33, 27, 9, 4, STEEL); p.line([(9, 24), (3, 28), (5, 38), (12, 44)], INK, 3); face(p, 20, 22, 5, 3, 0, 1)
	elif n == 1: lit(p, 7, 7, 34, 34, "#4f8ff0", 2); p.box(15, 8, 18, 11, STEEL, 1); p.flat(26, 10, 4, 7, INK); p.box(12, 24, 24, 16, WHITE, 1); face(p, 24, 29, 5, 3, 0, 0)
	elif n == 2: p.poly([(9, 15), (24, 8), (39, 14), (43, 28), (34, 40), (16, 41), (5, 30)], "#d8a860"); [p.ball(x, y, 2, 1, "#8a6030", None) for x, y in ((14, 20), (36, 21), (30, 36), (12, 32))]; face(p, 24, 23, 6, 3, 0, 1)
	elif n == 3: p.ball(15, 17, 11, 11, GOLD); p.ball(15, 17, 5, 5, INK); p.box(24, 14, 21, 6, GOLD, 1); p.box(34, 19, 4, 8, GOLD); p.box(40, 19, 4, 6, GOLD); p.flat(9, 11, 6, 2, WHITE)
	elif n == 4: lit(p, 3, 11, 42, 27, "#ff7a5a", 3); p.box(8, 15, 32, 12, WHITE, 2); p.ball(16, 21, 4, 4, INK); p.ball(32, 21, 4, 4, INK); p.eye(16, 21, 2); p.eye(32, 21, 2); p.poly([(12, 37), (15, 31), (33, 31), (36, 37)], tone(RED, -.3))
	elif n == 5: orb(p, 21, 30, 18, 12, GOLD); orb(p, 30, 16, 10, 10, GOLD); p.poly([(38, 14), (47, 16), (38, 21)], "#ff8a2c"); p.eye(32, 14, 3, 1); p.poly([(6, 26), (1, 18), (12, 21)], GOLD); d.arc((12, 24, 28, 36), 10, 170, fill=tone(GOLD, -.4), width=2)
	elif n == 6: lit(p, 14, 15, 20, 29, "#5fd0a0", 4); p.box(17, 4, 14, 12, STEEL); p.flat(20, 8, 3, 3, INK); p.flat(25, 8, 3, 3, INK); face(p, 24, 26, 5, 3, 0, 1)
	elif n == 7: lit(p, 7, 13, 32, 20, "#3a3a5a", 2); p.box(7, 13, 11, 20, GOLD, 1); p.box(39, 18, 4, 10, STEEL); p.poly([(28, 15), (22, 24), (27, 24), (24, 31), (33, 21), (28, 21)], "#ffe27a")
	elif n == 8: lit(p, 4, 11, 40, 27, "#fff0d0", 2); p.line([(5, 12), (24, 27), (43, 12)], INK, 2); p.ball(24, 26, 5, 5, RED); p.flat(22, 24, 3, 2, "#ff9fa8")
	elif n == 9:
		for i in range(6): p.box(5 + i * 6, 4 + abs(i - 2) * 3, 7, 24, "#ffb08a", 3)
		p.box(6, 22, 34, 20, "#ffb08a", 5); p.flat(7, 26, 32, 3, "#ffb08a"); p.box(8, 38, 30, 7, "#4fb8a8", 1); face(p, 23, 29, 6, 3, 0, 0)
	elif n == 10: p.poly([(9, 5), (14, 5), (18, 22), (30, 32), (44, 33), (43, 38), (28, 43), (13, 35), (7, 20)], "#ffe04a"); p.flat(9, 4, 5, 4, "#6a4a2a"); p.line([(14, 12), (19, 27), (32, 36)], tone("#ffe04a", -.3)); p.eye(17, 27, 3); p.eye(24, 32, 3)
	elif n == 11: lit(p, 8, 7, 32, 24, "#b85ad0", 5); lit(p, 3, 20, 10, 20, "#a04ab8", 3); lit(p, 35, 20, 10, 20, "#a04ab8", 3); lit(p, 11, 26, 26, 12, "#d07ae8", 2); [p.box(x, 39, 4, 5, "#6a4a2a") for x in (9, 35)]; p.eye(20, 17, 3); p.eye(28, 17, 3)
	elif n == 12: [p.ball(x, 7, 6, 5, GOLD) for x in (13, 35)]; [p.line([(x, 38), (x + s, 45)], INK, 3) for x, s in ((14, -4), (34, 4))]; orb(p, 24, 25, 17, 17, RED); p.ball(24, 25, 12, 12, WHITE); p.line([(24, 25), (24, 16)], INK, 2); p.line([(24, 25), (31, 28)], INK, 2)
	elif n == 13: orb(p, 24, 24, 19, 19, "#ffd23a"); p.eye(17, 19, 5); p.eye(31, 21, 3); p.line([(13, 33), (19, 30), (24, 35), (30, 30), (36, 34)], INK, 2); p.flat(35, 6, 7, 5, "#4fe0d0"); p.flat(6, 34, 6, 4, "#ff4fa0")
	elif n == 14: p.poly([(9, 8), (39, 8), (35, 42), (13, 42)], "#c8905a"); p.box(6, 4, 36, 9, "#e0b078", 3); [p.flat(x, y, 3, 2, "#8a5a30") for x, y in ((14, 18), (30, 22), (18, 36), (28, 36), (24, 16))]; face(p, 24, 24, 7, 4, 0, 0); d.arc((19, 30, 29, 38), 200, 340, fill=INK, width=2)
	elif n == 15: orb(p, 24, 20, 18, 18, "#b8f07a"); p.poly([(20, 37), (28, 37), (24, 42)], "#b8f07a"); p.line([(24, 42), (21, 47)], INK); p.flat(13, 10, 6, 4, WHITE); face(p, 24, 19, 7, 4, 0, 2)
	elif n == 16: p.poly([(6, 20), (14, 8), (26, 10), (38, 6), (43, 20), (38, 30), (42, 42), (28, 38), (18, 44), (12, 34), (3, 34)], "#ff7ac8"); p.flat(14, 13, 8, 3, WHITE); face(p, 24, 22, 7, 4, 0, 1)
	elif n == 17: p.poly([(10, 44), (10, 14), (17, 5), (31, 5), (38, 14), (38, 44), (31, 38), (24, 44), (17, 38)], "#c8d8ff"); face(p, 24, 18, 7, 5, 0, 2); p.line([(10, 32), (4, 26)], INK, 2); p.line([(38, 32), (44, 26)], INK, 2)
	elif n == 18: [p.line([(24, 24), (24 + math.cos(t) * 21, 24 + math.sin(t) * 21)], INK, 4) or p.ball(24 + math.cos(t) * 20, 24 + math.sin(t) * 20, 3, 3, "#8fe05a") for t in [i * .7854 + .3 for i in range(8)]]; orb(p, 24, 24, 14, 14, "#6fc84a"); face(p, 24, 22, 6, 4, 0, 1)
	elif n == 19: lit(p, 4, 4, 40, 40, "#a8e4ff", 5); p.poly([(8, 30), (28, 8), (34, 8), (8, 36)], WHITE, None); p.ball(18, 28, 7, 5, "#7ac0e8", None); p.box(24, 22, 11, 11, "#7ac0e8", 1, None); p.line([(30, 5), (26, 14), (33, 19)], "#6aa8d0", 2)
	elif n == 20: lit(p, 12, 3, 25, 42, GOLD, 4); p.box(15, 9, 19, 26, "#3a2a5a", 1); p.eye(20, 19, 3); p.eye(29, 19, 3); p.ball(24, 28, 3, 3, RED); p.ball(24, 40, 2, 2, WHITE); [d.arc((x, 8, x + 12, 34), a, a + 100, fill=WHITE, width=2) for x, a in ((-2, 130), (38, 310))]
	elif n == 21: [p.ball(x, y, q, q, "#c88a5a") or p.ball(x - 2, y - 2, q * .3, q * .3, WHITE, None) for x, y, q in ((16, 28, 12), (32, 22, 13), (30, 38, 7), (14, 12, 6))]
	elif n == 22: p.box(-2, 17, 24, 16, "#3a3450", 3); p.box(18, 14, 18, 22, "#5a5078", 5); [p.box(32, 10 + i * 7, 14, 7, "#5a5078", 3) for i in range(4)]; p.box(20, 8, 7, 10, "#5a5078", 3); p.eye(26, 24, 3)
	else: lit(p, 8, 20, 32, 18, RED, 4); p.box(16, 8, 16, 14, "#3a3450", 3); p.flat(12, 36, 24, 4, STEEL); p.poly([(27, 21), (19, 30), (24, 30), (21, 37), (30, 28), (25, 28)], "#ffe27a")
	return p.out()


def star(p, x, y, r, c=GOLD): p.poly([(x, y - r), (x + r * .3, y - r * .3), (x + r, y), (x + r * .3, y + r * .3), (x, y + r), (x - r * .3, y + r * .3), (x - r, y), (x - r * .3, y - r * .3)], c, None)


def simge(n):
	p = Pen(32, 32); d = p.d
	def put(im, x, y): p.im.paste(im, (x, y), im)
	if n < 4: put(mini(n, 0, 30), 1, 1)
	elif n < 14:
		a, b = PAIRS[n - 4] if n < 10 else (n - 10, n - 10)
		p.poly([(0, 0), (31, 0), (0, 31)], tone(TINT[a], -.45), None); p.poly([(31, 0), (31, 31), (0, 31)], tone(TINT[b], -.45 if a != b else -.25), None); d.rectangle((0, 0, 31, 31), outline=INK)
		put(mini(a, 0, 20), 1, 2); put(mini(b, 0, 20), 11, 11); p.d = ImageDraw.Draw(p.im); dikis(p, 8, 24, 16)
	elif n < 18: [star(p, x, y, 5) for x, y in ((5, 6), (27, 6), (4, 26), (28, 26))]; put(mini(n - 14, 2, 28), 2, 2)
	elif n < 24: put(asistan(n - 18).resize((32, 32), Image.BOX), 0, 0)
	else:
		p.ball(16, 16, 15, 15, ("#3a6a8a", "#8a3a6a", "#6a4aa0")[n - 24]); put(sey(9 + n - 24).resize((28, 28), Image.BOX), 2, 2)
	return p.im.resize((64, 64), 0)


def sey(n):
	p = Pen(); d = p.d
	if n == 0:  # çıplak el: lateks eldiven
		for i in range(4): p.box(14 + i * 7, 3 + (i in (0, 3)) * 4, 8, 24, "#8fe0f0", 4)
		p.box(3, 20, 14, 9, "#8fe0f0", 4); p.box(13, 20, 30, 20, "#8fe0f0", 6); p.flat(15, 22, 26, 4, "#8fe0f0"); p.box(12, 38, 32, 8, WHITE, 3); p.flat(18, 8, 2, 12, WHITE)
	elif n == 1: orb(p, 24, 22, 20, 20, "#c8f08a"); p.flat(11, 10, 8, 5, WHITE); face(p, 24, 20, 8, 4, 0, 1); p.line([(24, 42), (20, 47)], INK, 2)
	elif n == 2: p.poly([(24, 3), (38, 26), (24, 44), (10, 26)], "#8fd8ff"); p.ball(24, 30, 14, 13, "#8fd8ff"); p.poly([(24, 6), (34, 26), (14, 26)], "#8fd8ff", None); p.flat(16, 26, 4, 8, WHITE); face(p, 25, 28, 5, 3, 0, 1)
	elif n == 3:
		for i in range(8): p.ball(24 + 4 * math.sin(i * 1.3), 5 + i * 5.4, 22 - i * 2.4, 5, ("#d8e8f8", "#a8c0d8")[i % 2])
		face(p, 24, 12, 8, 4, 0, 1)
	elif n == 4: orb(p, 24, 24, 22, 22, "#d8708a"); [d.arc((4 + i * 3, 4 + i, 44 - i, 44 - i * 3), 30 * i, 150 + 40 * i, fill="#ffb0c0", width=2) for i in range(6)]; face(p, 24, 22, 8, 5, 0, 2)
	elif n == 5: p.ball(15, 17, 12, 12, "#ff7a9a", None); p.ball(33, 17, 12, 12, "#ff7a9a", None); p.poly([(3, 21), (45, 21), (24, 45)], "#ff7a9a", None); p.flat(9, 11, 7, 4, WHITE)
	elif n == 6: orb(p, 24, 28, 19, 15, "#b8f04a"); [p.ball(x, y, q, q, "#b8f04a") for x, y, q in ((10, 12, 4), (34, 8, 5), (24, 14, 3))]; p.flat(14, 20, 8, 3, WHITE)
	elif n == 7: p.line([(24, 0), (24, 22), (31, 34)], INK, 7); p.line([(24, 0), (24, 22), (31, 34)], "#ffb08a", 4); p.box(22, 33, 20, 10, "#4f8ff0", 3); p.flat(25, 35, 10, 1, WHITE)
	elif n == 8: p.poly([(4, 22), (22, 4), (44, 26), (26, 44)], "#ffc89a"); p.poly([(16, 24), (24, 16), (32, 24), (24, 32)], "#fff0d8", None); [p.flat(x, y, 2, 2, "#c88a5a") for x, y in ((12, 20), (18, 14), (30, 34), (36, 28))]
	elif n == 9:  # yürüyen yoğun bakım
		[p.line([(x, 34), (x + 2, 42)], INK, 5) or p.box(x - 3, 41, 11, 6, RED, 2) for x in (12, 32)]; lit(p, 4, 6, 40, 30, WHITE, 3); p.box(15, 0, 18, 8, RED, 2); p.flat(22, 1, 4, 6, WHITE); p.flat(20, 3, 8, 2, WHITE); p.box(8, 12, 32, 14, "#1f3a4a", 1); p.line([(9, 20), (16, 20), (19, 14), (23, 25), (26, 20), (38, 20)], "#5fe08a", 2); p.eye(16, 30, 3); p.eye(31, 30, 3)
	elif n == 10:  # toplu nakil: soğuk kutu
		lit(p, 4, 14, 40, 30, "#4f8ff0", 3); p.box(2, 8, 44, 9, WHITE, 2); d.arc((12, 0, 36, 16), 180, 360, fill=INK, width=3); p.ball(24, 30, 9, 9, WHITE); p.flat(22, 24, 4, 12, RED); p.flat(18, 28, 12, 4, RED); p.eye(12, 26, 3); p.eye(36, 26, 3)
	else:  # içi dışına çıktı: canlı fermuar başı, dişler, sarkan dil
		for i in range(4): p.box(1 + i * 6, 5 + i * 3, 8, 6, GOLD, 1); p.box(39 - i * 6, 5 + i * 3, 8, 6, GOLD, 1)
		lit(p, 10, 12, 28, 21, STEEL, 5); p.eye(18, 21, 4); p.eye(30, 21, 4); p.box(20, 27, 8, 4, "#7a1f3c", 1); p.box(18, 32, 12, 15, "#ff7a9a", 4); p.ball(24, 41, 2, 2, INK, None)
	return p.out()


SHEETS = {"ic": (ic, 7), "yuz": (yuz, 21), "organ": (organ, 18), "esya": (esya, 24), "simge": (simge, 27), "sey": (sey, 12)}


def build(name):
	draw, count = SHEETS[name]
	cells = [draw(i) for i in range(count)]
	w, h = cells[0].size
	page = Image.new("RGBA", (w * count, h))
	for i, cell in enumerate(cells): page.paste(cell, (i * w, 0))
	page.save(os.path.join(ART, "am_%s.png" % name)); print("am_" + name, page.size)
	return cells


if __name__ == "__main__":
	args = sys.argv[1:]
	shown = [build(key) for key in ([a for a in args if a in SHEETS] or SHEETS)]
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGB", (1536, 2200), (104, 96, 130)); y = 0
			for cells in shown:
				x = 0; w, h = cells[0].size
				if w > 400: w, h = 512, 270
				for c in cells:
					c = c.resize((w, h)) if c.width > 400 else c
					if x + w > 1536: x = 0; y += h + 2
					out.paste(c, (x, y), c); x += w
				y += h + 2
			out.crop((0, 0, 1536, min(y, 2200))).save(path)
