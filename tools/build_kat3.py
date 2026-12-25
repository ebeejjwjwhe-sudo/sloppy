"""Resimlerim • python -X utf8 tools/build_kat3.py [ad ... | av | parkur | para | boss]

Kareleri build_cast3 döker. Her poz için eklemler yeniden kurulur.
Oda boyları mantık pikseli, çizimler resim pikseli. Yatay sayfada sıfır soldadır.
"""
import math
import random
import sys
from functools import partial
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

import build_cast3 as cast
import build_world3 as world
from build_cast3 import Lab3, turn3
from build_world3 import P, slab, write_on
from pixel_lab import INK, cry, dead, eye, maw, mix, ramp, rgb, spiral, step
from pixel_scene import Scene, field, steps

ART = Path(world.ART)
TESLIM = ART.parents[2] / "teslim"
ALTIN, TEN, LAKE = "ffb729", "ffa87c", "db2649"
KAGIT, PETROL, MOR = "fff2d7", "209d9a", "603890"
CAM, BAL = "76fff5", "fff095"


def piril(s, x, y, r, c=BAL):
	s.fp([(x + math.cos(i * math.pi / 4) * (r if i % 2 == 0 else r * .35),
		y + math.sin(i * math.pi / 4) * (r if i % 2 == 0 else r * .35)) for i in range(8)], c)
	s.fr(x - 1, y - 1, 2, 2, "ffffff").lamp().flat()


def parmak(f):
	"""Yürüyen el. Beş tırnak yerde, altıncı kendi kendine beğeni basıyor."""
	s = Lab3(80, 68)
	ah = f == 6
	y = -5 - abs(step(f)) * 3 if not ah else -1
	x = -4 + step(f) * 1.6
	s.at((x, y, 0), turn3(.18, 0, step(f) * .09))
	s.brick(0, -14, 0, 11, 5, 6, "3551b5", 2)
	s.fresh().brick(0, -11, 0, 13, 3, 7, KAGIT, 2)
	s.fresh().disc3(6, -14, 7, 2.6, 1, ALTIN).bake().cut().at()
	for i in range(5):
		q = math.tau * f / 6 + i * 1.2
		k = i - 2
		u = x + k * 6
		a = -4 + k * 11.6 + 1.65 * math.cos(q)
		b = 23 - (max(0, math.sin(q)) * 8 if not ah else 4 * (i % 2))
		s.fresh().chain([(u, y + 6, 0), (u + k * 2.8 - 2, b - 9, 2),
			(a, b, 4)], TEN, 3.4, 2.9, 1.4)
		s.fresh().egg(a, b + .5, 6.7, 2.3, 2.9, 1.4, LAKE)
		if i == 1:
			s.fresh().ring3(a - .25, b - 4.7, 3.6, 3.1, 1.05, ALTIN, turn3(0, 1.34))
	end = 24 + step(f, 6, .25) * 2
	s.fresh().chain([(x + 10, y, 0), (20, y + 4, 1), (end, y - 6 + 4 * step(f), 2)], TEN, 5.4, 4, 2)
	s.fresh().egg(end + 1, y - 7 + 4 * step(f), 5, 2.4, 3.1, 1, LAKE)
	s.egg(x, y + 2, 3, 16, 13, 7, TEN, 2).bake().cut()
	if ah:
		dead(s, x + 1, y, 3)
		dead(s, x + 10, y, 2)
		cry(s, x + 5, y + 8, 4, 4)
	else:
		eye(s, x, y, 5, (.6, .1), PETROL, .65 if f == 4 else 0, TEN)
		eye(s, x + 10, y + 1, 3.6, (-.5, -.3), MOR)
		maw(s, x + 4, y + 8, 7, 2 + int(f == 3), 2)
		s.fl(x - 5, y - 6, x, y - 8, "933438")
		s.fr(x - 9, y + 3, 4, 2, "f57a67")
	s.flat()
	s.fr(end, y - 8 + 4 * step(f), 2, 1, "fff3ca").lamp().flat()
	return s


