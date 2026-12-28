"""19. katın odası ve parası • python -X utf8 tools/build_sergi.py [oda|muz|önizleme.png]

Oda: müzenin girişi, kapının ucunda heykel taklidi yapan hırsız (oda_sergi_arka, orta, cerceve, on). Para: MUZ, duvara bantlı (4 kare).
Resimler tools/build_muze.py çıktısından alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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
from build_world3 import ART, P, slab, write_on
from pixel_lab import INK, rgb
from pixel_scene import Scene

KEY = "sergi"
world.LOOK[KEY] = ("c8903a", "3a2030", "4a2036")
SIZE = {"hirsiz": 96, "bekci": 96, "eser": 96, "sey": 96}


def muz(f):
	"""Duvara bantlanmış muz, sallanır."""
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(math.sin(f * math.pi / 2) * .6, .15))
	for i in range(9):  # hilal: uçları yukarı
		a = math.pi * (.06 + i * .11); r = (1.1, 1.7, 2.2, 2.5, 2.6, 2.5, 2.2, 1.7, 1.1)[i]
		s.brick(-math.cos(a) * 6.8, math.sin(a) * 6.2 - 3.4, 0, r, r, 1.3, "6a4a2a" if i in (0, 8) else "ffe14a", .9)
	s.brick(0, 2.4, 1.8, 1.2, 4.2, .4, "e8434f", .5)
	s.bake().cut()
	return s


cast.PAGES3["muz"] = (muz, 4)


def koy(im, sayfa, n, x, foot, size=96, ayna=False, turn=0):
	cw = SIZE[sayfa]; page = Image.open(os.path.join(ART, "mz_%s.png" % sayfa)).convert("RGBA")
	part = page.crop((n * cw, 0, n * cw + cw, cw)).resize((size, size), 0)
	if ayna: part = part.transpose(Image.FLIP_LEFT_RIGHT)
	if turn: part = part.rotate(turn)
	im.paste(part, (int(x - part.width / 2), int(foot - part.height)), part)


def cizgi(d, a, b, c, w):
	d.line([a, b], fill=rgb(INK), width=w + 5); d.line([a, b], fill=rgb(c), width=w)


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	s = Scene(W, H, 5).sky([(0, "5a2038"), (H, "7a3048")], 24, 7, 3)
	d = ImageDraw.Draw(s.im); H0 = H - 30
	for i in range(0, W, 44):
		for j in range(10, H0 - 60, 40): q = 22 if (j // 40) % 2 else 0; d.polygon([(i + q, j - 9), (i + q + 6, j), (i + q, j + 9), (i + q - 6, j)], fill=rgb("8a3a54"))
	d.rectangle([0, H0 - 74, W, H0], fill=rgb("4a2036")); d.rectangle([0, H0 - 80, W, H0 - 72], fill=rgb("c8903a")); d.line([0, H0 - 81, W, H0 - 81], fill=rgb(INK), width=3)
	for i in range(8, W, 62): d.rectangle([i, H0 - 60, i + 46, H0 - 12], outline=rgb("6a3048"), width=4)
	# Duvarda tablolar, biri yerinde yok.
	for px, py, who, z in ((64, 128, 0, 128), (170, 176, 2, 104), (W - 70, 136, 1, 128), (W - 176, 172, 3, 124)): koy(s.im, "eser", who, px, py, z)
	# Ortada büyük salonun kapısı: ucunda hırsız heykel gibi duruyor, bekçi bakıyor.
	mx = W // 2; a, b, t = mx - 150, mx + 150, 52; d = ImageDraw.Draw(s.im)
	slab(d, a - 16, t - 16, b + 16, H0, "f0ece4"); back = Image.open(os.path.join(ART, "mz_salon.png")).convert("RGB"); hh = H0 - t; k = back.crop((170, 0, 470, min(338, hh))); d.rectangle([a, t, b, H0], fill=rgb("9a5e3c")); s.im.paste(k, (a, t))
	d = ImageDraw.Draw(s.im); d.polygon([(mx - 40, t), (mx + 10, t), (mx + 92, H0 - 6), (mx - 74, H0 - 6)], fill=rgb("d89a5e"))
	koy(s.im, "eser", 5, mx - 96, H0 - 96, 84); koy(s.im, "sey", 0, mx - 96, H0 - 26, 84)
	koy(s.im, "sey", 0, mx + 8, H0 - 4, 104); koy(s.im, "hirsiz", 5, mx + 8, H0 - 84, 108); koy(s.im, "eser", 8, mx + 2, H0 - 176, 56); koy(s.im, "bekci", 0, mx + 98, H0 - 6, 104, True); koy(s.im, "sey", 7, mx + 98, H0 - 112, 34)
	d = ImageDraw.Draw(s.im)
	for q in (a - 18, b + 18): slab(d, q - 14, t - 10, q + 14, H0, "f0ece4"); [d.line([q + i * 7, t + 8, q + i * 7, H0 - 10], fill=rgb("b8b0c8"), width=2) for i in (-1, 0, 1)]
	slab(d, mx - 96, 2, mx + 96, 32, "ffe14a"); write_on(s.im, mx, 10, "LÜTFEN DOKUNMA", "5a2030", 1)
	d = ImageDraw.Draw(s.im); d.rectangle([0, H0, W, H], fill=rgb("8a4a3a")); d.line([0, H0, W, H0], fill=rgb(INK), width=3); d.rectangle([mx - 130, H0 + 2, mx + 130, H], fill=rgb("c8323f"))
	s.settle("30101e", .1, .06)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	# Kaidede dev bebek, ipin arkasında; öbür uçta sandıklar ve altın klozet.
	m = at(76); koy(im, "sey", 0, m, H, 132); koy(im, "eser", 18, m, H - 96, 132); koy(im, "sey", 8, m, H, 92)
	mid = at(446); d = ImageDraw.Draw(im); slab(d, mid - 62, H - 62, mid + 4, H, "b0703c"); slab(d, mid + 10, H - 44, mid + 62, H, "a0602c"); koy(im, "eser", 15, mid - 28, H - 58, 110); koy(im, "eser", 9, mid + 36, H - 40, 84)
	koy(im, "sey", 2, at(306), 96, 72)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H))
	for side in (0, 1):
		cx = 44 if side == 0 else W - 44
		koy(im, "sey", 0, cx, H, 156); koy(im, "eser", (16, 17)[side], cx, H - 128, 140, side == 0)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("30101e")), .32); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "muz"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "muz" in names:
		kat3.dok("muz")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_%s_arka.png" % KEY)).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_%s_orta.png" % KEY))
			back.alpha_composite(mid, (0, 12)); front = Image.open(os.path.join(ART, "oda_%s_on.png" % KEY)); coin = Image.open(os.path.join(ART, "muz.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
