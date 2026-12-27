"""13. katın odası ve parası • python -X utf8 tools/build_ekran.py [oda|piksel|önizleme.png]

Oda: üst üste yığılmış ekranlar (oda_ekranlar_arka, orta, cerceve, on). Para: PİKSEL, dönen renkli küp (4 kare).
Ekranların içi tools/build_ust.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

import build_cast3 as cast
import build_kat3 as kat3
import build_world3 as world
from build_cast3 import Lab3, turn3
from build_kat4 import boru
from build_world3 import ART, P, slab, write_on
from pixel_lab import INK, mix, rgb
from pixel_scene import Scene

KEY = "ekranlar"
world.LOOK[KEY] = ("4f9ff0", "ff9fd0", "3c3a78")
TINT = ("4f9ff0", "ffb84a", "9a6af0", "ff5fb0")


def piksel(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 8 + .4, .5))
	for x in (-1, 1):
		for y in (-1, 1):
			for z in (-1, 1): s.brick(x * 2.7, y * 2.7, z * 2.7, 2.5, 2.5, 2.5, TINT[(x + 1) // 2 + (y + 1) if z > 0 else 3 - (x + 1) // 2 - (y + 1)], .6)
	s.bake().cut()
	return s


cast.PAGES3["piksel"] = (piksel, 4)


def kare(sayfa, n, w, h):
	page = Image.open(os.path.join(ART, "ust_%s.png" % sayfa)).convert("RGBA")
	cw = {"dunya": 300, "kesisim": 300, "canli": 96, "simge": 64, "sey": 96, "masa": 640}[sayfa]
	return page.crop((n * cw, 0, n * cw + cw, page.height)).resize((int(w), int(h)), 0)


def koy(im, sayfa, n, x, foot, size=96, don=0, ayna=False):
	part = kare(sayfa, n, size, size)
	if ayna: part = part.transpose(Image.FLIP_LEFT_RIGHT)
	if don: part = part.rotate(don, Image.NEAREST, expand=True)
	im.paste(part, (int(x - part.width / 2), int(foot - part.height)), part)


def tup(im, x, y, w, h, sayfa, n, c="d8ccb8"):
	"""Tüplü ekran: kasa, cam, düğmeler."""
	d = ImageDraw.Draw(im)
	slab(d, x, y, x + w, y + h, c)
	d.rectangle([x + 8, y + 7, x + w - 8, y + h - 17], fill=rgb(INK))
	im.paste(kare(sayfa, n, w - 20, h - 28).convert("RGB"), (x + 10, y + 9))
	d.line([x + 14, y + 13, x + 14 + w // 4, y + 13], fill=rgb("ffffff"), width=2)
	for i in range(3): d.rectangle([x + 12 + i * 9, y + h - 12, x + 17 + i * 9, y + h - 7], fill=rgb(TINT[(n + i) % 4]), outline=rgb(INK))
	d.ellipse([x + w - 20, y + h - 13, x + w - 12, y + h - 5], fill=rgb("5fd86a"), outline=rgb(INK))


def pencere(im, x, y, w, h, sayfa, n, c, ad=""):
	d = ImageDraw.Draw(im)
	d.rectangle([x + 5, y + 6, x + w + 5, y + h + 6], fill=rgb("1c1838")); d.rectangle([x - 3, y - 3, x + w + 2, y + h + 2], fill=rgb(INK))
	im.paste(kare(sayfa, n, w, h - 16).convert("RGB"), (x, y + 16)); d.rectangle([x, y, x + w - 1, y + 14], fill=rgb(c)); d.line([x, y, x + w - 1, y], fill=mix(c, "ffffff", .5), width=2)
	d.rectangle([x + w - 15, y + 3, x + w - 5, y + 12], fill=rgb("e8434f"), outline=rgb(INK))
	if ad: write_on(im, x + 6, y - 2, ad, "fff6e4", 1, False)


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	rng = random.Random(13)
	s = Scene(W, H, 5).sky([(0, "3a3478"), (H, "8a5aa8")], 24, 7, 3)
	d = ImageDraw.Draw(s.im)
	# Duvar: sönük masaüstü simgeleri.
	for i in range(20, W, 58):
		for j in range(18, H - 40, 52):
			c = mix(TINT[(i // 58 + j // 52) % 4], "4a3f88", .72); d.rounded_rectangle([i, j, i + 26, j + 22], 4, fill=c); d.rectangle([i + 5, j + 27, i + 21, j + 29], fill=c); d.rectangle([i + 7, j + 8, i + 10, j + 12], fill=rgb("3a3478")); d.rectangle([i + 16, j + 8, i + 19, j + 12], fill=rgb("3a3478"))
	# Kablolar ekranların arkasından geçer.
	for i in range(11):
		a = rng.randrange(W); b = rng.randrange(W); sag = rng.randrange(60, 170); pts = [(a + (b - a) * t / 16, 20 + math.sin(t / 16 * math.pi) * sag + i * 9) for t in range(17)]
		d.line(pts, fill=rgb(INK), width=7); d.line(pts, fill=rgb(rng.choice(TINT + ("5fd86a",))), width=3)
	# Ortada iç içe dört pencere: her biri ötekinin içinde, sonuncuda bütün pencereler.
	mx, my = W // 2 - 128, 40
	pencere(s.im, mx, my, 176, 132, "dunya", 0, TINT[0], "YAĞMUR"); pencere(s.im, mx + 104, my + 62, 176, 132, "dunya", 1, TINT[1], "ÇÖL")
	ov = (mx + 104, my + 78, 72, 54); s.im.paste(kare("kesisim", 1, ov[2], ov[3]).convert("RGB"), (ov[0], ov[1])); d = ImageDraw.Draw(s.im); d.rectangle([ov[0] - 2, ov[1] - 2, ov[0] + ov[2] + 1, ov[1] + ov[3] + 1], outline=rgb("fff6e4"), width=3)
	koy(s.im, "canli", 1, ov[0] + 36, ov[1] + 58, 44)
	# Sol ve sağ: yamuk yığılmış tüplü ekranlar.
	H0 = H - 24
	for x0, y0, w0, h0, sa, n, c in ((18, H0 - 92, 118, 92, "dunya", 3, "e0d4c0"), (30, H0 - 176, 104, 84, "kesisim", 10, "c8bca8"), (12, H0 - 250, 96, 74, "dunya", 2, "d8ccb8"), (138, H0 - 74, 92, 74, "kesisim", 7, "cfc4b4"), (W - 142, H0 - 98, 122, 98, "dunya", 1, "d8ccb8"), (W - 128, H0 - 180, 106, 82, "kesisim", 5, "e0d4c0"), (W - 120, H0 - 252, 92, 72, "dunya", 0, "c8bca8"), (W - 238, H0 - 70, 92, 70, "kesisim", 9, "e0d4c0")): tup(s.im, x0, y0, w0, h0, sa, n, c)
	koy(s.im, "canli", 14, 184, H0 - 70, 52); koy(s.im, "canli", 21, W - 192, H0 - 66, 50, 0, True)
	d = ImageDraw.Draw(s.im)
	# Zemin: tuş takımı.
	d.rectangle([0, H0, W, H], fill=rgb("4a3f78"))
	for i in range(0, W, 30): d.rounded_rectangle([i + 2, H0 + 2, i + 27, H - 3], 4, fill=rgb("f0e4d0" if (i // 30) % 5 else "ff9fc0"), outline=rgb(INK)); d.rectangle([i + 6, H0 + 5, i + 20, H0 + 7], fill=rgb("ffffff"))
	for px, n, big in ((262, 19, 82), (330, 11, 70), (W - 268, 3, 78)): koy(s.im, "canli", n, px, H - 6, big)
	s.settle("1c1440", .14, .08)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	a, b = sorted((at(12), at(146)))
	for i in range(a, b, 32): slab(d, i, H - 150, i + 32, H, mix("4a4a8a", INK, .1 + .1 * ((i // 32) % 2)))
	slab(d, a - 6, H - 160, b + 8, H - 148, "8fc8ff")
	write_on(im, (a + b) // 2, H - 142, "ÜST ÜSTE KOYMAYIN", "ffe6a8", 1)
	la, lb = sorted((at(392), at(500))); mid = (la + lb) // 2
	# Üst üste konmuş üç pencere, en üstte kardan adam tatilde.
	for i, (n, c) in enumerate(((3, TINT[3]), (2, TINT[2]), (1, TINT[1]))): pencere(im, la - 4 + i * 9, H - 62 - i * 30, lb - la - 14, 60, "dunya", n, c)
	koy(im, "canli", 19, mid + 6, H - 120, 72)
	# Tavandan sarkan dev imleç.
	cx = at(226)
	for j in range(6): d.ellipse([cx - 5, j * 9 - 4, cx + 5, j * 9 + 7], outline=rgb(INK), width=4); d.ellipse([cx - 4, j * 9 - 3, cx + 4, j * 9 + 6], outline=rgb("c0c8d8"), width=2)
	koy(im, "sey", 3, cx + 6, 138, 92)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	tup(im, -30, H - 96, 110, 100, "dunya", 2); tup(im, W - 84, H - 88, 110, 92, "dunya", 3)
	d = ImageDraw.Draw(im)
	boru(d, [(W - 30, -10), (W - 30, 60), (W + 20, 60)], "4a4a8a", 20)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("140e20")), .3); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "piksel"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "piksel" in names:
		kat3.dok("piksel")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_%s_arka.png" % KEY)).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_%s_orta.png" % KEY))
			back.alpha_composite(mid, (30, 12)); coin = Image.open(os.path.join(ART, "piksel.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
