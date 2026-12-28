"""World 4'ün derinlik resimleri: hamiler, hediyeler, huylar, dükkânlar, kahraman kafaları • python -X utf8 tools/build_w4_hami.py [hami|huy|hediye|dukkan|kafa|hava|kabuk|boss2 ...]

w4_hami: 8 hami 96x96.   w4_huy: 8 huy 28x28.   w4_hediye: 40 hediye + 10 ortak iş 40x40.   w4_dukkan: 17 dükkân x 3 kat 84x116.
w4_kafa: 4 kahraman x 5 hâl 96x80 (sakin, kırpan, konuşan, canı yanan, bağıran; SAĞ TEK'inki w4_tek'tedir).
w4_boss2: ÇEKECEK, ÇAMAŞIR ANA, SÜPÜRGE x 4 kare 208x176.   w4_hava: 7 hava 40x40.   w4_kabuk: 40x40: sağlam parça, kırık parça, Boss'un üstündeki üç plaka.   w4_mahalle: köyün zemini 510x342.
Sıralar scripts/w4/w4_bilgi.gd ile aynıdır.
"""
import math
import sys
from concurrent.futures import ProcessPoolExecutor

from PIL import Image

from build_w4 import ART, SKIN, SOLE, ground, sneaker
from pixel_lab import INK, Lab, cry, dead, eye, hashed, maw, mix, spiral, strip

RED, PAPER, GOLD, STEEL, WOOD = "d8483c", "f4f0ff", "ffd23a", "c8d0e0", "8a5a34"


def flame(s, x, y, k, face=False):
	s.poly([(x - 9 * k, y), (x - 10 * k, y - 10 * k), (x - 5 * k, y - 7 * k), (x - 2 * k, y - 21 * k), (x + 3 * k, y - 11 * k), (x + 8 * k, y - 15 * k), (x + 9 * k, y - 3 * k), (x + 5 * k, y + 3 * k), (x - 5 * k, y + 3 * k)], "ff6b2c", 2).cut()
	s.poly([(x - 5 * k, y), (x - 4 * k, y - 7 * k), (x, y - 12 * k), (x + 4 * k, y - 6 * k), (x + 4 * k, y + k), (x, y + 3 * k)], "ffe066", 1).cut(False, False)
	if face: eye(s, x - 3 * k, y - 3 * k, 2.6 * k, (.4, 0), INK); eye(s, x + 3 * k, y - 3 * k, 2.6 * k, (.4, 0), INK); s.cut()
	return s


def zap(s, x, y, k, c="ffe23a"):
	return s.poly([(x + 2 * k, y - 12 * k), (x - 7 * k, y + 2 * k), (x - k, y + 2 * k), (x - 4 * k, y + 12 * k), (x + 7 * k, y - 3 * k), (x + k, y - 3 * k), (x + 6 * k, y - 12 * k)], c, 1.4).cut()


def drop(s, x, y, k, c="e02a3a"):
	return s.poly([(x, y - 9 * k), (x + 5 * k, y), (x - 5 * k, y)], c, 1).ball(x, y + 2 * k, 5.4 * k, 5.4 * k, c).cut().fr(x - 3 * k, y, 2 * k, 2 * k, "ffffff").flat()


def cloud(s, x, y, k, c):
	return s.ball(x - 8 * k, y + 2 * k, 7 * k, 6 * k, c).ball(x + 8 * k, y + 2 * k, 7 * k, 6 * k, c).ball(x, y - 3 * k, 9 * k, 8 * k, c).cut()


def key(s, x, y, k, c=GOLD):
	return s.ball(x, y - 6 * k, 5 * k, 5 * k, c).cut().fe(x, y - 6 * k, 2 * k, 2 * k, INK).flat().rod(x, y - k, x, y + 11 * k, c, 1.5 * k).box(x, y + 5 * k, 5 * k, 2.4 * k, c, 1).box(x, y + 9 * k, 4 * k, 2.4 * k, c, 1).cut()


def num(s, x, y, r, c, n):
	return s.ball(x, y, r, r, c).cut().fe(x, y, r * .62, r * .56, "ffffff").flat().text(x, y - 3, n, INK).flat()


# ---------------------------------------------------------------- hamiler

