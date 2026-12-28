"""World 5 ZEMİN KAT resimleri • python -X utf8 tools/build_w5.py [disket|dusman|boss|kare|sey|yama ...]

w5_disket: 4 disk x (duran, kırpan, vuran, canı yanan) 48x52, sağa bakar.   w5_dusman: 7 tür x (iki salınım, kurulmuş, düşen) 48x48, sola bakar.
w5_boss: BİRLEŞTİRİCİ 2 hâl, FORMAT 3 hâl x (iki salınım, kurulmuş, düşen) 96x92, sola bakar.   w5_kare: 6 özel karenin üst resmi 40x40.
w5_sey: Veri Küpü, sunak 40x48.   w5_yama: 12 yama, 8 kaynaşma, 3 son kaynaşma, 3 kumanya 44x44.
Sıralar scripts/w5/w5_oda.gd'deki DISK_ORDER, FOES, FORMS, TILES, PATCHES, FUSED, FINALS ve SUPPLIES ile aynıdır.
"""
import math
import sys
from concurrent.futures import ProcessPoolExecutor

from build_w4 import ART, ground
from pixel_lab import INK, Lab, cry, dead, eye, maw, spiral, strip

STEEL, PAPER = "b8c0d4", "f4ecd8"


def disket(n):
	kind, f = divmod(n, 4)
	s = Lab(48, 52)
	c = ("3a6ae0", "28b89a", "e08a2a", "d84a9a")[kind]
	up = (0, 1, -2, 1)[f]
	for x, dx in ((-8, 0), (8, 0)):
		s.rod(x, 14, x + (3 if f == 2 and x > 0 else 0), 21, INK, 2).cut().ball(x + 2 + (4 if f == 2 and x > 0 else 0), 22, 5, 3, PAPER).cut()
	arm = -7 if f == 2 else 6
	s.rod(15, 2 + up, 22, arm + up, c, 2.6).cut().ball(22, arm + up, 3.6, 3.6, PAPER).cut()
	if kind == 1:  # bozuk sektör: kenarı kırık
		s.poly([(-18, -18 + up), (9, -18 + up), (13, -13 + up), (18, -12 + up), (18, 5 + up), (13, 9 + up), (17, 17 + up), (-14, 17 + up), (-18, 12 + up)], c, 2)
	else:
		w = 20 if kind == 3 else 18
		s.poly([(-w, -18 + up), (w - 6, -18 + up), (w, -12 + up), (w, 17 + up), (-w, 17 + up)], c, 2)
	s.dither(.2).cut()
	s.box(-9, -18 + up, 19, 9, STEEL, 1).cut().box(2, -17 + up, 5, 7, "4a5068", 1).flat()
	if kind == 2:  # çift taraflı: arkasında ikinci sürgü
		s.box(-22, -10 + up, 5, 22, STEEL, 1).cut()
	s.box(-13, -6 + up, 27, 21, PAPER, 1).cut()
	if kind == 3: s.fr(-11, 10 + up, 23, 2, "d84a9a").fr(-11, 13 + up, 15, 1, "d84a9a").flat()
	if f == 3: dead(s, -4, 1 + up, 3); dead(s, 7, 1 + up, 3); s.cut(False, False); cry(s, 2, 9 + up, 5, 3); s.cut(False, False)
	else:
		lid = 1 if f == 1 else 0
		eye(s, -3, 1 + up, 5, (.8, .1), "3a6ae0", lid, PAPER); s.cut(); eye(s, 8, 1 + up, 5, (.8, .1), "3a6ae0", lid, PAPER); s.cut()
		if f == 2: maw(s, 3, 10 + up, 6, 3)
		else: s.fl(-1, 10 + up, 6, 9 + up, INK, 2)
		s.cut(False, False)
	return ground(s.finish())


