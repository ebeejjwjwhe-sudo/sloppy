extends RefCounted
## WORLD 5: ZEMİN KAT v2 — Geliştirilmiş kural motoru (çizimsiz, bağımsız).
## Mevcut W5Oda API'siyle %100 geriye uyumludur; ek olarak:
## - BOĞAZ KESME (Tectonic Cleave): SİL veya çatlak/yıkım ile oyuncudan kopan küçük ada üstündekilerle çöker.
## - ÖZEL ZEMİN KARELERİ (tile_kinds): yay, catlak, geri, sarj.
## - BAĞLI YAMA SİNERJİLERİ (SYNERGIES): 8 ikili kaynaşma.
## - VERİ KÜPÜ (cube) oda olayı ve İTİCİ (itici) düşmanı.
## - TAM TAKTİKSEL ÖNİZLEME: preview_action(way) ve preview_wipe(at).
## NOT: Canlı W5Oda ile çakışmaması için class_name tanımlanmaz; preload/load ile yüklenir.

const WIDE := 11
const TALL := 7
const START := 28
const ROOMS := 12
const WAYS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const REACH := 3
## Oda bu kadar tur sürerse boşluk acıkır: iki turda bir en uzak kareyi yer (kopan ada en önce). ASLA KALDIRMA.
const HUNGER := 18
const CHARGE := 3
const CLEAVE_MAX := 5
const SAVE := "user://sloppy_world5.json"

const FOES: Dictionary[String, Dictionary] = {
	"tik": {"name": "TIKLAYICI", "hp": 2, "text": "Yanına gelir, ısırır. 1 kare."},
	"okcu": {"name": "REKLAMCI", "hp": 3, "text": "Hizana girince bütün sırayı vurur. 2 kare."},
	"sisko": {"name": "ŞİŞKİN DOSYA", "hp": 4, "text": "Yavaş. Çevresini ezer. 3 kare."},
	"kurt": {"name": "SOLUCAN", "hp": 1, "text": "Bastığı kareyi yer. Onu oyalama."},
	"zip": {"name": "ZIPZIP", "hp": 2, "text": "Üstüne zıplar, 2 kare. Altında kare yoksa kendi düşer."},
	"itici": {"name": "PİSTON", "hp": 2, "text": "Yanından seni 2 kare iter. Kenara çarparsan 2 kare gider."},
	"defrag": {"name": "BİRLEŞTİRİCİ", "hp": 9, "boss": true, "text": "Bütün sırayı ezer, o sıra iki tur kaybolur."},
	"format": {"name": "FORMAT", "hp": 24, "boss": true, "text": "İki sırayı birden siler, yardımcı çağırır."},
}

const TILE_KINDS: Dictionary[String, Dictionary] = {
	"yay": {"name": "YAYLI KARE", "text": "Üstüne basılan veya itilen 1 kare daha kayar."},
	"catlak": {"name": "ÇATLAK KARE", "text": "Üstünden çıkılınca kendiliğinden boşluğa düşer."},
	"geri": {"name": "GERİ DÖNÜŞÜM", "text": "Üstünde düşman ölürse veya SİL ile silinirse +2 kare büyür."},
	"sarj": {"name": "SİLGİ PİLİ", "text": "Üstüne basınca +1 SİL hakkı verir ve düz kareye döner."},
}

const PATCHES: Dictionary[String, Dictionary] = {
	"yay": {"name": "YAYLI ELDİVEN", "text": "Vurunca iki kare iter."},
	"sadaka": {"name": "GERİ DÖNÜŞÜM", "text": "Düşen her düşman 2 kare geri verir."},
	"kenar": {"name": "UÇURUM CESARETİ", "text": "Boşluğun yanındayken +1 vurursun."},
	"kol": {"name": "UZUN İMLEÇ", "text": "SİL iki kare daha uzağa yetişir."},
	"genis": {"name": "KALIN SİLGİ", "text": "SİL yanındaki bir kareyi de götürür."},
	"atla": {"name": "BOŞLUK BASAMAĞI", "text": "Bir karelik boşluğun üstünden atlarsın."},
	"bant": {"name": "KOLİ BANDI", "text": "Her darbe 1 kare eksik siler."},
	"uclu": {"name": "ÜÇÜNCÜ TOKAT", "text": "Her üçüncü vuruş iki kat."},
	"sarj": {"name": "YEDEK SİLGİ", "text": "SİL hakkı en çok 5. İki düşmanda bir hak gelir."},
	"domino": {"name": "DOMİNO", "text": "İtilen düşman çarptığına da vurur, onu da iter."},
	"kopya": {"name": "GÖLGE KOPYA", "text": "Son karede bir kez 10 kare geri gelir."},
	"dolgu": {"name": "DOLGU MACUNU", "text": "Hemen 7 kare."},
}

const SYNERGIES: Dictionary[String, Dictionary] = {
	"bilardo": {
		"pair": ["yay", "domino"],
		"name": "BİLARDO",
		"text": "Çarpışan düşmanlar 2 kare daha uçar ve +1 ek hasar yer.",
	},
	"makas": {
		"pair": ["kol", "genis"],
		"name": "MAKAS BOĞAZI",
		"text": "Ada kopma sınırı 7 kareye çıkar; kopan her düşman +1 SİL verir.",
	},
	"ucurum": {
		"pair": ["kenar", "atla"],
		"name": "UÇURUM DANSI",
		"text": "Boşluktan atlayınca sıradaki vuruşun +2 hasar ve +1 itme verir.",
	},
	"fabrika": {
		"pair": ["sadaka", "sarj"],
		"name": "ZEMİN FABRİKASI",
		"text": "SİL/kopma ile düşen düşman +1 ek kare verir; Silgi Pili +2 kare büyütür.",
	},
	"zurh": {
		"pair": ["bant", "kopya"],
		"name": "ÇELİK YEDEK",
		"text": "Gölge Kopya 14 kare getirir ve 1 tur kalkan açar.",
	},
	"balyoz": {
		"pair": ["uclu", "yay"],
		"name": "BALYOZ TOKAT",
		"text": "Üçüncü vuruş 3 kare iter ve yanındaki düşmanı da sarsar (1 hasar).",
	},
	"yanki": {
		"pair": ["uclu", "kenar"],
		"name": "KENAR YANKISI",
		"text": "Boşluk kenarında vurunca üçlü sayaç iki adım ilerler.",
	},
	"dolgulu": {
		"pair": ["bant", "sadaka"],
		"name": "YAMA DEPOSU",
		"text": "Her oda başında +2 zemin ve 1 ekstra Geri Dönüşüm karesi doğar.",
	},
}

