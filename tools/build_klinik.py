"""14. katın odası ve parası • python -X utf8 tools/build_klinik.py [oda|hap|önizleme.png]

Oda: bekleme salonu (oda_klinik_arka, orta, cerceve, on). Para: HAP, dönen iki renkli kapsül (4 kare).
Hastalar ve organlar tools/build_ameliyat.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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

KEY = "klinik"
world.LOOK[KEY] = ("5fd8c0", "ff9fc0", "2f5a68")
WALL, TILE = "bfe8dc", "8fd0c4"


def hap(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4 + .3, .4))
	s.bone((-4.6, -2.4, 0), (0, 0, 0), "ff5f8a", 3.9); s.bone((0, 0, 0), (4.6, 2.4, 0), "fff2dc", 3.9); s.ring3(0, 0, 0, 3.9, .7, "ffd23a")
	s.bake().cut()
	return s


cast.PAGES3["hap"] = (hap, 4)


def koy(im, sayfa, n, x, foot, size=96, don=0, ayna=False):
	page = Image.open(os.path.join(ART, "am_%s.png" % sayfa)).convert("RGBA"); cw = {"yuz": 96, "organ": 96, "esya": 96, "sey": 96, "simge": 64}[sayfa]
	part = page.crop((n * cw, 0, n * cw + cw, page.height)).resize((size, size), 0)
	if ayna: part = part.transpose(Image.FLIP_LEFT_RIGHT)
	if don: part = part.rotate(don, Image.NEAREST, expand=True)
	im.paste(part, (int(x - part.width / 2), int(foot - part.height)), part)


def rontgen(im, x, y, w, h, n, dert):
	"""Işıklı pano: hastanın filmi ve içinden çıkmaması gereken şey."""
	d = ImageDraw.Draw(im); slab(d, x, y, x + w, y + h, "d8e4e8"); d.rectangle([x + 6, y + 6, x + w - 6, y + h - 6], fill=rgb("1f3a5a"), outline=rgb(INK))
	face = Image.open(os.path.join(ART, "am_yuz.png")).convert("RGBA").crop((n * 96, 0, n * 96 + 96, 96)).resize((h - 26, h - 26), 0)
	ghost = Image.new("RGBA", face.size, rgb("6fb8e8") + (255,)); ghost.putalpha(face.getchannel("A").point(lambda v: v // 3)); im.paste(ghost, (x + w // 2 - face.width // 2, y + 10), ghost)
	for i in range(4): d.arc([x + 16, y + 14 + i * 13, x + w - 16, y + 34 + i * 13], 200, 340, fill=rgb("8fd0f0"), width=3)
	koy(im, "esya", dert, x + w // 2, y + h - 12, 38)
	d.rectangle([x + 10, y + 9, x + w // 2, y + 11], fill=rgb("a8e0ff"))


def sandalye(d, x, foot, c):
	d.rectangle([x + 4, foot - 26, x + 8, foot], fill=rgb(INK)); d.rectangle([x + 42, foot - 26, x + 46, foot], fill=rgb(INK)); d.rounded_rectangle([x, foot - 74, x + 50, foot - 34], 7, fill=rgb(c), outline=rgb(INK), width=3); d.rounded_rectangle([x - 4, foot - 38, x + 54, foot - 24], 5, fill=mix(c, "ffffff", .25), outline=rgb(INK), width=3)


def kavanoz(im, x, foot, n, size=44):
	d = ImageDraw.Draw(im); w = size; d.rounded_rectangle([x - w // 2, foot - size - 6, x + w // 2, foot], 6, fill=rgb("a8ecdc"), outline=rgb(INK), width=3)
	koy(im, "organ", n, x, foot - 3, size - 6); d.rectangle([x - w // 2 + 4, foot - size - 12, x + w // 2 - 4, foot - size - 4], fill=rgb("ff8fa8"), outline=rgb(INK), width=2); d.line([x - w // 2 + 6, foot - size + 2, x - w // 2 + 6, foot - 12], fill=rgb("ffffff"), width=3)


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	s = Scene(W, H, 5).sky([(0, WALL), (H, "9fd8d0")], 24, 7, 3)
	d = ImageDraw.Draw(s.im); H0 = H - 30
	for i in range(0, W, 26): d.line([i, H0 - 128, i, H0], fill=rgb(TILE), width=2)
	for j in range(H0 - 128, H0, 26): d.line([0, j, W, j], fill=rgb(TILE), width=2)
	d.rectangle([0, H0 - 138, W, H0 - 126], fill=rgb("ff9fc0"), outline=rgb(INK))
	rng = random.Random(14)
	for _ in range(16): i, j = rng.randrange(W // 26), rng.randrange(4); d.rectangle([i * 26 + 3, H0 - 125 + j * 26, i * 26 + 23, H0 - 104 + j * 26], fill=mix(TILE, "ffffff", .4))
	# Ortada kapı: ameliyathane, pencereden organlar bakıyor.
	mx = W // 2 - 20
	slab(d, mx - 74, H0 - 206, mx + 74, H0, "5fb0b8"); d.line([mx, H0 - 200, mx, H0], fill=rgb(INK), width=4)
	for k in (-1, 1): d.ellipse([mx + k * 37 - 25, H0 - 176, mx + k * 37 + 25, H0 - 126], fill=rgb("fff0c0"), outline=rgb(INK), width=4); koy(s.im, "organ", 1 if k < 0 else 10, mx + k * 37, H0 - 128, 44); d.rectangle([mx + k * 10 - 3, H0 - 98, mx + k * 10 + 3, H0 - 62], fill=rgb("ffd84a"), outline=rgb(INK)); d.rectangle([mx + k * 37 - 24, H0 - 40, mx + k * 37 + 24, H0 - 14], fill=rgb("c8d4dc"), outline=rgb(INK))
	slab(d, mx - 80, H0 - 244, mx + 80, H0 - 212, "e8434f"); write_on(s.im, mx, H0 - 241, "AMELİYAT VAR", "fff6e4", 2)
	# Röntgen panoları.
	rontgen(s.im, 26, 30, 108, 100, 0, 5); rontgen(s.im, 148, 38, 96, 92, 6, 2); rontgen(s.im, W - 238, 32, 106, 98, 3, 12); rontgen(s.im, W - 118, 44, 92, 88, 12, 11)
	# Raflarda kavanozlar.
	d = ImageDraw.Draw(s.im)
	for x0, x1, row in ((30, 236, (0, 3, 6)), (W - 238, W - 28, (9, 7, 1))):
		d.rectangle([x0, H0 - 142, x1, H0 - 134], fill=rgb("c88a5a"), outline=rgb(INK), width=2)
		for i, n in enumerate(row): kavanoz(s.im, x0 + 38 + i * 66, H0 - 142, n, 36)
		d = ImageDraw.Draw(s.im)
	# Bekleme koltukları ve sıradaki hastalar.
	for i, (n, c) in enumerate(((3, "ff9fc0"), (7, "ffd23a"), (9, "7fd0ff"))): sandalye(d, 36 + i * 66, H0 + 8, c); koy(s.im, "yuz", n, 61 + i * 66, H0 - 22, 68); d = ImageDraw.Draw(s.im)
	for i, (n, c) in enumerate(((13, "ff9fc0"), (15, "ffd23a"), (2, "7fd0ff"))): sandalye(d, W - 236 + i * 72, H0 + 8, c); koy(s.im, "yuz", n, W - 211 + i * 72, H0 - 22, 68); d = ImageDraw.Draw(s.im)
	d.rectangle([0, H0, W, H], fill=rgb("5f9aa0")); d.line([0, H0, W, H0], fill=rgb(INK), width=3)
	for i in range(0, W, 44): d.rectangle([i, H0 + 4, i + 21, H], fill=rgb("d8f0ea"))
	koy(s.im, "sey", 9, mx + 118, H - 4, 92); koy(s.im, "organ", 13, mx - 112, H - 4, 78)
	s.settle("1c3440", .1, .06)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	# Danışma bankosu.
	a, b = sorted((at(12), at(146)))
	for i in range(a, b, 32): slab(d, i, H - 150, i + 32, H, ("e8f4f0", "a8dcd0")[(i // 32) % 2])
	slab(d, a - 6, H - 160, b + 8, H - 148, "ff9fc0")
	write_on(im, (a + b) // 2, H - 142, "SIRA NO: 482716", "7a1f3c", 1)
	la, lb = sorted((at(392), at(500))); mid = (la + lb) // 2
	# Raf: üst üste kavanozlar.
	slab(d, la + 4, H - 66, lb - 4, H, "c88a5a"); d.rectangle([la + 14, H - 54, lb - 14, H - 12], fill=rgb("7a4a30"), outline=rgb(INK), width=2)
	kavanoz(im, la + 34, H - 14, 6, 34); kavanoz(im, lb - 36, H - 14, 9, 34); kavanoz(im, la + 34, H - 66, 0); kavanoz(im, lb - 34, H - 66, 3); kavanoz(im, mid, H - 118, 10, 40)
	d = ImageDraw.Draw(im)
	# Tavandan sarkan ameliyat lambası.
	cx = at(226); d.line([cx, 0, cx, 54], fill=rgb(INK), width=12); d.line([cx, 0, cx, 54], fill=rgb("c0ccd8"), width=6)
	d.pieslice([cx - 62, 38, cx + 62, 128], 180, 360, fill=rgb("e8f0f4"), outline=rgb(INK), width=4); d.rectangle([cx - 62, 80, cx + 62, 90], fill=rgb("5fd8c0"), outline=rgb(INK), width=3)
	for i in range(-2, 3): d.ellipse([cx + i * 23 - 9, 84, cx + i * 23 + 9, 100], fill=rgb("fff0a0"), outline=rgb(INK), width=3)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	# Yanlarda örtü perdesi ve serum askısı.
	for x0, k in ((-8, 1), (W - 78, -1)):
		for i in range(6): d.rounded_rectangle([x0 + i * 15, -10, x0 + i * 15 + 17, H - 40 - (i * 7 % 13)], 6, fill=rgb(("5fc8b8", "4fb0a4")[i % 2]), outline=rgb(INK), width=2)
	koy(im, "organ", 15, 40, H + 4, 90); koy(im, "yuz", 16, W - 40, H + 6, 96)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("0e1c20")), .3); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "hap"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "hap" in names:
		kat3.dok("hap")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_%s_arka.png" % KEY)).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_%s_orta.png" % KEY))
			back.alpha_composite(mid, (30, 12)); coin = Image.open(os.path.join(ART, "hap.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
