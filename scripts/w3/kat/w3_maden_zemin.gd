extends W3Kat
## DEV MADENİ'nin eti: ızgara yok, 4 piksellik dokudan serbest kesilen zemin. Matkabın izi arkasından kapanır, kesilen parça bir daha dolmaz.
## _base kalıcı hal, _mass o anki hal (iz açık), _cover izin üstünden kaç kez geçtiği. Kural w3_kat_maden.gd, çizim w3_maden_cizim.gd içindedir.

const TX := 4.0
const COLS := 300
const ROWS := 625
const WIDE := COLS * TX
const DEEP := ROWS * TX
const LAYER := 440.0
const LAYERS := 5
const EDGE := 16.0

enum { NONE, MILK, CUTTER, DOG, MOLAR, GOLD, GEM, KING }
## Dişten başka şeyler. SWALLOWED: yutulmuş dev eşya (frame hangisi olduğunu söyler).
enum { ROT = 9, TAPE = 10, ROCK = 20, COLA = 21, SWALLOWED = 22, HEART = 23 }

const ORE_IDS: Array[String] = ["", "sut", "kesici", "kopek", "azi", "altin", "elmas", "kral"]
const ORE_WORTH: Array[float] = [0.0, 0.3, 0.45, 0.7, 1.05, 1.6, 2.6, 9.0]
const ORE_TINT: Array[Color] = [Color.WHITE, Color("fff6e0"), Color("d8ecff"), Color("ffd9a0"), Color("ffb98a"), Color("ffd23f"), Color("8ff0ff"), Color("d79bff")]
## Yutulmuş eşyalar: katman, yarıçaplar (piksel), çizim büyüklüğü, değer. Sıra maden_yutulan.png ile aynıdır.
const SWALLOW: Array[Dictionary] = [
	{"id": "tost", "layer": 0, "rx": 25.0, "ry": 19.0, "size": 1.0, "worth": 1.2},
	{"id": "televizyon", "layer": 0, "rx": 30.0, "ry": 30.0, "size": 1.2, "worth": 1.5},
	{"id": "klozet", "layer": 0, "rx": 27.0, "ry": 33.0, "size": 1.2, "worth": 1.6},
	{"id": "buzdolabi", "layer": 1, "rx": 27.0, "ry": 44.0, "size": 1.4, "worth": 2.4},
	{"id": "piyano", "layer": 1, "rx": 50.0, "ry": 38.0, "size": 1.6, "worth": 3.0},
	{"id": "kulube", "layer": 1, "rx": 27.0, "ry": 47.0, "size": 1.5, "worth": 2.8},
	{"id": "taksi", "layer": 2, "rx": 56.0, "ry": 32.0, "size": 1.8, "worth": 4.8},
	{"id": "disci", "layer": 2, "rx": 40.0, "ry": 48.0, "size": 1.6, "worth": 5.2},
	{"id": "ufo", "layer": 2, "rx": 56.0, "ry": 34.0, "size": 1.8, "worth": 6.0},
	{"id": "dino", "layer": 3, "rx": 66.0, "ry": 54.0, "size": 2.1, "worth": 9.0},
	{"id": "saat", "layer": 3, "rx": 42.0, "ry": 62.0, "size": 2.0, "worth": 9.5},
	{"id": "gemi", "layer": 3, "rx": 84.0, "ry": 60.0, "size": 2.7, "worth": 13.0},
	{"id": "ev", "layer": 4, "rx": 74.0, "ry": 70.0, "size": 2.4, "worth": 19.0},
	{"id": "ay", "layer": 4, "rx": 72.0, "ry": 72.0, "size": 2.3, "worth": 24.0},
]
const HEART_AT := Vector2(WIDE * 0.5, DEEP - 150.0)
const COLORS: Array[Color] = [
	Color("a83560"), Color("ea6f92"), Color("ffa3b6"), Color("fff0f2"), Color("4a1638"),
	Color("b8651c"), Color("f2a53a"), Color("ffd978"), Color("fffbe0"), Color("4c2214"),
	Color("23703f"), Color("4fbf5c"), Color("a6f07a"), Color("f6ffe0"), Color("0f3230"),
	Color("2a2d86"), Color("4b56cf"), Color("86a4ff"), Color("ffe97a"), Color("12123f"),
	Color("3d1530"), Color("79304a"), Color("b85a5e"), Color("ffc83a"), Color("1d0a1e"),
]
const FLESH := preload("res://scripts/w3/kat/w3_maden.gdshader")

