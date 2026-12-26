extends W3Kat
## Zip Madeni'nin zemini: harita, odalar, katı madde sorguları ve ZIP paketi. Zincir: w3_maden_zemin -> w3_maden_cizim -> w3_kat_maden.
## Dünya yeri: x 0..504, y 0 yüzey, aşağısı artı. Hücre 24 piksel; her katman 14 satır, başında asansör durağı.

const COLS := 21
const BAND := 14
const ROWS := 73
const CELL := 24.0
const WIDE := COLS * CELL
const LEFT := 68.0
const MID := 191.0
const MIDCOL := COLS / 2
## Oyuncunun yarım boyu.
const HX := 6.0
const HY := 9.0

enum { EMPTY, DIRT, ROCK, GAS, HOT, CORE, STEEL, SPIKE, TRAP, CHEST }
enum { WALK, LIFT, DROP, RIDE }

const ZIP := 1
const LOCKED := 4
const BROKEN := 5
const GOLD := 6
const RAM := 7
const RELIC := 8
## Yerden alınan özel eşyalar (cevher numarasının devamı).
const KEY := 20
const IDOL := 21
const HEART := 22
const TNT := 23
const ROCKET := 24
const PAPER := 25
const ORE_IDS: Array[String] = ["", "zip", "rar", "yedi", "sifreli", "bozuk", "altin", "ram", ""]
const ORE_WORTH: Array[float] = [0.0, 1.0, 1.6, 2.6, 5.0, 1.6, 6.0, 1.6, 6.0]
const ORE_TINT: Array[Color] = [Color.WHITE, Color("ffd04a"), Color("c98bff"), Color("f2f2ff"), Color("9fb4cc"), Color("ff7a8a"), Color("ffe36b"), Color("6dff9e"), Color("ffe9c4")]
## Katman başına cevher ağırlıkları.
const ORE_MIX: Array[Array] = [
	[10.0, 2.0, 0.0, 0.5, 1.0, 0.35, 1.0, 0.4], [7.0, 6.0, 1.0, 1.0, 1.5, 0.5, 1.2, 0.5], [4.0, 6.0, 4.0, 1.8, 2.0, 0.8, 1.2, 0.6],
	[2.0, 4.0, 6.0, 3.0, 2.0, 1.2, 1.2, 0.7], [1.0, 3.0, 6.0, 3.0, 2.0, 2.0, 1.4, 0.9],
]
const BAND_NAMES: Array[String] = ["KARTON KATMANI", "ESKİ İNDİRMELER", "YEDEĞİN YEDEĞİ", "ŞİFRELİ BÖLGE", "KIZGIN ÇEKİRDEK"]
const BAND_WORDS: Array[String] = ["Yumuşak. Dükkâncı da burada.", "Yazıcılar ateş eder, camlar batar.", "Kazdığın toprak yedekten geri döner!", "Cevherler şifreli: yaklaşınca çözülür.", "Sıcağa değme. Gürültü solucanı uyandırır."]
const BAND_HARD: Array[float] = [2.0, 5.0, 11.0, 20.0, 34.0]
const BAND_TINT: Array[Color] = [Color("a8693c"), Color("6a4fa3"), Color("2b7f86"), Color("a03a55"), Color("39405f")]

## Oda şablonları. # toprak  . boş  = sağlam çelik  R kaya  ^ kırık cam  T yazıcı tuzağı  C sandık  K anahtar  o cevher
## b yarasa  v virüs  I altın put  G dev top  P korsan  w tezgâh malı  g gaz
const ROOMS: Dictionary[String, Array] = {
	"yuva": ["#b.b.b#", ".......", "..o.o..", "##ooo##"],
	"kasa": ["#######", "#.....#", "#..C..#", "##=#=##"],
	"dukkan": ["########", "........", ".P.w.w.w", "########"],
	"put": ["############", "G...........", "##..........", "####.....I..", "##########=="],
	"koridor": ["##.......##", "T........C#", "##.......##", "##^^^^^^^##", "###########"],
	"kuyu": ["#...#", "#.o.#", "#..T#", "#...#", "#o.o#", "#...#", "#^C^#", "#####"],
	"goc": ["RRRRR", "ooooo", "#ooo#"],
	"viruslu": ["#########", ".........", ".o.v.v.o.", "####g####"],
	"kiler": ["#####", "#ooo#", "#oKo#", "#####"],
	"balkon": ["........", ".o....v.", "###..###", ".......o", "..v.....", "########"],
}
const SPOTS: Dictionary[String, int] = {"#": DIRT, ".": EMPTY, "=": STEEL, "R": ROCK, "^": SPIKE, "T": TRAP, "C": CHEST, "g": GAS}