signal happened(event: StringName, detail: Dictionary)

var on_disk := true
# Kalıcı
var best := 0
var wins := 0
var found: Array[String] = []
var found_syn: Array[String] = []
var starter := ""
var seen: Array[String] = []
# Koşu
var state := "giris"
var room := 0
var cells: Dictionary[Vector2i, bool] = {}
## Özel zemin kareleri: {at: "yay"|"catlak"|"geri"|"sarj"}
var tile_kinds: Dictionary[Vector2i, String] = {}
## Birazdan geri gelecek kareler: {at: kalan tur}
var back: Dictionary[Vector2i, int] = {}
var me := Vector2i.ZERO
var foes: Array[Dictionary] = []
var patches: Array[String] = []
var offer: Array[String] = []
## Oda içi risk-ödül olayı: {"at": Vector2i, "ttl": int} veya boş
var cube: Dictionary = {}
var charge := 1
var rerolls := 0
var turn := 0
var here := 0
var kills := 0
var falls := 0
var cleaves := 0
var cubes_saved := 0
var _next := 1
var _punch := 0
var _wiped := false
var _copied := false
var _jump_buff := false
var _shield_turns := 0
var _in_cleave := false


static func _whole(val: Variant) -> int:
	if val is int:
		return val
	if val is float and is_finite(val) and val >= -2147483648.0 and val <= 2147483647.0:
		return int(val)
	return 0


func has(patch: String) -> bool:
	return patch in patches


func has_syn(id: String) -> bool:
	if not SYNERGIES.has(id):
		return false
	var pair: Array = SYNERGIES[id].pair
	return has(pair[0]) and has(pair[1])


func active_synergies() -> Array[String]:
	var out: Array[String] = []
	for id: String in SYNERGIES:
		if has_syn(id):
			out.append(id)
	return out


