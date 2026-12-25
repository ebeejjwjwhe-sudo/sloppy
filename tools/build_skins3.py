"""Avcı'nın bedava gardırobu. python -X utf8 tools/build_skins3.py [kimlik ...]
Her satırda aynı 26 poz var. Altı satırın saati ayrı, merdivende bekleyince de çalışır.
--prova yalnız inceleme kâğıdı basar, oyun dosyalarını değiştirmez.
"""
from functools import lru_cache
from math import sin, cos, pi, tau
from pathlib import Path
from types import FunctionType
import argparse

from PIL import Image
import build_cast3 as cast
from build_cast3 import Lab3, INK, mix, rgb, strip, stack


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/sprites/w3/avci"
PROOF = ROOT / "teslim"
PHASES = 6
PAPER, GOLD, WHITE, NIGHT = "fff2cf", "ffbb38", "fffaff", "292039"
# Kasa, metal, astar, biye, göz. Sürgü ve yüz yarıkları asıl Disket'ten gelir.
COLORS = {
	"fis": ("78a7bc", "c3d7db", "35557e", "f54977", "77ffdf"),
	"kedi": ("f78c30", "ffd187", "c75528", "299baa", "8dffbd"),
	"modem": ("42cbb0", "74ebca", "57429e", "e9fb70", "ecff76"),
	"cay": ("bb3b39", "eed5a8", "882340", "ffb628", "ffad27"),
	"zip": ("78b642", "badb5d", "36674a", "fa5984", "ffed6f"),
	"posta": ("7394df", "e7def2", "4c55a2", "f4514b", "ffae42"),
	"fare": ("bb9ae6", "ffe3f6", "7554ae", "ff75bc", "f866a7"),
	"saksi": ("ec6a38", "ffc675", "427e49", "a4ec58", "def86c"),
	"goz": ("445578", "60789a", "2e3958", "21ecff", "58fffd"),
	"dosya": ("ffb534", "ffdf72", "d05136", "ec4536", "ff935a"),
	"balik": ("46bcf1", "94edf1", "3268be", "fa9060", "fff684"),
	"imza": ("7338b0", "ab70dd", "432875", "ffca5b", "ff99f8"),
	# Marketten dönen eşofmanlı ve Baki'nin beş formu (W3Forms). Aynı çocuk, başka dallar.
	"geri": ("3c4560", "d5deee", "252a40", "2fd3bd", "7fe8ff"),
	"geri_istif": ("d8962a", "fff0c4", "7a4518", "ffe27a", "fff27a"),
	"geri_hinc": ("b52c2a", "eec0ac", "31141f", "ff7a3a", "ffb04a"),
	"geri_uyku": ("7c69d2", "e6deff", "3f3580", "b8c8ff", "cfe0ff"),
	"geri_kibir": ("efe8f6", "fffaf2", "9c2450", "ff9ad8", "ff7ac8"),
	"geri_obur": ("5da53e", "e6f5bc", "2a5230", "e0486a", "e4ff5a"),
}


def front(s, x, y, lean, look, reach, drop, flap, legs3, back=1., squint=0., eyes="ffb52e"):
	"""Mevcut adımın dizlerini ve sürgüsünü bir kere dök. Kostüm ayaklara değmez."""
	for i, leg in enumerate(legs3):
		cast.bacak(s, *leg, back=i == 0).bake(shade=False).cut()
	shield = cast.disket_kare(Lab3(112, 104), x, y, lean, squint=squint, eyes=eyes)
	return s, shield, x, y, lean, reach, drop, flap, legs3


def rear(s, angle, ground):
	# Tırmanışta ilk katman yalnız bacaklar. El ve sırtı kostüm belirliyor.
	class Ankles(Lab3):
		def cut(self, *args):
			super().cut(*args)
			if not hasattr(self, "legs"):
				self.legs = Lab3(112, 104)
				overlay(self.legs, self)
			return self
	pair = cast._ladder(Ankles(112, 104), angle, ground)
	k = 5 * sin(angle)
	return pair.legs, None, 0, 8, 0, 0, 0, angle, [(0, 0, -6, 44 + k), (0, 0, 6, 44 - k)]


# Aynı poz tarifini başka bir tuvalde çalıştır. Asıl üreticinin değişkenlerine yazma.
pose = lru_cache(None)(FunctionType(cast.disket.__code__, dict(vars(cast), _disket=front, _ladder=rear)))


def overlay(dst, src, palette=None, lamp=None):
	for spot, (color, edge) in src.base.items():
		if spot in src.em:
			if lamp:
				color = rgb(lamp) if color != rgb("fff4c0") else rgb(WHITE)
			dst.em[spot] = color
		elif palette:
			color = palette.get(color, color)
		dst.base[spot] = color, edge
	dst.nb.update(src.nb)


def paint(*pairs):
	return {a: b for old, new in pairs for a, b in zip(cast.ramp(old), cast.ramp(new))}


