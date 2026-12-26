extends RefCounted
## Disket'in, Avcı'nın ve Buldok'un ciddi hali, mürekkeple (dünyalar arası filmler + World 3'ün LOCK IN'i).
## BittekinInk.piece("a_<ad>") buradaki `_a_<ad>` işlevini çağırır. Baş (0,0) çevresinde, ayaklar y = 0'dadır.

const Pen := preload("res://scripts/ink_pen.gd")
const NIGHT := Pen.NIGHT
const BONE := Pen.BONE
const BLOOD := Pen.BLOOD
const GOLD := Color("e8b04a")
const AMBER := Color("ffb52e")
const BLUE := Color("2f62c8")
const BLUE_DARK := Color("0f1d4a")
const BLUE_LIT := Color("8fc0ff")
const METAL := Color("aebacd")
const METAL_DARK := Color("3a4358")
const BAG := Color("241f33")
const BAG_LIT := Color("8d7fb8")

## Buldok portresinin parçaları (warm ile önceden kurulur).
const FACE := ["a_kulak", "a_govde", "a_buldok:kapali", "a_buldok:konus", "a_buldok:hirla", "a_buldok:sus"]
static var _warmed := 0


static func _ink() -> GDScript:
	return load("res://scripts/bittekin_ink.gd")


## Her çağrıda bir parça kurar; bitince false.
static func warm() -> bool:
	if _warmed >= FACE.size() * 2:
		return false
	_ink().piece(FACE[_warmed / 2], _warmed % 2)
	_warmed += 1
	return true


## Buldok'un LOCK IN portresi. at: başın merkezi. mood: kapali, konus, hirla, sus (gözü kapalı, koku alıyor), korku (kulaklar yapışık).
static func portrait(canvas: CanvasItem, at: Vector2, zoom: float, mood: String, clock: float, tint := Color.WHITE) -> void:
	var breath := sin(clock * 2.1)
	var body := Transform2D(0.0, Vector2(zoom, zoom * (1.0 + 0.008 * breath)), 0.0, at)
	var ink := _ink()
	if mood == "konus" and fmod(clock, 0.26) > 0.13:
		mood = "kapali"
	ink.stamp(canvas, "a_kulak_kork" if mood == "korku" else "a_kulak", body * Transform2D(0.05 * sin(clock * 2.9), Vector2(1.0 + 0.04 * sin(clock * 4.1), 1.0), 0.06 * sin(clock * 3.3), Vector2(0, 1.6 * breath)), clock, tint)
	ink.stamp(canvas, "a_govde", body, clock, tint)
	ink.stamp(canvas, "a_buldok:" + mood, body * Transform2D(0.0, Vector2(0, 1.6 * breath)), clock, tint)


## Gözden taşan amber ışık (portrenin üstüne).
static func glint(canvas: CanvasItem, at: Vector2, zoom: float, power: float) -> void:
	if power < 0.02:
		return
	for eye: Array in [[Vector2(38, -23), 1.0], [Vector2(-38, -23), 0.7]]:
		var spot: Vector2 = at + eye[0] * zoom
		var far := 46.0 * zoom * power * float(eye[1])
		canvas.draw_colored_polygon(PackedVector2Array([spot + Vector2(-far, 0), spot + Vector2(0, -1.5 * zoom), spot + Vector2(far * 1.6, 0), spot + Vector2(0, 1.5 * zoom)]), Color(AMBER, 0.75 * power))
		canvas.draw_circle(spot, 9.0 * zoom * power, Color(AMBER, 0.22 * power))


# ---------------------------------------------------------------- Buldok

# Kulaklar rüzgârda ayrı sallanır.
static func _a_kulak(p: Pen) -> void:
	p.form("-52,-74 -84,-94 -124,-96 -164,-82 -200,-54 -186,-46 -204,-26 -168,-32 -150,-20 -118,-30 -84,-22 -66,-34 z", Color("5c2f1c"), 3.4)
	p.flat("-66,-34 -84,-22 -118,-30 -150,-20 -168,-32 -204,-26 -186,-46 -140,-52 -100,-50 z", Color("1c0e0c"))
	p.brush("-60,-70 -96,-80 -136,-74 -172,-54", 2.4, Color("c4703a"), 0.4, 0.6)
	p.form("54,-72 78,-88 104,-82 120,-54 122,-18 112,12 98,22 88,0 78,-30 z", Color("7a4024"), 3.4)
	p.flat("54,-72 74,-62 90,-34 98,22 88,0 78,-30 z", Color("1c0e0c"))
	p.brush("82,-84 104,-74 116,-46 116,-16", 2.6, Color("ffc98a"), 0.4, 0.5)


# Korkunca ikisi de yana yapışır.
static func _a_kulak_kork(p: Pen) -> void:
	p.form("-50,-76 -80,-84 -104,-66 -118,-30 -120,8 -110,34 -96,38 -86,10 -76,-28 z", Color("5c2f1c"), 3.4)
	p.flat("-50,-76 -72,-60 -88,-30 -96,38 -86,10 -76,-28 z", Color("1c0e0c"))
	p.brush("-82,-80 -102,-62 -114,-30 -115,4", 2.4, Color("c4703a"), 0.4, 0.6)
	p.form("50,-76 80,-84 104,-66 118,-30 120,8 110,34 96,38 86,10 76,-28 z", Color("7a4024"), 3.4)
	p.flat("50,-76 72,-60 88,-30 96,38 86,10 76,-28 z", Color("1c0e0c"))
	p.brush("82,-80 102,-62 114,-30 115,4", 2.6, Color("ffc98a"), 0.4, 0.5)


