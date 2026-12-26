extends W3Kat
## Diş Madeni'nin zemini: harita, odalar, asansör boşluğu, katı madde sorguları. Zincir: w3_maden_zemin -> w3_maden_cizim -> w3_kat_maden.
## Dünya yeri: x 0..504, y 0 yüzey, aşağısı artı. Hücre 24 piksel; her katman 14 satır, başında istasyon.

const COLS := 21
const BAND := 14
const ROWS := 74
const CELL := 24.0
const WIDE := COLS * CELL
const LEFT := 68.0
const MID := 191.0
const MIDCOL := COLS / 2
const SHAFT_X := WIDE * 0.5
## Oyuncunun yarım boyu.
const HX := 6.0
const HY := 9.0

enum { EMPTY, DIRT, ROCK, COLA, NERVE, CORE, STEEL, SPIKE, TRAP, CHEST, FILL, ROOT, ACID }
enum { WALK, LIFT, RIDE, CARRY }

## Diş cinsleri: üçü yan yana gelince bir üstüne kaynar.
const MILK := 1
const GOLD := 5
const KING := 7
const JOKER := 8
const ROTTEN := 9
const LULL := 10
const RELIC := 11
## Yerden alınan eşyalar (diş numarasının devamı).
const HEART := 20
const CANS := 21
const NIGHT_TAPE := 22
const BUCKET := 23
const CROWN := 24
## Klinikte duran alet: TOOL + katman.
const TOOL := 30
const TOOL_IDS: Array[String] = ["matkap", "sakiz", "florur", "delici", "kerpeten"]
const ORE_IDS: Array[String] = ["", "sut", "kesici", "kopek", "azi", "altin", "elmas", "kral", "joker", "curuk", "ninni", ""]
const ORE_NAMES: Array[String] = ["", "SÜT", "KESİCİ", "KÖPEK", "AZI", "ALTIN", "ELMAS", "KRAL", "PROTEZ", "ÇÜRÜK", "NİNNİ", "KALINTI"]
const ORE_WORTH: Array[float] = [0.0, 1.0, 1.8, 3.2, 5.5, 11.0, 22.0, 50.0, 2.0, 0.4, 1.0, 6.0]
const ORE_TINT: Array[Color] = [Color.WHITE, Color("fff6e2"), Color("b8d8ff"), Color("ffe39a"), Color("f0b57a"), Color("ffd23f"), Color("6ff0ff"), Color("d9a0ff"), Color("ff93a8"), Color("8fb04a"), Color("b8a8ff"), Color("ffe9c4")]
## Katman başına ağırlıklar: MILK'ten RELIC'e.
const ORE_MIX: Array[Array] = [
	[10.0, 4.0, 0.5, 0.0, 0.12, 0.0, 0.0, 0.25, 0.2, 0.8, 0.35], [6.0, 7.0, 2.2, 0.3, 0.2, 0.0, 0.0, 0.3, 0.5, 0.9, 0.45], [2.5, 6.0, 6.0, 1.6, 0.4, 0.05, 0.0, 0.35, 1.6, 0.9, 0.55],
	[1.0, 3.0, 6.0, 5.0, 0.9, 0.2, 0.0, 0.4, 0.8, 1.0, 0.6], [0.5, 1.5, 4.0, 7.0, 2.2, 0.8, 0.04, 0.5, 0.6, 1.0, 0.8],
]
const BAND_NAMES: Array[String] = ["DİŞ ETİ", "TARTAR KABUĞU", "ÇÜRÜK", "SİNİR AĞI", "ÇENE KEMİĞİ"]
const BAND_WORDS: Array[String] = ["Yumuşak, ılık, hafif naneli.", "Taşların altını oyma, kafana iner. Kürdanlar ateş eder.", "Asit birikmiş. Kurtlar ipindeki dişlere aç.", "Sarı sinire vurma. Ya da bilerek vur, KAÇ.", "En sert, en pahalı. Dipte bir şey uyuyor."]
const BAND_HARD: Array[float] = [2.0, 5.0, 11.0, 20.0, 34.0]
const BAND_TINT: Array[Color] = [Color("e56a8c"), Color("bb8c3b"), Color("785058"), Color("3a52a0"), Color("d6cbb2")]

