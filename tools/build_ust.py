"""13. kat ÜST ÜSTE resimleri • python -X utf8 tools/build_ust.py [dunya|kesisim|canli|simge|sey|masa|önizleme.png]

ust_dunya: 4 pencerenin içi + 4 evrimi, 300x210.   ust_kesisim: 6 çift x (şerit, geniş), 300x210.   ust_canli: 12 canlı x (istek, mutlu), 96x96; sıra kesişimle aynı.
ust_simge: 33 simge 64x64 (4 pencere, 12 kesişim, 4 çift, 4 evrim, 6 kaynaşma, 3 son).   ust_sey: olay eşyaları 96x96.   ust_masa: 4 duvar kâğıdı 640x338.
Sıralar scripts/w3/kat/w3_ust_masa.gd ile aynıdır.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, rgb, tone
from build_gulle import face, lit, orb

TINT = ("#4f9ff0", "#ffb84a", "#9a6af0", "#ff5fb0")
W, H = 150, 105


def fade(p, a, b, w=W, h=H, bands=7):
	for i in range(bands):
		t = i / (bands - 1); c = "#%02x%02x%02x" % tuple(int(u + (v - u) * t) for u, v in zip(rgb(a), rgb(b)))
		p.flat(0, h * i // bands, w, h // bands + 1, c)
		if i: [p.flat(x, h * i // bands - 1, 2, 1, c) for x in range(0, w, 4)]


def star(p, x, y, r, c=WHITE):
	p.poly([(x, y - r), (x + r * .3, y - r * .3), (x + r, y), (x + r * .3, y + r * .3), (x, y + r), (x - r * .3, y + r * .3), (x - r, y), (x - r * .3, y - r * .3)], c, None)


def puff(p, x, y, s, c):
	for dx, dy, r in ((-9, 2, 6), (0, -2, 9), (9, 2, 6)): p.ball(x + dx * s, y + dy * s, r * s, r * s, INK)
	for dx, dy, r in ((-9, 2, 6), (0, -2, 9), (9, 2, 6)): p.ball(x + dx * s, y + dy * s, r * s - 1, r * s - 1, c, None)
	p.flat(x - 7 * s, y + 5 * s, 14 * s, 2, tone(c, -.2))


def cactus(p, x, y, s=1.0, c="#4fb85a"):
	for a, b, w, h in ((-3, -26, 7, 27), (-11, -19, 5, 11), (6, -22, 5, 12)): p.box(x + a * s, y + b * s, w * s, h * s, c, int(2 * s)); p.flat(x + (a + 1) * s, y + (b + 2) * s, 1, (h - 5) * s, tone(c, .4))
	p.flat(x - 8 * s, y - 10 * s, 6 * s, 3 * s, c); p.flat(x + 3 * s, y - 13 * s, 4 * s, 3 * s, c)


def palm(p, x, y, s=1.0):
	p.line([(x, y), (x + 3 * s, y - 13 * s), (x + 1 * s, y - 25 * s)], INK, int(5 * s)); p.line([(x, y), (x + 3 * s, y - 13 * s), (x + 1 * s, y - 25 * s)], "#b0703c", int(3 * s))
	for a in (-150, -190, -110, -70, -30, 10): t = math.radians(a); p.poly([(x + s, y - 25 * s), (x + math.cos(t) * 9 * s, y - 25 * s + math.sin(t) * 9 * s - 3 * s), (x + math.cos(t) * 17 * s, y - 24 * s + math.sin(t) * 10 * s + 4 * s)], "#4fc85a")


def dunya(n):
	p = Pen(W, H); d = p.d; r = random.Random(n + 3); hot = n >= 4; n %= 4
	if n == 0:  # YAĞMUR
		fade(p, *(("#2f5fb8", "#6fb0f0") if not hot else ("#1a2f78", "#3f8fe0")))
		for i in range(70): x, y = r.randrange(W), r.randrange(H); p.line([(x, y), (x - 2, y + 5)], tone(TINT[0], r.choice((.3, .5, .75))))
		for x, y, s in ((24, 16, 1.2), (78, 11, 1.5), (128, 18, 1.1)): puff(p, x, y, s, "#e8f0ff" if not hot else "#8f9fd8"); p.eye(x - 3, y, 2); p.eye(x + 4, y, 2)
		if hot:
			for k in range(3): p.poly([(0, 105)] + [(x, 72 + k * 12 + 8 * math.sin(x * .09 + k * 2)) for x in range(0, W + 6, 6)] + [(W, 105)], ("#2f7ae0", "#4fa8ff", "#8fd8ff")[k])
			p.poly([(60, 40), (70, 40), (64, 52), (72, 52), (56, 72), (61, 56), (54, 56)], GOLD)
		else:
			for i in range(9): x, y = 10 + i * 16, 84 + r.randrange(14); p.ball(x, y, 7, 2, "#8fd0ff", None); p.ball(x, y, 4, 1, WHITE, None)
	elif n == 1:  # ÇÖL
		fade(p, *(("#ff9f5a", "#ffe08a") if not hot else ("#ff4f3a", "#ffc84a")))
		R = 13 if not hot else 26
		for i in range(12): t = i * math.pi / 6; p.poly([(112 + math.cos(t - .12) * R, 28 + math.sin(t - .12) * R), (112 + math.cos(t) * R * 1.6, 28 + math.sin(t) * R * 1.6), (112 + math.cos(t + .12) * R, 28 + math.sin(t + .12) * R)], "#fff0a0", None)
		orb(p, 112, 28, R, R, "#ffe27a"); face(p, 112, 26, 5 if not hot else 9, 3 if not hot else 5, 0, 1)
		for k, c in enumerate(("#f0b050", "#e09a40", "#d08430")): p.poly([(0, 105)] + [(x, 62 + k * 14 + 9 * math.sin(x * .045 + k * 2.4)) for x in range(0, W + 6, 6)] + [(W, 105)], c, None); [p.flat(r.randrange(W), 72 + k * 12 + r.randrange(8), 4, 1, tone(c, .35)) for _ in range(9)]
		cactus(p, 26, 80, 1.1); cactus(p, 74, 98, .8)
	elif n == 2:  # UZAY
		fade(p, *(("#1f1646", "#4a2f8a") if not hot else ("#2a0f4a", "#8a2f8a")))
		for _ in range(70): p.flat(r.randrange(W), r.randrange(H), 1, 1, r.choice((WHITE, "#c0a8ff", "#8fd8ff")))
		for x, y, s in ((20, 20, 4), (66, 84, 5), (136, 66, 4), (92, 14, 3)): star(p, x, y, s)
		if hot:
			for i in range(150): t = i * .11; q = i * .36; p.flat(75 + math.cos(t) * q, 53 + math.sin(t) * q * .7, 2, 2, ("#ff9fe0", "#8fd8ff", WHITE, "#ffd86a")[i % 4])
			orb(p, 75, 53, 9, 9, WHITE); face(p, 75, 51, 4, 2)
		else:
			orb(p, 108, 40, 17, 17, "#ff9f6a"); d.arc((82, 32, 134, 50), -12, 195, fill=INK, width=4); d.arc((82, 32, 134, 50), -12, 195, fill="#ffe08a", width=2); face(p, 108, 35, 5, 3); orb(p, 34, 66, 11, 11, "#d8dce8"); [p.ball(x, y, 2, 1, "#a8b0c8") for x, y in ((30, 62), (38, 69), (33, 72))]
	else:  # DİSKO
		c = ("#ff5fb0", "#4fd8e0", "#ffd23a", "#8f5ff0"); fade(p, "#3a1450", "#6a1f70")
		for i, x in enumerate((20, 55, 95, 130)): p.poly([(x, 0), (x - 26 + i * 12, 70), (x - 2 + i * 12, 70)], tone(c[i], -.25), None)
		for j in range(3):
			for i in range(10): p.poly([(i * 15 + (2 - j) * 2, 68 + j * 12), (i * 15 + 14, 68 + j * 12), (i * 15 + 15, 80 + j * 13), (i * 15 - 2, 80 + j * 13)], c[(i + j * (2 if hot else 1)) % 4] if hot or (i + j) % 2 else "#4a2060")
		p.line([(75, 0), (75, 12)], INK, 2); R = 13 if not hot else 21; p.ball(75, 12 + R, R, R, "#c8d0e8")
		for a in range(-R + 2, R - 2, 5):
			for b in range(-R + 2, R - 2, 5):
				if a * a + b * b < (R - 3) ** 2: p.flat(75 + a, 12 + R + b, 4, 4, r.choice((WHITE, "#8fa0d0", c[0], c[1], c[2])))
		for _ in range(12 if not hot else 40): p.flat(r.randrange(W), r.randrange(62), 2, 2, r.choice(c))
	return p.out()


def kesisim(n):
	p = Pen(W, H); d = p.d; r = random.Random(n + 40)
	if n == 0:  # NEHİR (yana akar)
		p.flat(0, 0, W, H, "#3f9ff0")
		for j in range(-6, H, 7): p.line([(x, j + 3 * math.sin(x * math.tau / 50 + j)) for x in range(0, W + 5, 5)], ("#6fc0ff", "#2f80d8", "#a8e0ff")[j // 7 % 3], 2)
		for _ in range(26): p.flat(r.randrange(W), r.randrange(H), 5, 1, WHITE)
	elif n == 1:  # VAHA
		fade(p, "#ffe08a", "#f0b050"); p.ball(75, 62, 60, 30, "#e0a040", None); p.ball(75, 60, 56, 26, "#2fa8c8"); p.ball(75, 58, 50, 21, "#4fd0e0", None); [p.line([(x, y), (x + 10, y)], WHITE) for x, y in ((48, 52), (80, 62), (96, 50), (62, 70))]
		for x, y, s in ((18, 62, 1.2), (134, 58, 1.3), (30, 100, 1.1), (118, 104, 1.2)): palm(p, x, y, s)
	elif n == 2:  # GEYZER
		fade(p, "#2a2f7a", "#5f7ad8")
		for x in range(12, W, 25): p.poly([(x - 5, H), (x - 3, 28), (x - 10, 14), (x, 4), (x + 10, 14), (x + 3, 28), (x + 5, H)], "#8fd8ff"); p.flat(x - 1, 14, 3, 90, WHITE); [star(p, x + r.randrange(-10, 11), r.randrange(H), 3) for _ in range(3)]
	elif n == 3:  # GELGİT
		fade(p, "#1f3a8a", "#6a5ae0")
		for _ in range(24): x, y, q = r.randrange(W), r.randrange(H), r.randrange(4, 13); p.ball(x, y, q, q, "#5a8af0", "#a8e0ff"); p.flat(x - q * .5, y - q * .6, 3, 2, WHITE)
		orb(p, 75, 50, 15, 15, "#e8e8ff"); face(p, 75, 48, 5, 3)
	elif n == 4:  # ÇARPILDI
		fade(p, "#2a1f5a", "#4f3f9a")
		for k in range(6):
			q = [(-4, 10 + k * 18)]
			while q[-1][0] < W: q.append((q[-1][0] + r.randrange(7, 16), 10 + k * 18 + r.randrange(-8, 9)))
			p.line(q, "#ffd23a" if k % 2 else "#4fe0ff", 4); p.line(q, WHITE, 1)
	elif n == 5:  # KÖPÜK PARTİSİ
		fade(p, "#ff8fd0", "#8fc8ff")
		for _ in range(85): x, y, q = r.randrange(W), r.randrange(H), r.randrange(3, 11); p.ball(x, y, q, q, r.choice((WHITE, "#ffe0f4", "#d8f0ff")), "#e0a0d8"); p.flat(x - q * .4, y - q * .5, 2, 2, "#ffffff")
	elif n == 6:  # METEOR
		fade(p, "#3a1030", "#c84a2a")
		for x, y, q in ((28, 34, 9), (74, 20, 6), (104, 58, 11), (46, 80, 7), (138, 26, 7), (12, 84, 5)): p.poly([(x - 4, y - q), (x + q * 3.4, y - q * 3), (x + q, y + 3)], "#ff9a3c", None); p.poly([(x, y - q * .6), (x + q * 2.3, y - q * 2), (x + q * .7, y)], "#ffe27a", None); p.ball(x, y, q, q, "#8a5a4a"); p.ball(x - 2, y - 1, q * .3, q * .3, "#5a3430", None)
	elif n == 7:  # KARA DELİK
		fade(p, "#ff9f4a", "#8a2f6a")
		for i in range(12): q = 78 - i * 6; p.ball(75, 52, q, q * .7, ("#ffc85a", "#c84a8a", "#5a2f8a", "#ff7a4a")[i % 4], None)
		p.ball(75, 52, 17, 14, "#0e0820", "#fff0c0"); p.eye(69, 50, 4); p.eye(81, 50, 4)
		for i in range(26): t = i * 2.4; q = 22 + i * 2; p.flat(75 + math.cos(t) * q, 52 + math.sin(t) * q * .7, 3, 1, WHITE)
	elif n == 8:  # LAZER
		p.flat(0, 0, W, H, "#4a0f30")
		for j in range(4, H, 17): c = ("#ff3f5a", "#ffb03a", "#ff5fd0")[j // 17 % 3]; p.flat(0, j - 2, W, 9, tone(c, -.5)); p.flat(0, j, W, 5, c); p.flat(0, j + 2, W, 1, WHITE)
	elif n == 9:  # PLAJ PARTİSİ
		fade(p, "#5fd8f0", "#ffe08a"); p.poly([(0, 38)] + [(x, 40 + 3 * math.sin(x * .2)) for x in range(0, W + 4, 4)] + [(W, H), (0, H)], "#ffd88a")
		for x, y, c in ((26, 76, "#ff5f7a"), (78, 92, "#4fb0ff"), (126, 74, "#8f5ff0")):
			p.line([(x, y), (x, y - 24)], INK, 2); p.d.pieslice((x - 19, y - 38, x + 19, y - 6), 180, 360, fill=c, outline=INK); p.d.pieslice((x - 7, y - 38, x + 7, y - 6), 180, 360, fill=WHITE)
		for x, y in ((50, 62), (104, 58), (12, 96), (142, 98)): p.ball(x, y, 6, 6, WHITE); p.d.pieslice((x - 6, y - 6, x + 6, y + 6), 0, 70, fill=RED); p.d.pieslice((x - 6, y - 6, x + 6, y + 6), 150, 220, fill="#4f8ff0")
		for i in range(20): p.flat(r.randrange(W), r.randrange(44, H), 2, 2, r.choice(("#ff5fb0", "#4fd8e0", WHITE)))
	elif n == 10:  # GÖKKUŞAĞI YOLU
		p.flat(0, 0, W, H, "#2a1a5a"); c = ("#ff5a5a", "#ff9f3a", "#ffe04a", "#5fd86a", "#4fa8ff", "#b06af0")
		for j in range(H): p.flat(0, j, W, 1, c[(j // 4) % 6])
		for _ in range(30): star(p, r.randrange(W), r.randrange(H), r.randrange(2, 5))
	else:  # AYNA TOPU
		c = ("#ff8fd0", "#8fd8ff", "#ffe27a", "#c8a8ff", "#e8f0ff")
		for y in range(0, H, 9):
			for x in range(0, W, 11): p.box(x, y, 12, 10, r.choice(c), 0, "#7a6ab8"); p.flat(x + 2, y + 2, 4, 1, WHITE)
		for x, y in ((30, 24), (92, 58), (128, 20), (48, 82)): star(p, x, y, 9)
	return p.out()


def canli(n):
	p = Pen(); d = p.d; kind, ok = n // 2, n % 2
	def feet(x0, x1, y=44, c="#5a3a4a"): p.box(x0, y, 7, 4, c, 1); p.box(x1, y, 7, 4, c, 1)
	if kind == 0:  # balık: önce ayaklı, sonra sörfte
		c = "#ff8f3a"; y = 26 if not ok else 22
		p.poly([(10, y), (1, y - 10), (2, y + 11)], c); orb(p, 25, y, 17, 12, c); [p.poly([(x, y - 10), (x + 4, y - 10), (x + 4, y + 10), (x, y + 10)], WHITE, None) for x in (17, 27)]; p.poly([(20, y - 11), (28, y - 19), (32, y - 10)], "#ffc93a"); p.eye(34, y - 3, 4, 1)
		if ok: p.box(3, 38, 43, 6, "#4fd8e0", 3); p.flat(8, 39, 30, 1, WHITE); p.box(28, y - 8, 14, 5, INK, 1); p.d.arc((32, y, 40, y + 8), 10, 170, fill=INK); p.poly([(2, 46), (12, 42), (24, 47), (38, 42), (47, 46)], "#8fd8ff", None)
		else: p.line([(21, 37), (19, 44)], INK, 2); p.line([(29, 37), (31, 44)], INK, 2); feet(14, 28); d.arc((34, y + 3, 41, y + 9), 190, 350, fill=INK); p.ball(41, 11, 2, 3, "#8fd8ff")
	elif kind == 1:  # deve
		c = "#d89a4a"
		for x in (9, 15, 26, 31): p.box(x, 32, 5, 14, c, 1)
		orb(p, 20, 28, 15, 8, c); p.ball(14, 19, 6, 7, c); p.ball(25, 19, 6, 7, c); p.flat(9, 23, 22, 4, c); p.line([(32, 28), (39, 24), (37, 12)], INK, 8); p.line([(32, 28), (39, 24), (37, 12)], c, 6); orb(p, 39, 10, 7, 5, c)
		if ok: p.box(34, 5, 13, 5, INK, 1); p.flat(36, 6, 3, 1, WHITE); p.box(9, 16, 22, 8, "#4fd8e0", 2); p.d.arc((36, 8, 45, 15), 10, 160, fill=WHITE); p.box(41, 20, 6, 10, "#8fe06a", 1); p.line([(44, 20), (46, 13)], RED)
		else: p.eye(39, 8, 3, 1); p.poly([(41, 13), (46, 13), (44, 20)], "#ff7fa0")
	elif kind == 2:  # tavuk -> astronot
		if ok: p.ball(24, 18, 16, 15, "#a8d8ff"); p.box(10, 28, 28, 14, "#e8eef8", 5); p.box(18, 32, 12, 6, "#4f8ff0", 1); p.poly([(13, 41), (21, 41), (17, 48)], "#ff9a3c"); p.poly([(27, 41), (35, 41), (31, 48)], "#ff9a3c")
		else: orb(p, 22, 29, 16, 12, WHITE); p.poly([(8, 27), (1, 16), (13, 20)], WHITE); p.line([(19, 40), (18, 45)], "#ff8a2c", 2); p.line([(27, 40), (28, 45)], "#ff8a2c", 2); feet(13, 26, 44, "#ff8a2c"); p.poly([(12, 25), (24, 27), (15, 34)], "#d8d0c0")
		orb(p, 27, 17, 9, 9, WHITE); p.poly([(21, 9), (23, 3), (27, 7), (30, 2), (33, 9)], RED); p.poly([(35, 16), (43, 18), (35, 22)], "#ff9a3c"); p.eye(29, 15, 3, 1); p.ball(34, 24, 2, 3, RED)
	elif kind == 3:  # denizanası -> avize
		c = "#ff9fd0" if not ok else "#ffe27a"
		for x in (11, 18, 25, 32, 38): p.line([(x + (i % 2) * 3 - 1, 24 + i * 4) for i in range(6)], INK, 4); p.line([(x + (i % 2) * 3 - 1, 24 + i * 4) for i in range(6)], tone(c, .3), 2)
		d.pieslice((4, 4, 44, 44), 180, 360, fill=c, outline=INK); p.box(4, 23, 41, 5, tone(c, -.15), 2); p.flat(12, 9, 8, 3, WHITE); face(p, 24, 16, 7, 4, 0, 1 if ok else 2)
		if ok: [star(p, x, y, 5) for x, y in ((8, 40), (40, 40), (24, 45), (44, 8))]; p.line([(24, 0), (24, 5)], INK, 2)
	elif kind == 4:  # ampul
		c = "#8a94b0" if not ok else "#ffe04a"
		if ok: [p.line([(24 + math.cos(a) * 18, 18 + math.sin(a) * 18), (24 + math.cos(a) * 24, 18 + math.sin(a) * 24)], GOLD, 3) for a in [i * math.pi / 4 for i in range(8)]]
		orb(p, 24, 18, 15, 15, c); p.box(17, 30, 14, 8, "#b8c4d8", 1); p.flat(18, 33, 12, 1, INK); p.line([(18, 38), (16, 44)], INK, 2); p.line([(30, 38), (32, 44)], INK, 2); feet(10, 30); face(p, 24, 16, 6, 4, 0, 1 if ok else 0)
		if not ok: d.arc((20, 21, 28, 28), 190, 350, fill=INK)
	elif kind == 5:  # koyun: çamurlu -> köpük
		c = "#8a6a4a" if not ok else WHITE
		for x in (14, 20, 29, 34): p.box(x, 36, 4, 10, "#4a3a50", 1)
		for x, y, q in ((13, 26, 8), (22, 19, 9), (33, 21, 8), (36, 31, 7), (24, 32, 10), (13, 34, 6)): p.ball(x, y, q, q, INK)
		for x, y, q in ((13, 26, 7), (22, 19, 8), (33, 21, 7), (36, 31, 6), (24, 32, 9), (13, 34, 5)): p.ball(x, y, q, q, c, None)
		orb(p, 37, 20, 8, 9, "#4a3a50" if not ok else "#ffb8c8"); p.eye(35, 18, 3); p.eye(41, 18, 2)
		if ok: [p.ball(x, y, q, q, "#d8f0ff", "#8fb8e0") for x, y, q in ((8, 12, 5), (18, 7, 4), (42, 6, 4), (6, 40, 4), (30, 8, 3))]; p.box(31, 7, 13, 6, "#ff5fb0", 2)
		else: [p.flat(x, y, 4, 3, "#5a4030") for x, y in ((14, 24), (24, 18), (28, 32), (18, 34))]; [p.line([(x, 8), (x + 2, 5), (x, 2)], "#8fe06a") for x in (14, 24)]
	elif kind == 6:  # dinozor: 65 milyon yıldır meteor bekliyor
		c = "#5fb86a"; p.poly([(14, 30), (1, 40), (3, 28), (12, 20)], c); orb(p, 21, 28, 12, 12, c); p.box(12, 37, 8, 9, c, 1); p.box(23, 37, 8, 9, c, 1); orb(p, 31, 14, 13, 10, c); p.box(30, 17, 16, 7, tone(c, .25), 2); [p.poly([(x, y), (x + 5, y + 1), (x + 1, y - 6)], GOLD) for x, y in ((12, 19), (18, 8), (26, 6))]; p.poly([(26, 28), (33, 27), (32, 31)], c); p.eye(31, 11, 4, 1); [p.flat(x, 22, 2, 2, WHITE) for x in (34, 38, 42)]
		if ok: p.ball(41, 5, 6, 6, "#8a5a4a"); p.poly([(38, 1), (30, -4), (47, 0)], "#ff9a3c"); p.poly([(21, 5), (33, 0), (38, 7)], "#ff5fb0"); p.d.arc((32, 16, 44, 27), 10, 170, fill=INK, width=2)
		else: p.line([(40, 26), (40, 40)], INK, 1); p.box(33, 29, 15, 9, WHITE, 1); [p.flat(35, y, 10, 1, "#8a80a8") for y in (31, 34)]
	elif kind == 7:  # çorap teki -> çift
		def sock(x, c): p.poly([(x, 4), (x + 13, 4), (x + 13, 27), (x + 21, 33), (x + 19, 41), (x + 9, 42), (x, 35)], c); p.box(x, 3, 14, 6, WHITE, 1); [p.flat(x + 1, y, 12, 2, tone(c, .45)) for y in (13, 19)]; p.eye(x + 5, 26, 3, 1); p.eye(x + 11, 26, 3, 1)
		if ok: sock(1, "#4f8ff0"); sock(23, "#4f8ff0"); p.poly([(24, 6), (20, 0), (15, 4), (24, 14), (33, 4), (28, 0)], RED)
		else: sock(13, "#4f8ff0"); p.d.arc((16, 31, 26, 38), 190, 350, fill=INK); p.ball(31, 24, 2, 3, "#a8e0ff"); feet(12, 25, 43)
	elif kind == 8:  # mısır -> patlamış
		if ok:
			for x, y, q in ((14, 14, 9), (28, 10, 10), (37, 20, 8), (22, 23, 11), (10, 25, 7), (34, 29, 7)): p.ball(x, y, q, q, INK)
			for x, y, q in ((14, 14, 8), (28, 10, 9), (37, 20, 7), (22, 23, 10), (10, 25, 6), (34, 29, 6)): p.ball(x, y, q, q, "#fff0c0", None); p.ball(x + 2, y + 2, q * .4, q * .4, "#ffd05a", None)
			p.poly([(8, 29), (39, 29), (35, 46), (12, 46)], WHITE); [p.poly([(x, 30), (x + 4, 30), (x + 3, 45), (x + 1, 45)], RED, None) for x in (11, 19, 27, 34)]; face(p, 23, 18, 6, 4, 0, 1)
		else:
			orb(p, 24, 21, 11, 19, "#ffd23a"); [p.flat(x, y, 3, 2, "#e8a02a") for y in range(8, 36, 5) for x in (16, 21, 26, 31)]; p.poly([(10, 22), (18, 44), (24, 44), (17, 30)], "#5fc05a"); p.poly([(38, 22), (30, 44), (24, 44), (31, 30)], "#5fc05a"); face(p, 24, 17, 5, 4, 0, 0); p.d.arc((20, 23, 28, 29), 190, 350, fill=INK); feet(15, 27, 43)
	elif kind == 9:  # kardan adam -> tatilde
		orb(p, 24, 35, 14, 12, "#f0f8ff"); orb(p, 24, 16, 11, 11, "#f0f8ff"); p.poly([(24, 17), (34, 20), (24, 21)], "#ff8a2c")
		if ok: p.box(13, 11, 22, 6, INK, 2); p.flat(15, 12, 4, 1, WHITE); p.flat(26, 12, 4, 1, WHITE); p.poly([(8, 8), (40, 8), (32, 1), (16, 1)], "#ffd86a"); p.box(11, 33, 27, 10, RED, 3); [p.ball(x, 38, 2, 2, WHITE, None) for x in (17, 24, 31)]; p.d.arc((18, 18, 30, 26), 20, 160, fill=INK); p.poly([(38, 24), (47, 24), (43, 33)], "#8fe06a"); p.line([(43, 32), (43, 38)], INK)
		else: p.box(14, 1, 20, 7, INK, 1); p.box(10, 7, 28, 3, INK); p.eye(20, 14, 3); p.eye(28, 14, 3); [p.ball(24, y, 1, 1, INK) for y in (31, 36, 41)]; p.line([(38, 32), (46, 24)], "#8a5a3c", 2); p.line([(10, 32), (2, 24)], "#8a5a3c", 2); p.d.arc((20, 21, 28, 26), 190, 350, fill=INK); p.ball(9, 45, 6, 2, "#a8d8ff", None)
	elif kind == 10:  # salyangoz -> yarışçı
		p.poly([(4, 42), (8, 35), (34, 35), (38, 20), (45, 20), (45, 38), (40, 44), (6, 44)], "#a8d86a"); orb(p, 20, 25, 15, 14, "#c8783c" if not ok else RED); d.arc((10, 15, 31, 36), 0, 300, fill=INK, width=2); d.arc((14, 19, 26, 31), 60, 330, fill=INK, width=2); p.line([(39, 20), (37, 10)], INK, 2); p.line([(44, 20), (46, 10)], INK, 2); p.eye(37, 9, 3, 1); p.eye(45, 9, 3, 1)
		if ok: p.poly([(4, 26), (-1, 12), (12, 14)], GOLD); p.box(12, 18, 15, 13, WHITE, 2); p.poly([(19, 20), (22, 20), (22, 29), (19, 29)], INK, None); [p.ball(x, 44, 4, 4, INK) for x in (12, 32)]; [p.flat(0, y, 7, 1, WHITE) for y in (33, 37, 41)]
	else:  # vampir -> disko
		c = "#5a2f7a" if not ok else "#e8e0ff"; p.poly([(24, 20), (44, 44), (4, 44)], c); p.poly([(18, 26), (30, 26), (32, 43), (16, 43)], INK if not ok else "#ffd23a"); orb(p, 24, 15, 12, 11, "#d8e0c8"); p.poly([(11, 13), (13, 3), (24, 1), (35, 3), (37, 13), (30, 7), (24, 12), (18, 7)], INK); p.poly([(8, 24), (18, 24), (13, 13)], c); p.poly([(30, 24), (40, 24), (35, 13)], c)
		p.flat(20, 21, 9, 1, INK); p.flat(20, 22, 2, 3, WHITE); p.flat(27, 22, 2, 3, WHITE); feet(14, 27, 44, INK)
		if ok: p.box(14, 13, 21, 5, "#ff5fb0", 1); p.flat(16, 14, 4, 1, WHITE); star(p, 43, 8, 5, GOLD); star(p, 5, 14, 4, "#4fd8e0")
		else: p.eye(20, 16, 3); p.eye(28, 16, 3)
	return p.out()


def thumb(im, w, h, y=0):
	"""Resmin ortasından küçük, okunur bir parça."""
	small = im.resize((im.width // 4, im.height // 4), Image.BOX)
	x0 = max(0, (small.width - w) // 2); y0 = max(0, (small.height - h) // 2 + y)
	return small.crop((x0, y0, x0 + w, y0 + h))


def mini(p, area, im, bar):
	x, y, w, h = area
	p.box(x, y, w, h, WHITE, 1); p.flat(x + 1, y + 1, w - 2, 3, bar); p.flat(x + w - 4, y + 2, 2, 1, WHITE)
	p.im.paste(thumb(im, w - 2, h - 5).convert("RGBA"), (x + 1, y + 4))


PAIRS = ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3))


def simge(n):
	p = Pen(32, 32); d = p.d
	if n < 4: mini(p, (2, 4, 28, 24), dunya(n), TINT[n])
	elif n < 16:  # kesişim: iki renkli pencere, ortada canlı parça; şerit ince, geniş kare
		a, b = PAIRS[(n - 4) // 2]; wide = (n - 4) % 2; art = kesisim(n - 4)
		if wide:
			p.box(1, 1, 22, 21, TINT[a], 1); p.box(9, 10, 22, 21, TINT[b], 1); p.box(7, 7, 18, 18, WHITE); p.im.paste(thumb(art, 16, 16), (8, 8))
		else:
			p.box(3, 1, 26, 14, TINT[a], 1); p.box(3, 17, 26, 14, TINT[b], 1); p.box(0, 11, 32, 10, WHITE); p.im.paste(thumb(art, 30, 8), (1, 12))
	elif n < 20: mini(p, (1, 1, 23, 20), dunya(n - 16), TINT[n - 16]); mini(p, (8, 10, 23, 21), dunya(n - 16), TINT[n - 16]); star(p, 26, 6, 5, GOLD)
	elif n < 24:
		mini(p, (3, 5, 26, 23), dunya(n - 16), GOLD)
		for x in (3, 28): star(p, x, 5, 4, GOLD)
	elif n < 30:  # kaynaşmış pencere: iki yarım, ortada bant
		k = n - 24; a, b = PAIRS[k]; p.box(1, 2, 30, 28, WHITE, 2); p.flat(2, 3, 15, 4, TINT[a]); p.flat(16, 3, 14, 4, TINT[b]); p.im.paste(thumb(kesisim(k * 2 + 1), 28, 22), (2, 7)); p.im.paste(thumb(kesisim(k * 2), 28, 7), (2, 15)); p.flat(2, 14, 28, 1, WHITE); p.flat(2, 22, 28, 1, WHITE); p.box(13, 1, 7, 6, GOLD, 1)
	elif n == 30:  # EKRAN KORUYUCU
		p.box(1, 3, 30, 25, "#14102a", 1); [p.line([(3 + i * 4, 24 - i * 2), (7 + i * 4, 22 - i * 2)], TINT[i % 4], 2) for i in range(4)]; p.box(12, 9, 16, 10, "#ff5fb0", 3); p.eye(17, 13, 2); p.eye(23, 13, 2)
	elif n == 31:  # MAVİ EKRAN
		p.box(1, 3, 30, 26, "#2f5fe8", 1); p.ball(9, 11, 2, 2, WHITE, None); p.ball(9, 19, 2, 2, WHITE, None); d.arc((10, 8, 22, 23), -70, 70, fill=WHITE, width=2); [p.flat(5, y, w, 1, "#a8c8ff") for y, w in ((24, 20), (26, 14))]
	else:  # HEPSİNİ AÇ
		for i in range(6): p.box(1 + i * 3, 1 + i * 3, 15, 13, WHITE, 1); p.flat(2 + i * 3, 2 + i * 3, 13, 3, TINT[i % 4])
		p.ball(22, 24, 3, 3, RED); p.flat(21, 23, 3, 1, WHITE)
	return p.im.resize((64, 64), 0)


def sey(n):
	p = Pen(); d = p.d
	if n < 3:  # reklam pencereleri
		p.box(2, 6, 44, 36, WHITE, 1); p.flat(3, 7, 42, 6, ("#e8434f", "#4f8ff0", "#5fc05a")[n]); p.box(38, 7, 7, 6, RED); p.line([(40, 8), (42, 11)], WHITE); p.line([(42, 8), (40, 11)], WHITE)
		if n == 0: orb(p, 16, 27, 9, 9, GOLD); face(p, 16, 25, 4, 3, 0, 2); p.box(28, 20, 14, 7, "#5fc05a", 1); [p.flat(28, y, 13, 1, "#8a80a8") for y in (31, 34, 37)]
		elif n == 1: p.poly([(9, 38), (17, 18), (25, 38)], "#ff8fd0"); p.eye(14, 30, 3); p.eye(20, 30, 3); p.box(28, 17, 14, 20, "#ffe27a", 1); p.poly([(31, 24), (39, 24), (35, 32)], RED)
		else: p.box(7, 18, 32, 14, "#ffd23a", 2); [p.flat(11 + i * 6, 23, 4, 4, INK) for i in range(4)]; p.box(16, 34, 16, 6, "#5fc05a", 1)
	elif n == 3:  # altın imleç
		p.poly([(12, 3), (12, 37), (20, 30), (26, 43), (33, 40), (27, 27), (38, 27)], GOLD); p.line([(14, 8), (14, 30)], WHITE, 2); p.eye(18, 21, 3); p.eye(26, 24, 3)
	elif n == 4:  # ekran koruyucu logosu
		p.box(2, 10, 44, 28, "#ff5fb0", 9); p.flat(9, 12, 28, 2, "#ffc0e0"); face(p, 24, 21, 9, 5, 0, 2); p.box(12, 38, 24, 5, "#4fd8e0", 2)
	elif n == 5:  # donma: kum saati
		p.box(9, 3, 30, 6, WOOD, 1); p.box(9, 39, 30, 6, WOOD, 1); p.poly([(13, 9), (35, 9), (26, 24), (35, 39), (13, 39), (22, 24)], "#d8f0ff"); p.poly([(18, 14), (30, 14), (24, 22)], GOLD, None); p.poly([(15, 38), (33, 38), (24, 29)], GOLD, None)
	elif n == 6:  # cam kırığı
		p.poly([(8, 34), (20, 4), (31, 18), (40, 43)], "#c8f0ff"); p.line([(20, 9), (17, 27)], WHITE, 2); p.line([(28, 20), (34, 36)], "#8fc8f0", 2)
	elif n == 7:  # raptiye / yapışkan
		p.box(4, 18, 40, 13, GOLD, 3); p.flat(6, 19, 36, 2, WHITE); [p.flat(x, 22, 2, 7, "#e8a02a") for x in range(8, 42, 5)]
	elif n == 8:  # yanlış ama oldu: bozuk şapka
		p.poly([(10, 36), (24, 6), (38, 36)], "#4fd8e0"); [p.flat(x, y, 4, 4, c) for x, y, c in ((20, 20, RED), (26, 27, GOLD), (17, 30, WHITE))]; p.ball(24, 6, 4, 4, "#ff5fb0"); p.box(6, 34, 36, 5, WHITE, 2)
	elif n == 9:  # güncelleme penceresi
		p.box(1, 11, 46, 28, WHITE, 1); p.flat(2, 12, 44, 6, "#4f8ff0"); p.box(6, 28, 36, 7, INK); p.flat(7, 29, 32, 5, "#5fd86a"); p.eye(18, 23, 3); p.eye(29, 23, 3); p.box(8, 39, 7, 6, INK, 1); p.box(33, 39, 7, 6, INK, 1)
	elif n == 10:  # meteor
		p.poly([(8, 20), (44, 0), (30, 32)], "#ff9a3c"); p.poly([(12, 24), (38, 7), (28, 32)], "#ffe27a", None); orb(p, 18, 30, 12, 12, "#8a5a4a"); face(p, 18, 28, 4, 3)
	else:  # pencere bacağı
		p.line([(24, 2), (24, 24), (34, 34)], INK, 7); p.line([(24, 2), (24, 24), (34, 34)], "#ffb08a", 4); p.box(24, 33, 20, 10, RED, 3); p.flat(27, 35, 10, 1, WHITE)
	return p.out()


WOOD = "#b0703c"


def masa(n):
	"""320x169 duvar kâğıdı; simgeler kenarda, ortası sakin."""
	p = Pen(320, 169); d = p.d; r = random.Random(n + 70); w, h = 320, 169
	if n == 0:
		fade(p, "#4f8fd8", "#a8d8f0", w, h, 9)
		for x, y, s in ((60, 34, 1.4), (180, 22, 1.8), (278, 42, 1.3)): [p.ball(x + a * s, y + b * s, q * s, q * s * .7, "#d8ecf8", None) for a, b, q in ((-10, 2, 8), (0, -2, 11), (11, 2, 8))]
		for k, c in enumerate(("#6fae5a", "#5a9a4e", "#4c8a48")): p.poly([(0, h)] + [(x, 98 + k * 18 - 22 * math.sin((x + k * 90) * .011)) for x in range(0, w + 8, 8)] + [(w, h)], c, None)
		for _ in range(190): x, y = r.randrange(w), r.randrange(112, h); p.flat(x, y, 1, 2, "#7fbe68")
	elif n == 1:
		fade(p, "#2a2458", "#6a4a88", w, h, 9); [p.flat(r.randrange(w), r.randrange(100), 1, 1, "#d8d0ff") for _ in range(120)]; p.ball(246, 44, 22, 22, "#e0d8f0", None); p.ball(238, 40, 19, 19, "#45367a", None)
		for k, c in enumerate(("#4a3a70", "#3a2e5c", "#2e2549")): p.poly([(0, h)] + [(x, 96 + k * 22 - (r.randrange(26) if x % 32 == 0 else 5)) for x in range(0, w + 16, 16)] + [(w, h)], c, None)
	elif n == 2:
		p.flat(0, 0, w, h, "#3f8f8a")
		for y in range(0, h, 26):
			for x in range(0, w, 32): q = (x // 32 + y // 26) % 3; p.box(x + 9, y + 6, 13, 12, "#4a9c96", 1, "#367f7a"); p.flat(x + 11, y + 8, 9, 2, "#5cb0a8"); p.flat(x + 12, y + 13, 2, 2, "#2f706c"); p.flat(x + 17, y + 13, 2, 2, "#2f706c")
	else:
		fade(p, "#d87a8a", "#f0c08a", w, h, 9)
		for i in range(11): x, y = 14 + i * 31, 132 + int(12 * math.sin(i * 2)); p.flat(x, y - 26, 3, 40, "#5a8a50"); p.ball(x + 1, y - 32, 13, 11, "#e8627a", "#c04a68"); p.poly([(x - 11, y - 34), (x - 5, y - 46), (x + 1, y - 36), (x + 7, y - 46), (x + 13, y - 34)], "#e8627a", None)
	for i in range(6):  # sol kenardaki simgeler
		y = 24 + i * 22; p.box(6, y, 13, 11, ("#ffd86a", "#e8f0ff", "#8fd8ff", "#ff9fc0", "#c8b0f0", "#a8e08a")[i], 1); p.flat(8, y + 13, 9, 1, WHITE); p.flat(8, y + 2, 8, 1, WHITE); p.flat(10, y + 5, 2, 2, INK); p.flat(14, y + 5, 2, 2, INK)
	return p.im.resize((640, 338), 0)


SHEETS = {"dunya": (dunya, 8), "kesisim": (kesisim, 12), "canli": (canli, 24), "simge": (simge, 33), "sey": (sey, 12), "masa": (masa, 4)}


def build(name):
	draw, count = SHEETS[name]
	cells = [draw(i) for i in range(count)]
	w, h = cells[0].size
	page = Image.new("RGBA", (w * count, h))
	for i, cell in enumerate(cells): page.paste(cell, (i * w, 0))
	page.save(os.path.join(ART, "ust_%s.png" % name)); print("ust_" + name, page.size)
	return cells


if __name__ == "__main__":
	args = sys.argv[1:]
	shown = []
	for key in [a for a in args if a in SHEETS] or SHEETS:
		shown.append(build(key))
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGB", (1500, 1900), (104, 96, 130)); y = 0
			for cells in shown:
				x = 0; w, h = cells[0].size
				if w > 400: w, h = 370, 195
				for c in cells:
					c = c.resize((w, h)) if c.width > 400 else c
					if x + w > 1500: x = 0; y += h + 4
					out.paste(c, (x, y), c); x += w
				y += h + 4
			out.crop((0, 0, 1500, min(y, 1900))).save(path)