var _base: PackedByteArray = []
var _mass: PackedByteArray = []
var _cover: PackedByteArray = []
## Kapanmakta olan dokular.
var _mend: PackedInt32Array = []
var _things: Array[Dictionary] = []
var _foes: Array[Dictionary] = []
var _giant := 1
## Yerleştirirken dolu çemberler: x, y, yarıçap.
var _taken: Array[Vector3] = []
var _stale := true
## Kalbin sökülen kabuk sayısı.
var _shell := 0


# ---------------------------------------------------------------- doku

func _spot(at: Vector2) -> int:
	return clampi(int(at.y / TX), 0, ROWS - 1) * COLS + clampi(int(at.x / TX), 0, COLS - 1)


## Kalıcı et mi (kendi izin sayılmaz)?
func _soil(at: Vector2) -> bool:
	return at.y >= 0.0 and _base[_spot(at)] > 127


func _layer_at(y: float) -> int:
	return clampi(int(y / LAYER), 0, LAYERS - 1)


## Izgaraya bağlı olmayan yuvarlak ısırık; dokunduğu dokuları döndürür, sonra _heal ile geri verilir.
func _bite(at: Vector2, r: float) -> PackedInt32Array:
	var list := PackedInt32Array()
	var x0 := maxi(int((at.x - r) / TX) - 1, 0)
	var x1 := mini(int((at.x + r) / TX) + 1, COLS - 1)
	var y0 := maxi(int((at.y - r) / TX) - 1, 0)
	var y1 := mini(int((at.y + r) / TX) + 1, ROWS - 1)
	for y in range(y0, y1 + 1):
		var dy := (y + 0.5) * TX - at.y
		for x in range(x0, x1 + 1):
			var dx := (x + 0.5) * TX - at.x
			var left := (sqrt(dx * dx + dy * dy) - r) / TX + 0.5
			if left >= 1.0:
				continue
			var i := y * COLS + x
			var value := int(maxf(left, 0.0) * 255.0)
			if _mass[i] > value:
				_mass[i] = value
			if _cover[i] < 255:
				_cover[i] += 1
			list.append(i)
	_stale = true
	return list


## İzin bu noktası söndü: başka iz örtmüyorsa et kapanır.
func _heal(list: PackedInt32Array) -> void:
	for i in list:
		if _cover[i] > 0:
			_cover[i] -= 1
		if _cover[i] == 0:
			_mend.append(i)


func _step_mend(delta: float) -> void:
	if _mend.is_empty():
		return
	var gain := int(ceilf(delta * 900.0))
	var kept := PackedInt32Array()
	for i in _mend:
		if _cover[i] > 0:
			continue
		var value := mini(_mass[i] + gain, _base[i])
		_mass[i] = value
		if value < _base[i]:
			kept.append(i)
	_mend = kept
	_stale = true


## Kalıcı oyuk (mağara).
func _hollow(at: Vector2, r: float) -> void:
	for i in _bite(at, r):
		_base[i] = mini(_base[i], _mass[i])
		_cover[i] = 0


## İzin dokularını kalıcı boş yapar (kapanan halkanın kendisi de açık kalsın).
func _keep_open(list: PackedInt32Array) -> void:
	for i in list:
		_base[i] = mini(_base[i], _mass[i])


## Çokgenin içini söker. Döner: {from: sol üst köşe, wide, high, mass: parçanın maskesi, area: söktüğü et (doku)}
func _tear(shape: PackedVector2Array) -> Dictionary:
	var low := Vector2(INF, INF)
	var high := Vector2(-INF, -INF)
	for at in shape:
		low = low.min(at)
		high = high.max(at)
	var x0 := clampi(int(low.x / TX), 0, COLS - 1)
	var x1 := clampi(int(high.x / TX), 0, COLS - 1)
	var y0 := clampi(int(low.y / TX), 0, ROWS - 1)
	var y1 := clampi(int(high.y / TX), 0, ROWS - 1)
	var wide := x1 - x0 + 3
	var tall := y1 - y0 + 3
	var piece := PackedByteArray()
	piece.resize(wide * tall)
	var area := 0
	var count := shape.size()
	for y in range(y0, y1 + 1):
		var line := (y + 0.5) * TX
		var cuts := PackedFloat32Array()
		for n in count:
			var a := shape[n]
			var b := shape[(n + 1) % count]
			if (a.y <= line) != (b.y <= line):
				cuts.append(a.x + (line - a.y) / (b.y - a.y) * (b.x - a.x))
		cuts.sort()
		for n in range(0, cuts.size() - 1, 2):
			for x in range(maxi(ceili(cuts[n] / TX - 0.5), x0), mini(floori(cuts[n + 1] / TX - 0.5), x1) + 1):
				var i := y * COLS + x
				if _mass[i] > 0:
					piece[(y - y0 + 1) * wide + x - x0 + 1] = _mass[i]
					area += int(_mass[i] > 127)
				_mass[i] = 0
				_base[i] = 0
	_stale = true
	return {"from": Vector2(x0 - 1, y0 - 1) * TX, "wide": wide, "high": tall, "mass": piece, "area": area}


