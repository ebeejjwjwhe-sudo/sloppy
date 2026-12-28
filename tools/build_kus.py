"""5. Boss KUŞ resimleri • python -X utf8 tools/build_kus.py [kus|yan|ofke|alan|önizleme.png]

ks_kus: Boss, 200x200, 25 kare. Form başına 6: bekle, kanat yukarı, kanat aşağı, konuş, atıl, sersem (0-5 kırmızı kuş, 6-11 mavi kurye, 12-17 gece baykuşu); 18-19 minik kuş, 20 minik mutlu; 21-22 mavi dans, 23-24 baykuş dans.
ks_yan: yan karakterler ve eşyalar, 96x96; sıra YAN listesidir (w3_kus_cizim.gd Y sözlüğü aynı sırayı okur).
ks_ofke: ekranı kaplayan öfkeli yüz, 256x256, 3 kare.   ks_alan: müzenin çatısı, 3 kare 640x338 (akşam, fırtına, tutulma); gökyüzü 74. satırda biter.
"""
import math
import os
import random
import sys

from PIL import Image

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, tone
from build_gulle import lit, orb

KIZIL, KOYU, MAVI, ACIK, GECE, BORDO, TURUNCU = "#d8262c", "#8e1420", "#3f8fe8", "#a8dcff", "#3a4468", "#8a1f3a", "#ff9a2a"


def kalin(p, dots, c, w):
	p.line(dots, INK, w + 3); p.line(dots, c, w)


