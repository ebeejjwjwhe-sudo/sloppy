class_name W3Progress
extends RefCounted
## World 3'ün kalıcı ilerlemesi ve bütün para hesabı. Kendi dosyasındadır, ana kayda dokunmaz.
## Oyun ve denetim robotu aynı işlevleri kullanır.

const PATH := "user://sloppy_world3.json"
const ROOT := "res://resources/w3/"
## Para sayısı = oda sayısı (resources/w3/rooms).
const COINS := 19
## Parkur katının sırası; parkurların parası oradadır.
const PARKUR := 1
## Parkur verisindeki tur değerleri bu payla ödenir (katların para dengesi).
const LAP_SHARE := 0.47
## Kaydın biçimi. Eski (odada av kesilen) kayıtların ilerlemesi bu düzene taşınamaz; dolap, Baki ve hatıra taşınır.
const VERSION := 2
const OLD_COPY := "user://sloppy_world3_eski.json"
## Biten her iş, defterden üç karttan birini bedava seçtirir.
const OFFER := 3
## Bir katta varılan en ileri vardiyanın o kattaki kalıcı payı ve en çok kaç vardiya sayıldığı (w3_vardiya.gd).
const SHIFT_GAIN := 0.03
const SHIFT_MOST := 10
## Bu vardiyalara ilk varışta bir defter kartı daha.
const SHIFT_CARDS: Array[int] = [3, 6]
const MOST_PUPS := 8
## Hatch: son basamağın indiği yer (Boss odasının kapağı).
const HATCH_Y := 930.0
const HATCH_COST := 600.0
## İlk kuyunun oda sayısı. Bunların altında Boss kapağı vardır; sonraki odalar arenanın altındaki ikinci kuyudadır.
const HATCH_ROOMS := 4
## Geçiş fişinde yolu açan iş sayısı; her katın altında da bu kadar basamak vardır.
const NEED := 5
## Biten iş, sıradaki kapının bu kadarını öder.
const JOB_SHARE := 0.06
## Fişten önceki kayıtların kat hedefleri (yalnız eski kaydı çevirmek için).
const OLD_GOALS: Array[float] = [125.0, 4.0, 560.0, 700.0, 1400.0, 420.0, 90.0, 900.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0]
## Bulunan karışımın payı: ilk MIX_FULL tanesi tam, sonrakiler MIX_REST kadar sayılır (karışım sayısı arttıkça ekonomi şişmesin).
const MIX_FULL := 28
const MIX_REST := 0.4
## Boss ödülü: YÖNETİCİ İZNİ.
const ADMIN_GAIN := 2.0
## İlk Boss'tan sonrakiler: hangi odanın içinde (sıra), kaç çarpan verir. Odanın fişi (5 iş) yolu açınca belirir. Dövüş: scripts/w3/kat/w3_kat_<id>.gd (W3KatBoss).
const SOZLUK := preload("res://scripts/w3/kat/w3_duzelt_sozluk.gd")
const ISLEM := preload("res://scripts/w3/kat/w3_acik_islem.gd")
const DEEP: Array[Dictionary] = [
	{"id": "basyapit", "room": 6, "gain": 1.5},
	{"id": "duzelt", "room": 10, "gain": 1.5},
	{"id": "acik", "room": 14, "gain": 1.5},
	{"id": "kus", "room": 18, "gain": 1.5},
]

static var _rooms: Array[W3RoomData] = []
static var _pists: Array[W3RoomData] = []
static var _cards: Array[UpgradeData] = []

