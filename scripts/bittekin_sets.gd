extends RefCounted
## Bittekin'in ve Halis'in filmlerindeki mekânlar, mürekkeple. BittekinInk.piece("s_<ad>") buradaki `_s_<ad>` işlevini çağırır.
## Mekânlar ekran ölçüsündedir (640x360); hareketli olan (ışık, yağmur, pencere) film dosyasında çizilir.

const Pen := preload("res://scripts/ink_pen.gd")
const NIGHT := Pen.NIGHT
const GOLD := Color("e8b04a")
const WOOD := Color("3b2219")
const WOOD_LIT := Color("7a4527")


# ---------------------------------------------------------------- köy

static func _s_ay(p: Pen) -> void:
	p.flat(p.oval(Vector2.ZERO, 64, 64), Color("f6e3b0"))
	p.flat("-64,0 -45,-45 0,-64 -22,-40 -30,0 -18,44 0,64 -45,45 z", Color("d9b878"))
	for pit: Array in [[18, -22, 10], [30, 14, 7], [-6, 20, 12], [4, -44, 5], [12, 42, 6]]:
		p.flat(p.oval(Vector2(pit[0], pit[1]), pit[2], pit[2] * 0.8), Color("d9b878"))
		p.brush(p.oval(Vector2(pit[0], pit[1]), pit[2], pit[2] * 0.8, 0.0, PI * 0.8, PI), 1.6, Color("9a7a4a"), 0.4, 0.4)


static func _s_dag(p: Pen) -> void:
	p.flat("/ -40,250 30,204 84,226 150,168 214,216 270,186 338,232 402,176 470,214 540,160 610,212 700,190 700,420 -40,420 z", Color("241a2e"))
	for ridge in ["150,168 170,196 164,226", "402,176 424,204 420,226", "540,160 566,196 560,222", "30,204 50,224"]:
		p.brush(ridge, 5.0, Color("150f1d"), 0.1, 0.8)


# Evler: i'nci evin penceresi film dosyasındaki WINDOWS ile aynı yerdedir.
static func _s_evler(p: Pen) -> void:
	for house: Array in [[-10, 96, 66, 1], [74, 78, 92, 0], [452, 84, 88, 1], [548, 104, 70, 0]]:
		_ev(p, house[0], 300.0, house[1], house[2], house[3] == 1)
	_ev(p, 178, 300, 78, 60, false)
	_ev(p, 386, 300, 74, 54, true)
	# Dükkân ortada, öbürlerinden alçak ve geniş.
	p.form("/ 268,300 268,232 380,232 380,300 z", WOOD, 3.0)
	p.flat("/ 268,300 268,232 300,232 292,300 z", Color("1c100e"))
	p.form("/ 256,234 276,206 372,206 392,234 z", Color("5a2a1c"), 3.0)
	for x in [284, 304, 324, 344, 364]:
		p.brush("%d,208 %d,232" % [x, x + (x - 324) * 0.16], 2.4, NIGHT, 0.0, 0.3)
	p.brush("278,207 370,207", 2.0, Color("d98a4a"), 0.2, 0.3)
	p.form("/ 286,240 362,238 363,252 287,254 z", Color("a3211b"), 2.4)
	p.write("BERBER", Vector2(324, 251), 10.0, Color("f7dca0"), 1.9, 0.5, 1)
	p.flat("/ 334,262 358,262 358,300 334,300 z", Color("120a0a"))


static func _ev(p: Pen, x: float, floor_y: float, wide: float, tall: float, left: bool) -> void:
	var top := floor_y - tall
	p.form("/ %f,%f %f,%f %f,%f %f,%f z" % [x, floor_y, x + 2, top, x + wide - 2, top, x + wide, floor_y], Color("33201f"), 3.0)
	p.flat("/ %f,%f %f,%f %f,%f %f,%f z" % [x, floor_y, x + 2, top, x + wide * 0.4, top, x + wide * 0.32, floor_y], Color("170d10"))
	var peak := x + wide * (0.42 if left else 0.58)
	p.form("/ %f,%f %f,%f %f,%f %f,%f z" % [x - 12, top + 7, peak - 6, top - wide * 0.52, peak + 8, top - wide * 0.5, x + wide + 12, top + 5], Color("1a1016"), 3.0)
	for i in 4:
		var t := 0.2 + i * 0.2
		p.brush("%f,%f %f,%f" % [lerpf(peak, x + wide + 8, t), lerpf(top - wide * 0.46, top + 4, t), lerpf(peak, x + wide * 0.5, t * 0.7), top + 3], 1.8, Color("4a2a26"), 0.2, 0.7)
	p.brush("%f,%f %f,%f" % [peak + 6, top - wide * 0.5, x + wide + 11, top + 4], 2.2, Color("c9925a"), 0.2, 0.5)
	for i in 3:
		p.brush("%f,%f %f,%f" % [x + wide * 0.5 + i * 9, top + 14 + i * 13, x + wide * 0.5 + 16 + i * 9, top + 13 + i * 13], 1.6, NIGHT, 0.3, 0.5)
	# Baca.
	p.form("/ %f,%f %f,%f %f,%f %f,%f z" % [peak + 16, top - wide * 0.3, peak + 16, top - wide * 0.62, peak + 27, top - wide * 0.62, peak + 27, top - wide * 0.2], Color("2a1818"), 2.4)


