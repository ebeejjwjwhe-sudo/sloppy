"""11. katın odası ve parası • python -X utf8 tools/build_reji.py [oda|hece|alet|önizleme.png]

Oda: canlı yayının reji odası (oda_reji_arka, orta, cerceve, on). Camın ardında spiker var. Para: HECE, dönen harf taşı (4 kare).
Spiker, stüdyo ve avlar tools/build_hece.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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

KEY = "reji"
world.LOOK[KEY] = ("c83a4c", "58beff", "3c2a5a")


def hece(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4))
	s.brick(0, 0, 0, 7, 7, 1.9, "fff2d7", .6)
	for side in (-1, 1):
		z = side * 2.3
		s.fresh().brick(0, 0, side * 1.9, 5.8, 5.8, .4, "ff7496", .7)
		for x in (-2.8, 2.8): s.fresh().brick(x, 0, z, 1.1, 4.2, .5, "fff9df", .5)
		s.fresh().brick(0, 0, z, 2.4, 1.0, .5, "fff9df", .5)
	s.bake().cut()
	return s


cast.PAGES3["hece"] = (hece, 4)


def parca(ad, n, w, h, olcek=1.0):
	page = Image.open(os.path.join(ART, "hece_%s.png" % ad)).convert("RGBA").crop((n * w, 0, n * w + w, h))
	return page if olcek == 1 else page.resize((int(w * olcek), int(h * olcek)), 0)


def goz(d, x, y, r=7, bak=2):
	for k in (-1, 1):
		d.ellipse([x + k * r * 1.3 - r, y - r, x + k * r * 1.3 + r, y + r], fill=rgb("fff6e4"), outline=rgb(INK), width=2)
		d.rectangle([x + k * r * 1.3 + bak - 2, y - 2, x + k * r * 1.3 + bak + 1, y + 3], fill=rgb(INK))


def ekran(d, x, y, w, h, c, tur):
	slab(d, x, y, x + w, y + h, "4a4060")
	a, b, u, v = x + 5, y + 5, x + w - 5, y + h - 5
	d.rectangle([a, b, u, v], fill=ramp(c)[1], outline=rgb(INK))
	mx, my = (a + u) // 2, (b + v) // 2
	if tur == 0:
		d.rounded_rectangle([a + 5, my - 8, u - 5, my + 10], 6, fill=rgb("5a1430"), outline=rgb(INK), width=2)
		for i in range(int(a + 8), int(u - 10), 8): d.rectangle([i, my - 6, i + 6, my - 2], fill=rgb("fff6e4"))
		d.ellipse([mx - 8, my + 2, mx + 10, my + 9], fill=rgb("ff7496"))
	elif tur == 1: goz(d, mx, my, 6)
	elif tur == 2:
		for i in range(int(a + 4), int(u - 3), 5):
			t = 3 + abs(math.sin(i * .9)) * (v - b) * .36; d.rectangle([i, my - t, i + 2, my + t], fill=ramp(c)[4])
	else:
		for i in range(int(b + 2), int(v), 4): d.line([a + 1, i, u - 1, i], fill=ramp(c)[2 + (i // 4) % 2])
	d.line([a + 3, b + 3, a + 12, b + 3], fill=ramp(c)[4], width=2)


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	rng = random.Random(11)
	s = Scene(W, H, 5).sky([(0, "2a2148"), (H, "3a2c5c")], 26, 8, 3)
	d = ImageDraw.Draw(s.im)
	# Ses emen sünger duvar.
	for j in range(0, H, 26):
		for i in range(0, W, 26):
			d.polygon([(i, j), (i + 26, j), (i + 13, j + 13)], fill=rgb("54417a")); d.polygon([(i, j), (i, j + 26), (i + 13, j + 13)], fill=rgb("463567"))
			d.polygon([(i + 26, j), (i + 26, j + 26), (i + 13, j + 13)], fill=rgb("382a55")); d.polygon([(i, j + 26), (i + 26, j + 26), (i + 13, j + 13)], fill=rgb("2c2146"))
	# Cam: canlı yayın.
	a, b, u, v = 236, 54, W - 216, 272
	slab(d, a - 12, b - 12, u + 12, v + 12, "6a5a88")
	d.rectangle([a, b, u, v], fill=rgb(INK))
	cam = Image.open(os.path.join(ART, "hece_studyo.png")).convert("RGBA").crop((40, 20, 40 + u - a, 20 + v - b))
	sp = parca("spiker", 1, 140, 224, .75); cam.alpha_composite(sp, (4, cam.height - sp.height + 12))
	cd = ImageDraw.Draw(cam)
	# Uzayan KOL.
	pts = [(92 + i * 6, 148 - math.sin(i / 25 * math.pi) * 34 - i * 1.2) for i in range(26)]
	for r, c in ((13, INK), (10, "f69621"), (6, "ffcf35")):
		for px, py in pts: cd.ellipse([px - r, py - r, px + r, py + r], fill=rgb(c))
	for i, harf in enumerate("KOOOL"): write_on(cam, int(pts[3 + i * 5][0]), int(pts[3 + i * 5][1]) - 7, harf, "5a2a14")
	for n, px, py in ((6, 268, 84), (13, 296, 132), (9, 210, 168), (17, 330, 66)):
		if px + 40 < cam.width: cam.alpha_composite(parca("av", n, 40, 36), (px, py))
	el = parca("uc", 0, 64, 64)
	cam.alpha_composite(el, (min(cam.width - 64, 224), 84))
	s.im.paste(cam.convert("RGB"), (a, b)); d = ImageDraw.Draw(s.im)
	slab(d, a + 90, 10, u - 90, 40, "3a1428"); d.rectangle([a + 96, 15, u - 96, 35], fill=rgb("e8384c")); write_on(s.im, (a + u) // 2, 20, "CANLI", "fff6e4", 1)
	# Sol: ekran duvarı.
	for i, (ex, ey, ew, eh, c, t) in enumerate(((20, 24, 62, 48, "ff7496", 0), (88, 20, 54, 44, "58beff", 1), (148, 28, 62, 50, "ffcf35", 2), (16, 80, 56, 46, "35e2c3", 2), (78, 72, 66, 54, "c18afa", 0), (150, 86, 60, 46, "ff5846", 3), (24, 134, 60, 46, "ffcf35", 1), (90, 134, 54, 44, "35e2c3", 3), (150, 140, 58, 44, "58beff", 0))): ekran(d, ex, ey, ew, eh, c, t)
	# Sağ: yayın akışı ve kelime rafı.
	slab(d, W - 190, 22, W - 24, 128, "f4ead0"); write_on(s.im, W - 107, 30, "YAYIN AKIŞI", "c83a4c", 1)
	for i, (saat, ne) in enumerate((("08:00", "ESNEME"), ("09:00", "HAPŞIRIK"), ("10:00", "SUSMA"), ("10:01", "ÖZÜR"))):
		write_on(s.im, W - 180, 48 + i * 19, saat, "58beff" if i % 2 else "7a5ab0", 1, False); write_on(s.im, W - 126, 48 + i * 19, ne, "3a3050", 1, False)
	slab(d, W - 192, 196, W - 22, 208, "b8784a")
	for i, (harf, c) in enumerate((("K", "ffcf35"), ("O", "ff7496"), ("L", "58beff"), ("Ş", "35e2c3"), ("Ğ", "c18afa"))):
		px = W - 184 + i * 32; t = 26 + (i * 7) % 12; slab(d, px, 196 - t, px + 26, 196, c); write_on(s.im, px + 13, 190 - t // 2 - 6, harf, "2a1a3c", 1)
	# Zemin ve kablolar.
	d.rectangle([0, H - 26, W, H], fill=rgb("4a3c66"))
	for i in range(0, W, 40): d.line([i, H - 26, i - 14, H], fill=rgb("3a2e54"), width=2)
	for c, k in (("e8384c", 0), ("35e2c3", 9), ("ffcf35", 17)):
		d.line([(i, H - 16 + k * .5 + math.sin(i * .035 + k) * 6) for i in range(200, W, 6)], fill=rgb(INK), width=6, joint="curve"); d.line([(i, H - 16 + k * .5 + math.sin(i * .035 + k) * 6) for i in range(200, W, 6)], fill=rgb(c), width=3, joint="curve")
	s.settle("181230", .14, .08)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	a, b = sorted((at(12), at(146)))
	for i in range(a, b, 32): slab(d, i, H - 150, i + 32, H, mix("4a3a6c", INK, .1 + .1 * ((i // 32) % 2)))
	slab(d, a - 6, H - 160, b + 8, H - 148, "58beff")
	write_on(im, (a + b) // 2, H - 142, "SESSİZ OLUNUZ", "ffe6a8")
	# Ses masası: düğmelerin de ağzı var.
	la, lb = sorted((at(392), at(500)))
	slab(d, la, H - 58, lb, H - 4, "5a4a78"); d.polygon([(la - 4, H - 58), (la + 14, H - 92), (lb - 14, H - 92), (lb + 4, H - 58)], fill=ramp("6a5a90")[3], outline=rgb(INK))
	for i in range(6):
		px = la + 24 + i * ((lb - la - 46) // 5); d.line([px, H - 86, px, H - 64], fill=rgb(INK), width=3); k = (i * 7) % 14; d.rectangle([px - 5, H - 84 + k, px + 5, H - 78 + k], fill=rgb(("e8384c", "ffcf35", "35e2c3")[i % 3]), outline=rgb(INK))
	goz(d, (la + lb) // 2, H - 40, 7); d.rounded_rectangle([(la + lb) // 2 - 16, H - 26, (la + lb) // 2 + 16, H - 12], 5, fill=rgb("5a1430"), outline=rgb(INK), width=2)
	# Tepeden sarkan tüylü mikrofon.
	cx = at(226)
	d.line([(cx + 52, 0), (cx, 40)], fill=rgb(INK), width=7); d.line([(cx + 52, 0), (cx, 40)], fill=ramp("8c98ae")[3], width=3)
	rng = random.Random(4)
	for i in range(130):
		t = rng.random() * math.tau; r = rng.random(); px, py = cx + math.cos(t) * 20 * r, 68 + math.sin(t) * 30 * r
		d.line([px, py, px + math.cos(t) * 11, py + math.sin(t) * 11 + 3], fill=rgb(INK) if r > .85 else ramp("b88a6a")[1 + i % 4], width=3)
	goz(d, cx, 62, 6); d.arc([cx - 8, 70, cx + 8, 84], 10, 170, fill=rgb(INK), width=3)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	for x0, hh in ((-34, 150), (W - 74, 104)):
		slab(d, x0, H - hh, x0 + 108, H + 6, "3a3050")
		for r, yy in ((30, H - 42), (18, H - hh + 28)): d.ellipse([x0 + 54 - r, yy - r, x0 + 54 + r, yy + r], fill=rgb("241c38"), outline=rgb(INK), width=3); d.ellipse([x0 + 54 - r * .4, yy - r * .4, x0 + 54 + r * .4, yy + r * .4], fill=rgb("6a5a90"))
	boru(d, [(W - 30, -10), (W - 30, 60), (W + 20, 60)], "5a4a78", 20)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("140e20")), .3); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


def aletler():
	"""Tezgâhın 14 simgesi (hece_alet, 32x32)."""
	page = Image.new("RGBA", (32 * 14, 32)); ink = rgb(INK)
	def kare(n, boya):
		im = Image.new("RGBA", (32, 32)); boya(ImageDraw.Draw(im)); page.paste(im, (n * 32, 0))
	G, B, K, R, M = "ffcf35", "58beff", "ff7496", "ff5846", "35e2c3"
	def avuc(d):
		for i in range(4): d.rounded_rectangle([5 + i * 5, 4 + abs(i - 1) * 2, 10 + i * 5, 18], 2, fill=rgb(G), outline=ink)
		d.rounded_rectangle([5, 13, 25, 27], 5, fill=rgb(G), outline=ink); d.rounded_rectangle([22, 13, 30, 19], 3, fill=rgb(G), outline=ink); d.rectangle([7, 14, 23, 17], fill=rgb(G)); d.rectangle([9, 26, 22, 30], fill=rgb("fff6e4"), outline=ink)
	def kemer(d, y=8, c=B, w=9):
		d.arc([3, y, 29, y + 34], 180, 360, fill=ink, width=w + 2); d.arc([4, y + 1, 28, y + 33], 180, 360, fill=rgb(c), width=w - 1); d.arc([6, y + 2, 26, y + 30], 200, 280, fill=ramp(c)[4], width=2)
	def sakiz(d):
		d.ellipse([9, 3, 30, 24], fill=rgb(K), outline=ink); d.ellipse([14, 7, 20, 12], fill=ramp(K)[4]); d.rounded_rectangle([2, 19, 18, 29], 4, fill=rgb("8a2a4a"), outline=ink); d.rectangle([5, 20, 14, 22], fill=rgb("fff6e4"))
	def dis(d):
		d.polygon([(6, 5), (26, 5), (27, 15), (22, 29), (18, 19), (14, 19), (10, 29), (5, 15)], fill=rgb("fff6e4"), outline=ink); d.line([9, 8, 9, 15], fill=rgb("ffffff"), width=2); d.line([23, 8, 23, 16], fill=rgb("d8c8b8"), width=2)
	def ciger(d):
		d.rectangle([14, 2, 17, 14], fill=rgb("c8b8d8"), outline=ink)
		for x0 in (3, 17): d.rounded_rectangle([x0, 10, x0 + 12, 29], 6, fill=rgb(K), outline=ink); d.arc([x0 + 2, 13, x0 + 9, 24], 160, 280, fill=ramp(K)[4], width=2)
	def virgul(d):
		d.ellipse([8, 5, 24, 20], fill=rgb(M), outline=ink); d.polygon([(23, 13), (20, 24), (10, 30), (14, 19)], fill=rgb(M), outline=ink); d.rectangle([13, 13, 21, 18], fill=rgb(M)); d.ellipse([11, 8, 16, 12], fill=ramp(M)[4])
	def reklam(d):
		d.polygon([(5, 12), (24, 3), (24, 27), (5, 19)], fill=rgb(R), outline=ink); d.ellipse([20, 3, 28, 27], fill=rgb("fff6e4"), outline=ink); d.rectangle([8, 18, 13, 28], fill=rgb("8c98ae"), outline=ink); d.ellipse([22, 12, 26, 18], fill=ink)
	def alkis(d):
		for a, c in ((0, G), (9, K)): d.rounded_rectangle([4 + a, 9, 16 + a, 28], 5, fill=rgb(c), outline=ink); [d.rounded_rectangle([4 + a + i * 4, 5 + i % 2 * 2, 8 + a + i * 4, 17], 2, fill=rgb(c), outline=ink) for i in range(3)]
		for x, y, u, v in ((3, 2, 6, 5), (15, 1, 15, 4), (28, 2, 25, 5)): d.line([x, y, u, v], fill=rgb("fff6e4"), width=2)
	def balon(d):
		d.ellipse([6, 1, 26, 22], fill=rgb(R), outline=ink); d.polygon([(14, 21), (18, 21), (20, 25), (12, 25)], fill=rgb(R), outline=ink); d.line([(16, 25), (13, 28), (17, 31)], fill=ink); d.ellipse([10, 4, 15, 9], fill=ramp(R)[4]); d.rectangle([12, 12, 14, 15], fill=ink); d.rectangle([19, 12, 21, 15], fill=ink)
	def hik(d):
		d.rounded_rectangle([3, 12, 25, 29], 7, fill=rgb("8a1f3c"), outline=ink); d.rectangle([7, 13, 21, 16], fill=rgb("fff6e4")); d.ellipse([9, 21, 20, 28], fill=rgb(K))
		d.polygon([(24, 1), (26, 6), (31, 7), (27, 10), (28, 15), (24, 12), (20, 14), (21, 9), (17, 6), (22, 6)], fill=rgb(G), outline=ink)
	def cifte(d): kemer(d, 13, "3164cc", 7); kemer(d, 3, B, 7)
	def mik(d):
		d.ellipse([9, 2, 23, 16], fill=rgb("8c98ae"), outline=ink); [d.line([11, i, 21, i], fill=rgb("5a6480")) for i in (6, 9, 12)]; d.polygon([(11, 15), (21, 15), (18, 30), (14, 30)], fill=rgb("3a3450"), outline=ink); d.rectangle([14, 19, 17, 21], fill=rgb(R)); d.arc([1, 1, 31, 18], 150, 210, fill=rgb(G), width=2); d.arc([1, 1, 31, 18], 330, 30, fill=rgb(G), width=2)
	def kanal(d):
		d.line([10, 2, 15, 8], fill=ink, width=2); d.line([22, 2, 17, 8], fill=ink, width=2); d.rounded_rectangle([3, 7, 29, 28], 4, fill=rgb("6a5a90"), outline=ink); d.rectangle([6, 10, 21, 25], fill=rgb("1f3454"), outline=ink); d.line([(10, 14), (13, 12), (16, 14), (16, 16), (10, 22), (17, 22)], fill=rgb(M), width=2)
		for y in (12, 18): d.ellipse([23, y, 27, y + 4], fill=rgb(G), outline=ink)
	def uyku(d):
		d.ellipse([3, 9, 25, 31], fill=rgb("ffb08a"), outline=ink); d.arc([1, 5, 27, 28], 180, 360, fill=ink, width=4); d.rounded_rectangle([0, 15, 6, 25], 2, fill=rgb(R), outline=ink); d.rounded_rectangle([22, 15, 28, 25], 2, fill=rgb(R), outline=ink)
		for x in (8, 16): d.arc([x, 15, x + 5, 20], 0, 180, fill=ink, width=2)
		d.ellipse([12, 23, 17, 27], fill=ink)
		for x, y, k in ((21, 8, 4), (26, 2, 5)): d.line([(x, y), (x + k, y), (x, y + k), (x + k, y + k)], fill=rgb("fff6e4"), width=1)
	for n, boya in enumerate((avuc, kemer, sakiz, dis, ciger, virgul, reklam, alkis, balon, hik, cifte, mik, kanal, uyku)): kare(n, boya)
	page.save(os.path.join(ART, "hece_alet.png"))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "hece", "alet"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "alet" in names:
		aletler()
	if "hece" in names:
		kat3.dok("hece")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_reji_arka.png")).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_reji_orta.png"))
			back.alpha_composite(mid, (30, 12)); coin = Image.open(os.path.join(ART, "hece.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
