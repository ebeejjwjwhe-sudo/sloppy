"""4. Kat (Program Dosyaları) • python -X utf8 tools/build_kat4.py [ad ...]

Avlar ve paralar build_kat3 ile aynı yoldan dökülür. Odalar: arka, orta, cerceve, on.
Adlar: paket beta_paket antivirus hizlandirici yama hata | oda_bant oda_cakisma
"""
import math
import os
import random
import sys
from functools import partial

from PIL import Image, ImageDraw

import build_cast3 as cast
import build_kat3 as kat3
import build_world3 as world
from build_cast3 import Lab3, turn3
from build_world3 import ART, P, slab, write_on
from pixel_lab import INK, cry, dead, eye, maw, mix, ramp, rgb, step
from pixel_scene import Scene

KAGIT = "fff2d7"
world.TITLES.update(bant="C:\\Program Dosyaları\\Güncelleme", cakisma="C:\\Program Dosyaları\\Çakışmalar")
world.LOOK.update(bant=("c87a2c", "7c879c", "343c50"), cakisma=("a83244", "8a5a78", "3a2440"))
LEDGES = {"bant": [(214, 62, 66), (326, 78, 122), (434, 64, 66)], "cakisma": [(214, 64, 60), (326, 88, 116), (438, 62, 64)]}


# ---------------------------------------------------------------- avlar

def ayaklar(s, f, y, c, ayak, ara=7):
	for side in (-1, 1):
		q = step(f, 6, 0 if side < 0 else .5)
		a, b = side * ara + q * 6, 23 - max(0, q) * 6
		s.rod(side * ara, y + 9, a, b, c, 4).cut()
		s.ball(a + 2, b + .5, 5, 2.6, ayak).cut()


def paket(f, beta=False):
	"""Kendini kurmaya giden güncelleme. Beta olanın bandı ters yapışmış."""
	s = Lab3(68, 64)
	ah = f == 6
	y = -3 - abs(step(f)) * 2.4 if not ah else 0
	c = "a452e8" if beta else "3f93e4"
	ayaklar(s, f, y, "2c3550", "f4a63c" if not beta else "7bff9a")
	s.at((0, y, 0), turn3(-.42, .22, step(f) * .07))
	s.brick(0, 0, 0, 16, 13, 10, c, 2)
	s.fresh().brick(3, 0, 0, 3.4, 13.4, 10.4, KAGIT if not beta else "ffe14a", 1)
	s.bake().cut().at()
	# Açık kalan kapaklar.
	s.poly([(-15, y - 13), (-24, y - 20), (-11, y - 21), (-4, y - 14)], mix(c, "ffffff", .25)).cut()
	s.poly([(13, y - 14), (23, y - 21), (12, y - 22), (5, y - 15)], mix(c, "ffffff", .1)).cut()
	if ah:
		dead(s, -7, y - 2, 3)
		dead(s, 5, y - 3, 3)
		cry(s, -1, y + 5, 4, 4)
	else:
		eye(s, -7, y - 3, 4.4, (.5, .2), "e8602c")
		eye(s, 5, y - 4, 3.4 if not beta else 5.4, (.5, -.2), "e8602c")
	s.flat()
	s.fr(-13, y + 4, 24, 5, INK).fr(-12, y + 5, 22, 3, "1c2c3c")
	s.fr(-12, y + 5, 21 if not beta else 5 + f * 2, 3, "6fe05a").flat()
	return s


