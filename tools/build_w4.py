"""World 4 YÜRÜ BAKALIM: zemin, düşman, Boss, ev resimleri (beden ve organlar build_w4_ucube.py'de) • python -X utf8 tools/build_w4.py [tek|sok|bacak|ayakkabi|taban|dusman|boss|ev|yolcu|sey|gok0|gok1|gok2 ...]

w4_tek: SAĞ TEK'in kafası 96x80: sakin, kırpan, konuşan, canı yanan, bağıran.   w4_sok: çorap gövde 40x44: çizgi, çizgi, kuyruk.
w4_bacak: 28x44: basan, kalkan.   w4_ayakkabi: 8 ayakkabı, 8 evrim, 6 kaynaşma, çıplak ayak: 23 kare 44x40, tabanı alt kenarda.
w4_taban: 4 tabanlık 28x28.   w4_dusman: 13 tür x (3 yürüyüş, vuruş) 56x56, sola bakar.   w4_boss: 3 Boss x 4 kare 208x176, sola bakar.
w4_ev: 9 dükkân x (arsa, kurulu) 112x156.   w4_yolcu: 4 yol insanı 88x96.   w4_sey: 12 parça 48x48.   w4_hatira: 6 Boss hatırası 48x48.
w4_gok/uzak/yakin/yer: 3 yer; uzak, yakın ve yer yana kesintisiz döner (960 geniş).
Sıralar scripts/w4/w4_yol.gd ve w4_game.gd ile aynıdır.
"""
import math
import os
import sys
from concurrent.futures import ProcessPoolExecutor

from PIL import Image

from pixel_lab import INK, Lab, bolt, cry, eye, hashed, maw, mix, strip
from pixel_scene import Scene

ART = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "sprites", "w3")
HIDE, SOLE, LACE = "f0a030", "f4ecd8", "fff6e0"
SKIN = "e8a87c"


def ground(im):
	"""Resmi alt kenara oturtur."""
	box = im.getbbox()
	out = Image.new("RGBA", im.size)
	part = im.crop((0, box[1], im.width, box[3]))
	out.paste(part, (0, im.height - part.height))
	return out


# ---------------------------------------------------------------- kahraman

def sneaker(s, k, hide, mood=0, dirt=None):
	"""Sağa bakan bez ayakkabı; ağzı taban ile saya arasındadır. k: büyüklük."""
	q = lambda pts: [(x * k, y * k) for x, y in pts]
	gap = (0, 0, 7, 3, 12)[mood]
	# dil ve bilek
	s.poly(q([(-20, -30), (-3, -31), (2, -14), (-16, -10)]), mix(hide, "ffffff", .35), 2 * k).cut()
	if gap:
		s.fp(q([(-30, 8), (36, 6), (38, 10 + gap), (-28, 12 + gap)]), "5a1230").cut(False, False)
		s.ball(8 * k, (10 + gap * .75) * k, 14 * k, max(1, gap * .4) * k, "e8506a").cut(False, False)
		for i in range(9): s.fr((-4 + i * 4.4) * k, 8 * k, 3 * k, min(3.4, gap * .5) * k, "fff8e8")
		s.cut(False, False)
	s.poly(q([(-32, -26), (-12, -27), (-4, -13), (14, -9), (31, -5), (38, 4), (37, 10), (-32, 10)]), hide, 3 * k)
	if dirt: s.grain(dirt, .3, 5 * k, 4)
	s.dither(.18).cut()
	s.ball(29 * k, 3 * k, 11 * k, 8 * k, SOLE).cut()                          # burun lastiği
	s.poly(q([(-33, -14), (-25, -14), (-24, 9), (-33, 9)]), mix(hide, INK, .35), 2 * k).cut()  # ökçe
	s.poly(q([(-34, 8 + gap), (39, 8 + gap), (38, 17 + gap), (-32, 17 + gap)]), SOLE, 2 * k).cut()
	for i in range(9): s.fr((-30 + i * 7.6) * k, (15 + gap) * k, 4 * k, 2 * k, mix(SOLE, INK, .45))
	s.fr(-32 * k, (11 + gap) * k, 69 * k, max(1, 1.6 * k), "d8483c").flat()
	for i in range(4):  # bağcık
		x, y = -5 + i * 6, -14 + i * 2.6
		s.rod((x - 4) * k, (y + 5) * k, (x + 5) * k, (y - 2) * k, LACE, 1.5 * k).cut()
	s.tube(q([(-6, -16), (-12, -24), (-3, -29), (-4, -18)]), LACE, 1.3 * k).cut()
	s.tube(q([(-5, -16), (5, -26), (10, -20), (-2, -15)]), LACE, 1.3 * k).cut()


def tek(m):
	s = Lab(96, 80)
	sneaker(s, 1, HIDE, m)
	if m == 1:
		for x in (-20, -7): s.fl(x - 5, -7, x + 5, -7, INK, 2)
	elif m == 3:
		for x in (-20, -7): s.fl(x - 4, -11, x + 3, -7, INK, 2).fl(x + 3, -7, x - 4, -3, INK, 2)
	else:
		eye(s, -21, -7, 7, (.7, .1), "3a8f5a", .28 if m == 0 else 0, HIDE); eye(s, -6, -6, 6, (.8, .2), "3a8f5a", .2 if m == 0 else 0, HIDE)
	s.cut()
	if m == 4: s.fl(-29, -20, -16, -14, INK, 3).fl(-11, -14, 0, -18, INK, 3).cut(False, False)
	return ground(s.finish())


def sok(f):
	s = Lab(40, 44)
	if f == 2:  # kuyruk: delik uçlu parmak
		s.tube([(19, 0), (6, -1), (-6, -5), (-13, -12)], "f4ecd8", 14, 6).cut()
		s.ball(-13, -12, 6.5, 6.5, "d8483c").cut().ball(-16, -14, 3.4, 3, SKIN).cut().fr(-18, -16, 2, 1, "fff0e0").flat()
		s.fr(8, -14, 4, 28, "d8483c").flat()
	else:
		s.ball(0, 0, 18, 15, "f4ecd8", 0, .25).cut()
		for x in ((-9, 6) if f == 0 else (-2,)):
			for y in range(-15, 16):
				if (x / 18) ** 2 + (y / 15) ** 2 < .86: s._put(x + 20, y + 22, "d8483c", .95 - (y + 15) / 22); s._put(x + 21, y + 22, "d8483c", .85 - (y + 15) / 22); s._put(x + 22, y + 22, "d8483c", .85 - (y + 15) / 22)
		s.flat()
		if f == 1: s.box(5, -8, 8, 8, "4a9be0", 1).cut(); [s.fr(5 + i * 3, -10, 1, 2, INK).fr(5 + i * 3, 1, 1, 2, INK) for i in range(3)]; s.flat()
	return s.finish()


def bacak(f):
	s = Lab(28, 44)
	pts = [(0, -18), (1, -2), (-1, 17)] if f == 0 else [(-1, -18), (8, -7), (2, 6)]
	s.tube(pts, SKIN, 5.5, 3.6).cut()
	s.ball(pts[1][0] + 1, pts[1][1], 5, 4.4, SKIN).cut()
	for i in range(6):  # bacak kılı
		x, y = pts[1][0] - 3 + hashed(i, 3) * 6, pts[1][1] + 5 + i * (2 if f == 0 else 1)
		s.fl(x, y, x + 1, y + 2, "7a4a34")
	s.box(pts[0][0] - 6, -20, 12, 5, "d8483c", 1).cut()
	return s.finish()


# ---------------------------------------------------------------- ayakkabılar