def hami(i):
	s = Lab(96, 96)
	if i == 0:  # KOMBİCİ ŞEVKET: kendisi de kombi
		flame(s, -8, -30, .8); flame(s, 8, -29, .7)
		for d in (-1, 1): s.rod(d * 10, 34, d * 11, 45, "5a6a8a", 4).cut().ball(d * 14, 45, 7, 3, INK).cut()
		s.box(-22, -30, 44, 66, "f0ece4", 4).dither(.12).cut().box(-22, -30, 44, 7, "ff8a3a", 2).cut()
		s.box(-14, 8, 28, 18, INK, 2).cut(); flame(s, -5, 23, .55); flame(s, 5, 23, .5); [s.fr(-13 + j * 5, 8, 1, 18, "5a5570") for j in range(1, 6)]; s.flat()
		eye(s, -8, -13, 7, (.4, .3), "c0502a", .25, "f0ece4"); eye(s, 8, -13, 7, (.4, .3), "c0502a", .25, "f0ece4"); s.cut()
		s.ball(-8, -2, 9, 4.4, "4a2a1a", .2).ball(8, -2, 9, 4.4, "4a2a1a", -.2).cut()
		s.tube([(-22, -4), (-34, 6), (-32, 20)], STEEL, 4).cut().ball(-32, 22, 5, 5, SKIN).cut()
		s.tube([(22, -4), (34, -8), (36, -22)], STEEL, 4).cut().ball(36, -24, 5, 5, SKIN).cut().rod(36, -26, 40, -40, STEEL, 2.4).cut().ball(41, -42, 5, 5, STEEL).cut().fr(39, -48, 4, 5, INK).flat()
		num(s, 15, 31, 4, "ffe066", "")
	elif i == 1:  # ELEKTRİKÇİ VOLTAN: çarpıla çarpıla bu hale geldi
		for j in range(9): a = -2.75 + j * .3; s.poly([(math.cos(a - .16) * 13, -16 + math.sin(a - .16) * 13), (math.cos(a) * (27 + j % 2 * 6), -18 + math.sin(a) * (24 + j % 2 * 5)), (math.cos(a + .16) * 13, -16 + math.sin(a + .16) * 13)], "ffe23a" if j % 2 else "f4f0ff", 1)
		s.cut()
		s.poly([(-17, 2), (17, 2), (21, 36), (-21, 36)], "ff8a2a", 3).cut().fr(-19, 18, 38, 3, "f4f0a0").fr(-12, 3, 3, 32, "f4f0a0").fr(9, 3, 3, 32, "f4f0a0").flat()
		for d in (-1, 1): s.rod(d * 8, 34, d * 9, 44, "3a4a7a", 5).cut().ball(d * 11, 45, 7, 3, INK).cut()
		s.ball(0, -14, 16, 15, "8a6a5a").grain("3a2a2a", .35, 4, 2).cut()
		spiral(s, -7, -16, 5.4); eye(s, 7, -16, 6, (.6, -.5), "e8a020"); s.cut(); maw(s, 1, -5, 9, 3, 2, 3); s.cut(False, False)
		s.tube([(-19, 6), (-33, 14), (-36, -4)], "3a3a4a", 3).cut().box(-42, -16, 11, 12, PAPER, 2).cut().fr(-40, -21, 2, 5, STEEL).fr(-35, -21, 2, 5, STEEL).flat()
		s.tube([(19, 6), (33, 12), (38, -2)], "3a3a4a", 3).cut().box(32, -14, 11, 12, "3a3a4a", 2).cut(); zap(s, 38, -26, .7); s.glow(38, -26, 14, "ffe23a", .5)
	elif i == 2:  # LAĞIMCI RIZA: kapağı şapka gibi takar
		s.ball(0, 36, 40, 11, "4a4a5e").cut().ball(0, 34, 33, 8, INK).cut()
		s.poly([(-19, 0), (19, 0), (24, 36), (-24, 36)], "6a5a3a", 3).cut().poly([(-10, 8), (10, 8), (12, 36), (-12, 36)], "4a7a5a", 2).cut().rod(-10, 10, -15, -1, "4a7a5a", 2).rod(10, 10, 15, -1, "4a7a5a", 2).cut()
		s.ball(0, -14, 17, 15, SKIN).grain("7a5a34", .3, 5, 5).cut(); eye(s, -7, -15, 5.4, (-.3, .5), "5a7a2a", .35, SKIN); eye(s, 7, -15, 5.4, (-.3, .5), "5a7a2a", .35, SKIN); s.cut()
		s.ball(0, -8, 5, 4.4, "d88a6a").cut().fl(-7, -1, 7, -2, INK, 2).flat(); [s.fr(-9 + j * 4, 1 + j % 2, 1, 2, "5a4a3a") for j in range(5)]; s.flat()
		s.ball(0, -29, 25, 8, "8a90a4", 0, .4).cut().ball(0, -31, 20, 5, "6a7088", 0, .6).cut(); [s.fr(-14 + j * 7, -33, 3, 3, "c8d0e0") for j in range(5)]; s.flat()
		for x, y, k in ((-18, -22, 1), (15, -22, 1.3), (20, -20, .8)): s.tube([(x, y), (x, y + 7 * k)], "8ac84a", 2.4, 1.4).cut()
		s.rod(20, 6, 34, -2, "6a5a3a", 5).cut().ball(35, -4, 5, 5, SKIN).cut().rod(36, 14, 34, -28, "a8784a", 2.2).cut().poly([(24, -28), (44, -30), (40, -42), (28, -41)], RED, 3).cut()
		s.tube([(-20, 6), (-31, 16), (-24, 26)], "6a5a3a", 5).cut().ball(-23, 28, 5, 5, SKIN).cut()
	elif i == 3:  # KOKARCA HANIM: kuyruğu şişeden büyük
		s.tube([(14, 34), (36, 26), (38, -4), (26, -28), (10, -38)], "3a3450", 12, 9).cut().tube([(18, 34), (36, 24), (38, -4), (27, -26), (12, -37)], "f4f0ff", 4.4, 3).cut()
		s.poly([(-14, 4), (12, 4), (20, 44), (-24, 44)], "a83aa0", 3).cut(); [s.ball(-14 + j * 6, 8 + abs(j - 2) * -1, 2.4, 2.4, "fff6e8") for j in range(5)]; s.cut()
		s.ball(-2, -12, 17, 15, "3a3450").cut().poly([(-6, -27), (3, -27), (1, -6), (-4, -6)], "f4f0ff", 1).cut().ball(-3, -4, 11, 7, "f4f0ff").cut()
		s.poly([(-17, -20), (-14, -32), (-7, -25)], "3a3450", 1).poly([(8, -25), (14, -32), (16, -19)], "3a3450", 1).cut()
		for x in (-10, 6): eye(s, x, -14, 5.4, (-.5, .1), "9a3ac0", .4, "8a5ac8"); s.cut().fl(x - 6, -17, x - 9, -21, INK, 1).fl(x - 3, -19, x - 5, -23, INK, 1).fl(x + 3, -19, x + 3, -23, INK, 1).flat()
		s.ball(-4, -6, 3, 2.4, INK).cut().tube([(-9, 0), (-3, 3), (3, -1)], "e02a6a", 1.8).cut()
		s.rod(-14, 10, -30, 6, "3a3450", 4).cut().ball(-31, 4, 4.4, 4.4, "f4f0ff").cut().box(-40, -10, 14, 16, "9ad83a", 3).cut().box(-36, -16, 6, 6, GOLD, 1).cut().ball(-41, -15, 3, 3, "ff9ad4").cut()
		for x, y, r in ((-44, -24, 4), (-38, -31, 5), (-28, -36, 4)): s.ball(x, y, r, r, "b8e86a", 0, .4)
		s.cut()
	elif i == 4:  # NÖBETÇİ VAMPİR: üç gündür nöbette
		s.poly([(-30, -4), (-12, -20), (12, -20), (30, -4), (34, 44), (-34, 44)], "3a1a3a", 4).cut().poly([(-16, 2), (16, 2), (19, 44), (-19, 44)], "f4f4ff", 3).cut().poly([(-16, 2), (0, 18), (16, 2), (10, 0), (0, 9), (-10, 0)], "d0d4f0", 1).cut(); s.fr(4, 22, 10, 9, "d0d4f0").fr(8, 19, 2, 8, RED).flat()
		s.ball(0, -16, 15, 16, "d8d0e8").cut().poly([(-16, -22), (-15, -34), (0, -29), (15, -34), (16, -22), (8, -27), (0, -20), (-8, -27)], "2a2038", 2).cut()
		for d in (-1, 1): s.poly([(d * 14, -18), (d * 25, -26), (d * 15, -8)], "d8d0e8", 1).cut()
		eye(s, -6, -15, 5, (.1, .4), "d02a3a", .5, "b0a0c8"); eye(s, 6, -15, 5, (.1, .4), "d02a3a", .5, "b0a0c8"); s.cut().fl(-10, -8, -3, -9, "8a6a9a", 1).fl(10, -8, 3, -9, "8a6a9a", 1).flat()
		s.fl(-6, -5, 6, -5, INK, 2).flat().poly([(-5, -5), (-2, -5), (-3.4, 1)], "ffffff", 0).poly([(2, -5), (5, -5), (3.4, 1)], "ffffff", 0).cut()
		s.rod(37, 44, 37, -36, STEEL, 1.6).cut().rod(30, -36, 44, -36, STEEL, 1.4).cut().poly([(25, -34), (37, -34), (37, -16), (31, -12), (25, -16)], "e02a3a", 2).cut().fr(28, -29, 6, 4, "ffffff").flat().tube([(31, -12), (28, 4), (17, 14)], "e02a3a", 1.2).cut()
		s.tube([(-17, 8), (-30, 18), (-22, 26)], "f4f4ff", 5).cut().ball(-21, 26, 5, 5, "d8d0e8").cut().rod(-21, 22, -34, 10, "8fe0ff", 1.8).cut().rod(-34, 10, -39, 5, STEEL, 1).cut()
	elif i == 5:  # TOMBALACI: torbanın içi de o
		s.ball(0, 20, 32, 26, "7a3ac0").dither(.2).cut(); [s.ball(-18 + j * 12, 14 + (j * 7) % 16, 4, 4, GOLD) for j in range(4)]; s.cut().tube([(-20, 0), (0, 4), (20, 0)], "e8b020", 3.4).cut()
		s.ball(0, -14, 16, 14, SKIN).cut(); spiral(s, -7, -17, 6); spiral(s, 8, -17, 6); s.cut(); maw(s, 1, -5, 11, 5, 3, 3, True); s.cut(False, False).ball(0, -11, 3, 3, "ff5a5a").cut()
		s.poly([(-15, -25), (15, -25), (3, -46)], "e02a8a", 2).cut(); [s.fl(-10 + j * 7, -26, -5 + j * 5, -36, GOLD, 2) for j in range(3)]; s.flat().ball(3, -45, 4, 4, GOLD).cut()
		for d in (-1, 1): s.tube([(d * 22, 6), (d * 36, 0), (d * 36, -16)], "7a3ac0", 4.4).cut().ball(d * 36, -18, 5, 5, SKIN).cut()
		num(s, -36, -29, 8, "e02a5a", "99"); num(s, 36, -30, 8, "3a9fe8", "7"); num(s, 22, 38, 7, "4ac06a", "3")
	elif i == 6:  # KAPICI HÜSNÜ: kapı üstünde
		for d in (-1, 1): s.rod(d * 11, 32, d * 11, 43, "5a6a8a", 5).cut().ball(d * 14, 45, 8, 3, "c84a4a").cut()
		s.box(-27, -14, 54, 52, "8a5a34", 4).dither(.16).cut(); [s.box(-21 + (j % 2) * 23, -8 + (j // 2) * 21, 19, 17, "a8703c", 2).cut() for j in range(4)]; s.ball(21, 14, 3, 3, GOLD).cut()
		s.ball(0, -23, 17, 14, SKIN).cut().poly([(-18, -28), (-15, -40), (15, -40), (18, -28)], "3a5a9a", 2).cut().poly([(-20, -29), (20, -29), (24, -25), (-20, -25)], "2a3a6a", 1).cut().ball(0, -35, 3, 3, GOLD).cut()
		eye(s, -7, -21, 4.4, (0, .1), "4a3a2a", .4, SKIN); eye(s, 7, -21, 4.4, (0, .1), "4a3a2a", .4, SKIN); s.cut().ball(-7, -12, 9, 4, "e8e4e0", .2).ball(7, -12, 9, 4, "e8e4e0", -.2).cut()
		s.tube([(27, -4), (39, 4), (38, 18)], "5a8ae0", 5).cut().ball(38, 20, 5, 5, SKIN).cut().ball(38, 28, 7, 7, STEEL, 0, 1).cut().fe(38, 28, 4, 4, INK).flat()
		for j, c in enumerate((GOLD, STEEL, "ff9a5a")): key(s, 31 + j * 6, 39 - (j == 1) * -3, .55, c)
		s.tube([(-27, -4), (-39, 2), (-37, -16)], "5a8ae0", 5).cut().ball(-37, -18, 5, 5, SKIN).cut().rod(-37, -20, -37, -28, SKIN, 2).cut()
	else:  # BİLEYCİ ZİYA: gözü görmez, taşı döner
		s.poly([(-30, 44), (-22, 18), (22, 18), (30, 44), (22, 44), (17, 26), (-17, 26), (-22, 44)], WOOD, 2).cut()
		s.poly([(-15, -2), (11, -2), (15, 26), (-19, 26)], "5a6a7a", 3).cut().ball(-3, -16, 14, 14, SKIN).cut()
		s.ball(-9, -19, 6.4, 5.4, INK).ball(5, -19, 6.4, 5.4, INK).cut().fl(-3, -20, 0, -20, INK, 2).fr(-12, -22, 2, 2, "ffffff").fr(2, -22, 2, 2, "ffffff").flat()
		s.poly([(-15, -10), (9, -10), (6, 10), (-3, 16), (-12, 10)], "e8e4e0", 2).cut().fl(-6, -7, 1, -7, "a04a4a", 2).flat().poly([(-18, -26), (12, -26), (6, -36), (-12, -36)], "6a4a3a", 2).cut()
		s.ball(24, 16, 17, 17, "a8a0b8", 0, .5).cut().ball(24, 16, 5, 5, WOOD).cut(); [s.fl(24 + math.cos(a) * 8, 16 + math.sin(a) * 8, 24 + math.cos(a + .5) * 14, 16 + math.sin(a + .5) * 14, "7a7290") for a in (0, 1.6, 3.2, 4.8)]; s.flat()
		s.tube([(11, 2), (18, -6), (24, -8)], "5a6a7a", 4).cut().poly([(20, -6), (42, -14), (45, -10), (26, -1)], "e8ecf8", 1).cut().rod(13, -4, 21, -5, WOOD, 2.4).cut()
		for j in range(6): s.fl(36 + j * 2, -3 - j * 3, 39 + j * 2, -7 - j * 4, ("ffe066", "ff9a3a")[j % 2], 2)
		s.flat().glow(38, -8, 16, "ffe066", .5); s.tube([(-17, 4), (-28, 12), (-22, 22)], "5a6a7a", 4).cut().ball(-22, 23, 4.4, 4.4, SKIN).cut()
		[s.poly([(-40 + j * 6, 10), (-37 + j * 6, 10), (-38 + j * 6, 26 - j * 3)], "e8ecf8", 1) for j in range(3)]; s.cut().rod(-42, 9, -22, 9, WOOD, 1.8).cut()
	return ground(s.finish())


def huy(i):
	s = Lab(28, 28)
	if i == 0: s.poly([(-10, -9), (10, -9), (10, 2), (0, 11), (-10, 2)], "b8c4d8", 3).cut(); [s.ball(x, y, 1.6, 1.6, "8a94aa") for x, y in ((-7, -6), (7, -6), (0, 6))]; s.cut().fr(-1, -6, 2, 9, "7a86a0").flat()
	elif i == 1: s.ball(0, 0, 11, 11, "3a8af0", 0, .4).cut().ball(0, 0, 7, 7, "a8d8ff", 0, .5).cut().ball(0, 0, 3, 3, GOLD).cut()
	elif i == 2:
		s.ball(0, -3, 9, 9, "e8dcff").poly([(-9, -3), (9, -3), (9, 10), (5, 6), (1, 11), (-3, 6), (-9, 10)], "e8dcff", 1).cut().fe(-3, -3, 2, 3, INK).fe(4, -3, 2, 3, INK).fe(0, 3, 2, 2, INK).flat()
	elif i == 3: s.box(-10, -2, 20, 12, "ff9ad4", 3).cut(); [s.ball(x, y, r, r, "e8f8ff", 0, .3).cut() for x, y, r in ((-6, -6, 4), (3, -8, 3.4), (9, -4, 2.6))]
	elif i == 4: s.poly([(-11, 3), (-8, -7), (8, -7), (11, 3), (0, 8)], "ffffff", 2).cut().fr(-1.5, -6, 3, 9, RED).fr(-4.5, -3, 9, 3, RED).flat()
	elif i == 5: s.ball(-6, 0, 5.4, 8, "6ad8a8").cut().ball(6, 0, 5.4, 8, "6ad8a8").cut(); [eye(s, x, -2, 2.6, (0, 0), INK) for x in (-6, 6)]; s.cut(); [s.fr(-.5, -9 + j * 5, 1, 3, "ffffff") for j in range(4)]; s.flat()
	elif i == 6: s.ball(0, 1, 10, 9, "ff4a2a").cut().fl(-7, -4, -2, -1, INK, 2).fl(7, -4, 2, -1, INK, 2).fr(-5, 4, 10, 3, INK).fr(-4, 4, 2, 2, "ffffff").fr(1, 4, 2, 2, "ffffff").flat(); [s.fl(d * 8, -9, d * 10, -12, "ffb03a", 2) for d in (-1, 1)]; s.flat()
	else: cloud(s, 0, 1, .8, "b8d83a"); s.fl(-5, -2, -1, 0, INK, 1).fl(5, -2, 1, 0, INK, 1).fe(0, 4, 2, 1.6, INK).flat()
	return s.finish()


# ---------------------------------------------------------------- hediyeler

def hediye(i):
	s = Lab(40, 40)
	if i == 0: s.box(-15, 0, 20, 14, RED, 2).cut().fr(-12, 4, 14, 5, "ffe066").flat().rod(4, 6, 12, -6, "e8c890", 1.8).cut(); flame(s, 12, -7, .5)
	elif i == 1: [s.box(-15 + j * 6, -9, 5, 22, "f0ece4", 1).cut() for j in range(5)]; s.rod(-15, 9, 15, 9, STEEL, 1.4).cut(); [s.tube([(-9 + j * 9, -11), (-7 + j * 9, -14), (-9 + j * 9, -18)], "ff7a3a", 1.4).cut() for j in range(3)]
	elif i == 2: flame(s, -9, 15, .7); flame(s, 9, 15, .8); [s.rod(d * 6, 17, d * 4, -17, WOOD, 1.8).cut() for d in (-1, 1)]; [s.rod(-6, 12 - j * 7, 6, 12 - j * 7, "c8904a", 1.4).cut() for j in range(4)]
	elif i == 3: flame(s, 0, 13, 1.45, True); s.glow(0, 0, 19, "ff8a3a", .4)
	elif i == 4: s.rod(-4, 12, 7, -13, "f4f4ff", 4).cut().rod(-3, 9, 4, -7, "ff3a2a", 1.8).cut().ball(-6, 13, 6, 5, "ff3a2a").cut(); [s.fl(9, -2 - j * 4, 13, -1 - j * 4, INK) for j in range(3)]; s.flat(); s.ball(-13, -11, 3, 4, "8ad8ff").cut()
	elif i == 5: s.rod(-6, 17, -6, -16, WOOD, 2.4).cut().rod(-16, -11, 5, -11, WOOD, 1.8).cut().tube([(3, -11), (12, -4), (8, 6), (15, 14)], "3a3a4a", 1.6).cut(); zap(s, 12, 1, .6); s.tube([(-15, -11), (-17, 0)], "3a3a4a", 1.4).cut()
	elif i == 6: s.box(-12, -14, 24, 28, "e8e4f0", 3).cut().box(-7, -9, 14, 18, "3a3a4a", 1).cut().box(-3, -4, 6, 11, RED, 1).cut(); [s.fl(-13 - j, -2 + j * 5, -17 - j, -5 + j * 5, "ffe23a", 2) for j in range(2)]; [s.fl(13 + j, -8 + j * 5, 17, -12 + j * 5, "ffe23a", 2) for j in range(2)]; s.flat()
	elif i == 7: s.tube([(-17, -10), (-8, -8), (-3, 0)], RED, 2.6).cut().tube([(17, 12), (8, 9), (3, 1)], "3a6ad0", 2.6).cut(); zap(s, 0, 0, .95); s.glow(0, 0, 17, "ffe23a", .5)
	elif i == 8: s.poly([(-14, 16), (-9, 2), (9, 2), (14, 16)], "a84a3a", 2).cut().rod(0, 3, 0, -9, STEEL, 1.8).cut().ball(0, -10, 3, 3, GOLD).cut(); s.poly([(6, -19), (0, -14), (5, -13), (1, -9)], "ffe23a", 0).cut()
	elif i == 9: s.box(-9, -12, 18, 27, "4a4a5e", 2).cut().box(-4, -16, 8, 4, STEEL, 1).cut(); [s.fr(-6, 9 - j * 6, 12, 4, ("ff6ad8", "ff6ad8", "ff9ae8")[j]) for j in range(3)]; s.flat(); zap(s, 9, -4, .75)
	elif i == 10: s.poly([(-17, 0), (17, 0), (12, 13), (-12, 13)], "f4f4ff", 3).cut().ball(0, 0, 16, 4.4, "8a5a34").cut(); [s.ball(x, y, 3, 3, "a87a4a").cut() for x, y in ((-7, -4), (1, -6), (8, -3))]; s.rod(15, 0, 15, -10, STEEL, 1.6).cut().rod(15, -10, 10, -10, STEEL, 1.6).cut()
	elif i == 11: s.poly([(-9, 16), (-3, -15), (3, -15), (9, 16)], "ffd23a", 2).cut().fl(-2, 6, 3, -2, INK, 2).fe(3, -6, 2, 2, INK).fl(3, -1, -4, -2, INK, 2).fl(1, 3, 6, 7, INK, 2).flat(); s.ball(0, 16, 15, 3, "8a5a34").cut()
	elif i == 12: s.ball(0, 7, 17, 8, "6a7088", 0, .5).cut().fe(0, 7, 12, 5, INK).flat(); [s.fr(x, 6, 3, 3, "ffe066") for x in (-5, 3)]; s.flat(); s.ball(6, -9, 11, 6, "a8b0c8", -.5, .4).cut(); [s.fl(1 + j * 5, -8 - j * 3, 3 + j * 5, -5 - j * 3, "5a6078", 2) for j in range(3)]; s.flat()
	elif i == 13: s.box(-13, -11, 26, 24, "c8a070", 3).cut().fl(-13, -2, -4, 1, "6a4a2a").fl(-4, 1, -7, 8, "6a4a2a").fl(-4, 1, 5, -3, "6a4a2a").fl(5, -3, 12, 2, "6a4a2a").fl(5, -3, 3, -11, "6a4a2a").flat(); dead(s, -5, -4, 2); dead(s, 6, 4, 2); s.flat()
	elif i == 14: s.ball(0, 11, 18, 7, "7a4a2a").cut().poly([(-6, -17), (6, -17), (7, 8), (-7, 8)], "3a9a6a", 3).cut().ball(0, 10, 12, 4, "8a5a34").cut(); [s.ball(x, y, 2, 2, "a87a4a").cut() for x, y in ((-12, 4), (12, 5))]
	elif i == 15: s.box(-11, -5, 22, 20, "ff9ad4", 4).cut().box(-4, -12, 8, 7, GOLD, 1).cut().ball(9, -13, 4, 4, "e02a6a").cut().fr(-7, 0, 14, 8, "fff0f8").flat().text(0, 1, "NO1", "a83aa0").flat(); [s.ball(-10 - j * 4, -11 - j * 3, 2.4 - j * .5, 2.4 - j * .5, "b8e86a") for j in range(3)]; s.cut()
	elif i == 16: [s.rod(0, 0, x, y, "7aa82a", 1.4) for x, y in ((-11, -9), (12, -6), (3, 13), (-11, 9))]; s.cut().ball(0, 0, 7, 7, "9ad83a").cut(); [s.ball(x, y, 4, 4, "c8f07a").cut() for x, y in ((-12, -10), (13, -7), (3, 14), (-12, 10))]; eye(s, -2, -1, 2.4, (0, 0), INK); eye(s, 4, -1, 2.4, (0, 0), INK); s.cut()
	elif i == 17: s.ball(-5, 2, 9, 11, "a8783a").ball(5, 2, 9, 11, "a8783a").grain("5a3a1a", .4, 4, 3).cut().rod(0, -8, 3, -15, "5a3420", 1.4).cut().tube([(6, 0), (13, -4), (15, 3)], "ff9ad4", 2.4).cut(); eye(s, 15, 3, 2, (0, 0), INK); s.cut()
	elif i == 18: cloud(s, 2, -2, 1.15, "d0f08a"); [s.fr(x, y, 2, 2, "f4ffd8") for x, y in ((-4, -7), (4, -3), (9, 1), (-6, 2))]; s.flat(); s.box(-17, 6, 9, 11, "a83aa0", 2).cut().box(-15, 2, 5, 4, GOLD, 1).cut()
	elif i == 19: s.ball(0, 0, 13, 12, "c8f07a").cut(); dead(s, -5, -3, 3); dead(s, 5, -3, 3); s.flat().fe(0, 6, 3, 2, INK).flat().tube([(2, 7), (5, 12), (2, 15)], "e8506a", 2).cut()
	elif i == 20: s.rod(-15, 13, -3, 2, "5a8ae0", 2.8).cut().poly([(-4, 5), (1, -1), (14, -15), (12, -5), (2, 7)], "e8ecf8", 1).cut(); drop(s, 11, 9, .8)
	elif i == 21: [s.box(-13 + j * 10, -13, 7, 26, "d8f0ff", 3).cut().box(-12 + j * 10, -4 + j * 3, 5, 15 - j * 3, "e02a3a", 2).cut() for j in range(3)]; s.box(-16, 3, 32, 5, WOOD, 1).cut()
	elif i == 22: s.poly([(-11, -15), (11, -15), (11, 8), (0, 15), (-11, 8)], "e02a3a", 4).cut().fr(-6, -8, 12, 9, "ffffff").flat().text(0, -7, "0+", RED).flat().rod(0, -18, 0, -15, STEEL, 2).cut()
	elif i == 23: s.ball(0, 4, 14, 8, "f4f4ff", 0, .5).cut(); maw(s, 0, 4, 9, 4, 0, 3); s.cut(False, False).rod(-15, 10, -13, -15, STEEL, 1.6).cut().rod(15, 10, 14, -15, STEEL, 1.8).cut(); [s.rod(-16 + j * 3, -10, -16 + j * 3, -16, STEEL, 1) for j in range(3)]; s.cut()
	elif i == 24: s.poly([(-6, -17), (6, -17), (11, -8), (6, 17), (-6, 17), (-11, -8)], "5a3a2a", 3).cut().fr(-1.5, -10, 3, 14, GOLD).fr(-5, -7, 10, 3, GOLD).flat()
	elif i == 25: s.ball(0, 3, 12, 13, "fff0d8").cut(); [s.ball(x, y, 3, 3, c) for x, y, c in ((-5, -2, "ff6b2c"), (5, 0, "ffe23a"), (-3, 8, "9ad83a"), (5, 9, "8a5a34"))]; s.cut().fl(-9, -4, -3, -9, INK).fl(-3, -9, 2, -5, INK).fl(2, -5, 8, -10, INK).flat()
	elif i == 26: s.poly([(-16, -9), (8, -15), (12, 0), (-12, 6)], "ffe066", 2).cut().text(-2, -8, "x1", RED).flat().poly([(-12, 0), (13, -3), (15, 11), (-10, 14)], "ff9ad4", 2).cut().text(2, 2, "x2", "7a1a5a").flat()
	elif i == 27: s.box(-16, -10, 32, 22, "f4f0e0", 2).cut(); [s.fr(-14 + (j % 5) * 6, -8 + (j // 5) * 7, 5, 6, (RED, "ffffff", "3a9fe8")[(j * 7) % 3]) for j in range(15)]; s.flat().ball(-7, 1, 3, 3, GOLD).ball(5, 1, 3, 3, GOLD).cut()
	elif i == 28: num(s, 0, 0, 15, "7a3ac0", "99"); s.glow(0, 0, 19, "c88af0", .4)
	elif i == 29: s.ball(0, 5, 14, 12, "7a3ac0").cut().poly([(-7, -15), (7, -15), (5, -6), (-5, -6)], "9a5ae0", 1).cut().rod(-7, -6, 7, -6, GOLD, 1.8).cut().text(0, 2, "?", "ffe066").flat()
	elif i == 30: s.box(-12, -16, 24, 32, "7a86a0", 3).cut(); [s.ball(x, y, 1.6, 1.6, STEEL) for x in (-9, 9) for y in (-12, 0, 12)]; s.cut().box(-6, -11, 12, 7, "3a4a6a", 1).cut(); eye(s, 0, -8, 3, (0, 0), "3a6ad0"); s.cut().ball(6, 4, 2.4, 2.4, GOLD).cut()
	elif i == 31: s.poly([(-17, 10), (-12, -2), (12, -2), (17, 10)], "a8643a", 2).cut(); [s.poly([(-13 + j * 6, 4), (-9 + j * 6, 4), (-11 + j * 6, -10)], "e8ecf8", 1) for j in range(5)]; s.cut().text(0, 5, "HOP", "ffe9c8").flat()
	elif i == 32: s.ball(0, -7, 9, 9, STEEL, 0, 1).cut().fe(0, -7, 6, 6, INK).flat(); [key(s, x, y, .75, c) for x, y, c in ((-8, 5, GOLD), (0, 7, "ff9a5a"), (8, 5, STEEL))]
	elif i == 33: s.box(-14, 2, 16, 13, "3a9fe8", 2).cut().ball(-6, 2, 7, 2, "bfeaff").cut().rod(5, 12, 10, -16, WOOD, 1.8).cut(); [s.tube([(5, 10), (2 + j * 4, 17)], "f4f0ff", 1.8).cut() for j in range(4)]
	elif i == 34: s.box(-16, -9, 23, 19, "d8283a", 2).cut().text(-4, -5, "DIŞ", "ffffff").flat(); s.poly([(2, -3), (9, -3), (9, -9), (18, 1), (9, 11), (9, 5), (2, 5)], "ffffff", 1).cut()
	elif i == 35: s.poly([(-14, 13), (-10, 15), (15, -9), (15, -16), (8, -14)], "e8ecf8", 2).cut().rod(-16, 16, -10, 11, WOOD, 3).cut(); [s.fl(4 + 0, -4 - j, 4 + j * 3, -4 - j * 3, "ffffff") for j in range(1)]; s.flat().fr(9, -19, 2, 8, "ffffff").fr(6, -16, 8, 2, "ffffff").flat()
	elif i == 36: [s.poly([(-15 + j * 8, 9 - j * 5), (-5 + j * 8, 1 - j * 5), (0 + j * 8, -3 - j * 5), (-3 + j * 8, 3 - j * 5), (-12 + j * 8, 12 - j * 5)], ("8a94aa", "b8c0d4", "f0f4ff")[j], 1).cut() for j in range(3)]; [s.fl(-17 + j * 3, -8 - j * 3, -10 + j * 3, -11 - j * 3, "ffe066") for j in range(3)]; s.flat()
	elif i == 37: s.fl(-16, 12, -5, -8, "ffe066", 2).fl(-5, -8, 5, 8, "ffe066", 2).fl(5, 8, 13, -9, "ffe066", 2).flat().poly([(8, -8), (16, -16), (18, -4)], "ffb03a", 1).cut(); [s.ball(x, y, 3, 3, RED).cut() for x, y in ((-5, -10), (5, 10))]
	elif i == 38: s.box(-15, -17, 4, 34, WOOD, 1).cut().box(11, -17, 4, 34, WOOD, 1).cut().box(-15, -18, 30, 5, WOOD, 1).cut().poly([(-11, -8), (11, -13), (11, -2), (-11, 5)], "e8ecf8", 1).cut().box(-13, 12, 26, 5, "6a4424", 1).cut(); drop(s, 0, 9, .5)
	elif i == 39: s.rod(-13, 13, -4, 4, "ffb03a", 4.4).cut().rod(-4, 4, 11, -11, STEEL, 1.8).cut().poly([(8, -11), (12, -7), (17, -16)], STEEL, 1).cut(); [s.fl(9 - j * 6, 8 + j * 3, 13 - j * 6, 12 + j * 3, "8fe0ff", 2) for j in range(2)]; s.flat()
	# ortak işler: iki işin karışımı
	elif i == 40: s.box(-13, -8, 26, 22, "8a94aa", 2).cut(); zap(s, -4, 3, .8); flame(s, 9, -6, .75); flame(s, -9, -7, .6)
	elif i == 41: [s.box(-16 + (j % 2) * 5 + (j % 3) * 9 - (j // 3) * 1, -11 + (j // 3) * 8, 9, 7, "d8683a", 1).cut() for j in range(9)]; eye(s, -4, 0, 3, (0, 0), INK); eye(s, 5, 0, 3, (0, 0), INK); s.cut()
	elif i == 42: s.box(-9, -5, 18, 21, "5a8ae0", 3).cut().box(-4, -10, 8, 5, STEEL, 1).cut(); flame(s, 0, -10, .5); cloud(s, 9, 9, .5, "b8d83a"); s.text(-1, 2, "GAZ", "ffffff").flat()
	elif i == 43: s.ball(0, 9, 18, 7, "3a9fe8").cut(); zap(s, 0, -3, 1.0); [s.fl(x, 8, x + 5, 6, "ffffff") for x in (-13, 8)]; s.flat()
	elif i == 44: s.ball(0, 8, 18, 9, "6a7a2a").cut(); [s.ball(x, y, r, r, "9ab83a").cut() for x, y, r in ((-8, 4, 4), (3, 6, 5), (11, 3, 3), (-2, -5, 3))]; s.tube([(6, -4), (9, -10), (6, -16)], "c8f07a", 1.6).cut().tube([(-9, -5), (-12, -10), (-8, -15)], "c8f07a", 1.6).cut()
	elif i == 45: [s.ball(x, y, 7, 7, c).cut() for x, y, c in ((-9, 4, "c8f07a"), (9, 4, "ffe066"), (0, -7, "c8f07a"))]; [dead(s, x + d, y, 1.4) for x, y in ((-9, 3), (9, 3), (0, -8)) for d in (-2.6, 2.6)]; s.flat()
	elif i == 46: s.poly([(-15, -12), (8, -15), (11, 2), (-13, 4)], "e8ecf8", 2).cut().rod(9, 1, 14, 14, WOOD, 2.8).cut(); drop(s, -9, 11, .7); drop(s, 1, 9, .5)
	elif i == 47: s.poly([(-11, -14), (11, -14), (11, 3), (0, 15), (-11, 3)], "3a6ad0", 3).cut(); drop(s, 0, -1, 1.0)
	elif i == 48: [s.box(-16 + j * 8, -9, 5, 24, "a8b4cc", 1).cut().poly([(-16 + j * 8, -9), (-11 + j * 8, -9), (-13.5 + j * 8, -16)], "a8b4cc", 1).cut() for j in range(4)]; s.rod(-17, 2, 17, 2, "3a3a4a", 1.4).cut(); zap(s, 1, 1, .7)
	else: s.ball(0, 2, 13, 13, GOLD, 0, .4).cut().ball(0, 2, 9, 9, "ffb020", 0, .6).cut().text(0, -1, "77", "fff6d8").flat(); [s.fl(math.cos(a) * 15, 2 + math.sin(a) * 15, math.cos(a) * 18, 2 + math.sin(a) * 18, "ffe066", 2) for a in [j * math.tau / 8 for j in range(8)]]; s.flat()
	return s.finish()


# ---------------------------------------------------------------- dükkânlar

SHOPS = (("f0a878", "c84a34", "ff9a4a"), ("8a90a8", "4a4f6a", "e8ecf8"), ("8fd0d8", "2a7a98", "8fe8ff"), ("f0d880", "d89a2a", "ffe066"), ("f0b8c8", "c86a8a", "ffffff"), ("e88aa8", "a83a6a", "fff0f4"), ("b8a0e0", "5a3a9a", "ffd23a"), ("8ac8a8", "3a6a5a", "8affd8"), ("c84ad0", "6a2a7a", "f4ecd8"),
	("f4ece0", "e0602a", "ffb03a"), ("5a5a72", "3a3a4a", "ffe23a"), ("a88a5a", "5a4a34", "8ac84a"), ("d8a0e0", "8a3a9a", "c8f07a"), ("f4f4ff", "b02a3a", "ff8a9a"), ("9a5ae0", "e02a8a", "ffd23a"), ("7aa0d8", "3a5a9a", "ffd23a"), ("a8b0b8", "5a6a7a", "d8dcf0"))


def symbol(s, i, y):
	"""Çatının üstündeki koca simge: ne sattığı uzaktan okunur."""
	if i == 0: s.ball(0, y - 5, 12, 7, "e8b060").cut(); [s.fl(-7 + j * 6, y - 9, -4 + j * 6, y - 3, "a86a2a", 2) for j in range(3)]; s.flat()
	elif i == 1: s.rod(-6, y, 6, y - 14, WOOD, 2.2).cut().box(-3, y - 19, 18, 9, STEEL, 2).cut()
	elif i == 2: s.ball(0, y - 2, 12, 4, STEEL).cut(); [s.tube([(0, y - 4), (x, y - 15), (x * 2, y - 3)], "8fe8ff", 2, 1) for x in (-6, 6)]; s.cut()
	elif i == 3: s.box(-9, y - 16, 18, 15, "fff0c0", 1).cut().box(-12, y - 18, 24, 4, "a8683a", 1).box(-12, y - 3, 24, 4, "a8683a", 1).cut(); [s.fr(-9, y - 12 + j * 3, 18, 1, "d89a2a") for j in range(3)]; s.flat()
	elif i == 4: s.ball(0, y - 8, 9, 9, "ffe0c8").cut().fe(-3, y - 9, 1.4, 1.8, INK).fe(4, y - 9, 1.4, 1.8, INK).flat().ball(0, y - 4, 4, 3, "5ac8ff").cut().tube([(0, y - 17), (4, y - 20), (1, y - 22)], "6a4424", 1.4).cut()
	elif i == 5: s.box(-12, y - 11, 24, 11, RED, 2).cut().box(-14, y - 15, 28, 6, SOLE, 1).cut().fr(-1.5, y - 15, 3, 15, GOLD).flat()
	elif i == 6: s.poly([(-10, y - 2), (-6, y - 16), (6, y - 16), (10, y - 2)], GOLD, 2).cut().ball(0, y - 1, 3, 3, WOOD).cut()
	elif i == 7: s.ball(0, y - 6, 9, 8, "8affd8").cut().box(-3, y - 19, 6, 8, "d8f0ff", 1).cut(); [s.ball(x, yy, 2, 2, "d8fff0").cut() for x, yy in ((-3, y - 6), (4, y - 9), (1, y - 22))]
	elif i == 8: pass
	elif i == 9: flame(s, 0, y - 1, .95, True)
	elif i == 10: zap(s, 0, y - 11, 1.0); s.glow(0, y - 11, 16, "ffe23a", .5)
	elif i == 11: s.ball(0, y - 5, 14, 7, "6a7088", 0, .4).cut().ball(0, y - 6, 9, 4, "4a5068", 0, .6).cut().tube([(-9, y - 2), (-10, y + 6)], "8ac84a", 2.4, 1.6).cut()
	elif i == 12: s.box(-8, y - 14, 16, 14, "9ad83a", 3).cut().box(-3, y - 20, 6, 6, GOLD, 1).cut().ball(8, y - 20, 3.4, 3.4, "ff9ad4").cut()
	elif i == 13: drop(s, 0, y - 8, 1.1); s.fr(-1, y - 9, 3, 7, "ffffff").fr(-3, y - 7, 7, 3, "ffffff").flat()
	elif i == 14: num(s, 0, y - 10, 10, "3a9fe8", "9")
	elif i == 15: key(s, 0, y - 12, 1.05)
	else: s.poly([(-3, y + 1), (-5, y - 14), (1, y - 23), (4, y - 14), (3, y + 1)], "e8ecf8", 1).cut().box(-6, y - 3, 12, 4, WOOD, 1).cut()


def dukkan(n):
	kind, lv = divmod(n, 3)
	s = Lab(84, 116)
	wall, roof, sign = SHOPS[kind]
	wide = 58
	top = 24 - lv * 21
	s.box(-wide / 2, 24, wide, 32, wall, 3).dither(.16).cut()
	for f in range(lv):  # üst katlar: her büyümede bir kat
		y = 24 - (f + 1) * 21
		s.box(-wide / 2 + 2, y, wide - 4, 23, mix(wall, "ffffff", .12 * (f + 1)), 2).dither(.16).cut()
		for x in (-21, -4, 13): s.box(x, y + 6, 10, 11, "ffe9a0" if (x + f + kind) % 3 else "8ad0e8", 1).cut().fr(x + 4, y + 6, 1, 11, "5a3420").flat()
		s.box(-wide / 2 - 1, y + 20, wide + 2, 4, mix(roof, "ffffff", .2), 1).cut()
	s.poly([(-37, top + 3), (-24, top - 15), (24, top - 15), (37, top + 3)], roof, 3).dither(.16).cut()
	for j in range(5): s.fl(-22 + j * 11, top - 12, -27 + j * 13, top, mix(roof, INK, .3))
	s.flat()
	s.box(-23, 35, 16, 21, "5a3420", 2).cut().ball(-11, 46, 1.6, 1.6, GOLD).cut()
	s.box(1, 36, 22, 13, "3a3450", 1).cut().box(3, 38, 18, 9, "ffe9a0", 1).cut().fr(11, 38, 2, 9, "5a3420").flat()
	for j in range(6): s.poly([(-30 + j * 10, 27), (-20 + j * 10, 27), (-20 + j * 10, 32), (-25 + j * 10, 35), (-30 + j * 10, 32)], sign if j % 2 else "fff6e8", 1)
	s.cut()
	if lv == 2:  # üç katlı: bayraklar ve altın kenar
		for d in (-1, 1): s.rod(d * 27, top - 12, d * 27, top - 27, STEEL, 1.2).cut().poly([(d * 27, top - 27), (d * 36, top - 23), (d * 27, top - 19)], GOLD, 1).cut()
	symbol(s, kind, top - 14)
	if kind == 8:  # SOL TEK çatıda oturur
		im = Lab(84, 116); sneaker(im, .62, "c84ad0", 2, "7a2a9a"); eye(im, -13, -5, 5, (.7, .1), "e0c020"); im.cut(); eye(im, -4, -4, 4.4, (.8, .2), "e0c020"); im.cut()
		out, shoe = s.finish(), im.finish().transpose(0)
		box = shoe.getbbox(); shoe = shoe.crop(box)
		out.alpha_composite(shoe, ((84 - shoe.width) // 2, max(0, round(58 + top - 12 - shoe.height))))
		return ground(out)
	return ground(s.finish())


# ---------------------------------------------------------------- kahramanların kafası

def kafa(n):
	kind, mood = divmod(n, 5)
	s = Lab(96, 80)
	gap = (0, 0, 7, 3, 12)[mood]
	hide, sole = (("8a5a34", "4a3a30"), ("e02a5a", "2a1420"), ("3ab0d8", "e8c890"), ("28b8a8", "f4f0ff"))[kind]
	def mouth(x0, x1, y):
		if not gap: return
		s.fp([(x0, y - 2), (x1, y - 4), (x1 + 2, y + gap), (x0 + 2, y + 2 + gap)], "5a1230").cut(False, False).ball((x0 + x1) / 2 + 6, y + gap * .75, 13, max(1, gap * .4), "e8506a").cut(False, False)
		for i in range(8): s.fr(x0 + 12 + i * 5, y - 2, 3, min(3.4, gap * .5), "fff8e8")
		s.cut(False, False)
	if kind == 0:  # BOT KEMAL
		mouth(-30, 34, 10)
		s.poly([(-33, -33), (-4, -33), (-3, -14), (16, -11), (33, -6), (39, 4), (38, 10), (-33, 10)], hide, 3).grain("6a4424", .25, 6, 3).dither(.16).cut()
		s.box(-35, -36, 33, 8, "e8d8b8", 3).cut().ball(29, 2, 12, 9, "a8b0c0").cut().poly([(-35, -10), (-26, -10), (-25, 9), (-35, 9)], "5a3a24", 2).cut()
		s.poly([(-37, 8 + gap), (41, 8 + gap), (40, 18 + gap), (-35, 18 + gap)], sole, 2).cut(); [s.box(-34 + i * 11, 15 + gap, 7, 6, sole, 1).cut() for i in range(7)]
		for i in range(4): s.rod(-6 + i * 6, -9 + i * 2, 4 + i * 6, -16 + i * 2.4, "ffe066", 1.6).cut()
	elif kind == 1:  # TOPUKLU NERMİN
		s.poly([(-32, 4), (-24, 6), (-27, 26), (-31, 26)], sole, 1).cut()
		mouth(-20, 34, 12)
		s.poly([(-34, -16), (-24, -20), (-14, -8), (6, -4), (26, 4), (42, 12), (40, 15), (-6, 13), (-20, 7), (-33, 8)], hide, 3).dither(.16).cut()
		s.poly([(-34, 6), (-20, 6), (-6, 13 + gap), (43, 15 + gap), (42, 19 + gap), (-8, 19 + gap), (-22, 12), (-34, 11)], sole, 1).cut()
		s.ball(20, 1, 5, 3.4, "ff8ab0").ball(28, 3, 5, 3.4, "ff8ab0").cut().ball(24, 2, 2.4, 2.4, GOLD).cut()
	elif kind == 2:  # HAMAM TERLİĞİ
		mouth(-32, 36, 11)
		s.poly([(-36, 6), (38, 4), (40, 11), (-34, 12)], "e8a060", 2).cut()
		s.poly([(-30, 7), (-27, -14), (-13, -22), (4, -19), (16, -8), (20, 6)], hide, 4).dither(.16).cut(); [s.fl(-22 + i * 9, -14 + abs(i - 1) * 2, -24 + i * 11, 4, "8fe8ff", 2) for i in range(4)]; s.flat()
		s.poly([(-37, 11 + gap), (40, 10 + gap), (38, 18 + gap), (-34, 19 + gap)], sole, 2).cut(); [s.fl(-30 + i * 12, 13 + gap, -24 + i * 12, 16 + gap, "b8904a") for i in range(6)]; s.flat()
		s.box(-28, 18 + gap, 9, 5, "b8904a", 1).box(20, 18 + gap, 9, 5, "b8904a", 1).cut()
	else:  # PATENCİ CEM
		for i in range(4): s.ball(-26 + i * 18, 21 + gap * .8, 6, 6, ("ff6a3a", "ffd23a")[i % 2]).cut().ball(-26 + i * 18, 21 + gap * .8, 2, 2, "ffffff").cut()
		mouth(-30, 32, 8)
		s.poly([(-33, -33), (-6, -33), (-4, -14), (15, -11), (31, -6), (37, 2), (36, 8), (-33, 8)], hide, 3).dither(.16).cut()
		s.box(-35, -36, 32, 7, "ff6a3a", 2).cut().ball(28, 1, 10, 7, "f4f0ff").cut().poly([(0, -13), (14, -10), (6, 4), (-6, 2)], "ffd23a", 1).cut()
		s.poly([(-35, 6 + gap), (38, 6 + gap), (37, 13 + gap), (-33, 13 + gap)], sole, 2).cut()
		for i in range(3): s.rod(-8 + i * 6, -14 + i * 2, 1 + i * 6, -20 + i * 2.4, "f4f0ff", 1.5).cut()
	x0, x1, y = ((-21, -6, -7), (-22, -8, -5), (-18, -3, -6), (-21, -6, -8))[kind]
	iris = ("3a6ad0", "a83ad0", "d87a2a", "e02a5a")[kind]
	if mood == 1:
		for x in (x0, x1): s.fl(x - 5, y, x + 5, y, INK, 2)
	elif mood == 3:
		for x in (x0, x1): s.fl(x - 4, y - 4, x + 3, y, INK, 2).fl(x + 3, y, x - 4, y + 4, INK, 2)
	else:
		eye(s, x0, y, 7, (.7, .1), iris, (.4, .3, .5, .15)[kind] if mood == 0 else 0, hide); eye(s, x1, y, 6, (.8, .2), iris, (.4, .25, .5, .15)[kind] if mood == 0 else 0, hide)
	s.cut()
	if kind == 1: [s.fl(x + d * 3, y - 6, x + d * 6 - 2, y - 11, INK, 1) for x in (x0, x1) for d in (-1, 0, 1)]; s.flat().ball(-31, 1, 2.4, 2.4, GOLD).cut()  # kirpik, küpe
	if kind == 0: s.ball(-13, 3, 10, 3.4, "3a2418", .08).cut()  # bıyık
	if mood == 4: s.fl(x0 - 8, y - 13, x0 + 5, y - 7, INK, 3).fl(x1 - 5, y - 7, x1 + 6, y - 11, INK, 3).cut(False, False)
	return ground(s.finish())


def mahalle(_i):
	"""Köyün zemini 510x342: çimen, toprak yollar, çit. Arsa ortaları W4Mahalle.lot() ile aynıdır (60x62 adım, 2/3 ölçek)."""
	w, h = 510, 342
	im = Image.new("RGBA", (w, h)); px = im.load()
	for y in range(h):
		for x in range(w):
			edge = min(x, w - 1 - x, y, h - 1 - y)
			if edge < 3 and hashed(x // 4, y // 4, 9) > .5 or min(x, w - 1 - x) + min(y, h - 1 - y) < 10: continue
			n = hashed(x // 3, y // 3, 1)
			c = ("5f9a4e", "68a656", "5a9049")[0 if n < .6 else 1 if n < .86 else 2]
			# sıralar arasında toprak yol, sütunlar arasında patika
			row, col = (y - 96) % 93, (x - 30) % 90
			path = 0 <= row - 1 < 20 and 14 < x < w - 14 and y > 90
			if path or (col < 7 and 24 < x < w - 24 and 20 < y < h - 16):
				k = hashed(x // 2, y // 2, 5); c = ("c8a070", "bc9464", "d4b080")[0 if k < .7 else 1 if k < .88 else 2]
				if path and row in (1, 20): c = "a88458"
			if edge < 8: c = mix(c, "3a5a34", .4)
			px[x, y] = mix(c, "ffffff", 0) + (255,)
	s = Lab(w, h)
	for i in range(64):  # çiçek, taş
		x, y = hashed(i, 3) * (w - 40) - w / 2 + 20, hashed(i, 7) * (h - 40) - h / 2 + 20
		if hashed(i, 5) > .3: s.fr(x, y, 3, 3, ("ff9ad4", "ffe066", "ffffff", "ff7a5a")[i % 4]).fr(x + 1, y + 1, 1, 1, "8a5a10").fr(x + 1, y + 3, 1, 2, "3a6a34")
		else: s.ball(x, y, 4, 3, "a8a8b8")
	s.flat()
	for i in range(18):  # arka çit
		s.box(-w / 2 + 6 + i * 28, -h / 2 + 2, 9, 20, "f0e8d8", 1).cut(); s.poly([(-w / 2 + 6 + i * 28, -h / 2 + 3), (-w / 2 + 15 + i * 28, -h / 2 + 3), (-w / 2 + 10.5 + i * 28, -h / 2 - 3)], "f0e8d8", 1).cut()
	s.box(-w / 2 + 4, -h / 2 + 8, w - 10, 4, "d8ccb8", 1).cut()
	im.alpha_composite(s.finish())
	return im


def hava(i):
	s = Lab(40, 40)
	if i in (0, 2):
		c = "ffd23a" if i == 0 else "ff7a2a"
		[s.poly([(math.cos(a - .2) * 11, math.sin(a - .2) * 11), (math.cos(a) * (18 if i == 0 else 19), math.sin(a) * (18 if i == 0 else 19)), (math.cos(a + .2) * 11, math.sin(a + .2) * 11)], c, 1) for a in [j * math.tau / 10 for j in range(10)]]; s.cut().ball(0, 0, 11, 11, c).cut()
		if i == 0: eye(s, -4, -2, 3.4, (.9, 0), INK, .35, c); eye(s, 4, -2, 3.4, (.9, 0), INK, .35, c); s.cut().fl(-4, 5, 4, 5, INK, 1).flat()
		else: s.fl(-7, -4, -2, -1, INK, 2).fl(7, -4, 2, -1, INK, 2).flat(); cry(s, 0, 4, 4, 3); s.cut(False, False); drop(s, 13, -9, .5, "8ad8ff")
	elif i == 1: cloud(s, 0, -6, 1.1, "8ab0d8"); [s.rod(-10 + j * 6, 6 + (j % 2) * 4, -12 + j * 6, 12 + (j % 2) * 4, "5ab0ff", 1.4).cut() for j in range(4)]
	elif i == 3: cloud(s, 0, -7, 1.1, "5a5a7a"); s.fl(-6, -8, -2, -6, "ffffff", 1).fl(6, -8, 2, -6, "ffffff", 1).flat(); zap(s, 0, 9, .8)
	elif i == 4: [s.tube([(-17 + (j % 2) * 5, -10 + j * 6), (-4, -12 + j * 6), (6, -8 + j * 6), (17 - (j % 2) * 5, -10 + j * 6)], ("c8d0e0", "e8ecf8")[j % 2], 2.4).cut() for j in range(5)]; [s.fr(x, -2, 3, 3, INK) for x in (-5, 4)]; s.flat()
	elif i == 5: [s.tube([(-17, y), (6, y), (13, y - 4), (8, y - 9), (3, y - 5)], "bfeaff", 2, 1.4).cut() for y in (-3, 7)]; s.poly([(-4, 12), (4, 9), (9, 14), (2, 18)], "8ac84a", 1).cut()
	else: s.poly([(-10, -5), (10, -5), (8, 16), (-8, 16)], "7a8a9a", 3).cut(); [s.fr(-6 + j * 5, -2, 2, 15, "5a6a7a") for j in range(3)]; s.flat().box(-13, -11, 26, 6, "9aaaba", 2).cut().ball(-6, -14, 4, 4, "8ac84a").ball(3, -15, 5, 4, "a8783a").cut(); [s.tube([(-13 + j * 26, -10), (-16 + j * 32, -14), (-13 + j * 26, -18)], "c8f07a", 1.2).cut() for j in range(2)]
	return s.finish()


def kabuk(i):
	s = Lab(40, 40)
	if i < 2:
		pts = [(0, -16), (14, -8), (14, 8), (0, 16), (-14, 8), (-14, -8)]
		if i == 0: s.poly(pts, "a87ae0", 4).dither(.2).cut().poly([(0, -9), (8, -4), (8, 4), (0, 9), (-8, 4), (-8, -4)], "d0b0ff", 3).cut()
		else: s.poly(pts, "3a3048", 2).cut().fl(-8, -9, 0, -1, "8a6ab0", 2).fl(0, -1, -4, 9, "8a6ab0", 2).fl(0, -1, 9, 3, "8a6ab0", 2).flat()
	else:
		pts = ([(-15, -10), (4, -16), (17, -4), (10, 13), (-9, 15)], [(-12, -15), (12, -12), (16, 6), (2, 16), (-16, 7)], [(-16, -4), (-4, -16), (14, -10), (13, 9), (-6, 15)])[i - 2]
		s.poly(pts, "8a5ac8", 4).dither(.24).cut()
		s.fl(-8, -4, 3, -8, "c8a8ff", 2).fl(-5, 6, 6, 4, "5a3a8a", 2).flat(); [s.ball(x, y, 1.8, 1.8, "e8d8ff").cut() for x, y in ((-9, 1), (8, -2))]
	return s.finish()


# ---------------------------------------------------------------- yolun öbür ucundaki Boss'lar

def boss2(n):
	kind, f = divmod(n, 4)
	s = Lab(208, 176)
	bob = (0, 5, -4, 2)[f]
	mad = f == 3
	if kind == 0:  # ÇEKECEK: kibar, monokllü, uzun metal
		lean = (0, 14, -20, 4)[f]
		at = lambda x, y: (x + lean * (40 - y) / 110, y + bob)
		for d in (-1, 1): s.rod(d * 13, 58, d * 17, 74, "3a3550", 5).cut().ball(d * 17 - 6, 78, 15, 6, INK).fe(d * 17 - 10, 76, 4, 1.6, "8a84a8").cut()
		s.tube([at(26, 18), (54, 30 + bob), (64, 2 + bob if f != 1 else -30)], "3a3550", 5, 4).cut().ball(64, (0 if f != 1 else -32) + bob, 8, 8, "f4f0ff").cut()
		s.poly([at(-26, 58), at(-36, 14), at(-32, -28), at(-18, -60), at(-6, -78), at(12, -82), at(26, -70), at(32, -34), at(38, 12), at(28, 58), at(0, 68)], STEEL, 8).dither().cut()
		s.poly([at(-19, 48), at(-27, 10), at(-22, -26), at(0, -42), at(22, -28), at(28, 8), at(20, 48), at(0, 56)], "a4aec6", 3).cut(False)
		x, y = at(6, -66); s.fe(x, y, 7, 6, INK).flat(); s.tube([(x, y), (x + 20, y - 12), (x + 30, y + 6)], RED, 3).cut()
		x, y = at(-13, -10); s.ball(x, y, 19, 19, GOLD).cut(); eye(s, x, y, 15, (-.7, .1), "d02a2a" if mad else "3a7ac0", .3 if f == 0 else 0, STEEL); s.cut(); s.tube([(x + 14, y + 12), (x + 22, y + 34), at(26, 44)], GOLD, 1.4).cut()
		x, y = at(17, -13); eye(s, x, y, 12, (-.7, .1), "d02a2a" if mad else "3a7ac0", .5 if f == 0 else 0, STEEL); s.cut()
		x, y = at(-2, 24); maw(s, x, y + 6, 20, 14 if f in (2, 3) else 5, 3, 4, f == 2); s.cut()
		s.ball(x - 11, y - 2, 14, 5, "4a2a1a", .25).ball(x + 11, y - 2, 14, 5, "4a2a1a", -.25).cut()
		x, y = at(0, 50); s.poly([(x, y), (x - 15, y - 8), (x - 15, y + 8)], RED, 2).poly([(x, y), (x + 15, y - 8), (x + 15, y + 8)], RED, 2).ball(x, y, 4, 4, "ff8a7a").cut()
		tip = ((-62, 26), (-36, -46), (-84, 30), (-66, -14))[f]
		s.tube([at(-30, 18), ((-30 + tip[0]) / 2 - 6, 34 + bob), tip], "3a3550", 5, 4).cut().ball(tip[0], tip[1], 8, 8, "f4f0ff").cut()
		s.poly([(tip[0] - 4, tip[1] + 4), (tip[0] - 14, tip[1] - 20), (tip[0] - 8, tip[1] - 36), (tip[0] + 4, tip[1] - 34), (tip[0] + 6, tip[1] - 14), (tip[0] + 4, tip[1] + 4)], "e8f0ff", 4).cut()
		if mad:
			s.fl(*at(-34, -34), *at(-4, -26), INK, 5).fl(*at(8, -26), *at(32, -36), INK, 5).fl(*at(20, 10), *at(8, 22), "5a6280", 2).fl(*at(8, 22), *at(16, 34), "5a6280", 2).cut(False, False)
	elif kind == 1:  # ÇAMAŞIR ANA: ağzı kapak, saçı bigudi
		sway = (0, -4, 6, 3)[f]
		for x in (-46, 46): s.box(x - 9, 62, 18, 18, "5a5570", 3).cut()
		s.tube([(58, 20), (84, 30), (80, 62), (96, 78)], "8a90a8", 6).cut()
		s.box(-62 + sway, -52 + bob, 124, 118, "f0ece4", 7).dither(.12).cut()
		s.box(-62 + sway, -52 + bob, 124, 27, "b8d8ea", 4).cut()
		s.box(30 + sway, -46 + bob, 24, 14, "4a5a7a", 2).cut().text(42 + sway, -43 + bob, "90" if f < 2 else "999", "ff5a4a" if mad else "7aff8a").flat()
		for x, c in ((-36, "f08ab0"), (-14, "8ad0f0"), (9, "f0d060"), (31, "a8e08a")): s.box(x - 10 + sway, -72 + bob - abs(x) * -.12, 20, 13, c, 5).cut().fl(x - 6 + sway, -66 + bob - abs(x) * -.12, x + 6 + sway, -66 + bob - abs(x) * -.12, INK, 1).flat()
		s.poly([(-66 + sway, -46 + bob), (-58 + sway, -62 + bob), (0 + sway, -58 + bob), (58 + sway, -62 + bob), (66 + sway, -46 + bob), (0 + sway, -50 + bob)], RED, 3).cut(); [s.fe(j * 17 - 51 + sway, -54 + bob, 2.6, 2.6, "ffffff") for j in range(7)]; s.flat()
		eye(s, -34 + sway, -30 + bob, 14, (-.7, .2), "d02a2a" if mad else "3a9a9a", .4 if f == 0 else 0, "f0ece4"); s.cut(); eye(s, 2 + sway, -32 + bob, 14, (-.7, .2), "d02a2a" if mad else "3a9a9a", .4 if f == 0 else 0, "f0ece4"); s.cut()
		if f: s.fl(-50 + sway, -46 + bob, -22 + sway, -37 + bob, INK, 5).fl(-10 + sway, -38 + bob, 17 + sway, -48 + bob, INK, 5).cut(False, False)
		cy = 22 + bob
		s.ball(-4 + sway, cy, 41, 39, STEEL).cut().fe(-4 + sway, cy, 33, 31, INK).flat()
		s.poly([(-36 + sway, cy + 2), (-20 + sway, cy - 4), (-4 + sway, cy + 3), (12 + sway, cy - 4), (28 + sway, cy + 2), (22 + sway, cy + 20), (-4 + sway, cy + 30), (-30 + sway, cy + 20)], "4a9ae0", 3).cut(False, False)
		for j in range(4):
			a = j * 1.6 + f * .9
			s.tube([(-4 + sway + math.cos(a) * 20, cy + 4 + math.sin(a) * 15), (-4 + sway + math.cos(a + .5) * 23, cy + 5 + math.sin(a + .5) * 17), (-4 + sway + math.cos(a + .9) * 17, cy + 5 + math.sin(a + .9) * 13)], ("f4f0ff", "f08ab0", "f0d060", "8ad06a")[j], 5).cut()
		for j in range(9):
			a = math.pi + j * math.pi / 8
			x, y = -4 + sway + math.cos(a) * 33, cy + math.sin(a) * 31
			s.poly([(x - 5, y - 2), (x + 5, y - 2), (x + (-4 + sway - x) * .3, y + (cy - y) * .32)], "ffffff", 1)
		s.cut()
		if f in (1, 3):
			for x, y, r in ((-52, 58, 13), (-34, 66, 11), (-66, 70, 10), (18, 64, 12), (36, 70, 9), (-14, 72, 9)): s.ball(x + sway, y, r, r * .9, "f4faff").fe(x - r * .3 + sway, y - r * .3, r * .3, r * .25, "ffffff")
			s.cut()
		if f == 2: s.ball(-70, 2, 11, 11, "f4faff").ball(-84, 14, 8, 8, "f4faff").ball(-78, -14, 7, 7, "f4faff").cut()
		s.tube([(-60 + sway, 2 + bob), (-76, 16 + bob), ((-80, 34), (-84, -34), (-91, 6), (-86, -10))[f]], "8a90a8", 6).cut(); x, y = ((-80, 34), (-84, -34), (-91, 6), (-86, -10))[f]; s.ball(x, y, 9, 9, "ffd0b0").cut()
	else:  # SÜPÜRGE: hortum boynu, torba göbeği
		tip = ((-72, 34), (-56, -56), (-72, 58), (-72, 4))[f]
		for x in (6, 62): s.ball(x, 68, 15, 15, "3a3550").cut().fe(x, 68, 6, 6, "c8d0e0").flat()
		s.tube([(78, 44), (92, 30), (86, 6), (93, -12)], INK, 3.4).cut().box(87, -26, 13, 13, "f4f0ff", 2).cut().fr(90, -32, 2, 6, "c8d0e0").fr(95, -32, 2, 6, "c8d0e0").flat()
		big = (0, 4, -3, 9)[f]
		s.ball(42, -22 + bob, 34 + big, 44 + big * .7, "7a6aa8").dither().cut()
		s.box(46, -44 + bob, 20, 18, "d8a04a", 2).cut(); [s.fl(46 + j * 5, -46 + bob, 46 + j * 5, -41 + bob, "f4f0ff", 1) for j in range(5)]; s.flat()
		s.fl(20, -44 + bob, 14, -4 + bob, "e8d090", 2).flat(); [s.fl(15 + j * .8, -38 + bob + j * 9, 23 - j * .8, -37 + bob + j * 9, "e8d090", 2) for j in range(4)]; s.flat()
		if mad: s.fl(56, -4 + bob, 66, 8 + bob, INK, 3).fl(66, -2 + bob, 56, 10 + bob, INK, 3).cut(False, False)
		s.ball(30, 40 + bob * .4, 54, 34, "c83a4a").cut().box(-16, 48 + bob * .4, 96, 10, "8a2434", 3).cut()
		eye(s, -4, 28 + bob * .4, 16, (-.7, .1), "ffd23a" if mad else "3ac06a", .35 if f == 0 else 0, "c83a4a"); s.cut(); eye(s, 30, 24 + bob * .4, 14, (-.7, .1), "ffd23a" if mad else "3ac06a", .35 if f == 0 else 0, "c83a4a"); s.cut()
		if f: s.fl(-20, 10 + bob * .4, 8, 19 + bob * .4, INK, 5).fl(18, 16 + bob * .4, 44, 6 + bob * .4, INK, 5).cut(False, False)
		s.box(48, 30, 12, 10, "ffd23a", 2).cut().text(54, 32, "I", INK).flat()
		neck = [(14, 14), (0, -30 + bob), (-26, -62 + bob), (-52, -54 + bob), ((tip[0] - 40) / 2, (tip[1] - 40) / 2), tip]
		s.tube(neck, "8a90a8", 10, 8).cut()
		for j in range(1, 5): s.fl(neck[j][0] - 7, neck[j][1] + 5, neck[j][0] + 7, neck[j][1] - 5, "5a6078", 2)
		s.flat()
		x, y = tip
		s.poly([(x + 8, y - 16), (x + 26, y + 6), (x + 28, y + 18), (x - 26, y + 18), (x - 24, y + 6), (x - 6, y - 16)], "3a3550", 4).cut()
		maw(s, x + 1, y + 14, 23, 13 if f in (1, 3) else 7, -2, 5, f == 1); s.cut()
		if f in (1, 3):
			for j in range(6): s.ball(x - 26 + j * 8, y + 32 + (j % 2) * 6, 4, 3.4, "b8b0a8")
			s.cut()
	return ground(s.finish())


SHEETS = {"hami": (hami, 8), "huy": (huy, 8), "hediye": (hediye, 50), "dukkan": (dukkan, 51), "kafa": (kafa, 20), "hava": (hava, 7), "kabuk": (kabuk, 5), "mahalle": (mahalle, 1), "boss2": (boss2, 12)}


def make(name):
	draw, n = SHEETS[name]
	strip([draw(i) for i in range(n)]).save(f"{ART}/w4_{name}.png")
	return name


if __name__ == "__main__":
	with ProcessPoolExecutor(7) as pool:
		print(" ".join(pool.map(make, sys.argv[1:] or list(SHEETS))))