class Pin:
	"""Parçaları Disket'e iğneler. Sıfır noktası gövdenin ortası."""
	def __init__(self, s, x=0, y=0, roll=0):
		self.s, self.x, self.y, self.roll = s, x, y, roll
		self.c, self.d = cos(roll), sin(roll)

	def pt(self, x, y):
		return self.x + x*self.c - y*self.d, self.y + y*self.c + x*self.d

	def p(self, c, *points, bevel=1.3):
		self.s.poly([self.pt(*q) for q in points], c, bevel)
		return self

	def b(self, x, y, w, h, c, bevel=1.3):
		if not self.roll:
			self.s.box(*self.pt(x, y), w, h, c, bevel)
			return self
		return self.p(c, (x,y), (x+w,y), (x+w,y+h), (x,y+h), bevel=bevel)

	def e(self, x, y, rx, ry, c, a=0):
		self.s.ball(*self.pt(x,y), rx, ry, c, a+self.roll)
		return self

	def r(self, x, y, u, v, c, w=1.2, end=None):
		self.s.rod(*self.pt(x,y), *self.pt(u,v), c, w, end)
		return self

	def line(self, x, y, u, v, c, w=1):
		self.s.fl(*self.pt(x,y), *self.pt(u,v), c, w)
		return self

	def dot(self, x, y, rx, ry, c):
		self.s.fe(*self.pt(x,y), rx, ry, c)
		return self

	def tube(self, c, w, *points, end=None):
		self.s.tube([self.pt(*v) for v in points], c, w, end)
		return self

	def cut(self):
		self.s.cut()
		return self

	def flat(self):
		self.s.flat()
		return self

	def shine(self):
		self.s.lamp().flat()
		return self


def pupil(d, x, y, size, k, hue):
	d.e(x, y, size, size, PAPER).cut()
	d.dot(x+k, y, size*.67, size*.72, hue).dot(x+k+.4, y, size*.43, size*.56, INK)
	d.dot(x+k-1, y-1.5, 1, 1, WHITE).flat()


def arms(s, a, base, trim):
	for side in (-1, 1):
		x, y = side * 15, -17 - side * sin(a) * 5
		s.rod(side*17, -2, x, y+2, base, 2.5).cut()
		s.rod(x-2, y+4, x+2, y+4, trim, 1.7).ball(x,y,4.3,4,PAPER).cut()


def coat(d, name, back, reach, drop, a):
	"""Sırttaki parçalar. Uçlar koşarken havalanır, düşüşte yukarı savrulur."""
	base, metal, lining, trim, eye = COLORS[name]
	if back:
		wave = round(2*sin(a))
		d.b(-16,-17,32,34,base,2).cut()
		d.p(lining, (-16,-12),(15,-12),(18+wave,15),(12+wave,12),(9+wave,23),
			(1+wave,18),(-7+wave,24),(-12+wave,16),(-18+wave,19)).cut()
		d.r(-15,-11,0,-8,trim).r(0,-8,15,-11,trim).cut()
		x, y = wave, 4
	else:
		x = -12 - reach * .5
		y = min(10, drop*.36-6) + 2*sin(a)
		d.p(lining, (-5,-14),(x-5,y-7),(x-9,y+5),(x+4,y+11),(-6,14)).cut()
		if name == "geri_kibir":  # Başının arkasında CD hale
			d.e(-1,-17,24,24,"bfeaff").cut().e(-1,-17,20,20,"ffd0ee").cut().e(-1,-17,15,15,"fff4b8").cut()
	t = Pin(d.s, *d.pt(x,y), 0 if back else .15*sin(a))
	if name.startswith("geri"):
		pack(t, name, a)
	elif name == "fis":
		t.b(-9,-10,18,22,PAPER).cut()
		for j in range(-7,9,3):
			t.line(-5,j,5-(j%4),j,INK)
		t.line(-4,8,6,8,trim,2).flat()
		for j in range(-2,3):
			t.p(PAPER,(j*3-2,11),(j*3+1,14),(j*3+2,11)).flat()
	elif name == "kedi":
		for i in range(3):
			u = -9+9*i if back else -7+7*i
			v = 6+3*sin(a+i)
			t.r(u,-6,u-2,v,base,3.6).e(u-2,v,4,3.2,PAPER).cut()
			t.line(u-3,v+1,u-3,v+2,lining).line(u-1,v+1,u-1,v+2,lining).flat()
		t.tube(lining,2.8,(-6,-2),(-12,2),(-14,-8),(-10,-11),end=2).cut().e(-10,-11,3,3,PAPER).cut()
	elif name == "modem":
		t.e(0,0,12,12,lining).cut()
		for i in range(26):
			f = i*.4
			t.e(cos(f)*f*.94,sin(f)*f*.94,1.65,1.65,metal)
		t.cut().dot(-3,-7,2,1,WHITE).dot(-7,-4,1,1,WHITE).flat()
	elif name == "cay":
		t.e(0,10,12,3,PAPER).cut()
		t.p(PAPER,(-9,-12),(9,-12),(5,-2),(8,9),(-8,9),(-5,-2)).cut()
		t.p("d5421e",(-6,-8),(6,-8),(3,-2),(6,7),(-6,7),(-3,-2)).flat()
		t.e(0,-8,6,2,lining).r(-3,0,-4,4,WHITE,.9).flat()
	elif name == "zip":
		for j in range(-10,10,4):
			t.b(-5 if j%8==2 else -1,j,7,3,GOLD)
		t.cut().b(-6,-10,12,8,GOLD).cut().b(-3,-8,6,3,INK).flat()
		t.r(-3,-4,-9,4,trim,2.7).cut().e(-10,6,4,4,trim).cut().dot(-10,6,2,2,NIGHT).flat()
	elif name == "posta":
		for i in range(3):
			t.e(-10,-6+i*5,8-i,2.8,metal,.36).cut()
		t.b(-12,-8,24,17,PAPER).cut()
		t.line(-11,-6,0,2,lining,2).line(0,2,11,-6,lining,2).flat().e(1,2,3,3,trim).cut()
	elif name == "fare":
		t.tube(trim,1.9,(9,0),(2,10),(-9,7),(-12,-3),(-6,-7),(-2,-6)).cut()
		t.b(-6,-11,9,9,trim).cut().b(3,-10,7,7,"cad5ed").cut()
		t.dot(6,-8,1,1,INK).dot(6,-5,1,1,INK).flat()
	elif name == "saksi":
		for i in (-1,1):
			t.e(6*i,1,5,13,lining,-i*.45).cut().r(0,10,i*9,-7,trim,1).flat()
	elif name == "goz":
		t.e(0,0,11,11,base).cut().e(0,0,8,8,INK).cut()
		t.e(0,0,6,6,"5057ca").cut().dot(-2,-2,2,2,trim).shine()
		for i in range(6):
			r = i*pi/3
			t.line(7*cos(r),7*sin(r),10*cos(r+.26),10*sin(r+.26),metal).flat()
	elif name == "dosya":
		for i, c in enumerate((trim, PAPER, base)):
			t.b(-11,-11+i*4,21,13,c).cut()
		t.b(-8,-1,7,3,PAPER).flat()
	elif name == "balik":
		t.p(base, (10,0),(-10,-13),(-8,0),(-11,12)).cut()
		t.r(-7,-8,6,0,metal).r(-7,8,6,0,metal).flat()
		t.r(-10,-12,-8,0,trim,1.5).r(-8,0,-11,11,trim,1.5).cut()
	else:
		for j in (-1,0,1):
			t.tube(base,3.5,(j*5,-9),(j*8,3),(j*9+3*sin(a+j),11),(j*9-2,14),end=1.5).cut()
			t.e(j*8,3,1.6,1.6,trim).flat()