# Yere bastıran ön pati. (0,0) patinin ortası; kol sol üstten gelir.
static func _a_pati(p: Pen) -> void:
	p.form("-250,-150 -190,-196 -120,-150 -40,-70 26,-44 44,-20 -44,10 -110,-40 -190,-96 z", Color("a8683a"), 3.6)
	p.flat("-250,-150 -190,-96 -110,-40 -44,10 -20,-4 -86,-62 -160,-122 z", Color("2a1610"))
	p.brush("-186,-190 -118,-144 -38,-66 24,-42", 2.8, Color("ffd9a0"), 0.4, 0.5)
	for claw: Array in [[-42, 22, 0.25], [-14, 30, 0.08], [16, 30, -0.06], [44, 20, -0.24]]:
		p.put(Vector2(claw[0], claw[1]), 1.0, claw[2])
		p.form("/ -6,-8 6,-8 1,17 z", Color("2b2733"), 2.2)
		p.brush("/ 3,-6 1,10", 1.4, Color("9aa0b8"), 0.2, 0.5)
	p.home()
	p.form("-60,2 -52,-26 -28,-44 6,-48 40,-38 60,-14 62,10 46,28 24,26 14,34 -8,34 -18,26 -42,30 z", Color("f0dfc0"), 3.6)
	p.flat("-60,2 -52,-26 -28,-44 -12,-46 -30,-18 -34,8 -28,28 -42,30 z", Color("6a5548"))
	p.feather("-28,-40 -32,-10 -30,20", Vector2(13, 3), 5.0, 2.2, Color("6a5548"))
	for toe: String in ["-20,2 -17,16 -18,28", "14,-2 15,14 14,33", "42,-4 45,10 44,26"]:
		p.brush(toe, 3.2, NIGHT, 0.5, 0.1)
	p.brush("10,-43 38,-33 56,-10", 2.4, Color("fffaf0"), 0.4, 0.5)


static func _a_govde(p: Pen) -> void:
	# Omuzlar ve göğüs.
	p.form("-70,66 -128,92 -186,128 -226,190 -240,300 240,300 226,186 184,122 128,90 70,64 0,110 z", Color("a8683a"), 3.6)
	p.flat("-70,66 -128,92 -186,128 -226,190 -240,300 -30,300 -44,220 -26,160 -48,110 z", Color("1f110e"))
	p.feather("/ -48,110 -26,160 -44,220 -34,280", Vector2(20, 5), 5.0, 2.6, Color("1f110e"))
	for fold in ["150,118 184,176 196,290", "120,112 150,176 158,290"]:
		p.brush(fold, 5.0, Color("4a2416"), 0.5, 0.3)
	p.brush("140,100 188,134 220,190 232,280", 2.8, Color("ffd9a0"), 0.4, 0.5)
	# Göğsünde kendi belgesi: yırtık ve tek kelime yazılı.
	p.form("/ -56,152 66,146 74,300 -62,300 z", Color("d8ccb0"), 3.0)
	p.flat("/ -56,152 -10,150 -18,200 -2,232 -14,300 -62,300 z", Color("4a4238"))
	p.put(Vector2(8, 214), 1.0, -0.03)
	p.write("ARANIYOR", Vector2(0, 0), 25.0, Color("8c1f18"), 4.0, 0.5, 1)
	p.home()
	for y in [236, 252]:
		p.brush("-40,%d 10,%d 56,%d" % [y, y - 2, y - 3], 3.0, Color("6a5f4c"), 0.1, 0.1)
	# Dikenli tasma.
	p.form("-80,76 -40,112 0,122 40,112 80,74 88,96 46,136 0,148 -46,138 -88,100 z", Color("a3211b"), 3.4)
	p.flat("-80,76 -40,112 0,122 -2,147 -46,138 -88,100 z", Color("3c0a0c"))
	for stud: Array in [[-66, 106, -0.7], [-34, 127, -0.35], [34, 126, 0.35], [66, 104, 0.7]]:
		p.put(Vector2(stud[0], stud[1]), 1.0, stud[2])
		p.form("/ -8,-6 8,-6 0,20 z", METAL, 2.2)
		p.flat("/ -8,-6 0,-6 0,20 z", METAL_DARK)
	p.home()
	p.form(p.oval(Vector2(0, 152), 21, 21), GOLD, 3.0)
	p.flat("-21,152 -15,137 0,131 -7,152 0,173 -15,167 z", Color("7a4a16"))
	p.write("DOC", Vector2(1, 157), 11.5, NIGHT, 2.4, 0.5, 1)
	p.brush(p.oval(Vector2(0, 152), 17, 17, 0.0, -1.2, 1.7), 1.8, Color("fff0b8"), 0.4, 0.4)


