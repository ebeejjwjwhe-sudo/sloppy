extends RefCounted
## SLOP BÜFE'nin altındaki sistem: MUTFAK HATTI. Katın kendisi w3_kat_bufe.gd, burada "k".
## Zincir: tezgâhta beş yer vardır, KARGO'dan seçilen aletler oraya konur -> verdiğin tabak müşteriye giderken aletlerin üstünden SOLDAN SAĞA geçer
## -> her alet bir TAT ekler ve kendi işini yapar -> tabakta yan yana gelen iki ayrı tat LEZZET olur (müşteriye bir şey olur), aynısı iki kere ÇİFT olur
## -> alet çalıştıkça ustalaşır, Sv.3 + geliştirme EVRİM -> Sv.2 aletin üstüne başka tattan alet KAYNAŞIR (iki tat, tek yer) -> iki ayrı kaynaşmış alet SON ALET.
## SIRA önemlidir: aletlere tıklayıp yerleri değiştirilir, kaynaşmış alet kendi içinde ters çevrilir.
## Tek tarif yeri burasıdır: KATALOG'un TARİFLER sekmesi, kart ipuçları ve denetim buradan okur. Bulunanlar DEX'e (note) yazılır.

const ORDER: Array[String] = ["aci", "tatli", "eksi", "tuzlu"]
const TATS: Dictionary = {
	"aci": {"name": "ACI", "tint": Color("ff5a3c")},
	"tatli": {"name": "TATLI", "tint": Color("ff8fd0")},
	"eksi": {"name": "EKŞİ", "tint": Color("b8e04a")},
	"tuzlu": {"name": "TUZLU", "tint": Color("8fd8ff")},
}
## Alet -> {tat, name, text, up: evrim için gereken geliştirme, evo, evo_text}. Sıra bufe_alet sayfasının sırasıdır.
const TOOLS: Dictionary = {
	"kart": {"tat": "aci", "name": "EKRAN KARTI IZGARASI", "text": "Tabak geçince ocaktaki köfteler de ısınır.", "up": "ates", "evo": "MADENCİ IZGARASI", "evo_text": "Boş gözlere köfte koyar, hepsini o an pişirir."},
	"tup": {"tat": "aci", "name": "YANGIN TÜPÜ", "text": "İçinde acı sos var. Sonraki alet iki kere çalışır.", "up": "ocak", "evo": "EJDER TÜPÜ", "evo_text": "Sonraki iki alet ikişer kere çalışır."},
	"kavanoz": {"tat": "tatli", "name": "ÇEREZ KAVANOZU", "text": "Tabaktaki her tat için para atar. Sona yakışır.", "up": "bahsis", "evo": "DİPSİZ KAVANOZ", "evo_text": "Her tat için iki kat para atar."},
	"fan": {"tat": "tatli", "name": "PAMUK ŞEKER FANI", "text": "En sabırsız müşteriye pamuk şeker üfler.", "up": "sabir", "evo": "ŞEKER FIRTINASI", "evo_text": "Bütün kuyruğun sabrını tazeler."},
	"blender": {"tat": "eksi", "name": "BLENDER", "text": "Kendinden önceki tadı bir kere daha ekler.", "up": "seri", "evo": "SONSUZ BLENDER", "evo_text": "Tabaktaki bütün tatları baştan ekler."},
	"fare": {"tat": "eksi", "name": "LİMON FARE", "text": "Kusursuz seriyi bir fazla sayar.", "up": "menu", "evo": "YEDİ DÜĞMELİ LİMON", "evo_text": "Seriyi üç fazla sayar. Yanlış tabak seriyi sıfırlamaz."},
	"buzluk": {"tat": "tuzlu", "name": "BUZLUK", "text": "Kuyruğun sabrını kısa süre dondurur.", "up": "derece", "evo": "BUZUL ÇAĞI", "evo_text": "Uzun dondurur. Donmuşken köfte yanmaz, herkes fazla öder."},
	"yazici": {"tat": "tuzlu", "name": "FİŞ YAZICISI", "text": "Dört tabakta bir, tabağın kopyasını başkasına yollar.", "up": "tabela", "evo": "FİŞ SELİ", "evo_text": "İki tabakta bir kopya yollar, kopya daha çok eder."},
}
## Yan yana iki ayrı tat. Sıra bufe_tat sayfasının sırasıdır. word: yemeğin adına eklenen.
const FLAVORS: Dictionary = {
	"aci+tatli": {"id": "karamel", "name": "KARAMEL PATLAMASI", "word": "KARAMELLİ", "text": "Yiyen patlar, karamel yandakilere sıçrar, onlar da öder.", "tint": Color("ffa04a")},
	"aci+eksi": {"id": "yangin", "name": "MİDE YANGINI", "word": "MİDE YAKAN", "text": "Yiyen ocağa alev üfler, köfteler çabuk pişer.", "tint": Color("ff6a2c")},
	"aci+tuzlu": {"id": "su", "name": "SU SU SU", "word": "SUSATAN", "text": "Yiyen üç bardak suya da para verir.", "tint": Color("4aa8ff")},
	"tatli+eksi": {"id": "kriz", "name": "ŞEKER KRİZİ", "word": "KRİZE SOKAN", "text": "Yiyen zıp zıp zıplar, bütün kuyruk eğlenir, sabır dolar.", "tint": Color("ffd23f")},
	"tatli+tuzlu": {"id": "bagim", "name": "BAĞIMLILIK", "word": "BAĞIMLILIK YAPAN", "text": "Yiyen kalkmaz, bir tabak daha ister, daha çok öder.", "tint": Color("ff5f8f")},
	"eksi+tuzlu": {"id": "tursu", "name": "TURŞU OLDU", "word": "TURŞULANMIŞ", "text": "Yiyen turşu olur. En uzun siparişten bir kat düşer, parası düşmez.", "tint": Color("8fd44a")},
}
const TWINS: Dictionary = {
	"aci": {"name": "ÇİFTE ACI", "text": "İki acı üst üste. Tabak bir kat daha değerlenir."},
	"tatli": {"name": "DİŞ ÇÜRÜTEN", "text": "Yiyen altın dişini tezgâhta bırakır."},
	"eksi": {"name": "YÜZ BURUŞTURAN", "text": "Seri bir fazla sayılır. Yüz hâlâ düzelmedi."},
	"tuzlu": {"name": "DENİZ SUYU", "text": "Kuyruk bir an donup kalır."},
}
const DISHES: Dictionary = {
	"dort": {"name": "DÖRT MEVSİM", "text": "Dört tat aynı tabakta. Dörtte bir fazla öder."},
	"saf": {"name": "TEK DERT", "text": "En az dört tat, hepsi aynı. İnat da bir lezzettir."},
	"hepsi": {"name": "HER ŞEY DAHİL", "text": "Altı lezzet tek tabakta. Yarısı kadar fazla eder, bütün kuyruk da öder."},
}
const MIXES: Dictionary = {
	"aci+tatli": {"name": "ÇİKOLATA VOLKANI", "text": "Tabak geçtikçe püskürür, kuyruktaki herkes yaladığına para verir.", "tint": Color("ffa04a")},
	"aci+eksi": {"name": "MİKRODALGA", "text": "Tabağı şişirir. Yiyen müşteri de şişer, şişen çok öder.", "tint": Color("ffd23f")},
	"aci+tuzlu": {"name": "ŞARJLI TUZLUK", "text": "Tabaktaki her ayrı lezzet parayı büyütür. Sona yakışır.", "tint": Color("ff9a86")},
	"tatli+eksi": {"name": "JÖLE TRAMBOLİN", "text": "Biten tabak zıplar, başka bir müşteriye daha düşer.", "tint": Color("a8f07a")},
	"tatli+tuzlu": {"name": "MISIR.ZIP", "text": "Açılır, tabağa iki rastgele tat daha saçar.", "tint": Color("fff2c0")},
	"eksi+tuzlu": {"name": "TURŞU MÜHRÜ", "text": "Üç tabakta bir GÜNÜN YEMEĞİ damgası basar. Kimse anlamaz.", "tint": Color("8fd44a")},
}
## İki kaynaşmış aletin ORTAK tadı belirler; ortak yoksa dört tat birden YAPAY ŞEF olur.
const LASTS: Dictionary = {
	"sef": {"tats": ["aci", "tatli", "eksi", "tuzlu"], "name": "YAPAY ŞEF v9", "text": "Üç saniyede bir tabağı kendi yapar, hattan geçirir. Dört tadı da ekler.", "tint": Color("7dff8a")},
	"yanardag": {"tats": ["aci", "tatli"], "name": "YANARDAĞ FIRIN", "text": "Dört tabakta bir patlar, bütün kuyruk aynı anda doyar.", "tint": Color("ff7a2c")},
	"dolap": {"tats": ["eksi", "tuzlu"], "name": "KARA BUZDOLABI", "text": "Her hesabın bir payını yutar. Altıncıda hepsini üç kat kusar.", "tint": Color("8f7aff")},
}
## KATALOG satırları. "huy_" olanlar hep açıktır; how: nasıl bulunur; does: ne yapar.
const RECIPES: Array[Dictionary] = [
	{"group": "TAT", "id": "huy_aci", "name": "ACI", "how": "Ekran Kartı Izgarası, Yangın Tüpü.", "does": "Bu aletlerden geçen tabak ACI olur.", "sheet": "bufe_tat", "frame": 0},
	{"group": "TAT", "id": "huy_tatli", "name": "TATLI", "how": "Çerez Kavanozu, Pamuk Şeker Fanı.", "does": "Bu aletlerden geçen tabak TATLI olur.", "sheet": "bufe_tat", "frame": 1},
	{"group": "TAT", "id": "huy_eksi", "name": "EKŞİ", "how": "Blender, Limon Fare.", "does": "Bu aletlerden geçen tabak EKŞİ olur.", "sheet": "bufe_tat", "frame": 2},
	{"group": "TAT", "id": "huy_tuzlu", "name": "TUZLU", "how": "Buzluk, Fiş Yazıcısı.", "does": "Bu aletlerden geçen tabak TUZLU olur.", "sheet": "bufe_tat", "frame": 3},
	{"group": "LEZZET", "id": "lez_karamel", "how": "Hatta ACI ile TATLI yan yana gelsin."},
	{"group": "LEZZET", "id": "lez_yangin", "how": "Hatta ACI ile EKŞİ yan yana gelsin."},
	{"group": "LEZZET", "id": "lez_su", "how": "Hatta ACI ile TUZLU yan yana gelsin."},
	{"group": "LEZZET", "id": "lez_kriz", "how": "Hatta TATLI ile EKŞİ yan yana gelsin."},
	{"group": "LEZZET", "id": "lez_bagim", "how": "Hatta TATLI ile TUZLU yan yana gelsin."},
	{"group": "LEZZET", "id": "lez_tursu", "how": "Hatta EKŞİ ile TUZLU yan yana gelsin."},
	{"group": "ÇİFT", "id": "cift_aci", "how": "Tabağa üst üste iki ACI gelsin."},
	{"group": "ÇİFT", "id": "cift_tatli", "how": "Tabağa üst üste iki TATLI gelsin."},
	{"group": "ÇİFT", "id": "cift_eksi", "how": "Tabağa üst üste iki EKŞİ gelsin."},
	{"group": "ÇİFT", "id": "cift_tuzlu", "how": "Tabağa üst üste iki TUZLU gelsin."},
	{"group": "TABAK", "id": "tabak_dort", "how": "Dört tat da aynı tabakta olsun."},
	{"group": "TABAK", "id": "tabak_saf", "how": "En az dört tat, hepsi aynı olsun. Yangın Tüpü ile Blender yardım eder."},
	{"group": "TABAK", "id": "tabak_hepsi", "how": "Altı lezzet tek tabakta. Kaynaşmış alet ve doğru sıra ister. Tıklayıp ters çevir."},
	{"group": "EVRİM", "id": "evrim_kart", "how": "Ekran Kartı Izgarası Sv.3 + HARLI ATEŞ."},
	{"group": "EVRİM", "id": "evrim_tup", "how": "Yangın Tüpü Sv.3 + OCAK GÖZÜ."},
	{"group": "EVRİM", "id": "evrim_kavanoz", "how": "Çerez Kavanozu Sv.3 + BAHŞİŞ KAVANOZU."},
	{"group": "EVRİM", "id": "evrim_fan", "how": "Pamuk Şeker Fanı Sv.3 + BEKLEME MÜZİĞİ."},
	{"group": "EVRİM", "id": "evrim_blender", "how": "Blender Sv.3 + ŞEF ŞAPKASI."},
	{"group": "EVRİM", "id": "evrim_fare", "how": "Limon Fare Sv.3 + MENÜ YAPRAĞI."},
	{"group": "EVRİM", "id": "evrim_buzluk", "how": "Buzluk Sv.3 + KÖFTE DERECESİ."},
	{"group": "EVRİM", "id": "evrim_yazici", "how": "Fiş Yazıcısı Sv.3 + YANIP SÖNEN TABELA."},
	{"group": "KAYNAŞMA", "id": "kay_aci+tatli", "how": "Sv.2 ACI aletin üstüne TATLI alet koy. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_aci+eksi", "how": "Sv.2 ACI aletin üstüne EKŞİ alet koy. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_aci+tuzlu", "how": "Sv.2 ACI aletin üstüne TUZLU alet koy. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_tatli+eksi", "how": "Sv.2 TATLI aletin üstüne EKŞİ alet koy. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_tatli+tuzlu", "how": "Sv.2 TATLI aletin üstüne TUZLU alet koy. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_eksi+tuzlu", "how": "Sv.2 EKŞİ aletin üstüne TUZLU alet koy. Tersi de olur."},
	{"group": "SON KAYNAŞMA", "id": "son_sef", "how": "Kaynaşmış iki alet, dört tat bir arada. Örnek: ACI+TATLI ile EKŞİ+TUZLU."},
	{"group": "SON KAYNAŞMA", "id": "son_yanardag", "how": "Kaynaşmış iki alet, ortak tatları ACI ya da TATLI."},
	{"group": "SON KAYNAŞMA", "id": "son_dolap", "how": "Kaynaşmış iki alet, ortak tatları EKŞİ ya da TUZLU."},
]

