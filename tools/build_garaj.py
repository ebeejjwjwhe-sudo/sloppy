"""10. katın odası ve parası • python -X utf8 tools/build_garaj.py [oda|jant|önizleme.png]

Oda: otoyol kenarında akşam lastikçisi (oda_garaj_arka, orta, cerceve, on). Para: JANT, dönen teker (4 kare).
Gökyüzü ve araçlar tools/build_asfalt.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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

KEY = "garaj"
world.LOOK[KEY] = ("c8503c", "e8a03c", "4a3a5c")


def jant(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4))
	s.disc3(0, 0, 0, 7.6, 2.4, "3a3448", .5)
	for side in (-1, 1):
		s.fresh().disc3(0, 0, side * 2.0, 5.2, .7, "e8ecf4", .7)
		for i in range(5):
			a = i * math.tau / 5
			s.fresh().disc3(math.cos(a) * 3.2, math.sin(a) * 3.2, side * 2.8, 1.2, .5, "ff8a5c", .4)
		s.fresh().disc3(0, 0, side * 2.9, 1.3, .5, "ffd84a", .5)
	s.bake().cut()
	return s


cast.PAGES3["jant"] = (jant, 4)


def araba(im, n, x, foot, size=96, ezik=False):
	page = Image.open(os.path.join(ART, "asfalt_araba.png"))
	k = n * 2 + (1 if ezik else 0)
	part = page.crop((k * 96, 0, k * 96 + 96, 96)).resize((size, size), 0)
	im.paste(part, (int(x - size / 2), int(foot - size)), part)


def teker(d, x, y, r, goz=False):
	d.ellipse([x - r, y - r, x + r, y + r], fill=rgb("2c2638"), outline=rgb(INK), width=2)
	d.arc([x - r + 3, y - r + 3, x + r - 3, y + r - 3], 190, 290, fill=rgb("5a5272"), width=3)
	d.ellipse([x - r * .5, y - r * .5, x + r * .5, y + r * .5], fill=ramp("c0c8d8")[2], outline=rgb(INK), width=2)
	if goz:
		for k in (-.22, .22): d.ellipse([x + k * r * 1.4 - 4, y - 4, x + k * r * 1.4 + 4, y + 4], fill=rgb("fff6e4"), outline=rgb(INK)); d.rectangle([x + k * r * 1.4, y - 1, x + k * r * 1.4 + 2, y + 2], fill=rgb(INK))


def yatik(d, x, y, n, w=62):
	for i in range(n):
		yy = y - 17 * (i + 1); ox = (-3, 2, 0, 4, -2)[i % 5]
		d.rounded_rectangle([x - w / 2 + ox, yy, x + w / 2 + ox, yy + 17], 7, fill=rgb("2c2638"), outline=rgb(INK), width=2)
		for k in range(5): d.line([x - w / 2 + ox + 9 + k * 11, yy + 4, x - w / 2 + ox + 5 + k * 11, yy + 13], fill=rgb("5a5272"), width=2)


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	rng = random.Random(10)
	s = Scene(W, H, 5).sky([(0, "2a1a5e"), (H, "e0607e")], 26, 8, 3)
	sky = Image.open(os.path.join(ART, "asfalt_gok.png")).convert("RGB")
	s.im.paste(sky.crop((480 - W // 2, 0, 480 - W // 2 + W, 200)), (0, 20))
	d = ImageDraw.Draw(s.im)
	# Dışarıda otoyol: ufka kadar gidip göğe kıvrılır.
	d.rectangle([0, 214, W, H], fill=rgb("5b2f7e"))
	mid = W // 2 + 40
	for i in range(24, -1, -1):
		k = i / 24; k2 = (i + 1) / 24
		y0, y1 = H - (H - 206) * (1 - (1 - k) ** 2), H - (H - 206) * (1 - max(0, 1 - k2) ** 2)
		a, b = 190 * (1 - k) ** 2 + 9, 190 * max(0, 1 - k2) ** 2 + 9
		d.polygon([(mid - a * 1.1, y0), (mid - b * 1.1, y1), (mid + b * 1.1, y1), (mid + a * 1.1, y0)], fill=rgb("fff1dc" if i % 2 else "e8434f"))
		d.polygon([(mid - a, y0), (mid - b, y1), (mid + b, y1), (mid + a, y0)], fill=rgb("4b4666" if i % 2 else "433e5d"))
	d.line([(mid, 206), (mid + 6, 150), (mid + 40, 96), (mid + 110, 58)], fill=rgb("fff1dc"), width=16, joint="curve"); d.line([(mid, 206), (mid + 6, 150), (mid + 40, 96), (mid + 110, 58)], fill=rgb("4b4666"), width=12, joint="curve")
	araba(s.im, 2, mid - 40, 262, 48); araba(s.im, 4, mid + 34, 246, 40); araba(s.im, 1, mid + 60, 112, 28); araba(s.im, 0, mid - 60, 150, 30)
	d = ImageDraw.Draw(s.im)
	# Garajın içi: iki yanda duvar, üstte sarılmış kepenk.
	for a, b in ((0, 232), (W - 220, W)):
		d.rectangle([a, 0, b, H], fill=rgb("56486e"))
		for j in range(12, H, 26):
			d.line([a, j, b, j], fill=rgb("463a5c"), width=2)
			for i in range(a + (j // 26 % 2) * 22, b, 44): d.line([i, j, i, j + 26], fill=rgb("463a5c"), width=2)
	slab(d, 228, 0, 246, H, "e8a03c"); slab(d, W - 236, 0, W - 218, H, "e8a03c")
	for j in range(0, H, 36):
		for i in (230, W - 234): d.polygon([(i, j), (i + 14, j + 14), (i + 14, j + 28), (i, j + 14)], fill=rgb("2c2638"))
	for j in range(4): slab(d, 226, j * 11, W - 216, j * 11 + 12, "8a94a8" if j % 2 else "a4aec0")
	# Sol duvar: takım panosu, takvim, asılı jantlar.
	slab(d, 24, 58, 206, 150, "b8784a")
	for i, c in enumerate(("c0c8d8", "e8626e", "c0c8d8", "ffd84a", "c0c8d8")):
		cx = 48 + i * 34; d.rectangle([cx - 3, 78, cx + 3, 128], fill=ramp(c)[2], outline=rgb(INK)); d.ellipse([cx - 9, 66, cx + 9, 84], fill=ramp(c)[3], outline=rgb(INK), width=2); d.ellipse([cx - 4, 70, cx + 4, 78], fill=rgb("b8784a"))
	for i in range(3): teker(d, 52 + i * 58, 192, 24, i == 1)
	# Sağ duvar: neon ve fiyat tahtası.
	slab(d, W - 200, 52, W - 26, 104, "2a2040"); d.rounded_rectangle([W - 194, 58, W - 32, 98], 6, outline=rgb("ff6fb0"), width=3); write_on(s.im, W - 113, 64, "LASTİKÇİ", "8ff0ff", 2)
	slab(d, W - 196, 118, W - 34, 196, "f4ead0")
	for i, (a, b) in enumerate((("HAVA", "BEDAVA"), ("ROT", "ROTASIZ"), ("FREN", "YOK"))):
		write_on(s.im, W - 186, 126 + i * 21, a, "3a3050", 1, False); write_on(s.im, W - 106, 126 + i * 21, b, "c8403c", 1, False)
	# Zemin: yağ lekeli beton.
	d.rectangle([0, H - 26, W, H], fill=rgb("6a5c78"))
	for i in range(8): a = rng.randrange(W); d.ellipse([a, H - 22, a + rng.randrange(30, 80), H - 12], fill=rgb("3c3250"))
	# Kaldırıcıda bekleyen minibüs, altında yatan usta.
	for i in (76, 158): slab(d, i, H - 112, i + 12, H - 20, "e8626e")
	slab(d, 50, H - 118, 196, H - 106, "ffd84a"); araba(s.im, 4, 122, H - 114, 96)
	d = ImageDraw.Draw(s.im)
	d.rounded_rectangle([96, H - 40, 152, H - 20], 9, fill=ramp("7de0d0")[2], outline=rgb(INK), width=2); d.ellipse([136, H - 46, 164, H - 18], fill=ramp("7de0d0")[3], outline=rgb(INK), width=2); d.ellipse([146, H - 40, 156, H - 30], fill=rgb("fff6e4"), outline=rgb(INK)); d.rectangle([151, H - 36, 153, H - 33], fill=rgb(INK))
	yatik(d, W - 60, H - 18, 5); yatik(d, W - 134, H - 18, 3)
	s.settle("1c1430", .14, .08)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	a, b = sorted((at(12), at(146)))
	for i in range(a, b, 32): slab(d, i, H - 150, i + 32, H, mix("5c4a6c", INK, .1 + .1 * ((i // 32) % 2)))
	slab(d, a - 6, H - 160, b + 8, H - 148, "e8a03c")
	write_on(im, (a + b) // 2, H - 142, "YOLU EZMEYİN", "ffe6a8")
	la, lb = sorted((at(392), at(500)))
	# Benzin pompası, ağzı var.
	px = (la + lb) // 2 - 8
	slab(d, px - 28, H - 118, px + 28, H - 4, "e8503c"); slab(d, px - 20, H - 108, px + 20, H - 74, "f4ead0"); write_on(im, px, H - 102, "00.0", "3a3050"); write_on(im, px, H - 88, "AÇIM", "c8403c")
	for k in (-11, 11): d.ellipse([px + k - 7, H - 66, px + k + 7, H - 52], fill=rgb("fff6e4"), outline=rgb(INK), width=2); d.rectangle([px + k, H - 60, px + k + 3, H - 56], fill=rgb(INK))
	d.rounded_rectangle([px - 14, H - 44, px + 14, H - 30], 5, fill=rgb("4a1430"), outline=rgb(INK), width=2)
	d.arc([px + 16, H - 100, px + 56, H - 26], 270, 100, fill=rgb(INK), width=6)
	# Tepeden sarkan trafik lambası: üçü de kırmızı.
	cx = at(226)
	d.rectangle([cx - 2, 0, cx + 2, 24], fill=rgb(INK)); slab(d, cx - 17, 22, cx + 17, 110, "3a3450")
	for i in range(3): d.ellipse([cx - 11, 28 + i * 26, cx + 11, 50 + i * 26], fill=rgb("ff5060"), outline=rgb(INK), width=2); d.rectangle([cx - 6, 33 + i * 26, cx - 1, 35 + i * 26], fill=rgb("ffd0d0"))
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	yatik(d, 26, H + 4, 6, 90); yatik(d, W - 24, H + 4, 4, 96)
	boru(d, [(W - 30, -10), (W - 30, 60), (W + 20, 60)], "6a5470", 20)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("140e20")), .3); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "jant"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "jant" in names:
		kat3.dok("jant")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_garaj_arka.png")).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_garaj_orta.png"))
			back.alpha_composite(mid, (30, 12)); coin = Image.open(os.path.join(ART, "jant.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