func synergy_for_offer(patch_id: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in SYNERGIES:
		var pair: Array = SYNERGIES[id].pair
		if patch_id == pair[0] and has(pair[1]) and not has(pair[0]):
			out.append(id)
		elif patch_id == pair[1] and has(pair[0]) and not has(pair[1]):
			out.append(id)
	return out


func floor_left() -> int:
	return cells.size() + back.size()


func reach() -> int:
	return REACH + (2 if has("kol") else 0)


func most_charge() -> int:
	return 5 if has("sarj") else CHARGE


func cleave_limit() -> int:
	return 7 if has_syn("makas") else CLEAVE_MAX


func tile_kind(at: Vector2i) -> String:
	return tile_kinds.get(at, "")


func start() -> void:
	room = 0
	kills = 0
	falls = 0
	cleaves = 0
	cubes_saved = 0
	rerolls = 0
	turn = 0
	charge = 1
	_punch = 0
	_copied = false
	_jump_buff = false
	_shield_turns = 0
	_in_cleave = false
	patches.clear()
	if starter != "" and starter in found:
		patches.append(starter)
	_open(START + (7 if starter == "dolgu" and has("dolgu") else 0))


# ---------------------------------------------------------------- oda

func _open(count: int) -> void:
	state = "oda"
	cells.clear()
	tile_kinds.clear()
	back.clear()
	foes.clear()
	cube.clear()
	_jump_buff = false
	_shield_turns = 0
	var extra := 2 if has_syn("dolgulu") else 0
	count = clampi(count + extra, 4, WIDE * TALL)
	var seed_at := Vector2i(randi_range(3, 7), randi_range(2, 4))
	cells[seed_at] = true
	# Damla damla büyür: girintili çıkıntılı ama hep tek parça.
	while cells.size() < count:
		var from: Vector2i = cells.keys().pick_random()
		var to: Vector2i = from + WAYS.pick_random()
		if inside(to):
			cells[to] = true
	me = _far_from(seed_at)
	var menu: Array = ["tik", "okcu", "kurt"] if room < 3 else (["tik", "okcu", "kurt", "zip", "itici"] if room < 6 else ["okcu", "kurt", "zip", "itici", "sisko", "sisko"])
	# Her bitirişten sonra odalar biraz daha kalabalık.
	var many := (3 + room * 2 / 3 if room < 6 else 5 + (room - 5) * 2 / 3) + mini(3, wins)
	if room == 0:
		menu = ["tik"]
		many = 2
	if is_boss():
		_spawn("defrag" if room < 6 else "format")
		many = 2 + room / 8
	for i in mini(many, cells.size() / 4):
		_spawn(menu.pick_random())
	_populate_special_tiles()
	_maybe_spawn_cube()
	charge = mini(most_charge(), charge + 1)
	_wiped = false
	here = 0
	_plan()
	happened.emit(&"room", {"room": room})


func _populate_special_tiles() -> void:
	var pool: Array = cells.keys().filter(func(at: Vector2i) -> bool: return at != me and foe_at(at).is_empty())
	pool.shuffle()
	if pool.is_empty():
		return
	var kinds: Array[String] = []
	if room == 0:
		kinds = ["yay", "sarj", "geri"]
	else:
		var n := clampi(3 + room / 2, 3, 7)
		var bag: Array[String] = ["yay", "catlak", "geri", "sarj"]
		for i in n:
			kinds.append(bag[i % bag.size()] if i < 4 else bag.pick_random())
	if has_syn("dolgulu"):
		kinds.append("geri")
	for i in mini(kinds.size(), pool.size()):
		tile_kinds[pool[i]] = kinds[i]


func _maybe_spawn_cube() -> void:
	if room == 0 or is_boss():
		return
	if room % 2 == 0 and randf() > 0.45:
		return
	var far := _distances(me)
	var pool: Array = cells.keys().filter(func(at: Vector2i) -> bool:
		var d := int(far.get(at, 99))
		return at != me and foe_at(at).is_empty() and not tile_kinds.has(at) and d >= 2 and d <= 5)
	if pool.is_empty():
		return
	cube = {"at": pool.pick_random(), "ttl": 4}
	happened.emit(&"cube_spawn", {"at": cube.at, "ttl": cube.ttl})


func is_boss() -> bool:
	return room % 6 == 5


func inside(at: Vector2i) -> bool:
	return at.x >= 0 and at.y >= 0 and at.x < WIDE and at.y < TALL


func _far_from(at: Vector2i) -> Vector2i:
	var far := _distances(at)
	var top := at
	for cell: Vector2i in far:
		if far[cell] > far[top]:
			top = cell
	return top


func _distances(from: Vector2i) -> Dictionary[Vector2i, int]:
	return _distances_on(from, cells)


func _distances_on(from: Vector2i, grid: Dictionary[Vector2i, bool]) -> Dictionary[Vector2i, int]:
	if not grid.has(from):
		return {}
	var result: Dictionary[Vector2i, int] = {from: 0}
	var line: Array[Vector2i] = [from]
	while not line.is_empty():
		var at: Vector2i = line.pop_front()
		for way in WAYS:
			var to := at + way
			if grid.has(to) and not result.has(to):
				result[to] = result[at] + 1
				line.append(to)
	return result


func _islands_outside(origin: Vector2i, grid: Dictionary[Vector2i, bool]) -> Array[Array]:
	var mine := _distances_on(origin, grid)
	var visited: Dictionary[Vector2i, bool] = {}
	var out: Array[Array] = []
	for cell: Vector2i in grid:
		if mine.has(cell) or visited.has(cell):
			continue
		var comp: Array[Vector2i] = []
		var queue: Array[Vector2i] = [cell]
		visited[cell] = true
		while not queue.is_empty():
			var cur: Vector2i = queue.pop_front()
			comp.append(cur)
			for way in WAYS:
				var nxt := cur + way
				if grid.has(nxt) and not mine.has(nxt) and not visited.has(nxt):
					visited[nxt] = true
					queue.append(nxt)
		out.append(comp)
	return out


func _spawn(kind: String) -> Dictionary:
	var far := _distances(me)
	var free: Array = cells.keys().filter(func(at: Vector2i) -> bool: return at != me and foe_at(at).is_empty() and int(far.get(at, 99)) >= 3)
	if free.is_empty():
		return {}
	var foe := {"id": _next, "kind": kind, "at": free.pick_random(), "hp": int(FOES[kind].hp), "aim": [] as Array[Vector2i], "wait": 0, "boss": FOES[kind].has("boss")}
	foe.max = foe.hp
	_next += 1
	foes.append(foe)
	return foe


func foe_at(at: Vector2i) -> Dictionary:
	for foe in foes:
		if foe.at == at:
			return foe
	return {}


# ---------------------------------------------------------------- BOĞAZ KESME (Tectonic Cleave)

## Oyuncudan kopmuş, ana adadan küçük ve <= cleave_limit() olan tüm adaları boşluğa çökertir.
func _cleave(from_wipe := false) -> void:
	if _in_cleave or state != "oda" or not cells.has(me):
		return
	_in_cleave = true
	var mine_size := _distances(me).size()
	var islands := _islands_outside(me, cells)
	var limit := cleave_limit()
	var dropped_cells: Array[Vector2i] = []
	var fell_count := 0
	var boss_hits := 0
	var geri_refund := 0
	for island in islands:
		if island.size() <= limit and island.size() < mine_size:
			for at: Vector2i in island:
				dropped_cells.append(at)
	if not dropped_cells.is_empty():
		for at in dropped_cells:
			var kind := tile_kind(at)
			cells.erase(at)
			tile_kinds.erase(at)
			if not cube.is_empty() and cube.at == at:
				_lose_cube()
			happened.emit(&"drop", {"at": at, "cleave": true})
			if kind == "geri":
				geri_refund += 2
			var foe := foe_at(at)
			if not foe.is_empty():
				if foe.boss:
					boss_hits += 1
					_fall(foe, 5)
				else:
					fell_count += 1
					_fall(foe, 3, true)
		var refund := geri_refund
		if fell_count > 0 or boss_hits > 0:
			cleaves += 1
			refund += fell_count + (1 if fell_count >= 2 else 0) + boss_hits * 2
			if has_syn("fabrika") and fell_count > 0:
				refund += fell_count
			if has_syn("makas") and (fell_count > 0 or boss_hits > 0):
				charge = mini(most_charge(), charge + fell_count + boss_hits)
		if refund > 0:
			grow(refund)
		happened.emit(&"cleave", {
			"cells": dropped_cells,
			"foes": fell_count,
			"bosses": boss_hits,
			"refund": refund,
			"at": dropped_cells[0],
			"from_wipe": from_wipe,
		})
	_in_cleave = false


# ---------------------------------------------------------------- oyuncunun hamlesi

## Yürür ya da önündekine vurur. ZERO: bekler. Hamle sayıldıysa true.
func act(way: Vector2i) -> bool:
	if state != "oda":
		return false
	if way != Vector2i.ZERO:
		var to := me + way
		var foe := foe_at(to)
		if not foe.is_empty():
			_hit(foe, way)
		elif cells.has(to):
			_move_me(to, way, false)
		elif has("atla") and cells.has(to + way) and foe_at(to + way).is_empty():
			_move_me(to + way, way, true)
		else:
			return false
	_end_turn()
	return true


func _move_me(dest: Vector2i, way: Vector2i, jumped: bool) -> void:
	var from := me
	var was_cracked := tile_kind(from) == "catlak"
	me = dest
	if jumped:
		happened.emit(&"jump", {"from": from, "to": me})
		if has_syn("ucurum"):
			_jump_buff = true
			happened.emit(&"tile_fx", {"kind": "ucurum", "at": me, "text": "DANSA HAZIR +2"})
	else:
		happened.emit(&"move", {"from": from, "to": me})
	if was_cracked and cells.has(from):
		_drop(from)
		_cleave(false)
	_on_me_land(way)


func _on_me_land(way: Vector2i) -> void:
	# Veri Küpü toplama
	if not cube.is_empty() and cube.at == me:
		cube.clear()
		cubes_saved += 1
		rerolls += 1
		charge = mini(most_charge(), charge + 1)
		grow(3)
		happened.emit(&"cube_save", {"at": me})
	# Silgi Pili karesi
	if tile_kind(me) == "sarj":
		if charge < most_charge() or has_syn("fabrika"):
			tile_kinds.erase(me)
			charge = mini(most_charge(), charge + 1)
			if has_syn("fabrika"):
				grow(2)
			happened.emit(&"tile_fx", {"kind": "sarj", "at": me, "text": "+1 SİL" + (" +2 KARE" if has_syn("fabrika") else "")})
	# Yaylı kare: 1 kare daha kay (boşluğa düşmez, düşmana çarparsa +1 hasarla iter!)
	if tile_kind(me) == "yay" and way != Vector2i.ZERO:
		var nxt := me + way
		var foe := foe_at(nxt)
		if not foe.is_empty():
			happened.emit(&"tile_fx", {"kind": "yay", "at": me, "text": "YAYLI VURUŞ!"})
			_hit(foe, way, 1)
		elif cells.has(nxt):
			var prev := me
			me = nxt
			happened.emit(&"move", {"from": prev, "to": me, "slide": true})
			happened.emit(&"tile_fx", {"kind": "yay", "at": prev, "text": "ZING!"})
			# Kayılan karede küp veya şarj varsa al
			if not cube.is_empty() and cube.at == me:
				cube.clear()
				cubes_saved += 1
				rerolls += 1
				charge = mini(most_charge(), charge + 1)
				grow(3)
				happened.emit(&"cube_save", {"at": me})
			if tile_kind(me) == "sarj" and (charge < most_charge() or has_syn("fabrika")):
				tile_kinds.erase(me)
				charge = mini(most_charge(), charge + 1)
				if has_syn("fabrika"):
					grow(2)
				happened.emit(&"tile_fx", {"kind": "sarj", "at": me, "text": "+1 SİL"})


func punch(bonus := 0) -> int:
	var hit := 1 + bonus
	var on_edge := WAYS.any(func(way: Vector2i) -> bool: return not cells.has(me + way))
	if has("kenar") and on_edge:
		hit += 1
	if _jump_buff:
		hit += 2
	if has("uclu") and _punch % 3 == 2:
		hit *= 2
	return hit


func _hit(foe: Dictionary, way: Vector2i, bonus := 0) -> void:
	var on_edge := WAYS.any(func(w: Vector2i) -> bool: return not cells.has(me + w))
	var is_third := has("uclu") and _punch % 3 == 2
	var hit := punch(bonus)
	var jump_extra := 1 if _jump_buff else 0
	_jump_buff = false
	_punch += 2 if (has_syn("yanki") and on_edge) else 1
	happened.emit(&"punch", {"at": foe.at, "way": way, "amount": hit, "heavy": is_third})
	_harm(foe, hit)
	# BALYOZ TOKAT sinerjisi: 3. vuruşta yanındaki düşmanlara 1 sarsıntı hasarı
	if is_third and has_syn("balyoz"):
		for side_w in WAYS:
			var side_foe := foe_at(foe.at + side_w)
			if not side_foe.is_empty() and side_foe != foe:
				_harm(side_foe, 1)
	if foe.hp > 0:
		var push_dist := (3 if (is_third and has_syn("balyoz")) else (2 if has("yay") else 1)) + jump_extra
		_push(foe, way, push_dist, 0)


func _harm(foe: Dictionary, amount: int) -> void:
	foe.hp -= amount
	if foe.hp <= 0 and foe in foes:
		var at: Vector2i = foe.at
		foes.erase(foe)
		happened.emit(&"dead", {"at": at, "kind": foe.kind})
		_count_kill()
		if tile_kind(at) == "geri":
			tile_kinds.erase(at)
			grow(2)
			happened.emit(&"tile_fx", {"kind": "geri", "at": at, "text": "+2 ZEMİN"})


func _count_kill() -> void:
	kills += 1
	if has("sarj") and kills % 2 == 0:
		charge = mini(most_charge(), charge + 1)


## Boss itilmez. Boşluğa itilen düşer. Yaylı kareden geçen 1 kare daha uçar.
func _push(foe: Dictionary, way: Vector2i, far: int, depth := 0) -> void:
	if foe.boss or depth > 6 or foe not in foes:
		return
	var steps := far
	var moved := 0
	while steps > 0 and moved < 8 and foe in foes:
		steps -= 1
		moved += 1
		var from: Vector2i = foe.at
		var to: Vector2i = from + way
		var other := foe_at(to)
		if not other.is_empty():
			if has("domino"):
				var extra := 1 if has_syn("bilardo") else 0
				_harm(foe, 1 + extra)
				_harm(other, 1 + extra)
				if other in foes and other.hp > 0:
					_push(other, way, 2 if has_syn("bilardo") else 1, depth + 1)
			return
		if to == me:
			return
		var was_cracked := tile_kind(from) == "catlak"
		foe.at = to
		foe.aim = [] as Array[Vector2i]
		if was_cracked and cells.has(from):
			_drop(from)
			_cleave(false)
		if not cells.has(to):
			_fall(foe)
			return
		if tile_kind(to) == "yay":
			steps += 1
			happened.emit(&"tile_fx", {"kind": "yay", "at": to, "text": "ZING!"})


func _fall(foe: Dictionary, boss_dmg := 3, from_cleave := false) -> void:
	if foe not in foes:
		return
	if foe.boss:
		# Boss düşmez: tutunur, 3 (kopmada 5) can kaybeder, yanına çıkar.
		happened.emit(&"cling", {"at": foe.at, "damage": boss_dmg})
		var free: Array = cells.keys().filter(func(at: Vector2i) -> bool: return at != me and foe_at(at).is_empty())
		if not free.is_empty():
			foe.at = free.pick_random()
			_harm(foe, boss_dmg)
		return
	foes.erase(foe)
	falls += 1
	happened.emit(&"fall", {"at": foe.at, "kind": foe.kind, "cleave": from_cleave})
	_count_kill()
	if has("sadaka"):
		grow(2)


func can_wipe(at: Vector2i) -> bool:
	return state == "oda" and charge > 0 and not _wiped and cells.has(at) and at != me and absi(at.x - me.x) + absi(at.y - me.y) <= reach()


## SİL: tur harcamaz, turda bir kez. Kare kalıcı gider; ada koparsa anında çöker!
func wipe(at: Vector2i) -> bool:
	if not can_wipe(at):
		return false
	_wiped = true
	charge -= 1
	happened.emit(&"wipe", {"at": at})
	var targets: Array[Vector2i] = [at]
	if has("genis"):
		var near: Array = WAYS.map(func(way: Vector2i) -> Vector2i: return at + way).filter(func(to: Vector2i) -> bool: return cells.has(to) and to != me)
		near.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return not foe_at(a).is_empty() and foe_at(b).is_empty())
		if not near.is_empty():
			targets.append(near[0])
	var geri_count := 0
	var direct_falls := 0
	for t in targets:
		if tile_kind(t) == "geri":
			geri_count += 1
		if not foe_at(t).is_empty() and not foe_at(t).boss:
			direct_falls += 1
		_drop(t)
	if geri_count > 0:
		grow(geri_count * 2)
		happened.emit(&"tile_fx", {"kind": "geri", "at": at, "text": "+%d ZEMİN" % (geri_count * 2)})
	if has_syn("fabrika") and direct_falls > 0:
		grow(direct_falls)
	_cleave(true)
	_check()
	return true


