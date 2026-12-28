"""18. kat ALTI PARMAK SERBEST resimleri • python -X utf8 tools/build_gures.py [guresci|sey|simge|salon|önizleme.png]

gr_guresci: 4 huy x (ayakta, adım, uçan, evrimleşmiş) + hakem, sayan hakem + 5 şampiyon + 2 seyirci + 6 ortak + altın güreşçi, 32 kare 96x96. KOLLAR yoktur: oyun lastik gibi çizer.
gr_sey: 16 kare 96x96, eldivenler altı parmaklıdır.   gr_simge: 27 simge 64x64 (4 huy, 6 karışım, 4 çift, 4 evrim, 6 ortak, 3 son).
gr_salon: 4 salon 640x338 (spor salonu, kafes, plaj, çatı); minderi ve ipleri oyun çizer.
Sıralar scripts/w3/kat/w3_kat_gures.gd ve w3_gures_ekip.gd ile aynıdır.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, tone
from build_gulle import lit, orb

TINT = ("#ffa860", "#ff7fb0", "#5fc8ff", "#b8e05a")
SKIN = ("#ffcfa0", "#ff9cc4", "#d8986a", "#a8d86a")
PAIRS = ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3))


def bacak(p, x, y, f, c, long=9, w=4, wide=5, shoe="#e8434f"):
	for s in (-1, 1):
		k = {0: 0, 1: s * 4, 2: s * 6}[f]; up = 3 if f == 1 and s > 0 else (4 if f == 2 else 0)
		a = (x + s * wide, y); b = (x + s * wide + k, y + long - up)
		p.line([a, b], INK, w + 3); p.line([a, b], c, w); p.box(int(b[0]) - 4 + (s > 0), int(b[1]) - 1, 8, 6, shoe, 2)


def agiz(p, x, y, m, w=4):
	if m == 2: p.ball(x, y + 1, w - 1, w, "#7a2030"); p.flat(x - 1, y + 3, 3, 1, "#ff8fa0")
	else: p.line([(x - w + 1, y), (x + w - 1, y)], INK, 2); p.flat(x - 1, y - 1, 2, 2, WHITE)


def sumo(p, m, x=24, y=0):
	"""Gövdesi top gibi; evrimde kuşağı altın, göbeği kaş çatar."""
	s = SKIN[0]; r = 15 if m < 3 else 18
	bacak(p, x, y + 37, min(m, 2) if m < 3 else 0, s, 6, 6, 8, s); orb(p, x, y + 27, r, 13, s)
	p.box(x - r + 1, y + 33, r * 2 - 1, 5, "#3f6ae0" if m < 3 else GOLD, 1); p.box(x - 4, y + 34, 9, 9, "#3f6ae0" if m < 3 else GOLD, 1)
	p.ball(x, y + 29, 1, 2, INK, None); [p.flat(x + q * 7 - 1, y + 23, 3, 2, "#e8906a") for q in (-1, 1)]
	orb(p, x, y + 11, 10, 9, s); p.poly([(x - 10, y + 9), (x - 8, y + 3), (x + 8, y + 3), (x + 10, y + 9), (x, y + 6)], "#2f2440"); orb(p, x, y + 1, 4, 3, "#2f2440")
	p.eye(x - 4, y + 11, 2 if m != 2 else 3); p.eye(x + 5, y + 11, 2 if m != 2 else 3); p.line([(x - 8, y + 7), (x - 2, y + 9)], INK, 2); p.line([(x + 9, y + 7), (x + 3, y + 9)], INK, 2); agiz(p, x, y + 16, m)
	[p.ball(x + q * 8, y + 14, 2, 1, "#ff8f7a", None) for q in (-1, 1)]
	if m == 3: p.eye(x - 7, y + 24, 3); p.eye(x + 7, y + 24, 3); p.line([(x - 12, y + 19), (x - 4, y + 22)], INK, 2); p.line([(x + 12, y + 19), (x + 4, y + 22)], INK, 2)


def lastik(p, m, x=24, y=0):
	"""Sakız gibi uzun boyunlu; evrimde boynu fiyonk."""
	s = SKIN[1]; c = TINT[1]
	bacak(p, x, y + 36, min(m, 2) if m < 3 else 1, s, 8, 3, 4, "#7a3fd0"); lit(p, x - 7, y + 24, 15, 14, "#7a3fd0", 4); p.flat(x - 5, y + 24, 3, 6, s); p.flat(x + 3, y + 24, 3, 6, s)
	dots = [(x, y + 25), (x + (4 if m % 2 else -4), y + 20), (x, y + 14)] if m < 3 else [(x, y + 25), (x - 9, y + 20), (x + 9, y + 20), (x, y + 13)]
	p.line(dots, INK, 9); p.line(dots, s, 6); [p.ball(a, b, 2, 2, s, None) for a, b in dots]
	orb(p, x, y + 9, 10, 8, c); p.poly([(x - 9, y + 5), (x - 3, y - 1), (x + 9, y), (x + 11, y + 6), (x, y + 3)], "#fff06a"); p.eye(x - 4, y + 9, 3, 1); p.eye(x + 5, y + 9, 3, 1); agiz(p, x + 1, y + 14, m, 5)
	if m == 3: [p.ball(x + q * 13, y + 7, 3, 3, GOLD) for q in (-1, 1)]


def maskeli(p, m, x=24, y=0):
	"""Pelerinli, yıldız maskeli; evrimde kanatlı."""
	s = SKIN[2]; c = TINT[2]
	if m == 3: [p.poly([(x + q * 6, y + 24), (x + q * 23, y + 10), (x + q * 21, y + 20), (x + q * 23, y + 27), (x + q * 16, y + 28), (x + q * 7, y + 32)], GOLD) for q in (-1, 1)]
	else: p.poly([(x - 8, y + 21), (x + 8, y + 21), (x + (13 if m != 2 else 22), y + (41 if m != 2 else 30)), (x - (14 if m != 1 else 18), y + (41 if m != 2 else 38))], "#e8434f")
	bacak(p, x, y + 34, min(m, 2) if m < 3 else 2, c, 9, 4, 4, "#fff6e4"); lit(p, x - 8, y + 20, 16, 13, s, 4); p.box(x - 7, y + 30, 15, 6, c, 1); p.ball(x, y + 32, 2, 2, GOLD)
	orb(p, x, y + 12, 9, 9, c); p.poly([(x - 1, y + 3), (x + 2, y + 3), (x + 4, y + 17), (x - 3, y + 17)], WHITE, None); [p.poly([(x + q * 1, y + 11), (x + q * 8, y + 7), (x + q * 8, y + 14), (x + q * 3, y + 15)], "#e8434f") for q in (-1, 1)]
	p.eye(x - 4, y + 11, 2); p.eye(x + 5, y + 11, 2); agiz(p, x, y + 18, m, 3)
	if m == 2: p.poly([(x + 6, y + 5), (x + 18, y + 1), (x + 15, y + 6), (x + 19, y + 9)], c)


def kollu(p, m, x=24, y=0):
	"""Bir çift kol oyunundur, kalan dördü burada; evrimde altı kol daha ve taç."""
	s = SKIN[3]; n = 2 if m < 3 else 4
	for q in (-1, 1):
		for i in range(n):
			b = y + 24 + i * (4 if m < 3 else 3); e = (x + q * 18, b - 9 + i * (13 if m < 3 else 8) + (3 if m == 1 else 0)); p.line([(x + q * 6, b), (x + q * 13, b + (3 if i else -1)), e], INK, 6); p.line([(x + q * 6, b), (x + q * 13, b + (3 if i else -1)), e], s, 3); orb(p, e[0], e[1], 3, 3, s)
	bacak(p, x, y + 36, min(m, 2) if m < 3 else 0, s, 8, 4, 4, "#2f2440"); lit(p, x - 8, y + 20, 17, 18, s, 5); p.poly([(x - 8, y + 21), (x - 3, y + 21), (x + 8, y + 35), (x + 8, y + 38), (x - 8, y + 38)], "#8a3fb8")
	orb(p, x, y + 12, 9, 9, s); [p.eye(x + q, y + 10 + (q == 0) * -3, 3) for q in (-5, 6, 0)]; agiz(p, x, y + 17, m, 5); p.poly([(x - 5, y + 4), (x, y - 2), (x + 5, y + 4)], "#8a3fb8")
	if m == 3: p.poly([(x - 8, y + 4), (x - 9, y - 4), (x - 3, y), (x, y - 5), (x + 3, y), (x + 9, y - 4), (x + 8, y + 4)], GOLD)


DRAW = (sumo, lastik, maskeli, kollu)


def hakem(p, m):
	s = "#e8a878"; bacak(p, 24, 36, 0 if m == 0 else 2, "#2f2440", 8); lit(p, 15, 20, 18, 17, WHITE, 3); [p.flat(17 + i * 5, 21, 2, 15, INK) for i in range(3)]
	orb(p, 24, 12, 9, 9, s); p.poly([(20, 21), (24, 24), (20, 27)], INK); p.poly([(28, 21), (24, 24), (28, 27)], INK); p.eye(20, 11, 3); p.eye(29, 11, 3); p.box(18, 15, 13, 4, "#6a4a3a", 1); p.line([(16, 6), (20, 4), (24, 6), (28, 4), (32, 6)], "#6a4a3a", 2)
	if m: p.ball(24, 20, 5, 4, "#7a2030")


def sampiyon(p, n):
	if n == 0:  # KOCA BURUN
		bacak(p, 24, 37, 0, "#ffb890", 7, 6, 8, "#2f2440"); lit(p, 9, 20, 30, 19, "#4a5ad8", 7); p.flat(15, 20, 4, 9, "#ffb890"); p.flat(29, 20, 4, 9, "#ffb890"); orb(p, 24, 12, 11, 10, "#ffb890"); p.eye(18, 7, 3); p.eye(30, 7, 3); orb(p, 24, 15, 8, 8, "#ff7a5a"); p.ball(21, 18, 1, 1, INK, None); p.ball(27, 18, 1, 1, INK, None); p.line([(13, 2), (21, 5)], INK, 3); p.line([(35, 2), (27, 5)], INK, 3)
	elif n == 1:  # BEBEK YÜZ
		bacak(p, 24, 38, 0, "#ffd8c0", 5, 6, 8, "#ffd8c0"); orb(p, 24, 31, 14, 10, "#ffd8c0"); p.poly([(10, 32), (38, 32), (34, 42), (24, 45), (14, 42)], WHITE); p.box(20, 32, 8, 4, "#5fc8ff", 1); orb(p, 24, 14, 15, 13, "#ffd8c0"); p.eye(17, 13, 4); p.eye(31, 13, 4); [p.ball(q, 19, 3, 2, "#ff9aa8", None) for q in (12, 36)]; p.ball(24, 21, 5, 4, "#5fc8ff"); p.ball(24, 21, 2, 2, GOLD); p.line([(24, 2), (27, -1), (24, -2)], "#8a5a3a", 2)
	elif n == 2:  # HALI GÖĞÜS
		bacak(p, 24, 37, 0, "#a86a4a", 7, 6, 8, "#8a2a3a"); lit(p, 8, 19, 32, 20, "#a86a4a", 8); r = random.Random(4); [p.line([(x, y), (x + r.choice((-2, 2)), y + 3)], "#3a2420", 1) for x in range(11, 38, 3) for y in range(21, 32, 4)]; p.box(10, 33, 28, 6, "#8a2a3a", 1); orb(p, 24, 11, 10, 9, "#a86a4a"); p.box(14, 13, 20, 9, "#3a2420", 4); p.ball(24, 16, 4, 2, "#e8434f"); p.eye(19, 9, 2); p.eye(29, 9, 2); p.box(14, 4, 21, 4, "#3a2420", 1)
	elif n == 3:  # KATLANIR ADAM: sandalyeden
		[p.line([(a, 24), (b, 46)], INK, 6) or p.line([(a, 24), (b, 46)], "#8f9cc8", 3) for a, b in ((12, 34), (36, 14))]; lit(p, 8, 24, 32, 7, "#5a6ac8", 2); lit(p, 9, 0, 30, 21, "#5a6ac8", 4); p.box(12, 20, 4, 6, "#8f9cc8"); p.box(32, 20, 4, 6, "#8f9cc8"); p.eye(17, 8, 4); p.eye(31, 8, 4); p.line([(11, 3), (20, 5)], INK, 2); p.line([(37, 3), (28, 5)], INK, 2); p.box(15, 14, 19, 5, "#2f2440", 1); [p.flat(17 + i * 4, 15, 3, 2, WHITE) for i in range(4)]
	else:  # ALTI PARMAK: gövdesi el
		s = "#ffcfa0"; bacak(p, 24, 40, 0, s, 4, 5, 8, "#e8434f")
		for i in range(6): a = -2.72 + i * .458; e = (24 + math.cos(a) * 21, 23 + math.sin(a) * 21); p.line([(24 + math.cos(a) * 8, 26 + math.sin(a) * 8), e], INK, 9); p.line([(24 + math.cos(a) * 8, 26 + math.sin(a) * 8), e], s, 6); p.ball(e[0], e[1], 3, 3, s, None); p.flat(int(e[0]) - 1, int(e[1]) - 2, 3, 2, "#ff8f9a")
		orb(p, 24, 28, 14, 12, s); p.box(11, 34, 27, 7, GOLD, 2); p.ball(24, 37, 3, 3, RED); p.eye(18, 24, 4); p.eye(30, 24, 4); p.line([(12, 18), (21, 21)], INK, 2); p.line([(36, 18), (27, 21)], INK, 2); p.box(19, 29, 11, 4, "#7a2030", 1)


def seyirci(p, m):
	c = ("#3fbf8a", "#ff8f4a")[m]; s = SKIN[(0, 2)[m]]; bacak(p, 24, 36, 1, "#4a5a9c", 8); lit(p, 14, 21, 20, 16, c, 4); orb(p, 24, 12, 9, 9, s); p.eye(20, 11, 3); p.eye(29, 11, 3); p.ball(24, 18, 4, 3, "#7a2030")
	if m: p.poly([(14, 8), (24, 1), (34, 8)], RED); p.box(20, -1, 9, 4, WHITE)
	else: p.poly([(14, 9), (16, 2), (32, 1), (35, 10), (26, 6)], "#7a4a2a"); p.box(18, 25, 13, 8, WHITE, 1); p.flat(20, 28, 8, 2, RED)


def ortak(p, k):
	"""İki huyun tek vücudu, belinde altın kemer."""
	if k == 0: sumo(p, 0); p.line([(24, 14), (24, 8)], INK, 12); p.line([(24, 14), (24, 8)], SKIN[1], 9); orb(p, 24, 5, 11, 7, TINT[1]); p.eye(20, 5, 3, 1); p.eye(29, 5, 3, 1); p.poly([(14, 1), (24, -4), (34, 1)], "#fff06a")
	elif k == 1: sumo(p, 0); orb(p, 24, 10, 12, 10, TINT[2]); p.flat(23, 1, 3, 15, WHITE); p.eye(18, 10, 3); p.eye(31, 10, 3); p.poly([(8, 20), (40, 20), (46, 34), (36, 26), (12, 26), (2, 34)], RED); agiz(p, 24, 17, 0)
	elif k == 2: kollu(p, 1); orb(p, 24, 29, 14, 11, SKIN[3]); p.box(11, 34, 27, 5, "#3f6ae0", 1); orb(p, 24, 2, 4, 3, "#2f2440")
	elif k == 3: lastik(p, 1); orb(p, 24, 9, 11, 9, TINT[2]); p.flat(23, 1, 3, 15, WHITE); p.eye(18, 9, 3, 1); p.eye(31, 9, 3, 1); p.poly([(16, 24), (8, 44), (15, 40)], RED); p.poly([(32, 24), (42, 42), (34, 40)], RED)
	elif k == 4: kollu(p, 0); p.line([(24, 22), (24, 14)], INK, 12); p.line([(24, 22), (24, 14)], SKIN[1], 9); orb(p, 24, 8, 12, 8, TINT[1]); [p.eye(24 + q, 8, 3, 1) for q in (-7, 0, 7)]; p.poly([(13, 3), (24, -3), (36, 3)], "#fff06a")
	else: kollu(p, 1); orb(p, 24, 11, 10, 9, TINT[2]); p.poly([(14, 13), (34, 13), (32, 7), (16, 7)], RED); [p.eye(24 + q, 10, 2) for q in (-6, 0, 6)]; agiz(p, 24, 17, 2, 3)
	p.box(10, 37, 28, 5, GOLD, 1); p.ball(24, 39, 3, 3, RED)


def guresci(n):
	p = Pen()
	if n < 16: DRAW[n // 4](p, n % 4)
	elif n < 18: hakem(p, n - 16)
	elif n < 23: sampiyon(p, n - 18)
	elif n < 25: seyirci(p, n - 23)
	elif n < 31: ortak(p, n - 25)
	else:
		maskeli(p, 0); px = p.im.load()
		for x in range(48):
			for y in range(48):
				if px[x, y][3] and sum(px[x, y][:3]) > 150: px[x, y] = (255, min(255, 120 + sum(px[x, y][:3]) // 4), 50, 255)
	return p.out()


def el(p, c, acik):
	"""Altı parmak; bilek altta."""
	lit(p, 15, 34, 18, 12, tone(c, -.2) if c != WHITE else c, 3); p.flat(16, 38, 16, 2, WHITE)
	if acik:
		for i in range(6): a = -2.85 + i * .51; e = (24 + math.cos(a) * 19, 24 + math.sin(a) * 19); p.line([(24, 25), e], INK, 9); p.line([(24, 25), e], c, 6); p.ball(e[0], e[1], 3, 3, c, None)
		orb(p, 24, 26, 12, 11, c)
	else: orb(p, 24, 22, 17, 15, c); [p.box(6 + i * 6, 12 - (i in (2, 3)) * 2, 7, 13, c, 3) for i in range(6)]; p.box(12, 25, 20, 7, tone(c, -.12), 3)


def sey(n):
	p = Pen(); d = p.d
	if n < 4: el(p, ("#ff3f4a", "#ff3f4a", "#ffcfa0", "#ffcfa0")[n], n % 2 == 0)
	elif n == 4: [p.line([(a, 24), (b, 46)], INK, 6) or p.line([(a, 24), (b, 46)], "#c8d0e8", 3) for a, b in ((12, 36), (36, 12))]; lit(p, 9, 22, 30, 7, "#e8434f", 2); lit(p, 10, 2, 28, 16, "#e8434f", 3); p.eye(18, 9, 3); p.eye(30, 9, 3); [p.box(q, 16, 3, 8, "#c8d0e8") for q in (12, 33)]
	elif n == 5: lit(p, 0, 17, 48, 13, "#7a3a2a", 3); orb(p, 24, 24, 13, 12, GOLD); [orb(p, q, 24, 5, 6, GOLD) for q in (6, 42)]; p.poly([(24, 14), (27, 21), (34, 22), (29, 27), (30, 34), (24, 30), (18, 34), (19, 27), (14, 22), (21, 21)], RED)
	elif n == 6: lit(p, 0, 14, 48, 9, "#a8784a", 2); [p.line([(a, 23), (b, 45)], INK, 6) or p.line([(a, 23), (b, 45)], "#c8d0e8", 3) for a, b in ((8, 4), (8, 14), (40, 34), (40, 44))]
	elif n == 7: lit(p, 11, 2, 26, 44, "#e8434f", 6); p.box(13, 2, 22, 5, "#c8d0e8", 2); p.box(13, 41, 22, 5, "#c8d0e8", 2); p.poly([(12, 18), (36, 12), (36, 24), (12, 30)], WHITE); p.eye(19, 20, 4); p.eye(30, 18, 4); p.ball(25, 34, 5, 4, "#7a2030")
	elif n == 8: p.box(18, 0, 12, 8, "#8a5a3a"); orb(p, 24, 24, 18, 17, GOLD); orb(p, 24, 24, 7, 7, "#e8a82a"); p.line([(38, 38), (46, 46)], INK, 6); orb(p, 38, 38, 5, 5, RED)
	elif n == 9: p.poly([(24, 3), (30, 17), (45, 18), (33, 28), (37, 43), (24, 34), (11, 43), (15, 28), (3, 18), (18, 17)], GOLD); p.eye(20, 22, 2); p.eye(28, 22, 2); p.ball(24, 28, 2, 2, "#7a2030")
	elif n == 10: [p.ball(x, y, r, r, c, None) for x, y, r, c in ((14, 28, 10, "#d8dcf0"), (28, 22, 12, WHITE), (38, 32, 8, "#d8dcf0"), (24, 34, 9, WHITE))]
	elif n == 11:  # alkışlayan dev el (sağa bakar, yandan)
		lit(p, 14, 10, 13, 36, "#ffcfa0", 5); [p.box(10 + (i % 2), 0 + i * 5, 12, 6, "#ffcfa0", 2) for i in range(6)]; p.line([(26, 24), (38, 16)], INK, 9); p.line([(26, 24), (38, 16)], "#ffcfa0", 6); p.box(11, 38, 19, 9, RED, 2)
	elif n == 12: lit(p, 17, 6, 14, 41, "#c8d0e8", 2); [lit(p, 12, 10 + i * 12, 24, 9, (RED, WHITE, "#3f6ae0")[i], 3) for i in range(3)]; orb(p, 24, 5, 7, 5, GOLD)
	elif n == 13:
		for i, c in enumerate(("#3fbf8a", "#ffc93a", "#7a5ae0")): x = 8 + i * 16; [p.line([(x + q * 5, 30), (x + q * 7, 14)], INK, 5) or p.line([(x + q * 5, 30), (x + q * 7, 14)], SKIN[i], 2) for q in (-1, 1)]; lit(p, x - 7, 27, 14, 21, c, 3); orb(p, x, 19, 6, 6, SKIN[i]); p.ball(x, 22, 2, 2, "#7a2030", None); [p.flat(x + q, 16, 2, 2, INK) for q in (-3, 2)]
	elif n == 14: p.box(21, 20, 6, 26, "#4a4a6a", 2); orb(p, 24, 12, 9, 10, "#8f9cc8"); [p.line([(16, 6 + i * 4), (32, 6 + i * 4)], "#5a6488", 1) for i in range(4)]; p.eye(20, 12, 2); p.eye(28, 12, 2)
	else: r = random.Random(3); [p.box(r.randrange(42), r.randrange(42), 5, 4, r.choice(TINT + (RED, WHITE))) for _ in range(20)]
	return p.out()


def small(t, m, size): p = Pen(); DRAW[t](p, m); return p.im.resize((size, size), Image.BOX if size < 40 else 0)


def put(p, im, x, y): p.im.paste(im, (int(x), int(y)), im); p.d = ImageDraw.Draw(p.im)


def simge(n):
	p = Pen(32, 32); d = p.d; fit = lambda im, s: im.resize((s, s), Image.BOX)
	if n < 4: p.box(0, 0, 32, 32, tone(TINT[n], -.45), 5); put(p, small(n, 0, 30), 1, 1)
	elif n < 14:
		a, b = PAIRS[n - 4] if n < 10 else (n - 10, n - 10); p.poly([(0, 0), (31, 0), (0, 31)], tone(TINT[a], -.4), None); p.poly([(31, 0), (31, 31), (0, 31)], tone(TINT[b], -.4 if a != b else -.15), None); p.line([(12, 18), (19, 13)], INK, 5); p.line([(12, 18), (19, 13)], RED, 3); d.rectangle((0, 0, 31, 31), outline=INK); put(p, small(a, 0, 20), 0, 11); put(p, small(b, 0, 20), 12, 0)
	elif n < 18: p.ball(16, 16, 15, 15, "#5a4a1a"); put(p, small(n - 14, 3, 29), 1, 1)
	elif n < 24: p.box(0, 0, 32, 32, "#64324a", 6); put(p, fit(guresci(n + 7), 30), 1, 1)
	else:
		p.ball(16, 16, 15, 15, ("#6a2a3a", "#3a6ab8", "#8a6a1a")[n - 24]); put(p, fit(sey((0, 13, 5)[n - 24]), 28), 2, 2)
	return p.im.resize((64, 64), 0)


# duvar, ikinci ton, vurgu
SALON = (("#5a3f6e", "#4a3260", "#ff9a5a"), ("#2f4a5a", "#263c4c", "#8fe0c8"), ("#ffb878", "#ff9a7a", "#fff06a"), ("#2a2c5e", "#20214a", "#ff7fd0"))


def salon(n):
	W, H = 320, 169; a, b, c = SALON[n]; p = Pen(W, H); d = p.d; r = random.Random(n * 7 + 3)
	d.rectangle((0, 0, W, H), fill=b)
	if n == 0:
		[d.rectangle((x, 0, x + 19, 90), fill=a) for x in range(0, W, 40)]
		for x in (24, 104, 190, 270): p.box(x, 14, 34, 20, tone(c, -.1), 1); p.flat(x + 3, 17, 28, 3, WHITE); p.eye(x + 11, 25, 3); p.eye(x + 23, 25, 3)
	elif n == 1:
		d.rectangle((0, 0, W, 90), fill=a); [d.line((x, 0, x + 60, 90), fill=tone(a, .25), width=1) or d.line((x + 60, 0, x, 90), fill=tone(a, .25), width=1) for x in range(-60, W, 10)]; [p.box(x, 0, 6, 92, "#6a8a9a") for x in (52, 157, 262)]; [p.ball(x, 30, 9, 9, "#ff5a5a") or p.ball(x, 30, 4, 4, WHITE, None) for x in (20, 300)]
	elif n == 2:
		for y in range(0, 60, 6): d.rectangle((0, y, W, y + 5), fill=tone("#ff8f8a", y / 90))
		p.ball(240, 46, 24, 24, "#fff06a", None); d.rectangle((0, 58, W, 90), fill="#3f9fd0"); [d.line((x, y, x + 9, y), fill="#a8e8f8") for x in range(0, W, 21) for y in (64 + x % 3 * 4, 76 + x % 4 * 2)]
		for x in (28, 128): d.line((x, 92, x + 6, 26), fill=INK, width=6); d.line((x, 92, x + 6, 26), fill="#a86a4a", width=4); [p.poly([(x + 6, 26), (x + 6 + q * 14, 18 + abs(q) * 3), (x + 6 + q * 24, 32 + abs(q) * 4)], "#3fa86a") for q in (-1, 1, -.6, .6)]
	else:
		[p.flat(r.randrange(W), r.randrange(60), 1, 1, WHITE) for _ in range(70)]; orb(p, 262, 26, 14, 14, "#ffe8b0"); p.eye(258, 25, 3); p.eye(267, 25, 3)
		for x in range(0, W, 26): h = r.randrange(22, 58); p.box(x, 92 - h, 25, h + 4, a); [p.flat(x + 4 + i * 6, 96 - h + j * 8, 3, 4, r.choice((c, "#ffe27a", b))) for i in range(3) for j in range(h // 9)]
	# Seyirci: üç sıra, önü bariyer.
	for j in range(4):
		y = 84 + j * 11; d.rectangle((0, y + 6, W, y + 17), fill=tone(b, -.25 + j * .04))
		for x in range(-3 + j * 4, W, 11):
			if r.random() < .9:
				q = r.choice(("#3fbf8a", "#e8434f", "#3f9ff0", "#ffc93a", "#fff6e4", "#b07ae0")); s = r.choice(SKIN[:3] + ("#8a5a4a",)); up = r.random() < .3; k = tone
				if up: d.line((x, y + 8, x - 1, y - 3), fill=k(s, -.15), width=2); d.line((x + 7, y + 8, x + 8, y - 3), fill=k(s, -.15), width=2)
				p.flat(x, y + 6, 8, 8, k(q, -.3 + j * .05)); p.flat(x + 1, y - 1, 6, 7, k(s, -.22 + j * .05)); p.flat(x + 2, y + 1, 1, 2, INK); p.flat(x + 5, y + 1, 1, 2, INK)
				if r.random() < .5: p.flat(x + 1, y - 2, 6, 2, k(r.choice(("#5a3426", "#2f2440", "#ffd84a")), -.1))
	d.rectangle((0, 129, W, H), fill=tone(a, -.45)); d.rectangle((0, 127, W, 131), fill=tone(c, -.15)); d.line((0, 126, W, 126), fill=INK); d.line((0, 132, W, 132), fill=INK)
	return p.out()


SHEETS = {"guresci": (guresci, 32), "sey": (sey, 16), "simge": (simge, 27), "salon": (salon, 4)}


def build(name):
	draw, count = SHEETS[name]; cells = [draw(i) for i in range(count)]; w, h = cells[0].size
	page = Image.new("RGBA", (w * count, h)); [page.paste(cell, (i * w, 0)) for i, cell in enumerate(cells)]
	page.save(os.path.join(ART, "gr_%s.png" % name)); print("gr_" + name, page.size)
	return cells


if __name__ == "__main__":
	args = sys.argv[1:]; shown = [build(key) for key in ([a for a in args if a in SHEETS] or SHEETS)]
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGB", (1350, 1500), (104, 96, 130)); y = 0
			for cells in shown:
				x = 0; w, h = cells[0].size
				for cell in cells:
					if x + w > 1350: x = 0; y += h + 4
					out.paste(cell, (x, y), cell); x += w
				y += h + 8
			out.crop((0, 0, 1350, min(1500, y))).save(path)