const SLOTS := 5
const FUSE := 2
const EVOLVE := 3
const NEED := 1
const MOST := 5
## Sv.1 -> 2, 2 -> 3... için aletten geçmesi gereken toplam tabak.
const XP_AT: Array[int] = [0, 8, 22, 50, 100]
const FULL := 12
const SHOW := 1.3
const BOX := Vector2(394, 214)
const ROLL_AREA := Rect2(224, 184, 96, 13)
const FIRST_BOX := 2
const MOST_BOXES := 3
const AUTO_OPEN := 9.0

var k: Node2D
## Beş yer: {} ya da {kind, lv, xp, evo, flip, flash, count}
var line: Array[Dictionary] = [{}, {}, {}, {}, {}]
## Yoldaki tabaklar.
var rides: Array[Dictionary] = []
## Açılmamış kargo, sıradakine kalan servis.
var boxes := 0
var till := FIRST_BOX
var box_age := 0.0
var offer: Array[String] = []
var hold := ""
var offer_age := 0.0
var rolls := 0
## Yer değiştirmek için kaldırılan alet; -1 yok.
var lifted := -1
## Kaynaşma gösterisi: {a, b, key, first, at, evo}; left > 0 iken mutfak durur.
var show: Dictionary = {}
## Kaç saniyedir yolda tabak yok: kargo son tabağın gösterisini kesmesin.
var _calm_for := 0.0
var show_left := 0.0
var freeze := 0.0
## Hattan geçip varan tabak sayısı (ölçüm).
var landed := 0
var last_name := ""

var _opened := 0
var _chef := 4.0
var _fridge := 0.0
var _fridge_count := 0
## Su paraları: {guest, left, wait, value}
var _drips: Array[Dictionary] = []
var _check := 0.0
var _bang := 0.0


# ---------------------------------------------------------------- tarifler

static func pair(a: String, b: String) -> String:
	return a + "+" + b if ORDER.find(a) < ORDER.find(b) else b + "+" + a


static func tats_of(tool: Dictionary) -> Array:
	if tool.is_empty():
		return []
	if TOOLS.has(tool.kind):
		return [TOOLS[tool.kind].tat]
	var list: Array = (LASTS[tool.kind].tats as Array).duplicate() if LASTS.has(tool.kind) else Array(str(tool.kind).split("+"))
	if bool(tool.get("flip", false)):
		list.reverse()
	return list


static func last_of(a: String, b: String) -> String:
	for tat: String in a.split("+"):
		if tat in b.split("+"):
			return "yanardag" if tat in ["aci", "tatli"] else "dolap"
	return "sef"


static func is_kind(kind: String) -> bool:
	return TOOLS.has(kind) or MIXES.has(kind) or LASTS.has(kind)


static func info(kind: String) -> Dictionary:
	return MIXES[kind] if MIXES.has(kind) else LASTS[kind] if LASTS.has(kind) else TOOLS[kind]


static func make(kind: String, level := 1, evo := false) -> Dictionary:
	return {"kind": kind, "lv": level, "xp": XP_AT[level - 1], "evo": evo, "flip": false, "flash": 0.0, "count": 0}


func known(entry: String) -> bool:
	return k.game.progress.dex.has("bufe:" + entry)


## Kaynaşmışın adı; bulunmadıysa söylenmez.
func title(kind: String) -> String:
	if TOOLS.has(kind):
		return TOOLS[kind].name
	return info(kind).name if known(("son_" if LASTS.has(kind) else "kay_") + kind) else "???"


func title_of(tool: Dictionary) -> String:
	return TOOLS[tool.kind].evo if bool(tool.evo) else info(tool.kind).name


func about(tool: Dictionary) -> String:
	return TOOLS[tool.kind].evo_text if bool(tool.evo) else info(tool.kind).text


## Eldeki alet bu yere konursa ne olur: "koy", "ayni", "besle", "kaynas", "sil", "dolu".
func what_if(held: String, tool: Dictionary) -> String:
	if tool.is_empty():
		return "koy"
	if not TOOLS.has(tool.kind):
		if TOOLS[held].tat in tats_of(tool):
			return "besle" if tool.lv < MOST else "dolu"
		return "sil"
	if tool.kind == held:
		return "ayni" if tool.lv < MOST else "dolu"
	return "kaynas" if tool.lv >= FUSE and TOOLS[held].tat != TOOLS[tool.kind].tat else "sil"


