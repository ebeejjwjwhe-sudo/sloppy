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
# Ceket, çelik, astar, atkı, ışık. Saçın gölge, ana ve parıltı renkleri ayrı.
PEOPLE = {
	"saatci":       ("235582", "ffe3a3", "172544", "ff7745", "5ffff3"),
	"saatci_istif": ("55356c", "fff1b0", "251835", "ffb421", "ffea68"),
	"saatci_hinc":  ("7e263e", "ffd3a1", "2b1534", "ff462d", "ffb238"),
	"saatci_uyku":  ("7455ac", "e3dcff", "2c255d", "bfa6ff", "8af3ff"),
	"saatci_kibir": ("eae1ea", "ffebba", "552050", "c82771", "ff95ce"),
	"saatci_obur":  ("304753", "cdffbb", "1a1633", "86da46", "caff52"),
	"gelgit":       ("1765a5", "c9ffff", "202652", "53e7d0", "79ffff"),
	"kor":          ("933156", "ffdaa0", "492044", "ffa33a", "fff074"),
	"tunc":         ("995039", "f8cc78", "292643", "139892", "a2fff2"),
}
HAIR = {
	"saatci":       ("152341", "22627b", "51c7be"),
	"saatci_istif": ("251739", "4d355e", "ac6d9b"),
	"saatci_hinc":  ("701732", "ef4139", "ffad42"),
	"saatci_uyku":  ("382974", "7657bf", "b4abff"),
	"saatci_kibir": ("7d1c57", "de4978", "ffada3"),
	"saatci_obur":  ("7476a2", "dedff2", "ffffff"),
	"gelgit":       ("182a66", "187ec1", "6beeed"),
	"kor":          ("812043", "e04462", "ff9370"),
}
ANIME = {
	"subaru": ("f4f3ff","ffd6aa","343244","ff9326","ffc054"),
	"subaru_kibir": ("312230","ff433a","191727","ff6a23","ff423b"),
	"subaru_hinc": ("292339","ffdba2","171422","ffa02d","ffdb6b"),
	"subaru_istif": ("31434d","faf1da","202435","fff2da","45f7df"),
	"subaru_obur": ("368251","f9dea6","1d1d30","ffaf37","75eaff"),
	"subaru_uyku": ("471442","ffd9ee","251239","e23caa","ff85f6"),
	# İkizler hizmetçi değil, tulumlu temizlikçi.
	"ram": ("6a4f86","ffffff","6a4f86","f2a8c4","ff394f"),
	"rem": ("3b6f8f","ffffff","3b6f8f","9fd0ff","279fff"),
	"aldebaran": ("246065","ffdf92","ffeac7","ffc650","ff5729"),
	"reinhard": ("ffffff","ffdf86","c9cbf8","8384c6","4edaff"),
	# Steins;Gate ve Shangri-La Frontier.
	"kyouma": ("f2f4fa","d8dde8","c2a878","ff8c24","ffaa33"),
	"daru": ("4d6b43","f2c94c","426296","e07a24","72f5ff"),
	"braun": ("2d6e4e","f7d046","343844","e04b4b","7cff8a"),
	"kurisu": ("d8c4a0","f5f6fa","2b2838","c9343c","ff8a6b"),
	"sunraku": ("f0c29e","ffcf2e","3366b8","2b90e8","ff3b4e"),
	# Death Note ve popüler anime ikonları.
	"light": ("c9a87a","f4f5fa","3c3330","d42834","ff4747"),
	"elle": ("eff2fa","ffffff","486ca8","2b2d3c","9ec5ff"),
	"ryuk": ("252430","cfd5e0","1a1924","e02a36","ffe03b"),
	"gojo": ("222742","f2f5ff","1a1d33","9d4dff","5ceeff"),
	"luffy": ("d93232","f2cc4b","3461a8","f5cf47","ff9944"),
	"zoro": ("27593e","d4dce8","1f222b","c7323b","b86bff"),
	"naruto": ("ff7f24","ffd84d","252534","282838","5ceeff"),
	"goku": ("ff771c","2952b8","ff771c","2952b8","69f2ff"),
	"guts": ("2d2e3d","aeb6c8","1c1c28","8f2432","ff4757"),
	"frieren": ("f2f0f8","e6c260","2d283d","d93448","7effc0"),
}
PEOPLE.update(ANIME)
COLORS.update(PEOPLE)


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

	def fill(self, c, *points):
		self.s.fp([self.pt(*q) for q in points], c)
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


def runner_head(d, name, back, blink, t):
	"""Başın merkezi gözlerin biraz üstünde. Merdiven için yüz yerine ense çiz."""
	base, metal, lining, edge, light = PEOPLE[name]
	wave = sin(t)*2
	if name == "tunc":
		# Tunç baykuş miğferi, iki yanda kanat ve tepesinde uzun sorguç.
		d.fill(edge, (0,-12),(-5,-26),(-25,-26+wave),(-33,-14+wave),(-18,-19),(-8,-11)).cut()
		d.e(0,-2,16,16,base).b(-13,-3,26,16,lining).cut()
		for q in (-1,1):
			d.p(metal, (q*3,-2),(q*20,-14),(q*16,1),(q*6,12)).cut()
		d.p(base,(-5,-15),(4,-16),(6,4),(1,14),(-5,4)).cut()
		if not back:
			d.fill(INK,(-12,-4),(2,0),(15,-5),(12,6),(2,11),(-9,6)).flat()
			d.line(-8,1,-3,4,light,2).line(13,0,8,4,light,2).shine()
			d.p(metal,(0,1),(4,-2),(8,1),(4,12)).cut()
		d.dot(3,-8,2,3,light).shine()
		return
	dark, hair, shine = HAIR[name]
	if name == "kor":
		for q in (-1,1):
			d.e(q*14,-13+wave,8,9,hair).cut().line(q*12-4,-18+wave,q*12+1,-19+wave,shine,2).flat()
			d.r(q*8,-8,q*16,-12,edge,2).cut()
	d.dot(0,-2,17,16,dark).fill(dark,(-15,-7),(-21,6),(-16,4),(-19,12),(13,10),(16,-3)).cut()
	if not back:
		# Kakül gölgesi, yanaklar ve çift ışıklı gözler.
		d.dot(-10,5,4,4,"df927d").dot(3,2,12.5,12,"ed9e85").flat()
		d.fill("ffdbac",(-8,-2),(14,-5),(15,7),(9,13),(3,14),(-6,10)).flat()
		for x, w in ((0,4),(11,3)):
			if blink or name == "saatci_uyku":
				d.line(x-w,6,x+w-1,6,INK,2).flat()
			else:
				d.dot(x,5,w,4,WHITE).dot(x+1,5,w-1,4,INK).flat()
				d.dot(x+1,6,w-1.5,2.3,light).dot(x,3,1.2,1.2,WHITE).shine()
				d.line(x-w,1,x+w-1,2,INK,2).flat()
		d.line(5,10,8,10,"9b504d").line(-6,8,-4,8,"ff8b77",2).flat()
		if name == "saatci_istif":
			d.e(0,5,6,6,edge).cut().dot(0,5,4.5,4.5,lining).line(0,2,0,5,light).line(0,5,3,7,light).shine()
	d.fill(hair,(-18,-1),(-23,-10),(-15,-10),(-19,-14),(-6,-14),(1,-19),
		(10,-16),(17,-8),(17,1),(9,-5),(10,1),(4,-2),(-3,0),(-1,-5),(-10,5),(-10,0),(-16,7)).flat()
	d.fill(shine,(-15,-8),(-6,-13),(5,-14),(13,-9),(4,-11),(-3,-8),(-2,-11)).flat()
	d.line(-12,-5,-10,-6,shine,2).line(10,-7,12,-6,shine,2).flat()
	if back:
		d.fill(hair,(-16,-3),(15,-5),(12,7),(5,5),(2,10),(-2,6),(-12,8)).flat()
	if name in ("saatci","saatci_istif"):
		d.e(-12,4,5,6,edge).cut().dot(-12,4,3.5,4,lining).flat()
		d.line(-12,4,-12+3*cos(t),4+3*sin(t),light,2).shine()
		if name == "saatci":
			d.fill(shine,(-7,-15),(-16,-22+wave),(-10,-22+wave),(0,-16)).cut()
	elif name == "saatci_uyku":
		d.p(base,(14,-9),(1,-22),(-17,-20),(-23,2+wave),(-8,-9)).cut()
		d.r(-14,-8,14,-11,metal,2).cut().e(-23,3+wave,5,5,metal).cut()
	elif name == "saatci_kibir":
		d.p(GOLD,(-12,-14),(-16,-24),(-6,-18),(0,-27),(7,-18),(15,-24),(11,-13)).cut()
		d.dot(0,-18,2,3,light).shine()
	elif name == "saatci_hinc":
		for q in (-1,1):
			d.fill(hair, (q*8,-13),(q*15,-25+wave),(q*15,-16),(q*23,-17),(q*16,-6)).cut()
			d.line(q*13,-12,q*17,-16,light,2).shine()
		if not back:
			d.line(-5,-1,3,2,dark,2).line(10,2,15,-1,dark,2).flat()
			d.line(-6,9,-3,7,metal,2).line(-6,7,-5,9,"a83a35").flat()
	elif name == "saatci_obur":
		for q in (-1,1):
			d.p(lining, (q*9,-13),(q*19,-23),(q*17,-9)).cut()
			d.line(q*14,-13,q*17,-18,light,2).shine()
		d.fill(lining,(-12,6),(4,10),(15,7),(14,13),(3,17),(-10,13)).cut()
		for i in range(5):
			x = -6+i*4
			d.fill(light,(x,10),(x+3,10),(x+1,14 if i%2 else 12)).flat()
	elif name == "gelgit":
		d.fill(metal,(-9,6),(-19,5),(-26,-8),(-15,-4),(-9,0)).cut().dot(-13,3,3,3,light).shine()
	elif name == "kor":
		d.r(-15,-8,14,-12,lining,2).cut()
		for x in (-4,9):
			d.e(x,-10,6,5,edge).cut().dot(x,-10,4,3,"572549").line(x-2,-11,x,-12,light,2).shine()