def shoe(i, big):
	"""i: 0 terlik, 1 bot, 2 topuklu, 3 paten, 4 çizme, 5 palet, 6 ışıklı, 7 takunya. big: evrim."""
	s = Lab(44, 40)
	gold = "ffd23a"
	if i == 0:
		c = "4a8fe8" if not big else "e8486a"
		s.poly([(-18, 10), (18, 9), (20, 14), (-18, 16)], mix(c, "ffffff", .45), 2).cut()
		s.poly([(-2, -1), (10, -1), (18, 9), (-7, 10)], c, 3).cut()
		s.ball(6, 3, 3, 3, "fff6e0").cut()
		if big: [s.fl(-14 - j * 2, 1 + j * 4, -9, 2 + j * 4, "ffe27a") for j in range(2)]; s.flat(); eye(s, 9, 3, 3, (1, 0), "c03030"); s.cut(); s.ball(0, -5, 4, 4, "ff9ab8").ball(-4, -8, 3, 3, "ff9ab8").ball(4, -8, 3, 3, "ff9ab8").cut()
	elif i == 1:
		c = "8a5a34" if not big else "5a5f78"
		s.poly([(-12, -14), (4, -14), (5, 1), (16, 4), (18, 12), (-13, 12)], c, 3).dither().cut()
		s.box(-15, 11, 35, 5, "3a2a2a" if not big else gold, 1).cut()
		for j in range(4): s.fl(0, -11 + j * 4, 7, -9 + j * 4, "ffe27a", 1)
		s.flat()
		if big: s.poly([(14, 3), (22, 8), (20, 13), (11, 12)], "d8dce8", 2).cut(); [s.poly([(-13 + j * 9, 16), (-7 + j * 9, 16), (-10 + j * 9, 20)], "d8dce8", 1) for j in range(4)]; s.cut()
	elif i == 2:
		c = "e02a5a" if not big else "7a2ae0"
		s.poly([(-14, -6), (-8, -6), (4, 7), (18, 10), (19, 14), (3, 13), (-10, 3), (-14, 3)], c, 2).cut()
		s.poly([(-15, 0), (-11, 0), (-13, 17)], "d8dce8", 1).cut()
		s.fr(-12, -4, 2, 5, "ffd0e0").flat()
		if big: [s.poly([(4 + j * 6, 7 - (j == 1) * 1), (8 + j * 6, 8), (8 + j * 6, -3 - (j == 1) * 4)], "f4f0ff", 1) for j in range(3)]; s.cut(); s.ball(14, 10, 2, 2, gold).cut()
	elif i == 3:
		c = "38c8b8" if not big else "ff7a2a"
		s.poly([(-13, -15), (3, -15), (4, -2), (14, 1), (16, 8), (-14, 8)], c, 3).cut()
		s.box(-14, -8, 18, 3, "fff6e0", 1).cut()
		for x in (-10, 0, 10): s.ball(x, 13, 4.6, 4.6, "f0d040" if not big else "e8ecf8").cut().fe(x, 13, 1.4, 1.4, INK).flat()
		if big: [s.poly([(x - 2, 9), (x + 6, 13), (x - 2, 17)], "e8ecf8", 1) for x in (17,)]; s.cut(); s.poly([(-14, -2), (-21, -7), (-18, 0), (-22, 4), (-14, 6)], "ffd23a", 1).cut()
	elif i == 4:
		c = "f4c820" if not big else "2a8fe0"
		s.poly([(-12, -18), (5, -18), (5, 3), (16, 6), (18, 13), (-13, 13)], c, 3).cut()
		s.box(-14, -19, 21, 5, mix(c, "ffffff", .35), 1).cut(); s.box(-14, 12, 33, 4, mix(c, INK, .4), 1).cut()
		s.fl(-8, -11, -8, 5, "ffffff").flat()
		if big: s.ball(-3, -20, 8, 4, "8fe0ff").cut(); s.ball(-14, -10, 3, 5, "8fe0ff").ball(9, -9, 2.5, 4, "8fe0ff").cut()
	elif i == 5:
		c = "38b060" if not big else "1a5ab8"
		s.poly([(-14, -2), (-4, -4), (22, 9), (21, 14), (-14, 14)], c, 2).cut()
		for j in range(3): s.fl(-4 + j * 2, 1 + j * 4, 19, 10 + j, mix(c, "ffffff", .4))
		s.flat(); s.box(-16, -8, 10, 12, mix(c, INK, .35), 2).cut()
		if big: s.poly([(-2, -4), (6, -18), (8, 1)], "8fe0ff", 2).cut(); eye(s, 11, 7, 3, (1, 0), "e0c020"); s.cut(); [s.fr(13 + j * 3, 12, 2, 3, "ffffff") for j in range(3)]; s.flat()
	elif i == 6:
		c = "f4f0ff" if not big else "3a2a5a"
		s.poly([(-14, -9), (-1, -10), (4, -2), (15, 1), (18, 9), (-14, 9)], c, 3).cut()
		s.box(-16, 8, 35, 6, "ff4fa0" if not big else "3af0d0", 1).cut()
		for j in range(5): s.fr(-13 + j * 7, 10, 3, 2, "fff6a0")
		s.fp([(-6, -6), (1, -6), (-2, 0), (3, 0), (-6, 8), (-3, 2), (-8, 2)], "ffd23a").flat()
		if big: s.ball(-6, -15, 5, 5, "d8dce8").cut(); [s.fr(-9 + j * 3, -17 + (j % 2) * 3, 2, 2, ("ff4fa0", "3af0d0", "ffd23a")[j]) for j in range(3)]; s.flat()
		s.glow(0, 11, 20, "ff4fa0" if not big else "3af0d0", .3)
	else:
		c = "b8783c" if not big else "8a4a2a"
		s.box(-18, 3, 36, 5, c, 2).cut(); s.box(-13, 8, 6, 9, c, 1).box(7, 8, 6, 9, c, 1).cut()
		s.poly([(-2, -5), (9, -5), (13, 4), (-4, 4)], "d8483c", 2).cut()
		if big: s.ball(3, -9, 9, 5, "f4f8ff").ball(-4, -12, 5, 5, "f4f8ff").ball(9, -13, 4, 4, "f4f8ff").cut(); s.box(-17, 4, 34, 2, gold, 1).cut()
	return ground(s.finish())