func _drop(at: Vector2i) -> void:
	cells.erase(at)
	tile_kinds.erase(at)
	if not cube.is_empty() and cube.at == at:
		_lose_cube()
	happened.emit(&"drop", {"at": at})
	var foe := foe_at(at)
	if not foe.is_empty():
		_fall(foe)


func _lose_cube() -> void:
	if cube.is_empty():
		return
	var at: Vector2i = cube.at
	cube.clear()
	happened.emit(&"cube_lost", {"at": at})


## Darbe: benden en uzak kareler silinir, üstündeki düşman da gider.
func lose(count: int) -> void:
	if _shield_turns > 0:
		happened.emit(&"tile_fx", {"kind": "zurh", "at": me, "text": "KALKAN!"})
		return
	count = maxi(1, count - int(has("bant")))
	happened.emit(&"ouch", {"count": count, "at": me})
	_eat(count)


func _eat(count: int) -> void:
	for i in count:
		if cells.size() <= 1:
			break
		var far := _distances(me)
		var top := me
		var most := -1
		for cell: Vector2i in cells:
			# Kopuk kalan parça en önce gider.
			var away := int(far.get(cell, 99))
			if cell != me and away > most:
				most = away
				top = cell
		_drop(top)
	if cells.size() <= 1:
		if has("kopya") and not _copied:
			_copied = true
			var amount := 14 if has_syn("zurh") else 10
			if has_syn("zurh"):
				_shield_turns = 1
			happened.emit(&"copy", {"amount": amount})
			grow(amount)
		else:
			_over(false)


