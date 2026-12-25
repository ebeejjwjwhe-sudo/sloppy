class_name W3Progress
extends RefCounted
## World 3'ün kalıcı ilerlemesi ve bütün para hesabı. Kendi dosyasındadır, ana kayda dokunmaz.
## Oyun ve denetim robotu aynı işlevleri kullanır.

const PATH := "user://sloppy_world3.json"
const ROOT := "res://resources/w3/"
const COINS := 4
## Bir kopyanın boyu (KB).
const COPY_KB := 64
const MOST_PUPS := 8
## Hatch: son basamağın indiği yer (Boss odasının kapağı).
const HATCH_Y := 930.0
const HATCH_COST := 7000.0
## Boss ödülü: YÖNETİCİ İZNİ.
const ADMIN_GAIN := 2.0

static var _rooms: Array[W3RoomData] = []
static var _cards: Array[UpgradeData] = []

var wallet: Array[float] = [0.0, 0.0, 0.0, 0.0]
var earned: Array[float] = [0.0, 0.0, 0.0, 0.0]
## Satın alınan toplam basamak.
var steps := 0
## Kaç oda açık (ilki baştan açıktır) ve sıradaki kapıya ödenen.
var opened := 1
var door_paid := 0.0
var hatch_open := false
## "oda:sıra" -> seviye
var boards: Dictionary[String, int] = {}
var pups: Array[int] = [0, 0, 0, 0]
var levels: Dictionary[String, int] = {}
## oda -> yapıştırılmış kural
var pastes: Dictionary[String, String] = {}
## Panodaki (eldeki) kural.
var carried := ""
## Bulunan karışımlar: "oda+kural"
var found: Array[String] = []
var boss_wins := 0
var kills := 0
var seconds := 0.0
## Bir kez söylenen sözler.
var seen: Array[String] = []
var on_disk := true

var _sum: Dictionary[String, float] = {}


# ---------------------------------------------------------------- veri

static func rooms() -> Array[W3RoomData]:
	if _rooms.is_empty():
		for item: Resource in _load_all("rooms"):
			_rooms.append(item as W3RoomData)
	return _rooms


static func cards() -> Array[UpgradeData]:
	if _cards.is_empty():
		for item: Resource in _load_all("cards"):
			_cards.append(item as UpgradeData)
	return _cards


static func _load_all(folder: String) -> Array[Resource]:
	var result: Array[Resource] = []
	var files := Array(ResourceLoader.list_directory(ROOT + folder))
	files.sort()
	for file: String in files:
		if file.ends_with(".tres"):
			result.append(load(ROOT + folder + "/" + file))
	return result


static func room_index(id: String) -> int:
	for i in rooms().size():
		if rooms()[i].id == id:
			return i
	return -1


static func coin_index(sheet: String) -> int:
	for i in rooms().size():
		if rooms()[i].coin_sheet == sheet:
			return i
	return 0


## 1234 -> 1.2K
static func short(value: float) -> String:
	return TdProgress.short(value)


# ---------------------------------------------------------------- kayıt

static func load_or_new() -> W3Progress:
	var result := W3Progress.new()
	if FileAccess.file_exists(PATH):
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(PATH)) == OK and parser.data is Dictionary:
			result.restore(parser.data)
		else:
			push_warning("World 3 kaydı okunamadı, sıfırdan başlanıyor.")
	return result


func restore(state: Dictionary) -> void:
	var purse := _list(state, "wallet")
	var total_in := _list(state, "earned")
	var dogs := _list(state, "pups")
	for i in COINS:
		wallet[i] = maxf(0.0, _clean(purse[i])) if i < purse.size() else 0.0
		earned[i] = maxf(wallet[i], _clean(total_in[i])) if i < total_in.size() else wallet[i]
		pups[i] = clampi(int(_clean(dogs[i])), 0, MOST_PUPS) if i < dogs.size() else 0
	steps = clampi(int(_number(state, "steps")), 0, all_steps())
	opened = clampi(int(_number(state, "opened")), 1, rooms().size())
	door_paid = maxf(0.0, _number(state, "door_paid"))
	hatch_open = state.get("hatch_open") == true
	boss_wins = maxi(0, int(_number(state, "boss_wins")))
	kills = maxi(0, int(_number(state, "kills")))
	seconds = maxf(0.0, _number(state, "seconds"))
	boards.clear()
	var panel := _table(state, "boards")
	for data in rooms():
		for i in data.board.size():
			var level := clampi(int(_number(panel, "%s:%d" % [data.id, i])), 0, int(data.board_row(i)[4]))
			if level > 0:
				boards["%s:%d" % [data.id, i]] = level
	levels.clear()
	var tree := _table(state, "levels")
	for card in cards():
		var level := clampi(int(_number(tree, card.id)), 0, card.max_level)
		if level > 0:
			levels[card.id] = level
	recount()
	found.clear()
	for id: Variant in _list(state, "found"):
		if W3Rules.MIXES.has(str(id)) and str(id) not in found:
			found.append(str(id))
	pastes.clear()
	var glued := _table(state, "pastes")
	for data in rooms():
		var rule := str(glued.get(data.id, ""))
		if W3Rules.LIST.has(rule) and rule != data.rule and pastes.size() < capacity():
			pastes[data.id] = rule
	carried = str(state.get("carried", ""))
	if not W3Rules.LIST.has(carried):
		carried = ""
	seen.clear()
	for id: Variant in _list(state, "seen"):
		seen.append(str(id))


