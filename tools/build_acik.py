"""4. Boss HEP AÇIK resimleri • python -X utf8 tools/build_acik.py [esya|boss|önizleme.png]

acik_esya: saldırı pencerelerinin içindekiler, 96x96, 17 kare (sıra KINDS; w3_kat_acik.gd'deki ATTACKS/FRAMES aynı sırayı okur).
acik_boss: hiç kapanmamış ekran, 200x200, 18 kare. Form başına 5: bekle, bekle, konuş, saldır, donuk (0-4 UYKU, 5-9 YÖNETİCİ, 10-14 KAPATILIYOR), 15-16 kapatma düğmesi (dik, basık), 17 kapanmış hali.
"""
import math
import os
import random
import sys

from PIL import Image

from build_asfalt import INK, Pen, tone

ART = os.path.join(os.path.dirname(__file__), "..", "assets", "sprites", "w3")
WHITE, GOLD, RED, BLUE, GREEN, PINK, GREY, SKIN = "#fff6e4", "#ffc93a", "#e8434f", "#58a8ff", "#5fd06a", "#ff7eb0", "#9aa0b8", "#ffc89a"
CASE, DARK, CYAN, PURPLE = "#d8cfae", "#141024", "#6fffe8", "#8a5fe0"
KINDS = ["yastik", "yumruk", "yalvar", "koruyucu", "esneme", "kapak", "horultu", "tarama", "kilit", "sonlandir", "oncelik", "cpu", "elektrik", "hortum", "kapat", "yeniden", "mini"]


def goz(p, x, y, r=4, look=0, kapak=0.0, c=INK):
	p.ball(x, y, r, r, WHITE); p.flat(x - 1 + look, y - 1, max(2, r - 2), max(2, r - 1), c)
	if kapak: p.d.pieslice((x - r, y - r, x + r, y + r), 180, 360, fill=tone(PURPLE, -.2), outline=INK) if kapak < 1 else p.ball(x, y, r, r, tone(PURPLE, -.2)); p.line([(x - r, y), (x + r, y)], INK)


def yildirim(p, x, y, k=1.0, c=GOLD): p.poly([(x + 4 * k, y - 10 * k), (x - 6 * k, y + 2 * k), (x - 1 * k, y + 2 * k), (x - 4 * k, y + 11 * k), (x + 7 * k, y - 3 * k), (x + 1 * k, y - 3 * k)], c)


def yastik(p):
	p.poly([(5, 13), (14, 17), (34, 17), (43, 13), (41, 25), (43, 39), (34, 36), (14, 36), (5, 39), (7, 26)], "#e8e0ff"); p.poly([(8, 34), (14, 32), (34, 32), (40, 34), (42, 38), (34, 35), (14, 35), (6, 38)], "#b8a8e0", None)
	for x in (12, 21, 30): p.flat(x, 18, 3, 14, "#c8b8f0")
	p.line([(15, 25), (20, 25)], INK, 2); p.line([(27, 25), (32, 25)], INK, 2); p.box(20, 28, 8, 4, "#5a1430", 1); p.flat(29, 30, 2, 5, CYAN)
def yumruk(p):
	p.box(17, 34, 15, 13, "#3a62b8", 1); p.flat(19, 36, 3, 9, "#6f9ae8"); p.box(7, 9, 35, 27, SKIN, 7); p.poly([(9, 28), (40, 28), (37, 35), (12, 35)], tone(SKIN, -.22), None)
	for i in range(4): p.box(8 + i * 8, 6, 9, 15, SKIN, 3); p.flat(10 + i * 8, 8, 4, 3, tone(SKIN, .5))
	p.box(5, 19, 20, 9, tone(SKIN, .15), 4); p.line([(29, 25), (33, 27), (37, 25)], INK, 2)
def yalvar(p):
	for s in (0, 1):
		x = 11 if s == 0 else 26
		p.box(x, 20, 11, 24, SKIN if s == 0 else tone(SKIN, -.12), 4)
		for i in range(3): p.box(x + (i * 4 if s == 0 else 6 - i * 4), 6 + i * 3, 5, 18, SKIN if s == 0 else tone(SKIN, -.12), 2)
	p.box(8, 38, 31, 9, "#5a5568", 1); p.flat(10, 40, 27, 2, "#8a86a0")
	for x, y in ((5, 12), (42, 16), (7, 27)): p.poly([(x, y - 4), (x + 3, y + 1), (x - 3, y + 1)], BLUE, None); p.ball(x, y + 2, 3, 3, BLUE, None)
