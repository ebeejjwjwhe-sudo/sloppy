extends RefCounted
## WORLD 4: YÜRÜ BAKALIM (v2 — Bağımsız Geliştirilmiş Kural Motoru)
## Mevcut W4Yol API'siyle %100 geriye uyumlu, çizimsiz kural motoru.
## NOT: Canlı oyunda class_name çakışması yaratmaması için class_name tanımlanmaz; preload/load ile yüklenir.
##
## Yenilikler:
## - Yol Olayları / Kavşaklar / Tezgâhlar (ROAD_EVENTS): Kayıp Çorap Sandığı, Taş Örsü, Bozuk Otomat, Rüzgâr Yokuşu, Kaçak Tezgâh
## - Farklı Arketip Düşmanlar: SİPER KUTU (zırhlı), YAYLI HATA (uzaktan iten), ADIM HIRSIZI (kombo/adım çalan), ŞİŞİK ARŞİV (patlayan)
## - Bağlı Taş Evrim (Sv.3+) ve Kaynaşma Sistemi (yan yana Sv.2+ iki uyumlu taş -> tek yuvada KAYNAŞMA TAŞI + boş yuva açılır; RECIPES)
## - Oynanışı Değiştiren Köy Binaları: ÇİFTÇİ TEZGÂHI (kamp yenileme), KAYNAŞMA ÖRSÜ (kampta kaynaşma + indirim), ADIM YANKISI, AYAKKABI DOLABI
## - Taktiksel Adım Ritmi: MAKAS ADIM (yön değiştirme anı), Koşu Nefes Patlaması, Kombo Zinciri, Boss Counterplay (DÜĞÜM/SAKIZ/SOL TEK)

const TILES: Dictionary[String, Dictionary] = {
	"kilic": {"name": "KILIÇ", "text": "Önündekine 6 vurur.", "tint": Color("e8504a")},
	"ok": {"name": "OK", "text": "En uzaktakine 4 vurur.", "tint": Color("f2a33a")},
	"kalkan": {"name": "KALKAN", "text": "Sıradaki darbeyi yutar.", "tint": Color("4a9be0")},
	"zipla": {"name": "ZIPLA", "text": "Bir an kimse vuramaz, uzun adım atarsın.", "tint": Color("7ed957")},
	"tekme": {"name": "TEKME", "text": "3 vurur, geri iter, sersemletir.", "tint": Color("c77dff")},
	"corap": {"name": "ÇORAP", "text": "2 can doldurur.", "tint": Color("ff8fc0")},
	"para": {"name": "BAĞCIK", "text": "1 bağcık kazandırır.", "tint": Color("ffe066")},
	"ates": {"name": "ATEŞ", "text": "Yakındaki herkesi yakar.", "tint": Color("ff6b2c")},
	"can": {"name": "ÇAN", "text": "Sıradaki taş iki kez çalışır.", "tint": Color("9fe8e0")},
}

## "önce+sonra". İleri yürürken soldaki önce basılır, geri yürürken sağdaki.
const PAIRS: Dictionary[String, Dictionary] = {
	"zipla+kilic": {"name": "TEPEDEN İNİŞ", "text": "Kılıç üç kat vurur."},
	"kilic+zipla": {"name": "VUR KAÇ", "text": "Kaçarken bir daha keser, önündekini sersemletir."},
	"kalkan+tekme": {"name": "KOÇBAŞI", "text": "Tekme herkese değer."},
	"tekme+kilic": {"name": "YERDEYKEN VURULMAZ", "text": "Vurulur. Kılıç iki kat."},
	"ok+ok": {"name": "YAYLIM", "text": "İkinci ok herkese gider."},
	"ates+ok": {"name": "YANAN OK", "text": "Ok üç kat vurur, yakar."},
	"ates+zipla": {"name": "ROKET TABAN", "text": "Kalkarken çevrene 10 vurur."},
	"kalkan+kalkan": {"name": "KAPLUMBAĞA", "text": "Fazla kalkan can olur."},
	"corap+zipla": {"name": "KURU ÇORAP", "text": "3 can daha."},
	"para+para": {"name": "ŞIKIRTI", "text": "İki bağcık fazladan."},
	"kilic+para": {"name": "CEP KESEN", "text": "Vurduğun düşmandan 3 bağcık düşer."},
	"corap+ates": {"name": "KOKULU DUMAN", "text": "Yanık iki kat sürer, herkes sersemler."},
}

## Aynı taş Sv.3'e ulaşınca otomatik açılan EVRİM gücü.
const EVOLUTIONS: Dictionary[String, Dictionary] = {
	"kilic": {"name": "SÜPER BIÇAK", "text": "Sv.3: %35 kritik (+%50) ve 12 px geri itme."},
	"ok": {"name": "DELİCİ OK", "text": "Sv.3: Yolundaki 1 düşmanı daha %60 deler."},
	"kalkan": {"name": "ÇELİK TABAN", "text": "Sv.3: Kalkan kırılınca vurana 4 diken yansıtır."},
	"zipla": {"name": "YAYLI TOPUK", "text": "Sv.3: Hava uzar, inerken yakına 5 şok vurur."},
	"tekme": {"name": "KASIRGA TEKME", "text": "Sv.3: Zırhı tek vuruşta kırar, daha uzağa iter."},
	"corap": {"name": "YÜN ÇORAP", "text": "Sv.3: +2 ekstra can; tam candaysan +1 kalkan."},
	"para": {"name": "ALTIN BAĞCIK", "text": "Sv.3: +2 bağcık ve her 2. basışta +1 can."},
	"ates": {"name": "KOR TABAN", "text": "Sv.3: Yakına anında 3 alev patlaması, yanık +%40."},
	"can": {"name": "BÜYÜK ÇAN", "text": "Sv.3: Çift çalışan taş +%25 daha güçlü vurur."},
}

## Yan yana iki Sv.2+ (ÖRS Sv.2 ise toplam Sv.3+) taş kampta/örste KAYNAŞMA TAŞI olur ve 1 yuva açar.
const FUSIONS: Dictionary[String, Dictionary] = {
	"ates_kilic": {
		"name": "ALEV KILICI", "a": "kilic", "b": "ates",
		"text": "10 keser + herkesi yakar; yanık düşmana x1.5.",
		"tint": Color("ff5030"),
	},
	"roket_tekme": {
		"name": "ROKET TEKME", "a": "zipla", "b": "tekme",
		"text": "Havalanır, yakındaki herkesi 9 vurup savurur.",
		"tint": Color("b86bff"),
	},
	"ates_yagmuru": {
		"name": "ATEŞ YAĞMURU", "a": "ok", "b": "ates",
		"text": "Tüm düşmanlara 5.5 ok yağdırır ve yakar.",
		"tint": Color("ff8c24"),
	},
	"kale_corap": {
		"name": "KALE ÇORAP", "a": "kalkan", "b": "corap",
		"text": "+2 kalkan, +4 can ve yakına 4 şok dalgası.",
		"tint": Color("6ec6ff"),
	},
	"soygun_bicagi": {
		"name": "SOYGUN BIÇAĞI", "a": "kilic", "b": "para",
		"text": "8 keser, yakındaki düşmandan 4 bağcık koparır.",
		"tint": Color("ffd447"),
	},
	"yanki_cani": {
		"name": "YANKI ÇANI", "a": "can", "b": "zipla",
		"text": "Havalanır, sıradaki taşı 2x (%35 güçlü) basar + nefes.",
		"tint": Color("6ef2d6"),
	},
}

