extends RefCounted
## Açılış filminin elle çizilmiş dünyası: her fonksiyon bir planın çizimlerini kalemle (opening_pencil.gd) kurar
## ve ağlarını döndürür. Işık, taranmadan bırakılan kâğıttır; gece, üst üste mavi tarama.

const Pencil := preload("res://scripts/opening_pencil.gd")
const LEAD := Pencil.LEAD
const PAPER := Pencil.PAPER
## Boya kalemleri.
const NIGHT := Color("44507c")
const DEEP := Color("2b2f52")
const RED := Color("d8412f")
const OCHRE := Color("eeb03a")
const TEAL := Color("3c9a92")
const ORANGE := Color("e67f33")
const SKIN := Color("e9ad84")
const PINK := Color("ef8296")
const BLUE := Color("4b78cc")
const LEAF := Color("6da24a")
const WOOD := Color("b07a48")
const GREY := Color("8d8792")
const LAMP := Color("ffd95e")


# ---------------------------------------------------------------- Ucube: elle çizilen küçük yaratık

## Boyu yaklaşık 100 px, ayakları (0,50). arm: el sallayan kol ayrı ağdadır (omzu 24,2).
static func ucube(pen: Pencil, colored := true, arm := true) -> void:
	pen.shape("-20,-34 -34,-56 -42,-78 -30,-80 -18,-62 -8,-44 z", PAPER)
	pen.shape("12,-44 20,-58 32,-62 36,-52 28,-42 22,-32 z", PAPER)
	pen.shape("-12,34 -14,48 -24,51 -8,52 -4,38 z", PAPER)
	pen.shape("8,38 10,51 26,51 16,46 16,34 z", PAPER)
	pen.shape("-26,-26 -14,-42 6,-46 24,-34 32,-10 34,16 24,36 0,42 -24,36 -34,16 -33,-8 z", PAPER, LEAD, 1.6)
	var calm := pen.trace
	if colored:
		var born := pen.clock
		pen.hatch("-26,-26 -14,-42 6,-46 24,-34 32,-10 34,16 24,36 0,42 -24,36 -34,16 -33,-8 z", OCHRE, -50, 3.2, 3.2, 0.8, [pen.oval(Vector2(0, 17), 17, 17)], 0.5)
		pen.hatch("14,-38 26,-30 32,-10 34,16 24,36 6,41 20,24 24,0 z", ORANGE, -50, 3.0, 2.4, 0.4, [], 0.5)
		if not calm:
			pen.clock = born + 0.3
		pen.hatch("-24,-40 -34,-58 -40,-76 -32,-77 -20,-60 -12,-46 z", OCHRE, 30, 3.0, 2.8, 0.3, [], 0.3)
		pen.hatch("16,-42 22,-55 31,-59 33,-51 26,-42 z", PINK, 30, 2.8, 2.4, 0.2, [], 0.3)
		if not calm:
			pen.clock = born + 0.8
	# Atkı: rüzgârda ucu sallanmaz, düğümü yamuktur.
	pen.shape("-31,-2 -12,5 12,4 32,-4 33,4 12,12 -12,13 -33,6 z", PAPER)
	pen.shape("-20,9 -25,28 -17,31 -11,12 z", PAPER)
	if colored:
		pen.hatch("-31,-2 -12,5 12,4 32,-4 33,4 12,12 -12,13 -33,6 z", BLUE, 80, 2.8, 2.6, 0.3, [], 0.2)
		pen.hatch("-20,9 -25,28 -17,31 -11,12 z", BLUE, 10, 2.8, 2.4, 0.2, [], 0.2)
	# Gülümseme, tek diş, yanaklar.
	pen.ink("-10,-9 -4,-5 4,-5 11,-10", LEAD, 1.6)
	pen.shape("/ -1,-5 -1,0 4,0 4,-5", PAPER, LEAD, 1.0, 1)
	if colored:
		pen.hatch(pen.oval(Vector2(-20, -10), 6, 4), PINK, 0, 2.0, 2.4, 0.15, [], 0.4)
		pen.hatch(pen.oval(Vector2(20, -11), 6, 4), PINK, 0, 2.0, 2.4, 0.15, [], 0.4)
	pen.ink("-32,14 -44,22 -48,30", LEAD, 1.8)
	pen.ink("-48,30 -53,29 -49,33 -46,36", LEAD, 1.2, 1)
	if arm:
		pen.ink("32,12 42,22 44,31", LEAD, 1.8)
		pen.ink("44,31 49,33 44,36 40,34", LEAD, 1.2, 1)


## Gözler: biri büyük biri küçük. look: göz bebeğinin kayması.
static func ucube_eyes(pen: Pencil, look := Vector2.ZERO, wide := false) -> void:
	var grow := 1.2 if wide else 1.0
	pen.shape(pen.oval(Vector2(-11, -21), 9 * grow, 10 * grow), Color("fffdf4"), LEAD, 1.5)
	pen.shape(pen.oval(Vector2(12, -20), 6.5 * grow, 7.5 * grow), Color("fffdf4"), LEAD, 1.5)
	pen.dot(Vector2(-10, -20) + look, 3.4 if not wide else 2.2)
	pen.dot(Vector2(12, -19) + look * 0.8, 2.8 if not wide else 1.8)
	pen.dot(Vector2(-11.4, -21.6) + look, 1.1, Color("fffdf4"))


static func ucube_shut(pen: Pencil) -> void:
	pen.flat(pen.oval(Vector2(-11, -21), 9, 10), OCHRE.lerp(PAPER, 0.35))
	pen.flat(pen.oval(Vector2(12, -20), 7, 8), OCHRE.lerp(PAPER, 0.35))
	pen.ink("-19,-20 -11,-15 -3,-20", LEAD, 1.8)
	pen.ink("6,-19 12,-15 18,-19", LEAD, 1.8)


static func ucube_wave(pen: Pencil) -> void:
	pen.ink("0,0 12,-10 16,-24", LEAD, 1.9)
	pen.shape("16,-24 10,-30 13,-37 18,-33 22,-38 25,-32 29,-31 25,-25 20,-22 z", PAPER, LEAD, 1.4)


# ---------------------------------------------------------------- 1. masa başı

const GLOW_A := Vector2(418, 176)