def dusman(n):
	kind, f = divmod(n, 4)
	s = Lab(48, 48)
	hot, off = f == 2, f == 3
	b = (0, 2, -1, 0)[f]
	red = "ff4a3a"
	def eyes(x, y, r, gap, c="c03030"):
		for i in (0, 1):
			if off: s.fe(x + i * gap, y, r, r, "ffffff"); dead(s, x + i * gap, y, r - 1)
			else: eye(s, x + i * gap, y, r, (-.8, .3 if hot else 0), red if hot else c)
			s.cut()
	if kind == 0:  # TIKLAYICI: dişli imleç
		s.poly([(-14, -18 + b), (-14, 14 + b), (-6, 8 + b), (0, 19 + b), (7, 16 + b), (2, 5 + b), (13, 4 + b)], "f4f0ff", 3).dither().cut()
		eyes(-8, -3 + b, 4, 9)
		maw(s, -5, 6 + b, 6, 4 if hot else 2); s.cut()
	elif kind == 1:  # REKLAMCI: hoparlörlü afiş
		s.rod(4, 8, 4, 21, "6a4a2a", 2.4).cut().box(-3, 19, 15, 4, "6a4a2a", 1).cut()
		s.box(-7, -18 + b, 26, 28, "ffd23a", 2).cut().box(-4, -15 + b, 20, 22, "e8407a", 1).cut()
		s.poly([(-8, -5 + b), (-20, -12 + b), (-20, 11 + b), (-8, 4 + b)], "e0e4f0", 2).cut().ball(-20, 0 + b, 3, 11, "4a4460" if not hot else "ffe23a").cut()
		eyes(1, -8 + b, 4, 9)
		s.text(6, 0 + b, "%", "ffffff").flat()
	elif kind == 2:  # ŞİŞKİN DOSYA
		for x in (-9, 9): s.ball(x, 20, 6, 3, "a8742a").cut()
		fat = 3 if hot else 0
		s.box(-12, -21 + b, 15, 8, "e0a83a", 2).cut().ball(0, 2 + b * .5, 20 + fat, 17, "ffc84a").dither().cut()
		s.box(-15, -7 + b, 6, 3, PAPER).box(-11, -10 + b, 5, 3, PAPER).flat()
		eyes(-8, 0 + b, 4, 10); maw(s, -3, 9 + b, 10, 5 if hot else 3); s.cut()
	elif kind == 3:  # SOLUCAN
		s.tube([(18, 18), (10, 12 + b * 2), (3, 18), (-5, 13 - b), (-9, 2)], "5ac05a", 6, 8).cut()
		for x, y in ((11, 13), (2, 17)): s.box(x, y - 5, 3, 9, "d8f07a", 1).flat()
		eyes(-14, -2, 4, 8); maw(s, -11, 6, 6, 4 if hot else 2.4); s.cut()
	elif kind == 4:  # ZIPZIP: yay üstünde kutu
		h = 8 if hot else 0
		for j in range(4): s.tube([(-8, 20 - j * (4 - h * .2)), (8, 18 - j * (4 - h * .2))], STEEL, 1.6).cut()
		s.box(-14, -17 + b + h, 28, 23, "38c0e0", 3).cut().poly([(-14, -17 + b + h), (0, -23 + b + h), (14, -17 + b + h)], "2a90c0", 1).cut()
		eyes(-7, -8 + b + h, 5, 11); s.fl(-5, 1 + b + h, 5, 1 + b + h, INK, 2).flat()
	elif kind == 5:  # PİSTON
		s.box(-1, -16 + b, 20, 34, "7a80a0", 3).cut().box(2, -20 + b, 14, 6, "4a5068", 1).cut()
		reach = -9 if hot else -4
		s.rod(-1, 5 + b, reach - 4, 5 + b, STEEL, 3.4).cut().box(reach - 11, -7 + b, 8, 24, "e85a2a", 2).cut()
		eyes(4, -7 + b, 4, 9); s.fl(4, 3 + b, 13, 3 + b, INK, 2).flat(); s.box(2, 17, 7, 5, "3a3450", 1).box(11, 17, 7, 5, "3a3450", 1).cut()
	else:  # MIKNATIS: nal, uçları sola
		s.tube([(-8, -13 + b), (5, -13 + b), (13, -6 + b), (13, 4 + b), (5, 11 + b), (-8, 11 + b)], "e0304a", 6.4).cut()
		for y in (-19, 5): s.box(-19, y + b, 9, 13, "eef0ff", 2).cut()
		eyes(4, -12 + b, 3.4, 8)
		s.rod(8, 16 + b, 8, 21, INK, 1.6).cut().ball(6, 22, 5, 2.4, "8a2038").cut()
		if hot: s.tube([(-18, -4 + b), (-13, 0 + b), (-17, 3 + b)], "ffe23a", 1.6).cut()
	return ground(s.finish())