## Kare geri gelir: odanın kenarından büyür.
func grow(count: int) -> void:
	for i in count:
		var edge: Array[Vector2i] = []
		for cell: Vector2i in cells:
			for way in WAYS:
				if inside(cell + way) and not cells.has(cell + way) and not back.has(cell + way):
					edge.append(cell + way)
		if edge.is_empty():
			return
		var at: Vector2i = edge.pick_random()
		cells[at] = true
		happened.emit(&"grow", {"at": at})


# ---------------------------------------------------------------- TAKTİKSEL ÖNİZLEME (Into the Breach)

## Bir yöne hamle yapıldığında ne olacağını değiştirmeden simüle eder.
func preview_action(way: Vector2i) -> Dictionary:
	if state != "oda" or way == Vector2i.ZERO:
		return {"kind": "none"}
	var to := me + way
	var foe := foe_at(to)
	if not foe.is_empty():
		var dmg := punch()
		var is_third := has("uclu") and _punch % 3 == 2
		var kill := int(foe.hp) <= dmg
		var path: Array[Vector2i] = []
		var will_fall := false
		var domino: Array[Dictionary] = []
		if not kill and not foe.boss:
			var push_dist := (3 if (is_third and has_syn("balyoz")) else (2 if has("yay") else 1)) + (1 if _jump_buff else 0)
			var cur: Vector2i = foe.at
			var steps := push_dist
			var guard := 0
			while steps > 0 and guard < 8:
				steps -= 1
				guard += 1
				var nxt := cur + way
				var other := foe_at(nxt)
				if not other.is_empty() and other != foe:
					if has("domino"):
						var d_extra := 1 if has_syn("bilardo") else 0
						var d_kill := int(other.hp) <= (1 + d_extra)
						var d_dist := 2 if has_syn("bilardo") else 1
						var d_cur: Vector2i = other.at
						var d_fall := false
						if not d_kill and not other.boss:
							for _k in d_dist:
								var d_nxt := d_cur + way
								if d_nxt == me or not foe_at(d_nxt).is_empty():
									break
								d_cur = d_nxt
								if not cells.has(d_cur):
									d_fall = true
									break
						domino.append({"at": other.at, "to": d_cur, "fall": d_fall, "kill": d_kill})
					break
				if nxt == me:
					break
				cur = nxt
				path.append(cur)
				if not cells.has(cur):
					will_fall = true
					break
				if tile_kind(cur) == "yay":
					steps += 1
		return {
			"kind": "punch",
			"target": to,
			"damage": dmg,
			"kill": kill,
			"boss": bool(foe.boss),
			"path": path,
			"fall": will_fall,
			"domino": domino,
		}
	if cells.has(to):
		var dest := to
		var slide := false
		var slide_foe := false
		if tile_kind(to) == "yay":
			var nxt := to + way
			if not foe_at(nxt).is_empty():
				slide_foe = true
			elif cells.has(nxt):
				dest = nxt
				slide = true
		var pickup := ""
		if not cube.is_empty() and (cube.at == to or cube.at == dest):
			pickup = "cube"
		elif tile_kind(dest) == "sarj" and (charge < most_charge() or has_syn("fabrika")):
			pickup = "sarj"
		return {
			"kind": "move",
			"to": dest,
			"slide": slide,
			"slide_foe": slide_foe,
			"danger": danger(dest),
			"pickup": pickup,
			"catlak_drop": tile_kind(me) == "catlak",
		}
	if has("atla") and cells.has(to + way) and foe_at(to + way).is_empty():
		var dest := to + way
		return {
			"kind": "jump",
			"to": dest,
			"danger": danger(dest),
			"buff": has_syn("ucurum"),
		}
	return {"kind": "none"}