def pack(t, name, a):
	"""Eşofmanlının sırtı: market poşeti. Her dalda poşetin içi başka."""
	base, metal, lining, trim, eye = COLORS[name]
	if name == "geri_istif":
		for x, y, c in ((-5,5,"8a5a3a"),(5,6,"a8693c"),(0,-4,"b87a44")):
			t.b(x-6,y-5,12,10,c).cut().b(x-1,y-5,2,10,GOLD).flat()
		t.e(-3,-11,3,2,GOLD).e(3,-11,3,2,GOLD).cut()
	elif name == "geri_hinc":
		for i in (-1,0,1):
			t.tube(lining,2.2,(i*4,-8),(i*7,2),(i*8+3*sin(a+i),12),end=.8).cut()
		t.e(0,-2,7,7,lining).cut().e(0,-2,4,4,trim).dot(0,-2,1.5,1.5,WHITE).shine()
	elif name == "geri_uyku":
		t.p("f4f0ff",(-11,-9),(0,-7),(11,-10),(9,0),(12,10),(0,8),(-11,11),(-9,1)).cut()
		t.line(-6,-2,-2,-2,lining).line(2,-2,6,-2,lining).line(-2,4,2,4,lining).flat()
	elif name == "geri_kibir":
		sway = 3*sin(a)
		t.p(lining,(-9,-14),(9,-14),(12+sway,16),(5+sway,13),(0+sway,18),(-6+sway,13),(-13+sway,16)).cut()
		t.p(GOLD,(0,-7),(2,-2),(7,-2),(3,1),(5,6),(0,3),(-5,6),(-3,1),(-7,-2),(-2,-2)).flat()
	else:
		fat = name == "geri_obur"
		w = 12 if fat else 9
		t.r(-4,-13,-3,-6,WHITE,1.2).r(4,-13,3,-6,WHITE,1.2).cut()
		if fat:
			t.b(-9,-14,6,10,"d5421e").e(5,-9,5,5,"e8b06a").cut()
		else:
			t.b(-5,-12,7,8,"d5421e").cut().line(-4,-9,1,-9,PAPER,2).flat()
		t.p(PAPER,(-w,-7),(w,-7),(w+2,8),(w-3,13),(-w+3,13),(-w-2,8)).cut()
		t.e(0,2,4,4,trim).dot(0,2,2,2,PAPER).flat()