def tablo_citasi(s, x, y, w, h, c=ALTIN):
	"""Köşeleri de kıymetli. Bir tabloyu en çok çerçevesi sanattan anlıyor."""
	for side in (-1, 1):
		s.box(x - w, y + side * h - 3, w * 2, 6, c, 2)
		s.box(x + side * w - 3, y - h, 6, h * 2, c, 2)
	s.cut()
	for side in (-1, 1):
		for b in (-1, 1):
			a, v = x + side * w, y + b * h
			s.ball(a, v, 4, 4, c).fe(a, v, 1.5, 1.5, LAKE)
	s.cut()


def portre(f):
	"""Beyefendi ilk iki kare poz verir. Sonra tabloyu kollarıyla sürükler."""
	s = Lab3(92, 80)
	ah = f == 6
	k = (0, .12, .55, 1, .88, .32, .7)[f]
	u, v = -9 - 5 * k, 1 - round(2 * k)
	s.box(u - 20, v - 23, 40, 46, "226475")
	s.fe(u - 11, v - 11, 6, 6, "ebbc63").fp([(u - 20, 3), (u, -9), (u + 20, 5), (u + 20, 19), (u - 20, 19)], "345678")
	s.cut()
	tablo_citasi(s, u, v, 21, 24)
	x, y = u + 4 + 28 * k, -7 + 10 * k
	s.rod(u, 13, x - 2, y + 11, "844dba", 8, 12).cut()
	for i in range(3):
		s.ball(u + k * 9 * i, 15 - 2 * i, 1.5, 1.5, ALTIN)
	s.flat()
	for side in (-1, 1):
		ax = x + side * 9
		tx = u + side * 17 + k * (25 + 10 * step(f) * side)
		ty = 15 + k * (13 - max(0, step(f, 6, side * .25)) * 7)
		s.fresh().chain([(ax, y + 11, 2), (ax + side * (8 + k * 4), 15 + 4 * step(f) * side, 3),
			(tx, ty, 7)], MOR, 4.4, 3.3, 2).bake().cut()
		s.ball(tx, ty - 3, 5.7, 3.5, ALTIN).cut()
		s.ball(tx, ty, 5, 4, KAGIT)
		for i in range(3):
			s.rod(tx - 3 + i * 3, ty, tx - 1 + i * 3, ty + 4 + i % 2, KAGIT, 1.6)
		s.cut()
	s.ball(x - 1, y + 12, 12, 5, KAGIT).cut()
	s.egg(x, y, 1, 12, 13, 11, "f79272")
	for i in range(8):
		a = math.pi * (.76 + i * .197)
		s.fresh().egg(x - 2 + 12 * math.cos(a), y - 1 + 12 * math.sin(a),
			3, 5, 5.6, 5, "e3e3ff", 2)
	s.bake().cut()
	if ah:
		dead(s, x - 1, y, 3)
		dead(s, x + 8, y, 2)
	else:
		eye(s, x, y - 2, 4.5, (.6, -.3), PETROL, .45 * (1 - k), TEN)
		eye(s, x + 9, y, 3.5, (.4, .2), MOR)
		s.fl(x - 5, y - 8, x + 1, y - 10 + k * 3, "5d2e40", 2)
	cry(s, x + 5, y + 10, 4, 2 + k * 2)
	s.flat()
	s.tube([(x + 4, y + 5), (x - 7, y + 7), (x - 11, y + 2 - 2 * k)], "562636", 2.6, 1.2)
	s.tube([(x + 5, y + 5), (x + 15, y + 6), (x + 18, y + 2 - 3 * k)], "562636", 2.6, 1.2).cut()
	s.ball(x + 6, y + 2, 4.5, 3, "ff8862").cut()
	s.ball(x - 12, y + 11, 2.4, 3.4, ALTIN).cut()
	piril(s, x - 12, y + 11, 2.5 + step(f))
	return s