def koruyucu(p):
	p.flat(0, 0, 48, 48, DARK)
	for x, y in ((5, 7), (41, 11), (12, 40), (36, 42), (24, 4), (3, 26)): p.flat(x, y, 2, 2, "#8a86c0")
	p.ball(24, 33, 17, 6, PINK); p.ball(24, 32, 5, 2, DARK); p.poly([(8, 11), (18, 11), (25, 18), (32, 11), (41, 11), (29, 26), (20, 26)], PINK); p.flat(10, 12, 7, 2, tone(PINK, .6)); goz(p, 19, 20, 3, 0, .5); goz(p, 30, 20, 3, 0, .5)
def esneme(p):
	p.ball(24, 25, 21, 21, PURPLE); p.ball(24, 30, 14, 14, "#2a0c28"); p.d.pieslice((12, 32, 36, 50), 180, 360, fill="#ff6f8f", outline=INK)
	for x in (13, 20, 27): p.poly([(x, 18), (x + 7, 18), (x + 3, 25)], WHITE)
	p.line([(11, 12), (18, 9)], INK, 2); p.line([(30, 9), (37, 12)], INK, 2); p.flat(38, 14, 3, 8, CYAN)
	for r in (6, 3): p.d.arc((24 - r, 27 - r, 24 + r, 27 + r), 30, 320, fill="#8a3a68", width=1)
def kapak(p):
	p.ball(24, 25, 22, 19, WHITE); p.ball(24, 30, 10, 11, BLUE); p.ball(24, 31, 5, 6, INK); p.flat(20, 26, 3, 3, WHITE)
	p.d.pieslice((2, 3, 46, 47), 180, 360, fill=tone(PURPLE, -.15), outline=INK); p.flat(6, 22, 36, 4, tone(PURPLE, -.35)); p.line([(3, 26), (45, 26)], INK, 2)
	for i in range(6): p.line([(6 + i * 7, 26), (4 + i * 8, 33)], INK, 2)
	for x, y in ((9, 40), (38, 41)): p.line([(x - 4, y), (x + 4, y + 2)], RED, 1)
def horultu(p):
	p.poly([(17, 3), (30, 3), (35, 26), (42, 34), (36, 44), (11, 44), (5, 34), (12, 26)], SKIN); p.poly([(19, 5), (23, 5), (19, 26), (15, 30)], tone(SKIN, .5), None); p.ball(15, 37, 5, 4, "#5a1430"); p.ball(32, 37, 5, 4, "#5a1430"); p.ball(24, 33, 6, 4, tone(SKIN, .25), None)
	for x, y, s in ((38, 10, 7), (43, 2, 4)): p.line([(x, y), (x + s, y), (x, y + s), (x + s, y + s)], CYAN, 2)
	p.ball(15, 43, 4, 4, "#a8ecff")