static func _clean(value: Variant) -> float:
	return float(value) if (value is float or value is int) and is_finite(value) else 0.0


static func _number(state: Dictionary, key: String) -> float:
	return _clean(state.get(key, 0.0))


static func _list(state: Dictionary, key: String) -> Array:
	var value: Variant = state.get(key)
	return value if value is Array else []


static func _table(state: Dictionary, key: String) -> Dictionary:
	var value: Variant = state.get(key)
	return value if value is Dictionary else {}


func state() -> Dictionary:
	return {"wallet": wallet, "earned": earned, "pups": pups, "steps": steps, "opened": opened, "door_paid": door_paid, "hatch_open": hatch_open,
		"boss_wins": boss_wins, "kills": kills, "seconds": seconds, "boards": boards, "levels": levels, "found": found, "pastes": pastes, "carried": carried, "seen": seen}


func save() -> void:
	if not on_disk:
		return
	var file := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if file == null:
		push_warning("World 3 kaydı yazılamadı.")
		return
	file.store_string(JSON.stringify(state()))
	file.close()
	if DirAccess.rename_absolute(PATH + ".tmp", PATH) != OK:
		push_warning("World 3 kaydı yazılamadı.")


# ---------------------------------------------------------------- ağaç

func level_of(id: String) -> int:
	return levels.get(id, 0)


## Aynı etkinin toplamı.
func total(effect: String) -> float:
	return _sum.get(effect, 0.0)


func has(effect: String) -> bool:
	return total(effect) > 0.0


func recount() -> void:
	_sum.clear()
	for card in cards():
		var gain := level_of(card.id) * card.effect_value
		if gain > 0.0:
			_sum[card.effect_type] = total(card.effect_type) + gain


func is_open(card: UpgradeData) -> bool:
	return card.parent_id.is_empty() or level_of(card.parent_id) > 0


func card_cost(card: UpgradeData) -> float:
	return floorf(card.base_cost * pow(card.cost_multiplier, level_of(card.id)))


func can_buy(card: UpgradeData) -> bool:
	return level_of(card.id) < card.max_level and is_open(card) and card_cost(card) <= wallet[coin_index(card.currency_type)]


func buy_card(card: UpgradeData) -> bool:
	if not can_buy(card):
		return false
	wallet[coin_index(card.currency_type)] -= card_cost(card)
	levels[card.id] = level_of(card.id) + 1
	recount()
	return true


# ---------------------------------------------------------------- pano ve yavru

func board_level(room: String, at: int) -> int:
	return boards.get("%s:%d" % [room, at], 0)


## Seviye x değer.
func board_gain(room: String, at: int) -> float:
	var data := rooms()[room_index(room)]
	return board_level(room, at) * float(data.board_row(at)[5])


## at 3 = yavru. Dolu ise INF.
func pad_cost(data: W3RoomData, at: int) -> float:
	if at == 3:
		var dogs := pups[room_index(data.id)]
		return INF if dogs >= MOST_PUPS else floorf(data.pup_cost * pow(data.pup_growth, dogs))
	var row := data.board_row(at)
	var level := board_level(data.id, at)
	if level >= int(row[4]):
		return INF
	return ceilf(float(row[2]) * pow(float(row[3]), level) * (1.0 - minf(0.5, total("pano"))))


func buy_pad(data: W3RoomData, at: int) -> bool:
	var price := pad_cost(data, at)
	var purse := room_index(data.id)
	if price > wallet[purse]:
		return false
	wallet[purse] -= price
	if at == 3:
		pups[purse] += 1
	else:
		boards["%s:%d" % [data.id, at]] = board_level(data.id, at) + 1
	return true


# ---------------------------------------------------------------- merdiven

static func all_steps() -> int:
	var count := 0
	for data in rooms():
		count += data.steps
	return count


## Verilen basamak sayısında iskelenin yüksekliği.
static func depth_at(count: int) -> float:
	for i in rooms().size():
		var here := rooms()[i].floor_y()
		var below := rooms()[i + 1].floor_y() if i + 1 < rooms().size() else HATCH_Y
		if count <= rooms()[i].steps:
			return lerpf(here, below, float(count) / rooms()[i].steps)
		count -= rooms()[i].steps
	return HATCH_Y