def taslak(f):
	"""Her altı karede bir çizer başka bir uzvu unutuyor."""
	s = Lab3(76, 78)
	ah = f == 24
	eksik = f // 6
	b = step(f) * 3
	x, y = 4 + step(f, 6, .25) * 3, -14 + b
	kalem = "4e5686"
	s.rod(0, 12, x - 1, y + 9, kalem, 2.3).cut()
	for i in range(4):
		side = 1 if i % 2 else -1
		q = side * step(f, 6, .25 if i < 2 else 0)
		if i < 2:
			pts = [(x - 2, y + 15), (side * 17, 8 + q * 5), (side * 26 + 2, -6 + q * 11)]
		else:
			pts = [(0, 12), (side * (9 + q * 6), 20 + q * 5), (side * 14, 27 + q * 4)]
		u, v = pts[-1]
		if i == eksik:
			for a, z in zip(pts, pts[1:]):
				for j in (.23, .64):
					s.fr(a[0] + j * (z[0] - a[0]), a[1] + j * (z[1] - a[1]), 2, 2, CAM)
			s.fr(u - 3, v - 3, 6, 6, "148fbb").fr(u - 2, v - 2, 4, 4, "ffffff").lamp().flat()
			continue
		s.tube(pts, kalem, 2).ball(u, v, 4 if i < 2 else 6, 3.3, KAGIT, q * .6).cut()
		s.fl(pts[1][0] - 2, pts[1][1], u - 2, v - 1, "a095be").flat()
	s.poly([(x, y + 12), (x - 16, y + 6 + 4 * step(f)), (x - 20, y + 11), (x - 13, y + 14), (x, y + 16)], LAKE).cut()
	s.ball(x, y, 14, 13, KAGIT, flatness=.84).cut()
	s.fl(x - 11, y, x + 13, y + 3, "a8b8ce").fl(x + 2, y - 12, x + 6, y + 11, "a8b8ce")
	for j in range(4):
		s.fl(x - 13 + j * 2, y + 4, x - 10 + j * 2, y + 8, "766686")
	if ah:
		dead(s, x - 4, y, 3)
		dead(s, x + 8, y - 3, 3)
	else:
		eye(s, x - 3, y - 2, 5, (.8, .3), PETROL)
		eye(s, x + 8, y - 3, 3.2, (-.1, -.2), MOR)
	cry(s, x + 3, y + 6, 3, 2.4 + abs(b))
	s.flat()
	s.rod(x - 10, y - 9, x - 20, y - 16, "f6a32b", 2.4).rod(x - 20, y - 16, x - 23, y - 18, LAKE, 2.4).cut()
	s.rod(x + 10, y + 4, x + 17, y + 8, "f6a32b", 2.3, .4).cut()
	s.fr(x + 16, y + 7, 2, 2, INK).flat()
	s.fr(x - 3, y + 13, 4, 2, BAL).lamp().flat()
	return s


def silgi(f):
	"""Kendi solunu sildikçe sağından yenisi bitiyor."""
	s = Lab3(96, 70)
	ah = f == 8
	k = (0, 3, 9, 16, 23, 20, 13, 5, 14)[f]
	y = 3 * step(f, 8)
	s.at((0, y, 0), turn3(-.26, .31, -.16 + step(f, 8) * .18))
	s.brick(0, 0, 0, 25, 13, 8, "ff7696", 3)
	s.fresh().brick(5, 0, 0, 12, 13.4, 8.4, "f4f1e4", 1)
	s.fresh().brick(10, 0, 0, 6, 13.7, 8.8, "287abb", 1)
	s.bake().cut()
	x, v, _ = s.P(11, 0, 10)
	if ah:
		dead(s, x - 3, v, 2)
		dead(s, x + 6, v - 2, 2)
	else:
		eye(s, x - 3, v - 1, 4, (-.9, .4), PETROL, .55 if f == 1 else 0, "287abb")
		eye(s, x + 6, v - 2, 3, (-.6, -.3), MOR)
	cry(s, x + 1, v + 6, 3, k / 6 + 1)
	s.flat()
	if k < 13:
		s.fl(-16, y - 7, -9, y - 2, "cc446c", 2).fl(-16, y - 2, -10, y - 8, "cc446c", 2).flat()
	a = -27 + k
	for px, py in list(s.base):
		if px - s.w / 2 < a + (py % 3) - 1:
			s.base.pop((px, py))
			s.nb.pop((px, py), None)
	s.rod(18, y + 8, 12, y + 20, "2868b8", 3).rod(12, y + 20, a, y + 10, "2868b8", 3).cut()
	p = y - 6 + 5 * step(f, 4)
	s.box(a - 5, p - 4, 10, 15, "ff7593").box(a - 5, p + 2, 10, 6, "3569ae").cut()
	s.rod(a, y + 10, a, p + 9, KAGIT, 4).ball(a + 3, p + 7, 3, 2, KAGIT).cut()
	for i in range(5):
		d = (i * 3 + f * 2) % 12
		s.ball(a - 6 - d, p - 6 + 4 * i + d * .4, 1.6, 1.2, "ff93ac" if i % 2 else KAGIT).cut()
	s.fl(a - 3, p + 9, a + 1, p + 9, "ab8c95").flat()
	s.fr(a - 4, p - 3, 5, 1, "fff0fb").lamp().flat()
	return s