def returner(d, name, back, k, q):
	"""Diken saç, fermuarlı yaka, kol şeridi. Formlar saçı ve huyu değiştirir."""
	base, metal, lining, trim, eye = COLORS[name]
	kind = name[5:]
	hair = {"": "20202c", "istif": "fff2cf", "hinc": "1c1018", "uyku": "4a3f92", "kibir": "ffd6ee", "obur": "1f3a24"}[kind]
	shine = {"": "566080", "istif": "ffd35a", "hinc": "ff5a30", "uyku": "9c90f0", "kibir": "ffffff", "obur": "7cc85a"}[kind]
	# Saç: geriye taranmış dikenler, uçları soluk soluğa oynar.
	tall = {"hinc": 8, "istif": -3, "uyku": -4}.get(kind, 0)
	sweep = -8 if kind == "istif" else -4
	d.e(-1,-15,18,7,hair).cut()
	for i, (x, h) in enumerate(((12,8),(5,13),(-3,15),(-10,12),(-16,5))):
		tip = k*1.3*(1 if i%2 else -1)
		d.p(hair,(x-7,-14),(x-3+sweep*.6,-19-h*.55-tall*.5),(x+sweep+tip,-19-h-tall),(x+4,-20-h*.3),(x+7,-14)).cut()
		d.line(x-1+sweep*.4,-20-h*.4,x+sweep*.8+tip,-18-h-tall,shine)
	d.flat()
	if not back:
		if kind != "istif":
			d.p(hair,(9,-15),(18,-15),(16,-6+k)).cut().p(hair,(1,-15),(10,-15),(8,-8+k)).cut().p(hair,(-8,-15),(2,-15),(-1,-10+k)).cut()
		# Yaka, fermuar, şerit
		d.p(base,(-17,6),(-8,9),(2,12),(12,9),(18,5),(18,17),(-17,17)).cut()
		d.p(lining,(-4,10),(2,16),(9,10),(2,12)).flat()
		d.line(2,12,2,17,metal,1).line(-15,8,-15,16,trim,2).line(-12,9,-12,16,PAPER,1).flat()
	else:
		d.r(-15,-9,-15,13,trim,1.4).r(15,-9,15,13,trim,1.4).cut()
	if kind == "istif":
		d.e(-13,-15,4,4,GOLD).e(-6,-16,4,4,GOLD).cut()
		if not back:
			for i in range(5):
				d.e(-9+i*5,9+(i%2)*2,2.8,2.8,GOLD).cut()
			d.r(1,13,1,17,GOLD,1).e(1,18,2.4,2.4,"ff5a7a").cut()
	elif kind == "hinc":
		for u in (-1,1):
			d.tube(lining,3.6,(u*13,-16),(u*20,-24),(u*17,-34-k),end=.8).cut()
			d.line(u*18,-26,u*18,-31,trim).shine()
		if not back:
			d.r(-17,-8,17,-13,PAPER,1.8).cut().r(-16,-4,-6,-6,PAPER,1.3).cut()
			d.line(-10,-10,-7,-8,trim,2).flat()
	elif kind == "uyku":
		d.tube("5a6ad8",9,(-9,-20),(2,-28),(14,-28),(23,-17+2*k),end=2).cut()
		d.r(-18,-16,17,-17,"f4f0ff",3).cut().e(24,-14+2*k,4,4,"f4f0ff").cut()
		if not back:
			for i in range(2):
				x, y, w = 22+i*6+k, -28-i*8+q, 4-i
				d.line(x,y,x+w,y,eye,1).line(x+w,y,x,y+w,eye,1).line(x,y+w,x+w,y+w,eye,1)
			d.shine()
	elif kind == "kibir":
		d.p(GOLD,(-11,-21),(-14,-33),(-6,-27),(0,-37+k),(6,-27),(14,-33),(11,-21)).cut()
		d.e(0,-37+k,2.2,2.2,"ff5a8a").cut()
		if not back:
			d.p(PAPER,(-12,7),(-4,8),(-6,14)).p(PAPER,(16,6),(8,8),(10,14)).cut().e(2,10,3,3,"ff5a8a").cut()
	elif kind == "obur" and not back:
		gape = 5+2*k
		d.e(4,8,13,gape,INK).cut()
		for i in range(5):
			x = -5+i*4.5
			d.p(PAPER,(x-2,8-gape+1),(x+2,8-gape+1),(x,8-gape+5)).flat()
		d.e(6,9+gape*.4,6,2.4,"e8607e").flat()
		d.p(PAPER,(-9,14),(14,14),(9,21),(-4,21)).cut().line(-2,17,8,17,"e0486a",1).flat()