## Koleksiyon / katalog için birleşik tarif özeti.
const RECIPES: Dictionary[String, Dictionary] = {
	"pairs": PAIRS,
	"evolutions": EVOLUTIONS,
	"fusions": FUSIONS,
}

## Yürüyüş sırasında çıkan yol olayları / kavşaklar / tezgâhlar.
const ROAD_EVENTS: Dictionary[String, Dictionary] = {
	"corap_sandigi": {
		"name": "KAYIP ÇORAP SANDIĞI",
		"desc": "Yol kenarında tek kalmış çoraplarla dolu eski bir sandık.",
		"tint": Color("ff8fc0"),
		"choices": [
			{"label": "KARIŞTIR", "hint": "Rastgele 1 taş Sv.+1 ve +%15 can"},
			{"label": "BAĞCIK SÖK", "hint": "+16 bağcık ve tam nefes"},
		],
	},
	"tas_orsu": {
		"name": "TAŞ ÖRSÜ",
		"desc": "Kıvılcım saçan bir ayakkabıcı örsü. İki taş birleşebilir!",
		"tint": Color("f2a33a"),
		"choices": [
			{"label": "KAYNAŞTIR / GÜÇLENDİR", "hint": "Uygun çift varsa KAYNAŞTIR, yoksa en güçlü taş Sv.+1"},
			{"label": "TABANI BİLE", "hint": "En zayıf taş Sv.+1 ve +2 kalkan"},
		],
	},
	"bozuk_otomat": {
		"name": "BOZUK OTOMAT",
		"desc": "İçinde bağcık ve parlak taşlar var. Ekranı titriyor.",
		"tint": Color("4a9be0"),
		"choices": [
			{"label": "TEKME AT (ÜCRETSİZ)", "hint": "%70 büyük ödül, %30 4 hasar + 14 bağcık"},
			{"label": "15 BAĞCIK AT", "hint": "%45 can + 2 kalkan + 1 taş Sv.+1"},
		],
	},
	"ruzgar_yokusu": {
		"name": "RÜZGÂR YOKUŞU",
		"desc": "Karşıdan sert bir cereyan esiyor. Hız ya da siper?",
		"tint": Color("9fe8e0"),
		"choices": [
			{"label": "RÜZGÂRA KOŞ", "hint": "8 sn +%35 vuruş gücü + 12 bağcık"},
			{"label": "SİPER AL", "hint": "+2 kalkan, tam nefes, +%20 can"},
		],
	},
	"kacak_tezgah": {
		"name": "KAÇAK TEZGÂH",
		"desc": "Üstü branda kaplı bir tezgâh: 'İkinci el, temiz taşlar!'",
		"tint": Color("c77dff"),
		"choices": [
			{"label": "TAŞ TAKASI", "hint": "En zayıf taşı nadir Sv.2 taşla değiştir"},
			{"label": "HIZLI CİLA", "hint": "Bu yürüyüşlük +%20 adım hızı + 10 bağcık"},
		],
	},
}

## Köyde bağcıkla kurulur, ölünce durur. İlk 5'i eski W4Yol ile birebir aynıdır; son 4'ü oynanışı değiştirir.
const HOUSES: Array[Dictionary] = [
	{"id": "firin", "name": "FIRIN", "text": "Can +8", "cost": 25, "grow": 1.9, "most": 6},
	{"id": "demirci", "name": "DEMİRCİ", "text": "Her vuruş +%15", "cost": 30, "grow": 1.9, "most": 6},
	{"id": "taban", "name": "TABANCI", "text": "Tabanda bir yuva daha", "cost": 60, "grow": 3.0, "most": 3},
	{"id": "ip", "name": "İPLİKÇİ", "text": "Bağcık +%25", "cost": 30, "grow": 2.0, "most": 4},
	{"id": "nefes", "name": "FISKİYE", "text": "Koşarken nefes +%30", "cost": 25, "grow": 2.0, "most": 3},
	{"id": "tezgah", "name": "TEZGÂH", "text": "Kampta +1 YENİLE hakkı", "cost": 40, "grow": 2.2, "most": 3},
	{"id": "ors", "name": "ÖRS", "text": "Kampta KAYNAŞMA açar (Sv.2: daha kolay + %20 güç)", "cost": 55, "grow": 2.5, "most": 2},
	{"id": "yanki", "name": "YANKI KULESİ", "text": "Makas Adım ve 6. adımda şok dalgası", "cost": 45, "grow": 2.2, "most": 3},
	{"id": "dolap", "name": "DOLAP", "text": "Başlangıç taşını seç (Sv.2+: güçlü başlar)", "cost": 35, "grow": 2.4, "most": 3},
]

const STARTER_CHOICES: Array[String] = ["kilic", "ok", "ates", "tekme", "corap", "can"]

const FOES: Dictionary[String, Dictionary] = {
	"paket": {"hp": 11.0, "hit": 3.0, "every": 1.5, "speed": 20.0, "pay": 2, "sheet": "paket", "reach": 26.0, "role": "duz"},
	"yarasa": {"hp": 7.0, "hit": 2.0, "every": 0.9, "speed": 52.0, "pay": 2, "sheet": "yarasa", "reach": 24.0, "role": "hizli"},
	"inek": {"hp": 34.0, "hit": 7.0, "every": 2.6, "speed": 13.0, "pay": 5, "sheet": "inek", "reach": 38.0, "role": "agir"},
	"virus": {"hp": 13.0, "hit": 3.0, "every": 2.2, "speed": 12.0, "pay": 3, "sheet": "virus", "reach": 150.0, "role": "uzak"},
	"antivirus": {"hp": 20.0, "hit": 4.0, "every": 1.2, "speed": 30.0, "pay": 4, "sheet": "antivirus", "reach": 28.0, "role": "avci"},
	# Yeni arketipler (mevcut W3Art sayfalarıyla):
	"kalkanli": {"hp": 22.0, "hit": 4.0, "every": 1.8, "speed": 18.0, "pay": 4, "sheet": "dosya", "reach": 30.0, "armor": 2, "role": "kalkanli"},
	"itici": {"hp": 15.0, "hit": 3.0, "every": 2.1, "speed": 16.0, "pay": 4, "sheet": "hata", "reach": 135.0, "push": 26.0, "role": "itici"},
	"hirsiz": {"hp": 14.0, "hit": 3.0, "every": 1.4, "speed": 40.0, "pay": 4, "sheet": "korsan", "reach": 26.0, "steal": true, "role": "hirsiz"},
	"bomba": {"hp": 16.0, "hit": 3.5, "every": 1.7, "speed": 26.0, "pay": 4, "sheet": "beta_paket", "reach": 28.0, "blast": 5.0, "role": "bomba"},
	# Bosslar:
	"dugum": {"hp": 190.0, "hit": 6.0, "every": 1.9, "speed": 14.0, "pay": 26, "sheet": "hizlandirici", "reach": 40.0, "boss": "DÜĞÜM", "role": "boss"},
	"sakiz": {"hp": 420.0, "hit": 7.0, "every": 2.0, "speed": 12.0, "pay": 44, "sheet": "koyun_pembe", "reach": 44.0, "boss": "SAKIZ", "role": "boss"},
	"soltek": {"hp": 760.0, "hit": 8.0, "every": 9.0, "speed": 16.0, "pay": 90, "sheet": "", "reach": 40.0, "boss": "SOL TEK", "role": "boss"},
}