## Hatta iki ayrı kaynaşmış alet son alete hazır mı? {a, b, key} ya da boş.
func last_plan() -> Dictionary:
	for i in SLOTS:
		for j in range(i + 1, SLOTS):
			if line[i].is_empty() or line[j].is_empty() or not MIXES.has(line[i].kind) or not MIXES.has(line[j].kind) or line[i].kind == line[j].kind:
				continue
			var key := last_of(line[i].kind, line[j].kind)
			if not line.any(func(tool: Dictionary) -> bool: return not tool.is_empty() and tool.kind == key):
				return {"a": i, "b": j, "key": key}
	return {}


## Hattaki aletlerle, yerleri değişse de yapılabilecek lezzetler.
func can_make() -> Array:
	var have := chain_of(line)
	return FLAVORS.keys().filter(func(key: String) -> bool: return Array(key.split("+")).all(func(tat: String) -> bool: return tat in have))


func skill(tool: Dictionary) -> float:
	return 1.0 + 0.3 * (int(tool.lv) - 1)


func has_evo(kind: String) -> bool:
	return line.any(func(tool: Dictionary) -> bool: return not tool.is_empty() and tool.kind == kind and bool(tool.evo))


## Hattan geçen tabağın tat dizisi, aletlerin kendi numaraları olmadan (önizleme ve robot).
static func chain_of(of: Array[Dictionary]) -> Array:
	var list := []
	for tool in of:
		list.append_array(tats_of(tool))
	return list


## Bir müşterinin çıplak hesabı.
func unit(guest: Dictionary) -> float:
	return k._worth(guest) * k.PRICE * float(k.GUESTS[int(guest.g)].tip) * (1.0 + k.up("bahsis")) * sqrt(k.strength())


# ---------------------------------------------------------------- kayıt

func pack() -> void:
	k.game.progress.mutfak = line.map(func(tool: Dictionary) -> Array: return [] if tool.is_empty() else [tool.kind, tool.lv, tool.xp, tool.evo, tool.flip])


## Kayıttan kurar; kayıt yoksa ya da bozuksa iki başlangıç aleti: ilk serviste KARAMEL görünsün.
func unpack() -> void:
	var list: Array = k.game.progress.mutfak
	var fresh: Array[Dictionary] = []
	for row: Variant in list:
		if row is Array and row.is_empty():
			fresh.append({})
		elif row is Array and row.size() == 5 and row[0] is String and is_kind(row[0]):
			var tool := make(row[0], clampi(int(W3Progress._clean(row[1])), 1, MOST))
			tool.xp = clampi(int(W3Progress._clean(row[2])), 0, 9999)
			tool.evo = row[3] is bool and row[3] and TOOLS.has(row[0])
			tool.flip = row[4] is bool and row[4]
			fresh.append(tool)
	if fresh.size() != SLOTS or list.size() != SLOTS or fresh.all(func(tool: Dictionary) -> bool: return tool.is_empty()):
		fresh = [make("kart"), make("kavanoz"), {}, {}, {}]
	line = fresh


# ---------------------------------------------------------------- kargo ve yerleştirme

## Mutfak duruyor mu (seçim ya da gösteri)?
func busy() -> bool:
	return show_left > 0.0 or not offer.is_empty()


func can_open() -> bool:
	return boxes > 0 and not busy() and not k.wild() and not k.game.vardiya.calm()


func open() -> void:
	boxes -= 1
	box_age = 0.0
	_opened += 1
	rolls = 1
	lifted = -1
	hold = ""
	deal()
	k.play("dll_al", 0.9)
	k.fx.burst(BOX, Color("d9a566"), 18, 170.0)


## Üç kart: son alet hazırsa biri odur, biri hattakini büyütür ya da kaynaşır, eksik tat öne geçer.
func deal() -> void:
	offer.clear()
	offer_age = 0.0
	var plan := last_plan()
	if not plan.is_empty():
		offer.append(plan.key)
	var grows := TOOLS.keys().filter(func(kind: String) -> bool: return line.any(func(tool: Dictionary) -> bool: return not tool.is_empty() and what_if(kind, tool) in ["ayni", "besle", "kaynas"]))
	if not grows.is_empty():
		offer.append(grows.pick_random())
	var had := chain_of(line)
	var missing := TOOLS.keys().filter(func(kind: String) -> bool: return TOOLS[kind].tat not in had and kind not in offer)
	if not missing.is_empty() and offer.size() < 3:
		offer.append(missing.pick_random())
	while offer.size() < 3:
		var kind: String = TOOLS.keys().pick_random()
		if kind not in offer:
			offer.append(kind)


func card_area(n: int) -> Rect2:
	return Rect2(98 + n * 118, 52, 112, 128)


func slot_area(i: int) -> Rect2:
	return Rect2(136 + i * 48, 199, 44, 30)


func slot_at(i: int) -> Vector2:
	return slot_area(i).get_center()


func _slot_under(at: Vector2) -> int:
	for i in SLOTS:
		if slot_area(i).grow(2.0).has_point(at):
			return i
	return -1


func step_offer(delta: float) -> void:
	offer_age += delta
	# Uçuşan yazılar kartların önüne geçmesin.
	k.fx.visible = false
	if offer_age < (0.5 if hold.is_empty() else 0.2):
		return
	var pad: W3Pad = k.pad
	if hold.is_empty():
		if rolls > 0 and (pad.fill or pad.tap and ROLL_AREA.has_point(pad.aim)):
			rolls -= 1
			deal()
			k.play("ret", 1.2)
			return
		if pad.alt:
			offer.clear()
			k.pay(BOX, 1.5 * k._side())
			k.fx.word(BOX - Vector2(0, 16), "İADE", RetroUI.TEXT_LIGHT, 10)
			return
		var pick := pad.digit - 1
		if pad.tap:
			for n in offer.size():
				if card_area(n).has_point(pad.aim):
					pick = n
		if pick >= 0 and pick < offer.size():
			k.play("al")
			offer_age = 0.0
			if LASTS.has(offer[pick]):
				offer.clear()
				finish_last()
			else:
				hold = offer[pick]
		return
	if pad.alt:
		hold = ""
		offer_age = 0.3
		return
	var spot := pad.digit - 1
	if pad.tap:
		spot = _slot_under(pad.aim)
	if spot >= 0 and spot < SLOTS and place(hold, spot):
		hold = ""
		offer.clear()


## Aleti yerine koyar; yer doluysa ve büyümezse olmaz.
func place(kind: String, i: int) -> bool:
	var what := what_if(kind, line[i])
	if what == "dolu":
		k.play("ret")
		k.fx.word(slot_at(i) - Vector2(0, 18), "EN ÜST SEVİYE", RetroUI.ACCENT_RED, 10)
		return false
	k.note(kind, slot_at(i))
	match what:
		"koy", "sil":
			line[i] = make(kind)
			k.play("cit", 0.8)
		"ayni", "besle":
			_grow(i)
		"kaynas":
			var tool := line[i]
			var key := pair(TOOLS[kind].tat, TOOLS[tool.kind].tat)
			_present(tool.kind, kind, key, "kay_" + key, slot_at(i), tool.evo)
			# Soldan sağa: önce eskinin tadı, sonra gelenin.
			var flip: bool = tats_of(tool)[0] != key.get_slice("+", 0)
			line[i] = make(key, 2 if tool.evo or tool.lv >= 4 else 1)
			line[i].flip = flip
	line[i].flash = 0.6
	k.fx.ring(slot_at(i), TATS[TOOLS[kind].tat].tint, 36.0)
	k.jolt(3.0, 0.15)
	evolve()
	pack()
	return true


func finish_last() -> void:
	var plan := last_plan()
	if plan.is_empty():
		return
	var a := line[plan.a]
	var b := line[plan.b]
	_present(a.kind, b.kind, plan.key, "son_" + str(plan.key), slot_at(plan.a), false)
	line[plan.a] = make(plan.key, 2 if a.lv >= 3 and b.lv >= 3 else 1)
	line[plan.b] = {}
	# Bir yer boşaldı: yerine koyacak kargo hemen gelir.
	boxes = mini(MOST_BOXES, boxes + 1)
	box_age = 0.0
	pack()


func _grow(i: int) -> void:
	var tool := line[i]
	tool.lv = int(tool.lv) + 1
	tool.xp = maxi(int(tool.xp), XP_AT[int(tool.lv) - 1])
	tool.flash = 0.6
	k.play("basamak", 1.3, 100, -5.0)
	k.fx.word(slot_at(i) - Vector2(0, 18), "Sv.%d" % tool.lv, RetroUI.ACCENT_GREEN, 13)


func evolve() -> void:
	for i in SLOTS:
		var tool := line[i]
		if tool.is_empty() or bool(tool.evo) or int(tool.lv) < EVOLVE or not TOOLS.has(tool.kind) or k.lv(TOOLS[tool.kind].up) < NEED:
			continue
		tool.evo = true
		tool.count = 0
		tool.flash = 1.0
		k.note("evrim_" + str(tool.kind), slot_at(i))
		k.shout(TOOLS[tool.kind].evo, RetroUI.ACCENT_AMBER)
		k.play("buyuk_surum", 1.5)
		k.jolt(5.0, 0.3)
		k.fx.ring(slot_at(i), RetroUI.ACCENT_AMBER, 60.0, 0.5)
		k.fx.burst(slot_at(i), RetroUI.ACCENT_AMBER, 22, 190.0)
		pack()