# Yüz: ışık sağdan vurur, solu gölgeye gömülür.
static func _a_buldok(p: Pen, mood: String) -> void:
	# genc: hırlayan hali, tarak izinden önce.
	var scarred := mood != "genc"
	if not scarred:
		mood = "hirla"
	var fur := Color("b8703c")
	var lit := Color("e8a766")
	var deep := Color("241411")
	var cream := Color("f0dfc0")
	var skull := "0,-96 26,-95 50,-86 68,-68 77,-44 82,-18 90,10 92,38 84,64 66,86 42,100 18,106 0,103 -18,106 -42,100 -66,86 -84,64 -92,38 -90,10 -82,-18 -77,-44 -68,-68 -50,-86 -26,-95 z"
	p.flat(skull, fur)
	p.flat("26,-93 50,-84 67,-66 75,-44 78,-24 56,-40 34,-50 20,-70 z", lit)
	p.flat("70,-8 88,14 89,38 82,60 70,40 66,14 z", lit)
	# Alnından inen ak leke.
	p.flat("-8,-95 12,-95 18,-70 14,-44 22,-20 34,4 -34,4 -20,-20 -12,-44 -14,-70 z", cream)
	# Gölge.
	p.flat("0,-96 -26,-95 -50,-86 -68,-68 -77,-44 -82,-18 -90,10 -92,38 -84,64 -66,86 -42,100 -18,106 0,103 -4,60 -10,30 -2,6 -12,-20 -2,-44 -10,-70 z", deep)
	p.feather("/ -10,-70 -2,-44 -12,-20 -2,6", Vector2(17, 4), 4.4, 2.4, deep)
	# Alın kırışıkları.
	for line: Array in [["6,-60 22,-66 42,-62", 3.2], ["4,-72 22,-79 44,-74", 2.6], ["-6,-60 -22,-65 -42,-61", 2.4], ["3,-50 6,-38 4,-26", 3.4], ["-4,-50 -7,-38 -5,-26", 3.0]]:
		p.brush(line[0], line[1], NIGHT if line[1] > 2.5 else Color("6b3a24"), 0.4, 0.5)
	# Göz çukurları ve gözler.
	p.flat("10,-22 22,-38 46,-44 70,-38 72,-20 56,-6 32,-4 16,-10 z", Color("4a2618"))
	if mood == "sus":
		for lid: String in ["16,-20 34,-12 52,-15 66,-26", "-16,-20 -34,-12 -52,-15 -66,-26"]:
			p.brush(lid, 6.0, NIGHT, 0.3, 0.3)
		p.brush("22,-6 42,-1 60,-9", 2.6, Color("8a5230"), 0.5, 0.6)
	elif mood == "korku":
		# Faltaşı gibi açılmış iki göz, toplu iğne başı kadar bebek.
		for side: int in [-1, 1]:
			var white := p.oval(Vector2(side * 40, -24), 25, 26)
			p.form(white, Color("fff6e2") if side > 0 else Color("a39a8c"), 3.6)
			p.flat(p.oval(Vector2(side * 40 + 3, -21), 7.0, 7.4), AMBER)
			p.flat(p.oval(Vector2(side * 40 + 3, -21), 3.0, 3.4), NIGHT)
			p.brush("%d,4 %d,8 %d,3" % [side * 24, side * 42, side * 60], 2.4, Color("6b3a24"), 0.4, 0.5)
	else:
		for side: int in [-1, 1]:
			p.put(Vector2.ZERO, 1.0, 0.0, side < 0)
			p.flat("/ 17,-20 28,-28 46,-33 62,-31 54,-19 38,-13 25,-14 z", Color("fff2cc") if side > 0 else Color("5a3a14"))
			p.flat(p.oval(Vector2(39, -23), 9.5, 9.5), Color("c4590f") if side > 0 else Color("8a4410"))
			p.flat(p.oval(Vector2(39, -22), 7.0, 7.4), AMBER)
			p.flat(p.oval(Vector2(39, -23), 3.0, 4.6), NIGHT)
			p.flat(p.oval(Vector2(42.5, -26.5), 2.0, 1.7), Color.WHITE)
			p.brush("/ 12,-17 27,-29 46,-35 68,-32", 6.4, NIGHT, 0.2, 0.35)
			p.brush("17,-18 34,-10 58,-19", 3.0, NIGHT, 0.4, 0.4)
			p.home()
		p.brush("18,-6 40,-2 62,-12", 2.6, Color("8a5230"), 0.5, 0.6)
	# Kaş kemeri: iki kalın kama.
	if mood == "korku":
		p.brush("12,-68 34,-66 66,-52", 9.0, NIGHT, 0.3, 0.4)
		p.brush("-12,-68 -34,-66 -66,-52", 9.0, NIGHT, 0.3, 0.4)
	else:
		p.flat("/ 6,-22 12,-37 32,-48 56,-54 76,-50 70,-40 50,-38 30,-30 14,-20 z", NIGHT)
		p.flat("/ -6,-22 -12,-37 -32,-48 -56,-54 -76,-50 -70,-40 -50,-38 -30,-30 -14,-20 z", NIGHT)
		p.feather("/ 20,-42 44,-52 70,-54", Vector2(10, -8), 5.0, 2.8)
	# Dış çizgi ve sağdan vuran ışık.
	p.brush(skull, 4.4, NIGHT, 0.0, 0.0)
	p.brush("30,-92 52,-82 70,-62 78,-38 84,-12 91,14", 2.8, Color("fff0cf"), 0.4, 0.5)
	p.brush("-52,-83 -69,-64 -78,-40 -84,-14 -91,14", 1.8, Color("d9803c"), 0.5, 0.6)
	p.flat("/ -14,18 14,18 20,62 -20,62 z", deep)
	# Alt çene; ağız durumuna göre iner.
	var drop: float = {"konus": 14.0, "hirla": 9.0, "korku": 11.0}.get(mood, 0.0)
	p.form("-46,62 -30,%f 0,%f 30,%f 46,62 20,54 -20,54 z" % [92 + drop, 99 + drop, 92 + drop], cream.darkened(0.12), 3.0)
	p.flat("-46,62 -30,%f 0,%f -2,60 -20,54 z" % [92 + drop, 99 + drop], Color("33231c"))
	if drop > 0.0:
		p.flat("/ -38,58 -28,%f 0,%f 28,%f 38,58 z" % [72 + drop, 80 + drop, 72 + drop], NIGHT)
		p.flat("-18,%f 0,%f 20,%f 12,%f 0,%f -12,%f z" % [70 + drop, 64 + drop, 70 + drop, 77 + drop, 78 + drop, 77 + drop], Color("b03a44"))
	# Alttan çıkan iki köpek dişi.
	for side: int in [-1, 1]:
		var tone := BONE if side > 0 else Color("8f8470")
		p.form("/ %d,%f %d,%f %d,%f z" % [side * 34, 70 + drop, side * 22, 72 + drop, side * 29, 44 + drop * 0.6], tone, 2.2)
	# Dudaklar: iki ağır sarkık kese.
	var lift := 9.0 if mood == "hirla" else 0.0
	for side: int in [-1, 1]:
		p.put(Vector2.ZERO, 1.0, 0.0, side < 0)
		var flew := "2,20 22,10 48,14 70,28 80,50 74,%f 58,%f 42,%f 26,%f 8,%f z" % [74 - lift, 86 - lift, 74 - lift * 1.6, 66 - lift * 1.6, 52 - lift]
		p.form(flew, cream if side > 0 else Color("3a2a22"), 3.6)
		if side > 0:
			p.flat("10,50 26,%f 42,%f 58,%f 74,%f 62,62 40,54 22,48 z" % [66 - lift * 1.6, 74 - lift * 1.6, 86 - lift, 74 - lift], Color("a08a6c"))
			p.feather("22,46 42,53 62,60", Vector2(-5, -12), 5.0, 2.0, Color("a08a6c"))
			p.brush("50,16 68,28 77,48", 2.6, Color("fffaf0"), 0.4, 0.5)
		for dot: Vector2 in [Vector2(34, 32), Vector2(46, 28), Vector2(42, 42), Vector2(56, 40), Vector2(30, 44)]:
			p.flat(p.oval(dot, 1.8, 1.8), Color("5a3a28") if side > 0 else NIGHT)
		p.brush("/ 58,38 92,34", 1.4, Color("fffaf0") if side > 0 else Color("6a5548"), 0.0, 0.8)
		p.brush("/ 58,44 94,48", 1.4, Color("fffaf0") if side > 0 else Color("6a5548"), 0.0, 0.8)
		if mood == "hirla":
			p.flat("/ 12,44 40,58 38,66 10,56 z", NIGHT)
			for i in 3:
				p.form("/ %f,%f %f,%f %f,%f z" % [12 + i * 8, 44.0 + i * 4, 19 + i * 8, 47.5 + i * 4, 15 + i * 8, (68.0 if i == 1 else 57.0) + i * 3], BONE if side > 0 else Color("8f8470"), 1.6)
			p.brush("24,8 40,4 54,10", 3.0, NIGHT, 0.4, 0.5)
			p.brush("26,1 42,-3 58,2", 2.2, NIGHT, 0.4, 0.5)
		p.home()
	p.brush("0,24 1,38 0,54", 3.4, NIGHT, 0.0, 0.3)
	# Burun.
	p.form("0,-8 18,-10 30,0 27,16 14,25 0,28 -14,25 -27,16 -30,0 -18,-10 z", Color("1d1a22"), 3.0)
	for side: int in [-1, 1]:
		var wide := 1.35 if mood == "sus" else 1.0
		p.flat("%f,10 %f,3 %f,8 %f,16 %f,17 z" % [side * 7.0, side * 14.0, side * 21.0 * wide, side * 19.0 * wide, side * 10.0], Color("000000"))
	p.flat("4,-7 16,-8 25,-1 14,-2 z", Color("9aa0b8"))
	p.brush("-16,-7 -26,1", 2.0, Color("4a4c60"), 0.3, 0.5)
	# Genç Bittekin'in tarağından kalan üç çizik ("birinci" filmi), sağ gözün üstünden.
	for x in ([48, 57, 66] if scarred else []):
		p.brush("%d,-72 %d,-44 %d,-14 %d,4" % [x - 4, x, x + 5, x + 6], 3.4, Color("6e231c"), 0.4, 0.6)
	# Donmuş salya: ciddi ama yine o.
	p.form("-60,82 -54,82 -55,98 -57,110 -59,98 z", Color("c8f4ff"), 1.4, Color("2f6f86"))