def fused(i):
	s = Lab(44, 40)
	if i == 0:  # NATIR
		s.box(-18, 6, 36, 5, "c07a3a", 2).cut().box(-13, 11, 6, 7, "c07a3a", 1).box(7, 11, 6, 7, "c07a3a", 1).cut()
		s.ball(0, -4, 11, 10, "e8486a").cut(); eye(s, -4, -5, 3, (0, .4), "3a2a20"); eye(s, 5, -5, 3, (0, .4), "3a2a20"); s.cut(); s.poly([(-13, -9), (0, -18), (13, -9)], "f4f8ff", 2).cut(); maw(s, 0, 3, 6, 3); s.cut()
	elif i == 1:  # BULDOZER
		s.box(-16, -8, 24, 17, "ffb820", 2).cut().box(-12, -16, 12, 9, "8fd8f0", 2).cut()
		s.poly([(8, -6), (16, -8), (21, 13), (8, 13)], "a8b0c8", 2).cut()
		for x in (-13, -5, 3): s.ball(x, 13, 5, 5, "3a3450").cut().fe(x, 13, 1.5, 1.5, "ffd23a").flat()
	elif i == 2:  # PARATONER
		s.poly([(-15, -5), (-8, -5), (4, 8), (18, 11), (19, 15), (2, 14), (-10, 4)], "3a3f8a", 2).cut().poly([(-15, 1), (-11, 1), (-13, 18)], "ffd23a", 1).cut()
		s.rod(3, 5, 8, -13, "d8dce8", 1.6).cut().ball(8, -14, 3.4, 3.4, "fff6a0").cut()
		s.fl(12, -14, 17, -9, "fff6a0", 2).fl(17, -9, 13, -7, "fff6a0", 2).fl(3, -14, -2, -11, "fff6a0", 2).flat().glow(8, -12, 14, "8fd8ff", .5)
	elif i == 3:  # GİYOTİN
		s.box(-16, -17, 4, 33, "7a4a2a", 1).box(12, -17, 4, 33, "7a4a2a", 1).box(-17, -19, 34, 5, "7a4a2a", 1).cut()
		s.poly([(-12, -12), (12, -12), (12, -2), (-12, 5)], "e8ecf8", 2).cut(); s.ball(0, 12, 6, 5, "e02a5a").cut()
	elif i == 4:  # HAVUZDA TOST MAKİNESİ
		s.ball(0, 12, 20, 6, "3a9fe8").cut(); s.box(-12, -8, 24, 17, "d8dce8", 3).cut(); s.box(-7, -14, 6, 9, "d8904a", 1).box(2, -15, 6, 9, "d8904a", 1).cut()
		s.fl(12, 0, 19, -6, "ffe860", 2).fl(19, -6, 15, -8, "ffe860", 2).fl(-12, 2, -19, -4, "ffe860", 2).flat(); eye(s, -4, 0, 3); eye(s, 5, 0, 3); s.cut()
	else:  # BUZ PİSTİ
		s.poly([(-13, -14), (2, -14), (3, -2), (14, 1), (16, 8), (-13, 8)], "c8f0ff", 3).cut().box(-15, 12, 34, 3, "e8ecf8", 1).cut().box(-9, 7, 3, 6, "8f9cb8", 1).box(6, 7, 3, 6, "8f9cb8", 1).cut()
		[s.poly([(-14 + j * 8, 15), (-9 + j * 8, 15), (-11 + j * 8, 20)], "8fe0ff", 1) for j in range(4)]; s.cut(); s.ball(-6, -17, 4, 4, "ffffff").cut()
	return ground(s.finish())


def bare():
	s = Lab(44, 40)
	s.poly([(-7, -8), (3, -8), (5, 4), (17, 8), (18, 14), (-9, 14), (-10, 6)], SKIN, 3).cut()
	for j in range(6): s.ball(6 + j * 2.7, 11 + abs(j - 3) * .3, 2, 2.6, SKIN).cut()  # altı parmak
	s.fr(17, 9, 2, 2, "fff0e0").flat()
	return ground(s.finish())


def ayakkabi(f):
	return shoe(f, False) if f < 8 else shoe(f - 8, True) if f < 16 else fused(f - 16) if f < 22 else bare()


def taban(i):
	s = Lab(28, 28)
	if i == 0:
		s.poly([(-7, 7), (-8, -1), (-4, 1), (-1, -11), (4, -4), (7, -6), (8, 5), (3, 10), (-3, 10)], "ff6b2c", 2).cut().ball(0, 5, 4, 4.4, "ffe066").flat()
	elif i == 1:
		s.ball(0, 5, 11, 5, "8a5a34").ball(-3, 0, 6, 6, "8a5a34").ball(4, -4, 3, 4, "8a5a34").cut().fr(-5, -3, 2, 2, "d8a878").flat()
	elif i == 2:
		s.poly([(2, -12), (-8, 2), (-1, 2), (-4, 12), (8, -3), (1, -3), (6, -12)], "ffe23a", 2).cut()
	else:
		for x, y, r in ((-4, 3, 6), (4, 4, 6), (0, -4, 6), (-1, -10, 3)): s.ball(x, y, r, r, "9ad83a")
		s.cut().fr(-4, 0, 2, 3, INK).fr(3, 0, 2, 3, INK).fl(-3, 6, 3, 6, INK).flat()
	return s.finish()


# ---------------------------------------------------------------- düşmanlar (sola bakar)

def feet(s, f, gap, c, y=22, tall=7):
	"""Küçük insan ayaklı bacaklar."""
	for side in (-1, 1):
		k = math.sin(math.tau * (f / 3 + (.5 if side > 0 else 0))) if f < 3 else side * .7
		x = side * gap + k * 4
		s.rod(side * gap, y - tall, x, y - 2 - max(0, k) * 2, c, 2).cut().ball(x - 2, y - max(0, k) * 2, 4.4, 2.4, c).cut()


