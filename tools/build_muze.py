"""19. kat MÜZE HIRSIZI resimleri • python -X utf8 tools/build_muze.py [hirsiz|bekci|eser|sey|simge|salon|önizleme.png]

mz_hirsiz: pandomimci hırsız, 8 kare 96x96 (ayakta, iki adım, sersem, 4 mermer poz). Koşarken kolları yukarıdadır: ganimet kulesi oyunda ellerinin üstüne çizilir.
mz_bekci: 21 kare 96x96: bekçi (2 yürüyüş, 2 koşu, hayran, yerde, taş), ziyaretçi (7-11: ikisi iki adım, üçüncüsü tek kare), çocuk (12), rakip hırsız (13), süpürge (14), 6 ortak (15-20).
mz_eser: 4 cins x (3 çeşit + evrim) + 4 baş eser, 20 kare 96x96.   mz_sey: 12 kare 96x96.   mz_simge: 27 simge 64x64 (4 huy, 6 karışım, 4 çift, 4 evrim, 6 ortak, 3 son).
mz_salon: 4 salon 640x338; duvar 118. satırda biter, altı zemindir. Eserleri, camı ve kapıları oyun çizer.
Sıralar scripts/w3/kat/w3_kat_muze.gd ve w3_muze_depo.gd ile aynıdır.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, tone
from build_gulle import lit, orb

TINT = ("#ff8f6a", "#c8d4ee", "#4fb8ff", "#ffd84a")
PAIRS = ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3))
SKIN = ("#ffcfa0", "#d8986a", "#ff9cc4", "#a8d86a")
HAIR = "#2f2440"


def boya(p, f):
	"""Mürekkebi bırakıp geri kalanı tek renge çevirir: mermer ve altın."""
	px = p.im.load()
	for x in range(p.im.width):
		for y in range(p.im.height):
			r, g, b, a = px[x, y]
			if a and r + g + b > 110: px[x, y] = f((r * 3 + g * 5 + b * 2) // 10) + (255,)


def mermer(v): v = 118 + v * 130 // 255; return (min(255, v - 6), min(255, v), min(255, v + 14))
def altin(v): return (255 if v > 90 else 214, min(255, 96 + v * 150 // 255), 40 + v // 6)


def kol(p, dots, c, w=4, el=None):
	p.line(dots, INK, w + 3); p.line(dots, c, w); x, y = dots[-1]; p.ball(x, y, 3, 3, el or c)


def bacak(p, x, y, a, b, c="#3a3450", shoe=INK, w=4, wide=4):
	"""a ve b: iki ayağın yana ve yukarı kayması."""
	for s, (k, up) in ((-1, a), (1, b)): kol(p, [(x + s * wide, y), (x + s * wide + k, y + 9 - up)], c, w); p.box(x + s * wide + k - 3, y + 8 - up, 8, 5, shoe, 2)


def yuz(p, x, y, m=0):
	"""Beyaz pandomim yüzü, göz bandı, bere."""
	orb(p, x, y, 9, 9, "#fff6e4"); p.poly([(x - 10, y - 4), (x + 10, y - 4), (x + 9, y + 3), (x + 3, y + 3), (x, y + 1), (x - 3, y + 3), (x - 9, y + 3)], HAIR); p.eye(x - 4, y - 1, 2); p.eye(x + 5, y - 1, 2)
	[p.flat(x + q * 6 - 1, y + 4, 3, 2, "#ff8fa0") for q in (-1, 1)]; p.line([(x - 6, y + 5), (x - 2, y + 6), (x, y + 5), (x + 2, y + 6), (x + 6, y + 5)], HAIR, 2)
	if m: p.ball(x, y + 8, 3, 2, "#7a2030")
	p.poly([(x - 11, y - 5), (x - 9, y - 10), (x + 3, y - 12), (x + 13, y - 8), (x + 11, y - 5)], RED); p.flat(x + 1, y - 14, 2, 3, INK); p.flat(x - 6, y - 9, 7, 1, tone(RED, .4))


def govde(p, x, y, h=15):
	lit(p, x - 7, y, 15, h, WHITE, 4); [p.flat(x - 6, y + 3 + i * 4, 13, 2, HAIR) for i in range(h // 4)]


def hirsiz(n):
	p = Pen(); x = 24
	if n < 3:
		bacak(p, x, 35, ((0, 0), (-5, 0), (4, 5))[n], ((0, 0), (5, 5), (-4, 0))[n]); govde(p, x, 22)
		for q in (-1, 1): kol(p, [(x + q * 7, 25), (x + q * 14, 20), (x + q * 11, 5)], WHITE, 3)
		yuz(p, x, 16)
	elif n == 3:
		bacak(p, x, 35, (-7, 6), (7, 6)); govde(p, x, 22); [kol(p, [(x + q * 7, 25), (x + q * 18, 23), (x + q * 21, 31)], WHITE, 3) for q in (-1, 1)]; yuz(p, x, 16, 1); [p.line([(x + q * 5 - 2, 13), (x + q * 5 + 2, 17)], RED, 1) for q in (-1, 1)]
	elif n == 4:  # göğü gösterir
		bacak(p, x, 35, (-5, 0), (4, 0)); govde(p, x, 22); kol(p, [(x + 7, 25), (x + 14, 14), (x + 19, 4)], WHITE, 3); kol(p, [(x - 7, 25), (x - 15, 28), (x - 8, 33)], WHITE, 3); yuz(p, x - 1, 16)
	elif n == 5:  # balerin
		kol(p, [(x + 3, 35), (x + 13, 31), (x + 4, 27)], "#3a3450", 4); bacak(p, x - 3, 35, (3, 0), (-3, 0)); govde(p, x - 2, 22); p.poly([(8, 37), (13, 32), (32, 32), (38, 37), (30, 39), (16, 39)], "#ff9cc4"); kol(p, [(x + 5, 25), (x + 13, 13), (x + 3, 3)], WHITE, 3); kol(p, [(x - 9, 25), (x - 17, 13), (x - 5, 3)], WHITE, 3); yuz(p, x - 2, 16)
	elif n == 6:  # pazı gösterir
		bacak(p, x, 35, (-6, 0), (6, 0), wide=5); govde(p, x, 22); [kol(p, [(x + q * 7, 25), (x + q * 18, 25), (x + q * 17, 14)], WHITE, 5) for q in (-1, 1)]; yuz(p, x, 16)
	else:  # klozette düşünür
		lit(p, 14, 33, 20, 12, WHITE, 3); kol(p, [(x + 2, 36), (x + 13, 35), (x + 13, 45)], "#3a3450", 4); govde(p, x - 2, 21); kol(p, [(x + 5, 26), (x + 14, 31), (x + 7, 23)], WHITE, 3); yuz(p, x - 1, 15)
	if n > 3: boya(p, mermer)
	return p.out()


def bekci_govde(p, n):
	c = "#3f62c8"; s = SKIN[0]; run = n in (2, 3); x = 24
	if n == 5:  # yerde
		lit(p, 8, 32, 24, 13, c, 5); p.box(29, 34, 4, 11, GOLD, 1); [kol(p, [(9, 36 + i * 6), (1, 34 + i * 9)], "#2f3a78", 4) for i in range(2)]; orb(p, 37, 36, 9, 8, s); [p.line([(q - 2, 33), (q + 2, 37)], INK, 1) or p.line([(q + 2, 33), (q - 2, 37)], INK, 1) for q in (34, 41)]; p.ball(38, 41, 3, 2, "#7a2030"); p.poly([(30, 24), (43, 20), (47, 27), (33, 30)], "#2f3a78"); return
	a, b = {0: ((0, 0), (0, 0)), 1: ((-4, 0), (4, 3)), 2: ((-8, 1), (8, 6)), 3: ((6, 6), (-6, 0))}.get(n, ((0, 0), (0, 0)))
	bacak(p, x, 36, a, b, "#2f3a78", INK, 5, 5); lit(p, 13, 20, 23, 18, c, 6); p.box(13, 32, 23, 4, INK); p.flat(22, 32, 5, 4, GOLD); p.poly([(20, 21), (28, 21), (24, 30)], WHITE); p.flat(23, 23, 3, 7, RED); p.ball(31, 26, 2, 2, GOLD)
	if run: [kol(p, [(x + q * 10, 25), (x + q * 18, 22), (x + 20 * q, 12)], c, 4, s) for q in (-1, 1)]
	elif n in (4, 6): [kol(p, [(x + q * 10, 25), (x + q * 17, 30), (x + q * 6, 28)], c, 4, s) for q in (-1, 1)]
	else: kol(p, [(14, 25), (8, 33)], c, 4, s); kol(p, [(34, 25), (41, 30)], c, 4, s); p.box(40, 26, 8, 5, "#8f9cb8", 1)
	orb(p, x, 12, 10, 9, s); p.poly([(13, 7), (14, 1), (34, 1), (35, 7)], "#2f3a78"); p.box(11, 6, 27, 4, INK, 1); p.ball(24, 4, 2, 2, GOLD)
	if n == 4: [p.poly([(q - 4, 10), (q - 2, 8), (q, 10), (q + 2, 8), (q + 4, 10), (q, 15)], "#ff4f7a") for q in (19, 30)]
	else: p.eye(19, 12, 3); p.eye(30, 12, 3)
	orb(p, 25, 15, 4, 3, "#ff9a7a"); p.poly([(17, 18), (24, 16), (32, 18), (28, 20), (20, 20)], "#6a4030") if n != 2 and n != 3 else p.ball(25, 20, 5, 3, "#7a2030")


def ziyaret(p, k, m):
	c = ("#ff8f4a", "#8a5ae0", "#3fbf8a")[k]; s = SKIN[(1, 2, 0)[k]]; bacak(p, 24, 36, (-3, 0) if m else (0, 0), (4, 4) if m else (0, 0), "#4a4a6a", INK)
	if k == 1: p.poly([(17, 21), (31, 21), (37, 39), (11, 39)], c); p.flat(19, 26, 10, 2, GOLD)
	else: lit(p, 14, 21, 21, 17, c, 5)
	kol(p, [(15, 25), (9, 33)], c, 4, s); kol(p, [(33, 25), (40, 19)], c, 4, s); p.box(37, 13, 9, 7, "#4a4a6a", 1); p.ball(41, 16, 2, 2, "#8fe0ff")
	orb(p, 24, 12, 9, 9, s); p.eye(20, 12, 3); p.eye(29, 12, 3); p.ball(24, 18, 3, 2, "#7a2030")
	if k == 0: p.poly([(11, 7), (37, 7), (31, 1), (17, 1)], "#ffe27a")
	elif k == 1: orb(p, 24, 1, 6, 5, "#e8434f"); p.poly([(15, 8), (24, 2), (33, 8), (24, 6)], "#e8434f")
	else: [p.line([(16 + i * 4, 6), (15 + i * 4, -1)], INK, 4) or p.line([(16 + i * 4, 6), (15 + i * 4, 0)], "#3af0d0", 2) for i in range(5)]


def ortak(p, k):
	"""İki eserin birleşimi: sergide kalır, kendi numarasını yapar."""
	if k == 0: lit(p, 8, 2, 32, 34, GOLD, 2); p.box(12, 6, 24, 26, "#5a6488"); orb(p, 24, 18, 11, 13, "#c8d4ee"); p.eye(19, 15, 4); p.eye(30, 15, 4); p.box(22, 18, 5, 8, "#aab8d8", 1); p.flat(18, 28, 12, 2, INK)
	elif k == 1: orb(p, 24, 24, 16, 15, "#4fb8ff"); lit(p, 12, 6, 24, 20, GOLD, 2); p.box(15, 9, 18, 14, "#ff8f6a"); p.eye(20, 15, 3); p.eye(28, 15, 3); p.flat(21, 20, 7, 1, INK); [p.ball(8 + i * 8, 32, 2, 2, WHITE, None) for i in range(5)]
	elif k == 2: lit(p, 11, 1, 26, 18, GOLD, 2); p.box(14, 4, 20, 12, "#ff8f6a"); p.eye(20, 10, 3); p.eye(29, 10, 3); orb(p, 24, 25, 17, 7, WHITE); p.ball(24, 24, 12, 4, "#4fb8ff"); lit(p, 16, 30, 17, 10, WHITE, 3)
	elif k == 3: orb(p, 24, 27, 14, 12, "#c8d4ee"); p.box(17, 4, 15, 12, "#4fb8ff", 2); p.box(13, 1, 23, 6, "#4fb8ff", 2); p.eye(18, 24, 4); p.eye(31, 24, 4); p.box(22, 27, 5, 6, "#aab8d8", 1); p.ball(24, 36, 5, 2, "#7a2030")
	elif k == 4: lit(p, 11, 2, 27, 15, WHITE, 4); orb(p, 24, 15, 10, 11, "#c8d4ee"); p.eye(20, 13, 3); p.eye(29, 13, 3); p.flat(20, 20, 9, 2, INK); orb(p, 24, 28, 17, 7, WHITE); lit(p, 16, 32, 17, 9, WHITE, 3); p.poly([(15, 5), (18, 0), (24, 4), (30, 0), (34, 5)], GOLD)
	else: [p.line([(24, 16), (24 + q, 3)], INK, 5) or p.line([(24, 16), (24 + q, 3)], "#3fbf6a", 3) or orb(p, 24 + q, 3, 5, 4, "#ff6fb0") for q in (-12, 0, 12)]; orb(p, 24, 20, 17, 8, WHITE); p.ball(24, 19, 12, 4, "#6a4030"); lit(p, 15, 26, 19, 13, "#4fb8ff", 4); p.eye(20, 31, 3); p.eye(29, 31, 3)
	lit(p, 9, 39, 31, 8, "#8a5a6a", 1); p.flat(19, 41, 11, 3, GOLD)


def bekci(n):
	p = Pen()
	if n < 7:
		bekci_govde(p, n)
		if n == 6: boya(p, mermer)
	elif n in (7, 8, 9, 10, 11): ziyaret(p, (n - 7) // 2, (n - 7) % 2)
	elif n == 12:  # okul çocuğu
		bacak(p, 24, 38, (-4, 0), (4, 3), "#ffcfa0", RED, 3); lit(p, 16, 26, 17, 14, "#ffd84a", 4); kol(p, [(17, 29), (9, 22)], "#ffd84a", 3, SKIN[0]); kol(p, [(32, 29), (39, 22)], "#ffd84a", 3, SKIN[0]); orb(p, 24, 17, 11, 10, SKIN[0]); p.eye(19, 17, 4); p.eye(30, 17, 4); p.ball(24, 24, 4, 2, "#7a2030"); p.poly([(13, 12), (16, 5), (33, 5), (36, 12)], RED); p.box(30, 9, 11, 4, RED, 1)
	elif n == 13:  # rakip hırsız
		bacak(p, 24, 36, (-7, 1), (6, 6)); lit(p, 14, 21, 20, 17, "#8a3fb8", 5); [kol(p, [(24 + q * 9, 25), (24 + q * 15, 18), (24 + q * 12, 5)], "#8a3fb8", 4, "#a8d86a") for q in (-1, 1)]; orb(p, 24, 14, 9, 9, "#a8d86a"); p.box(14, 9, 21, 7, HAIR, 1); p.eye(20, 12, 2); p.eye(30, 12, 2); p.box(19, 19, 11, 3, WHITE); p.poly([(13, 8), (24, 0), (35, 8)], HAIR)
	elif n == 14:  # süpürge
		orb(p, 24, 32, 21, 12, "#5a6488"); orb(p, 24, 28, 18, 9, "#8f9cc8"); p.eye(17, 26, 5); p.eye(32, 26, 5); p.box(12, 36, 25, 7, "#7a2030", 2); [p.poly([(14 + i * 5, 36), (18 + i * 5, 36), (16 + i * 5, 40)], WHITE) for i in range(5)]; p.box(21, 14, 7, 6, RED, 1)
	else: ortak(p, n - 15)
	return p.out()


def cerceve(p, w=32, h=38, c=GOLD, ic="#6a4a7a"):
	x, y = 24 - w // 2, 24 - h // 2; lit(p, x, y, w, h, c, 2); p.box(x + 4, y + 4, w - 8, h - 8, ic); [p.ball(a, b, 2, 2, tone(c, .3)) for a in (x + 2, x + w - 3) for b in (y + 2, y + h - 3)]


def eser(n):
	p = Pen(); t, v = divmod(n, 4)
	if n == 0:
		cerceve(p, 32, 40, GOLD, "#5a8a6a"); p.poly([(14, 40), (18, 32), (31, 32), (35, 40)], "#3a2a3a"); p.ball(24, 22, 10, 12, HAIR); orb(p, 24, 22, 7, 9, "#ffd8a8"); [p.eye(q, 20, 2) for q in (20, 28)]; p.eye(24, 15, 2); p.line([(20, 27), (23, 28), (28, 26)], "#a03a3a", 1)
	elif n == 1:
		cerceve(p, 34, 36, "#c86a3a", "#8a3a4a"); orb(p, 24, 24, 9, 9, "#ffb890"); p.poly([(18, 30), (31, 30), (28, 40), (24, 36), (20, 41)], "#ffb890"); p.eye(20, 22, 3); p.eye(29, 22, 3); p.poly([(15, 17), (15, 9), (20, 13), (24, 8), (28, 13), (33, 9), (33, 17)], GOLD); p.line([(21, 30), (28, 30)], INK, 2)
	elif n == 2:
		cerceve(p, 36, 34, "#5a6ac8", "#ffe8b0"); p.poly([(15, 37), (19, 31), (30, 31), (34, 37)], "#2f3a78"); orb(p, 24, 24, 9, 8, "#ff9a5a"); [p.poly([(24 + q * 8, 20), (24 + q * 9, 11), (24 + q * 3, 17)], "#ff9a5a") for q in (-1, 1)]; p.eye(20, 23, 3); p.eye(29, 23, 3); p.ball(24, 27, 1, 1, RED); p.poly([(20, 32), (24, 34), (20, 36)], RED); p.poly([(28, 32), (24, 34), (28, 36)], RED)
	elif n == 3:
		cerceve(p, 40, 44, GOLD, "#8a2a5a"); orb(p, 24, 26, 12, 14, "#ffd8a8"); [p.eye(a, b, 3, k) for a, b, k in ((18, 20, 0), (30, 20, 1), (24, 15, 0), (24, 24, 0), (17, 28, 1), (31, 28, 0), (24, 32, 1))]; p.ball(24, 38, 4, 2, "#7a2030")
	elif t == 1:
		c = ("#d8e0f0", "#e8d8c8", "#c8d4ee", "#f0f4ff")[v]; r = 11 if v < 3 else 14
		lit(p, 15, 41, 19, 6, "#8f9cb8", 1); p.poly([(12, 41), (16, 33), (32, 33), (36, 41)], c); lit(p, 19, 28, 11, 8, c, 2); orb(p, 24, 19, r, r + 1, c)
		if v == 0: [orb(p, 15 + i * 4, 31 + (i % 2) * 3, 3, 4, c) for i in range(5)]; [orb(p, 14 + i * 5, 8, 3, 3, c) for i in range(5)]; p.eye(20, 18, 3); p.eye(29, 18, 3); p.box(23, 19, 4, 7, tone(c, -.12), 1)
		elif v == 1: p.eye(18, 14, 3); p.eye(31, 14, 3); orb(p, 20, 22, 4, 6, tone(c, -.08)); orb(p, 29, 22, 4, 6, tone(c, -.08)); p.flat(19, 29, 11, 2, INK); p.ball(24, 5, 5, 4, tone(c, -.1))
		elif v == 2: p.box(12, 15, 25, 7, INK, 2); p.flat(14, 16, 4, 2, "#8fe0ff"); p.flat(27, 16, 4, 2, "#8fe0ff"); p.box(23, 20, 4, 6, tone(c, -.12), 1); p.line([(20, 28), (27, 28), (30, 26)], INK, 2); [p.line([(17 + i * 3, 7), (16 + i * 4, 1)], INK, 3) for i in range(5)]
		else: [p.line([(q - 3, 19), (q + 3, 19)], INK, 2) for q in (18, 31)]; p.ball(24, 29, 6, 5, "#7a2030"); p.box(22, 20, 5, 6, tone(c, -.12), 1); [p.poly([(24 + q * (6 + i * 3), 8 - i), (24 + q * (13 + i * 2), 1 + i * 4), (24 + q * (13 + i), 8 + i * 4)], GOLD) for q in (-1, 1) for i in range(3)]
	elif t == 2:
		c = ("#4f9fe8", "#e8763a", "#3fbf8a", "#7a4ae0")[v]
		if v == 1: [kol(p, [(24 + q * 7, 12), (24 + q * 17, 14), (24 + q * 13, 26)], c, 3) for q in (-1, 1)]
		orb(p, 24, 28, 15 if v != 1 else 13, 14, c); lit(p, 18, 8, 13, 12, c, 2); lit(p, 14, 4, 21, 6, c, 2); lit(p, 17, 41, 15, 6, c, 1)
		if v == 0: p.box(10, 24, 29, 9, WHITE, 1); [p.ball(13 + i * 6, 28, 2, 2, c, None) for i in range(5)]; p.eye(20, 28, 4); p.eye(30, 28, 4)
		elif v == 1: [p.line([(14 + i * 7, 24), (14 + i * 7, 31)], INK, 2) or p.ball(14 + i * 7, 22, 2, 2, INK) or p.line([(12 + i * 7, 35), (14 + i * 7, 31), (17 + i * 7, 35)], INK, 1) for i in range(4)]; p.eye(24, 13, 3)
		elif v == 2: p.eye(18, 23, 3); p.eye(30, 23, 3); p.poly([(13, 30), (18, 33), (22, 30), (27, 33), (31, 30), (36, 32), (30, 39), (18, 39)], "#1f4a3a"); p.line([(30, 6), (27, 12), (31, 16)], INK, 1)
		else: p.ball(24, 27, 11, 10, HAIR); [p.ball(24, 27, r, r, q) for r, q in ((8, "#ff6fb0"), (5, HAIR), (2, WHITE))]; [p.poly([(24 + math.cos(a) * 12, 27 + math.sin(a) * 11), (24 + math.cos(a + .35) * 12, 27 + math.sin(a + .35) * 11), (24 + math.cos(a + .17) * 7, 27 + math.sin(a + .17) * 6)], WHITE) for a in [i * .785 for i in range(8)]]
	elif t == 3:
		c = (WHITE, "#ff9cc4", "#c8f0d8", WHITE)[v]
		lit(p, 13, 2, 23, 18, c, 3); p.box(30, 5, 4, 3, "#8f9cb8"); orb(p, 24, 24, 17, 8, c); p.ball(24, 23, 12, 5, "#4fb8ff"); p.poly([(13, 29), (35, 29), (31, 41), (17, 41)], c); lit(p, 14, 40, 21, 7, c, 2); p.eye(19, 11, 3); p.eye(28, 11, 3)
		if v == 1: [kol(p, [(24 + q * 14, 27), (24 + q * 20, 34), (24 + q * 18, 44)], c, 3) for q in (-1, 1)]; p.ball(24, 16, 3, 2, "#7a2030")
		if v == 2: p.line([(17, 37), (22, 40), (30, 37), (32, 31)], INK, 7); p.line([(17, 37), (22, 40), (30, 37), (32, 31)], "#ffe14a", 4); p.poly([(20, 33), (27, 43), (30, 41), (23, 31)], "#c8d0e8")
		if v == 3: boya(p, altin); p.poly([(13, 4), (13, -2), (18, 2), (24, -3), (30, 2), (36, -2), (36, 4)], GOLD); [p.ball(q, 4, 1, 1, RED, None) for q in (18, 24, 30)]
	elif n == 16:  # altı dişli dinozor
		c = "#fff0c8"; p.poly([(2, 20), (12, 6), (30, 4), (46, 14), (46, 25), (28, 27), (26, 32), (4, 32)], c); p.poly([(6, 33), (30, 33), (45, 30), (42, 40), (12, 44)], tone(c, -.1)); p.ball(18, 15, 6, 6, HAIR); p.eye(18, 15, 3); p.ball(38, 15, 2, 2, HAIR); [p.poly([(12 + i * 6, 26), (17 + i * 6, 26), (14 + i * 6, 33)], WHITE) for i in range(6)]
	elif n == 17:  # dev altı parmak
		c = "#e8a07a"; lit(p, 13, 34, 23, 13, "#8f9cb8", 1)
		for i in range(6): a = -2.75 + i * .47; e = (24 + math.cos(a) * 20, 24 + math.sin(a) * 20); p.line([(24, 25), e], INK, 9); p.line([(24, 25), e], c, 6); p.ball(e[0], e[1], 3, 3, "#ff6fb0", None)
		orb(p, 24, 27, 13, 11, c); p.eye(24, 26, 6, 0); p.ball(24, 26, 2, 2, "#3f9ff0")
	elif n == 18:  # dev bebek
		c = "#ffc8b0"; orb(p, 24, 24, 21, 20, c); p.eye(15, 20, 6); p.eye(33, 20, 6); orb(p, 24, 26, 3, 2, "#ff9a8a"); orb(p, 24, 34, 8, 6, "#5fc8ff"); p.ball(24, 34, 3, 3, GOLD); p.line([(24, 5), (28, 1), (24, -1), (21, 3)], "#6a4030", 2); [p.ball(q, 30, 3, 2, "#ff8fa0", None) for q in (9, 39)]
	else:  # altın kaz
		orb(p, 26, 32, 18, 12, "#fff6e4"); p.line([(14, 28), (12, 12)], INK, 11); p.line([(14, 28), (12, 12)], "#fff6e4", 8); orb(p, 13, 10, 9, 8, "#fff6e4"); p.poly([(6, 8), (6, 14), (-2, 12)], RED); p.eye(13, 8, 3); p.poly([(24, 28), (44, 20), (42, 36), (28, 38)], tone(WHITE, -.15)); boya(p, altin); p.box(16, 42, 21, 5, "#8a5a3a", 1)
	return p.out()


def sey(n):
	p = Pen()
	if n == 0: lit(p, 10, 10, 28, 7, "#f0ece4", 1); lit(p, 14, 16, 20, 25, "#d8d0dc", 1); [p.flat(18 + i * 5, 19, 2, 19, "#b0a8c0") for i in range(3)]; lit(p, 9, 40, 30, 7, "#f0ece4", 1)
	elif n == 1:  # kamyonetin arkası
		lit(p, 2, 4, 44, 36, "#3fbf8a", 4); p.box(7, 9, 34, 27, "#2a2438", 2); [p.box(10 + i * 11, 24 - i % 2 * 4, 9, 11 + i % 2 * 4, "#b0703c", 1) for i in range(3)]; p.eye(16, 16, 3); p.eye(32, 16, 3); [p.ball(q, 42, 5, 5, "#3a3450") or p.ball(q, 42, 2, 2, "#b8c4d8") for q in (11, 37)]; p.box(1, 34, 5, 5, RED); p.box(42, 34, 5, 5, RED)
	elif n == 2: p.box(12, 32, 25, 8, "#5a6488", 2); p.d.pieslice((13, 12, 35, 50), 180, 360, fill=RED, outline=INK); p.flat(18, 18, 3, 8, "#ffb0b0"); [p.line([(24 + math.cos(a) * 16, 26 + math.sin(a) * 16), (24 + math.cos(a) * 22, 26 + math.sin(a) * 22)], GOLD, 3) for a in (-2.8, -2.2, -1.57, -.9, -.3)]
	elif n == 3:  # hayalet portre
		p.poly([(12, 34), (36, 34), (40, 47), (33, 42), (28, 47), (23, 42), (18, 47), (14, 42), (7, 47)], "#c8a8ff"); lit(p, 9, 3, 30, 33, GOLD, 2); p.box(13, 7, 22, 25, "#5a3a8a"); orb(p, 24, 18, 8, 9, "#d8c8ff"); p.eye(20, 16, 3); p.eye(29, 16, 3); p.ball(24, 25, 4, 4, HAIR)
	elif n == 4:  # tavandan inen dev el
		c = "#ffcfa0"; lit(p, 15, 0, 19, 17, "#3a3450", 1); p.flat(15, 13, 19, 3, WHITE); orb(p, 24, 22, 14, 10, c)
		for i in range(6): x = 9 + i * 6; p.line([(x + 1, 25), (x + (i - 2.5) * 1.6, 44 - abs(i - 2.5) * 2)], INK, 8); p.line([(x + 1, 25), (x + (i - 2.5) * 1.6, 43 - abs(i - 2.5) * 2)], c, 5)
		p.eye(24, 21, 5)
	elif n == 5: p.poly([(6, 34), (20, 8), (30, 14), (42, 30), (24, 40)], "#4f9fe8"); p.poly([(14, 28), (22, 14), (28, 18), (22, 30)], WHITE); p.eye(30, 28, 3)
	elif n == 6: p.poly([(24, 44), (3, 20), (4, 9), (13, 4), (24, 12), (35, 4), (44, 9), (45, 20)], "#ff4f7a"); p.flat(9, 10, 6, 3, "#ffc8d8")
	elif n == 7: p.poly([(17, 2), (32, 2), (28, 30), (21, 30)], RED); p.ball(24, 39, 6, 6, RED); p.flat(21, 6, 3, 12, "#ffb0b0")
	elif n == 8: [lit(p, q, 10, 5, 32, GOLD, 1) or orb(p, q + 2, 9, 5, 4, GOLD) or lit(p, q - 5, 40, 15, 6, GOLD, 2) for q in (4, 39)]; p.line([(8, 16), (16, 25), (24, 27), (32, 25), (40, 16)], INK, 8); p.line([(8, 16), (16, 25), (24, 27), (32, 25), (40, 16)], RED, 5)
	elif n == 9: p.poly([(16, 47), (19, 14), (12, 8), (20, 6), (24, 0), (28, 6), (37, 8), (29, 14), (32, 47)], "#4fb8ff"); p.flat(21, 12, 3, 33, "#c8f0ff"); [p.ball(q, y, 3, 3, "#8fd8ff") for q, y in ((8, 14), (41, 16), (13, 2), (36, 1))]
	elif n == 10: p.poly([(12, 44), (6, 28), (14, 15), (34, 15), (43, 28), (37, 44)], "#a8784a"); p.box(17, 9, 15, 7, "#a8784a", 1); p.flat(17, 15, 15, 2, RED); p.poly([(24, 22), (31, 29), (24, 37), (17, 29)], GOLD)
	else:  # açık artırma tokmağı
		p.line([(24, 24), (43, 43)], INK, 9); p.line([(24, 24), (43, 43)], "#b0703c", 6); p.poly([(2, 20), (20, 2), (32, 14), (14, 32)], "#8a4a2a"); p.line([(6, 24), (24, 6)], GOLD, 3)
	return p.out()


def put(p, im, x, y): p.im.paste(im, (int(x), int(y)), im); p.d = ImageDraw.Draw(p.im)
def fit(im, s): return im.resize((s, s), Image.BOX)


def simge(n):
	p = Pen(32, 32)
	if n < 4: p.box(0, 0, 32, 32, tone(TINT[n], -.5), 5); put(p, fit(eser(n * 4), 28), 2, 2)
	elif n < 14:
		a, b = PAIRS[n - 4] if n < 10 else (n - 10, n - 10); p.poly([(0, 0), (31, 0), (0, 31)], tone(TINT[a], -.45), None); p.poly([(31, 0), (31, 31), (0, 31)], tone(TINT[b], -.45 if a != b else -.2), None); put(p, fit(eser(a * 4), 19), 0, 0); put(p, fit(eser(b * 4 + (1 if a == b else 0)), 19), 13, 13); p.d.rounded_rectangle((0, 0, 31, 31), 5, outline=INK)
	elif n < 18: p.ball(16, 16, 15, 15, "#5a4a1a"); put(p, fit(eser((n - 14) * 4 + 3), 27), 2, 2)
	elif n < 24: p.box(0, 0, 32, 32, "#64324a", 6); put(p, fit(bekci(n - 3), 28), 2, 2)
	else: p.ball(16, 16, 15, 15, ("#2a5a8a", "#6a3a8a", "#8a5a2a")[n - 24]); put(p, fit((eser(15), sey(3), sey(4))[n - 24], 27), 2, 2)
	return p.im.resize((64, 64), 0)


# duvar, desen, süpürgelik, zemin, zemin çizgisi
SALON = (("#7a2f4a", "#8a3a58", "#c8903a", "#b8784a", "#9a5e3c"), ("#d8dce8", "#c4cade", "#5a6488", "#8f98b0", "#7a839e"), ("#2f6a5a", "#3a7a68", "#d8b86a", "#c8b48a", "#ab9670"), ("#343a6e", "#2c305e", "#8a6ac8", "#6a5a8a", "#584a76"))


def salon(n):
	W, H = 320, 169; a, b, c, f, g = SALON[n]; p = Pen(W, H); d = p.d; r = random.Random(n + 5); Y = 59
	d.rectangle((0, 0, W, Y), fill=a)
	if n == 0:
		for x in range(6, W, 16):
			for y in range(6, Y, 14): q = 8 if (y // 14) % 2 else 0; p.poly([(x + q, y - 4), (x + q + 3, y), (x + q, y + 4), (x + q - 3, y)], b, None)
	elif n == 1: p.ball(40, 24, 26, 26, "#ffd84a", None); p.poly([(120, 0), (176, 0), (140, 54)], "#ff8f6a", None); p.flat(206, 8, 44, 40, "#4fb8ff"); [d.line((262 + i * 6, 0, 262 + i * 6, Y), fill="#e8434f", width=2) for i in range(6)]; d.rectangle((0, Y - 6, W, Y), fill=b)
	elif n == 2:
		for q in range(30, W, 78): d.line((q, 6, q + 56, 14), fill=tone(b, .25), width=5); [d.arc((q + i * 9 - 10, 8, q + i * 9 + 8, 50), 270, 90, fill=tone(b, .25), width=3) for i in range(6)]; p.ball(q + 62, 14, 8, 6, tone(b, .25), None); p.flat(q + 63, 12, 2, 2, a)
	else:
		for x in range(14, W, 62): p.box(x, 6, 38, 38, "#141838"); [p.flat(r.randrange(x + 3, x + 34), r.randrange(9, 40), 1, 1, WHITE) for _ in range(6)]; p.flat(x + 18, 6, 2, 38, a); p.flat(x, 24, 38, 2, a)
		p.ball(292, 18, 7, 7, "#ffe8b0", None)
	d.rectangle((0, Y - 5, W, Y), fill=c); d.line((0, Y - 6, W, Y - 6), fill=INK); d.line((0, Y, W, Y), fill=INK); d.line((0, Y - 4, W, Y - 4), fill=tone(c, .35))
	d.rectangle((0, Y + 1, W, H), fill=f)
	ys = [Y + 1 + int((H - Y) * (i / 7) ** 1.35) for i in range(8)]
	for i, y in enumerate(ys[:-1]):
		d.line((0, y, W, y), fill=g)
		for q in range(-14, 15): top = 160 + (q + (i % 2) * .5) * 24 * (1 + i * .12); d.line((top, y, 160 + (top - 160) * (1 + .12 / (1 + i * .12)), ys[i + 1]), fill=g)
	if n != 1:  # uzun halı
		for i, y in enumerate(range(100, 134)): x = 52 - i // 3; d.line((x, y, W - x, y), fill=tone(("#c8323f", "", "#8a5a2a", "#4a3a9a")[n], -.05 if 3 < i < 30 else .2))
	d.rectangle((0, Y + 1, W, Y + 5), fill=tone(f, -.35))
	return p.out()


SHEETS = {"hirsiz": (hirsiz, 8), "bekci": (bekci, 21), "eser": (eser, 20), "sey": (sey, 12), "simge": (simge, 27), "salon": (salon, 4)}


def build(name):
	draw, count = SHEETS[name]; cells = [draw(i) for i in range(count)]; w, h = cells[0].size
	page = Image.new("RGBA", (w * count, h)); [page.paste(cell, (i * w, 0)) for i, cell in enumerate(cells)]
	page.save(os.path.join(ART, "mz_%s.png" % name)); print("mz_" + name, page.size)
	return cells


if __name__ == "__main__":
	args = sys.argv[1:]; shown = [build(key) for key in ([a for a in args if a in SHEETS] or SHEETS)]
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGB", (1350, 1700), (104, 96, 130)); y = 0
			for cells in shown:
				x = 0; w, h = cells[0].size
				for cell in cells:
					if x + w > 1350: x = 0; y += h + 4
					out.paste(cell, (x, y), cell); x += w
				y += h + 8
			out.crop((0, 0, 1350, min(1700, y))).save(path)