## Bir kare SİL ile silinirse hangi karelerin direkt silineceğini ve hangi adanın kopacağını simüle eder.
func preview_wipe(at: Vector2i) -> Dictionary:
	if not can_wipe(at):
		return {"ok": false}
	var direct: Array[Vector2i] = [at]
	if has("genis"):
		var near: Array = WAYS.map(func(way: Vector2i) -> Vector2i: return at + way).filter(func(to: Vector2i) -> bool: return cells.has(to) and to != me)
		near.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return not foe_at(a).is_empty() and foe_at(b).is_empty())
		if not near.is_empty():
			direct.append(near[0])
	var sim_grid: Dictionary[Vector2i, bool] = cells.duplicate()
	for t in direct:
		sim_grid.erase(t)
	var mine_size := _distances_on(me, sim_grid).size()
	var islands := _islands_outside(me, sim_grid)
	var limit := cleave_limit()
	var cleaved: Array[Vector2i] = []
	for island in islands:
		if island.size() <= limit and island.size() < mine_size:
			for c: Vector2i in island:
				cleaved.append(c)
	var all_gone: Array[Vector2i] = []
	all_gone.append_array(direct)
	all_gone.append_array(cleaved)
	var fall_list: Array[Vector2i] = []
	var boss_list: Array[Vector2i] = []
	var geri_bonus := 0
	for c in all_gone:
		if tile_kind(c) == "geri":
			geri_bonus += 2
		var foe := foe_at(c)
		if not foe.is_empty():
			if foe.boss:
				boss_list.append(c)
			else:
				fall_list.append(c)
	if not cleaved.is_empty():
		var c_foes := 0
		var c_boss := 0
		for c in cleaved:
			var f := foe_at(c)
			if not f.is_empty():
				if f.boss:
					c_boss += 1
				else:
					c_foes += 1
		if c_foes > 0 or c_boss > 0:
			geri_bonus += c_foes + (1 if c_foes >= 2 else 0) + c_boss * 2
	if has("sadaka"):
		geri_bonus += fall_list.size() * 2
	return {
		"ok": true,
		"direct": direct,
		"cleave": cleaved,
		"falls": fall_list,
		"boss_hits": boss_list,
		"geri_bonus": geri_bonus,
	}


# ---------------------------------------------------------------- düşmanın turu

func _end_turn() -> void:
	turn += 1
	here += 1
	_wiped = false
	if _shield_turns > 0:
		_shield_turns -= 1
	for at: Vector2i in back.keys():
		back[at] -= 1
		if back[at] <= 0:
			back.erase(at)
			cells[at] = true
			happened.emit(&"grow", {"at": at})
	if _check():
		return
	for foe: Dictionary in foes.duplicate():
		if foe in foes and state == "oda":
			_foe_turn(foe)
	if state == "oda" and not cube.is_empty():
		cube.ttl -= 1
		if int(cube.ttl) <= 0:
			_lose_cube()
	if state == "oda" and here >= HUNGER and (here - HUNGER) % 2 == 0:
		happened.emit(&"hungry", {"first": here == HUNGER})
		_eat(1)
	if state == "oda" and not _check():
		_plan()