def dusman(n):
	kind, f = divmod(n, 4)
	s = Lab(56, 56)
	hit = f == 3
	bob = (0, -2, 1, -1)[f]
	if kind == 0:  # tek çorap
		feet(s, f, 5, SKIN)
		s.tube([(6, 13 + bob), (6, -4 + bob), (-5, -9 + bob)], "f0e8d8", 9, 7).cut(); s.box(-4, 8 + bob, 20, 7, "3a8fd0", 1).cut(); s.ball(-11, -9 + bob, 6, 6.6, "3a8fd0").cut()
		eye(s, 2, -8 + bob, 4, (-1, 0), "c03030"); eye(s, -6, -12 + bob, 3, (-1, 0), "c03030"); s.cut()
		if hit: maw(s, -10, -4 + bob, 6, 4); s.cut()
	elif kind == 1:  # güvercin, insan dişli
		w = (-9, 0, 8, -4)[f]
		s.poly([(8, -2), (24, -6), (22, 6), (9, 7)], "6a7090", 2).cut(); s.ball(2, 2, 13, 9, "8a90b0").cut()
		s.ball(-10, -8, 8, 8, "5aa08a").cut(); eye(s, -11, -11, 4, (-1, 0), "e08020"); s.cut()
		s.poly([(-2, -2), (14, -1), (10, w - 6), (4, w - 9)], "aab0d0", 2).cut()
		if hit: maw(s, -19, -4, 7, 5); s.cut()
		else: s.box(-23, -8, 9, 5, "ffe0c0", 1).cut(); [s.fr(-22 + j * 2, -5, 1, 3, INK) for j in range(4)]; s.flat()
		for x in (0, 6): s.rod(x, 9, x - 3, 15, "e8705a", 1.2).cut()
	elif kind == 2:  # trafik dubası
		feet(s, f, 8, "e07a50", 24)
		s.poly([(-5, -24 + bob), (5, -24 + bob), (14, 13 + bob), (-14, 13 + bob)], "ff6a20", 3).cut(); s.poly([(-9, -8 + bob), (9, -8 + bob), (11, 0 + bob), (-11, 0 + bob)], "fff6e8", 1).cut(); s.box(-19, 11 + bob, 38, 7, "c84a18", 2).cut()
		eye(s, -6, -4 + bob, 4, (-1, 0), "202020", .4, "fff6e8"); eye(s, 4, -4 + bob, 4, (-1, 0), "202020", .4, "fff6e8"); s.cut()
		if hit: cry(s, -2, 6 + bob, 6, 4)
		else: s.fl(-6, 6 + bob, 4, 5 + bob, INK, 2)
		s.cut()
	elif kind == 3:  # solucan
		a = (0, 3, 6, 9)[f]
		s.tube([(20, 19), (12, 19 - a), (3, 19), (-5, 17 - a), (-11, 5)], "e88a98", 6, 7).cut()
		s.box(3, 14, 6, 9, "f4b8b0", 1).cut(); eye(s, -13, 1, 4, (-1, 0), "6a3a9a"); eye(s, -6, -1, 4, (-1, 0), "6a3a9a"); s.cut(); s.box(-16, -12, 13, 5, "3a3450", 1).box(-13, -18, 8, 7, "3a3450", 1).cut()
		if hit: maw(s, -13, 9, 6, 4); s.cut()
	elif kind == 4:  # kurbağa
		up = (0, -8, -4, -10)[f]
		for x in (-9, 10): s.rod(x, 12 + up, x - 5, 21 + up * .3, "5aa83a", 3).cut(); [s.rod(x - 5, 21 + up * .3, x - 12 + j * 4, 23 + up * .3, "8ad05a", 1.3) for j in range(3)]; s.cut()
		s.ball(0, 6 + up, 17, 12, "6ac040").cut().ball(0, 11 + up, 12, 6, "d8f0a0").flat()
		eye(s, -9, -6 + up, 6, (-.8, .2), "d0a020"); s.cut(); eye(s, 7, -6 + up, 6, (-.8, .2), "d0a020"); s.cut()
		if hit: maw(s, -2, 7 + up, 13, 5); s.cut(); s.tube([(-8, 9 + up), (-18, 6 + up), (-25, 9 + up)], "e8506a", 2.4, 3.4).cut()
		else: s.fl(-12, 5 + up, 10, 5 + up, INK, 2).flat()
	elif kind == 5:  # çamur adam
		s.poly([(-20, 25), (-15, -2 + bob), (-8, -17 + bob), (6, -19 + bob), (15, -5 + bob), (21, 25)], "7a4f2e", 4).grain("5a3820", .4, 6, 2).dither().cut()
		arm = -14 if hit else 6 + bob
		s.rod(-13, 1 + bob, -23, arm, "7a4f2e", 4, 5).cut().rod(14, 1 + bob, 22, 12 - bob, "7a4f2e", 4, 5).cut()
		eye(s, -6, -8 + bob, 5, (-.6, .2), "e04020"); eye(s, 6, -7 + bob, 4, (-.6, .2), "e04020"); s.cut(); maw(s, -1, 4 + bob, 9, 5 if hit else 3); s.cut(); s.box(4, 13, 11, 5, "e02a5a", 1).cut()
	elif kind == 6:  # toz topu
		for j in range(13):
			a = j / 13 * math.tau + f * .3
			s.rod(0, 6 + bob, math.cos(a) * 17, 6 + bob + math.sin(a) * 15, "9a92a8", 4, 1)
		s.ball(0, 6 + bob, 12, 12, "b8b0c8").cut(); eye(s, -5, 3 + bob, 4, (-1, 0), "c03080"); eye(s, 4, 3 + bob, 4, (-1, 0), "c03080"); s.cut()
		if hit: maw(s, -1, 11 + bob, 7, 4)
		else: s.fl(-5, 11 + bob, 3, 12 + bob, INK, 2)
		s.cut()
	elif kind == 7:  # bilgisayar faresi, kablo kuyruk
		s.tube([(10, 12), (18, 8 + bob), (22, -4), (17, -12 - bob)], "5a5570", 1.6).cut()
		feet(s, f, 8, "e8a0a8", 22, 5)
		s.ball(0, 9 + bob, 16, 10, "e4e0ec").cut(); s.box(-14, 1 + bob, 13, 8, "c8c4d8", 2).cut(); s.box(-6, 0 + bob, 4, 7, "ff4a4a", 1).cut()
		s.ball(-4, -2 + bob, 5, 5, "e4e0ec").ball(8, -2 + bob, 5, 5, "e4e0ec").cut(); eye(s, -10, 8 + bob, 4, (-1, 0), "ff3030"); s.cut()
		if hit: s.box(-20, 12 + bob, 9, 5, "ffffff", 1).cut()
	elif kind == 8:  # dolap kapağı canavarı
		feet(s, f, 9, "7a4a2a", 25)
		s.box(-15, -24 + bob, 30, 43, "a8683a", 3).cut().box(-11, -20 + bob, 22, 14, "8a5028", 2).cut().box(-11, 0 + bob, 22, 14, "8a5028", 2).cut()
		eye(s, -5, -13 + bob, 4, (-1, .2), "e0c020"); eye(s, 5, -13 + bob, 4, (-1, .2), "e0c020"); s.cut(); maw(s, 0, 7 + bob, 9, 6 if hit else 3); s.cut(); s.ball(-12, -3 + bob, 2.4, 2.4, "ffd23a").cut()
	elif kind == 10:  # bağcık hırsızı: maskeli koli bandı, sırtında çuval
		s.ball(13, -4 + bob, 12, 13, "b89a6a").cut(); s.tube([(6, -14 + bob), (13, -22 + bob), (20, -14 + bob)], "ffe066", 2).cut()
		feet(s, f, 9, SKIN, 23, 9)
		s.ball(-3, 3 + bob, 14, 14, "8a5ac0").cut().box(-18, -5 + bob, 29, 9, "2a2438", 2).cut()
		eye(s, -11, -1 + bob, 4, (-1, 0), "ffe23a"); eye(s, 0, -1 + bob, 4, (-1, 0), "ffe23a"); s.cut()
		s.poly([(10, -3 + bob), (22, -9 + bob), (19, 2 + bob)], "2a2438", 1).cut()
		if hit: maw(s, -7, 9 + bob, 7, 4)
		else: s.fl(-12, 10 + bob, 0, 8 + bob, INK, 2)
		s.cut().rod(-14, 6 + bob, -24, 2 - bob, "8a5ac0", 3, 4).cut()
	elif kind == 11:  # şişik arşiv kutusu: fitilli, patlamak üzere
		feet(s, f, 7, "e07a50", 24)
		fat = (0, 2, 4, 6)[f]
		s.ball(0, 5, 17 + fat, 15 + fat * .7, "e8503a" if f < 3 else "ff8a4a").cut()
		s.box(-4, -12 - fat, 8, 30 + fat, "f4d06a", 1).flat()
		s.tube([(0, -11 - fat), (4, -18 - fat * .5), (11, -20)], "f4e4b8", 2).cut().ball(13, -21, 3 + f % 2, 3 + f % 2, "ffe23a").cut().glow(13, -21, 12, "ff9a2a", .6)
		eye(s, -9, 3, 5, (-1, .1), "202020"); eye(s, 3, 3, 5, (-1, .1), "202020"); s.cut()
		if hit: cry(s, -3, 12, 7, 5)
		else: s.fl(-9, 13, -3, 11, INK, 2).fl(-3, 11, 3, 13, INK, 2)
		s.cut()
	elif kind == 12:  # tencere kapağı arkasına saklanan patates
		feet(s, f, 8, "c89a5a", 25)
		s.ball(4, 4 + bob, 15, 17, "c89a5a").cut(); [s.fr(4 + j * 5, -4 + (j * 7) % 13 + bob, 2, 2, "7a5228") for j in range(3)]; s.flat()
		eye(s, 1, -7 + bob, 4, (-1, 0), "c03030"); eye(s, 10, -7 + bob, 4, (-1, 0), "c03030"); s.cut()
		push = -6 if hit else 0
		s.ball(-10 + push, 4 + bob, 9, 20, "c0c8dc", 0, .4).cut().ball(-12 + push, 4 + bob, 5, 13, "e8eefc").flat().rod(-18 + push, 4 + bob, -24 + push, 4 + bob, "3a3450", 3).cut().ball(-24 + push, 4 + bob, 3.4, 4.4, "d8483c").cut()
	else:  # kaçan ayakkabı kutusu
		feet(s, f, 7, SKIN, 23)
		s.box(-17, -6 + bob, 34, 21, "d8483c", 2).cut().box(-19, -12 + bob, 38, 8, "f4ecd8", 2).cut(); s.fr(-19, -9 + bob, 38, 2, "ffd23a").flat()
		eye(s, -8, 3 + bob, 4, (-1, -.4), "3a8f5a"); eye(s, 3, 3 + bob, 4, (-1, -.4), "3a8f5a"); s.cut(); s.fl(-6, 11 + bob, 1, 11 + bob, INK, 2).flat(); s.glow(0, 0, 27, "ffe27a", .35)
	im = s.finish()
	return im if kind == 1 else ground(im)


