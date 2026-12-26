class_name TdProgress
extends RefCounted
## World 2'nin turlar arası ilerlemesi: Hurda, Çip, alınan kartlar, temizlenen diyarlar.
## Kendi dosyasındadır, ana kayda dokunmaz. GameManager.reset_save() bu dosyayı da siler.

const PATH := "user://sloppy_world2.json"
const ROOT := "res://resources/td/"

static var _pools: Dictionary[String, Array] = {}

var scrap := 0.0
var chips := 0
var levels: Dictionary[String, int] = {}
## Kaç diyar temizlendi; sıradaki de açıktır.
var cleared := 0
var runs := 0
var kills := 0
## Turda geçen toplam saniye.
var seconds := 0.0
## Ağaçta seçili diyar.
var board := 0
## Fazla mesaide ulaşılan en uzak dalga.
var best_overtime := 0
## Kurulan en yüksek kule (kat) ve tek prompt'un gördüğü en büyük şarj.
var tallest := 0
var peak := 0.0
## Daha önce görülen sloplar (ipucu bir kez yazılır).
var met: Array[String] = []
## Bulunan denk katlar: "alt+üst".
var combos: Array[String] = []
## Bulunan tepkimeler ve kaynaşmalar (TdSpells).
var recipes: Array[String] = []
## Görülen evrimler: "dayi:2".
var evos: Array[String] = []
## Son görülen diyar olayları, en yenisi sonda: aynı olay art arda gelmesin (TdEvents.pick).
var events: Array[String] = []
## Denetim aracı diske yazmaz.
var on_disk := true

var _sum: Dictionary[String, float] = {}
var _product: Dictionary[String, float] = {}
var _spell := 1.0


# ---------------------------------------------------------------- veri

## floors, enemies, boards, events ya da cards klasöründeki kayıtlar, dosya adı sırasıyla.
static func pool(folder: String) -> Array:
	if not _pools.has(folder):
		var found := []
		var files := Array(ResourceLoader.list_directory(ROOT + folder))
		files.sort()
		for file: String in files:
			if file.ends_with(".tres"):
				found.append(load(ROOT + folder + "/" + file))
		_pools[folder] = found
	return _pools[folder]


static func enemy(id: String) -> TdEnemyData:
	for item: TdEnemyData in pool("enemies"):
		if item.id == id:
			return item
	return null


## Kat verisi; o adla kat yoksa null.
static func floor_of(id: String) -> TdFloorData:
	for item: TdFloorData in pool("floors"):
		if item.id == id:
			return item
	return null


## Bu iki kat denk düşüyorsa ikilinin verisi, yoksa null.
static func combo(below: String, above: String) -> TdComboData:
	for item: TdComboData in pool("combos"):
		if item.below == below and item.above == above:
			return item
	return null


## Bulunabilecek bütün tarifler: tepkimeler, sonra kaynaşma katları.
static func recipe_ids() -> Array[String]:
	var ids: Array[String] = ["carpti", "dondu", "catladi", "buhar", "zehir", "pil", "bulasti"]
	for item: TdFloorData in pool("floors"):
		if item.is_fused():
			ids.append(item.id)
	return ids


## Bütün evrimler: "dayi:2", "dayi:3"...
static func evo_ids() -> Array[String]:
	var ids: Array[String] = []
	for item: TdFloorData in pool("floors"):
		for stage in item.evo_titles.size():
			ids.append("%s:%d" % [item.id, stage + 2])
	return ids


static func card(id: String) -> UpgradeData:
	for item: UpgradeData in pool("cards"):
		if item.id == id:
			return item
	return null


## 1234 -> 1.2K
static func short(value: float) -> String:
	const UNITS := ["", "K", "M", "B", "T"]
	var unit := 0
	while value >= 1000.0 and unit < UNITS.size() - 1:
		value /= 1000.0
		unit += 1
	return str(floori(value)) if unit == 0 else ("%.1f%s" if value < 100.0 else "%.0f%s") % [value, UNITS[unit]]


# ---------------------------------------------------------------- kayıt

static func load_or_new() -> TdProgress:
	var result := TdProgress.new()
	if not FileAccess.file_exists(PATH):
		return result
	var state: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not state is Dictionary:
		push_warning("World 2 kaydı okunamadı, sıfırdan başlanıyor.")
		return result
	result.restore(state)
	return result