# Kameranın önündeki çatı ve kedi: derinlik.
static func _s_ondam(p: Pen) -> void:
	p.flat("/ -60,420 -60,330 70,292 236,372 260,420 z", NIGHT)
	p.flat("/ 430,420 520,346 600,318 700,340 700,420 z", NIGHT)
	for i in 6:
		p.brush("%d,%d %d,%d" % [82 + i * 26, 298 + i * 13, 60 + i * 26, 330 + i * 13], 2.0, Color("3a2430"), 0.2, 0.6)
	p.flat("560,332 556,314 562,300 560,288 566,294 574,294 580,287 579,300 586,314 588,328 z", NIGHT)
	p.brush("586,326 604,320 604,304 596,296", 5.0, NIGHT, 0.0, 0.5)
	p.flat(p.oval(Vector2(566, 300), 1.5, 1.8), Color("ffd23c"))
	p.flat(p.oval(Vector2(574, 300), 1.5, 1.8), Color("ffd23c"))


# ---------------------------------------------------------------- dükkân

static func _s_dukkan(p: Pen) -> void:
	p.wash("/ -40,-40 680,-40 680,420 -40,420 z", Color("2a1712"), Color("6a3b22"), Vector2(0, 0), Vector2(420, 260))
	for x in range(-20, 680, 46):
		p.brush("%d,-30 %d,300" % [x, x + 3], 2.6, Color("1f100d"), 0.0, 0.0)
		for k in 3:
			p.brush("%d,%d %d,%d" % [x + 12 + k * 7, 20 + (x * 7 + k * 91) % 220, x + 14 + k * 7, 60 + (x * 7 + k * 91) % 220], 1.4, Color("4a2718"), 0.4, 0.6)
	# Ayna.
	p.form("/ 206,48 434,48 446,60 446,246 434,258 206,258 194,246 194,60 z", Color("8a5a22"), 3.6)
	p.flat("/ 206,48 434,48 446,60 440,66 200,66 194,60 z", Color("e8b04a"))
	p.form("/ 208,66 432,66 432,244 208,244 z", Color("20303a"), 3.0)
	p.wash("/ 210,68 430,68 430,242 210,242 z", Color("2c4650"), Color("0f1a22"), Vector2(400, 60), Vector2(230, 250))
	p.flat("/ 236,68 270,68 214,180 214,120 z", Color(1, 1, 1, 0.10))
	p.flat("/ 290,68 302,68 218,236 214,222 z", Color(1, 1, 1, 0.08))
	# Raflar ve şişeler.
	for side: int in [0, 1]:
		var x0 := 24.0 if side == 0 else 484.0
		for row in 2:
			var y := 128.0 + row * 82.0
			p.form("/ %f,%f %f,%f %f,%f %f,%f z" % [x0, y, x0 + 132, y, x0 + 132, y + 9, x0, y + 9], WOOD_LIT, 2.6)
			for i in 5:
				var x := x0 + 12 + i * 25
				var tall := 26.0 + (i * 13 + row * 7 + side * 5) % 20
				var tone: Color = [Color("7c2645"), Color("2f5a5e"), Color("a8722c"), Color("4b3d63"), Color("5a6a34")][(i + row * 2 + side) % 5]
				p.form("/ %f,%f %f,%f %f,%f %f,%f %f,%f %f,%f z" % [x - 8, y, x - 8, y - tall, x - 3, y - tall - 6, x + 3, y - tall - 6, x + 8, y - tall, x + 8, y], tone, 2.2)
				p.brush("%f,%f %f,%f" % [x + 4, y - tall + 2, x + 4, y - 5], 2.0, tone.lightened(0.5), 0.2, 0.5)
	p.flat("/ -40,300 680,300 680,420 -40,420 z", Color("160c0b"))
	p.brush("-40,300 680,300", 3.4, NIGHT, 0.0, 0.0)