static func desk() -> Dictionary:
	var wall := Pencil.new(1)
	# Çerçeve
	wall.at(0.0, 1500.0)
	wall.ink("/ 26,18 614,15 616,300 24,302 z", LEAD, 1.6)
	# Pencere: ay, damlar, karşı apartmanın üç ışığı
	wall.at(0.25, 900.0)
	wall.shape("/ 50,42 180,40 182,162 49,163 z", Color("dfe3ea"))
	wall.ink("/ 57,49 173,47 175,155 56,156 z", LEAD, 1.1)
	wall.shape("152,60 143,66 141,77 147,86 157,88 149,80 147,70 z", LAMP.lightened(0.35), LEAD, 1.0, 1)
	wall.shape("/ 57,156 57,122 76,122 76,108 98,108 98,126 112,126 112,96 121,88 130,96 130,130 148,130 148,114 174,114 175,155 z", Color("b9bfd2"), LEAD, 1.1)
	for lit: String in ["/ 63,130 69,130 69,137 63,137 z", "/ 84,114 91,114 91,121 84,121 z", "/ 157,121 164,121 164,128 157,128 z"]:
		wall.shape(lit, LAMP, LEAD, 0.8, 1)
	wall.ink("/ 115,49 115,156", LEAD, 1.8)
	wall.ink("/ 57,101 174,100", LEAD, 1.4)
	wall.shape("/ 42,162 190,160 192,169 41,171 z", PAPER)
	# Kalorifer ve kuruyan çoraplar
	wall.at(0.6, 1100.0)
	for i in 8:
		wall.ink("%d,190 %d,186 %d,190 %d,262 %d,266 %d,262 z" % [58 + i * 15, 64 + i * 15, 70 + i * 15, 70 + i * 15, 64 + i * 15, 58 + i * 15], LEAD, 1.0, 1)
	wall.shape("/ 74,182 92,182 91,210 104,216 103,224 86,223 76,214 z", PAPER)
	for y: int in [188, 196, 204]:
		wall.ink("/ 75,%d 91,%d" % [y, y], RED, 3.0, 1)
	wall.dot(Vector2(98, 219), 2.6)
	wall.shape("/ 122,182 139,182 139,206 151,212 150,220 134,220 123,211 z", PAPER)
	wall.hatch("/ 122,182 139,182 139,206 151,212 150,220 134,220 123,211 z", TEAL, 20, 3.0, 2.4, 0.3)
	# Duvar dibi
	wall.ink("/ 25,284 614,281", LEAD, 1.3)
	# İpe asılı çizimler
	wall.at(0.5, 900.0)
	wall.ink("196,34 300,48 400,50 500,44 612,28", LEAD, 1.2)
	for i in 7:
		var spot := Vector2(214 + i * 56, [42, 47, 50, 51, 48, 43, 36][i])
		wall.at(0.7 + i * 0.13, 700.0)
		wall.put(spot, 1.0, [-0.05, 0.04, -0.02, 0.06, -0.05, 0.03, -0.06][i])
		wall.shape("/ -19,0 20,1 21,47 -20,46 z", Color("fffaf0"))
		wall.shape("/ -3,-5 3,-5 3,5 -3,5 z", WOOD.lightened(0.3), LEAD, 0.9, 1)
		_sketch(wall, i)
	wall.home()
	# Işığın dışı gece: üç kat tarama, her katta daha geniş bir boşluk
	var room := "/ 26,18 614,15 616,281 24,284 z"
	var pane := "/ 50,42 180,40 182,162 49,163 z"
	wall.at(1.1)
	wall.hatch(room, Color(NIGHT, 0.8), -52, 3.0, 2.9, 1.3, [wall.oval(GLOW_A, 172, 120), pane], 5.0)
	wall.at(1.6)
	wall.hatch(room, Color(NIGHT, 0.85), -38, 3.2, 3.0, 1.1, [wall.oval(GLOW_A, 222, 160), pane], 5.0)
	wall.at(2.0)
	wall.hatch(room, Color(DEEP, 0.85), 40, 3.4, 3.0, 1.0, [wall.oval(GLOW_A, 280, 200), pane], 5.0)
	wall.at(1.8)
	wall.hatch("/ 57,49 173,47 175,155 56,156 z", Color(NIGHT, 0.5), -60, 3.6, 2.6, 0.8, ["/ 63,130 69,130 69,137 63,137 z", "/ 84,114 91,114 91,121 84,121 z", "/ 157,121 164,121 164,128 157,128 z", wall.oval(Vector2(151, 74), 15, 18)], 1.0)
	wall.at(2.0)
	wall.hatch("/ 25,284 614,281 616,300 24,302 z", Color(DEEP, 0.7), 4, 3.0, 2.8, 0.7, [], 3.0)
	# Lambanın sıcaklığı
	wall.at(1.5)
	wall.hatch(wall.oval(GLOW_A, 150, 104), Color(LAMP, 0.62), -66, 3.6, 4.2, 0.8, [], 8.0)

	var cat := Pencil.new(2)
	cat.at(1.0, 520.0)
	cat.shape("100,160 98,146 104,134 116,130 124,132 128,120 131,130 141,130 146,121 148,134 152,144 150,154 156,160 z", ORANGE.lerp(PAPER, 0.35), LEAD, 1.5)
	cat.hatch("100,160 98,146 104,134 116,130 124,132 128,120 131,130 141,130 146,121 148,134 152,144 150,154 156,160 z", ORANGE, -60, 3.0, 2.6, 0.5, [], 0.4)
	for stripe: String in ["106,136 110,142", "112,132 116,140", "119,132 122,139", "135,131 135,136", "139,131 139,135"]:
		cat.ink(stripe, Color("8a4a1c"), 1.8, 1)
	cat.ink("131,144 134,146 137,144", LEAD, 1.3)
	cat.ink("141,144 144,146 147,143", LEAD, 1.3)
	cat.ink("138,149 140,151 142,149", LEAD, 1.1, 1)
	var tail := Pencil.new(3)
	tail.at(1.5, 400.0)
	tail.ink("0,0 -5,10 -4,24 2,34 9,34", LEAD, 6.4, 1)
	tail.ink("0,0 -5,10 -4,24 2,34 9,34", ORANGE, 4.2, 1)

	# Masa
	var table := Pencil.new(4)
	table.at(0.45, 1000.0)
	table.shape("/ 330,220 340,220 338,290 328,290 z", WOOD.lerp(PAPER, 0.5))
	table.shape("/ 520,222 602,222 604,290 519,290 z", WOOD.lerp(PAPER, 0.55))
	table.ink("/ 526,244 597,244", LEAD, 1.1)
	table.ink("/ 526,267 597,267", LEAD, 1.1)
	for y: int in [234, 256, 279]:
		table.ink("556,%d 562,%d 568,%d" % [y, y + 3, y], LEAD, 1.4)
	table.shape("/ 536,244 541,232 566,236 570,228 586,233 584,244 z", Color("fffaf0"), LEAD, 1.0, 1)
	table.shape("/ 324,206 604,204 612,222 312,223 z", WOOD.lerp(PAPER, 0.62), LEAD, 1.7)
	table.ink("/ 312,226 611,225", LEAD, 1.2, 1)
	table.at(1.6)
	table.hatch("/ 324,206 604,204 612,222 312,223 z", WOOD, 3, 3.0, 2.6, 0.5, [table.oval(Vector2(424, 214), 62, 9)], 1.0)
	table.hatch("/ 520,224 602,224 604,290 519,290 z", Color(DEEP, 0.55), -58, 3.2, 2.6, 0.5, ["/ 536,244 541,232 566,236 570,228 586,233 584,244 z"], 1.0)
	table.hatch("/ 340,226 519,226 519,282 339,284 z", Color(DEEP, 0.5), 50, 4.0, 2.8, 0.5, [], 2.0)
	# Resim kâğıdı, bitmiş sayfaların yığını, kalemlik, ince belli
	table.at(0.9, 800.0)
	table.shape("/ 376,208 452,207 462,219 368,220 z", Color("fffdf4"), LEAD, 1.2)
	for i in 6:
		var y := 203 - i * 4
		var lean: int = [0, 3, -2, 2, -3, 1][i]
		table.shape("/ %d,%d %d,%d %d,%d %d,%d z" % [526 + lean, y - 4, 574 + lean, y - 5, 575 + lean, y, 525 + lean, y + 1], Color("fffaf0"), LEAD, 0.9, 1)
	table.shape("/ 584,186 602,186 600,206 586,206 z", TEAL.lerp(PAPER, 0.3))
	for item: Array in [["/ 588,186 584,164", OCHRE], ["/ 593,186 594,158", RED], ["/ 598,186 604,166", BLUE]]:
		table.ink(item[0], item[1], 3.4, 1)
	table.shape("476,188 478,196 476,203 480,208 490,208 494,203 492,196 494,188 z", Color("fff6e4"), LEAD, 1.1)
	table.flat("478,193 479,197 477,203 481,206 489,206 493,203 491,197 492,193 z", Color("b8431f"))
	table.ink("470,209 485,212 500,209", LEAD, 1.3)

	# Lamba
	var lamp := Pencil.new(5)
	lamp.at(0.7, 800.0)
	lamp.shape("538,206 552,200 566,206 566,209 538,209 z", RED)
	lamp.ink("/ 553,201 566,148", LEAD, 3.4, 1)
	lamp.ink("/ 566,148 506,98", LEAD, 3.4, 1)
	lamp.dot(Vector2(566, 148), 3.6, PAPER)
	lamp.ink(lamp.oval(Vector2(566, 148), 4, 4), LEAD, 1.3)
	lamp.shape("512,90 500,86 486,92 466,104 462,112 478,124 502,134 510,128 516,110 z", RED, LEAD, 1.7)
	lamp.hatch("512,90 502,88 500,98 504,116 506,130 510,128 516,110 z", Color("8f2118"), -70, 2.6, 2.2, 0.3)
	lamp.shape("462,112 470,112 494,124 502,134 488,132 470,122 z", LAMP, LEAD, 1.2)
	return {"wall": wall.mesh(), "cat": cat.mesh(), "tail": tail.mesh(), "table": table.mesh(), "lamp": lamp.mesh(), "hero": _hero().mesh(), "arm": _hero_arm().mesh(), "front": _front().mesh()}


# İpteki çizimler; her biri birkaç çizgi.
static func _sketch(pen: Pencil, kind: int) -> void:
	match kind:
		0:
			pen.ink("/ -11,38 -11,24 11,24 11,38 z", LEAD, 1.0, 1)
			pen.ink("/ -14,25 0,12 14,25", RED, 1.6, 1)
			pen.ink("/ -2,38 -2,30 4,30 4,38", LEAD, 1.0, 1)
		1, 4:
			var keep := pen.place
			pen.place = keep * Transform2D(0.0, Vector2.ONE * 0.33, 0.0, Vector2(0, 27))
			pen.fat = 0.62
			ucube(pen, kind == 1)
			ucube_eyes(pen)
			pen.place = keep
			pen.fat = 1.0
		2:
			pen.ink(pen.oval(Vector2(0, 20), 7, 7), OCHRE, 1.8)
			for i in 8:
				var ray := Vector2.from_angle(i * TAU / 8)
				pen.ink(PackedVector2Array([pen.place * (Vector2(0, 20) + ray * 10), pen.place * (Vector2(0, 20) + ray * 15)]), OCHRE, 1.5, 1)
			pen.ink("-14,40 -6,36 2,40 14,35", LEAF, 1.6, 1)
		3:
			pen.ink("-12,36 -4,37 8,37 13,32 12,28", LEAD, 1.2, 1)
			pen.ink(pen.oval(Vector2(-1, 25), 9, 9), TEAL, 1.6)
			pen.ink(pen.oval(Vector2(-1, 25), 4, 4), TEAL, 1.3, 1)
			pen.ink("12,30 14,22", LEAD, 1.0, 1)
		5:
			pen.ink("-13,18 -13,36 0,40 13,36 13,18 0,22 z", BLUE, 1.4, 1)
			pen.ink("-6,28 -3,26", LEAD, 1.0, 1)
			pen.ink("0,22 0,40", BLUE, 1.2, 1)
		_:
			pen.ink("-12,20 -4,14 6,16 12,24 8,34 -4,36 -12,30 z", PINK, 1.5, 1)
			pen.dot(Vector2(-4, 24), 1.6)
			pen.dot(Vector2(4, 24), 1.6)
			pen.ink("-4,30 0,32 5,30", LEAD, 1.0, 1)