## Oda şablonları. # et  . boş  = implant (kırılmaz)  R tartar taşı  ^ kürdan  T kürdan atar  C sandık  o diş  O köklü diş  N sinir  a asit  g kola cebi
## m mikrop  k diş kurdu  b kola balonu  P peri  w tezgâh malı  I altın kron  G dev şeker  X alet
const ROOMS: Dictionary[String, Array] = {
	"inci": ["#oOo#", "#...#", "..m..", "#ooo#"],
	"kasa": ["#######", "#.....#", "#..C..#", "##=#=##"],
	"dukkan": ["########", "........", ".P.w.w.w", "########"],
	"put": ["#########", "G........", "###......", "#####..I.", "#######=="],
	"koridor": ["#.......#", "T......C#", "#.......#", "#^^^^^^^#", "#########"],
	"kuyu": ["#...#", "#.O.#", "#..T#", "#...#", "#O.o#", "#...#", "#^C^#", "#####"],
	"goc": ["RRRRR", "ooooo", "#oOo#"],
	"mikroplu": ["#########", ".........", ".o.m.m.o.", "####g####"],
	"kurtlu": ["###k###", "o.....o", "#..O..#", "##ooo##"],
	"havuz": ["#..O.O..#", ".........", "#aaaaaaa#", "##aOaOa##", "#########"],
	"sinirli": ["#NNNNN#", "#ooOoo#", "N.....N", "#..C..#", "##NNN##"],
	"balonlu": ["##.....##", "#..b....#", ".....b...", "#..b...b#", "##ooOoo##"],
	"yigin": ["#R.R.R#", "#.....#", ".......", "#oOoOo#"],
}
## Katman başına bir alet odası; her biri başka bir numara ister.
const CLINICS: Array[Array] = [
	["=======", "=.....=", "R...X.=", "======="],
	["=========", "=......X=", "=.....===", "........=", "=^^^^^^^=", "========="],
	["=========", "=.......=", "..aaaaaX=", "==aaaaa==", "========="],
	["=========", "=...X...=", "=..===..=", "N.......N", "=========", "#ooo#ooo#"],
	["=========", "........T", "=====...=", "=X......=", "===^^^^^=", "========="],
]
const ROOMS_FROM: Dictionary[String, int] = {"put": 1, "koridor": 1, "kuyu": 1, "yigin": 1, "kurtlu": 1, "balonlu": 1, "havuz": 2, "sinirli": 3}
const SPOTS: Dictionary[String, int] = {"#": DIRT, ".": EMPTY, "=": STEEL, "R": ROCK, "^": SPIKE, "T": TRAP, "C": CHEST, "g": COLA, "O": ROOT, "N": NERVE, "a": ACID, "o": DIRT}

# ---------------------------------------------------------------- durum
var _kind := PackedInt32Array()
var _hp := PackedFloat32Array()
var _ore := PackedInt32Array()
## Dişin irileşmesi (BÜYÜME) ya da cilası (dil yalayınca 3 olur).
var _big := PackedFloat32Array()
## Kaçıncı ağız.
var _mouth := 1
## Açılan en derin istasyon; asansör boşluğu oraya kadar iner.
var _opened := 0
## Düşmek üzere olan taşlar: hücre -> kalan süre.
var _shaky: Dictionary[int, float] = {}
var _cool: Dictionary[int, float] = {}
## Henüz alınmamış aletlerin hücresi (katman sırasıyla, yoksa -1).
var _clinic: Array[int] = [-1, -1, -1, -1, -1]
## {kind, at, vel, hp, state, age, face, ...}
var _foes: Array[Dictionary] = []
## {at, vel, ore, worth, count, free, roll, age}
var _loose: Array[Dictionary] = []
var _pos := Vector2(SHAFT_X, -HY)
var _vel := Vector2.ZERO
var _mode := WALK