def dovuscu(f, hiz=False):
	"""0-5 koşar, 6 yumruk atar, 7 yer. Kalkanlı antivirüs ya da alevli hızlandırıcı."""
	s = Lab3(76, 72)
	ah, vur = f == 7, f == 6
	y = -4 - abs(step(f)) * 3 if f < 6 else -2
	c = "ff8a2a" if hiz else "3fbf70"
	koyu = "7a2c1c" if hiz else "1d4a58"
	ayaklar(s, f if f < 6 else 0, y + 2, koyu, "f4ecdc", 8)
	if hiz:
		# Egzozdan yanan saç.
		for i in range(4):
			r = 5.5 - i
			s.ball(-15 - i * 5, y - 12 - i * 2 + 2 * step(f, 6, i * .2), r, r - .6, ("ffe56a", "ffb52e", "ff6a2a", "d8362c")[i]).cut()
		s.at((0, y - 2, 0), turn3(-.3, .1, .12 + step(f) * .06))
		s.egg(0, 0, 0, 15, 17, 11, c, 2)
		s.fresh().egg(0, -13, 0, 9, 7, 8, "f4ecdc", 1).bake().cut().at()
	else:
		s.poly([(-16, y - 17), (0, y - 22), (16, y - 17), (15, y + 2), (0, y + 16), (-15, y + 2)], c).cut()
		s.poly([(-10, y - 12), (0, y - 16), (10, y - 12), (9, y + 0), (0, y + 9), (-9, y + 0)], mix(c, "ffffff", .3)).cut()
	if ah:
		dead(s, -5, y - 6, 3.4)
		dead(s, 7, y - 6, 3.4)
		cry(s, 1, y + 3, 5, 5)
	else:
		eye(s, -5, y - 6, 4.6, (.7, .1), "d8362c", .35)
		eye(s, 7, y - 6, 4.6, (.7, .1), "d8362c", .35)
		s.fl(-10, y - 13, -1, y - 9, INK, 2).fl(12, y - 13, 4, y - 9, INK, 2).flat()
		maw(s, 1, y + 3, 9, 3 + 2 * int(vur), 3)
	s.flat()
	uc = 30 if vur else 18 + step(f, 6, .25) * 4
	s.rod(12, y + 1, uc - 4, y - 1 if vur else y + 6, koyu, 4).cut()
	s.ball(uc, y - 2 if vur else y + 6, 6.4 if vur else 5.4, 5.6, "f4ecdc").cut()
	s.ball(-17, y + 5 - step(f, 6, .25) * 3, 5, 5, "f4ecdc").cut()
	return s


def para(f, hata=False):
	"""Bantta yara bandı gibi bir YAMA, arenada çarpı işareti bir HATA."""
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4))
	if hata:
		s.disc3(0, 0, 0, 7, 1.8, "ff4d4d", .8)
		for side in (-1, 1):
			for a in (-1, 1):
				s.bone((-3 * a, -3, side * 2), (3 * a, 3, side * 2), "fff2d7", 1.2, 1.2)
	else:
		s.brick(0, 0, 0, 7, 6, 1.8, "ffa94d", 1)
		for side in (-1, 1):
			s.fresh().brick(0, 0, side * 1.9, 2.8, 2.8, .8, "fff2d7", .6)
	s.bake().cut()
	return s


AV = {
	"paket": (paket, 7), "beta_paket": (partial(paket, beta=True), 7),
	"antivirus": (dovuscu, 8), "hizlandirici": (partial(dovuscu, hiz=True), 8),
	"yama": (para, 4), "hata": (partial(para, hata=True), 4),
}
cast.PAGES3.update(AV)


# ---------------------------------------------------------------- odalar

def disli(d, cx, cy, r, c, teeth=12, turn=0.0):
	t = ramp(c)
	for grow, tint in ((3, rgb(INK)), (0, t[2])):
		for i in range(teeth):
			a = turn + math.tau * i / teeth
			pts = [(cx + math.cos(a + k) * rr, cy + math.sin(a + k) * rr) for k, rr in ((-.13, r * .8), (-.10, r + grow), (.10, r + grow), (.13, r * .8))]
			d.polygon(pts, fill=tint)
		d.ellipse([cx - r * .86 - grow, cy - r * .86 - grow, cx + r * .86 + grow, cy + r * .86 + grow], fill=tint)
	d.arc([cx - r * .8, cy - r * .8, cx + r * .8, cy + r * .8], 180, 300, fill=t[4], width=3)
	d.ellipse([cx - r * .42, cy - r * .42, cx + r * .42, cy + r * .42], fill=t[1], outline=rgb(INK))
	d.ellipse([cx - r * .16, cy - r * .16, cx + r * .16, cy + r * .16], fill=t[4], outline=rgb(INK))


