"""16. kat KIRIK DÖKÜK NAKLİYAT resimleri • python -X utf8 tools/build_nakliyat.py [organ|kamyon|ev|yol|simge|gok|önizleme.png]

nk_organ: 4 organ x (sakin, çalışan, evrimleşmiş) + 6 demirbaş, 18 kare 96x96; hepsi YUKARI bakar, oyun baktığı yöne çevirir.
nk_kamyon: sandık, 4 kare 96x96 (sağlam, sarsılmış, asfalt yiyen, kanatlı); ortası yuvarlak camdır, Disket oraya çizilir.
nk_ev: 6 yüzsüz ev, 144x160; göz, burun, ağız ve kolu oyun organ karelerinden takar.
nk_yol: yoldaki şeyler, 24 kare 96x96.   nk_simge: 27 simge 64x64 (4 organ, 6 karışım, 4 çift, 4 evrim, 6 demirbaş, 3 son).
nk_gok: 4 semt x (uzak, yakın), 640x338, yana kesintisiz döner.
Sıralar scripts/w3/kat/w3_kat_nakliyat.gd ve w3_nakliyat_parca.gd ile aynıdır.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, tone
from build_gulle import lit, orb

TINT = ("#6fd0ff", "#ff6f8f", "#ffc06a", "#8fe07a")
SKIN = "#ffb98a"
PAIRS = ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3))


def goz(p, m, x=24, y=24, r=19):
	d = p.d
	if m == 2:  # jant
		orb(p, x, y, r + 3, r + 3, "#3a3450"); [p.ball(x + math.cos(t) * (r + 1), y + math.sin(t) * (r + 1), 2, 2, GOLD, None) for t in [i * .785 for i in range(8)]]
	for i in range(3): p.line([(x - 9 + i * 9, y - r + 2), (x - 13 + i * 13, y - r - 5)], INK, 2)
	orb(p, x, y, r, r, "#fff8f0")
	for t in (.6, 2.2, 3.6, 5.2): p.line([(x + math.cos(t) * (r - 2), y + math.sin(t) * (r - 2)), (x + math.cos(t + .2) * (r - 8), y + math.sin(t + .2) * (r - 8))], "#ff7a8a", 1)
	q = r * .58 if m != 1 else r * .66
	p.ball(x, y - 3, q, q, "#3f9ff0" if m < 2 else "#ff9a2c"); p.ball(x, y - 3, q * .5, q * .5 + (2 if m == 1 else 0), INK, None); p.ball(x - q * .4, y - 3 - q * .45, 2, 2, WHITE, None)


def agiz(p, m, x=24, y=26, r=20):
	h = (10, 17, 17)[m]; c = "#e8405f" if m < 2 else "#8f9cb8"
	orb(p, x, y - 1, r, h + 3, c); p.ball(x, y - 3, r - 5, h - 2, "#4a1030")
	p.ball(x, y + h - 7, 8, 5, "#ff8fa8", None)
	n = 5; w = (r - 6) * 2 / n
	for i in range(n):
		a = x - r + 6 + i * w; b = y - 3 - math.sqrt(max(0, 1 - ((a + w / 2 - x) / (r - 5)) ** 2)) * (h - 2)
		if m == 2: p.poly([(a, b + 1), (a + w, b + 1), (a + w / 2, b + 10)], "#f4f8ff")
		else: p.box(int(a), int(b), int(w) + 1, 7, WHITE)
	if m == 1: [p.poly([(x + s * 8 - 3, y + h - 6), (x + s * 8 + 3, y + h - 6), (x + s * 8, y + h - 13)], WHITE) for s in (-1, 1)]
	if m == 2: [p.ball(x + s * (r - 1), y, 4, 4, GOLD) for s in (-1, 1)]


def burun(p, m, x=24, y=24, k=1.0):
	"""Kısa, bıyıklı burun: delikler ve bıyık yukarı (dışarı) bakar."""
	c = "#ff9a86" if m < 2 else "#ff7a3a"; w = 2 if m == 1 else 0
	if m == 2: [p.box(int(x + s * 19) - 4, y - 2, 9, 18, "#8f9cb8", 2) for s in (-1, 1)]; [p.flat(int(x + s * 19) - 3, y - 6, 7, 5, RED) for s in (-1, 1)]
	[p.poly([(x, y - 15), (x + s * 9, y - 21 - w), (x + s * 21, y - 17 - w), (x + s * 23, y - 10 - w), (x + s * 13, y - 11), (x, y - 8)], "#5a3a2a") for s in (-1, 1)]
	p.poly([(x - 5, y + 17), (x + 5, y + 17), (x + 15, y - 2), (x - 15, y - 2)], c)
	[p.ball(x + s * 13, y - 2, 8 + w // 2, 8, c) for s in (-1, 1)]; p.ball(x, y - 1, 11, 11, c); p.flat(x - 9, y - 1, 18, 8, c); p.flat(x - 6, y + 6, 12, 7, c)
	p.ball(x - 5, y + 5, 2, 4, tone(c, .55), None)
	[p.ball(x + s * 7, y - 5, 3 + w, 4 + w // 2, "#7a2f3a") for s in (-1, 1)]
	if m == 1: [p.ball(x + s * 8, y - 12, 3, 5, "#a8f07a") for s in (-1, 1)]


def el(p, m, x=24, y=24):
	c = "#fff0d8" if m < 2 else "#ffd23a"; n = 5 if m < 2 else 6
	p.box(x - 9, y + 12, 18, 10, "#4f8ff0", 2); p.flat(x - 7, y + 14, 14, 2, "#a8d0ff")
	for i in range(n):  # parmaklar: açık ya da yumulu
		a = -1.05 + 2.1 * i / (n - 1); long = 21 if m != 1 else 24; q = 3 if n == 6 else 4
		b = (x + math.sin(a) * 9, y + 1 - math.cos(a) * 7); e = (x + math.sin(a) * long, y + 2 - math.cos(a) * long)
		p.line([b, e], INK, q * 2 + 1); p.ball(e[0], e[1], q, q, INK, None)
		p.line([b, e], c, q * 2 - 1); p.ball(e[0], e[1], q - 1, q - 1, c, None)
		if m == 2: p.ball(e[0], e[1] - 1, 1, 1, RED, None)
	orb(p, x, y + 5, 12, 11, c); p.d.arc((x - 7, y + 1, x + 6, y + 12), 20, 120, fill=tone(c, -.35))


DRAW = (goz, agiz, burun, el)


def small(t, m, size):
	p = Pen(); DRAW[t](p, m)
	if t == 2: p.im = p.im.rotate(180)
	return p.im.resize((size, size), Image.BOX if size < 40 else 0)


def put(p, im, x, y): p.im.paste(im, (int(x), int(y)), im); p.d = ImageDraw.Draw(p.im)


def demirbas(k):
	"""İki organ tek vidalı parçada."""
	p = Pen(); d = p.d
	if k == 0:  # dişli teker
		[p.poly([(24 + math.cos(t - .2) * 17, 24 + math.sin(t - .2) * 17), (24 + math.cos(t) * 24, 24 + math.sin(t) * 24), (24 + math.cos(t + .2) * 17, 24 + math.sin(t + .2) * 17)], "#f4f8ff") for t in [i * .628 for i in range(10)]]; goz(p, 1, 24, 24, 16)
	elif k == 1:  # fıskiye göz
		[p.line([(24, 14), (24 + s * 9, 3), (24 + s * 17, 8)], "#6fd0ff", 4) for s in (-1, 1)]; burun(p, 0, 24, 27); goz(p, 0, 24, 30, 10)
	elif k == 2: el(p, 0); goz(p, 0, 24, 29, 9)
	elif k == 3:  # ejder burnu
		[p.poly([(24 + s * 8 - 6, 12), (24 + s * 10, -2), (24 + s * 8 + 6, 12)], "#ff8a2c") for s in (-1, 1)]; [p.poly([(24 + s * 8 - 3, 12), (24 + s * 9, 4), (24 + s * 8 + 3, 12)], "#ffe27a", None) for s in (-1, 1)]; burun(p, 0, 24, 26); agiz(p, 0, 24, 40, 14)
	elif k == 4: el(p, 0); agiz(p, 1, 24, 31, 13)
	else:  # planör burun
		[p.poly([(24, 24), (24 + s * 24, 16), (24 + s * 23, 36), (24, 40)], "#fff6e4") for s in (-1, 1)]; [p.line([(24 + s * 12, 34), (24 + s * 21, 31)], "#8fb8f0", 2) for s in (-1, 1)]; burun(p, 0, 24, 24)
	[p.ball(24 + s * 8, 45, 2, 2, GOLD) for s in (-1, 1)]
	return p.out()


def organ(n):
	if n >= 12: return demirbas(n - 12)
	p = Pen(); DRAW[n // 3](p, n % 3); return p.out()


def kamyon(n):
	p = Pen(); d = p.d; c = ("#d8894a", "#e8a05a", "#6a6f8c", "#f0d8a0")[n]
	if n == 3: [p.poly([(24, 20), (24 + s * 24, 2), (24 + s * 24, 20), (24 + s * 20, 28)], "#eef6ff") for s in (-1, 1)]
	lit(p, 1, 1, 46, 46, c, 5)
	for i in range(3): p.flat(3, 13 + i * 11, 42, 1, tone(c, -.3))
	for x in (4, 38):  # köşe demirleri
		for y in (4, 38): p.box(x, y, 6, 6, "#5a6080", 1); p.flat(x + 2, y + 2, 2, 2, "#c8d0e8")
	d.rectangle((1, 21, 46, 26), fill="#fff0c0", outline=INK)  # koli bandı
	p.ball(24, 24, 16, 16, INK); p.ball(24, 24, 14, 14, "#8fd8f0" if n != 2 else "#ffb84a"); d.arc((12, 12, 36, 36), 190, 260, fill=WHITE, width=2)
	if n == 1: [p.line([(8 + i * 12, 2), (12 + i * 10, 9), (8 + i * 12, 14)], INK, 1) for i in range(3)]
	if n == 2: [p.poly([(4 + i * 8, 1), (11 + i * 8, 1), (7 + i * 8, 9)], WHITE) for i in range(5)]; [p.poly([(4 + i * 8, 46), (11 + i * 8, 46), (7 + i * 8, 38)], WHITE) for i in range(5)]
	return p.out()


EV = (("#ffd27a", "#e8574f"), ("#8fd0e8", "#5a6ac8"), ("#ffa8b8", "#8a4a8a"), ("#b8e08a", "#d8824a"), ("#e8dcc8", "#4a5a78"), ("#c8a8f0", "#3f8a8a"))


def ev(n):
	p = Pen(72, 80); d = p.d; w, r = EV[n]
	x, y, a, h = ((9, 24, 54, 55), (12, 14, 48, 65), (7, 30, 58, 49), (10, 22, 52, 57), (14, 8, 44, 71), (8, 26, 56, 53))[n]
	lit(p, x, y, a, h, w, 2)
	for j in range(4): p.flat(x + 3 + (j % 2) * (a - 13), y + 8 + j * 12, 7, 2, tone(w, -.18))
	if n == 0: p.poly([(3, 26), (36, 3), (69, 26)], r); p.box(50, 4, 8, 14, "#c8584a")
	elif n == 1: p.box(8, 9, 56, 8, r, 2); [p.box(12 + i * 12, 3, 8, 8, r) for i in range(4)]
	elif n == 2: d.pieslice((3, 6, 69, 56), 180, 360, fill=r, outline=INK); [p.ball(18 + i * 18, 20 - (i == 1) * 6, 4, 4, tone(r, .5), None) for i in range(3)]
	elif n == 3: p.poly([(4, 24), (16, 7), (56, 7), (68, 24)], r); [p.line([(14 + i * 9, 9), (10 + i * 11, 22)], tone(r, -.3)) for i in range(6)]
	elif n == 4: p.box(10, 3, 52, 8, r, 2); p.line([(36, 3), (36, -4)], INK, 2); p.box(17, 6, 6, 5, RED)
	else: p.poly([(4, 28), (4, 17), (20, 26), (20, 15), (38, 26), (38, 13), (56, 26), (68, 28)], r); p.box(58, 6, 7, 21, "#8a5a5a")
	# Kapı aralığı ağzın altında kalır; iki yanda saksı.
	p.box(29, 69, 14, 10, tone(w, -.45), 1); [p.box(q, 72, 7, 7, "#d8824a", 1) or p.ball(q + 3, 70, 4, 4, "#5fb85a") for q in (x + 2, x + a - 9)]
	return p.out()


def yol(n):
	p = Pen(); d = p.d
	if n == 0:  # koli yığını
		lit(p, 3, 22, 24, 24, "#d8a060", 2); lit(p, 25, 27, 20, 19, "#c88a4a", 2); lit(p, 12, 4, 21, 19, "#e8b878", 2); [p.flat(x, y, 3, h, "#fff0c0") for x, y, h in ((13, 23, 21), (34, 28, 16), (21, 5, 16))]
	elif n == 1:  # koni
		p.poly([(24, 3), (38, 41), (10, 41)], "#ff7a2c"); p.poly([(20, 14), (28, 14), (31, 23), (17, 23)], WHITE, None); p.poly([(15, 30), (33, 30), (35, 36), (13, 36)], WHITE, None); p.box(5, 40, 38, 6, "#ff7a2c", 1); p.eye(19, 26, 3); p.eye(29, 26, 3)
	elif n == 2:  # çöp konteyneri
		lit(p, 4, 17, 40, 25, "#4fa87a", 2); p.poly([(3, 17), (8, 9), (45, 9), (45, 17)], "#3a8a62"); [p.flat(9 + i * 8, 21, 2, 17, "#2f6f50") for i in range(5)]; [p.ball(x, 44, 3, 3, INK) for x in (10, 38)]; p.poly([(14, 10), (18, 1), (24, 10)], "#ffe27a"); p.ball(33, 8, 4, 4, "#ff8fa8")
	elif n == 3:  # küçük araba (sola bakar)
		p.poly([(12, 25), (17, 12), (35, 12), (42, 25)], "#e8574f"); p.poly([(16, 24), (20, 15), (26, 15), (26, 24)], "#a8e0f0"); p.poly([(28, 24), (28, 15), (34, 15), (38, 24)], "#a8e0f0"); lit(p, 2, 24, 44, 15, "#e8574f", 4); [orb(p, x, 40, 6, 6, "#2a2438") or p.ball(x, 40, 2, 2, WHITE, None) for x in (12, 36)]; p.ball(5, 29, 2, 2, GOLD); p.flat(5, 34, 9, 2, INK)
	elif n == 4:  # koltuk
		lit(p, 8, 8, 32, 26, "#a85ac8", 6); lit(p, 3, 20, 10, 22, "#c07ae0", 4); lit(p, 35, 20, 10, 22, "#c07ae0", 4); lit(p, 11, 27, 26, 12, "#c07ae0", 3); [p.ball(x, 16, 1, 1, "#5a2a70", None) for x in (17, 24, 31)]; [p.flat(x, 42, 4, 4, INK) for x in (6, 38)]
	elif n == 5:  # levha
		p.box(22, 22, 4, 25, "#8f9cb8"); p.poly([(24, 1), (46, 12), (24, 25), (2, 12)], GOLD); p.eye(17, 12, 3); p.eye(31, 12, 3); d.arc((19, 13, 29, 21), 200, 340, fill=INK, width=2)
	elif n in (6, 7):  # koli, altın koli
		c = "#d8a060" if n == 6 else GOLD; lit(p, 6, 8, 36, 33, c, 3); p.flat(21, 9, 6, 31, "#fff0c0" if n == 6 else WHITE); p.box(28, 26, 10, 8, WHITE); p.flat(30, 28, 6, 1, INK)
		if n == 7: p.poly([(13, 5), (16, 11), (22, 13), (16, 15), (13, 21), (10, 15), (4, 13), (10, 11)], WHITE, None)
	elif n in (8, 9):  # kargocu güvercin
		orb(p, 23, 22, 14, 11, "#a8b4d0"); p.ball(9, 15, 7, 7, "#8f9cc0"); p.poly([(3, 15), (-3, 18), (4, 19)], GOLD); p.eye(8, 14, 2); p.poly([(20, 20), (40, 20), (33, 2 if n == 8 else 38)], "#dfe6f8"); p.poly([(35, 20), (47, 15), (46, 25)], "#7a88b0"); p.line([(22, 33), (22, 37)], INK); p.box(15, 36, 14, 11, "#d8a060", 1)
	elif n == 10:  # askı
		p.box(2, 20, 44, 7, "#ffcf3a", 3); [p.flat(5 + i * 9, 21, 4, 5, INK) for i in range(5)]; [p.line([(x, 0), (x, 20)], INK, 4) or p.line([(x, 0), (x, 20)], "#8f9cb8", 2) for x in (8, 40)]
	elif n == 11:  # trambolin
		[p.line([(x, 24), (x + s * 5, 34), (x, 44)], INK, 4) or p.line([(x, 24), (x + s * 5, 34), (x, 44)], "#c8d0e8", 2) for x, s in ((10, -1), (24, 1), (38, -1))]; p.box(1, 17, 46, 8, "#ff5f9a", 4); p.flat(4, 19, 40, 2, "#ffc0d8")
	elif n == 12: p.d.arc((15, 4, 33, 22), 180, 360, fill=INK, width=4); lit(p, 5, 13, 38, 30, "#8a5ac8", 3); [p.flat(x, 14, 4, 28, GOLD) for x in (12, 32)]; p.box(20, 23, 8, 7, GOLD, 1)  # bavul
	elif n == 13:  # alev
		p.poly([(24, 1), (36, 17), (42, 32), (34, 46), (14, 46), (6, 32), (13, 21), (18, 26)], "#ff6a2c"); p.poly([(25, 16), (33, 31), (30, 45), (17, 45), (14, 33), (20, 34)], "#ffd23a", None); p.ball(24, 41, 4, 5, WHITE, None)
	elif n == 14:  # mendil paraşüt
		p.poly([(2, 24), (8, 9), (24, 2), (40, 9), (46, 24), (38, 19), (31, 25), (24, 19), (17, 25), (10, 19)], "#fff6f0"); [p.line([(x, 22), (24, 46)], INK) for x in (4, 17, 31, 44)]; [p.ball(x, y, 3, 2, "#c8f0a8", None) for x, y in ((17, 11), (31, 13))]
	elif n == 15:  # su dalgası
		p.poly([(0, 47), (4, 22), (16, 8), (32, 5), (43, 13), (46, 24), (38, 20), (32, 24), (34, 34), (47, 47)], "#4fb0f0"); d.arc((14, 9, 42, 33), 200, 350, fill=WHITE, width=3); [p.ball(x, y, 2, 2, WHITE, None) for x, y in ((40, 25), (44, 30), (35, 28))]
	elif n == 16:  # hapşırık
		[p.ball(x, y, r, r, c) for x, y, r, c in ((12, 24, 11, "#c8f0a8"), (26, 17, 9, "#d8f8b8"), (27, 32, 9, "#b8e898"), (39, 24, 7, "#d8f8b8"))]; p.ball(20, 24, 12, 9, "#d8f8b8", None); [p.ball(x, y, 2, 2, "#8fd06a", None) for x, y in ((44, 10), (46, 38), (36, 6))]
	elif n == 17:  # koşan çene
		[p.poly([(24 + math.cos(t - .16) * 18, 24 + math.sin(t - .16) * 18), (24 + math.cos(t) * 24, 24 + math.sin(t) * 24), (24 + math.cos(t + .16) * 18, 24 + math.sin(t + .16) * 18)], RED) for t in [i * .524 for i in range(12)]]; orb(p, 24, 24, 20, 20, "#ff6f8f"); p.poly([(24, 24), (46, 10), (47, 38)], "#4a1030"); [p.poly([(29 + i * 5, 21 - i * 3), (34 + i * 5, 18 - i * 3), (32 + i * 5, 26 - i * 2)], WHITE, None) for i in range(3)]; [p.poly([(29 + i * 5, 27 + i * 3), (34 + i * 5, 30 + i * 3), (32 + i * 5, 23 + i * 2)], WHITE, None) for i in range(3)]; p.eye(21, 13, 5)
	elif n == 18:  # yüzü eksik müşteri: yüzsüz koca kafa
		orb(p, 24, 22, 21, 21, "#ffcfa0"); p.poly([(3, 18), (7, 4), (24, -2), (41, 4), (45, 18), (36, 9), (12, 9)], "#6a4a3a"); [p.ball(x, 23, 4, 5, "#ffcfa0") for x in (3, 45)]; lit(p, 10, 41, 28, 8, "#4f8ff0", 2)
	elif n == 19:  # kantar
		p.box(1, 38, 46, 9, "#8f9cb8", 2); p.box(18, 6, 4, 33, "#5a6080"); orb(p, 20, 14, 13, 13, WHITE); p.line([(20, 14), (28, 8)], RED, 2); [p.flat(20 + int(math.cos(t) * 10), 14 + int(math.sin(t) * 10), 2, 2, INK) for t in (2.6, 3.6, 4.7, 5.8, .5)]
	elif n == 20:  # dev el (alkış): sağa açık avuç
		[p.box(24, 3 + i * 9, 23, 9, "#fff0d8", 4) for i in range(5)]; p.box(2, 5, 27, 40, "#fff0d8", 7); p.box(-3, 12, 9, 27, "#4f8ff0", 1); d.arc((10, 12, 26, 36), 280, 80, fill="#c8a888", width=2)
	elif n == 21:  # el feneri
		p.poly([(18, 14), (47, 0), (47, 47), (18, 34)], "#fff2a0", None); lit(p, 2, 15, 18, 18, "#5a6080", 2); p.box(18, 11, 6, 26, GOLD, 1)
	elif n == 22:  # asfaltı yiyen kocaman ağız
		orb(p, 24, 24, 23, 23, "#5a5f7c"); p.poly([(24, 24), (50, 2), (50, 46)], "#3a0c20"); [p.poly([(27 + i * 6, 21 - i * 5), (34 + i * 6, 16 - i * 5), (33 + i * 6, 27 - i * 3)], WHITE) for i in range(3)]; [p.poly([(27 + i * 6, 27 + i * 5), (34 + i * 6, 32 + i * 5), (33 + i * 6, 21 + i * 3)], WHITE) for i in range(3)]; p.eye(20, 10, 6)
	else:  # rüzgâr
		[d.arc((4 + i * 3, 4 + i * 13, 40 - i * 2, 18 + i * 13), 150, 20, fill="#eef6ff", width=3) for i in range(3)]
	return p.out()


def simge(n):
	p = Pen(32, 32); d = p.d
	if n < 4: p.box(1, 1, 30, 30, tone(TINT[n], -.35), 5); put(p, small(n, 0, 28), 2, 2)
	elif n < 14:
		a, b = PAIRS[n - 4] if n < 10 else (n - 10, n - 10); p.poly([(0, 0), (31, 0), (0, 31)], tone(TINT[a], -.35), None); p.poly([(31, 0), (31, 31), (0, 31)], tone(TINT[b], -.35 if a != b else -.12), None); d.rectangle((0, 0, 31, 31), outline=INK); put(p, small(a, 0, 19), 0, 0); put(p, small(b, 1, 19), 13, 13)
	elif n < 18: p.ball(16, 16, 15, 15, "#5a4a1a"); put(p, small(n - 14, 2, 28), 2, 2)
	elif n < 24: p.box(0, 0, 32, 32, "#3a3264", 6); put(p, demirbas(n - 18).resize((30, 30), Image.BOX), 1, 1)
	else: p.ball(16, 16, 15, 15, ("#6a2a3a", "#3a6ab8", "#5a8a4a")[n - 24]); put(p, (yol(22), kamyon(3), ev(0).resize((96, 96), 0))[n - 24].resize((28, 28), Image.BOX), 2, 2)
	return p.im.resize((64, 64), 0)


# gök üstü, gök altı, uzak tepe, yakın renk, ışık
SEMT = (("#5fb8f0", "#c8f0f4", "#8fd0a0", "#5aa878", "#fff2a0"), ("#ff9a7a", "#ffe0a8", "#4fa8c8", "#e8c078", "#fff6d8"), ("#8a7ab0", "#e8b898", "#8a7f9c", "#5f5a7c", "#ffd23a"), ("#3f4a9a", "#a89ae0", "#8fa8d8", "#5a78a8", "#f4f8ff"))


def gok(n):
	t, near = divmod(n, 2); a, b, far, mid, sun = SEMT[t]; W, H = 320, 169; p = Pen(W, H); d = p.d; r = random.Random(t * 7 + 3)
	wave = lambda x, k, q: math.sin(2 * math.pi * k * x / W + q)
	if not near:
		for y in range(H):
			k = int(min(1, y / 120) * 9) / 9; c = tuple(int(int(a[i:i + 2], 16) * (1 - k) + int(b[i:i + 2], 16) * k) for i in (1, 3, 5)); d.line([(0, y), (W, y)], fill=c + (255,))
		p.ball(236, 34, 17, 17, tone(sun, .3), None); p.ball(236, 34, 13, 13, sun, None)
		for x in range(W): d.line([(x, 104 + 10 * wave(x, 2, t) + 7 * wave(x, 5, 1)), (x, H)], fill=tone(far, .25))
		for x in range(W): d.line([(x, 122 + 8 * wave(x, 3, 2) + 4 * wave(x, 7, t)), (x, H)], fill=far)
		if t == 3: [p.poly([(x - 34, 125), (x, 62 + i * 7), (x + 34, 125)], "#7a8fc8", None) or p.poly([(x - 9, 79 + i * 7), (x, 62 + i * 7), (x + 9, 79 + i * 7), (x + 3, 76 + i * 7), (x - 3, 81 + i * 7)], WHITE, None) for i, x in enumerate((56, 128, 270))]
		if t == 1: p.flat(0, 118, W, 60, far); [p.flat(r.randrange(W - 12), 121 + r.randrange(40), 10, 1, "#a8e4f0") for _ in range(40)]; p.poly([(80, 116), (110, 116), (104, 124), (86, 124)], RED); p.poly([(95, 90), (95, 114), (112, 114)], WHITE)
		for x, y, s in ((40, 24, 1), (150, 44, .7), (290, 62, .8)): [p.ball(x + i * 9 * s, y - (i == 1) * 4 * s, 9 * s, 6 * s, tone(b, .6), None) for i in range(3)]
		return p.out()
	base = lambda x: 146 + 5 * wave(x, 2, 1) + 3 * wave(x, 5, t)
	for x in range(W): d.line([(x, base(x)), (x, H)], fill=mid)
	spots = [14 + i * 29 + r.randrange(6) for i in range(11)]
	for i, x in [(-1, spots[-1] - W)] + list(enumerate(spots)):
		y = base(x) + 2; i %= 11
		if t == 0: p.box(x - 1, y - 16, 4, 17, "#7a5038"); p.ball(x + 1, y - 24, 11, 12, "#4fa86a"); p.ball(x - 3, y - 28, 4, 4, "#8fd88a", None)
		elif t == 1:
			if i % 3: p.line([(x, y), (x + 3, y - 18), (x + 7, y - 32)], "#8a5a38", 4); [p.line([(x + 7, y - 32), (x + 7 + q, y - 32 - 5 + abs(q) // 2)], "#3f9a6a", 4) for q in (-15, -8, 8, 15)]
			else: p.poly([(x - 14, y - 16), (x, y - 28), (x + 14, y - 16)], RED); p.poly([(x - 5, y - 16), (x, y - 28), (x + 5, y - 16)], WHITE, None); p.line([(x, y - 16), (x, y)], INK, 2)
		elif t == 2:
			h = 24 + (i * 11) % 27; p.box(x - 11, y - h, 22, h + 4, ("#6f6890", "#7f7498")[i % 2]); [p.flat(x - 7 + q * 8, y - h + 6 + j * 9, 4, 4, GOLD if (i + q + j) % 3 else "#3f3a5c") for q in range(2) for j in range(2)]
			if i % 2: p.box(x + 1, y - h - 15, 6, 16, "#c8605a"); [p.ball(x + 4 + q * 3, y - h - 20 - q * 6, 4 + q, 3 + q, "#c8c0d8", None) for q in range(3)]
		else: [p.poly([(x - 11 + j * 2, y - j * 9), (x + 11 - j * 2, y - j * 9), (x, y - 17 - j * 9)], ("#3f6a88", "#4a7a98")[i % 2]) for j in range(3)]; p.poly([(x - 4, y - 28), (x, y - 35), (x + 4, y - 28)], WHITE, None)
	return p.out()


SHEETS = {"organ": (organ, 18), "kamyon": (kamyon, 4), "ev": (ev, 6), "yol": (yol, 24), "simge": (simge, 27), "gok": (gok, 8)}


def build(name):
	draw, count = SHEETS[name]; cells = [draw(i) for i in range(count)]; w, h = cells[0].size
	page = Image.new("RGBA", (w * count, h)); [page.paste(cell, (i * w, 0)) for i, cell in enumerate(cells)]
	page.save(os.path.join(ART, "nk_%s.png" % name)); print("nk_" + name, page.size)
	return cells


if __name__ == "__main__":
	args = sys.argv[1:]; shown = [build(key) for key in ([a for a in args if a in SHEETS] or SHEETS)]
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGB", (1200, 1900), (104, 96, 130)); y = 0
			for cells in shown:
				x = 0; w, h = cells[0].size
				if w > 400: w, h = 300, 158
				for cell in cells:
					if x + w > 1200: x = 0; y += h + 4
					c = cell.resize((w, h), 0) if cell.size != (w, h) else cell; out.paste(c, (x, y), c); x += w
				y += h + 8
			out.crop((0, 0, 1200, min(1900, y))).save(path)