# ---------------------------------------------------------------- Disket

# Gövde: 60x64, merkezi verilen noktada. face: acik, korku, kararli, siper (avcı), arka.
static func _disk(p: Pen, at: Vector2, lean: float, face: String, band := false, zoom := 1.0) -> void:
	p.put(at, zoom, lean)
	p.form("/ -30,-32 21,-32 31,-22 31,32 -30,32 z", BLUE, 3.0)
	p.flat("/ -30,-32 -12,-32 -16,-8 -8,4 -16,32 -30,32 z", BLUE_DARK)
	p.feather("/ -12,-32 -16,-8 -8,4 -16,32", Vector2(8, 2), 4.0, 1.7, BLUE_DARK)
	p.brush("/ 20,-31 29.5,-22 29.5,30", 2.4, BLUE_LIT, 0.1, 0.4)
	if face == "arka":
		p.form(p.oval(Vector2(0, 2), 13, 13), METAL, 2.4)
		p.flat("-13,2 -9,-8 0,-11 -4,2 0,15 -9,11 z", METAL_DARK)
		p.flat("/ -4,-2 4,-2 4,6 -4,6 z", NIGHT)
	else:
		p.form("/ -20,13 22,13 22,32 -20,32 z", BONE, 2.2)
		p.flat("/ -20,13 -9,13 -12,32 -20,32 z", Color("8f8470"))
		p.write("1.44" if face != "siper" else "AVCI", Vector2(3, 28.5), 11.5 if face != "siper" else 10.0, Color("8c1f18"), 2.0, 0.5, 1)
	if face == "siper":
		# Metal sürgü yüze inmiş: siperlik.
		p.form("/ -25,-26 25,-26 27,-6 15,8 0,20 -15,8 -27,-6 z", METAL, 2.8)
		p.flat("/ -25,-26 0,-26 -2,-4 0,20 -15,8 -27,-6 z", METAL_DARK)
		p.brush("/ 0,-26 0,19", 2.4, NIGHT, 0.0, 0.2)
		p.flat("/ 5,-7 21,-15 20,-7 8,-2 z", NIGHT)
		p.flat("/ -5,-7 -21,-15 -20,-7 -8,-2 z", NIGHT)
		p.flat("/ 7,-6.5 19.5,-13 18.5,-8 9,-3.8 z", AMBER)
		p.flat("/ -7,-6.5 -19.5,-13 -18.5,-8 -9,-3.8 z", AMBER)
		p.brush("4,-24 23,-24 25,-8", 1.8, Color("f4f8ff"), 0.2, 0.4)
		for side: int in [-1, 1]:
			p.form(p.oval(Vector2(side * 28, -15), 4.4, 4.4), GOLD, 2.0)
	elif face != "arka":
		p.form("/ -15,-32 15,-32 15,-17 -15,-17 z", METAL, 2.2)
		p.flat("/ -15,-32 -4,-32 -5,-17 -15,-17 z", METAL_DARK)
		p.flat("/ 5,-30 11,-30 11,-19 5,-19 z", NIGHT)
		for side: int in [-1, 1]:
			var spot := Vector2(side * 12, -3)
			if face == "korku":
				p.form(p.oval(spot, 9.0, 10.0), Color("fff6e2"), 2.2)
				p.flat(p.oval(spot + Vector2(0, 1), 2.6, 2.8), NIGHT)
			else:
				p.form(p.oval(spot, 8.6, 7.8), Color("fff6e2"), 2.2)
				p.flat(p.oval(spot + Vector2(1.5, 0.6), 4.4, 4.8), Color("c4701a"))
				p.flat(p.oval(spot + Vector2(1.5, 0.6), 2.2, 2.8), NIGHT)
				p.flat(p.oval(spot + Vector2(3, -1.4), 1.2, 1.2), Color.WHITE)
				p.flat("/ %f,-13 %f,-13 %f,%f %f,%f z" % [side * 2.0, side * 22.0, side * 22.0, -7.5 if face == "kararli" else -9.0, side * 2.0, -2.0 if face == "kararli" else -7.0], NIGHT)
		p.brush("-6,9 0,%d 6,9" % (6 if face == "korku" else 9), 2.4, NIGHT, 0.2, 0.2)
	if band:
		p.form("/ -32,-34 24,-34 33,-25 33,-20 -32,-22 z", BLOOD, 2.6)
		p.flat("/ -32,-34 -14,-34 -16,-22 -32,-22 z", Color("4a0d10"))
		p.brush("-10,-31 22,-31", 1.8, Color("ff8a6a"), 0.3, 0.4)
	p.home()