# Sen: sandalyede kambur, sırtında battaniye, saçına kalem saplı. Yüz hiç görünmez.
static func _hero() -> Pencil:
	var pen := Pencil.new(6)
	pen.at(0.5, 1300.0)
	# Tabure
	pen.shape("/ 226,256 304,256 302,264 228,264 z", WOOD.lerp(PAPER, 0.4))
	pen.ink("/ 238,264 230,291", LEAD, 3.0)
	pen.ink("/ 292,264 300,291", LEAD, 3.0)
	pen.ink("/ 235,279 297,279", LEAD, 1.6)
	# Bacak, yamalı pijama, delik çorap
	pen.shape("252,238 290,236 330,238 342,246 342,262 336,288 318,288 320,264 288,262 256,258 z", BLUE.lerp(PAPER, 0.45), LEAD, 1.6)
	pen.hatch("252,238 290,236 330,238 342,246 342,262 336,288 318,288 320,264 288,262 256,258 z", BLUE, -50, 3.0, 2.6, 0.5)
	pen.shape("/ 318,244 331,242 334,255 321,257 z", LEAF.lerp(PAPER, 0.2), LEAD, 1.1)
	pen.shape("318,286 318,294 340,295 356,294 354,287 340,284 336,286 z", PAPER, LEAD, 1.5)
	pen.ink("349,287 353,283 356,288", LEAD, 1.0, 1)
	# Gövde: kırmızı kazak
	pen.at(0.7, 1300.0)
	pen.shape("288,140 264,150 246,172 236,204 236,240 256,254 300,254 316,238 322,206 326,172 320,148 z", RED.lerp(PAPER, 0.3), LEAD, 1.7)
	pen.hatch("288,140 264,150 246,172 236,204 236,240 256,254 300,254 316,238 322,206 326,172 320,148 z", RED, -56, 2.9, 2.8, 0.6)
	pen.hatch("280,150 256,166 246,200 244,240 262,252 290,252 284,220 290,180 z", Color("8c2230"), -30, 3.4, 2.6, 0.4)
	# Battaniye pelerin
	pen.at(1.15, 1500.0)
	var cape := "300,136 276,138 250,150 228,178 216,216 208,262 204,284 222,288 236,282 246,286 256,272 258,236 268,200 288,170 312,152 z"
	pen.shape(cape, TEAL.lerp(PAPER, 0.4), LEAD, 1.7)
	pen.hatch(cape, TEAL, -58, 3.0, 2.8, 0.6)
	for band: String in ["292,140 262,158 240,196 230,240 226,284", "304,144 280,164 262,196 250,232 246,282"]:
		pen.ink(band, OCHRE, 3.4, 1)
	for band: String in ["244,156 264,172 276,186", "226,184 248,196 266,206", "215,218 238,226 259,232", "209,254 232,262 256,264"]:
		pen.ink(band, PAPER, 2.8, 1)
	pen.hatch("262,146 236,170 222,204 210,260 206,284 220,286 228,240 240,196 262,164 z", Color(DEEP, 0.6), -40, 3.0, 2.6, 0.5)
	pen.ink("206,284 203,292", LEAD, 1.0, 1)
	for x: int in [209, 216, 223, 231, 239, 246]:
		pen.ink("/ %d,284 %d,292" % [x, x - 2], LEAD, 1.0, 1)
	# Boyun, çene ucu, kulak
	pen.at(0.5, 900.0)
	pen.shape("304,134 306,152 326,156 336,146 334,130 z", SKIN.lerp(PAPER, 0.35))
	pen.place = Transform2D(0.3, Vector2(314, 142)) * Transform2D(0.0, -Vector2(314, 142))
	pen.shape("318,112 346,108 361,116 364,124 370,130 363,134 360,142 346,150 328,146 z", SKIN.lerp(PAPER, 0.4), LEAD, 1.5)
	pen.hatch("306,136 308,150 326,154 340,148 330,140 z", Color("b8694a"), -40, 2.8, 2.2, 0.3)
	# Gözlük camı lambayı yansıtır, gözleri göstermez.
	pen.shape(pen.oval(Vector2(354, 122), 8, 8.5), LAMP.lightened(0.5), LEAD, 1.8)
	pen.ink("/ 347,120 326,117", LEAD, 1.4)
	pen.ink("/ 349,127 358,116", Color("fffef2"), 2.6, 1)
	# Saç: taranmamış
	pen.at(0.8, 1100.0)
	var mop := "304,140 296,128 290,134 292,118 284,116 292,104 288,94 300,96 302,82 312,88 320,74 328,84 342,74 346,86 360,84 358,94 372,102 364,106 370,120 358,111 354,121 346,110 340,114 334,118 328,116 328,128 322,124 318,140 312,134 z"
	pen.shape(mop, Color("6b4a3c"), LEAD, 1.7)
	pen.hatch(mop, Color("3b2623"), -62, 2.6, 2.2, 0.5, [], 0.8)
	for lock: String in ["308,96 318,90 332,92", "300,110 312,100 328,100", "302,126 308,112 322,108"]:
		pen.ink(lock, Color("b98a5e"), 1.6, 1)
	pen.shape("320,122 314,120 312,128 318,134 z", SKIN.lerp(PAPER, 0.3), LEAD, 1.2)
	# Saça saplı kalem
	pen.ink("/ 276,88 324,112", LEAD, 6.0, 1)
	pen.ink("/ 278,89 322,111", OCHRE, 3.8, 1)
	pen.ink("/ 272,86 279,89", PINK, 5.0, 1)
	pen.home()
	return pen


# Omuz (306,168); kol bileğe doğru uzanır.
static func _hero_arm() -> Pencil:
	var pen := Pencil.new(7)
	pen.at(1.1, 1000.0)
	pen.ink("/ 88,36 104,48", LEAD, 5.0, 1)
	pen.ink("/ 86,33 101,46", OCHRE, 3.2, 1)
	pen.shape("-8,-10 10,-12 24,6 44,24 72,22 78,24 80,36 70,40 40,44 20,34 0,14 -10,4 z", RED.lerp(PAPER, 0.25), LEAD, 1.7)
	pen.hatch("-8,-10 10,-12 24,6 44,24 72,22 78,24 80,36 70,40 40,44 20,34 0,14 -10,4 z", RED, -30, 2.9, 2.8, 0.5)
	pen.hatch("-6,4 18,30 40,42 72,39 70,34 42,36 20,24 2,2 z", Color("8c2230"), -10, 3.0, 2.4, 0.3)
	pen.shape("76,24 86,22 96,28 98,36 92,42 82,42 78,36 z", SKIN.lerp(PAPER, 0.3), LEAD, 1.5)
	pen.ink("88,28 96,34", LEAD, 1.1, 1)
	pen.ink("84,32 92,38", LEAD, 1.1, 1)
	return pen


# Ön plan: çöp kutusu ve buruşturulmuş denemeler.
static func _front() -> Pencil:
	var pen := Pencil.new(8)
	pen.at(1.2, 900.0)
	pen.shape("/ 128,250 180,250 174,296 136,296 z", Color("9aa3c4"), LEAD, 1.7)
	for x: int in [140, 150, 160, 169]:
		pen.ink("/ %d,252 %d,295" % [x, x + (154 - x) / 6], LEAD, 1.0, 1)
	for ball: Vector3 in [Vector3(140, 246, 10), Vector3(156, 241, 12), Vector3(171, 247, 9), Vector3(114, 288, 10), Vector3(196, 290, 8), Vector3(92, 293, 7), Vector3(448, 291, 9), Vector3(474, 293, 6)]:
		pen.shape("%f,%f %f,%f %f,%f %f,%f %f,%f %f,%f z" % [ball.x - ball.z, ball.y, ball.x - ball.z * 0.5, ball.y - ball.z * 0.8, ball.x + ball.z * 0.4, ball.y - ball.z * 0.9, ball.x + ball.z, ball.y - ball.z * 0.1, ball.x + ball.z * 0.6, ball.y + ball.z * 0.8, ball.x - ball.z * 0.5, ball.y + ball.z * 0.7], Color("fffaf0"), LEAD, 1.2)
		pen.ink("%f,%f %f,%f %f,%f" % [ball.x - ball.z * 0.5, ball.y, ball.x, ball.y - ball.z * 0.4, ball.x + ball.z * 0.4, ball.y + ball.z * 0.2], LEAD, 0.9, 1)
	pen.hatch("/ 128,252 146,252 148,296 136,296 z", Color(DEEP, 0.7), -60, 2.8, 2.4, 0.3)
	return pen