def altin_kedi(f):
	"""Disket'in altı bacaklı kedisine ödül vermişler. Sahibinin haberi yok."""
	s = Lab3(96, 76)
	ah = f == 6
	y = -1 - 3 * abs(step(f))
	for i in range(6):
		a = -24 + i * 8.6
		q = math.tau * f / 6 + i * 1.1
		v = 26 - 7 * max(0, math.sin(q))
		toe = a + 1.4 * math.cos(q)
		s.fresh().chain([(a, y + 3, 1), (toe - 2, v - 7, 2), (toe, v, 0)], ALTIN, 2.3, 1.7, 1)
		s.egg(toe + 1, v, 1, 2.9, 2.6, 3, ALTIN, 1)
	s.bake().cut()
	s.tube([(-20, y), (-32, y - 6), (-33, y - 18), (-27 + 9 * step(f), y - 23)], ALTIN, 3.4, 2.4).cut()
	s.egg(-3, y, 0, 25, 12, 11, ALTIN).bake().cut()
	s.poly([(2, y - 9), (13, y - 10), (9, y + 11), (3, y + 16), (2, y + 10), (-3, y + 12)], LAKE).cut()
	x = 17 + step(f, 6, .25) * 2
	v = y - 6
	for side in (-1, 1):
		a = x + side * 10
		s.poly([(a - 5, v - 7), (a + side * 4, v - 21), (a + 5, v - 7)], ALTIN)
		s.fp([(a - 2, v - 9), (a + side * 3, v - 16), (a + 2, v - 9)], "ea6239")
	s.cut().ball(x, v, 15, 13, ALTIN).cut()
	if ah:
		dead(s, x - 4, v, 3)
		dead(s, x + 8, v, 3)
	else:
		eye(s, x - 4, v - 1, 4.8, (.7, 0), PETROL, .65 if f == 1 else 0, ALTIN)
		eye(s, x + 8, v - 1, 4, (-.5, .1), PETROL)
	for side in (-1, 1):
		s.fl(x + 2, v + 4, x + 2 + side * 3, v + 7, INK, 2)
		s.fl(x + 2 + side * 3, v + 7, x + 2 + side * 6, v + 5, INK, 2)
	s.flat()
	for side in (-1, 1):
		for i in range(2):
			s.fl(x + 10 * side, v + 3 + i * 2, x + 21 * side, v + i * 8, "954125")
	s.flat()
	s.ball(5, y + 11, 4, 4, ALTIN).cut()
	s.fe(5, y + 11, 2, 2, PETROL).flat()
	piril(s, -23 + 4 * f, y - 6, 4.5, "ffffff")
	return s


AV = {
	"alti_parmak": (parmak, 7), "portre": (portre, 7), "taslak": (taslak, 25),
	"silgi": (silgi, 9), "altin_kedi": (altin_kedi, 7),
}
cast.PAGES3.update(AV)

def dok(ad):
	kareler = [cast.render3((ad, f))[2] for f in range(cast.PAGES3[ad][1])]
	bos = Image.new("RGBA", kareler[0][0].size)
	for ek, kat in zip(("", "_n", "_e"), zip(*kareler)):
		if any(kat):
			cast.strip([im or bos for im in kat]).save(ART / (ad + ek + ".png"))
	print(ad, bos.size, len(kareler), flush=True)


# ---------------------------------------------------------------- Parkur

