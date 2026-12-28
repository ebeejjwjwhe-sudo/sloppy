"""World 4'ün ucube bedeni, eşyaları ve yol olayları • python -X utf8 tools/build_w4_ucube.py [govde|kol|ucube|ikon|esya|olay|yavru ...]

w4_govde: çorap gövde 170x140 (kafası w4_tek'ten gelir).   w4_kol: silah tutan kol 64x64, omuz ortadadır, sağa uzanır.
w4_ucube: 16 organ, 16 olgun hali, 6 kaynaşma: 38 kare 170x140, hepsi gövdeyle AYNI tuvalde (üst üste konur).
w4_ikon: aynı 38 organın kırpılmışı 64x64.   w4_esya: 15 eşya 48x48 (W4Yol.ITEM_ORDER sırası).   w4_olay: 12 yol insanı 96x96 (W4Game.FACES).
w4_yavru: 4 kare 28x28 (tek kafalı x2, iki kafalı x2).
Sıralar scripts/w4/w4_yol.gd ORDER, FUSE_ORDER ve ITEM_ORDER ile aynıdır.
"""
import math
import sys
from concurrent.futures import ProcessPoolExecutor

from PIL import Image

from build_w4 import ART, HIDE, SKIN, ground, sneaker
from pixel_lab import INK, Lab, cry, dead, eye, maw, mix, strip

SOCK, RED = "f4ecd8", "d8483c"