# Ön planda, arkadan: koltuk ve müşteri.
static func _s_musteri(p: Pen) -> void:
	p.form("/ 236,420 232,300 246,268 394,268 408,300 404,420 z", Color("5a1512"), 4.0)
	p.flat("/ 236,420 232,300 246,268 300,268 288,420 z", Color("22080a"))
	for x in [276, 320, 364]:
		p.flat(p.oval(Vector2(x, 330), 4, 4), NIGHT)
		p.brush("%d,330 %d,300" % [x, x - 14], 2.2, NIGHT, 0.0, 0.8)
		p.brush("%d,330 %d,302" % [x, x + 14], 2.2, NIGHT, 0.0, 0.8)
	p.brush("250,270 392,270", 2.6, Color("e0604a"), 0.3, 0.3)
	p.form("268,300 276,262 300,246 340,246 364,262 372,300 z", Color("d8ccb0"), 3.2)
	p.flat("268,300 276,262 300,246 312,246 300,300 z", Color("6d6252"))
	p.form("/ 306,250 304,236 338,236 336,250 z", Color("8a5236"), 2.6)
	p.form("294,214 298,190 320,180 342,190 346,214 338,238 320,244 302,238 z", Color("b87850"), 3.2)
	p.flat("294,214 298,190 320,180 312,212 316,244 302,238 z", Color("4a2618"))
	for side: int in [-1, 1]:
		p.form(p.oval(Vector2(320 + side * 27, 214), 5, 9), Color("b87850") if side > 0 else Color("4a2618"), 2.4)


# ---------------------------------------------------------------- kapı

static func _s_kapi(p: Pen) -> void:
	# Karanlık oda; ortadaki boşluktan gece görünür.
	for wall: String in ["/ -40,-40 226,-40 226,300 -40,420 z", "/ 414,-40 680,-40 680,420 414,300 z", "/ 220,-40 420,-40 420,74 220,74 z"]:
		p.flat(wall, Color("0e0809"))
	p.form("/ 214,62 426,62 426,304 408,304 408,80 232,80 232,304 214,304 z", Color("3a1d15"), 3.6)
	p.brush("232,82 232,300", 2.6, Color("9fc4e0"), 0.1, 0.2)
	p.brush("408,82 408,300", 2.6, Color("9fc4e0"), 0.1, 0.2)
	p.brush("234,81 406,81", 2.0, Color("9fc4e0"), 0.2, 0.2)
	for y in [120, 176, 232]:
		p.brush("-20,%d 210,%d" % [y - 30, y], 2.0, Color("231313"), 0.4, 0.2)
		p.brush("660,%d 430,%d" % [y - 30, y], 2.0, Color("231313"), 0.4, 0.2)


# ---------------------------------------------------------------- tepe, ova

static func _s_tepe(p: Pen) -> void:
	p.flat("-60,360 60,318 170,292 260,268 320,262 384,268 470,294 580,320 700,356 700,440 -60,440 z", NIGHT)
	p.feather("170,292 260,268 320,262 384,268 470,294", Vector2(3, -9), 5.0, 1.8)
	p.brush("330,263 390,270 474,296 560,316", 2.0, Color("ffcf7a"), 0.3, 0.6)


static func _s_ova(p: Pen) -> void:
	p.flat("-60,290 120,280 320,286 520,278 700,288 700,440 -60,440 z", Color("120a0c"))
	for i in 26:
		var x := -30.0 + i * 27.0
		p.brush("%f,%f %f,%f" % [x, 300 + (i * 37) % 60, x + 30 + (i * 13) % 26, 299 + (i * 37) % 60], 2.2, Color("3a1c16"), 0.4, 0.6)
		p.feather("%f,%f %f,%f" % [x, 284, x + 8, 284], Vector2(2, -8), 3.0, 1.6, Color("120a0c"))


# ---------------------------------------------------------------- ağaç