def branch_head(d,n,back,blink,t):
	# Ayrı saç çizgileri ve yüz ifadeleri. Gözler silahın ışık renginden bağımsız.
	knight = n=="reinhard"
	white = n=="subaru_obur"
	slick = n=="subaru_istif"
	proud = n=="subaru_kibir"
	angry = n=="subaru_hinc"
	royal = n=="subaru_uyku"
	shade,hair,glint = {
		"reinhard": ("861934","e32738","ff6854"),
		"subaru_obur": ("777993","d3d7ea",WHITE),
		"subaru_istif": ("132030","253c49","486170"),
		"subaru_uyku": ("201329","412136","78405a"),
	}.get(n,("16141f","292833","494753"))
	d.dot(-1,-2,15,14,shade).cut()
	if not back:
		d.dot(-10,5,3,4,"dc9280").flat()
		d.fill("eead91",(-10,-6),(11,-9),(14,0),(13,8),(7,14),(-4,11),(-9,6)).cut()
		d.fill("ffe3cc" if not angry else "f0d3cf",(-6,-6),(10,-8),(14,1),(13,8),(7,13),(-4,9)).flat()
		if white or slick or angry:
			d.fill("b68c96" if not white else "917c92",(-7,-1),(13,0),(13,7),(7,7),(5,4),(3,8),(-5,7)).flat()
		for x,w,q in ((-1,4,1),(10,3,-1)):
			y = 4 if slick or angry else 3
			slope = 0 if slick or white else q
			if not blink:
				d.fill(WHITE,(x-w,y-slope),(x+w,y+slope),(x+w-1,y+3),(x-w+1,y+3)).flat()
				d.line(x+1,y,x+1,y+3,INK,3).flat()
				iris = "28adff" if knight or white else ("cd4133" if proud else "996035")
				d.dot(x+1,y+2,1.3,1.3,iris).dot(x,y+1,.7,.7,WHITE).flat()
			else:
				y=6
			d.line(x-w,y-slope,x+w,y+slope,INK,1.2).flat()
			d.line(x-w,y-4-q,x+w,y-4+q,hair if knight else shade,1).flat()
		d.line(4,10,9,8 if proud or royal else 10,"8f4543",1).flat()
		if white:
			d.line(-5,7,-3,9,"fffaf4",1).flat()
	if knight or white:
		d.fill(hair,(-13,7),(-18,-3),(-15,-3),(-18,-11),(-10,-10),(-7,-17),(-3,-15),
			(3,-20),(4,-15),(14,-16),(12,-12),(19,-7),(15,-7),(16,2),(10,-5),
			(5,1),(6,-6),(-7,2),(-6,-4),(-11,2)).cut()
		d.fill(glint,(-15,-6),(-6,-13),(-8,-9),(4,-15),(0,-10),(-7,-6),(-5,-9)).flat()
		d.line(8,-12,13,-8,glint,2).flat()
		if knight:
			d.line(-4,-10,-10,1,shade).line(7,-10,3,-4,shade).flat()
			d.line(1,-14,-3,-21+sin(t),hair,2).flat()
		else:
			d.fill(WHITE,(-6,-13),(9,-15),(16,-8),(8,-10),(3,-5),(4,-10),(-4,-6)).flat()
	elif slick or royal:
		d.fill(hair,(-10,5),(-16,-4),(-12,-12),(-3,-16),(7,-15),(15,-10),(16,0),(8,-8),
			(6,-3),(2,-9),(-6,-5),(-6,1)).cut()
		for y in (-12,-8,-4):
			d.line(-12,y+4,-4,y,glint,1).flat()
		d.line(5,-11,10,-4,glint,2).line(10,-4,9,0,hair,2).flat()
	else:
		# Açık alın, geriye taranmış sivri tutamlar ve şakak perçemleri.
		d.fill(hair,(-10,5),(-18,0),(-14,-2),(-21,-7),(-14,-7),(-18,-14),
			(-10,-11),(-11,-18),(-5,-14),(-1,-20),(1,-16),(12,-17),(9,-14),
			(18,-10),(14,-9),(17,-3),(12,-5),(8,-9),(3,-8),(0,-6),(-4,-8),(-8,-4),(-7,2)).cut()
		d.fill(glint,(-15,-8),(-9,-8),(-10,-13),(-6,-10),(-1,-15),(-2,-11),(8,-14),(1,-10),(-6,-9),(-9,-6)).flat()
		d.line(-6,-8,-4,-1,hair,2).line(9,-10,12,-3,hair,2).flat()
		if angry or proud:
			d.line(3,-9,6,1,hair,2).flat()
	if back:
		d.fill(hair,(-14,-5),(14,-6),(12,6),(7,5),(4,11),(1,8),(-6,11),(-12,4)).flat()