# ---------------------------------------------------------------- durum
var _kind := PackedInt32Array()
var _hp := PackedFloat32Array()
var _ore := PackedInt32Array()
## Cevherin şişkinliği (BÜYÜME) ya da lisansı (hayalet geçince 3 olur).
var _big := PackedFloat32Array()
var _archive := 1
var _ore_first := 1
## Hücre -> kalan süre: YEDEĞİN YEDEĞİ'nde toprağın geri gelişi.
var _regrow: Dictionary[int, float] = {}
## Düşmek üzere olan kayalar: hücre -> kalan süre.
var _shaky: Dictionary[int, float] = {}
## Senin açtığın yazıcılar sana değil düşmana atar.
var _tamed: Dictionary[int, bool] = {}
var _cool: Dictionary[int, float] = {}
## {kind, at, vel, hp, state, age, face, bag}
var _foes: Array[Dictionary] = []
## {at, vel, ore, worth, free, roll, age}
var _loose: Array[Dictionary] = []
var _pos := Vector2(WIDE * 0.5, -HY)
var _vel := Vector2.ZERO
var _mode := WALK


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
	_regrow.clear()
	_shaky.clear()
	_tamed.clear()
	_cool.clear()
	_foes.clear()
	_loose.clear()
	for i in size:
		var row := i / COLS
		var roll := randf()
		if row >= ROWS - 3:
			_kind[i] = CORE if row == ROWS - 2 and absi(i % COLS - MIDCOL) <= 2 else (STEEL if row == ROWS - 1 else DIRT)
		elif row >= 3 and roll < 0.03:
			_kind[i] = ROCK
		elif row >= 10 and roll < 0.045:
			_kind[i] = GAS
		elif row >= BAND * 3 + 7 and roll < 0.1:
			_kind[i] = HOT
	for i in COLS * (ROWS - 3):
		if _kind[i] == DIRT and randf() < 0.038 * (1.0 + _vein_bonus()):
			_cluster(i)
	for band in 5:
		_build_band(band)
	# İlk kazma boşa gitmesin; ilk 3x3'lük paket de hazır dursun.
	for spot: Vector2i in [Vector2i(7, 1), Vector2i(6, 1), Vector2i(6, 2), Vector2i(7, 3), Vector2i(13, 1), Vector2i(14, 2), Vector2i(13, 3)]:
		_kind[spot.y * COLS + spot.x] = DIRT
		_ore[spot.y * COLS + spot.x] = ZIP
	for i in size:
		_harden(i)
	_ore_first = maxi(1, _ore_left())


func _vein_bonus() -> float:
	return up("damar")


## Katmanın odaları; birbirinin üstüne gelmez. İlk iki satır asansöre ayrılır.
func _build_band(band: int) -> void:
	var top := band * BAND
	var taken: Array[Rect2i] = [Rect2i(MIDCOL - 2, top, 5, 3)]
	var wish: Array[String] = ["yuva", "kasa", "kiler", "goc"]
	if band == 0 or randf() < 0.65:
		wish.push_front("dukkan")
	if band >= 1:
		wish.push_front("put")
		wish.append_array(["koridor", "kuyu", "viruslu"])
	if band >= 2:
		wish.append("balkon")
	for id_now: String in wish:
		var plan := ROOMS[id_now]
		var size := Vector2i(str(plan[0]).length(), plan.size())
		for n in 14:
			var at := Vector2i(randi_range(0, COLS - size.x), top + randi_range(3 if band == 0 else 1, BAND - size.y))
			var area := Rect2i(at, size)
			if taken.any(func(other: Rect2i) -> bool: return other.intersects(area)):
				continue
			taken.append(area)
			_stamp_room(plan, at, randf() < 0.5, band)
			break
	if band > 0:
		for x in range(-1, 2):
			for y in 3:
				var i := (top + y) * COLS + MIDCOL + x
				_kind[i] = STEEL if y == 2 else EMPTY
				_ore[i] = 0
	else:
		for x in range(-1, 2):
			_kind[MIDCOL + x] = STEEL
			_ore[MIDCOL + x] = 0


