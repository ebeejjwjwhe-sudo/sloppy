class_name W3Progress
extends RefCounted
## World 3'ün kalıcı ilerlemesi ve bütün para hesabı. Kendi dosyasındadır, ana kayda dokunmaz.
## Oyun ve denetim robotu aynı işlevleri kullanır.

const PATH := "user://sloppy_world3.json"
const ROOT := "res://resources/w3/"
## Para sayısı = oda sayısı (resources/w3/rooms).
const COINS := 8
## Bir kopyanın boyu (KB).
const COPY_KB := 64
const MOST_PUPS := 8
## Hatch: son basamağın indiği yer (Boss odasının kapağı).
const HATCH_Y := 930.0
const HATCH_COST := 3500.0
## İlk kuyunun oda sayısı. Bunların altında Boss kapağı vardır; sonraki odalar arenanın altındaki ikinci kuyudadır.
const HATCH_ROOMS := 4
## Bulunan karışımın payı: ilk MIX_FULL tanesi tam, sonrakiler MIX_REST kadar sayılır (karışım sayısı arttıkça ekonomi şişmesin).
const MIX_FULL := 28
const MIX_REST := 0.4
## Boss ödülü: YÖNETİCİ İZNİ.
const ADMIN_GAIN := 2.0

static var _rooms: Array[W3RoomData] = []
static var _cards: Array[UpgradeData] = []

var wallet: Array[float] = []
var earned: Array[float] = []
## Satın alınan toplam basamak.
var steps := 0
## Kaç oda açık (ilki baştan açıktır) ve sıradaki kapıya ödenen.
var opened := 1
var door_paid := 0.0
var hatch_open := false
## "oda:sıra" -> seviye
var boards: Dictionary[String, int] = {}
var pups: Array[int] = []
var levels: Dictionary[String, int] = {}
## oda -> yapıştırılmış kural
var pastes: Dictionary[String, String] = {}
## Panodaki (eldeki) kural.
var carried := ""
## Bulunan karışımlar: "oda+kural"
var found: Array[String] = []
## Parkurlar: bitirilen tur, en iyi süre, o turun kaydı, satın alınan kopya ve ödül, bulunan gizli altın.
var laps: Array[int] = []
var best: Array[float] = []
var tapes: Array[Array] = []
var clones: Array[int] = []
var prizes: Array[int] = []
var golds: Array[bool] = []
var boss_wins := 0
var kills := 0
var seconds := 0.0
## Bir kez söylenen sözler.
var seen: Array[String] = []
## Dolap: giyilen kılık ve iz ("" = sade).
var skin := ""
var trail := ""
## BAKİ.BAK: tanışıldı mı, giyilen form ("" = ana dal) ve biriken hatıra (W3Forms).
var met_baki := false
var form := ""
var memories := 0.0
## OBUR formunun doyması (0..1), kayda yazılmaz.
var gorge := 0.0
var on_disk := true

var _sum: Dictionary[String, float] = {}


func _init() -> void:
	for i in COINS:
		wallet.append(0.0)
		earned.append(0.0)
		best.append(0.0)
		pups.append(0)
		laps.append(0)
		clones.append(0)
		prizes.append(0)
		golds.append(false)
		tapes.append([])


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
	hatch_open = state.get("hatch_open") == true
	boss_wins = maxi(0, int(_number(state, "boss_wins")))
	# İkinci kuyuya Boss'u yenmeden inilmez.
	opened = clampi(int(_number(state, "opened")), 1, rooms().size() if below_open() else HATCH_ROOMS)
	# İskele, kapısı açılmamış odanın altına inmiş olamaz (basamak sayısı değişen eski kayıtlar).
	var deepest := 0
	for i in opened:
		deepest += leg_steps(i)
	steps = mini(steps, deepest)
	door_paid = maxf(0.0, _number(state, "door_paid"))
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
	_restore_tracks(state)
	skin = W3Skins.by_id(str(state.get("skin", ""))).id
	if skin.begins_with("geri_"):
		skin = "geri"
	trail = str(state.get("trail", ""))
	if not W3Iz.NAMES.has(trail):
		trail = ""
	met_baki = state.get("met_baki") == true
	memories = maxf(0.0, _number(state, "memories"))
	form = str(state.get("form", ""))
	if not form_open(form):
		form = ""
	seen.clear()
	for id: Variant in _list(state, "seen"):
		seen.append(str(id))