# ---------------------------------------------------------------- 2. kâğıdın üstü

const SHEET := "/ 132,-20 524,2 500,342 92,322 z"


static func paper() -> Dictionary:
	var bed := Pencil.new(11)
	var top := "/ -30,-30 670,-30 670,390 -30,390 z"
	bed.at(0.0, 9000.0)
	bed.flat(top, WOOD.lerp(PAPER, 0.5))
	bed.hatch(top, Color(WOOD, 0.8), 3, 5.0, 3.0, 0.1, [SHEET], 0.0)
	for grain: String in ["-20,52 60,58 110,50", "-20,206 50,198 100,206", "520,120 580,132 660,124", "510,230 590,222 660,236", "505,318 580,326 660,316"]:
		bed.ink(grain, WOOD.darkened(0.3), 1.4, 2)
	bed.flat("/ 146,-8 534,14 512,352 104,334 z", Color(DEEP, 0.28))
	bed.shape("/ 118,-20 508,-6 492,330 84,306 z", Color("fffaf0"), LEAD, 1.0, 1)
	bed.shape(SHEET, Color("fffdf6"), LEAD, 1.5)
	# Işık sağ üstten gelir, köşeler karanlıktır.
	bed.hatch("/ 300,-30 670,-30 670,210 440,150 z", Color(LAMP, 0.4), -58, 5.0, 4.6, 0.1, [], 6.0)
	bed.hatch(top, Color(DEEP, 0.75), -52, 3.4, 3.0, 0.1, [bed.oval(Vector2(352, 150), 330, 226)], 6.0)
	bed.hatch(top, Color(DEEP, 0.8), 38, 3.6, 3.0, 0.1, [bed.oval(Vector2(372, 140), 392, 282)], 6.0)
	# Tepeden çay bardağı, tabağı, kaşığı, izi
	bed.ink(bed.oval(Vector2(560, 188), 26, 25), Color("b8733a", 0.5), 2.4, 2)
	bed.shape(bed.oval(Vector2(584, 66), 40, 39), PAPER, LEAD, 1.5)
	bed.ink(bed.oval(Vector2(584, 66), 32, 31), RED, 1.6, 1)
	bed.shape(bed.oval(Vector2(584, 66), 21, 21), Color("fffdf6"), LEAD, 1.4)
	bed.flat(bed.oval(Vector2(584, 66), 17, 17), Color("b8431f"))
	bed.ink(bed.oval(Vector2(581, 62), 10, 9, 0.0, 3.4, 1.4), Color("ffd9a0"), 2.0, 1)
	bed.ink("/ 556,92 534,120", LEAD, 4.0, 1)
	bed.ink("/ 555,93 536,118", Color("d9dbe4"), 2.4, 1)
	# Boya kalemleri, silgi, kırıntılar
	for item: Array in [[Vector2(566, 262), -0.5, RED], [Vector2(588, 276), -0.34, TEAL], [Vector2(560, 300), -0.6, BLUE]]:
		bed.put(item[0], 1.0, item[1])
		bed.shape("/ -34,-5 26,-5 40,0 26,5 -34,5 z", item[2], LEAD, 1.2)
		bed.shape("/ 26,-5 40,0 26,5 z", Color("f0cf9c"), LEAD, 1.0, 1)
	bed.put(Vector2(66, 176), 1.0, 0.3)
	bed.shape("/ -20,-10 20,-10 20,10 -20,10 z", PINK.lerp(PAPER, 0.3), LEAD, 1.4)
	bed.hatch("/ -20,-10 2,-10 2,10 -20,10 z", BLUE, -50, 2.6, 2.4, 0.1)
	bed.home()
	for i in 14:
		bed.dot(Vector2(38 + fmod(i * 29.0, 78.0), 196 + fmod(i * 17.0, 30.0)), 1.1 + 0.5 * (i % 2), PINK.darkened(0.2))
	# Not: teslim tarihi
	bed.put(Vector2(48, 268), 1.0, -0.12)
	bed.shape("/ -38,-24 36,-25 38,24 -36,26 z", Color("ffe978"), LEAD, 1.3)
	bed.write("TESLİM:", Vector2(0, -5), 10.0, RED, 1.4, 0.5)
	bed.write("DÜN", Vector2(0, 14), 13.0, RED, 1.8, 0.5)
	bed.home()
	# Takvim
	bed.put(Vector2(60, 66), 1.0, 0.08)
	bed.shape("/ -44,-36 44,-37 46,40 -45,41 z", Color("fffdf6"), LEAD, 1.5)
	bed.shape("/ -44,-36 44,-37 44,-20 -44,-19 z", RED, LEAD, 1.3)
	for x: int in [-28, 0, 28]:
		bed.ink("%d,-42 %d,-30" % [x, x + 1], LEAD, 2.4, 1)
	bed.home()
	var months: Array[Mesh] = []
	for month: String in ["OCAK", "ŞUBAT", "MART", "NİSAN", "MAYIS", "HAZİRAN"]:
		var word := Pencil.new(30 + months.size())
		word.at(0.0, 2400.0)
		word.put(Vector2(60, 66), 1.0, 0.08)
		word.write(month, Vector2(0, 8), 14.0 if month.length() < 6 else 11.0, LEAD, 1.8, 0.5)
		word.ink("-26,24 -10,20 8,26 26,21", GREY, 1.4, 1)
		months.append(word.mesh())
	# Kalem ucunun izlendiği asıl resim
	var pet := Pencil.new(12)
	pet.trace = true
	pet.at(0.25, 2100.0)
	pet.put(Vector2(302, 160), 2.15, 0.03)
	pet.fat = 1.5
	ucube(pet, true, false)
	var born := pet.clock
	ucube_eyes(pet)
	var shut := Pencil.new(13)
	shut.put(Vector2(302, 160), 2.15, 0.03)
	shut.fat = 1.5
	ucube_shut(shut)
	var wave := Pencil.new(14)
	wave.at(0.0, 900.0)
	wave.put(Vector2.ZERO, 2.15)
	wave.fat = 1.5
	ucube_wave(wave)
	return {"bed": bed.mesh(), "months": months, "pet": pet.mesh(), "pen": pet, "eyes_at": born, "done": pet.clock, "shut": shut.mesh(), "wave": wave.mesh(), "hand": _hand().mesh()}


# Kalem tutan el; kalemin ucu (0,0).
static func _hand() -> Pencil:
	var pen := Pencil.new(15)
	pen.at(0.0, 9000.0)
	pen.flat("/ 104,104 150,66 420,300 420,420 330,420 z", Color(DEEP, 0.2))
	pen.shape("/ 92,92 132,54 400,276 400,400 330,400 z", RED.lerp(PAPER, 0.25), LEAD, 2.0)
	pen.hatch("/ 92,92 132,54 400,276 400,400 330,400 z", RED, -20, 3.2, 3.2, 0.1)
	pen.hatch("/ 92,92 108,78 390,360 390,400 330,400 z", Color("8c2230"), -10, 3.6, 2.8, 0.1)
	pen.shape("44,-6 74,-14 104,6 122,36 112,64 86,78 60,64 46,40 36,16 z", SKIN.lerp(PAPER, 0.3), LEAD, 1.8)
	pen.hatch("60,64 86,78 112,64 122,36 112,30 98,54 70,54 48,40 z", Color("c97f56"), -40, 3.0, 2.4, 0.1)
	# Kalem
	pen.ink("/ 6,-6 100,-86", LEAD, 11.0, 1)
	pen.ink("/ 9,-9 98,-84", OCHRE, 8.4, 1)
	pen.ink("/ 12,-14 96,-86", OCHRE.lightened(0.45), 2.0, 1)
	pen.ink("/ 98,-84 108,-93", LEAD, 11.0, 1)
	pen.ink("/ 99,-85 107,-92", PINK, 8.4, 1)
	pen.shape("/ 0,0 5,-13 14,-5 z", Color("f0cf9c"), LEAD, 1.1)
	pen.shape("/ 0,0 2,-5 5,-2 z", LEAD, LEAD, 0.8, 1)
	# İşaret parmağı (yara bantlı), baş parmak, kıvrık parmaklar
	pen.shape("20,-22 30,-34 48,-32 70,-14 90,10 74,26 52,12 32,-6 z", SKIN.lerp(PAPER, 0.35), LEAD, 1.8)
	pen.shape("/ 44,-34 58,-26 50,-4 36,-10 z", Color("f6dcb0"), LEAD, 1.2)
	pen.ink("46,-22 50,-20", LEAD, 1.2, 1)
	pen.ink("46,-15 49,-14", LEAD, 1.2, 1)
	pen.shape("14,-2 24,-12 44,2 62,24 56,40 40,30 22,12 z", SKIN.lerp(PAPER, 0.4), LEAD, 1.8)
	pen.shape("38,34 30,46 40,58 58,58 64,46 z", SKIN.lerp(PAPER, 0.3), LEAD, 1.6)
	pen.shape("50,54 46,66 58,76 76,72 78,60 z", SKIN.lerp(PAPER, 0.25), LEAD, 1.6)
	pen.shape("/ 86,96 134,46 146,58 98,108 z", RED.lerp(PAPER, 0.1), LEAD, 1.8)
	for i in 5:
		pen.ink("/ %d,%d %d,%d" % [94 + i * 9, 90 - i * 9, 104 + i * 9, 100 - i * 9], Color("8c2230"), 1.6, 1)
	return pen