static func _s_agac(p: Pen) -> void:
	p.flat("-60,330 120,300 330,288 520,302 700,328 700,440 -60,440 z", Color("1c1114"))
	p.form("346,306 372,270 380,210 366,150 352,96 378,120 392,60 400,118 430,70 424,136 450,120 430,176 428,230 440,276 474,306 z", Color("3b2219"), 3.6)
	p.flat("346,306 372,270 380,210 366,150 352,96 378,120 392,170 398,240 392,306 z", Color("150b0b"))
	for bark in ["404,130 410,190 406,250 416,300", "418,150 420,210 426,270 446,302", "388,220 384,266 372,302"]:
		p.brush(bark, 3.0, NIGHT, 0.5, 0.4)
	p.brush("430,178 428,232 440,276 470,304", 2.4, Color("c98a4a"), 0.4, 0.5)
	for limb: Array in [["368,150 320,112 262,104 210,122", 13.0], ["384,110 356,58 306,34", 11.0], ["404,100 420,40 470,10", 11.0], ["430,120 484,86 548,88 600,112", 13.0]]:
		p.brush(limb[0], limb[1], Color("150b0b"), 0.0, 0.9)


# Yaprak kümesi: rengi basılırken verilir (beyaz çizilir).
static func _s_yaprak(p: Pen) -> void:
	for i in 26:
		var turn := i * 2.39996
		var far := 7.2 * sqrt(float(i) + 0.4)
		var spot := Vector2(cos(turn) * far * 1.25, sin(turn) * far)
		var lit := 1.0 if spot.x - spot.y > 0.0 else 0.62
		p.form(p.oval(spot, 10.0, 6.5, turn), Color(lit, lit, lit), 1.6, Color(0.12, 0.08, 0.1))


# ---------------------------------------------------------------- yakın planlar

# Göz çifti (640x280 kadraj). Göz bebeğini film çizer.
static func _s_goz(p: Pen, who: String) -> void:
	var tone: Dictionary = {
		"usta": {"skin": Color("a86a48"), "dark": Color("2c1512"), "white": Color("f7c832"), "brow": Color("f1e4c6")},
		"tekin": {"skin": Color("c98a5c"), "dark": Color("2b1614"), "white": Color("f4efe4"), "brow": NIGHT},
		"bit": {"skin": Color("7a4526"), "dark": Color("22100e"), "white": Color("fff6e2"), "brow": NIGHT}}[who]
	p.flat("/ -40,-40 680,-40 680,420 -40,420 z", tone.skin)
	p.flat("/ -40,-40 300,-40 322,60 306,130 330,200 312,290 326,420 -40,420 z", tone.dark)
	p.feather("/ 300,-40 322,60 306,130 330,200 312,290 326,420", Vector2(26, 6), 8.0, 4.0, tone.dark)
	for side: int in [-1, 1]:
		var at := Vector2(320 + side * 138, 184)
		p.put(at, 1.0, 0.0, side < 0)
		if who == "bit":
			p.form(p.oval(Vector2.ZERO, 82, 84), tone.white, 6.0)
			p.flat("-82,0 -58,-58 0,-84 58,-58 82,0 50,-34 0,-48 -50,-34 z", Color(0.13, 0.06, 0.05, 0.35))
			p.brush("-84,-62 -20,-108 60,-92", 9.0, NIGHT, 0.4, 0.5)
		else:
			p.flat("-104,-6 -60,-52 20,-62 92,-40 110,-4 60,38 -20,46 -80,28 z", Color(0.1, 0.04, 0.04, 0.55))
			p.form("-88,8 -44,-28 12,-36 66,-26 96,-2 52,24 -6,32 -56,26 z", tone.white, 4.0)
			p.brush("-98,14 -48,-32 12,-42 70,-32 106,-2", 13.0, NIGHT, 0.4, 0.4)
			p.brush("-70,34 -8,44 62,34", 4.0, NIGHT, 0.5, 0.5)
			p.brush("-60,54 0,66 70,50", 4.0, Color(0.1, 0.04, 0.04, 0.7), 0.5, 0.5)
			if who == "usta":
				p.form("-112,-44 -60,-84 10,-92 90,-76 128,-52 80,-54 10,-62 -58,-50 z", tone.brow, 4.0)
				for i in 9:
					p.brush("%d,%d %d,%d" % [-80 + i * 24, -58 - (i % 3) * 5, -64 + i * 24, -96 - (i % 2) * 10], 3.0, Color("8f8470"), 0.2, 0.8)
				for i in 4:
					p.brush("%d,%d %d,%d" % [104 + i * 7, 6 + i * 10, 150 + i * 5, -8 + i * 22], 3.0, tone.dark, 0.2, 0.8)
			else:
				p.flat("/ -118,-22 -60,-62 20,-78 110,-74 124,-60 30,-52 -50,-36 z", NIGHT)
		p.home()