def hatira(i):
	"""Boss hatıraları (W4Yol.RELIC_ORDER sırası)."""
	s = Lab(48, 48)
	if i == 0:  # yaylı taban
		s.box(-17, 13, 34, 6, "f4ecd8", 2).cut(); [s.tube([(-10, 12 - j * 7), (11, 9 - j * 7), (-10, 5 - j * 7)], "c0c8dc", 2.4).cut() for j in range(3)]; s.box(-17, -17, 34, 7, "38b060", 2).cut()
	elif i == 1:  # çift iz
		for x, y, c in ((-8, 6, "ff6b2c"), (9, -4, "ffe23a")):
			s.ball(x, y + 4, 6, 9, c).cut(); [s.ball(x - 5 + j * 3.4, y - 8 + abs(j - 1.5), 2, 2.4, c) for j in range(4)]; s.cut()
	elif i == 2:  # volan
		s.ball(0, 0, 19, 19, "8a90a8").cut().ball(0, 0, 12, 12, "3a3450").cut()
		for j in range(5): a = j / 5 * math.tau; s.rod(0, 0, math.cos(a) * 14, math.sin(a) * 14, "c8d0e0", 2.4)
		s.cut().ball(0, 0, 5, 5, "ffb820").cut()
	elif i == 3:  # ayna
		s.rod(0, 10, 0, 21, "d89a2a", 3).cut().ball(0, -4, 15, 17, "d89a2a").cut().ball(0, -4, 11, 13, "a8e0f8").cut(); s.fl(-6, 0, 2, -12, "ffffff", 2).fl(-1, 3, 6, -7, "ffffff", 2).flat()
	elif i == 4:  # çift dikiş: iğne iplik
		s.rod(-14, 16, 13, -15, "e8ecf8", 2.6, 1).cut().ball(13, -15, 3, 3, "3a3450").flat(); s.tube([(13, -15), (22, -4), (4, 6), (17, 17)], "e02a5a", 1.8).cut().tube([(-18, -4), (-9, -10), (-2, -20)], "ffe066", 1.8).cut()
	else:  # sıcak çorap
		s.tube([(5, -16), (5, 5), (-10, 13)], "e8486a", 8, 7).cut().box(-4, -21, 18, 7, "fff0f4", 2).cut(); [s.tube([(-14 + j * 7, -2), (-17 + j * 7, -8), (-13 + j * 7, -14)], "ffb088", 1.4) for j in range(2)]; s.cut()
	return s.finish()


def boss(n):
	kind, f = divmod(n, 4)  # sakin, hazırlanan, vuran, kızgın
	s = Lab(208, 176)
	bob = (0, 4, -5, 2)[f]
	if kind == 0:  # DÜĞÜM: bağcık yumağı
		for side in (-1, 1):
			tip = (-92, -30) if side < 0 and f == 2 else (side * 78, 66 if f != 1 else -58)
			s.tube([(side * 34, 10 + bob), (side * 62, -16 + bob), (side * 74, 20), tip], "f0e0b0", 8, 5).cut().rod(tip[0], tip[1], tip[0] + side * 10, tip[1] + 8, "8fd8f0", 5, 4).cut()
		for j in range(4): s.tube([(-30 + j * 20, 40), (-38 + j * 25, 62), (-46 + j * 30, 80)], "e8d090", 7, 5).cut()
		s.ball(0, 6 + bob, 54, 48, "d8b860").cut()
		for j in range(16):
			a = j * 1.9
			x, y = math.cos(a) * 26, math.sin(a) * 22 + 6 + bob
			b = a + 1.1
			s.tube([(x - math.cos(b) * 24, y - math.sin(b) * 20), (x + math.sin(b) * 7, y - math.cos(b) * 7), (x + math.cos(b) * 24, y + math.sin(b) * 20)], ("f4e4b8", "e8c868", "f8f0d8")[j % 3], 6.4).cut()
		mad = f == 3
		eye(s, -26, -10 + bob, 17, (-.7, .2), "d02a2a" if mad else "8a4ac0", .3 if f == 0 else 0, "e8c868"); s.cut(); eye(s, 13, -12 + bob, 13, (-.7, .2), "d02a2a" if mad else "8a4ac0", .15 if f == 0 else 0, "e8c868"); s.cut()
		maw(s, -8, 28 + bob, 28, 13 if f else 6, 4, 5, f == 2); s.cut()
		s.tube([(0, -40 + bob), (-34, -72 + bob), (-44, -44 + bob), (0, -38 + bob), (40, -76 + bob), (50, -46 + bob), (2, -38 + bob)], "e8484a" if mad else "f4e4b8", 6).cut()
	elif kind == 1:  # SAKIZ
		fat = (0, 6, -4, 3)[f]
		s.poly([(-80, 82), (-58, 46), (-50 - fat, -8 + bob), (-24, -56 + bob), (22, -60 + bob), (52 + fat, -14 + bob), (60, 44), (84, 82)], "f06ab0", 9).dither().cut()
		for x, y, r in ((-52, 26, 15), (47, 30, 17), (-30, -40, 13), (34, -38, 14), (0, -56, 17)): s.ball(x, y + bob, r, r * .9, "f88ac4").cut()
		s.box(18, 40, 22, 12, "f4ecd8", 2).cut().text(29, 42, "NANE", "3a9a5a").flat()
		eye(s, -24, -22 + bob, 16, (-.7, 0), "3a9a5a", .4 if f == 0 else 0, "f06ab0"); s.cut(); eye(s, 14, -26 + bob, 19, (-.7, 0), "3a9a5a", .25 if f == 0 else 0, "f06ab0"); s.cut()
		maw(s, -8, 20 + bob, 32, 18 if f in (2, 3) else 9, 5, 4, True); s.cut()
		if f == 1: s.ball(-58, 14, 40, 38, "ff9ad4").cut().fe(-72, -4, 8, 6, "ffe0f4").flat()
		for x in (-62, -20, 26, 66): s.tube([(x, 60), (x + 3, 74), (x, 84)], "f88ac4", 6, 4).cut()
		if f == 3: s.fl(-46, -46 + bob, -12, -36 + bob, INK, 5).fl(0, -40 + bob, 36, -52 + bob, INK, 5).cut(False, False)
	else:  # SOL TEK: ters ayakkabı, bacaklı
		for j in range(5):
			x = -56 + j * 27; up = 14 if (j + f) % 2 else 0
			s.tube([(x, 26), (x + 8, 48 - up), (x, 70 - up)], "9a7ac0", 8, 5).cut(); s.ball(x - 5, 76 - up, 12, 6, ("e02a5a", "4a8fe8", "8a5a34", "38b060", "f4c820")[j]).cut()
		im = Lab(208, 176); sneaker(im, 2.05, "c84ad0", (0, 2, 4, 4)[f], "7a2a9a")
		if f == 0:
			eye(im, -44, -14, 14, (.7, .2), "e0c020", .35, "c84ad0"); im.cut(); eye(im, -14, -12, 12, (.7, .2), "e0c020", .35, "c84ad0"); im.cut()
		else:
			eye(im, -44, -14, 15, (.7, .2), "ff3030"); im.cut(); eye(im, -14, -12, 13, (.7, .2), "ff3030"); im.cut()
			im.fl(-64, -38, -34, -26, INK, 5).fl(-24, -26, 2, -34, INK, 5).cut(False, False)
		top = im.finish().transpose(Image.FLIP_LEFT_RIGHT)
		low = s.finish()
		low.alpha_composite(top, (0, 0) if f != 2 else (0, 4))
		return low
	return ground(s.finish())


# ---------------------------------------------------------------- köy

