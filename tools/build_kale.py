"""17. kat BİZİM KALE KAÇTI resimleri • python -X utf8 tools/build_kale.py [oyuncu|sey|simge|saha|önizleme.png]

kl_oyuncu: 4 huy x (koşu, koşu, baygın, evrimleşmiş) + 2 kaleci + altın yıldız + 2 taraftar + langırt adamı + 6 transfer, 28 kare 96x96.
kl_sey: sahadaki şeyler, 16 kare 96x96.   kl_simge: 27 simge 64x64 (4 huy, 6 karışım, 4 çift, 4 evrim, 6 transfer, 3 son).
kl_saha: 4 saha 640x338 (çamur, kumsal, buz, otopark); üst şerit tribündür. Kaleleri oyun çizer.
Sıralar scripts/w3/kat/w3_kat_kale.gd ve w3_kale_kadro.gd ile aynıdır.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, tone
from build_gulle import lit, orb

TINT = ("#ffb84a", "#5fd0ff", "#ff8fc8", "#c8e84a")
SKIN = ("#ffc89a", "#d89868", "#ffd8b8", "#e8a878")
PAIRS = ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3))


def bacak(p, x, y, f, c="#fff6e4", long=9):
	"""f: 0/1 koşu, 2 duruş."""
	for s in (-1, 1):
		k = {0: s * 5, 1: -s * 5, 2: s * 2}[f]; up = 4 if (f == 0 and s < 0) or (f == 1 and s > 0) else 0
		a = (x + s * 4, y); b = (x + s * 4 + k, y + long - up)
		p.line([a, b], INK, 6); p.line([a, b], c, 3); p.box(int(b[0]) - 3, int(b[1]) - 1, 9, 5, "#e8434f", 2)


def kol(p, x, y, dx, dy, c):
	p.line([(x, y), (x + dx, y + dy)], INK, 6); p.line([(x, y), (x + dx, y + dy)], c, 3); p.ball(x + dx, y + dy, 2, 2, c)


def kafaci(p, m, x=24, y=0):
	"""Kafası gövdesinden büyük; evrimde balon gibi."""
	c = TINT[0]; s = SKIN[0]
	bacak(p, x, y + 37, m % 2 if m < 2 else 2, "#ffffff", 7); lit(p, x - 7, y + 29, 14, 10, c, 2)
	r = 15 if m < 3 else 18
	orb(p, x, y + 17 - (m == 3), r, r - 1, s if m < 3 else "#ff9a6a")
	p.poly([(x - 12, y + 9), (x - 5, y + 1), (x + 9, y + 1), (x + 13, y + 9), (x + 4, y + 6), (x - 4, y + 8)], "#5a3426")
	p.box(x - r + 2, y + 10, r * 2 - 4, 3, RED)
	if m == 2: [p.line([(x + q * 6 - 2, y + 16), (x + q * 6 + 2, y + 20)], INK, 1) or p.line([(x + q * 6 + 2, y + 16), (x + q * 6 - 2, y + 20)], INK, 1) for q in (-1, 1)]
	else: p.eye(x - 5, y + 18, 3, 1); p.eye(x + 6, y + 18, 3, 1)
	p.d.arc((x - 5, y + 20, x + 6, y + 28), 10, 170, fill=INK, width=2)
	if m == 3: p.box(x - 3, y + 30, 6, 3, GOLD); [p.line([(x + q * 14, y + 4), (x + q * 19, y - 1)], GOLD, 2) for q in (-1, 1)]


def calimci(p, m, x=24, y=0):
	"""İnce uzun, saç bandı, topuğunda alev; evrimde dört bacak."""
	c = TINT[1]; s = SKIN[1]
	if m == 3: bacak(p, x - 9, y + 33, 0, s, 12); bacak(p, x + 9, y + 33, 1, s, 12)
	bacak(p, x, y + 33, m % 2 if m < 2 else 2, s, 11)
	lit(p, x - 6, y + 19, 12, 16, c, 3); kol(p, x - 6, y + 22, -7, 4 if m != 1 else -4, s); kol(p, x + 6, y + 22, 7, -4 if m != 1 else 4, s)
	orb(p, x, y + 12, 8, 8, s); p.box(x - 8, y + 7, 17, 4, "#fff6e4")
	for i in range(4): p.poly([(x - 8 + i * 4, y + 6), (x - 9 + i * 5, y - 1 - (i % 2) * 2), (x - 3 + i * 4, y + 6)], "#2f2440")
	if m == 2: p.flat(x - 5, y + 13, 4, 1, INK); p.flat(x + 2, y + 13, 4, 1, INK); p.ball(x + 1, y + 17, 2, 2, "#7a2030", None)
	else: p.eye(x - 2, y + 13, 2, 1); p.eye(x + 5, y + 13, 2, 1); p.line([(x, y + 18), (x + 6, y + 16)], INK, 1)


def yatan(p, m, x=24, y=0):
	"""Yıldız futbolcu: yelelidir, kaşı gözü yerinde, hep acı çeker."""
	c = TINT[2]; s = SKIN[2]
	if m in (2, 3):  # yerde kıvranır
		lit(p, x - 18, y + 30, 22, 12, c, 4); p.line([(x + 3, y + 36), (x + 13, y + 30), (x + 19, y + 40)], INK, 7); p.line([(x + 3, y + 36), (x + 13, y + 30), (x + 19, y + 40)], s, 4); p.box(x + 15, y + 38, 8, 5, RED, 2)
		orb(p, x - 15, y + 24, 9, 9, s); p.poly([(x - 25, y + 26), (x - 26, y + 13), (x - 14, y + 11), (x - 5, y + 17), (x - 14, y + 17), (x - 19, y + 23)], "#ffd84a")
		p.ball(x - 11, y + 28, 4, 4, "#7a2030"); p.line([(x - 17, y + 22), (x - 13, y + 24)], INK, 2); [p.ball(x - 4 + i * 4, y + 18 - i * 4, 2, 3, "#6fd0ff", None) for i in range(3)]
		if m == 3: p.poly([(x + 5, y + 14), (x + 8, y + 5), (x + 13, y + 12), (x + 18, y + 5), (x + 21, y + 14)], GOLD); p.box(x + 5, y + 14, 17, 4, GOLD); p.box(x + 9, y + 18, 9, 9, GOLD, 2)
		return
	bacak(p, x, y + 35, m, s, 9); lit(p, x - 7, y + 22, 14, 15, c, 3); kol(p, x - 7, y + 25, -6, -7, s); kol(p, x + 7, y + 25, 6, -7, s)
	orb(p, x, y + 14, 9, 9, s); p.poly([(x - 11, y + 20), (x - 12, y + 6), (x - 4, y), (x + 8, y + 1), (x + 11, y + 8), (x - 2, y + 7), (x - 6, y + 13)], "#ffd84a")
	p.eye(x - 1, y + 14, 2, 1); p.eye(x + 6, y + 14, 2, 1); p.flat(x - 1, y + 19, 6, 2, WHITE); p.d.rectangle((x - 2, y + 18, x + 5, y + 21), outline=INK)


def hakem(p, m, x=24, y=0):
	"""Şişman, çizgili, düdüklü; evrimde dört kartlı."""
	s = SKIN[3]; c = TINT[3]
	bacak(p, x, y + 36, m % 2 if m < 2 else 2, "#2f2440", 8)
	orb(p, x, y + 29, 12, 10, c); [p.flat(x - 9 + i * 6, y + 21, 3, 16, "#2f2440") for i in range(4)]
	n = 1 if m < 3 else 2
	for q in (-1, 1):
		for i in range(n if q > 0 or m == 3 else 0): kol(p, x + q * 11, y + 27, q * 7, -10 - i * 7, s); p.box(x + q * 18 - 3, y + 6 - i * 8, 8, 10, (GOLD, RED)[i if n > 1 else (m == 1)], 1)
	if m < 3: kol(p, x - 11, y + 27, -5, 6, s)
	orb(p, x, y + 13, 10, 10, s); p.flat(x - 9, y + 6, 19, 3, "#4a3426"); p.poly([(x - 9, y + 7), (x - 5, y + 2), (x + 6, y + 2), (x + 9, y + 7)], "#4a3426")
	if m == 2: p.flat(x - 6, y + 13, 5, 1, INK); p.flat(x + 2, y + 13, 5, 1, INK)
	else: p.eye(x - 3, y + 13, 3, 0); p.eye(x + 5, y + 13, 3, 0); p.line([(x - 7, y + 8), (x - 1, y + 11)], INK, 2); p.line([(x + 9, y + 8), (x + 3, y + 11)], INK, 2)
	p.ball(x + 3, y + 20, 4, 3, RED); p.box(x + 5, y + 18, 6, 3, RED)


DRAW = (kafaci, calimci, yatan, hakem)


def kaleci(p, m):
	c = "#8a5ae0"
	if m == 0: bacak(p, 24, 35, 2, "#2f2440", 9); lit(p, 14, 20, 20, 17, c, 4); [p.line([(24 + s * 9, 24), (24 + s * 18, 16)], INK, 7) or p.line([(24 + s * 9, 24), (24 + s * 18, 16)], c, 4) or orb(p, 24 + s * 19, 12, 5, 6, GOLD) for s in (-1, 1)]; orb(p, 24, 12, 9, 9, SKIN[1])
	else: lit(p, 8, 22, 24, 14, c, 4); p.line([(8, 30), (-2, 36)], INK, 7); p.line([(8, 30), (-2, 36)], SKIN[1], 4); [orb(p, 41, 14 + i * 14, 6, 6, GOLD) for i in range(2)]; [p.line([(30, 25 + i * 5), (38, 15 + i * 13)], c, 4) for i in range(2)]; orb(p, 32, 20, 9, 9, SKIN[1])
	x, y = (24, 12) if m == 0 else (32, 20)
	p.poly([(x - 9, y - 3), (x - 6, y - 10), (x + 6, y - 10), (x + 9, y - 3)], "#e8434f"); p.box(x - 3, y - 5, 14, 3, "#e8434f"); p.eye(x - 3, y + 1, 3); p.eye(x + 4, y + 1, 3); p.flat(x - 3, y + 6, 7, 1, INK)


def taraftar(p, m):
	c = ("#e8434f", "#3f9ff0")[m]; bacak(p, 24, 35, m, "#4a5a9c", 9); lit(p, 13, 20, 22, 17, SKIN[m], 5); p.box(12, 18, 24, 6, c, 2); p.flat(19, 18, 4, 6, WHITE); p.flat(28, 18, 4, 6, WHITE); p.box(28, 22, 6, 15, c, 1)
	kol(p, 13, 25, -6, -13, SKIN[m]); kol(p, 35, 25, 6, -13, SKIN[m]); orb(p, 24, 11, 9, 9, SKIN[m]); p.flat(16, 9, 5, 5, c); p.flat(28, 9, 5, 5, c); p.eye(20, 10, 2); p.eye(28, 10, 2); p.ball(24, 16, 4, 3, "#7a2030"); p.poly([(15, 5), (13, -2), (22, 1), (26, -3), (31, 1), (36, -1), (33, 6)], c)


def langirt(p):
	p.box(0, 19, 48, 6, "#c8d0e8"); p.flat(0, 20, 48, 1, WHITE); lit(p, 14, 12, 20, 22, "#e8434f", 3); p.poly([(16, 34), (32, 34), (35, 47), (13, 47)], "#e8434f"); p.flat(16, 41, 17, 5, "#fff6e4"); orb(p, 24, 8, 7, 7, "#f0c890"); p.eye(21, 8, 2); p.eye(27, 8, 2)


def transfer(p, k):
	"""İki huyun tek vücudu; altında imza kâğıdı gibi beyaz şerit."""
	a, b = PAIRS[k]
	if k == 0: calimci(p, 0); orb(p, 24, 11, 15, 12, SKIN[0]); p.box(10, 5, 28, 3, RED); p.eye(19, 12, 3, 1); p.eye(30, 12, 3, 1)
	elif k == 1: yatan(p, 2); orb(p, 13, 20, 14, 12, SKIN[0]); p.box(1, 13, 25, 3, RED); [p.line([(9 + i * 9, 18), (13 + i * 9, 22)], INK, 2) for i in range(2)]; p.ball(16, 27, 4, 3, "#7a2030")
	elif k == 2: hakem(p, 0); orb(p, 24, 10, 15, 12, SKIN[0]); p.box(10, 4, 28, 3, GOLD); p.eye(19, 11, 3); p.eye(30, 11, 3); p.line([(14, 6), (21, 9)], INK, 2); p.line([(35, 6), (28, 9)], INK, 2)
	elif k == 3: [p.line([(i * 5, 40 + i % 2 * 3), (i * 5 + 10, 40 + i % 2 * 3)], "#8fd0ff", 2) for i in range(5)]; yatan(p, 2); p.box(4, 34, 18, 8, TINT[1], 2); p.box(28, 24, 12, 5, RED, 2)
	elif k == 4: calimci(p, 1); p.flat(20, 20, 2, 13, "#2f2440"); p.flat(26, 20, 2, 13, "#2f2440"); [p.box(34 + i * 3, 4 + i * 7, 8, 10, (GOLD, RED)[i % 2], 1) for i in range(3)]; p.ball(26, 19, 4, 3, RED)
	else: yatan(p, 2); [p.flat(8 + i * 5, 31, 2, 10, "#2f2440") for i in range(4)]; p.ball(14, 28, 5, 4, RED); p.box(16, 26, 8, 3, RED); p.box(32, 10, 9, 12, RED, 1)
	p.box(8, 44, 32, 4, GOLD)


def oyuncu(n):
	p = Pen()
	if n < 16: DRAW[n // 4](p, n % 4)
	elif n < 18: kaleci(p, n - 16)
	elif n == 18: calimci(p, 0); im = p.im; px = im.load(); [px.__setitem__((x, y), (255, min(255, 120 + sum(px[x, y][:3]) // 4), 50, 255)) for x in range(48) for y in range(48) if px[x, y][3] and sum(px[x, y][:3]) > 150]; p.poly([(24, -1), (27, 4), (24, 9), (21, 4)], WHITE)
	elif n < 21: taraftar(p, n - 19)
	elif n == 21: langirt(p)
	else: transfer(p, n - 22)
	return p.out()


def top(p, c=WHITE, x=24, y=24, r=17):
	orb(p, x, y, r, r, c); k = r / 17
	p.poly([(x + math.cos(t) * 6 * k, y + math.sin(t) * 6 * k) for t in [i * 1.257 - 1.57 for i in range(5)]], "#2f2440")
	for i in range(5): t = i * 1.257 - 1.57; p.line([(x + math.cos(t) * 6 * k, y + math.sin(t) * 6 * k), (x + math.cos(t) * 13 * k, y + math.sin(t) * 13 * k)], "#2f2440", 1); p.ball(x + math.cos(t) * 14 * k, y + math.sin(t) * 14 * k, 2.4 * k, 2.4 * k, "#2f2440", None)


def sey(n):
	p = Pen(); d = p.d
	if n == 0: top(p)
	elif n == 1: top(p, GOLD); p.poly([(36, 2), (39, 9), (46, 12), (39, 15), (36, 22), (33, 15), (26, 12), (33, 9)], WHITE, None)
	elif n == 2:  # direğin kramponu (sağa bakar)
		p.poly([(8, 12), (22, 12), (25, 24), (42, 29), (45, 38), (8, 38)], "#e8434f"); p.flat(10, 14, 11, 4, WHITE); [p.line([(24 + i * 5, 25 + i), (21 + i * 5, 31)], WHITE, 2) for i in range(3)]; p.flat(8, 36, 37, 2, "#8a2030"); [p.box(10 + i * 9, 39, 5, 6, "#c8d0e8") for i in range(4)]
	elif n == 3: orb(p, 24, 24, 18, 18, WHITE); p.ball(27, 24, 9, 9, "#3fbf6a"); p.ball(28, 24, 4, 5, INK, None); p.ball(23, 19, 2, 2, WHITE, None)
	elif n in (4, 5): lit(p, 12, 5, 24, 38, GOLD if n == 4 else "#ff4a4a", 3); p.eye(19, 19, 3); p.eye(29, 19, 3); p.line([(16, 13), (22, 16)], INK, 2); p.line([(32, 13), (26, 16)], INK, 2); d.arc((18, 25, 30, 34), 190, 350, fill=INK, width=2)
	elif n == 6:  # sedye, iki koşan
		p.box(2, 22, 44, 7, "#fff6e4", 2); p.flat(19, 23, 10, 5, RED); [p.line([(x, 29), (x + s, 42)], INK, 4) for x, s in ((8, -4), (12, 4), (36, -4), (40, 4))]; [orb(p, x, 14, 6, 6, SKIN[0]) or p.box(x - 6, 6, 12, 4, RED) for x in (6, 42)]
	elif n == 7:  # otobüs (sola bakar)
		lit(p, 0, 8, 48, 30, "#ffc93a", 4); [p.box(4 + i * 11, 12, 9, 10, "#a8e0f0", 1) for i in range(4)]; p.flat(1, 26, 46, 3, "#e8434f"); [orb(p, x, 39, 6, 6, "#2f2440") or p.ball(x, 39, 2, 2, "#c8d0e8", None) for x in (11, 37)]; p.eye(8, 17, 3); p.eye(19, 17, 3); p.poly([(3, 31), (15, 31), (13, 36), (5, 36)], WHITE)
	elif n == 8:  # VAR ekranı
		p.box(20, 38, 8, 9, "#8f9cb8"); lit(p, 2, 4, 44, 35, "#4a5078", 3); p.box(6, 8, 36, 27, "#2f8a5a"); d.ellipse((14, 12, 34, 32), outline=WHITE); p.line([(24, 8), (24, 34)], WHITE, 1); p.eye(18, 20, 4, 1); p.eye(30, 20, 4, 1); p.box(18, 28, 13, 4, RED)
	elif n == 9: p.box(0, 0, 48, 12, "#e8405f"); [p.poly([(i * 12, 11), (i * 12 + 11, 11), (i * 12 + 6, 36)], WHITE) for i in range(4)]
	elif n == 10: orb(p, 18, 27, 13, 12, "#e8434f"); p.box(18, 13, 27, 10, "#e8434f", 2); p.box(26, 13, 7, 5, INK); p.ball(18, 27, 5, 5, "#7a2030"); [p.line([(38, 8 - i * 3), (44 + i, 3 - i * 2)], WHITE, 2) for i in range(2)]
	elif n == 11: p.line([(12, 4), (12, 46)], INK, 5); p.line([(12, 4), (12, 46)], "#fff6e4", 3); p.poly([(14, 4), (42, 13), (14, 22)], RED); p.eye(21, 13, 3)
	elif n == 12:  # tribün dalgası: kolu havada üç kişi
		for i, c in enumerate(("#e8434f", "#ffc93a", "#3f9ff0")): x = 8 + i * 16; lit(p, x - 7, 26, 14, 22, c, 3); kol(p, x - 6, 28, -1, -15, SKIN[i]); kol(p, x + 6, 28, 1, -15, SKIN[i]); orb(p, x, 19, 6, 6, SKIN[i]); p.ball(x, 22, 2, 2, "#7a2030", None); [p.flat(x + q, 16, 2, 2, INK) for q in (-3, 2)]
	elif n == 13: [p.ball(x, y, r, r, c, None) for x, y, r, c in ((14, 28, 10, "#e8dcc0"), (28, 22, 12, "#fff6e4"), (38, 32, 8, "#e8dcc0"), (24, 34, 9, "#fff6e4"))]
	elif n == 14: lit(p, 5, 6, 38, 24, "#3f6ae0", 4); lit(p, 3, 27, 42, 10, "#5a8af0", 3); [p.flat(x, 38, 4, 8, INK) for x in (8, 36)]
	else: r = random.Random(3); [p.box(r.randrange(42), r.randrange(42), 5, 4, r.choice(TINT + (RED, WHITE))) for _ in range(20)]
	return p.out()


def small(t, m, size): p = Pen(); DRAW[t](p, m); return p.im.resize((size, size), Image.BOX if size < 40 else 0)


def put(p, im, x, y): p.im.paste(im, (int(x), int(y)), im); p.d = ImageDraw.Draw(p.im)


def simge(n):
	p = Pen(32, 32); d = p.d; small_t = lambda im, s: im.resize((s, s), Image.BOX)
	if n < 4: p.box(0, 0, 32, 32, tone(TINT[n], -.45), 5); put(p, small(n, 0, 30), 1, 1)
	elif n < 14:
		a, b = PAIRS[n - 4] if n < 10 else (n - 10, n - 10); p.poly([(0, 0), (31, 0), (0, 31)], tone(TINT[a], -.4), None); p.poly([(31, 0), (31, 31), (0, 31)], tone(TINT[b], -.4 if a != b else -.15), None); d.rectangle((0, 0, 31, 31), outline=INK); put(p, small(a, 0, 21), 0, 0); put(p, small(b, 1, 21), 11, 11)
	elif n < 18: p.ball(16, 16, 15, 15, "#5a4a1a"); put(p, small(n - 14, 3, 29), 1, 1)
	elif n < 24: p.box(0, 0, 32, 32, "#3a3264", 6); put(p, small_t(oyuncu(n + 4), 30), 1, 1)
	else:
		p.ball(16, 16, 15, 15, ("#6a2a3a", "#3a6ab8", "#3f7a4a")[n - 24])
		if n == 24: p.box(6, 6, 20, 20, "#4a1030", 2); [p.poly([(7 + i * 5, 6), (12 + i * 5, 6), (9 + i * 5, 13)], WHITE) or p.poly([(7 + i * 5, 25), (12 + i * 5, 25), (9 + i * 5, 18)], WHITE) for i in range(4)]
		elif n == 25: put(p, small_t(sey(12), 28), 2, 2)
		else: [p.line([(x, 8), (x, 25)], INK, 5) or p.line([(x, 8), (x, 25)], WHITE, 3) for x in (6, 12, 20, 26)]; p.poly([(16, 9), (19, 16), (16, 23), (13, 16)], GOLD)
	return p.im.resize((64, 64), 0)


# zemin iki ton, çizgi, tribün, ek
SAHA = (("#5fb85a", "#52a850", "#e8ffd8", "#5a4a7c"), ("#f0cc88", "#e6be78", "#fff8e0", "#3f8ab8"), ("#a8dcf4", "#98cfec", "#ffffff", "#5a78b8"), ("#7a7a94", "#70708a", "#ffe27a", "#8a4a5c"))


def saha(n):
	W, H = 320, 169; a, b, c, t = SAHA[n]; p = Pen(W, H); d = p.d; r = random.Random(n * 11 + 5)
	for i in range(10): d.rectangle((i * 32, 0, i * 32 + 31, H), fill=(a, b)[i % 2])
	# Tribün
	d.rectangle((0, 0, W, 21), fill=tone(t, -.25)); [d.rectangle((0, y, W, y + 1), fill=tone(t, .1)) for y in (7, 14)]
	for j in range(3):
		for x in range(-2 + j * 3, W, 8):
			if r.random() < .82: q = r.choice(("#e8434f", "#3f9ff0", "#ffc93a", "#fff6e4", "#8fe07a")); y = 1 + j * 7 + r.randrange(2); p.flat(x, y + 3, 6, 4, tone(q, -.15)); p.flat(x + 1, y, 4, 4, r.choice(SKIN))
	d.rectangle((0, 21, W, 26), fill=("#e8434f", "#ffb84a", "#4a5ad8", "#3f3a5c")[n]); d.line((0, 27, W, 27), fill=INK); d.line((0, 20, W, 20), fill=INK)
	for i in range(8): p.flat(8 + i * 42, 23, 22, 2, tone(c, 0))
	# Sahanın dokusu
	for _ in range(170):
		x, y = r.randrange(W), r.randrange(30, H)
		if n == 0: d.line((x, y, x, y - 2), fill=tone(a, r.choice((-.15, .2))))
		elif n == 1: p.flat(x, y, 2, 1, tone(b, r.choice((-.12, .25))))
		elif n == 2: d.line((x, y, x + 6, y - 3), fill=tone(a, .35))
		else: p.flat(x, y, 1, 1, tone(b, r.choice((-.25, .25))))
	if n == 0: [p.ball(x, y, 13, 6, "#8a6a48", None) or p.ball(x - 1, y - 1, 10, 4, "#9c7a54", None) for x, y in ((70, 62), (196, 140), (250, 48))]
	if n == 1: [p.ball(x, y, 5, 5, "#ff8f6a") or p.ball(x, y, 2, 2, "#fff6e4", None) for x, y in ((40, 150), (286, 38))]; p.poly([(96, 158), (118, 152), (124, 160), (102, 166)], "#e8434f"); p.poly([(210, 36), (232, 34), (234, 42), (212, 44)], "#3f9ff0")
	if n == 2: [p.ball(x, y, 11, 5, "#5a9cd0", None) or p.ball(x, y, 8, 3, "#3f7ab8", None) for x, y in ((62, 146), (258, 58))]
	if n == 3: [d.line((x, 30, x, 58), fill="#e8e8f4", width=2) for x in range(24, 200, 26)]; [d.line((x, 142, x, H), fill="#e8e8f4", width=2) for x in range(110, 300, 26)]; p.ball(150, 120, 12, 5, "#5a5a70", None)
	d.rectangle((10, 32, W - 11, H - 5), outline=c, width=2); d.line((160, 32, 160, H - 5), fill=c, width=2); d.ellipse((132, 66, 188, 122), outline=c, width=2); p.ball(160, 94, 3, 3, c, None)
	for x in (10, W - 45): d.rectangle((x, 60, x + 34, 128), outline=c, width=2)
	return p.out()


SHEETS = {"oyuncu": (oyuncu, 28), "sey": (sey, 16), "simge": (simge, 27), "saha": (saha, 4)}


def build(name):
	draw, count = SHEETS[name]; cells = [draw(i) for i in range(count)]; w, h = cells[0].size
	page = Image.new("RGBA", (w * count, h)); [page.paste(cell, (i * w, 0)) for i, cell in enumerate(cells)]
	page.save(os.path.join(ART, "kl_%s.png" % name)); print("kl_" + name, page.size)
	return cells


if __name__ == "__main__":
	args = sys.argv[1:]; shown = [build(key) for key in ([a for a in args if a in SHEETS] or SHEETS)]
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGB", (1350, 1500), (104, 96, 130)); y = 0
			for cells in shown:
				x = 0; w, h = cells[0].size
				if w > 400: w, h = 640, 338
				for cell in cells:
					if x + w > 1350: x = 0; y += h + 4
					c = cell.resize((w, h), 0) if cell.size != (w, h) else cell; out.paste(c, (x, y), c); x += w
				y += h + 8
			out.crop((0, 0, 1350, min(1500, y))).save(path)
