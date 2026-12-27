"""10. kat AKORDİYON ASFALT resimleri • python -X utf8 tools/build_asfalt.py [araba|kuvet|sey|yol|gok|onizleme.png]

asfalt_araba: 12 araç x 2 kare (sağlam, ezik), arkadan görünüş, 96x96.   asfalt_kuvet: Disket'in küveti, 5 kare (düz, sol, sağ, fren, hava).
asfalt_sey: yol kenarı ve hedefler, 12 kare 96x96.   asfalt_yol: malzeme, karışım, evrim, kaynaşma, son simgeleri, 27 kare 32x32.
asfalt_gok: ufuk şeridi 960x200, yana döner.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

ART = os.path.join(os.path.dirname(__file__), "..", "assets", "sprites", "w3")
INK = "#1b1430"
WHITE = "#fff6e4"
GOLD = "#ffc93a"
RED = "#e8434f"
GLASS = "#2c3f72"
TIRE = "#2a2438"


def rgb(c):
	return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))


def tone(c, v):
	"""v > 0 açar, v < 0 koyultur."""
	to = (255, 246, 228) if v > 0 else (27, 20, 48)
	return "#%02x%02x%02x" % tuple(int(a + (b - a) * abs(v)) for a, b in zip(rgb(c), to))


class Pen:
	"""48'lik tuvale çizer, 2 kat büyütür: her piksel aynı iri boyda."""

	def __init__(self, w=48, h=48):
		self.im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
		self.d = ImageDraw.Draw(self.im)

	def box(self, x, y, w, h, c, r=0, line=INK):
		area = (x, y, x + w - 1, y + h - 1)
		if r:
			self.d.rounded_rectangle(area, r, fill=c, outline=line)
		else:
			self.d.rectangle(area, fill=c, outline=line)

	def flat(self, x, y, w, h, c):
		self.d.rectangle((x, y, x + w - 1, y + h - 1), fill=c)

	def poly(self, dots, c, line=INK):
		self.d.polygon(dots, fill=c, outline=line)

	def ball(self, x, y, rx, ry, c, line=INK):
		self.d.ellipse((x - rx, y - ry, x + rx, y + ry), fill=c, outline=line)

	def line(self, dots, c, w=1):
		self.d.line(dots, fill=c, width=w)

	def eye(self, x, y, r=3, look=0):
		self.ball(x, y, r, r, WHITE)
		self.flat(x + look, y, max(1, r - 1), max(1, r - 1), INK)

	def out(self, k=2):
		return self.im.resize((self.im.width * k, self.im.height * k), 0)


def wheels(p, x0, x1, y, w=6, h=8):
	for x in (x0, x1 - w):
		p.box(x, y - h, w, h, TIRE, 1)
		p.flat(x + 1, y - h + 2, w - 2, 1, "#5a5272")
		p.flat(x + 1, y - 3, w - 2, 1, "#5a5272")


def shell(p, x, y, w, h, c, r=4):
	"""Işık soldan üstten: üst kenar açık, alt koyu."""
	p.box(x, y, w, h, c, r)
	p.flat(x + 3, y + 1, w - 6, 2, tone(c, .45))
	p.flat(x + 2, y + h - 4, w - 4, 3, tone(c, -.3))
	p.flat(x + 1, y + 4, 1, h - 9, tone(c, .3))


def lamps(p, x0, x1, y, c=RED):
	for x in (x0, x1 - 5):
		p.box(x, y, 5, 4, c)
		p.flat(x + 1, y + 1, 2, 1, WHITE)


def plate(p, x, y, words="SLOP"):
	p.box(x - 6, y, 13, 6, WHITE)
	for i in range(4):
		p.flat(x - 4 + i * 3, y + 2, 2, 2, INK)


def slop(p, x, y, c, r=6):
	"""Arabadaki sürücünün ensesi; bir gözü geriye bakıyor."""
	p.ball(x, y, r, r, c)
	p.flat(x - r + 2, y - r + 2, 3, 1, tone(c, .5))
	p.eye(x + 1, y, 2)