func _foe_turn(foe: Dictionary) -> void:
	if not foe.aim.is_empty():
		_strike(foe)
		return
	foe.wait += 1
	if foe.kind == "sisko" and foe.wait % 2 == 1 or foe.boss and foe.wait % 2 == 1 or foe.kind == "zip":
		return
	_step(foe)


func _strike(foe: Dictionary) -> void:
	var aim: Array[Vector2i] = foe.aim
	foe.aim = [] as Array[Vector2i]
	var hit := me in aim
	happened.emit(&"strike", {"kind": foe.kind, "at": foe.at, "cells": aim, "hit": hit})
	if not cube.is_empty() and cube.at in aim and foe.kind in ["okcu", "sisko", "defrag", "format"]:
		_lose_cube()
	match foe.kind:
		"tik", "kurt":
			if hit:
				lose(1)
		"itici":
			if hit:
				var way := Vector2i(signi(me.x - foe.at.x), signi(me.y - foe.at.y))
				var slammed := false
				for _i in 2:
					var nxt := me + way
					if not cells.has(nxt):
						slammed = true
						break
					if not foe_at(nxt).is_empty():
						slammed = true
						break
					var prev := me
					me = nxt
					happened.emit(&"move", {"from": prev, "to": me, "slide": true})
					if tile_kind(prev) == "catlak" and cells.has(prev):
						_drop(prev)
						_cleave(false)
				lose(2 if slammed else 1)
		"okcu":
			# Reklam arkadaşını da vurur.
			for other: Dictionary in foes.duplicate():
				if other != foe and other.at in aim:
					_harm(other, 1)
			if hit:
				lose(2)
		"sisko":
			if hit:
				lose(3)
		"zip":
			var to := aim[0]
			if to == me:
				lose(2)
			elif not cells.has(to):
				foe.at = to
				_fall(foe)
			elif foe_at(to).is_empty():
				var prev: Vector2i = foe.at
				foe.at = to
				if tile_kind(prev) == "catlak" and cells.has(prev):
					_drop(prev)
					_cleave(false)
		"defrag", "format":
			for at in aim:
				if cells.has(at) and at != me and at != foe.at:
					cells.erase(at)
					tile_kinds.erase(at)
					back[at] = 3
					happened.emit(&"drop", {"at": at})
					var other := foe_at(at)
					if not other.is_empty():
						_fall(other)
			if hit:
				lose(3)
			if foe.kind == "format" and foe in foes and foes.size() < 4 and state == "oda":
				_spawn(["tik", "zip"].pick_random())


func _step(foe: Dictionary) -> void:
	var far := _distances(me)
	var to: Vector2i = foe.at
	for way in WAYS:
		var at: Vector2i = foe.at + way
		if cells.has(at) and at != me and foe_at(at).is_empty() and int(far.get(at, 99)) < int(far.get(to, 99)):
			to = at
	if to == foe.at:
		return
	var from: Vector2i = foe.at
	var was_cracked := tile_kind(from) == "catlak"
	foe.at = to
	if foe.kind == "kurt" and floor_left() > 6:
		cells.erase(from)
		tile_kinds.erase(from)
		happened.emit(&"drop", {"at": from})
		_cleave(false)
	elif was_cracked and cells.has(from):
		_drop(from)
		_cleave(false)


# Her düşman bir sonraki turda nereye vuracağını şimdiden gösterir.
func _plan() -> void:
	for foe in foes:
		if not foe.aim.is_empty():
			continue
		var gap: Vector2i = me - foe.at
		var near := absi(gap.x) + absi(gap.y) == 1
		var aim: Array[Vector2i] = []
		match foe.kind:
			"tik", "kurt", "itici":
				if near:
					aim = [me]
			"okcu":
				if gap.x == 0 or gap.y == 0:
					var way := Vector2i(signi(gap.x), signi(gap.y))
					var at: Vector2i = foe.at + way
					while inside(at):
						aim.append(at)
						at += way
			"sisko":
				if maxi(absi(gap.x), absi(gap.y)) <= 1:
					for dx in range(-1, 2):
						for dy in range(-1, 2):
							if dx != 0 or dy != 0:
								aim.append(foe.at + Vector2i(dx, dy))
			"zip":
				if absi(gap.x) + absi(gap.y) <= 4:
					aim = [me]
				else:
					aim = [foe.at + Vector2i(signi(gap.x) * mini(2, absi(gap.x)), signi(gap.y) * mini(1, absi(gap.y)))]
			"defrag", "format":
				if int(foe.wait) % 2 == 1 or absi(gap.x) + absi(gap.y) <= 2:
					var row := randf() < 0.5
					for i in WIDE if row else TALL:
						aim.append(Vector2i(i, me.y) if row else Vector2i(me.x, i))
					if foe.kind == "format":
						for i in TALL if row else WIDE:
							var at := Vector2i(foe.at.x, i) if row else Vector2i(i, foe.at.y)
							if at not in aim:
								aim.append(at)
		foe.aim = aim


func danger(at: Vector2i) -> int:
	var sum := 0
	for foe in foes:
		if at in foe.aim:
			sum += {"okcu": 2, "itici": 2, "sisko": 3, "defrag": 3, "format": 3}.get(foe.kind, 1)
	return sum


func _check() -> bool:
	if state != "oda":
		return true
	if not foes.is_empty():
		return false
	for at: Vector2i in back:
		cells[at] = true
	back.clear()
	cube.clear()
	best = maxi(best, room + 1)
	if room + 1 >= ROOMS:
		_over(true)
		return true
	state = "yama"
	_roll_offer()
	happened.emit(&"clear", {"room": room})
	store()
	return true


func _roll_offer() -> void:
	var pool: Array = PATCHES.keys().filter(func(id: String) -> bool: return id == "dolgu" or not has(id))
	pool.shuffle()
	offer.assign(pool.slice(0, 3))


