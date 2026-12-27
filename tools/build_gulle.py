"""12. kat BULDOK GÜLLESİ resimleri • python -X utf8 tools/build_gulle.py [kopek|esya|uzuv|yer|sey|önizleme.png]

gulle_kopek: BULDOK(2), sağa bakar, 12 kare 96x96 (koş x4, kokla, gerilmiş, top x2, ısır, sersem, sevinç, dev üç kafa).
gulle_esya: 30 kırılacak şey, 96x96 (altı oda x 4, sonra olay eşyaları).   gulle_uzuv: uzuv, çift, karışım, evrim, kaynaşma, son: 27 kare 64x64.
gulle_yer: altı odanın zemini ve duvarı, 640x338.   gulle_sey: direk, kulübe, kemik, çatlaklar, delik, dil: 10 kare 96x96.
Sıralar scripts/w3/kat/w3_kat_gulle.gd THINGS ve w3_gulle_tasma.gd ile aynıdır.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

from build_asfalt import ART, GOLD, INK, RED, WHITE, Pen, rgb, tone

FUR, FUR2, CREAM, EAR = "#b06ad8", "#d69af0", "#e8ffe9", "#5a3a9a"
GLITCH = ("#3af0d0", "#ff4fa0")
WOOD, STEEL = "#b0703c", "#b8c4d8"


def lit(p, x, y, w, h, c, r=3):
	"""Işık soldan üstten."""
	p.box(x, y, w, h, c, r)
	p.flat(x + 2, y + 1, w - 4, 1, tone(c, .5)); p.flat(x + 1, y + 2, 1, h - 5, tone(c, .3))
	p.flat(x + 2, y + h - 3, w - 4, 2, tone(c, -.28))


def orb(p, x, y, rx, ry, c):
	p.ball(x, y, rx, ry, c)
	p.d.arc((x - rx + 1, y - ry + 1, x + rx - 1, y + ry - 1), 20, 130, fill=tone(c, -.3))
	p.d.arc((x - rx + 1, y - ry + 1, x + rx - 1, y + ry - 1), 190, 280, fill=tone(c, .5))


def face(p, x, y, gap=5, r=3, look=0, mouth=1):
	p.eye(x - gap, y, r, look); p.eye(x + gap, y, r, look)
	if mouth == 1:
		p.d.arc((x - 3, y + 1, x + 3, y + 7), 10, 170, fill=INK)
	elif mouth == 2:
		p.ball(x, y + 6, 3, 2, "#7a1f3c")


def glitch(im, seed):
	"""Bozuk kopya: birkaç satır yana kaymış, kenarında yanlış renk."""
	rng = random.Random(seed)
	out = im.copy()
	for n in range(3):
		y = rng.randrange(8, im.height - 8); h = rng.choice((1, 2, 2)); dx = rng.choice((-3, -2, 2, 3))
		band = im.crop((0, y, im.width, y + h))
		out.paste((0, 0, 0, 0), (0, y, im.width, y + h))
		ghost = Image.new("RGBA", band.size, rgb(GLITCH[n % 2]) + (255,)); ghost.putalpha(band.getchannel("A"))
		out.paste(ghost, (dx + (1 if dx > 0 else -1), y), ghost)
		out.paste(band, (dx, y), band)
	return out


def head(p, x, y, mood=0, s=1.0):
	"""x, y: başın ortası. mood: 0 koku, 1 bağır, 2 sersem, 3 sevinç, 4 kızgın."""
	orb(p, x, y, 10, 9, FUR)
	p.flat(x - 1, y - 8, 4, 6, CREAM)
	p.poly([(x - 9, y - 6), (x - 4, y - 8), (x - 6, y + 3), (x - 12, y + 5), (x - 13, y)], EAR); p.line([(x - 9, y - 4), (x - 11, y + 1)], tone(EAR, .3))
	orb(p, x + 6, y + 4, 7, 5, CREAM)
	p.box(x + 9, y, 5, 3, INK); p.flat(x + 10, y, 2, 1, "#8a80b0")
	if mood == 2:
		for ex in (x + 1, x + 8):
			p.line([(ex - 2, y - 5), (ex + 2, y - 1)], INK); p.line([(ex + 2, y - 5), (ex - 2, y - 1)], INK)
	else:
		p.eye(x + 1, y - 3, 4 if mood == 1 else 3, 1); p.eye(x + 9, y - 4, 2, 0)
		if mood == 4:
			p.line([(x - 3, y - 8), (x + 4, y - 5)], INK, 2)
	if mood in (1, 4):
		p.poly([(x + 1, y + 5), (x + 13, y + 5), (x + 10, y + 12), (x + 3, y + 12)], "#7a1f3c")
		for k in (3, 6, 9): p.flat(x + k, y + 6, 2, 2, WHITE)
		p.flat(x + 4, y + 10, 6, 2, "#ff7fa0")
	else:
		p.line([(x + 3, y + 7), (x + 11, y + 7)], INK); p.flat(x + 4, y + 8, 2, 2, WHITE)
		if mood == 3:
			p.box(x + 7, y + 8, 4, 6, "#ff7fa0", 1)


def tag(p, x, y):
	"""Boynundaki kâğıt: DOC (2)."""
	p.box(x, y, 9, 10, WHITE); p.flat(x + 1, y + 1, 7, 2, "#3f56c8")
	p.flat(x + 2, y + 5, 1, 3, RED); p.flat(x + 4, y + 4, 2, 1, RED); p.flat(x + 5, y + 5, 1, 1, RED); p.flat(x + 4, y + 6, 1, 1, RED); p.flat(x + 4, y + 7, 2, 1, RED); p.flat(x + 7, y + 5, 1, 3, RED)


def kopek(f):
	p = Pen()
	leg = [(-4, 4, 5, -5), (0, 0, 0, 0), (4, -4, -5, 5), (1, -1, -1, 1)]
	if f < 4 or f == 10:
		swing = leg[f % 4]; up = (0, 1, 0, -1)[f % 4]
		p.line([(9, 25 + up), (4, 20 + up), (4, 15 + (f % 2) * 3)], INK, 4); p.line([(9, 25 + up), (4, 20 + up), (4, 16 + (f % 2) * 3)], FUR2, 2)
		for i, x in enumerate((12, 17, 27, 32)):
			c = tone(FUR, -.25) if i % 2 else FUR
			p.poly([(x - 2, 32 + up), (x + 3, 32 + up), (x + 3 + swing[i], 43), (x - 3 + swing[i], 43)], c); p.box(x - 3 + swing[i], 41, 8, 5, CREAM, 1)
		orb(p, 20, 28 + up, 14, 9, FUR); p.flat(12, 21 + up, 5, 4, FUR2); p.flat(20, 20 + up, 3, 3, CREAM)
		tag(p, 24, 29 + up); p.box(26, 22 + up, 6, 9, RED, 1); p.flat(27, 23 + up, 1, 6, GOLD)
		head(p, 32, 18 + up, 3 if f == 10 else 0)
	elif f == 4:  # kokla: burun yerde
		p.line([(9, 24), (5, 14), (8, 9)], INK, 4); p.line([(9, 24), (5, 14), (8, 10)], FUR2, 2)
		for x in (12, 18, 26, 31): p.box(x - 3, 34, 6, 12, FUR, 1); p.box(x - 3, 42, 8, 4, CREAM, 1)
		orb(p, 20, 27, 14, 9, FUR); p.flat(12, 20, 5, 4, FUR2); tag(p, 21, 30); p.box(27, 25, 5, 9, RED, 1)
		head(p, 33, 32, 0)
		for k in range(3): p.d.arc((44 - k, 36 - k * 5, 48, 41 - k * 5), 90, 270, fill="#ffe27a")
	elif f == 5:  # gerilmiş: tasma boynundan çekiyor, uzamış
		for x, k in ((8, -3), (13, -4), (27, 4), (32, 5)): p.poly([(x - 2, 30), (x + 3, 30), (x + 3 + k, 43), (x - 3 + k, 43)], FUR); p.box(x - 3 + k, 41, 8, 5, CREAM, 1)
		orb(p, 19, 28, 17, 7, FUR); p.flat(8, 23, 6, 3, FUR2); tag(p, 22, 29); p.box(26, 20, 5, 13, RED, 1)
		head(p, 33, 18, 1)
		for k in range(3): p.line([(2, 16 + k * 4), (8, 17 + k * 4)], WHITE)
	elif f in (6, 7):  # top oldu: döner
		orb(p, 24, 24, 17, 17, FUR); p.flat(14, 13, 7, 5, FUR2)
		p.d.arc((9, 9, 39, 39), 60, 210, fill=tone(FUR, -.35), width=2)
		p.poly([(12, 14), (18, 8), (22, 14), (16, 22)], EAR)
		orb(p, 31, 27, 8, 7, CREAM); p.box(35, 22, 5, 4, INK); p.eye(26, 18, 4, 1); p.eye(35, 17, 3, 0)
		p.box(13, 30, 9, 5, RED, 1); p.flat(15, 31, 5, 1, GOLD)
		for x, y in ((10, 28), (20, 39), (31, 38)): p.box(x - 3, y - 2, 7, 5, CREAM, 1)
		if f == 7:
			p.poly([(25, 31), (39, 31), (35, 39), (28, 39)], "#7a1f3c")
			for k in (27, 31, 35): p.flat(k, 32, 2, 2, WHITE)
			p.line([(21, 12), (29, 15)], INK, 2)
		else:
			p.line([(27, 32), (36, 32)], INK)
	elif f == 8:  # ısır
		for x in (12, 17, 27, 32): p.box(x - 2, 33, 6, 11, FUR, 1); p.box(x - 3, 42, 8, 4, CREAM, 1)
		orb(p, 20, 28, 14, 9, FUR); tag(p, 20, 30); p.box(26, 22, 5, 10, RED, 1); head(p, 32, 20, 4)
	elif f == 9:  # sersem: sırt üstü
		orb(p, 22, 34, 16, 9, FUR); orb(p, 22, 32, 10, 6, CREAM)
		for x in (12, 18, 26, 32): p.box(x - 2, 15 + x % 3, 5, 12, FUR, 1); p.box(x - 3, 13 + x % 3, 7, 4, CREAM, 1)
		head(p, 35, 36, 2)
	else:  # dev, üç kafalı
		for x in (10, 17, 27, 34): p.box(x - 3, 30, 8, 15, FUR, 1); p.box(x - 4, 41, 10, 5, CREAM, 1)
		orb(p, 21, 28, 18, 10, FUR); p.flat(10, 20, 6, 4, FUR2)
		head(p, 14, 13, 4); head(p, 24, 11, 1); head(p, 33, 21, 4); tag(p, 22, 32)
	return glitch(p.im, f + 3).resize((96, 96), 0)


def esya(n):
	p = Pen(); d = p.d
	if n == 0:  # koltuk
		c = "#e8626e"; lit(p, 5, 13, 38, 22, c, 7); lit(p, 2, 21, 10, 21, c, 4); lit(p, 36, 21, 10, 21, c, 4); lit(p, 10, 30, 28, 11, tone(c, .2), 3); p.line([(24, 31), (24, 38)], INK); face(p, 24, 21, 6); p.box(6, 42, 4, 4, WOOD); p.box(38, 42, 4, 4, WOOD)
	elif n == 1:  # televizyon
		p.line([(17, 2), (23, 11)], INK, 2); p.line([(33, 3), (25, 11)], INK, 2); lit(p, 5, 11, 38, 29, "#8a5a3c", 4); p.box(9, 15, 24, 20, "#1f5a8a", 3); p.flat(11, 17, 8, 1, "#8fd8ff"); face(p, 21, 23, 5, 3, 1, 2); p.ball(38, 19, 2, 2, GOLD); p.ball(38, 26, 2, 2, STEEL); p.box(10, 40, 5, 6, INK); p.box(33, 40, 5, 6, INK)
	elif n == 2:  # lambader
		p.flat(23, 20, 3, 23, INK); p.flat(24, 20, 1, 22, GOLD); p.box(15, 42, 18, 4, "#5a4a7a", 1); p.poly([(15, 3), (32, 3), (40, 22), (8, 22)], "#ffd95a"); p.poly([(17, 5), (22, 5), (18, 20), (11, 20)], "#fff0a8", None); face(p, 25, 13, 5, 3)
	elif n == 3:  # saksı
		for a in range(-3, 4): x = 24 + a * 5; p.d.line([(24, 26), (x + a * 2, 8 + abs(a) * 4)], fill=INK, width=5); p.d.line([(24, 26), (x + a * 2, 9 + abs(a) * 4)], fill=("#4fc85a", "#7fe06a")[a % 2], width=3)
		p.poly([(12, 27), (36, 27), (32, 46), (16, 46)], "#d8713c"); p.flat(12, 27, 24, 3, tone("#d8713c", .4)); face(p, 24, 35, 4, 2)
	elif n == 4:  # buzdolabı
		c = "#cfe6f0"; lit(p, 9, 2, 30, 43, c, 4); p.line([(10, 17), (38, 17)], INK, 2); p.box(33, 7, 3, 7, STEEL); p.box(33, 21, 3, 11, STEEL); p.ball(15, 8, 2, 2, "#ff6fb0"); p.ball(21, 11, 2, 2, GOLD); p.ball(27, 7, 2, 2, "#7fe06a"); face(p, 21, 26, 5, 3, 0, 2)
	elif n == 5:  # çaydanlık
		c = "#e8434f"; p.d.arc((13, 6, 35, 30), 180, 360, fill=INK, width=3); p.poly([(36, 26), (46, 16), (47, 20), (38, 36)], c); orb(p, 24, 32, 15, 13, c); p.box(17, 17, 14, 4, tone(c, .3), 1); p.ball(24, 15, 3, 3, GOLD); face(p, 24, 30, 5); p.d.arc((40, 6, 46, 14), 90, 300, fill=WHITE)
	elif n == 6:  # fırın
		lit(p, 6, 8, 36, 37, "#e8dcc8", 3)
		for x in (13, 21, 29, 36): p.ball(x, 14, 2, 2, INK)
		p.box(10, 21, 28, 18, INK, 2); p.flat(12, 23, 24, 14, "#ff7a2c"); p.flat(12, 32, 24, 5, "#ffc93a"); face(p, 24, 28, 6, 3, 0, 0); p.flat(12, 19, 24, 1, STEEL); p.box(9, 4, 10, 4, INK); p.box(29, 4, 10, 4, INK)
	elif n == 7:  # tabak kulesi
		for i in range(8): x = (0, 2, -1, 1, 3, 0, -2, 1)[i]; p.ball(24 + x, 42 - i * 4, 15, 4, (WHITE, "#8fd8ff")[i % 2]); p.flat(15 + x, 41 - i * 4, 8, 1, WHITE)
		p.eye(20, 13, 2); p.eye(28, 13, 2)
	elif n == 8:  # çamaşır makinesi
		lit(p, 6, 5, 36, 40, "#e8eef8", 4); p.box(9, 8, 12, 5, "#8fb8e8"); p.ball(34, 10, 3, 3, GOLD); p.ball(24, 28, 13, 13, STEEL); p.ball(24, 28, 10, 10, "#2f7ac8"); d.pieslice((14, 18, 34, 38), 10, 170, fill="#7fd0f0"); p.box(17, 28, 6, 4, "#ff6fb0", 1); face(p, 24, 24, 4, 3, 0, 0)
	elif n == 9:  # klozet
		lit(p, 13, 3, 22, 17, "#e8f4f0", 3); p.box(28, 6, 5, 2, STEEL); p.ball(24, 24, 15, 7, "#e8f4f0"); p.ball(24, 24, 10, 4, "#4fb0e8"); p.poly([(11, 27), (37, 27), (31, 45), (17, 45)], "#dcece8"); face(p, 24, 33, 4, 2); p.flat(16, 7, 8, 1, WHITE)
	elif n == 10:  # ördek
		c = "#ffd23a"; orb(p, 23, 33, 16, 11, c); orb(p, 31, 17, 10, 10, c); p.poly([(39, 17), (47, 18), (46, 23), (38, 22)], "#ff8a2c"); p.eye(33, 15, 3, 1); p.poly([(9, 29), (3, 21), (15, 24)], c); d.arc((12, 25, 28, 38), 20, 170, fill=tone(c, -.35), width=2)
	elif n == 11:  # tuvalet kâğıdı kulesi
		for i, (x, y) in enumerate(((15, 38), (33, 38), (24, 25), (24, 12))): lit(p, x - 9, y - 7, 18, 14, WHITE, 4); p.ball(x, y, 4, 4, "#c89a6a"); p.ball(x, y, 2, 2, INK)
		p.poly([(33, 18), (38, 18), (41, 34), (36, 34)], WHITE)
	elif n == 12:  # oyuncak ayı
		c = "#c98f4a"; p.ball(13, 9, 5, 5, c); p.ball(35, 9, 5, 5, c); orb(p, 24, 34, 13, 12, c); p.ball(24, 36, 7, 7, tone(c, .5)); orb(p, 24, 16, 13, 11, c); p.ball(24, 21, 5, 4, tone(c, .6)); p.box(22, 18, 4, 3, INK); p.eye(18, 14, 3); p.line([(28, 11), (32, 16)], INK); p.line([(32, 11), (28, 16)], INK); p.ball(12, 32, 4, 6, c); p.ball(36, 32, 4, 6, c)
	elif n == 13:  # küpler
		for x, y, c in ((5, 27, "#e8434f"), (25, 27, "#4f8ff0"), (15, 8, "#ffc93a")): lit(p, x, y, 19, 19, c, 2)
		face(p, 24, 16, 4, 3); p.poly([(14, 31), (19, 41), (9, 41)], WHITE, None); p.d.ellipse((30, 32, 39, 41), outline=WHITE, width=2)
	elif n == 14:  # sallanan at
		c = "#e8a05a"; d.arc((2, 14, 46, 48), 25, 155, fill=INK, width=5); d.arc((3, 14, 45, 47), 27, 153, fill="#4f8ff0", width=3); p.poly([(10, 22), (30, 22), (31, 34), (27, 42), (25, 34), (14, 34), (12, 42), (8, 34)], c); p.poly([(26, 26), (30, 6), (36, 4), (45, 14), (42, 19), (35, 17), (33, 28)], c); p.poly([(27, 20), (29, 5), (33, 3), (31, 20)], "#8a3c5a"); p.eye(36, 11, 3, 1); p.box(15, 18, 10, 5, RED, 1); p.line([(9, 24), (4, 32)], "#8a3c5a", 3)
	elif n == 15:  # trampet
		p.line([(9, 4), (22, 18)], WOOD, 3); p.line([(39, 4), (26, 18)], WOOD, 3); p.box(7, 20, 34, 22, "#e8434f", 3)
		for x in range(8, 38, 8): p.line([(x, 23), (x + 4, 38), (x + 8, 23)], GOLD)
		p.ball(24, 20, 17, 6, WHITE); p.ball(24, 41, 17, 5, "#e8434f"); d.arc((7, 36, 41, 46), 0, 180, fill=GOLD, width=2); p.eye(18, 20, 3); p.eye(30, 20, 3)
	elif n == 16:  # fotokopi
		lit(p, 4, 15, 40, 30, "#a8a0c0", 3); p.poly([(5, 15), (43, 15), (39, 6), (12, 3)], "#c8c0dc"); p.flat(8, 17, 32, 2, "#7fffc0"); p.box(9, 23, 13, 6, "#1f5a4a"); p.flat(11, 25, 7, 1, "#7fffc0"); p.box(28, 34, 20, 3, INK); p.poly([(30, 35), (46, 35), (47, 43), (31, 43)], WHITE); face(p, 32, 25, 4, 3, 0, 0)
	elif n == 17:  # döner sandalye
		c = "#3f9f8a"; p.flat(22, 28, 4, 11, INK); p.line([(8, 43), (24, 37), (40, 43)], INK, 3)
		for x in (8, 24, 40): p.ball(x, 44, 3, 3, "#5a5272")
		lit(p, 10, 2, 28, 22, c, 6); lit(p, 7, 24, 34, 8, c, 3); face(p, 24, 11, 5, 3, 0, 2)
	elif n == 18:  # sebil
		orb(p, 24, 11, 11, 10, "#7fd8f8"); p.flat(17, 6, 4, 6, WHITE); lit(p, 11, 19, 26, 27, "#e8eef8", 3); p.box(15, 25, 18, 9, INK, 1); p.box(17, 26, 4, 3, "#4f8ff0"); p.box(27, 26, 4, 3, RED); p.eye(20, 12, 3); p.eye(28, 12, 3); p.flat(15, 38, 18, 2, STEEL)
	elif n == 19:  # dosya dolabı
		lit(p, 9, 3, 30, 43, "#7f98b8", 2)
		for i in range(3): p.box(12, 7 + i * 13, 24, 11, "#94aecb"); p.box(20, 11 + i * 13, 8, 3, WHITE)
		p.poly([(12, 20), (36, 20), (41, 28), (17, 28)], "#ffc93a"); p.eye(19, 11, 2); p.eye(29, 11, 2)
	elif n == 20:  # bahçe cücesi
		p.poly([(24, 0), (35, 18), (13, 18)], "#e8434f"); lit(p, 12, 26, 24, 18, "#3f7ae0", 5); p.ball(24, 20, 10, 7, "#ffc8a0"); p.poly([(14, 22), (34, 22), (24, 38)], WHITE); p.eye(20, 19, 3); p.eye(28, 19, 3); p.ball(24, 23, 3, 2, "#ff7f7f"); p.box(12, 42, 10, 4, INK, 1); p.box(26, 42, 10, 4, INK, 1)
	elif n == 21:  # mangal
		for x in (12, 24, 36): p.line([(24, 28), (x, 45)], INK, 3)
		d.pieslice((5, 6, 43, 42), 0, 180, fill="#4a4460", outline=INK); p.flat(6, 22, 36, 3, STEEL)
		for x in (11, 20, 29): p.box(x, 16, 8, 7, ("#b05a2c", "#ff7a5a", "#b05a2c")[x % 3], 2)
		p.eye(18, 31, 3); p.eye(29, 31, 3); p.poly([(8, 14), (12, 4), (16, 14)], "#ff9a3c"); p.poly([(30, 14), (34, 2), (39, 14)], "#ffc93a")
	elif n == 22:  # posta kutusu
		p.box(20, 28, 8, 18, WOOD); d.pieslice((6, 5, 42, 35), 180, 360, fill="#4f8ff0", outline=INK); p.box(6, 20, 37, 12, "#4f8ff0"); p.flat(9, 14, 8, 2, "#a8d0ff"); p.box(36, 5, 3, 16, RED); p.box(36, 5, 8, 6, RED); p.box(12, 24, 22, 4, INK); p.poly([(14, 25), (29, 25), (30, 33), (16, 33)], WHITE); p.eye(17, 17, 3); p.eye(27, 17, 3)
	elif n == 23:  # flamingo
		c = "#ff7fb8"; p.line([(21, 32), (21, 46)], INK, 2); p.line([(27, 32), (30, 39), (26, 43)], INK, 2); orb(p, 21, 27, 14, 9, c); p.line([(30, 26), (39, 20), (32, 12), (36, 7)], INK, 7); p.line([(30, 26), (39, 20), (32, 12), (36, 7)], c, 5); p.ball(36, 7, 6, 5, c); p.poly([(41, 6), (47, 10), (43, 13), (40, 10)], INK); p.eye(37, 6, 2, 0); p.poly([(6, 24), (1, 17), (13, 21)], c)
	elif n == 24:  # altın kedi
		c = GOLD; p.line([(7, 28), (3, 16), (8, 9)], INK, 5); p.line([(7, 28), (3, 16), (8, 10)], c, 3)
		for x in (11, 17, 28, 33): p.box(x, 34, 5, 11, c, 1)
		orb(p, 21, 30, 15, 8, c); p.poly([(25, 13), (27, 3), (32, 10)], c); p.poly([(38, 10), (43, 3), (44, 13)], c); orb(p, 35, 18, 10, 9, c); p.eye(31, 17, 3, 1); p.eye(40, 17, 3, 1); p.flat(35, 21, 3, 2, "#ff7fa0"); p.flat(12, 25, 6, 1, WHITE)
	elif n == 25:  # piyano
		c = "#5a3a6a"; p.poly([(3, 17), (30, 2), (45, 8), (45, 20), (3, 25)], c); lit(p, 3, 18, 42, 13, tone(c, .15), 2); p.box(4, 27, 40, 7, WHITE)
		for x in range(8, 42, 5): p.flat(x, 28, 2, 4, INK)
		p.box(6, 34, 5, 12, c); p.box(37, 34, 5, 12, c); face(p, 24, 12, 6, 4, 0, 0)
	elif n == 26:  # robot süpürge
		p.ball(24, 32, 20, 10, "#3a3450"); p.ball(24, 28, 20, 10, "#d8dce8"); p.ball(24, 27, 13, 6, "#a8b0c8"); p.box(14, 24, 20, 6, INK, 2); p.flat(17, 26, 4, 2, "#5fffb0"); p.flat(27, 26, 4, 2, "#5fffb0")
		for x in (7, 41): p.line([(x, 38), (x - 4, 45)], GOLD, 2); p.line([(x, 38), (x + 4, 45)], GOLD, 2)
	elif n == 27:  # misafir
		c = "#8fe06a"; orb(p, 24, 25, 14, 16, c); p.box(15, 38, 7, 8, "#3f7ae0"); p.box(26, 38, 7, 8, "#3f7ae0"); face(p, 24, 20, 5, 4, 0, 2); p.box(32, 26, 13, 12, "#ffc93a", 1); p.flat(38, 26, 2, 11, RED); p.flat(33, 31, 11, 2, RED); p.poly([(16, 9), (24, 0), (32, 9)], "#ff6fb0")
	elif n == 28:  # cam vazo
		c = "#a8f0ff"; p.poly([(18, 4), (30, 4), (28, 13), (38, 26), (33, 44), (15, 44), (10, 26), (20, 13)], c); p.poly([(21, 14), (15, 26), (18, 38), (15, 27)], WHITE, None); p.line([(18, 6), (30, 6)], WHITE); face(p, 25, 28, 5, 3, 0, 2)
	else:  # koli
		c = "#c98f55"; lit(p, 5, 12, 38, 33, c, 1); p.poly([(5, 12), (24, 12), (20, 4), (1, 5)], tone(c, .2)); p.poly([(43, 12), (24, 12), (28, 4), (47, 5)], tone(c, .2)); p.flat(21, 13, 6, 31, "#e8c890"); face(p, 24, 27, 9, 3)
	return p.out()


def bone(p, x, y, r=9, c=WHITE):
	for ex in (x - r, x + r): p.ball(ex, y - 2, 3, 3, c); p.ball(ex, y + 3, 3, 3, c)
	p.box(x - r, y - 2, r * 2 + 1, 6, c); p.flat(x - r, y - 1, r * 2, 4, c)


def uzuv(n):
	p = Pen(32, 32); d = p.d
	def teker(x, y, r, c="#3a3450"): p.ball(x, y, r, r, c); p.ball(x, y, r * .5, r * .5, STEEL); d.arc((x - r + 1, y - r + 1, x + r - 1, y + r - 1), 190, 280, fill="#8a80b0")
	def yay(x, y, h, c="#ff6fb0", w=8):
		for i in range(h // 3): p.line([(x - w, y - i * 3), (x + w, y - i * 3 - 2)], INK, 3); p.line([(x - w + 1, y - i * 3), (x + w - 1, y - i * 3 - 2)], c, 1)
	def kanat(x, y, s, c="#6fe0ff"): p.poly([(x, y), (x + 12 * s, y - 10), (x + 14 * s, y - 2), (x + 11 * s, y + 1), (x + 12 * s, y + 4), (x + 7 * s, y + 5), (x + 7 * s, y + 8)], c); p.line([(x + 2 * s, y - 1), (x + 11 * s, y - 7)], WHITE)
	def agiz(x, y, r, c="#ffc52e"): p.ball(x, y, r, r * .8, c); p.ball(x, y + 1, r - 2, r * .6, "#7a1f3c"); [p.flat(x + k, y - r * .4, 2, 3, WHITE) for k in range(int(-r + 4), int(r - 4), 4)]; p.flat(x - 2, y + r * .4, 5, 2, "#ff7fa0")
	if n == 0: teker(16, 16, 12)
	elif n == 1: yay(16, 27, 24)
	elif n == 2: kanat(17, 18, 1); kanat(15, 18, -1)
	elif n == 3: agiz(16, 16, 13)
	elif n == 4: p.box(2, 8, 28, 13, "#ffc93a", 3); teker(9, 22, 8); teker(23, 22, 8); p.eye(16, 13, 3)
	elif n == 5: yay(9, 28, 15, w=5); yay(23, 28, 15, w=5); p.box(2, 7, 28, 6, "#8fe06a", 2); p.poly([(16, 0), (21, 6), (11, 6)], WHITE)
	elif n == 6:
		for i in range(6): p.d.arc((14 - i * 2.4, 25 - i * 4, 18 + i * 2.4, 30 - i * 4), 0, 360, fill=("#6fe0ff", WHITE)[i % 2], width=2)
	elif n == 7: p.ball(16, 16, 14, 14, "#2a1440"); d.arc((4, 4, 28, 28), 0, 250, fill="#b06ad8", width=2); agiz(16, 16, 8)
	elif n == 8: teker(16, 11, 9); yay(16, 31, 11, w=6)
	elif n == 9:
		for a in range(4): t = a * math.pi / 2 + .4; p.poly([(16, 16), (16 + 14 * math.cos(t), 16 + 14 * math.sin(t)), (16 + 13 * math.cos(t + .7), 16 + 13 * math.sin(t + .7))], "#6fe0ff")
		teker(16, 16, 5)
	elif n == 10: p.box(2, 7, 19, 16, "#4fc85a", 2); p.box(20, 12, 10, 11, "#8fe06a", 2); teker(8, 24, 5); teker(24, 24, 5); agiz(11, 14, 7)
	elif n == 11: orb(p, 16, 20, 9, 9, FUR); kanat(20, 10, .8); kanat(12, 10, -.8); p.eye(14, 18, 3); p.eye(20, 18, 2); p.line([(16, 1), (16, 8)], WHITE, 2)
	elif n == 12: agiz(9, 10, 8); p.line([(12, 12), (24, 18), (18, 25), (28, 28)], INK, 7); p.line([(12, 12), (24, 18), (18, 25), (28, 28)], "#ff7fa0", 4)
	elif n == 13:
		agiz(8, 16, 8)
		for i in range(3): d.arc((8 - i * 2, 9 - i * 3, 20 + i * 5, 23 + i * 3), -55, 55, fill=("#6fe0ff", WHITE, "#ffc52e")[i], width=2)
	elif n == 14: p.box(1, 9, 30, 15, "#5a7a4a", 7); [teker(x, 16, 4) for x in (8, 16, 24)]; p.box(10, 3, 11, 7, "#7f9f5a", 1); p.box(20, 4, 11, 3, INK)
	elif n == 15: yay(16, 20, 12, w=7); p.poly([(8, 9), (16, 0), (24, 9)], RED); p.poly([(10, 21), (22, 21), (16, 31)], "#ff9a3c"); p.poly([(13, 21), (19, 21), (16, 27)], "#ffe27a", None)
	elif n == 16: kanat(17, 20, 1, "#ff7a3c"); kanat(15, 20, -1, "#ff7a3c"); p.poly([(12, 8), (16, 1), (20, 8), (16, 15)], "#ffc93a")
	elif n == 17: head(p, 9, 12, 4); head(p, 18, 21, 1)
	else:
		both = {18: (0, 1), 19: (0, 2), 20: (0, 3), 21: (1, 2), 22: (1, 3), 23: (2, 3)}
		if n in both:  # kulübe: çatısı bir uzvun, gövdesi öbürünün renginde
			tint = ("#8a94b8", "#ff6fb0", "#6fe0ff", "#ffc52e"); a, b = both[n]
			p.box(5, 13, 22, 17, tint[b], 1); p.poly([(1, 14), (16, 1), (31, 14)], tint[a]); p.ball(16, 23, 6, 7, INK); p.flat(11, 24, 11, 6, INK); p.eye(13, 21, 2); p.eye(19, 21, 2); p.flat(7, 15, 6, 1, WHITE)
		elif n == 24:
			for i in range(7): p.d.arc((14 - i * 2, 27 - i * 4, 18 + i * 2, 32 - i * 4), 0, 360, fill=(FUR, FUR2, WHITE)[i % 3], width=2)
			p.eye(12, 6, 3); p.eye(20, 6, 3)
		elif n == 25: head(p, 8, 12, 4); head(p, 17, 9, 1); head(p, 17, 21, 4)
		else:
			for i, (x, y) in enumerate(((7, 8), (24, 9), (8, 23), (24, 24), (16, 16))): orb(p, x, y, 7, 6, (FUR, "#6ad8b0", "#e87f9f", "#e8c04a", FUR2)[i]); p.eye(x - 2, y, 2); p.eye(x + 3, y, 2)
	return p.im.resize((64, 64), 0)


ROOMS = (("#8a5a48", "#9a6852", "#e0a878", "#c8503c"), ("#c8d0c0", "#a8bcb0", "#f0d8a8", "#4f9f8a"), ("#7fc0d8", "#a8dce8", "#e8f4f8", "#4f8ff0"), ("#d8a0c8", "#c88cb8", "#ffe8b8", "#ff7fb8"), ("#6a7498", "#606a8c", "#c8c0dc", "#8f7fe0"), ("#5fae4a", "#55a044", "#8fd8ff", "#c98f55"))


def yer(n):
	"""320x169: üstte 18 piksel duvar, altında zemin."""
	a, b, wall, trim = ROOMS[n]; rng = random.Random(n + 20)
	p = Pen(320, 169); d = p.d
	d.rectangle((0, 0, 319, 168), fill=a)
	if n == 0:
		for y in range(18, 169, 10):
			for x in range(-20 + (y // 10 % 3) * 17, 320, 52): p.flat(x, y, 51, 9, tone(a, rng.uniform(-.06, .12))); p.flat(x, y, 51, 1, tone(a, .22))
		p.box(92, 56, 136, 78, "#a83a4a"); d.rectangle((97, 61, 222, 128), outline="#ffc93a"); d.rectangle((102, 66, 217, 123), outline="#e8868a")
		for x in range(112, 212, 16): p.poly([(x, 95), (x + 6, 87), (x + 12, 95), (x + 6, 103)], "#c85060", "#ffc93a")
	elif n in (1, 2):
		s = 16 if n == 1 else 10
		for y in range(18, 169, s):
			for x in range(0, 320, s): p.flat(x, y, s - 1, s - 1, a if (x // s + y // s) % 2 else b); p.flat(x, y, s - 1, 1, tone(b, .4))
		if n == 2:
			for x, y, r in ((70, 120, 20), (250, 70, 26)): d.ellipse((x - r, y - r // 2, x + r, y + r // 2), fill="#cff4ff", outline="#e8ffff")
	elif n == 3:
		for y in range(18, 169, 4):
			for x in range(0, 320, 4):
				if rng.random() < .3: p.flat(x + rng.randrange(3), y + rng.randrange(3), 1, 1, b)
		for i in range(18): x, y = rng.randrange(10, 310), rng.randrange(28, 160); d.polygon([(x, y - 4), (x + 1, y - 1), (x + 4, y), (x + 1, y + 1), (x, y + 4), (x - 1, y + 1), (x - 4, y), (x - 1, y - 1)], fill=("#ffe27a", "#fff6e4")[i % 2])
		d.ellipse((108, 58, 212, 132), fill="#8fd0f0", outline=INK); d.ellipse((114, 63, 206, 127), outline="#fff6e4"); d.arc((130, 84, 190, 122), 20, 160, fill="#fff6e4", width=3); p.eye(144, 88, 6); p.eye(176, 88, 6)
	elif n == 4:
		for y in range(18, 169, 24):
			for x in range(0, 320, 24): p.flat(x, y, 23, 23, a if (x // 24 + y // 24) % 2 else b); [p.flat(x + rng.randrange(22), y + rng.randrange(22), 1, 1, tone(a, .3)) for _ in range(5)]
		for _ in range(9): x, y = rng.randrange(10, 300), rng.randrange(30, 158); p.poly([(x, y), (x + 9, y + 2), (x + 7, y + 11), (x - 2, y + 9)], "#dcd8ec", "#8a88a8")
	else:
		for _ in range(520): x, y = rng.randrange(320), rng.randrange(18, 168); p.flat(x, y, 1, rng.choice((2, 3)), rng.choice((tone(a, .28), tone(a, -.22))))
		for i in range(7): p.ball(28 + i * 45, 98 + int(18 * math.sin(i)), 13, 7, "#b8b0a0"); p.flat(22 + i * 45, 94 + int(18 * math.sin(i)), 8, 1, WHITE)
		for _ in range(26): x, y = rng.randrange(8, 312), rng.randrange(28, 160); p.flat(x - 1, y, 3, 1, rng.choice(("#ffd23a", "#ff8fc0", WHITE))); p.flat(x, y - 1, 1, 3, WHITE)
	d.rectangle((0, 0, 319, 17), fill=wall)
	if n == 5:
		for x in range(0, 320, 12): p.poly([(x, 17), (x, 5), (x + 5, 0), (x + 10, 5), (x + 10, 17)], "#e8d0a0"); p.flat(x + 1, 6, 1, 10, WHITE)
	else:
		for x in range(0, 320, 16 if n != 2 else 8): p.flat(x, 0, 1, 14, tone(wall, -.12))
		p.flat(0, 13, 320, 4, trim); p.flat(0, 13, 320, 1, tone(trim, .4))
		for i, x in enumerate((38, 120, 204, 280)):
			if n in (0, 3): p.box(x, 1, 20, 11, (GOLD, "#8a5a3c")[i % 2]); p.flat(x + 2, 3, 16, 7, ("#7fd0f0", "#ff9fc0", "#8fe06a", "#b06ad8")[i]); p.eye(x + 8, 6, 2); p.eye(x + 13, 6, 2)
			elif n == 1: p.box(x - 6, 0, 34, 12, WOOD); p.flat(x + 10, 0, 1, 11, INK); p.flat(x + 6, 5, 2, 3, GOLD); p.flat(x + 13, 5, 2, 3, GOLD)
			elif n == 2: p.box(x, 1, 22, 11, "#cfeefa"); p.line([(x + 4, 9), (x + 10, 3)], WHITE, 2)
			else: p.box(x - 4, 1, 34, 10, "#2c3f72"); [p.flat(x - 2 + j * 4, 9 - rng.randrange(1, 7), 2, 7, ("#ff7a7a", "#7fffc0")[j % 2]) for j in range(7)]
	p.flat(0, 17, 320, 1, INK); p.flat(0, 18, 320, 3, tone(a, -.35))
	return p.im.resize((640, 338), 0)


def sey(n):
	p = Pen(); d = p.d
	if n in (0, 1):  # direk (1: parlak)
		c = "#e8434f" if n == 0 else "#ffc93a"
		p.ball(24, 42, 12, 5, "#5a5272"); p.ball(24, 40, 9, 4, "#8a80b0"); p.box(19, 5, 10, 36, WHITE, 2)
		for y in range(8, 40, 9): p.poly([(20, y + 5), (27, y), (27, y + 4), (20, y + 9)], c, None)
		p.flat(20, 6, 1, 33, WHITE); p.flat(26, 6, 2, 33, tone(c, -.25)); p.ball(24, 5, 6, 5, c); p.flat(21, 3, 3, 1, WHITE)
	elif n == 2: bone(p, 24, 24, 13)
	elif n in (3, 4, 5):  # çatlaklar
		rng = random.Random(4); end = [(24, 24)]
		for i in range((3, 6, 10)[n - 3]):
			a = i * 2.399; q = [(24, 24)]
			for j in range(1, 5): q.append((24 + math.cos(a) * j * 5 + rng.randint(-2, 2), 24 + math.sin(a) * j * 5 + rng.randint(-2, 2)))
			p.line(q, INK, 2)
	elif n == 6:  # duvarda delik
		p.poly([(6, 24), (3, 12), (14, 4), (24, 7), (36, 2), (45, 14), (42, 27), (46, 38), (32, 45), (22, 41), (9, 45)], "#3a2a50"); p.poly([(12, 24), (10, 14), (24, 12), (36, 9), (39, 20), (36, 36), (24, 36), (13, 38)], INK, None); p.eye(20, 24, 3, 1); p.eye(30, 24, 3, 1)
	elif n == 7:  # kulübe
		p.box(9, 21, 30, 24, "#c98f55", 1); [p.flat(10, y, 28, 1, tone("#c98f55", -.3)) for y in (27, 33, 39)]; p.poly([(3, 23), (24, 3), (45, 23)], "#e8434f"); p.line([(8, 20), (24, 5)], tone("#e8434f", .5)); p.ball(24, 34, 8, 9, INK); p.flat(16, 35, 17, 10, INK)
	elif n == 8:  # duman topu
		for x, y, r in ((14, 28, 10), (32, 30, 11), (24, 18, 11)): p.ball(x, y, r, r, WHITE, None); p.ball(x - 2, y - 3, r - 4, r - 5, "#ffffff", None)
	else:  # ağırlık gölgesi: buraya düşecek
		p.ball(24, 24, 21, 21, "#00000000", RED); p.ball(24, 24, 20, 20, "#00000000", RED); [p.line([(24 + 20 * math.cos(a), 24 + 20 * math.sin(a)), (24 + 12 * math.cos(a), 24 + 12 * math.sin(a))], RED, 2) for a in (0, math.pi / 2, math.pi, math.pi * 1.5)]
	return p.out()


SHEETS = {"kopek": (kopek, 12), "esya": (esya, 30), "uzuv": (uzuv, 27), "yer": (yer, 6), "sey": (sey, 10)}


def build(name):
	draw, count = SHEETS[name]
	cells = [draw(i) for i in range(count)]
	w, h = cells[0].size
	page = Image.new("RGBA", (w * count, h))
	for i, cell in enumerate(cells): page.paste(cell, (i * w, 0))
	page.save(os.path.join(ART, "gulle_%s.png" % name)); print("gulle_" + name, page.size)
	return cells


if __name__ == "__main__":
	args = sys.argv[1:]
	shown = []
	for key in [a for a in args if a in SHEETS] or SHEETS:
		shown.append(build(key))
	for path in args:
		if path.endswith(".png"):
			out = Image.new("RGB", (1200, 1500), (104, 96, 130)); y = 0
			for cells in shown:
				x = 0; w, h = cells[0].size
				if w > 200: w, h = 400, 211
				for c in cells:
					c = c.resize((w, h)) if c.width > 200 else c
					if x + w > 1200: x = 0; y += h + 4
					out.paste(c, (x, y), c); x += w
				y += h + 4
			out.crop((0, 0, 1200, min(y, 1500))).save(path)