def tuyler(p, x, y, yon, aci, boy, c, n=5, kalinlik=5):
	"""Omuzdan açılan kanat: uzundan kısaya n tüy. aci derece, 0 yana, eksi yukarı."""
	for i in range(n):
		a = math.radians(aci + i * 17); r = boy * (1 - i * .13)
		ex, ey = x + yon * math.cos(a) * r, y + math.sin(a) * r
		kalin(p, [(x, y + i * 2), (ex, ey)], tone(c, -.08 * i), kalinlik); p.ball(ex, ey, kalinlik // 2 + 1, kalinlik // 2 + 1, tone(c, -.25))


def spiral(p, x, y, r=5):
	for i in range(3): p.d.arc((x - r + i * 2, y - r + i * 2, x + r - i * 2, y + r - i * 2), i * 80, i * 80 + 270, fill=INK)


# ---------------------------------------------------------------- 1: kırmızı kuş. Köşeli kafa, düz kaş, tek iri göz, iki antenli tepe, öne eğik gövde

def kizil(n, W=100):
	p = Pen(W, W); x, y = 50, 40; dal = n == 4; ser = n == 5
	if dal: x, y = 60, 46
	if ser: y = 48
	# kuyruk ve eğik gövde
	p.poly([(x - 34, y + 48), (x - 20, y + 30), (x - 12, y + 36), (x - 26, y + 54)], KOYU)
	kanat = {0: 38, 1: -62, 2: 62, 3: 20, 4: 150, 5: 74}[n]
	tuyler(p, x - 9, y + 20, -1, kanat if n != 4 else -8, 38 if n in (1, 2) else 31, KOYU, 5, 6)
	for s in (0, 1): ax = x - 9 + s * 12; kalin(p, [(ax, y + 40), (ax - (9 if dal else 1), y + 52)], TURUNCU, 2); p.line([(ax - (13 if dal else 6), y + 54), (ax + 5, y + 54)], INK, 3)
	p.poly([(x - 9, y + 11), (x + 13, y + 10), (x + 21, y + 20), (x + 16, y + 34), (x + 4, y + 45), (x - 14, y + 46), (x - 25, y + 38), (x - 18, y + 24)], KIZIL)
	p.poly([(x + 2, y + 16), (x + 15, y + 17), (x + 15, y + 30), (x + 3, y + 40), (x - 8, y + 41)], tone(KIZIL, -.25), None)
	p.poly([(x - 7, y + 13), (x + 2, y + 13), (x - 14, y + 37), (x - 21, y + 36)], tone(KIZIL, .22), None)
	tuyler(p, x + 11, y + 20, 1, {0: 48, 1: -58, 2: 60, 3: 24, 4: 172, 5: 78}[n], 36 if n in (1, 2) else 25, KIZIL, 5, 6)
	# tepe: iki ince tüy
	t = {0: 0, 1: 3, 2: -3, 3: 2, 4: -12, 5: 7}[n]
	kalin(p, [(x - 4, y - 13), (x - 5 + t, y - 23), (x - 8 + t * 2, y - 33)], KOYU, 3); kalin(p, [(x, y - 13), (x + t, y - 25), (x + t * 2, y - 36)], KIZIL, 3)
	# köşeli kafa
	p.box(x - 13, y - 14, 28, 28, KIZIL, 2); p.flat(x - 11, y - 12, 3, 24, tone(KIZIL, .25)); p.flat(x - 10, y + 9, 23, 3, tone(KIZIL, -.3))
	if ser: p.ball(x + 1, y - 1, 7, 7, WHITE); spiral(p, x + 1, y - 1, 6)
	else:
		p.box(x - 8, y - 6, 14, 14, WHITE); p.flat(x - 1, y - 5, 6, 12, "#ff9aa8"); p.flat(x - 7, y - 5, 4, 7, INK) if not dal else p.flat(x - 1, y - 3, 6, 8, INK)
	# gaga: koyu, açılır
	if n in (3, 4): p.poly([(x + 9, y - 5), (x + 27, y - 8), (x + 12, y + 2)], "#3a1420"); p.poly([(x + 9, y + 3), (x + 24, y + 11), (x + 9, y + 10)], "#3a1420"); p.poly([(x + 10, y), (x + 17, y + 2), (x + 10, y + 5)], "#ff6a7a", None)
	else: p.poly([(x + 9, y - 5), (x + 25, y + 1), (x + 9, y + 9)], "#3a1420"); p.line([(x + 11, y + 1), (x + 21, y + 1)], "#7a3a4a")
	# düz kaş
	p.box(x - 15, y - 13, 36, 7, KOYU if not ser else KIZIL, 1); p.flat(x - 13, y - 12, 32, 2, tone(KIZIL, .1))
	return p.out()


# ---------------------------------------------------------------- 2: mavi kurye. Uçuş gözlüğü alnında, postacı çantası, turuncu gaga, dağınık perçem

def mavi(n, W=100, dans=0):
	p = Pen(W, W); x, y = 50, 36; dal = n == 4; ser = n == 5
	if dal: x, y = 58, 42
	if ser: y = 43
	for s in (-1, 1):
		a = {0: 58, 1: -48, 2: 70, 3: 28, 4: 158, 5: 80}[n]
		if dans: a = (-70 if s == (1 if dans == 1 else -1) else 35)
		tuyler(p, x + s * 11, y + 21, s, a if not (dal and s < 0) else -2, 40 if n in (1, 2) or dans else 32, tone(MAVI, -.12), 6, 6)
	for s in (-1, 1):
		up = 9 if dans and s == (1 if dans == 1 else -1) else 0
		kalin(p, [(x + s * 6, y + 39), (x + s * (6 + up), y + 52 - up)], GOLD, 3); p.box(x + s * (6 + up) - 5, y + 51 - up, 11, 6, TURUNCU, 2)
	p.poly([(x - 12, y + 12), (x + 12, y + 12), (x + 17, y + 30), (x + 11, y + 44), (x - 11, y + 44), (x - 17, y + 30)], MAVI); p.ball(x, y + 29, 9, 12, ACIK, None)
	p.line([(x - 12, y + 14), (x + 13, y + 38)], INK, 5); p.line([(x - 12, y + 14), (x + 13, y + 38)], "#8a5a34", 3); lit(p, x + 7, y + 32, 17, 12, "#b87a44", 2); p.box(x + 12, y + 35, 7, 5, WHITE); p.flat(x + 15, y + 37, 2, 2, RED)
	orb(p, x, y, 17, 15, MAVI)
	p.poly([(x - 16, y - 2), (x - 24, y + 5), (x - 13, y + 8)], MAVI); p.poly([(x + 16, y - 2), (x + 24, y + 5), (x + 13, y + 8)], MAVI)
	for i, (a, b) in enumerate(((-9, -24), (0, -29), (9, -25))): p.poly([(x + a * .6 - 5, y - 11), (x + a + (3 if dal else 0) - (6 if dal else 0), y + b), (x + a * .6 + 5, y - 11)], tone(MAVI, .15 if i == 1 else 0))
	p.ball(x - 1, y + 4, 12, 8, ACIK, None)
	if ser: [p.ball(x + q, y, 5, 5, WHITE) or spiral(p, x + q, y, 4) for q in (-7, 7)]
	else:
		for q in (-7, 7):
			p.box(x + q - 4, y - 5, 9, 11, WHITE, 3); p.flat(x + q + (1 if dal else -1), y - 2, 4, 6, INK)
		if dal: p.line([(x - 13, y - 9), (x - 3, y - 5)], INK, 3); p.line([(x + 13, y - 9), (x + 3, y - 5)], INK, 3)
		if dans: [p.box(x + q - 5, y - 4, 11, 6, INK, 1) or p.flat(x + q - 3, y - 3, 4, 1, "#6fffb0") for q in (-7, 7)]; p.flat(x - 3, y - 2, 6, 2, INK)
	if n in (3, 4) or dans: p.poly([(x - 6, y + 5), (x, y + 2), (x + 6, y + 5), (x, y + 8)], TURUNCU); p.poly([(x - 5, y + 9), (x + 5, y + 9), (x, y + 14)], TURUNCU); p.flat(x - 3, y + 7, 7, 3, "#7a2030")
	else: p.poly([(x - 6, y + 5), (x, y + 3), (x + 6, y + 5), (x, y + 12)], TURUNCU)
	# alnındaki gözlük
	p.line([(x - 16, y - 8), (x + 16, y - 8)], INK, 4)
	for q in (-6, 6): p.ball(x + q, y - 10, 5, 4, "#6a4a34"); p.ball(x + q, y - 10, 3, 2, "#ffd84a", None)
	return p.out()


# ---------------------------------------------------------------- 3: gece baykuşu. Uzun bacak, yırtık pelerin, eğik mumlu taç, kor gibi iki dev göz

def gece(n, W=100, dans=0):
	p = Pen(W, W); x, y = 50, 34; dal = n == 4; ser = n == 5; yuk = n == 1
	if dal: x, y = 58, 42
	if ser: y = 40
	r = random.Random(n + dans * 7)
	for s in (-1, 1):
		k = 11 if dans and s == (1 if dans == 1 else -1) else 0
		kalin(p, [(x + s * 6, y + 40), (x + s * (9 + k), y + 50 - k // 2), (x + s * (5 + k), y + 61 - k)], "#5a4a6a", 2); fy = y + 61 - k; [p.line([(x + s * (5 + k), fy), (x + s * (5 + k) + q, fy + 3)], INK, 2) for q in (-5, 0, 5)]
	# pelerin
	ac = {0: 22, 1: 44, 2: 38, 3: 26, 4: 40, 5: 20}[n] if not dans else 40
	ust = -14 if yuk else (4 if n == 2 or dans else 14)
	for s in (-1, 1):
		dip = [(x + s * (ac - i * ac / 5), y + 52 - (i % 2) * 7 - (14 if yuk else 0) + abs(i - 2)) for i in range(6)]
		p.poly([(x, y + 12), (x + s * 14, y + 13), (x + s * ac, y + 14 + ust)] + dip, BORDO)
		for i in range(3): p.line([(x + s * (8 + i * 5), y + 18), (x + s * (10 + i * ac / 4), y + 42 - (8 if yuk else 0))], tone(BORDO, -.35), 2)
	# gövde
	p.ball(x, y + 28, 12, 17, GECE); p.poly([(x - 8, y + 17), (x + 8, y + 17), (x + 6, y + 38), (x, y + 43), (x - 6, y + 38)], "#b8b4d0", None); [p.d.arc((x - 6 + (i % 2) * 5, y + 18 + i * 5, x + 1 + (i % 2) * 5, y + 25 + i * 5), 0, 180, fill="#6a6a90") for i in range(4)]
	for i in range(7): a = x - 15 + i * 5; p.poly([(a - 4, y + 11), (a + 4, y + 11), (a, y + 20 + (i % 2) * 3)], "#e0dcf0")
	# kafa: kalp yüz, sivri kulak tüyleri
	for s in (-1, 1): p.poly([(x + s * 8, y - 10), (x + s * 24, y - (24 if not ser else 6)), (x + s * 18, y + 1)], GECE); p.poly([(x + s * 12, y - 9), (x + s * 20, y - (18 if not ser else 6)), (x + s * 16, y - 3)], BORDO, None)
	orb(p, x, y, 20, 17, GECE); p.ball(x - 8, y + 1, 10, 11, "#e8e4f4", None); p.ball(x + 8, y + 1, 10, 11, "#e8e4f4", None); p.poly([(x - 14, y + 7), (x + 14, y + 7), (x, y + 17)], "#e8e4f4", None)
	for q in (-8, 8):
		if ser: p.ball(x + q, y, 7, 7, WHITE); spiral(p, x + q, y, 6)
		elif dans: p.box(x + q - 7, y - 4, 15, 8, INK, 2); p.flat(x + q - 5, y - 3, 6, 2, "#6fffb0")
		else: p.ball(x + q, y, 8, 8 if not dal else 6, "#5a0a1c"); p.ball(x + q, y, 6, 6 if not dal else 4, "#ff3a3a", None); p.ball(x + q + (2 if dal else 0), y, 2, 3, "#ffd8a0", None)
	if dans: p.flat(x - 2, y - 2, 4, 2, INK)
	if dal or n == 3: p.line([(x - 17, y - 10), (x - 3, y - 5)], INK, 3); p.line([(x + 17, y - 10), (x + 3, y - 5)], INK, 3)
	if n in (3, 4) or dans: p.poly([(x - 4, y + 6), (x + 4, y + 6), (x, y + 11)], "#3a2a40"); p.flat(x - 2, y + 12, 5, 4, "#a81f3a"); p.poly([(x - 3, y + 15), (x + 3, y + 15), (x, y + 19)], "#3a2a40")
	else: p.poly([(x - 4, y + 6), (x + 4, y + 6), (x, y + 15)], "#3a2a40")
	# eğik taç: üç mum
	e = 5 if not ser else 12
	p.poly([(x - 9 + e, y - 15), (x + 10 + e, y - 19), (x + 11 + e, y - 13), (x - 7 + e, y - 10)], GOLD); p.flat(x - 1 + e, y - 15, 3, 3, RED)
	for i in range(3): a = x - 6 + e + i * 7; b = y - 16 - i * 1.4; p.box(a - 1, b - 7, 4, 7, WHITE); p.poly([(a - 1, b - 8), (a + 1 + r.randrange(-1, 2), b - 14), (a + 3, b - 8)], TURUNCU)
	return p.out()


def minik(n):
	"""Oynamak isteyen hali: aynı kırmızı kuş, avuç içi kadar."""
	p = Pen(100, 100); x, y = 50, 58; z = (0, 3, 6)[n]
	for s in (-1, 1): kalin(p, [(x + s * 5, y + 14), (x + s * (5 + (3 if n == 1 else 0)), y + 22)], TURUNCU, 2)
	orb(p, x, y + 5, 14, 13, KIZIL); tuyler(p, x - 11, y + 5, -1, 40 - z * 14, 12, KOYU, 3, 4); tuyler(p, x + 11, y + 5, 1, 40 - z * 14, 12, KOYU, 3, 4)
	p.box(x - 12, y - 17, 25, 21, KIZIL, 3); kalin(p, [(x - 3, y - 17), (x - 5, y - 25)], KOYU, 2); kalin(p, [(x + 1, y - 17), (x + 2, y - 28)], KIZIL, 2)
	if n < 2: [p.ball(x + q, y - 7, 5, 6, WHITE) or p.ball(x + q + 1, y - 5, 3, 4, INK, None) or p.flat(x + q, y - 8, 2, 2, WHITE) for q in (-6, 7)]
	else: [p.d.arc((x + q - 4, y - 10, x + q + 4, y - 2), 190, 350, fill=INK) or p.d.arc((x + q - 4, y - 9, x + q + 4, y - 1), 190, 350, fill=INK) for q in (-6, 7)]; [p.ball(x + q, y - 1, 2, 1, "#ff8fa0", None) for q in (-9, 10)]
	p.poly([(x - 3, y - 3), (x + 5, y - 3), (x + 1, y + 3)], "#3a1420")
	return p.out()


def kus():
	kareler = [kizil(i) for i in range(6)] + [mavi(i) for i in range(6)] + [gece(i) for i in range(6)] + [minik(i) for i in range(3)] + [mavi(1, dans=1), mavi(1, dans=2), gece(2, dans=1), gece(2, dans=2)]
	page = Image.new("RGBA", (200 * len(kareler), 200))
	for i, im in enumerate(kareler): page.paste(im, (i * 200, 0))
	page.save(os.path.join(ART, "ks_kus.png"))


# ---------------------------------------------------------------- yan karakterler ve eşyalar (48'lik tuval)

def tilki(p, m=0):
	p.poly([(12, 30), (1, 20 + m * 6), (4, 34), (12, 37)], "#ff9a4a"); p.poly([(1, 20 + m * 6), (3, 28), (6, 25)], WHITE, None)
	for a, b in ((14, -3), (19, 3), (29, -3), (34, 3)): kalin(p, [(a, 36), (a + (b if m else -b), 45)], "#7a3a24", 2)
	orb(p, 23, 32, 14, 8, "#ff8a3a"); p.ball(24, 36, 9, 3, WHITE, None); orb(p, 36, 24, 9, 8, "#ff8a3a")
	for q in (-1, 1): p.poly([(36 + q * 3, 18), (36 + q * 8, 8), (36 + q * 9, 21)], "#ff8a3a"); p.poly([(36 + q * 5, 18), (36 + q * 7, 12), (36 + q * 8, 20)], "#5a2a2a", None)
	p.poly([(38, 25), (47, 28), (38, 31)], WHITE); p.flat(45, 27, 2, 2, INK); p.eye(34, 22, 2); p.eye(40, 22, 2); p.line([(31, 18), (36, 20)], INK)


def kedi(p, m=0):
	kalin(p, [(36, 40), (44, 34), (42, 24)], "#8f9cb8", 3); orb(p, 24, 34, 13, 12, "#8f9cb8"); p.ball(24, 37, 7, 8, WHITE, None); orb(p, 24, 18, 13, 11, "#8f9cb8")
	for q in (-1, 1):
		if m and q > 0: p.poly([(28, 9), (33, 5), (32, 9), (37, 7), (36, 15)], "#8f9cb8"); p.ball(34, 5, 2, 2, RED, None)
		else: p.poly([(24 + q * 4, 9), (24 + q * 11, 0), (24 + q * 13, 14)], "#8f9cb8"); p.poly([(24 + q * 7, 8), (24 + q * 10, 4), (24 + q * 11, 12)], "#ff9cb4", None)
	if m: [p.line([(q - 3, 15), (q + 3, 19)], INK, 2) or p.line([(q + 3, 15), (q - 3, 19)], INK, 2) for q in (18, 30)]; p.ball(24, 24, 4, 3, "#7a2030")
	else: [p.ball(q, 17, 4, 5, "#c8ff5a") or p.flat(q, 14, 2, 7, INK) for q in (18, 30)]; p.poly([(22, 22), (26, 22), (24, 25)], "#ff8fa0", None); p.line([(20, 26), (24, 25), (28, 26)], INK)
	[p.line([(24 + q * 8, 22), (24 + q * 17, 20 + i * 4)], WHITE) for q in (-1, 1) for i in range(2)]


def eubar(p, m=0):
	"""EUBAR: koca çeneli, şaşı, dili dışarıda; parmağıyla seni gösterir."""
	p.poly([(10, 47), (13, 36), (35, 36), (39, 47)], "#b8e04a"); kalin(p, [(36, 40), (45, 34 - m * 4)], "#ffc89a", 4); p.flat(44, 30 - m * 4, 3, 5, "#ffc89a")
	p.poly([(12, 8), (34, 6), (39, 22), (35, 37), (14, 38), (8, 24)], "#ffc89a"); p.poly([(10, 10), (14, 1), (19, 6), (24, 0), (28, 6), (34, 1), (36, 10)], "#6a4a2a")
	p.ball(17, 17, 6, 6, WHITE); p.ball(30, 16, 7, 7, WHITE); p.flat(20, 17, 3, 3, INK); p.flat(25, 15, 3, 3, INK); p.line([(10, 9), (20, 11)], INK, 2); p.line([(26, 7), (36, 10)], INK, 2); p.ball(24, 22, 3, 3, "#e88a6a")
	if m: p.ball(24, 31, 10, 5, "#7a2030"); [p.flat(16 + i * 6, 27, 4, 3, WHITE) for i in range(3)]; p.poly([(20, 33), (29, 33), (31, 43), (24, 46), (20, 42)], "#ff7a94")
	else: p.d.arc((13, 22, 35, 36), 10, 170, fill=INK); p.d.arc((13, 23, 35, 37), 10, 170, fill=INK); p.flat(22, 34, 4, 4, WHITE)


def tukenmez(p, m=0):
	"""TÜKENMEZ: kapağı çiğnenmiş, mürekkebi akan tükenmez kalem. Hep sırıtır."""
	t = 6 if m else 0
	p.poly([(18 + t, 4), (32 + t, 4), (32, 34), (18, 34)], "#2f5ad8"); p.poly([(18, 34), (32, 34), (26 - t // 2, 45)], "#e8d8b0"); p.poly([(24, 41), (28, 41), (26 - t // 2, 47)], INK)
	p.poly([(16 + t, 2), (34 + t, 2), (33 + t, 9), (30 + t, 7), (26 + t, 10), (22 + t, 7), (17 + t, 9)], "#16246a"); p.box(33 + t, 4, 4, 14, "#16246a", 1); [p.ball(12 + i * 3, 40 + i * 2, 2, 2, "#16246a", None) for i in range(2)]
	x = 25 + t // 2
	p.ball(x - 5, 15, 5, 5, "#fff27a"); p.ball(x + 6, 14, 6, 6, "#fff27a"); p.flat(x - 5, 15, 2, 2, INK); p.flat(x + 7, 14, 2, 2, INK); p.line([(x - 11, 8), (x - 2, 12)], INK, 2); p.line([(x + 13, 7), (x + 3, 11)], INK, 2)
	p.poly([(x - 9, 21), (x, 25), (x + 10, 20), (x + 6, 31), (x - 5, 31)], INK); [p.flat(x - 6 + i * 4, 24, 3, 4, "#fff27a") for i in range(4)]
	kalin(p, [(18, 24), (8, 28 - m * 14)], "#2f5ad8", 2); kalin(p, [(32, 24), (43, 22 + m * 6)], "#2f5ad8", 2); [p.line([(43, 22 + m * 6), (47, 19 + i * 3 + m * 6)], INK) for i in range(3)]


def araba(p):
	p.poly([(2, 30), (8, 28), (14, 16), (34, 16), (40, 28), (46, 30), (46, 40), (2, 40)], "#c8b83a"); p.poly([(15, 18), (33, 18), (37, 28), (11, 28)], "#8fd8f0"); p.flat(4, 34, 40, 2, "#8a7a1f"); p.box(28, 32, 10, 7, "#d86a4a"); p.line([(5, 32), (12, 38)], "#7a4a2a", 2)
	p.ball(24, 15, 9, 9, "#ffb48a"); p.eye(20, 13, 3); p.eye(29, 12, 4); p.ball(24, 20, 5, 3, "#7a2030"); p.poly([(15, 9), (18, 3), (31, 2), (34, 9)], "#e8434f"); p.flat(31, 8, 8, 2, "#e8434f"); kalin(p, [(14, 26), (4, 20)], "#ffb48a", 3)
	for q in (12, 36): p.ball(q, 41, 6, 6, "#2a2438"); p.ball(q, 41, 2, 2, "#b8b4c8")


def ucak(p):
	p.poly([(1, 22), (8, 12), (12, 20), (40, 18), (47, 24), (40, 30), (12, 30), (4, 28)], "#7f9a6a"); p.poly([(18, 25), (32, 25), (22, 42), (15, 42)], tone("#7f9a6a", -.25)); p.poly([(20, 20), (30, 20), (22, 8), (17, 8)], "#7f9a6a"); p.ball(38, 22, 4, 3, "#8fe0ff"); p.eye(30, 23, 3); [p.poly([(34 + i * 3, 27), (37 + i * 3, 27), (35 + i * 3, 30)], WHITE, None) for i in range(3)]


def tank(p):
	lit(p, 3, 30, 40, 11, "#6a7a4a", 4); [p.ball(9 + i * 7, 39, 4, 4, "#3a3a2a") for i in range(5)]; lit(p, 11, 17, 24, 14, "#7f9a6a", 5); lit(p, 33, 20, 15, 6, "#5a6a4a", 1); p.eye(18, 23, 3); p.eye(27, 23, 3); p.line([(14, 18), (21, 20)], INK, 2); p.line([(31, 18), (24, 20)], INK, 2); p.flat(18, 28, 11, 1, INK); p.line([(14, 17), (10, 5)], INK, 2); p.poly([(10, 5), (2, 3), (10, 10)], RED)


def fuze(p):
	p.poly([(16, 14), (24, 2), (32, 14), (32, 36), (16, 36)], WHITE); p.poly([(16, 14), (24, 2), (32, 14)], RED); p.poly([(16, 28), (8, 40), (16, 37)], RED); p.poly([(32, 28), (40, 40), (32, 37)], RED); p.eye(21, 20, 3); p.eye(28, 20, 3); p.poly([(18, 26), (30, 26), (27, 31), (21, 31)], INK); p.poly([(19, 37), (29, 37), (24, 47)], TURUNCU)


def general(p):
	"""BIG YAHU: kafası telefon ahizesi olan, madalyalı general."""
	p.poly([(6, 47), (10, 32), (38, 32), (42, 47)], "#4a5a3a"); [p.ball(14 + i * 5, 39, 2, 2, (GOLD, RED, "#6fffe8")[i]) for i in range(3)]; p.flat(8, 33, 8, 3, GOLD); p.flat(32, 33, 8, 3, GOLD)
	p.box(15, 8, 18, 26, "#d8323f", 5); p.box(9, 3, 30, 12, "#d8323f", 5); p.box(10, 25, 28, 10, "#d8323f", 5); p.flat(12, 5, 24, 2, "#ff8f8a"); p.eye(20, 15, 4); p.eye(29, 15, 4); p.line([(14, 9), (22, 12)], INK, 2); p.line([(34, 9), (26, 12)], INK, 2); p.ball(24, 27, 7, 4, "#7a2030"); p.flat(20, 25, 9, 2, WHITE)
	p.poly([(12, 4), (16, -3), (33, -3), (36, 4)], "#4a5a3a"); p.flat(22, -1, 5, 4, GOLD)


def kutu(p, m=0):
	"""Kurmalı müzik kutusu: üstünde dönen minik balerin tost."""
	lit(p, 7, 26, 30, 19, "#c86ae0", 3); p.flat(10, 33, 24, 2, GOLD); p.eye(16, 38, 3); p.eye(27, 38, 3); p.flat(19, 42, 6, 1, INK); p.box(5, 22, 34, 6, "#8a3fb8", 1); p.line([(22, 22), (22, 16)], INK, 3)
	p.poly([(14, 16), (30, 16), (26, 11), (18, 11)], "#ff9cc4"); lit(p, 16 + m, 1, 13, 12, "#e8b070", 3); p.flat(19 + m, 6, 2, 2, INK); p.flat(24 + m, 6, 2, 2, INK)


def kol(p):
	kalin(p, [(8, 24), (28, 24), (28, 38)], "#c8c4d8", 4); p.ball(28, 41, 5, 5, RED); p.ball(8, 24, 4, 4, GOLD)


def ruya(p):
	"""Kuşun aklındaki: tilki kulaklı, tek gözü perçemli kılıççı. Kostümü ve yüzü bizim."""
	kalin(p, [(6, 44), (42, 12)], "#d8e4ff", 3); kalin(p, [(6, 44), (13, 38)], "#8a1f3a", 4)
	p.poly([(12, 47), (17, 29), (31, 29), (36, 47)], "#2a3a7a"); p.poly([(21, 29), (27, 29), (24, 38)], WHITE); p.flat(16, 38, 17, 3, "#ff8a3a")
	for q in (-1, 1): p.poly([(24 + q * 3, 11), (24 + q * 11, -1), (24 + q * 12, 15)], "#f0f0ff"); p.poly([(24 + q * 6, 9), (24 + q * 10, 3), (24 + q * 11, 13)], "#ff8a3a", None)
	p.poly([(10, 12), (38, 12), (41, 33), (33, 27), (15, 27), (7, 33)], "#f0f0ff"); orb(p, 24, 19, 10, 10, "#ffe0c8"); p.poly([(13, 17), (15, 8), (33, 8), (35, 17), (29, 13), (25, 21), (21, 13)], "#f0f0ff"); p.flat(18, 19, 3, 5, "#3aa8a0"); p.flat(30, 19, 3, 5, "#3aa8a0"); p.flat(22, 26, 5, 1, INK)


def yumurta(p):
	orb(p, 24, 26, 14, 18, "#ffe8d0"); [p.ball(a, b, 3, 2, KIZIL, None) for a, b in ((18, 20), (30, 26), (21, 35), (29, 14))]


def civciv(p):
	[kalin(p, [(24 + q * 5, 36), (24 + q * 6, 44)], TURUNCU, 2) for q in (-1, 1)]; orb(p, 24, 26, 13, 12, KIZIL); p.poly([(20, 15), (22, 6), (26, 14), (30, 7), (30, 16)], KOYU); p.eye(19, 23, 4); p.eye(29, 23, 4); p.poly([(20, 28), (28, 28), (24, 35)], GOLD); p.line([(13, 17), (21, 20)], INK, 2); p.line([(35, 17), (27, 20)], INK, 2)


def mektup(p):
	lit(p, 6, 13, 36, 24, WHITE, 1); p.line([(7, 14), (24, 27), (41, 14)], INK, 2); p.ball(24, 27, 5, 5, RED); p.flat(23, 25, 3, 5, WHITE)


def tuy(p, c):
	p.poly([(24, 1), (31, 12), (32, 28), (24, 40), (16, 28), (17, 12)], c); p.poly([(24, 3), (24, 38), (18, 28), (19, 13)], tone(c, .35), None); p.line([(24, 8), (24, 47)], INK, 2); [p.line([(24, 14 + i * 7), (30, 11 + i * 7)], tone(c, -.35)) for i in range(4)]


def video(p):
	lit(p, 3, 8, 42, 31, "#2a2438", 2); p.flat(6, 11, 36, 20, "#5ad8a0"); p.ball(24, 24, 8, 7, "#ffc89a"); p.eye(21, 22, 2); p.eye(28, 22, 2); p.box(18, 16, 13, 10, "#ff3a4a", 2); p.poly([(22, 18), (22, 24), (28, 21)], WHITE, None); p.flat(6, 34, 36, 2, "#6a6480"); p.flat(6, 34, 14, 2, "#ff3a4a"); p.ball(20, 34, 2, 2, "#ff3a4a", None)


def anten(p):
	p.line([(24, 46), (24, 6)], INK, 5); p.line([(24, 45), (24, 7)], "#b8b4c8", 2); [p.line([(24 - r, y), (24 + r, y)], INK, 4) or p.line([(25 - r, y), (23 + r, y)], "#d8d4e8", 1) for r, y in ((20, 12), (15, 20), (10, 28))]


def saksi(p):
	[kalin(p, [(24, 26), (24 + q, 8 + abs(q) // 2)], "#3fbf6a", 3) or p.ball(24 + q, 7 + abs(q) // 2, 4, 4, "#ff7eb0") for q in (-13, 0, 13)]; p.poly([(11, 25), (37, 25), (32, 46), (16, 46)], "#c86a3a"); p.box(9, 22, 30, 7, "#d87a4a", 1); p.eye(20, 35, 2); p.eye(28, 35, 2)


def klima(p):
	lit(p, 4, 12, 40, 26, "#d8dcea", 2); p.ball(18, 25, 10, 10, "#3a3448"); [p.line([(18, 25), (18 + 8 * math.cos(i * 1.57 + .4), 25 + 8 * math.sin(i * 1.57 + .4))], "#8f9cb8", 3) for i in range(4)]; [p.flat(32, 17 + i * 5, 9, 2, "#8f9cb8") for i in range(4)]


def tabela(p):
	p.box(22, 28, 5, 19, "#8a5a34"); lit(p, 3, 6, 42, 23, "#ffd84a", 2); p.eye(14, 15, 3); p.eye(34, 15, 3); p.poly([(18, 20), (30, 20), (24, 25)], INK); p.flat(20, 10, 8, 3, RED)


def nota(p):
	p.ball(15, 37, 7, 5, "#5affa0"); p.ball(35, 32, 7, 5, "#5affa0"); p.line([(21, 36), (21, 8)], INK, 4); p.line([(41, 31), (41, 5)], INK, 4); p.poly([(20, 6), (42, 2), (42, 11), (20, 15)], "#5affa0")


def yildiz(p, c=GOLD):
	p.poly([(24 + (22 if i % 2 == 0 else 10) * math.sin(i * math.pi / 5), 25 - (22 if i % 2 == 0 else 10) * math.cos(i * math.pi / 5)) for i in range(10)], c); p.eye(19, 23, 3); p.eye(29, 23, 3); p.ball(24, 30, 4, 2, "#7a2030")


def kiraz(p):
	p.line([(16, 30), (26, 6), (33, 29)], INK, 4); p.line([(16, 30), (26, 6), (33, 29)], "#3fbf6a", 2); p.poly([(26, 7), (40, 3), (36, 14)], "#3fbf6a"); orb(p, 15, 34, 10, 10, RED); orb(p, 34, 34, 10, 10, RED); p.eye(12, 33, 2); p.eye(18, 33, 2)


def pence(p):
	for i in range(3): kalin(p, [(24, 4), (10 + i * 14, 24), (8 + i * 16, 36)], "#5a4a6a", 5); p.poly([(5 + i * 16, 33), (12 + i * 16, 33), (8 + i * 16, 47)], WHITE)
	orb(p, 24, 7, 9, 6, "#5a4a6a")


def kilic(p):
	p.poly([(21, 32), (21, 8), (24, 1), (27, 8), (27, 32)], "#e8f0ff"); p.flat(22, 8, 1, 23, WHITE); p.flat(25, 6, 1, 26, "#8f9cc8"); p.box(14, 32, 21, 5, GOLD, 1); p.box(22, 37, 5, 8, "#8a5a34"); p.ball(24, 46, 2, 1, RED)


def yildirim(p):
	p.poly([(28, 1), (10, 26), (21, 26), (15, 47), (38, 19), (26, 19)], GOLD)


YAN = [lambda p: tilki(p), lambda p: tilki(p, 1), kedi, lambda p: kedi(p, 1), eubar, lambda p: eubar(p, 1), tukenmez, lambda p: tukenmez(p, 1), araba, ucak, tank, fuze, general, kutu, lambda p: kutu(p, 1), kol, ruya, yumurta, civciv, mektup,
	lambda p: tuy(p, KIZIL), lambda p: tuy(p, MAVI), lambda p: tuy(p, "#6a4fb8"), video, anten, saksi, klima, tabela, nota, yildiz, kiraz, pence, kilic, yildirim]


def yan():
	page = Image.new("RGBA", (96 * len(YAN), 96))
	for i, f in enumerate(YAN): p = Pen(); f(p); page.paste(p.out(), (i * 96, 0))
	page.save(os.path.join(ART, "ks_yan.png"))


# ---------------------------------------------------------------- ekranı kaplayan yüz

def ofke():
	page = Image.new("RGBA", (256 * 3, 256))
	for n, (c, k) in enumerate(((KIZIL, KOYU), (MAVI, "#1f4f9a"), (GECE, "#1a2038"))):
		p = Pen(128, 128); r = random.Random(n)
		for i in range(26): a = i * math.tau / 26; q = 62 + r.randrange(-3, 3); p.poly([(64 + 44 * math.cos(a - .16), 64 + 44 * math.sin(a - .16)), (64 + q * math.cos(a), 64 + q * math.sin(a)), (64 + 44 * math.cos(a + .16), 64 + 44 * math.sin(a + .16))], k if i % 2 else c)
		if n == 0: p.box(16, 18, 96, 92, c, 10)
		else: p.ball(64, 64, 50, 48, c)
		if n == 2: p.ball(44, 60, 25, 28, "#c8c0dc", None); p.ball(84, 60, 25, 28, "#c8c0dc", None)
		for q in (-1, 1):
			x = 64 + q * 23; p.ball(x, 50, 17, 16, "#1a0410"); p.ball(x, 51, 11, 11, "#ff1f2a", None); p.ball(x, 51, 5, 7, "#ffd0a0", None); p.flat(x - 1, 46, 2, 10, INK); [p.line([(x + q * 13, 48 + i * 4), (x + q * 19, 44 + i * 6)], "#7a0f1c") for i in range(3)]
			p.poly([(64 + q * 4, 45), (64 + q * 46, 22), (64 + q * 48, 34), (64 + q * 6, 53)], INK)
		p.poly([(40, 72), (64, 62), (88, 72), (80, 112), (64, 122), (48, 112)], INK); p.poly([(44, 75), (64, 78), (84, 75), (77, 108), (64, 115), (51, 108)], "#8a0f24", None)
		gaga = ("#3a1420", TURUNCU, "#4a3a54")[n]; p.poly([(38, 72), (64, 58), (90, 72), (64, 82)], gaga); p.poly([(47, 106), (64, 112), (81, 106), (64, 125)], gaga)
		for i in range(6): p.poly([(45 + i * 7, 77), (51 + i * 7, 77), (48 + i * 7, 86)], WHITE)
		page.paste(p.out(), (n * 256, 0))
	page.save(os.path.join(ART, "ks_ofke.png"))


# ---------------------------------------------------------------- müzenin çatısı

GOK = (("#ff8a4a", "#d8486a", "#5a2a5a"), ("#3a6ab8", "#24427a", "#141f44"), ("#4a1630", "#24102e", "#0c0818"))
YER = (("#a86a5a", "#8a5048"), ("#5a7a9a", "#48647f"), ("#40365a", "#332a4a"))


def alan():
	W, H, Y = 320, 169, 37; page = Image.new("RGBA", (640 * 3, 338))
	for n in range(3):
		p = Pen(W, H); d = p.d; r = random.Random(n + 3); a, b, c = GOK[n]; f, g = YER[n]
		for y in range(Y + 1):
			t = y / Y; q = tone(c, 0); u, v = (c, b) if t < .5 else (b, a); w = (t * 2) % 1.0 if t < 1 else 1
			A, B = ([int(z[i:i + 2], 16) for i in (1, 3, 5)] for z in (u, v)); w = round(w * 5) / 5; d.line((0, y, W, y), fill=tuple(int(A[i] + (B[i] - A[i]) * w) for i in range(3)))
		if n == 0: p.ball(250, 34, 17, 17, "#ffe08a", None); [d.line((230, 28 + i * 5, 270, 28 + i * 5), fill="#ff8a4a") for i in range(3)]
		elif n == 1: [p.ball(20 + i * 34, 6 + (i % 3) * 3, 26, 9, tone("#24427a", -.35), None) for i in range(10)]; p.line([(70, 12), (64, 22), (71, 22), (62, 36)], "#fff6a0", 2)
		else: p.ball(160, 17, 16, 16, "#ff4a3a", None); p.ball(160, 17, 14, 14, "#12061a", None); [p.flat(r.randrange(W), r.randrange(30), 1, 1, WHITE) for _ in range(50)]
		x = 0
		while x < W:  # şehir: masaüstü kuleleri
			w = r.randrange(9, 22); h = r.randrange(6, 24); d.rectangle((x, Y - h, x + w, Y), fill=tone(c, -.2 if n else -.1))
			for i in range(x + 2, x + w - 2, 4):
				for j in range(Y - h + 3, Y - 2, 5):
					if r.random() < .5: p.flat(i, j, 2, 2, ("#ffd08a", "#8fd0ff", "#ff5a5a")[n])
			x += w + r.randrange(0, 5)
		d.rectangle((0, Y, W, H), fill=f)
		for i in range(1, 10): y = Y + int((H - Y) * (i / 9) ** 1.15); d.line((0, y, W, y), fill=g)
		for i in range(9):
			y0, y1 = (Y + int((H - Y) * (q / 9) ** 1.15) for q in (i, i + 1))
			for q in range(-1, 14): z = q * 26 + (i % 2) * 13; d.line((z, y0, z, y1), fill=g)
		for _ in range(26): x, y = r.randrange(W), r.randrange(Y + 8, H); p.flat(x, y, r.randrange(3, 9), 2, tone(f, r.choice((-.14, .1))))
		# korkuluk ve cam kubbe izi
		d.rectangle((0, Y - 3, W, Y + 3), fill=tone(f, -.35)); d.line((0, Y - 4, W, Y - 4), fill=INK); d.line((0, Y + 4, W, Y + 4), fill=INK); d.line((0, Y - 2, W, Y - 2), fill=tone(f, .25))
		for x in range(12, W, 42): p.box(x, Y - 8, 9, 12, tone(f, -.15), 1)
		d.ellipse((118, 82, 202, 126), outline=tone(f, -.3), width=2); [d.line((160, 104, 160 + 42 * math.cos(i * math.pi / 4), 104 + 22 * math.sin(i * math.pi / 4)), fill=tone(f, -.2)) for i in range(8)]
		page.paste(p.out(), (n * 640, 0))
	page.save(os.path.join(ART, "ks_alan.png"))


if __name__ == "__main__":
	args = sys.argv[1:]; names = [a for a in args if not a.endswith(".png")] or ["kus", "yan", "ofke", "alan"]
	for name in names: globals()[name]()
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGBA", (1800, 1480), "#6a5a80"); k, y, o = (Image.open(os.path.join(ART, "ks_%s.png" % n)) for n in ("kus", "yan", "ofke"))
			for i in range(25): out.alpha_composite(k.crop((i * 200, 0, i * 200 + 200, 200)), (i % 9 * 200, i // 9 * 200))
			for i in range(len(YAN)): out.alpha_composite(y.crop((i * 96, 0, i * 96 + 96, 96)), (i % 17 * 104, 610 + i // 17 * 104))
			out.alpha_composite(o, (0, 830)); a = Image.open(os.path.join(ART, "ks_alan.png")); out.alpha_composite(a.resize((1800, 317), 0), (0, 1120)); out.save(path)
