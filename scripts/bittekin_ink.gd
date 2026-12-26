extends RefCounted
## Bittekin'in ciddi hali, mürekkeple. Parçalar bir kez kurulup saklanır: `piece(ad, tohum)` ağı verir.
## Yeni parça = `_<ad>(p)` işlevi; "s_" ile başlayanlar bittekin_sets.gd'de, "a_" ile başlayanlar avci_ink.gd'dedir. Ölçü: 1 birim = mantık pikseli; başlar (0,0) çevresinde, ayaklar y = 0'dadır.

const Pen := preload("res://scripts/ink_pen.gd")
const NIGHT := Pen.NIGHT
const BONE := Pen.BONE
const BLOOD := Pen.BLOOD
const ICE := Color("8fe9ff")
const STEEL := Color("9fb4c4")
const GOLD := Color("e8b04a")

static var _kept: Dictionary[String, ArrayMesh] = {}


static func piece(id: String, luck := 0) -> ArrayMesh:
	var key := "%s:%d" % [id, luck]
	if not _kept.has(key):
		var pen := Pen.new(luck + 3)
		var halves := id.split("#")
		var parts := halves[0].split(":")
		var brush := Callable(load("res://scripts/%s.gd" % {"s_": "bittekin_sets", "a_": "avci_ink"}.get(id.left(2), "bittekin_ink")), "_" + parts[0])
		if parts.size() > 1:
			brush.call(pen, parts[1])
		else:
			brush.call(pen)
		if halves.size() > 1:
			pen.cleave(halves[1] == "ust")
		_kept[key] = pen.mesh()
	return _kept[key]