def kap_el(f):
	"""Müzede eserlere dokunmak yasak. Eserler için böyle bir yasak yok."""
	s = Lab3(120, 144)
	y = (16, 14, -1, -15, -11, 0, -11, -4)[f]
	x = (-4, -3, -1, 3, 1, -6, 10, 4)[f]
	ac = (.35, .49, .76, 1, .22, .08, .95, .65)[f]
	s.rod(0, 45, x, y + 7, "952443", 13, 10).cut()
	s.rod(-5, 42, x - 4, y + 13, "ce3454", 2).flat()
	s.box(-23, 42, 46, 17, ALTIN, 3).cut()
	s.box(-19, 46, 38, 9, "6d2343", 2).cut()
	s.box(x - 13, y + 10, 26, 10, KAGIT).cut()
	for i in range(5):
		d = i - 2
		t = (26, 31, 34, 32, 25)[i] * ac
		u = x + d * (6 + ac * 6) + (14 if f == 6 else 0)
		v = y - 8 - t + (5 * d if f == 6 else 0)
		s.fresh().chain([(x + d * 5, y - 7, 0), (u, v, 4), (u - d * 3 * (1 - ac), v + 14 - ac * 19, 10)], "ffe1ac", 4.3, 3.2, 1.8)
		if ac > .6:
			s.fresh().egg(u - d * 3 * (1 - ac), v + 14 - ac * 19, 12.9, 2, 2.8, 1.2, LAKE)
	s.fresh().egg(x, y, 1, 17, 17, 9, "ffe1ac")
	s.chain([(x + 11, y + 6, 3), (x + 20, y + 3, 6), (x + 30 * ac, y - 6 - ac * 7, 12)], "ffe1ac", 6, 4.8, 2)
	s.bake().cut()
	if f in (4, 5):
		s.rod(x + 12, y + 5, x - 8, y - 3, "ffe1ac", 6).cut()
		s.ball(x - 8, y - 3, 4, 3, LAKE)
	else:
		eye(s, x, y + 1, 8, (.9 if f == 6 else .3, -.9), LAKE, .84 - ac * .84, "ffe1ac", ry=7)
	s.flat()
	if f == 6:
		for i in range(3):
			s.rod(-34 + i * 6, -4 - i * 15, -20 + i * 6, -11 - i * 15, ALTIN, .9, 2.2)
		s.cut()
	for i in range(-2, 3):
		s.ball(i * 8, 50, 2.5, 3, LAKE if i else PETROL).cut()
	piril(s, 0, 50, 3 + ac, CAM)
	return s


def miknatis(f):
	s = Lab3(70, 72)
	for side, c in [(-1, "f13f49"), (1, "4582df")]:
		s.tube([(0, 20), (side * 11, 17), (side * 16, 10), (side * 16, -10)], c, 7).cut()
		s.box(side * 16 - 7, -19, 14, 11, KAGIT).cut()
		s.fr(side * 16 - 4, -14, 8, 2, INK)
		if side < 0:
			s.fr(side * 16 - 1, -17, 2, 8, INK)
		s.flat()
	s.ball(0, 18, 8, 8, ALTIN).cut()
	s.fe(0, 18, 6, 6, "542146").flat()
	for side in (-1, 1):
		u, v = side * (11 + 3 * step(f, 4)), -26 - 2 * step(f, 4, .25)
		s.fp([(u, v - 5), (u + side * 4, v), (u, v), (u + side * 2, v + 5), (u - side * 5, v - 1), (u - side, v - 1)], BAL)
	s.lamp().cut()
	piril(s, 0, 18, 5, CAM)
	return s


def cerceve(f):
	s = Lab3(108, 32)
	tablo_citasi(s, 0, 0, 46, 8)
	for x in range(-40, 41, 8):
		s.fr(x, 7, 2, 2, "fff3ae")
	s.fr(-45, -10, 90, 1, "fff3ae").lamp().flat()
	return s


def damla(f):
	s = Lab3(46, 60)
	k = step(f, 6)
	s.egg(0, 8, 0, 11 + 2 * k, 12 + k, 10, "fa3876")
	s.bone((0, 6, 0), (4 * k, -19 + k * 4, -1), "fa3876", 8, 1, 4)
	s.bake().cut()
	s.ball(-11, -13 + 5 * step(f), 2, 3, "fa3876").cut()
	s.fe(-4, 2, 2.3, 3.6, "ffe3ef").lamp().flat()
	return s


def silgi_blok(f):
	s = Lab3(94, 40)
	s.box(-43, -14, 86, 28, "fa7592", 4, 4).cut()
	s.box(-26, -14, 54, 28, KAGIT).cut()
	s.box(-20, -14, 38, 28, "3464b0").cut()
	s.text(0, -4, ["SİL", "Sİ", "S"][f], "ffffff").lamp().flat()
	return s