## Klinikten alınmış alet mi?
func tool(name_id: String) -> bool:
	return game.progress.dex.has("maden:" + name_id)


# ---------------------------------------------------------------- maden

func _new_mine() -> void:
	var size := COLS * ROWS
	_kind.resize(size)
	_hp.resize(size)
	_ore.resize(size)
	_big.resize(size)
	_kind.fill(DIRT)
	_ore.fill(0)
	_big.fill(1.0)
	_shaky.clear()
	_cool.clear()
	_foes.clear()
	_loose.clear()
	for i in size:
		var row := i / COLS
		var band := _band_of(row)
		var roll := randf()
		if row == ROWS - 1:
			_kind[i] = STEEL
		elif row >= 3 and row < BAND * 5 and roll < 0.022 + 0.03 * float(band == 1):
			_kind[i] = ROCK
		elif row >= 10 and roll < 0.04 and band != 1:
			_kind[i] = COLA
	for i in range(COLS * 2, COLS * BAND * 5):
		if _kind[i] == DIRT and randf() < 0.045 * (1.0 + up("damar")):
			_cluster(i)
	for band in 5:
		_build_band(band)
	_build_wisdom()
	# İlk iniş: soldaki üç süt dişi hemen kaynasın, köklüsü de az ötede dursun.
	for spot: Vector2i in [Vector2i(7, 1), Vector2i(6, 1), Vector2i(5, 1), Vector2i(13, 1), Vector2i(14, 1), Vector2i(15, 1), Vector2i(7, 3), Vector2i(13, 3)]:
		_kind[spot.y * COLS + spot.x] = DIRT
		_ore[spot.y * COLS + spot.x] = MILK
	for spot: Vector2i in [Vector2i(5, 3), Vector2i(15, 3)]:
		_kind[spot.y * COLS + spot.x] = ROOT
		_ore[spot.y * COLS + spot.x] = MILK + 1
	_build_shaft()
	for i in size:
		_harden(i)


## Asansör boşluğu: yüzeydeki kapaktan açılmış son istasyona kadar.
func _shaft_end() -> int:
	return _opened * BAND + 2 if _opened > 0 else 5


func _build_shaft() -> void:
	var end := _shaft_end()
	for x in range(-1, 2):
		_set_cell(MIDCOL + x, 0, STEEL)
	for row in range(1, end):
		if row > 1:
			for side: int in [-1, 1]:
				var i := row * COLS + MIDCOL + side
				if _kind[i] == ROCK:
					_kind[i] = DIRT
		_set_cell(MIDCOL, row, EMPTY)
	_set_cell(MIDCOL, end, STEEL)
	if _opened == 0:
		for side: int in [-1, 1]:
			_set_cell(MIDCOL + side, end - 1, EMPTY)
			_set_cell(MIDCOL + side, end, STEEL)


func _set_cell(col: int, row: int, kind: int) -> void:
	var i := row * COLS + col
	_kind[i] = kind
	_ore[i] = 0
	_big[i] = 1.0
	_harden(i)