def ev(n):
	kind, built = divmod(n, 2)
	s = Lab(112, 156)
	if kind == 8:  # SOL TEK'in taşındığı oda: dev ayakkabı kutusu
		if built:
			s.box(-42, -2, 84, 60, "c84ad0", 3).dither().cut().box(-47, -16, 94, 18, "f4ecd8", 3).cut().box(-12, 24, 24, 34, "5a2a6a", 2).cut()
			s.ball(-26, 24, 8, 8, "ffe9a0").cut().ball(27, 24, 8, 8, "ffe9a0").cut()
			im = Lab(112, 156); sneaker(im, .95, "c84ad0", 2, "7a2a9a"); eye(im, -20, -7, 7, (.7, .1), "e0c020"); im.cut(); eye(im, -6, -6, 6, (.8, .2), "e0c020"); im.cut()
			out = s.finish(); top = im.finish().transpose(Image.FLIP_LEFT_RIGHT); base = Image.new("RGBA", out.size); base.alpha_composite(top, (0, 0)); shift = Image.new("RGBA", out.size); shift.paste(base.crop((0, 34, 112, 156)), (0, 0)); out.alpha_composite(shift)
			return ground(out)
	if not built:  # arsa: tahta perde ve tabela
		for j in range(6): s.box(-42 + j * 14, 28 + (j * 5) % 7, 12, 32 - (j * 5) % 7, "a8784a", 1).cut(); bolt(s, -37 + j * 14, 40)
		s.flat().box(-46, 44, 92, 5, "8a5a34", 1).cut().rod(0, 30, 0, 6, "8a5a34", 2.4).cut().box(-22, -4, 44, 18, "f4ecd8", 2).cut().text(0, 1, "BOŞ", "8a5a34").flat()
		return ground(s.finish())
	wall, roof, sign = (("f0a878", "c84a34", "ff9a4a"), ("8a90a8", "4a4f6a", "e8ecf8"), ("e0b070", "7a4a2a", "d8783c"), ("f0d880", "d89a2a", "ffe066"), ("8fd0d8", "2a7a98", "8fe8ff"), ("e88aa8", "a83a6a", "fff0f4"), ("a8c870", "5a7a34", "9ad83a"), ("b8a0e0", "5a3a9a", "ffd23a"))[kind]
	s.box(-38, -14, 76, 72, wall, 3).dither().cut()
	for j in range(4): s.fr(-34 + (j * 23) % 60, -4 + j * 13, 8, 3, mix(wall, INK, .22))
	s.flat()
	if kind in (0, 3, 5):
		s.poly([(-48, -10), (-30, -40), (30, -40), (48, -10)], roof, 4)
	elif kind in (1, 6): s.poly([(-46, -10), (-40, -34), (46, -26), (46, -10)], roof, 4)
	else: s.poly([(-46, -10), (0, -50), (46, -10)], roof, 4)
	s.dither().cut()
	for j in range(5): s.fl(-34 + j * 15, -30 + abs(j - 2) * 4, -38 + j * 17, -13, mix(roof, INK, .3))
	s.flat()
	s.box(-30, 22, 22, 36, "5a3420", 2).cut().ball(-13, 41, 1.8, 1.8, "ffd23a").cut()
	s.box(2, 20, 28, 20, "3a3450", 1).cut().box(4, 22, 24, 16, "ffe9a0", 1).cut().fr(15, 22, 2, 16, "5a3420").fr(4, 29, 24, 2, "5a3420").flat()
	for j in range(7): s.poly([(-37 + j * 11, 8), (-27 + j * 11, 8), (-27 + j * 11, 15), (-32 + j * 11, 18), (-37 + j * 11, 15)], sign if j % 2 else "fff6e8", 1)
	s.cut()
	# tepedeki dev simge: ne sattığı uzaktan okunur
	if kind == 0: s.ball(16, -48, 12, 8, "e8b060").cut(); [s.fl(8 + j * 6, -52, 11 + j * 6, -46, "a86a2a", 2) for j in range(3)]; s.flat()
	elif kind == 1: s.rod(8, -34, 24, -54, "8a5a34", 2.4).cut().box(14, -60, 20, 10, "c8d0e0", 2).cut()
	elif kind == 2: s.poly([(-14, -46), (-4, -46), (2, -52), (18, -50), (20, -42), (-14, -40)], "d8783c", 2).cut().tube([(-9, -46), (-10, -58)], SKIN, 4).cut()
	elif kind == 3: s.box(-10, -57, 20, 18, "fff0c0", 2).cut().box(-14, -59, 28, 4, "a8683a", 1).box(-14, -41, 28, 4, "a8683a", 1).cut(); [s.fr(-10, -53 + j * 4, 20, 1, "d89a2a") for j in range(3)]; s.flat()
	elif kind == 4: s.ball(0, -50, 13, 5, "c8d0e0").cut(); [s.tube([(0, -52), (x, -60), (x * 2, -50)], "8fe8ff", 2, 1) for x in (-7, 7)]; s.cut()
	elif kind == 5: s.box(-14, -54, 28, 14, "d8483c", 2).cut().box(-16, -58, 32, 6, "f4ecd8", 1).cut()
	elif kind == 6: s.box(-6, -56, 14, 22, "9ad83a", 2).cut().box(-2, -61, 6, 6, "5a3420", 1).cut().ball(14, -58, 4, 4, "c8f07a").ball(20, -64, 3, 3, "c8f07a").cut()
	else: s.poly([(-9, -44), (-6, -59), (6, -59), (9, -44)], "ffd23a", 2).cut().ball(0, -43, 3, 3, "8a5a34").cut()
	return ground(s.finish())


def yolcu(i):
	s = Lab(88, 96)
	if i == 0:  # KUNDURACI: çekiç elli
		s.box(-24, 8, 48, 36, "8a5a34", 3).cut().poly([(-18, -8), (18, -8), (22, 26), (-22, 26)], "3a6a4a", 3).cut()
		s.ball(0, -20, 16, 15, SKIN).cut().ball(-3, -12, 9, 6, "f4ecd8").cut().box(-17, -37, 34, 7, "5a3420", 2).cut()
		eye(s, -7, -22, 5, (-.6, .4)); eye(s, 5, -22, 5, (-.6, .4)); s.cut()
		s.rod(19, -2, 32, -20, SKIN, 5, 4).cut().rod(32, -14, 34, -38, "a8784a", 2.4).cut().box(25, -44, 18, 9, "c8d0e0", 2).cut()
		s.poly([(-14, 4), (-4, 2), (12, 8), (13, 13), (-14, 13)], "e02a5a", 2).cut()
	elif i == 1:  # ESKİCİ: çuval ve üst üste şapka
		s.ball(18, 14, 24, 28, "b89a6a").cut(); [s.poly([(10 + j * 9, -8 + j * 3), (20 + j * 9, -12 + j * 4), (22 + j * 8, -4 + j * 3)], ("4a8fe8", "e02a5a", "f4c820")[j], 1) for j in range(3)]; s.cut()
		s.poly([(-28, -6), (2, -6), (6, 44), (-32, 44)], "6a5a8a", 3).cut().ball(-13, -16, 13, 13, SKIN).cut()
		for j in range(4): s.box(-27 + j * 2, -31 - j * 8, 28 - j * 4, 7, ("d8483c", "3a8fd0", "f4c820", "38b060")[j], 1).cut()
		eye(s, -18, -17, 4, (-.8, .2), "a06020", .3, SKIN); eye(s, -8, -17, 4, (-.8, .2), "a06020", .3, SKIN); s.cut().fl(-20, -8, -8, -7, INK, 2).flat()
	elif i == 2:  # KOKUCU: şişe kafa
		s.poly([(-20, 6), (20, 6), (26, 44), (-26, 44)], "d84a9a", 3).cut()
		s.box(-16, -30, 32, 36, "c8f07a", 4).cut().box(-8, -39, 16, 9, "ffd23a", 2).cut().ball(15, -40, 6, 5, "e8506a").cut()
		eye(s, -7, -16, 5, (-.5, 0), "8a2ac0", .4, "c8f07a"); eye(s, 6, -16, 5, (-.5, 0), "8a2ac0", .4, "c8f07a"); s.cut().tube([(-5, -4), (0, -1), (6, -5)], "c02a5a", 1.6).cut()
		[s.ball(-26 - j * 5, -24 - j * 7, 5 - j, 5 - j, "9ad83a") for j in range(3)]; s.cut()
	else:  # TABANDAN FALCI
		s.ball(0, 26, 31, 18, "5a3a9a").cut().poly([(-16, -6), (16, -6), (22, 24), (-22, 24)], "7a4ac0", 3).cut()
		s.ball(0, -18, 15, 14, SKIN).cut().poly([(-19, -24), (0, -42), (19, -24), (14, -20), (-14, -20)], "e8b020", 2).cut().ball(0, -30, 3.4, 3.4, "e8506a").cut()
		eye(s, -6, -17, 4, (0, .8), "30a0a0"); eye(s, 6, -17, 4, (0, .8), "30a0a0"); s.cut().fl(-3, -8, 4, -8, INK, 2).flat()
		s.poly([(-9, 4), (9, 4), (8, 28), (-7, 28)], SKIN, 3).cut(); [s.ball(-8 + j * 4, 2, 2.4, 3, SKIN) for j in range(5)]; s.cut()
		eye(s, 0, 15, 6, (0, -.4), "8a2ac0"); s.cut().glow(0, 14, 28, "c08aff", .35)
	return ground(s.finish())