# Kaldırılan tarak: alttan bakış, dev; el dahil.
static func _s_yumruk(p: Pen) -> void:
	p.form("-46,-44 6,-54 46,-40 52,16 36,54 -36,56 -54,22 z", Color("d99a68"), 5.0)
	p.flat("-46,-44 -14,-50 -20,56 -36,56 -54,22 z", Color("5a2d20"))
	for y in [-22, 4, 30]:
		p.brush("-44,%d 8,%d 48,%d" % [y, y - 5, y + 3], 5.0, NIGHT, 0.2, 0.2)
	p.form("/ -40,52 38,50 60,200 -66,200 z", Color("d99a68"), 5.0)
	p.flat("/ -40,52 -14,52 -22,200 -66,200 z", Color("5a2d20"))
	p.feather("/ -14,60 -22,190", Vector2(20, 4), 9.0, 4.0, Color("5a2d20"))


static func _s_kavanoz(p: Pen) -> void:
	p.flat("/ -34,0 -34,-66 -26,-76 26,-76 34,-66 34,0 z", Color(0.72, 0.9, 1.0, 0.13))
	p.brush("/ -34,0 -34,-66 -26,-76 26,-76 34,-66 34,0 -34,0", 2.6, Color("b9dbe6"), 0.0, 0.0)
	p.brush("-26,-62 -27,-12", 4.0, Color(1, 1, 1, 0.65), 0.3, 0.6)
	p.brush("26,-58 27,-30", 2.0, Color(1, 1, 1, 0.5), 0.3, 0.6)
	p.form("/ -30,-76 -30,-89 30,-89 30,-76 z", Color("8a5a22"), 2.4)
	p.flat("/ 0,-88 29,-88 29,-77 0,-77 z", Color("d79a35"))
	p.form("/ -14,-24 14,-25 15,-7 -13,-6 z", Color("f1e4c6"), 1.8)


static func _s_pasta(p: Pen) -> void:
	p.form("/ -24,0 -22,-20 22,-20 24,0 z", Color("e79ab0"), 2.4)
	p.form("-26,-18 -18,-28 0,-26 18,-29 26,-18 14,-13 6,-18 -4,-12 -14,-17 z", Color("fff3e0"), 2.2)
	p.form("/ -2,-28 -2,-44 3,-44 3,-28 z", Color("7fc4e8"), 1.8)


static func _s_hediye(p: Pen) -> void:
	p.form("/ -90,0 -86,-96 86,-96 90,0 z", Color("a3211b"), 4.0)
	p.flat("/ -90,0 -86,-96 -30,-96 -34,0 z", Color("3f0b0e"))
	p.form("/ -13,0 -12,-96 12,-96 13,0 z", Color("e8b04a"), 2.8)
	p.form("/ 24,-62 82,-66 84,-36 26,-32 z", Color("f1e4c6"), 2.4)
	p.put(Vector2(54, -42), 1.0, -0.06)
	p.write("BİT YOK", Vector2.ZERO, 11.0, NIGHT, 2.0, 0.5, 1)
	p.home()


static func _s_kapak(p: Pen) -> void:
	p.form("/ -100,0 -98,-24 98,-24 100,0 z", Color("c22a20"), 4.0)
	p.form("/ -14,0 -13,-24 13,-24 14,0 z", Color("e8b04a"), 2.8)
	for side: int in [-1, 1]:
		p.form("%d,-26 %d,-52 %d,-50 %d,-28 z" % [side * 3, side * 16, side * 38, side * 30], Color("e8b04a"), 3.0)
		p.brush("%d,-30 %d,-42" % [side * 10, side * 26], 3.0, Color("7a4a16"), 0.2, 0.5)


# ---------------------------------------------------------------- Halis'in filmi (td/td_flashback.gd)

## Koridor derinliği: z büyüdükçe uzaklaşır. v 0 tavan, 1 taban. Işıklar da bununla dizilir.
static func rack(side: int, z: float, v: float) -> Vector2:
	return Vector2(320.0 + side * 430.0 / z, lerpf(166.0 - 250.0 / z, 166.0 + 172.0 / z, v))


