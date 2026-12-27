"""12. katın odası ve parası • python -X utf8 tools/build_ornek.py [oda|kemik|önizleme.png]

Oda: yıkılan örnek daire (oda_ornek_arka, orta, cerceve, on). Para: KEMİK, dönen kemik (4 kare).
Köpek ve eşyalar tools/build_gulle.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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
from pixel_lab import INK, mix, ramp, rgb
from pixel_scene import Scene

KEY = "ornek"
world.LOOK[KEY] = ("8a4ab8", "e8a878", "5a3a6a")


def kemik(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4))
	s.bone((-4.6, 0, 0), (4.6, 0, 0), "fff0d0", 2.1)
	for x in (-5.4, 5.4):
		for y in (-2.3, 2.3): s.egg(x, y, 0, 2.7, 2.7, 2.7, "fff6e4", .6)
	s.bake().cut()
	return s


cast.PAGES3["kemik"] = (kemik, 4)


def koy(im, sayfa, n, x, foot, size=96, don=0, ayna=False):
	page = Image.open(os.path.join(ART, "gulle_%s.png" % sayfa)).convert("RGBA")
	h = page.height; part = page.crop((n * h, 0, n * h + h, h)).resize((size, size), 0)
	if ayna: part = part.transpose(Image.FLIP_LEFT_RIGHT)
	if don: part = part.rotate(don, Image.NEAREST, expand=True)
	im.paste(part, (int(x - part.width / 2), int(foot - part.height)), part)


def pati(d, x, y, c, k=1.0):
	d.ellipse([x - 7 * k, y - 4 * k, x + 7 * k, y + 7 * k], fill=c)
	for a in (-8, -3, 3, 8): d.ellipse([x + a * k - 2.6 * k, y - 12 * k + abs(a) * .5 * k, x + a * k + 2.6 * k, y - 6 * k + abs(a) * .5 * k], fill=c)


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	rng = random.Random(12)
	s = Scene(W, H, 5).sky([(0, "7a4a8a"), (H, "e0a08a")], 26, 8, 3)
	d = ImageDraw.Draw(s.im)
	# Çizgili duvar kâğıdı, yer yer sökülmüş.
	for i in range(0, W, 36):
		d.rectangle([i, 0, i + 17, H], fill=rgb("d88a7a")); d.rectangle([i + 18, 0, i + 35, H], fill=rgb("cc7a70"))
		for j in range(14 + (i // 36 % 2) * 20, H, 40): pati(d, i + 9, j, rgb("e8a48c"), .5)
	# Ortada köpek biçiminde delik: öbür oda, sonra öbürü, sonra gökyüzü.
	mx, my = W // 2 + 16, 168
	for k, c in ((1.0, "4a2c4e"), (.94, "f0c890"), (.74, "4a2c4e"), (.69, "7fc0b0"), (.48, "2c3a5a"), (.44, "8fd8ff")):
		r = 118 * k
		pts = []
		for i in range(40):
			a = i / 40 * math.tau; q = r * (1 + .07 * math.sin(i * 7.3) + .05 * math.sin(i * 3.1)); pts.append((mx + math.cos(a) * q * 1.12, my + math.sin(a) * q * .92))
		d.polygon(pts, fill=rgb(c), outline=rgb(INK))
		for e in (-1, 1): d.ellipse([mx + e * 92 * k - 24 * k, my - 108 * k, mx + e * 92 * k + 24 * k, my - 46 * k], fill=rgb(c), outline=rgb(INK) if k == 1 else None)
	d.ellipse([mx + 12, my - 38, mx + 34, my - 16], fill=rgb("fff0a0")); d.rectangle([mx - 48, my + 22, mx + 52, my + 36], fill=rgb("5fae4a"))
	koy(s.im, "esya", 3, mx - 62, my + 78, 52); koy(s.im, "esya", 9, mx + 66, my + 74, 48)
	koy(s.im, "kopek", 6, mx + 4, my + 26, 44)
	d = ImageDraw.Draw(s.im)
	for i in range(46):
		a = rng.random() * math.tau; q = rng.uniform(112, 150); t = rng.randrange(3, 9); px, py = mx + math.cos(a) * q * 1.1, my + math.sin(a) * q * .95
		d.rectangle([px, py, px + t, py + t * .7], fill=rgb(rng.choice(("f0d8c0", "b86a5a", "8a4a4a"))), outline=rgb(INK))
	# Sol: satılık tahtası ve yamuk tablolar.
	slab(d, 28, 34, 196, 104, "f4ead0"); write_on(s.im, 112, 42, "ÖRNEK DAİRE", "c8403c", 1); write_on(s.im, 112, 60, "HASARSIZ", "3a3050", 1); d.line([72, 67, 152, 67], fill=rgb("e8434f"), width=3); write_on(s.im, 112, 80, "HAVADAR", "4f9f5a", 1)
	for px, py, c, n in ((52, 128, "8fd8ff", 4), (116, 138, "ffe27a", 10), (176, 124, "ff9fc0", 8)):
		slab(d, px - 24, py, px + 24, py + 46, "b8783c"); d.rectangle([px - 18, py + 6, px + 18, py + 40], fill=rgb(c)); koy(s.im, "kopek", n, px, py + 41, 36); d = ImageDraw.Draw(s.im)
	# Sağ: tasma askısı ve hasar faturası.
	slab(d, W - 196, 40, W - 30, 54, "8a5a3c")
	for i, c in enumerate(("e8434f", "4f8ff0", "ffc93a", "5fd08a")):
		px = W - 176 + i * 42; d.line([(px, 54), (px, 78)], fill=rgb(INK), width=6); d.line([(px, 54), (px, 78)], fill=rgb(c), width=3); d.ellipse([px - 15, 76, px + 15, 110], outline=rgb(INK), width=8); d.ellipse([px - 14, 77, px + 14, 109], outline=rgb(c), width=5); d.ellipse([px - 4, 106, px + 4, 114], fill=rgb("ffd84a"), outline=rgb(INK))
	slab(d, W - 168, 126, W - 58, 214, "fff6e4"); write_on(s.im, W - 113, 132, "HASAR", "c8403c", 1)
	for i, ne in enumerate(("KOLTUK", "DUVAR", "KOMŞU", "HEPSİ")): write_on(s.im, W - 160, 149 + i * 15, ne, "3a3050", 1, False); d.line([W - 96, 155 + i * 15, W - 66, 155 + i * 15], fill=rgb("e8434f"), width=2)
	# Zemin: parke, pati izi, moloz.
	d.rectangle([0, H - 26, W, H], fill=rgb("8a5a48"))
	for i in range(0, W, 46): d.line([i, H - 26, i - 10, H], fill=rgb("6a4238"), width=2)
	for i in range(9): pati(d, 210 + i * 34, H - 14 + (i % 2) * 5, rgb("5a3430"), .7)
	koy(s.im, "esya", 0, 78, H - 12, 104, 12); koy(s.im, "esya", 2, 172, H - 14, 78, -28); koy(s.im, "esya", 4, W - 70, H - 10, 116, -9); koy(s.im, "esya", 1, W - 160, H - 12, 80, 16)
	d = ImageDraw.Draw(s.im)
	for i in range(34):
		px, t = rng.randrange(W), rng.randrange(4, 12); d.polygon([(px, H - 12), (px + t, H - 14 - t), (px + t * 2, H - 10)], fill=rgb(rng.choice(("e8c0a8", "b86a5a", "f4e4d0"))), outline=rgb(INK))
	s.settle("2a1430", .14, .08)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	a, b = sorted((at(12), at(146)))
	for i in range(a, b, 32): slab(d, i, H - 150, i + 32, H, mix("6a4058", INK, .1 + .1 * ((i // 32) % 2)))
	slab(d, a - 6, H - 160, b + 8, H - 148, "d69af0")
	write_on(im, (a + b) // 2, H - 142, "KÖPEK VAR (2)", "ffe6a8")
	la, lb = sorted((at(392), at(500)))
	# Kulübe: içinden iki göz bakar.
	mid = (la + lb) // 2
	for j in range(4): slab(d, la + 6, H - 72 + j * 17, lb - 6, H - 55 + j * 17, "c98f55" if j % 2 else "b87c48")
	d.polygon([(la - 8, H - 70), (mid, H - 124), (lb + 8, H - 70)], fill=ramp("e8434f")[2], outline=rgb(INK)); d.line([(la, H - 72), (mid, H - 120)], fill=ramp("e8434f")[4], width=3)
	d.ellipse([mid - 24, H - 62, mid + 24, H + 6], fill=rgb(INK))
	for k in (-10, 10): d.ellipse([mid + k - 7, H - 42, mid + k + 7, H - 28], fill=rgb("fff6e4")); d.rectangle([mid + k, H - 37, mid + k + 3, H - 32], fill=rgb(INK))
	slab(d, mid - 22, H - 86, mid + 22, H - 74, "fff0c8"); write_on(im, mid, H - 88, "(2)", "8a4ab8", 1)
	# Tavandan sarkan yıkım güllesi: tasmanın ucunda bir çaydanlık.
	cx = at(226)
	for j in range(7): d.ellipse([cx - 5, j * 9 - 4, cx + 5, j * 9 + 7], outline=rgb(INK), width=4); d.ellipse([cx - 4, j * 9 - 3, cx + 4, j * 9 + 6], outline=rgb("c0c8d8"), width=2)
	koy(im, "kopek", 6, cx, 132, 80)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	koy(im, "esya", 29, 30, H + 6, 118); koy(im, "esya", 29, 40, H - 84, 84, 8); koy(im, "esya", 19, W - 30, H + 6, 132)
	d = ImageDraw.Draw(im)
	boru(d, [(W - 30, -10), (W - 30, 60), (W + 20, 60)], "6a4a78", 20)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("140e20")), .3); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "kemik"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "kemik" in names:
		kat3.dok("kemik")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_ornek_arka.png")).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_ornek_orta.png"))
			back.alpha_composite(mid, (30, 12)); coin = Image.open(os.path.join(ART, "kemik.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