const BOSSES: Array[String] = ["dugum", "sakiz", "soltek"]
const PLACES: Array[String] = ["KALDIRIM", "ÇAMUR", "MERDİVEN ALTI"]
const LEGS := 12
const BEAT := 0.46
const STRIDE := 21.0
const SLOTS := 6
const HP := 34.0
const OFFER := 3
const SAVE := "user://sloppy_world4.json"

signal happened(event: StringName, detail: Dictionary)

var on_disk := true
# Kalıcı
var laces := 0
var houses: Dictionary[String, int] = {}
var best := 0
var wins := 0
var seen: Array[String] = []
var evolved_seen: Array[String] = []
var fusions_seen: Array[String] = []
var events_seen: Array[String] = []
var starter_tile := "kilic"

# Koşu
var state := "koy"
var leg := 0
var x := 0.0
var goal := 0.0
var hp := HP
var most_hp := HP
var slots: Array[Dictionary] = []
var cursor := -1
var way := 1
var running := false
var breath := 1.0
var shield := 0
var air := 0.0
var foes: Array[Dictionary] = []
var offer: Array[Dictionary] = []
var clock := 0.0
var pace := 1.0
var last := ""
var beat := 0.0
var steps := 0
var kills := 0
var _double := false
var _double_boost := 1.0
var _due: Array[Dictionary] = []
var _tie := 0.0
var _backs := 0

# v2 Koşu Durumu
var combo := 0
var best_combo := 0
var rerolls := 0
var scissor_ready := false
var _prev_way := 1
var _switch_cd := 0.0
var _sprint_time := 0.0
var _para_count := 0
var wind_timer := 0.0
var pace_boost := 0.0
var boss_warn := ""
var boss_warn_t := 0.0
var _events_due: Array[Dictionary] = []
var active_event: Dictionary = {}
var run_fusions := 0
var run_evolutions := 0
var run_events := 0
var _last_attacker: Dictionary = {}


# ---------------------------------------------------------------- yardımcılar

static func tile_info(id: String) -> Dictionary:
	if TILES.has(id):
		return TILES[id]
	if FUSIONS.has(id):
		return FUSIONS[id]
	return {"name": id.to_upper(), "text": "", "tint": Color("888888")}


static func is_fusion(id: String) -> bool:
	return FUSIONS.has(id)


static func is_evolved(slot: Dictionary) -> bool:
	return not slot.is_empty() and not is_fusion(str(slot.get("id", ""))) and int(slot.get("lv", 0)) >= 3


static func fusion_for(a_id: String, b_id: String) -> String:
	for fid: String in FUSIONS:
		var row := FUSIONS[fid]
		if (row.a == a_id and row.b == b_id) or (row.a == b_id and row.b == a_id):
			return fid
	return ""


func can_fuse_slots(a: int, b: int, allow_without_ors := false) -> String:
	if a < 0 or b < 0 or a >= slots.size() or b >= slots.size() or a == b:
		return ""
	var sa := slots[a]
	var sb := slots[b]
	if sa.is_empty() or sb.is_empty() or sa.has("tied") or sb.has("tied"):
		return ""
	var fid := fusion_for(str(sa.id), str(sb.id))
	if fid == "":
		return ""
	var ors_lv := house("ors")
	if not allow_without_ors and ors_lv <= 0:
		return ""
	var lva := int(sa.lv)
	var lvb := int(sb.lv)
	if ors_lv >= 2:
		return fid if (lva + lvb >= 3) else ""
	return fid if (lva >= 2 and lvb >= 2) else ""