def car(n, p):
	if n == 0:  # bilgisayar faresi
		c = "#e9dfcf"
		p.line([(24, 30), (30, 24), (38, 26), (44, 18)], "#7a708c", 2)
		wheels(p, 8, 40, 46)
		p.box(9, 20, 30, 23, c, 10)
		p.flat(14, 22, 18, 2, WHITE)
		p.flat(12, 38, 24, 3, tone(c, -.3))
		p.line([(24, 20), (24, 30)], INK); p.line([(10, 30), (38, 30)], INK)
		p.box(22, 22, 5, 7, RED, 1)
		p.eye(16, 34, 3); p.eye(32, 34, 3)
	elif n == 1:  # tost makinesi
		c = "#ff8a3d"
		p.box(13, 9, 9, 14, "#d98f45", 2); p.box(26, 6, 9, 17, "#d98f45", 2)
		p.flat(15, 11, 5, 5, "#f4c98a"); p.flat(28, 8, 5, 5, "#f4c98a")
		p.eye(30, 13, 2)
		wheels(p, 7, 41, 46)
		shell(p, 7, 19, 34, 23, c, 5)
		p.flat(12, 21, 24, 3, INK)
		p.box(40, 24, 4, 7, "#3b3350")
		lamps(p, 10, 38, 33); plate(p, 24, 34)
	elif n == 2:  # taksi
		c = "#ffcf33"
		wheels(p, 5, 43, 46)
		p.poly([(11, 27), (15, 14), (33, 14), (37, 27)], c)
		p.poly([(14, 26), (17, 17), (31, 17), (34, 26)], GLASS)
		slop(p, 24, 22, "#8fe06a", 5)
		shell(p, 5, 25, 38, 17, c)
		for i in range(8):
			p.flat(7 + i * 4 + (0), 33 + (i % 2) * 2, 3, 2, INK)
		p.box(18, 8, 12, 6, WHITE, 1); p.flat(20, 10, 8, 2, INK)
		lamps(p, 7, 41, 28); plate(p, 24, 37)
	elif n == 3:  # kutudaki kedi
		c = "#c98f55"
		wheels(p, 8, 40, 46, 5, 7)
		p.poly([(13, 20), (13, 7), (19, 12), (29, 12), (35, 7), (35, 20)], "#ffb347")
		p.eye(19, 17, 3); p.eye(29, 17, 3); p.flat(23, 20, 3, 2, "#ff7fa0")
		p.poly([(4, 18), (12, 22), (12, 26), (2, 24)], tone(c, .2)); p.poly([(44, 18), (36, 22), (36, 26), (46, 24)], tone(c, .2))
		p.box(9, 22, 30, 20, c)
		p.flat(22, 23, 4, 18, tone(c, .35)); p.flat(10, 38, 28, 3, tone(c, -.3))
		p.box(12, 28, 8, 6, WHITE); p.flat(14, 30, 4, 1, INK)
	elif n == 4:  # minibüs, içi tıklım tıklım
		c = "#5fc7e8"
		wheels(p, 5, 43, 47, 7, 9)
		shell(p, 5, 5, 38, 37, c, 5)
		p.box(9, 11, 30, 14, GLASS, 2)
		for x, y, t in ((13, 19, "#ff8fa8"), (20, 17, "#9be36b"), (27, 19, "#ffb84a"), (34, 17, "#c79bff"), (24, 22, "#7de0d0")):
			slop(p, x, y, t, 4)
		p.box(7, 1, 34, 5, "#8a6a4a"); p.box(12, -2, 9, 5, "#e8626e", 1)
		p.line([(24, 26), (24, 41)], INK); lamps(p, 7, 41, 30); plate(p, 24, 36)
	elif n == 5:  # yüklenen tır
		c = "#8f7bea"
		wheels(p, 3, 45, 47, 8, 9); wheels(p, 12, 36, 47, 6, 8)
		p.box(2, 1, 44, 40, c, 2)
		p.flat(4, 2, 40, 2, tone(c, .5)); p.flat(4, 37, 40, 3, tone(c, -.3))
		p.box(6, 6, 36, 12, INK); p.flat(8, 8, 29, 8, "#7dff8a"); p.flat(8, 8, 29, 2, "#cfffd4"); p.flat(37, 8, 3, 8, "#3b3350")
		p.eye(15, 26, 4); p.eye(33, 26, 4); p.d.arc((17, 26, 31, 36), 15, 165, fill=INK)
		p.line([(24, 19), (24, 24)], INK); lamps(p, 4, 44, 35)
	elif n == 6:  # yarışçı
		c = "#ff4f6d"
		wheels(p, 1, 47, 46, 11, 13)
		p.box(6, 14, 36, 6, INK, 1); p.flat(7, 15, 34, 3, c)
		p.flat(12, 20, 2, 8, INK); p.flat(34, 20, 2, 8, INK)
		p.ball(24, 24, 7, 7, WHITE); p.flat(18, 22, 13, 3, "#2f7fe0")
		shell(p, 12, 27, 24, 14, c, 4)
		p.ball(24, 34, 5, 5, WHITE); p.flat(23, 31, 3, 6, INK)
		p.box(15, 40, 5, 4, "#ffb02e"); p.box(28, 40, 5, 4, "#ffb02e")
	elif n == 7:  # radar polisi
		c = "#3f63d8"
		wheels(p, 5, 43, 46)
		p.poly([(11, 27), (14, 14), (34, 14), (37, 27)], WHITE)
		p.poly([(14, 26), (17, 17), (31, 17), (34, 26)], GLASS)
		slop(p, 24, 22, "#ff9a86", 5)
		shell(p, 5, 25, 38, 17, c); p.flat(6, 31, 36, 4, WHITE)
		p.box(14, 9, 10, 6, RED, 1); p.box(24, 9, 10, 6, "#53c8ff", 1); p.flat(16, 10, 3, 2, WHITE); p.flat(26, 10, 3, 2, WHITE)
		lamps(p, 7, 41, 27); plate(p, 24, 36)
	elif n == 8:  # altın araba
		c = "#ffc22e"
		wheels(p, 5, 43, 46)
		p.poly([(10, 27), (15, 15), (33, 15), (38, 27)], tone(c, .3))
		p.poly([(14, 26), (17, 18), (31, 18), (34, 26)], "#7a4a10")
		p.poly([(16, 14), (15, 5), (20, 9), (24, 3), (28, 9), (33, 5), (32, 14)], "#ffe98a")
		shell(p, 5, 25, 38, 17, c); p.flat(9, 28, 12, 2, WHITE); p.flat(9, 31, 5, 1, WHITE)
		lamps(p, 7, 41, 34, "#ff7fb0"); plate(p, 24, 36)
	elif n == 9:  # balon araba
		c = "#ff7fc0"
		p.ball(24, 27, 19, 17, c); p.ball(24, 14, 11, 9, tone(c, .15))
		for x in (11, 37):
			p.ball(x, 41, 6, 5, tone(c, -.35))
		p.d.arc((10, 13, 30, 36), 190, 260, fill=WHITE, width=2)
		p.eye(18, 28, 4); p.eye(31, 28, 4); p.box(22, 43, 5, 4, c)
	elif n == 10:  # koni
		p.box(8, 40, 32, 6, "#e0662a", 1)
		p.poly([(14, 40), (22, 8), (26, 8), (34, 40)], "#ff8a3d")
		p.poly([(19, 21), (29, 21), (31, 29), (17, 29)], WHITE)
		p.eye(20, 34, 2); p.eye(28, 34, 2)
	else:  # hurda kamyonu: kasası açık ağız
		c = "#58b56a"
		wheels(p, 2, 46, 47, 9, 10)
		p.box(1, 10, 46, 32, c, 4); p.flat(4, 11, 40, 2, tone(c, .5)); p.flat(3, 37, 42, 4, tone(c, -.3))
		p.box(5, 15, 38, 19, "#4a1430", 3)
		for i in range(6):
			p.poly([(6 + i * 6, 16), (12 + i * 6, 16), (9 + i * 6, 21)], WHITE); p.poly([(6 + i * 6, 33), (12 + i * 6, 33), (9 + i * 6, 28)], WHITE)
		p.box(14, 25, 20, 6, "#ff6f8f", 2)
		p.eye(12, 7, 5); p.eye(36, 7, 5); lamps(p, 3, 45, 35)


