"""16. katın odası ve parası • python -X utf8 tools/build_depo.py [oda|koli|önizleme.png]

Oda: kargo deposu (oda_depo_arka, orta, cerceve, on). Para: KOLİ, dönen küçük kutu (4 kare).
Organlar ve kamyon tools/build_nakliyat.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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
from pixel_lab import INK, mix, rgb
from pixel_scene import Scene

KEY = "depo"
world.LOOK[KEY] = ("d8894a", "6fd0ff", "4a3040")
TINT = ("6fd0ff", "ff6f8f", "ffc06a", "8fe07a")


def koli(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 8 + .3, .45))
	s.brick(0, 0, 0, 4.9, 4.4, 4.9, "d8a060", .6); s.brick(0, 0, 0, 1.2, 4.8, 5.3, "fff0c0", .4)
	s.bake().cut()
	return s


cast.PAGES3["koli"] = (koli, 4)
SIZE = {"organ": (96, 96), "kamyon": (96, 96), "ev": (144, 160), "yol": (96, 96), "simge": (64, 64)}


def koy(im, sayfa, n, x, foot, size=96, ayna=False, turn=0):
	page = Image.open(os.path.join(ART, "nk_%s.png" % sayfa)).convert("RGBA"); cw, ch = SIZE[sayfa]
	part = page.crop((n * cw, 0, n * cw + cw, ch)).resize((size, size * ch // cw), 0)
	if ayna: part = part.transpose(Image.FLIP_LEFT_RIGHT)
	if turn: part = part.rotate(turn)
	im.paste(part, (int(x - part.width / 2), int(foot - part.height)), part)


def raf(im, x, y, w, rows, seed):
	"""Koli dolu demir raf; aralardan organlar bakar."""
	d = ImageDraw.Draw(im); r = random.Random(seed); h = 58
	for j in range(rows):
		a = y + j * h
		d.rectangle([x, a, x + w, a + h], fill=rgb("3a2634"))
		i = x + 6
		while i < x + w - 40:
			if r.random() < .42: koy(im, "organ", r.choice((0, 1, 3, 4, 6, 7, 9, 10)), i + 20, a + h - 4, 44); d = ImageDraw.Draw(im); i += 46
			else:
				k = r.choice((30, 38, 46)); q = r.choice((26, 34, 42)); slab(d, i, a + h - 4 - q, i + k, a + h - 4, ("d8a060", "c88a4a", "e8b878")[r.randrange(3)]); d.rectangle([i + k // 2 - 3, a + h - 3 - q, i + k // 2 + 3, a + h - 6], fill=rgb("fff0c0")); i += k + 5
		slab(d, x - 4, a + h - 5, x + w + 4, a + h + 3, "f08a3a")
	for i in (x - 5, x + w - 3): slab(d, i, y - 8, i + 9, y + rows * h + 4, "5a70b8")


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	s = Scene(W, H, 5).sky([(0, "8a5a4a"), (H, "b8805a")], 24, 7, 3)
	d = ImageDraw.Draw(s.im); H0 = H - 30
	for i in range(0, W, 26): d.line([i, 0, i, H0], fill=rgb("7a4c40"), width=3)
	raf(s.im, 14, 40, 206, 5, 4); raf(s.im, W - 224, 40, 206, 5, 9)
	# Ortada açık depo kapısı: dışarıda yüzü eksik ev ve yol.
	mx = W // 2; d = ImageDraw.Draw(s.im); a, b, t = mx - 128, mx + 128, 56
	slab(d, a - 12, t - 12, b + 12, H0, "5a70b8")
	sky = Image.open(os.path.join(ART, "nk_gok.png")).convert("RGBA"); view = sky.crop((0, 0, 640, 338)); view.alpha_composite(sky.crop((640, 0, 1280, 338))); s.im.paste(view.crop((250, 338 - (H0 - t), 250 + b - a, 338)).convert("RGB"), (a, t))
	d = ImageDraw.Draw(s.im); d.rectangle([a, H0 - 30, b, H0], fill=rgb("5a5470")); [d.rectangle([a + 8 + i * 52, H0 - 17, a + 36 + i * 52, H0 - 13], fill=rgb("ffe27a")) for i in range(5)]
	koy(s.im, "ev", 0, mx + 58, H0 - 22, 128); koy(s.im, "organ", 1, mx + 34, H0 - 84, 34); koy(s.im, "organ", 3, mx + 58, H0 - 38, 40)
	d = ImageDraw.Draw(s.im); d.ellipse([mx + 68, H0 - 118, mx + 96, H0 - 90], outline=rgb(INK), width=3)
	koy(s.im, "kamyon", 0, mx - 58, H0 - 34, 92); koy(s.im, "organ", 1, mx - 84, H0 - 4, 42); koy(s.im, "organ", 1, mx - 34, H0 - 4, 42); koy(s.im, "organ", 10, mx - 58, H0 - 118, 44)
	d = ImageDraw.Draw(s.im)
	for i in range(4): slab(d, a - 12, t - 12 + i * 7, b + 12, t - 4 + i * 7, ("c8d0e8", "a8b4d0")[i % 2])
	slab(d, mx - 118, 6, mx + 118, 32, "e8434f"); write_on(s.im, mx, 12, "PARÇASI KENDİNDEN", "fff6e4", 1)
	d = ImageDraw.Draw(s.im); d.rectangle([0, H0, W, H], fill=rgb("6a4a4a")); d.line([0, H0, W, H0], fill=rgb(INK), width=3)
	for i in range(0, W, 40): d.polygon([(i, H0 + 4), (i + 18, H0 + 4), (i + 8, H), (i - 10, H)], fill=rgb("ffc93a"))
	s.settle("2c1420", .1, .06)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	# Kantarlı tezgâh.
	a, b = sorted((at(12), at(146)))
	for i in range(a, b, 32): slab(d, i, H - 150, i + 32, H, ("c8844a", "b8743c")[(i // 32) % 2])
	slab(d, a - 6, H - 160, b + 8, H - 148, "f0b070"); koy(im, "simge", 0, a + 34, H - 74, 52); koy(im, "simge", 3, b - 34, H - 74, 52)
	la, lb = sorted((at(392), at(500))); mid = (la + lb) // 2
	koy(im, "yol", 0, mid, H, 118); koy(im, "yol", 12, mid + 34, H, 72); koy(im, "organ", 4, mid - 8, H - 104, 54)
	# Vinçten sarkan organ demeti.
	d = ImageDraw.Draw(im); cx = at(306); d.line([cx, 0, cx, 34], fill=rgb(INK), width=9); d.line([cx, 0, cx, 34], fill=rgb("ffc93a"), width=4)
	koy(im, "organ", 10, cx, 104, 76, turn=180)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H))
	for side in (0, 1):
		cx = 40 if side == 0 else W - 40
		for i, n in enumerate((0, 6, 0, 12, 0)): koy(im, "yol", n, cx + (-8, 9, 4, -6, 3)[i], H - i * 74 + 6, 100, side == 1)
	koy(im, "organ", 1, 60, H - 120, 58); koy(im, "organ", 13, W - 62, H - 196, 58)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("2c1420")), .32); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "koli"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "koli" in names:
		kat3.dok("koli")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_%s_arka.png" % KEY)).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_%s_orta.png" % KEY))
			back.alpha_composite(mid, (0, 12)); coin = Image.open(os.path.join(ART, "koli.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