def boss(n):
	kind, f = divmod(n, 4)
	s = Lab(96, 92)
	hot, off = f == 2, f == 3
	b = (0, 2, -2, 0)[f]
	if kind < 2:  # BİRLEŞTİRİCİ: renkli bloklardan pres
		cols = ("4a8ae0", "e85a4a", "f0c83a", "5ac06a")
		shake = 4 if kind else 0
		for x in (-24, 24): s.rod(x, 24, x * 1.15, 40, "3a3450", 5).cut().box(x * 1.15 - 9, 37, 18, 7, "5a5478", 2).cut()
		for r in range(4):
			for c in range(5):
				dx = shake * math.sin(r * 2 + f * 1.7)
				s.box(-37 + c * 15 + dx, -28 + r * 14 + b, 14, 13, cols[(r * 3 + c * (2 if kind else 1)) % 4], 2).cut()
		s.box(-42, -40 + b, 84, 13, "7a80a0", 3).cut()
		for i in range(7): s.poly([(-39 + i * 12, -27 + b), (-29 + i * 12, -27 + b), (-34 + i * 12, -19 + b + (4 if hot else 0))], "eef0ff", 1).cut()
		for x, r in ((-17, 10), (10, 9 if not kind else 12)):
			if off: s.fe(x, -6 + b, r, r, "ffffff"); dead(s, x, -6 + b, r - 3)
			elif kind and hot: spiral(s, x, -6 + b, r)
			else: eye(s, x, -6 + b, r, (-.7, .2), "ff4a3a" if kind else "2a6ad0", 0 if kind else .3, "7a80a0")
			s.cut()
		maw(s, -4, 16 + b, 24, 8 if hot or kind else 5); s.cut()
	else:  # FORMAT: beyaz silindir çizen büyük sürücü, sonunda çatlak bir hiçlik
		form = kind - 2
		body = ("e4e8f4", "f0a83a", "2a1638")[form]
		if form == 2:
			for i in range(14):
				a = i / 14 * math.tau + f * .22
				s.rod(0, 0 + b, math.cos(a) * 44, math.sin(a) * 40 + b, "c8204a", 6, 1)
			s.cut().ball(0, b, 33, 32, body).cut().ball(0, b, 26, 25, "e02a5a", 0, .7).cut()
		else:
			for x in (-22, 22): s.box(x - 9, 32, 18, 11, "4a4460", 2).cut()
			s.box(-38, -34 + b, 76, 68, body, 4).dither().cut().ball(0, -2 + b, 31, 29, "8a90a8" if form == 0 else "7a3a1a", 0, .8).cut()
			for x, y in ((-33, -29), (32, -29), (-33, 28), (32, 28)): s.ball(x, y + b, 3, 3, STEEL).cut()
		if off: s.fe(0, -4 + b, 17, 17, "ffffff"); dead(s, 0, -4 + b, 11)
		elif form == 2: spiral(s, 0, -5 + b, 18)
		else: eye(s, 0, -5 + b, 17, (-.6, .2), "ff3a3a" if hot else ("3a8ad0", "e05a1a")[form], (.3, .12)[form], "8a90a8" if form == 0 else "7a3a1a")
		s.cut()
		if form == 1:  # öfke kaşı
			s.poly([(-24, -30 + b), (2, -21 + b), (2, -16 + b), (-24, -23 + b)], INK, 1).poly([(24, -30 + b), (-2, -21 + b), (-2, -16 + b), (24, -23 + b)], INK, 1).cut()
		maw(s, 0, 20 + b, 18 + form * 2, 7 if hot or form == 2 else 4); s.cut()
		if form < 2:  # okuma kolu
			s.rod(34, -26 + b, 14 if not hot else 4, -8 + b, "eef0ff", 3, 1.6).cut().ball(34, -26 + b, 6, 6, "4a4460").cut()
	return ground(s.finish())