def crushed(p):
	"""Ezik hali: aynı araba basılmış, camı çatlak, gözü yıldız."""
	im = p.im.crop(p.im.getbbox())
	im = im.resize((min(48, int(im.width * 1.12)), max(9, int(im.height * .42))), 0)
	q = Pen()
	x = (48 - im.width) // 2
	for i in range(0, im.width, 4):
		part = im.crop((i, 0, min(i + 4, im.width), im.height))
		q.im.paste(part, (x + i, 47 - im.height - (i // 4) % 2), part)
	for x, y in ((12, 26), (24, 21), (36, 26)):
		q.line([(x - 3, y), (x + 3, y)], GOLD); q.line([(x, y - 3), (x, y + 3)], GOLD)
	return q


def tub(n):
	"""Tekerlekli küvette Disket, arkadan."""
	p = Pen(64, 64)
	lean = {1: -4, 2: 4}.get(n, 0)
	down = 3 if n == 3 else -2 if n == 4 else 0
	c = "#f4efe6"
	for x in (7, 45):
		h = 14 if n != 4 else 16
		p.box(x, 60 - h + (4 if n == 4 else 0), 12, h, TIRE, 2)
		for y in range(3):
			p.flat(x + 2, 60 - h + 2 + y * 4 + (4 if n == 4 else 0), 8, 1, "#5a5272")
	# Disket: mavi gövde, kırmızı bandana, uçları savrulur
	bx, by = 32 + lean, 25 + down
	p.box(bx - 13, by - 13, 26, 24, "#4f8fe8", 2)
	p.flat(bx - 11, by - 12, 22, 2, "#9cc6ff"); p.flat(bx + 9, by - 9, 3, 18, "#3866b8")
	p.box(bx - 7, by - 2, 14, 11, "#d8dce8"); p.flat(bx - 4, by + 1, 4, 6, "#4a5270")
	p.box(bx - 14, by - 10, 28, 6, RED); p.flat(bx - 12, by - 9, 24, 1, "#ff9a9a")
	p.poly([(bx - 13, by - 9), (bx - 24 - lean, by - 14 + down), (bx - 22 - lean, by - 7)], RED)
	p.poly([(bx - 13, by - 6), (bx - 23 - lean, by - 2 + down), (bx - 18, by - 1)], "#b52a3c")
	# eller direksiyonda / havada
	for side in (-1, 1):
		y = by - 14 if n == 4 else by + 6
		p.ball(bx + side * (19 if n != 4 else 17), y, 4, 4, WHITE)
	# köpük
	for x, r in ((13, 5), (20, 6), (28, 5), (37, 6), (45, 5), (51, 4)):
		p.ball(x + lean / 2, 38 + down, r, r - 1, WHITE, "#b9d8ef")
	p.box(5, 38 + down, 54, 17, c, 7); p.flat(9, 39 + down, 46, 2, "#ffffff"); p.flat(9, 50 + down, 46, 3, "#c5bccb")
	p.box(3, 36 + down, 58, 5, "#ffffff", 2)
	p.box(27, 44 + down, 11, 7, GOLD); p.flat(29, 46 + down, 7, 1, INK); p.flat(29, 48 + down, 5, 1, INK)
	light = "#ff5060" if n == 3 else "#a83548"
	for x in (9, 49):
		p.box(x, 43 + down, 7, 5, light, 1); p.flat(x + 1, 44 + down, 3, 1, WHITE if n == 3 else "#e88090")
	p.box(41, 52 + down, 6, 5, "#8a8298", 1)
	return p


def thing(n):
	p = Pen()
	if n == 0:  # kablo palmiye
		p.line([(24, 47), (22, 34), (25, 22), (24, 14)], INK, 6); p.line([(24, 47), (22, 34), (25, 22), (24, 14)], "#8a5a86", 4)
		for a in (-2.7, -2.1, -1.4, -.8, -.3, .15):
			x, y = 24 + math.cos(a) * 17, 13 + math.sin(a) * 11
			p.line([(24, 14), ((24 + x) / 2, (14 + y) / 2 - 4), (x, y + 4)], INK, 5); p.line([(24, 14), ((24 + x) / 2, (14 + y) / 2 - 4), (x, y + 4)], "#3fc98a", 3)
			p.box(int(x) - 2, int(y) + 3, 5, 5, "#d8dce8")
	elif n == 1:  # monitör
		p.flat(20, 34, 8, 9, "#6a6280"); p.box(12, 42, 24, 5, "#8a8298", 1); p.box(3, 8, 42, 28, "#cfc6b4", 3); p.box(7, 12, 34, 20, "#1f4a6e", 1)
		p.eye(17, 20, 4); p.eye(31, 20, 4); p.line([(18, 28), (30, 28)], WHITE)
	elif n == 2:  # viraj oku
		p.flat(10, 30, 3, 17, INK); p.flat(35, 30, 3, 17, INK); p.box(2, 10, 44, 22, RED, 2)
		for x in (8, 20, 32):
			p.poly([(x, 14), (x + 6, 21), (x, 28), (x + 4, 28), (x + 10, 21), (x + 4, 14)], WHITE, WHITE)
	elif n == 3:  # çöp kutusu
		p.poly([(10, 16), (38, 16), (34, 46), (14, 46)], "#9ab0c8"); p.box(7, 11, 34, 6, "#c5d4e4", 2); p.box(19, 7, 10, 5, "#c5d4e4", 1); p.eye(19, 26, 3); p.eye(30, 26, 3); p.box(20, 33, 9, 5, "#4a1430", 2)
	elif n == 4:  # hız sınırı
		p.flat(22, 28, 4, 19, "#8a8298"); p.ball(24, 16, 15, 15, WHITE); p.d.ellipse((9, 1, 39, 31), outline=RED, width=4); p.box(17, 11, 5, 11, INK); p.box(26, 11, 5, 11, INK); p.flat(18, 13, 2, 7, WHITE); p.flat(27, 13, 3, 7, WHITE)
	elif n == 5:  # seyirci slop'lar
		for x, y, c in ((9, 30, "#ff8fa8"), (39, 31, "#9be36b"), (24, 24, "#ffb84a")):
			p.box(x - 8, y - 8, 17, 47 - y + 8, c, 7); p.eye(x - 3, y, 3); p.eye(x + 4, y, 3); p.box(x - 3, y + 6, 7, 4, "#4a1430", 1)
			p.line([(x - 8, y + 6), (x - 11, y - 9)], INK, 3); p.line([(x + 8, y + 6), (x + 11, y - 9)], INK, 3)
	elif n == 6:  # zeplin
		p.ball(24, 20, 23, 14, "#ff9f4a"); p.d.arc((2, 7, 44, 32), 190, 300, fill="#ffe0a8", width=2); p.poly([(40, 12), (47, 4), (47, 34), (40, 27)], RED)
		p.box(16, 32, 15, 7, "#8a5a3a", 2); p.eye(13, 19, 4); p.eye(24, 19, 4); p.box(14, 25, 9, 4, "#4a1430", 1)
	elif n == 7:  # donmuş küp
		p.poly([(6, 14), (20, 6), (43, 12), (43, 38), (29, 46), (6, 40)], "#9fe6ff"); p.line([(6, 14), (29, 20), (43, 12)], WHITE, 2); p.line([(29, 20), (29, 45)], WHITE, 2); p.flat(10, 20, 3, 9, WHITE); p.eye(18, 30, 3); p.eye(36, 28, 2)
	elif n == 8:  # hurda balyası
		rng = random.Random(4)
		p.box(6, 12, 36, 34, "#8a8298", 2)
		for i in range(26):
			x, y = rng.randint(8, 34), rng.randint(14, 40); p.box(x, y, rng.randint(4, 8), rng.randint(3, 6), rng.choice(["#ff8a3d", "#ffcf33", "#5fc7e8", "#ff4f6d", "#9be36b", "#5a5272"]))
		p.eye(16, 24, 4); p.eye(31, 26, 4)
	elif n == 9:  # zift topu
		p.ball(24, 25, 21, 20, "#4c2f78"); p.d.arc((8, 8, 36, 36), 190, 270, fill="#a583e0", width=3)
		for x, y, c in ((12, 34, "#ffcf33"), (34, 14, "#ff4f6d"), (37, 32, "#5fc7e8")):
			p.box(x - 5, y - 3, 10, 6, c, 1)
		p.eye(19, 23, 4); p.eye(30, 23, 4)
	elif n == 10:  # yanardağ ağzı
		p.poly([(2, 46), (15, 22), (33, 22), (46, 46)], "#5a3a55"); p.poly([(14, 24), (18, 21), (30, 21), (34, 24), (31, 34), (27, 27), (23, 38), (19, 27)], "#ff7a2a"); p.poly([(18, 21), (15, 7), (22, 13), (25, 2), (29, 13), (35, 8), (30, 21)], GOLD)
	else:  # taç: birinci
		p.poly([(6, 40), (3, 14), (14, 25), (24, 7), (34, 25), (45, 14), (42, 40)], GOLD); p.flat(8, 34, 32, 3, "#ffe98a"); p.ball(24, 30, 4, 4, RED)
	return p


MATS = {"lastik": "#ff6fb0", "buz": "#6fe0ff", "zift": "#9a6cf0", "turbo": "#ffc52e"}
ORDER = list(MATS)
PAIRS = [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]


def patch(p, x, y, m, s=1.0):
	"""Malzemenin küçük işareti."""
	c = MATS[ORDER[m]]
	r = 6 * s
	if m == 0:
		p.line([(x - r, y + r), (x + r, y + r * .5), (x - r, y), (x + r, y - r * .5), (x - r, y - r)], INK, 4); p.line([(x - r, y + r), (x + r, y + r * .5), (x - r, y), (x + r, y - r * .5), (x - r, y - r)], c, 2)
	elif m == 1:
		for i in range(3):
			a = i * math.pi / 3 + .5; dots = [(x + math.cos(a) * r, y + math.sin(a) * r), (x - math.cos(a) * r, y - math.sin(a) * r)]; p.line(dots, INK, 4)
		for i in range(3):
			a = i * math.pi / 3 + .5; p.line([(x + math.cos(a) * r, y + math.sin(a) * r), (x - math.cos(a) * r, y - math.sin(a) * r)], tone(c, .3), 2)
	elif m == 2:
		p.ball(x, y + r * .2, r, r * .8, c); p.ball(x - r * .3, y - r * .1, 1, 1, WHITE, WHITE); p.box(int(x + r * .3), int(y + r * .5), 3, int(r * .8) + 1, c)
	else:
		for k in (-.55, .35):
			p.poly([(x - r, y + (k + .55) * r), (x, y + (k - .45) * r), (x + r, y + (k + .55) * r), (x, y + (k + .1) * r)], c)


def sign(n):
	p = Pen(32, 32)
	if n < 4:
		c = MATS[ORDER[n]]
		p.box(2, 6, 28, 20, c, 3); p.flat(5, 7, 22, 2, tone(c, .5)); p.flat(4, 22, 24, 3, tone(c, -.35)); patch(p, 16, 15, n)
	elif n < 8:  # çift
		c = MATS[ORDER[n - 4]]
		for y in (3, 15):
			p.box(3, y, 26, 14, c, 3); p.flat(6, y + 1, 20, 1, tone(c, .5))
		patch(p, 16, 10, n - 4, .7); patch(p, 16, 22, n - 4, .7)
	elif n < 14 or 18 <= n < 24:  # karışım; kaynaşmış hali taçlı kemer
		a, b = PAIRS[n - 8 if n < 14 else n - 18]
		ca, cb = MATS[ORDER[a]], MATS[ORDER[b]]
		if n < 14:
			p.poly([(2, 27), (8, 8), (14, 27)], ca); p.poly([(18, 27), (24, 8), (30, 27)], cb); p.poly([(10, 27), (16, 3), (22, 27)], tone(ca, .4)); patch(p, 7, 21, a, .5); patch(p, 25, 21, b, .5)
		else:
			p.box(1, 1, 30, 30, "#fff0c0", 4, GOLD); p.d.arc((4, 6, 27, 34), 180, 360, fill=INK, width=7); p.d.arc((5, 7, 26, 34), 180, 270, fill=ca, width=5); p.d.arc((5, 7, 26, 34), 270, 360, fill=cb, width=5); patch(p, 11, 24, a, .6); patch(p, 21, 24, b, .6)
	elif n < 18:  # evrim
		m = n - 14
		c = MATS[ORDER[m]]
		p.poly([(16 + math.cos(i * math.pi / 8) * (15 if i % 2 else 11), 16 + math.sin(i * math.pi / 8) * (15 if i % 2 else 11)) for i in range(16)], GOLD); p.ball(16, 16, 10, 10, c); patch(p, 16, 16, m, 1.0)
	else:  # son
		p.ball(16, 16, 15, 15, "#2d2050"); p.d.arc((1, 1, 31, 31), 0, 360, fill=GOLD, width=2)
		if n == 24:  # rulo
			for i, c in enumerate(MATS.values()):
				p.d.arc((5 + i * 3, 5 + i * 3, 27 - i * 3, 27 - i * 3), 30, 350, fill=c, width=2)
			p.flat(15, 24, 13, 3, "#6a6280")
		elif n == 25:  # halka
			p.d.arc((7, 5, 25, 23), 0, 360, fill="#ff6fb0", width=4); p.line([(4, 24), (28, 24)], "#6fe0ff", 3); p.box(13, 6, 7, 4, GOLD)
		else:  # hapşırık
			p.ball(12, 17, 6, 6, "#ff9a86"); p.eye(11, 15, 2)
			for a in (-.5, 0, .5):
				p.line([(18, 17), (18 + math.cos(a) * 10, 17 + math.sin(a) * 10)], WHITE, 2)
	return p


def sky():
	"""Akşam ufku: çizgili güneş, klasör dağlar, tarama çizgileri. Yanları birleşir."""
	rng = random.Random(10)
	w, h = 480, 100
	im = Image.new("RGBA", (w, h))
	d = ImageDraw.Draw(im)
	bands = ["#2a1a5e", "#3c1f74", "#5a2688", "#842e92", "#b23a8c", "#dc4f7e", "#f57468", "#ff9c5c", "#ffc46a"]
	for y in range(h):
		k = y / h * (len(bands) - 1); i = int(k)
		for x in range(w):
			im.putpixel((x, y), rgb(bands[min(len(bands) - 1, i + (1 if (k - i) * 4 > [[0.5, 2.5], [3.5, 1.5]][y % 2][x % 2] else 0))]) + (255,))
	for _ in range(60):
		im.putpixel((rng.randrange(w), rng.randrange(30)), rgb(WHITE) + (255,))
	cx, cy, r = 240, 66, 34
	for y in range(cy - r, cy + r):
		if y > cy - 8 and (y - cy + 8) % 7 < (y - cy + 10) // 9 + 1:
			continue
		half = int(math.sqrt(max(0, r * r - (y - cy) ** 2)))
		k = (y - cy + r) / (2 * r)
		d.line((cx - half, y, cx + half, y), fill=["#fff0a0", "#ffe070", "#ffc052", "#ff9a50", "#ff7060"][min(4, int(k * 5))])
	for x, y in ((60, 34), (150, 22), (330, 28), (420, 40)):
		for i in range(4):
			a = rng.randint(14, 34); ox = rng.randint(-14, 14); d.rounded_rectangle((x + ox - a // 2, y + i * 3, x + ox + a // 2, y + i * 3 + 3), 1, fill="#ff8f9c" if i > 1 else "#ffb8a8")
	for layer, (c, base, low, high) in enumerate((("#6a2f86", 88, 16, 34), ("#43216a", 95, 10, 24))):
		x = -10
		while x < w:
			a, b = rng.randint(34, 62), rng.randint(low, high)
			if x + a > w - 4:
				a = w - x + 6
			top = base - b
			for ox in (0, -w, w):
				d.polygon([(x + ox, h), (x + ox, top + 5), (x + ox + 3, top), (x + ox + a // 3, top), (x + ox + a // 3 + 4, top + 5), (x + ox + a, top + 5), (x + ox + a, h)], fill=c)
				d.line([(x + ox, top + 5), (x + ox + 3, top), (x + ox + a // 3, top), (x + ox + a // 3 + 4, top + 5), (x + ox + a, top + 5)], fill=tone(c, .35))
				if layer and rng.random() < .8:
					for _ in range(5):
						d.point((x + ox + rng.randint(4, a - 2), top + rng.randint(9, b + 4)), fill=GOLD)
			x += a - 6
	return im.resize((w * 2, h * 2), 0)


def strip(frames, name):
	w, h = frames[0].size
	page = Image.new("RGBA", (w * len(frames), h))
	for i, im in enumerate(frames):
		page.paste(im, (i * w, 0))
	page.save(os.path.join(ART, name + ".png"))
	print(name, len(frames), page.size)
	return page


def main():
	want = sys.argv[1:] or ["araba", "kuvet", "sey", "yol", "gok"]
	pages = []
	if "araba" in want:
		frames = []
		for n in range(12):
			p = Pen(); car(n, p); frames += [p.out(), crushed(p).out()]
		pages.append(strip(frames, "asfalt_araba"))
	if "kuvet" in want:
		pages.append(strip([tub(n).out() for n in range(5)], "asfalt_kuvet"))
	if "sey" in want:
		pages.append(strip([thing(n).out() for n in range(12)], "asfalt_sey"))
	if "yol" in want:
		pages.append(strip([sign(n).out(1) for n in range(27)], "asfalt_yol"))
	if "gok" in want:
		pages.append(strip([sky()], "asfalt_gok"))
	for name in want:
		if name.endswith(".png"):
			sheet = Image.new("RGB", (1200, sum(p.height * (1 if p.width > 1200 else 1) + (p.height if p.width > 1200 else 0) for p in pages) + 60), "#6b6f8c")
			y = 0
			for p in pages:
				for x in range(0, p.width, 1200 - 1200 % (96 if p.height == 96 else 1)):
					part = p.crop((x, 0, min(p.width, x + 1200 - 1200 % (96 if p.height == 96 else 1)), p.height)); sheet.paste(part, (0, y), part); y += p.height + 4
			sheet.save(name)


main()