func _stamp_room(plan: Array, at: Vector2i, flip: bool, band: int) -> void:
	for y in plan.size():
		var line := str(plan[y])
		for x in line.length():
			var mark := line[line.length() - 1 - x if flip else x]
			var i := (at.y + y) * COLS + at.x + x
			var spot := _center(i)
			_kind[i] = SPOTS.get(mark, DIRT if mark == "o" else EMPTY)
			_big[i] = 1.0
			if mark != "#" or _kind[i] != DIRT:
				_ore[i] = 0
			match mark:
				"o":
					_ore[i] = _pick_ore(at.y + y)
				"b":
					_foe("yarasa", spot + Vector2(0, -2), 2.0 + band)
				"v":
					_foe("virus", spot, 3.0 + band * 2.0)
				"G":
					_foe("gulle", spot, 40.0).face = -1.0 if flip else 1.0
				"P":
					_foe("korsan", spot, 14.0 + band * 8.0).face = -1.0 if flip else 1.0
				"w":
					_foe("mal", spot, 1.0).ware = [HEART, TNT, RAM, ROCKET, PAPER][randi() % 5]
				"K":
					_drop(spot, KEY, 0.0)
				"I":
					_drop(spot, IDOL, 20.0)


func _foe(kind: String, at: Vector2, hp: float) -> Dictionary:
	var foe := {"kind": kind, "at": at, "vel": Vector2.ZERO, "hp": hp, "full": hp, "state": 0, "age": randf() * 4.0, "face": 1.0 if randf() < 0.5 else -1.0, "bag": 1, "sting": 0.0, "wait": 1.0}
	_foes.append(foe)
	return foe


func _drop(at: Vector2, ore: int, worth: float, vel := Vector2.ZERO, free := false, roll := 0) -> Dictionary:
	var item := {"at": at, "ore": ore, "worth": worth, "vel": vel, "free": free, "roll": roll, "age": 0.0}
	_loose.append(item)
	return item


func _harden(i: int) -> void:
	_hp[i] = _hardness(i)


func _hardness(i: int) -> float:
	var hard := BAND_HARD[_band_of(i / COLS)] * (1.0 + 0.3 * (_archive - 1))
	match _kind[i]:
		ROCK:
			return hard * 4.0
		GAS:
			return hard * 0.5
		HOT:
			return hard * 1.5
		CORE:
			return hard * 4.0
		TRAP:
			return hard * 2.0
		CHEST:
			return hard * 3.0
	return hard


func _cluster(from: int) -> void:
	var kind := _pick_ore(from / COLS)
	var count := 1 if kind in [LOCKED, GOLD, RAM, RELIC] else 1 + randi() % 4
	var at := from
	for n in count:
		if _kind[at] == DIRT:
			_ore[at] = kind
			_big[at] = 1.0
		var next := at + [1, -1, COLS, -COLS][randi() % 4] as int
		if next >= 0 and next < COLS * (ROWS - 3) and absi(next % COLS - at % COLS) <= 1 and _kind[next] == DIRT:
			at = next


func _pick_ore(row: int) -> int:
	var mix := ORE_MIX[_band_of(row)]
	var rich := luck() * (1.0 + _vein_bonus())
	var sum := 0.0
	for n in mix.size():
		sum += float(mix[n]) * (rich if n + 1 in [LOCKED, GOLD, RELIC] else 1.0)
	var roll := randf() * sum
	for n in mix.size():
		roll -= float(mix[n]) * (rich if n + 1 in [LOCKED, GOLD, RELIC] else 1.0)
		if roll <= 0.0:
			return n + 1
	return ZIP


