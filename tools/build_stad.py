"""17. katın odası ve parası • python -X utf8 tools/build_stad.py [oda|kupa|önizleme.png]

Oda: soyunma odası, tünelin ucunda saha (oda_stad_arka, orta, cerceve, on). Para: KUPA, dönen küçük kupa (4 kare).
Futbolcular tools/build_kale.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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

KEY = "stad"
world.LOOK[KEY] = ("4a9a5a", "fff6e4", "24404a")
SIZE = {"oyuncu": 96, "sey": 96, "simge": 64}


def kupa(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4 + .3, .25))
	s.brick(0, -2.6, 0, 3.7, 3.0, 3.7, "ffd23a", .8); s.brick(0, 1.8, 0, 1.2, 2.0, 1.2, "e8a82a", .3); s.brick(0, 5.0, 0, 3.0, 1.2, 3.0, "8a5a3a", .3)
	for q in (-1, 1): s.brick(q * 5.2, -3.0, 0, .8, 2.0, .8, "e8a82a", .3); s.brick(q * 4.2, -1.0, 0, 1.4, .7, .8, "e8a82a", .3)
	s.bake().cut()
	return s


cast.PAGES3["kupa"] = (kupa, 4)


def koy(im, sayfa, n, x, foot, size=96, ayna=False, turn=0):
	cw = SIZE[sayfa]; page = Image.open(os.path.join(ART, "kl_%s.png" % sayfa)).convert("RGBA")
	part = page.crop((n * cw, 0, n * cw + cw, cw)).resize((size, size), 0)
	if ayna: part = part.transpose(Image.FLIP_LEFT_RIGHT)
	if turn: part = part.rotate(turn)
	im.paste(part, (int(x - part.width / 2), int(foot - part.height)), part)


def dolap(im, x, y, w, h, c, dolu, seed):
	"""Açık soyunma dolabı: askıda forma, içinde bakan biri."""
	d = ImageDraw.Draw(im); slab(d, x, y, x + w, y + h, c); d.rectangle([x + 6, y + 8, x + w - 6, y + h - 6], fill=rgb("1c2c3a")); d.rectangle([x + 6, y + 44, x + w - 6, y + 48], fill=rgb(c))
	r = random.Random(seed); q = r.choice(("ffb84a", "5fd0ff", "ff8fc8", "c8e84a")); m = x + w // 2
	koy(im, "sey", r.choice((0, 2, 10)), m, y + 46, 34); d = ImageDraw.Draw(im)
	if dolu >= 0: koy(im, "oyuncu", dolu, m, y + h - 6, 82)
	else: d.polygon([(m - 20, y + 66), (m - 10, y + 58), (m + 10, y + 58), (m + 20, y + 66), (m + 14, y + 78), (m + 11, y + 76), (m + 11, y + 108), (m - 11, y + 108), (m - 11, y + 76), (m - 14, y + 78)], fill=rgb(q), outline=rgb(INK)); write_on(im, m, y + 78, str(r.randrange(2, 99)), "1c2c3a", 1)


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	s = Scene(W, H, 5).sky([(0, "2c5a5a"), (H, "4a8a7a")], 24, 7, 3)
	d = ImageDraw.Draw(s.im); H0 = H - 30
	for j in range(0, H0, 22):
		for i in range(-(j // 22 % 2) * 22, W, 44): d.rectangle([i, j, i + 43, j + 21], outline=rgb("2a5454"))
	c = ("e8434f", "3f8ae0")
	for i, (px, who) in enumerate(((14, 1), (84, -1), (154, 8), (W - 214, 14), (W - 144, -1), (W - 74, 4))): dolap(s.im, px, H0 - 176, 62, 176, c[i % 2], who, i + 3)
	# Ortada tünel: ucunda saha ve kaçan kale.
	mx = W // 2; d = ImageDraw.Draw(s.im); a, b, t = mx - 124, mx + 124, 50
	slab(d, a - 14, t - 14, b + 14, H0, "8f9cb8")
	pitch = Image.open(os.path.join(ART, "kl_saha.png")).convert("RGB"); hh = H0 - t; k = pitch.crop((0, 0, 640, 338)).crop((196, 0, 444, min(338, hh)))
	s.im.paste(k, (a, t))
	if hh > k.height: ImageDraw.Draw(s.im).rectangle([a, t + k.height, b, H0], fill=rgb("52a850"))
	d = ImageDraw.Draw(s.im); gx, gy = mx - 40, H0 - 26
	for q in range(9): d.line([gx - 54 + q * 13, gy - 78, gx - 66 + q * 13, gy - 16], fill=rgb("dfe8f0"), width=1)
	for q in range(5): d.line([gx - 54 - q * 3, gy - 78 + q * 15, gx + 52 - q * 3, gy - 78 + q * 15], fill=rgb("dfe8f0"), width=1)
	for q in (gx - 54, gx + 54): d.line([q, gy - 80, q, gy - 18], fill=rgb(INK), width=11); d.line([q, gy - 80, q, gy - 18], fill=rgb("ffffff"), width=6)
	d.line([gx - 58, gy - 80, gx + 58, gy - 80], fill=rgb(INK), width=11); d.line([gx - 58, gy - 80, gx + 58, gy - 80], fill=rgb("ffffff"), width=6)
	for q in (gx - 54, gx + 58): koy(s.im, "sey", 2, q, gy + 6, 46)
	for q in (gx - 18, gx + 18): koy(s.im, "sey", 3, q, gy - 62, 34)
	koy(s.im, "oyuncu", 13, mx + 82, H0 - 6, 84); koy(s.im, "oyuncu", 5, mx + 34, H0 - 4, 78)
	d = ImageDraw.Draw(s.im); slab(d, mx - 118, 4, mx + 118, 30, "e8434f"); write_on(s.im, mx, 10, "KALEYE SAHİP ÇIK", "fff6e4", 1)
	d = ImageDraw.Draw(s.im); d.rectangle([0, H0, W, H], fill=rgb("35606a")); d.line([0, H0, W, H0], fill=rgb(INK), width=3)
	for i in range(0, W, 34): d.line([i, H0, i - 14, H], fill=rgb("264a54"), width=2)
	s.settle("10242c", .1, .06)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	# Yedek kulübesi.
	a, b = sorted((at(12), at(146)))
	slab(d, a - 4, H - 158, b + 6, H - 146, "ffc93a"); [slab(d, q, H - 146, q + 8, H, "8f9cb8") for q in (a, b - 6)]
	for i in range(3): koy(im, "sey", 14, a + 30 + i * (b - a - 60) // 2, H, 66)
	koy(im, "oyuncu", 10, (a + b) // 2 - 6, H - 22, 82); koy(im, "oyuncu", 0, b - 34, H - 18, 78)
	la, lb = sorted((at(392), at(500))); mid = (la + lb) // 2
	koy(im, "sey", 8, mid, H, 128); koy(im, "sey", 0, mid + 48, H, 44); koy(im, "sey", 1, mid - 46, H, 40)
	d = ImageDraw.Draw(im); cx = at(306); d.line([cx, 0, cx, 30], fill=rgb(INK), width=7); d.line([cx, 0, cx, 30], fill=rgb("ffc93a"), width=3)
	koy(im, "sey", 10, cx, 98, 72)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H))
	for side in (0, 1):
		cx = 40 if side == 0 else W - 40
		for i, n in enumerate((0, 1, 0, 0)): koy(im, "sey", n, cx + (-14, 16, -4, 12)[i], H - (0, 6, 62, 70)[i], 84)
		koy(im, "oyuncu", 19 + side, cx, H - 118, 110, side == 1); koy(im, "sey", 11, cx, H - 224, 90, side == 1)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("10242c")), .32); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "kupa"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "kupa" in names:
		kat3.dok("kupa")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_%s_arka.png" % KEY)).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_%s_orta.png" % KEY))
			back.alpha_composite(mid, (0, 12)); front = Image.open(os.path.join(ART, "oda_%s_on.png" % KEY)); coin = Image.open(os.path.join(ART, "kupa.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