func _restore_tracks(state: Dictionary) -> void:
	var lists := {}
	for key: String in ["laps", "best", "tapes", "clones", "prizes", "golds"]:
		lists[key] = _list(state, key)
		(lists[key] as Array).resize(COINS)
	for i in COINS:
		laps[i] = clampi(int(_clean(lists.laps[i])), 0, 1 << 30)
		best[i] = clampf(_clean(lists.best[i]), 0.0, 3600.0)
		# Süresiz tur olmaz: bozuk kayıtta tur silinmez, bronz sayılır.
		if laps[i] > 0 and best[i] < 3.0:
			best[i] = 60.0
		clones[i] = clampi(int(_clean(lists.clones[i])), 0, W3Tracks.MOST_COPIES - 1)
		prizes[i] = clampi(int(_clean(lists.prizes[i])), 0, W3Tracks.MOST_PRIZE)
		golds[i] = lists.golds[i] is bool and lists.golds[i]
		var tape: Array = []
		if lists.tapes[i] is Array:
			for value: Variant in lists.tapes[i]:
				tape.append(clampi(int(_clean(value)), -4000, 4000))
		if tape.size() > W3Track.MOST_FRAMES * 3 or tape.size() % 3 != 0:
			tape = []
		for at in range(2, tape.size(), 3):
			tape[at] = clampi(tape[at], 0, 125)
			if tape[at] % 100 > 25:
				tape[at] = 0
		tapes[i] = tape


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
		"boss_wins": boss_wins, "kills": kills, "seconds": seconds, "boards": boards, "levels": levels, "found": found, "pastes": pastes, "carried": carried, "seen": seen,
		"laps": laps, "best": best, "tapes": tapes, "clones": clones, "prizes": prizes, "golds": golds, "skin": skin, "trail": trail,
		"met_baki": met_baki, "form": form, "memories": memories}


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


## Baki'nin dalındaki kartlar onunla tanışmadan yoktur.
func is_hidden(card: UpgradeData) -> bool:
	return not met_baki and card.effect_type in ["geri_sar", "hatira", "hatirla", "dal_guc", "dal_bedel", "tasinir", "son_yedek"]


func is_open(card: UpgradeData) -> bool:
	return not is_hidden(card) and _parent_bought(card)


func _parent_bought(card: UpgradeData) -> bool:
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


## Tezgâh ancak sırası gelince açılır: ilk seçim tek seçenektir, sonrakiler birer birer gelir.
func pad_shown(data: W3RoomData, at: int) -> bool:
	var room := room_index(data.id)
	if at >= 4:
		return laps[room] > 0
	return at == 0 or pad_level(data, at) > 0 or pad_level(data, at - 1) > 0


func pad_level(data: W3RoomData, at: int) -> int:
	var room := room_index(data.id)
	match at:
		3:
			return pups[room]
		4:
			return copies(room)
		5:
			return prizes[room]
	return board_level(data.id, at)


func pad_most(data: W3RoomData, at: int) -> int:
	return [0, 0, 0, MOST_PUPS, W3Tracks.MOST_COPIES, W3Tracks.MOST_PRIZE][at] if at >= 3 else int(data.board_row(at)[4])


## at 0-2 av panosu, 3 yavru, 4 kopya, 5 tur ödülü. Dolu ise INF.
func pad_cost(data: W3RoomData, at: int) -> float:
	return _dearer(_pad_price(data, at))