static func _glove(p: Pen, hand: Vector2) -> void:
	p.form(p.oval(hand, 6.4, 5.8), Color("f4efe2"), 2.2)
	p.flat(p.oval(hand + Vector2(-2, 1.5), 3.4, 3.4), Color("a89c82"))


static func _limb(p: Pen, way: String, width: float, tint := BLUE_DARK) -> void:
	p.brush(way, width + 4.0, NIGHT, 0.0, 0.1)
	p.brush(way, width, tint, 0.0, 0.1)


static func _boot(p: Pen, x: float, y: float, way := 1.0) -> void:
	p.form("%f,%f %f,%f %f,%f %f,%f %f,%f %f,%f z" % [x - 6 * way, y - 11, x + 5 * way, y - 11, x + 14 * way, y - 5, x + 15 * way, y, x - 7 * way, y, x - 8 * way, y - 5], Color("5b3a22"), 2.4)


# Tam boy, önden. dur, korku, kararli, dus (düşerken), arka (arkadan), sirt (arkadan, bantsız).
static func _a_disket(p: Pen, pose: String) -> void:
	match pose:
		"dus":
			_limb(p, "-22,-40 -44,-56 -58,-84", 7.0)
			_limb(p, "24,-44 48,-52 66,-76", 7.0)
			_limb(p, "-12,-18 -30,4 -50,8", 8.0)
			_limb(p, "14,-18 36,0 34,24", 8.0)
			_glove(p, Vector2(-59, -87))
			_glove(p, Vector2(68, -79))
			p.put(Vector2(-54, 12), 1.0, 1.1)
			_boot_at(p)
			p.put(Vector2(34, 30), 1.0, 0.2)
			_boot_at(p)
			p.home()
			_disk(p, Vector2(0, -48), 0.35, "korku")
		"arka", "sirt":
			_limb(p, "-13,-30 -14,-6", 9.0)
			_limb(p, "13,-30 14,-6", 9.0)
			_boot(p, -15, 0, -1.0)
			_boot(p, 15, 0)
			_limb(p, "-30,-66 -40,-50 -38,-34", 7.0)
			_limb(p, "31,-66 41,-50 39,-34", 7.0)
			_glove(p, Vector2(-38, -31))
			_glove(p, Vector2(39, -31))
			_disk(p, Vector2(0, -58), 0.0, "arka", pose == "arka")
			if pose == "arka":
				p.form("-24,-84 -34,-74 -30,-56 -40,-48 -22,-52 -24,-70 z", BLOOD, 2.2)
		_:
			_limb(p, "-13,-30 -14,-6", 9.0)
			_limb(p, "13,-30 14,-6", 9.0)
			_boot(p, -15, 0, -1.0)
			_boot(p, 15, 0)
			_limb(p, "-30,-64 -42,-48 -37,-32", 7.0)
			_glove(p, Vector2(-36, -29))
			_limb(p, "31,-64 43,-48 38,-32", 7.0)
			_glove(p, Vector2(37, -29))
			_disk(p, Vector2(0, -58), 0.0, "acik" if pose == "dur" else pose, pose == "kararli")
			if pose == "kararli":
				p.form("-32,-88 -48,-92 -66,-84 -54,-82 -64,-72 -42,-78 -31,-80 z", BLOOD, 2.2)


static func _boot_at(p: Pen) -> void:
	p.form("-6,-11 5,-11 14,-5 15,0 -7,0 -8,-5 z", Color("5b3a22"), 2.4)


# ---------------------------------------------------------------- Avcı

static func _a_pelerin(p: Pen, pose: String) -> void:
	var way: String = {
		"dur": "20,-92 -10,-96 -34,-84 -66,-72 -104,-74 -140,-62 -116,-52 -132,-32 -100,-36 -108,-12 -76,-24 -62,-2 -44,-18 -28,-4 -10,-30 z",
		"comel": "14,-66 -12,-74 -44,-72 -86,-84 -130,-80 -168,-92 -146,-72 -170,-58 -128,-58 -138,-38 -98,-46 -76,-24 -52,-34 -24,-20 0,-36 z"}[pose]
	p.form(way, BAG, 3.0)
	for fold: String in {
		"dur": ["-6,-88 -44,-68 -92,-56 -124,-56", "-2,-76 -36,-50 -72,-34 -102,-26", "2,-60 -20,-36 -44,-16"],
		"comel": ["-4,-66 -50,-62 -100,-70 -152,-76", "-2,-56 -46,-48 -94,-52 -148,-60", "0,-46 -34,-36 -72,-34"]}[pose]:
		p.brush(fold, 9.0, NIGHT, 0.6, 0.6)
	for shine: String in {
		"dur": ["-12,-92 -38,-80 -70,-68 -104,-69", "-30,-60 -62,-44 -86,-40"],
		"comel": ["-14,-70 -48,-69 -88,-79 -128,-76", "-30,-54 -70,-52 -104,-56"]}[pose]:
		p.brush(shine, 2.6, BAG_LIT, 0.4, 0.6)


# Avcı Disket, tam boy, sağa bakar. dur, comel.
static func _a_avci(p: Pen, pose: String) -> void:
	if pose == "comel":
		_limb(p, "-14,-32 -34,-24 -30,-4", 10.0)
		_boot(p, -30, 0)
		_limb(p, "12,-30 38,-28 34,-4", 10.0)
		_boot(p, 34, 0)
		_disk(p, Vector2(4, -54), 0.16, "siper", true)
		_limb(p, "-18,-46 -8,-26 12,-14", 8.0)
		_glove(p, Vector2(15, -12))
		_limb(p, "34,-54 52,-46 58,-32", 8.0)
		_glove(p, Vector2(59, -29))
		p.form("-28,-86 -46,-96 -72,-92 -58,-86 -72,-74 -46,-80 -28,-77 z", BLOOD, 2.2)
		return
	_limb(p, "-12,-32 -20,-18 -22,-6", 10.0)
	_limb(p, "13,-32 20,-18 20,-6", 10.0)
	_boot(p, -23, 0)
	_boot(p, 20, 0)
	_limb(p, "-28,-66 -42,-50 -34,-36", 8.0)
	_glove(p, Vector2(-32, -34))
	_disk(p, Vector2(0, -60), 0.04, "siper", true)
	_limb(p, "31,-64 46,-54 50,-38", 8.0)
	_glove(p, Vector2(51, -35))
	p.form("-31,-92 -50,-100 -74,-92 -60,-88 -72,-76 -46,-82 -31,-83 z", BLOOD, 2.2)