def anime_head(d,n,back,blink,t):
	light = ANIME[n][-1]
	if n == "aldebaran":
		d.fill("af163e",(-4,-13),(-8,-20),(-21,-20),(-29,-9+3*sin(t)),(-22,-12),(-23,-7),(-14,-15),(3,-12)).cut()
		d.e(0,-1,16,16,"414154").cut()
		d.fill("282638",(-15,-2),(3,4),(16,-3),(14,10),(4,16),(-12,10)).cut()
		d.line(-10,-7,-5,-13,"8984a0",2).flat()
		if not back:
			for x in (-11,16):
				d.line(x,-3,4,4,INK,5).line(x,-5,4,2,"aeabc0",1).flat()
			d.line(4,-13,4,-4,"9891a4",2).line(4,5,4,14,"9891a4",2).flat()
			d.line(7,2,12,-1,light,2).shine()
		return
	if n == "kyouma":
		# Hououin Kyouma: geriye taranmış siyah çılgın bilim adamı saçı, kahverengi göz, çene sakalı.
		shade, hair, glint = "12121b", "232330", "4a4b63"
		d.dot(-1,-2,15,14,shade).cut()
		if not back:
			d.dot(-10,5,3,4,"dc9280").flat()
			d.fill("eead91",(-10,-6),(11,-9),(14,0),(13,8),(7,14),(-4,11),(-9,6)).cut()
			d.fill("ffe3cc",(-6,-6),(10,-8),(14,1),(13,8),(7,13),(-4,9)).flat()
			# Çene kirli sakal noktaları.
			for sx, sy in ((2,12),(5,13),(8,12),(10,10)):
				d.dot(sx,sy,.9,.9,"7c665e")
			d.flat()
			for x, w, q in ((-1,4,1),(10,3,-1)):
				y = 3
				if not blink:
					d.fill(WHITE,(x-w,y-q),(x+w,y+q),(x+w-1,y+3),(x-w+1,y+3)).flat()
					d.line(x+1,y,x+1,y+3,INK,3).flat()
					d.dot(x+1,y+2,1.3,1.3,"7d4828").dot(x,y+1,.7,.7,WHITE).flat()
				else:
					y = 6
				d.line(x-w,y-q,x+w,y+q,INK,1.2).flat()
				d.line(x-w,y-4-q,x+w,y-4+q,shade,1.2).flat()
			# Çılgın bilim adamı sırıtışı.
			d.line(3,9,10,7,"8f4543",1.2).line(5,10,9,9,WHITE,1).flat()
		d.fill(hair,(-11,6),(-19,1),(-15,-2),(-22,-8),(-15,-8),(-19,-15),
			(-11,-12),(-11,-20),(-5,-15),(0,-22),(2,-16),(12,-18),(9,-14),
			(18,-10),(14,-9),(17,-3),(12,-6),(8,-10),(3,-8),(0,-6),(-4,-9),(-8,-4),(-7,3)).cut()
		d.fill(glint,(-15,-8),(-9,-9),(-10,-14),(-5,-11),(0,-17),(-1,-11),(8,-15),(1,-10),(-6,-9)).flat()
		d.line(-6,-8,-4,-1,hair,2).line(9,-10,12,-2,hair,2).line(2,-9,4,-2,hair,1.5).flat()
		if back:
			d.fill(hair,(-14,-5),(14,-6),(13,7),(8,5),(5,12),(1,8),(-6,12),(-13,5)).flat()
		return
	if n == "daru":
		# Itaru Hashida (Daru): sarı-turuncu şapka, kare gözlük, kahverengi dağınık saç.
		d.dot(0,-1,17,15,"5c3d28").cut()
		if not back:
			d.fill("f2b898",(-12,-4),(13,-5),(15,5),(11,13),(-4,13),(-12,7)).cut()
			d.fill("ffe0c8",(-8,-4),(12,-5),(14,5),(10,12),(-3,12),(-9,6)).flat()
			# Kare çerçeveli gözlükler.
			for x in (-2, 9):
				d.b(x-4,1,8,6,"242230",1).cut()
				if not blink:
					d.b(x-3,2,6,4,"d8f4ff",1).flat()
					d.dot(x,4,1.3,1.5,INK).dot(x-2,2.5,.9,.9,WHITE).flat()
				else:
					d.line(x-3,4,x+3,4,INK,1.5).flat()
			d.line(2,3,5,3,"242230",1.5).flat()
			d.line(3,10,8,10,"9b5a4d",1.2).flat()
		# Dağınık kahverengi saç tutamları.
		d.fill("7a5234",(-16,1),(-18,-6),(-12,-7),(-10,4),(-13,6)).cut()
		d.fill("7a5234",(12,-6),(17,-5),(16,2),(11,0)).cut()
		if back:
			d.fill("7a5234",(-15,-2),(15,-2),(13,9),(5,8),(-4,10),(-13,8)).flat()
		# İkonik sarı-turuncu şapka ve koyu ön arma.
		d.fill("f2c94c",(-17,-5),(-14,-16),(-3,-20),(8,-20),(16,-14),(17,-5)).cut()
		d.fill("e07a24",(-16,-7),(17,-7),(23,-4),(19,-2),(-16,-3)).cut()
		if not back:
			d.b(2,-16,7,6,"242230",1).flat().dot(5.5,-13,1.5,1.5,"f2c94c").flat()
		return
	if n == "braun":
		# Mr. Braun (Yugo Tennouji): kel kafa, sert çene sakalı, yeşil gözler.
		d.dot(0,-2,16,16,"c48262").cut()
		d.fill("e3a582",(-12,-14),(4,-17),(14,-11),(15,4),(9,14),(-5,14),(-13,4)).cut()
		# Kel kafa parıltısı.
		d.dot(-4,-12,4,2.2,"ffd8bd").flat()
		if not back:
			# Çene ve yanak boyu sert koyu sakal.
			d.fill("2b2322",(-11,3),(-7,12),(2,15),(11,13),(14,5),(12,2),(9,9),(3,11),(-4,10),(-8,4)).cut()
			d.line(1,7,9,7,"2b2322",2).flat()
			d.line(2,10,8,10,"945648",1.2).flat()
			for x, w in ((0,3.5),(10,3)):
				if not blink:
					d.fill(WHITE,(x-w,1),(x+w,1),(x+w-1,4),(x-w+1,4)).flat()
					d.dot(x+1,2.5,1.5,1.5,"2eb85c").dot(x+1,2.5,.8,.8,INK).flat()
				d.line(x-w,-1,x+w,0,"2b2322",2.2).flat()
		return
	if n == "kurisu":
		# Kurisu Makise: uzun kızıl-kestane saç, mavi-mor gözler.
		shade, hair, glint = "6e2624", "b84637", "e88868"
		d.dot(-1,-2,16,15,shade).cut()
		if not back:
			d.dot(-10,5,3,4,"ea9988").flat()
			d.fill("ffdfc8",(-9,-5),(12,-7),(14,3),(10,12),(2,14),(-7,10)).cut()
			for x, w in ((0,3.8),(10,3)):
				if not blink:
					d.dot(x,4,w,3.5,WHITE).dot(x+1,4,w-1,3.5,INK).flat()
					d.dot(x+1,5,w-1.4,2,"6b74d6").dot(x,3,1,1,WHITE).flat()
					d.line(x-w,1,x+w,1,INK,1.5).flat()
				else:
					d.line(x-w,5,x+w,5,INK,1.5).flat()
			d.line(4,10,8,10,"a45252",1).flat()
		d.fill(hair,(-17,6),(-18,-7),(-12,-16),(1,-19),(13,-15),(17,-4),(15,6),(11,-3),
			(7,-8),(1,-4),(-5,-8),(-10,1),(-12,11)).cut()
		d.line(-11,-11,8,-12,glint,2).line(-13,-4,-13,7,hair,3).line(13,-3,13,6,hair,2.5).flat()
		if back:
			d.fill(hair,(-15,-5),(15,-5),(16,13),(7,11),(0,15),(-8,12),(-16,13)).flat()
		return
	if n == "sunraku":
		# Sunraku (Shangri-La Frontier): mavi kuş kafası maskesi, parlak sarı gaga, keskin kırmızı gözler.
		dark, blue, hi = "184ea3", "2b90e8", "7ad0ff"
		wave = sin(t)*2
		# Kuş başı ve tepesindeki sorguç tüyler.
		d.fill(dark,(-8,-13),(-18,-23+wave),(-11,-20),(-14,-27+wave),(-4,-19),(2,-26+wave),(5,-17)).cut()
		d.e(-1,-2,16,15,blue).cut()
		d.fill(hi,(-11,-12),(-2,-15),(8,-11),(3,-9),(-6,-9)).flat()
		# Yanak tüy çıkıntıları.
		d.fill(blue,(-17,1),(-21,5),(-14,8),(-11,3)).cut()
		if not back:
			# Parlak sarı keskin gaga!
			d.fill("ffcf2e",(8,-4),(25,1),(19,7),(8,6)).cut()
			d.fill("e09614",(9,2),(22,2),(18,7),(9,6)).flat()
			d.line(9,2,23,2,INK,1.2).flat()
			# Dikkatle bakan ikonik kırmızı gözler.
			for x, w in ((2,4),(11,2.8)):
				d.e(x,-3,w,w,"181622").cut()
				if not blink:
					d.dot(x+.5,-3,w-1.2,w-1.2,"ff3b4e").dot(x+1,-3,1.2,1.2,INK).dot(x-.5,-4.5,1,1,WHITE).shine()
				else:
					d.line(x-w+1,-3,x+w-1,-3,"ff3b4e",1.5).flat()
		else:
			d.fill(dark,(-14,-4),(14,-4),(13,8),(0,12),(-13,8)).flat()
			d.fill(blue,(-11,-8),(11,-8),(9,5),(0,8),(-9,5)).flat()
		return
	if n == "light":
		# Light Yagami (Death Note): katmanlı kumral saç, keskin kızıl-kahve göz, kendinden emin sırıtış.
		shade, hair, glint = "613a22", "9e643a", "d49b6c"
		d.dot(-1,-2,15,14,shade).cut()
		if not back:
			d.dot(-10,5,3,4,"dc9280").flat()
			d.fill("eead91",(-10,-6),(11,-9),(14,0),(13,8),(7,14),(-4,11),(-9,6)).cut()
			d.fill("ffe3cc",(-6,-6),(10,-8),(14,1),(13,8),(7,13),(-4,9)).flat()
			for x, w, q in ((-1,4,1),(10,3,-1)):
				y = 4
				if not blink:
					d.fill(WHITE,(x-w,y-q),(x+w,y+q),(x+w-1,y+3),(x-w+1,y+3)).flat()
					d.line(x+1,y,x+1,y+3,INK,3).flat()
					d.dot(x+1,y+2,1.3,1.3,"d93636").dot(x,y+1,.7,.7,WHITE).shine()
				else:
					y = 6
				d.line(x-w,y-q,x+w,y+q,INK,1.2).flat()
				d.line(x-w,y-4-q,x+w,y-4+q,shade,1.1).flat()
			d.line(4,10,10,8,"8f4543",1.2).flat()
		d.fill(hair,(-15,6),(-17,-5),(-13,-14),(-1,-18),(12,-15),(17,-5),(15,5),(11,-4),
			(8,1),(4,-5),(0,2),(-4,-5),(-9,2),(-11,8)).cut()
		d.line(-11,-11,8,-12,glint,2).line(-6,-9,-4,-1,shade,1).line(5,-9,7,-1,shade,1).flat()
		if back:
			d.fill(hair,(-15,-5),(15,-5),(14,8),(6,6),(0,10),(-7,7),(-14,8)).flat()
		return
	if n == "elle":
		# L (Death Note): dağınık siyah saç, solgun yüz, göz altlarında koyu halkalar, iri siyah gözler.
		shade, hair, glint = "101018", "1e1f2b", "404259"
		d.dot(-1,-2,15,14,shade).cut()
		if not back:
			d.fill("dfe2eb",(-10,-6),(11,-9),(14,0),(13,8),(7,14),(-4,11),(-9,6)).cut()
			d.fill("f7f8fc",(-6,-6),(10,-8),(14,1),(13,8),(7,13),(-4,9)).flat()
			for x, w in ((0,4),(10,3.2)):
				# Göz altı yorgunluk halkaları.
				d.line(x-w,8,x+w,8,"85889e",1.6).flat()
				if not blink:
					d.e(x,4,w,3.8,WHITE).cut().dot(x+.5,4,2.2,2.4,INK).dot(x-.8,2.8,.8,.8,WHITE).flat()
				else:
					d.line(x-w,5,x+w,5,INK,1.5).flat()
			d.line(4,11,8,11,"757282",1).flat()
		d.fill(hair,(-16,7),(-20,0),(-15,-4),(-21,-10),(-14,-11),(-15,-18),(-6,-15),
			(1,-21),(5,-15),(14,-18),(13,-11),(19,-8),(15,-2),(17,5),(11,-3),
			(6,3),(2,-4),(-3,3),(-8,-3),(-12,6)).cut()
		d.line(-11,-11,6,-13,glint,1.5).flat()
		if back:
			d.fill(hair,(-16,-4),(16,-4),(16,9),(8,6),(1,11),(-7,7),(-16,9)).flat()
		return
	if n == "ryuk":
		# Ryuk (Death Note): solgun gri yüz, parlayan sarı shinigami gözleri, geniş dişli sırıtış, diken saç.
		d.dot(-1,-2,15,14,"12121b").cut()
		if not back:
			d.fill("b5bcc9",(-10,-6),(11,-8),(14,1),(13,9),(6,15),(-5,12),(-10,6)).cut()
			d.fill("d6dce8",(-7,-5),(10,-7),(13,1),(12,8),(5,13),(-4,10)).flat()
			for x, w in ((0,4),(10,3)):
				d.e(x,2,w,3.6,"1a1622").cut()
				if not blink:
					d.dot(x+.5,2,w-1.1,2.6,"ffe03b").dot(x+1,2,1.2,1.2,"e02a36").shine()
				else:
					d.line(x-w+1,2,x+w-1,2,"ffe03b",1.5).flat()
			# İkonik kulaktan kulağa dişli shinigami sırıtışı!
			d.fill("1a1622",(-4,8),(13,7),(11,13),(4,14),(-2,12)).flat()
			for tx in (-2,1,4,7,10):
				d.dot(tx,10,1,1.6,WHITE)
			d.flat()
		# Uzun dikey dikenli siyah saç.
		d.fill("1c1b29",(-15,2),(-21,-8),(-14,-10),(-20,-19),(-10,-15),(-10,-26),(-3,-17),
			(2,-28),(6,-17),(15,-23),(12,-13),(20,-12),(14,-4),(9,-9),(0,-7),(-8,-8)).cut()
		d.line(-9,-19,-6,-13,"4f526e",1.5).line(2,-23,3,-15,"4f526e",1.5).flat()
		if back:
			d.fill("1c1b29",(-15,-6),(15,-6),(14,8),(5,5),(0,10),(-6,5),(-14,8)).flat()
		return
	if n == "gojo":
		# Gojo Satoru (JJK): dik beyaz/gümüş saç, siyah göz bandı, Six Eyes camgöbeği parıltısı.
		shade, hair, glint = "b4bed4", "eef2ff", WHITE
		d.dot(-1,-2,15,14,shade).cut()
		if not back:
			d.dot(-10,5,3,4,"dc9280").flat()
			d.fill("f2c2a8",(-10,-5),(11,-8),(14,1),(13,9),(7,14),(-4,11),(-9,6)).cut()
			d.fill("ffe6d4",(-6,-5),(10,-7),(14,1),(13,8),(7,13),(-4,9)).flat()
			# İkonik siyah göz bandı!
			d.fill("191926",(-13,-3),(15,-4),(15,6),(-12,6)).cut()
			d.line(-10,0,12,-1,"34364d",1.2).flat()
			# Bandın üstünde Six Eyes ışıltı noktaları.
			if not blink:
				d.line(-1,2,3,2,light,1.4).line(9,1,12,1,light,1.4).shine()
			d.line(4,10,10,8,"9c5252",1.2).flat()
		else:
			d.fill("191926",(-15,-3),(15,-3),(15,5),(-15,5)).cut()
		# Göğe dikilen gümüş-beyaz diken saç!
		d.fill(hair,(-15,-1),(-21,-11),(-14,-11),(-18,-21),(-8,-16),(-6,-27),(0,-18),
			(6,-27),(9,-17),(18,-21),(14,-11),(20,-9),(14,-2),(7,-7),(-1,-6),(-9,-7)).cut()
		d.line(-6,-22,-4,-14,glint,1.5).line(6,-22,6,-14,glint,1.5).line(-12,-13,-8,-9,shade,1).flat()
		if back:
			d.fill(hair,(-14,-6),(14,-6),(12,5),(0,8),(-12,5)).flat()
		return
	if n == "luffy":
		# Monkey D. Luffy (One Piece): kırmızı kurdeleli hasır şapka, dağınık siyah saç, göz altı yara izi, geniş gülüş.
		d.dot(-1,-1,15,14,"181822").cut()
		if not back:
			d.fill("eda682",(-10,-5),(11,-7),(14,2),(13,9),(6,14),(-5,11),(-9,6)).cut()
			d.fill("ffdab8",(-6,-5),(10,-7),(13,2),(12,8),(6,13),(-4,9)).flat()
			for x, w in ((0,3.8),(10,3)):
				if not blink:
					d.e(x,3,w,3.5,WHITE).cut().dot(x+.8,3,1.8,2,INK).dot(x-.5,1.8,.8,.8,WHITE).flat()
				else:
					d.line(x-w,4,x+w,4,INK,1.6).flat()
			# Sol göz altındaki ikonik dikişli yara izi!
			d.line(-3,7,2,7,"9e3e3e",1).dot(-1,7,.6,.9,"9e3e3e").flat()
			# Büyük neşeli Luffy gülüşü!
			d.fill(WHITE,(2,9),(11,9),(9,13),(4,13)).flat()
			d.line(2,9,11,9,INK,1).line(3,12,10,12,INK,1).flat()
		# Siyah dağınık saç tutamları (şapkanın altından).
		d.fill("1c1c28",(-15,3),(-17,-4),(16,-4),(15,3),(9,-1),(4,2),(0,-2),(-6,2),(-11,-1)).cut()
		if back:
			d.fill("1c1c28",(-14,-2),(14,-2),(13,9),(0,11),(-13,9)).flat()
		# İkonik Hasır Şapka (geniş kenar + kırmızı şerit + sarı kubbe)!
		d.e(0,-7,24,6,"d9aa32").cut().e(0,-8,23,5,"f2cc4b").cut()
		d.fill("f2cc4b",(-14,-8),(-12,-18),(-4,-22),(6,-22),(13,-17),(14,-8)).cut()
		d.line(-10,-15,9,-15,"ffe680",2).flat()
		d.fill("d93232",(-14,-11),(14,-11),(15,-7),(-15,-7)).cut()
		return
	if n == "zoro":
		# Roronoa Zoro (One Piece): yosun yeşili diken saç, sol göz yara izi, 3 altın küpe.
		shade, hair, glint = "2c6936", "4ea854", "96e08b"
		d.dot(-1,-2,15,14,shade).cut()
		if not back:
			d.dot(-10,5,3,4,"dc9280").flat()
			# Kulakta 3 altın küpe!
			for ey in (7,9,11):
				d.dot(-11,ey,1.1,1.1,GOLD)
			d.flat()
			d.fill("eba686",(-10,-5),(11,-8),(14,1),(13,9),(7,14),(-4,11),(-9,6)).cut()
			d.fill("ffdbb8",(-6,-5),(10,-7),(14,1),(13,8),(7,13),(-4,9)).flat()
			# Sol göz (yara iziyle kapalı), sağ göz keskin!
			d.line(-4,3,3,4,INK,1.8).line(-1,-2,-1,8,"a84343",1.2).flat()
			if not blink:
				d.fill(WHITE,(7,2),(13,1),(12,5),(7,5)).flat()
				d.dot(10,3.5,1.5,1.6,INK).flat()
			d.line(6,-1,13,-2,shade,1.6).line(-4,-1,3,0,shade,1.6).flat()
			d.line(4,10,10,9,"8f4543",1.4).flat()
		# Yosun yeşili sivri saç!
		d.fill(hair,(-15,1),(-19,-7),(-13,-9),(-17,-16),(-8,-14),(-6,-21),(0,-15),
			(6,-22),(9,-15),(17,-16),(14,-9),(18,-4),(12,-6),(6,-8),(-1,-6),(-8,-7),(-12,0)).cut()
		d.line(-10,-12,8,-13,glint,2).flat()
		if back:
			d.fill(hair,(-14,-6),(14,-6),(13,6),(0,9),(-13,6)).flat()
		return
	if n == "naruto":
		# Naruto Uzumaki: sarı diken saç, alın koruyucu bant + metal plaka, yanak bıyık çizgileri, mavi gözler.
		shade, hair, glint = "c98e1a", "ffd84d", "fff3a6"
		d.dot(-1,-2,15,14,shade).cut()
		if not back:
			d.fill("f2b898",(-10,-4),(11,-6),(14,2),(13,9),(6,14),(-5,11),(-9,6)).cut()
			d.fill("ffe0c4",(-6,-4),(10,-6),(13,2),(12,8),(6,13),(-4,9)).flat()
			for x, w in ((0,3.8),(10,3)):
				if not blink:
					d.e(x,3,w,3.5,WHITE).cut().dot(x+.6,3,2,2.2,"2c92ff").dot(x+.8,3,1,1,INK).dot(x-.5,1.8,.8,.8,WHITE).flat()
				else:
					d.line(x-w,4,x+w,4,INK,1.5).flat()
			# Yanaklarda 3'er bıyık çizgisi!
			for wy in (6,8,10):
				d.line(-6,wy,-2,wy,"9e6348",1)
			d.line(3,11,9,10,"9c4d4d",1.2).flat()
		# Lacivert alın bandı + parlak gümüş metal plaka!
		d.fill("232a47",(-15,-7),(15,-7),(15,-1),(-15,-1)).cut()
		if not back:
			d.b(-4,-6,14,5,"c8d4e6",1).cut().line(-2,-4,8,-4,"758299",1).flat()
		else:
			wave = 2*sin(t)
			d.fill("232a47",(-4,-4),(4,-4),(14,6+wave),(8,8+wave),(0,1),(-9,9-wave),(-13,5-wave)).cut()
		# Sarı dikenli saç!
		d.fill(hair,(-16,-5),(-22,-11),(-15,-12),(-19,-21),(-9,-16),(-5,-25),(1,-17),
			(7,-25),(10,-16),(19,-19),(15,-10),(21,-6),(13,-7),(6,-8),(-2,-7),(-10,-8)).cut()
		d.line(-10,-14,8,-15,glint,2).flat()
		if back:
			d.fill(hair,(-14,-8),(14,-8),(13,2),(0,4),(-13,2)).flat()
		return
	if n == "goku":
		# Goku (Dragon Ball): yerçekimine meydan okuyan dev siyah diken saç, keskin gözler, neşeli gülüş.
		d.dot(-1,-2,15,14,"12121a").cut()
		if not back:
			d.fill("eba686",(-10,-5),(11,-8),(14,1),(13,9),(7,14),(-4,11),(-9,6)).cut()
			d.fill("ffdbb8",(-6,-5),(10,-7),(14,1),(13,8),(7,13),(-4,9)).flat()
			for x, w, q in ((0,3.8,1),(10,3,-1)):
				if not blink:
					d.fill(WHITE,(x-w,2-q),(x+w,2+q),(x+w-1,6),(x-w+1,6)).flat()
					d.dot(x+1,4,1.6,1.8,INK).dot(x,3,.7,.7,WHITE).flat()
				else:
					d.line(x-w,5,x+w,5,INK,1.5).flat()
				d.line(x-w,-1-q,x+w,-1+q,"12121a",1.8).flat()
			d.line(4,10,10,9,"8f4543",1.2).flat()
		# İkonik asimetrik Goku dikenleri (solda 3 büyük, sağda 2 büyük, tepede dik dikenler)!
		d.fill("171722",(-15,3),(-27,1),(-18,-4),(-29,-11),(-17,-11),(-25,-21),(-11,-15),
			(-7,-27),(0,-18),(7,-26),(10,-16),(24,-20),(16,-10),(25,-6),(15,-2),
			(9,-7),(3,-4),(-2,-8),(-8,-3),(-12,1)).cut()
		d.line(-14,-13,-7,-11,"464863",1.6).line(2,-17,8,-14,"464863",1.6).flat()
		if back:
			d.fill("171722",(-15,-6),(15,-6),(14,7),(0,10),(-14,7)).flat()
		return
	if n == "guts":
		# Guts (Berserk): siyah diken saç + ikonik beyaz tutam, kısık sağ göz, sert yüz yara izi.
		d.dot(-1,-2,15,14,"14141d").cut()
		if not back:
			d.fill("dca084",(-10,-5),(11,-8),(14,1),(13,9),(7,14),(-4,11),(-9,6)).cut()
			d.fill("f2be9e",(-6,-5),(10,-7),(14,1),(13,8),(7,13),(-4,9)).flat()
			# Burun üstünde enine yara izi!
			d.line(3,6,9,6,"b06458",1.2).flat()
			# Sağ göz kısık/kapalı, sol göz sert!
			d.line(-4,3,3,4,INK,2).flat()
			if not blink:
				d.fill(WHITE,(7,2),(13,1),(12,5),(7,5)).flat()
				d.dot(10,3.5,1.5,1.5,INK).flat()
			d.line(-4,-1,3,1,"14141d",2).line(6,1,13,-1,"14141d",2).flat()
			d.line(3,10,9,10,"7a3c3c",1.4).flat()
		d.fill("1c1c29",(-15,1),(-20,-7),(-14,-9),(-18,-18),(-8,-14),(-5,-22),(1,-15),
			(7,-22),(10,-15),(18,-15),(14,-8),(17,-2),(11,-6),(3,-8),(-5,-7),(-11,0)).cut()
		# İkonik beyaz saç tutamı (önde)!
		if not back:
			d.fill(WHITE,(2,-15),(7,-19),(9,-11),(4,-8)).flat()
		d.line(-11,-12,-3,-14,"484a66",1.5).flat()
		if back:
			d.fill("1c1c29",(-14,-6),(14,-6),(13,7),(0,9),(-13,7)).flat()
		return
	if n == "frieren":
		# Frieren: gümüş-beyaz uzun ikiz kuyruklar, sivri elf kulakları + kırmızı küpeler, zümrüt yeşil gözler.
		shade, hair, glint = "b4b8cf", "eef0fa", WHITE
		wave = 2.5*sin(t)
		# İki yanda sallanan uzun ikiz kuyruklar!
		for q in (-1, 1):
			d.fill(shade,(q*13,-4),(q*22,-2+wave),(q*24,14+wave),(q*16,17+wave),(q*11,5)).cut()
			d.fill(hair,(q*13,-5),(q*21,-3+wave),(q*22,12+wave),(q*16,15+wave),(q*12,4)).flat()
		d.dot(0,-2,16,15,shade).cut()
		# Sivri Elf kulakları + kırmızı damla küpeler!
		for q in (-1, 1):
			d.fill("ffdfc8",(q*13,2),(q*23,-1),(q*15,7)).cut()
			d.dot(q*15,8,1.6,2.2,"d93448").flat()
		if not back:
			d.fill("ffe6d8",(-9,-5),(12,-7),(14,3),(10,12),(2,14),(-7,10)).cut()
			for x, w in ((0,3.8),(10,3)):
				if not blink:
					d.dot(x,4,w,3.5,WHITE).dot(x+1,4,w-1,3.5,INK).flat()
					d.dot(x+1,5,w-1.4,2,"4cd98c").dot(x,3,1,1,WHITE).flat()
					d.line(x-w,1,x+w,1,INK,1.4).flat()
				else:
					d.line(x-w,5,x+w,5,INK,1.4).flat()
			d.line(4,10,8,10,"a46268",1).flat()
		d.fill(hair,(-16,4),(-17,-8),(-11,-16),(0,-18),(12,-15),(16,-6),(14,4),(9,-3),
			(3,-7),(-4,-7),(-10,-1),(-13,7)).cut()
		d.line(-10,-11,9,-12,glint,2).flat()
		if back:
			d.fill(hair,(-15,-5),(15,-5),(15,8),(0,10),(-15,8)).flat()
		return
	if n not in ("ram","rem"):
		return branch_head(d,n,back,blink,t)
	dark,hair,hi,scarf = {
		"ram": ("b45a72","f7a3b8","ffe0e8","7fd3b4"), "rem": ("3f5aa8","79a8f0","d4e6ff","ffcf5a"),
	}[n]
	d.dot(0,-2,17,16,dark).cut()
	d.b(-17,-3,34,15,hair,3).cut()
	if not back:
		d.dot(-10,5,4,4,"ea9988").dot(3,2,12.5,12,"ed9e85").flat()
		d.fill("ffdfc5",(-8,-4),(14,-6),(15,7),(9,13),(3,14),(-6,10)).flat()
		for x,w in ((0,4),(11,3)):
			if (n=="ram" and x) or (n=="rem" and not x):
				continue
			if not blink:
				d.dot(x,5,w,4,WHITE).dot(x,5,w-1,4,INK).flat()
				d.dot(x,6,w-1.3,2,light).dot(x-1,4,1,1,WHITE).shine()
			y = 6 if blink else 1
			d.line(x-w,y,x+w-1,y,INK,2).flat()
		d.line(5,10,9,10,"9e4a50").flat()
	q = 1 if n=="rem" else -1
	d.fill(hair,(-17,-3),(-11,-14),(1,-18),(14,-12),(17,0),(7,-3),(-6,-2),(-12,9)).flat()
	if not back:
		l,r = (-10,6) if q==1 else (5,16)
		d.fill(hair,(l,-6),(r,-6),(r,10),(l+4,11),(l,9)).flat()
		d.line(l+2,0,l+3,8,dark).line(l+6,-2,l+7,6,hi).flat()
	d.line(-10,-9,9,-10,hi,2).flat()
	# Başörtüsü gibi bağlanmış puantiyeli temizlik bezi, düğümü ensede.
	if n == "rem" and not back:
		d.fill("fff4e2",(4,-14),(9,-14),(7,-23)).cut()
	d.fill(scarf,(-17,-6),(-14,-14),(-4,-19),(6,-19),(15,-14),(17,-8),(8,-12),(-4,-12),(-12,-8)).cut()
	for x,y in ((-10,-13),(-2,-16),(6,-16),(12,-12)):
		d.dot(x,y,1.3,1.3,PAPER)
	d.flat()
	wave = 2*sin(t)
	d.fill(scarf,(-15,-9),(-24,-12+wave),(-22,-6+wave),(-16,-6)).cut()
	d.fill(scarf,(-15,-8),(-21,-1+wave),(-17,0+wave),(-14,-6)).cut()
	return


