"""Etiket Sökme'nin resimleri • python -X utf8 tools/build_etiket.py [önizleme.png]

etiket_s, etiket_m, etiket_l: 12 reklamın üç boyu. etiket_dev: 3 poster. etiket_esya: soyulan 8 eşya (etiket_esya_k küçük hali).
etiket_ozel: indirim, garanti, kazı kazan, dev, kedi. etiket_tepki: 4 yapışkan, 6 tepkime. etiket_rulo: 4 rulo, 4 evrim, 6 kaynaşma, 3 son.
etiket_duvar_0..4: üst üste duvar kâğıtları.
Sıralar w3_kat_etiket.gd ve w3_etiket_rulo.gd ile aynıdır. Üretimden sonra Godot --import.
"""
import math
import random
import sys

from PIL import Image, ImageDraw, ImageFont

from build_piyango import ART, GOLD, INK, WHITE, Pad, dark, lite, mix, strip

FONT = str(ART.parents[2] / "assets/fonts/sloppy_kalin.ttf")
GLUE = {"sakiz": "#ff7fb6", "bal": "#ffc23a", "sumuk": "#7ddb4a", "cirt": "#5fb4ff"}
G = list(GLUE.values())
STEEL = "#c3cedd"
SIZES = {"s": (66, 45), "m": (102, 69), "l": (159, 108)}