def sey(i):
	s = Lab(48, 48)
	if i == 0: s.poly([(-22, 0), (12, -4), (22, 0), (12, 4)], "f4f0ff", 1).cut()  # iğne
	elif i == 1:  # dalga
		s.poly([(-20, 20), (-16, 2), (-2, -14), (14, -16), (18, -6), (8, -7), (6, 4), (14, 20)], "3a9fe8", 4).cut(); [s.ball(4 + j * 6, -15 + j * 3, 4, 4, "e8f8ff") for j in range(3)]; s.cut()
	elif i == 2: s.ball(0, 14, 23, 8, "3a9fe8").cut().ball(-6, 12, 9, 2.4, "8fe0ff").flat()  # birikinti
	elif i == 3: s.ball(-5, 0, 6, 6, "ffe066", 0, .5).ball(5, 0, 6, 6, "ffe066", 0, .5).cut().tube([(0, 0), (-6, 12)], "ffe066", 2).tube([(0, 0), (6, 12)], "ffe066", 2).cut()  # bağcık parası
	elif i == 4: s.box(-17, -6, 34, 20, "d8483c", 2).cut().box(-19, -12, 38, 8, "f4ecd8", 2).cut().glow(0, 0, 23, "ffe27a", .4)
	elif i == 5: s.ball(0, 0, 13, 12, "f06ab0").ball(-9, 6, 6, 5, "f06ab0").ball(9, 7, 5, 5, "f06ab0").cut()
	elif i == 6: s.tube([(-14, -8), (14, 8)], "f4e4b8", 4).cut().tube([(14, -8), (-14, 8)], "e8c868", 4).cut().ball(0, 0, 6, 6, "f4e4b8").cut()  # düğüm
	elif i == 7: s.rod(0, 22, 0, -4, "8a5a34", 2.4).cut().box(-20, -20, 40, 20, "f4ecd8", 2).cut().poly([(-6, -17), (8, -10), (-6, -3)], "d8483c", 1).cut()  # tabela
	elif i == 8: s.poly([(-16, 20), (-9, -20), (-2, 6), (4, -14), (9, 8), (16, -8), (18, 20)], "8fe0ff", 2).cut()  # buz
	elif i == 9: [s.ball(x, y, r, r, "b8b0c8", 0, .3) for x, y, r in ((-10, 8, 9), (8, 9, 10), (0, 0, 11), (-3, -11, 6))]; s.cut()  # toz bulutu
	elif i == 10: s.poly([(2, -23), (-11, 3), (-2, 3), (-7, 23), (12, -5), (2, -5), (10, -23)], "fff080", 2).cut().glow(0, 0, 23, "fff080", .4)
	else: s.ball(0, 0, 17, 17, "d8784a").cut().poly([(-17, -4), (17, -4), (17, 5), (-17, 5)], "a84a2a", 2).cut(); [s.fr(-14 + j * 9, -12 + (j % 2) * 16, 7, 2, "ffb088") for j in range(4)]; s.flat()
	return s.finish()


# ---------------------------------------------------------------- manzara

PLACE = [
	dict(sky=[(0, "4aa8e0"), (120, "9adcf0"), (250, "ffe8b8"), (354, "ffd8a0")], far="7ab8d0", near="d89a78", ground="a8a4b4", edge="d8d4e0"),
	dict(sky=[(0, "4a3a6a"), (130, "a85a7a"), (250, "f0a070"), (354, "f8c890")], far="8a5a7a", near="6a7a4a", ground="6a4630", edge="9a6a44"),
	dict(sky=[(0, "14102a"), (150, "2a1f4e"), (260, "55387a"), (354, "7a4a8a")], far="3a2a5a", near="4a3568", ground="3a3050", edge="6a5a8a"),
]


def tile(w, h, parts):
	"""Yana döner katman: parçalar kenardan taşınca öbür kenardan girer."""
	page = Image.new("RGBA", (w, h))
	for im, x, y in parts:
		for dx in (-w, 0, w):
			if x + dx < w and x + dx + im.width > 0:
				layer = Image.new("RGBA", (w, h)); layer.paste(im, (x + dx, y - im.height)); page.alpha_composite(layer)
	return page


def fade(im, c, k):
	flat = Image.new("RGB", im.size, tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)))
	out = Image.blend(im.convert("RGB"), flat, k).convert("RGBA"); out.putalpha(im.getchannel("A"))
	return out


def house(seed, w, h, c, roofy):
	"""Uzak ve yakın plan apartmanı: balkon, çamaşır, çanak."""
	r = lambda i: hashed(i, seed, 9)
	s = Lab(w + 24, h + 40)
	top = -h / 2 + 10
	s.box(-w / 2, top, w, h + 10, c, 3).dither(.3).cut()
	if roofy: s.poly([(-w / 2 - 6, top + 2), (-w / 2 + 14, top - 16), (w / 2 - 14, top - 16), (w / 2 + 6, top + 2)], "c0563c", 3).dither().cut()
	else: s.box(-w / 2 - 3, top - 4, w + 6, 7, mix(c, "ffffff", .25), 1).cut(); s.rod(w * .2, top - 4, w * .2, top - 16, "5a5570", 1.4).cut().ball(w * .2 + 4, top - 14, 6, 6, "d8dce8", 0, .4).cut()
	for row in range(int(h / 30)):
		for col in range(int(w / 26)):
			x, y = -w / 2 + 10 + col * 26, top + 12 + row * 30
			s.box(x, y, 14, 16, "f4ecd8", 1).cut().box(x + 2, y + 2, 10, 12, "ffe08a" if r(row * 9 + col) > .55 else "3a5a7a", 1).cut()
			if r(row * 7 + col + 40) > .72: s.box(x - 3, y + 15, 20, 5, "8a8fa8", 1).cut()
			elif r(row * 5 + col + 80) > .8: [s.box(x - 2 + j * 6, y + 17, 5, 7, ("e8506a", "4a9be0", "f4c820")[j], 1) for j in range(3)]; s.cut()
	return s.finish(rim=False)