# ---------------------------------------------------------------- 3. paylaşım

static func post() -> Dictionary:
	var back := Pencil.new(21)
	var all := "/ 22,14 618,12 620,304 20,306 z"
	back.at(0.0, 2600.0)
	back.ink(all, LEAD, 1.6)
	back.at(0.35)
	back.hatch(all, Color(NIGHT, 0.85), -52, 3.0, 3.0, 0.9, [back.oval(Vector2(320, 130), 190, 138)], 4.0)
	back.at(0.6)
	back.hatch(all, Color(DEEP, 0.85), 40, 3.4, 3.0, 0.8, [back.oval(Vector2(320, 130), 262, 184)], 4.0)
	back.at(0.5)
	back.hatch(back.oval(Vector2(320, 126), 178, 128), Color("9fd0ee", 0.55), -66, 4.0, 4.0, 0.6, [], 10.0)
	var phone := Pencil.new(22)
	phone.at(0.1, 1500.0)
	phone.shape("246,18 320,15 394,18 404,28 406,140 404,256 394,266 320,268 246,266 236,256 234,140 236,28 z", Color("6a6f88"), LEAD, 1.9)
	phone.shape("/ 243,30 397,29 398,252 242,253 z", Color("fffdf6"), LEAD, 1.3)
	phone.write("UCUBE'M BİTTİ!", Vector2(320, 45), 9.5, LEAD, 1.3, 0.5)
	phone.shape("/ 254,52 386,51 387,172 253,173 z", Color("fff6da"), LEAD, 1.2)
	phone.put(Vector2(322, 122), 0.86)
	ucube(phone, true)
	ucube_eyes(phone)
	phone.home()
	phone.ink(HEART, RED, 1.8)
	phone.ink("/ 290,186 380,186", GREY, 1.2, 1)
	phone.ink("/ 290,196 360,196", GREY, 1.2, 1)
	var lit := Pencil.new(23)
	lit.at(0.0, 900.0)
	lit.shape(HEART, RED, LEAD, 1.6)
	# Arkadan sen: battaniye, dağınık saç
	var you := Pencil.new(24)
	you.at(0.35, 1700.0)
	var cape := "182,372 190,322 220,292 262,276 320,270 378,276 420,292 450,322 458,372 z"
	you.shape(cape, TEAL.lerp(PAPER, 0.3), LEAD, 1.9)
	you.hatch(cape, TEAL, -58, 3.0, 3.0, 0.5)
	for band: String in ["244,284 232,320 228,366", "288,274 282,320 280,366", "352,274 360,320 362,366", "396,284 408,320 412,366"]:
		you.ink(band, OCHRE, 3.6, 1)
	you.ink("196,322 260,308 320,304 380,308 444,322", PAPER, 3.0, 1)
	you.ink("186,350 260,338 320,334 380,338 454,350", PAPER, 3.0, 1)
	you.hatch("182,372 190,322 220,292 236,286 226,330 230,372 z", Color(DEEP, 0.7), -40, 3.0, 2.8, 0.3)
	you.hatch("458,372 450,322 420,292 404,286 414,330 410,372 z", Color(DEEP, 0.7), -40, 3.0, 2.8, 0.3)
	_mop(you, Vector2(320, 262), 1.15)
	# Gün sayan çentikler
	var days: Array[Mesh] = []
	for i in 3:
		var day := Pencil.new(25 + i)
		day.at(0.0, 1100.0)
		day.put(Vector2(116 + 7 * (i % 2), 84 + i * 58), 1.0, [-0.07, 0.05, -0.03][i])
		day.flat("/ -44,-20 50,-19 49,29 -43,28 z", Color(DEEP, 0.4))
		day.shape("/ -48,-24 46,-23 45,24 -47,23 z", [Color("ffe978"), Color("ffd0b8"), Color("cfe6f5")][i], LEAD, 1.4)
		day.write("%d. GÜN" % (i + 1), Vector2(0, 7), 14.0, LEAD, 2.4, 0.5)
		days.append(day.mesh())
	var none := Pencil.new(28)
	none.at(0.0, 700.0)
	none.write("0", Vector2(509, 128), 48.0, LEAD, 4.6, 0.5)
	var one := Pencil.new(29)
	one.at(0.0, 700.0)
	one.write("1", Vector2(0, 0), 50.0, RED, 5.6, 0.5)
	var likes := Pencil.new(20)
	likes.at(0.2, 900.0)
	likes.flat("/ 452,46 574,48 572,152 450,150 z", Color(DEEP, 0.4))
	likes.shape("/ 446,40 569,42 567,146 444,144 z", Color("fffdf6"), LEAD, 1.6)
	likes.shape("/ 490,34 526,35 525,48 489,47 z", Color("e9c98c"), LEAD, 1.0, 1)
	likes.write("BEĞENİ", Vector2(508, 68), 13.0, LEAD, 2.0, 0.5)
	var mom := Pencil.new(19)
	mom.at(0.0, 1500.0)
	mom.shape("430,172 510,166 596,172 604,196 596,222 516,228 440,222 428,198 z", Color("fffdf6"), LEAD, 1.6)
	mom.shape("/ 440,216 424,238 458,224 z", Color("fffdf6"), LEAD, 1.4)
	mom.flat("/ 440,212 458,212 458,223 442,217 z", Color("fffdf6"))
	mom.write("ANNEN:", Vector2(444, 189), 9.0, PINK.darkened(0.2), 1.5)
	mom.write("ELİNE SAĞLIK YAVRUM", Vector2(443, 210), 8.4, LEAD, 1.4)
	return {"back": back.mesh(), "phone": phone.mesh(), "lit": lit.mesh(), "you": you.mesh(), "days": days, "none": none.mesh(), "one": one.mesh(), "likes": likes.mesh(), "mom": mom.mesh()}


const HEART := "268,200 256,190 256,181 263,179 268,185 273,179 280,181 280,190 z"


# Arkadan görünen dağınık saç; kalem hâlâ saplı.
static func _mop(pen: Pencil, spot: Vector2, zoom: float) -> void:
	pen.put(spot, zoom)
	pen.shape("-40,16 -34,40 34,40 40,16 z", SKIN.lerp(PAPER, 0.2), LEAD, 1.4)
	pen.shape("-38,-2 -46,2 -45,14 -36,18 z", SKIN.lerp(PAPER, 0.3), LEAD, 1.4)
	pen.shape("38,-2 46,2 45,14 36,18 z", SKIN.lerp(PAPER, 0.3), LEAD, 1.4)
	var hair := "-36,26 -42,8 -50,6 -40,-8 -48,-18 -34,-20 -34,-34 -20,-30 -12,-44 0,-34 14,-46 20,-32 36,-34 34,-20 48,-14 40,-2 48,8 40,12 36,28 24,22 16,32 4,24 -6,34 -16,24 -26,34 z"
	pen.shape(hair, Color("6b4a3c"), LEAD, 1.9)
	pen.hatch(hair, Color("3b2623"), -66, 2.6, 2.4, 0.4, [], 0.8)
	for lock: String in ["-2,-28 -14,-18 -22,2", "2,-28 14,-16 22,4", "0,-24 0,-8 -4,10", "-26,-14 -32,2 -30,14", "28,-14 32,0 30,14"]:
		pen.ink(lock, Color("b98a5e"), 1.7, 1)
	pen.ink("/ -66,-26 30,4", LEAD, 6.6, 1)
	pen.ink("/ -64,-25 28,3", OCHRE, 4.4, 1)
	pen.ink("/ -70,-27 -62,-25", PINK, 5.6, 1)
	pen.shape("20,-10 34,-12 38,4 28,14 16,8 z", Color("6b4a3c"), LEAD, 1.2, 1)
	pen.hatch("20,-10 34,-12 38,4 28,14 16,8 z", Color("3b2623"), -66, 2.6, 2.4, 0.1, [], 0.4)
	pen.home()


# ---------------------------------------------------------------- 4. tek cümle: sayfanın solunda senin Ucube'n