var wallet: Array[float] = []
var earned: Array[float] = []
## Dizilen toplam basamak.
var steps := 0
## Kaç oda açık (ilki baştan açıktır) ve sıradaki kapıya ödenen.
var opened := 1
var door_paid := 0.0
var hatch_open := false
## "kat:geliştirme" -> seviye
var boards: Dictionary[String, int] = {}
var pups: Array[int] = []
var levels: Dictionary[String, int] = {}
## Harcanan defter hakkı ve masada bekleyen üç kart (kapatıp açınca değişmesin diye kaydedilir).
var picked := 0
var offered: Array[String] = []
## oda -> o katta en son seçilen kural kartı
var pastes: Dictionary[String, String] = {}
## Vardiyalarda üstüne eklenen kurallar; kattan çıkınca silinir, kaydedilmez.
var stack: Dictionary[String, Array] = {}
## kat -> varılan en ileri vardiya
var rekor: Dictionary[String, int] = {}
## Bulunan karışımlar: "oda+kural"
var found: Array[String] = []
## Katta görülen iş (ucubeler buna bakar), bulunan şeyler ("kat:kim" -> adet), bulunan kombolar ("kat:kombo", "kat:baki:form").
var feats: Dictionary[String, float] = {}
## Geçiş fişi: "kat:iş" -> sayaç (işler W3Kat JOBS'tadır).
var jobs: Dictionary[String, float] = {}
## Katın saatli işlerinde saniyede kazanılan, keşif ve iş ödülü hariç (W3Vardiya MESAİ hedefini buna göre kurar).
var pace: Dictionary[String, float] = {}
## Coşkusu görülen katlar (w3_cosku.gd).
var wild: Array[String] = []
## Bu oturumda hangi olay kaç kez görüldü ("kat:olay"); kaydedilmez, yalnız çeşit içindir.
var shown: Dictionary[String, int] = {}
var dex: Dictionary[String, int] = {}
## Piyango tahtası: [x, y, çivi, seviye, evrimli] satırları (w3_kat_piyango.gd okur ve denetler).
var tahta: Array = []
## Büfenin mutfak hattı: beş yer, [alet, seviye, tabak, evrimli, ters] ya da [] (w3_bufe_hat.gd okur ve denetler).
var mutfak: Array = []
## Poligonun kılıfı: üç yer, [silah, seviye, vuruş, evrimli] ya da []; sonda [eldeki, görülen dolap seviyesi, bekleyen balon] (w3_poligon_dolap.gd okur ve denetler).
var silahlik: Array = []
## Etiket Sökme'nin rulo rafı: [rulo, seviye, yuttuğu etiket, evrimli] (w3_etiket_rulo.gd okur ve denetler).
var rulo: Array = []
## Beyan Esastır'ın kaşe takımı: deneyim, birikim, hazır kaynaşma, alttaki iz, duvardaki emsal (w3_beyan_kase.gd pack/unpack).
var kase: Dictionary = {}
## Akordiyon Asfalt'ın yolu: renklerin deneyimi, kaynaşmalar, turda kalan kasisler (w3_asfalt_yol.gd pack/unpack).
var asfalt: Dictionary = {}
## Hece Haczi'nin ağzı: açılan kelimeler, deneyim, bekleyen kaynaşma (w3_hece_agiz.gd pack/unpack).
var agiz: Dictionary = {}
## Buldok Güllesi'nin tasması: takılı uzuvlar, deneyim, direklerdeki kulübeler (w3_gulle_tasma.gd pack/unpack).
var tasma: Dictionary = {}
## Üst Üste'nin masası: pencerelerin deneyimi, yapışan çiftler (w3_ust_masa.gd pack/unpack).
var pencere: Dictionary = {}
## Çift Tık Ameliyatı: organların deneyimi, masadaki hemşireler (w3_ameliyat_organ.gd pack/unpack).
var nakil: Dictionary = {}
## Sen Bak Ben Korkayım: huyların deneyimi, binadaki kameralar (w3_korku_huy.gd pack/unpack).
var kamera: Dictionary = {}
## Kırık Dökük Nakliyat: organların deneyimi, sökülmeyen demirbaşlar (w3_nakliyat_parca.gd pack/unpack).
var yuk: Dictionary = {}
## Bizim Kale Kaçtı: huyların deneyimi, transferler, kazanılan maç (w3_kale_kadro.gd pack/unpack).
var fikstur: Dictionary = {}
## Altı Parmak Serbest: huyların deneyimi, ortaklar, devrilen şampiyon (w3_gures_ekip.gd pack/unpack).
var ring: Dictionary = {}
## Müze Hırsızı: eser cinslerinin deneyimi, sergide kalanlar, kaçırılan baş eser (w3_muze_depo.gd pack/unpack).
var sergi: Dictionary = {}
var combos: Array[String] = []
## Parkurlar: bitirilen tur, en iyi süre, o turun kaydı, bulunan gizli altın.
var laps: Array[int] = []
var best: Array[float] = []
var tapes: Array[Array] = []
var golds: Array[bool] = []
## Parkura cepte götürülen .dll'ler.
var pocket: Array[String] = []
var boss_wins := 0
## Derindeki Boss'lar kaç kez yenildi: {id: sayı}
var deep_wins := {}
## OTOMATİK DÜZELTME'de bulunan kelimeler (w3_duzelt_sozluk.gd); çoğaldıkça o Boss'ta kalp verir.
var sozcuk: Array[String] = []
## HEP AÇIK'ta bulunan birleşik işlemler (w3_acik_islem.gd PAIRS); çoğaldıkça o Boss'ta kalp verir.
var islem: Array[String] = []
## BAŞYAPIT'tan sonra oyuncunun attığı imza: her çizgi [x, y, x, y...], ortası sıfırda, en çok 1 birim.
var imza: Array = []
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
		pups.append(0)
	for i in W3Tracks.LIST.size():
		best.append(0.0)
		laps.append(0)
		golds.append(false)
		tapes.append([])