def govde(f):
	s = Lab(170, 140)
	s.ball(0, 29, 21, 22 - f, SOCK, 0, .2).cut()
	for y in (18, 27, 36): s.fr(-20 + abs(y - 28) // 4, y + f, 40 - abs(y - 28) // 2, 3, RED)
	s.flat()
	s.box(-15, 45, 30, 7, mix(RED, INK, .25), 2).cut()
	return s.finish()


def kol(_f):
	s = Lab(64, 64)
	s.tube([(0, 0), (8, 9), (20, 7)], SKIN, 4.2, 3.4).cut()
	for i in range(4): s.fl(5 + i * 3, 11 - i, 6 + i * 3, 13 - i, "7a4a34")
	s.ball(23, 6, 5.5, 5, SKIN).cut(); [s.fl(21 + i * 3, 3, 21 + i * 3, 8, mix(SKIN, INK, .4)) for i in range(3)]; s.flat()
	return s.finish()


# ---------------------------------------------------------------- organlar

def hand(s, x, y, side=1, up=True):
	s.ball(x, y, 5, 5, SKIN).cut()
	for i in range(3): s.rod(x - 3 + i * 3, y, x - 4 + i * 4, y + (-8 if up else 8), SKIN, 1.6).cut()
	return s


def stalk(s, x0, y0, x, y, r, iris):
	s.tube([(x0, y0), ((x0 + x) / 2 - 3, (y0 + y) / 2), (x, y)], "e88aa0", 2.6).cut()
	eye(s, x, y, r, (.8, .1), iris); s.cut()
	for i in range(3): s.fl(x - r + 1, y + 2 + i, x - r + 3, y + 1 + i, "e03a4a")
	s.cut(False, False)


def goz(s, big):
	stalk(s, -12, -34, -18, -52, 9 if not big else 8, "e04a3a")
	if big: stalk(s, -4, -34, 4, -58, 7, "3a8fe0"); stalk(s, -20, -30, -38, -40, 7, "c08a20")


def agiz(s, big):
	w, h = (13, 7) if not big else (18, 12)
	s.ball(3, 31, w + 4, h + 5, "c84a5a").cut()
	maw(s, 3, 30, w, h, 2, 4, True); s.cut(False, False)
	if big: s.tube([(6, 42), (12, 50), (20, 52)], "ff6a8a", 4, 3).cut(); s.ball(-14, 20, 2, 2, "ffd8d8").ball(20, 42, 2, 2, "ffd8d8").cut()


def kuyruk(s, big):
	if not big:
		s.tube([(-14, 42), (-34, 48), (-54, 38), (-60, 20), (-52, 8)], "b87ae0", 6, 2.4).cut()
		for x, y in ((-30, 46), (-46, 43), (-57, 31)): s.fl(x - 2, y - 4, x + 1, y + 4, "8a4ab8")
		s.flat().ball(-51, 7, 4, 4, "ffb0e8").cut()
	else:
		pts = [(-14, 42), (-34, 46), (-54, 36), (-64, 16), (-62, -8), (-48, -24)]
		s.tube(pts, "6a3a9a", 6, 4).cut()
		for i, (x, y) in enumerate(pts): s.ball(x, y, 9 - i * .6, 8 - i * .6, "8a5ac8" if i % 2 else "a87ae0").cut()
		s.poly([(-50, -32), (-34, -30), (-26, -18), (-40, -20), (-50, -18)], "9ad83a", 2).cut().ball(-25, -15, 2.4, 3, "d8ff6a").cut()


def kol2(s, big):
	arms = [((-14, 20), (-36, 14), (-42, -6))] if not big else [((-14, 18), (-34, 6), (-32, -16)), ((-16, 26), (-44, 22), (-56, 2)), ((-14, 36), (-40, 42), (-60, 32))]
	for a in arms:
		s.tube(list(a), SKIN, 4.6, 3.4).cut()
		hand(s, *a[2])
	s.box(-20, 16, 8, 6, "ffffff", 1).cut()


def kirpi(s, big):
	c = "8a6a4a" if not big else "4ab05a"
	s.tube([(-14, 12), (-21, 28), (-14, 44)], c, 8).cut()
	for i in range(6 if not big else 9):
		a = math.pi * (.62 + .76 * i / (5 if not big else 8))
		x, y = -14 + math.cos(a) * 12, 29 - math.sin(a) * 18
		tx, ty = -14 + math.cos(a) * (30 if i % 2 else 25), 29 - math.sin(a) * (38 if i % 2 else 32)
		s.poly([(x - 2, y - 4), (tx, ty), (x + 2, y + 4)], "f4e8c0", 1).cut()
	if big: s.ball(-30, 6, 5, 5, "ff6ab0").ball(-35, 3, 3, 3, "ff9ad0").ball(-26, 1, 3, 3, "ff9ad0").cut().ball(-30, 5, 2, 2, "ffe066").cut()


def burun(s, big):
	s.tube([(32, -4), (46, -8), (56, 2), (56, 18), (66, 22)], "e8a06a", 7, 4.4).cut()
	for x, y in ((44, -8), (54, 0), (57, 11)): s.fl(x - 3, y + 4, x + 4, y - 3, "b8704a")
	s.flat().ball(68, 22, 3.6, 5, "7a3a2a").cut()
	if big:
		s.tube([(30, 0), (42, 8), (44, 26), (54, 34)], "e8a06a", 6, 4).cut().ball(56, 34, 3.4, 4.6, "7a3a2a").cut()
		for x, y, r in ((68, 32, 5), (70, 42, 3), (58, 44, 4)): s.ball(x, y, r, r * 1.3, "9ad86a").cut()
	else: s.ball(69, 31, 3, 4, "9ad86a").cut()


def mide(s, big):
	if not big:
		s.ball(6, 14, 15, 8, "ff8a2a").cut(); [s.ball(-2 + i * 8, 14, 3, 4, "ffe27a") for i in range(3)]; s.cut().glow(6, 14, 24, "ff9a3a", .45)
	else:
		s.poly([(-40, -20), (-32, -46), (-16, -46), (-6, -20)], "7a4a4a", 4).dither().cut()
		s.fe(-24, -46, 9, 3, "ffe27a").flat()
		for pts in (((-28, -46), (-32, -34), (-30, -26)), ((-20, -46), (-16, -36), (-18, -28))): s.tube(list(pts), "ff7a2a", 2.6).cut()
		for x, y, r in ((-24, -56, 5), (-34, -60, 3), (-14, -62, 3)): s.ball(x, y, r, r, "ffb03a").cut()
		s.glow(-24, -50, 26, "ff9a3a", .5)


def anten(s, big):
	if not big:
		for x0, x1, y1 in ((-4, -14, -62), (4, 14, -60)): s.tube([(x0, -34), ((x0 + x1) / 2 - 2, -46), (x1, y1)], "c8c0d8", 2, 1.4).cut().ball(x1, y1, 4.4, 4.4, "ffe23a").cut().glow(x1, y1, 12, "fff080", .5)
	else:
		for a, b in (((-8, -32), (0, -66)), ((10, -32), (2, -66)), ((-5, -42), (7, -48)), ((7, -42), (-3, -50)), ((-3, -52), (5, -57))): s.rod(*a, *b, "d8d0e8", 1.6)
		s.cut().ball(-14, -46, 9, 10, "f4f0ff", .3, .5).cut().ball(-16, -47, 3, 3, RED).cut().ball(1, -66, 3.4, 3.4, "ff4a4a").cut().glow(1, -64, 16, "fff080", .6)


def koltuk(s, big):
	s.tube([(12, 18), (30, 10), (34, -8)], SKIN, 5.5, 4).cut()
	hand(s, 34, -10)
	s.ball(20, 20, 7, 7, mix(SKIN, "9ad83a", .4)).cut()
	for i in range(7): s.fl(14 + i * 2, 19 + i % 3, 13 + i * 2.4, 27 + i % 2 * 3, "3a5a1a")
	s.flat()
	for x, y, r in ((32, 28, 6), (42, 20, 4), (40, 36, 4)) + (((52, 28, 7), (50, 10, 5), (60, 18, 4), (30, 42, 6)) if big else ()): s.ball(x, y, r, r * .9, "a8e04a").cut()
	if big: dead(s, 50, 27, 2.4); s.cut(False, False).glow(42, 24, 30, "9ad83a", .4)


def yumurta(s, big):
	for x, y in ((-20, 42), (-30, 38), (-28, 50), (-18, 52), (-38, 47)): s.ball(x, y, 6.6, 8, "f4f0d0").cut()
	if big:
		for x, y in ((-30, 37), (-38, 46)): eye(s, x, y, 4, (.4, -.3), "8a3ac0"); s.cut()
		s.fl(-22, 38, -18, 42, INK).fl(-18, 42, -21, 46, INK).flat(); s.tube([(-20, 36), (-24, 28), (-18, 24)], "ffb0a0", 2.4).cut()
	else: [s.fr(x, y, 2, 2, "c8b890") for x, y in ((-22, 38), (-32, 36), (-28, 50))]; s.flat()


def kulak(s, big):
	k = 1 if not big else 1.5
	c = "f0a0a8" if not big else "a8a8c0"
	s.ball(-28 - 9 * k, -22, 13 * k, 15 * k, c, .3).ball(-26 - 5 * k, -8 + 3 * k, 7 * k, 9 * k, c).cut()
	s.ball(-28 - 8 * k, -22, 7 * k, 9 * k, "d86a80", .3).cut(); s.tube([(-28 - 5 * k, -28), (-30 - 9 * k, -20), (-28 - 5 * k, -14)], mix("d86a80", INK, .3), 1.4).flat()
	if big: s.ball(-40, 10, 3.4, 4.4, "ffd23a").cut()


def kafa(s, big):
	s.tube([(-14, 14), (-28, 12), (-38, 2)], "7ab0e8", 6, 5).cut()
	c = "8ac8ff" if not big else "ff8a7a"
	s.ball(-42, -10, 14, 14, c).cut()
	eye(s, -47, -13, 4.6, (.2, .3), "c03a3a"); eye(s, -36, -13, 4.6, (.5, .1), "c03a3a"); s.cut()
	if big: s.fl(-53, -20, -44, -16, INK, 2).fl(-31, -20, -39, -16, INK, 2); cry(s, -41, -3, 6, 4.4); s.cut(False, False); s.box(-54, -30, 24, 9, "5a5f78", 2).cut().poly([(-42, -30), (-36, -42), (-34, -30)], "ffd23a", 1).cut()
	else: maw(s, -41, -4, 6, 2.6, 1, 3); s.cut(False, False); s.tube([(-42, -23), (-46, -31), (-40, -32)], INK, 1.2).cut()


def deri(s, big):
	if not big:
		for x, y, r in ((-10, 18, 4), (4, 16, 3), (13, 26, 4), (-14, 32, 3), (8, 40, 4), (-4, 44, 3)): s.ball(x, y, r, r, "a8b080").cut()
	else:
		for j in range(3):
			for i in range(4 - j % 2): s.ball(-15 + i * 10 + (j % 2) * 5, 18 + j * 10, 6.4, 6, "6a8a9a" if (i + j) % 2 else "8aaaba").cut()


def dil(s, big):
	c = "ff5a86"
	if not big: s.tube([(20, 6), (34, 12), (38, 28), (50, 38), (62, 34)], c, 5, 4).cut(); s.fl(36, 18, 40, 30, "c83a66").flat()
	else:
		s.tube([(20, 6), (40, 10), (56, 2), (68, 12), (62, 24), (52, 20), (56, 13)], c, 5.4, 3).cut()
		for x, y, cc in ((34, 9, "ffe066"), (46, 7, "6ad86a"), (58, 3, "5aa8ff"), (67, 14, "ffe066")): s.ball(x, y, 2.4, 2.4, cc).cut()


def dis(s, big):
	if not big:
		for x, h in ((8, 9), (20, 13), (31, 9)): s.poly([(x - 3, 6), (x + 4, 6), (x + 2, 6 + h)], "fff8e0", 1).cut()
	else:
		s.poly([(-10, 8), (42, 6), (46, 14), (40, 20), (-8, 20)], "b8c0d0", 2).cut()
		for i in range(8): s.poly([(-8 + i * 6, 8), (-2 + i * 6, 8), (-5 + i * 6, -1)], "f4f8ff", 1).poly([(-8 + i * 6, 19), (-2 + i * 6, 19), (-5 + i * 6, 28)], "f4f8ff", 1)
		s.cut().ball(38, 13, 2, 2, RED).cut()


def heart(s, x, y, k, c):
	s.ball(x - 4 * k, y, 5 * k, 5 * k, c).ball(x + 4 * k, y, 5 * k, 5 * k, c).poly([(x - 8.4 * k, y + 2 * k), (x + 8.4 * k, y + 2 * k), (x, y + 12 * k)], c, 2).cut()
	s.tube([(x - 2 * k, y - 4 * k), (x - 4 * k, y - 11 * k)], "5a8ae0", 2 * k).cut().tube([(x + 3 * k, y - 4 * k), (x + 6 * k, y - 9 * k)], "c02a3a", 2 * k).cut()


def kalp(s, big):
	heart(s, 10, 24, 1, "ff3a4a")
	if big: heart(s, -9, 32, .8, "e05ad0"); [s.fl(2 + i * 4, 40, 4 + i * 4, 44, INK) for i in range(3)]; s.flat()


def uydu(s):
	s.rod(0, -34, -2, -46, "c8c0d8", 3).cut()
	for d in (-1, 1): s.box(-2 + d * 34 - 13, -60, 26, 14, "3a6ad0", 1).cut(); [s.fr(-2 + d * 34 - 13 + i * 6, -60, 1, 14, "8ab0ff") for i in range(1, 4)]; s.flat(); s.rod(-2, -53, -2 + d * 22, -53, "d8d0e8", 1.6).cut()
	eye(s, -2, -53, 14, (.5, .5), "ff7a2a"); s.cut().glow(-2, -53, 24, "ffb03a", .5)


def ejder(s):
	s.ball(14, 30, 17, 14, "d84a2a").cut().poly([(14, 18), (46, 20), (52, 30), (44, 34), (16, 34)], "e86a3a", 3).cut().poly([(14, 36), (42, 38), (46, 44), (16, 46)], "c83a2a", 2).cut()
	for i in range(5): s.poly([(18 + i * 6, 34), (23 + i * 6, 34), (20 + i * 6, 40)], "fff8e0", 1)
	s.cut(); eye(s, 20, 22, 6, (.8, 0), "ffd23a"); s.cut().ball(47, 24, 2, 2, INK).cut()
	for x, y, r in ((54, 37, 7), (64, 34, 5), (70, 40, 4)): s.ball(x, y, r, r, "ffa03a").cut()
	s.poly([(4, 20), (-2, 8), (10, 16)], "ffe066", 1).cut().glow(58, 36, 20, "ff9a3a", .5)


def topuz(s):
	s.tube([(-14, 42), (-34, 50), (-50, 40), (-54, 22)], "8a5ac8", 7, 5).cut()
	for i in range(10):
		a = math.tau * i / 10
		s.poly([(-56 + math.cos(a + .25) * 14, 4 + math.sin(a + .25) * 14), (-56 + math.cos(a) * 25, 4 + math.sin(a) * 25), (-56 + math.cos(a - .25) * 14, 4 + math.sin(a - .25) * 14)], "f4e8c0", 1).cut()
	s.ball(-56, 4, 16, 16, "7a6a9a").cut(); eye(s, -61, 1, 4, (-.4, .4), "c03a3a"); eye(s, -51, 1, 4, (-.4, .4), "c03a3a"); s.cut(); maw(s, -56, 11, 7, 2.6, 1, 3); s.cut(False, False)


def bataklik(s):
	s.ball(0, 30, 25, 24, "6a8a3a").cut()
	for x, y, l in ((-20, 38, 14), (-6, 44, 18), (10, 42, 16), (21, 36, 14)): s.rod(x, y, x, y + l, "6a8a3a", 5, 3).cut()
	for x, y, r in ((-12, 18, 4), (12, 22, 5), (-4, 34, 6), (16, 36, 3)): s.ball(x, y, r, r, "b8e05a").cut()
	eye(s, -12, 28, 4, (.4, 0), "e0c020"); s.cut(); s.tube([(16, 8), (22, -2)], "4a6a2a", 2).cut().ball(23, -5, 3, 6, "8a5a34").cut().glow(0, 34, 40, "9ad83a", .3)


def kres(s):
	s.poly([(-56, 28), (-14, 26), (-12, 52), (-50, 54)], "ffb0c8", 4).cut(); s.fl(-54, 34, -14, 32, "e8708a", 2).flat()
	for x, y, c in ((-50, 22, "8ac8ff"), (-38, 14, "ffe8a0"), (-26, 21, "ff9a8a")):
		s.ball(x, y, 8, 8, c).cut(); eye(s, x - 3, y - 1, 2.6, (.5, 0), INK); eye(s, x + 3, y - 1, 2.6, (.5, 0), INK); s.cut(); s.fe(x, y + 4, 2, 1.4, INK).flat()


def pervane(s):
	s.rod(-2, -34, -2, -50, "a8a0b8", 3).cut()
	for d in (-1, 1):
		s.tube([(-2, -52), (-2 + d * 26, -56), (-2 + d * 48, -50)], SKIN, 5, 4).cut(); hand(s, -2 + d * 54, -48, d, False)
	s.ball(-2, -52, 6, 5, RED).cut()


ORGANS = [goz, agiz, kuyruk, kol2, kirpi, burun, mide, anten, koltuk, yumurta, kulak, kafa, deri, dil, dis, kalp]
FUSED = [uydu, ejder, topuz, bataklik, kres, pervane]


def ucube(f):
	s = Lab(170, 140)
	if f < 32: ORGANS[f % 16](s, f >= 16)
	else: FUSED[f - 32](s)
	return s.finish()


def ikon(f):
	im = ucube(f)
	im = im.crop(im.getbbox())
	k = min(1, 62 / max(im.size))
	if k < 1: im = im.resize((max(1, int(im.width * k)), max(1, int(im.height * k))), Image.LANCZOS).quantize(48, method=Image.Quantize.FASTOCTREE).convert("RGBA")
	out = Image.new("RGBA", (64, 64)); out.paste(im, ((64 - im.width) // 2, (64 - im.height) // 2))
	return out


# ---------------------------------------------------------------- eşyalar

def esya(i):
	s = Lab(48, 48)
	if i == 0:  # anne terliği
		s.poly([(-20, 8), (-4, 2), (18, -4), (21, 2), (4, 12), (-18, 14)], "ffb0d0", 2).cut().poly([(-2, -8), (8, -10), (15, -2), (0, 5)], "e8486a", 3).cut().ball(6, -5, 3.4, 3.4, "fff6e0").cut(); eye(s, 13, -7, 3.6, (.8, 0), "c03030"); s.cut()
	elif i == 1:  # tava
		s.rod(-20, 10, -4, 2, "5a3a2a", 3).cut().ball(9, -3, 13, 12, "4a4a5e", 0, .7).cut().ball(9, -3, 9, 8, "2a2a3a", 0, .8).cut().ball(9, -2, 6, 5, "fff8f0", 0, .6).cut().ball(10, -3, 2.6, 2.4, "ffc83a").cut()
	elif i == 2:  # çamur hortumu
		s.tube([(-20, 12), (-14, -2), (-4, 6), (4, 0)], "3aa86a", 4).cut().poly([(2, -6), (16, -8), (16, 8), (2, 5)], "ffb03a", 2).cut(); [s.ball(20, -6 + j * 6, 3, 3, "8a5a34") for j in range(3)]; s.cut()
	elif i == 3:  # şemsiye
		s.rod(-20, 8, 20, -8, "8a5a34", 1.8).cut().poly([(-6, -8), (12, -16), (21, -9), (17, 3), (0, 10)], "5a6ae0", 3).cut(); s.fl(-3, 1, 19, -8, "b0b8ff").fl(-4, -4, 16, -13, "b0b8ff").flat(); s.tube([(-20, 8), (-22, 14), (-17, 16)], "8a5a34", 1.8).cut()
	elif i == 4:  # lavabo pompası
		s.rod(-21, 9, 4, 0, "d8a86a", 2.4).cut().poly([(2, -7), (10, -13), (20, 4), (16, 13), (5, 7)], "d8483c", 4).cut().ball(18, 4, 4, 9, "8a2a2a", -.4, .6).cut()
	elif i == 5:  # kaçak priz
		s.tube([(-22, 14), (-16, 2), (-8, 10), (0, 2)], "3a3a4a", 2.4).cut().box(-3, -9, 15, 17, "f4f0f8", 2).cut().rod(12, -5, 20, -5, "d8d0a0", 1.6).rod(12, 4, 20, 4, "d8d0a0", 1.6).cut(); eye(s, 1, -3, 2.4, (.7, 0), INK); eye(s, 7, -3, 2.4, (.7, 0), INK); s.cut().glow(19, 0, 14, "fff080", .6)
	elif i == 6:  # tencere
		s.box(-15, -10, 30, 20, "b8c0d0", 3).cut().rod(-15, -2, -21, -2, INK, 2).rod(15, -2, 21, -2, INK, 2).cut().box(-17, 7, 34, 5, "d8e0f0", 1).cut().ball(0, -13, 3, 3, INK).cut()
	elif i == 7:  # huni
		s.poly([(-3, -20), (3, -20), (6, -6), (19, 12), (-19, 12), (-6, -6)], "ff8a3a", 4).cut().box(-20, 10, 40, 4, "ffb06a", 1).cut()
	elif i == 8:  # canlı peruk
		for x, y, r in ((-12, 4, 9), (12, 4, 9), (0, -4, 13), (-16, 11, 6), (16, 11, 6)): s.ball(x, y, r, r, "8a4a2a")
		s.cut(); eye(s, -4, -2, 4, (.2, -.4), "3a8f5a"); eye(s, 6, -2, 4, (.2, -.4), "3a8f5a"); s.cut().tube([(-8, -14), (-12, -20)], "b86a3a", 1.4).tube([(4, -16), (9, -21)], "b86a3a", 1.4).cut()
	elif i == 9:  # battaniye
		s.poly([(-14, -18), (10, -18), (17, 18), (6, 14), (-4, 19), (-19, 15)], "d85a7a", 4).cut(); [s.fr(-13 + j * 8, -10 + k * 9, 4, 4, "ffd0dc") for j in range(3) for k in range(3)]; s.flat()
	elif i == 10:  # vantilatör
		s.ball(0, 0, 18, 18, "8a90a8", 0, .6).cut().ball(0, 0, 14, 14, "3a4058", 0, .8).cut()
		for j in range(3): a = math.tau * j / 3; s.ball(math.cos(a) * 7, math.sin(a) * 7, 7, 4, "8ae0d8", a).cut()
		s.ball(0, 0, 3, 3, RED).cut()
	elif i == 11:  # rögar kapağı
		s.ball(0, 0, 19, 19, "6a7088", 0, .7).cut(); [s.fr(-11 + j * 8, -11 + k * 8, 5, 5, "4a5068") for j in range(3) for k in range(3)]; s.flat(); eye(s, 1, 0, 5, (.5, 0), "c0a020", .3, "6a7088"); s.cut()
	elif i == 12:  # bakan misket
		s.ball(0, 0, 15, 15, "8ad8e8").cut(); eye(s, 1, 1, 9, (.4, .2), "8a3ac0"); s.cut().ball(-7, -8, 3, 2, "ffffff").flat().glow(0, 0, 22, "8ad8e8", .3)
	elif i == 13:  # sarımsak
		for x in (-7, 7, 0): s.ball(x, 5, 9, 11, "f4ecf0").cut()
		s.tube([(0, -5), (1, -14), (5, -19)], "c8d88a", 2.6).cut(); s.fe(-4, 4, 1.6, 2, INK).fe(5, 4, 1.6, 2, INK).fl(-3, 10, 4, 10, INK).flat()
	else:  # şişmiş pil
		s.ball(0, 2, 14, 17, "4ab05a").cut().box(-13, 2, 26, 8, "ffd23a", 1).cut().box(-4, -20, 8, 6, "d8d8e8", 1).cut().text(0, 3, "+", INK).flat(); [s.ball(12 + j * 4, -8 - j * 4, 2.4, 2.4, "b8ff6a") for j in range(2)]; s.cut()
	return s.finish()


# ---------------------------------------------------------------- yol insanları

def olay(i):
	s = Lab(96, 96)
	if i == 0:  # SLOP KAMYONU
		s.box(-4, -30, 50, 54, "d8d0e0", 3).cut().box(-44, -14, 40, 38, "e0483c", 4).cut().box(-40, -10, 24, 16, "9ae0f0", 2).cut()
		eye(s, -34, -3, 6, (-.6, .2), "c08a20", .3, "9ae0f0"); eye(s, -22, -3, 6, (-.6, .2), "c08a20", .3, "9ae0f0"); s.cut()
		maw(s, -27, 14, 14, 4, 2, 4, False, "a82a2a"); s.cut(False, False).text(21, -8, "SLOP", "d8342a").flat().ball(44, 8, 3, 8, "9ad83a").cut()
		for x in (-28, 6, 32): s.ball(x, 28, 10, 10, "3a3a4a").cut().ball(x, 28, 4, 4, "c8c8d8").cut()
		s.fr(-14, 14, 4, 4, "ffe27a").flat()
	elif i == 1:  # BİTTEKİN: koca bıyıklı berber bit
		for d in (-1, 1): s.tube([(d * 14, 18), (d * 30, 22), (d * 32, 40)], "7a5a3a", 3).tube([(d * 12, 28), (d * 22, 36), (d * 22, 44)], "7a5a3a", 3).cut()
		s.ball(0, 18, 21, 26, "b8885a").cut().poly([(-16, 6), (16, 6), (20, 40), (-20, 40)], "f4f4ff", 3).cut(); s.fr(-17, 18, 34, 2, "5a8ae0").fr(-18, 28, 36, 2, "5a8ae0").flat()
		s.ball(0, -16, 18, 16, "c89a6a").cut(); s.fl(-13, -18, -3, -16, INK, 2).fl(13, -18, 3, -16, INK, 2).flat()
		s.ball(-9, -6, 11, 5, "e8e0d8", .25).ball(9, -6, 11, 5, "e8e0d8", -.25).cut()
		for d in (-1, 1): s.tube([(d * 6, -30), (d * 12, -42), (d * 18, -40)], "7a5a3a", 1.6).cut()
		s.rod(24, 14, 38, 0, "c89a6a", 4).cut().rod(36, 2, 45, -18, "e8ecf8", 2.4).cut().rod(40, 0, 34, -20, "e8ecf8", 2.4).cut().ball(38, 6, 4, 4, RED).cut()
	elif i == 2:  # HALİS NASYON: kendinden emin, gözü kaymış ekran
		s.box(-22, -36, 44, 38, "5a6ad0", 4).cut().box(-17, -31, 34, 26, "0f1a3a", 2).cut(); eye(s, -8, -20, 6, (-1, -.8), "3ac8f0"); eye(s, 8, -20, 6, (1, .8), "3ac8f0"); s.cut(); s.tube([(-7, -9), (0, -7), (8, -10)], "ffffff", 1.2).cut()
		s.poly([(-16, 4), (16, 4), (20, 40), (-20, 40)], "3a4a9a", 3).cut().poly([(-4, 4), (4, 4), (2, 24), (-2, 24)], RED, 1).cut()
		s.tube([(-17, 12), (-32, 14), (-38, -2)], "3a4a9a", 4.4).cut().ball(-38, -6, 5, 5, SKIN).rod(-38, -8, -41, -20, SKIN, 2).cut().tube([(17, 12), (30, 22), (22, 32)], "3a4a9a", 4.4).cut(); s.box(-28, 38, 16, 8, INK, 2).box(10, 38, 16, 8, INK, 2).cut().text(0, 27, "%100", "ffe066").flat()
	elif i == 3:  # BULDOK
		s.ball(6, 18, 27, 20, "c8a07a").cut(); [s.rod(x, 28, x, 42, "c8a07a", 6).cut() for x in (-10, 6, 24)]
		s.ball(-14, -8, 24, 20, "d8b08a").cut().poly([(-34, -22), (-28, -40), (-20, -24)], "a87a5a", 2).poly([(-4, -26), (6, -38), (8, -18)], "a87a5a", 2).cut(); eye(s, -24, -13, 5, (-.4, .5), "6a4a2a", .35, "d8b08a"); eye(s, -8, -13, 5, (-.4, .5), "6a4a2a", .35, "d8b08a"); s.cut()
		s.ball(-24, 4, 10, 8, "ecd0b0").ball(-8, 4, 10, 8, "ecd0b0").cut().ball(-16, -4, 5, 4, INK).cut().poly([(-26, 8), (-22, 8), (-24, 1)], "fff8e8", 1).poly([(-10, 8), (-6, 8), (-8, 1)], "fff8e8", 1).cut(); [s.fl(-2 + j * 4, -6, 4 + j * 4, 4, "a03a3a") for j in range(3)]; s.flat()
		s.box(-38, 8, 14, 16, "f4f0ff", 1).cut(); [s.fr(-36, 11 + j * 4, 9, 1, "5a5a8a") for j in range(3)]; s.flat()
	elif i == 4:  # BAKİ.BAK: yorgun kaset
		s.box(-34, -26, 68, 46, "4a4a62", 4).cut().box(-28, -20, 56, 24, "f0e4c8", 2).cut(); eye(s, -13, -7, 8, (.2, .4), "8a5a3a", .4, "f0e4c8"); eye(s, 13, -7, 8, (.2, .4), "8a5a3a", .4, "f0e4c8"); s.cut().text(-20, 11, "BAKI", "f0e4c8").flat()
		s.tube([(-6, 11), (0, 9), (6, 11)], "f0e4c8", 1.4).cut(); s.tube([(20, 18), (30, 28), (18, 34), (32, 42)], "5a3a2a", 2).cut(); [s.rod(x, 20, x, 40, SKIN, 3).cut().ball(x - 2, 42, 6, 3.4, INK).cut() for x in (-12, 8)]
	elif i == 5:  # BEŞİK
		s.tube([(-34, 40), (0, 46), (34, 40)], "8a5a34", 3).cut().poly([(-34, 6), (34, 6), (26, 36), (-26, 36)], "a8784a", 4).cut(); [s.fr(-22 + j * 12, 10, 3, 24, "6a4424") for j in range(5)]; s.flat()
		s.ball(-4, -4, 15, 14, "f0c0a0").cut(); eye(s, -10, -6, 4, (-.5, 0), "3a6ad0"); eye(s, 2, -6, 4, (-.5, 0), "3a6ad0"); s.cut(); [s.ball(x, 5, 4, 5, "4a3424") for x in (-13, -7, -1, 5)]; s.cut().ball(-4, 4, 4, 3, "ffd23a").cut().ball(-4, -18, 3, 3, "4a3424").cut()
		s.poly([(8, 6), (32, 6), (34, -26), (16, -20)], "f4f0ff", 3).cut()
	elif i == 6:  # TEFECİ SALYANGOZ
		s.poly([(-44, 40), (-36, 26), (34, 28), (46, 42)], "c8b86a", 4).cut().tube([(-34, 34), (-36, 8), (-30, -4)], "c8b86a", 8, 7).cut()
		for r, c in ((24, "8a5ac8"), (17, "a87ae0"), (10, "8a5ac8"), (4, "ffd23a")): s.ball(10, 10, r, r, c, 0, .3).cut()
		for x in (-38, -24): s.tube([(-31, -6), (x, -20)], "c8b86a", 2).cut(); eye(s, x, -24, 6, (-.5, .2), "a02020", .35, "c8b86a"); s.cut()
		s.box(-42, -44, 24, 12, INK, 2).cut().box(-47, -33, 34, 4, INK, 1).cut(); s.fr(-42, -36, 24, 2, "ffd23a").flat(); s.tube([(-38, 2), (-32, 4), (-26, 1)], INK, 1).cut().ball(-14, 24, 6, 6, "ffd23a").cut().text(-14, 21, "1", "8a5a10").flat()
	elif i == 7:  # BOY AYNASI
		s.ball(0, -2, 27, 40, "d8a03a", 0, .5).cut().ball(0, -2, 21, 34, "a8d8e8", 0, .7).cut(); eye(s, -8, -10, 6, (.9, -.6), "3a6a8a"); eye(s, 8, -10, 6, (.9, -.6), "3a6a8a"); s.cut(); s.tube([(-6, 10), (0, 7), (7, 11)], "3a5a6a", 1.4).cut(); s.fl(-14, -26, -6, -32, "ffffff", 2).fl(-16, -18, -2, -30, "ffffff").flat()
		s.rod(-16, 34, -22, 45, "a8702a", 3).rod(16, 34, 22, 45, "a8702a", 3).cut().ball(16, 6, 3, 4, "7ac8ff").cut()
	elif i == 8:  # ESNAF LOKANTASI: kepçeli aşçı, bakan çorba
		s.poly([(-20, -4), (16, -4), (20, 26), (-24, 26)], "f4f4ff", 3).cut().ball(-2, -18, 14, 13, SKIN).cut(); s.ball(-10, -36, 9, 8, "ffffff").ball(2, -39, 10, 9, "ffffff").ball(12, -34, 8, 7, "ffffff").cut().box(-14, -32, 26, 6, "ffffff", 1).cut()
		eye(s, -8, -18, 4, (-.2, .6), "5a3a1a"); eye(s, 4, -18, 4, (-.2, .6), "5a3a1a"); s.cut().ball(-5, -9, 7, 3, "3a2418", .1).ball(4, -9, 7, 3, "3a2418", -.1).cut()
		s.box(-34, 16, 60, 28, "7a8098", 4).cut().ball(-4, 17, 28, 7, "8ac84a", 0, .7).cut(); eye(s, -14, 15, 5, (0, -.6), "c03a3a"); s.cut().ball(8, 16, 4, 3, "ffb03a").cut().rod(20, 0, 32, 16, SKIN, 4).cut().rod(34, 14, 24, -20, "c8d0e0", 2).cut().ball(24, -22, 6, 5, "c8d0e0").cut()
	elif i == 9:  # TURİST KAFİLESİ
		for x, y, c, h in ((-26, 6, "ff9ad4", "ffe066"), (26, 4, "8ae0c8", "ff8a5a"), (0, 12, "8ab8ff", "f4f4ff")):
			s.poly([(x - 12, y + 6), (x + 12, y + 6), (x + 14, 44), (x - 14, 44)], c, 3).cut().ball(x, y - 8, 11, 11, "f4c8a8").cut().ball(x, y - 16, 15, 4, h).cut().ball(x, y - 21, 8, 6, h).cut()
			eye(s, x - 4, y - 8, 3.4, (0, 0), "3a6ad0"); eye(s, x + 5, y - 8, 3.4, (0, 0), "3a6ad0"); s.cut(); s.fe(x, y - 1, 3, 2.4, INK).flat()
		s.box(-8, 22, 18, 13, "3a3a4a", 2).cut().ball(1, 28, 5, 5, "8ad8ff").cut().glow(1, 28, 26, "ffffff", .5)
	elif i == 10:  # GEÇEN SEFERKİ SEN
		s.ball(0, 40, 40, 6, "6a4a34").cut()
		t = Lab(96, 96); sneaker(t, .82, mix(HIDE, "8a8a9a", .55), 0); dead(t, -17, -6, 4); dead(t, -5, -6, 4); t.cut(False, False)
		im = t.finish().rotate(-28, Image.NEAREST)
		s.rod(20, 34, 40, 30, SKIN, 4).cut().rod(34, 42, 44, 40, SKIN, 4).cut()
		out = s.finish(); out.alpha_composite(im, (0, 8))
		u = Lab(96, 96); u.rod(-28, 40, -28, -2, "8a5a34", 2.4).rod(-38, 8, -18, 8, "8a5a34", 2.4).cut().tube([(-6, -24), (-2, -32), (-8, -40)], "d8e8ff", 2).cut()
		v = u.finish(); v.alpha_composite(out)
		return ground(v)
	else:  # BEŞİĞİN ANNESİ
		s.poly([(-26, 0), (26, 0), (34, 44), (-34, 44)], "c83a6a", 5).cut(); [s.ball(-20 + j * 13, 14 + (j % 2) * 14, 4, 4, "ffd0e0") for j in range(4)]; s.cut().ball(0, -16, 20, 18, "f0c0a0").cut().ball(0, -32, 18, 9, "4a3424").ball(14, -40, 7, 7, "4a3424").cut()
		eye(s, -8, -17, 6, (-.4, .2), "a02020"); eye(s, 8, -17, 6, (-.4, .2), "a02020"); s.cut(); s.fl(-16, -28, -3, -22, INK, 3).fl(16, -28, 3, -22, INK, 3).flat(); cry(s, 0, -4, 8, 5); s.cut(False, False)
		s.tube([(26, 8), (38, -6), (36, -24)], "f0c0a0", 6, 5).cut().poly([(26, -44), (36, -46), (42, -26), (32, -24)], "4a8fe8", 2).cut().box(26, -40, 14, 7, "ffe066", 1).cut()
	return ground(s.finish())


def yavru(f):
	s = Lab(28, 28)
	two = f >= 2
	for x in (-4, 4): s.ball(x + (1.5 if (f % 2) == (x > 0) else -1), 11, 2.6, 1.8, "ffb0a0").cut()
	s.ball(0, 5, 7, 6, "f4f0d0").cut()
	for x, c in (((-5, "8ac8ff"), (5, "ff9a8a")) if two else ((0, "f4f0d0"),)):
		s.ball(x, -3, 6, 6, c).cut(); eye(s, x - 2, -4, 2, (.6, 0), INK); eye(s, x + 2.4, -4, 2, (.6, 0), INK); s.cut(); s.fe(x + 1, 0, 1.6, 1.2, "a02a3a").flat()
	return s.finish()


SHEETS = {"govde": (govde, 2), "kol": (kol, 1), "ucube": (ucube, 38), "ikon": (ikon, 38), "esya": (esya, 15), "olay": (olay, 12), "yavru": (yavru, 4)}


def make(name):
	draw, n = SHEETS[name]
	strip([draw(i) for i in range(n)]).save(f"{ART}/w4_{name}.png")
	return name


if __name__ == "__main__":
	with ProcessPoolExecutor(4) as pool:
		print(" ".join(pool.map(make, sys.argv[1:] or list(SHEETS))))