def head(d, name, back, a):
	"""Kafasına geçirdiği neyse, içinden de o çıkıyor."""
	base, metal, lining, trim, eye = COLORS[name]
	k, q = sin(a), cos(a)
	if name.startswith("geri"):
		returner(d, name, back, k, q)
	elif name == "fis":
		h = round(k*5)-36
		d.p(PAPER,(-10,-18),(-11,h),(-6,h+2),(0,h-1),(6,h+1),(10,h-1),(11,-17)).cut()
		for i in range(3):
			d.line(-7,h+4+i*3,6-i*2,h+4+i*3,lining if i else trim,1 if i else 2)
		d.line(10,h+1,13,h+5,metal,2)
		for j in range(h+4,-20,4):
			d.dot(-9,j,1,1,lining)
		d.flat().b(-18,-21,37,10,metal,2).cut().b(-11,-18,21,4,NIGHT).flat()
		d.dot(14,-16,1.5,1.5,eye).shine()
		if not back:
			d.b(-15,-8,5,20,lining).cut()
			for i,c in enumerate(("00e2e2",trim,GOLD)):
				d.b(-14,-5+i*5,3,4,c).flat()
			d.b(-6,7,20,8,PAPER).cut()
			for i in (0,2,3,6,8,11,13,14):
				d.line(-4+i,8,-4+i,13,NIGHT)
			d.flat()
	elif name == "kedi":
		for u in (-1,1):
			y = -32 + k*3*u
			d.p(base,(u*4,-16),(u*15,y),(u*18,-9)).cut()
			d.p("ff9997",(u*10,-16),(u*14,y+6),(u*15,-13)).flat()
		d.e(0,-16,17,7,base).cut()
		d.e(-13,-13,3,3,trim).cut().e(-13,-10,2,2,GOLD).flat()
		if not back:
			d.r(-14,6,-15,13,base,3).cut().e(-15,13,3.5,3,PAPER).cut()
		for j in range(-1,2):
			d.r(j*6,-21,j*5,-16+2*(j==0),lining,1.8,.5)
		d.flat()
		if not back:
			d.e(2,6,6,5,PAPER).e(11,6,6,5,PAPER).cut().e(7,3,3,2,lining).cut()
			for u in (-1,1):
				d.line(7+u*7,5,6+u*16,3,INK).line(7+u*6,7,6+u*15,9,INK)
			d.flat()
	elif name == "modem":
		for i in (-1,1):
			x, y = i*10+2*k, -34+3*i*q
			d.r(i*10,-14,x,y,base,2.8,2).cut()
			pupil(d,x,y,6,k*1.6,lining)
		d.b(-16,-18,33,8,metal).cut().b(-11,-16,22,4,INK).flat()
		for i in range(5):
			d.dot(-8+i*4,-14,1.1,1,eye if i<3+k*2 else base).shine()
		if not back:
			d.b(-5,6,19,9,lining).cut()
			for i in range(4):
				d.b(-3+i*4,8,2,4,trim).flat()
	elif name == "cay":
		for u in (-1,1):
			w = sin(a+u)*2.5
			d.tube(PAPER,2.2,(u*5,-28),(u*5+w,-33),(u*4-w,-37),(u*6+w,-41+q*2),end=.9).flat()
		d.tube(trim,2.3,(-9,-22),(-19,-24),(-21,-17),(-12,-13)).cut()
		d.tube(base,4,(8,-16),(17,-19),(22,-27),(26,-27),end=2).cut()
		d.e(0,-18,14,10,base).cut().e(0,-26,10,3,trim).cut().e(0,-30,3,2,NIGHT).cut()
		d.r(-15,-10,16,-10,trim,2).cut()
		if not back:
			d.e(6,9,12,5,base).cut().r(-5,10,15,10,trim,1).flat()
	elif name == "zip":
		d.p(lining,(-17,-9),(-20,-22),(-9,-19),(-7,-28),(0,-20),(8,-23),(14,-14)).cut()
		d.b(-14,-20,38,10,base,2).cut().e(22,-16,6,6,base).cut().dot(23,-18,1.5,1.5,INK).flat()
		pupil(d,4,-22,6,k,trim)
		for i in range(6):
			x = -5+i*5
			d.p(PAPER,(x,-11),(x+4,-11),(x+2,-7.5)).cut()
		if not back:
			d.tube(trim,2.6,(8,10),(17,12),(23,11+k*3),(27,8+k*4),end=1.6).cut()
			d.p(base,(-13,5),(1,11),(20,8),(20,13),(-13,18)).cut()
			d.b(-14,-5,6,12,GOLD).cut().b(-12,0,2,5,INK).flat()
	elif name == "posta":
		d.e(-2,-19,12,11,metal).cut()
		d.p(GOLD,(3,-21),(31,-16),(28,-11),(4,-10)).cut()
		d.e(16,-12,13,4+k*2,"ef7d39").cut().line(5,-15,28,-15,INK).flat()
		pupil(d,1,-20,5,1,lining)
		d.p(lining,(-15,-26),(-6,-33),(6,-31),(11,-26)).cut().r(-11,-26,14,-26,trim,2).cut()
		if not back:
			d.p(PAPER,(-12,4),(6,10),(17,2),(14,12),(4,17),(-13,11)).cut()
			for i,c in enumerate((lining,trim,lining,trim)):
				d.r(i*5-11,7+i,i*5-9,10+i,c,1.5).flat()
	elif name == "fare":
		for i in (-1,1):
			r = i*(.3+k*.18)
			x = i*(10+k*2)
			d.e(x,-27,7,14,metal,r).cut().e(x,-28,3,9,trim,r).flat()
		d.e(0,-15,15,6,metal).cut().e(1,-17,3,6,NIGHT).cut()
		for j in range(3):
			d.line(0,-20+j*3,2,-20+j*3,base).flat()
		if not back:
			d.e(6,5,10,5,base).cut().e(7,4,3,2,trim).cut()
			for i in (3,8):
				d.b(i,8,4,7,PAPER).cut()
	elif name == "saksi":
		d.r(0,-14,-4*k,-27,lining,3).cut()
		d.e(-11,-21,11,5,trim,.5).e(11,-21,10,5,lining,-.6).cut()
		x = -3*k
		d.e(x,-30,13,11,"ed3865").cut()
		y = -32-4*(k+1)
		d.p(INK,(x-6,-29),(x+13,y),(x+13,-25)).flat()
		for i in range(3):
			d.p(PAPER,(x+i*4,-28+i*(y+29)/3),(x+4+i*4,-28+(i+1)*(y+29)/3),(x+1+i*4,-25+i*(y+29)/3)).flat()
		d.dot(x-6,-34,2,2,PAPER).dot(x-8,-29,1.4,1.4,PAPER).flat()
		for j in (3,8):
			d.p(PAPER,(x+j,-25),(x+j+4,-25),(x+j+2,-29)).flat()
		d.b(-18,-17,36,7,base).cut()
		if not back:
			d.p(base,(-15,5),(16,5),(12,17),(-10,17)).cut()
			d.r(-14,6,15,6,metal,2).cut()
	elif name == "goz":
		d.r(0,-14,k*6,-29,base,4).cut()
		d.r(-17,-14,-20,-6,base,3).cut().r(-20,-6,-18,6,trim,1.7).cut()
		x = 7*k
		d.b(x-16,-36,32,17,base,3).cut().e(x,-28,12,12,metal).cut()
		d.e(x,-28,10,10,INK).cut().e(x,-28,8,8,"146bc0").cut()
		d.dot(x+3*k,-28,4.5,5,INK).dot(x+3*k-2,-31,2,2,WHITE).dot(x+14,-31,2,2,"ff4155").shine()
		d.b(-18,-17,36,7,base).cut().r(-12,-14,12,-14,trim,1).flat()
		if not back:
			d.r(-6,12,14,7,PAPER,3).cut().r(-4,8,14,12,"e5c18a",2).cut()
	elif name == "dosya":
		for i in (-1,1):
			x,y = i*19,-24+3*k*i
			d.r(i*10,-12,x,y+5,lining,3).cut()
			d.e(x,y+1,8,7,trim).cut()
			d.p(trim,(x-8,y+2),(x-9,y-6),(x-2,y-12),(x-3,y-5),(x+2,y+2)).cut()
			d.p(trim,(x+3,y+1),(x+5+q*3,y-10),(x+9,y-4),(x+8,y+3)).cut()
			d.r(x-6,y-4,x-4,y-8,"ff9964",1).flat().e(x,y+2,2,2,GOLD).flat()
			d.e(i*7,-18,4,6,PAPER).cut().dot(i*7,-20,2,3,INK).flat()
		d.p(base,(-17,-18),(-6,-18),(-2,-15),(16,-15),(16,-9),(-17,-9)).cut()
		if not back:
			d.b(-16,5,33,11,base).cut().b(-14,7,14,6,PAPER).flat()
			d.line(-12,9,-3,9,NIGHT).flat()
	elif name == "balik":
		d.p(lining,(-10,-17),(-15,-34),(0,-29),(7,-16)).cut()
		d.p(trim,(-11,-20),(-26,-29+4*k),(-23,-19),(-27,-12+3*k)).cut()
		d.e(0,-18,19,9,base).cut()
		pupil(d,9,-21,5,1,trim)
		d.r(-6,-20,0,-23,metal,1.5).flat()
		d.p(PAPER,(4,-12),(8,-12),(6,-8)).flat()
		d.dot(18,-15,2,2,NIGHT).flat()
		for i in range(2):
			d.e(23+k*3,-22-8*i-3*q,3-i,3-i,metal).cut()
		if not back:
			d.b(-8,7,23,7,lining).cut().b(-7,8,19,4,"7dffb7").flat()
			d.e(-13,4,4,10,trim,.42).cut()
	else:
		d.p(GOLD,(-14,-13),(-12,-26),(0,-42),(12,-26),(14,-13)).cut()
		d.p("e97a30",(2,-37),(11,-26),(13,-15),(3,-18)).flat()
		d.r(-9,-25,-3,-34,PAPER,1.3).flat()
		d.line(0,-39,0,-24,INK,2).dot(0,-24,3,3,INK).flat()
		d.dot(0,-24,1.5,1.5,eye).shine()
		d.r(-7,-19,7,-19,"963e3a",.9).flat()
		d.e(0,-41,2.4,2+k,base).cut()
		d.b(-17,-17,34,7,lining).cut()
		for i in (-1,1):
			d.tube(base,3.5,(i*14,-12),(i*18,1),(i*(22+k*3),5),(i*(24+k*2),-2+i*q*3),end=1.5).cut()
		if not back:
			d.p(lining,(-13,3),(6,10),(15,4),(13,13),(4,18),(-9,13)).cut()
			d.e(4,12,3,3,GOLD).cut()