def boru(d, pts, c, w=14):
	t = ramp(c)
	d.line(pts, fill=rgb(INK), width=w + 4, joint="curve"); d.line(pts, fill=t[2], width=w, joint="curve")
	d.line([(x - w * .2, y - w * .25) for x, y in pts], fill=t[4], width=3, joint="curve")
	for x, y in pts[1:-1]: d.ellipse([x - w * .8, y - w * .8, x + w * .8, y + w * .8], fill=t[1], outline=rgb(INK), width=2)


def pencere(d, im, x, y, w, h, bar, title, body="e8e4f0"):
	slab(d, x, y, x + w, y + h, body); d.rectangle([x + 4, y + 4, x + w - 4, y + 20], fill=rgb(bar))
	write_on(im, x + 10, y + 8, title, "ffffff", 1, False)
	slab(d, x + w - 19, y + 6, x + w - 7, y + 18, "d8483a")


def arka_bant():
	x, y, w, h = world.AREAS["bant"]
	W, H = P(w + 40), P(h + 16)
	rng = random.Random(41)
	s = Scene(W, H, 5).sky([(0, "1c2a48"), (H * .6, "3a5478"), (H, "5c6c8c")], 26, 8, 3)
	d = ImageDraw.Draw(s.im)
	# Sac levha duvar ve perçinler.
	for i in range(0, W, 96):
		d.line([i, 0, i, H], fill=rgb("22304c"), width=3); d.line([i + 3, 0, i + 3, H], fill=rgb("5a739a"), width=1)
		for j in range(20, H, 48): d.ellipse([i + 8, j, i + 12, j + 4], fill=rgb("7a93b8"), outline=rgb("1c2a48"))
	for j in (96, 236): d.line([0, j, W, j], fill=rgb("22304c"), width=3)
	# Arkadan ışıklı fabrika camları.
	for i, a in enumerate((34, 300, 566)):
		slab(d, a, 34, a + 150, 88, "2a3854")
		for k in range(5):
			on = (i + k) % 3 != 0
			d.rectangle([a + 8 + k * 28, 42, a + 30 + k * 28, 80], fill=rgb("ffd88a" if on else "40557a"))
			d.line([a + 19 + k * 28, 42, a + 19 + k * 28, 80], fill=rgb("2a3854"), width=2)
	disli(d, 140, 190, 62, "6c7a94", 14, .1); disli(d, 236, 238, 40, "b8763a", 10, .3); disli(d, W - 96, 150, 54, "6c7a94", 12)
	boru(d, [(-10, 122), (70, 122), (70, 20), (290, 20)], "4f8a7a"); boru(d, [(W + 10, 262), (W - 170, 262), (W - 170, 120), (W - 40, 100), (W - 40, -10)], "b0603c")
	# Dev güncelleme ekranı.
	pencere(d, s.im, 292, 112, 250, 128, "c87a2c", "Güncelleme Merkezi", "20304e")
	write_on(s.im, 417, 146, "GÜNCELLENİYOR", "ffe2b8", 2); d.rectangle([312, 178, 522, 194], fill=rgb(INK)); d.rectangle([315, 181, 506, 191], fill=rgb("6fe05a"))
	write_on(s.im, 417, 201, "35 / 35  (yine baştan)", "a8bcd8"); write_on(s.im, 417, 218, "LÜTFEN FİŞİ ÇEKMEYİN", "ff9a7a")
	write_on(s.im, 140, 280, "SON KAZASIZ GÜN: 0", "ffcf7a")
	for i in range(26): a, b = rng.randrange(W), rng.randrange(H); d.line([a, b, a + rng.randrange(3, 12), b + 1], fill=rgb("22304c"))
	s.settle("20263c", .16, .08)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_bant_arka.png"))