# Kabzayı saran eldiven; bıçağın üstüne biner.
static func _a_tutus(p: Pen) -> void:
	p.form("-13,-6 -8,-10 6,-10 13,-5 14,6 9,13 -8,13 -14,6 z", Color("f4efe2"), 2.0)
	p.flat("-13,-6 -8,-10 -4,-10 -6,13 -8,13 -14,6 z", Color("a89c82"))
	for y in [-4, 2, 8]:
		p.brush("-11,%d 2,%d 12,%d" % [y, y - 1, y + 1], 1.7, NIGHT, 0.2, 0.2)
	p.brush("9,-8 12,4", 1.2, Color.WHITE, 0.3, 0.4)


# İmleç okundan bıçak: kabza (0,0)'da, uç yukarıda.
static func _a_bicak(p: Pen) -> void:
	p.form("/ -4,16 -4,-10 4,-10 4,16 z", Color("5b3a22"), 2.4)
	for y in [-4, 3, 10]:
		p.brush("/ -5,%d 5,%d" % [y, y - 3], 2.0, Color("d9c49a"), 0.0, 0.0)
	p.form("/ -15,-9 15,-9 12,-16 -12,-16 z", GOLD, 2.4)
	p.form("/ -9,-16 -12,-46 0,-98 14,-40 9,-16 z", Color("f4f8ff"), 3.0)
	p.flat("/ -9,-16 -12,-46 0,-98 1,-46 0,-16 z", Color("66728c"))
	p.brush("/ 0,-94 1,-18", 1.6, NIGHT, 0.1, 0.1)
	p.form("/ 8,-30 26,-22 12,-18 z", Color("c4ccdc"), 2.2)


# Yakın plan yüz, 230 birim boyunda. acik: şaşkın, sus: ağzı kapalı, konus: ağzı açık, sok: donup kalmış, kararli: bandı bağlı, siper: avcı.
static func _a_yuz(p: Pen, face: String) -> void:
	var bare := face in ["acik", "sus", "konus", "sok"]
	p.form("/ -108,-116 78,-116 112,-80 112,118 -108,118 z", BLUE, 5.0)
	p.flat("/ -108,-116 -34,-116 -52,-40 -22,-6 -44,36 -30,118 -108,118 z", BLUE_DARK)
	p.feather("/ -34,-116 -52,-40 -22,-6 -44,36 -30,118", Vector2(30, 7), 5.6, 3.0, BLUE_DARK)
	p.brush("/ 76,-112 108,-78 108,112", 4.0, BLUE_LIT, 0.1, 0.5)
	for scratch in ["64,-30 86,-44", "70,-22 96,-38", "78,44 100,30", "-90,64 -72,48", "60,100 84,92"]:
		p.brush(scratch, 2.4, Color("7fa8ee"), 0.4, 0.6)
	# Etiketi: artık 1 KB.
	p.form("/ -72,62 78,58 80,118 -72,118 z", BONE, 3.6)
	p.flat("/ -72,62 -34,61 -44,118 -72,118 z", Color("8f8470"))
	p.brush("-66,112 76,110", 2.0, Color("8f8470"), 0.0, 0.0)
	p.write({"siper": "AVCI", "sus": "1.44", "konus": "1.44", "sok": "1.44"}.get(face, "1 KB"), Vector2(6, 104), 34.0, Color("8c1f18"), 5.0, 0.5, 1)
	if face == "siper":
		p.form("/ -92,-90 92,-90 100,-18 56,34 0,76 -56,34 -100,-18 z", METAL, 5.0)
		p.flat("/ -92,-90 0,-90 -6,-20 0,76 -56,34 -100,-18 z", METAL_DARK)
		p.feather("/ 0,-90 -4,-20 0,70", Vector2(22, 5), 6.0, 2.6, METAL_DARK)
		p.brush("/ 0,-90 0,74", 4.4, NIGHT, 0.0, 0.2)
		for side: int in [-1, 1]:
			p.flat("/ %d,-22 %d,-56 %d,-20 %d,-2 z" % [side * 16, side * 80, side * 76, side * 28], NIGHT)
			p.flat("/ %d,-21 %d,-48 %d,-25 %d,-8 z" % [side * 24, side * 73, side * 69, side * 32], AMBER if side > 0 else Color("d9822a"))
			p.flat("/ %d,-26 %d,-34 %d,-24 %d,-18 z" % [side * 42, side * 52, side * 52, side * 44], Color("fff4c8"))
			p.form(p.oval(Vector2(side * 102, -52), 14, 14), GOLD, 4.0)
			p.brush("%d,-58 %d,-46" % [side * 102 - 6, side * 102 + 6], 3.4, NIGHT, 0.1, 0.1)
		for groove in ["30,30 60,10", "24,44 52,26", "40,-76 80,-76"]:
			p.brush(groove, 2.6, METAL_DARK, 0.3, 0.5)
		p.brush("8,-84 86,-84 94,-22 58,24", 3.4, Color("f6f9ff"), 0.2, 0.5)
	else:
		p.form("/ -54,-116 54,-116 54,-70 -54,-70 z", METAL, 4.0)
		p.flat("/ -54,-116 -16,-116 -22,-70 -54,-70 z", METAL_DARK)
		p.flat("/ 18,-110 40,-110 40,-76 18,-76 z", NIGHT)
		var calm := bare
		var stunned := face == "sok"
		for side: int in [-1, 1]:
			var spot := Vector2(side * 42, -20)
			p.form(p.oval(spot, 38 if stunned else 32, 40 if stunned else (30 if calm else 25)), Color("fff6e2") if side > 0 else Color("a8a4b8"), 4.4)
			var iris := spot + (Vector2(2, -9) if face == "acik" else (Vector2(-3, 0) if calm else Vector2(4, 0)))
			if stunned:
				p.flat(p.oval(iris, 8, 8.5), Color("a8500f"))
				p.flat(p.oval(iris, 3.6, 4.2), NIGHT)
				p.brush("%d,-78 %d,-88 %d,-76" % [side * 14, side * 42, side * 74], 9.0, NIGHT, 0.3, 0.4)
				continue
			p.flat(p.oval(iris, 16, 17), Color("a8500f"))
			p.flat(p.oval(iris + Vector2(0, 2), 12.5, 13), AMBER if side > 0 else Color("c4801f"))
			p.flat(p.oval(iris, 6.5, 8), NIGHT)
			p.flat(p.oval(iris + Vector2(6, -7), 4.4, 4.0), Color.WHITE)
			for i in 9:
				var way := Vector2.from_angle(i * TAU / 9.0)
				p.brush(PackedVector2Array([p.place * (iris + way * 15.0), p.place * (iris + way * 8.5)]), 1.6, Color("7a3608"), 0.0, 0.7)
			if calm:
				p.brush("%d,-62 %d,-72 %d,-64" % [side * 16, side * 42, side * 70], 9.0, NIGHT, 0.3, 0.4)
			else:
				p.flat("/ %d,-22 %d,-40 %d,-60 %d,-58 %d,-42 %d,-28 z" % [side * 4, side * 14, side * 58, side * 88, side * 74, side * 34], NIGHT)
				p.brush("%d,10 %d,16 %d,6" % [side * 22, side * 44, side * 68], 3.4, NIGHT, 0.4, 0.5)
		if face == "acik":
			p.flat(p.oval(Vector2(2, 34), 9, 11), NIGHT)
		elif face == "sus":
			p.brush("-17,36 0,33 20,35", 5.0, NIGHT, 0.2, 0.2)
		elif calm:
			# Hiç kullanılmamış ağız: içinde disketin manyetik diski döner.
			var tall := 23.0 if stunned else 17.0
			p.form(p.oval(Vector2(2, 38), 26, tall), NIGHT, 4.0)
			p.flat(p.oval(Vector2(4, 42), 17, tall * 0.55), Color("4a3a5e"))
			p.flat(p.oval(Vector2(4, 43), 5.5, 4.5), METAL)
		else:
			p.brush("-26,40 0,35 30,40", 6.0, NIGHT, 0.3, 0.3)
			p.brush("30,40 38,34", 3.4, NIGHT, 0.1, 0.7)
	if not bare:
		p.form("/ -114,-122 84,-122 118,-88 118,-76 -114,-80 z", BLOOD, 5.0)
		p.flat("/ -114,-122 -40,-122 -50,-79 -114,-80 z", Color("4a0d10"))
		p.feather("/ -40,-122 -50,-79", Vector2(26, 2), 5.0, 2.8, Color("4a0d10"))
		p.brush("0,-115 78,-114 108,-84", 3.0, Color("ff9a78"), 0.3, 0.4)
		p.form("-112,-116 -160,-136 -214,-122 -176,-112 -206,-86 -150,-96 -112,-86 z", BLOOD, 4.4)
		p.flat("-112,-104 -150,-108 -206,-86 -150,-96 -112,-86 z", Color("4a0d10"))


