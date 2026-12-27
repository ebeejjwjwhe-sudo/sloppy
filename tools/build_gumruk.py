"""9. katın odası ve parası • python -X utf8 tools/build_gumruk.py [oda|pul|önizleme.png]

Oda: gece gümrük salonu (oda_gumruk_arka, orta, cerceve, on). Para: PUL, tırtıklı damga pulu (4 kare).
Alanı ve adı build_world3.py ROOMS satırından okur; oradan sonra 'kesit' de yeniden çizilmelidir.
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
from build_kat4 import boru, pencere
from build_world3 import ART, P, slab, write_on
from pixel_lab import INK, mix, ramp, rgb
from pixel_scene import Scene

KEY = "gumruk"
world.LOOK[KEY] = ("2f8a7a", "b8784a", "5a3430")


def pul(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4))
	s.brick(0, 0, 0, 6.4, 7.4, 1.4, "f4ecdc", .6)
	for side in (-1, 1):
		for k in (-5, -1.7, 1.7, 5):
			s.disc3(side * 6.4, k, 0, 1.2, 1.5, "f4ecdc", .4)
		s.fresh().brick(0, 0, side * 1.6, 4, 5, .6, "3fc8a8", .6)
		s.fresh().disc3(0, 0, side * 2.3, 2.2, .5, "fff2d7", .4)
	s.bake().cut()
	return s


cast.PAGES3["pul"] = (pul, 4)


def kisi(d, cx, foot, tall, c, kol, goz):
	"""Bekleyen yolcu: çok kollu karaltı, camdan gelen ışıkla kenarı parlar."""
	t = ramp(c)
	w = tall * .3
	for i in range(kol):
		side = -1 if i % 2 else 1
		y = foot - tall * .62 + (i // 2) * 13
		ex, ey = cx + side * (w + 20 + (i // 2) * 3), y - 16 + (i // 2) * 12
		for wide, tint in ((9, rgb(INK)), (5, t[2])): d.line([(cx + side * w * .7, y), (cx + side * (w + 10), y + 5), (ex, ey)], fill=tint, width=wide, joint="curve")
		d.ellipse([ex - 6, ey - 6, ex + 6, ey + 6], fill=t[3], outline=rgb(INK), width=2)
	for side in (-1, 1): d.rectangle([cx + side * w * .45 - 5, foot - tall * .2, cx + side * w * .45 + 5, foot], fill=t[1], outline=rgb(INK), width=2)
	d.rounded_rectangle([cx - w, foot - tall, cx + w, foot - tall * .14], int(w * .8), fill=t[2], outline=rgb(INK), width=2)
	d.arc([cx - w + 4, foot - tall + 4, cx + w - 4, foot - tall * .3], 190, 280, fill=t[4], width=3)
	for i in range(goz):
		ex = cx + (i - (goz - 1) / 2) * 15; ey = foot - tall * .76
		d.ellipse([ex - 7, ey - 7, ex + 7, ey + 7], fill=rgb("fff6e4"), outline=rgb(INK), width=2); d.rectangle([ex, ey - 1, ex + 3, ey + 3], fill=rgb(INK))
	d.arc([cx - 9, foot - tall * .66, cx + 9, foot - tall * .5], 20, 160, fill=rgb(INK), width=2)


def bavul(d, x, y, w, h, c, goz=False):
	d.rounded_rectangle([x + w * .34, y - 10, x + w * .66, y + 6], 4, outline=rgb(INK), width=4)
	slab(d, x, y, x + w, y + h, c)
	for k in (.2, .8): d.rectangle([x + w * k - 3, y + 2, x + w * k + 2, y + h - 2], fill=ramp(c)[1])
	if goz:
		for k in (.38, .62): d.ellipse([x + w * k - 6, y + h * .25, x + w * k + 6, y + h * .25 + 12], fill=rgb("fff6e4"), outline=rgb(INK), width=2); d.rectangle([x + w * k, y + h * .25 + 4, x + w * k + 3, y + h * .25 + 8], fill=rgb(INK))


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	rng = random.Random(9)
	s = Scene(W, H, 5).sky([(0, "122040"), (H * .45, "2c5068"), (H * .75, "5f8a84"), (H, "5f8a84")], 26, 8, 3)
	d = ImageDraw.Draw(s.im)
	for i in range(70): a, b = rng.randrange(W), rng.randrange(150); d.rectangle([a, b, a + 1, b + 1], fill=rgb(rng.choice(("d8f0f0", "8fc0c8"))))
	# Camın dışında şehir ve kendi bavulunu taşıyan uçak.
	for a in range(-10, W, 46):
		top = 150 + rng.randrange(-34, 40); d.rectangle([a, top, a + 40, 262], fill=rgb("1f3454"))
		for i in range(a + 6, a + 34, 10):
			for j in range(top + 8, 250, 14):
				if rng.random() < .4: d.rectangle([i, j, i + 4, j + 5], fill=rgb(rng.choice(("ffd88a", "79b8c0"))))
	d.polygon([(596, 74), (566, 44), (582, 44), (622, 72)], fill=ramp("d8dce8")[2], outline=rgb(INK))
	d.rounded_rectangle([590, 66, 734, 98], 15, fill=ramp("e8ecf4")[3], outline=rgb(INK), width=2)
	d.polygon([(650, 88), (612, 124), (634, 124), (692, 90)], fill=ramp("c0c8d8")[2], outline=rgb(INK))
	for i in range(6): d.rectangle([616 + i * 14, 76, 622 + i * 14, 83], fill=rgb("2f6a8a"))
	d.ellipse([706, 72, 720, 86], fill=rgb("fff6e4"), outline=rgb(INK), width=2); d.rectangle([714, 77, 717, 81], fill=rgb(INK))
	# Cam kayıtları.
	for i in range(-6, W, 118): slab(d, i, 0, i + 13, 262, "4a5a78")
	slab(d, 0, 254, W, 268, "5a6c8c")
	d.rectangle([0, 268, W, H], fill=rgb("5a4450"))
	for j in range(268, H, 24): d.line([0, j, W, j], fill=rgb("46343f"), width=2)
	# Geliş tahtası: herkes ne yazdıysa o.
	for i in (62, 318): d.rectangle([i, 0, i + 6, 30], fill=rgb(INK))
	slab(d, 22, 26, 362, 138, "202a3c"); d.rectangle([28, 32, 356, 50], fill=rgb("2f8a7a")); write_on(s.im, 192, 37, "GELİŞ", "fff6e4", 1)
	for i, (a, b, c) in enumerate((("8 KOL", "2 KOL", "GEÇTİ"), ("1 GÖZ", "5 GÖZ", "GEÇTİ"), ("30 KİŞİ", "1 KİŞİ", "GEÇTİ"), ("BİNA", "CEPTE", "GEÇTİ"))):
		yy = 59 + i * 19; write_on(s.im, 36, yy, a, "ffcf5a", 1, False); write_on(s.im, 124, yy, ">", "a8bcd8", 1, False); write_on(s.im, 160, yy, b, "ffcf5a", 1, False); write_on(s.im, 288, yy, c, "7fe0a0", 1, False)
	# Sırada bekleyenler.
	for cx, tall, c, kol, goz in ((66, 116, "8a5a9c", 6, 1), (166, 92, "4f8a6a", 2, 3), (262, 126, "b8683c", 8, 2), (470, 100, "3f7a9a", 3, 5), (572, 122, "a84a5c", 6, 2), (690, 90, "7a8a4a", 4, 1), (778, 114, "6a5aa0", 5, 3)):
		kisi(d, cx, H - 24, tall, c, kol, goz)
	for i in range(40, W, 130):
		slab(d, i, H - 76, i + 8, H - 8, "c89a3c"); d.ellipse([i - 3, H - 84, i + 11, H - 70], fill=ramp("e8b84c")[3], outline=rgb(INK), width=2)
		d.arc([i + 4, H - 104, i + 134, H - 48], 15, 165, fill=rgb(INK), width=9); d.arc([i + 4, H - 103, i + 134, H - 50], 15, 165, fill=ramp("b8324a")[2], width=5)
	s.settle("18182c", .16, .08)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	# Dosyanın asıldığı pano.
	a, b = sorted((at(12), at(146)))
	for i in range(a, b, 32): slab(d, i, H - 150, i + 32, H, mix("4a6a70", INK, .1 + .1 * ((i // 32) % 2)))
	slab(d, a - 6, H - 160, b + 8, H - 148, "e0a848")
	write_on(im, (a + b) // 2, H - 142, "BEYANSIZ GEÇİLMEZ", "ffe6a8")
	# Bagaj bandı: makinenin ötesinde duvara girer.
	la, lb = sorted((at(386), at(500)))
	top = H - 62
	slab(d, la, top, lb, H - 4, "56627c")
	for i in range(la + 8, lb - 14, 22): d.ellipse([i, top + 18, i + 14, top + 32], fill=ramp("8c98ae")[3], outline=rgb(INK), width=2)
	slab(d, la - 4, top - 4, lb, top + 10, "2c3444")
	for i in range(la, lb - 8, 18): d.line([i, top - 2, i + 6, top + 8], fill=rgb("56627c"), width=2)
	bavul(d, la + 14, top - 52, 62, 48, "b8603c", True); bavul(d, la + 92, top - 40, 48, 36, "3f8a7a")
	# Bandın üstünde röntgen kapısı.
	slab(d, lb - 74 if x > 0 else la, top - 104, lb if x > 0 else la + 6, top - 4, "3c4a5c")
	# Tepeden sarkan dev kaşe.
	cx = at(226)
	d.rectangle([cx - 4, 0, cx + 4, 46], fill=rgb(INK)); d.rectangle([cx - 2, 0, cx + 1, 46], fill=ramp("8c98ae")[3])
	d.ellipse([cx - 24, 34, cx + 24, 72], fill=ramp("c8743c")[2], outline=rgb(INK), width=2); d.arc([cx - 18, 39, cx + 10, 64], 180, 280, fill=ramp("c8743c")[4], width=3)
	d.polygon([(cx - 10, 68), (cx + 10, 68), (cx + 26, 92), (cx - 26, 92)], fill=ramp("a85c30")[2], outline=rgb(INK))
	slab(d, cx - 58, 92, cx + 58, 112, "2f8a7a"); d.rectangle([cx - 52, 112, cx + 52, 117], fill=rgb("d8344a")); write_on(im, cx, 99, "ŞRAK", "fff6e4")
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	bavul(d, -30, H - 88, 104, 88, "6a4430"); bavul(d, 10, H - 134, 70, 46, "2f5a5a"); bavul(d, W - 78, H - 70, 100, 80, "4a3a60")
	boru(d, [(W - 30, -10), (W - 30, 60), (W + 20, 60)], "4a5670", 20)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("140e20")), .3); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "pul"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "pul" in names:
		kat3.dok("pul")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_gumruk_arka.png")).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_gumruk_orta.png"))
			back.alpha_composite(mid, (30, 12)); coin = Image.open(os.path.join(ART, "pul.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