func _present(a: String, b: String, key: String, entry: String, at: Vector2, evo: bool) -> void:
	show = {"a": a, "b": b, "key": key, "first": not known(entry), "at": at, "evo": evo}
	show_left = SHOW if not k.quiet else 0.0
	k.play("buyuk_surum", 1.1 if LASTS.has(key) else 1.35)
	k.jolt(9.0 if LASTS.has(key) else 5.0, 0.4)
	if k.quiet:
		k.note(entry, at)
	else:
		show["entry"] = entry


## Gösteri sırasında zaman: bulundu haberi birleşme anında gelir.
func step_show(delta: float) -> void:
	k.fx.visible = true
	show_left -= delta
	if show.has("entry") and 1.0 - show_left / SHOW > 0.36:
		k.note(show.entry, show.at)
		show.erase("entry")


## Bir tık tezgâhtaki kutuya ya da alete mi geldi?
func click(at: Vector2) -> bool:
	if boxes > 0 and at.distance_to(BOX) < 18.0:
		if can_open():
			open()
		return true
	var i := _slot_under(at)
	if i < 0:
		if lifted >= 0:
			lifted = -1
		return false
	if lifted < 0:
		if not line[i].is_empty():
			lifted = i
			k.play("al", 1.2, 60, -4.0)
		return true
	if lifted == i:
		# Aynı yere bırakmak kaynaşmış aleti ters çevirir.
		if not TOOLS.has(line[i].kind):
			line[i].flip = not bool(line[i].flip)
			line[i].flash = 0.4
			k.fx.word(slot_at(i) - Vector2(0, 18), "TERS ÇEVRİLDİ", RetroUI.ACCENT_AMBER, 10)
			k.play("dll_takas", 1.5)
	else:
		swap(lifted, i)
	lifted = -1
	pack()
	return true


func swap(a: int, b: int) -> void:
	var tool := line[a]
	line[a] = line[b]
	line[b] = tool
	for i: int in [a, b]:
		if not line[i].is_empty():
			line[i].flash = 0.4
	k.play("dll_takas")
	pack()


# ---------------------------------------------------------------- tabağın yolu

## Tabağı hatta bindirir. copy: yazıcının ya da şefin tabağı; seri ve kargo saymaz, kopya doğurmaz.
func send(guest: Dictionary, mult: float, clean: bool, items: Array, from: Vector2, start := 0, copy := false, base := {}) -> void:
	var ride := {"guest": guest, "mult": mult, "clean": clean, "items": items, "tats": [], "lez": {}, "twins": {}, "boost": 1.0, "twice": 0, "grow": 0.0, "bounce": 0.0, "label": false, "erupt": false, "streak": 0, "copy": copy, "a": from, "t": 0.0, "stop": -1, "queue": []}
	# Kopya, çıktığı yere kadarki tatları da taşır.
	for key: String in base:
		ride[key] = base[key]
	for i in range(start, SLOTS):
		if not line[i].is_empty():
			ride.queue.append(i)
	guest.state = "yolda"
	if ride.queue.is_empty():
		land(ride)
		return
	rides.append(ride)
	k.play("kay", 1.5, 60, 4.0)


func _goal(ride: Dictionary) -> Vector2:
	return slot_at(ride.queue[0]) - Vector2(0, 9) if not ride.queue.is_empty() else Vector2(ride.guest.x, 158)


func ride_at(ride: Dictionary) -> Vector2:
	var t: float = clampf(ride.t, 0.0, 1.0)
	return (ride.a as Vector2).lerp(_goal(ride), t) - Vector2(0, sin(t * PI) * (12.0 if ride.stop >= 0 and not ride.queue.is_empty() else 24.0))


func step(delta: float) -> void:
	k.fx.visible = true
	_calm_for = _calm_for + delta if rides.is_empty() else 0.0
	freeze = maxf(0.0, freeze - delta)
	_bang = maxf(0.0, _bang - delta)
	for tool in line:
		if not tool.is_empty():
			tool.flash = maxf(0.0, float(tool.flash) - delta)
	_check -= delta
	if _check <= 0.0:
		_check = 0.5
		evolve()
	if boxes > 0 and not k.wild():
		box_age += delta
		if k._plate.is_empty() and _calm_for > 1.0 and lifted < 0 and box_age > (0.6 if _opened == 0 else AUTO_OPEN):
			open()
			return
	var speed: float = sqrt(k.swift()) * (1.7 if k.wild() else 1.0)
	for ride: Dictionary in rides.duplicate():
		var leg := 0.16 if ride.stop < 0 or ride.queue.is_empty() else 0.12
		ride.t += delta * speed / leg
		if ride.t < 1.0:
			continue
		ride.a = _goal(ride)
		ride.t = 0.0
		if ride.queue.is_empty():
			for n in rides.size():
				if is_same(rides[n], ride):
					rides.remove_at(n)
					break
			land(ride)
		else:
			ride.stop = ride.queue.pop_front()
			if not line[ride.stop].is_empty():
				_visit(ride, ride.stop)
	for n in range(_drips.size() - 1, -1, -1):
		var drip := _drips[n]
		drip.wait -= delta
		if drip.wait <= 0.0:
			drip.wait = 0.22
			drip.left -= 1
			var at := Vector2(clampf(drip.guest.x, 20, 620), 140)
			k.pay(at, drip.value)
			k.fx.burst(at, FLAVORS["aci+tuzlu"].tint, 8, 90.0)
			if drip.left <= 0:
				_drips.remove_at(n)
	_step_chef(delta)


## YAPAY ŞEF: arada bir en sabırsız müşterinin tabağını kendi yapar.
func _step_chef(delta: float) -> void:
	for i in SLOTS:
		if line[i].is_empty() or line[i].kind != "sef":
			continue
		_chef -= delta * sqrt(skill(line[i]))
		if _chef > 0.0 or rides.size() >= 5:
			return
		var guest := _spare_guest()
		if guest.is_empty():
			return
		_chef = 3.0
		line[i].flash = 0.4
		k.fx.word(slot_at(i) - Vector2(0, 18), "SİPARİŞ HAZIR BİP", LASTS.sef.tint, 9)
		k.play("yuzde", 1.6, 200, -4.0)
		send(guest, 0.8, false, _plain_items(guest), slot_at(i) - Vector2(0, 14), 0, true)
		return


## Oyuncunun elindeki tabağa uymayan, bekleyen en sabırsız müşteri.
func _spare_guest() -> Dictionary:
	var pick := {}
	for guest: Dictionary in k._line:
		if k._waiting(guest) and int(guest.g) < k.CRITIC and not k._fits_started(guest) and (pick.is_empty() or guest.left < pick.left):
			pick = guest
	return pick


func _plain_items(guest: Dictionary) -> Array:
	return (guest.order as Array).map(func(food: int) -> Dictionary: return {"food": food, "cook": 1})


func _visit(ride: Dictionary, i: int) -> void:
	var tool := line[i]
	var times := 1
	if ride.twice > 0:
		ride.twice -= 1
		times = 2
		k.fx.word(slot_at(i) - Vector2(0, 26), "x2", TATS.aci.tint, 12)
	tool.flash = 0.25
	for n in times:
		for tat: String in tats_of(tool):
			taste(ride, tat, slot_at(i))
		_work(ride, tool, i)
	if not ride.copy:
		tool.xp += 1
		if int(tool.lv) < MOST and int(tool.xp) >= XP_AT[int(tool.lv)]:
			_grow(i)
			evolve()


## Tabağa bir tat ekler; bir öncekiyle LEZZET ya da ÇİFT olur.
func taste(ride: Dictionary, tat: String, at: Vector2) -> void:
	if ride.tats.size() >= FULL:
		return
	var was: String = ride.tats[-1] if not ride.tats.is_empty() else ""
	ride.tats.append(tat)
	ride.boost += 0.05
	k.play("kon", 1.2 + 0.08 * ride.tats.size(), 20, -4.0)
	k.fx.burst(at - Vector2(0, 8), TATS[tat].tint, 5, 80.0, Vector2(0, -50))
	if was == "":
		return
	if was == tat:
		ride.boost += 0.12 if tat != "aci" else 0.24
		ride.twins[tat] = int(ride.twins.get(tat, 0)) + 1
		k.note("cift_" + tat, at)
		return
	var key := pair(was, tat)
	var row: Dictionary = FLAVORS[key]
	ride.boost += 0.18 if not ride.lez.has(key) else 0.07
	# Bilinen lezzetlerin adı kalabalık etmesin: tabak başına en çok iki yazı.
	if not ride.lez.has(key) and (ride.lez.size() < 2 or not known("lez_" + str(row.id))):
		k.fx.word(at - Vector2(0, 14 + 9 * (ride.lez.size() % 2)), row.name, row.tint, 9)
	ride.lez[key] = int(ride.lez.get(key, 0)) + 1
	k.note("lez_" + str(row.id), at)
	k.job_kind("lezzet", row.id)


