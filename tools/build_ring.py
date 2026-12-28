"""18. katın odası ve parası • python -X utf8 tools/build_ring.py [oda|kemer|önizleme.png]

Oda: güreş salonunun girişi, kapının ucunda ring (oda_ring_arka, orta, cerceve, on). Para: KEMER, sallanan şampiyonluk kemeri (4 kare).
Güreşçiler tools/build_gures.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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

KEY = "ring"
world.LOOK[KEY] = ("c8503f", "fff6e4", "3a2444")
SIZE = {"guresci": 96, "sey": 96, "simge": 64}


def kemer(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(math.sin(f * math.pi / 2) * .7, .2))
	s.brick(0, 0, 0, 8.4, 2.4, .8, "8a3a2a", .4); s.brick(0, 0, 1.0, 3.9, 4.0, .9, "ffd23a", .9); s.brick(0, 0, 2.0, 1.6, 1.7, .6, "e8434f", .5)
	for q in (-1, 1): s.brick(q * 6.0, 0, .9, 1.3, 2.0, .6, "ffd23a", .6)
	s.bake().cut()
	return s


cast.PAGES3["kemer"] = (kemer, 4)


def koy(im, sayfa, n, x, foot, size=96, ayna=False, turn=0):
	cw = SIZE[sayfa]; page = Image.open(os.path.join(ART, "gr_%s.png" % sayfa)).convert("RGBA")
	part = page.crop((n * cw, 0, n * cw + cw, cw)).resize((size, size), 0)
	if ayna: part = part.transpose(Image.FLIP_LEFT_RIGHT)
	if turn: part = part.rotate(turn)
	im.paste(part, (int(x - part.width / 2), int(foot - part.height)), part)


def cizgi(d, a, b, c, w):
	d.line([a, b], fill=rgb(INK), width=w + 5); d.line([a, b], fill=rgb(c), width=w)


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	s = Scene(W, H, 5).sky([(0, "4a2f5e"), (H, "7a4470")], 24, 7, 3)
	d = ImageDraw.Draw(s.im); H0 = H - 30
	for i in range(0, W, 56): d.rectangle([i, 0, i + 27, H0], fill=rgb("442a58"))
	# Afişler: dövüşecekler.
	for i, (px, who) in enumerate(((26, 18), (118, 19), (W - 196, 20), (W - 104, 21))):
		slab(d, px, 26 + i % 2 * 14, px + 78, 146 + i % 2 * 14, ("e8434f", "ffc93a", "3f9ff0", "3fbf8a")[i]); d.rectangle([px + 8, 36 + i % 2 * 14, px + 70, 116 + i % 2 * 14], fill=rgb("fff6e4")); koy(s.im, "guresci", who, px + 39, 118 + i % 2 * 14, 78); d = ImageDraw.Draw(s.im); write_on(s.im, px + 39, 124 + i % 2 * 14, ("BURUN", "BEBE", "HALI", "SANDIK")[i], "2f2440", 1)
	# Ortada salonun kapısı: ucunda ring.
	mx = W // 2; d = ImageDraw.Draw(s.im); a, b, t = mx - 168, mx + 168, 48
	slab(d, a - 14, t - 14, b + 14, H0, "c8503f")
	back = Image.open(os.path.join(ART, "gr_salon.png")).convert("RGB"); hh = min(338, H0 - t); k = back.crop((152, 338 - hh, 488, 338))
	d.rectangle([a, t, b, H0], fill=rgb("3a2444")); s.im.paste(k, (a, t)); d = ImageDraw.Draw(s.im)
	fy = H0 - 34; d.polygon([(a + 26, fy - 14), (b - 26, fy - 14), (b, fy + 10), (a, fy + 10)], fill=rgb("f0e4e8")); d.rectangle([a, fy + 10, b, H0], fill=rgb("3f5ad0")); d.line([a, fy + 10, b, fy + 10], fill=rgb(INK), width=4); [d.line([q, fy + 14, q, H0], fill=rgb("3448b0"), width=3) for q in range(a + 14, b, 24)]
	for q in (a + 22, b - 22): koy(s.im, "sey", 12, q, fy + 6, 110)
	d = ImageDraw.Draw(s.im)
	for i, c in enumerate(("e8434f", "fff6e4", "5fa8ff")): cizgi(d, (a + 34, fy - 84 + i * 24), (b - 34, fy - 84 + i * 24), c, 4)
	# İki güreşçi el ele, üçüncüsü havada.
	for (p0, p1, c) in (((mx - 86, fy - 40), (mx - 46, fy - 62), "ffcfa0"), ((mx - 12, fy - 52), (mx + 36, fy - 96), "ff9cc4")): cizgi(d, p0, p1, c, 9)
	koy(s.im, "guresci", 0, mx - 104, fy + 4, 100); koy(s.im, "guresci", 5, mx - 24, fy + 4, 92); koy(s.im, "guresci", 10, mx + 62, fy - 50, 92, turn=-24); koy(s.im, "sey", 1, mx - 44, fy - 44, 34); koy(s.im, "sey", 0, mx + 110, fy - 92, 42, turn=-50); koy(s.im, "guresci", 16, mx + 116, fy + 4, 86)
	d = ImageDraw.Draw(s.im); slab(d, mx - 128, 2, mx + 128, 30, "ffc93a"); write_on(s.im, mx, 9, "ALTI PARMAK SERBEST", "5a2030", 1)
	d = ImageDraw.Draw(s.im); d.rectangle([0, H0, W, H], fill=rgb("6a3a5e")); d.line([0, H0, W, H0], fill=rgb(INK), width=3); d.rectangle([mx - 130, H0 + 2, mx + 130, H], fill=rgb("c8323f"))
	s.settle("241430", .1, .06)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	# Ağırlık sehpası ve bekleyen şampiyon.
	a, b = sorted((at(12), at(146))); m = (a + b) // 2
	[slab(d, q, H - 96, q + 10, H, "8f9cb8") for q in (a + 18, b - 28)]; cizgi(d, (a, H - 100), (b, H - 100), "c8d0e8", 7)
	for q in (a + 4, a + 18, b - 18, b - 4): d.rounded_rectangle([q - 7, H - 134, q + 7, H - 66], 6, fill=rgb("e8434f" if q in (a + 4, b - 4) else "3f6ae0"), outline=rgb(INK), width=3)
	koy(im, "guresci", 20, m, H, 104)
	la, lb = sorted((at(392), at(500))); mid = (la + lb) // 2
	d = ImageDraw.Draw(im); slab(d, mid - 50, H - 60, mid + 50, H, "a8485a"); koy(im, "guresci", 22, mid, H - 56, 116); koy(im, "sey", 5, mid, H - 2, 64); koy(im, "sey", 4, mid + 74 if x < 0 else mid - 74, H, 62)
	d = ImageDraw.Draw(im); cx = at(306); d.line([cx, 0, cx, 34], fill=rgb(INK), width=7); d.line([cx, 0, cx, 34], fill=rgb("ffc93a"), width=3); koy(im, "sey", 8, cx, 104, 76)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H))
	for side in (0, 1):
		cx = 40 if side == 0 else W - 40
		koy(im, "sey", 12, cx, H, 150); koy(im, "guresci", 23 + side, cx, H - 128, 112, side == 1); koy(im, "sey", 0, cx + (16, -16)[side], H - 226, 84)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("241430")), .32); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "kemer"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "kemer" in names:
		kat3.dok("kemer")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_%s_arka.png" % KEY)).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_%s_orta.png" % KEY))
			back.alpha_composite(mid, (0, 12)); front = Image.open(os.path.join(ART, "oda_%s_on.png" % KEY)); coin = Image.open(os.path.join(ART, "kemer.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