func _ore_left() -> int:
	var count := 0
	for i in _ore.size():
		count += int(_ore[i] > 0 and _kind[i] == DIRT)
	return count


# ---------------------------------------------------------------- sorgu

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
	return _kind[i] != EMPTY and _kind[i] != SPIKE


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


# ---------------------------------------------------------------- ZIP paketi

## Merkezi verilen çerçevenin hücreleri; harita dışı ve çelik -1.
func _frame(mid: int, size: Vector2i) -> PackedInt32Array:
	var cells := PackedInt32Array()
	for y in size.y:
		for x in size.x:
			var col := mid % COLS + x - size.x / 2
			var row := mid / COLS + y - size.y / 2
			var i := row * COLS + col if col >= 0 and col < COLS and row >= 0 and row < ROWS else -1
			cells.append(-1 if i >= 0 and _kind[i] in [STEEL, CORE] else i)
	return cells


func _frame_area(mid: int, size: Vector2i) -> Rect2:
	var wide := Vector2(size) * CELL
	return Rect2(_center(mid) - wide * 0.5, wide)


## Dünyadan bir çerçeve keser, yerine boşluk bırakır.
func _cut(mid: int, size: Vector2i) -> Dictionary:
	var pack := {"size": size, "kind": PackedInt32Array(), "ore": PackedInt32Array(), "big": PackedFloat32Array(), "foes": [] as Array[Dictionary], "loose": [] as Array[Dictionary]}
	var area := _frame_area(mid, size)
	for i in _frame(mid, size):
		pack.kind.append(_kind[i] if i >= 0 else EMPTY)
		pack.ore.append(_ore[i] if i >= 0 and _kind[i] == DIRT else 0)
		pack.big.append(_big[i] if i >= 0 else 1.0)
		if i >= 0:
			_kind[i] = EMPTY
			_ore[i] = 0
			_big[i] = 1.0
			_shaky.erase(i)
			_regrow.erase(i)
			_tamed.erase(i)
	for n in range(_foes.size() - 1, -1, -1):
		if area.has_point(_foes[n].at) and _foes[n].kind != "solucan":
			var foe := _foes[n]
			_foes.remove_at(n)
			foe.at -= area.get_center()
			pack.foes.append(foe)
	for n in range(_loose.size() - 1, -1, -1):
		if area.has_point(_loose[n].at):
			var item := _loose[n]
			_loose.remove_at(n)
			item.at -= area.get_center()
			pack.loose.append(item)
	return pack


## Paketin yüzeydeki değeri: aynı cinsten cevher çoksa oran büyür.
func _pack_info(pack: Dictionary) -> Dictionary:
	var counts: Dictionary[int, int] = {}
	var worth := 0.0
	var ores := 0
	for n in pack.kind.size():
		var ore: int = pack.ore[n]
		if ore > 0:
			counts[ore] = counts.get(ore, 0) + 1
			worth += ORE_WORTH[ore] * float(pack.big[n])
			ores += 1
		match int(pack.kind[n]):
			ROCK:
				worth += 0.4
			GAS, HOT:
				worth += 1.5
			SPIKE:
				worth += 1.0
			TRAP:
				worth += 5.0
			CHEST:
				worth += 12.0
	for item: Dictionary in pack.loose:
		if item.ore < KEY:
			counts[item.ore] = counts.get(item.ore, 0) + 1
			ores += 1
		worth += float(item.worth)
	for foe: Dictionary in pack.foes:
		worth += {"yarasa": 3.0, "virus": 4.0, "gulle": 14.0, "korsan": 30.0, "mal": 6.0}.get(foe.kind, 2.0)
	var most := 0
	for ore in counts:
		most = maxi(most, counts[ore])
	return {"worth": worth, "ores": ores, "same": most, "ratio": 1.0 + 0.15 * maxi(0, most - 1), "foes": pack.foes.size()}