def costume(d,n,back):
	base,metal,lining,edge,light = ANIME[n]
	if n in ("ram","rem"):
		# Hizmetçi fırfırı yerine temizlikçi tulumu ve ön cepli iş önlüğü.
		d.fill(base,(-11,-4),(11,-4),(13,16),(-13,16)).cut()
		if not back:
			d.fill(PAPER,(-7,1),(7,1),(9,15),(-9,15)).cut()
			d.b(-5,7,10,6,edge,1).flat()
			d.line(-6,-4,-6,2,edge,2).line(6,-4,6,2,edge,2).flat()
			d.dot(-6,2,1.2,1.2,GOLD).dot(6,2,1.2,1.2,GOLD).flat()
		else:
			d.line(-6,-4,6,6,edge,2).line(6,-4,-6,6,edge,2).flat()
		d.line(-10,12,10,12,INK,2).flat()
	elif n=="kyouma":
		# Beyaz laboratuvar önlüğü (önü açık), açık gri tişört, göğüs cebinde kırmızı kalem, siyah kemer + pirinç toka.
		if not back:
			d.fill(metal,(-5,-5),(5,-5),(6,13),(-6,13)).flat()
			d.line(-6,11,6,11,INK,3).b(-2,10,4,3,GOLD).flat()
			# Önlüğün sol ve sağ yakaları.
			d.fill(base,(-11,-5),(-4,-5),(-5,16),(-12,16)).cut()
			d.fill(base,(4,-5),(11,-5),(12,16),(5,16)).cut()
			d.line(-4,-5,-6,3,"bfc6d8",1.2).line(4,-5,6,3,"bfc6d8",1.2).flat()
			# Sol göğüs cebindeki ikonik kırmızı kalem!
			d.b(5,0,5,5,"d8dde8",1).flat()
			d.line(8,-3,9,1,"e62e3d",2).flat()
		else:
			d.line(-10,8,10,8,"bfc6d8",2).line(0,-4,0,15,"d4dae8",1).flat()
	elif n=="daru":
		# Zeytin yeşili tişört, küçük baskı ve kot pantolon kemeri.
		if not back:
			d.b(-6,0,12,6,"3a5233",1).flat()
			d.dot(-2,3,1.5,1.5,metal).dot(2,3,1.5,1.5,light).flat()
		d.line(-11,13,11,13,INK,2.5).flat()
	elif n=="braun":
		# Sarı tişört üstüne yeşil CRT tamir önlüğü ve kırmızı kalp ("I ♥ CRT").
		d.fill(metal,(-11,-6),(11,-6),(10,2),(-10,2)).flat()
		d.fill(base,(-9,-2),(9,-2),(12,16),(-12,16)).cut()
		d.line(-7,-6,-7,-1,base,2).line(7,-6,7,-1,base,2).flat()
		if not back:
			d.dot(-1.5,3,2.2,2.2,edge).dot(1.5,3,2.2,2.2,edge).fill(edge,(-3.5,4),(3.5,4),(0,8)).flat()
			d.line(-6,10,6,10,light,1.2).flat()
	elif n=="kurisu":
		# Beyaz gömlek, kırmızı kravat, açık haki ceket.
		if not back:
			d.fill(metal,(-6,-5),(6,-5),(5,12),(-5,12)).flat()
			d.fill(edge,(-2,-4),(2,-4),(3,9),(0,12),(-3,9)).cut()
			d.fill(base,(-11,-5),(-5,-5),(-6,14),(-12,14)).cut()
			d.fill(base,(5,-5),(11,-5),(12,14),(6,14)).cut()
		d.line(-10,13,10,13,INK,2).flat()
	elif n=="sunraku":
		# Çıplak atletik gövde, Lycagon'un siyah-mor lanet izleri, mavi şort ve kahverengi kemer.
		d.fill(lining,(-11,10),(11,10),(12,17),(-12,17)).cut()
		d.line(-11,10,11,10,"6e4228",3).b(-2,9,4,3,GOLD).flat()
		# Lycagon lanet izleri (göğüste ve sırtta koyu kıvrımlı damga).
		d.line(-8,-3,-1,2,"241b36",2.5).line(-1,2,7,-2,"241b36",2).line(-4,4,4,7,"4a2d6b",2).flat()
		d.dot(4,0,1.5,1.5,"241b36").flat()
	elif n=="light":
		# Bej okul ceketi, beyaz gömlek, kırmızı kravat!
		if not back:
			d.fill(metal,(-5,-5),(5,-5),(4,11),(-4,11)).flat()
			d.fill(edge,(-2,-4),(2,-4),(2.5,9),(0,12),(-2.5,9)).cut()
			d.fill(base,(-11,-5),(-4,-5),(-5,16),(-12,16)).cut()
			d.fill(base,(4,-5),(11,-5),(12,16),(5,16)).cut()
			d.dot(-6,6,1,1,INK).dot(-6,10,1,1,INK).flat()
		d.line(-10,14,10,14,lining,2).flat()
	elif n=="elle":
		# Bol uzun kollu beyaz tişört, mavi kot pantolon.
		d.fill(base,(-12,-5),(12,-5),(13,13),(-13,13)).cut()
		d.line(-6,3,5,4,"d2d8e8",1.2).line(-8,9,7,8,"d2d8e8",1.2).flat()
		d.fill(lining,(-10,12),(10,12),(11,17),(-11,17)).cut()
	elif n=="ryuk":
		# Siyah deri şeritli shinigami gövdesi, omuzda kara tüyler, gümüş kemer tokası.
		d.fill("161520",(-13,-7),(13,-7),(16,0),(-16,0)).cut()
		d.line(-9,-2,9,8,"4c4e66",2).line(9,-2,-9,8,"4c4e66",2).flat()
		d.line(-11,12,11,12,"161520",3).b(-3,10,6,4,"c8d0de",1).flat()
	elif n=="gojo":
		# Yüksek yakalı koyu lacivert Jujutsu üniforması + altın yaka düğmesi.
		d.fill("171a30",(-10,-8),(10,-8),(9,-2),(-9,-2)).cut()
		d.line(0,-4,0,15,"141626",1.5).flat()
		if not back:
			d.dot(3,-3,1.8,1.8,GOLD).dot(3,5,1.3,1.3,GOLD).flat()
		d.line(-10,14,10,14,"141626",2).flat()
	elif n=="luffy":
		# Önü açık kırmızı yelek, göğüste X yara izi, sarı kuşak, mavi şort!
		if not back:
			d.fill("ffdab8",(-6,-5),(6,-5),(6,11),(-6,11)).flat()
			# Göğüsteki ikonik X yara izi!
			d.line(-3,-1,3,5,"b85e52",1.5).line(3,-1,-3,5,"b85e52",1.5).flat()
			d.fill(base,(-11,-5),(-4,-5),(-5,12),(-12,12)).cut()
			d.fill(base,(4,-5),(11,-5),(12,12),(5,12)).cut()
			d.dot(-6,2,1.3,1.3,GOLD).dot(-6,7,1.3,1.3,GOLD).flat()
		d.fill(edge,(-11,9),(11,9),(12,14),(-12,14)).cut()
		d.fill(lining,(-11,13),(11,13),(12,18),(-12,18)).cut()
	elif n=="zoro":
		# Açık koyu yeşil ceket, açık yeşil haramaki bel kuşağı, kırmızı kuşak!
		if not back:
			d.fill("1f4732",(-11,-5),(11,-5),(12,8),(-12,8)).flat()
			d.line(-4,-5,4,6,"528c5c",2).flat()
		d.fill("6ab04c",(-11,6),(11,6),(11,12),(-11,12)).cut()
		d.fill(edge,(-12,11),(12,11),(12,15),(-12,15)).cut()
	elif n=="naruto":
		# Turuncu-siyah ninja ceketi, beyaz yaka, fermuar ve sırtta kırmızı spiral!
		d.fill("232333",(-11,-5),(11,-5),(10,2),(-10,2)).flat()
		d.fill(WHITE,(-9,-6),(9,-6),(7,-2),(-7,-2)).cut()
		if not back:
			d.line(0,-2,0,15,WHITE,1.5).flat()
		else:
			d.e(0,6,4.5,4.5,"d93232").cut().dot(0,6,2,2,WHITE).flat()
		d.line(-10,14,10,14,"232333",2.5).flat()
	elif n=="goku":
		# İkonik turuncu dövüş gi'si, lacivert atlet, lacivert kuşak ve beyaz arma!
		d.fill(metal,(-7,-6),(7,-6),(5,2),(-5,2)).flat()
		d.line(-9,-5,0,5,INK,1.4).line(9,-5,0,5,INK,1.4).flat()
		if not back:
			d.dot(5,3,2.5,2.5,WHITE).dot(5,3,1,1,INK).flat()
		else:
			d.dot(0,3,4.5,4.5,WHITE).dot(0,3,2,2,INK).flat()
		d.fill(metal,(-12,10),(12,10),(12,14),(-12,14)).cut()
	elif n=="guts":
		# Kara Berserker zırhı: keskin metal plakalar, çapraz bıçak kayışı!
		d.fill("1e1f2e",(-12,-6),(12,-6),(13,16),(-13,16)).cut()
		d.line(-10,-3,10,11,"6e4234",3).flat()
		d.line(-10,0,10,0,"5a6078",1.6).line(-9,7,9,7,"5a6078",1.6).flat()
		d.line(-11,13,11,13,edge,2).flat()
	elif n=="frieren":
		# Altın şeritli beyaz büyücü pelerini/ceketi, çizgili kazak, altın kemer!
		d.fill(base,(-13,-6),(13,-6),(15,5),(8,8),(0,4),(-8,8),(-15,5)).cut()
		d.line(-14,4,0,2,metal,1.8).line(0,2,14,4,metal,1.8).flat()
		if not back:
			d.fill("40455e",(-6,5),(6,5),(6,13),(-6,13)).flat()
			d.line(-5,8,5,8,WHITE,1.5).line(-5,11,5,11,WHITE,1.5).flat()
		d.line(-10,14,10,14,metal,2).flat()
	elif n=="subaru":
		d.fill(lining,(-11,-6),(11,-6),(10,3),(2,0),(0,3),(-9,3)).flat()
		d.line(-9,3,-2,0,edge,2).line(3,0,9,3,edge,2).flat()
		d.line(-9,15,9,15,"b4b6ce",2).flat()
		if not back:
			d.line(0,-4,0,15,lining,1).dot(0,4,1,2,lining).flat()
			d.line(3,8,4,5,lining).line(4,5,6,8,lining).line(6,8,7,5,lining).flat()
	elif n=="aldebaran":
		d.b(-3,0,7,12,"efb48b").flat()
		d.line(-10,11,9,11,INK,4).b(-2,9,5,4,GOLD).flat()
		d.fill(edge,(-12,-7),(12,-7),(17,5),(3,0),(1,6),(-7,0),(-17,4)).cut()
	elif n=="reinhard":
		d.fill("24213d",(-9,-9),(10,-9),(-2,6)).cut()
		d.line(-8,-5,-3,5,edge,2).line(1,-5,1,2,"a4baff",1).flat()
		for i in range(3):
			d.dot(6-i*3,2+i*2,1,1,GOLD).flat()
		d.line(10,-3,-6,8,edge,2).line(-9,11,9,11,INK,3).flat()
		d.b(-2,10,5,3,GOLD).flat()
	elif n in ("subaru_hinc","subaru_obur"):
		d.fill(lining,(-11,-3),(-4,2),(0,15),(-10,14)).flat()
		d.r(-11,-4,10,-5,edge,5).cut().line(-8,-3,4,0,"db6329",2).flat()
		d.line(-6,0,2,2,"ffda76",2).flat()
		if n=="subaru_obur":
			d.fill("f6dfa5",(-3,2),(5,1),(1,10)).flat()
			d.line(7,3,1,14,"163431",2).flat()
	elif n=="subaru_istif":
		d.fill(metal,(-9,-6),(9,-6),(1,9)).flat()
		d.line(-8,0,-2,9,lining,2).line(8,0,2,9,lining,2).flat()
		d.line(-8,12,8,12,lining,2).dot(0,12,1,1,GOLD).flat()
		d.line(0,-2,0,5,INK,1).flat().dot(0,4,1.5,2,light).shine()
	elif n=="subaru_uyku":
		d.line(-9,14,8,2,"7b29c3",5).flat()
		d.fill(edge,(-14,-9),(0,-4),(14,-9),(7,7),(-7,7)).cut()
		d.fill(metal,(-5,-4),(5,-4),(2,1),(4,8),(-4,8),(-2,1)).flat().dot(0,1,2,2,light).shine()
	else:
		d.fill("482932",(-16,-9),(14,-9),(8,1),(0,5),(-9,2)).cut()
		d.line(0,4,0,14,edge,2).line(-12,-4,0,4,edge,2).line(0,4,10,-4,edge,2).flat()
		d.line(-6,12,7,14,INK,3).dot(3,13,1,1,"ff3c38").flat()