def tarama(p):
	p.box(3, 8, 42, 16, GREY, 3); p.flat(6, 11, 36, 3, tone(GREY, .5)); p.box(9, 16, 30, 6, GREEN, 1); p.flat(11, 18, 26, 2, "#e0ffd8"); p.poly([(12, 25), (36, 25), (44, 47), (4, 47)], "#2f8a5a", None)
	for y in (29, 35, 41): p.line([(12 - (y - 25) // 3, y), (36 + (y - 25) // 3, y)], GREEN, 2)
	p.ball(38, 12, 3, 3, RED); goz(p, 17, 4, 4, 1); goz(p, 31, 4, 4, 1)
def kilit(p):
	p.d.arc((12, 2, 36, 32), 180, 360, fill=INK, width=8); p.d.arc((14, 4, 34, 30), 180, 360, fill=GREY, width=4); p.box(7, 18, 34, 27, GOLD, 4); p.flat(10, 21, 28, 3, tone(GOLD, .6)); p.flat(9, 39, 30, 4, tone(GOLD, -.3))
	goz(p, 17, 30, 4, 1); goz(p, 31, 30, 4, 0); p.line([(12, 25), (20, 28)], INK, 2); p.line([(36, 25), (28, 28)], INK, 2); p.ball(24, 37, 3, 3, INK); p.flat(23, 37, 3, 6, INK)
def sonlandir(p):
	p.box(15, 30, 19, 17, "#2c3a4c", 1); p.flat(17, 32, 3, 13, "#56708c"); p.box(10, 17, 29, 18, WHITE, 5)
	for i, (x, h) in enumerate(((9, 15), (17, 18), (25, 18), (33, 14))): p.box(x, 20 - h, 8, h + 4, WHITE, 3)
	p.box(3, 21, 12, 8, WHITE, 3); p.box(16, 19, 17, 13, RED, 2); p.line([(20, 22), (28, 28)], WHITE, 2); p.line([(28, 22), (20, 28)], WHITE, 2)
def oncelik(p):
	yumruk(p)
	for y in (3, 11): p.poly([(24, y), (33, y + 9), (28, y + 9), (24, y + 5), (20, y + 9), (15, y + 9)], RED)
	p.ball(41, 40, 6, 6, RED); p.flat(40, 35, 3, 6, WHITE); p.flat(40, 43, 3, 2, WHITE)
def cpu(p):
	p.flat(0, 0, 48, 48, "#0c2418")
	for i in range(0, 48, 8): p.line([(i, 0), (i, 47)], "#1f5238"); p.line([(0, i), (47, i)], "#1f5238")
	for i, h in enumerate((12, 20, 16, 32, 27, 42)): p.flat(1 + i * 8, 48 - h, 6, h, "#2f9a56" if h < 30 else RED)
	p.line([(0, 38), (8, 30), (16, 33), (26, 14), (34, 20), (46, 3)], INK, 5); p.line([(0, 38), (8, 30), (16, 33), (26, 14), (34, 20), (46, 3)], "#b0ff8a", 3); goz(p, 11, 10, 4, 1); goz(p, 22, 9, 4, 1)
def elektrik(p):
	p.box(10, 14, 28, 24, WHITE, 5); p.flat(13, 17, 22, 3, "#ffffff"); p.box(15, 2, 5, 13, GREY, 1); p.box(28, 2, 5, 13, GREY, 1); p.line([(24, 38), (24, 47)], INK, 6); p.line([(24, 38), (24, 47)], "#5a5568", 3); yildirim(p, 24, 26, 1.0)
	for x, y in ((5, 9), (42, 11), (4, 32), (43, 34)): yildirim(p, x, y, .45, CYAN)
def hortum(p):
	p.box(3, 3, 42, 42, "#3a3f58", 4)
	for x, y in ((8, 8), (39, 8), (8, 39), (39, 39)): p.ball(x, y, 2, 2, GREY)
	p.ball(24, 24, 18, 18, DARK)
	for i in range(5):
		a = i * math.tau / 5; q = lambda r, b: (24 + math.cos(a + b) * r, 24 + math.sin(a + b) * r); p.poly([q(4, 0), q(16, .1), q(16, .8), q(9, .8)], CYAN)
	p.ball(24, 24, 6, 6, GREY); goz(p, 22, 24, 2); goz(p, 27, 24, 2)
def kapat(p):
	p.flat(0, 0, 48, 48, "#2f6fc8"); p.poly([(0, 34), (14, 22), (27, 34), (37, 26), (47, 34), (47, 47), (0, 47)], GREEN, None); p.ball(38, 9, 5, 5, GOLD, None)
	p.flat(0, 0, 48, 15, INK); p.flat(0, 33, 48, 15, INK)
	for i in range(8): p.poly([(i * 6, 15), (i * 6 + 6, 15), (i * 6 + 3, 21)], INK, None); p.poly([(i * 6, 33), (i * 6 + 6, 33), (i * 6 + 3, 27)], INK, None)
	goz(p, 16, 8, 4, 1, 0, RED); goz(p, 31, 8, 4, 0, 0, RED)
def yeniden(p):
	for c, w in ((INK, 11), (GREEN, 7)): p.d.arc((6, 6, 42, 42), 300, 215, fill=c, width=w)
	p.poly([(28, 1), (45, 8), (31, 20)], GREEN); goz(p, 20, 23, 4, 1); goz(p, 29, 23, 4, 0); p.box(18, 30, 13, 5, "#5a1430", 2)
def mini(p):
	for x, s in ((8, -1), (39, 1)): p.line([(x, 28), (x + s * 5, 21), (x + s * 5, 14)], INK, 5); p.line([(x, 28), (x + s * 5, 21), (x + s * 5, 14)], GREY, 2)
	p.box(8, 8, 32, 27, CASE, 4); p.box(12, 12, 24, 18, "#2a1838", 2); goz(p, 19, 19, 4, 1); goz(p, 30, 19, 4, 0); p.box(19, 25, 11, 4, RED, 1); p.box(13, 35, 6, 9, "#5a5568", 1); p.box(29, 35, 6, 9, "#5a5568", 1); p.line([(24, 8), (24, 2)], INK, 2); p.ball(24, 2, 2, 2, RED)
CIZ = [yastik, yumruk, yalvar, koruyucu, esneme, kapak, horultu, tarama, kilit, sonlandir, oncelik, cpu, elektrik, hortum, kapat, yeniden, mini]


def esya():
	page = Image.new("RGBA", (96 * len(KINDS), 96))
	for i, boya in enumerate(CIZ):
		p = Pen(48, 48); boya(p); page.paste(p.out(), (i * 96, 0))
	page.save(os.path.join(ART, "acik_esya.png"))


# ---------------------------------------------------------------- Boss

def kablo(p, dots, c="#5a5568", el=None):
	p.line(dots, INK, 7); p.line(dots, c, 4)
	x, y = dots[-1]
	if el: p.ball(x, y, 6, 6, el); p.line([(x - 3, y - 6), (x - 3, y - 10)], INK, 3); p.line([(x + 3, y - 6), (x + 3, y - 10)], INK, 3)


def tup(p, x0, y0, x1, y1, c, ekran, egri=0):
	"""Eski tüplü ekran: kasa, yan gölge, vidalar, cam."""
	p.poly([(x0 + 4, y0 + egri), (x1 - 4, y0 - egri), (x1, y0 + 4 - egri), (x1 + 2, y1 - 2 - egri), (x1 - 5, y1 + 3 - egri), (x0 + 5, y1 + 3 + egri), (x0 - 2, y1 - 2 + egri), (x0, y0 + 4 + egri)], c)
	p.line([(x0 + 5, y0 + 2 + egri), (x1 - 5, y0 + 2 - egri)], tone(c, .55), 2); p.line([(x0 + 4, y1 + 1 + egri), (x1 - 4, y1 + 1 - egri)], tone(c, -.35), 3); p.line([(x1, y0 + 6 - egri), (x1, y1 - 3 - egri)], tone(c, -.22), 2)
	p.box(x0 + 6, y0 + 7, x1 - x0 - 11, y1 - y0 - 17, INK, 6); p.box(x0 + 8, y0 + 9, x1 - x0 - 15, y1 - y0 - 21, ekran, 5)
	for y in range(y0 + 12, y1 - 13, 3): p.line([(x0 + 10, y), (x1 - 9, y)], tone(ekran, -.18))
	p.d.arc((x0 + 11, y0 + 11, x0 + 31, y0 + 27), 180, 260, fill=tone(ekran, .5), width=2)


def uyku(kare):
	p = Pen(100, 100); up = (0, 1, 0, -2, 3)[kare]
	kablo(p, [(18, 66 + up), (8, 74 + up), (9, 84 + up)], el=PURPLE); kablo(p, [(82, 66 + up), (92, (74 if kare != 3 else 54) + up), (91, (84 if kare != 3 else 40) + up)], el=PURPLE)
	p.box(38, 80 + up, 24, 9, tone(CASE, -.25), 2); p.box(28, 87 + up, 44, 7, tone(CASE, -.1), 3)
	tup(p, 14, 26 + up, 86, 80 + up, CASE, "#22305e")
	# Uyku şapkası.
	p.poly([(20, 28 + up), (30, 10 + up), (48, 4 + up), (72, 10 + up), (91, 28 + up), (86, 32 + up), (70, 20 + up), (80, 28 + up)], "#4a78d8"); p.poly([(30, 12 + up), (48, 6 + up), (58, 8 + up), (40, 16 + up), (28, 24 + up)], tone("#4a78d8", .4), None)
	for x, y in ((42, 16), (58, 20), (70, 15)): p.ball(x, y + up, 2, 2, GOLD, None)
	p.box(18, 24 + up, 62, 8, WHITE, 4); p.ball(90, 31 + up, 6, 6, WHITE)
	for x in (36, 64):
		p.ball(x, 48 + up, 9, 8, WHITE)
		if kare == 4: p.line([(x - 5, 43 + up), (x + 5, 53 + up)], INK, 2); p.line([(x + 5, 43 + up), (x - 5, 53 + up)], INK, 2); continue
		acik = {0: 4, 1: 2, 2: 6, 3: 9}[kare]; p.ball(x + 2, 51 + up, 3, 3, INK); p.d.pieslice((x - 10, 39 + up, x + 10, 57 + up), 180, 360, fill="#8a9ae0", outline=INK) if acik < 9 else None
		if acik < 5: p.flat(x - 8, 48 + up, 17, 5 - acik, "#8a9ae0")
		if acik < 9: p.line([(x - 9, 48 + max(0, 5 - acik) + up), (x + 9, 48 + max(0, 5 - acik) + up)], INK, 2)
		p.d.arc((x - 7, 52 + up, x + 7, 61 + up), 20, 160, fill="#4a5a9a", width=2)
	if kare in (2, 3): p.ball(50, 63 + up, 8 if kare == 2 else 12, 4 if kare == 2 else 6, "#2a0c28"); p.ball(50, 66 + up, 5, 2, "#ff6f8f", None)
	else: p.line([(44, 63 + up), (48, 62 + up), (52, 64 + up), (56, 62 + up)], INK, 2)
	p.flat(57, 65 + up, 2, 5 + (kare == 1) * 3, CYAN); p.ball(58, 71 + up + (kare == 1) * 3, 2, 2, CYAN, None)
	p.ball(77, 76 + up, 2, 2, GREEN, None); p.flat(22, 75 + up, 14, 2, tone(CASE, -.35))
	return p.im


def yonetici(kare):
	p = Pen(100, 100); up = (0, 1, 1, -3, 3)[kare]
	kablo(p, [(16, 62 + up), (5, 66 + up), (6, (78 if kare != 3 else 44) + up)], "#2c3a4c", WHITE); kablo(p, [(84, 62 + up), (95, 60 + up), (93, 45 + up)], "#2c3a4c", WHITE)
	# Büyüteç.
	p.line([(93, 42 + up), (90, 30 + up)], INK, 5); p.ball(88, 20 + up, 10, 10, GOLD); p.ball(88, 20 + up, 7, 7, "#bff0ff"); p.line([(84, 18 + up), (88, 14 + up)], WHITE, 2)
	p.poly([(30, 100), (34, 82 + up), (66, 82 + up), (70, 100)], "#2c3a4c"); p.poly([(42, 81 + up), (58, 81 + up), (50, 94 + up)], WHITE); p.poly([(48, 83 + up), (53, 83 + up), (55, 95 + up), (50, 99), (46, 95 + up)], RED)
	tup(p, 12, 16 + up, 80, 80 + up, "#6f7890", "#0c2418", 1)
	for i in range(5): p.line([(24 + i * 11, 27 + up), (24 + i * 11, 65 + up)], "#1f5238")
	pts = [(20, 61), (28, 58), (34, 62), (42, 55), (50, 60), (58, 53), (64, 57), (71, 47 if kare != 3 else 32)]; p.line([(x, y + up) for x, y in pts], "#3fbf62", 2)
	for x, s in ((33, 1), (59, -1)):
		p.ball(x, 42 + up, 10, 9, "#d8ffd0")
		if kare == 4: p.line([(x - 5, 37 + up), (x + 5, 47 + up)], INK, 2); p.line([(x + 5, 37 + up), (x - 5, 47 + up)], INK, 2)
		else: p.ball(x + s * (2 if kare % 2 == 0 else -2), 44 + up, 4, 4, INK); p.flat(x + s * 2 - 1, 42 + up, 2, 2, RED)
		p.poly([(x - s * 11, 27 + up), (x + s * 9, 34 + up), (x + s * 9, 39 + up), (x - s * 11, 32 + up)], "#2c3a4c")
	h = {2: 10, 3: 14}.get(kare, 5); p.box(33, 54 + up, 28, h, "#4a1020", 2)
	for i in range(5): p.flat(35 + i * 5, 55 + up, 4, 3, WHITE)
	# Kulaklık: her şeyi dinliyor.
	p.box(6, 38 + up, 9, 18, "#2c3a4c", 3); p.line([(10, 56 + up), (16, 68 + up), (27, 69 + up)], INK, 3); p.ball(28, 69 + up, 3, 3, RED)
	p.ball(70, 76 + up, 2, 2, RED, None); p.flat(18, 75 + up, 18, 2, "#454c60")
	return p.im


def kapaniyor(kare):
	p = Pen(100, 100); rng = random.Random(40 + kare); up = (0, 2, -1, -3, 4)[kare]; j = lambda v=2: rng.randrange(-v, v + 1)
	kablo(p, [(18, 60 + up), (4 + j(), 52 + up), (10 + j(), 38 + up)], "#8a3a48", "#ffd0c0"); kablo(p, [(82, 62 + up), (96 + j(), 54 + up), (90 + j(), (40 if kare != 3 else 22) + up)], "#8a3a48", "#ffd0c0")
	for i, x in enumerate((36, 50, 64)): p.line([(x, 78 + up), (x + j(4), 88 + up), (x + (i - 1) * 7 + j(3), 98)], INK, 5); p.line([(x, 78 + up), (x + j(4), 88 + up), (x + (i - 1) * 7, 98)], (RED, BLUE, GOLD)[i], 2)
	tup(p, 14, 18 + up, 86, 80 + up, "#a89a86", "#3a1230", 3 + j(1))
	# Kasası kırık: köşe kopmuş, çatlaklar.
	p.poly([(74, 12 + up), (92, 14 + up), (92, 32 + up), (84, 28 + up), (86, 22 + up), (77, 21 + up)], (0, 0, 0, 0), None); p.line([(72, 16 + up), (77, 22 + up), (84, 24 + up), (83, 31 + up), (89, 33 + up)], INK, 2)
	p.poly([(82, 11 + up + j(1)), (93, 8 + up), (95, 18 + up), (87, 20 + up)], "#a89a86"); yildirim(p, 80, 17 + up, .5, CYAN)
	p.line([(24, 30 + up), (32, 40 + up), (28, 47 + up), (37, 56 + up), (31, 66 + up)], "#ff9ab8", 1); p.line([(32, 40 + up), (42, 37 + up), (47, 30 + up)], "#ff9ab8", 1); p.line([(76, 66 + up), (68, 58 + up), (71, 50 + up)], "#ff9ab8", 1)
	for x, r in ((35, 12), (65, 11)):
		p.ball(x, 45 + up, r, r, WHITE)
		if kare == 4: p.line([(x - 6, 39 + up), (x + 6, 51 + up)], INK, 2); p.line([(x + 6, 39 + up), (x - 6, 51 + up)], INK, 2)
		else: p.ball(x + j(1), 47 + up, 5, 6, INK); p.flat(x - 3, 43 + up, 3, 3, WHITE); p.flat(x + 2, 49 + up, 2, 2, WHITE)
		s = 1 if x < 50 else -1; p.line([(x - s * 12, 34 + up), (x + s * 8, 27 + up)], INK, 5); p.line([(x - s * 12, 34 + up), (x + s * 8, 27 + up)], "#a89a86", 2)
		p.flat(x - 2, 55 + up, 4, 8 + rng.randrange(6), BLUE); p.ball(x, 65 + up + j(1), 3, 3, BLUE, None)
	if kare in (2, 3): p.ball(50, 65 + up, 11, 7 if kare == 2 else 9, "#1a0a20"); p.poly([(41, 61 + up), (46, 61 + up), (43, 66 + up)], WHITE, None); p.poly([(54, 61 + up), (59, 61 + up), (57, 66 + up)], WHITE, None)
	else: p.d.arc((39, 60 + up, 61, 75 + up), 200, 340, fill=INK, width=4); p.d.arc((40, 61 + up, 60, 75 + up), 205, 335, fill=PINK, width=1)
	for k, c in ((3, CYAN), (-3, "#ff4f8f")): p.line([(15 + k, 24 + up), (15 + k, 74 + up)], c); p.line([(85 + k, 34 + up), (85 + k, 72 + up)], c)
	return p.im


def dugme(basik):
	p = Pen(100, 100); y = 8 if basik else 0
	p.ball(50, 60, 47, 37, INK); p.ball(50, 58, 45, 34, "#5a5568"); p.ball(50, 55, 42, 31, "#8a86a0"); p.ball(50, 55, 36, 26, INK)
	if not basik: p.ball(50, 54, 34, 24, "#8a1f3c"); p.flat(16, 44, 69, 10, "#8a1f3c")
	p.ball(50, 44 + y, 34, 24, RED if not basik else GREEN); p.d.arc((21, 23 + y, 79, 62 + y), 190, 290, fill=tone(RED if not basik else GREEN, .5), width=3)
	p.d.arc((36, 32 + y, 64, 58 + y), 300, 240, fill=INK, width=7); p.d.arc((38, 34 + y, 62, 56 + y), 302, 238, fill=WHITE, width=4); p.line([(50, 28 + y), (50, 44 + y)], INK, 8); p.line([(50, 30 + y), (50, 43 + y)], WHITE, 4)
	return p.im


def kapandi():
	p = Pen(100, 100)
	p.box(38, 80, 24, 9, tone(CASE, -.25), 2); p.box(28, 87, 44, 7, tone(CASE, -.1), 3); tup(p, 14, 26, 86, 80, CASE, "#1a1626")
	p.poly([(20, 28), (30, 10), (48, 4), (72, 10), (91, 28), (86, 32), (70, 20), (80, 28)], "#4a78d8"); p.poly([(30, 12), (48, 6), (58, 8), (40, 16), (28, 24)], tone("#4a78d8", .4), None)
	for x, y in ((42, 16), (58, 20), (70, 15)): p.ball(x, y, 2, 2, GOLD, None)
	p.box(18, 24, 62, 8, WHITE, 4); p.ball(90, 31, 6, 6, WHITE)
	for x in (36, 64): p.d.arc((x - 9, 40, x + 9, 54), 15, 165, fill="#8a9ae0", width=3)
	p.d.arc((42, 56, 58, 66), 20, 160, fill="#8a9ae0", width=2); p.ball(77, 76, 2, 2, "#5a5568", None)
	return p.im


def boss():
	page = Image.new("RGBA", (200 * 18, 200))
	kareler = [f(k) for f in (uyku, yonetici, kapaniyor) for k in range(5)] + [dugme(False), dugme(True), kapandi()]
	for i, im in enumerate(kareler): page.paste(im.resize((200, 200), 0), (i * 200, 0))
	page.save(os.path.join(ART, "acik_boss.png"))


if __name__ == "__main__":
	args = sys.argv[1:]; names = [a for a in args if not a.endswith(".png")] or ["esya", "boss"]
	if "esya" in names: esya()
	if "boss" in names: boss()
	for path in args:
		if path.endswith(".png"):
			a, b = (Image.open(os.path.join(ART, "acik_%s.png" % n)) for n in ("esya", "boss"))
			out = Image.new("RGBA", (1200, 200 + 600), "#6a5a80")
			for i in range(len(KINDS)): out.alpha_composite(a.crop((i * 96, 0, i * 96 + 96, 96)), (i % 12 * 100, i // 12 * 100))
			for i in range(18): out.alpha_composite(b.crop((i * 200, 0, i * 200 + 200, 200)), (i % 6 * 200, 200 + i // 6 * 200))
			out.save(path)