static func lonely() -> Dictionary:
	var pen := Pencil.new(41)
	pen.at(0.0, 2600.0)
	pen.put(Vector2(150, 176), 1.0, -0.04)
	pen.flat("/ -86,-100 92,-98 90,112 -84,108 z", Color(DEEP, 0.25))
	pen.shape("/ -90,-104 86,-102 84,106 -88,104 z", Color("fffdf6"), LEAD, 1.6)
	pen.shape("/ -24,-114 24,-112 23,-96 -25,-98 z", Color("e9c98c"), LEAD, 1.1, 1)
	pen.write("BEĞENİ: 1", Vector2(0, 96), 11.0, GREY, 1.5, 0.5)
	pen.put(Vector2(150, 164), 1.36, -0.04)
	pen.fat = 1.25
	ucube(pen, true)
	var set_of := {"sheet": pen.mesh()}
	for look: Array in [["calm", Vector2.ZERO, false], ["side", Vector2(3.4, 0.4), false], ["scared", Vector2(1.6, 0.6), true]]:
		var eyes := Pencil.new(42)
		eyes.put(Vector2(150, 164), 1.36, -0.04)
		eyes.fat = 1.25
		ucube_eyes(eyes, look[1], look[2])
		set_of[look[0]] = eyes.mesh()
	return set_of


# ---------------------------------------------------------------- 6. kapılar: üç kare, yan yana tek uzun sayfada

static func doors() -> Dictionary:
	var a := Pencil.new(51)
	a.at(0.0, 3000.0)
	# Galeri
	var hall := "/ 24,16 616,14 617,302 22,304 z"
	a.ink(hall, LEAD, 1.6)
	a.ink("/ 24,238 616,236", LEAD, 1.4)
	a.hatch("/ 24,238 616,236 617,302 22,304 z", Color(WOOD, 0.8), 2, 4.0, 3.0, 0.3)
	a.hatch("/ 24,16 616,14 616,236 24,238 z", Color(NIGHT, 0.6), -56, 3.6, 3.0, 0.5, ["/ 236,16 404,16 470,238 170,238 z"], 3.0)
	a.hatch("/ 236,16 404,16 470,238 170,238 z", Color(LAMP, 0.5), -80, 4.4, 4.2, 0.4, [], 3.0)
	a.shape("/ 218,44 422,42 424,206 216,208 z", OCHRE, LEAD, 2.0)
	a.hatch("/ 218,44 422,42 424,206 216,208 z", Color("a86a1c"), -45, 3.4, 2.6, 0.3)
	a.shape("/ 232,58 408,57 409,192 231,193 z", PAPER, LEAD, 1.6)
	for x: int in [78, 520]:
		a.shape("/ %d,84 %d,83 %d,150 %d,151 z" % [x, x + 52, x + 53, x - 1], Color("fffdf6"), LEAD, 1.4)
		a.ink("/ %d,96 %d,140" % [x + 8, x + 44], GREY, 1.2, 1)
		a.ink("/ %d,96 %d,140" % [x + 44, x + 8], GREY, 1.2, 1)
	# Seyirciler: telefonlu gölgeler
	for i in 4:
		var x: float = [212, 276, 368, 432][i]
		var y: float = [262, 270, 268, 260][i]
		a.put(Vector2(x, y), 1.0)
		var body := "-20,46 -18,8 -12,-4 -6,-8 -12,-18 -9,-32 2,-36 12,-30 13,-18 7,-8 14,-3 20,10 21,46 z"
		a.shape(body, Color("4a4760"), LEAD, 1.5)
		a.hatch(body, DEEP, -60, 2.8, 2.6, 0.2)
		var side := -1 if i % 2 == 0 else 1
		a.ink("%d,4 %d,-22 %d,-44" % [side * 14, side * 25, side * 21], LEAD, 5.0, 1)
		a.shape("/ %d,-58 %d,-58 %d,-42 %d,-42 z" % [side * 21 - 6, side * 21 + 6, side * 21 + 6, side * 21 - 6], Color("bfe3f5"), LEAD, 1.2)
	a.home()
	# Senin çerçeven çöpün yanında
	a.shape("/ 540,238 584,236 580,296 545,297 z", Color("9aa3c4"), LEAD, 1.6)
	for x: int in [551, 562, 573]:
		a.ink("/ %d,240 %d,295" % [x, x - 1], LEAD, 1.0, 1)
	a.put(Vector2(566, 214), 0.72, 0.42)
	a.shape("/ -32,-40 32,-40 32,42 -32,42 z", Color("fffdf6"), LEAD, 1.7)
	a.put(Vector2(565, 216), 0.46, 0.42)
	ucube(a, true)
	ucube_eyes(a, Vector2(-2, 1))
	a.home()

	# Müşterinin mektubu
	var b := Pencil.new(52)
	b.at(0.0, 3200.0)
	b.ink(hall, LEAD, 1.6)
	b.hatch(hall, Color(WOOD, 0.75), 3, 4.4, 3.2, 0.3, [], 1.0)
	b.hatch(hall, Color(DEEP, 0.7), -52, 3.4, 3.0, 0.4, [b.oval(Vector2(316, 150), 300, 190)], 2.0)
	b.put(Vector2(330, 160), 1.0, -0.045)
	b.flat("/ -148,-128 164,-126 162,146 -146,142 z", Color(DEEP, 0.3))
	b.shape("/ -156,-136 154,-134 152,134 -154,132 z", Color("fffdf6"), LEAD, 1.7)
	b.write("SAYIN ÇİZER,", Vector2(-132, -104), 15.0, LEAD, 1.9)
	b.write("6 AYLIK EMEĞİNİZE BAYILDIK.", Vector2(-132, -74), 11.0, LEAD, 1.5)
	b.write("YERİNE YAPAY ZEKA ALDIK.", Vector2(-132, -48), 12.2, RED, 2.0)
	b.write("(2 SANİYEDE ÇİZDİ. 7 PARMAKLI.)", Vector2(-132, -22), 10.0, LEAD, 1.4)
	b.write("BEDAVA OLURSA SİZİ DE DÜŞÜNÜRÜZ.", Vector2(-132, 6), 8.8, LEAD, 1.4)
	b.ink("-130,34 -110,22 -96,40 -80,22 -66,38 -40,26", BLUE, 2.0)
	b.home()
	# Boş cüzdan, içinden güve çıkar
	b.put(Vector2(92, 236), 1.0, 0.1)
	b.shape("/ -50,-22 48,-24 50,30 -50,32 z", Color("8a5a3a"), LEAD, 1.7)
	b.hatch("/ -50,-22 48,-24 50,30 -50,32 z", Color("5c3520"), -50, 3.0, 2.6, 0.2)
	b.shape("/ -44,-30 44,-32 46,-20 -46,-18 z", Color("3a2a30"), LEAD, 1.4)
	b.home()

	# Tarzın çalındı
	var c := Pencil.new(53)
	c.at(0.0, 3200.0)
	c.ink(hall, LEAD, 1.6)
	c.hatch(hall, Color(NIGHT, 0.7), -52, 3.4, 3.0, 0.5, [c.oval(Vector2(170, 160), 150, 130), "/ 330,40 600,38 600,284 330,286 z"], 3.0)
	c.put(Vector2(168, 160), 1.0, -0.03)
	c.flat("/ -96,-106 104,-104 102,122 -94,118 z", Color(DEEP, 0.3))
	c.shape("/ -102,-112 98,-110 96,114 -100,112 z", Color("fffdf6"), LEAD, 1.7)
	c.write("UCUBE", Vector2(0, -88), 14.0, LEAD, 2.0, 0.5)
	c.write("ELLE ÇİZİLDİ", Vector2(0, 104), 10.0, GREY, 1.5, 0.5)
	c.put(Vector2(168, 168), 1.3, -0.03)
	c.fat = 1.2
	ucube(c, true)
	ucube_eyes(c, Vector2(2.4, 0.4), true)
	c.home()
	c.shape("/ 334,44 598,42 599,284 332,286 z", WOOD.lerp(PAPER, 0.4), LEAD, 1.8)
	for y: int in [120, 202]:
		c.shape("/ 334,%d 598,%d 598,%d 334,%d z" % [y, y - 1, y + 7, y + 8], WOOD, LEAD, 1.4)
	c.hatch("/ 340,50 592,48 593,280 338,282 z", Color("6e4526"), 40, 4.0, 2.8, 0.3)
	return {"hall": a.mesh(), "mail": b.mesh(), "shop": c.mesh()}


# ---------------------------------------------------------------- 7. yağmur