static func _s_sunucu(p: Pen) -> void:
	p.flat("/ -60,-60 700,-60 700,430 -60,430 z", Color("0a0d1a"))
	p.wash("/ -110,430 750,430 400,198 240,198 z", Color("2a3358"), Color("10142a"), Vector2(320, 420), Vector2(320, 200))
	var stops := [1.0, 1.45, 2.1, 3.1, 4.8]
	for side: int in [-1, 1]:
		for i in 4:
			var a: float = stops[i]
			var b: float = stops[i + 1] * 0.96
			var face := PackedVector2Array([rack(side, a, 0), rack(side, b, 0), rack(side, b, 1), rack(side, a, 1)])
			p.flat(face, Color("1b2140").lerp(Color("0f1226"), i / 4.0))
			for row in 9:
				var v := (row + 0.5) / 9.5
				p.brush(PackedVector2Array([rack(side, a * 1.03, v), rack(side, b * 0.97, v)]), 7.0 / a, Color("090b16"), 0.0, 0.0)
				p.brush(PackedVector2Array([rack(side, a * 1.03, v + 0.035), rack(side, b * 0.97, v + 0.035)]), 1.4 / a, Color("4a5a94"), 0.1, 0.3)
			face.append(face[0])
			p.brush(face, 3.4 / sqrt(a), NIGHT, 0.0, 0.0)
	for i in 3:
		var z: float = [1.5, 2.3, 3.6][i]
		p.flat(PackedVector2Array([Vector2(320 - 90 / z, 166 - 246 / z), Vector2(320 + 90 / z, 166 - 246 / z), Vector2(320 + 76 / z, 166 - 214 / z), Vector2(320 - 76 / z, 166 - 214 / z)]), Color("c8dcff"))


# Camın önündeki iki mühendis, arkadan.
static func _s_bilim(p: Pen) -> void:
	for man: Array in [[92.0, 1.0, false], [556.0, 1.12, true]]:
		p.put(Vector2(man[0], 420), man[1], 0.0, man[2])
		p.flat("-92,20 -84,-74 -52,-104 -20,-114 20,-114 52,-104 84,-74 92,20 z", NIGHT)
		p.flat("-32,-150 -26,-186 0,-198 26,-186 32,-150 22,-120 0,-110 -22,-120 z", NIGHT)
		p.brush("28,-184 35,-152 25,-122 54,-104 86,-74 94,0", 2.8, Color("9ab4ea"), 0.2, 0.4)
		p.flat("/ 44,-96 98,-104 104,-30 50,-22 z", Color("171b30"))
		p.brush("/ 44,-96 98,-104 104,-30", 2.2, Color("9ab4ea"), 0.1, 0.1)
		p.home()


static func _s_sahne(p: Pen) -> void:
	p.wash("/ -60,-60 700,-60 700,430 -60,430 z", Color("5a1220"), Color("24070f"), Vector2(320, 60), Vector2(320, 300))
	for i in 17:
		var x := -40.0 + i * 45.0
		p.brush("%f,-50 %f,120 %f,276" % [x, x + 6, x - 3], 13.0, Color("1c0509"), 0.0, 0.0)
		p.brush("%f,-50 %f,120 %f,270" % [x + 17, x + 22, x + 14], 3.0, Color("a83040"), 0.2, 0.4)
	p.form("/ -60,272 700,272 700,430 -60,430 z", Color("5a3420"), 3.4)
	for i in 13:
		p.brush("/ %f,274 %f,430" % [110 + i * 35, -130 + i * 75], 2.4, Color("2c170f"), 0.0, 0.0)
	p.form("/ 128,46 512,46 520,54 520,136 512,144 128,144 120,136 120,54 z", GOLD, 3.4)
	p.flat("/ 130,56 510,56 510,134 130,134 z", Color("0c1a1a"))
	for i in 16:
		p.flat(p.oval(Vector2(132 + i * 25, 51), 2.6, 2.6), Color("fff6d0"))
		p.flat(p.oval(Vector2(132 + i * 25, 139), 2.6, 2.6), Color("fff6d0"))


static func _s_kursu(p: Pen) -> void:
	p.form("/ -58,0 -48,-62 48,-62 58,0 z", Color("33416e"), 3.0)
	p.flat("/ -58,0 -48,-62 -8,-62 -12,0 z", Color("141a34"))
	p.form("/ -56,-60 -60,-74 60,-74 56,-60 z", GOLD, 2.8)
	p.form(p.oval(Vector2(4, -30), 16, 16), Color("f1e4c6"), 2.4)
	p.write("?", Vector2(4, -20), 22.0, Color("a3211b"), 3.6, 0.5, 1)