def firca(f):
	s = Lab3(120, 36)
	for i, c in enumerate(("175ab4", "3288eb", "25d8d5")):
		y = 5 - 5 * i
		s.tube([(-50, y), (-27, y + 1), (20, y + 1), (45 + 5 * step(f, 4, i / 3), y)], c, 4, 4)
		for j in range(3):
			s.rod(32, y + j, 47 + (i * 3 + j * 7 + f) % 9, y + j * 2 - 3, c, 1.7, .65)
	s.cut()
	for i in range(7):
		x = -46 + (25 * i + f * 8) % 77
		s.fl(x, i - 4, x + 10, i - 5, ("48aaea", "238ecc", "95ffee")[i % 3])
	s.fr(-42, -7, 83, 2, CAM).lamp().flat()
	s.ball(-36, 8 + step(f, 4), 4, 4, "2585da").cut()
	return s


def para(f, boya=False):
	"""Galeride bir YALDIZ, tuvalde bir LEKE."""
	s = Lab3(20, 20)
	s.at((0, 0, 0), turn3(f * math.pi / 4))
	c = "31ddcf" if boya else ALTIN
	s.disc3(0, 0, 0, 7, 1.8, c, .8)
	for side in (-1, 1):
		if boya:
			s.fresh().egg(0, 1, side * 2, 3.4, 3, 1, "fa3876")
			s.bone((0, 0, side * 2), (1, -5, side * 2), "fa3876", 2.3, .4)
		else:
			s.fresh().brick(0, 0, side * 1.9, 3.4, 3.4, 1, "c44239", .6, turn3(0, 0, .785))
	s.bake().cut()
	s.fr(-1, -1, 2, 2, "ffffff").lamp().flat()
	return s


PARKUR = {
	"kapan_el": (kap_el, 8), "miknatis": (miknatis, 4), "tablo_raf": (cerceve, 1),
	"boya_damla": (damla, 6), "silgi_blok": (silgi_blok, 3), "firca_izi": (firca, 4),
}
PARA = {"yaldiz": (para, 4), "leke": (partial(para, boya=True), 4)}
cast.PAGES3.update(PARKUR)
cast.PAGES3.update(PARA)


# ---------------------------------------------------------------- BAŞYAPIT_son_FINAL(3).png

def pabuc(s, x, y, a, c):
	"""Yumruk atacakken ayakkabısı çıkıyor."""
	ca, sa = math.cos(a), math.sin(a)

	def p(u, v):
		return x + u * ca - v * sa, y + u * sa + v * ca

	s.rod(*p(0, -5), *p(0, 3), c, 7, 8)
	s.rod(*p(0, 2), *p(14, 3), c, 7.5, 6).cut()
	s.rod(*p(-5, 9), *p(17, 9), "412548", 2).cut()
	s.ball(*p(6, -2), 3, 3, ALTIN).cut()


def palet(s, x, y, f):
	s.ball(x, y, 21, 16, "db8841", -.4, .6).cut()
	for i, c in enumerate((LAKE, ALTIN, PETROL, "416cdc", MOR)):
		a = 2.9 + i * .76
		s.ball(x + 16 * math.cos(a), y + 11 * math.sin(a), 4, 3, c)
	s.flat()
	eye(s, x + 3, y + 2, 6, (step(f, 7), .4), MOR)
	s.flat()
	s.tube([(x + 9, y + 15), (x + 3, y + 21), (x - 6, y + 16)], TEN, 4).cut()


def ayak_fircasi(s, x, y, a, yuk):
	"""Fırçayı ayak başparmağıyla tutuyor."""
	dx, dy = math.cos(a), math.sin(a)

	def p(u, v=0):
		return x + dx * u - dy * v, y + dy * u + dx * v

	s.rod(*p(-18), *p(21), "994536", 3, 5).cut()
	s.rod(*p(11), *p(23), ALTIN, 6).cut()
	s.poly([p(22, -7), p(33, -9), p(48, -5), p(42, -1), p(47, 2), p(35, 9), p(22, 6)], "4c2038").cut()
	c = "ff6524" if yuk else "f82a72"
	s.tube([p(35, -6), p(43, -4), p(39, 4), p(34, 6)], c, 4, 3).cut()
	s.ball(x, y, 10, 10, TEN).cut()
	for i in range(4):
		s.ball(*p(-6 + i * 4, -4 + i % 2), 3, 5, TEN, a)
	s.ball(*p(8, 4), 5, 5, TEN).cut()
	s.fe(*p(9, 3), 3, 2, LAKE).flat()
	piril(s, *p(41, -5), 4, BAL if yuk else "ffc8dc")