func available_fusions(allow_without_ors := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var n := slots.size()
	if n < 2:
		return out
	for i in n:
		var j := (i + 1) % n
		var fid := can_fuse_slots(i, j, allow_without_ors)
		if fid != "":
			out.append({"a": i, "b": j, "id": fid, "name": FUSIONS[fid].name})
	return out


func fuse(a: int, b: int, allow_without_ors := false) -> bool:
	var fid := can_fuse_slots(a, b, allow_without_ors)
	if fid == "":
		return false
	var lva := int(slots[a].lv)
	var lvb := int(slots[b].lv)
	slots[a] = {"id": fid, "lv": maxi(2, (lva + lvb) / 2), "fusion": true}
	slots[b] = {}
	run_fusions += 1
	if fid not in fusions_seen:
		fusions_seen.append(fid)
	happened.emit(&"fuse", {"slot": a, "freed": b, "id": fid, "name": FUSIONS[fid].name})
	store()
	return true


func next_slot() -> int:
	if slots.is_empty():
		return -1
	if cursor < 0:
		return 0 if way > 0 else slots.size() - 1
	return posmod(cursor + way, slots.size())


func set_starter(tile_id: String) -> bool:
	if tile_id not in STARTER_CHOICES:
		return false
	starter_tile = tile_id
	store()
	return true


func discovered_counts() -> Dictionary:
	var pair_count := 0
	for s in seen:
		if PAIRS.has(s):
			pair_count += 1
	return {
		"pairs": pair_count, "pairs_total": PAIRS.size(),
		"evos": evolved_seen.size(), "evos_total": EVOLUTIONS.size(),
		"fusions": fusions_seen.size(), "fusions_total": FUSIONS.size(),
	}


# ---------------------------------------------------------------- köy

func house(id: String) -> int:
	return houses.get(id, 0)


func house_cost(item: Dictionary) -> int:
	return int(ceilf(float(item.cost) * pow(item.grow, house(item.id))))


func build(item: Dictionary) -> bool:
	if house(item.id) >= int(item.most) or laces < house_cost(item):
		return false
	laces -= house_cost(item)
	houses[item.id] = house(item.id) + 1
	store()
	return true


func start() -> void:
	leg = 0
	kills = 0
	steps = 0
	combo = 0
	best_combo = 0
	run_fusions = 0
	run_evolutions = 0
	run_events = 0
	_para_count = 0
	most_hp = HP + 8.0 * house("firin")
	hp = most_hp
	slots.clear()
	for i in SLOTS + house("taban"):
		slots.append({})
	var dolap_lv := house("dolap")
	var start_id := starter_tile if dolap_lv >= 1 and TILES.has(starter_tile) else "kilic"
	var start_lv := 2 if dolap_lv >= 2 else 1
	slots[0] = {"id": start_id, "lv": start_lv}
	slots[2] = {"id": "kilic", "lv": 2 if dolap_lv >= 3 else 1}
	slots[3] = {"id": "zipla", "lv": 1}
	slots[5] = {"id": "kalkan", "lv": 1}
	_walk()


func is_boss_leg() -> bool:
	return leg % 4 == 3


func place() -> int:
	return mini(leg / 4, 2)


func _walk() -> void:
	state = "yol"
	x = 0.0
	way = 1
	_prev_way = 1
	_switch_cd = 0.0
	scissor_ready = false
	_sprint_time = 0.0
	shield = 0
	air = 0.0
	breath = 1.0
	cursor = -1
	last = ""
	_double = false
	_double_boost = 1.0
	_tie = 5.0
	boss_warn = ""
	boss_warn_t = 0.0
	wind_timer = 0.0
	pace_boost = 0.0
	active_event = {}
	foes.clear()
	_due.clear()
	_events_due.clear()
	for slot in slots:
		slot.erase("tied")
	goal = 760.0 + 45.0 * leg
	var kinds: Array = [
		["paket", "paket", "yarasa", "kalkanli"],
		["paket", "yarasa", "virus", "inek", "kalkanli", "itici", "hirsiz"],
		["antivirus", "yarasa", "virus", "inek", "kalkanli", "itici", "hirsiz", "bomba"],
	][place()]
	if leg == 0:
		kinds = ["paket"]
	elif leg == 1:
		kinds = ["paket", "yarasa", "kalkanli"]
	var at := 190.0
	while at < goal - 60.0:
		_due.append({"kind": kinds.pick_random(), "at": at})
		if leg > 1 and randf() < 0.18 + 0.03 * leg:
			_due.append({"kind": kinds.pick_random(), "at": at + 14.0})
		at += randf_range(105.0, 150.0) - 3.0 * leg
	if is_boss_leg():
		_due = _due.slice(0, 2)
		_due.append({"kind": BOSSES[place()], "at": goal - 120.0})
	elif leg >= 1:
		# Her normal yürüyüşte (1. yürüyüşten itibaren) 1 yol olayı çıkar.
		var ev_keys: Array = ROAD_EVENTS.keys()
		var chosen_ev: String = ev_keys.pick_random()
		if not available_fusions(true).is_empty() and randf() < 0.45:
			chosen_ev = "tas_orsu"
		_events_due.append({"id": chosen_ev, "at": goal * randf_range(0.42, 0.62)})
	happened.emit(&"walk", {"leg": leg})


func slope() -> float:
	return 1.0 + 0.3 * wins


func strong() -> float:
	return pow(1.2, leg) * slope()


func _spawn(kind: String, at: float) -> Dictionary:
	var row := FOES[kind]
	var boss: bool = row.has("boss")
	var foe := {
		"kind": kind, "x": at,
		"hp": row.hp * (slope() if boss else strong()),
		"wait": row.every, "stun": 0.0, "burn": 0.0,
		"hurt": 0.0, "act": 0.0, "boss": boss, "age": 0.0,
		"armor": int(row.get("armor", 0)),
		"every": float(row.every),
	}
	foe.max = foe.hp
	foes.append(foe)
	if boss:
		happened.emit(&"boss", {"kind": kind})
	return foe


func power() -> float:
	var base := 1.0 + 0.15 * house("demirci")
	if wind_timer > 0.0:
		base *= 1.35
	var combo_mult := 1.0 + minf(0.5, float(combo / 3) * 0.10)
	return base * combo_mult


# ---------------------------------------------------------------- adım

func tick(delta: float) -> void:
	if state != "yol":
		return
	clock += delta
	var prev_air := air
	air = maxf(0.0, air - delta)
	# Yaylı Topuk (Sv.3 ZIPLA) iniş şoku
	if prev_air > 0.0 and air <= 0.0 and _has_evolved("zipla"):
		for foe in foes.duplicate():
			if foe.x - x < 68.0:
				hurt(foe, 5.0 * power(), "shock")
	_switch_cd = maxf(0.0, _switch_cd - delta)
	wind_timer = maxf(0.0, wind_timer - delta)
	boss_warn_t = maxf(0.0, boss_warn_t - delta)
	if boss_warn_t <= 0.0:
		boss_warn = ""

	# MAKAS ADIM: Yön değiştirme anı
	if way != _prev_way:
		_prev_way = way
		if _switch_cd <= 0.0:
			scissor_ready = true
			_switch_cd = 2.4
			happened.emit(&"scissor", {"way": way})
			if house("yanki") > 0:
				_echo_pulse()

	# Koşu & Nefes Patlaması
	if running:
		_sprint_time += delta
	else:
		_sprint_time = 0.0
	breath = clampf(breath + delta * (-0.5 / (1.0 + 0.3 * house("nefes")) if running else 0.22), 0.0, 1.0)
	if breath <= 0.0 and running:
		running = false
		if _sprint_time >= 1.1:
			_sprint_burst()
		_sprint_time = 0.0

	var speed := (1.75 if running else 1.0) * (1.0 + pace_boost)
	beat += delta * speed / BEAT
	if not _blocked():
		x = clampf(x + STRIDE / BEAT * speed * way * (1.5 if air > 0.0 else 1.0) * delta, 0.0, goal)
	while beat >= 1.0:
		beat -= 1.0
		_foot()
		if state != "yol":
			return
	# Yol olayı kontrolü (düşmanlar uzaktayken veya temizken tetiklenir)
	if not _events_due.is_empty() and x >= float(_events_due[0].at) and foes.is_empty():
		var ev: Dictionary = _events_due.pop_front()
		_trigger_event(str(ev.id))
		return
	for i in range(_due.size() - 1, -1, -1):
		if _due[i].at < x + 330.0:
			_spawn(_due[i].kind, maxf(_due[i].at, x + 300.0))
			_due.remove_at(i)
	for foe in foes.duplicate():
		_foe(foe, delta)
		if state != "yol":
			return
	if x >= goal and foes.is_empty() and _due.is_empty():
		_arrive()


func _has_evolved(id: String) -> bool:
	for slot in slots:
		if slot.get("id", "") == id and is_evolved(slot):
			return true
	return false


func _sprint_burst() -> void:
	happened.emit(&"sprint_burst", {"x": x})
	for foe in foes.duplicate():
		if foe.x - x < 85.0:
			foe.x += 10.0 if foe.boss else 22.0
			hurt(foe, 4.0 * power(), "wind")


func _echo_pulse() -> void:
	var lv := house("yanki")
	if lv <= 0:
		return
	breath = minf(1.0, breath + 0.12)
	happened.emit(&"echo", {"x": x, "lv": lv})
	for foe in foes.duplicate():
		if foe.x - x < 95.0:
			hurt(foe, 4.0 * float(lv) * power(), "echo")


func _blocked() -> bool:
	return way > 0 and foes.any(func(foe: Dictionary) -> bool: return foe.x - x < 24.0)


func _foot() -> void:
	steps += 1
	if house("yanki") > 0 and steps % 6 == 0:
		_echo_pulse()
	cursor = posmod(cursor + way, slots.size()) if cursor >= 0 else (0 if way > 0 else slots.size() - 1)
	if way < 0:
		_backs += 1
		if _backs >= 3:
			var untied_any := false
			for slot in slots:
				if slot.erase("tied"):
					untied_any = true
					happened.emit(&"untied", {})
			if untied_any:
				# DÜĞÜM Counterplay: İp kopunca Boss geri tepme yer!
				for foe in foes.duplicate():
					if foe.kind == "dugum":
						foe.stun = maxf(foe.stun, 1.2)
						hurt(foe, 24.0 * power(), "counter")
						happened.emit(&"counter", {"boss": "dugum", "text": "İP KOPTU!"})
	else:
		_backs = 0

	var slot := slots[cursor]
	if slot.is_empty() or slot.has("tied"):
		happened.emit(&"step", {"slot": cursor, "id": "", "pair": "", "evolved": false, "fusion": false})
		last = ""
		combo = 0
		_double = false
		_double_boost = 1.0
		return

	var id: String = slot.id
	var fused := is_fusion(id)
	var evo := is_evolved(slot)
	var pair := last + "+" + id
	var name_it := pair if PAIRS.has(pair) else ""
	if name_it != "" or fused:
		combo += 1
		best_combo = maxi(best_combo, combo)
	else:
		combo = maxi(0, combo - 1)

	happened.emit(&"step", {"slot": cursor, "id": id, "pair": name_it, "evolved": evo, "fusion": fused, "combo": combo})
	if name_it != "" and name_it not in seen:
		seen.append(name_it)
		happened.emit(&"found", {"pair": name_it})

	if id == "can":
		_double = true
		_double_boost = 1.25 if evo else 1.0
		return

	var scissor_mult := 1.35 if scissor_ready else 1.0
	scissor_ready = false
	var repeat := 2 if _double else 1
	var boost := _double_boost * scissor_mult
	_double = false
	_double_boost = 1.0

	for i in repeat:
		if fused:
			_play_fusion(id, float(slot.lv), boost)
		else:
			_play(id, float(slot.lv), name_it, boost)
	last = id

	# Son Boss SOL TEK: 3. adımda senin taşını aynalar.
	for foe in foes.duplicate():
		if foe.kind == "soltek" and foe.stun <= 0.0 and foe.x - x < 170.0:
			if steps % 3 == 2:
				boss_warn = "AYNA ADIMI: SONRAKİ TAŞ!"
				boss_warn_t = 0.85
			elif steps % 3 == 0:
				_mirror(foe, id)


func _play(id: String, lv: float, pair: String, boost := 1.0) -> void:
	var evo := lv >= 3.0
	var hit := (0.6 + 0.4 * lv) * power() * boost
	match id:
		"kilic":
			var foe := near(46.0)
			if not foe.is_empty():
				var mult := 3.0 if pair == "zipla+kilic" else (2.0 if pair == "tekme+kilic" else 1.0)
				if evo and randf() < 0.35:
					mult *= 1.5
					foe.x += 6.0 if foe.boss else 12.0
					happened.emit(&"crit", {"x": foe.x})
				hurt(foe, 6.0 * hit * mult, "kilic")
		"ok":
			if pair == "ok+ok":
				for foe in foes.duplicate():
					hurt(foe, 4.0 * hit, "ok")
			elif not foes.is_empty():
				var far := foes[0]
				for foe in foes:
					if foe.x > far.x:
						far = foe
				if pair == "ates+ok":
					far.burn = maxf(far.burn, 3.0)
				var dmg := 4.0 * hit * (3.0 if pair == "ates+ok" else 1.0)
				hurt(far, dmg, "ok")
				if evo and foes.size() >= 1:
					for other in foes.duplicate():
						if other != far:
							hurt(other, dmg * 0.6, "ok")
							break
		"kalkan":
			if pair == "kalkan+kalkan" and shield >= 2:
				_heal(2.0 * lv)
			shield = mini(2 + int(lv) / 2, shield + 1)
		"zipla":
			air = 0.78 if evo else 0.62
			if pair == "kilic+zipla":
				var foe := near(50.0)
				if not foe.is_empty():
					foe.stun = maxf(foe.stun, 0.7)
					hurt(foe, 6.0 * hit, "kilic")
			elif pair == "ates+zipla":
				for foe in foes.duplicate():
					if foe.x - x < 90.0:
						hurt(foe, 10.0 * hit, "ates")
			elif pair == "corap+zipla":
				_heal(3.0)
		"tekme":
			for foe in foes.duplicate():
				if foe.x - x < (170.0 if pair == "kalkan+tekme" else 46.0):
					foe.stun = maxf(foe.stun, 1.3 if evo else 0.9)
					foe.x += (16.0 if evo else 12.0) if foe.boss else (50.0 if evo else 34.0)
					if int(foe.get("armor", 0)) > 0:
						foe.armor = 0
						happened.emit(&"shatter", {"x": foe.x})
					hurt(foe, 3.0 * hit, "tekme")
					if pair != "kalkan+tekme":
						break
		"corap":
			var before := hp
			_heal((3.0 if evo else 1.0) + lv)
			if evo and before >= most_hp - 0.1:
				shield = mini(4, shield + 1)
		"para":
			_para_count += 1
			var gain := lv + (2.0 if pair == "para+para" else 0.0) + (2.0 if evo else 0.0)
			if pair == "kilic+para" and not near(60.0).is_empty():
				gain += 3.0
			pay(gain, x)
			if evo and _para_count % 2 == 0:
				_heal(1.0)
		"ates":
			for foe in foes.duplicate():
				if foe.x - x < 120.0:
					var burn_add := (2.0 + lv) * (2.0 if pair == "corap+ates" else 1.0) * (1.4 if evo else 1.0)
					foe.burn = maxf(foe.burn, burn_add)
					if pair == "corap+ates":
						foe.stun = maxf(foe.stun, 0.8)
					if evo:
						hurt(foe, 3.0 * hit, "ates")


func _play_fusion(id: String, lv: float, boost := 1.0) -> void:
	var ors_bonus := 1.20 if house("ors") >= 2 else 1.0
	var hit := (0.8 + 0.45 * lv) * power() * boost * ors_bonus
	match id:
		"ates_kilic":
			var foe := near(56.0)
			if not foe.is_empty():
				var bonus := 1.5 if foe.burn > 0.0 else 1.0
				hurt(foe, 10.0 * hit * bonus, "fusion")
			for f in foes.duplicate():
				if f.x - x < 130.0:
					f.burn = maxf(f.burn, 3.5 + lv)
		"roket_tekme":
			air = 0.70
			for f in foes.duplicate():
				if f.x - x < 110.0:
					f.stun = maxf(f.stun, 1.1)
					f.x += 16.0 if f.boss else 42.0
					if int(f.get("armor", 0)) > 0:
						f.armor = 0
						happened.emit(&"shatter", {"x": f.x})
					hurt(f, 9.0 * hit, "fusion")
		"ates_yagmuru":
			for f in foes.duplicate():
				f.burn = maxf(f.burn, 3.0 + lv)
				hurt(f, 5.5 * hit, "fusion")
		"kale_corap":
			shield = mini(5, shield + 2)
			_heal(4.0 + lv)
			for f in foes.duplicate():
				if f.x - x < 75.0:
					hurt(f, 4.0 * hit, "fusion")
		"soygun_bicagi":
			var foe := near(56.0)
			if not foe.is_empty():
				hurt(foe, 8.0 * hit, "fusion")
				pay(4.0 + lv, foe.x)
		"yanki_cani":
			air = 0.62
			breath = minf(1.0, breath + 0.25)
			_double = true
			_double_boost = 1.35


func near(reach: float) -> Dictionary:
	var best_foe := {}
	for foe in foes:
		if foe.x - x < reach and (best_foe.is_empty() or foe.x < best_foe.x):
			best_foe = foe
	return best_foe


func _heal(amount: float) -> void:
	var before := hp
	hp = minf(most_hp, hp + amount)
	if hp > before:
		happened.emit(&"heal", {"amount": hp - before})


func pay(amount: float, at: float) -> void:
	var got := maxi(1, roundi(amount * (1.0 + 0.25 * house("ip"))))
	laces += got
	happened.emit(&"pay", {"amount": got, "x": at})


func hurt(foe: Dictionary, amount: float, source := "") -> void:
	if foe.hp <= 0.0:
		return
	# Zırhlı düşman (kalkanli): ilk vuruşları zırh yutar (tekme, ateş ve kaynaşma deler).
	if int(foe.get("armor", 0)) > 0 and source not in ["tekme", "ates", "fusion", "burn", "counter"]:
		foe.armor = int(foe.armor) - 1
		foe.hurt = 0.12
		happened.emit(&"armor_hit", {"x": foe.x, "left": foe.armor})
		return
	foe.hp -= amount
	foe.hurt = 0.16
	happened.emit(&"hit", {"x": foe.x, "amount": amount, "boss": foe.boss})
	if foe.hp <= 0.0:
		kills += 1
		foes.erase(foe)
		happened.emit(&"dead", {"x": foe.x, "kind": foe.kind})
		pay(FOES[foe.kind].pay, foe.x)
		# Patlayan düşman (bomba): ölürken yakındaysa patlar!
		var blast := float(FOES[foe.kind].get("blast", 0.0))
		if blast > 0.0 and absf(foe.x - x) < 58.0:
			happened.emit(&"blast", {"x": foe.x})
			struck(blast, foe)


func struck(amount: float, from: Dictionary) -> void:
	_last_attacker = from
	if air > 0.0:
		happened.emit(&"dodge", {})
		return
	if shield > 0:
		shield -= 1
		happened.emit(&"block", {})
		# ÇELİK TABAN (Sv.3 KALKAN) diken yansıtma
		if _has_evolved("kalkan") and from.has("hp") and foes.has(from):
			hurt(from, 4.0 * power(), "counter")
		return
	combo = 0
	var scale_dmg := 1.0 if bool(from.get("boss", false)) else pow(1.12, leg)
	hp -= amount * scale_dmg * (0.7 + 0.3 * slope())
	happened.emit(&"ouch", {"amount": amount})
	if hp <= 0.0:
		_over(false)


func _foe(foe: Dictionary, delta: float) -> void:
	var row := FOES[foe.kind]
	foe.age += delta
	foe.hurt = maxf(0.0, foe.hurt - delta)
	foe.act = maxf(0.0, foe.act - delta)
	if foe.burn > 0.0:
		foe.burn -= delta
		foe.hp -= delta * 3.2 * power()
		if foe.hp <= 0.0:
			foe.hp = 0.01
			hurt(foe, 1.0, "burn")
			return
	if foe.stun > 0.0:
		foe.stun -= delta
		return
	var reach: float = row.reach
	var move_mult := 1.2 if wind_timer > 0.0 else 1.0
	if foe.x - x > reach:
		foe.x -= float(row.speed) * move_mult * delta
		foe.wait = minf(foe.wait, float(row.every) * 0.7)
		return
	foe.wait -= delta
	if foe.wait <= 0.0:
		foe.wait = row.every
		foe.act = 0.3
		var hp_before := hp
		struck(row.hit, foe)
		if state != "yol":
			return
		# Özel düşman saldırı etkileri (yalnızca darbe tuttuysa)
		if hp < hp_before:
			var push := float(row.get("push", 0.0))
			if push > 0.0:
				x = maxf(0.0, x - push)
				running = false
				happened.emit(&"pushed", {"x": x})
			if bool(row.get("steal", false)):
				last = ""
				if not slots.is_empty():
					cursor = posmod(cursor + 1, slots.size())
				happened.emit(&"stolen", {})
	if foe.boss:
		_trick(foe, delta)


func _trick(foe: Dictionary, delta: float) -> void:
	_tie -= delta
	if _tie <= 0.9 and _tie > 0.0 and boss_warn == "":
		if foe.kind == "dugum":
			boss_warn = "DÜĞÜM GELİYOR!"
			boss_warn_t = 0.9
		elif foe.kind == "sakiz":
			boss_warn = "SAKIZ! GERİ YÜRÜ!"
			boss_warn_t = 0.9
	if _tie > 0.0:
		return
	if foe.kind == "dugum":
		var free: Array = slots.filter(func(slot: Dictionary) -> bool: return not slot.is_empty() and not slot.has("tied"))
		if free.size() > 1:
			free.pick_random()["tied"] = true
			happened.emit(&"tied", {})
		_tie = 4.5
	elif foe.kind == "sakiz":
		breath = 0.0
		foe.act = 0.4
		happened.emit(&"gum", {})
		if way > 0:
			struck(5.0, foe)
		else:
			# SAKIZ Counterplay: Geri yürüyen sakızı geri teper!
			foe.stun = maxf(foe.stun, 1.0)
			hurt(foe, 28.0 * power(), "counter")
			happened.emit(&"counter", {"boss": "sakiz", "text": "SAKIZ GERİ TEPTİ!"})
		_tie = 5.5


func _mirror(foe: Dictionary, id: String) -> void:
	foe.act = 0.35
	happened.emit(&"mirror", {"id": id})
	match id:
		"kalkan", "zipla", "kale_corap", "yanki_cani":
			# SOL TEK Counterplay: Kalkan/Zıpla aynalanınca tökezler!
			foe.stun = maxf(foe.stun, 1.3)
			hurt(foe, 32.0 * power(), "counter")
			happened.emit(&"counter", {"boss": "soltek", "text": "TERS AYAK!"})
		"kilic", "ok", "tekme", "ates", "ates_kilic", "roket_tekme", "ates_yagmuru", "soygun_bicagi":
			struck(6.0, foe)
		"corap":
			foe.hp = minf(foe.max, foe.hp + 8.0)


# ---------------------------------------------------------------- yol olayları

func _trigger_event(ev_id: String) -> void:
	if not ROAD_EVENTS.has(ev_id):
		return
	state = "olay"
	run_events += 1
	if ev_id not in events_seen:
		events_seen.append(ev_id)
	active_event = {"id": ev_id, "data": ROAD_EVENTS[ev_id]}
	happened.emit(&"road_event", {"id": ev_id})


func trigger_event_now(ev_id: String) -> void:
	if state != "yol":
		start()
	foes.clear()
	_trigger_event(ev_id)


func choose_event(choice: int) -> String:
	if state != "olay" or active_event.is_empty():
		return ""
	var ev_id: String = active_event.id
	var outcome := ""
	match ev_id:
		"corap_sandigi":
			if choice == 0:
				var filled := _filled_indices()
				if not filled.is_empty():
					var idx: int = filled.pick_random()
					_upgrade_slot(idx, 1)
				_heal(most_hp * 0.15)
				outcome = "TAŞ GÜÇLENDİ + CAN!"
			else:
				pay(16.0 + 3.0 * leg, x)
				breath = 1.0
				outcome = "BAĞCIK + TAM NEFES!"
		"tas_orsu":
			if choice == 0:
				var fList := available_fusions(true)
				if not fList.is_empty():
					var f0 := fList[0]
					fuse(int(f0.a), int(f0.b), true)
					outcome = "KAYNAŞTI: " + str(f0.name)
				else:
					var top_i := _strongest_slot()
					if top_i >= 0:
						_upgrade_slot(top_i, 1)
					shield = mini(4, shield + 1)
					outcome = "EN GÜÇLÜ TAŞ Sv.+1!"
			else:
				var low_i := _weakest_slot()
				if low_i >= 0:
					_upgrade_slot(low_i, 1)
				shield = mini(4, shield + 2)
				outcome = "TABAN BİLENDİ +2 KALKAN!"
		"bozuk_otomat":
			if choice == 0:
				if randf() < 0.70:
					pay(24.0 + 3.0 * leg, x)
					var empty_i := _empty_slot()
					if empty_i >= 0:
						put({"id": ["ates", "can", "zipla", "kilic"].pick_random(), "lv": 2}, empty_i)
					outcome = "JACKPOT! +BAĞCIK!"
				else:
					hp = maxf(1.0, hp - 4.0)
					pay(14.0, x)
					outcome = "ÇARPTI (-4) AMA +14 BAĞCIK!"
			else:
				if laces >= 15:
					laces -= 15
					_heal(most_hp * 0.45)
					shield = mini(4, shield + 2)
					var filled := _filled_indices()
					if not filled.is_empty():
						_upgrade_slot(filled.pick_random(), 1)
					outcome = "TAM BAKIM + Sv.+1!"
				else:
					pay(8.0, x)
					outcome = "BOZUKLUK YOK, +8 BAĞCIK!"
		"ruzgar_yokusu":
			if choice == 0:
				wind_timer = 8.0
				pay(12.0, x)
				outcome = "RÜZGÂR GÜCÜ (+%35)!"
			else:
				shield = mini(4, shield + 2)
				breath = 1.0
				_heal(most_hp * 0.20)
				outcome = "SİPER + NEFES + CAN!"
		"kacak_tezgah":
			if choice == 0:
				var low_i := _weakest_slot()
				if low_i >= 0:
					slots[low_i] = {"id": ["can", "ates", "zipla", "kilic"].pick_random(), "lv": maxi(2, int(slots[low_i].lv))}
					_check_evolve(low_i)
				outcome = "NADİR Sv.2 TAŞ TAKASI!"
			else:
				pace_boost = minf(0.4, pace_boost + 0.20)
				pay(10.0, x)
				outcome = "+%20 HIZ + 10 BAĞCIK!"
	active_event = {}
	state = "yol"
	happened.emit(&"event_done", {"id": ev_id, "choice": choice, "outcome": outcome})
	return outcome


func _filled_indices() -> Array[int]:
	var out: Array[int] = []
	for i in slots.size():
		if not slots[i].is_empty() and not slots[i].has("tied"):
			out.append(i)
	return out


func _empty_slot() -> int:
	for i in slots.size():
		if slots[i].is_empty():
			return i
	return -1


func _weakest_slot() -> int:
	var best_i := -1
	var best_lv := 999
	for i in slots.size():
		if not slots[i].is_empty() and not slots[i].has("tied") and int(slots[i].lv) < best_lv:
			best_lv = int(slots[i].lv)
			best_i = i
	return best_i


func _strongest_slot() -> int:
	var best_i := -1
	var best_lv := -1
	for i in slots.size():
		if not slots[i].is_empty() and not slots[i].has("tied") and int(slots[i].lv) > best_lv:
			best_lv = int(slots[i].lv)
			best_i = i
	return best_i


func _upgrade_slot(at: int, add_lv: int) -> void:
	if at < 0 or at >= slots.size() or slots[at].is_empty():
		return
	slots[at].lv = int(slots[at].lv) + add_lv
	_check_evolve(at)


func _check_evolve(at: int) -> void:
	var slot := slots[at]
	if is_evolved(slot) and not bool(slot.get("evo_done", false)):
		slot["evo_done"] = true
		run_evolutions += 1
		var id: String = slot.id
		if id not in evolved_seen:
			evolved_seen.append(id)
		happened.emit(&"evolve", {"slot": at, "id": id, "name": EVOLUTIONS[id].name})


# ---------------------------------------------------------------- kamp ve son

func _arrive() -> void:
	if leg + 1 >= LEGS:
		_over(true)
		return
	state = "kamp"
	best = maxi(best, leg + 1)
	_heal(most_hp * (0.5 if is_boss_leg() else 0.18))
	rerolls = house("tezgah")
	offer = _roll()
	happened.emit(&"camp", {"leg": leg})
	store()


func reroll_camp() -> bool:
	if state != "kamp" or rerolls <= 0:
		return false
	rerolls -= 1
	offer = _roll()
	happened.emit(&"reroll", {"left": rerolls})
	return true


func _roll() -> Array[Dictionary]:
	var ids: Array = TILES.keys()
	ids.shuffle()
	var result: Array[Dictionary] = []
	for id: String in ids.slice(0, OFFER):
		result.append({"id": id, "lv": 2 if is_boss_leg() else 1})
	return result


## Taş yuvaya konur. Aynısının üstüne konursa Sv. artar (Sv.3'te EVRİM açılır), başkasının üstüne konursa onun yerine geçer.
func put(card: Dictionary, at: int) -> void:
	var old := slots[at]
	var same: bool = old.get("id", "") == card.id
	var new_lv := int(card.lv) + (int(old.lv) if same else 0)
	slots[at] = {"id": card.id, "lv": new_lv}
	if same and bool(old.get("evo_done", false)):
		slots[at]["evo_done"] = true
	if is_fusion(str(card.id)):
		slots[at]["fusion"] = true
	happened.emit(&"put", {"slot": at})
	_check_evolve(at)


func swap(a: int, b: int) -> void:
	if a == b or slots[a].has("tied") or slots[b].has("tied"):
		return
	var keep := slots[a]
	slots[a] = slots[b]
	slots[b] = keep
	happened.emit(&"put", {"slot": b})


func go_on() -> void:
	leg += 1
	_walk()


func _over(won: bool) -> void:
	state = "son"
	best = maxi(best, LEGS if won else leg)
	wins += int(won)
	happened.emit(&"over", {"won": won})
	store()


## Yan yana duran taşların ileri ve geri çiftleri: [ileri, geri]; yoksa "".
func pair_at(at: int) -> Array[String]:
	var next := (at + 1) % slots.size()
	var a: String = slots[at].get("id", "")
	var b: String = slots[next].get("id", "")
	return [a + "+" + b if PAIRS.has(a + "+" + b) else "", b + "+" + a if PAIRS.has(b + "+" + a) else ""]


## Sürükleme önizlemesi: a ile b yer değişirse hangi yeni çiftler / kaynaşmalar doğar?
func preview_swap(a: int, b: int) -> Dictionary:
	if a < 0 or b < 0 or a >= slots.size() or b >= slots.size() or a == b:
		return {"forward": [] as Array[Dictionary], "backward": [] as Array[Dictionary], "fusions": [] as Array[Dictionary]}
	if slots[a].has("tied") or slots[b].has("tied"):
		return {"forward": [] as Array[Dictionary], "backward": [] as Array[Dictionary], "fusions": [] as Array[Dictionary]}
	var keep_a := slots[a]
	var keep_b := slots[b]
	slots[a] = keep_b
	slots[b] = keep_a
	var fwd: Array[Dictionary] = []
	var bwd: Array[Dictionary] = []
	for i in slots.size():
		var both := pair_at(i)
		if both[0] != "":
			fwd.append({"slot": i, "pair": both[0], "name": PAIRS[both[0]].name})
		if both[1] != "":
			bwd.append({"slot": i, "pair": both[1], "name": PAIRS[both[1]].name})
	var fList := available_fusions(false)
	slots[a] = keep_a
	slots[b] = keep_b
	return {"forward": fwd, "backward": bwd, "fusions": fList}


# ---------------------------------------------------------------- kayıt (%100 eski W4Yol kaydıyla uyumlu)

func store() -> void:
	if not on_disk:
		return
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({
			"laces": laces, "houses": houses, "best": best, "wins": wins, "seen": seen,
			"evolved_seen": evolved_seen, "fusions_seen": fusions_seen,
			"events_seen": events_seen, "starter_tile": starter_tile,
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
	laces = maxi(0, _whole(data.get("laces")))
	best = clampi(_whole(data.get("best")), 0, LEGS)
	wins = maxi(0, _whole(data.get("wins")))
	var kept: Variant = data.get("houses")
	for item in HOUSES:
		houses[item.id] = clampi(_whole(kept.get(item.id)) if kept is Dictionary else 0, 0, int(item.most))
	seen.clear()
	if data.get("seen") is Array:
		for id: Variant in data.seen:
			if id is String and id not in seen:
				seen.append(id)
	evolved_seen.clear()
	if data.get("evolved_seen") is Array:
		for id: Variant in data.evolved_seen:
			if id is String and EVOLUTIONS.has(id) and id not in evolved_seen:
				evolved_seen.append(id)
	fusions_seen.clear()
	if data.get("fusions_seen") is Array:
		for id: Variant in data.fusions_seen:
			if id is String and FUSIONS.has(id) and id not in fusions_seen:
				fusions_seen.append(id)
	events_seen.clear()
	if data.get("events_seen") is Array:
		for id: Variant in data.events_seen:
			if id is String and ROAD_EVENTS.has(id) and id not in events_seen:
				events_seen.append(id)
	var st: Variant = data.get("starter_tile")
	if st is String and st in STARTER_CHOICES:
		starter_tile = st


static func _whole(value: Variant) -> int:
	return int(value) if (value is float or value is int) and is_finite(float(value)) else 0


# ---------------------------------------------------------------- akıllı robot

func bot() -> void:
	match state:
		"koy", "son":
			for turn in 24:
				var cheap := {}
				for item in HOUSES:
					if house(item.id) < int(item.most) and (cheap.is_empty() or house_cost(item) < house_cost(cheap)):
						cheap = item
				if cheap.is_empty() or not build(cheap):
					break
			start()
		"olay":
			# Olaylarda duruma göre akıllı seçim
			var ev_id: String = active_event.get("id", "")
			if ev_id == "bozuk_otomat":
				choose_event(1 if (laces >= 15 and hp < most_hp * 0.65) else 0)
			elif ev_id == "ruzgar_yokusu":
				choose_event(1 if hp < most_hp * 0.5 else 0)
			else:
				choose_event(0)
		"kamp":
			# Önce kampta uygun kaynaşma varsa yap (ÖRS varsa)
			var fList := available_fusions(false)
			for f in fList:
				fuse(int(f.a), int(f.b), false)
			var pick_res := _bot_pick_camp()
			# Eğer teklif zayıfsa ve yenileme hakkı varsa yenile
			if float(pick_res.score) < 2.2 and rerolls > 0:
				reroll_camp()
				pick_res = _bot_pick_camp()
			put(pick_res.card, int(pick_res.where))
			go_on()
		"yol":
			var tied := slots.any(func(slot: Dictionary) -> bool: return slot.has("tied"))
			var gum_warn := boss_warn.begins_with("SAKIZ")
			var bomb_close := foes.any(func(f: Dictionary) -> bool: return f.kind == "bomba" and f.hp <= 8.0 and f.x - x < 55.0)
			if tied or gum_warn or bomb_close:
				way = -1
			else:
				way = 1
			running = foes.is_empty() and breath > 0.3


func _bot_pick_camp() -> Dictionary:
	var top := -99.0
	var pick := offer[0]
	var where := 0
	for card in offer:
		for at in slots.size():
			var keep := slots[at]
			var score := 1.6 if keep.is_empty() else (1.5 if keep.get("id", "") == card.id else -0.6)
			if keep.get("id", "") == card.id and int(keep.lv) == 2:
				score += 1.4  # Sv.3 EVRİM bonusu
			if is_fusion(str(keep.get("id", ""))):
				score -= 5.0  # Kaynaşma taşını ezme!
			slots[at] = {"id": card.id, "lv": int(card.lv) + (int(keep.lv) if keep.get("id", "") == card.id else 0)}
			for i in slots.size():
				score += float(pair_at(i)[0] != "") * 1.4
			if not available_fusions(house("ors") > 0).is_empty():
				score += 1.8  # Kaynaşma hazırlığı
			slots[at] = keep
			score += {"kilic": 0.8, "tekme": 0.45, "corap": 0.45, "ates": 0.65, "kalkan": 0.35}.get(card.id, 0.0) + randf() * 0.3
			if score > top:
				top = score
				pick = card
				where = at
	return {"card": pick, "where": where, "score": top}