static func rain() -> Dictionary:
	# Arka sokak: kayan uzun fon (960 px)
	var far := Pencil.new(61)
	far.at(0.0, 5200.0)
	for i in 8:
		var x := -40.0 + i * 128.0
		var tall: float = [150, 190, 120, 176, 142, 200, 130, 168][i]
		var block := "/ %f,240 %f,%f %f,%f %f,240 z" % [x, x + 2, 240 - tall, x + 118, 238 - tall, x + 120]
		far.shape(block, Color("9aa3c0"), LEAD, 1.4)
		far.hatch(block, Color(NIGHT, 0.95), -54, 3.0, 2.8, 0.3)
		far.hatch(block, Color(DEEP, 0.7), 40, 4.0, 2.8, 0.3)
		for k in 6:
			var spot := Vector2(x + 18 + (k % 3) * 34, 252 - tall + floorf(k / 3.0) * 38)
			var glow := (i * 5 + k * 3) % 7 == 0
			far.shape("/ %f,%f %f,%f %f,%f %f,%f z" % [spot.x, spot.y, spot.x + 17, spot.y, spot.x + 17, spot.y + 22, spot.x, spot.y + 22], LAMP if glow else Color("56608c"), LEAD, 1.0, 1)
	var road := Pencil.new(62)
	road.at(0.1, 5200.0)
	road.shape("/ -60,240 1100,240 1100,262 -60,262 z", Color("b9bccb"), LEAD, 1.5)
	for x in range(-40, 1100, 46):
		road.ink("/ %d,241 %d,261" % [x, x - 8], GREY, 1.1, 1)
	road.flat("/ -60,262 1100,262 1100,400 -60,400 z", Color("7c84a4"))
	road.hatch("/ -60,262 1100,262 1100,400 -60,400 z", Color(DEEP, 0.8), 2, 3.2, 3.0, 0.4)
	for i in 7:
		var pool := road.oval(Vector2(60 + i * 158, 284 + 8 * (i % 2)), 46 - 6 * (i % 3), 6)
		road.shape(pool, Color("c9d6e8"), LEAD, 1.0, 1)
	# Sokak lambası ve ışığı
	var post_ := Pencil.new(63)
	post_.at(0.1, 2600.0)
	post_.hatch("/ -20,-168 34,-168 118,30 -104,30 z", Color(LAMP, 0.85), -78, 3.6, 4.0, 0.4, [], 5.0)
	post_.hatch(post_.oval(Vector2(8, 26), 110, 15), Color(LAMP, 0.9), 2, 2.8, 3.0, 0.3, [], 5.0)
	post_.ink("/ -58,26 -56,-150", LEAD, 6.0, 1)
	post_.ink("/ -58,26 -56,-150", GREY, 3.6, 1)
	post_.ink("-56,-150 -50,-176 -20,-182 0,-180", LEAD, 5.4, 1)
	post_.shape("-22,-178 8,-188 38,-178 36,-168 -20,-168 z", Color("5c6078"), LEAD, 1.7)
	post_.shape("-12,-168 28,-168 18,-160 -2,-160 z", LAMP, LEAD, 1.2)
	# Yürüyen sen: kalça (0,0)
	var body := Pencil.new(64)
	body.at(0.0, 2600.0)
	var torso := "-20,8 -26,-22 -24,-52 -12,-74 8,-80 24,-70 28,-40 24,8 z"
	body.shape(torso, RED.lerp(PAPER, 0.2), LEAD, 1.8)
	body.hatch(torso, RED, -56, 2.9, 2.8, 0.3)
	body.hatch("-20,8 -26,-22 -24,-52 -12,-74 -4,-76 -14,-40 -10,8 z", Color("8c2230"), -30, 3.0, 2.8, 0.2)
	# Klasör: mont ona giydirilmiş
	body.put(Vector2(56, -46), 1.0, 0.1)
	for i in 4:
		body.shape("/ %d,%d %d,%d %d,-30 %d,-30 z" % [-34 + i * 15, -64 - i % 2 * 5, -18 + i * 15, -66 + i % 3 * 4, -16 + i * 15, -36 + i * 15], Color("fffdf6"), LEAD, 1.1, 1)
	body.shape("/ -42,-52 44,-54 46,50 -40,52 z", OCHRE.lerp(PAPER, 0.35), LEAD, 1.8)
	var coat := "-46,-40 -20,-46 0,-34 22,-47 48,-41 54,10 52,58 0,62 -48,58 -52,10 z"
	body.shape(coat, Color("7d93b8"), LEAD, 1.9)
	body.hatch(coat, Color("3f5688"), -58, 3.0, 2.8, 0.3)
	body.ink("0,-34 2,10 0,60", LEAD, 1.6)
	for y: int in [-16, 6, 28]:
		body.dot(Vector2(7, y), 3.0, OCHRE)
		body.ink(body.oval(Vector2(7, y), 3, 3), LEAD, 1.0, 1)
	body.shape("-20,-46 -30,-34 -8,-22 0,-34 z", Color("a5b8d6"), LEAD, 1.4)
	body.shape("22,-47 32,-34 10,-22 0,-34 z", Color("a5b8d6"), LEAD, 1.4)
	body.shape("46,-38 60,-24 66,6 62,28 50,26 52,2 44,-16 z", Color("7d93b8"), LEAD, 1.6)
	body.hatch("46,-38 60,-24 66,6 62,28 50,26 52,2 44,-16 z", Color("3f5688"), -40, 3.0, 2.6, 0.1)
	# Klasörden bakan Ucube
	body.put(Vector2(56, -118), 0.42, 0.12)
	body.fat = 0.8
	ucube(body, true)
	ucube_eyes(body, Vector2(3, 1))
	body.put(Vector2(56, -46), 1.0, 0.1)
	body.shape("/ -30,-58 34,-60 35,-44 -31,-43 z", OCHRE.lerp(PAPER, 0.35), LEAD, 1.4)
	body.shape("-20,-46 -30,-34 -8,-22 0,-34 z", Color("a5b8d6"), LEAD, 1.4)
	body.shape("22,-47 32,-34 10,-22 0,-34 z", Color("a5b8d6"), LEAD, 1.4)
	body.home()
	# Kol klasöre sarılı
	var sleeve := "-12,-62 6,-66 18,-48 34,-34 62,-28 82,-30 84,-16 60,-12 28,-16 4,-34 -10,-50 z"
	body.shape(sleeve, RED.lerp(PAPER, 0.15), LEAD, 1.8)
	body.hatch(sleeve, RED.darkened(0.1), -30, 2.9, 2.8, 0.2)
	body.shape("80,-32 92,-34 100,-26 96,-14 82,-14 z", SKIN.lerp(PAPER, 0.25), LEAD, 1.6)
	# Baş: öne eğik, ıslak saç yüzü örter
	body.shape("0,-82 6,-70 24,-70 26,-84 z", SKIN, LEAD, 1.3)
	body.shape("6,-106 34,-108 48,-96 54,-90 47,-85 42,-74 22,-72 8,-82 z", SKIN.lerp(PAPER, 0.3), LEAD, 1.6)
	body.shape(body.oval(Vector2(41, -95), 8, 8), Color("a9c4e6"), LEAD, 1.7)
	body.ink("/ 37,-89 46,-100", Color("fffef2"), 2.4, 1)
	var wet := "-4,-76 -14,-92 -12,-114 4,-130 26,-134 44,-126 54,-112 56,-100 50,-88 46,-104 40,-92 34,-108 28,-90 20,-104 18,-86 10,-76 4,-90 2,-74 z"
	body.shape(wet, Color("5a3d33"), LEAD, 1.8)
	body.hatch(wet, Color("33201e"), -74, 2.6, 2.4, 0.2, [], 0.8)
	body.ink("8,-126 0,-108 2,-92", Color("a98560"), 1.5, 1)
	body.ink("22,-130 14,-112 16,-98", Color("a98560"), 1.5, 1)
	body.ink("/ -36,-132 14,-112", LEAD, 6.0, 1)
	body.ink("/ -34,-131 12,-113", OCHRE, 3.8, 1)
	body.ink("/ -40,-134 -33,-131", PINK, 5.0, 1)
	# Bacak: kalçadan aşağı, ayak sağa
	var leg := Pencil.new(65)
	leg.shape("-11,-6 11,-6 12,20 9,48 -7,48 -11,20 z", BLUE.lerp(PAPER, 0.3), LEAD, 1.7)
	leg.hatch("-11,-6 11,-6 12,20 9,48 -7,48 -11,20 z", BLUE.darkened(0.15), -54, 2.9, 2.8, 0.1)
	leg.shape("-8,46 9,46 22,52 23,58 -8,58 z", Color("8a5a3a"), LEAD, 1.6)
	return {"far": far.mesh(), "road": road.mesh(), "post": post_.mesh(), "body": body.mesh(), "leg": leg.mesh()}


# ---------------------------------------------------------------- 8. kamyon: karşıdan sokak, arkadan sen