## İSTİF formu her şeyi biraz pahalı alır.
func _dearer(price: float) -> float:
	var extra := form_power("pahali")
	return ceilf(price * (1.0 + extra)) if extra > 0.0 else price


func _pad_price(data: W3RoomData, at: int) -> float:
	if at >= 4:
		if pad_level(data, at) >= pad_most(data, at):
			return INF
		var row: Array = W3Tracks.data(room_index(data.id))["copy" if at == 4 else "prize"]
		return ceilf(row[0] * pow(row[1], clones[room_index(data.id)] if at == 4 else prizes[room_index(data.id)]))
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
	if price > wallet[purse] or not pad_shown(data, at):
		return false
	wallet[purse] -= price
	if at == 3:
		pups[purse] += 1
	elif at == 4:
		clones[purse] += 1
	elif at == 5:
		prizes[purse] += 1
	else:
		boards["%s:%d" % [data.id, at]] = board_level(data.id, at) + 1
	return true


# ---------------------------------------------------------------- parkur

## Parkur ödülü olan hareket açık mı? "" her zaman açıktır.
func can_move(id: String) -> bool:
	var giver := W3Tracks.giver(id)
	return id.is_empty() or giver >= 0 and laps[giver] > 0


## İlk tur bir kopya doğurur, gerisi satın alınır.
func copies(at: int) -> int:
	return 1 + clones[at] if laps[at] > 0 else 0


## Yuvarlanan kopya hızlı koşar.
func copy_pace(at: int) -> float:
	return 1.35 if pastes.get(rooms()[at].id, "") == "yuvarla" else 1.0


## Bir turun ödülü (av değeri cinsinden).
func lap_worth(at: int, medal: int) -> float:
	return W3Tracks.data(at).worth * W3Tracks.MEDAL_PAY[medal] * (1.0 + W3Tracks.PRIZE_GAIN * prizes[at])


## Kopyaların saniyede kazandırdığı: en iyi turun ne kadar kısaysa o kadar çok.
func copy_income(at: int) -> float:
	if copies(at) == 0 or at >= opened:
		return 0.0
	var bonus := 1.0
	var rule: String = pastes.get(rooms()[at].id, "")
	if W3Tracks.COPY_RULES.has(rule):
		bonus += W3Tracks.COPY_RULES[rule].auto * (1.0 + total("kural"))
	return copies(at) * lap_worth(at, W3Tracks.medal(at, best[at])) * W3Tracks.COPY_SHARE * unit(at) * bonus / maxf(8.0, best[at])


## Hangi tezgâh parasını en çabuk çıkarır? Alınabilen yoksa biriktirmeye değen (ikinci değer false).
func advice(data: W3RoomData) -> Array:
	var room := room_index(data.id)
	var now := _worth_rate(room)
	var pick := -1
	var ready := false
	var top := 0.0
	for at in 6:
		var price := pad_cost(data, at)
		if price == INF or not pad_shown(data, at):
			continue
		var rich := price <= wallet[room]
		if ready and not rich:
			continue
		_bump(room, at, 1)
		var gain := maxf(_worth_rate(room) - now, now * 0.03) / price
		_bump(room, at, -1)
		if (rich and not ready) or gain > top:
			pick = at
			top = gain
			ready = rich
	return [pick, ready]


func _bump(room: int, at: int, by: int) -> void:
	match at:
		3:
			pups[room] += by
		4:
			clones[room] += by
		5:
			prizes[room] += by
		_:
			var id := rooms()[room].id
			boards["%s:%d" % [id, at]] = board_level(id, at) + by
			if board_level(id, at) == 0:
				boards.erase("%s:%d" % [id, at])