static func _s_seyirci(p: Pen) -> void:
	for i in 13:
		var at := Vector2(-6 + i * 54, 352 + 9 * sin(i * 2.3))
		p.flat(p.oval(at, 21, 24), NIGHT)
		p.flat("/ %f,%f %f,%f %f,%f %f,%f z" % [at.x - 34, at.y + 70, at.x - 25, at.y + 18, at.x + 25, at.y + 18, at.x + 34, at.y + 70], NIGHT)
		p.brush(p.oval(at, 21, 24, 0.0, -PI * 0.85, PI * 0.7), 2.0, Color("e8a050"), 0.4, 0.4)


static func _s_masa(p: Pen) -> void:
	p.wash("/ -60,-60 700,-60 700,430 -60,430 z", Color("7a4a2c"), Color("24120c"), Vector2(320, 170), Vector2(640, 420))
	for i in 10:
		var y := -20.0 + i * 44.0
		p.brush("-60,%f 200,%f 460,%f 700,%f" % [y, y + 5, y - 3, y + 4], 2.6, Color("2a140c"), 0.0, 0.0)
		p.brush("%f,%f %f,%f %f,%f" % [60 + (i * 137) % 400, y + 18, 130 + (i * 137) % 400, y + 14, 210 + (i * 137) % 400, y + 20], 1.8, Color("4a2817"), 0.4, 0.6)


# Mührü tutan eldiven; mührün tabanı (0,0)'dadır.
static func _s_muhur(p: Pen) -> void:
	p.form("/ -44,0 -44,-14 44,-14 44,0 z", Color("2a1a1a"), 3.0)
	p.form("/ -12,-14 -9,-46 9,-46 12,-14 z", Color("8a5a22"), 3.0)
	p.form("-30,-40 -26,-70 0,-82 28,-72 34,-44 14,-34 -12,-32 z", Color("f1e4c6"), 3.4)
	p.flat("-30,-40 -26,-70 0,-82 -8,-56 -12,-32 z", Color("a89c82"))
	for x in [-10, 6, 20]:
		p.brush("%d,-70 %d,-40" % [x, x + 2], 3.0, NIGHT, 0.3, 0.2)
	p.form("/ -20,-78 24,-80 130,-300 60,-330 z", Color("1a1d30"), 3.4)
	p.brush("/ 26,-82 130,-300", 3.0, Color("6a7ab0"), 0.1, 0.1)


# Bilgisayarın masaüstü: o meşhur tepe.
static func _s_masaustu(p: Pen) -> void:
	p.wash("/ -60,-60 700,-60 700,430 -60,430 z", Color("2c66b0"), Color("b8dcf0"), Vector2(320, -20), Vector2(320, 250))
	p.flat("-60,250 90,222 260,212 420,236 560,226 700,206 700,430 -60,430 z", Color("4f8a34"))
	p.flat("-60,292 120,262 330,248 520,268 700,254 700,430 -60,430 z", Color("376a2a"))
	p.feather("-60,292 120,262 330,248 520,268 700,254", Vector2(2, -9), 9.0, 2.0, Color("376a2a"))
	p.brush("120,260 330,246 500,264", 2.4, Color("b4dc6a"), 0.4, 0.5)
	for i in 6:
		var at := Vector2(28 + (i / 3) * 52, 66 + (i % 3) * 58)
		p.form("/ %f,%f %f,%f %f,%f %f,%f z" % [at.x - 13, at.y - 13, at.x + 13, at.y - 13, at.x + 13, at.y + 13, at.x - 13, at.y + 13], [Color("e8b04a"), Color("f1e4c6"), Color("9cc6f4")][i % 3], 2.4)
		p.flat("/ %f,%f %f,%f %f,%f %f,%f z" % [at.x - 16, at.y + 19, at.x + 16, at.y + 19, at.x + 16, at.y + 23, at.x - 16, at.y + 23], Color(1, 1, 1, 0.8))