static func street() -> Dictionary:
	var pen := Pencil.new(71)
	pen.at(0.0, 6000.0)
	var all := "/ -40,-40 680,-40 680,400 -40,400 z"
	pen.flat(all, Color("8f97b6"))
	pen.hatch(all, Color(DEEP, 0.9), -54, 3.0, 3.0, 0.1)
	for side: int in [-1, 1]:
		for i in 3:
			var near := 1.0 - i * 0.3
			var x0 := 320 + side * 340.0 * near
			var x1 := 320 + side * 340.0 * (near - 0.27)
			var y0 := 150 - 190.0 * near
			var y1 := 150 - 190.0 * (near - 0.27) - (14 if i % 2 == 0 else -10)
			var low0 := 150 + 90.0 * near
			var low1 := 150 + 90.0 * (near - 0.27)
			var wall := "/ %f,%f %f,%f %f,%f %f,%f z" % [x0, y0, x1, y1, x1, low1, x0, low0]
			pen.shape(wall, Color("6d759a"), LEAD, 1.7)
			pen.hatch(wall, Color(DEEP, 0.95), 48 * side, 2.8, 2.8, 0.1)
			for k in 3:
				var way := 0.2 + k * 0.28
				var wx := lerpf(x0, x1, way)
				var wide := (x1 - x0) * 0.14
				var h := lerpf(low0 - y0, low1 - y1, way)
				var base := lerpf(y0, y1, way)
				for row in 2:
					var wy := base + h * (0.2 + row * 0.3)
					pen.shape("/ %f,%f %f,%f %f,%f %f,%f z" % [wx, wy, wx + wide, wy, wx + wide, wy + h * 0.16, wx, wy + h * 0.16], LAMP if (i + k * 2 + row) % 5 == 0 else Color("3f4770"), LEAD, 1.0, 1)
	pen.shape("/ 300,152 340,152 760,400 -120,400 z", Color("9ba2ba"), LEAD, 1.6)
	pen.hatch("/ 300,152 340,152 760,400 -120,400 z", Color(DEEP, 0.75), 2, 3.4, 3.0, 0.1)
	# Farların yere vuran ışığı
	pen.hatch("/ 306,156 334,156 560,400 80,400 z", Color(LAMP, 0.95), -84, 4.2, 4.6, 0.1)
	for i in 5:
		var near := pow(0.24 + i * 0.19, 1.8)
		pen.shape("/ %f,%f %f,%f %f,%f %f,%f z" % [320 - 5 * near, 152 + 248 * near, 320 + 5 * near, 152 + 248 * near, 320 + 9 * near, 160 + 292 * near, 320 - 9 * near, 160 + 292 * near], Color("fff6d8"), LEAD, 1.0, 1)
	# Arkadan sen: klasör iki yandan taşar. Ayaklar (0,0).
	var you := Pencil.new(72)
	you.flat(you.oval(Vector2(0, 2), 44, 8), Color(DEEP, 0.7))
	you.flat("/ -24,0 24,0 70,150 -70,150 z", Color(DEEP, 0.55))
	for side: int in [-1, 1]:
		you.shape("%d,-52 %d,-52 %d,-4 %d,-4 z" % [side * 2, side * 20, side * 18, side * 3], BLUE.darkened(0.15), LEAD, 1.7)
		you.shape("%d,-8 %d,-8 %d,2 %d,2 z" % [side * 2, side * 20, side * 23, side * 1], Color("6b4630"), LEAD, 1.5)
	you.shape("/ -58,-112 58,-114 60,-44 -60,-42 z", OCHRE.lerp(PAPER, 0.25), LEAD, 1.8)
	for i in 6:
		you.shape("/ %d,%d %d,%d %d,-108 %d,-108 z" % [-50 + i * 17, -122 - i % 3 * 4, -36 + i * 17, -124 + i % 2 * 5, -34 + i * 17, -52 + i * 17], Color("fffdf6"), LEAD, 1.1, 1)
	you.shape("-62,-104 -48,-110 -40,-60 -46,-36 -64,-38 z", Color("7d93b8"), LEAD, 1.7)
	you.shape("62,-104 48,-110 40,-60 46,-36 64,-38 z", Color("7d93b8"), LEAD, 1.7)
	var torso := "-30,-46 -34,-84 -28,-104 -12,-112 12,-112 28,-104 34,-84 30,-46 z"
	you.shape(torso, RED, LEAD, 1.9)
	you.hatch(torso, Color("7a1c26"), -56, 2.9, 2.8, 0.1)
	you.shape("-30,-102 -44,-90 -50,-72 -42,-66 -32,-78 z", RED, LEAD, 1.6)
	you.shape("30,-102 44,-90 50,-72 42,-66 32,-78 z", RED, LEAD, 1.6)
	_mop(you, Vector2(0, -132), 0.66)
	# Kenar ışığı
	you.ink("-34,-84 -28,-104 -14,-112", LAMP, 2.4, 1)
	you.ink("34,-84 28,-104 14,-112", LAMP, 2.4, 1)
	you.ink("-31,-140 -24,-156 -8,-162", LAMP, 2.2, 1)
	you.ink("31,-140 24,-156 8,-162", LAMP, 2.2, 1)
	return {"street": pen.mesh(), "you": you.mesh()}


# ---------------------------------------------------------------- 9. uçuşan sayfalar

static func sheets() -> Dictionary:
	var small: Array[Mesh] = []
	for i in 7:
		var pen := Pencil.new(80 + i)
		pen.at(0.0, 90000.0)
		pen.shape("/ -20,-25 20,-24 21,24 -20,25 z", Color("fffdf6"), LEAD, 1.3)
		pen.put(Vector2(0, -24), 1.0)
		_sketch(pen, i)
		small.append(pen.mesh())
	var big := Pencil.new(88)
	big.at(0.0, 90000.0)
	big.flat("/ -88,-96 98,-94 96,112 -86,110 z", Color(DEEP, 0.16))
	big.shape("/ -94,-104 92,-102 90,102 -92,104 z", Color("fffdf6"), LEAD, 1.7)
	var pet := Pencil.new(89)
	pet.put(Vector2.ZERO, 1.4)
	pet.fat = 1.25
	ucube(pet, true, false)
	var eyes := Pencil.new(90)
	eyes.put(Vector2.ZERO, 1.4)
	eyes.fat = 1.25
	ucube_eyes(eyes, Vector2(0, -1.5))
	var shut := Pencil.new(91)
	shut.put(Vector2.ZERO, 1.4)
	shut.fat = 1.25
	ucube_shut(shut)
	var wave := Pencil.new(92)
	wave.put(Vector2.ZERO, 1.4)
	wave.fat = 1.25
	ucube_wave(wave)
	var stub := Pencil.new(93)
	stub.flat("/ -44,8 42,8 42,12 -44,12 z", Color(DEEP, 0.2))
	stub.shape("/ -46,-5 30,-5 46,0 30,5 -46,5 z", OCHRE, LEAD, 1.4)
	stub.shape("/ 30,-5 46,0 30,5 z", Color("f0cf9c"), LEAD, 1.1, 1)
	stub.shape("/ -56,-5 -46,-5 -46,5 -56,5 z", PINK, LEAD, 1.2)
	return {"small": small, "big": big.mesh(), "pet": pet.mesh(), "eyes": eyes.mesh(), "shut": shut.mesh(), "wave": wave.mesh(), "stub": stub.mesh()}


# ---------------------------------------------------------------- 12. etiketin üstündeki tek dosya

static func label() -> Dictionary:
	var pet := Pencil.new(95)
	pet.at(0.0, 620.0)
	pet.fat = 1.7
	ucube(pet, false, false)
	ucube_eyes(pet)
	var wave := Pencil.new(96)
	wave.fat = 1.7
	ucube_wave(wave)
	return {"pet": pet.mesh(), "wave": wave.mesh(), "done": pet.clock}


## Alt yazı: tek satır, ortalı.
static func caption(text: String, tint := LEAD) -> Mesh:
	var pen := Pencil.new(text.length())
	pen.at(0.0, 1700.0)
	pen.rest = 0.004
	pen.write(text, Vector2.ZERO, 14.0, tint, 2.7, 0.5)
	return pen.mesh()


## Silgi: ekranı zikzakla kâğıt rengine çevirir (0.4 sn).
static func eraser() -> Mesh:
	var pen := Pencil.new(99)
	pen.shake = 3.0
	var way := PackedVector2Array()
	for i in 9:
		way.append(Vector2(-60 if i % 2 == 0 else 700, i * 46 - 14))
	pen.at(0.0, 760.0 * 8.0 / 0.42)
	pen._stroke(Pencil.round_off(way, false, 40.0), PAPER, 128.0, 3.0)
	for i in pen._marks.size():
		pen._marks[i].y = 9.0
	return pen.mesh()


## Sayfanın karalanması: kurşun kalem 0.7 sn'de her yeri kapatır.
static func blackout() -> Mesh:
	var pen := Pencil.new(97)
	var all := "/ -20,-20 660,-20 660,380 -20,380 z"
	pen.at(0.0)
	pen.hatch(all, Color("16121f"), -52, 9.0, 13.0, 0.45, [], 20.0)
	pen.at(0.18)
	pen.hatch(all, Color("0c0914"), 36, 9.0, 14.0, 0.45, [], 20.0)
	return pen.mesh()
