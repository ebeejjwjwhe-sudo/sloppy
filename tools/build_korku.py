"""15. kat SEN BAK BEN KORKAYIM resimleri • python -X utf8 tools/build_korku.py [bina|yaratik|simge|sey|önizleme.png]

sb_bina: 4 bina x (karanlık, aydınlık), 640x338; ışık değen yer aydınlık kareden çizilir.   sb_yaratik: 19 yaratık x (sakin, korkmuş, yalnız gözler), 96x96.
sb_simge: 27 simge 64x64 (4 huy, 6 karışım, 4 çift, 4 evrim, 6 kamera, 3 son).   sb_sey: işlerin görüntüsü, 16 kare 96x96.
Sıralar scripts/w3/kat/w3_kat_korku.gd ve w3_korku_huy.gd ile aynıdır. Oda ölçüleri: 3x2 oda, 204x160, sol üst köşe (14, 30).
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, rgb, tone
from build_gulle import face, lit, orb

TINT = ("#b79bff", "#ff8fc0", "#ff7a4a", "#6fd8a0")
STEEL = "#8f9cb8"
RW, RH, X0, Y0 = 204, 160, 14, 8  # resimde y 22 eksiktir
# duvar, zemin, zeminin ikinci rengi, süs
THEMES = (("#8fa8d0", "#c8a878", "#b89868", "#5f78b0"), ("#c86a78", "#8a4a68", "#a05878", "#f0c878"), ("#e8e0c0", "#a8c8d0", "#98b8c4", "#f08a4a"), ("#6a9aa0", "#7a8a94", "#6c7c88", "#ffd23a"))


def esya(p, t, n, x, y):
	"""Arka duvara dayalı eşya: odadan odaya değişir. (x, y) duvar dibinin solu."""
	d = p.d
	if t == 0:  # ofis
		if n % 3 == 0: p.box(x, y - 16, 34, 17, "#a8744a", 2); lit(p, x + 9, y - 30, 17, 14, "#d8dce8", 2); p.flat(x + 11, y - 28, 13, 9, "#5fc8e8")
		elif n % 3 == 1: [p.box(x + i * 13, y - 30, 13, 31, ("#7a90a8", "#8fa4bc")[i], 1) for i in range(2)]; [p.flat(x + 3 + i * 13, y - 26 + j * 9, 7, 2, INK) for i in range(2) for j in range(3)]
		else: p.box(x + 4, y - 12, 14, 13, "#c86a4a", 2); [p.line([(x + 11, y - 12), (x + 11 + s * 9, y - 26 - abs(s) * -4)], "#4fa85a", 4) for s in (-1, 0, 1)]
	elif t == 1:  # otel
		if n % 3 == 0: p.box(x, y - 13, 40, 14, "#fff0e0", 3); p.box(x, y - 22, 6, 23, "#8a5a3a", 1); p.box(x + 6, y - 17, 12, 7, WHITE, 2); p.box(x + 18, y - 13, 22, 12, "#4f8fc8", 2)
		elif n % 3 == 1: p.box(x + 4, y - 32, 24, 33, "#7a4a30", 2); p.line([(x + 16, y - 30), (x + 16, y - 1)], INK); p.ball(x + 13, y - 15, 1, 1, GOLD); p.ball(x + 19, y - 15, 1, 1, GOLD)
		else: p.line([(x + 12, y), (x + 12, y - 22)], INK, 3); p.poly([(x + 2, y - 20), (x + 22, y - 20), (x + 17, y - 34), (x + 7, y - 34)], GOLD); p.box(x + 6, y - 3, 13, 4, "#7a4a30")
	elif t == 2:  # market
		if n % 3 == 0:
			p.box(x, y - 32, 42, 33, "#c8ccd8", 1)
			for j in range(3):
				for i in range(5): p.box(x + 3 + i * 8, y - 29 + j * 10, 6, 7, ("#ff6a6a", "#ffd23a", "#5fd0a0", "#6fa8ff", "#ff9fd0")[(i + j * 2 + n) % 5], 1)
		elif n % 3 == 1: lit(p, x + 2, y - 34, 24, 35, "#e85a5a", 2); p.flat(x + 6, y - 30, 16, 20, "#a8ecff"); [p.flat(x + 8 + i * 5, y - 27, 3, 7, c) for i, c in enumerate((RED, GOLD, "#5fd0a0"))]
		else: p.box(x, y - 14, 30, 11, "#d8dce8", 1); [p.line([(x + i * 6, y - 13), (x + i * 6, y - 4)], STEEL) for i in range(1, 5)]; [p.ball(x + i, y - 1, 2, 2, INK) for i in (5, 25)]
	else:  # denizaltı
		if n % 3 == 0: p.ball(x + 14, y - 20, 13, 13, STEEL); p.ball(x + 14, y - 20, 9, 9, "#2f6ab0"); p.poly([(x + 9, y - 21), (x + 16, y - 24), (x + 19, y - 19), (x + 14, y - 17)], "#ffb84a"); p.flat(x + 9, y - 25, 4, 2, WHITE)
		elif n % 3 == 1: [p.box(x + i * 11, y - 36, 7, 37, "#a8b4c0", 1) for i in range(3)]; p.ball(x + 14, y - 20, 7, 7, RED); p.ball(x + 14, y - 20, 3, 3, INK)
		else: p.box(x, y - 26, 32, 27, "#4a5a68", 2); [p.ball(x + 6 + i * 7, y - 20, 2, 2, c) for i, c in enumerate((RED, GOLD, "#5fe08a", "#6fd0ff"))]; p.flat(x + 4, y - 14, 24, 8, "#1f3a30"); p.line([(x + 5, y - 9), (x + 12, y - 12), (x + 18, y - 8), (x + 26, y - 12)], "#5fe08a")


def aydin(t):
	"""Yarı boyda: bütün oda 102x80."""
	wall, floor, floor2, trim = THEMES[t]; p = Pen(320, 169); d = p.d; r = random.Random(t + 31); w, h = RW // 2, RH // 2
	p.flat(0, 0, 320, 169, "#141020")
	for i in range(26): p.flat(r.randrange(320), r.randrange(169), 1, 1, "#4a4470")
	for row in range(2):
		for col in range(3):
			x, y = X0 // 2 + col * w, Y0 // 2 + row * h; n = col + row * 3 + t
			p.flat(x, y, w, h, INK); p.flat(x + 2, y + 2, w - 4, 24, wall); p.flat(x + 2, y + 26, w - 4, h - 28, floor)
			for i in range(0, w - 4, 8): p.flat(x + 2 + i, y + 2, 3, 24, tone(wall, .08))
			if t in (0, 2): [p.flat(x + 2 + i * 10, y + 26 + j * 10, 10, 10, floor2) for i in range(10) for j in range(5) if (i + j) % 2 == 0]
			elif t == 1: [p.ball(x + 10 + i * 16, y + 34 + j * 13, 4, 4, floor2, None) for i in range(6) for j in range(4)]
			else: [p.flat(x + 2, y + 26 + j * 9, w - 4, 1, floor2) for j in range(6)]; [p.flat(x + 6 + i * 18, y + 30 + j * 18, 2, 2, tone(floor, .3)) for i in range(6) for j in range(3)]
			p.flat(x + 2, y + 24, w - 4, 3, trim); p.flat(x + 2, y + 27, w - 4, 2, tone(floor, -.25))
			esya(p, t, n, x + 6, y + 26); esya(p, t, n + 1, x + w - 42, y + 26)
	# Kapılar: odalar arası açık, dışarıya yeşil çıkış.
	for row in range(2):
		for col in range(4):
			x, y = X0 // 2 + col * w, Y0 // 2 + row * h + 52; out = col in (0, 3); p.flat(x - 3, y - 13, 6, 26, floor if not out else "#5fe08a"); p.flat(x - 4, y - 15, 8, 3, trim); p.flat(x - 4, y + 12, 8, 3, trim)
			if out: s = -1 if col == 0 else 1; [p.flat(x + s * (4 + i * 3) - 1, y - 8 + i * 2, 2, 16 - i * 4, "#2f8a5a") for i in range(2)]
	for col in range(3):
		x = X0 // 2 + col * w + w // 2
		for row in range(3):
			y = Y0 // 2 + row * h; out = row in (0, 2)
			if row < 2: p.flat(x - 13, y + (0 if row else -2), 26, 28 if row else 30, trim); p.flat(x - 10, y + (-1 if row else -2), 20, 30, "#5fe08a" if out else tone(floor, -.12))
			else: p.flat(x - 13, y - 4, 26, 8, trim); p.flat(x - 10, y - 4, 20, 8, "#5fe08a")
			if row == 0: [p.line([(x - 5, y + 18 - i * 6), (x, y + 13 - i * 6), (x + 5, y + 18 - i * 6)], "#2f8a5a", 2) for i in range(2)]
			if row == 1: p.flat(x - 10, y - 3, 20, 4, floor)
	return p.im.resize((640, 338), 0).convert("RGBA")


def bina(n):
	im = aydin(n // 2)
	if n % 2: return im
	# Karanlık: aynı resim, mavi gece; çıkışlar biraz parlar.
	dark = Image.blend(im.convert("L").convert("RGB"), im.convert("RGB"), .45); px = dark.load(); src = im.convert("RGB").load()
	for y in range(338):
		for x in range(640):
			r, g, b = px[x, y]; px[x, y] = (int(r * .20 + 10), int(g * .22 + 12), int(b * .36 + 30))
			if src[x, y] == rgb("#5fe08a")[:3]: px[x, y] = (38, 104, 78)
	return dark.convert("RGBA")


def zig(x0, x1, y, k, n): return [(x0 + (x1 - x0) * i / n, y + (k if i % 2 else 0)) for i in range(n + 1)]


def govde(p, n, m):
	"""Yaratığın gövdesi; gözlerin yeri döner: (x, y, ara, boy)."""
	d = p.d
	def feet(c, y=44, a=16, b=32): [p.ball(x, y, 5, 3, c) for x in (a, b)]
	if n == 0:  # yatak altı: tüylü top, terlikli
		c = "#9a7af0"; [p.poly([(24 + math.cos(t) * 21, 25 + math.sin(t) * 18), (24 + math.cos(t + .2) * 15, 25 + math.sin(t + .2) * 14), (24 + math.cos(t - .2) * 15, 25 + math.sin(t - .2) * 14)], c) for t in [i * .449 for i in range(14)]]; p.ball(24, 25, 17, 15, c, None); feet("#ff9fc0"); [p.ball(x, 41, 2, 2, WHITE) for x in (16, 32)]; return 24, 22, 7, 5
	if n == 1:  # dişsiz vampir
		p.poly([(8, 46), (3, 16), (14, 24), (34, 24), (45, 16), (40, 46)], "#3a2a5a"); p.poly([(12, 44), (16, 26), (32, 26), (36, 44)], RED, None); orb(p, 24, 18, 13, 13, "#d8d0f0"); p.poly([(11, 14), (15, 3), (24, 11), (33, 3), (37, 14), (30, 9), (18, 9)], INK); p.box(20, 29, 8, 4, WHITE, 1); return 24, 17, 5, 4
	if n == 2:  # titrek örümcek
		[p.line([(24, 26), (24 + s * (13 + i * 2), 12 + i * 8), (24 + s * (20 + i), 22 + i * 8)], INK, 3) for s in (-1, 1) for i in range(3)]; orb(p, 24, 25, 14, 13, "#5f5a9a"); p.poly([(16, 14), (24, 3), (32, 14)], "#ff8fc0"); p.ball(24, 4, 3, 3, WHITE); [p.ball(x, 18, 2, 2, WHITE) for x in (18, 30)]; return 24, 25, 6, 4
	if n == 3:  # süslü mumya
		lit(p, 11, 9, 26, 36, "#f0e4c8", 8); [p.line([(11, 14 + i * 6), (37, 11 + i * 6)], "#b8a888") for i in range(6)]; p.poly([(24, 9), (13, 2), (14, 14)], "#ff5f9a"); p.poly([(24, 9), (35, 2), (34, 14)], "#ff5f9a"); p.ball(24, 9, 3, 3, GOLD); p.line([(37, 30), (45, 35), (42, 41)], "#f0e4c8", 3); return 24, 21, 6, 4
	if n == 4:  # tek göz, rujlu
		orb(p, 24, 24, 18, 19, "#6fc8f0"); [p.poly([(x, 9), (x + s * 3, -1), (x + s * 7, 9)], "#fff0c8") for x, s in ((14, -1), (34, 1))]; feet("#4fa0d0"); p.ball(24, 37, 6, 3, "#ff3f7a"); [p.line([(24 + i * 5, 10), (24 + i * 7, 5)], INK, 2) for i in (-1, 0, 1)]; return 24, 21, 0, 9
	if n == 5:  # prens kurbağa
		orb(p, 24, 30, 19, 14, "#7ad84a"); [p.ball(x, 16, 8, 8, "#7ad84a") for x in (14, 34)]; p.poly([(16, 9), (17, -1), (21, 5), (24, -2), (27, 5), (31, -1), (32, 9)], GOLD); d.arc((13, 24, 35, 40), 10, 170, fill=INK, width=2); p.poly([(24, 38), (17, 34), (17, 43)], RED); p.poly([(24, 38), (31, 34), (31, 43)], RED); return 24, 16, 10, 5
	if n == 6:  # boksör kabak
		orb(p, 24, 25, 17, 16, "#ff8a2c"); [d.arc((24 - w, 10, 24 + w, 40), 100, 260, fill="#d86a1a") or d.arc((24 - w, 10, 24 + w, 40), 280, 80, fill="#d86a1a") for w in (7,)]; p.box(21, 3, 6, 8, "#4fa85a", 1); [orb(p, x, 34, 8, 8, RED) for x in (6, 42)]; [p.flat(x - 4, 41, 8, 3, WHITE) for x in (6, 42)]; p.flat(9, 13, 30, 4, WHITE); feet("#3a3450", 45); return 24, 22, 7, 5
	if n == 7:  # kaslı kukla
		[p.line([(x, 0), (x, 14)], "#d8dce8") for x in (10, 38)]; [orb(p, x, 27, 8, 7, "#e8b88a") for x in (8, 40)]; p.poly([(9, 22), (39, 22), (31, 42), (17, 42)], "#e8b88a"); p.poly([(14, 32), (34, 32), (31, 45), (17, 45)], "#4f8ff0"); orb(p, 24, 14, 11, 11, "#f0c89a"); p.flat(13, 6, 22, 4, RED); [p.line([(x, 19), (x, 25)], INK) for x in (20, 28)]; return 24, 14, 5, 4
	if n == 8:  # huysuz gargoyl
		[p.poly([(24, 24), (24 + s * 22, 8), (24 + s * 20, 26), (24 + s * 13, 30)], "#6a7488") for s in (-1, 1)]; lit(p, 11, 12, 26, 31, "#9aa4b8", 6); [p.poly([(x, 13), (x + s * 5, 2), (x + s * 7, 14)], "#d8dce8") for x, s in ((16, -1), (32, 1))]; [p.poly([(x, 33), (x + 4, 33), (x + 2, 38)], WHITE) for x in (17, 27)]; [p.line([(24 + s * 3, 18), (24 + s * 11, 14)], INK, 3) for s in (-1, 1)]; return 24, 22, 6, 4
	if n == 9:  # dolap
		lit(p, 6, 2, 36, 40, "#a8683a", 2); p.box(9, 6, 14, 33, "#c8844a", 1); p.box(25, 6, 14, 33, "#c8844a", 1); [p.ball(x, 28, 2, 2, GOLD) for x in (21, 27)]; [p.box(x, 41, 5, 6, "#7a4a2a") for x in (9, 34)]; p.poly([(23, 32), (18, 40), (24, 47), (28, 38)], "#ff7a9a"); return 24, 17, 8, 5
	if n == 10:  # halı
		p.poly([(4, 30), (10, 14), (24, 9), (38, 14), (44, 30), (40, 42), (24, 38), (8, 42)], "#c84a6a"); p.poly([(11, 29), (15, 18), (24, 14), (33, 18), (37, 29), (33, 36), (24, 33), (15, 36)], GOLD); p.poly([(15, 29), (18, 21), (24, 18), (30, 21), (33, 29), (24, 30)], "#4f8f9a"); [p.line([(x, y), (x + s * 3, y + 5)], WHITE, 2) for x, y, s in ((7, 41, -1), (12, 40, -1), (36, 40, 1), (41, 41, 1))]; return 24, 24, 6, 5
	if n == 11:  # saksı
		[p.ball(x, y, 10, 8, c) for x, y, c in ((13, 13, "#4fa85a"), (35, 13, "#4fa85a"), (24, 8, "#6fd06a"), (24, 18, "#6fd06a"))]; p.ball(35, 6, 4, 4, "#ff8fc0"); p.ball(35, 6, 1, 1, GOLD); p.poly([(10, 27), (38, 27), (34, 46), (14, 46)], "#d87a4a"); p.box(8, 24, 32, 6, "#f0986a", 1); return 24, 36, 5, 4
	if n == 12:  # iki yüzlü
		p.ball(24, 25, 19, 18, INK, None); d.pieslice((6, 8, 42, 42), 90, 270, fill="#ffe27a"); d.pieslice((6, 8, 42, 42), 270, 90, fill="#5f6af0"); p.line([(24, 8), (24, 42)], INK, 2); d.arc((9, 26, 22, 38), 10, 170, fill=INK, width=2); d.arc((27, 32, 40, 44), 190, 350, fill=INK, width=2); feet("#3a3450", 45); return 24, 22, 9, 5
	if n == 13:  # çarşaf
		p.poly([(7, 45), (8, 18), (15, 6), (24, 3), (33, 6), (40, 18), (41, 45), (35, 40), (30, 46), (24, 40), (18, 46), (13, 40)], "#e8f0ff"); [p.ball(x, y, 3, 3, c, None) for x, y, c in ((13, 30, "#a8c8f0"), (35, 26, "#ffb8d0"), (24, 36, "#c8f0b8"))]; return 24, 19, 6, 5
	if n == 14:  # yapışık surat: cama dayanmış burun
		orb(p, 24, 24, 23, 23, "#ffb088"); p.ball(24, 28, 11, 9, "#ff8a7a"); [p.ball(x, 29, 3, 4, "#7a2a2a", None) for x in (20, 28)]; d.arc((10, 30, 38, 46), 20, 160, fill=INK, width=3); [p.ball(x, 32, 5, 4, "#ff9a8a", None) for x in (7, 41)]; return 24, 14, 10, 6
	if n == 15:  # taklitçi
		lit(p, 8, 8, 32, 34, "#a8f0e8", 9); p.poly(zig(8, 40, 38, 6, 8) + [(40, 30), (8, 30)], "#a8f0e8"); p.line([(12, 12), (12, 30)], WHITE, 3); p.line([(17, 12), (17, 18)], WHITE, 2); [p.text((x, y), "?", INK) if hasattr(p, "text") else p.flat(x, y, 3, 3, "#4fa8a0") for x, y in ((30, 12), (33, 34))]; return 24, 23, 7, 5
	if n == 16:  # kapıya sığmayan
		orb(p, 24, 24, 24, 21, "#5fa86a"); [p.poly([(x, 6), (x + s * 5, -3), (x + s * 9, 9)], WHITE) for x, s in ((13, -1), (35, 1))]; p.box(12, 32, 24, 9, "#3a1a2a", 3); [p.poly([(13 + i * 6, 32), (18 + i * 6, 32), (15 + i * 6, 37)], WHITE, None) for i in range(4)]; feet("#4a8a56", 45, 11, 37); return 24, 20, 9, 6
	if n == 17:  # uyurgezer
		lit(p, 13, 17, 22, 28, "#8fb8f0", 5); [p.box(x, 22, 13, 6, "#8fb8f0", 2) for x in (33,)]; p.ball(46, 25, 3, 3, "#ffd8b8"); orb(p, 24, 16, 12, 11, "#ffd8b8"); p.poly([(12, 11), (24, 3), (36, 10), (44, 18), (34, 13)], "#ff7a9a"); p.ball(45, 19, 3, 3, WHITE); feet("#ff9fc0", 45, 18, 30); return 24, 17, 5, 0
	# 18 altın gece bekçisi
	lit(p, 11, 22, 26, 23, GOLD, 5); orb(p, 24, 17, 12, 11, "#ffe9a0"); p.poly([(10, 11), (13, 2), (35, 2), (38, 11)], "#3a4a8a"); p.flat(8, 10, 32, 3, INK); p.ball(24, 6, 3, 3, GOLD); p.box(36, 28, 10, 6, "#3a3450", 1); p.poly([(46, 27), (50, 23), (50, 39), (46, 35)], "#fff6b0"); p.box(16, 30, 7, 6, WHITE, 1); return 24, 18, 5, 4


def yaratik(n):
	who, mood = divmod(n, 3); p = Pen(); m = mood
	if mood == 2:
		x, y, gap, r = govde(Pen(), who, 0)
		for s in ((-1, 1) if gap else (0,)):
			if r: p.ball(x + s * gap, y, r, r, "#fff2a0", None); p.ball(x + s * gap, y, max(1, r - 3), max(2, r - 1), INK, None)
			else: p.flat(x + s * gap - 3, y, 6, 2, "#fff2a0")
		return p.out()
	x, y, gap, r = govde(p, who, m)
	for s in ((-1, 1) if gap else (0,)):
		if r == 0 and mood == 0: p.d.arc((x + s * gap - 4, y - 4, x + s * gap + 4, y + 4), 10, 170, fill=INK, width=2)
		elif mood == 1: q = max(5, r + 2); p.ball(x + s * gap, y, q, q, WHITE); p.ball(x + s * gap, y, 1, 1, INK)
		else: p.eye(x + s * gap, y, r)
	if mood == 1: p.ball(x, min(43, y + r + 11), 5, 6, "#4a1030"); [p.poly([(4 + i * 38, 4 + i), (2 + i * 40, 11), (8 + i * 34, 9)], "#8fe0ff") for i in range(2)]
	return p.out()


PAIRS = ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3))
FACE = (0, 3, 6, 9)


def put(p, im, x, y): p.im.paste(im, (int(x), int(y)), im); p.d = ImageDraw.Draw(p.im)


def mini(who, mood=0, size=24): return yaratik(who * 3 + mood).resize((size, size), Image.BOX)


def kamera(k, big=False):
	"""Birleşik kamera: iki mercekli güvenlik kamerası, kanatlı."""
	a, b = PAIRS[k]; p = Pen(); [p.poly([(24, 10), (24 + s * 14, 1), (24 + s * 22, 8), (24 + s * 12, 14)], "#e8f0ff") for s in (-1, 1)]; lit(p, 4, 12, 40, 24, "#4a5478", 4); [p.ball(x, 24, 9, 9, INK) or p.ball(x, 24, 8, 8, TINT[c]) or p.ball(x, 24, 4, 5, INK, None) or p.ball(x - 3, 20, 2, 2, WHITE, None) for x, c in ((14, a), (34, b))]; p.ball(24, 15, 2, 2, RED); [p.line([(x, 36), (x + s * 3, 43)], INK, 3) or p.ball(x + s * 4, 44, 4, 2, RED) for x, s in ((16, -1), (32, 1))]; return p.out()


def star(p, x, y, r, c=GOLD): p.poly([(x, y - r), (x + r * .3, y - r * .3), (x + r, y), (x + r * .3, y + r * .3), (x, y + r), (x - r * .3, y + r * .3), (x - r, y), (x - r * .3, y - r * .3)], c, None)


def simge(n):
	p = Pen(32, 32); d = p.d
	if n < 4: p.box(1, 3, 30, 25, tone(TINT[n], -.45), 4); d.rectangle((3, 5, 28, 25), fill=tone(TINT[n], -.2)); put(p, mini(FACE[n], 0, 24), 4, 3)
	elif n < 14:
		a, b = PAIRS[n - 4] if n < 10 else (n - 10, n - 10); p.poly([(0, 0), (31, 0), (0, 31)], tone(TINT[a], -.35), None); p.poly([(31, 0), (31, 31), (0, 31)], tone(TINT[b], -.35 if a != b else -.15), None); d.rectangle((0, 0, 31, 31), outline=INK); put(p, mini(FACE[a], 0, 20), 0, 0); put(p, mini(FACE[b], 0 if a != b else 1, 20), 12, 12)
	elif n < 18: [star(p, x, y, 5) for x, y in ((5, 6), (27, 6), (4, 26), (28, 26))]; put(p, mini(FACE[n - 14] + 1, 1, 26), 3, 3)
	elif n < 24: put(p, kamera(n - 18).resize((32, 32), Image.BOX), 0, 0)
	else: p.ball(16, 16, 15, 15, ("#6a4aa0", "#3a6a8a", "#c8803a")[n - 24]); put(p, sey(11 + n - 24).resize((28, 28), Image.BOX), 2, 2)
	return p.im.resize((64, 64), 0)


def sey(n):
	p = Pen(); d = p.d
	if n == 0:  # el: eldivenli, kareyi tutan
		[p.box(12 + i * 7, 4 + (i in (0, 3)) * 4, 8, 22, "#f0f4ff", 4) for i in range(4)]; p.box(2, 20, 13, 9, "#f0f4ff", 4); p.box(12, 19, 29, 20, "#f0f4ff", 6); p.flat(14, 21, 25, 4, "#f0f4ff"); p.box(12, 37, 30, 8, "#3a4a8a", 2); p.flat(14, 39, 26, 2, GOLD)
	elif n == 1:  # ekran çerçevesi (içi boş)
		p.box(1, 4, 46, 37, "#3a3450", 5); p.flat(4, 6, 40, 2, "#6a6490"); d.rectangle((5, 8, 42, 36), fill=(0, 0, 0, 0)); d.rectangle((4, 7, 43, 37), outline=INK); p.ball(41, 39, 1, 1, RED); p.poly([(17, 41), (31, 41), (35, 47), (13, 47)], "#3a3450"); p.line([(20, 4), (12, -2)], STEEL, 2); p.line([(28, 4), (37, -2)], STEEL, 2)
	elif n == 2: lit(p, 5, 15, 38, 29, "#c89860", 2); p.poly([(5, 15), (12, 6), (24, 13)], "#e0b478"); p.poly([(43, 15), (36, 6), (24, 13)], "#e0b478"); p.box(19, 15, 9, 13, "#f0d8a0"); p.eye(16, 31, 4); p.eye(31, 31, 4)
	elif n == 3: [p.ball(x, 17, 12, 12, "#ff6fa8", None) for x in (15, 33)]; p.poly([(3, 21), (45, 21), (24, 45)], "#ff6fa8", None); p.flat(9, 11, 7, 4, WHITE)
	elif n == 4: orb(p, 27, 22, 17, 16, RED); orb(p, 13, 27, 8, 7, RED); p.box(17, 35, 22, 10, WHITE, 2); d.arc((18, 10, 34, 24), 190, 280, fill=WHITE, width=3)
	elif n == 5:  # kavga bulutu
		[p.ball(24 + math.cos(t) * 14, 24 + math.sin(t) * 12, 9, 9, "#e8e4f0") for t in [i * .785 for i in range(8)]]; p.ball(24, 24, 16, 14, "#e8e4f0", None); [star(p, x, y, 6, c) for x, y, c in ((7, 8, GOLD), (41, 11, RED), (38, 41, GOLD))]; p.line([(16, 20), (22, 26)], INK, 3); p.line([(22, 20), (16, 26)], INK, 3); p.box(27, 21, 9, 7, RED, 3); p.ball(12, 36, 3, 3, "#ffd8b8")
	elif n == 6:  # siren
		p.box(9, 34, 30, 10, "#3a3450", 2); p.ball(24, 27, 13, 14, RED); p.flat(9, 34, 30, 3, "#5a5478"); p.ball(20, 21, 3, 4, WHITE, None); p.eye(19, 29, 3); p.eye(29, 29, 3)
	elif n == 7: [p.line([(24, 24), (24 + math.cos(t) * 22, 24 + math.sin(t) * 22)], "#fff6c0", 4) for t in [i * .628 for i in range(10)]]; p.ball(24, 24, 12, 12, WHITE, None)
	elif n == 8: p.box(3, 9, 42, 24, "#2f9a5a", 2); p.poly([(9, 21), (20, 13), (20, 18), (30, 18), (30, 24), (20, 24), (20, 29)], WHITE, None); p.ball(37, 15, 3, 3, WHITE, None); p.line([(37, 18), (36, 24), (40, 29)], WHITE, 3)
	elif n == 9: p.poly([(24, 2), (45, 42), (3, 42)], GOLD); p.box(21, 15, 6, 14, INK); p.ball(24, 35, 3, 3, INK)
	elif n == 10:  # dev göz: binanın gözü
		p.ball(24, 24, 23, 20, "#f4ecff"); [p.line([(24 + math.cos(t) * 21, 24 + math.sin(t) * 18), (24 + math.cos(t + .15) * 15, 24 + math.sin(t + .15) * 13)], "#ff8fb0", 2) for t in [i * .9 for i in range(7)]]
	elif n == 11:  # kendinden kaçan bina
		[p.line([(x, 36), (x + s * 6, 43)], INK, 5) or p.box(x + s * 6 - 4, 42, 10, 5, RED, 2) for x, s in ((15, -1), (32, 1))]; lit(p, 7, 5, 34, 33, "#7a6ab8", 1); p.poly([(3, 7), (24, -3), (45, 7)], RED); p.box(20, 27, 9, 11, "#4a1030", 3); [p.ball(x, 17, 6, 6, WHITE) or p.ball(x, 17, 1, 1, INK) for x in (16, 32)]; [p.flat(x, 29, 5, 5, GOLD) for x in (10, 33)]
	elif n == 12:  # canlı yayın kulesi
		[p.line([(24, 14), (24 + s * 14, 46)], INK, 4) or p.line([(24, 14), (24 + s * 14, 46)], STEEL, 2) for s in (-1, 1)]; [p.line([(24 - i * 5, 14 + i * 11), (24 + i * 5, 14 + i * 11)], STEEL, 2) for i in (1, 2)]; [d.arc((24 - r, 12 - r, 24 + r, 12 + r), a, a + 90, fill=RED, width=3) for r in (12, 19) for a in (-45, 135)]; orb(p, 24, 12, 7, 7, RED); p.eye(21, 12, 2); p.eye(27, 12, 2); p.box(9, 33, 30, 11, RED, 2); p.flat(13, 37, 6, 3, WHITE); p.flat(22, 37, 6, 3, WHITE); p.flat(31, 37, 4, 3, WHITE)
	elif n == 13:  # sabah: güneş
		[p.poly([(24 + math.cos(t) * 24, 24 + math.sin(t) * 24), (24 + math.cos(t + .22) * 15, 24 + math.sin(t + .22) * 15), (24 + math.cos(t - .22) * 15, 24 + math.sin(t - .22) * 15)], "#ffb03a") for t in [i * .628 for i in range(10)]]; orb(p, 24, 24, 16, 16, "#ffe04a"); p.eye(18, 21, 4); p.eye(30, 21, 4); d.pieslice((15, 23, 33, 38), 0, 180, fill="#a83a2a", outline=INK); p.flat(18, 31, 12, 2, WHITE)
	elif n == 14: p.box(9, 4, 30, 40, "#e8e0f0", 3); [p.ball(x, y, 3, 4, INK, None) for x in (18, 30) for y in (15, 30)]; [p.poly([(4 + i * 20, 25), (1 + i * 20, 18), (8 + i * 20, 20)], "#ffe27a") for i in (0, 2)]
	else: p.poly([(24, 3), (43, 24), (31, 24), (31, 45), (17, 45), (17, 24), (5, 24)], WHITE)
	return p.out()


SHEETS = {"bina": (bina, 8), "yaratik": (yaratik, 57), "simge": (simge, 27), "sey": (sey, 16)}


def build(name):
	draw, count = SHEETS[name]; cells = [draw(i) for i in range(count)]; w, h = cells[0].size
	page = Image.new("RGBA", (w * count, h)); [page.paste(cell, (i * w, 0)) for i, cell in enumerate(cells)]
	page.save(os.path.join(ART, "sb_%s.png" % name)); print("sb_" + name, page.size)
	return cells


if __name__ == "__main__":
	args = sys.argv[1:]; shown = [build(key) for key in ([a for a in args if a in SHEETS] or SHEETS)]
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGB", (1536, 2600), (104, 96, 130)); y = 0
			for cells in shown:
				x = 0; w, h = cells[0].size
				if w > 400: w, h = 512, 270
				for c in cells:
					c = c.resize((w, h)) if c.width > 400 else c
					if x + w > 1536: x = 0; y += h + 2
					out.paste(c, (x, y), c); x += w
				y += h + 2
			out.crop((0, 0, 1536, min(y, 2600))).save(path)