def scenery(p):
	d = PLACE[p]
	W, H = 960, 354
	s = Scene(W, H, 7 + p).sky([(y, c) for y, c in d["sky"]], 34, 9, 2 + p)
	if p == 0: s.disc(720, 92, 34, "fffbe0", "ffe8a0").glow(720, 92, 120, "fff0b0", .5); s.bank([(40, 130), (250, 118)], "ffffff", 26, 3, 2, .25); s.bank([(480, 170), (690, 160)], "ffffff", 20, 5, 2, .4)
	elif p == 1: s.disc(260, 200, 52, "ffe0a0", "ff9a70").glow(260, 200, 170, "ffb080", .5); s.bank([(420, 90), (820, 76)], "c87a8a", 26, 3, 2, .45); s.bank([(0, 150), (180, 140)], "c87a8a", 22, 9, 2, .5)
	else:
		# merdivenin altı: dev basamaklar tepeden iner
		for j in range(7): s.shape([(j * 150 - 60, 0), (j * 150 + 96, 0), (j * 150 + 96, 26 + j * 22), (j * 150 - 60, 26 + j * 22)], "3a2650", .25 + .05 * j)
		s.glow(480, 190, 260, "b070e0", .4); [s.glow(int(hashed(j, 2) * W), int(90 + hashed(j, 5) * 190), 5, "ffe0a0", .9) for j in range(40)]
	s.im.convert("RGB").save(f"{ART}/w4_gok_{p}.png")
	far, near = [], []
	hot = d["sky"][2][1]
	if p == 0:
		x = 0
		for j in range(9): w = (92, 118, 78, 104)[j % 4]; far.append((fade(house(j, w, 90 + (j * 37) % 70, d["far"], False), hot, .5), x, 262)); x += 107
		x = 10
		for j in range(6): w = (120, 96, 132)[j % 3]; near.append((fade(house(20 + j, w, 100 + (j * 53) % 60, ("e8a080", "f0c878", "b8c890", "a8b8d8")[j % 4], j % 2 == 0), hot, .12), x, 262)); x += 160
	elif p == 1:
		for j in range(8):  # uzak: çamur tepeler
			b = Lab(240, 130); b.ball(0, 40, 112, 60 + (j * 13) % 34, d["far"], 0, .2).dither(.3).cut(); far.append((fade(b.finish(rim=False), hot, .34), j * 122 - 40, 268))
		for j in range(9):  # yakın: sazlık, bataklık ağacı, gömülü çizme
			b = Lab(130, 150)
			if j % 3 == 0:
				b.tube([(0, 70), (-6, 20), (8, -20), (0, -54)], "5a3f30", 9, 4).cut(); [b.tube([(4, -10 - k * 12), (side * 26, -26 - k * 12), (side * 44, -20 - k * 10)], "5a3f30", 4, 1.6).cut() for k in range(3) for side in (-1, 1)]; [b.ball(side * 40, -30 - k * 11, 13, 8, "7a9a4a").cut() for k in range(3) for side in (-1, 1)]
			elif j % 3 == 1:
				for k in range(9): b.rod(-44 + k * 11, 74, -48 + k * 12, 10 + (k * 17) % 34, "8aa04a", 1.6, 1).cut().ball(-48 + k * 12, 6 + (k * 17) % 34, 3, 8, "7a4a2a").cut()
			else: b.poly([(-24, 74), (-18, 0), (12, 4), (10, 40), (40, 54), (40, 74)], "c8a030", 5).grain("6a4630", .4).cut().ball(-4, 2, 17, 6, "3a2a20").cut()
			near.append((fade(b.finish(rim=False), hot, .1), j * 107, 268))
	else:
		for j in range(8):  # uzak: süpürge, sandık, boru
			b = Lab(130, 190); b.box(-40, -20 - (j * 29) % 50, 80, 130 + (j * 29) % 50, d["far"], 4).dither().cut(); [b.box(-32, -10 + k * 26 - (j * 29) % 50, 64, 18, "4a3a70", 2).cut() for k in range(4)]; far.append((fade(b.finish(rim=False), "2a1f4e", .4), j * 120, 264))
		for j in range(8):
			b = Lab(130, 170)
			if j % 4 == 0: b.rod(0, 80, 12, -70, "a87a4a", 3).cut().poly([(-30, 82), (28, 82), (14, 40), (-14, 40)], "d8a040", 3).cut(); [b.fl(-22 + k * 9, 80, -10 + k * 5, 46, "8a5a20") for k in range(6)]; b.flat()
			elif j % 4 == 1: [b.box(-34 + k * 4, 44 - k * 28, 70 - k * 8, 27, ("a86a4a", "7a8a5a", "8a5a8a")[k], 2).cut().box(-10, 52 - k * 28, 22, 9, "f4ecd8", 1).cut() for k in range(3)]
			elif j % 4 == 2: b.poly([(-26, 82), (26, 82), (20, 30), (-20, 30)], "5a8ab0", 3).cut().ball(0, 30, 21, 6, "3a2a50").cut().rod(4, 30, 22, -50, "c8a878", 2).cut(); [b.rod(20, -50, 6 + k * 7, -20 - k, "e8e0f0", 2).cut() for k in range(5)]
			else: b.ball(0, 56, 34, 26, "7a6a9a").cut().rod(20, 40, 44, -10, "3a3450", 6).cut().tube([(-20, 40), (-50, 10), (-30, -20)], "3a3450", 5).cut(); eye(b, -8, 50, 7); eye(b, 10, 50, 7); b.cut()
			near.append((fade(b.finish(rim=False), "2a1f4e", .12), j * 120, 264))
	tile(W, 270, far).save(f"{ART}/w4_uzak_{p}.png"); tile(W, 270, near).save(f"{ART}/w4_yakin_{p}.png")
	# zemin: üstte kenar, sonra döşeme
	g = Image.new("RGB", (W, 156)); px = g.load()
	for y in range(156):
		row = 0 if y < 7 else 1 + int(math.sqrt((y - 7) * 1.6) / 2.4)
		for x in range(W):
			n = hashed(x // 2, y // 2, p)
			if p == 0:
				wide = 60; off = (row % 2) * 30
				k = .30 + .022 * row - (.16 if (x + off) % wide < 2 or (y > 7 and int(math.sqrt(max(0, y - 9) * 1.6) / 2.4) + 1 != row) else 0) + (.05 if n > .9 else 0) - (.1 if hashed((x + off) // wide, row, 3) > .8 else 0)
			elif p == 1:
				k = .3 + .16 * math.sin(math.tau * (x / 96 + math.sin(y * .13) * .3)) * math.sin(y * .22) + (.14 if n > .93 else 0)
			else:
				k = .28 - (.18 if (y - 7) % 30 < 2 or (x + (y // 30) * 137) % 240 < 2 else 0) + .05 * math.sin(y * .7 + 2 * math.sin(math.tau * x / 480)) + (.05 if n > .92 else 0)
			c = mix(INK, d["ground"], max(0, min(1, .55 + k))) if y >= 7 else mix(d["edge"], "ffffff", .25 if y < 2 else 0)
			if y in (6, 7): c = mix(INK, d["ground"], .3)
			px[x, y] = mix(c, INK, max(0, (y - 60) / 260))
	g.quantize(24, dither=Image.Dither.NONE).convert("RGB").save(f"{ART}/w4_yer_{p}.png")


SHEETS = {"tek": (tek, 5), "sok": (sok, 3), "bacak": (bacak, 2), "ayakkabi": (ayakkabi, 23), "taban": (taban, 4), "dusman": (dusman, 52), "hatira": (hatira, 6), "boss": (boss, 12), "ev": (ev, 18), "yolcu": (yolcu, 4), "sey": (sey, 12)}


def make(name):
	if name.startswith("gok"): scenery(int(name[3]))
	else:
		draw, n = SHEETS[name]
		strip([draw(i) for i in range(n)]).save(f"{ART}/w4_{name}.png")
	return name


if __name__ == "__main__":
	names = sys.argv[1:] or list(SHEETS) + ["gok0", "gok1", "gok2"]
	with ProcessPoolExecutor(8) as pool:
		for name in pool.map(make, names): print(name)