## Sıradaki basamak hangi bacakta; hepsi bittiyse -1.
func leg() -> int:
	var count := steps
	for i in rooms().size():
		if count < rooms()[i].steps:
			return i
		count -= rooms()[i].steps
	return -1


## Kapısı açılmamış odanın altına inilmez.
func can_dig() -> bool:
	return leg() >= 0 and leg() < opened


func step_price() -> float:
	var at := leg()
	if at < 0:
		return INF
	var count := steps
	for i in at:
		count -= rooms()[i].steps
	return ceilf(rooms()[at].step_cost * pow(rooms()[at].step_growth, count) * (1.0 - minf(0.6, total("basamak"))))


func buy_step() -> bool:
	if not can_dig() or wallet[leg()] < step_price():
		return false
	wallet[leg()] -= step_price()
	steps += 1
	return true


## Sıradaki kapının ücreti; hangi parayla: bir önceki oda. Kapı yoksa kapak.
func door_cost() -> float:
	return rooms()[opened].door_cost if opened < rooms().size() else (INF if hatch_open else HATCH_COST)


func door_coin() -> int:
	return opened - 1


## Kapıya bu kadar öde; açıldıysa true.
func pay_door(amount: float) -> bool:
	var give := minf(minf(amount, wallet[door_coin()]), door_cost() - door_paid)
	wallet[door_coin()] -= give
	door_paid += give
	if door_paid < door_cost() - 0.001:
		return false
	door_paid = 0.0
	if opened < rooms().size():
		opened += 1
	else:
		hatch_open = true
	return true


# ---------------------------------------------------------------- kurallar

func capacity() -> int:
	return 1 + int(total("ram")) + (1 if boss_wins > 0 else 0)


func room_rules(room: String) -> Array[String]:
	var result: Array[String] = []
	var at := room_index(room)
	if at >= 0:
		result.append(rooms()[at].rule)
	if pastes.has(room):
		result.append(pastes[room])
	return result


## Yapıştır. "" = oldu, yoksa neden olmadığı.
func paste(room: String) -> String:
	var at := room_index(room)
	if carried.is_empty():
		return "Panon boş. Önce duvardaki dosyayı kopyala."
	if rooms()[at].rule == carried:
		return "Bu dosya zaten bu klasörde var."
	if pastes.get(room, "") == carried:
		return "Zaten yapışık."
	if not pastes.has(room) and pastes.size() >= capacity():
		return "RAM doldu. Başka odadaki kopyayı sök."
	pastes[room] = carried
	return ""


func note_mix(room: String, rule: String) -> bool:
	var id := room + "+" + rule
	if id in found or not W3Rules.MIXES.has(id):
		return false
	found.append(id)
	return true


# ---------------------------------------------------------------- gelir

## Bütün geliri etkileyen çarpan: kartlar, bulunan karışımlar, Boss ödülü.
func global_gain() -> float:
	return (1.0 + total("gelir") + total("isik") * 0.5 + 0.05 * found.size()) * (ADMIN_GAIN if boss_wins > 0 else 1.0)


## Alt odaların paraları üst odaları büyütür.
func depth_gain(at: int) -> float:
	var gain := 1.0
	for i in range(at + 1, COINS):
		gain += 0.16 * (1.0 + total("derin")) * log(1.0 + earned[i] / 10.0) / log(2.0)
	return gain


## Odanın panosundan gelen değer çarpanı.
func room_gain(at: int) -> float:
	match rooms()[at].id:
		"otlak":
			return 1.0 + board_gain("otlak", 2)
		"bahce":
			return 1.0 + board_gain("bahce", 1) + 0.4 * board_gain("bahce", 2)
		"selale":
			return 1.0 + 0.6 * board_gain("selale", 1) + board_gain("selale", 2)
		"zip":
			return 1.0 + board_gain("zip", 0) + 0.12 * board_level("zip", 1)
	return 1.0


## Bu odada değeri 1 olan bir avın ödülü.
func unit(at: int) -> float:
	return rooms()[at].worth * room_gain(at) * depth_gain(at) * global_gain()


func gain(at: int, amount: float) -> void:
	wallet[at] += amount
	earned[at] += amount


func dogs(at: int) -> int:
	return pups[at] + int(total("kardes")) if at < opened else 0


## Yavruların saniyede kazandırdığı. Yapıştırılan kuralın payı toplanır.
func passive(at: int) -> float:
	var count := dogs(at)
	if count == 0:
		return 0.0
	var bonus := 1.0 + total("yavru")
	var id := rooms()[at].id
	if pastes.has(id):
		bonus += W3Rules.auto_bonus(id, pastes[id]) * (1.0 + total("kural"))
	return count * rooms()[at].pup_rate * unit(at) * bonus


## Bıçağın hasarı.
func damage() -> float:
	return 2.0 * (1.0 + board_gain("otlak", 0)) * (1.0 + total("hasar"))


func rule_power() -> float:
	return 1.0 + total("kural")