## Katmanın odaları; birbirinin üstüne gelmez, asansörün önünü kapatmaz.
func _build_band(band: int) -> void:
	var top := band * BAND
	var taken: Array[Rect2i] = [Rect2i(MIDCOL - 1, top, 3, BAND), Rect2i(MIDCOL - 2, top, 5, 3)]
	if band == 0:
		taken.append(Rect2i(4, 0, 13, 5))
	var wish: Array[String] = ["klinik"]
	var rest: Array[String] = []
	for id_now: String in ROOMS:
		if ROOMS_FROM.get(id_now, 0) <= band and id_now != "dukkan":
			rest.append(id_now)
	rest.shuffle()
	if band == 0 or randf() < 0.7:
		wish.append("dukkan")
	# Katmanın kendi odası hep vardır.
	if band >= 2:
		wish.append("havuz" if band == 2 else "sinirli")
	wish.append_array(rest)
	var count := 0
	for id_now in wish:
		var plan: Array = CLINICS[band] if id_now == "klinik" else ROOMS[id_now]
		var size := Vector2i(str(plan[0]).length(), plan.size())
		for n in 40 if id_now == "klinik" else 12:
			var side := randi() % 2
			var at := Vector2i(randi_range(0, MIDCOL - 1 - size.x) if side == 0 else randi_range(MIDCOL + 2, COLS - size.x), top + randi_range(5 if band == 0 else 1, BAND - size.y))
			if id_now == "klinik":
				at.y = top + randi_range(6, BAND - size.y)
			var area := Rect2i(at, size)
			if taken.any(func(other: Rect2i) -> bool: return other.intersects(area)):
				continue
			taken.append(area)
			_stamp_room(plan, at, side == 0 if id_now == "klinik" else randf() < 0.5, band)
			count += 1
			break
		if count >= 7:
			break
	for n in 3:
		_carve_cave(band, taken)
	if band > 0:
		for x in range(-2, 3):
			for y in 3:
				_set_cell(MIDCOL + x, top + y, STEEL if y == 2 else EMPTY)


## Doğal oyuk: içinde biri yaşar.
func _carve_cave(band: int, taken: Array[Rect2i]) -> void:
	var at := Vector2i(randi_range(1, COLS - 2), band * BAND + randi_range(4, BAND - 2))
	var count := 0
	for n in randi_range(7, 15):
		if at.x < 1 or at.x > COLS - 2 or at.y < band * BAND + 3 or at.y > band * BAND + BAND - 1 or taken.any(func(area: Rect2i) -> bool: return area.has_point(at)):
			break
		_set_cell(at.x, at.y, EMPTY)
		count += 1
		at += [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP][randi() % 6] as Vector2i
	if count >= 5 and band + randi() % 3 >= 1:
		var foe: String = ["mikrop", "mikrop", "balon" if band >= 1 else "mikrop"][randi() % 3]
		for i in range(band * BAND * COLS, (band + 1) * BAND * COLS):
			if _kind[i] == EMPTY and absi(i % COLS - at.x) <= 2 and absi(i / COLS - at.y) <= 2 and i % COLS != MIDCOL:
				_foe(foe, _center(i), 3.0 + band * 2.5)
				break


## En dipte uyuyan yirmilik: 3x3 hücre, yalnız iple çıkar.
func _build_wisdom() -> void:
	for row in range(BAND * 5, ROWS - 1):
		for col in COLS:
			var near := absi(col - MIDCOL)
			_set_cell(col, row, CORE if near <= 1 and row >= ROWS - 4 else (EMPTY if near <= 5 and row < ROWS - 1 else DIRT))
	for col in range(MIDCOL - 5, MIDCOL + 6):
		if absi(col - MIDCOL) > 1:
			_set_cell(col, ROWS - 2, DIRT)
			_ore[(ROWS - 2) * COLS + col] = GOLD if absi(col - MIDCOL) % 2 == 0 else 4