def write(d, x, y, words, size, c, line=None):
	"""Ortalanmış yazı. Yumuşak çizilip eşiklenir: piksel yazı ara boylarda çizgi çizgi bölünmesin."""
	font = ImageFont.truetype(FONT, size)
	wide, tall = int(font.getlength(words)) + 8, size * 2 + 4
	mask = Image.new("L", (wide, tall))
	ImageDraw.Draw(mask).text((wide // 2, tall // 2), words, font=font, fill=255, anchor="mm")
	mask = mask.point(lambda v: 255 if v > 95 else 0)
	at = (int(x) - wide // 2, int(y) - tall // 2)
	if line:
		for ox, oy in ((-1, 0), (1, 0), (0, -1), (0, 1), (1, 1)):
			d.bitmap((at[0] + ox, at[1] + oy), mask, fill=line)
	d.bitmap(at, mask, fill=c)


def fit(words, wide, most):
	size = most
	while size > 6 and ImageFont.truetype(FONT, size).getlength(words) > wide:
		size -= 1
	return size


# zemin, yazı rengi, küçük boy yazısı, büyük boy satırları, resim
ADS = [
	("#ffd84a", "#c22b2b", "%99", ["DEV İNDİRİM", "yüzde 1'i kargo"], "yildiz"),
	("#38c0e8", "#ffffff", "TIKLA", ["TIKLA KAZAN", "ne kazan sorma"], "el"),
	("#7a4fd8", "#ffe95c", "RAM", ["BEDAVA RAM", "indir, tak, geç"], "cip"),
	("#ff6f9a", "#ffffff", "AŞK?", ["YALNIZ MISIN", "yazıcın da öyle"], "kalp"),
	("#f4f0e4", "#2d2440", "KAYIP", ["KEDİM KAYIP", "altı bacaklı"], "kedi"),
	("#48c065", "#ffffff", "DİYET", ["KOMŞUN ZAYIFLADI", "sıra sende"], "gobek"),
	("#ff8a2c", "#ffffff", "SLOP", ["SICAK SLOP", "taze üretim"], "kase"),
	("#2f3f8f", "#8ff0ff", "1.000.000.", ["MİLYONUNCU ZİYARETÇİ", "herkes öyle"], "kupa"),
	("#e8e2d0", "#a03030", "KİRALIK", ["KİRALIK PİKSEL", "deniz manzaralı"], "piksel"),
	("#20232e", "#7dff8a", "HIZLAN", ["PC'Nİ HIZLANDIR", "pencereden at"], "roket"),
	("#ffe0ec", "#c2347a", "FAL", ["FALIN ÇIKTI", "yazıcı sıkışacak"], "goz"),
	("#c9382f", "#fff2c0", "AÇIL!", ["BURAYA REKLAM", "burası dolu"], "ok"),
]


def icon(d, kind, x, y, r):
	"""Reklamın resmi; x, y ortası, r yarıçapı."""
	p = lambda dots, c: d.polygon([(x + a * r, y + b * r) for a, b in dots], fill=c, outline=INK)
	o = lambda a, b, w, h, c: d.ellipse((x + (a - w) * r, y + (b - h) * r, x + (a + w) * r, y + (b + h) * r), fill=c, outline=INK)
	q = lambda a, b, w, h, c: d.rectangle((x + a * r, y + b * r, x + (a + w) * r, y + (b + h) * r), fill=c, outline=INK)
	if kind == "yildiz":
		p([(math.cos(i * math.pi / 8) * (1 if i % 2 else .68), math.sin(i * math.pi / 8) * (1 if i % 2 else .68)) for i in range(16)], "#e23a3a")
		write(d, x, y, "%", max(8, int(r)), WHITE)
	elif kind == "el":
		p([(-.3, -.9), (.05, -.9), (.05, -.1), (.8, .05), (.75, .75), (.4, 1), (-.4, 1), (-.8, .3), (-.6, .1), (-.3, .3)], WHITE)
	elif kind == "cip":
		for i in range(4):
			q(-.75 + i * .42, -.75, .2, 1.5, GOLD)
		q(-.9, -.5, 1.8, 1, "#2fa35a"); q(-.5, -.25, 1, .5, INK)
	elif kind == "kalp":
		o(-.42, -.3, .5, .5, "#e0324a"); o(.42, -.3, .5, .5, "#e0324a"); d.polygon([(x - .86 * r, y - .1 * r), (x + .86 * r, y - .1 * r), (x, y + .95 * r)], fill="#e0324a")
	elif kind == "kedi":
		p([(-.8, -.9), (-.3, -.5), (.3, -.5), (.8, -.9), (.85, .3), (.4, .8), (-.4, .8), (-.85, .3)], "#ffb347")
		for s in (-1, 1):
			o(s * .36, 0, .16, .2, WHITE); d.point((x + s * .36 * r, y), fill=INK)
		d.line((x - .2 * r, y + .4 * r, x + .2 * r, y + .4 * r), fill=INK, width=max(1, int(r / 9)))
	elif kind == "gobek":
		o(0, .1, .9, .85, "#ffc9a0"); o(0, .3, .1, .1, INK); q(-.9, .55, 1.8, .3, "#3a62c8")
	elif kind == "kase":
		d.pieslice((x - r, y - r * .7, x + r, y + r), 0, 180, fill="#7a3a22", outline=INK); o(0, .12, 1, .25, "#9adf4a")
		for s in (-.4, 0, .4):
			d.line([(x + s * r, y - .2 * r), (x + (s + .14) * r, y - .5 * r), (x + s * r, y - .9 * r)], fill=WHITE, width=max(1, int(r / 8)))
	elif kind == "kupa":
		p([(-.6, -.8), (.6, -.8), (.4, .2), (.12, .4), (.12, .65), (.5, .9), (-.5, .9), (-.12, .65), (-.12, .4), (-.4, .2)], GOLD); d.arc((x - r, y - .7 * r, x - .3 * r, y), 90, 270, fill=GOLD, width=2); d.arc((x + .3 * r, y - .7 * r, x + r, y), 270, 90, fill=GOLD, width=2)
	elif kind == "piksel":
		q(-.7, -.7, 1.4, 1.4, "#ff5fae"); q(-.45, -.45, .5, .5, "#ffc0e0")
	elif kind == "roket":
		p([(0, -1), (.45, -.3), (.45, .5), (.8, .9), (-.8, .9), (-.45, .5), (-.45, -.3)], "#e8ecf4"); o(0, -.15, .2, .2, "#4ab8ff"); d.polygon([(x - .3 * r, y + .92 * r), (x + .3 * r, y + .92 * r), (x, y + 1.35 * r)], fill="#ff8a2c")
	elif kind == "goz":
		p([(-1, 0), (-.4, -.6), (.4, -.6), (1, 0), (.4, .6), (-.4, .6)], WHITE); o(0, 0, .42, .42, "#8a3ad0"); o(0, 0, .16, .18, INK)
	else:
		p([(-.9, -.3), (.1, -.3), (.1, -.8), (1, 0), (.1, .8), (.1, .3), (-.9, .3)], GOLD)


def ad(n, w, h, size):
	ground, ink, short, lines, kind = ADS[n]
	im = Image.new("RGBA", (w, h), INK)
	d = ImageDraw.Draw(im)
	d.rectangle((1, 1, w - 2, h - 2), fill=WHITE)
	d.rectangle((4, 4, w - 5, h - 5), fill=ground)
	for i in range(-h, w, 14):  # çapraz desen
		d.line([(i, h - 5), (i + h, 4)], fill=mix(ground, "#ffffff", .16), width=5)
	d.rectangle((0, 0, w - 1, h - 1), outline=INK); d.rectangle((1, 1, w - 2, h - 2), outline=WHITE, width=3)
	edge = dark(ground, .75) if ink == "#ffffff" or ink in ("#ffe95c", "#8ff0ff", "#fff2c0", "#7dff8a") else None
	if size == "s":
		icon(d, kind, 16, h // 2, 10)
		write(d, 44, h // 2, short, fit(short, 34, 13), ink, edge)
	else:
		r = 17 if size == "m" else 27
		icon(d, kind, r + 9, int(h * .56), r)
		x = (r * 2 + 12 + w) // 2
		wide = w - r * 2 - 20
		words = lines[0].split(" ")
		tall = 11 if size == "m" else 19
		y = h * .34 - (len(words) - 1) * tall * .55 + 2
		for word in words:
			write(d, x, int(y), word, fit(word, wide, tall + 3), ink, edge); y += tall * 1.15
		if size == "l":
			d.rectangle((r * 2 + 18, h - 32, w - 9, h - 14), fill=INK); d.rectangle((r * 2 + 19, h - 31, w - 10, h - 15), fill=WHITE)
			write(d, x, h - 23, lines[1], fit(lines[1], wide - 6, 12), "#2d2440")
		else:
			write(d, x, h - 14, lines[1], fit(lines[1], wide, 9), ink, edge)
	return im


GIANTS = [
	("#ff4f8f", "#fff4c0", ["BU POSTERİ", "SÖKMEYİN"], "şartlar arka yüzde", "goz"),
	("#ffcf3a", "#b02424", ["HER ŞEY", "%100 İNDİRİM"], "sepet boş, sevgi dolu", "yildiz"),
	("#3a5fd8", "#ffffff", ["SİZ DE", "ETİKETSİNİZ"], "çekin, görün", "el"),
]


def giant(n):
	ground, ink, lines, small, kind = GIANTS[n]
	w, h = 420, 294
	im = Image.new("RGBA", (w, h), INK); d = ImageDraw.Draw(im)
	d.rectangle((2, 2, w - 3, h - 3), fill=WHITE); d.rectangle((10, 10, w - 11, h - 11), fill=ground)
	for i in range(24):  # güneş ışınları
		a = i * math.tau / 24
		d.polygon([(w / 2, h / 2), (w / 2 + math.cos(a) * 400, h / 2 + math.sin(a) * 400), (w / 2 + math.cos(a + .13) * 400, h / 2 + math.sin(a + .13) * 400)], fill=mix(ground, "#ffffff", .2))
	d.rectangle((0, 0, w - 1, h - 1), outline=INK, width=2); d.rectangle((2, 2, w - 3, h - 3), outline=WHITE, width=8)
	icon(d, kind, 76, 190, 48); icon(d, kind, w - 76, 190, 48)
	for i, line in enumerate(lines):
		write(d, w // 2, 58 + i * 50, line, fit(line, w - 60, 46), ink, INK)
	d.rectangle((96, 236, w - 96, 268), fill=INK); d.rectangle((98, 238, w - 98, 266), fill=WHITE); write(d, w // 2, 252, small, 15, "#2d2440")
	return im


# ---------------------------------------------------------------- eşyalar

W, H = 480, 345


class Big:
	"""Eşyanın çizim tahtası: dış çizgili, üstten ışıklı kutular."""

	def __init__(self):
		self.im = Image.new("RGBA", (W, H)); self.d = ImageDraw.Draw(self.im)

	def slab(self, x, y, w, h, c, r=14, line=4):
		self.d.rounded_rectangle((x, y, x + w, y + h), r, fill=INK)
		self.d.rounded_rectangle((x + line, y + line, x + w - line, y + h - line), max(1, r - line), fill=dark(c, .28))
		self.d.rounded_rectangle((x + line, y + line, x + w - line, y + h - line - 9), max(1, r - line), fill=c)
		self.d.rectangle((x + line + r * .6, y + line + 3, x + w - line - r * .6, y + line + 7), fill=lite(c, .4))

	def oval(self, x, y, a, b, c, line=4):
		self.d.ellipse((x - a, y - b, x + a, y + b), fill=INK); self.d.ellipse((x - a + line, y - b + line, x + a - line, y + b - line), fill=c)

	def eyes(self, x, y, gap, a=24, b=30, look=(0, 6)):
		for s in (-1, 1):
			self.oval(x + s * gap, y, a, b, WHITE); self.oval(x + s * gap + look[0], y + look[1], a * .45, b * .45, INK, 0)
			self.d.rectangle((x + s * gap + look[0] - 6, y + look[1] - 9, x + s * gap + look[0] - 1, y + look[1] - 4), fill=WHITE)

	def smile(self, x, y, w, c=INK, width=6):
		self.d.arc((x - w, y - w * .7, x + w, y + w * .7), 20, 160, fill=c, width=width)


def thing(n):
	b = Big(); d = b.d; rng = random.Random(n)
	if n == 0:  # tüplü monitör
		b.slab(150, 296, 180, 40, "#b9b09a", 10); b.slab(26, 8, 428, 296, "#d8cfb8", 26)
		d.rounded_rectangle((58, 34, 422, 258), 22, fill=INK); d.rounded_rectangle((64, 40, 416, 252), 18, fill="#1f5a86")
		for y in range(44, 250, 6): d.line((66, y, 414, y), fill="#256a9a", width=2)
		b.eyes(240, 126, 56, 30, 40); b.smile(240, 178, 50, WHITE, 7); write(d, 240, 232, "OH BE", 20, "#bff3ff")
		for i, c in enumerate(("#e24a3a", "#5fd46a", "#f0c23a")): b.oval(340 + i * 28, 278, 9, 9, c, 3)
		write(d, 100, 279, "SLOPTRON", 14, "#7a705a")
	elif n == 1:  # buzdolabı
		b.slab(38, 4, 404, 338, "#dfeaf0", 24); d.rectangle((42, 122, 438, 130), fill=INK)
		b.slab(396, 40, 20, 66, "#8fa3b0", 8); b.slab(396, 150, 20, 120, "#8fa3b0", 8)
		b.eyes(200, 190, 46, 24, 30, (6, 4)); b.oval(200, 262, 34, 22, "#7a2a3a"); d.rectangle((172, 250, 228, 258), fill=WHITE)
		for i, c in enumerate(G): b.oval(80 + i * 62, 64 + (i % 2) * 18, 15, 15, c, 3)
		write(d, 250, 312, "İÇERİDE KİMSE YOK", 15, "#8fa3b0")
	elif n == 2:  # yazıcı
		d.polygon([(140, 4), (340, 4), (350, 110), (130, 110)], fill=INK); d.polygon([(146, 10), (334, 10), (343, 108), (137, 108)], fill=WHITE)
		for y in (30, 48, 66): d.line((170, y, 310, y), fill="#c9c2d6", width=5)
		b.slab(14, 90, 452, 226, "#8a93a8", 26); d.rectangle((60, 130, 420, 146), fill=INK)
		b.eyes(180, 200, 40, 24, 28, (0, -4)); d.line((146, 160, 172, 170), fill=INK, width=7); d.line((214, 170, 200, 162), fill=INK, width=7)
		d.rectangle((90, 262, 390, 288), fill=INK); d.polygon([(110, 274), (370, 274), (390, 340), (90, 340)], fill=WHITE, outline=INK); write(d, 240, 312, "BEN YAPTIM", 24, "#c22b2b")
		for i, c in enumerate(("#5fd46a", "#e24a3a")): b.oval(360 + i * 34, 196, 11, 11, c, 3)
	elif n == 3:  # dev disket
		b.slab(34, 4, 412, 338, "#3f56c8", 12); d.polygon([(410, 4), (448, 4), (448, 44)], fill=(0, 0, 0, 0))
		b.slab(130, 6, 220, 118, STEEL, 6); d.rectangle((280, 24, 320, 108), fill=INK)
		b.slab(82, 156, 316, 182, "#fff4dc", 8); b.eyes(240, 226, 50, 26, 32); b.smile(240, 270, 36)
		for y in (178, 318): d.line((104, y, 376, y), fill="#d0b98a", width=3)
	elif n == 4:  # tost makinesi
		for x in (120, 262): b.slab(x, 2, 100, 110, "#d99a52", 26); d.rounded_rectangle((x + 16, 18, x + 84, 90), 16, fill="#f4cf8a")
		b.slab(20, 70, 440, 252, "#e2553f", 60); d.rounded_rectangle((90, 88, 390, 104), 8, fill=INK)
		b.eyes(240, 178, 60, 30, 36, (0, 8)); b.oval(240, 254, 60, 32, "#5a1a22"); d.rectangle((196, 232, 284, 246), fill=WHITE)
		b.slab(438, 130, 34, 60, "#3a3448", 8); b.slab(70, 312, 60, 28, "#3a3448", 8); b.slab(350, 312, 60, 28, "#3a3448", 8)
	elif n == 5:  # kedi
		for s in (-1, 1): d.polygon([(240 + s * 176, 120), (240 + s * 166, 4), (240 + s * 66, 74)], fill=INK); d.polygon([(240 + s * 162, 108), (240 + s * 156, 26), (240 + s * 84, 76)], fill="#ff9ab0")
		b.oval(240, 194, 212, 146, "#ffb347", 5)
		for i in range(3): d.polygon([(214 + i * 26 - 8, 52), (214 + i * 26 + 8, 52), (214 + i * 26, 104 - abs(i - 1) * 14)], fill="#c97a1e")
		for s in (-1, 1):
			d.arc((240 + s * 84 - 38, 140, 240 + s * 84 + 38, 200), 200, 340, fill=INK, width=9)
			for y in (0, 22): d.line((240 + s * 116, 226 + y, 240 + s * 200, 214 + y * 1.6), fill=INK, width=4)
		d.polygon([(222, 204), (258, 204), (240, 224)], fill="#ff6f8a", outline=INK); b.smile(212, 222, 28); b.smile(268, 222, 28); write(d, 240, 296, "mırr", 24, "#8a4a10")
	elif n == 6:  # kapı
		b.slab(66, 2, 348, 341, "#6a3f24", 6); b.slab(88, 20, 304, 323, "#b5713a", 4)
		for x, y, w, h in ((112, 44, 116, 110), (252, 44, 116, 110), (112, 184, 116, 130), (252, 184, 116, 130)): b.slab(x, y, w, h, "#9a5c2c", 4)
		b.oval(374, 176, 16, 16, GOLD); b.oval(240, 100, 38, 38, "#cfe8f4"); b.oval(240, 100, 14, 20, INK, 0); d.rectangle((228, 86, 234, 94), fill=WHITE)
		b.slab(168, 238, 144, 40, WHITE, 4, 3); write(d, 240, 258, "ÇEKİNİZ (İTİN)", 14, "#c22b2b")
	else:  # 404 mezarı
		d.ellipse((10, 296, 470, 344), fill="#3f8a45"); d.rounded_rectangle((78, 4, 402, 420), 150, fill=INK); d.rounded_rectangle((84, 10, 396, 420), 146, fill="#a9afc0"); d.rounded_rectangle((84, 10, 380, 420), 146, fill="#bcc3d2")
		d.rectangle((0, 322, W, H), fill=(0, 0, 0, 0)); d.ellipse((10, 300, 470, 344), fill=INK); d.ellipse((14, 304, 466, 341), fill="#4fae55")
		write(d, 240, 92, "404", 78, "#6c7488"); write(d, 240, 156, "BULUNAMADI", 26, "#6c7488"); write(d, 240, 196, "2003 - yarın", 18, "#7f879a")
		b.eyes(240, 252, 34, 20, 24, (0, 2)); d.line([(300, 14), (322, 60), (306, 96), (330, 130)], fill="#8890a4", width=5)
	return b.im


# ---------------------------------------------------------------- simgeler (30x30)

def drop(p, c, x=15, y=15, s=1.0):
	p.inked([(x, y - 11 * s), (x + 8 * s, y + 1 * s), (x + 7 * s, y + 7 * s), (x, y + 10 * s), (x - 7 * s, y + 7 * s), (x - 8 * s, y + 1 * s)], c)
	p.rect(int(x - 4 * s), int(y), 2, 4, lite(c, .7))


def glue(n, p=None, x=15, y=15, s=1.0):
	p = p or Pad(); c = G[n]
	if n == 0:  # çiğnenmiş sakız
		p.disc(x, y, 10 * s, INK); p.disc(x, y, 8.6 * s, c); p.disc(x - 5 * s, y + 5 * s, 5 * s, INK); p.disc(x - 5 * s, y + 5 * s, 3.8 * s, c); p.disc(x - 3 * s, y - 3 * s, 2.4 * s, lite(c, .7))
	elif n == 1:
		p.inked([(x + math.cos(i * math.tau / 6) * 11 * s, y + math.sin(i * math.tau / 6) * 11 * s) for i in range(6)], c); p.rect(int(x - 5 * s), int(y - 6 * s), max(2, int(6 * s)), 2, lite(c, .7)); p.rect(int(x + 2 * s), int(y + 2 * s), max(2, int(4 * s)), int(9 * s), c)
	elif n == 2:
		drop(p, c, x, y, s)
	else:  # cırt kancaları
		p.rect(int(x - 11 * s), int(y - 2 * s), int(23 * s), int(11 * s), INK); p.rect(int(x - 10 * s), int(y - 1 * s), int(21 * s), int(9 * s), c)
		for i in range(4): p.d.arc((x + (-11 + i * 6) * s, y - 9 * s, x + (-5 + i * 6) * s, y - 1 * s), 180, 400, fill=dark(c, .3), width=2)
	return p.im


def react(a, b, kind):
	p = Pad(); glue(a, p, 9, 11, .62); glue(b, p, 21, 11, .62)
	if kind == "seker":
		p.rect(8, 20, 14, 7, INK); p.rect(9, 21, 12, 5, "#fff"); p.rect(11, 21, 2, 5, "#ff5a6a"); p.rect(16, 21, 2, 5, "#ff5a6a")
	elif kind == "balon":
		for i in range(8): p.line([(15 + math.cos(i * .785) * 4, 22 + math.sin(i * .785) * 3), (15 + math.cos(i * .785) * 10, 22 + math.sin(i * .785) * 7)], "#ff4f9a", 2)
	elif kind == "lastik":
		p.line([(3, 23), (8, 19), (12, 27), (17, 19), (22, 27), (27, 22)], INK, 4); p.line([(3, 23), (8, 19), (12, 27), (17, 19), (22, 27), (27, 22)], "#c79bff", 2)
	elif kind == "surup":
		p.rect(9, 19, 12, 10, INK); p.rect(10, 20, 10, 8, "#c23a5a"); p.rect(12, 17, 6, 3, INK); p.rect(12, 23, 6, 3, WHITE)
	elif kind == "ari":
		p.d.ellipse((7, 18, 23, 28), fill=INK); p.d.ellipse((8, 19, 22, 27), fill=GOLD); p.rect(12, 19, 2, 9, INK); p.rect(17, 19, 2, 9, INK); p.line([(23, 23), (28, 23)], INK, 2)
	else:
		p.inked([(17, 15), (9, 23), (14, 23), (11, 29), (21, 20), (16, 20)], "#7affd8")
	return p.im


def roll(p, c, x=15, y=15, r=11):
	"""Yandan görünen yapışkan rulosu."""
	p.disc(x, y, r + 1.4, INK); p.disc(x, y, r, c); p.disc(x, y, r * .72, dark(c, .22)); p.disc(x, y, r * .6, c); p.disc(x, y, r * .36, INK); p.disc(x, y, r * .25, "#efe2c8")
	p.inked([(x + r - 1, y - 1), (x + r + 4, y + 3), (x + r + 3, y + 9), (x + r - 2, y + 5)], lite(c, .35))


def tool(n):
	p = Pad()
	if n < 4:
		roll(p, G[n], 13, 15, 10); im = p.im; q = Pad(); glue(n, q, 22, 23, .5); im.alpha_composite(q.im); return im
	if n == 4:
		p.disc(15, 13, 13, INK); p.disc(15, 13, 11.6, G[0]); p.disc(10, 8, 3, WHITE); p.inked([(12, 24), (18, 24), (21, 29), (9, 29)], dark(G[0], .2)); p.eyes(11, 13, 6)
	elif n == 5:
		for i, w in enumerate((8, 14, 18, 18, 14)): p.rect(15 - w // 2 - 1, 3 + i * 5, w + 2, 6, INK); p.rect(15 - w // 2, 4 + i * 5, w, 4, G[1] if i % 2 else lite(G[1], .3))
		p.disc(15, 18, 3, INK); p.d.ellipse((22, 3, 29, 8), fill=INK); p.d.ellipse((23, 4, 28, 7), fill=GOLD)
	elif n == 6:
		p.disc(13, 13, 10, INK); p.disc(13, 13, 8.8, "#c98a4e"); p.d.arc((7, 7, 19, 19), 0, 300, fill=INK, width=2); p.inked([(2, 23), (20, 22), (24, 11), (28, 12), (27, 26), (3, 28)], G[2]); p.line([(25, 12), (24, 6)], INK, 2); p.line([(28, 12), (29, 6)], INK, 2)
	elif n == 7:
		for i in range(6): p.rect(8, 2 + i * 5, 5, 3, STEEL); p.rect(17, 4 + i * 5, 5, 3, STEEL)
		p.line([(15, 0), (15, 29)], INK, 2); p.rect(9, 11, 12, 10, INK); p.rect(10, 12, 10, 8, G[3]); p.rect(13, 20, 4, 8, INK); p.rect(14, 21, 2, 6, GOLD)
	elif n == 8:
		p.rect(4, 13, 22, 13, INK); p.poly([(5, 14), (25, 14), (25, 25), (5, 25)], "#ffa07a"); p.rect(7, 15, 14, 2, WHITE); p.inked([(14, 13), (18, 2), (23, 4), (18, 15)], "#d9a566")
		for x in (8, 13, 19): p.line([(x, 25), (x + 1, 29)], "#ffa07a", 2)
	elif n == 9:
		p.inked([(4, 28), (2, 14), (9, 5), (20, 4), (28, 13), (27, 28), (22, 24), (17, 28), (12, 24), (8, 28)], "#c8f0a0"); p.eyes(9, 10, 8); p.rect(9, 17, 13, 5, INK); p.rect(11, 17, 2, 2, WHITE); p.rect(17, 17, 2, 2, WHITE)
	elif n == 10:
		p.line([(15, 29), (15, 17), (6, 5)], INK, 6); p.line([(15, 17), (24, 5)], INK, 6); p.line([(15, 28), (15, 17), (6, 6)], "#a86a38", 3); p.line([(15, 17), (24, 6)], "#a86a38", 3); p.line([(6, 5), (15, 12), (24, 5)], "#c79bff", 2); p.rect(12, 10, 7, 5, INK); p.rect(13, 11, 5, 3, "#ff5a6a")
	elif n == 11:
		p.line([(15, 29), (15, 19)], INK, 6); p.line([(15, 28), (15, 19)], "#e0d050", 3); p.disc(15, 15, 8, INK)
		for x, y in ((5, 9), (9, 3), (15, 1), (21, 3), (26, 10)): p.line([(15, 14), (x, y + 1)], INK, 6); p.line([(15, 14), (x, y + 1)], "#e0d050", 3)
		p.disc(15, 15, 6.6, "#e0d050"); p.rect(11, 12, 3, 2, WHITE)
	elif n == 12:
		p.rect(9, 0, 12, 5, INK); p.rect(10, 1, 10, 3, "#d94a3a")
		for i in range(5): p.inked([(9 + (i % 2) * 5, 5 + i * 5), (17 + (i % 2) * 4, 5 + i * 5), (21 - (i % 2) * 5, 10 + i * 5), (13 - (i % 2) * 4, 10 + i * 5)], "#ffe07a")
		p.rect(12, 13, 4, 3, INK); p.rect(17, 21, 3, 3, INK)
	elif n == 13:
		p.inked([(8, 29), (7, 11), (11, 3), (19, 3), (23, 11), (22, 29)], "#ff7f9a"); p.line([(15, 8), (15, 28)], "#c84a6a", 1)
		for y in range(8, 27, 4):
			for x in (11, 18): p.rect(x, y, 2, 2, "#ffd0dc")
	elif n == 14:
		p.inked([(6, 2), (22, 5), (26, 14), (21, 28), (12, 25), (4, 27), (8, 14)], "#ffd9b0"); p.eyes(10, 9, 8); p.line([(9, 19), (13, 17), (17, 20), (21, 17)], INK, 2); p.rect(18, 24, 3, 2, "#c98a5a")
	elif n == 15:
		p.disc(15, 15, 14, INK)
		for i, c in enumerate(("#b48cff", "#7a4fd8", "#3a2070")): p.d.arc((2 + i * 3, 2 + i * 3, 28 - i * 3, 28 - i * 3), i * 70, i * 70 + 250, fill=c, width=3)
		p.disc(15, 15, 4, "#0a0614"); p.rect(22, 5, 6, 4, WHITE); p.rect(3, 21, 5, 4, G[1])
	else:
		p.inked([(8, 29), (6, 14), (10, 4), (15, 1), (20, 4), (24, 14), (22, 29)], "#ffc9a0"); p.inked([(9, 16), (10, 5), (15, 1), (20, 5), (21, 16)], "#ff9a86"); p.rect(12, 6, 3, 6, WHITE)
	return p.im


def special(n):
	p = Pad()
	if n == 0:
		p.inked([(15 + math.cos(i * math.pi / 8) * (14 if i % 2 else 10), 15 + math.sin(i * math.pi / 8) * (14 if i % 2 else 10)) for i in range(16)], "#e23a3a"); write(p.d, 15, 15, "%99", 9, WHITE)
	elif n == 1:
		p.disc(15, 15, 13.5, INK); p.disc(15, 15, 12, "#d8dcea"); p.disc(15, 15, 9, "#aab2c8"); write(p.d, 15, 15, "VOID", 7, "#c22b2b")
	elif n == 2:
		p.rect(3, 6, 24, 18, INK); p.rect(4, 7, 22, 16, "#d8dcea"); p.line([(7, 18), (12, 10), (15, 19), (21, 9)], "#8a92aa", 3); write(p.d, 20, 18, "$", 9, "#2fa35a")
	elif n == 3:
		p.rect(1, 3, 28, 24, INK); p.rect(2, 4, 26, 22, "#ff8fd0"); p.poly([(18, 26), (28, 14), (28, 26)], INK); p.poly([(18, 25), (27, 14), (17, 15)], WHITE); write(p.d, 11, 11, "DEV", 8, INK)
	else:
		p.poly([(2, 4), (12, 8), (18, 8), (28, 4), (29, 20), (22, 28), (8, 28), (1, 20)], WHITE); p.inked([(4, 7), (11, 11), (19, 11), (26, 7), (26, 19), (20, 26), (10, 26), (4, 19)], "#ffb347"); p.eyes(9, 14, 9); p.rect(13, 20, 4, 2, "#ff6f8a")
	return p.im


WALL = (978, 411)


def wall(n):
	"""Kat kat duvar kâğıdı (652 x 274 mantık pikseli): 0 mor şerit, 1 masaüstü tepesi, 2 sarı koridor, 3 uzay, 4 mavi ekran."""
	w, h = WALL
	rng = random.Random(40 + n)
	im = Image.new("RGBA", WALL, INK); d = ImageDraw.Draw(im)
	if n == 0:
		d.rectangle((0, 0, w, h), fill="#3b3560")
		for i in range(0, 12, 2): d.rectangle((i * 87 - 21, 0, i * 87 + 22, h), fill="#322c54")
		d.polygon([(294, 0), (474, 0), (714, h), (54, h)], fill="#474069")
		for i in range(0, 12, 2):
			x = i * 87 - 21
			for y in range(0, h, 3):
				a, b = max(x, 294 - 240 * y / h), min(x + 43, 474 + 240 * y / h)
				if a < b: d.rectangle((a, y, b, y + 2), fill="#3e385e")
	elif n == 1:
		for i, c in enumerate(["#3f8fe0", "#55a2ea", "#6fb6f2", "#8cc9f7", "#abdbfa", "#c8ebfc"]): d.rectangle((0, i * 45, w, h), fill=c)
		for x, y, s in ((90, 60, 1.0), (330, 34, 0.7), (560, 84, 1.2), (850, 48, 0.9)):
			for ox, oy, r in ((-44, 8, 18), (-18, -4, 26), (14, -8, 30), (44, 6, 20)): d.ellipse((x + (ox - r) * s, y + (oy - r) * s, x + (ox + r) * s, y + (oy + r) * s), fill="#ffffff")
			d.rectangle((x - 56 * s, y + 10 * s, x + 60 * s, y + 26 * s), fill="#ffffff")
		d.ellipse((800, 70, 880, 150), fill="#f6b52c"); d.ellipse((806, 76, 874, 144), fill="#ffdf5a")
		for x in (826, 848): d.rectangle((x, 98, x + 5, 110), fill=INK)
		d.arc((824, 104, 858, 130), 20, 160, fill=INK, width=4)
		back = [(0, h)] + [(x, 250 - 42 * math.sin(x / 170 + 0.6)) for x in range(0, w + 8, 6)] + [(w, h)]
		d.polygon(back, fill="#3f9a3c")
		front = [(0, h)] + [(x, 300 - 56 * math.sin(x / 300 - 0.4)) for x in range(0, w + 8, 6)] + [(w, h)]
		d.polygon(front, fill="#63c04a"); d.line(front[1:-1], fill="#96e06a", width=6)
		for _ in range(70):
			x = rng.randrange(w); y = rng.randrange(int(312 - 56 * math.sin(x / 300 - 0.4)), h - 2)
			d.line([(x, y), (x + 3, y - 8), (x + 6, y)], fill="#4aa53a", width=2)
		for x, y, c in ((26, 150, "#ffd84a"), (26, 214, "#e8e2d0"), (930, 210, "#38c0e8")):
			d.rectangle((x - 2, y - 2, x + 34, y + 30), fill=INK); d.rectangle((x, y, x + 32, y + 28), fill=c); d.rectangle((x, y, x + 14, y + 5), fill="#ffffff")
	elif n == 2:
		d.rectangle((0, 0, w, h), fill="#d9b84a")
		for y in range(0, h, 26):
			for x in range(-20, w, 40):
				o = 20 if (y // 26) % 2 else 0
				d.line([(x + o, y + 14), (x + o + 10, y + 4), (x + o + 20, y + 14)], fill="#c4a23a", width=3)
		d.polygon([(0, 0), (w, 0), (w - 190, 74), (190, 74)], fill="#efe2b0")
		for a, b in ((0.0, 0.3), (0.45, 0.75)):
			d.polygon([(330 + 60 * a, 74 * a + 6), (640 - 60 * a, 74 * a + 6), (640 - 60 * b, 74 * b), (330 + 60 * b, 74 * b)], fill="#fffbe0")
		for i, c in enumerate(["#b8942e", "#9c7a22", "#7a5c18", "#4a360e", "#1d1406"]):
			d.rectangle((400 + i * 17, 120 + i * 13, 578 - i * 17, h - i * 14), fill=c)
		for x in (474, 494): d.rectangle((x, 236, x + 7, 246), fill="#ffffff")
		d.rectangle((0, h - 24, w, h), fill="#8a6a24"); d.rectangle((0, h - 24, w, h - 20), fill="#f0d880")
		for x in (120, 800):
			d.rectangle((x - 3, 150, x + 93, h - 24), fill=INK); d.rectangle((x, 153, x + 90, h - 24), fill="#a8842c"); d.rectangle((x + 10, 164, x + 80, 240), fill="#8f6e20"); d.ellipse((x + 72, 270, x + 84, 282), fill="#ffe9a0")
		write(d, 165, 132, "ÇIKIŞ DEĞİL", 13, "#c22b2b"); write(d, 845, 132, "BU DA DEĞİL", 13, "#c22b2b")
	elif n == 3:
		for i, c in enumerate(["#0d0a26", "#140f34", "#1d1546", "#281c58"]): d.rectangle((0, i * 105, w, h), fill=c)
		for _ in range(170):
			x, y, r = rng.randrange(w), rng.randrange(h), rng.choice((1, 1, 1, 2, 3)); d.rectangle((x, y, x + r, y + r), fill=rng.choice(("#ffffff", "#ffe9a0", "#9ad8ff", "#ff9ad0")))
		d.ellipse((60, 40, 200, 180), fill="#ff8a5a"); d.ellipse((60, 40, 186, 166), fill="#ffb27a")
		for x, y, r in ((100, 90, 12), (140, 130, 16), (150, 74, 8)): d.ellipse((x - r, y - r, x + r, y + r), fill="#e87a48")
		d.ellipse((20, 92, 240, 128), outline="#ffe0b0", width=6); d.pieslice((66, 40, 194, 172), 190, 350, fill="#ffb27a")
		d.ellipse((720, 170, 940, 390), fill="#8a94b8"); d.ellipse((728, 178, 932, 382), fill="#c3cedd"); d.ellipse((800, 250, 860, 310), fill="#281c58")
		for i, c in enumerate(("#ff9ad0", "#ffe07a", "#7affd8")): d.arc((742 + i * 10, 192 + i * 10, 918 - i * 10, 368 - i * 10), 200, 255, fill=c, width=8)
		d.polygon([(470, 40), (500, 90), (440, 90)], fill="#c9382f"); d.rectangle((446, 90, 494, 150), fill="#f4f0e4"); d.ellipse((458, 100, 482, 124), fill="#38c0e8"); d.polygon([(446, 130), (424, 164), (446, 150)], fill="#c9382f"); d.polygon([(494, 130), (516, 164), (494, 150)], fill="#c9382f"); d.polygon([(456, 152), (484, 152), (470, 190)], fill="#ffc23a")
	else:
		d.rectangle((0, 0, w, h), fill="#1658c8")
		for y in range(0, h, 6): d.line([(0, y), (w, y)], fill="#1450b8", width=2)
		write(d, 120, 120, ":(", 110, "#ffffff")
		for i, words in enumerate(("DUVAR ÇALIŞMAYI DURDURDU.", "SÖKEN KİŞİ SENSİN.", "%0 TAMAMLANDI")): write(d, 800, 60 + i * 24, words, 15, "#d8ecff")
		for y in range(25):
			for x in range(25):
				edge = lambda a, b: 0 <= a < 7 and 0 <= b < 7 and (a in (0, 6) or b in (0, 6) or (2 <= a <= 4 and 2 <= b <= 4))
				if edge(x, y) or edge(x - 18, y) or edge(x, y - 18) or (not (x < 8 and y < 8 or x > 16 and y < 8 or x < 8 and y > 16) and rng.random() < 0.45): d.rectangle((740 + x * 5, 160 + y * 5, 744 + x * 5, 164 + y * 5), fill="#ffffff")
		for i in range(9): d.rectangle((40, 240 + i * 17, 40 + rng.randrange(90, 230), 247 + i * 17), fill="#3f7fe4")
	return im


def row(frames, name):
	w, h = frames[0].size
	page = Image.new("RGBA", (w * len(frames), h))
	for i, im in enumerate(frames): page.paste(im, (i * w, 0))
	page.save(ART / (name + ".png")); return page


if __name__ == "__main__":
	# Duvarlar tek tek sayfadır, KATALOG için küçükleri "_k".
	for n in range(5):
		big = row([wall(n)], "etiket_duvar_%d" % n)
		if n:
			cell = Image.new("RGBA", (30, 30)); ImageDraw.Draw(cell).rectangle((0, 3, 29, 26), fill=INK); cell.paste(big.resize((28, 22), Image.BOX), (1, 4)); row([cell], "etiket_duvar_%d_k" % n)
	pages = [row([ad(n, *SIZES[s], s) for n in range(12)], "etiket_" + s) for s in SIZES]
	pages.append(row([giant(n) for n in range(3)], "etiket_dev"))
	things = [thing(n) for n in range(8)]
	pages.append(row(things, "etiket_esya"))
	small = []
	for im in things:
		cell = Image.new("RGBA", (30, 30)); mini = im.resize((30, 22), Image.BOX); mini.putalpha(mini.getchannel("A").point(lambda v: 255 if v > 110 else 0)); cell.paste(mini, (0, 4)); small.append(cell)
	pages.append(strip(small, "etiket_esya_k"))
	pages.append(strip([special(n) for n in range(5)], "etiket_ozel"))
	pages.append(strip([glue(n) for n in range(4)] + [react(a, b, k) for a, b, k in ((0, 1, "seker"), (0, 2, "balon"), (0, 3, "lastik"), (1, 2, "surup"), (1, 3, "ari"), (2, 3, "kivilcim"))], "etiket_tepki"))
	pages.append(strip([tool(n) for n in range(17)], "etiket_rulo"))
	if len(sys.argv) > 1:
		wide = 1920; out = Image.new("RGBA", (wide, 1700), "#4a4560"); y = 8
		for page in pages:
			if page.height == 30: page = page.resize((page.width * 3, 90), 0)
			while page.width > 0:
				part = page.crop((0, 0, min(wide, page.width), page.height)); out.alpha_composite(part, (0, y)); y += page.height + 6
				page = page.crop((min(wide, page.width), 0, page.width, page.height)) if page.width > wide else Image.new("RGBA", (0, 0))
		out.crop((0, 0, wide, min(y, 1700))).save(sys.argv[1])