def arka_cakisma():
	x, y, w, h = world.AREAS["cakisma"]
	W, H = P(w + 40), P(h + 16)
	rng = random.Random(23)
	s = Scene(W, H, 6).sky([(0, "2a1230"), (H * .5, "5a2444"), (H, "8a3a4c")], 26, 10, 2)
	d = ImageDraw.Draw(s.im)
	# Tribün: üst üste binmiş uyarı pencereleri, içlerinde seyirciler.
	jokes = ["YANIT VERMİYOR", "DLL EKSİK", "ERİŞİM REDDEDİLDİ", "0x000000F", "TEKRAR DENE?", "KAPATILAMIYOR", "BELLEK YOK", "ÇAKIŞMA", "İZİN VER?", "EMİN MİSİN?"]
	for row in range(3):
		for i in range(6):
			a, b = i * 142 - 30 + (row % 2) * 60, 44 + row * 74 + rng.randrange(-8, 8)
			tone = mix("b8a4c0", "5a2444", .52 - row * .13)
			pencere(d, s.im, a, b, 128, 66, mix("a83244" if (i + row) % 2 else "2f7a8a", "5a2444", .36 - row * .1), jokes[(i * 3 + row) % 10], tone)
			for k in range(3):
				cx, cy = a + 26 + k * 36, b + 46 + (k + i) % 2 * 4
				c = rng.choice(("e8a850", "6fb0c8", "c86a8a", "8abf70"))
				d.ellipse([cx - 13, cy - 13, cx + 13, cy + 15], fill=ramp(mix(c, "5a2444", .3 - row * .08))[2], outline=rgb(INK))
				for e in (-5, 5): d.ellipse([cx + e - 4, cy - 6, cx + e + 4, cy + 2], fill=rgb("f3eefc"), outline=rgb(INK)); d.rectangle([cx + e - 1, cy - 2, cx + e, cy], fill=rgb(INK))
	# Karşılıklı bayraklar ve ışıldaklar.
	for a, c, word in ((90, "3fbf70", "ANTİVİRÜS"), (W - 110, "ff8a2a", "HIZLANDIRICI")):
		d.polygon([(a - 58, 0), (a + 58, 0), (a + 58, 74), (a, 92), (a - 58, 74)], fill=ramp(c)[2], outline=rgb(INK)); d.line([a - 52, 6, a + 52, 6], fill=ramp(c)[4], width=3); write_on(s.im, a, 34, word, "fff2d7")
	pencere(d, s.im, W // 2 - 104, 8, 208, 62, "20183c", "skor.log", "2a1c40"); write_on(s.im, W // 2, 34, "404 - 500", "ffcf5a", 3)
	# Ring halatları.
	for j, c in ((H - 92, "f4ecdc"), (H - 66, "d8483a"), (H - 40, "3f93e4")):
		d.line([0, j, W, j], fill=rgb(INK), width=7); d.line([0, j, W, j], fill=ramp(c)[2], width=4); d.line([0, j - 1, W, j - 1], fill=ramp(c)[4], width=1)
	s.settle("241028", .14, .06)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_cakisma_arka.png"))


def orta(key):
	x, y, w, h = world.AREAS[key]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	bant = key == "bant"
	wall, trim = ("4c5a76", "c87a2c") if bant else ("5c2c4a", "d8a43c")
	a, b = sorted((at(12), at(140)))
	for i in range(a, b, 32):
		slab(d, i, H - 150, i + 32, H, mix(wall, INK, .1 + .1 * ((i // 32) % 2)))
		for j in (H - 142, H - 12): d.rectangle([i + 14, j, i + 17, j + 3], fill=ramp(wall)[4])
	slab(d, a - 6, H - 160, b + 8, H - 148, trim)
	for n, (dist, wide, tall) in enumerate(LEDGES[key]):
		la, lb, top = at(dist) - P(wide) // 2, at(dist) + P(wide) // 2, H - P(tall)
		if bant:
			if tall > 90:
				for rx in (la + 9, lb - 12): d.line([rx, 0, rx, top], fill=rgb(INK), width=6); d.line([rx, 0, rx, top], fill=ramp("8c98ae")[3], width=2)
			else:
				for rx in (la + 8, lb - 17): slab(d, rx, top + 14, rx + 9, H, "56627c")
				d.line([la + 14, H - 6, lb - 14, top + 16], fill=ramp("56627c")[1], width=4)
			slab(d, la, top, lb, top + 16, "8c98ae")
			for i in range(la + 3, lb - 9, 16): d.polygon([(i, top + 14), (i + 7, top + 14), (i + 13, top + 6), (i + 6, top + 6)], fill=rgb("f0b83c"))
		else:
			if tall > 90:
				for rx in (la + 9, lb - 12):
					for j in range(0, top, 12): d.ellipse([rx - 3, j, rx + 3, j + 11], outline=rgb("8a7a98"), width=2)
			else:
				slab(d, la + 6, top + 12, lb - 6, H, "4a3464"); write_on(im, (la + lb) // 2, top + 34, ("KÖŞE 1", "", "KÖŞE 2")[n], "ffcf5a")
			slab(d, la, top, lb, top + 20, "d9d2e6"); d.rectangle([la + 3, top + 6, lb - 3, top + 16], fill=rgb("a83244" if n % 2 else "2f7a8a")); slab(d, lb - 17, top + 6, lb - 6, top + 16, "d8483a")
	word, c, dist = ("15 DK SONRA DEVRİL", "a8703c", 262) if bant else ("HAKEM İZİNDE", "7c3450", 270)
	cx = at(dist); half = sum(world.cells(ch)[1] for ch in word) // 2 + 7
	slab(d, cx - 3, H - 40, cx + 3, H, mix(c, INK, .4)); slab(d, cx - half, H - 58, cx + half, H - 38, c); write_on(im, cx, H - 52, word, "fff6e0")
	im.save(os.path.join(ART, "oda_%s_orta.png" % key))


def on(key):
	"""Ön paralaks: yalnız dış kenarlar dolu."""
	_, _, w, h = world.AREAS[key]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	if key == "bant":
		disli(d, 14, H - 40, 62, "3c4660", 12, .1); boru(d, [(W - 34, -10), (W - 34, 70), (W + 20, 70)], "4a5670", 20); boru(d, [(-10, 40), (52, 40), (52, -10)], "6a4430", 16)
	else:
		for side in (0, 1):
			px = 20 if side == 0 else W - 34
			slab(d, px, 0, px + 14, 70, "3c2444"); d.polygon([(px - 22, 62), (px + 36, 62), (px + 26, 96), (px - 12, 96)], fill=ramp("4c3058")[2], outline=rgb(INK)); d.ellipse([px - 8, 86, px + 22, 104], fill=rgb("ffe9b0"), outline=rgb(INK))
		d.ellipse([-40, H - 60, 62, H + 40], fill=ramp("3a2040")[2], outline=rgb(INK)); d.ellipse([W - 66, H - 46, W + 40, H + 50], fill=ramp("3a2040")[1], outline=rgb(INK))
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("140e20")), .3); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % key))


def oda(key):
	{"bant": arka_bant, "cakisma": arka_cakisma}[key]()
	orta(key); world.frame(key); on(key)
	print("oda", key, flush=True)


if __name__ == "__main__":
	for name in sys.argv[1:] or [*AV, "oda_bant", "oda_cakisma"]:
		if name.startswith("oda_"): oda(name[4:])
		else: kat3.dok(name)