func _stamp_room(plan: Array, at: Vector2i, flip: bool, band: int) -> void:
	for y in plan.size():
		var line := str(plan[y])
		for x in line.length():
			var mark := line[line.length() - 1 - x if flip else x]
			var i := (at.y + y) * COLS + at.x + x
			var spot := _center(i)
			_kind[i] = SPOTS.get(mark, EMPTY)
			_big[i] = 1.0
			if mark != "#":
				_ore[i] = 0
			elif _ore[i] == 0 and _kind[i] == DIRT and randf() < 0.06:
				_ore[i] = _pick_ore(at.y + y)
			match mark:
				"o":
					_ore[i] = _pick_tooth(at.y + y)
				"O":
					_ore[i] = mini(KING - 1, _pick_tooth(at.y + y) + 1)
				"m":
					_foe("mikrop", spot, 3.0 + band * 2.5)
				"k":
					_kind[i] = DIRT
					_foe("kurt", spot, 3.0 + band * 3.0)
				"b":
					_foe("balon", spot, 1.0)
				"G":
					_foe("gulle", spot, 40.0).face = -1.0 if flip else 1.0
				"P":
					_foe("peri", spot + Vector2(0, -4), 16.0 + band * 9.0).face = -1.0 if flip else 1.0
				"w":
					_foe("mal", spot, 1.0).ware = [HEART, CANS, NIGHT_TAPE, BUCKET, JOKER][randi() % 5]
				"I":
					_drop(spot, CROWN, 20.0 + band * 6.0)
				"X":
					if tool(TOOL_IDS[band]):
						_kind[i] = CHEST
					else:
						_clinic[band] = i
						_drop(spot, TOOL + band, 0.0)


func _foe(kind: String, at: Vector2, hp: float) -> Dictionary:
	var foe := {"kind": kind, "at": at, "vel": Vector2.ZERO, "hp": hp, "full": hp, "state": 0, "age": randf() * 4.0, "face": 1.0 if randf() < 0.5 else -1.0, "sting": 0.0, "wait": 1.0, "stun": 0.0}
	_foes.append(foe)
	return foe


func _drop(at: Vector2, ore: int, worth: float, vel := Vector2.ZERO, free := false, roll := 0) -> Dictionary:
	var item := {"at": at, "ore": ore, "worth": worth, "count": 1, "vel": vel, "free": free, "roll": roll, "age": 0.0}
	_loose.append(item)
	return item


func _harden(i: int) -> void:
	_hp[i] = _hardness(i)


func _hardness(i: int) -> float:
	var hard := BAND_HARD[_band_of(i / COLS)] * (1.0 + 0.3 * (_mouth - 1))
	match _kind[i]:
		ROCK:
			return hard * 4.0
		COLA:
			return hard * 0.5
		NERVE:
			return 0.1
		ROOT:
			return hard * 5.0
		TRAP:
			return hard * 2.0
		CHEST:
			return hard * 3.0
		FILL:
			return hard * 0.6
	return hard


## Aynı cinsten bir küme: üçlemeyi kovalamaya değsin.
func _cluster(from: int) -> void:
	var kind := _pick_ore(from / COLS)
	var count := 1 if kind >= GOLD else 1 + randi() % 4
	var at := from
	for n in count:
		if _kind[at] == DIRT:
			_ore[at] = kind
			_big[at] = 1.0
			if n == 0 and kind <= 4 and randf() < 0.13:
				_kind[at] = ROOT
				_ore[at] = kind + 1
		var next := at + [1, -1, COLS, -COLS][randi() % 4] as int
		if next >= COLS and next < COLS * BAND * 5 and absi(next % COLS - at % COLS) <= 1 and _kind[next] == DIRT:
			at = next


func _pick_ore(row: int) -> int:
	var mix := ORE_MIX[_band_of(row)]
	var rich := luck() * (1.0 + up("damar"))
	var sum := 0.0
	for n in mix.size():
		sum += float(mix[n]) * (rich if n + 1 in [GOLD, GOLD + 1, KING, JOKER, RELIC] else 1.0)
	var roll := randf() * sum
	for n in mix.size():
		roll -= float(mix[n]) * (rich if n + 1 in [GOLD, GOLD + 1, KING, JOKER, RELIC] else 1.0)
		if roll <= 0.0:
			return n + 1
	return MILK


## Yalnız satılan dişler.
func _pick_tooth(row: int) -> int:
	for n in 12:
		var ore := _pick_ore(row)
		if ore <= KING:
			return ore
	return MILK


func _ore_left() -> int:
	var count := 0
	for i in _ore.size():
		count += int(_ore[i] > 0 and _kind[i] in [DIRT, ROOT])
	return count