## Aletin kendi işi.
func _work(ride: Dictionary, tool: Dictionary, i: int) -> void:
	var at := slot_at(i)
	var power := skill(tool)
	var evo: bool = tool.evo
	match str(tool.kind):
		"kart":
			ride.boost += (0.18 if evo else 0.1) * power
			for n in 1 + k.lv("ocak"):
				if evo and k._stove[n] < k.RAW_TIME:
					k._stove[n] = k.RAW_TIME
				elif k._stove[n] >= 0.0 and k._stove[n] < k.RAW_TIME:
					k._stove[n] = minf(k.RAW_TIME, k._stove[n] + 0.8 * power)
				else:
					continue
				k.fx.spores(at, k._burner(n), TATS.aci.tint)
		"tup":
			ride.twice = maxi(ride.twice, 2 if evo else 1)
			ride.boost += 0.03 * power
		"kavanoz":
			k.pay(at - Vector2(0, 10), unit(ride.guest) * 0.05 * power * ride.tats.size() * (2.0 if evo else 1.0) * (0.5 if ride.copy else 1.0))
		"fan":
			var low := {}
			for guest: Dictionary in k._line:
				if not k._waiting(guest):
					continue
				if evo:
					_calm(guest, 3.0 * power, at)
				elif low.is_empty() or guest.left / guest.full < low.left / low.full:
					low = guest
			if not low.is_empty():
				_calm(low, 3.0 * power, at)
		"blender":
			var had: Array = ride.tats.slice(0, -1)
			if had.is_empty():
				return
			for tat: String in had if evo else [had[-1]]:
				taste(ride, tat, at)
			ride.boost += 0.04 * power
		"fare":
			ride.streak += 3 if evo else 1
			ride.boost += 0.04 * power
		"buzluk":
			freeze = maxf(freeze, (2.6 if evo else 1.3) * power)
			ride.boost += 0.04 * power
		"yazici":
			tool.count += 1
			if ride.copy or int(tool.count) % (2 if evo else 4) != 0:
				return
			var other := _spare_guest()
			if not other.is_empty():
				k.fx.word(at - Vector2(0, 16), "KOPYA", TATS.tuzlu.tint, 11)
				k.play("kopya", 1.3, 100, -6.0)
				send(other, ride.mult * (0.7 if evo else 0.5) * sqrt(power), false, _plain_items(other), at, i + 1, true, {"tats": ride.tats.duplicate(), "lez": ride.lez.duplicate(), "boost": ride.boost})
		"aci+tatli":
			for guest: Dictionary in k._line:
				if k._waiting(guest):
					k.fx.spores(at, Vector2(guest.x, 150), MIXES["aci+tatli"].tint)
					k.pay(Vector2(guest.x, 140), unit(guest) * 0.07 * power * (0.5 if ride.copy else 1.0))
			k.fx.burst(at, Color("8a4b36"), 16, 170.0, Vector2(0, -120))
			k.play("patla", 1.7, 200, -10.0)
		"aci+eksi":
			ride.grow += 0.3 * power
			ride.boost += 0.1 * power
			k.fx.word(at - Vector2(0, 16), "DİNG!", MIXES["aci+eksi"].tint, 11)
		"aci+tuzlu":
			ride.boost += 0.07 * power * ride.lez.size()
			k.play("sok", 1.5, 100, -8.0)
		"tatli+eksi":
			ride.bounce = minf(1.0, float(ride.bounce) + 0.4 * power)
		"tatli+tuzlu":
			for n in 2:
				taste(ride, ORDER.filter(func(tat: String) -> bool: return tat != ride.tats[-1]).pick_random(), at)
			ride.boost += 0.05 * power
			k.fx.burst(at, Color("fff2c0"), 14, 180.0, Vector2(0, -90))
			k.play("pit", 1.4, 40)
		"eksi+tuzlu":
			tool.count += 1
			ride.boost += 0.05 * power
			if int(tool.count) % 3 == 0:
				ride.label = true
				k.fx.word(at - Vector2(0, 16), "ŞLAK! GÜNÜN YEMEĞİ", MIXES["eksi+tuzlu"].tint, 10)
				k.play("tokat", 0.9, 100)
		"yanardag":
			ride.boost += 1.0 * power
			tool.count += int(not ride.copy)
			if int(tool.count) >= 4 and not ride.copy:
				tool.count = 0
				ride.erupt = true
				k.fx.burst(at, LASTS.yanardag.tint, 26, 240.0, Vector2(0, -160))
				k.jolt(6.0, 0.3)
				k.play("patla", 0.8)
		"sef":
			ride.boost += 0.4 * power
		"dolap":
			ride.boost += 0.3 * power


func _calm(guest: Dictionary, seconds: float, from: Vector2) -> void:
	guest.left = minf(guest.full, guest.left + seconds)
	k.fx.spores(from, Vector2(guest.x, 146), TATS.tatli.tint)


# ---------------------------------------------------------------- müşteri yedi

## Tabak vardı: önce lezzetler müşteriye bir şey yapar, sonra hesap gelir.
func land(ride: Dictionary) -> void:
	var guest: Dictionary = ride.guest
	var at := Vector2(guest.x, 158)
	guest.state = "bekler"
	landed += 1
	var mult: float = ride.mult * ride.boost * _dish(ride, guest) * _love(ride, guest)
	guest.grow = minf(2.6, float(guest.grow) + ride.grow)
	guest.label = ride.label
	for key: String in ride.lez:
		_react(key, mini(2, ride.lez[key]), guest, ride)
	if ride.twins.has("tatli"):
		k.pay(at - Vector2(0, 20), unit(guest) * 0.12)
	if ride.twins.has("tuzlu"):
		freeze = maxf(freeze, 0.7)
	if ride.clean:
		k._streak += ride.streak + int(ride.twins.has("eksi"))
	_name(ride, guest)
	k._feed(guest, mult, ride.clean, not ride.copy)
	guest.label = false
	if k.wild() or ride.erupt:
		# Coşkuda ve yanardağda bir tabak bütün kuyruğu doyurur.
		for other: Dictionary in k._line.duplicate():
			if k._waiting(other) and not is_same(other, guest):
				k.fx.spores(at, Vector2(other.x, 150), Color("ffc93a"))
				k._feed(other, mult * (0.4 if k.wild() else 0.8), ride.clean and k.wild(), false)
		k.jolt(3.0, 0.15)
	elif ride.bounce > 0.0:
		var other := _spare_guest()
		if not other.is_empty() and not is_same(other, guest):
			k.fx.spores(at, Vector2(other.x, 150), MIXES["tatli+eksi"].tint)
			k.fx.word(Vector2(other.x, 128), "BOİNG", MIXES["tatli+eksi"].tint, 12)
			k.play("zipla", 0.8, 100, 3.0)
			k._feed(other, mult * ride.bounce * 0.6, false, false)
	for i in SLOTS:
		if not line[i].is_empty() and line[i].kind == "dolap" and not ride.tats.is_empty():
			_swallow(i, unit(guest) * mult)
	if not ride.copy and not k.wild():
		till -= 1
		if k._is("gurme") and k._gurme != "" and ride.lez.has(k._gurme):
			till = maxi(0, till - 2)
			k.fx.word(at - Vector2(0, 32), "GURME TAM İSABET!", FLAVORS[k._gurme].tint, 11)
			k.play("yuzde", 1.3, 80)
		if till <= 0:
			till = mini(8, 4 + _opened)
			if boxes < MOST_BOXES:
				boxes += 1
				box_age = 0.0
				k.play("paket_dogdu", 1.0, 100, 8.0)
				k.fx.word(BOX - Vector2(0, 20), "KARGO!", RetroUI.ACCENT_AMBER, 13)


## KARA BUZDOLABI: payı biriktirir, altıncıda üç kat verir.
func _swallow(i: int, worth: float) -> void:
	_fridge += worth * 0.16
	_fridge_count += 1
	line[i].count = _fridge_count
	if _fridge_count < 6:
		return
	k.pay(slot_at(i) - Vector2(0, 14), _fridge * 3.0 * skill(line[i]), true)
	k.fx.ring(slot_at(i), LASTS.dolap.tint, 110.0, 0.5)
	k.fx.burst(slot_at(i), LASTS.dolap.tint, 28, 260.0, Vector2(0, -120))
	k.fx.word(slot_at(i) - Vector2(0, 26), "GEĞĞĞRK", LASTS.dolap.tint, 14)
	k.play("mo", 0.6)
	k.jolt(7.0, 0.3)
	_fridge = 0.0
	_fridge_count = 0


## Tabağın bütünü: dört tat, tek tat, altı lezzet.
func _dish(ride: Dictionary, guest: Dictionary) -> float:
	var at := Vector2(guest.x, 150)
	var kinds := ORDER.filter(func(tat: String) -> bool: return tat in ride.tats).size()
	if kinds == 1 and ride.tats.size() >= 4:
		k.note("tabak_saf", at)
		return 1.6
	if kinds < 4:
		return 1.0
	k.note("tabak_dort", at)
	if ride.lez.size() < FLAVORS.size():
		return 1.25
	k.note("tabak_hepsi", at)
	for other: Dictionary in k._line:
		if k._waiting(other) and not is_same(other, guest):
			k.pay(Vector2(other.x, 140), unit(other) * 0.2)
	if _bang <= 0.0:
		_bang = 9.0
		k.shout("HER ŞEY DAHİL!", RetroUI.ACCENT_AMBER)
	k.fx.burst(at, Color.from_hsv(randf(), 0.6, 1.0), 30, 230.0)
	k.jolt(5.0, 0.25)
	k.play("sihir", 1.2, 200)
	return 1.5