func restore(state: Dictionary) -> void:
	scrap = maxf(0.0, _number(state, "scrap"))
	chips = maxi(0, int(_number(state, "chips")))
	cleared = clampi(int(_number(state, "cleared")), 0, pool("boards").size())
	runs = maxi(0, int(_number(state, "runs")))
	kills = maxi(0, int(_number(state, "kills")))
	seconds = maxf(0.0, _number(state, "seconds"))
	best_overtime = maxi(0, int(_number(state, "best_overtime")))
	board = clampi(int(_number(state, "board")), 0, last_board())
	levels.clear()
	var saved: Variant = state.get("levels")
	if saved is Dictionary:
		for item: UpgradeData in pool("cards"):
			var level := clampi(int(_number(saved, item.id)), 0, item.max_level)
			if level > 0:
				levels[item.id] = level
	tallest = maxi(0, int(_number(state, "tallest")))
	peak = maxf(0.0, _number(state, "peak"))
	met.clear()
	var seen: Variant = state.get("met")
	if seen is Array:
		for id: Variant in seen:
			met.append(str(id))
	combos.clear()
	var paired: Variant = state.get("combos")
	if paired is Array:
		for id: Variant in paired:
			var ids := str(id).split("+")
			if ids.size() == 2 and combo(ids[0], ids[1]) != null and str(id) not in combos:
				combos.append(str(id))
	recipes.clear()
	var brewed: Variant = state.get("recipes")
	if brewed is Array:
		for id: Variant in brewed:
			if str(id) in recipe_ids() and str(id) not in recipes:
				recipes.append(str(id))
	evos.clear()
	var grown: Variant = state.get("evos")
	if grown is Array:
		for id: Variant in grown:
			if str(id) in evo_ids() and str(id) not in evos:
				evos.append(str(id))
	events.clear()
	var played: Variant = state.get("events")
	if played is Array:
		for id: Variant in played:
			if TdEvents.KINDS.has(str(id)):
				remember(str(id))
	recount()


static func _number(state: Dictionary, key: String) -> float:
	var value: Variant = state.get(key, 0.0)
	return float(value) if (value is float or value is int) and is_finite(value) else 0.0


func save() -> void:
	if not on_disk:
		return
	var file := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if file == null:
		push_warning("World 2 kaydı yazılamadı.")
		return
	file.store_string(JSON.stringify({"scrap": scrap, "chips": chips, "levels": levels, "cleared": cleared, "runs": runs, "kills": kills,
		"seconds": seconds, "board": board, "best_overtime": best_overtime, "tallest": tallest, "peak": peak, "met": met, "combos": combos, "recipes": recipes, "evos": evos, "events": events}))
	file.close()
	if DirAccess.rename_absolute(PATH + ".tmp", PATH) != OK:
		push_warning("World 2 kaydı yazılamadı.")


## Görülen olayı sona yazar.
func remember(id: String) -> void:
	events.erase(id)
	events.append(id)


# ---------------------------------------------------------------- diyarlar

## Girilebilen son diyar. Hepsi bitince sonuncudan sonra "Fazla Mesai" açılır.
func last_board() -> int:
	return cleared


func is_overtime(index: int) -> bool:
	return index >= pool("boards").size()


static func board_data(index: int) -> TdBoardData:
	return pool("boards")[mini(index, pool("boards").size() - 1)]


# ---------------------------------------------------------------- kartlar

func level_of(id: String) -> int:
	return levels.get(id, 0)


func is_open(item: UpgradeData) -> bool:
	return cleared >= item.min_prestige and (item.parent_id.is_empty() or level_of(item.parent_id) > 0)


func cost(item: UpgradeData) -> float:
	return floorf(item.base_cost * pow(item.cost_multiplier, level_of(item.id)))


func can_afford(item: UpgradeData) -> bool:
	return cost(item) <= (float(chips) if item.currency_type == "core" else scrap)


func can_buy(item: UpgradeData) -> bool:
	return level_of(item.id) < item.max_level and is_open(item) and can_afford(item)


func buy(item: UpgradeData) -> bool:
	if not can_buy(item):
		return false
	if item.currency_type == "core":
		chips -= int(cost(item))
	else:
		scrap -= cost(item)
	levels[item.id] = level_of(item.id) + 1
	recount()
	save()
	return true


## Aynı etkinin toplamı.
func total(effect: String) -> float:
	return _sum.get(effect, 0.0)


## Aynı etkinin çarpımı: kart başına (1 + seviye x değer).
func mult(effect: String) -> float:
	return _product.get(effect, 1.0)


## Büyü katlarının kendi güç kartı yoktur: oyuncunun en çok güçlendirdiği katın payını alırlar, ileri diyarda da işe yararlar.
func spell_mult() -> float:
	return _spell


func has(id: String) -> bool:
	return level_of(id) > 0


func recount() -> void:
	_sum.clear()
	_product.clear()
	for item: UpgradeData in pool("cards"):
		var gain := level_of(item.id) * item.effect_value
		if gain > 0.0:
			_sum[item.effect_type] = total(item.effect_type) + gain
			_product[item.effect_type] = mult(item.effect_type) * (1.0 + gain)
	_spell = 1.0
	for effect in _product:
		if effect.begins_with("hasar_"):
			_spell = maxf(_spell, _product[effect])