## Sökülen parça yerine geri yapışır.
func _glue(piece: Dictionary) -> void:
	var from: Vector2 = piece.from
	var x0 := int(from.x / TX)
	var y0 := int(from.y / TX)
	var wide: int = piece.wide
	var mask: PackedByteArray = piece.mass
	for y in int(piece.high):
		for x in wide:
			var value := mask[y * wide + x]
			if value == 0 or x0 + x < 0 or x0 + x >= COLS or y0 + y < 0 or y0 + y >= ROWS:
				continue
			var i := (y0 + y) * COLS + x0 + x
			_base[i] = maxi(_base[i], value)
			if _cover[i] == 0:
				_mass[i] = _base[i]
	_stale = true


## Yuvarlak bir yeri yeniden doldurur.
func _glue_disc(at: Vector2, r: float) -> void:
	for y in range(int((at.y - r) / TX), int((at.y + r) / TX) + 1):
		for x in range(int((at.x - r) / TX), int((at.x + r) / TX) + 1):
			if x < 0 or x >= COLS or y < 0 or y >= ROWS or Vector2(x + 0.5, y + 0.5).distance_to(at / TX) * TX > r:
				continue
			var i := y * COLS + x
			_base[i] = 255
			if _cover[i] == 0:
				_mass[i] = 255
	_stale = true


# ---------------------------------------------------------------- devin içi

func _thing(kind: int, at: Vector2, more := {}) -> Dictionary:
	var item := {"kind": kind, "at": at, "r": 10.0, "worth": 1.0, "rx": 0.0, "ry": 0.0, "frame": 0, "turn": randf_range(-0.35, 0.35), "seed": randf() * TAU, "size": 0.9, "grown": 1.0, "copy": false, "vel": Vector2.ZERO, "marks": 0, "gone": false, "hot": 0.0}
	if kind <= KING:
		item.worth = ORE_WORTH[kind]
		item.size = 0.78 + 0.05 * kind
		# Çevresinde matkap dönebilsin.
		item.at.x = clampf(at.x, 46.0, WIDE - 46.0)
		item.at.y = minf(at.y, DEEP - 46.0)
	item.merge(more, true)
	_things.append(item)
	return item


## Katmanın diş cinsi: derine indikçe iyileşir, gübre şansı artırır.
func _ore_of(level: int, luck_now := 0.0) -> int:
	var best := MILK + level
	var roll := randf() - luck_now * 0.35
	if roll < 0.05:
		return mini(best + 2, GEM)
	if roll < 0.28:
		return mini(best + 1, GEM)
	return best if roll < 0.75 else maxi(best - 1, MILK)


func _free_at(at: Vector2, r: float) -> bool:
	if at.x < EDGE + r or at.x > WIDE - EDGE - r or at.y < 18.0 + r or at.y > DEEP - EDGE - r:
		return false
	for full in _taken:
		if absf(full.x - at.x) < r + full.z and Vector2(full.x, full.y).distance_to(at) < r + full.z:
			return false
	return true


## Kümenin merkezine yer arar; bulamazsa INF.
func _room_for(level: int, r: float, tries := 24) -> Vector2:
	for n in tries:
		var at := Vector2(randf_range(EDGE + r, WIDE - EDGE - r), randf_range(level * LAYER + 24.0 + r * 0.7, minf((level + 1) * LAYER - r * 0.4, DEEP - EDGE - r)))
		if _free_at(at, r):
			_taken.append(Vector3(at.x, at.y, r))
			return at
	return Vector2.INF


## Diş kümeleri: yığın, halka, yay. Hepsi "etrafından dolan" diye bağıran yuvarlak öbeklerdir.
func _cluster(level: int, at: Vector2, count: int, luck_now := 0.0) -> void:
	var ore := _ore_of(level, luck_now)
	match randi() % 4:
		0, 1:
			for n in count:
				var way := Vector2.from_angle(n * 2.4 + randf() * 0.4) * (4.0 + 11.5 * sqrt(float(n)))
				_thing(ore if randf() < 0.75 else _ore_of(level, luck_now), at + way)
		2:
			var rich := mini(ore + 2, GEM)
			_thing(rich if randf() < 0.7 else COLA, at)
			for n in count - 1:
				_thing(ore, at + Vector2.from_angle(TAU * n / (count - 1)) * (15.0 + count * 2.4))
		3:
			var lean := randf() * TAU
			for n in count:
				_thing(ore, at + Vector2.from_angle(lean + PI * 1.1 * n / count) * 34.0)