def runner(name, f, phase):
	"""Disket'in gövdesini kullanmadan aynı zemin ve el noktalarında koşan insan figürü."""
	_, face, x, y, lean, reach, drop, a, feet = pose(f)
	base, metal, lining, edge, light = PEOPLE[name]
	s = Lab3(112,104,power=.55)
	d = Pin(s, x, y, lean*.75)
	back = face is None
	t = tau*phase/PHASES
	swing = sin(t+a)*3
	# Atkının ucu hareketin tersine savrulur. Her fazda ikinci bir dalga ilerler.
	end = -min(43,reach+10)
	if name=="reinhard":
		for k in (0,8):
			d.fill("d4dcff" if k else WHITE,(-7,5),(5,13),(end+k,23+k+swing),(-16,13+k)).cut()
			d.line(-7,10,end+k+4,21+k+swing,edge,1).flat()
	elif name=="subaru_kibir":
		d.fill("8c4228",(-5,-5),(-22,-10),(end-4,9+swing),(-9,19)).cut()
		d.fill(lining,(-5,-6),(-18,-7),(end-4,3+swing),(end-1,17+swing),(-9,13)).cut()
		d.line(end,14+swing,-10,11,edge,2).flat()
	elif name=="kyouma":
		# Uzun beyaz laboratuvar önlüğü eteği: koşarken geriye, zıplarken kanat gibi, düşüş/merdivende yukarı savrulur!
		if back:
			billow = -10 + 4*sin(t*2)
			d.fill("d6dce8",(-12,2),(12,2),(19,24+billow),(8,20+billow),(0,26+billow),(-8,20+billow),(-19,24+billow)).cut()
			d.fill(WHITE,(-10,0),(10,0),(16,22+billow),(6,18+billow),(0,24+billow),(-6,18+billow),(-16,22+billow)).cut()
		elif f == 12:
			# Zıplarken önlük iki yana kanat gibi açılır.
			d.fill("d6dce8",(-10,2),(10,2),(24,20),(8,18),(-8,18),(-24,20)).cut()
			d.fill(WHITE,(-9,0),(9,0),(21,18),(6,16),(-6,16),(-21,18)).cut()
		elif f == 13:
			# Düşerken önlük yukarı doğru dalgalanır.
			d.fill("d6dce8",(-10,0),(10,0),(20,-6+swing),(-22,-4-swing)).cut()
			d.fill(WHITE,(-8,2),(8,2),(17,-2+swing),(-19,0-swing)).cut()
		else:
			d.fill("d6dce8",(-8,0),(8,2),(14,22),(-10,20),(end+4,26+swing),(end+10,15+swing),(end-2,18+swing)).cut()
			d.fill(WHITE,(-8,0),(6,2),(11,20),(-9,18),(end+6,23+swing),(end+11,13+swing),(end,15+swing)).cut()
	elif name=="kurisu":
		# Uzun kızıl-kestane saç dalgası.
		d.fill("9c382c",(-6,-10),(6,-10),(10,12),(-8,12),(end+16,14+swing),(-14,6+swing)).cut()
	elif name=="ryuk":
		# Ryuk'un parçalı kara shinigami kanatları!
		flap_w = 5*sin(t*2 + a)
		if back:
			for side in (-1, 1):
				d.fill("14131d",(side*4,-4),(side*26,-16+flap_w),(side*30,2+flap_w),(side*20,0),(side*24,14+flap_w),(side*10,8)).cut()
		else:
			d.fill("14131d",(-4,-6),(-24,-18+flap_w),(end-2,-2+swing),(-18,0),(end+4,12+swing),(-10,10)).cut()
			d.line(-8,-6,end+4,-2+swing,"3d3f54",1.4).flat()
	elif name=="guts":
		# Guts'ın rüzgârda savrulan yırtık kara pelerini!
		d.fill("14141f",(-8,-7),(8,-4),(12,20),(-12,18),(end-4,24+swing),(end+4,14+swing),(end-6,12+swing)).cut()
		d.line(-9,-2,end+2,16+swing,"3d3e52",1.5).flat()
	elif name=="zoro":
		# Belinde 3 katanadan ikisinin kını arkadan uzanır!
		d.line(-4,11,-24,18+swing*.3,"1a1a26",4).line(-4,13,-22,23+swing*.3,"d9323b",3.5).flat()
		d.dot(-24,18+swing*.3,2,2,GOLD).dot(-22,23+swing*.3,2,2,WHITE).flat()
	elif name=="goku":
		# Savrulan lacivert kuşak uçları!
		d.tube(metal,3.5,(-6,12),(-17,15+swing),(-27,12-swing),end=2).cut()
	elif name=="frieren":
		# Büyücü pelerininin arka eteği.
		d.fill(base,(-9,2),(9,2),(13,20),(-13,20)).cut()
		d.line(-12,18,12,18,metal,2).flat()
	elif name in ("subaru_obur","subaru_uyku","aldebaran"):
		cloth = edge if name=="aldebaran" else lining
		d.fill(cloth,(-8,-8),(8,-4),(15,21),(-11,16),(end+8,22+swing),(end+12,14+swing),(end,16+swing)).cut()
		d.line(-10,-3,end+6,13+swing,edge,2).flat()
	if name=="subaru_hinc":
		tuck = max(0,-x)
		d.tube(edge,4,(-6,-6),(-19,-8+swing),(-30,-4+swing),(-40+tuck,6-swing),(-46+tuck,4-swing),end=6).cut()
		d.line(-20,-10+swing,-30,-6+swing,"ffd666",2).flat()
	elif name not in ANIME:
		d.fill(edge,(-3,-7),(-20,-6+swing),(end,-14+drop*.46-swing),(end+7,-6+drop*.43-swing),
			(end,-3+drop*.43-swing),(-18,2+swing),(-3,1)).cut()
		d.line(-12,-4,-20,-4+swing,metal,2).flat()
	if name == "gelgit":
		d.tube("187ec1",7,(-7,-21),(-22,-26),(-30,-10+swing),(-37,0+swing),(-42,-3+swing),end=1).cut()
		d.line(-24,-20,-29,-10+swing,"72ffff",3).flat()
	if name == "saatci_istif":
		for i in range(12):
			u = t/6+i*tau/12
			d.line(22*cos(u),-15+22*sin(u),26*cos(u),-15+26*sin(u),light,2).shine()
	# Geçişte bacaklar aynı uzunlukta kalır, ayaklar parkur zeminine basar.
	for j,leg in enumerate(feet):
		fx, fy = leg[2:4]
		hx,hy = d.pt(5 if j else -5,13)
		kx,ky = (hx+fx)/2 + (max(0,44-fy)*.6 if not back else 0), (hy+fy)/2
		p = Pin(s)
		p.tube("f0c29e" if name in ("sunraku","luffy") else lining,4,(hx,hy),(kx,ky),(fx,fy-4),end=3).cut()
		if name == "kyouma":
			boot = "3a9e58"
		elif name == "sunraku":
			boot = "e6b38c"
		elif name == "elle":
			boot = "f2f3fa"
		elif name in ("daru","luffy"):
			boot = "8c5d3c"
		elif name == "goku":
			boot = "2952b8"
		elif name == "light":
			boot = "362822"
		else:
			boot = "242239" if name.startswith("subaru") or name in ("reinhard","kurisu","braun","ryuk","gojo","zoro","naruto","guts","frieren") else base
		sole = "256b3a" if name=="kyouma" else ("d93232" if name=="goku" else ("dfe2eb" if name=="elle" else edge))
		p.r(fx-2,fy-3,fx+4,fy-3,boot,3).cut().line(fx-3,fy-1,fx+6,fy-1,sole,2).flat()
	if name == "daru":
		d.p(base,(-13,-5),(13,-5),(11,6),(14,16),(-14,16),(-11,5)).cut()
	else:
		d.p(base,(-10,-5),(10,-5),(8,6),(12,16),(-12,16),(-8,5)).cut()
	if name in ANIME:
		costume(d,name,back)
	else:
		d.fill(lining,(-8,-3),(6,2),(3,15),(-12,15)).flat()
		d.line(-7,-2,7,13,metal,2).line(-9,10,9,10,edge,2).flat()
	if name in ("kor","gelgit","saatci_kibir","saatci_uyku"):
		d.p(base,(-8,9),(8,9),(16,19),(-15,18)).cut().line(-11,16,12,17,edge,2).flat()
	for q in (-1,1):
		if name == "kyouma":
			# Hououin Kyouma'ya özel duruşlar: beklerken kapaklı telefon, zıplarken chuunibyou pozu, merdivende tek el havalı kayış!
			if back:
				ax, ay = (16, -15 + 4*cos(a)) if q == 1 else (-15, -5 + 3*sin(a))
			elif f < 4:
				ax, ay = (10, -14 + sin(t)) if q == 1 else (-13, 9)
			elif f == 12:
				ax, ay = (17, -23) if q == 1 else (-8, -14)
			elif f == 13:
				ax, ay = q*20, -11
			elif 4 <= f < 12:
				ax, ay = q*15*cos((f-4)*tau/8), 6+q*5*sin((f-4)*tau/8)
			else:
				ax, ay = q*14, 4
		elif back:
			ax, ay = q*14,-9+q*8*cos(a)
		elif 4 <= f < 12:
			ax, ay = q*15*cos((f-4)*tau/8), 6+q*5*sin((f-4)*tau/8)
		elif f in (12,13,24,25):
			ax, ay = q*18,-9 if f in (13,25) else 4
		else:
			ax, ay = q*11,8+swing*.35
		if name=="aldebaran" and q==1:
			continue
		sleeve = {"subaru":lining,"subaru_istif":metal,"aldebaran":"efb48b","braun":metal,"sunraku":base,"luffy":"ffdab8","goku":"ffdbb8","naruto":edge}.get(name,base)
		hand_color = ("28243b" if name in ("reinhard","guts") else ("e3a582" if name=="braun" else ("d6dce8" if name=="ryuk" else ("f7f8fc" if name=="elle" else "ffdbba")))) if name in ANIME else metal
		d.r(q*8,-2,ax,ay,sleeve,4,3).cut().e(ax,ay,3.5,4,hand_color).cut()
		if name=="goku":
			# Goku'nun mavi bileklikleri!
			d.e(ax-q*2,ay-1,2.6,3.2,metal).cut()
		if name=="light" and q==-1 and not back and f < 4:
			# Elinde siyah Death Note defteri!
			d.b(ax-4,ay-2,7,9,"161620",1).cut().line(ax-2,ay+1,ax+1,ay+1,WHITE,1).flat()
		if name=="kyouma" and q==1 and (f < 4 or back):
			# Kapaklı cep telefonu (El Psy Kongroo!).
			d.b(ax-1,ay-6,4,7,"232433",1).cut().dot(ax+1,ay-4,1,1,light).shine()
		if name=="subaru":
			d.line(q*10,-2,ax+q*2,ay-2,edge,1).flat()
		if name=="reinhard":
			d.fill(GOLD,(q*14,-3),(q*10,0),(q*7,-3),(q*10,5)).cut()
			d.dot(q*10,0,1,2,"fffcc5").flat()
		if name == "tunc":
			d.e(q*11,-1,6,5,metal).cut()
	if name not in ANIME:
		d.r(-10,-3,9,-4,edge,4).cut()
	branch = name.startswith("subaru") or name in ("reinhard","kyouma","kurisu","light","elle","ryuk","gojo","zoro","guts")
	head = Pin(s,*d.pt(0,(-20 if branch else -17)+sin(t)),lean*.58)
	(anime_head if name in ANIME else runner_head)(head,name,back,f == 22 or (phase == 5 and f < 4),t)
	if branch:
		d.dot(-8,-2,1,1,light).shine()
	else:
		d.dot(-7,0,2,2,light).shine()
	return s.pages()