def kare(i):
	"""Karenin üstüne konan resim; zemin rengi altta kalır."""
	s = Lab(40, 40)
	if i == 0:
		s.box(-13, 8, 26, 5, "38c070", 1).cut(); [s.tube([(-9, 7 - j * 6), (9, 4 - j * 6)], "eef0ff", 1.8).cut() for j in range(3)]; s.box(-13, -14, 26, 6, "38c070", 1).cut()
	elif i == 1:
		s.box(-6, -14, 12, 4, STEEL, 1).cut().box(-9, -11, 18, 25, "ffb820", 2).cut(); s.poly([(2, -8), (-6, 3), (-1, 3), (-3, 11), (6, -1), (1, -1)], "fff8e0", 0).cut()
	elif i == 2:
		s.rod(0, 14, 0, 0, "3a8a4a", 2).cut().ball(-7, -3, 8, 5, "6ad05a", .6).cut().ball(7, -7, 8, 5, "8ae06a", -.6).cut()
	elif i == 3:
		s.poly([(-16, -16), (16, -16), (16, 16), (-16, 16)], "a8ecff", 2).flat(); s.fl(-11, 2, 2, -11, "ffffff", 3).fl(-3, 9, 9, -3, "ffffff", 2).flat()
	elif i == 4:
		for a in ([(-16, -9), (-6, -4), (-2, 4), (7, 6), (16, 14)], [(-6, -4), (0, -16)], [(-2, 4), (-9, 16)], [(7, 6), (12, -4), (16, -6)]):
			for p, q in zip(a, a[1:]): s.fl(*p, *q, INK, 2)
		s.flat()
	else:
		for x, y in ((-10, -10), (10, -10), (-10, 10), (10, 10)): s.ball(x, y, 5, 4.4, STEEL).cut().poly([(x - 3, y), (x + 3, y), (x, y - 9)], "eef0ff", 1).cut()
	return s.finish(border=i != 4 and i != 3)


def sey(i):
	s = Lab(40, 48)
	if i == 0:
		s.poly([(0, -20), (15, -12), (0, -4), (-15, -12)], "a8fff0", 1).cut().poly([(-15, -12), (0, -4), (0, 13), (-15, 5)], "38c8b8", 1).cut().poly([(15, -12), (0, -4), (0, 13), (15, 5)], "2090a0", 1).cut()
		eye(s, -7, 0, 4, (.3, 0), "202020"); eye(s, 7, 0, 4, (-.3, 0), "202020"); s.cut().glow(0, -4, 19, "5affe8", .5)
	else:
		s.box(-15, 14, 30, 7, "4a3a6a", 2).cut().box(-10, 2, 20, 13, "6a5490", 2).cut().box(-16, -5, 32, 8, "4a3a6a", 2).cut()
		s.ball(0, -9, 13, 5, "120a20").cut(); maw(s, 0, -9, 11, 3); s.cut(); s.glow(0, -12, 18, "b06aff", .55)
		for x in (-13, 13): s.box(x - 2, -13, 4, 9, PAPER, 1).cut().ball(x, -16, 2.4, 3.6, "ffb83a").cut()
	return ground(s.finish())


def tile(s, x, y, w=12, c="8a78d0"):
	s.poly([(x - w, y), (x, y - w * .55), (x + w, y), (x, y + w * .55)], c, 1).cut()
	return s