## Sen yukarıdayken yeni dişler çıkar; çoğu eski tünellerinin duvarında.
func _sprout(count: int) -> void:
	for n in count * 12:
		if count <= 0:
			return
		var i := randi_range(COLS, COLS * (BAND * (_opened + 1)) - 1)
		if _kind[i] != DIRT or _ore[i] > 0 or i % COLS == MIDCOL:
			continue
		if n % 3 > 0 and not (_open_at(i, 1, 0) or _open_at(i, -1, 0) or _open_at(i, 0, 1) or _open_at(i, 0, -1)):
			continue
		_ore[i] = _pick_ore(i / COLS)
		count -= 1


# ---------------------------------------------------------------- sorgu

func _open_at(i: int, x: int, y: int) -> bool:
	var col := i % COLS + x
	var row := i / COLS + y
	return col >= 0 and col < COLS and row >= 0 and row < ROWS and not _is_solid(row * COLS + col)


func _band_of(row: int) -> int:
	return clampi(row / BAND, 0, 4)


func _row_now() -> int:
	return maxi(0, floori(_pos.y / CELL))


func _cell(at: Vector2) -> int:
	var x := floori(at.x / CELL)
	var y := floori(at.y / CELL)
	return y * COLS + x if x >= 0 and x < COLS and y >= 0 and y < ROWS else -1


func _center(i: int) -> Vector2:
	return Vector2((i % COLS + 0.5) * CELL, (i / COLS + 0.5) * CELL)


func _is_solid(i: int) -> bool:
	return not _kind[i] in [EMPTY, SPIKE, ACID]


func _solid(at: Vector2) -> bool:
	if at.x <= 0.0 or at.x >= WIDE:
		return true
	if at.y < 0.0:
		return false
	var i := _cell(at)
	return i < 0 or _is_solid(i)


func _blocked(at: Vector2, half: Vector2) -> bool:
	return _solid(at + Vector2(-half.x, -half.y)) or _solid(at + Vector2(half.x, -half.y)) or _solid(at + Vector2(-half.x, half.y - 0.1)) or _solid(at + Vector2(half.x, half.y - 0.1))


## Gövdeyi duvara kadar iter. x: çarptığı yatay yön, y: çarptığı dikey yön.
func _slide(body: Dictionary, half: Vector2, delta: float) -> Vector2i:
	var hit := Vector2i.ZERO
	var way: Vector2 = body.vel * delta
	var parts := ceili(maxf(absf(way.x), absf(way.y)) / 5.0)
	for n in parts:
		var step_now := way / parts
		if hit.x == 0 and step_now.x != 0.0:
			var to: Vector2 = body.at + Vector2(step_now.x, 0)
			if _blocked(to, half):
				hit.x = int(signf(step_now.x))
				body.vel.x = 0.0
			else:
				body.at = to
		if hit.y == 0 and step_now.y != 0.0:
			var to: Vector2 = body.at + Vector2(0, step_now.y)
			if _blocked(to, half):
				hit.y = int(signf(step_now.y))
				body.vel.y = 0.0
				if hit.y > 0:
					body.at.y = floorf((body.at.y + half.y + step_now.y) / CELL) * CELL - half.y
			else:
				body.at = to
	return hit


## İki nokta arasında katı var mı?
func _clear(from: Vector2, to: Vector2) -> bool:
	var count := ceili(from.distance_to(to) / 8.0)
	for n in range(1, count):
		if _solid(from.lerp(to, float(n) / count)):
			return false
	return true


func _over_player(i: int) -> bool:
	return absf(_center(i).x - _pos.x) < CELL * 0.5 + HX and absf(_center(i).y - _pos.y) < CELL * 0.5 + HY


## Asansör boşluğunun içinde mi?
func _in_shaft(at: Vector2) -> bool:
	return absf(at.x - SHAFT_X) < 9.0 and at.y > CELL and at.y < _shaft_end() * CELL