def body(name, f, phase):
	legs, face, x, y, lean, reach, drop, a, feet = pose(f)
	s = Lab3(112, 104, power=.62)
	d = Pin(s, x, y, lean)
	base, metal, lining, trim, eye = COLORS[name]
	back = face is None
	coat(d,name,back,reach,drop,a)
	overlay(s,legs,paint(("3152b4",base),("26397e",lining),(cast.BOOT,lining),("43291f",lining),("8a5a44",trim)))
	cuffs(s,name,feet)
	if face:
		overlay(s,face,paint((cast.DISK,base),(cast.STEEL3,metal),(cast.CORD,trim)),eye if f<22 else None)
	head(d,name,back,tau*phase/PHASES)
	if back:
		arms(s,a,base,trim)
		d.dot(-10,-11,1.4,1.4,eye).shine()
	return s.pages()


def proof(number):
	img = Image.new("RGBA",(4*286,-(-len(COLORS)//4)*215),"#27223f")
	for i,name in enumerate(COLORS):
		x,y = i%4*286,i//4*215
		frame = Image.new("RGBA",(142,106),"#83849f")
		for j,f in enumerate((0,15)):
			sprite = body(name,f,i%6)[0]
			frame.alpha_composite(sprite,(j*68-15,0))
		img.alpha_composite(frame.resize((284,212),Image.Resampling.NEAREST),(x,y))
	img.save(PROOF / ("prova_%s.png" % number))




def knife(name, f):
	"""Sapı elde kalır. İkinci karede ağız ışıldar, üçüncüde kural mavisi yanar."""
	s = Lab3(76,40)
	d = Pin(s)
	base, metal, lining, trim, eye = COLORS[name]
	c = (metal, WHITE, "99faff")[f]
	d.r(-32,0,-10,0,lining,3).e(-32,0,3,4,trim).cut()
	for x in (-28,-24,-20,-16):
		d.r(x,-2,x+1,2,base,1.35).flat()
	if name.startswith("geri"):
		# Maket bıçağı: gövdesinde makara, ağzı bölmeli.
		d.p(c,(4,-6),(26,-6),(33,3),(4,5)).cut()
		for x in (10,16,22):
			d.line(x,-5,x-3,4,lining)
		d.flat().b(-14,-7,20,13,base,2).cut()
		d.e(-4,0,5,5,NIGHT).cut()
		for i in range(3):
			d.line(-4,0,-4+4*cos(i*2.1),4*sin(i*2.1),eye)
		d.shine()
	elif name == "fis":
		d.p(PAPER,(-11,-9),(32,0),(-11,9)).cut()
		for x in range(-6,16,4):
			d.line(x,-4+x*.18,x,4-x*.18,lining,2 if x%3 else 1)
		d.flat().b(-14,-10,6,20,trim).cut()
	elif name == "kedi":
		d.r(-11,0,29,0,PAPER,2.7,1).cut()
		for i in range(4):
			d.r(-2+6*i,0,-7+7*i,-9+i,PAPER,2,1.2).r(-2+6*i,0,-7+7*i,9-i,PAPER,2,1.2).cut()
		d.p(c,(13,-8),(32,0),(13,8)).cut().dot(20,-2,2,2,INK).flat()
	elif name == "modem":
		d.b(-12,-7,24,14,base).cut().b(2,-10,9,7,c).cut()
		for i in range(4):
			d.r(7,-5+i*3,31-3*i,-5+i*3,GOLD,1.2,.9).cut()
		d.b(-9,-4,12,7,lining).cut()
	elif name == "cay":
		d.r(-13,0,13,0,c,2.1).cut().p(c,(5,-3),(17,-9),(32,0),(17,9),(5,3)).cut().e(18,0,10,5,lining).flat()
		d.e(18,1,8,3,base).flat().e(18,0,2,2,GOLD).flat()
	elif name == "zip":
		d.p(c,(-11,-6),(30,-6),(17,4),(-11,5)).cut()
		for i in range(6):
			d.b(-9+5*i,3,3,5,GOLD).cut()
		d.b(-14,-10,7,21,trim).cut().b(-12,3,3,5,INK).flat()
	elif name == "posta":
		d.p(c,(-13,-2),(10,-13),(5,-8),(32,-5),(13,4),(12,1),(-9,9)).cut()
		d.r(-11,2,26,-5,trim,1.6,.6).flat()
		d.e(-10,0,4,5,GOLD).cut()
	elif name == "fare":
		d.p(GOLD,(-11,-11),(31,0),(-10,10)).cut()
		for x,y,r in ((-4,3,2.6),(2,-4,2),(12,0,2.2)):
			d.dot(x,y,r,r,"ba6322").flat()
		d.e(-13,0,3,10,c).cut()
	elif name == "saksi":
		d.p(trim,(-10,-3),(3,-11),(18,-8),(13,-5),(31,-1),(8,7),(-11,4)).cut()
		d.r(-13,0,25,-2,lining,1.8,.5).flat()
		d.e(-8,0,7,7,"e73568").cut().dot(-10,-3,2,2,WHITE).flat()
	elif name == "goz":
		d.p(trim,(-9,-3),(30,0),(-9,4)).cut()
		d.b(-13,-8,15,16,base).cut().e(-5,0,6,6,NIGHT).cut().e(-5,0,4,4,c).cut()
		d.dot(-5,0,2,2,INK).flat()
	elif name == "dosya":
		for side in (-1,1):
			d.p(trim,(-10,0),(3,side*11),(18,side*10),(31,side*2),(9,side*5),(5,0)).cut()
		d.e(-10,0,6,6,c).cut().dot(-10,0,2,2,lining).flat()
	elif name == "balik":
		d.r(-12,0,22,0,c,2).cut()
		for i in (-1,0,1):
			x = 31-6*abs(i)
			d.r(3,0,7,i*8,base,2).r(7,i*8,x,i*8,base,2,1).cut()
			d.p(c,(x-7,i*8-3),(x+2,i*8),(x-7,i*8+3)).cut()
	else:
		d.p(GOLD,(-11,-4),(5,-10),(32,0),(5,10),(-11,4)).cut()
		d.p("dc7535",(0,8),(5,2),(28,1),(5,9)).flat()
		d.line(5,0,30,0,lining,2).dot(5,0,3,3,lining).line(0,-6,6,-8,PAPER).flat()
		d.r(-11,-7,-11,7,base,2).cut()
	hue = (eye,WHITE,"82fbff")[f]
	d.dot(-31,0,1.5,1.5,hue).shine()
	if f:
		d.line(-11,-4,-11,4,hue,2).shine()
		d.line(19,-4,19,4,hue).line(16,0,22,0,hue).shine()
	return s.pages()


def trial(n):
	img = Image.new("RGBA",(4*264,-(-len(COLORS)//4)*228),"#27223f")
	for i,name in enumerate(COLORS):
		x,y = i%4*264,i//4*228
		frame = Image.new("RGBA",(130,112),"#8595ae" if i%2 else "#413456")
		frame.alpha_composite(body(name,5,n)[0],(-10,-4))
		frame.alpha_composite(knife(name,0)[0],(57,56))
		img.alpha_composite(frame.resize((260,224),Image.Resampling.NEAREST),(x,y))
	img.save(PROOF / ("prova_%s.png" % n))
	img.resize((528,img.height//2),Image.Resampling.NEAREST).save(PROOF / "prova_1x.png")




def cuffs(s, name, feet):
	"""Her paça kendi aletini taşır. Tabanın son dört satırına inme."""
	c, m, dark, edge, glow = COLORS[name]
	for leg in feet:
		x,y = leg[2:4]
		t = Pin(s,x,y-8)
		if name.startswith("geri"):
			t.b(-4,-2,7,3,c).cut().line(-3,0,3,0,edge,1).flat()
		elif name == "fis":
			t.b(-3,-2,6,4,PAPER).cut().line(-1,-1,-1,1,INK).flat()
		elif name == "kedi":
			t.e(-2,0,2,2,PAPER).e(1,0,2,2,PAPER).cut()
		elif name == "modem":
			t.b(-4,-1,7,3,dark).cut().dot(1,0,1,1,edge).shine()
		elif name == "cay":
			t.r(-3,-1,3,0,edge,1.3).cut()
		elif name == "zip":
			t.p(c,(-2,-1),(-6,-4),(-4,1),(2,2),(3,-1)).cut()
		elif name == "posta":
			t.e(-3,-1,5,2,m,.6).cut()
		elif name == "fare":
			t.e(-3,-1,3,3,m).cut()
		elif name == "saksi":
			t.e(-3,-1,2.3,4,dark,-.8).e(2,-2,2.4,4,edge,.65).cut()
		elif name == "goz":
			t.e(-1,0,3,3,dark).cut().dot(-1,0,1,1,edge).shine()
		elif name == "dosya":
			t.b(-4,-2,8,4,edge).cut().dot(-2,-1,1,1,m).flat()
		elif name == "balik":
			t.p(edge,(-6,-4),(3,-1),(2,2),(-5,1)).cut()
		else:
			t.r(-3,-2,2,-2,GOLD).r(-3,1,2,1,GOLD).cut()


@lru_cache(None)
def hand(f):
	return cast.disket_el(f)


def glove(name,f):
	s = Lab3(24,24)
	c,m,dark,edge,_ = COLORS[name]
	overlay(s,hand(f),paint((cast.GLOVE3,m),(cast.BAND,dark)))
	t = Pin(s,-5,0)
	t.e(0,0,2.25,4.5,edge).cut().e(0,-1,1.4,1.6,c).cut().dot(0,-1,1,1,WHITE).flat()
	return s.pages()




def bake(name, suffix, draw, count, rows):
	pages = [[], [], []]
	size = None
	for j in range(rows):
		trios = [draw(name,i,j) if rows>1 else draw(name,i) for i in range(count)]
		for k, sprites in enumerate(zip(*trios)):
			if k == 2 and not any(sprites):
				continue
			if not all(sprites):
				raise ValueError(f"{name} / {suffix} / {j} satırında boş harita")
			pages[k].append(strip(sprites))
	for ext, page in zip(("", "_n", "_e"),pages):
		if page:
			image = stack(page)
			if size and size != image.size:
				raise ValueError(f"{name} sayfaları tutmuyor.")
			size = image.size
			image.save(OUT / (name+suffix+ext+".png"))


def build(names):
	OUT.mkdir(parents=True,exist_ok=True)
	for name in names:
		bake(name,"",body,26,PHASES)
		bake(name,"_bicak",knife,3,1)
		bake(name,"_el",glove,3,1)
		print(name,"hazır.",flush=True)


if __name__ == "__main__":
	parser = argparse.ArgumentParser(description=__doc__)
	parser.add_argument("ids", nargs="*")
	parser.add_argument("--prova", action="store_true")
	args = parser.parse_args()
	if args.prova:
		PROOF.mkdir(exist_ok=True)
		trial(3)
		proof("sirt")
	elif set(args.ids) - COLORS.keys():
		parser.error("Böyle bir kılık yok. Şunlardan birini dene: " + ", ".join(COLORS))
	else:
		build(args.ids or COLORS)