# ---------------------------------------------------------------- veri

static func rooms() -> Array[W3RoomData]:
	if _rooms.is_empty():
		for item: Resource in _load_all("rooms"):
			_rooms.append(item as W3RoomData)
	return _rooms


## Parkurların yeri ve rengi (sıra W3Tracks.LIST ile aynı).
static func pists() -> Array[W3RoomData]:
	if _pists.is_empty():
		for item: Resource in _load_all("pists"):
			_pists.append(item as W3RoomData)
	return _pists


static func cards() -> Array[UpgradeData]:
	if _cards.is_empty():
		for item: Resource in _load_all("cards"):
			_cards.append(item as UpgradeData)
	return _cards


static func _load_all(folder: String) -> Array[Resource]:
	var result: Array[Resource] = []
	var files := Array(ResourceLoader.list_directory(ROOT + folder))
	files.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)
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
	if not state.is_empty() and int(_number(state, "v")) < VERSION:
		if on_disk and FileAccess.file_exists(PATH) and not FileAccess.file_exists(OLD_COPY):
			DirAccess.copy_absolute(PATH, OLD_COPY)
		var kept := {"v": VERSION}
		for key: String in ["skin", "trail", "met_baki", "form", "memories"]:
			if state.has(key):
				kept[key] = state[key]
		state = kept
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
	deep_wins.clear()
	var deep := _table(state, "deep_wins")
	for item in DEEP:
		var times := int(_clean(deep.get(item.id, 0)))
		if times > 0:
			deep_wins[item.id] = times
	sozcuk.clear()
	for word: Variant in _list(state, "sozcuk"):
		if word is String and SOZLUK.WORDS.has(word) and word not in sozcuk:
			sozcuk.append(word)
	islem.clear()
	for key: Variant in _list(state, "islem"):
		if key is String and ISLEM.PAIRS.has(key) and key not in islem:
			islem.append(key)
	imza.clear()
	for line: Variant in _list(state, "imza").slice(0, 6):
		if line is Array and line.size() >= 4:
			imza.append(line.slice(0, 64 if line.size() >= 64 else line.size() / 2 * 2).map(func(value: Variant) -> float: return clampf(_clean(value), -1.0, 1.0) if value is float or value is int else 0.0))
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
	feats.clear()
	dex.clear()
	combos.clear()
	var done := _table(state, "feats")
	var book := _table(state, "dex")
	for data in rooms():
		for item: Dictionary in W3Kats.fact(data.id, "BOARD"):
			var level := clampi(int(_number(panel, data.id + ":" + item.id)), 0, int(item.most))
			if level > 0:
				boards[data.id + ":" + item.id] = level
		feats[data.id] = maxf(0.0, _number(done, data.id))
		for item: Dictionary in W3Kats.fact(data.id, "DEX"):
			var count := int(_number(book, data.id + ":" + item.id))
			if count > 0:
				dex[data.id + ":" + item.id] = count
	tahta = _list(state, "tahta").duplicate(true)
	mutfak = _list(state, "mutfak").duplicate(true)
	silahlik = _list(state, "silahlik").duplicate(true)
	rulo = _list(state, "rulo").duplicate(true)
	kase = _table(state, "kase").duplicate(true)
	asfalt = _table(state, "asfalt").duplicate(true)
	agiz = _table(state, "agiz").duplicate(true)
	tasma = _table(state, "tasma").duplicate(true)
	pencere = _table(state, "pencere").duplicate(true)
	nakil = _table(state, "nakil").duplicate(true)
	kamera = _table(state, "kamera").duplicate(true)
	yuk = _table(state, "yuk").duplicate(true)
	fikstur = _table(state, "fikstur").duplicate(true)
	ring = _table(state, "ring").duplicate(true)
	sergi = _table(state, "sergi").duplicate(true)
	_restore_jobs(state)
	wild.clear()
	for id: Variant in _list(state, "wild"):
		if room_index(str(id)) >= 0 and str(id) not in wild:
			wild.append(str(id))
	for id: Variant in _list(state, "combos"):
		combos.append(str(id))
	levels.clear()
	var tree := _table(state, "levels")
	for card in cards():
		var level := clampi(int(_number(tree, card.id)), 0, card.max_level)
		if level > 0:
			levels[card.id] = level
	recount()
	found.clear()
	for id: Variant in _list(state, "found"):
		if W3Rules.has_mix(str(id)) and str(id) not in found:
			found.append(str(id))
	pastes.clear()
	var glued := _table(state, "pastes")
	for data in rooms():
		var rule := str(glued.get(data.id, ""))
		if W3Rules.LIST.has(rule) and rule != data.rule:
			pastes[data.id] = rule
	stack.clear()
	rekor.clear()
	var shifts := _table(state, "rekor")
	for data in rooms():
		var top := clampi(int(_number(shifts, data.id)), 0, 999)
		if top > 0:
			rekor[data.id] = top
	# Kartların parayla alındığı eski kayıt: alınmış kartlar kalır, onların hakkı harcanmış sayılır.
	var had := 0
	for id: String in levels:
		had += levels[id]
	picked = clampi(int(_number(state, "picked")), 0, all_picks()) if state.has("picked") else mini(had, all_picks())
	offered.clear()
	for id: Variant in _list(state, "offered"):
		if id is String and id not in offered:
			offered.append(id)
	_restore_tracks(state)
	skin = W3Skins.by_id(str(state.get("skin", ""))).id
	if skin.begins_with("geri_"):
		skin = "geri"
	elif skin.begins_with("subaru_"):
		skin = "subaru"
	elif skin.begins_with("saatci_"):
		skin = "saatci"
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