# Odanın kabaca saniyelik değeri: yavru + kopya + senin koştuğun tur + elle av.
func _worth_rate(room: int) -> float:
	var reach := clampf(damage() / rooms()[room].hp, 0.1, 1.0)
	var lap := lap_worth(room, W3Tracks.medal(room, best[room])) / maxf(20.0, best[room]) if laps[room] > 0 else 0.0
	return passive(room) + unit(room) * (lap + 0.5 * reach)


# ---------------------------------------------------------------- merdiven

## Odanın altındaki basamak sayısı. En alttaki odanın altı şimdilik kazılmaz: orada gidecek yer yok.
static func leg_steps(at: int) -> int:
	return 0 if at >= HATCH_ROOMS and at == rooms().size() - 1 else rooms()[at].steps


## İlk "count" odanın toplam basamağı.
static func steps_above(count: int) -> int:
	var sum := 0
	for i in mini(count, rooms().size()):
		sum += leg_steps(i)
	return sum


static func all_steps() -> int:
	return steps_above(rooms().size())


## İkinci kuyu: Boss yenilince arenanın altı açılır.
func below_open() -> bool:
	return hatch_open and boss_wins > 0 and rooms().size() > HATCH_ROOMS


## Verilen basamak sayısında iskelenin yüksekliği. below: ikinci kuyu açık mı?
static func depth_at(count: int, below := false) -> float:
	var first := steps_above(HATCH_ROOMS)
	if count <= first and not below:
		for i in HATCH_ROOMS:
			if count <= leg_steps(i):
				return lerpf(rooms()[i].floor_y(), rooms()[i + 1].floor_y() if i + 1 < HATCH_ROOMS else HATCH_Y, float(count) / leg_steps(i))
			count -= leg_steps(i)
	if not below:
		return HATCH_Y
	count = maxi(0, count - first)
	for i in range(HATCH_ROOMS, rooms().size() - 1):
		if count <= leg_steps(i):
			return lerpf(rooms()[i].floor_y(), rooms()[i + 1].floor_y(), float(count) / leg_steps(i))
		count -= leg_steps(i)
	return rooms()[-1].floor_y()


## Sıradaki basamak hangi bacakta; hepsi bittiyse -1.
func leg() -> int:
	var count := steps
	for i in rooms().size():
		if count < leg_steps(i):
			return i
		count -= leg_steps(i)
	return -1


## Boss kapağına kadar inildi mi?
func at_hatch_depth() -> bool:
	return steps >= steps_above(HATCH_ROOMS)


## Kapısı açılmamış ya da parkuru bitirilmemiş odanın altına inilmez.
func can_dig() -> bool:
	return leg() >= 0 and leg() < opened and laps[leg()] > 0


## Kazıyı bekleten parkur (yoksa -1).
func dig_block() -> int:
	return leg() if leg() >= 0 and leg() < opened and laps[leg()] == 0 else -1


func step_price() -> float:
	var at := leg()
	if at < 0:
		return INF
	var count := steps
	for i in at:
		count -= leg_steps(i)
	return _dearer(ceilf(rooms()[at].step_cost * pow(rooms()[at].step_growth, count) * (1.0 - minf(0.6, total("basamak")))))


func buy_step() -> bool:
	if not can_dig() or wallet[leg()] < step_price():
		return false
	wallet[leg()] -= step_price()
	steps += 1
	return true


## Sıradaki satın alınacak Boss kapağı mı?
func hatch_next() -> bool:
	return opened == HATCH_ROOMS and not hatch_open


## Sıradaki kapının ücreti; hangi parayla: bir önceki oda. Dört odadan sonra kapak, Boss'tan sonra ikinci kuyunun kapıları.
func door_cost() -> float:
	if hatch_next():
		return HATCH_COST
	if opened >= rooms().size() or (opened >= HATCH_ROOMS and not below_open()):
		return INF
	return rooms()[opened].door_cost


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
	if hatch_next():
		hatch_open = true
	else:
		opened += 1
	return true


# ---------------------------------------------------------------- kurallar

func capacity() -> int:
	return 1 + int(total("ram")) + (1 if boss_wins > 0 else 0)


