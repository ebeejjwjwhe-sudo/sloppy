"""15. katın odası ve parası • python -X utf8 tools/build_nobet.py [oda|pil|önizleme.png]

Oda: gece bekçisinin monitör odası (oda_nobet_arka, orta, cerceve, on). Para: PİL, dönen fener pili (4 kare).
Yaratıklar tools/build_korku.py resimlerinden alınır; önce o çalışmalı. Alan ve ad build_world3.py ROOMS satırından okunur, sonra 'kesit' yeniden çizilir.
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

KEY = "nobet"
world.LOOK[KEY] = ("9a7af0", "6fd8a0", "2a2450")
TINT = ("b79bff", "ff8fc0", "ff7a4a", "6fd8a0")


def pil(f):
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4 + .3, .4))
	s.bone((-5.0, -2.4, 0), (.6, .3, 0), "3a3450", 3.7); s.bone((.6, .3, 0), (4.4, 2.1, 0), "ffb03a", 3.7); s.bone((6.6, 3.2, 0), (8.0, 3.8, 0), "f0f4ff", 1.7); s.ring3(.6, .3, 0, 3.7, .6, "fff2c0")
	s.bake().cut()
	return s


cast.PAGES3["pil"] = (pil, 4)


def koy(im, sayfa, n, x, foot, size=96, ayna=False):
	page = Image.open(os.path.join(ART, "sb_%s.png" % sayfa)).convert("RGBA"); cw = {"yaratik": 96, "sey": 96, "simge": 64}[sayfa]
	part = page.crop((n * cw, 0, n * cw + cw, page.height)).resize((size, size), 0)
	if ayna: part = part.transpose(Image.FLIP_LEFT_RIGHT)
	im.paste(part, (int(x - part.width / 2), int(foot - part.height)), part)


def monitor(im, x, y, w, h, who=-1, bina=-1, c="9a7af0"):
	"""Tüplü ekran: içinde bir yaratık yüzü ya da binanın bir odası."""
	d = ImageDraw.Draw(im); slab(d, x, y, x + w, y + h, "5a5478"); box = [x + 6, y + 6, x + w - 7, y + h - 12]
	d.rectangle(box, fill=mix(c, "0a0818", .55), outline=rgb(INK), width=2)
	iw, ih = box[2] - box[0] - 3, box[3] - box[1] - 3
	if bina >= 0:
		page = Image.open(os.path.join(ART, "sb_bina.png")).convert("RGBA"); theme, room = divmod(bina, 6); sx = (theme * 2 + 1) * 640 + 14 + room % 3 * 204; sy = 8 + room // 3 * 160
		im.paste(page.crop((sx + 4, sy + 4, sx + 200, sy + 156)).resize((iw, ih), 0).convert("RGB"), (box[0] + 2, box[1] + 2))
	if who >= 0:
		face = Image.new("RGBA", (iw, ih)); size = int(ih * (1.0 if bina < 0 else .62)); koy(face, "yaratik", who, iw // 2, ih + (4 if bina < 0 else -4), size); im.paste(face, (box[0] + 2, box[1] + 2), face)
	d = ImageDraw.Draw(im, "RGBA")
	for j in range(box[1] + 3, box[3] - 1, 4): d.line([box[0] + 2, j, box[2] - 2, j], fill=(10, 8, 30, 60))
	d.polygon([(box[0] + 3, box[1] + 3), (box[0] + iw // 3, box[1] + 3), (box[0] + 3, box[1] + ih // 2)], fill=(255, 255, 255, 40))
	d.rectangle([x + w - 14, y + h - 8, x + w - 10, y + h - 5], fill=rgb("ff5a5a") + (255,))


def arka():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w + 40), P(h + 16)
	s = Scene(W, H, 5).sky([(0, "3a3068"), (H, "5a4a8a")], 24, 7, 3)
	d = ImageDraw.Draw(s.im); H0 = H - 30
	for i in range(0, W, 48): d.line([i, 0, i, H0], fill=rgb("4a3f78"), width=2)
	d.rectangle([0, H0 - 46, W, H0], fill=rgb("2f2858")); d.rectangle([0, H0 - 50, W, H0 - 44], fill=rgb("6fd8a0"), outline=rgb(INK))
	# Monitör duvarı: ortadaki koca ekranda DOLAP kendini görmüş.
	mx = W // 2 - 20
	slab(d, mx - 212, 22, mx + 212, H0 - 66, "2a2450")
	monitor(s.im, mx - 88, 34, 176, 142, 28, 2, "6fd8a0")
	for i, (n, b) in enumerate(((0, 6), (9, 13), (18, 18), (3, 0))): monitor(s.im, mx - 204 + (i % 2) * 0 + (0 if i < 2 else 298), 32 + (i % 2) * 76, 110, 72, n, b, TINT[i])
	for i, n in enumerate((13, 24, 34, 40)): monitor(s.im, mx - 168 + i * 86, 184, 78, 54, n, -1, TINT[i])
	d = ImageDraw.Draw(s.im)
	for i in range(5): d.line([mx - 180 + i * 90, H0 - 66, mx - 190 + i * 94, H0], fill=rgb(INK), width=6)
	slab(d, mx - 92, 2, mx + 92, 24, "e8434f"); write_on(s.im, mx, 6, "KENDİNE BAKMA", "fff6e4", 1)
	# Solda dolaplar, sağda mantar pano.
	d = ImageDraw.Draw(s.im)
	for i in range(2):
		a = 14 + i * 56; slab(d, a, H0 - 190, a + 52, H0, ("6a7ac8", "5a6ab4")[i]); [d.line([a + 12, H0 - 176 + j * 7, a + 40, H0 - 176 + j * 7], fill=rgb(INK), width=2) for j in range(4)]; d.rectangle([a + 40, H0 - 96, a + 44, H0 - 80], fill=rgb("ffd84a"), outline=rgb(INK))
	d.rectangle([70, H0 - 140, 122, H0 - 100], fill=rgb("120e28")); koy(s.im, "yaratik", 2, 96, H0 - 88, 62)
	d = ImageDraw.Draw(s.im); a = W - 130; slab(d, a, H0 - 190, a + 116, H0 - 70, "c8905a")
	for i, n in enumerate((16, 31, 37, 46)): px, py = a + 10 + i % 2 * 52, H0 - 182 + i // 2 * 54; d.rectangle([px, py, px + 44, py + 48], fill=rgb("fff6e4"), outline=rgb(INK), width=2); koy(s.im, "yaratik", n, px + 22, py + 42, 38); d = ImageDraw.Draw(s.im); d.ellipse([px + 19, py - 4, px + 26, py + 3], fill=rgb("ff5a5a"), outline=rgb(INK))
	d.line([a + 32, H0 - 158, a + 84, H0 - 104], fill=rgb("ff5a5a"), width=2); d.line([a + 84, H0 - 158, a + 32, H0 - 104], fill=rgb("ff5a5a"), width=2)
	d.rectangle([0, H0, W, H], fill=rgb("4a3f78")); d.line([0, H0, W, H0], fill=rgb(INK), width=3)
	for i in range(0, W, 44): d.rectangle([i, H0 + 4, i + 21, H], fill=rgb("5f529a"))
	koy(s.im, "yaratik", 54, 172, H - 6, 88); koy(s.im, "yaratik", 13, W - 168, H - 6, 84, True)
	s.settle("120c2c", .1, .06)
	s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % KEY))


def orta():
	x, y, w, h = world.AREAS[KEY]
	W, H = P(w), P(h)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	at = lambda v: W - P(v) if x < 0 else P(v)
	# Bekçi masası: kahve, telefon, kontrol düğmeleri.
	a, b = sorted((at(12), at(146)))
	for i in range(a, b, 32): slab(d, i, H - 150, i + 32, H, ("6a5aa8", "5a4c94")[(i // 32) % 2])
	slab(d, a - 6, H - 160, b + 8, H - 148, "9a7af0")
	for i, c in enumerate(TINT + TINT[:2]): d.ellipse([a + 14 + i * 21, H - 136, a + 28 + i * 21, H - 122], fill=rgb(c), outline=rgb(INK), width=2)
	la, lb = sorted((at(392), at(500))); mid = (la + lb) // 2
	# Üst üste yayın ekranları.
	slab(d, la + 4, H - 30, lb - 4, H, "3a3264"); monitor(im, la + 8, H - 100, lb - la - 16, 72, 22, 8, TINT[2]); monitor(im, la + 20, H - 166, lb - la - 44, 64, 10, -1, TINT[1])
	# Tavandan sarkan güvenlik kamerası.
	d = ImageDraw.Draw(im); cx = at(306); d.line([cx, 0, cx, 30], fill=rgb(INK), width=12); d.line([cx, 0, cx, 30], fill=rgb("8f9cb8"), width=6)
	koy(im, "simge", 21, cx, 92, 80)
	im.save(os.path.join(ART, "oda_%s_orta.png" % KEY))


def on():
	_, _, w, h = world.AREAS[KEY]
	W, H = P(w + 80), P(h + 16)
	im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
	# Yanlarda kablo demetleri.
	rng = random.Random(15)
	for side in (0, 1):
		for i in range(7):
			x0 = i * 11 if side == 0 else W - 6 - i * 11; pts = [(x0 + 5 * math.sin(j * .5 + i), j * H // 16) for j in range(17)]
			d.line(pts, fill=rgb(INK), width=11, joint="curve"); d.line(pts, fill=rgb(TINT[(i + side) % 4]), width=5, joint="curve")
	koy(im, "yaratik", 27, 44, H + 4, 96); koy(im, "yaratik", 42, W - 44, H + 8, 100)
	alpha = im.getchannel("A")
	body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb("0c0820")), .3); body.putalpha(alpha)
	cut = int(W * .15); body.paste((0, 0, 0, 0), (cut, 0, W - cut, H))
	body.save(os.path.join(ART, "oda_%s_on.png" % KEY))


if __name__ == "__main__":
	args = sys.argv[1:]
	names = [a for a in args if not a.endswith(".png")] or ["oda", "pil"]
	if "oda" in names:
		arka(); orta(); world.frame(KEY); on(); print("oda", KEY, flush=True)
	if "pil" in names:
		kat3.dok("pil")
	for path in args:
		if path.endswith(".png"):
			back = Image.open(os.path.join(ART, "oda_%s_arka.png" % KEY)).convert("RGBA"); mid = Image.open(os.path.join(ART, "oda_%s_orta.png" % KEY))
			back.alpha_composite(mid, (0, 12)); coin = Image.open(os.path.join(ART, "pil.png")); back.alpha_composite(coin.resize((coin.width * 3, coin.height * 3), 0), (4, 4)); back.save(path)