func reroll_offer() -> bool:
	if state != "yama" or rerolls <= 0:
		return false
	rerolls -= 1
	_roll_offer()
	happened.emit(&"reroll", {})
	return true


func pick(patch: String) -> void:
	if state != "yama" or patch not in offer:
		return
	var newly_unlocked := synergy_for_offer(patch)
	if patch not in found:
		found.append(patch)
	if patch != "dolgu":
		patches.append(patch)
	for syn_id in newly_unlocked:
		if syn_id not in found_syn:
			found_syn.append(syn_id)
		happened.emit(&"synergy", {"id": syn_id, "name": SYNERGIES[syn_id].name})
	room += 1
	# Oda biterken biraz zemin gelir: Boss'tan sonra daha çok.
	_open(floor_left() + (5 if room % 6 == 0 else 0) + (7 if patch == "dolgu" else 0))


func _over(won: bool) -> void:
	state = "son"
	wins += int(won)
	happened.emit(&"over", {"won": won})
	store()


# ---------------------------------------------------------------- kayıt

func store() -> void:
	if not on_disk:
		return
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({
			"best": best,
			"wins": wins,
			"found": found,
			"found_syn": found_syn,
			"starter": starter,
			"seen": seen,
		}))


func restore() -> void:
	if not on_disk or not FileAccess.file_exists(SAVE):
		return
	var raw := FileAccess.get_file_as_string(SAVE)
	if raw.strip_edges().is_empty():
		return
	var data: Variant = JSON.parse_string(raw)
	if not data is Dictionary:
		return
	best = clampi(_whole(data.get("best")), 0, ROOMS)
	wins = maxi(0, _whole(data.get("wins")))
	found.clear()
	found_syn.clear()
	seen.clear()
	if data.get("found") is Array:
		for id: Variant in data.found:
			if id is String and PATCHES.has(id) and id not in found:
				found.append(id)
	if data.get("found_syn") is Array:
		for id: Variant in data.found_syn:
			if id is String and SYNERGIES.has(id) and id not in found_syn:
				found_syn.append(id)
	if data.get("seen") is Array:
		for id: Variant in data.seen:
			if id is String and id not in seen:
				seen.append(id)
	starter = str(data.get("starter", ""))
	if starter not in found:
		starter = ""


# ---------------------------------------------------------------- robot

## Akıllı oyuncu: boğaz kesme fırsatlarını görür, özel kareleri ve Veri Küpünü değerlendirir, sinerji seçer.
func bot() -> void:
	match state:
		"giris", "son":
			starter = found.pick_random() if not found.is_empty() else ""
			start()
		"yama":
			var best_id: String = offer[0]
			var best_sc := -INF
			for id in offer:
				var sc := randf() * 0.4
				if not synergy_for_offer(id).is_empty():
					sc += 4.0
				if id == "dolgu" and floor_left() < 16:
					sc += 5.0
				elif id in ["bant", "sadaka", "yay", "domino", "kol", "genis"]:
					sc += 1.5
				if sc > best_sc:
					best_sc = sc
					best_id = id
			pick(best_id)
		"oda":
			# 1) SİL / BOĞAZ KESME değerlendirmesi
			if charge > 0 and not _wiped and floor_left() > 7:
				var best_w := Vector2i(-1, -1)
				var best_w_sc := 1.8
				for at: Vector2i in cells:
					if not can_wipe(at):
						continue
					var pw := preview_wipe(at)
					var f_cnt: int = pw.falls.size()
					var b_cnt: int = pw.boss_hits.size()
					var lost: int = pw.direct.size() + pw.cleave.size() - int(pw.geri_bonus)
					if f_cnt == 0 and b_cnt == 0:
						continue
					var sc := f_cnt * 2.6 + b_cnt * 3.4 - maxf(0.0, float(lost)) * 0.45
					if not pw.cleave.is_empty() and (f_cnt + b_cnt) >= 1:
						sc += 1.5
					if f_cnt == 1 and b_cnt == 0 and foes.size() == 1:
						var f := foe_at(pw.falls[0])
						if not f.is_empty() and int(f.hp) <= 1:
							sc -= 2.0
					if sc > best_w_sc:
						best_w_sc = sc
						best_w = at
				if best_w.x >= 0:
					wipe(best_w)
					if state != "oda":
						return
			# 2) Yürüme / Vurma / Zıplama değerlendirmesi
			var top := -INF
			var go := Vector2i.ZERO
			for way: Vector2i in WAYS + ([Vector2i.ZERO] as Array[Vector2i]):
				var score := randf() * 0.25
				if way == Vector2i.ZERO:
					score -= 2.4 * danger(me) + 0.6
				else:
					var pv := preview_action(way)
					if pv.kind == "none":
						continue
					if pv.kind == "punch":
						var sure: bool = pv.kill or pv.fall
						score += (5.6 if sure else 2.6)
						score += pv.domino.size() * 1.8
						score -= 2.2 * danger(me)
						if sure and foes.size() == 1:
							score += 2.2 * danger(me)
					else:
						var dest: Vector2i = pv.to
						score -= 2.4 * danger(dest)
						if pv.get("pickup", "") == "cube":
							score += 3.6
						elif pv.get("pickup", "") == "sarj":
							score += 2.0
						if pv.get("slide_foe", false):
							score += 3.0
						if not cube.is_empty():
							var d_cube := absi(cube.at.x - dest.x) + absi(cube.at.y - dest.y)
							score -= 0.18 * d_cube
						var close := 99
						for other in foes:
							close = mini(close, absi(other.at.x - dest.x) + absi(other.at.y - dest.y))
						score -= 0.28 * close
				if score > top:
					top = score
					go = way
			act(go)