func room_rules(room: String) -> Array[String]:
	var result: Array[String] = []
	var at := room_index(room)
	if at >= 0 and not rooms()[at].rule.is_empty():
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

## Bulunan karışımların gelire ve bıçağa sayılan puanı. Sayacı değil, bunu oku.
func mix_score() -> float:
	return minf(found.size(), MIX_FULL) + MIX_REST * maxf(0.0, found.size() - MIX_FULL)


## Bütün geliri etkileyen çarpan: kartlar, bulunan karışımlar, Boss ödülü.
func global_gain() -> float:
	return (1.0 + total("gelir") + total("isik") * 0.5 + 0.05 * mix_score() + W3Tracks.GOLD_GAIN * golds.count(true) + learned() + form_power("gelir") + form_power("doyma") * gorge) * (ADMIN_GAIN if boss_wins > 0 else 1.0)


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
		"galeri":
			return 1.0 + board_gain("galeri", 2) + 0.12 * board_level("galeri", 0)
		"tuval":
			return 1.0 + board_gain("tuval", 2) + 0.12 * board_level("tuval", 0)
		"bant":
			return 1.0 + board_gain("bant", 2)
		"cakisma":
			return 1.0 + board_gain("cakisma", 2)
	return 1.0


## Bu odada değeri 1 olan bir avın ödülü.
func unit(at: int) -> float:
	return rooms()[at].worth * room_gain(at) * depth_gain(at) * global_gain()


func gain(at: int, amount: float) -> void:
	wallet[at] += amount
	earned[at] += amount


func dogs(at: int) -> int:
	return pups[at] + int(total("kardes")) if at < opened else 0


## Sen yokken gelen: kopyalar ve yavrular.
func passive(at: int) -> float:
	return (copy_income(at) + pup_income(at)) * (1.0 + form_power("pasif"))


## Yavruların saniyede kazandırdığı. Yapıştırılan kuralın payı toplanır.
func pup_income(at: int) -> float:
	var count := dogs(at)
	if count == 0:
		return 0.0
	var bonus := (1.0 + total("yavru")) * (1.0 + total("kopru_altin") * golds.count(true))
	var id := rooms()[at].id
	if pastes.has(id):
		bonus += W3Rules.auto_bonus(id, pastes[id]) * (1.0 + total("kural"))
	return count * rooms()[at].pup_rate * unit(at) * bonus


## Bıçağın hasarı.
func damage() -> float:
	return 2.0 * (1.0 + form_power("hasar")) * (1.0 + board_gain("otlak", 0)) * (1.0 + total("hasar")) * (1.0 + total("kopru_karisim") * mix_score())


func rule_power() -> float:
	return 1.0 + total("kural")


# ---------------------------------------------------------------- BAKİ.BAK

## Giyilen formun bir etkisi: iyi yanı artı, bedeli eksi döner ("pahali" bedeli de artıdır, çünkü fiyata eklenir).
func form_power(effect: String) -> float:
	return power_of(form, effect)


func power_of(id: String, effect: String) -> float:
	var data: Dictionary = W3Forms.LIST[id]
	if data.good.has(effect):
		return data.good[effect] * (1.0 + total("dal_guc"))
	if data.bad.has(effect):
		var cost: float = data.bad[effect] * (1.0 - minf(0.75, total("dal_bedel")))
		return cost if effect == "pahali" else -cost
	return 0.0


func form_open(id: String) -> bool:
	return W3Forms.LIST.has(id) and (id.is_empty() or met_baki and memories >= W3Forms.LIST[id].need)


func remember(amount: float) -> void:
	memories += amount * (1.0 + total("hatira"))


## Öldükçe Öğren: hatıralardan gelen kalıcı gelir.
func learned() -> float:
	return minf(floorf(memories / 10.0) * total("hatirla"), W3Forms.LEARN_CAP * level_of("oldukce"))