## Müşterinin sevdiği tat tabakta kaç kere varsa o kadar sever.
func _love(ride: Dictionary, guest: Dictionary) -> float:
	var many: int = mini(3, ride.tats.count(guest.get("love", "")))
	if many > 0:
		k.fx.word(Vector2(guest.x, 112), "SEVDİ" if many == 1 else "BAYILDI", TATS[guest.love].tint, 9 + many)
	return 1.0 + 0.15 * many


func _react(key: String, power: int, guest: Dictionary, ride: Dictionary) -> void:
	var at := Vector2(guest.x, 150)
	var row: Dictionary = FLAVORS[key]
	guest.look = row.id
	guest.look_age = 0.0
	match str(row.id):
		"karamel":
			k.fx.burst(at, row.tint, 20, 200.0, Vector2(0, -80))
			k.play("patla", 1.5, 150, -9.0)
			for other: Dictionary in k._line:
				if k._waiting(other) and not is_same(other, guest) and absf(other.x - guest.x) < 125.0:
					k.fx.spores(at, Vector2(other.x, 150), row.tint)
					k.pay(Vector2(other.x, 140), unit(other) * 0.13 * power)
		"yangin":
			for n in 1 + k.lv("ocak"):
				if k._stove[n] >= 0.0 and k._stove[n] < k.RAW_TIME:
					k._stove[n] = minf(k.RAW_TIME, k._stove[n] + 1.5 * power)
				k.fx.spores(at, k._burner(n), row.tint)
			k.play("roket", 1.6, 150, -10.0)
		"su":
			_drips.append({"guest": guest, "left": 3, "wait": 0.1, "value": unit(guest) * 0.05 * power})
		"kriz":
			for other: Dictionary in k._line:
				if k._waiting(other):
					other.left = minf(other.full, other.left + 2.0 * power)
			k.fx.ring(at, row.tint, 90.0, 0.35)
		"bagim":
			if not ride.copy and not bool(guest.get("hooked", false)) and int(guest.g) < k.CRITIC and not k.wild() and not bool(guest.ghost):
				guest.hooked = true
				guest.plates = int(guest.plates) + 1
				guest.bonus = minf(6.0, float(guest.bonus) * 1.2)
		"tursu":
			var long := {}
			for other: Dictionary in k._line:
				if k._waiting(other) and not is_same(other, guest) and int(other.g) < k.CRITIC and (other.order as Array).size() > maxi(2, (long.order as Array).size() if not long.is_empty() else 0) and not k._fits_started(other):
					long = other
			if not long.is_empty():
				(long.order as Array).remove_at(1)
				k.fx.word(Vector2(long.x, 100), "bir kat turşu oldu", row.tint, 9)
				k.fx.spores(at, Vector2(long.x, 90), row.tint)