## Parçayı basar; beat kaynamayı sürer (saniyede ~7 kez öbür kopya).
static func stamp(canvas: CanvasItem, id: String, at: Transform2D, beat := 0.0, tint := Color.WHITE) -> void:
	canvas.draw_set_transform_matrix(at)
	canvas.draw_mesh(piece(id, int(beat * 7.0) % 2), null, Transform2D.IDENTITY, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Portrenin parçaları (warm ile önceden kurulur).
const FACE := ["kilit_sac", "kilit_govde", "tarak:pembe", "kilit:kapali", "kilit:konus", "kilit:nefret", "kilit:sus"]
static var _warmed := 0


## Her çağrıda bir parça kurar; bitince false. Oyun açılırken kare kare çağrılır ki ilk LOCK IN takılmasın.
static func warm() -> bool:
	if _warmed >= FACE.size() * 2:
		return false
	piece(FACE[_warmed / 2], _warmed % 2)
	_warmed += 1
	return true


## LOCK IN portresi. at: başın merkezi. mood: kapali, konus, nefret, sus (gözü kapalı), donuk (dümdüz ağız).
static func portrait(canvas: CanvasItem, at: Vector2, zoom: float, mood: String, clock: float, tint := Color.WHITE, comb := true) -> void:
	var breath := sin(clock * 2.1)
	var body := Transform2D(0.0, Vector2(zoom, zoom * (1.0 + 0.008 * breath)), 0.0, at)
	if comb:
		stamp(canvas, "tarak:pembe", body * Transform2D(-0.3 + 0.012 * breath, Vector2.ONE * 1.15, 0.0, Vector2(-128, 126)), clock, tint)
	stamp(canvas, "kilit_sac", body * Transform2D(0.05 * sin(clock * 2.7), Vector2(1.0 + 0.04 * sin(clock * 3.9), 1.0), 0.07 * sin(clock * 3.3), Vector2(0, 2.0 * breath)), clock, tint)
	stamp(canvas, "kilit_govde", body, clock, tint)
	stamp(canvas, "kilit:" + mood, body * Transform2D(0.0, Vector2(0, 1.6 * breath)), clock, tint)


## Gözden taşan buz ışığı (portrenin üstüne).
static func glint(canvas: CanvasItem, at: Vector2, zoom: float, power: float) -> void:
	if power < 0.02:
		return
	for eye: Array in [[Vector2(36, -6), 1.0], [Vector2(-35, -5), 0.7]]:
		var spot: Vector2 = at + eye[0] * zoom
		var far := 46.0 * zoom * power * float(eye[1])
		canvas.draw_colored_polygon(PackedVector2Array([spot + Vector2(-far, 0), spot + Vector2(0, -1.5 * zoom), spot + Vector2(far * 1.6, 0), spot + Vector2(0, 1.5 * zoom)]), Color(ICE, 0.75 * power))
		canvas.draw_circle(spot, 9.0 * zoom * power, Color(ICE, 0.22 * power))


## Merkeze doğru sivrilen hız çizgileri.
static func rays(canvas: CanvasItem, at: Vector2, hole: float, tint: Color, count: int, clock: float) -> void:
	var jump := floorf(clock * 14.0)
	for i in count:
		var a := (i + 0.6 * sin(jump * 3.1 + i * 5.0)) * TAU / count
		var way := Vector2.from_angle(a)
		var side := way.orthogonal() * (2.0 + 8.0 * absf(sin(i * 7.7)))
		canvas.draw_colored_polygon(PackedVector2Array([at + way * hole * (1.0 + 0.45 * absf(sin(i * 3.3 + jump))), at + way * 780.0 + side, at + way * 780.0 - side]), tint)


## Kılıç izi: iki ucu sivri, ortası kalın yay. on 0..1: çekilir ve söner.
static func slash(canvas: CanvasItem, from: Vector2, to: Vector2, width: float, on: float, tint := Color.WHITE, bend := 0.12) -> void:
	if on <= 0.01 or width * (1.0 - on) < 0.3 or from.distance_to(to) < 4.0:
		return
	var tip := minf(1.0, on * 3.5)
	var up := PackedVector2Array()
	var low := PackedVector2Array()
	var side := from.direction_to(to).orthogonal()
	for i in 13:
		var k := tip * i / 12.0
		var spot := from.lerp(to, k) - side * from.distance_to(to) * bend * sin(PI * k)
		var body := width * (1.0 - on) * sin(PI * clampf(float(i) / 12.0, 0.02, 0.98))
		up.append(spot - side * body)
		low.append(spot + side * body * 0.5)
	low.reverse()
	canvas.draw_colored_polygon(up + low, tint)


# ---------------------------------------------------------------- LOCK IN

# Başın arkasındaki üç tel ile pelerin; ayrı parçadır, rüzgârda ayrı sallanır.
static func _kilit_sac(p: Pen) -> void:
	for lock: Array in [["-40,-84 -66,-112 -106,-126 -150,-122 -186,-104", 15.0], ["-10,-96 -32,-130 -76,-152 -128,-156 -174,-142", 18.0], ["22,-94 8,-132 -34,-164 -84,-176 -132,-172", 15.0]]:
		p.brush(lock[0], lock[1], NIGHT, 0.0, 0.95)
		p.brush(lock[0], lock[1] * 0.18, Color(ICE, 0.75), 0.5, 0.6)


static func _kilit_govde(p: Pen) -> void:
	# Havlu pelerin: yakası kalkık, bir omuzda düğümlü.
	p.form("-60,84 -118,96 -176,128 -226,196 -240,300 240,300 222,190 168,124 112,94 58,84 0,110 z", Color("8d2f52"), 3.4)
	p.flat("-60,84 -118,96 -176,128 -226,196 -240,300 -96,300 -84,190 -70,130 z", Color("35101f"))
	for fold in ["-150,118 -178,190 -186,300", "-112,100 -132,180 -130,300", "146,112 176,186 190,300", "112,98 140,170 150,300"]:
		p.brush(fold, 5.0, Color("1d0a13"), 0.6, 0.2)
	p.brush("176,132 214,192 228,290", 2.2, Color("e48aa8"), 0.4, 0.6)
	for y in [214, 238]:
		p.brush("98,%d 160,%d 226,%d" % [y + 6, y - 2, y - 14], 5.0, Color("d9a6b6"), 0.1, 0.1)
	# Boyun ve gövde.
	p.form("/ -54,50 -58,96 -92,122 -112,300 112,300 100,124 64,96 58,50 z", Color("8f8650"), 3.0)
	p.flat("/ -54,50 -58,96 -92,122 -112,300 -8,300 -4,170 -12,128 4,104 -4,88 z", Color("24211b"))
	p.brush("46,72 34,104 10,130", 3.4, NIGHT, 0.2, 0.7)
	p.brush("-2,128 40,122 74,134", 2.6, NIGHT, 0.5, 0.6)
	p.feather("30,72 40,108", Vector2(-16, 8), 4.5, 2.2)
	# Atlet.
	p.form("-54,132 -40,138 -22,176 24,178 46,136 60,132 84,220 88,300 -88,300 -78,210 z", Color("d8ccb0"), 3.0)
	p.flat("-54,132 -40,138 -22,176 -2,178 -8,236 -4,300 -88,300 -78,210 z", Color("4a4238"))
	for fold in ["60,150 50,200 58,262", "30,184 24,230 34,300"]:
		p.brush(fold, 2.4, Color("6a5f4c"), 0.5, 0.7)
	p.put(Vector2(24, 232), 1.0, -0.03)
	p.write("8 BİT", Vector2(0, 0), 30.0, Color("24406e"), 4.4, 0.5, 1)
	p.home()


# Yüz: ışık sağdan vurur, solu gölgeye gömülür. mood: kapali, konus, nefret, sus (gözü kapalı).
static func _kilit(p: Pen, mood: String) -> void:
	var skin := Color("cdc688")
	var mid := Color("a39a5e")
	var deep := Color("4b4630")
	var rim := Color("eafcff")
	# Kulaklar: biri yelken, biri fındık.
	p.form("-66,-26 -84,-46 -104,-40 -112,-14 -104,16 -86,34 -68,28 z", deep, 3.0)
	p.brush("-78,-28 -96,-26 -98,-2 -84,14", 3.4, NIGHT, 0.2, 0.7)
	p.form("66,-24 78,-34 88,-24 86,-2 74,14 65,10 z", mid, 2.8)
	p.brush("72,-20 80,-16 76,0", 2.4, NIGHT, 0.3, 0.6)
	# Kafa.
	var skull := "/ 2,-103 20,-102 38,-96 53,-84 63,-68 69,-48 70,-24 68,0 70,22 68,46 62,66 46,86 28,101 6,106 -14,104 -36,92 -54,72 -62,50 -66,24 -68,0 -72,-24 -71,-48 -63,-70 -50,-87 -34,-97 -16,-102 z"
	p.flat(skull, mid)
	# Işık düzlemleri: alın, elmacık, burun sırtı, çene.
	p.flat("/ 14,-98 40,-92 60,-72 67,-46 64,-34 40,-30 18,-22 10,-30 z", skin)
	p.flat("/ 22,10 44,6 66,2 67,24 60,40 46,36 26,24 z", skin)
	p.flat("/ 4,-14 12,-16 17,14 22,30 14,38 6,34 z", Color("e6e0ac"))
	p.flat("/ 10,78 30,76 50,64 58,66 44,84 26,97 8,101 z", skin)
	# Gölge: yüzün solu, kırık bir sınırla.
	p.flat("/ -4,-104 -36,-100 -64,-78 -74,-44 -68,0 -66,24 -62,50 -54,72 -36,92 -14,104 4,106 6,86 -4,72 8,66 -2,54 4,42 -6,36 2,24 -2,2 4,-14 -4,-24 8,-40 0,-62 8,-84 z", Color("211d1a"))
	p.feather("/ 8,-84 0,-62 8,-40", Vector2(17, 5), 4.2, 2.2, Color("211d1a"))
	p.feather("/ -2,54 8,66 -4,72 4,84", Vector2(15, 1), 4.0, 2.2, Color("211d1a"))
	# Göz çukurları.
	p.flat("4,-22 22,-34 50,-38 66,-30 62,-10 46,2 24,4 8,-6 z", Color("342d22"))
	if mood == "sus":
		for lid: String in ["12,-2 28,5 46,4 60,-6", "-11,-2 -26,5 -44,4 -58,-5"]:
			p.brush(lid, 5.6, NIGHT, 0.3, 0.3)
		for lash: String in ["26,5 24,12", "38,6 38,13", "50,2 54,9"]:
			p.brush(lash, 2.6, NIGHT, 0.0, 0.7)
		p.brush("16,12 36,17 56,10", 2.4, Color("6f673e"), 0.5, 0.6)
	else:
		# Sağ göz: kısık, buz gibi.
		p.flat("/ 13,-4 24,-9 42,-12 57,-10 50,-2 36,3 21,2 z", rim)
		p.flat("/ 28,-10 44,-12 45,-6 42,0 36,3 30,2 27,-4 z", Color("1377a8"))
		p.flat("/ 30,-10 42,-12 42,-5 39,0 35,1 31,-1 z", ICE)
		p.flat(p.oval(Vector2(36, -6), 2.0, 3.4), NIGHT)
		p.flat(p.oval(Vector2(39, -8), 1.5, 1.2), Color.WHITE)
		p.brush("/ 9,-3 24,-11 42,-14 62,-11", 5.6, NIGHT, 0.2, 0.35)
		p.brush("17,2 34,6 52,-1", 2.6, NIGHT, 0.5, 0.5)
		p.brush("16,10 36,15 56,8", 2.4, Color("6f673e"), 0.5, 0.6)
		# Sol göz: gölgenin içinde yalnız parıltısı.
		p.flat("/ -14,-4 -28,-9 -46,-11 -57,-8 -47,0 -28,3 z", Color("16465e"))
		p.flat("/ -41,-11 -29,-10 -28,-3 -32,2 -37,2 -41,-3 z", ICE)
		p.flat(p.oval(Vector2(-35, -5), 1.9, 3.2), NIGHT)
		p.flat(p.oval(Vector2(-32, -7), 1.4, 1.2), Color.WHITE)
		p.brush("/ -9,-3 -26,-11 -44,-13 -61,-9", 5.6, NIGHT, 0.2, 0.35)
	# Kaşlar: tek hamlelik iki kama.
	p.flat("/ 3,-6 8,-20 26,-30 48,-42 70,-47 66,-36 50,-26 30,-15 12,-6 z", NIGHT)
	p.flat("/ -3,-6 -8,-20 -26,-29 -46,-40 -70,-45 -66,-34 -50,-25 -30,-14 -12,-6 z", NIGHT)
	p.feather("/ 14,-24 36,-36 64,-46", Vector2(11, -8), 4.6, 2.6)
	# Kaş arası.
	p.brush("4,-20 7,-32 3,-46", 2.6, NIGHT, 0.3, 0.8)
	p.brush("-4,-22 -6,-34", 2.2, Color("6f673e"), 0.3, 0.7)
	# Burun: kırılmış, iyileşmiş, yine kırılmış.
	p.brush("4,-10 1,6 6,18 -2,32", 3.2, NIGHT, 0.4, 0.4)
	p.brush("-4,33 6,41 18,38 24,30", 3.4, NIGHT, 0.4, 0.4)
	p.flat("8,35 14,33 18,36 12,39 z", NIGHT)
	# Yara: kaşın üstünden çeneye.
	p.brush("44,-72 50,-44 56,-14 60,18 56,40", 4.4, Color("7c3a34"), 0.3, 0.5)
	p.brush("46,-70 52,-42 58,-12 61,16", 1.4, Color("f0c9a8"), 0.3, 0.5)
	for y in [-60, -34, 12, 28]:
		p.brush("%f,%d %f,%d" % [43.0 + (y + 60) * 0.13, y + 3, 57.0 + (y + 60) * 0.13, y - 3], 2.0, Color("7c3a34"), 0.3, 0.3)
	# Avurt ve çene kasları.
	p.feather("30,34 44,46 54,48", Vector2(-9, 17), 4.4, 2.4)
	p.feather("/ 67,20 58,56 42,80", Vector2(-13, 1), 5.0, 2.2)
	# Ağız.
	match mood:
		"konus":
			p.flat("-22,60 0,56 26,57 32,62 24,74 2,78 -18,74 z", NIGHT)
			p.flat("-16,61 0,58 24,60 22,65 2,66 -14,66 z", BONE)
			for x in [-8, 0, 8, 16]:
				p.brush("%d,59 %d,66" % [x, x], 1.2, Color("57503c"), 0.0, 0.2)
			p.brush("-4,84 8,87 20,83", 2.4, NIGHT, 0.5, 0.5)
		"nefret":
			p.flat("/ -26,74 -16,60 4,56 22,52 40,46 44,54 38,68 24,78 2,82 -16,82 z", NIGHT)
			p.flat("/ -14,64 4,60 22,56 38,50 38,58 24,64 4,68 -14,71 z", BONE)
			p.flat("/ -16,79 -14,74 4,72 24,69 36,63 30,72 20,76 2,79 z", Color("cfc09c"))
			for x in [-6, 3, 12, 21, 30]:
				p.brush("%d,%d %d,%d" % [x, 61 - (x + 6) * 0.26, x - 1, 80 - (x + 6) * 0.26], 1.5, Color("57503c"), 0.0, 0.2)
			p.brush("-26,74 -32,82", 2.6, NIGHT, 0.1, 0.8)
			p.brush("40,46 48,36 46,26", 3.0, NIGHT, 0.2, 0.7)
			p.brush("22,30 34,38 40,50", 2.4, NIGHT, 0.4, 0.5)
		"donuk":
			# Sırıtmaz: iki ucu da aşağıda.
			p.brush("-27,69 -8,64 12,64 31,70", 4.6, NIGHT, 0.2, 0.2)
			p.brush("-4,76 9,79 21,76", 2.6, NIGHT, 0.5, 0.5)
		_:
			p.brush("-26,66 -8,62 12,64 32,60", 4.2, NIGHT, 0.25, 0.3)
			p.brush("32,60 38,66", 2.6, NIGHT, 0.1, 0.8)
			p.brush("-2,74 10,77 22,73", 2.6, NIGHT, 0.5, 0.5)
	# Donmuş sümük: ciddi ama yine o.
	p.form("10,39 16,39 15,50 13,57 11,50 z", Color("c8f4ff"), 1.4, Color("2f6f86"))
	p.brush("12,41 12,51", 1.2, Color.WHITE, 0.2, 0.6)
	# Dış çizgi ve sağdan vuran buz ışığı.
	p.brush(skull, 4.2, NIGHT, 0.0, 0.0)
	p.brush("40,-97 62,-76 70,-44 69,-6 65,27 56,56 38,82", 2.8, rim, 0.5, 0.5)
	p.brush("-60,-80 -70,-46 -69,-6 -65,28 -56,56", 1.8, Color(ICE, 0.55), 0.5, 0.6)


# ---------------------------------------------------------------- tarak

# Sapı aşağı, dişleri sola bakan bir balta gibi. Avuç (0,0)'dadır.
static func _tarak(p: Pen, kind: String) -> void:
	var old := kind == "altin"
	# Sap iki parçadır; kırılma yeri tırtıklıdır (cleave ortadan böler).
	for half: Array in [["-4,-128 4,-128 4.6,-32 1.4,-20 -1.4,-37 -4.6,-25", "0,-128 4,-128 4.6,-32 1.4,-20 0,-28"], ["-4.6,-25 -1.4,-37 1.4,-20 4.6,-32 5,96 -5,96", "0,-28 1.4,-20 4.6,-32 5,96 1,96"]]:
		p.flat("/ %s z" % half[0], Color("5b3a22"))
		p.flat("/ %s z" % half[1], Color("8a5c34"))
	for edge in ["/ -4,-128 -4.6,-30", "/ 4,-128 4.6,-30", "/ -4.6,-26 -5,96", "/ 4.6,-26 5,96"]:
		p.brush(edge, 2.6, NIGHT, 0.0, 0.0)
	for y in range(20, 90, 9):
		p.brush("-6,%d 6,%d" % [y, y - 5], 3.0, Color("d9c49a"), 0.0, 0.0)
	p.form(p.oval(Vector2(0, 101), 7, 7), Color("39c8ff") if old else BLOOD, 2.4)
	# Dişler: her biri ayrı bıçak.
	for i in 11:
		var x := -62.0 + i * 12.4
		var long := 58.0 - absf(i - 5) * 2.2
		if i == 7 and not old:
			long = 20.0
		p.form("/ %f,-134 %f,-134 %f,%f z" % [x - 4.6, x + 4.6, x + (2.0 if i % 3 else -1.0), -134.0 + long], STEEL, 2.0)
		p.flat("/ %f,-134 %f,-134 %f,%f z" % [x + 0.6, x + 4.2, x + (2.0 if i % 3 else -1.0), -136.0 + long], Color("eefaff"))
	p.form("/ -72,-134 -66,-164 66,-164 72,-134 z", Color("d79a35") if old else Color("d0587f"), 3.0)
	p.flat("/ -70,-136 -67,-148 67,-148 70,-136 z", Color("7a4a16") if old else Color("7c2645"))
	p.brush("-62,-160 0,-161 62,-160", 2.4, Color("fff0b8") if old else Color("ffc3d6"), 0.2, 0.2)
	if old:
		p.form("/ 0,-158 9,-149 0,-140 -9,-149 z", Color("39c8ff"), 2.0)
		p.brush("-52,-150 -34,-154 -18,-149", 2.0, Color("fff0b8"), 0.4, 0.5)
		p.brush("52,-150 34,-154 18,-149", 2.0, Color("fff0b8"), 0.4, 0.5)
	else:
		p.put(Vector2(0, -143))
		p.write("BIT-O", Vector2(0, 0), 15.0, BONE, 2.6, 0.5, 1)
		p.home()
	p.form("/ -8,-134 8,-134 7,-96 -7,-96 z", Color("cdb88c"), 2.4)
	for y in [-126, -116, -106]:
		p.brush("-8,%d 8,%d" % [y, y - 5], 1.8, Color("8f7a50"), 0.0, 0.0)


# Sapı kavrayan yumruk; tarağın üstüne biner.
static func _yumruk(p: Pen) -> void:
	p.form("-15,-17 4,-20 16,-14 18,8 12,19 -12,20 -19,8 z", Color("a39a5e"), 2.8)
	p.flat("-15,-17 -4,-19 -6,19 -12,20 -19,8 z", Color("332d22"))
	for y in [-8, 1, 10]:
		p.brush("-14,%d 4,%d 16,%d" % [y, y - 1, y + 1], 2.8, NIGHT, 0.2, 0.2)
	p.brush("-12,-14 2,-6 10,2", 2.4, NIGHT, 0.2, 0.5)
	p.brush("14,-12 17,6", 1.8, Color("eafcff"), 0.3, 0.4)


# ---------------------------------------------------------------- Tekin (gençliği), tam boy. Ayak tabanı y = 0, sağa bakar.

const CLOTH := Color("232838")
const SKIN := Color("d99a68")
const SKIN_DARK := Color("6e3f2c")
const CAPE := Color("a3211b")
const CAPE_DARK := Color("4a0d10")


static func _pelerin(p: Pen, kind: String) -> void:
	var way: String = {
		"dur": "8,-106 -12,-104 -34,-92 -62,-74 -92,-68 -128,-74 -110,-58 -124,-40 -96,-42 -102,-22 -74,-32 -60,-10 -42,-28 -22,-16 -6,-44 z",
		"kes": "24,-88 4,-96 -30,-94 -70,-98 -118,-88 -168,-92 -138,-76 -164,-60 -120,-62 -128,-44 -84,-54 -62,-40 -36,-54 -8,-52 z",
		"diz": "10,-70 -12,-68 -32,-46 -48,-20 -66,2 -30,-2 0,2 22,-6 16,-40 z"}[kind]
	p.form(way, CAPE, 2.6)
	for fold: String in {
		"dur": ["-2,-100 -36,-80 -84,-60 -118,-52", "0,-86 -34,-62 -70,-42 -96,-30", "2,-70 -22,-46 -46,-24"],
		"kes": ["14,-90 -40,-86 -98,-82 -150,-84", "8,-78 -40,-72 -90,-66 -146,-66", "2,-64 -40,-58 -86,-52"],
		"diz": ["0,-64 -20,-36 -40,-6", "8,-58 -2,-30 -8,-2"]}[kind]:
		p.brush(fold, 9.0, CAPE_DARK, 0.7, 0.6)
	p.brush({"dur": "-14,-103 -36,-91 -64,-73 -94,-67", "kes": "2,-95 -32,-93 -72,-97 -116,-87", "diz": "-14,-66 -34,-44 -50,-18"}[kind], 2.0, Color("ff7a55"), 0.4, 0.6)


# Kol + el; ucu tarağın sapına gelir.
static func _uzuv(p: Pen, way: String, width: float, tint: Color, hand := Vector2.INF) -> void:
	p.brush(way, width + 4.0, NIGHT, 0.0, 0.12)
	p.brush(way, width, tint, 0.0, 0.12)
	if hand != Vector2.INF:
		p.form(p.oval(hand, 6.0, 5.4), SKIN, 2.2)
		p.brush("%f,%f %f,%f" % [hand.x - 4, hand.y - 1, hand.x + 4, hand.y - 2], 1.6, SKIN_DARK, 0.2, 0.3)


static func _tekin(p: Pen, pose: String) -> void:
	match pose:
		"dur":
			p.form("/ -12,-56 -18,-30 -22,-8 -24,0 -4,0 -2,-26 5,-44 11,-26 13,0 34,0 32,-6 24,-9 20,-30 16,-56 z", NIGHT, 2.0)
			p.brush("18,-50 22,-30 25,-10", 2.0, STEEL, 0.3, 0.5)
			p.brush("0,-44 -2,-26 -4,-6", 1.4, Color(STEEL, 0.6), 0.4, 0.6)
			p.form("/ -16,-104 -19,-80 -13,-52 17,-52 21,-78 19,-102 6,-108 z", CLOTH, 2.6)
			p.flat("/ -16,-104 -19,-80 -13,-52 2,-52 -2,-78 2,-106 z", NIGHT)
			p.flat("/ -14,-60 18,-60 17,-52 -13,-52 z", GOLD)
			p.flat("/ -14,-60 2,-60 2,-52 -13,-52 z", Color("5c3d14"))
			p.brush("18,-98 20,-80 17,-62", 2.4, STEEL, 0.4, 0.5)
			_uzuv(p, "14,-98 28,-88 34,-72", 10.0, SKIN, Vector2(36, -70))
			p.feather("16,-90 24,-82 30,-72", Vector2(-5, 6), 3.2, 1.8)
			_bas(p, Vector2(4, -108))
		"kes":
			p.form("/ 2,-46 -24,-34 -52,-14 -72,-2 -66,4 -44,0 -18,-16 6,-26 26,-34 44,-24 42,-4 40,2 64,2 62,-4 54,-6 58,-32 34,-48 z", NIGHT, 2.0)
			p.brush("30,-46 56,-32 53,-8", 2.2, STEEL, 0.2, 0.5)
			p.form("/ 8,-88 2,-62 6,-42 34,-44 46,-66 48,-88 30,-96 z", CLOTH, 2.6)
			p.flat("/ 8,-88 2,-62 6,-42 18,-43 18,-66 26,-94 z", NIGHT)
			p.flat("/ 5,-52 38,-54 34,-44 6,-42 z", GOLD)
			p.brush("46,-86 45,-68 36,-54", 2.4, STEEL, 0.4, 0.5)
			_uzuv(p, "18,-86 40,-74 62,-76", 9.0, SKIN_DARK)
			_uzuv(p, "42,-88 62,-84 80,-74", 10.0, SKIN, Vector2(82, -72))
			_bas(p, Vector2(40, -92), 0.14)
		"diz":
			p.form("/ -8,-34 -16,-14 -34,-4 -36,2 0,2 8,-14 22,-30 30,-12 28,2 48,2 46,-4 38,-7 38,-34 18,-44 z", NIGHT, 2.0)
			p.brush("22,-42 37,-32 36,-10", 2.0, STEEL, 0.2, 0.5)
			p.form("/ -10,-70 -14,-50 -8,-32 18,-34 26,-54 22,-72 8,-76 z", CLOTH, 2.6)
			p.flat("/ -10,-70 -14,-50 -8,-32 4,-33 4,-54 8,-76 z", NIGHT)
			_uzuv(p, "18,-68 30,-54 38,-42", 9.0, SKIN, Vector2(40, -41))
			_bas(p, Vector2(14, -72), 0.55)
		"bos":
			p.form("/ -8,-34 -16,-14 -34,-4 -36,2 0,2 8,-14 22,-30 30,-12 28,2 48,2 46,-4 38,-7 38,-34 18,-44 z", NIGHT, 2.0)
			p.form("/ -10,-70 -14,-50 -8,-32 18,-34 26,-54 22,-72 8,-76 z", CLOTH, 2.6)
			p.flat("/ -10,-70 -14,-50 -8,-32 4,-33 4,-54 8,-76 z", NIGHT)
			_uzuv(p, "18,-68 26,-50 24,-34", 9.0, SKIN, Vector2(24, -30))
			_bas(p, Vector2(8, -76), -0.12)


# Küçük boy kafa: profilden, saçı geriye savrulur. neck: boynun dibi.
static func _bas(p: Pen, neck: Vector2, lean := 0.0) -> void:
	p.put(neck, 1.0, lean)
	p.form("/ -6,4 -5,-8 8,-8 9,4 z", SKIN_DARK, 2.0)
	p.form("/ -8,-24 -2,-31 9,-31 14,-24 14,-18 18,-13 14,-11 14,-5 8,-1 0,-3 -6,-9 z", SKIN, 2.2)
	p.flat("/ -8,-24 -2,-31 4,-31 2,-20 5,-12 0,-3 -6,-9 z", SKIN_DARK)
	p.flat("/ 5,-21 15,-20 14,-17 6,-18 z", NIGHT)
	p.brush("7,-7 14,-7", 1.6, NIGHT, 0.2, 0.3)
	p.flat("16,-25 12,-36 -2,-40 -14,-34 -24,-24 -42,-16 -66,-18 -48,-10 -58,0 -34,-4 -20,-2 -10,-8 -9,-20 0,-27 z", NIGHT)
	p.brush("8,-36 -6,-36 -22,-24 -44,-14", 1.6, STEEL, 0.4, 0.6)
	p.flat("/ -9,-27 13,-30 14,-26 -8,-22 z", BLOOD)
	p.home()


# ---------------------------------------------------------------- usta ve bitler

static func _usta(p: Pen, kind: String) -> void:
	var bug := kind == "bocek"
	if bug:
		for side: int in [-1, 1]:
			for i in 3:
				var way := "%d,%d %d,%d %d,%d %d,%d" % [side * 12, -78 + i * 12, side * (40 + i * 5), -112 + i * 22, side * (60 + i * 4), -84 + i * 26, side * (66 + i * 3), -48 + i * 26]
				p.brush(way, 9.0, NIGHT, 0.0, 0.8)
				p.brush(way, 2.2, Color("8a4a22"), 0.3, 0.9)
	p.form("-16,-104 -26,-70 -34,-30 -38,0 36,0 32,-34 24,-72 16,-104 z", Color("4b3d63"), 2.8)
	p.flat("-16,-104 -26,-70 -34,-30 -38,0 2,0 -2,-60 2,-104 z", Color("171222"))
	for fold in ["12,-84 18,-44 20,-4", "4,-60 8,-30 6,-2"]:
		p.brush(fold, 4.0, Color("171222"), 0.6, 0.3)
	p.flat("/ -31,-50 28,-54 30,-45 -33,-41 z", GOLD)
	p.flat("/ -31,-50 0,-52 0,-43 -33,-41 z", Color("5c3d14"))
	p.brush("20,-98 27,-70 34,-32", 2.2, Color("b9a6e0"), 0.4, 0.5)
	p.form("/ -13,-132 -8,-142 8,-142 14,-132 13,-116 6,-106 -7,-106 -13,-116 z", SKIN, 2.4)
	p.flat("/ -13,-132 -8,-142 0,-142 -2,-126 2,-106 -7,-106 -13,-116 z", SKIN_DARK)
	# Ak sakal.
	p.form("-14,-122 -4,-118 4,-119 14,-123 16,-100 10,-76 2,-58 -6,-78 -14,-98 z", BONE, 2.4)
	p.flat("-14,-122 -4,-118 -1,-119 -3,-92 2,-58 -6,-78 -14,-98 z", Color("8f8470"))
	for hair in ["6,-114 8,-94 3,-70", "11,-112 11,-94 8,-80", "1,-112 2,-92 1,-74"]:
		p.brush(hair, 1.4, Color("8f8470"), 0.3, 0.7)
	p.flat("/ -13,-133 -2,-129 -3,-126 -13,-129 z", BONE)
	p.flat("/ 2,-129 14,-134 14,-130 3,-126 z", BONE)
	if bug:
		for side: int in [-1, 1]:
			p.flat(p.oval(Vector2(side * 6, -125), 3.8, 3.2), Color("ffd23c"))
			p.flat("/ %d,-128 %d,-128 %d,-122 %d,-122 z" % [side * 6 - 1, side * 6 + 1, side * 6 + 1, side * 6 - 1], NIGHT)
			p.brush("%d,-142 %d,-160 %d,-172" % [side * 4, side * 10, side * 24], 3.0, NIGHT, 0.0, 0.8)
	else:
		p.brush("-9,-124 -3,-123", 1.8, NIGHT, 0.2, 0.2)
		p.brush("3,-123 10,-125", 1.8, NIGHT, 0.2, 0.2)
	p.brush("-8,-143 0,-149 9,-143", 6.0, Color("3a2a4a"), 0.2, 0.2)


# Ustanın kolu, tarağın üstüne biner; el (46,-76)'dadır.
static func _usta_kol(p: Pen) -> void:
	p.form("12,-100 28,-96 46,-84 50,-70 34,-66 18,-76 z", Color("5d4c7a"), 2.6)
	p.flat("12,-92 28,-80 44,-72 48,-68 34,-66 18,-76 z", Color("171222"))
	p.form(p.oval(Vector2(47, -76), 6.4, 6.0), SKIN, 2.2)
	p.brush("43,-77 51,-78", 1.6, SKIN_DARK, 0.2, 0.3)


# Bit: önden, ayak tabanı y = 0, boyu ~80. yuru0, yuru1, kork, agla, bebek.
static func _bit(p: Pen, mood: String) -> void:
	var shell := Color("7a4526")
	var dark := Color("2b1512")
	var soft := mood in ["kork", "agla"]
	var step := 4.0 if mood == "yuru1" else -4.0
	for side: int in [-1, 1]:
		for i in 3:
			var lift := step * (1 if i % 2 else -1) * side
			var knee := Vector2(side * (36 + i * 4), -52 + i * 15 + lift)
			var foot := Vector2(side * (44 + i * 3 - (6 if soft else 0)), -10 + i * 5 + lift * 0.6)
			p.brush("%d,%d %f,%f %f,%f" % [side * 14, -36 + i * 7, knee.x, knee.y, foot.x, foot.y], 7.0, NIGHT, 0.0, 0.85)
			p.brush("%d,%d %f,%f" % [side * 18, -38 + i * 7, knee.x, knee.y - 1], 1.8, Color("c4703a"), 0.3, 0.4)
	# Karın.
	p.form("0,-50 20,-44 28,-26 22,-6 0,2 -22,-6 -28,-26 -20,-44 z", shell, 2.8)
	p.flat("0,-50 -20,-44 -28,-26 -22,-6 0,2 4,-8 -4,-24 2,-38 z", dark)
	for y in [-34, -23, -12]:
		p.brush("-24,%d 0,%d 24,%d" % [y, y + 5, y], 2.4, NIGHT, 0.2, 0.2)
	p.brush("10,-46 24,-36 27,-22", 2.0, Color("f0a050"), 0.3, 0.6)
	# Kafa.
	p.form("0,-80 16,-77 24,-64 20,-50 0,-45 -20,-50 -24,-64 -16,-77 z", shell, 2.8)
	p.flat("0,-80 -16,-77 -24,-64 -20,-50 0,-45 2,-56 -4,-66 2,-74 z", dark)
	p.brush("8,-79 20,-71 23,-62", 2.0, Color("f0a050"), 0.3, 0.6)
	for side: int in [-1, 1]:
		p.brush("%d,-77 %d,-92 %d,-98" % [side * 8, side * (12 if not soft else 16), side * (24 if not soft else 30)], 3.6, NIGHT, 0.0, 0.7)
		if soft:
			p.form(p.oval(Vector2(side * 9, -64), 8.0, 9.0), Color("fff6e2"), 2.2)
			p.flat(p.oval(Vector2(side * 8, -61), 4.6, 5.2), NIGHT)
			p.flat(p.oval(Vector2(side * 8 - 2, -64), 1.7, 1.7), Color.WHITE)
			p.brush("%d,-75 %d,-78" % [side * 15, side * 4], 2.2, NIGHT, 0.3, 0.3)
			if mood == "agla":
				p.brush("%d,-56 %d,-44" % [side * 12, side * 14], 3.4, Color("9be4ff"), 0.6, 0.1)
		elif mood == "bebek":
			p.form(p.oval(Vector2(side * 9, -64), 7.0, 7.0), Color("fff6e2"), 2.0)
			p.flat(p.oval(Vector2(side * 9, -64), 3.0, 3.4), NIGHT)
		else:
			p.flat("/ %d,-60 %d,-68 %d,-72 %d,-62 %d,-58 z" % [side * 4, side * 6, side * 18, side * 17, side * 9], Color("ffc21e"))
			p.flat("/ %d,-59 %d,-60 %d,-69 %d,-69 z" % [side * 9, side * 11, side * 12, side * 10], NIGHT)
	if mood == "bebek":
		p.form(p.oval(Vector2(0, -52), 6, 5), Color("ff9ab8"), 2.0)
		p.brush(p.oval(Vector2(0, -46), 5, 4), 2.0, Color("ff9ab8"), 0.0, 0.0)
	elif soft:
		p.brush("-5,-51 0,-54 5,-51", 2.2, NIGHT, 0.2, 0.2)
	else:
		p.flat("/ -11,-55 -6,-52 -3,-55 0,-51 3,-55 6,-52 11,-55 7,-47 0,-45 -7,-47 z", NIGHT)
		p.flat("/ -8,-54 -5,-54 -6,-49 z", BONE)
		p.flat("/ 5,-54 8,-54 6,-49 z", BONE)


static func _sapka(p: Pen) -> void:
	p.form("/ -11,0 11,0 1,-26 z", BLOOD, 2.2)
	p.brush("-8,-6 6,-10", 2.6, Color("f7dca0"), 0.0, 0.0)
	p.brush("-4,-15 3,-17", 2.2, Color("f7dca0"), 0.0, 0.0)
	p.form(p.oval(Vector2(1, -27), 4, 4), Color("f7dca0"), 1.8)


# Ev terliği, hafif yukarıdan: taban, ayak izi, tek bant. Burnu sağda.
static func _terlik(p: Pen) -> void:
	p.form("-46,8 -40,-4 -16,-7 10,-12 36,-10 46,2 40,14 14,18 -14,14 -38,18 z", Color("1f4478"), 2.8)
	p.flat("-45,4 -40,-8 -16,-11 10,-16 36,-14 45,-3 39,8 14,12 -14,8 -38,12 z", Color("3f78c4"))
	p.flat("-38,3 -34,-4 -16,-6 -4,-8 -4,6 -16,4 -32,7 z", Color("2c5a9c"))
	for i in 4:
		p.brush("%d,-5 %d,5" % [-32 + i * 8, -31 + i * 8], 1.4, Color("1f4478"), 0.3, 0.3)
	p.brush("-44,2 -38,-8 -16,-11 10,-16 34,-14", 2.0, Color("9cc6f4"), 0.3, 0.4)
	p.form("2,12 -2,-6 4,-24 20,-28 34,-20 36,-4 32,10 18,14 z", GOLD, 2.8)
	p.flat("2,12 -2,-6 4,-24 12,-27 9,-8 14,13 z", Color("8a5a1c"))
	p.brush("8,-22 20,-25 31,-18", 2.4, Color("fff0b8"), 0.3, 0.4)
	for hole: Vector2 in [Vector2(17, -14), Vector2(26, -10), Vector2(17, -3), Vector2(26, 1)]:
		p.flat(p.oval(hole, 2.2, 2.0), Color("5c3d14"))