def basyapit(f):
	"""0–3 poz, 4–8 imza, 9–11 öfke, 12–13 tuvale geri sokulma."""
	s = Lab3(240, 202, "76e0ff", .42)
	of = 9 <= f <= 11
	ah = f >= 12
	q = step(f, 4)
	x, y, kol, uc, a, sol = (
		(-6, -3, 58, 7, -1.1, 23), (-5, -7, 59, 1, -1.2, 19),
		(-6, -5, 58, 3, -1.1, 21), (-8, 0, 56, 9, -1, 27),
		(-13, 2, 42, -10, -1.8, 30), (-18, 5, 36, -26, -1.67, 35),
		(8, -4, 59, -14, -.45, 20), (13, 1, 65, 2, .1, 13),
		(2, 4, 60, 15, .44, 19), (-7, -7, 59, -20, -1.06, 8),
		(-4, -10, 65, -29, -1.25, 0), (-7, -7, 59, -22, -1.4, 4),
		(-16, 8, 39, 37, .9, 51), (-10, 3, 50, 25, 1.15, 42)
	)[f]
	ceket = "ae1946" if of else "147b86"
	renk = "fc6756" if of else "ffb587"
	# Arka duvarda sanata tutunmaya çalışan bir tek çıta kaldı.
	tablo_citasi(s, x, y, 47, 51)
	for side in (-1, 1):
		for i in range(-3, 4):
			s.ball(x + side * 47, y + i * 12, 2.5, 4.5, "ffdb51")
		s.rod(x + side * 35, y - 51, x + side * 45, y - 61, ALTIN, 3, 5)
	s.cut()
	if f in (6, 7, 8):
		# Islak boyada elin bir önceki konumu okunur.
		yay = [(13, -69), (48, -67), (86, -57), (102, -36), (107, 7), (102, 36)]
		s.tube(yay[f - 6:f - 2], "db1b62", 1, 8).cut()
		for u, v in yay[f - 6:f - 3]:
			s.rod(u + 8, v - 10, u + 13, v - 6, "ff609c", 1, 2.8)
		s.cut()
	if of:
		for i in range(4):
			u, v = -60 + 33 * i, -69 - 6 * step(f + i, 3)
			s.tube([(u, v + 15), (u + 3, v), (u - 2, v - 9 - i)], "fe462d", 6, 1.2)
			s.ball(u + 7, v - 12, 2.7, 3.5, "ffa52c")
		s.cut()
	# Sol kulağından bir de diz çıkmış.
	s.tube([(x - 18, y), (x - 55, y - 7), (x - 66, y - 35 - 6 * q)], ceket, 10, 7).cut()
	pabuc(s, x - 67, y - 40 - 6 * q, -2.65 + .29 * q, LAKE)
	s.rod(x - 71, y - 31 - 6 * q, x - 59, y - 35 - 6 * q, KAGIT, 2).cut()
	for side in (-1, 1):
		u, v = x + side * 25, 77 - 7 * max(0, side * q)
		s.tube([(x + side * 10, y + 30), (x + 33 * side + q * 4, 57), (u, v)], MOR, 11, 6).cut()
		if side == 1:
			pabuc(s, u, v + 3, -.14, LAKE)
		else:
			s.ball(u, v + 4, 11, 8, KAGIT)
			for j in range(-2, 3):
				s.rod(u + j * 4, v + 7, u + j * 7 + 2 * q, v + 15 - abs(j) * 2, KAGIT, 3.5, 2.8)
			s.cut()
	s.egg(x, y + 23, 0, 35, 34, 18, ceket)
	s.fresh().brick(x, y + 39, 16, 21, 8, 4, "ffde91", 3).bake().cut()
	s.text(x, y + 35, "SON(3)", "702338").flat()
	for i in (-1, 1):
		s.ball(x + i * 18, y + 39, 1.5, 1.5, ALTIN)
	s.flat()
	s.tube([(x - 20, y + 18), (x - 41, y + 40), (-66, sol + 10)], ceket, 12, 8).cut()
	palet(s, -71 + q * 4, sol, f)
	s.tube([(x + 22, y + 20), (x + 42, y + 29 + q * 6), (kol, uc)], ceket, 11, 7).cut()
	# Dantel yaka
	for i in range(-4, 5):
		s.ball(x + i * 8, y + 19 - 1.05 * i * i, 8, 9, KAGIT)
	s.cut()
	hx, hy = x + (4 if not ah else -4), y - 14
	# Saç diye mürekkep sıkmış.
	for i in range(7):
		a0 = math.pi * (.83 + i * .21)
		s.ball(hx + 31 * math.cos(a0), hy + 26 * math.sin(a0), 12, 15, "482857")
	s.cut()
	s.fresh().egg(hx, hy, 0, 32, 32, 25, renk)
	s.egg(hx + 3, hy + 14, 5, 30, 20, 22, renk, 6).bake().cut()
	# Ressam beresi. Tüy niyetine bir el daha takmış.
	s.ball(hx - 4, hy - 30, 37, 13, ceket, -.19)
	s.ball(hx + 21, hy - 37, 19, 12, ceket, -.3).cut()
	s.rod(hx - 24, hy - 23, hx + 26, hy - 30, ALTIN, 3).cut()
	s.rod(hx - 9, hy - 39, hx - 9, hy - 51, renk, 5, 8)
	s.ball(hx - 9, hy - 49, 10, 8, renk)
	for j in range(5):
		s.rod(hx - 17 + j * 4, hy - 50, hx - 27 + j * 8 + 3 * q, hy - 62 + abs(j - 2) * 3, renk, 3, 2.5)
	s.cut()
	s.rod(hx - 17, hy - 41, hx, hy - 43, ALTIN, 2.2).cut()
	piril(s, hx - 8, hy - 42, 4, CAM)
	for i, (du, dv, r) in enumerate(((-11, -4, 11), (10, -12, 8), (22, 0, 7))):
		u, v = hx + du, hy + dv
		if ah:
			dead(s, u, v, r * .64)
		else:
			eye(s, u, v, r, ((.8, -.8, .45)[i], -.4 + .3 * q), LAKE if of else PETROL, .4 if f == 2 else 0, renk)
		if of:
			d = 5 if i == 0 else -5
			s.fl(u - r, v - r - d, u + r, v - r + d, INK, 4)
			s.flat().fr(u - 2, v - 2, 4, 4, "fff48d").lamp()
	s.flat()
	if ah:
		cry(s, hx, hy + 20, 9, 9)
	else:
		maw(s, hx + 4, hy + 20, 22, 11 if of else 6 + q, 3, 4, True, LAKE)
	s.flat()
	for side in (-1, 1):
		u = hx + 4
		v = hy + 7
		s.tube([(u, v), (u + side * 17, v + 5), (u + side * 31, v - 4 - 4 * q)], "53234b", 4.6, 2).cut()
	s.ball(hx + 6, hy + 1, 10, 9, "ff6359").cut()
	if ah:
		for i in range(3):
			u, v = hx - 27 - i * 7, hy - 10 + i * 3 - (f - 12) * 8
			s.ball(u, v, 2, 4, "81d0ff", -.7)
		s.cut()
	if of:
		s.tube([(hx + 5, hy + 22), (hx + 13, hy + 29), (hx + 17 + 6 * q, hy + 38)], "f04468", 5, 4).cut()
		s.fl(hx + 6, hy + 23, hx + 11, hy + 30, "a5234c").flat()
	ayak_fircasi(s, kol, uc, a, of)
	return s


BOSS = {"basyapit": (basyapit, 14)}
cast.PAGES3.update(BOSS)


if __name__ == "__main__":
	GRUP = {"av": AV, "parkur": PARKUR, "para": PARA, "boss": BOSS}
	for ad in sys.argv[1:] or GRUP:
		for tek in GRUP.get(ad, [ad]):
			dok(tek)