## KARAMELLİ MİDE YAKAN SLOPBURGER: yenen tabağın adı.
func _name(ride: Dictionary, guest: Dictionary) -> void:
	if ride.lez.is_empty():
		return
	var words := PackedStringArray()
	for key: String in ride.lez.keys().slice(-2):
		words.append(FLAVORS[key].word)
	words.append(str(k.DISHES[int(guest.dish)].name) if int(guest.dish) >= 0 else "DÜĞÜN PASTASI")
	last_name = " ".join(words)
	if not ride.copy and not k.quiet and ride.lez.size() < FLAVORS.size():
		var half: float = k.BOLD.get_string_size(last_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x * 0.5 + 6.0
		k.fx.word(Vector2(clampf(guest.x, half, 640.0 - half), 98), last_name, FLAVORS[ride.lez.keys()[-1]].tint, 9, 1.3)


# ---------------------------------------------------------------- robot

func _rate(of: Array[Dictionary]) -> float:
	var tats := chain_of(of)
	var seen := {}
	var sum := 0.05 * tats.size()
	for n in range(1, tats.size()):
		if tats[n] == tats[n - 1]:
			sum += 0.12
		else:
			sum += 0.18 if not seen.has(pair(tats[n], tats[n - 1])) else 0.07
			seen[pair(tats[n], tats[n - 1])] = true
	for tool in of:
		if not tool.is_empty():
			sum += (1.1 if LASTS.has(tool.kind) else 0.35 if MIXES.has(tool.kind) else 0.3 if bool(tool.evo) else 0.06) * skill(tool)
	return sum * (1.5 if seen.size() == 6 else 1.25 if ORDER.all(func(tat: String) -> bool: return tat in tats) else 1.0)


## Hat, bu yere bu alet konsaydı.
func imagine(kind: String, i: int) -> Array[Dictionary]:
	var of: Array[Dictionary] = []
	of.assign(line.map(func(tool: Dictionary) -> Dictionary: return tool.duplicate()))
	match what_if(kind, line[i]):
		"koy", "sil":
			of[i] = make(kind)
		"ayni", "besle":
			of[i].lv += 1
		"kaynas":
			var key := pair(TOOLS[kind].tat, TOOLS[line[i].kind].tat)
			of[i] = make(key)
			of[i].flip = tats_of(line[i])[0] != key.get_slice("+", 0)
	return of


## Orta karar oyuncu: kargoyu açar, en çok lezzet vereni çoğu zaman bulur. Doğru dönerse bu karede başka iş yapmaz.
func bot() -> bool:
	if show_left > 0.0:
		return true
	if offer.is_empty():
		if can_open() and k._plate.is_empty():
			k.pad.fill = true
			return true
		return false
	if offer_age < 0.8:
		return true
	if hold.is_empty():
		for n in offer.size():
			if LASTS.has(offer[n]):
				k.pad.digit = n + 1
				return true
	var best := -1.0
	var pick := 0
	for n in offer.size():
		var kind := offer[n] if hold.is_empty() else hold
		if LASTS.has(kind):
			continue
		for i in SLOTS:
			if what_if(kind, line[i]) == "dolu":
				continue
			var score := _rate(imagine(kind, i)) * randf_range(0.85, 1.15)
			if score > best:
				best = score
				pick = n if hold.is_empty() else i
	k.pad.digit = pick + 1
	return true


# ---------------------------------------------------------------- çizim

func icon(kind: String, evo: bool, at: Vector2, size: float, tint := Color.WHITE, turn := 0.0) -> void:
	var n := TOOLS.keys().find(kind)
	if n >= 0:
		n += TOOLS.size() if evo else 0
	elif MIXES.has(kind):
		n = 16 + MIXES.keys().find(kind)
	else:
		n = 22 + LASTS.keys().find(kind)
	k._put("bufe_alet", n, at, size / (30.0 * W3Art.PX), tint, turn)


func tat_icon(tat: String, at: Vector2, size: float, tint := Color.WHITE) -> void:
	k._put("bufe_tat", ORDER.find(tat), at, size / (30.0 * W3Art.PX), tint)


func flavor_icon(a: String, b: String, at: Vector2, size: float) -> void:
	var n := 10 + ORDER.find(a)
	var entry := "cift_" + a
	if a != b:
		n = 4 + FLAVORS.keys().find(pair(a, b))
		entry = "lez_" + str(FLAVORS[pair(a, b)].id)
	if known(entry):
		k._put("bufe_tat", n, at, size / (30.0 * W3Art.PX))
	else:
		k.draw_circle(at, size * 0.42, RetroUI.INK_BLACK)
		k.text(at + Vector2(0, 4), "?", 10, RetroUI.ACCENT_AMBER, true, 0)


func draw_line_of(of: Array[Dictionary], live := true) -> void:
	k.draw_rect(Rect2(131, 197, 246, 35), RetroUI.INK_BLACK)
	k.draw_rect(Rect2(133, 199, 242, 31), Color("39415a"))
	for i in 11:
		k.draw_rect(Rect2(135 + fposmod(i * 22.0 + k.clock * 14.0, 236.0), 227, 9.0 if i * 22 < 236 else 0.0, 2), Color("5d6a8c"))
	var was := ""
	var was_x := 0.0
	for i in SLOTS:
		var area := slot_area(i)
		var tool := of[i]
		var at := slot_at(i)
		var hot: bool = area.has_point(k.pad.aim)
		k.draw_rect(area.grow(-1.0), Color("4a5475") if hot else Color("2c334a"))
		if tool.is_empty():
			k.draw_rect(area.grow(-4.0), Color("4a5475"), false, 1.0)
			k.text(at + Vector2(0, 4), str(i + 1), 10, Color("5d6a8c"), true, 0)
			continue
		var tats := tats_of(tool)
		for n in tats.size():
			k.draw_rect(Rect2(area.position.x + 2 + n * 40.0 / tats.size(), area.end.y - 4, 40.0 / tats.size(), 3), TATS[tats[n]].tint)
		var flash: float = tool.flash
		if flash > 0.0:
			k.draw_circle(at, 22.0, Color(TATS[tats[0]].tint, minf(0.6, flash * 1.5)))
		if not live or lifted != i:
			icon(tool.kind, tool.evo, at + Vector2(0, -3.0 - 7.0 * minf(0.3, flash)), 29.0 + 14.0 * minf(0.4, flash))
		for n in int(tool.lv):
			k.draw_rect(Rect2(area.position.x + 2 + n * 5, area.position.y + 1, 4, 3), RetroUI.INK_BLACK)
			k.draw_rect(Rect2(area.position.x + 2.5 + n * 5, area.position.y + 1.5, 3, 2), RetroUI.ACCENT_AMBER)
		if tool.kind in ["yanardag", "dolap"]:
			k.text(area.end + Vector2(-9, -6), "%d/%d" % [tool.count, 4 if tool.kind == "yanardag" else 6], 7, RetroUI.TEXT_LIGHT)
		# İki aletin arası: hangi lezzet doğuyor?
		if was != "":
			var spot := Vector2((was_x + area.position.x) * 0.5, 232)
			k.draw_circle(spot, 8.0, RetroUI.INK_BLACK)
			flavor_icon(was, tats[0], spot, 14.0)
		was = tats[-1]
		was_x = area.end.x


func draw_low() -> void:
	draw_line_of(line)
	if boxes > 0:
		var hop := 3.0 * absf(sin(k.clock * 5.0))
		var body := Rect2(BOX - Vector2(15, 11 + hop), Vector2(30, 24))
		k.draw_rect(Rect2(BOX + Vector2(-14, 12), Vector2(30, 3)), Color(0, 0, 0, 0.3))
		k.box(body, Color("c98f58"))
		k.draw_rect(Rect2(body.position + Vector2(12, 0), Vector2(6, 24)), Color("f0dcae"))
		k.draw_rect(Rect2(body.position, Vector2(30, 2)), Color("e8b87e"))
		k.text(BOX + Vector2(0, 4 - hop), "[F]", 11, RetroUI.ACCENT_AMBER if fmod(k.clock, 0.5) < 0.3 else Color.WHITE)
		k.text(BOX + Vector2(0, -15 - hop), "KARGO" if boxes == 1 else "KARGO x%d" % boxes, 9, RetroUI.ACCENT_AMBER)
		if _opened > 0 and not k.wild():
			var left := AUTO_OPEN - box_age
			if left <= 2.0:
				var share := clampf(left / 2.0, 0.0, 1.0)
				var mid := BOX - Vector2(0, hop)
				k.draw_arc(mid, 19.0, -PI * 0.5, -PI * 0.5 + TAU, 24, RetroUI.INK_BLACK, 4.0)
				if share > 0.0:
					k.draw_arc(mid, 19.0, -PI * 0.5, -PI * 0.5 + TAU * share, 24, RetroUI.ACCENT_RED if int(k.clock * 12.0) % 2 == 0 else RetroUI.ACCENT_AMBER, 2.5)
	if k._is("gurme") and k._gurme != "":
		var row: Dictionary = FLAVORS[k._gurme]
		var parts: PackedStringArray = k._gurme.split("+")
		var words := "GURME İSTİYOR: %s + %s" % [TATS[parts[0]].name, TATS[parts[1]].name]
		var wide: float = k.BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 30.0
		var badge := Rect2(roundf(320.0 - wide * 0.5), 55, wide, 18)
		k.draw_rect(badge.grow(1.5), row.tint)
		k.draw_rect(badge, RetroUI.HEADER_DARK)
		flavor_icon(parts[0], parts[1], Vector2(badge.position.x + 12, badge.position.y + 9), 14.0)
		k.text(Vector2(badge.position.x + 22 + (wide - 22) * 0.5, badge.position.y + 13), words, 10, row.tint, true, 0)


func draw_rides() -> void:
	for ride in rides:
		var at := ride_at(ride)
		k._ellipse(at + Vector2(0, 5), Vector2(19, 4.5), RetroUI.INK_BLACK)
		k._ellipse(at + Vector2(0, 4.5), Vector2(17.5, 3.5), Color("eef2f6") if not ride.copy else Color("bfe6ff"))
		var y := 1.0
		for item: Dictionary in ride.items.slice(0, 9):
			if int(item.food) <= 7:
				k._slab(int(item.food), at + Vector2(0, y), 0.56, int(item.cook))
				y -= 4.8
		var n: int = ride.tats.size()
		for i in n:
			tat_icon(ride.tats[i], at + Vector2((i - (n - 1) * 0.5) * 9.0, y - 6.0 - 2.0 * sin(k.clock * 9.0 + i)), 12.0)


## Lezzetin müşteriye yaptığı.
func look_tint(guest: Dictionary, tint: Color) -> Color:
	match str(guest.get("look", "")):
		"karamel":
			return tint * Color(1.0, 0.72, 0.42)
		"yangin":
			return tint * Color(1.0, 0.5, 0.4)
		"su":
			return tint * Color(0.6, 0.85, 1.0)
		"kriz":
			return Color.from_hsv(fposmod(k.clock * 1.6, 1.0), 0.45, 1.0)
		"bagim":
			return tint * Color(1.0, 0.72, 0.86)
		"tursu":
			return tint * Color(0.6, 1.0, 0.45)
	return tint


func draw_look(guest: Dictionary, at: Vector2) -> void:
	var look: String = guest.get("look", "")
	if look == "":
		return
	var way := 1.0 if guest.state == "gider" else -1.0
	match look:
		"yangin":
			for i in 7:
				var far := fposmod(k.clock * 3.0 + i / 7.0, 1.0)
				k.draw_circle(at + Vector2(way * (18.0 + far * 46.0), -6.0 + 5.0 * sin(i * 2.0 + k.clock * 20.0) * far), 3.0 + 5.0 * far, Color(Color("ffe07a").lerp(Color("ff4a2c"), far), 0.9 - 0.8 * far))
		"su":
			for i in 5:
				var fall := fposmod(k.clock * 1.6 + i * 0.2, 1.0)
				k.draw_circle(at + Vector2(-16 + i * 8, -26.0 + fall * 50.0), 2.4, Color(0.5, 0.8, 1.0, 1.0 - fall))
		"karamel":
			for i in 4:
				var x := -15.0 + i * 10.0
				k.draw_rect(Rect2(at + Vector2(x, -24), Vector2(5, 10.0 + 9.0 * absf(sin(k.clock * 1.4 + i)))), Color("c8742a"))
		_:
			k._put("bufe_tat", 4 + ["karamel", "yangin", "su", "kriz", "bagim", "tursu"].find(look), at + Vector2(0, -34.0 - 3.0 * absf(sin(k.clock * 6.0))), 0.9)


## Hattın son hali ne verir: tat, lezzet, tat, lezzet... dizisi.
func draw_chain(of: Array[Dictionary], y: float) -> void:
	var tats := chain_of(of)
	var wide: float = minf(20.0, 400.0 / maxf(1.0, tats.size() * 2.0 - 1.0))
	var x := 320.0 - (tats.size() * 2 - 2) * wide * 0.5
	var fresh := {}
	k.draw_rect(Rect2(108, y - 14, 424, 40), Color(RetroUI.HEADER_DARK, 0.95))
	for n in tats.size():
		tat_icon(tats[n], Vector2(x + n * 2 * wide, y), minf(17.0, wide * 1.1))
		if n + 1 < tats.size():
			flavor_icon(tats[n], tats[n + 1], Vector2(x + (n * 2 + 1) * wide, y), minf(17.0, wide * 1.1))
			if tats[n] != tats[n + 1]:
				fresh[pair(tats[n], tats[n + 1])] = true
	k.text(Vector2(320, y + 21), "BU HAT %d TAT, %d AYRI LEZZET VERİR" % [tats.size(), fresh.size()], 9, RetroUI.ACCENT_GREEN if fresh.size() >= 3 else RetroUI.TEXT_LIGHT)


func hint(kind: String) -> Array:
	if LASTS.has(kind):
		return ["İKİ ALET TEK OLUR", Color("7a2fb0")]
	var rank := 0
	var mates := 0
	var room := false
	for tool in line:
		match what_if(kind, tool):
			"ayni":
				rank = maxi(rank, tool.lv)
			"kaynas":
				mates += 1
			"koy":
				room = true
	if rank >= EVOLVE - 1:
		var need: String = TOOLS[kind].up
		return ["EVRİMLEŞİR!", RetroUI.PEN_RED] if k.lv(need) >= NEED else ["EVRİM: %s AL" % W3Kats.row("bufe", need).name, RetroUI.PEN_RED]
	if mates > 0:
		return ["%d ALETLE KAYNAŞIR" % mates, Color("7a2fb0")]
	if rank > 0:
		return ["ÜSTÜNE KOY: Sv.%d" % (rank + 1), Color("23704a")]
	if TOOLS[kind].tat not in chain_of(line):
		return ["YENİ TAT: %s" % TATS[TOOLS[kind].tat].name, Color("23704a")]
	return ["BOŞ YERE KOY", Color("23704a")] if room else ["", Color.WHITE]


func draw_high() -> void:
	if lifted >= 0:
		icon(line[lifted].kind, line[lifted].evo, k.pad.aim, 32.0)
		_strip("TIKLA: YER DEĞİŞTİR" if TOOLS.has(line[lifted].kind) else "TIKLA: YER DEĞİŞTİR   AYNI YERE: TERS ÇEVİR")
	elif offer.is_empty():
		var i := _slot_under(k.pad.aim)
		if i >= 0 and not line[i].is_empty():
			var tool := line[i]
			var head := "%s  Sv.%d" % [title_of(tool), tool.lv]
			if TOOLS.has(tool.kind) and not bool(tool.evo):
				head += "   EVRİM: Sv.%d + %s" % [EVOLVE, W3Kats.row("bufe", TOOLS[tool.kind].up).name]
			k.draw_rect(Rect2(108, 241, 304, 30), RetroUI.INK_BLACK)
			k.draw_rect(Rect2(110, 243, 300, 26), RetroUI.HEADER_DARK)
			var size := 9
			while size > 6 and k.BOLD.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > 292.0:
				size -= 1
			k.text(Vector2(260, 254), head, size, RetroUI.ACCENT_AMBER)
			k._small(Vector2(260, 265), about(tool), RetroUI.TEXT_LIGHT)
	else:
		_draw_offer()
	if show_left > 0.0:
		_draw_show()


func _strip(words: String) -> void:
	var wide: float = k.BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 14.0
	k.draw_rect(Rect2(254 - wide * 0.5, 242, wide, 15), RetroUI.INK_BLACK)
	k.text(Vector2(254, 253), words, 9, RetroUI.ACCENT_AMBER, true, 0)


func _draw_offer() -> void:
	k.draw_rect(Rect2(-12, 22, 664, 350), Color(0.06, 0.03, 0.08, 0.78))
	var spot := _slot_under(k.pad.aim)
	if hold.is_empty():
		k.text(Vector2(272, 43), "KARGO: BİR ALET SEÇ", 14, RetroUI.ACCENT_AMBER)
		for n in offer.size():
			_draw_card(n)
		if rolls > 0:
			k.box(ROLL_AREA, RetroUI.PANEL_BEIGE if not ROLL_AREA.has_point(k.pad.aim) else RetroUI.ACCENT_AMBER)
			k.text(ROLL_AREA.get_center() + Vector2(0, 4), "[F] YENİLE", 9, RetroUI.TEXT_DARK, true, 0)
		draw_line_of(line)
		draw_chain(line, 254)
		k.text(Vector2(320, 296), "Tabak aletlerden soldan sağa geçer. Yan yana iki ayrı tat LEZZET olur.", 9, RetroUI.TEXT_LIGHT)
		k.text(Vector2(320, 309), "SAĞ TIK: hiçbirini istemem", 8, RetroUI.TEXT_DIM)
		return
	k.text(Vector2(320, 60), TOOLS[hold].name, 16, TATS[TOOLS[hold].tat].tint)
	k.text(Vector2(320, 76), TOOLS[hold].text, 9, RetroUI.TEXT_LIGHT)
	icon(hold, false, Vector2(320, 112), 56.0 + 3.0 * sin(k.clock * 5.0))
	k.text(Vector2(320, 158), "NEREYE?  1-5 ya da tıkla", 12, RetroUI.ACCENT_AMBER)
	var able := spot >= 0 and what_if(hold, line[spot]) != "dolu"
	var dream := imagine(hold, spot) if able else line
	draw_line_of(line)
	for i in SLOTS:
		var what := what_if(hold, line[i])
		var tint: Color = {"kaynas": Color("d79bff"), "ayni": RetroUI.ACCENT_GREEN, "besle": RetroUI.ACCENT_GREEN, "koy": RetroUI.ACCENT_AMBER}.get(what, RetroUI.ACCENT_RED)
		k.draw_rect(slot_area(i).grow(0.5 + (1.0 if i == spot else 0.0) * sin(k.clock * 9.0)), tint, false, 2.5 if i == spot else 1.5)
		var words: String = {"kaynas": "KAYNAŞIR", "ayni": "BÜYÜR", "besle": "BÜYÜR", "koy": "BOŞ", "sil": "SİLER", "dolu": "DOLU"}[what]
		k.text(slot_at(i) - Vector2(0, 19), words, 8, tint)
	if able and what_if(hold, line[spot]) == "kaynas":
		k.text(Vector2(320, 176), "= " + title(dream[spot].kind), 12, Color("d79bff"))
	draw_chain(dream, 254)
	k.text(Vector2(320, 300), "MOR: KAYNAŞIR   YEŞİL: BÜYÜR   KIRMIZI: ESKİSİNİ SİLER   SAĞ TIK: geri", 9, RetroUI.TEXT_LIGHT)
	icon(hold, false, k.pad.aim, 24.0)


func _draw_card(n: int) -> void:
	var kind := offer[n]
	var last := LASTS.has(kind)
	var area := card_area(n)
	var rise := 1.0 - pow(1.0 - clampf(offer_age * 5.0 - n * 0.4, 0.0, 1.0), 3.0)
	area.position.y -= 40.0 * (1.0 - rise)
	var hot := area.has_point(k.pad.aim)
	var tint: Color = LASTS[kind].tint if last else TATS[TOOLS[kind].tat].tint
	k.draw_rect(area.grow(4.0 if hot else 2.5), tint if hot else RetroUI.INK_BLACK)
	k.draw_rect(area, RetroUI.PANEL_BEIGE)
	k.draw_rect(Rect2(area.position, Vector2(area.size.x, 15)), tint.darkened(0.45))
	var name_now: String = TOOLS[kind].name if not last else "SON KAYNAŞMA"
	var size := 9
	while size > 6 and k.BOLD.get_string_size(name_now, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > area.size.x - 6.0:
		size -= 1
	k.text(area.position + Vector2(area.size.x * 0.5, 11), name_now, size, RetroUI.TEXT_LIGHT, true, 2)
	var middle := area.position + Vector2(area.size.x * 0.5, 43)
	k.draw_circle(middle, 23.0, tint.lightened(0.5))
	var words: String = info(kind).text
	if last:
		var plan := last_plan()
		if not plan.is_empty():
			icon(line[plan.a].kind, false, middle - Vector2(25, 0), 30.0)
			icon(line[plan.b].kind, false, middle + Vector2(25, 0), 30.0)
			k.text(middle + Vector2(0, 5), "+", 14, RetroUI.TEXT_DARK, true, 0)
		if not known("son_" + kind):
			words = "Ne çıkacağını kaynaştırınca görürsün."
	else:
		icon(kind, false, middle, 38.0 + 2.0 * sin(k.clock * 5.0 + n))
		tat_icon(TOOLS[kind].tat, area.position + Vector2(area.size.x - 13, 28), 19.0)
	k.draw_multiline_string(k.THIN, area.position + Vector2(6, 77), words, HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 12, 9, 4, RetroUI.TEXT_DARK)
	k.text(area.position + Vector2(9, 27), str(n + 1), 11, RetroUI.PEN_RED, true, 0)
	var tip := hint(kind)
	if tip[0] != "":
		k.draw_rect(Rect2(area.position + Vector2(0, 112), Vector2(area.size.x, 16)), Color(tip[1], 0.16))
		size = 9
		while size > 6 and k.BOLD.get_string_size(tip[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > area.size.x - 6.0:
			size -= 1
		k.text(area.position + Vector2(area.size.x * 0.5, 123), tip[0], size, tip[1], true, 0)


func _draw_show() -> void:
	var t := 1.0 - show_left / SHOW
	var mid := Vector2(320, 176)
	k.draw_rect(Rect2(-12, 22, 664, 350), Color(0.08, 0.03, 0.05, 0.76))
	var row := info(show.key)
	var hit := 0.36
	if t < hit:
		var pull := 1.0 - pow(t / hit, 3.0)
		for n in 2:
			var kind: String = show.a if n == 0 else show.b
			var at := mid + Vector2((-1.0 if n == 0 else 1.0) * 190.0 * pull, sin(t * 40.0) * 3.0)
			for tat: String in tats_of({"kind": kind}):
				k.draw_circle(at, 34.0, Color(TATS[tat].tint, 0.25))
			icon(kind, n == 0 and show.evo, at, 54.0)
		return
	var age := (t - hit) / (1.0 - hit)
	var tints: Array = tats_of({"kind": show.key}).map(func(tat: String) -> Color: return TATS[tat].tint)
	for i in 16:
		var a := i * TAU / 16.0 + age * 0.8
		k.draw_colored_polygon(PackedVector2Array([mid, mid + Vector2.from_angle(a - 0.09) * 260.0, mid + Vector2.from_angle(a) * 270.0, mid + Vector2.from_angle(a + 0.09) * 260.0]), Color(tints[i % tints.size()], 0.3))
	var pop := 1.0 + 0.6 * pow(maxf(0.0, 1.0 - age * 3.0), 2.0)
	k.draw_circle(mid, 52.0 * pop, Color(tints[0], 0.35))
	icon(show.key, false, mid, 84.0 * pop)
	k.text(mid + Vector2(0, -66), "SON KAYNAŞMA" if LASTS.has(show.key) else "KAYNAŞMA", 12, RetroUI.TEXT_LIGHT)
	k.text(mid + Vector2(0, 66), row.name, 22, RetroUI.ACCENT_AMBER)
	k.text(mid + Vector2(0, 84), row.text, 9, RetroUI.TEXT_LIGHT)
	if show.first:
		k.text(mid + Vector2(0, 102), "İLK KEZ! KATALOG'a yazıldı.", 10, RetroUI.ACCENT_GREEN)
	if age < 0.2:
		k.draw_rect(Rect2(-12, 22, 664, 350), Color(1, 1, 1, 0.9 * (1.0 - age * 5.0)))
