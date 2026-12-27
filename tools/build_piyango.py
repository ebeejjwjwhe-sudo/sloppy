"""Piyango'nun kâğıtları ve kaynaşmış çivileri • python -X utf8 tools/build_piyango.py [önizleme.png]

piyango_kagit: 4 takım kâğıdı, 7 el, 4 bağ. piyango_civi: 12 evrim, 6 kaynaşma, 3 son.
Sıra w3_piyango_el.gd içindeki sırayla aynıdır. Üretimden sonra Godot --import.
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ART = Path(__file__).resolve().parents[1] / "assets/sprites/w3"
N = 30
INK = "#1b1226"
WHITE = "#fff9ea"
GOLD = "#ffc83a"
SUITS = {"karo": "#ffb52e", "kupa": "#ff6f96", "sinek": "#5fd46a", "maca": "#8f9dff"}
GLYPH = {
	"karo": ["...#...", "..###..", ".#####.", "#######", ".#####.", "..###..", "...#..."],
	"kupa": [".##.##.", "#######", "#######", "#######", ".#####.", "..###..", "...#..."],
	"sinek": ["..###..", "..###..", "##.#.##", "#######", "##.#.##", "...#...", "..###.."],
	"maca": ["...#...", "..###..", ".#####.", "#######", "#######", "##.#.##", "..###.."],
}
KEYS = list(SUITS)


def rgb(c):
	return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))


def mix(a, b, t):
	a, b = rgb(a), rgb(b)
	return "#%02x%02x%02x" % tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def dark(c, t=.35):
	return mix(c, INK, t)


def lite(c, t=.45):
	return mix(c, "#ffffff", t)


class Pad:
	def __init__(self):
		self.im = Image.new("RGBA", (N, N))
		self.d = ImageDraw.Draw(self.im)

	def disc(self, x, y, r, c):
		self.d.ellipse((x - r, y - r, x + r, y + r), fill=c)

	def rect(self, x, y, w, h, c):
		self.d.rectangle((x, y, x + w - 1, y + h - 1), fill=c)

	def poly(self, dots, c):
		self.d.polygon(dots, fill=c)

	def inked(self, dots, c):
		self.d.polygon(dots, fill=c, outline=INK)

	def line(self, dots, c, w=1):
		self.d.line(dots, fill=c, width=w)

	def glyph(self, suit, x, y, c=None, back=None):
		for row, bits in enumerate(GLYPH[suit]):
			for col, bit in enumerate(bits):
				if bit == "#":
					if back:
						self.rect(x + col - 1, y + row - 1, 3, 3, back)
		for row, bits in enumerate(GLYPH[suit]):
			for col, bit in enumerate(bits):
				if bit == "#":
					self.im.putpixel((x + col, y + row), rgb(c or SUITS[suit]) + (255,))

	def ball(self, c, r=11, x=15, y=15):
		self.disc(x, y, r + 1.5, INK)
		self.disc(x, y, r, dark(c, .3))
		self.disc(x - 1, y - 1, r - 1.5, c)
		self.disc(x - r * .4, y - r * .5, r * .22, lite(c, .7))

	def half(self, a, b, r=11):
		"""İki takımın rengi yan yana: kaynaşmış çivinin gövdesi."""
		self.disc(15, 15, r + 2.5, INK)
		self.disc(15, 15, r + 1, GOLD)
		self.disc(15, 15, r - .5, INK)
		box = (15 - r + 1.5, 15 - r + 1.5, 15 + r - 1.5, 15 + r - 1.5)
		self.d.pieslice(box, 110, 290, fill=SUITS[a])
		self.d.pieslice(box, 290, 470, fill=SUITS[b])

	def crown(self):
		"""Evrimleşen çivinin tacı."""
		dots = [(9, 7), (8, 1), (12, 3), (15, 0), (18, 3), (22, 1), (21, 7)]
		self.inked(dots, GOLD)
		self.rect(10, 5, 11, 1, lite(GOLD, .6))

	def eyes(self, x, y, gap=6, c=WHITE):
		for side in (0, gap):
			self.rect(x + side, y, 3, 4, c)
			self.rect(x + side + 1, y + 1, 2, 2, INK)


def card(suit):
	p = Pad()
	p.rect(6, 2, 18, 26, INK)
	p.rect(7, 3, 16, 24, WHITE)
	p.rect(7, 24, 16, 3, "#d9cbb4")
	big = Pad()
	big.glyph(suit, 0, 0, dark(SUITS[suit], .15))
	im = big.im.crop((0, 0, 7, 7)).resize((14, 14), 0)
	p.im.alpha_composite(im, (8, 8))
	p.rect(8, 4, 2, 2, SUITS[suit])
	p.rect(20, 23, 2, 2, SUITS[suit])
	return p.im


def hand(suits):
	"""Yelpaze gibi açılmış küçük kâğıtlar."""
	im = Image.new("RGBA", (N, N))
	n = len(suits)
	for i, suit in enumerate(suits):
		p = Image.new("RGBA", (11, 15))
		d = ImageDraw.Draw(p)
		d.rectangle((0, 0, 10, 14), fill=INK)
		d.rectangle((1, 1, 9, 13), fill=WHITE)
		g = Pad()
		g.glyph(suit, 0, 0, dark(SUITS[suit], .12))
		p.alpha_composite(g.im.crop((0, 0, 7, 7)), (2, 2))
		d.rectangle((2, 11, 8, 12), fill=SUITS[suit])
		x = round(15 - 5.5 + (i - (n - 1) / 2) * (18 / max(n - 1, 1) if n > 2 else 11))
		y = round(8 + abs(i - (n - 1) / 2) * 2.2)
		im.alpha_composite(p, (max(0, min(19, x)), min(15, y)))
	return im


def bond(suit):
	p = Pad()
	p.line([(7, 20), (23, 10)], INK, 7)
	p.line([(7, 20), (23, 10)], SUITS[suit], 3)
	for x, y in ((7, 20), (23, 10)):
		p.disc(x, y, 6.5, INK)
		p.disc(x, y, 5.2, "#4a3560")
		p.glyph(suit, x - 3, y - 3)
	return p.im


def evolved(kind):
	tint = {"cogal": "#7ee05a", "patlak": "#ff7a3c", "koyun": "#e8f2ff", "obur": "#58c25a", "kumar": "#c77dff", "durtuk": "#ff9ab0",
		"sayan": "#ffd23f", "mavi": "#3f7bff", "zipzip": "#3fd8c8", "simsek": "#ffe95a", "altin": "#ffc21f", "kedi": "#ffb03a"}[kind]
	p = Pad()
	if kind == "cogal":  # fotokopi makinesi
		p.rect(3, 10, 24, 17, INK); p.rect(4, 11, 22, 15, "#c9d2e8"); p.rect(4, 21, 22, 5, "#8f9bbd")
		p.rect(6, 13, 12, 5, INK); p.rect(7, 14, 10, 3, tint)
		p.rect(20, 13, 4, 2, "#e2483d"); p.rect(20, 16, 4, 2, tint)
		p.rect(8, 20, 14, 9, INK); p.rect(9, 21, 12, 7, WHITE); p.rect(11, 23, 8, 1, INK); p.rect(11, 25, 6, 1, INK)
	elif kind == "patlak":  # üç bomba
		for x, y in ((9, 19), (21, 19), (15, 14)):
			p.disc(x, y, 6.5, INK); p.disc(x, y, 5.2, dark(tint, .15)); p.disc(x - 2, y - 2, 1.4, lite(tint, .7))
			p.line([(x, y - 6), (x + 2, y - 9)], INK, 2); p.rect(x + 2, y - 11, 2, 2, GOLD)
	elif kind == "koyun":  # sürü başı
		puffs = [(6, 15), (6, 21), (11, 25), (19, 25), (24, 21), (24, 15), (19, 11), (11, 11)]
		for x, y in puffs + [(15, 18)]:
			p.disc(x, y, 5.6 if (x, y) != (15, 18) else 9, INK)
		p.disc(15, 18, 8.5, tint)
		for x, y in puffs:
			p.disc(x, y, 4.2, tint); p.rect(x - 2, y - 2, 2, 1, WHITE); p.rect(x, y + 2, 3, 1, "#b9c6dc")
		p.disc(15, 19, 6.2, INK); p.disc(15, 19, 5, "#5b4a6e"); p.eyes(11, 17, 5); p.rect(13, 22, 4, 1, "#ff9ab0")
	elif kind == "obur":  # dipsiz mide
		p.ball(tint, 12); p.disc(15, 17, 8, INK); p.disc(15, 17, 5.5, "#5a1838"); p.disc(15, 17, 3, "#0a0510")
		for i in range(8):
			a = i * math.tau / 8
			p.rect(round(15 + math.cos(a) * 6.6) - 1, round(17 + math.sin(a) * 6.6) - 1, 2, 2, WHITE)
	elif kind == "kumar":  # hileli zar
		p.inked([(15, 6), (26, 12), (15, 18), (4, 12)], WHITE)
		p.inked([(4, 12), (15, 18), (15, 29), (4, 23)], tint)
		p.inked([(26, 12), (15, 18), (15, 29), (26, 23)], dark(tint, .3))
		for x, y in ((11, 11), (15, 9), (19, 11), (15, 13)):
			p.rect(x, y, 2, 2, "#e2483d")
		for x, y in ((6, 16), (9, 20), (12, 23)):
			p.rect(x, y, 2, 3, WHITE)
		for x, y in ((18, 23), (21, 20), (23, 16)):
			p.rect(x, y, 2, 3, WHITE)
	elif kind == "durtuk":  # deprem düğmesi
		p.rect(3, 19, 24, 9, INK); p.rect(4, 20, 22, 7, "#5b6484")
		for i in range(4):
			p.poly([(4 + i * 6, 26), (7 + i * 6, 20), (10 + i * 6, 20), (7 + i * 6, 26)], GOLD)
		p.d.pieslice((5, 7, 25, 30), 180, 360, fill=INK); p.d.pieslice((7, 9, 23, 28), 180, 360, fill="#e2483d")
		p.rect(9, 12, 5, 2, "#ffb0a0")
	elif kind == "sayan":  # para makinesi
		p.rect(4, 9, 22, 13, INK); p.rect(5, 10, 20, 11, "#3a7a54"); p.rect(7, 12, 16, 4, INK); p.rect(8, 13, 14, 2, "#7dff8a")
		for i in range(3):
			p.rect(6 + i * 2, 20 + i * 3, 18 - i * 4 + 0, 4, INK); p.rect(7 + i * 2, 21 + i * 3, 16 - i * 4, 2, "#9be8a0")
	elif kind == "mavi":  # sonsuz döngü
		p.ball(tint, 12)
		for side in (9.5, 20.5):
			p.d.ellipse((side - 5, 11, side + 5, 21), outline=WHITE, width=2)
		p.poly([(14, 8), (19, 11), (14, 14)], GOLD)
	elif kind == "zipzip":  # trambolin
		p.rect(3, 13, 24, 5, INK); p.rect(4, 14, 22, 3, tint); p.rect(4, 14, 22, 1, lite(tint))
		for x in (7, 14, 21):
			p.line([(x, 18), (x + 3, 21), (x, 24), (x + 3, 27)], INK, 3); p.line([(x, 18), (x + 3, 21), (x, 24), (x + 3, 27)], "#d5dcf0", 1)
		p.rect(3, 27, 24, 2, INK); p.poly([(15, 7), (20, 12), (10, 12)], WHITE)
	elif kind == "simsek":  # trafo
		p.rect(5, 9, 20, 19, INK); p.rect(6, 10, 18, 17, "#7d88a8"); p.rect(6, 24, 18, 3, "#5b6484")
		p.poly([(16, 11), (9, 19), (14, 19), (12, 26), (21, 17), (16, 17), (19, 11)], INK)
		p.poly([(16, 12), (11, 18), (15, 18), (13, 24), (19, 18), (15, 18), (18, 12)], tint)
	elif kind == "altin":  # külçe
		for x, y in ((3, 19), (15, 19), (9, 11)):
			p.inked([(x + 2, y), (x + 10, y), (x + 12, y + 8), (x, y + 8)], tint)
			p.rect(x + 3, y + 2, 6, 1, "#fffbe0"); p.rect(x + 2, y + 6, 9, 1, dark(tint))
	else:  # altı kollu pati
		for i in range(6):
			a = math.pi * (.08 + i / 5 * .84) + math.pi
			x, y = 15 + math.cos(a) * 11, 19 + math.sin(a) * 9
			p.line([(15, 20), (x, y)], INK, 5); p.line([(15, 20), (x, y)], tint, 3)
			p.disc(x, y, 2.6, INK); p.disc(x, y, 1.7, WHITE)
		p.disc(15, 20, 8, INK); p.disc(15, 20, 6.6, tint)
		p.poly([(9, 15), (9, 10), (13, 14)], tint); p.poly([(21, 15), (21, 10), (17, 14)], tint)
		p.eyes(11, 18, 5); p.rect(14, 23, 2, 1, "#e2483d")
	p.crown()
	return p.im


def fused(a, b):
	p = Pad()
	p.half(a, b, 12)
	key = a + "+" + b
	if key == "karo+kupa":  # yumurtlayan koyun
		for x, y, r in ((10, 13, 5), (19, 13, 5), (15, 11, 6)):
			p.disc(x, y, r + 1, INK)
		for x, y, r in ((10, 13, 5), (19, 13, 5), (15, 11, 6)):
			p.disc(x, y, r, WHITE)
		p.disc(15, 13, 3.6, "#5b4a6e"); p.eyes(12, 11, 4)
		p.d.ellipse((11, 18, 19, 27), fill=INK); p.d.ellipse((12, 19, 18, 26), fill=GOLD); p.rect(13, 21, 2, 2, WHITE)
	elif key == "karo+sinek":  # çarkıfelek
		for i in range(8):
			p.d.pieslice((5, 5, 25, 25), i * 45, i * 45 + 45, fill=[GOLD, "#e2483d", "#5fd46a", "#4a9be0"][i % 4])
		p.d.ellipse((5, 5, 25, 25), outline=INK); p.disc(15, 15, 3.4, INK); p.disc(15, 15, 2, WHITE)
		p.inked([(12, 1), (18, 1), (15, 7)], WHITE)
	elif key == "karo+maca":  # soygun kasası
		p.rect(6, 7, 18, 17, INK); p.rect(7, 8, 16, 15, "#7d88a8"); p.disc(15, 15, 5.4, INK); p.disc(15, 15, 4, "#c9d2e8")
		p.rect(14, 11, 2, 9, INK); p.rect(11, 14, 9, 2, INK)
		p.line([(21, 9), (25, 4)], INK, 2); p.disc(25, 4, 2, "#ff7a3c")
	elif key == "kupa+sinek":  # tavşan deliği
		p.d.ellipse((5, 14, 25, 26), fill=INK); p.d.ellipse((7, 16, 23, 24), fill="#2b1040")
		for x in (11, 17):
			p.rect(x - 1, 3, 4, 13, INK); p.rect(x, 4, 2, 12, WHITE); p.rect(x, 6, 1, 8, "#ff9ab0")
		p.disc(15, 18, 5.4, INK); p.disc(15, 18, 4.2, WHITE); p.eyes(11, 16, 5)
	elif key == "kupa+maca":  # bombacı kedi
		p.poly([(7, 13), (7, 5), (13, 9)], INK); p.poly([(23, 13), (23, 5), (17, 9)], INK)
		p.disc(15, 14, 8, INK); p.disc(15, 14, 6.6, "#ffb03a"); p.poly([(8, 12), (8, 7), (12, 10)], "#ffb03a"); p.poly([(22, 12), (22, 7), (18, 10)], "#ffb03a")
		p.eyes(10, 12, 7); p.disc(15, 23, 5, INK); p.disc(15, 23, 3.7, "#4a3560"); p.rect(18, 17, 2, 2, "#ff7a3c")
	else:  # langırt kolu
		p.line([(8, 20), (23, 11)], INK, 9); p.disc(8, 20, 5.6, INK); p.line([(8, 20), (23, 11)], WHITE, 6); p.disc(8, 20, 4.2, "#e2483d")
		p.disc(8, 20, 1.6, WHITE); p.line([(11, 17), (22, 10)], "#ff9a86", 1)
		p.disc(20, 5, 3.4, INK); p.disc(20, 5, 2.2, "#c9d2e8")
	return p.im


def last(kind):
	p = Pad()
	if kind == "joker":
		p.rect(5, 1, 20, 28, INK); p.rect(6, 2, 18, 26, WHITE)
		p.inked([(8, 14), (6, 5), (12, 9), (15, 3), (18, 9), (24, 5), (22, 14)], "#8a4bd0")
		p.poly([(12, 9), (15, 3), (18, 9), (15, 13)], "#5fd46a")
		for x, y, c in ((6, 5, "ffb52e"), (15, 3, "ff6f96"), (23, 5, "8f9dff")):
			p.disc(x, y, 1.8, "#" + c)
		p.disc(15, 18, 6.4, INK); p.disc(15, 18, 5.2, "#ffd9b8"); p.eyes(11, 16, 5)
		p.line([(11, 21), (13, 23), (17, 23), (19, 21)], "#e2483d", 2)
		for i, suit in enumerate(KEYS):
			p.rect(7 + i * 4, 26, 3, 2, SUITS[suit])
	elif kind == "kalp":
		p.disc(15, 15, 14, INK); p.disc(15, 15, 12.6, "#7d88a8")
		for i in range(8):
			a = i * math.tau / 8
			p.disc(15 + math.cos(a) * 11.2, 15 + math.sin(a) * 11.2, 1.3, GOLD)
		p.disc(11, 12, 5.6, INK); p.disc(19, 12, 5.6, INK); p.poly([(5, 14), (25, 14), (15, 26)], INK)
		p.disc(11, 12, 4.3, "#ff4f7a"); p.disc(19, 12, 4.3, "#ff4f7a"); p.poly([(7, 14), (23, 14), (15, 23)], "#ff4f7a")
		p.disc(10, 10, 1.5, "#ffd0dc")
		p.line([(6, 15), (11, 15), (13, 11), (16, 19), (18, 15), (24, 15)], WHITE, 1)
	else:
		for i, c in enumerate(["#8a4bd0", "#c77dff", "#ffb03a"]):
			r = 14 - i * 1.6
			p.d.ellipse((15 - r, 15 - r * .62, 15 + r, 15 + r * .62), outline=c, width=2)
		p.disc(15, 15, 8.4, "#ffcf7a"); p.disc(15, 15, 7.2, "#0a0510")
		p.line([(2, 17), (28, 13)], "#fff0c0", 1)
		p.disc(24, 7, 1.6, WHITE); p.disc(5, 22, 1.6, WHITE)
	return p.im


def strip(frames, name):
	page = Image.new("RGBA", (N * len(frames), N))
	for i, im in enumerate(frames):
		page.paste(im, (i * N, 0))
	page.save(ART / (name + ".png"))
	return page


K, U, S, M = KEYS
HANDS = [[K, K], [K, K, M, M], [U, U, U], [K, U, S, M], [S, S, S, U, U], [M, M, M, M], [K, K, K, K, K]]
EVOS = ["cogal", "patlak", "koyun", "obur", "kumar", "durtuk", "sayan", "mavi", "zipzip", "simsek", "altin", "kedi"]
PAIRS = [(K, U), (K, S), (K, M), (U, S), (U, M), (S, M)]

if __name__ == "__main__":
	one = strip([card(s) for s in KEYS] + [hand(h) for h in HANDS] + [bond(s) for s in KEYS], "piyango_kagit")
	two = strip([evolved(k) for k in EVOS] + [fused(*p) for p in PAIRS] + [last(k) for k in ("joker", "kalp", "delik")], "piyango_civi")
	if len(sys.argv) > 1:
		both = Image.new("RGBA", (two.width, N * 2), "#2a1838")
		both.alpha_composite(one, (0, 0))
		both.alpha_composite(two, (0, N))
		half = both.width // 2
		out = Image.new("RGBA", (half + 15, N * 4), "#2a1838")
		out.paste(both.crop((0, 0, half + 15, N * 2)), (0, 0))
		out.paste(both.crop((half + 15, 0, both.width, N * 2)), (0, N * 2))
		out.resize((out.width * 5, out.height * 5), 0).save(sys.argv[1])