def yama(i):
	s = Lab(44, 44)
	GLOVE, BLUE = "ff8a3a", "3a6ae0"
	def foe(x, y, r=6, c="e8407a"): s.ball(x, y, r, r, c).cut(); eye(s, x - 1, y - 1, r * .5, (-.6, 0), "202020"); s.cut()
	def hole(x, y, r=9): s.ball(x, y, r, r * .55, "0c0616").cut()
	if i == 0: [s.tube([(-14 + j * 5, 6), (-11 + j * 5, -6)], STEEL, 1.6).cut() for j in range(4)]; s.ball(10, 0, 9, 9, GLOVE).cut().ball(6, -7, 4, 3, GLOVE).cut()
	elif i == 1:
		for j in range(3):
			a = j / 3 * math.tau - 1.57
			s.tube([(math.cos(a + t * .5) * 13, math.sin(a + t * .5) * 13) for t in range(4)], "4ac05a", 3).cut().ball(math.cos(a + 1.7) * 13, math.sin(a + 1.7) * 13, 5, 5, "8ae06a").cut()
	elif i == 2: s.poly([(-18, 18), (-18, -2), (2, -2), (2, 18)], "8a78d0", 2).cut(); s.box(-7, -16, 13, 13, BLUE, 1).cut(); eye(s, 1, -10, 3, (.8, .4), "202020"); s.cut(); s.tube([(9, 2), (12, 10), (9, 17)], "ffe066", 1.4).cut()
	elif i == 3: s.rod(-15, 15, 4, -4, STEEL, 3).cut().poly([(0, -16), (17, -16), (17, 1), (11, -5), (4, 2), (-1, -3), (6, -10)], "f4f0ff", 2).cut()
	elif i == 4: s.poly([(-18, 6), (6, -14), (18, -4), (-6, 16)], "f088b0", 3).cut().poly([(-18, 6), (-9, -1), (3, 9), (-6, 16)], "f4ecd8", 2).cut()
	elif i == 5: tile(s, -12, 12, 9); tile(s, 12, 12, 9); hole(0, 13, 4); s.tube([(-12, 4), (-6, -10), (5, -11), (12, 1)], "ffe066", 2).cut().poly([(8, -3), (17, -2), (12, 7)], "ffe066", 1).cut()
	elif i == 6: s.ball(0, 0, 16, 16, "c89a5a").cut().ball(0, 0, 8, 8, "3a2a1a").cut().box(8, 10, 12, 7, "e0b87a", 1).cut()
	elif i == 7: [s.ball(-11 + j * 11, 6 - j * 6, 5 + j * 2, 5 + j * 2, ("e8c08a", "f0a04a", "ff5a2a")[j]).cut() for j in range(3)]
	elif i == 8: s.box(-15, -9, 27, 20, "3a3450", 2).cut().box(12, -4, 5, 9, STEEL, 1).cut(); [s.box(-12 + j * 8, -6, 6, 14, "f088b0", 1).cut() for j in range(3)]
	elif i == 9: [s.poly([(-14 + j * 10, 14), (-20 + j * 13, -10 + j * 3), (-13 + j * 13, -13 + j * 3), (-7 + j * 10, 12)], "f4ecd8", 1).cut().fr(-14 + j * 11, 2, 2, 2, INK).flat() for j in range(3)]
	elif i == 10: s.box(-4, -14, 20, 24, "5a5478", 2).cut().box(-16, -8, 20, 24, BLUE, 2).cut().box(-12, 0, 12, 12, PAPER, 1).cut(); eye(s, -6, 5, 3, (.6, 0), "202020"); s.cut()
	elif i == 11: s.box(-11, -2, 22, 17, "9a92a8", 2).cut().ball(0, -3, 14, 5, "e4dcf0").cut().rod(3, -4, 14, -18, "c08040", 2).cut()
	elif i == 12: s.ball(-9, 5, 9, 9, "f4f0ff").cut().text(-8, 2, "8", INK).flat(); s.ball(11, -6, 7, 7, "e8407a").cut(); s.tube([(-18, -14), (-5, -12), (3, -8)], "ffe066", 1.6).cut()
	elif i == 13: s.poly([(-19, -10), (-3, -10), (-7, 0), (-2, 9), (-19, 9)], "8a78d0", 2).cut().poly([(19, -8), (3, -8), (1, 1), (5, 12), (19, 12)], "8a78d0", 2).cut(); s.tube([(1, -18), (-2, -8), (-2, 1), (2, 10), (0, 18)], "ff5a2a", 1.6).cut()
	elif i == 14:
		for a in (0, math.pi): s.tube([(math.cos(a + t * .6) * 13, math.sin(a + t * .6) * 13) for t in range(5)], "f088b0", 3).cut()
		foe(0, 0, 6)
	elif i == 15: s.box(-9, -16, 14, 14, BLUE, 1).cut(); eye(s, 0, -10, 3, (.8, 0), "202020"); s.cut(); s.tube([(-18, 3), (-6, 6), (7, 3), (18, 8)], "ffe066", 2).cut(); hole(0, 15, 14)
	elif i == 16: s.ball(0, 0, 17, 17, "3a8ad0").cut().ball(-6, -4, 7, 5, "5ac06a").ball(6, 6, 6, 5, "5ac06a").flat(); s.box(-18, -3, 36, 6, "e0b87a", 1).cut()
	elif i == 17: hole(0, 5, 17); [s.poly([(x, y), (x * .45, y * .45 + 3), (x * .7 + y * .18, y * .7 - x * .18)], "8ae8ff", 1).cut() for x, y in ((-18, -10), (18, -8), (0, -19))]
	elif i == 18: s.ball(0, -4, 11, 10, GLOVE).cut(); [s.tube([(-18 + j * 3, 9 + j * 5), (0, 13 + j * 5), (18 - j * 3, 9 + j * 5)], "ffe066", 1.4).cut() for j in range(2)]
	elif i == 19: tile(s, 0, 9, 18, "e8e4f0"); tile(s, 0, 0, 18, "e8e4f0"); [s.fl(a, b, c, d, INK, 1) for a, b, c, d in ((-6, 0, 1, 3), (1, 3, 4, -3), (1, 3, 8, 6))]; s.flat()
	elif i == 20: s.poly([(-19, 4), (-10, -11), (3, -14), (17, -5), (14, 5), (-3, 8)], "5ac06a", 3).cut().poly([(-13, 8), (13, 6), (2, 19)], "8a5a3a", 2).cut(); s.tube([(19, 14), (19, 2), (14, -14)], "ffe066", 1.4).cut()
	elif i == 21: s.ball(0, 0, 19, 9, "ff8a3a", -.4).cut().ball(0, 0, 10, 10, "08040e").cut().glow(0, 0, 21, "b06aff", .6)
	elif i == 22: tile(s, 0, 10, 19, "e0304a"); [s.rod(x, 12 + abs(x) * -.3, x * 1.1, 18 + abs(x) * -.3, "ffd23a", 1).cut() for x in (-14, -6, 6, 14)]; s.box(-7, -14, 14, 15, BLUE, 1).cut(); eye(s, 2, -7, 3, (.8, 0), "202020"); s.cut()
	elif i == 23: [tile(s, x, y, 9) for x, y in ((0, -8), (-10, 0), (10, 0), (0, 8))]
	elif i == 24: [s.poly([(-15 + j * 12, 7), (-7 + j * 12, -11 + j * 3), (3 + j * 12, -5 + j * 3), (-5 + j * 12, 13)], "f088b0", 2).cut() for j in range(2)]
	else: s.box(-10, -4, 20, 19, "38c8b8", 2).cut().box(-5, -14, 10, 10, STEEL, 1).cut(); [s.poly([(x, y - 5), (x + 2, y), (x, y + 5), (x - 2, y)], "ffffff", 0).flat() for x, y in ((14, -13), (-15, -8), (0, 5))]
	return s.finish()


SHEETS = {"disket": (disket, 16), "dusman": (dusman, 28), "boss": (boss, 20), "kare": (kare, 6), "sey": (sey, 2), "yama": (yama, 26)}


def make(name):
	draw, n = SHEETS[name]
	strip([draw(i) for i in range(n)]).save(f"{ART}/w5_{name}.png")
	return name


if __name__ == "__main__":
	with ProcessPoolExecutor(6) as pool:
		for name in pool.map(make, sys.argv[1:] or list(SHEETS)): print(name)