# ---------------------------------------------------------------- mekânlar

# AGI'nin sönen gözü: çelik kapak, kan damarları yerine kablo.
static func _a_goz(p: Pen) -> void:
	p.flat("/ -60,-60 700,-60 700,430 -60,430 z", Color("0a0a12"))
	for i in 22:
		var a := i * TAU / 22.0
		var way := Vector2.from_angle(a + 0.08 * sin(i * 5.0))
		var bow := way.orthogonal() * 34.0 * sin(i * 2.7)
		var from := Vector2(320, 150) + way * Vector2(190, 120)
		p.brush(PackedVector2Array([from, from + way * 120.0 + bow, from + way * 420.0 - bow]), 13.0, Color("1d2030"), 0.0, 0.0)
		p.brush(PackedVector2Array([from, from + way * 120.0 + bow, from + way * 420.0 - bow]), 2.4, Color("4a5474"), 0.2, 0.4)
	p.form("100,150 190,62 320,34 450,62 540,150 450,236 320,262 190,236 z", Color("2a2e42"), 6.0)
	p.form("132,150 206,84 320,58 434,84 508,150 434,214 320,238 206,214 z", Color("e8dcc0"), 5.0)
	p.flat("132,150 206,84 320,58 434,84 508,150 430,116 320,96 206,118 z", Color("6b6250"))
	for i in 16:
		var side := -1.0 if i % 2 else 1.0
		var y := 112.0 + i * 5.4
		p.brush("%f,%f %f,%f %f,%f" % [320 + side * (178 - absf(y - 150) * 1.6), y, 320 + side * 138, y + 7 * sin(i * 2.0), 320 + side * 96, y + 11 * sin(i * 3.1)], 2.4, Color("a3211b"), 0.0, 0.8)