# Geri dönüşüm kutusu; ağzı y = -118'de. Önü ve arkası ayrı basılır ki içine düşülsün.
static func _s_kutu(p: Pen, half: String) -> void:
	if half == "arka":
		p.form(p.oval(Vector2(0, -118), 78, 17), Color("0d1424"), 3.4)
		p.brush(p.oval(Vector2(0, -118), 78, 17, 0.0, PI, PI), 3.0, Color("d6e6f4"), 0.1, 0.1)
		return
	p.form("-78,-118 -56,-105 0,-100 56,-105 78,-118 60,4 0,14 -60,4 z", Color("8fa8bf"), 3.6)
	p.flat("-78,-118 -56,-105 -24,-101 -20,12 -60,4 z", Color("3c4f66"))
	for x in [-44, -22, 0, 22, 44]:
		p.brush("%f,-98 %f,2" % [x * 1.15, x * 0.92], 3.0, Color("22303f"), 0.1, 0.1)
	p.brush("66,-108 52,0", 3.0, Color("eaf6ff"), 0.2, 0.4)
	p.put(Vector2(4, -48))
	for i in 3:
		p.put(Vector2(4, -48) + Vector2.from_angle(i * TAU / 3.0 - PI * 0.5) * 20.0, 1.0, i * TAU / 3.0)
		p.form("/ -15,5 -2,-9 -7,-13 12,-14 14,3 8,-1 -5,13 z", Color("5cc25a"), 2.4)
	p.home()


static func _s_imlec(p: Pen) -> void:
	p.form("/ 0,0 0,84 20,66 34,98 50,90 36,60 62,58 z", Color.WHITE, 5.0)
	p.flat("/ 0,0 0,84 10,75 10,22 z", Color("b8c4d8"))


static func _s_taht(p: Pen) -> void:
	p.form("/ -84,0 -74,-22 74,-22 84,0 z", Color("8a5a22"), 3.0)
	p.form("/ -66,-22 -58,-42 58,-42 66,-22 z", GOLD, 3.0)
	p.form("-52,-42 -56,-150 -34,-186 0,-204 34,-186 56,-150 52,-42 z", Color("7a1a24"), 3.4)
	p.flat("-52,-42 -56,-150 -34,-186 0,-204 -14,-150 -12,-42 z", Color("2e0a10"))
	p.brush("-56,-150 -34,-186 0,-204 34,-186 56,-150", 7.0, GOLD, 0.0, 0.0)


# Kutunun içi: yukarıda ağız, aşağıda yığın.
static func _s_cukur(p: Pen) -> void:
	p.flat("/ -60,-60 700,-60 700,430 -60,430 z", Color("0a0e1a"))
	for i in 5:
		var k := i / 4.0
		var wide := lerpf(430.0, 150.0, k)
		var tone := Color("111a2e").lerp(Color("2c4060"), k * k)
		p.flat("/ %f,430 %f,-60 %f,-60 %f,430 z" % [320 - wide, 320 - wide * 0.42, 320 + wide * 0.42, 320 + wide], tone)
	for i in 11:
		var x := (i - 5) / 5.0
		p.brush("/ %f,56 %f,430" % [320 + x * 128, 320 + x * 420], 3.4, Color("0a0f1c"), 0.0, 0.0)


# Buruşturulmuş dosya. Merkezde, yarıçap ~18.
static func _s_burusuk(p: Pen) -> void:
	p.form("/ -17,4 -14,-9 -4,-16 8,-14 17,-5 16,8 6,16 -8,14 z", Color("cfd4dc"), 2.4)
	p.flat("/ -17,4 -14,-9 -4,-16 -2,-4 -7,2 -3,15 -8,14 z", Color("6a7488"))
	p.brush("/ -4,-16 2,-5 -5,2 4,8 16,8", 1.8, Color("39425a"), 0.1, 0.3)
	p.brush("/ 2,-5 14,-6", 1.6, Color("39425a"), 0.1, 0.3)


static func _s_yigin(p: Pen) -> void:
	p.flat("-60,356 40,318 150,334 250,304 330,298 420,306 520,330 610,312 700,350 700,440 -60,440 z", Color("0d1220"))
	for i in 40:
		var turn := i * 2.39996
		p.put(Vector2(-30 + (i * 97) % 700, 322 + (i * 53) % 46 + 0.0002 * pow(-30 + (i * 97) % 700 - 320, 2)), 0.7 + 0.5 * fmod(i * 0.618, 1.0), turn)
		p.form("/ -17,4 -14,-9 -4,-16 8,-14 17,-5 16,8 6,16 -8,14 z", Color("4a566e").lerp(Color("232b40"), fmod(i * 0.37, 1.0)), 2.2)
		p.brush("/ -4,-16 2,-5 -5,2 4,8", 1.6, Color("141a2a"), 0.1, 0.3)
	p.home()