func _restore_jobs(state: Dictionary) -> void:
	jobs.clear()
	pace.clear()
	var sheet := _table(state, "jobs")
	for i in rooms().size():
		var id := rooms()[i].id
		var list := job_list(id)
		for item: Dictionary in list:
			var count := clampf(_number(sheet, id + ":" + item.id), 0.0, float(item.need))
			if count > 0.0:
				jobs[id + ":" + item.id] = count
		var rate := _number(_table(state, "pace"), id)
		if rate > 0.0:
			pace[id] = rate
		# Fişten önceki kayıt: geçilmiş kat geçilmiş, dizilmiş basamak dizilmiş sayılır.
		if not state.has("jobs"):
			for k in NEED if i < opened - 1 or feat(id) >= OLD_GOALS[i] else laid(i):
				jobs[id + ":" + list[k].id] = float(list[k].need)
		# Fişin işleri sonradan değişse de bir kez çıldırmış kat geçilmiş kalır.
		elif id in _list(state, "wild"):
			for item: Dictionary in list:
				if jobs_done(i) < NEED:
					jobs[id + ":" + item.id] = float(item.need)


func _restore_tracks(state: Dictionary) -> void:
	var lists := {}
	for key: String in ["laps", "best", "tapes", "golds"]:
		lists[key] = _list(state, key)
		(lists[key] as Array).resize(laps.size())
	for i in laps.size():
		laps[i] = clampi(int(_clean(lists.laps[i])), 0, 1 << 30)
		best[i] = clampf(_clean(lists.best[i]), 0.0, 3600.0)
		# Süresiz tur olmaz: bozuk kayıtta tur silinmez, bronz sayılır.
		if laps[i] > 0 and best[i] < 3.0:
			best[i] = 60.0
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
	pocket.clear()
	for kind: Variant in _list(state, "pocket"):
		if str(kind) in pocket_kinds() and str(kind) not in pocket and pocket.size() < pocket_size():
			pocket.append(str(kind))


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
	return {"v": VERSION, "feats": feats, "jobs": jobs, "pace": pace, "wild": wild, "dex": dex, "tahta": tahta, "mutfak": mutfak, "silahlik": silahlik, "rulo": rulo, "kase": kase, "asfalt": asfalt, "agiz": agiz, "tasma": tasma, "pencere": pencere, "nakil": nakil, "kamera": kamera, "yuk": yuk, "fikstur": fikstur, "ring": ring, "sergi": sergi, "combos": combos, "wallet": wallet, "earned": earned, "pups": pups, "steps": steps, "opened": opened, "door_paid": door_paid, "hatch_open": hatch_open,
		"boss_wins": boss_wins, "deep_wins": deep_wins, "imza": imza, "sozcuk": sozcuk, "islem": islem, "kills": kills, "seconds": seconds, "boards": boards, "levels": levels, "found": found, "pastes": pastes, "picked": picked, "offered": offered, "rekor": rekor, "seen": seen,
		"laps": laps, "best": best, "tapes": tapes, "golds": golds, "pocket": pocket, "skin": skin, "trail": trail,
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
	if card.parent_id.is_empty() or level_of(card.parent_id) > 0:
		return true
	# Kökün dalları hep açıktır: ilk seçimde de masada üç kart olsun.
	var parent := cards().filter(func(other: UpgradeData) -> bool: return other.id == card.parent_id)
	return not parent.is_empty() and parent[0].parent_id.is_empty()


## Şimdiye kadar kazanılan bütün kart hakları: biten her iş, bir de vardiya rekorları.
func all_picks() -> int:
	var sum := 0
	for i in rooms().size():
		sum += jobs_done(i)
	for id in rekor:
		for goal in SHIFT_CARDS:
			sum += int(rekor[id] >= goal)
	return sum


## Bekleyen kart seçimi. Seçilecek kart kalmadıysa sıfırdır.
func owed() -> int:
	return maxi(0, all_picks() - picked) if not offer().is_empty() else 0


func _can_offer(card: UpgradeData) -> bool:
	return card != null and level_of(card.id) < card.max_level and is_open(card) and coin_index(card.currency_type) < opened


## Masadaki kartlar: seçilene dek aynı kalır. Hiç alınmamış kart iki kat sık gelir.
func offer() -> Array[UpgradeData]:
	var result: Array[UpgradeData] = []
	var pool: Array[UpgradeData] = []
	for card in cards():
		if _can_offer(card):
			if card.id in offered:
				result.append(card)
			else:
				pool.append(card)
	# Masadaki sıra hiç oynamaz.
	result.sort_custom(func(a: UpgradeData, b: UpgradeData) -> bool: return offered.find(a.id) < offered.find(b.id))
	if result.size() >= OFFER or pool.is_empty():
		return result
	while result.size() < OFFER and not pool.is_empty():
		var sum := 0.0
		for card in pool:
			sum += 2.0 if level_of(card.id) == 0 else 1.0
		var at := randf() * sum
		for card in pool:
			at -= 2.0 if level_of(card.id) == 0 else 1.0
			if at <= 0.0 or card == pool[-1]:
				result.append(card)
				pool.erase(card)
				break
	offered.assign(result.map(func(card: UpgradeData) -> String: return card.id))
	return result


func can_buy(card: UpgradeData) -> bool:
	return card in offer() and all_picks() > picked


## Bekleyen haktan birini harcar, yeni üç kart açılır.
func buy_card(card: UpgradeData) -> bool:
	if not can_buy(card):
		return false
	picked += 1
	levels[card.id] = level_of(card.id) + 1
	offered.clear()
	recount()
	return true


# ---------------------------------------------------------------- tezgâh

func kat_level(kat: String, up: String) -> int:
	return pups[room_index(kat)] if up == "yavru" else boards.get(kat + ":" + up, 0)


func feat(kat: String) -> float:
	return feats.get(kat, 0.0)


# ---------------------------------------------------------------- geçiş fişi

static func job_list(kat: String) -> Array:
	return W3Kats.fact(kat, "JOBS")


func job_count(kat: String, job: String) -> float:
	return jobs.get(kat + ":" + job, 0.0)


func job_done(kat: String, item: Dictionary) -> bool:
	return job_count(kat, item.id) >= float(item.need)


func jobs_done(at: int) -> int:
	var id := rooms()[at].id
	return job_list(id).filter(func(item: Dictionary) -> bool: return job_done(id, item)).size()


## İşin sayacını ilerletir; "most" işlerde sayı toplanmaz, en iyisi yazılır. İş bu çağrıda bittiyse true.
func work(kat: String, job: String, amount: float) -> bool:
	for item: Dictionary in job_list(kat):
		if item.id != job:
			continue
		var before := job_count(kat, job)
		if before >= float(item.need):
			return false
		var now := minf(float(item.need), maxf(before, amount) if item.get("most", false) else before + amount)
		if now > before:
			jobs[kat + ":" + job] = now
		return now >= float(item.need)
	push_error("Fişte böyle bir iş yok: %s:%s" % [kat, job])
	return false


## Biten işin parası: sıradaki kapının küçük bir payı.
static func job_prize(at: int) -> float:
	return ceilf(JOB_SHARE * (HATCH_COST if at == HATCH_ROOMS - 1 else rooms()[mini(at + 1, rooms().size() - 1)].door_cost))


## Fişteki işlerin yeterli kısmı bitti mi? Her biten iş altına bir basamak koyar.
func cleared(at: int) -> bool:
	return jobs_done(at) >= NEED


## Yol açıldı ama kat daha coşmadı.
func wild_due(at: int) -> bool:
	return cleared(at) and rooms()[at].id not in wild


## Ucube geliştirmeler o katta yeterince iş görülmeden hiç görünmez.
func row_shown(kat: String, item: Dictionary) -> bool:
	return feat(kat) >= float(item.get("need", 0.0)) or kat_level(kat, item.id) > 0


## Dolu ise INF.
func row_cost(kat: String, item: Dictionary) -> float:
	var level := kat_level(kat, item.id)
	if level >= int(item.most):
		return INF
	var data := rooms()[room_index(kat)]
	var price := float(item.cost) * data.scale * pow(float(item.grow), level * data.steep) * (1.0 if item.get("kind", "") == "u" else data.dear) * (1.0 - minf(0.5, total("pano")))
	return ceilf(price * (1.0 + form_power("pahali")))


func buy_row(kat: String, item: Dictionary) -> bool:
	var at := room_index(kat)
	var price := row_cost(kat, item)
	if price > wallet[at] or not row_shown(kat, item):
		return false
	wallet[at] -= price
	if item.id == "yavru":
		pups[at] += 1
	else:
		boards[kat + ":" + item.id] = kat_level(kat, item.id) + 1
	return true


## "geliştirme" ya da "kat:geliştirme" alınmış mı?
func owns(kat: String, up: String) -> bool:
	return kat_level(up.get_slice(":", 0), up.get_slice(":", 1)) > 0 if ":" in up else kat_level(kat, up) > 0


func has_combo(kat: String, combo: String) -> bool:
	for item: Dictionary in W3Kats.fact(kat, "COMBOS"):
		if item.id == combo:
			return owns(kat, item.a) and owns(kat, item.b)
	return false


func has_baki(kat: String, worn: String) -> bool:
	if form != worn or worn.is_empty():
		return false
	var item: Dictionary = (W3Kats.fact(kat, "BAKI") as Dictionary).get(worn, {})
	return not item.is_empty() and owns(kat, item.need)


## Yeni açılan kombolar: [{name, text, baki}]; bulunanlar listesine yazar.
func fresh_combos() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for data in rooms().slice(0, opened):
		for item: Dictionary in W3Kats.fact(data.id, "COMBOS"):
			var key: String = data.id + ":" + item.id
			if key not in combos and has_combo(data.id, item.id):
				combos.append(key)
				result.append({"name": item.name, "text": item.text, "baki": false})
		var key: String = data.id + ":baki:" + form
		if key not in combos and has_baki(data.id, form):
			combos.append(key)
			var item: Dictionary = (W3Kats.fact(data.id, "BAKI") as Dictionary)[form]
			result.append({"name": item.name, "text": item.text, "baki": true})
	return result


# ---------------------------------------------------------------- parkur

## Parkur ödülü olan hareket açık mı? "" her zaman açıktır.
func can_move(id: String) -> bool:
	var giver := W3Tracks.giver(id)
	return id.is_empty() or giver >= 0 and laps[giver] > 0


## Parkur açık mı: sırada öncekiler bitmiş ya da bu zaten koşulmuş.
func track_open(at: int) -> bool:
	return laps[at] > 0 or W3Tracks.before(at) < 0 or laps[W3Tracks.before(at)] > 0


## Cebe girebilen .dll türleri (parkur ödülü "cep_...").
func pocket_kinds() -> Array[String]:
	var result: Array[String] = []
	for at in W3Tracks.ORDER:
		var move: Dictionary = W3Tracks.MOVES[W3Tracks.data(at).gift]
		if move.has("dll") and laps[at] > 0:
			result.append(move.dll)
	return result


func pocket_size() -> int:
	return 0 if pocket_kinds().is_empty() else 1 + int(can_move("cift_cep"))


## Tura cepte başlayanlar.
func pocket_ready() -> Array[String]:
	var open := pocket_kinds()
	return pocket.filter(func(kind: String) -> bool: return kind in open).slice(0, pocket_size())


## Haritada bir kart seçilir ya da çıkarılır; cep doluysa en eskisi düşer.
func put_pocket(kind: String) -> void:
	if kind in pocket:
		pocket.erase(kind)
	elif kind in pocket_kinds():
		pocket.append(kind)
		while pocket.size() > pocket_size():
			pocket.pop_front()


## İlk tur bir kopya doğurur, KOPYA geliştirmesi bütün parkurlara birer tane ekler.
func copies(at: int) -> int:
	return mini(W3Tracks.MOST_COPIES, 1 + kat_level("parkur", "kopya")) if laps[at] > 0 else 0


## Yuvarlanan kopya hızlı koşar.
func copy_pace(_at: int) -> float:
	return 1.35 if "yuvarla" in room_rules("parkur") else 1.0


## Bir turun ödülü (av değeri cinsinden).
func lap_worth(at: int, medal: int) -> float:
	var extra := 1.0 + float(W3Kats.row("parkur", "odul").value) * kat_level("parkur", "odul")
	return W3Tracks.data(at).worth * LAP_SHARE * W3Tracks.MEDAL_PAY[medal] * extra


## Kopyaların saniyede kazandırdığı: en iyi turun ne kadar kısaysa o kadar çok.
func copy_income(at: int) -> float:
	if copies(at) == 0 or PARKUR >= opened:
		return 0.0
	var bonus := 1.0
	for rule in room_rules("parkur"):
		if W3Tracks.COPY_RULES.has(rule):
			bonus += W3Tracks.COPY_RULES[rule].auto * (1.0 + total("kural"))
	if has_baki("parkur", "uyku"):
		bonus += 0.6
	return copies(at) * lap_worth(at, W3Tracks.medal(at, best[at])) * W3Tracks.COPY_SHARE * unit(PARKUR) * bonus / maxf(8.0, best[at])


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


## Bu odanın altına dizilmiş basamak.
func laid(at: int) -> int:
	return clampi(steps - steps_above(at), 0, leg_steps(at))


## Dizilmeyi bekleyen basamak: biten iş kadar.
func spare_steps() -> int:
	var at := leg()
	return maxi(0, mini(jobs_done(at), leg_steps(at)) - laid(at)) if at >= 0 and at < opened else 0


func can_dig() -> bool:
	return spare_steps() > 0


## Fişinde iş bekleyen oda (yoksa -1).
func dig_block() -> int:
	return leg() if leg() >= 0 and leg() < opened and not can_dig() else -1


func lay_step() -> bool:
	if not can_dig():
		return false
	steps += 1
	return true


## Sıradaki satın alınacak Boss kapağı mı?
func hatch_next() -> bool:
	return opened == HATCH_ROOMS and not hatch_open


## Sıradaki kapının ücreti; hangi parayla: bir önceki oda. Dört odadan sonra kapak, Boss'tan sonra ikinci kuyunun kapıları.
func door_cost() -> float:
	if not hatch_next() and (opened >= rooms().size() or (opened >= HATCH_ROOMS and not below_open())):
		return INF
	var price := HATCH_COST if hatch_next() else rooms()[opened].door_cost
	return ceilf(price * (1.0 - minf(0.6, total("kapi"))) * (1.0 + form_power("pahali")))


func door_coin() -> int:
	return opened - 1


## Sıradaki kapıyı tutan derin Boss (yenilmeden kapı satılmaz); yoksa "".
func door_guard() -> String:
	for item in DEEP:
		if item.room == opened - 1 and opened < rooms().size() and not deep_wins.has(item.id):
			return item.id
	return ""


## Kapıya bu kadar öde; açıldıysa true.
func pay_door(amount: float) -> bool:
	if door_guard() != "":
		return false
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

## Kural seçerken masaya kaç kart açılır.
func rule_choices() -> int:
	return mini(5, 2 + int(total("ram")) + int(boss_wins > 0))


## Bu katta işleyenler: kendi kuralı, girerken seçilen ve vardiyalarda üstüne eklenenler.
func room_rules(room: String) -> Array[String]:
	var result: Array[String] = []
	var at := room_index(room)
	if at >= 0 and not rooms()[at].rule.is_empty():
		result.append(rooms()[at].rule)
	if pastes.has(room):
		result.append(pastes[room])
	for rule: String in stack.get(room, []):
		if rule not in result:
			result.append(rule)
	return result


## Kural kartı: girerken seçilen öncekinin yerine geçer, vardiyada seçilen (add) üstüne eklenir.
func put_rule(room: String, rule: String, add := false) -> void:
	if rule in room_rules(room) and add or not W3Rules.has_mix(room + "+" + rule):
		return
	if add and pastes.has(room):
		if not stack.has(room):
			stack[room] = []
		stack[room].append(rule)
	else:
		pastes[room] = rule


## Masaya açılacak kural kartları: katta işlemeyenlerden; hiç denenmemiş varsa en az biri gelir.
func rule_cards(room: String, add := false) -> Array[String]:
	var now := room_rules(room)
	var own := rooms()[room_index(room)].rule
	var pool: Array[String] = []
	for rule: String in W3Rules.LIST:
		if rule != own and not (add and rule in now):
			pool.append(rule)
	pool.shuffle()
	var fresh := pool.filter(func(rule: String) -> bool: return room + "+" + rule not in found)
	if not fresh.is_empty():
		pool.erase(fresh[0])
		pool.push_front(fresh[0])
	return pool.slice(0, rule_choices())


## Yeni rekorsa yazar.
func note_shift(kat: String, count: int) -> bool:
	if count <= int(rekor.get(kat, 0)):
		return false
	rekor[kat] = count
	return true


func shift_gain(at: int) -> float:
	return 1.0 + SHIFT_GAIN * mini(SHIFT_MOST, int(rekor.get(rooms()[at].id, 0)))


func note_mix(room: String, rule: String) -> bool:
	var id := room + "+" + rule
	if id in found or not W3Rules.has_mix(id):
		return false
	found.append(id)
	return true


# ---------------------------------------------------------------- gelir

## Bulunan karışımların gelire ve bıçağa sayılan puanı. Sayacı değil, bunu oku.
func mix_score() -> float:
	return minf(found.size(), MIX_FULL) + MIX_REST * maxf(0.0, found.size() - MIX_FULL)


## Bütün geliri etkileyen çarpan: kartlar, bulunan karışımlar, Boss ödülü.
func global_gain() -> float:
	return (1.0 + total("gelir") + total("isik") * 0.5 + 0.05 * mix_score() + W3Tracks.GOLD_GAIN * golds.count(true) + learned() + form_power("gelir") + form_power("doyma") * gorge) * (ADMIN_GAIN if boss_wins > 0 else 1.0) * deep_gain()


func deep_gain() -> float:
	var result := 1.0
	for item in DEEP:
		if deep_wins.has(item.id):
			result *= float(item.gain)
	return result


## Bu odada bekleyen derin Boss (yoksa ""). Fiş yolu açmadan görünmez.
func deep_in(room: int) -> String:
	for item in DEEP:
		if item.room == room and room < opened and (cleared(room) or deep_wins.has(item.id)):
			return item.id
	return ""


## Bu odada yenilmeyi bekleyen derin Boss (yoksa ""): tabelalar, ok ve Buldok buna bakar.
func boss_waiting(room: int) -> String:
	var id := deep_in(room)
	return "" if deep_wins.has(id) else id


## Alt odaların paraları üst odaları büyütür.
func depth_gain(at: int) -> float:
	var gain := 1.0
	for i in range(at + 1, COINS):
		gain += 0.16 * (1.0 + total("derin")) * log(1.0 + earned[i] / 10.0) / log(2.0)
	return gain


## Bu katta değeri 1 olan bir işin ödülü.
func unit(at: int) -> float:
	return rooms()[at].worth * depth_gain(at) * global_gain() * shift_gain(at)


func gain(at: int, amount: float) -> void:
	wallet[at] += amount
	earned[at] += amount


func dogs(at: int) -> int:
	return pups[at] + int(total("kardes")) if at < opened else 0


## Sen yokken gelen: yavrular, parkurda bir de kopyalar.
func passive(at: int) -> float:
	var sum := pup_income(at)
	if at == PARKUR:
		for i in laps.size():
			sum += copy_income(i)
	return sum * (1.0 + form_power("pasif"))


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


## Kartların ve formun vuruş gücü; her kat kendi silahını bununla çarpar.
func strength() -> float:
	return (1.0 + form_power("hasar")) * (1.0 + total("hasar")) * (1.0 + total("kopru_karisim") * mix_score())


## Bıçağın hasarı (Boss): katlarda alınan her geliştirme bıçağı biraz biler.
func damage() -> float:
	var sharp := 0
	for key in boards:
		sharp += boards[key]
	return 6.0 * strength() * (1.0 + 0.09 * sharp)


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