def body(name, f, phase):
	if name in PEOPLE:
		return runner(name,f,phase)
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
	if name in ("rem","ram"):
		# Zincirli ağır paspas / fırça başlığı (gürz siluetini temizlik aletiyle saklar).
		for x in range(-9,16,6):
			d.e(x,0,4,2,c).cut()
		for j in range(10):
			u = tau*j/10
			d.line(22,0,22+13*cos(u),13*sin(u),PAPER if j%2 else trim,2.5).flat()
		d.e(22,0,8,8,base).cut().dot(22,0,3.5,3.5,eye).shine()
	elif name == "kyouma":
		# Gelecek Aleti #6 (Işın Kılıcı) + Nixie tüpü kabzası!
		d.b(-14,-6,12,12,"3a2f40",2).cut()
		d.b(-11,-4,6,8,"23171b",1).flat()
		d.line(-8,-3,-8,3,eye,2).shine()
		d.p("ff3b30" if f==0 else c,(-2,-4),(28,-3),(35,0),(28,3),(-2,4)).cut()
		d.line(0,0,30,0,WHITE,1.8).shine()
	elif name == "daru":
		# Retro mekanik klavye kılıcı.
		d.b(-10,-7,38,14,"d9d2be",2).cut()
		for x in range(-6,24,5):
			d.b(x,-4,3,3,"525060",1).b(x,1,3,3,"525060",1).flat()
		d.dot(23,-3,1.5,1.5,eye).shine()
	elif name == "braun":
		# Ağır CRT tüp / anahtar.
		d.r(-12,0,18,0,"596275",4).cut()
		d.p("424b5c",(12,-10),(30,-12),(34,-4),(24,-2),(24,3),(34,5),(28,12),(12,9)).cut()
		d.dot(18,0,3.5,3.5,eye).shine()
	elif name == "kurisu":
		# Parlak laboratuvar neşteri / kızıl çatal-bıçak.
		d.p(c,(-10,-3),(18,-4),(34,0),(16,4),(-10,3)).cut()
		d.line(-10,0,24,0,trim,1.5).flat().r(-10,-7,-10,7,trim,2).cut()
		d.dot(-10,0,2.5,2.5,eye).shine()
	elif name == "sunraku":
		# Vorpal / Togetsu hilal hançeri!
		d.p("262436" if f==0 else c,(-10,-3),(10,-7),(26,-6),(35,2),(22,2),(8,4),(-10,3)).cut()
		d.line(-6,-4,28,-3,WHITE,1.5).flat()
		d.r(-10,-7,-10,7,GOLD,2).cut().dot(26,-2,2.2,2.2,eye).shine()
	elif name == "light":
		# Siyah Death Note kabzalı dev dolma kalem!
		d.b(-14,-8,11,16,"181822",1).cut().line(-11,-4,-6,-4,WHITE,1).flat()
		d.p(c,(-3,-4),(22,-5),(35,0),(22,5),(-3,4)).cut()
		d.line(-2,0,30,0,trim,1.6).flat().dot(28,0,2,2,eye).shine()
	elif name == "elle":
		# Dev tatlı çatalı + ucunda çilekli pasta dilimi!
		d.r(-12,0,16,0,"cfd6e6",3).cut()
		for y in (-5,0,5):
			d.line(14,y,30,y,"eef2fa",2)
		d.flat()
		d.p(WHITE,(18,-7),(31,-4),(31,6),(18,7)).cut()
		d.line(19,0,30,0,"f55b70",2).flat().dot(23,-7,3,3,"e02a36").shine()
	elif name == "ryuk":
		# Shinigami tırpanı + kabzasında parlak kırmızı elma!
		d.r(-12,0,24,0,"242230",3).cut()
		d.p(c,(14,-3),(33,-4),(26,15),(18,7),(19,1)).cut()
		d.e(-4,0,6,6,"e02a36").cut().dot(-6,-2,1.5,1.5,WHITE).dot(-4,-6,1.5,2,"52b848").flat()
		d.dot(26,5,2,2,eye).shine()
	elif name == "gojo":
		# Sonsuzluk / Mor Boşluk (Hollow Purple) enerji kılıcı!
		d.p("9d4dff" if f==0 else c,(-10,-3),(22,-5),(34,0),(22,5),(-10,3)).cut()
		d.line(-6,0,28,0,WHITE,2).shine()
		d.e(20,0,6,6,"9d4dff").cut().dot(17,-3,2.5,2.5,"ff3b5c").dot(23,3,2.5,2.5,eye).shine()
	elif name == "luffy":
		# Anime klasiği dev kemikli et sopası!
		d.r(-12,0,30,0,PAPER,3).cut()
		d.e(30,-3,3,3,PAPER).e(30,3,3,3,PAPER).cut()
		d.e(10,0,15,9,"a84e2c").cut().e(10,-2,11,5,"cc6b43").flat()
		d.line(2,-5,6,6,"7a331a",1.5).line(12,-6,16,6,"7a331a",1.5).flat()
	elif name == "zoro":
		# Enma: altın kabzalı, mor auralı kara katana!
		d.p("262436" if f==0 else c,(-10,-3),(26,-4),(35,-1),(24,2),(-10,2)).cut()
		d.line(-8,1,29,0,eye,1.8).shine()
		d.e(-10,0,3.5,7,GOLD).cut()
	elif name == "naruto":
		# Ninja Kunai + ucunda dönen parlak mavi Rasengan!
		d.r(-12,0,8,0,"2c2e3d",3).cut()
		d.p("9aa4b8",(6,-5),(22,0),(6,5)).cut()
		d.e(23,0,9,9,eye).cut().e(23,0,6,6,WHITE).shine()
	elif name == "goku":
		# Kırmızı Güç Sopası (Nyoibo) + Kamehameha parıltısı!
		d.b(-12,-3,42,6,"d92b2b",1).cut()
		d.line(-10,-1,28,-1,"ff6b6b",1.5).flat()
		d.e(29,0,6,6,eye).cut().dot(29,0,3,3,WHITE).shine()
	elif name == "guts":
		# Ejderha Biçen (Dragonslayer): DEV demir kütlesi kılıç!
		d.p("46495c" if f==0 else c,(-10,-8),(24,-8),(36,0),(24,8),(-10,8)).cut()
		d.p("8a90a8",(-8,-5),(22,-5),(32,0),(22,5),(-8,5)).flat()
		d.line(-8,0,32,0,"2b2d3b",2).flat().b(-13,-10,5,20,"2b2d3b",1).cut()
	elif name == "frieren":
		# Frieren'in kızıl mücevherli hilal büyü asası!
		d.r(-12,0,22,0,"a6323c",2.8).cut()
		d.p(GOLD,(15,-10),(28,-9),(34,0),(28,9),(15,10),(22,5),(25,0),(22,-5)).cut()
		d.e(23,0,5,5,"e02a36").cut().dot(21,-2,1.5,1.5,WHITE).shine()
	elif name in ANIME:
		d.p(c,(-10,-4),(23,-4),(34,-9 if name=="aldebaran" else 0),(20,4),(-10,4)).cut()
		d.line(-10,1,22,1,base,2).flat().r(-10,-9,-10,9,GOLD if name=="reinhard" else trim,2).cut()
		d.dot(-10,0,3,3,eye).shine()
	elif name in PEOPLE:
		# Saat ibresi, dalga, anahtar ve balta.
		if name == "tunc":
			d.r(-12,0,22,0,base,3).cut().p(c,(8,-5),(24,-15),(31,-4),(31,6),(24,15),(8,6)).cut()
		elif name == "kor":
			d.r(-12,0,21,0,c,3).cut().p(trim,(12,-6),(24,-10),(32,-8),(23,-4),(23,3),(32,7),(20,10),(12,6)).cut()
		elif name == "gelgit":
			d.p(c,(-12,-3),(8,-9),(27,-6),(34,-11),(28,1),(15,6),(-12,4)).cut()
		else:
			d.p(c,(-10,-4),(12,-4),(18,-8),(34,0),(18,8),(12,4),(-10,4)).cut()
		d.line(-10,0,20,0,base,2).flat().e(-10,0,8,8,trim).cut().dot(-10,0,5,5,lining).flat()
		d.line(-10,-4,-10,0,eye,2).line(-10,0,-7,2,eye,2).shine()
	elif name.startswith("geri"):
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