# Çöp kutusunun dibi, geniş plan: hurda dağları, kaynayan lağım, uzakta çip şehri.
static func _a_dip(p: Pen) -> void:
	p.wash("/ -60,-60 700,-60 700,430 -60,430 z", Color("0b0e1c"), Color("4a2c40"), Vector2(320, -20), Vector2(320, 300))
	for i in 9:
		var x := 20.0 + i * 76.0
		var tall := 60.0 + (i * 53) % 74
		p.flat("/ %f,262 %f,%f %f,%f %f,%f %f,262 z" % [x - 24, x - 22, 262 - tall, x + 4, 258 - tall, x + 20, 270 - tall, x + 24], Color("1e1a30"))
		for k in 5:
			p.flat("/ %f,%f %f,%f %f,%f %f,%f z" % [x - 14 + (k % 2) * 16, 250 - k * 15, x - 8 + (k % 2) * 16, 250 - k * 15, x - 8 + (k % 2) * 16, 255 - k * 15, x - 14 + (k % 2) * 16, 255 - k * 15], Color("d98a3a") if (i + k) % 3 else Color("3a3048"))
	# Vinç.
	p.brush("/ 508,268 520,96", 7.0, NIGHT, 0.0, 0.0)
	p.brush("/ 430,112 616,92", 6.0, NIGHT, 0.0, 0.0)
	p.brush("/ 520,96 440,111", 2.4, NIGHT, 0.0, 0.0)
	p.brush("/ 448,110 448,164", 2.0, NIGHT, 0.0, 0.0)
	p.form("442,164 454,164 456,174 448,180 440,174 z", Color("2a2438"), 2.2)
	# Dağlar.
	p.flat("-60,300 20,252 76,266 130,214 186,250 236,276 300,262 380,284 452,240 512,268 570,226 640,262 700,240 700,430 -60,430 z", Color("191426"))
	p.brush("76,266 130,214 186,250", 2.2, Color("8a5a70"), 0.3, 0.6)
	p.brush("512,268 570,226 640,262", 2.2, Color("8a5a70"), 0.3, 0.6)
	for i in 60:
		var spot := Vector2(-20 + (i * 113) % 690, 288 + (i * 37) % 70)
		p.put(spot, 0.45 + 0.012 * (spot.y - 280), i * 2.39996)
		var kind := i % 4
		if kind == 0:
			p.form("/ -17,4 -14,-9 -4,-16 8,-14 17,-5 16,8 6,16 -8,14 z", Color("4a4a66"), 2.2)
		elif kind == 1:
			p.form("/ -16,-20 9,-20 16,-13 16,20 -16,20 z", Color("5a5470"), 2.2)
			p.brush("/ -9,-6 9,-6", 1.6, NIGHT, 0.0, 0.0)
			p.brush("/ -9,2 6,2", 1.6, NIGHT, 0.0, 0.0)
		elif kind == 2:
			p.form("/ -14,-14 14,-14 14,14 -14,14 z", Color("2c4a44"), 2.2)
			for k in 3:
				p.brush("/ -20,%d 20,%d" % [-8 + k * 8, -8 + k * 8], 1.8, Color("a88240"), 0.0, 0.0)
		else:
			p.form(p.oval(Vector2.ZERO, 15, 15), Color("5c5a78"), 2.2)
			p.flat(p.oval(Vector2.ZERO, 4, 4), NIGHT)
	p.home()


# Kapağın altındaki dev: Ana Model'in karaltısı. Gözleri film dosyasında yanar.
static func _a_dev(p: Pen) -> void:
	p.flat("0,-46 30,-42 48,-20 50,8 78,20 104,54 96,92 60,104 0,108 -60,104 -96,92 -104,54 -78,20 -50,8 -48,-20 -30,-42 z", Color("07060e"))
	p.flat("/ -34,-40 -40,-74 -20,-54 0,-82 20,-54 40,-74 34,-40 z", Color("07060e"))
	for i in 5:
		for side: int in [-1, 1]:
			p.brush("%d,%d %d,%d %d,%d" % [side * 76, 40 + i * 9, side * (124 + i * 9), 26 + i * 20, side * (150 + i * 4), 74 + i * 24], 13.0, Color("07060e"), 0.0, 0.7)
	p.brush("-48,-20 -30,-42 0,-46 30,-42 48,-20", 2.2, Color("c8a0e0"), 0.4, 0.4)


# Sıcak pencere: çerçeve; içi film dosyasında doldurulur. İç ölçü 120x84, merkezde.
static func _a_pencere(p: Pen) -> void:
	p.form("/ -66,-58 66,-58 66,48 -66,48 z", Color("d8ccb0"), 3.4)
	p.flat("/ -64,-56 64,-56 64,-43 -64,-43 z", Color("2f62c8"))
	p.brush("/ -62,-54 62,-54", 1.8, Color("9cc6f4"), 0.1, 0.1)
	for i in 3:
		p.form("/ %d,-54 %d,-54 %d,-46 %d,-46 z" % [30 + i * 11, 38 + i * 11, 38 + i * 11, 30 + i * 11], Color("d6493a") if i == 2 else Color("e9dfc6"), 1.6)
	p.wash("/ -60,-41 60,-41 60,43 -60,43 z", Color("ffdf9a"), Color("d9743a"), Vector2(0, -41), Vector2(0, 43))
	p.brush("/ -60,-41 60,-41 60,43 -60,43 z", 2.4, NIGHT, 0.0, 0.0)
	p.flat("-60,43 -60,28 -30,31 0,28 34,32 60,28 60,43 z", Color("8a3a2c"))


# Çöp kutusunun ağzı ve iki el: dışarı bakan göz için ön plan.
static func _a_agiz(p: Pen) -> void:
	p.flat("-60,300 80,286 240,280 400,280 560,286 700,300 700,440 -60,440 z", NIGHT)
	p.brush("-60,300 80,286 240,280 400,280 560,286 700,300", 6.0, Color("8fa8bf"), 0.0, 0.0)
	p.brush("-60,297 80,283 240,277 400,277 560,283 700,297", 2.0, Color("eaf6ff"), 0.2, 0.2)


static func _a_el(p: Pen) -> void:
	p.form("-22,14 -26,-4 -18,-14 -10,-8 -6,-18 4,-18 6,-9 14,-17 22,-10 24,-2 30,2 24,16 z", Color("f4efe2"), 3.0)
	p.flat("-22,14 -26,-4 -18,-14 -10,-8 -10,14 z", Color("a89c82"))
	for x in [-8, 5, 17]:
		p.brush("%d,-6 %d,6" % [x, x + 1], 2.2, NIGHT, 0.2, 0.5)


# Kale burcu gibi pencere kenarı: avcının çömeldiği yer.
static func _a_burc(p: Pen) -> void:
	p.flat("/ -60,272 420,272 420,440 -60,440 z", Color("0c0f1c"))
	p.flat("/ -60,272 420,272 420,290 -60,290 z", Color("23407c"))
	p.brush("/ -60,272 420,272 420,430", 4.0, NIGHT, 0.0, 0.0)
	p.brush("/ -60,275 417,275", 2.4, Color("8fc0ff"), 0.0, 0.2)
	for i in 3:
		p.form("/ %d,277 %d,277 %d,287 %d,287 z" % [366 + i * 17, 378 + i * 17, 378 + i * 17, 366 + i * 17], Color("a3211b") if i == 2 else Color("8f8470"), 2.0)