func _new_giant() -> void:
	_base.resize(COLS * ROWS)
	_base.fill(255)
	_mass = _base.duplicate()
	_cover.resize(COLS * ROWS)
	_cover.fill(0)
	_mend.clear()
	_things.clear()
	_foes.clear()
	_stale = true
	_shell = 0
	_thing(HEART, HEART_AT, {"rx": 62.0, "ry": 56.0, "r": 60.0, "size": 1.0, "worth": 30.0, "turn": 0.0})
	var rich := up("damar") * 0.5
	for level in LAYERS:
		_taken.assign([Vector3(HEART_AT.x, HEART_AT.y, 96.0)])
		# Mağaralar: hava ve atlama yeri.
		for n in 3:
			var at := Vector2(randf_range(90, WIDE - 90), (level + randf_range(0.2, 0.9)) * LAYER)
			if at.distance_to(HEART_AT) > 190.0:
				for k in 4:
					_hollow(at + Vector2(randf_range(-46, 46), randf_range(-16, 16)), randf_range(20, 34))
		# Yutulmuş dev eşyalar, çevrelerinde dişlerle.
		for n in SWALLOW.size():
			if SWALLOW[n].layer == level or SWALLOW[n].layer == level - 1 and randf() < 0.4:
				_swallow(n, _room_for(level, maxf(SWALLOW[n].rx, SWALLOW[n].ry) + 26.0, 40))
		for n in int(23 * (1.0 + rich * 0.5)):
			var count := randi_range(4, 7) + int(randf() < rich) * 3
			var at := _room_for(level, 34.0 + count)
			if at != Vector2.INF:
				_cluster(level, at, count, rich)
		for n in 14:
			var at := _room_for(level, 12.0)
			if at != Vector2.INF:
				match n % 7:
					0, 1:
						_thing(COLA, at, {"r": 13.0, "size": 1.0})
					2:
						_thing(TAPE, at, {"r": 12.0})
					3, 4:
						_thing(ROCK, at, {"rx": 15.0, "ry": 14.0, "r": 15.0, "worth": ORE_WORTH[level + 1] * 3.0, "size": randf_range(1.2, 1.7)})
					_:
						_thing(_ore_of(level, 0.6 + rich), at)
		for n in 5 + level:
			var at := _room_for(level, 10.0)
			if at != Vector2.INF and at.y > 120.0:
				_foe("mikrop" if level == 0 or randf() < 0.45 else ["", "antikor", "antikor", "sinir", "antikor"][level], at)
		if level >= 2:
			_foe("tenya", Vector2(randf_range(100, WIDE - 100), (level + 0.5) * LAYER))


func _swallow(n: int, at: Vector2) -> Dictionary:
	if at == Vector2.INF:
		return {}
	var kind := SWALLOW[n]
	var item := _thing(SWALLOWED, at, {"frame": n, "rx": float(kind.rx), "ry": float(kind.ry), "r": minf(kind.rx, kind.ry), "size": float(kind.size), "worth": float(kind.worth), "turn": randf_range(-0.25, 0.25)})
	var ring := maxf(kind.rx, kind.ry) + 14.0
	for k in 5:
		var spot := at + Vector2.from_angle(k * TAU / 5.0 + randf() * 0.5) * ring
		if spot.x > EDGE + 10.0 and spot.x < WIDE - EDGE - 10.0 and spot.y > 20.0:
			_thing(_ore_of(kind.layer), spot)
	return item


func _foe(kind: String, at: Vector2) -> Dictionary:
	var level := _layer_at(at.y)
	var foe := {"kind": kind, "at": at, "vel": Vector2.from_angle(randf() * TAU) * 20.0, "r": 12.0, "worth": ORE_WORTH[level + 1] * 4.0, "age": randf() * 6.0, "wait": 0.0, "fat": 1.0, "hp": 1, "charge": 0.0, "body": PackedVector2Array(), "gone": false}
	if kind == "tenya":
		foe.r = 13.0
		foe.worth *= 5.0
		for n in 14:
			foe.body.append(at)
	elif kind == "kral":
		foe.r = 34.0
		foe.worth *= 14.0
	_foes.append(foe)
	return foe


## Çokgenin içinde mi? Dev şeyler dokuz noktasıyla sayılır.
func _inside(shape: PackedVector2Array, at: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(at, shape)
