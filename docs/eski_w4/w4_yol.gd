class_name W4Yol
extends RefCounted
## WORLD 4: YÜRÜ BAKALIM (KIRKAYAK). Oyunun kuralı (çizimsiz). Esin: Walk Hero (kendi yürüyen kahraman, sürü, üç kartlı seviye, yol insanları, köy).
## Türü kıran tek kural: silahın AYAKLARINDIR. Kahraman bir ayakkabıdır, çorabından bacak çıkar; yere basan ayak ateş eder.
## Her bacak aynı sıklıkta basar, yani bacak arttıkça ateş sıklaşır. Komşu aynı ayakkabılar ÇİFT olur, komşu tabanlıklar tepkimeye girer.
## Konumlar oyun pikselidir: head = kafanın yeri, bacaklar arkasında dizilir. Can yoldadır, BAĞCIK köyde kalır.

## form: throw en yakına uçar, stomp dibini ezer, line delip geçer, disc gider gelir, pool birikinti, push dalga, chain sıçrar, drop gökten iner.
const SHOES: Dictionary[String, Dictionary] = {
	"terlik": {"name": "TERLİK", "text": "En yakındakinin suratına uçar.", "form": "throw", "dmg": 9.0, "reach": 220.0, "after": 0, "tint": Color("4a8fe8")},
	"bot": {"name": "BOT", "text": "Dibindekileri ezer ve iter.", "form": "stomp", "dmg": 7.0, "reach": 52.0, "knock": 24.0, "after": 0, "tint": Color("b07a4a")},
	"topuklu": {"name": "TOPUKLU", "text": "Önündeki herkesi deler geçer.", "form": "line", "dmg": 6.0, "reach": 210.0, "after": 0, "tint": Color("e02a5a")},
	"paten": {"name": "PATEN", "text": "Gider, döner, yolda biçer.", "form": "disc", "dmg": 4.5, "reach": 190.0, "after": 0, "tint": Color("38c8b8")},
	"cizme": {"name": "ÇİZME", "text": "Birikinti bırakır. Basan yanar, yavaşlar.", "form": "pool", "dmg": 3.0, "reach": 30.0, "life": 4.0, "after": 0, "tint": Color("f4c820")},
	"palet": {"name": "PALET", "text": "Dalga atar, sürüyü geri süpürür.", "form": "push", "dmg": 4.0, "reach": 150.0, "knock": 58.0, "after": 1, "tint": Color("38b060")},
	"isikli": {"name": "IŞIKLI", "text": "Yıldırımı beş kişiye sıçrar.", "form": "chain", "dmg": 5.0, "reach": 200.0, "hits": 5, "after": 1, "tint": Color("ff4fa0")},
	"takunya": {"name": "TAKUNYA", "text": "En kalabalığın tepesine iner.", "form": "drop", "dmg": 13.0, "reach": 40.0, "hits": 1, "after": 2, "tint": Color("d8883c")},
}
const ORDER: Array[String] = ["terlik", "bot", "topuklu", "paten", "cizme", "palet", "isikli", "takunya"]
## Sv.3'te ayakkabı huy değiştirir: yazanlar üstteki satırın yerine geçer.
const EVOLVED: Dictionary[String, Dictionary] = {
	"terlik": {"name": "GÜDÜMLÜ TERLİK", "text": "Dört surat gezer, öyle döner.", "hits": 4},
	"bot": {"name": "DEPREM BOTU", "text": "İki yanda yüz elli pikseli sallar.", "reach": 150.0, "both": true},
	"topuklu": {"name": "ÇİVİ GECESİ", "text": "Önü de arkayı da deler.", "reach": 330.0, "both": true, "dmg": 8.0},
	"paten": {"name": "TESTERE PATEN", "text": "Uçta durup öğütür, sonra döner.", "stay": 1.1},
	"cizme": {"name": "SEL ÇİZMESİ", "text": "Göl olur, içine çeker.", "reach": 58.0, "life": 5.5, "pull": true},
	"palet": {"name": "TSUNAMİ", "text": "Üç kat vuran dev dalga.", "dmg": 12.0, "reach": 260.0, "knock": 90.0},
	"isikli": {"name": "DİSKO", "text": "On kişiyi çarpar, sersemletir.", "hits": 10, "stun": 0.5, "reach": 280.0},
	"takunya": {"name": "HAMAM YAĞMURU", "text": "Üç takunya birden iner.", "hits": 3},
}
## İki evrimleşmiş ayakkabı tek bacakta kaynar, öbür bacak boşalır.
const FUSED: Dictionary[String, Dictionary] = {
	"natir": {"name": "NATIR", "text": "Yedi terlik gökten, tam surata.", "from": ["terlik", "takunya"], "form": "drop", "dmg": 34.0, "reach": 46.0, "hits": 7, "tint": Color("e8486a")},
	"buldozer": {"name": "BULDOZER", "text": "Sürüyü iki yana kürer.", "from": ["bot", "palet"], "form": "push", "dmg": 40.0, "reach": 300.0, "knock": 120.0, "both": true, "tint": Color("ffb820")},
	"paratoner": {"name": "PARATONER", "text": "Deldiği herkesten yıldırım çıkar.", "from": ["topuklu", "isikli"], "form": "line", "dmg": 24.0, "reach": 360.0, "both": true, "spark": 6, "tint": Color("8fd8ff")},
	"giyotin": {"name": "GİYOTİN", "text": "Dönen bıçak. Durduğu yerde öğütür.", "from": ["paten", "topuklu"], "form": "disc", "dmg": 20.0, "reach": 240.0, "stay": 1.8, "tint": Color("e8ecf8")},
	"tost": {"name": "HAVUZDA TOST", "text": "Göle tost makinesi düştü.", "from": ["cizme", "isikli"], "form": "pool", "dmg": 20.0, "reach": 90.0, "life": 5.0, "pull": true, "stun": 0.25, "tint": Color("fff080")},
	"pist": {"name": "BUZ PİSTİ", "text": "Yer buz. Kayan düşer, düşen kırılır.", "from": ["paten", "cizme"], "form": "pool", "dmg": 14.0, "reach": 110.0, "life": 6.0, "stun": 0.45, "tint": Color("8fe0ff")},
}
const FUSE_ORDER: Array[String] = ["natir", "buldozer", "paratoner", "giyotin", "tost", "pist"]
const SOLES: Dictionary[String, Dictionary] = {
	"kor": {"name": "KOR", "text": "Vurduğunu yakar.", "tint": Color("ff6b2c")},
	"camur": {"name": "ÇAMUR", "text": "Vurduğunu yavaşlatır.", "tint": Color("b07a4a")},
	"cereyan": {"name": "CEREYAN", "text": "Üç vuruşta bir çarpar.", "tint": Color("ffe23a")},
	"koku": {"name": "KOKU", "text": "Birikir, ölünce yanına bulaşır.", "tint": Color("9ad83a")},
}
const SOLE_ORDER: Array[String] = ["kor", "camur", "cereyan", "koku"]
## İki ayrı tabanlık aynı düşmanda buluşunca. Anahtar SOLE_ORDER sırasıyladır.
const REACTIONS: Dictionary[String, Dictionary] = {
	"kor+camur": {"name": "TUĞLA", "text": "Pişer, donar. Sonraki vuruş iki kat."},
	"kor+cereyan": {"name": "SİGORTA", "text": "Atar, yanındakileri de götürür."},
	"kor+koku": {"name": "GAZ", "text": "Koku birikmişse büyük patlar."},
	"camur+cereyan": {"name": "ÇARPILMA", "text": "Çamurlu herkes aynı anda çarpılır."},
	"camur+koku": {"name": "BATAKLIK", "text": "Altında kokan bir göl açılır."},
	"cereyan+koku": {"name": "FENALIK", "text": "Fenalaşır, geri kaçar, yolundakine çarpar."},
}
## Boss devrilince üçünden biri seçilir, koşu boyunca bir kuralı değiştirir.
const RELICS: Dictionary[String, Dictionary] = {
	"yayli": {"name": "YAYLI TABAN", "text": "Tuttuğun ayak üç değil beş kat birikir."},
	"iz": {"name": "ÇİFT İZ", "text": "Her iz iki kez patlar."},
	"volan": {"name": "VOLAN", "text": "Tuttuğun ayak basınca TEPİN dolar."},
	"ayna": {"name": "AYNA TABAN", "text": "Sana vuran kendi canından olur."},
	"dikis": {"name": "ÇİFT DİKİŞ", "text": "ÇİFT ayakkabılar bir de yankı basar."},
	"sicak": {"name": "SICAK ÇORAP", "text": "Her on beş ezikte 1 can."},
}
const RELIC_ORDER: Array[String] = ["yayli", "iz", "volan", "ayna", "dikis", "sicak"]
## Deftere ilk kez yazılan şeyin bağcık ödülü.
const FOUND_PAY: Dictionary[String, int] = {"shoe": 3, "sole": 3, "relic": 5, "evo": 8, "react": 8, "fuse": 15}
const TALENTS: Dictionary[String, Dictionary] = {
	"nasir": {"name": "NASIR", "text": "En çok can +12, can da dolar."},
	"tempo": {"name": "TEMPO", "text": "Ayaklar %10 sık basar."},
	"numara": {"name": "NUMARA BÜYÜT", "text": "Her vuruş %12 sert."},
}
const HOUSES: Array[Dictionary] = [
	{"id": "firin", "name": "FIRIN", "text": "Can +15", "cost": 20, "grow": 1.75, "most": 6},
	{"id": "demirci", "name": "DEMİRCİ", "text": "Her vuruş +%15", "cost": 25, "grow": 1.75, "most": 6},
	{"id": "taban", "name": "BACAKÇI", "text": "Bir bacak fazla çıkarsın", "cost": 50, "grow": 2.8, "most": 3},
	{"id": "ip", "name": "İPLİKÇİ", "text": "Bağcık +%25", "cost": 30, "grow": 2.0, "most": 4},
	{"id": "nefes", "name": "FISKİYE", "text": "Koşu nefesi +%35", "cost": 25, "grow": 2.0, "most": 3},
	{"id": "vitrin", "name": "KUTUCU", "text": "Seçimde bir kart fazla", "cost": 90, "grow": 4.0, "most": 2},
	{"id": "kokucu", "name": "KOKUCU", "text": "Bir ayağın tabanlıkla başlar", "cost": 45, "grow": 2.2, "most": 3},
	{"id": "can", "name": "ÇANCI", "text": "TEPİN %20 çabuk dolar", "cost": 35, "grow": 2.0, "most": 4},
	{"id": "tek", "name": "SOL TEK", "text": "Kuyruğa geçer, sondan başa basar", "cost": 400, "grow": 2.5, "most": 3, "after": 1},
]
const FOES: Dictionary[String, Dictionary] = {
	"corap": {"hp": 7.0, "hit": 2.0, "every": 1.3, "speed": 40.0, "xp": 1, "row": 0},
	"guvercin": {"hp": 5.0, "hit": 1.5, "every": 1.0, "speed": 74.0, "xp": 1, "row": 1, "fly": true},
	"duba": {"hp": 30.0, "hit": 5.0, "every": 2.2, "speed": 25.0, "xp": 4, "row": 2},
	"solucan": {"hp": 8.0, "hit": 2.0, "every": 1.2, "speed": 38.0, "xp": 1, "row": 3},
	"kurbaga": {"hp": 7.0, "hit": 3.0, "every": 1.5, "speed": 62.0, "xp": 1, "row": 4},
	"camur": {"hp": 38.0, "hit": 6.0, "every": 2.3, "speed": 22.0, "xp": 5, "row": 5},
	"toz": {"hp": 8.0, "hit": 2.0, "every": 1.0, "speed": 46.0, "xp": 1, "row": 6},
	"fare": {"hp": 7.0, "hit": 3.0, "every": 1.1, "speed": 82.0, "xp": 1, "row": 7},
	"dolap": {"hp": 46.0, "hit": 7.0, "every": 2.4, "speed": 23.0, "xp": 6, "row": 8},
	"kutu": {"hp": 20.0, "hit": 0.0, "every": 9.0, "speed": 46.0, "xp": 3, "row": 9},
	"hirsiz": {"hp": 16.0, "hit": 0.0, "every": 9.0, "speed": 96.0, "xp": 3, "row": 10},
	"bomba": {"hp": 14.0, "hit": 5.0, "every": 0.9, "speed": 34.0, "xp": 2, "row": 11},
	"kapak": {"hp": 26.0, "hit": 5.0, "every": 2.0, "speed": 28.0, "xp": 5, "row": 12, "lid": 9},
	"dugum": {"hp": 2600.0, "hit": 5.0, "every": 2.2, "speed": 26.0, "xp": 0, "row": 0, "boss": "DÜĞÜM", "weak": "kor", "hard": "cereyan", "tricks": [["bagla", "kirbac"], ["bagla", "kirbac", "cek"]]},
	"sakiz": {"hp": 12500.0, "hit": 6.0, "every": 2.2, "speed": 24.0, "xp": 0, "row": 1, "boss": "SAKIZ", "weak": "camur", "hard": "kor", "tricks": [["balon", "yapis"], ["balon", "cal", "yapis"]]},
	"soltek": {"hp": 22000.0, "hit": 5.0, "every": 2.0, "speed": 30.0, "xp": 0, "row": 2, "boss": "SOL TEK", "weak": "koku", "hard": "camur", "tricks": [["dus", "ayna"], ["dus", "ayna", "suru"], ["dalga", "suru", "ayna", "dus"]]},
}
const BOSSES: Array[String] = ["dugum", "sakiz", "soltek"]
const PLACES: Array[String] = ["KALDIRIM", "ÇAMUR", "MERDİVEN ALTI"]
const CROWD: Array[Array] = [["corap", "corap", "corap", "guvercin", "guvercin", "duba"], ["solucan", "solucan", "solucan", "kurbaga", "kurbaga", "camur"], ["toz", "toz", "toz", "fare", "fare", "dolap"]]
## Yol insanları: her birinde iki teklif, ikincisi risklidir.
const TRAVELERS: Array[Dictionary] = [
	{"id": "kunduraci", "name": "KUNDURACI", "say": "Bırak şu ayağı, çivisi gevşemiş.", "a": "En iyi ayakkabın +1 Sv.", "b": "En kötü üç ayakkabın +1 Sv. Can %25 gider."},
	{"id": "eskici", "name": "ESKİCİ", "say": "Eskiyi alırım, yeniyi satarım. Hangisi hangisi, sorma.", "a": "Sv.2 bir ayakkabı seç", "b": "Bütün ayakkabılar rastgele değişir, hepsi +1 Sv."},
	{"id": "kokucu", "name": "KOKUCU", "say": "Bu koku ayaktan gelmiyor canım, ruhtan.", "a": "İki ayağa rastgele tabanlık", "b": "Her ayağa rastgele tabanlık. Peşine sürü takılır."},
	{"id": "falci", "name": "TABAN FALCISI", "say": "Tabanında uzun bir yol görüyorum. Bir de sakız.", "a": "Canın yarısı dolar", "b": "Hemen iki bacak çıkar. Canın yarısı gider."},
]
const GOAL := 3300.0
const WALK := 22.0
const BACK := 84.0
const PERIOD := 1.5
const PITCH := 22.0
const MOST_LEGS := 12
const CAP := 64
const HP := 60.0
const EVO := 3
## Aynı anda en çok bu kadar ayak havada tutulur; her atlanan basış LOAD kadar ekler.
const HOLD := 3
const LOAD := 1.3
## Huylu düşmanlar, geldikleri yere göre.
const ODD: Array[String] = ["hirsiz", "bomba", "kapak"]
## Bir bacak en çok bu kadar güçlenir; kartlar böylece bacaklara yayılır.
const TOP := 5
## Sürünün canı: yerin başındaki kat ve sonuna kadar kaça katlandığı. Boss canı ayrıdır.
const FORCE: Array[Vector2] = [Vector2(1.5, 7.5), Vector2(13.0, 3.2), Vector2(34.0, 2.5)]
const SAVE := "user://sloppy_world4.json"

signal happened(event: StringName, detail: Dictionary)

var on_disk := true
# Kalıcı
var laces := 0
var houses: Dictionary[String, int] = {}
## Yenilen Boss sayısının rekoru (0..3); yeni ayakkabıları da bu açar.
var best := 0
var wins := 0
var seen: Array[String] = []
var speed := 1
# Koşu: koy, yol, sec (kart), durak (yol insanı), son
var state := "koy"
var place := 0
var x := 0.0
var hp := HP
var most_hp := HP
## {id, lv, sole, tied (uyuşuk süre), up (havada tutuluyor), load (biriken basış)}; id "" çıplak ayaktır.
var legs: Array[Dictionary] = []
var cursor := -1
var beat := 0.0
var way := 1
var running := false
var breath := 1.0
var air := 0.0
var rage := 0.0
var level := 0
var xp := 0.0
var talents: Dictionary[String, int] = {}
var foes: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var pools: Array[Dictionary] = []
var zones: Array[Dictionary] = []
## Tabanlıklı ayağın yerde bıraktığı iz: {x, hit, age, lit (fitil), again}. Geri kaçınca önde kalanlar patlar.
var prints: Array[Dictionary] = []
var relics: Array[String] = []
var offer: Array[Dictionary] = []
var traveler := -1
var rush := 0.0
var glue := 0.0
var clock := 0.0
var kills := 0
var steps := 0
var tally: Dictionary[String, float] = {}
var _spawn_in := 1.0
var _marks: Array[String] = []
var _landing := false
var _safe := 0.0
var _boxes := 0
var _met: Array[int] = []
var _pending: Array[int] = []
## Ölçüm: yer başına yenen hasar, [sürü, Boss].
var _retreat := 0.0
var pain: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]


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


## Köyde görünen dükkânlar: SOL TEK ancak barıştıktan sonra taşınır.
func homes() -> Array[Dictionary]:
	return HOUSES.filter(func(item: Dictionary) -> bool: return wins >= int(item.get("after", 0)))


## Her bitirişte yol bir kat dikleşir.
func slope() -> float:
	return 1.0 + 0.25 * wins


func start() -> void:
	most_hp = HP + 15.0 * house("firin")
	hp = most_hp
	place = 0
	level = 0
	xp = 0.0
	kills = 0
	steps = 0
	rage = 0.0
	clock = 0.0
	_retreat = 0.0
	_boxes = 0
	talents.clear()
	relics.clear()
	tally.clear()
	pain.fill(0.0)
	_met.clear()
	_pending.clear()
	legs.clear()
	for i in 4 + house("taban"):
		legs.append(_bare())
	legs[0].id = "terlik"
	legs[0].lv = 1
	legs[2].id = "bot"
	legs[2].lv = 1
	for i in house("kokucu"):
		legs[[0, 2, 1][i]].sole = SOLE_ORDER.pick_random()
	note("shoe:terlik")
	note("shoe:bot")
	_enter()


func _bare() -> Dictionary:
	return {"id": "", "lv": 0, "sole": "", "tied": 0.0, "up": false, "load": 0}


func _enter() -> void:
	state = "yol"
	x = 0.0
	way = 1
	cursor = -1
	beat = 0.0
	air = 0.0
	breath = 1.0
	rush = 0.0
	glue = 0.0
	_landing = false
	_spawn_in = 1.2
	_marks.clear()
	foes.clear()
	shots.clear()
	pools.clear()
	zones.clear()
	prints.clear()
	for leg in legs:
		leg.up = false
		leg.load = 0
	happened.emit(&"walk", {"place": place})


# ---------------------------------------------------------------- ölçüler

func leg_x(at: int) -> float:
	return x - 4.0 - at * PITCH


func front() -> float:
	return x + 26.0


func tail() -> float:
	return leg_x(legs.size() - 1) - 22.0


## Gövdeye uzaklık; üstündeyse 0.
func gap(foe: Dictionary) -> float:
	var wide := 34.0 if foe.boss else 0.0
	if foe.x > front():
		return maxf(0.0, foe.x - front() - wide)
	return maxf(0.0, tail() - foe.x - wide) if foe.x < tail() else 0.0


func share() -> float:
	return clampf(x / GOAL, 0.0, 1.0)


func the_boss() -> Dictionary:
	for foe in foes:
		if foe.boss:
			return foe
	return {}


func power() -> float:
	return (1.0 + 0.15 * house("demirci")) * (1.0 + 0.12 * talents.get("numara", 0))


func tempo() -> float:
	return (1.0 + 0.1 * talents.get("tempo", 0)) * (1.55 if running else 1.0)


func need() -> float:
	return 5.0 + 4.0 * pow(level, 1.3)


## Bacaktaki ayakkabının o anki tam satırı.
static func spec(slot: Dictionary) -> Dictionary:
	if slot.id == "":
		return {"name": "ÇIPLAK AYAK", "text": "Altı parmak. Az ezer.", "form": "stomp", "dmg": 2.5, "reach": 30.0, "tint": Color("e8a87c")}
	if FUSED.has(slot.id):
		return FUSED[slot.id]
	var row: Dictionary = SHOES[slot.id].duplicate()
	if int(slot.lv) >= EVO:
		row.merge(EVOLVED[slot.id], true)
	return row


## w4_ayakkabi sayfasındaki kare.
static func picture(id: String, lv: int) -> int:
	if id == "":
		return 22
	return 16 + FUSE_ORDER.find(id) if FUSED.has(id) else ORDER.find(id) + (8 if lv >= EVO else 0)


func paired(at: int) -> bool:
	var id: String = legs[at].id
	return id != "" and ((at > 0 and legs[at - 1].id == id) or (at + 1 < legs.size() and legs[at + 1].id == id))


# ---------------------------------------------------------------- yürüyüş

func tick(delta: float) -> void:
	if state != "yol":
		return
	clock += delta
	_safe = maxf(0.0, _safe - delta)
	glue = maxf(0.0, glue - delta)
	breath = clampf(breath + delta * (-0.45 / (1.0 + 0.35 * house("nefes")) if running else 0.2), 0.0, 1.0)
	if breath <= 0.0:
		running = false
	if air > 0.0:
		air = maxf(0.0, air - delta)
		if air <= 0.0 and _landing:
			_land()
	for leg in legs:
		leg.tied = maxf(0.0, leg.tied - delta)
	_move(delta)
	beat += delta * tempo() * legs.size() / PERIOD
	while beat >= 1.0:
		beat -= 1.0
		_foot()
	_road(delta)
	_shots(delta)
	_pools(delta)
	_prints(delta)
	_zones(delta)
	for foe in foes.duplicate():
		if foe.hp > 0.0:
			_foe(foe, delta)
		if state == "son":
			return
	if hp <= 0.0:
		_over(false)
	elif state == "yol" and xp >= need():
		xp -= need()
		level += 1
		# İki seviyede bir çoraptan bacak çıkar.
		if level % 2 == 0:
			grow()
		_offer(1)


func _move(delta: float) -> void:
	var slow := 0.35 if glue > 0.0 else 1.0
	if way < 0:
		x = maxf(0.0, x - BACK * slow * delta)
		return
	var crowd := 0
	for foe in foes:
		if foe.x > x and gap(foe) < 14.0 and foe.stun <= 0.0:
			if foe.boss:
				return
			crowd += 1
	x = minf(GOAL, x + WALK * slow * (1.7 if running else 1.0) * maxf(0.25, 1.0 - 0.1 * crowd) * delta)


func _road(delta: float) -> void:
	var boss := not the_boss().is_empty()
	rush = maxf(0.0, rush - delta)
	_spawn_in -= delta
	if _spawn_in <= 0.0 and foes.size() < CAP and "bitti" not in _marks:
		var rate := 9.0 if rush > 0.0 else 0.55 if boss else (1.3 + 0.5 * place) * (1.0 + 1.4 * share())
		_spawn_in = randf_range(0.7, 1.3) / rate
		var side := -1 if randf() < (0.4 if rush > 0.0 else 0.22 if share() > 0.2 or place > 0 else 0.0) else 1
		var crowd: Array = CROWD[place]
		var kind: String = crowd.pick_random()
		if place == 0 and share() < 0.15:
			kind = "corap"
		elif share() > 0.24 and randf() < 0.1:
			var odd := ODD[randi() % (place + 1)]
			if odd != "hirsiz" or not foes.any(func(foe: Dictionary) -> bool: return foe.kind == "hirsiz"):
				kind = odd
		spawn(kind, side)
	for mark: Array in [["kutu1", 0.16], ["durak1", 0.32], ["suru", 0.5], ["durak2", 0.66], ["kutu2", 0.76], ["izdiham", 0.86], ["boss", 1.0]]:
		if mark[0] in _marks or share() < mark[1]:
			continue
		_marks.append(mark[0])
		match mark[0]:
			"kutu1", "kutu2":
				spawn("kutu", 1)
			"durak1", "durak2":
				_meet()
				return
			"suru", "izdiham":
				rush = 7.0 if mark[0] == "suru" else 11.0
				happened.emit(&"rush", {"big": mark[0] == "izdiham"})
			"boss":
				spawn(BOSSES[place], 1)


func spawn(kind: String, side: int) -> Dictionary:
	var row := FOES[kind]
	var boss: bool = row.has("boss")
	var force := slope() * (1.0 if boss else FORCE[place].x * lerpf(1.0, FORCE[place].y, share()))
	var foe := {
		"kind": kind, "x": (x + 366.0 if side > 0 else minf(tail() - 40.0, x - 310.0)) + randf_range(0.0, 30.0) * side, "lane": randf_range(0.0, 15.0), "seat": randf_range(0.0, 20.0),
		"hp": row.hp * force, "wait": randf_range(0.3, 1.0) * row.every, "stun": 0.0, "burn": 0.0, "wet": 0.0, "volt": 0, "smell": 0, "volt_age": 0.0, "smell_age": 0.0, "weak": false, "flee": 0.0,
		"hurt": 0.0, "act": 0.0, "again": 0.0, "slide": 0.0, "root": 0.0, "awake": 0.0, "boss": boss, "age": randf(), "over": randf(), "lid": row.get("lid", 0), "loot": 0,
	}
	foe.max = foe.hp
	if boss:
		foe.merge({"trick": 3.0, "turn": 0, "form": 0, "bubble": 0.0, "bubble_age": 0.0, "stolen": {}, "stolen_at": -1, "stolen_hp": 0.0, "stolen_age": 0.0, "lane": 4.0, "x": x + 410.0}, true)
		happened.emit(&"boss", {"kind": kind})
	foes.append(foe)
	return foe


# ---------------------------------------------------------------- adım

## Ayak yere bastı: o bacağın ayakkabısı ateş eder.
func _foot() -> void:
	steps += 1
	cursor = posmod(cursor + way, legs.size()) if cursor >= 0 else 0
	_step(cursor)
	if house("tek") > 0 and air <= 0.0:
		_partner()


func _step(at: int) -> void:
	var leg := legs[at]
	if leg.get("up", false):
		var most := 5 if "yayli" in relics else 3
		if int(leg.load) < most:
			leg.load += 1
			happened.emit(&"load", {"leg": at, "load": leg.load, "full": leg.load >= most})
		return
	if leg.tied > 0.0:
		# Geri basmak çözer; KOR tabanlık ipi kendisi yakar.
		if way < 0 or leg.sole == "kor":
			leg.tied = 0.0
			happened.emit(&"untied", {"leg": at})
		else:
			happened.emit(&"step", {"leg": at, "id": "x"})
		return
	happened.emit(&"step", {"leg": at, "id": leg.id})
	if air > 0.0:
		return
	fire(at, 1.0)
	if "dikis" in relics and paired(at):
		fire(at, 0.4)
	if leg.sole != "" and way > 0:
		_track(at)


## Kuyruktaki SOL TEK sondan başa doğru basar; iki ayak ortada buluşunca ikisi birden sert vurur.
func _partner() -> void:
	var at := legs.size() - 1 - cursor
	var meet := absi(at - cursor) <= 1
	if legs[at].tied > 0.0 or legs[at].get("up", false):
		return
	fire(at, 1.6 if meet else 0.2 + 0.2 * house("tek"))
	happened.emit(&"partner", {"leg": at, "meet": meet})


# ---------------------------------------------------------------- ayak tutmak

func held() -> int:
	return legs.reduce(func(sum: int, leg: Dictionary) -> int: return sum + int(leg.get("up", false)), 0)


## Biriken basışın çarpanı.
static func charge(leg: Dictionary) -> float:
	return 1.0 + LOAD * int(leg.get("load", 0))


## Ayağı havada tutar; tutuluyorsa bastırır. Havadaki ayak bağlanmaz, uyuşmaz, çalınmaz.
func hold(at: int) -> bool:
	if state != "yol" or at < 0 or at >= legs.size():
		return false
	var leg := legs[at]
	if leg.get("up", false):
		return _drop(at)
	if leg.tied > 0.0 or held() >= HOLD:
		return false
	leg.up = true
	leg.load = 0
	happened.emit(&"hold", {"leg": at})
	return true


func _drop(at: int) -> bool:
	var leg := legs[at]
	# Boşa basılmaz: vuracak kimse yoksa ayak havada bekler.
	if int(leg.load) > 0 and _nearest(300.0).is_empty():
		return false
	var load_now: int = leg.load
	var boost := charge(leg)
	leg.up = false
	leg.load = 0
	if load_now > 0:
		happened.emit(&"slammed", {"leg": at, "load": load_now, "boost": boost, "id": leg.id})
		fire(at, boost)
		if "volan" in relics:
			rage = minf(1.0, rage + 0.05 * load_now)
	return true


## Havadaki bütün ayaklar basar; hiçbiri basmadıysa false.
func release() -> bool:
	var any := false
	if state != "yol" or air > 0.0:
		return false
	for at in legs.size():
		if legs[at].get("up", false):
			any = _drop(at) or any
	return any


# ---------------------------------------------------------------- iz

func _track(at: int) -> void:
	var spot := leg_x(at)
	for mark in prints:
		if absf(mark.x - spot) < 11.0:
			return
	var slot := legs[at]
	var dmg: float = spec(slot).dmg * power() * (1.0 + 0.8 * maxf(0.0, slot.lv - 1)) * 2.0
	if prints.size() >= 24:
		prints.pop_front()
	prints.append({"x": spot, "sole": slot.sole, "age": 0.0, "lit": -1.0, "again": "iz" in relics,
		"hit": {"dmg": dmg, "sole": slot.sole, "src": slot.id, "stun": 0.0, "knock": 0.0, "heavy": true}})


## Geri kaçarken burnunun önünde kalan izin fitili yanar: peşindeki sürü tam üstündedir.
func _prints(delta: float) -> void:
	for i in range(prints.size() - 1, -1, -1):
		var mark := prints[i]
		mark.age += delta
		if mark.lit < 0.0:
			if way < 0 and mark.x > front() - 8.0:
				mark.lit = 0.4
				happened.emit(&"fuse", {"x": mark.x})
			elif mark.age > 18.0:
				prints.remove_at(i)
			continue
		mark.lit -= delta
		if mark.lit > 0.0:
			continue
		var hits := 0
		for foe in foes.duplicate():
			if absf(foe.x - mark.x) < (62.0 if foe.boss else 34.0):
				hurt(foe, mark.hit)
				hits += 1
		happened.emit(&"track", {"x": mark.x, "sole": mark.sole, "hits": hits})
		if mark.again:
			mark.again = false
			mark.lit = 0.7
		else:
			prints.remove_at(i)


func fire(at: int, boost: float) -> void:
	var slot := legs[at]
	var row := spec(slot)
	var dmg: float = row.dmg * power() * boost * (1.0 + 0.8 * maxf(0.0, slot.lv - 1)) * (1.5 if paired(at) else 1.0)
	var from := leg_x(at)
	var hit := {"dmg": dmg, "sole": slot.sole, "src": slot.id, "stun": row.get("stun", 0.0), "knock": row.get("knock", 0.0), "heavy": boost >= 2.0}
	var near := _nearest(float(row.reach) + 20.0)
	var side := 1 if near.is_empty() or near.x >= from else -1
	var both: bool = row.get("both", false)
	match row.form:
		"throw":
			if not near.is_empty():
				shots.append({"form": "throw", "x": from, "to": near, "left": row.get("hits", 1), "hit": hit, "age": 0.0, "lv": slot.lv, "from": from, "span": 0.0})
				_aim(shots[-1])
		"stomp":
			var any := false
			for foe in foes.duplicate():
				if gap(foe) <= row.reach:
					any = true
					hurt(foe, hit)
			if any or both:
				happened.emit(&"stomp", {"x": from, "reach": row.reach, "both": both, "side": side, "big": both, "id": slot.id})
		"line":
			if near.is_empty():
				return
			for foe in foes.duplicate():
				if gap(foe) <= row.reach and (both or (foe.x - from) * side > 0.0 or gap(foe) <= 0.0):
					hurt(foe, hit)
					if row.has("spark"):
						_chain(foe.x, 2, 90.0, {"dmg": dmg * 0.4, "sole": slot.sole, "src": slot.id, "stun": 0.0, "knock": 0.0})
			happened.emit(&"line", {"x": from, "side": side, "both": both, "reach": row.reach, "id": slot.id})
		"disc":
			if near.is_empty():
				return
			var start := front() if side > 0 else tail()
			shots.append({"form": "disc", "x": start, "from": start, "side": side, "reach": row.reach, "age": 0.0, "stay": row.get("stay", 0.0), "hit": hit, "tick": 0.0, "id": slot.id, "lv": slot.lv})
		"pool":
			var spot := near.x as float if not near.is_empty() and gap(near) < 170.0 else (front() + 40.0)
			if pools.size() > 7:
				pools.pop_front()
			pools.append({"x": spot, "reach": row.reach, "life": row.life, "max": row.life, "tick": 0.0, "pull": row.get("pull", false), "hit": hit, "id": slot.id})
			happened.emit(&"pool", {"x": spot})
		"push":
			if near.is_empty():
				return
			for way_to: int in ([1, -1] if both else [side]):
				var start := front() if way_to > 0 else tail()
				shots.append({"form": "push", "x": start, "from": start, "side": way_to, "reach": row.reach, "age": 0.0, "hit": hit, "done": [], "id": slot.id, "lv": slot.lv})
			happened.emit(&"push", {})
		"chain":
			if not near.is_empty():
				_chain(from, row.hits, row.reach, hit)
		"drop":
			for i: int in row.hits:
				var spot := _thick(i)
				if not is_inf(spot):
					shots.append({"form": "drop", "x": spot + (randf_range(-26, 26) if i > 0 else 0.0), "age": -0.09 * i, "reach": row.reach, "hit": hit, "id": slot.id, "lv": slot.lv})


func _nearest(reach: float) -> Dictionary:
	var pick := {}
	var least := reach
	for foe in foes:
		var far := gap(foe)
		if far < least:
			least = far
			pick = foe
	return pick


## En kalabalık yer; hiç düşman yoksa INF.
func _thick(skip: int) -> float:
	var spot := INF
	var most := -1
	for i in range(skip % 3, foes.size(), 2 if foes.size() > 24 else 1):
		if gap(foes[i]) > 290.0:
			continue
		var count := 6 if foes[i].boss else 0
		for other in foes:
			count += int(absf(other.x - foes[i].x) < 40.0)
		if count > most:
			most = count
			spot = foes[i].x
	return spot


func _aim(shot: Dictionary) -> void:
	shot.from = shot.x
	shot.age = 0.0
	shot.span = clampf(absf(shot.to.x - shot.x) / 520.0, 0.1, 0.5)


func _chain(from: float, count: int, reach: float, hit: Dictionary) -> void:
	var path: Array[float] = [from]
	var hitten: Array = []
	var at := from
	for i in count:
		var pick := {}
		var least := reach if i == 0 else 110.0
		for foe in foes:
			var far := gap(foe) if i == 0 and from <= front() and from >= tail() else absf(foe.x - at)
			if far < least and not hitten.any(func(old: Dictionary) -> bool: return is_same(old, foe)):
				least = far
				pick = foe
		if pick.is_empty():
			break
		hitten.append(pick)
		at = pick.x
		path.append(at)
	for foe: Dictionary in hitten:
		hurt(foe, hit)
	if path.size() > 1:
		happened.emit(&"chain", {"path": path})


func _shots(delta: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		shot.age += delta
		var over := false
		match shot.form:
			"throw":
				if shot.to.hp <= 0.0:
					var next := _nearest(300.0)
					if next.is_empty():
						over = true
					else:
						shot.to = next
				if not over:
					shot.x = lerpf(shot.from, shot.to.x, minf(1.0, shot.age / shot.span))
					if shot.age >= shot.span:
						var old: Dictionary = shot.to
						hurt(old, shot.hit)
						shot.left -= 1
						over = true
						if shot.left > 0:
							var least := 170.0
							for foe in foes:
								var far := absf(foe.x - old.x)
								if far < least and not is_same(foe, old):
									least = far
									shot.to = foe
									over = false
							if not over:
								_aim(shot)
			"disc":
				var go := 0.42
				var stay: float = shot.stay
				var part: float = shot.age / go if shot.age < go else 1.0 if shot.age < go + stay else 1.0 - (shot.age - go - stay) / go
				shot.x = shot.from + shot.side * shot.reach * maxf(0.0, part)
				shot.tick -= delta
				if shot.tick <= 0.0:
					shot.tick = 0.12
					for foe in foes.duplicate():
						if absf(foe.x - shot.x) < (52.0 if foe.boss else 27.0):
							hurt(foe, shot.hit, 0.6 if foe.boss else 1.0)
				over = shot.age > go * 2.0 + stay
			"push":
				shot.x = shot.from + shot.side * shot.reach * minf(1.0, shot.age / 0.6)
				for foe in foes.duplicate():
					if (foe.x - shot.from) * shot.side > -20.0 and (shot.x - foe.x) * shot.side > 0.0 and not shot.done.any(func(old: Dictionary) -> bool: return is_same(old, foe)):
						shot.done.append(foe)
						hurt(foe, shot.hit)
				over = shot.age > 0.6
			"drop":
				if shot.age >= 0.38:
					over = true
					for foe in foes.duplicate():
						if absf(foe.x - shot.x) < shot.reach + (34.0 if foe.boss else 0.0):
							hurt(foe, shot.hit)
					happened.emit(&"drop", {"x": shot.x, "reach": shot.reach})
		if over:
			shots.remove_at(i)


func _pools(delta: float) -> void:
	for i in range(pools.size() - 1, -1, -1):
		var pool := pools[i]
		pool.life -= delta
		pool.tick -= delta
		if pool.life <= 0.0:
			pools.remove_at(i)
			continue
		if pool.pull:
			for foe in foes:
				if not foe.boss and absf(foe.x - pool.x) < pool.reach * 1.6:
					foe.x = move_toward(foe.x, pool.x, 26.0 * delta)
		if pool.tick <= 0.0:
			pool.tick = 0.5
			for foe in foes.duplicate():
				if not FOES[foe.kind].has("fly") and absf(foe.x - pool.x) < pool.reach + (30.0 if foe.boss else 6.0):
					foe.wet = maxf(foe.wet, 0.7)
					hurt(foe, pool.hit)


# ---------------------------------------------------------------- vuruş ve tepkime

func hurt(foe: Dictionary, hit: Dictionary, share_of := 1.0) -> void:
	if foe.hp <= 0.0:
		return
	var row := FOES[foe.kind]
	var amount: float = hit.dmg * share_of
	# Tencere kapağı: hafif vuruş seker, biriken basış ya da iz bir vuruşta açar.
	if foe.lid > 0:
		foe.lid = 0 if hit.get("heavy", false) else foe.lid - 1
		if foe.lid <= 0:
			_daze(foe, 0.8)
			happened.emit(&"lid", {"x": foe.x})
		else:
			amount *= 0.2
	if foe.weak:
		amount *= 2.0
		foe.weak = false
	if hit.sole != "":
		amount *= 1.6 if row.get("weak", "") == hit.sole else 0.5 if row.get("hard", "") == hit.sole else 1.0
	# İtilen iki buçuk saniye bir daha itilmez; yoksa iki bot sürüyü sonsuza dek uzak tutuyordu.
	if hit.knock > 0.0 and foe.root <= 0.0:
		foe.root = 2.5
		foe.slide = hit.knock * (0.12 if foe.boss else 1.0) * (1.0 if foe.x > x - legs.size() * PITCH * 0.5 else -1.0)
	if hit.stun > 0.0 and not foe.boss:
		_daze(foe, hit.stun)
	_wound(foe, amount, hit.src)
	if foe.hp > 0.0 and hit.sole != "":
		_soak(foe, hit.sole, amount, hit.src)


## Sersemleyen, ayıldıktan sonra bir süre yeniden sersemlemez.
func _daze(foe: Dictionary, time: float) -> void:
	if foe.awake > 0.0:
		return
	foe.stun = maxf(foe.stun, time)
	foe.awake = time + 2.0


func _wound(foe: Dictionary, amount: float, src: String) -> void:
	if foe.hp <= 0.0:
		return
	if src != "-":
		tally[src] = tally.get(src, 0.0) + minf(amount, foe.hp)
	foe.hp -= amount
	foe.hurt = 0.12
	happened.emit(&"hit", {"x": foe.x, "amount": amount, "boss": foe.boss, "lane": foe.lane})
	if foe.boss:
		_boss_hit(foe, amount)
	if foe.hp <= 0.0:
		_dead(foe)


## Tabanlık bulaşır; üstünde başkası varsa tepkime olur ve ikisi de silinir.
func _soak(foe: Dictionary, sole: String, amount: float, src: String) -> void:
	if foe.again <= 0.0:
		for other in SOLE_ORDER:
			if other != sole and _has(foe, other):
				_react(foe, other + "+" + sole if SOLE_ORDER.find(other) < SOLE_ORDER.find(sole) else sole + "+" + other, amount, src)
				return
	match sole:
		"kor":
			foe.burn = 3.0
			foe.heat = maxf(foe.get("heat", 0.0), amount * 0.28)
		"camur":
			foe.wet = 3.0
		"cereyan":
			foe.volt += 1
			foe.volt_age = 3.0
			if foe.volt >= 3:
				foe.volt = 0
				_daze(foe, 0.15 if foe.boss else 0.7)
				_wound(foe, amount * 0.8, src)
		"koku":
			foe.smell = mini(8, foe.smell + 1)
			foe.smell_age = 5.0
			foe.reek = maxf(foe.get("reek", 0.0), amount * 0.07)


func _has(foe: Dictionary, sole: String) -> bool:
	return {"kor": foe.burn > 0.0, "camur": foe.wet > 0.0, "cereyan": foe.volt > 0, "koku": foe.smell > 0}[sole]


func _react(foe: Dictionary, key: String, amount: float, src: String) -> void:
	var smell: int = foe.smell
	var at: float = foe.x
	foe.burn = 0.0
	foe.wet = 0.0
	foe.volt = 0
	foe.smell = 0
	foe.again = 0.8
	note("react:" + key)
	happened.emit(&"react", {"x": at, "key": key})
	var around := func(reach: float, dmg: float) -> void:
		for other in foes.duplicate():
			if absf(other.x - at) < reach:
				_wound(other, dmg, src)
	match key:
		"kor+camur":
			_daze(foe, 0.3 if foe.boss else 1.6)
			foe.weak = true
		"kor+cereyan":
			around.call(48.0, amount * 1.3)
		"kor+koku":
			around.call(70.0, amount * (0.9 + 0.35 * smell))
		"camur+cereyan":
			for other in foes.duplicate():
				if is_same(other, foe) or (other.wet > 0.0 and absf(other.x - at) < 180.0):
					_daze(other, 0.1 if other.boss else 0.8)
					_wound(other, amount * 1.4, src)
		"camur+koku":
			if pools.size() < 9:
				pools.append({"x": at, "reach": 34.0, "life": 3.0, "max": 3.0, "tick": 0.0, "pull": false, "hit": {"dmg": amount * 0.4, "sole": "", "src": src, "stun": 0.0, "knock": 0.0}, "id": "bataklik"})
		"cereyan+koku":
			if foe.boss:
				_wound(foe, amount * 1.5, src)
			else:
				foe.flee = 1.6
				around.call(26.0, amount * 0.8)


func _dead(foe: Dictionary) -> void:
	kills += 1
	for i in foes.size():
		if is_same(foes[i], foe):
			foes.remove_at(i)
			break
	var row := FOES[foe.kind]
	xp += row.xp
	if the_boss().is_empty() or foe.boss:
		rage = minf(1.0, rage + 0.028 * (1.0 + 0.2 * house("can")))
	else:
		rage = minf(1.0, rage + 0.06 * (1.0 + 0.2 * house("can")))
	happened.emit(&"dead", {"x": foe.x, "kind": foe.kind, "lane": foe.lane})
	if foe.smell > 0:
		for other in foes:
			if absf(other.x - foe.x) < 46.0:
				other.smell = mini(8, other.smell + foe.smell)
				other.smell_age = 4.0
				other.reek = maxf(other.get("reek", 0.0), foe.get("reek", 0.0))
	if "sicak" in relics and kills % 15 == 0:
		heal(1.0)
	if foe.kind == "bomba":
		_blast(foe)
	if foe.boss:
		_fallen(foe)
	elif foe.kind == "hirsiz":
		pay(3.0 + 2.0 * place + foe.loot * 2.0, foe.x)
	elif foe.kind == "kutu":
		pay(5.0 + 4.0 * place, foe.x)
		_boxes += 1
	elif randf() < 0.1 + 0.05 * row.xp:
		pay(1.0 + place, foe.x)


## Şişik kutu patlar: yanındakileri de götürür, yakınındaysa seni de.
func _blast(foe: Dictionary) -> void:
	happened.emit(&"blast", {"x": foe.x})
	if gap(foe) < 16.0:
		struck(FOES.bomba.hit)
	for other in foes.duplicate():
		if absf(other.x - foe.x) < 58.0:
			_wound(other, foe.max * (3.0 if not other.boss else 6.0), "-")


func pay(amount: float, at: float) -> void:
	var got := maxi(1, roundi(amount * (1.0 + 0.25 * house("ip"))))
	laces += got
	happened.emit(&"pay", {"amount": got, "x": at})


func heal(amount: float) -> void:
	var before := hp
	hp = minf(most_hp, hp + amount)
	if hp > before:
		happened.emit(&"heal", {"amount": hp - before})


func struck(amount: float, by_boss := false) -> void:
	if air > 0.0:
		happened.emit(&"dodge", {})
		return
	if _safe > 0.0 or state != "yol":
		return
	_safe = 0.32
	hp -= amount * (1.0 + 0.25 * place) * (0.7 + 0.3 * slope())
	pain[place * 2 + int(by_boss)] += amount * (1.0 + 0.25 * place) * (0.7 + 0.3 * slope())
	happened.emit(&"ouch", {"amount": amount})


# ---------------------------------------------------------------- düşman

func _foe(foe: Dictionary, delta: float) -> void:
	var row := FOES[foe.kind]
	foe.age += delta
	foe.hurt = maxf(0.0, foe.hurt - delta)
	foe.act = maxf(0.0, foe.act - delta)
	foe.again = maxf(0.0, foe.again - delta)
	foe.wet = maxf(0.0, foe.wet - delta)
	foe.root = maxf(0.0, foe.root - delta)
	foe.awake = maxf(0.0, foe.awake - delta)
	foe.volt_age -= delta
	foe.smell_age -= delta
	if foe.volt_age <= 0.0:
		foe.volt = 0
	if foe.smell_age <= 0.0:
		foe.smell = 0
	foe.drip = foe.get("drip", 0.5) - delta
	if foe.drip <= 0.0 and (foe.burn > 0.0 or foe.smell > 0):
		foe.drip = 0.5
		var pain: float = (foe.get("heat", 0.0) if foe.burn > 0.0 else 0.0) + foe.smell * foe.get("reek", 0.0)
		_wound(foe, pain, "kor" if foe.burn > 0.0 else "koku")
		if foe.hp <= 0.0:
			return
	foe.burn = maxf(0.0, foe.burn - delta)
	if absf(foe.slide) > 0.5:
		var move: float = foe.slide * minf(1.0, delta * 7.0)
		foe.slide -= move
		foe.x += move
	if foe.stun > 0.0:
		foe.stun -= delta
		return
	var pace: float = row.speed * (0.5 if foe.wet > 0.0 else 1.0) * (1.25 if rush > 0.0 and not foe.boss else 1.0)
	if foe.kind == "kutu" and foe.age > 8.0:
		foe.flee = 1.0
		if gap(foe) > 340.0:
			foes.erase(foe)
			return
	if foe.kind == "hirsiz" and foe.flee > 0.0 and gap(foe) > 330.0:
		foes.erase(foe)
		happened.emit(&"robbed", {"amount": foe.loot, "x": foe.x})
		return
	if foe.flee > 0.0:
		foe.flee -= delta
		foe.x += pace * 1.6 * delta * (1.0 if foe.x > x - 60.0 else -1.0)
		return
	if row.has("fly"):
		var over := lerpf(tail(), front(), foe.over)
		if absf(foe.x - over) > 6.0:
			foe.x = move_toward(foe.x, over, pace * delta)
			return
	else:
		var seat: float = 6.0 if foe.boss else 70.0 if foe.kind == "kutu" else 3.0 + foe.seat
		if gap(foe) > seat:
			foe.x += pace * delta * (-1.0 if foe.x > x else 1.0)
			if foe.boss:
				_tricks(foe, delta)
			return
		if gap(foe) <= 0.0 and foe.x < front() and foe.x > tail():
			# Gövdenin içinde kalan dışarı itilir.
			foe.x += 90.0 * delta * (1.0 if foe.x > (front() + tail()) * 0.5 else -1.0)
	if foe.kind == "hirsiz":
		# Bağcığı kapar kaçar; yakalayan iki katını alır.
		foe.loot = mini(laces, 4 + 3 * place)
		laces -= foe.loot
		foe.flee = 99.0
		happened.emit(&"theft", {"amount": foe.loot, "x": foe.x})
		return
	foe.wait -= delta
	if foe.wait <= 0.0 and row.hit > 0.0:
		foe.wait = row.every
		foe.act = 0.3
		if foe.kind == "bomba":
			_wound(foe, foe.hp + 1.0, "-")
			return
		var before := hp
		struck(row.hit, foe.boss)
		if "ayna" in relics and hp < before:
			_wound(foe, foe.max * (0.004 if foe.boss else 0.5), "-")
			if foe.hp <= 0.0:
				return
	if foe.boss:
		_tricks(foe, delta)


# ---------------------------------------------------------------- Boss

func zone(from: float, to: float, wait: float, dmg: float, kind: String) -> void:
	zones.append({"a": minf(from, to), "b": maxf(from, to), "wait": wait, "max": wait, "dmg": dmg, "kind": kind})


func _zones(delta: float) -> void:
	for i in range(zones.size() - 1, -1, -1):
		var spot := zones[i]
		spot.wait -= delta
		if spot.wait > 0.0:
			continue
		zones.remove_at(i)
		happened.emit(&"slam", {"a": spot.a, "b": spot.b, "kind": spot.kind})
		if spot.a > front() or spot.b < tail():
			continue
		if air > 0.0:
			happened.emit(&"dodge", {})
			continue
		# Altında kalan bacaklar uyuşur; ne kadar bacak, o kadar acı.
		var under := 0
		for at in legs.size():
			if leg_x(at) > spot.a and leg_x(at) < spot.b and not legs[at].get("up", false):
				under += 1
				if under <= 3:
					legs[at].tied = maxf(legs[at].tied, 2.6)
		_safe = 0.0
		struck(spot.dmg * (0.6 + 0.4 * minf(1.0, under / 3.0)), true)


func _tricks(boss: Dictionary, delta: float) -> void:
	var row := FOES[boss.kind]
	var lots: Array = row.tricks
	var form := mini(lots.size() - 1, int((1.0 - boss.hp / boss.max) * lots.size()))
	if form > boss.form:
		boss.form = form
		boss.trick = 1.2
		boss.turn = 0
		happened.emit(&"form", {"kind": boss.kind, "form": form})
	if boss.bubble > 0.0:
		boss.bubble_age -= delta
		if boss.bubble_age <= 0.0:
			boss.bubble = 0.0
			happened.emit(&"slam", {"a": boss.x - 300.0, "b": boss.x, "kind": "balon"})
			_safe = 0.0
			if front() > boss.x - 190.0:
				struck(13.0, true)
	if not boss.stolen.is_empty():
		boss.stolen_age -= delta
		if boss.stolen_age <= 0.0:
			_give_back(boss)
	boss.trick -= delta
	if boss.trick > 0.0:
		return
	var list: Array = lots[boss.form]
	var what: String = list[int(boss.turn) % list.size()]
	boss.turn += 1
	boss.act = 0.5
	boss.trick = 4.4 - 0.6 * boss.form
	happened.emit(&"trick", {"kind": boss.kind, "what": what})
	match what:
		"bagla":
			var free := legs.filter(func(leg: Dictionary) -> bool: return leg.tied <= 0.0 and leg.id != "" and not leg.get("up", false))
			free.shuffle()
			for leg: Dictionary in free.slice(0, 2 + boss.form):
				leg.tied = 9.0
		"kirbac":
			zone(boss.x - 150.0, boss.x, 1.6, 9.0, "kirbac")
		"cek":
			x = minf(GOAL, x + 30.0)
			zone(boss.x - 110.0, boss.x, 1.7, 9.0, "kirbac")
			for i in 5:
				spawn("corap", -1)
		"balon":
			boss.bubble = boss.max * 0.055
			boss.bubble_age = 3.2
		"yapis":
			glue = 3.0
			zone(front() - 90.0, front() + 20.0, 2.4, 8.0, "sakiz")
		"cal":
			var worn: Array[int] = []
			for at in legs.size():
				if legs[at].id != "" and not legs[at].get("up", false):
					worn.append(at)
			if worn.size() > 2 and boss.stolen.is_empty():
				var at: int = worn.pick_random()
				boss.stolen = legs[at].duplicate()
				boss.stolen_at = at
				boss.stolen_hp = boss.max * 0.06
				boss.stolen_age = 9.0
				legs[at] = _bare()
				happened.emit(&"stolen", {"leg": at, "id": boss.stolen.id})
		"dus":
			for i in 3:
				var spot := lerpf(tail(), front(), randf())
				zone(spot - 24.0, spot + 24.0, 1.2 + 0.35 * i, 6.0, "tek")
		"ayna":
			var worn := legs.filter(func(leg: Dictionary) -> bool: return leg.id != "")
			var copy: Dictionary = worn.pick_random()
			happened.emit(&"mirror", {"id": copy.id})
			zone(boss.x - 170.0, boss.x, 1.6, 8.0, "ayna")
		"suru":
			rush = 3.0
			happened.emit(&"rush", {"big": false})
		"dalga":
			# Sağdan sola yürüyen dört basış: geri kaçan yakalanır, vaktinde TEPİNEN kurtulur.
			for i in 5:
				zone(front() + 10.0 - i * 58.0, front() - 44.0 - i * 58.0, 1.3 + 0.28 * i, 5.0, "tek")


## Boss vuruldukça: balon ağzında patlar, çaldığını düşürür.
func _boss_hit(boss: Dictionary, amount: float) -> void:
	if boss.bubble > 0.0:
		boss.bubble -= amount
		if boss.bubble <= 0.0:
			boss.bubble = 0.0
			boss.stun = 2.4
			boss.trick += 1.0
			happened.emit(&"popped", {"x": boss.x})
			boss.hp -= boss.max * 0.05
	if not boss.stolen.is_empty():
		boss.stolen_hp -= amount
		if boss.stolen_hp <= 0.0:
			_give_back(boss)


func _give_back(boss: Dictionary) -> void:
	var at: int = boss.stolen_at
	if at < legs.size() and legs[at].id == "":
		legs[at] = boss.stolen
	else:
		for leg in legs:
			if leg.id == "":
				leg.merge(boss.stolen, true)
				break
	boss.stolen = {}
	happened.emit(&"returned", {"leg": at})


func _fallen(boss: Dictionary) -> void:
	if not boss.stolen.is_empty():
		_give_back(boss)
	pay(25.0 * (place + 1), boss.x)
	best = maxi(best, place + 1)
	zones.clear()
	rush = 0.0
	glue = 0.0
	_marks.append("bitti")
	happened.emit(&"fallen", {"kind": boss.kind})
	for foe in foes.duplicate():
		_wound(foe, foe.hp + 1.0, "-")
	xp = 0.0
	if place >= 2:
		_over(true)
		return
	heal(most_hp * 0.6)
	store()
	_pending.append(-1)
	_offer_relics()


# ---------------------------------------------------------------- TEPİN

## Dolunca bütün bacaklar havaya kalkar, inerken hepsi birden ateş eder.
func stamp() -> bool:
	if state != "yol" or rage < 1.0 or air > 0.0:
		return false
	rage = 0.0
	air = 0.6
	_landing = true
	happened.emit(&"leap", {})
	return true


func _land() -> void:
	_landing = false
	glue = 0.0
	happened.emit(&"land", {})
	for leg in legs:
		leg.tied = 0.0
	for foe in foes:
		if gap(foe) < 190.0:
			foe.stun = maxf(foe.stun, 0.4 if foe.boss else 1.3)
			if not foe.boss:
				foe.slide = 44.0 if foe.x > x - 40.0 else -44.0
	for at in legs.size():
		var boost := charge(legs[at])
		legs[at].up = false
		legs[at].load = 0
		fire(at, 2.2 * boost)


# ---------------------------------------------------------------- kartlar

func grow() -> bool:
	if legs.size() >= MOST_LEGS:
		return false
	legs.append(_bare())
	happened.emit(&"grew", {"leg": legs.size() - 1})
	return true


func open_shoes() -> Array[String]:
	var list: Array[String] = []
	for id in ORDER:
		if int(SHOES[id].after) <= maxi(best, place):
			list.append(id)
	return list


## Kaynaşabilecek iki bacak: [önce, sonra], yoksa [].
func fuse_pair(id: String) -> Array[int]:
	var found: Array[int] = []
	for need_id: String in FUSED[id].from:
		for at in legs.size():
			if legs[at].id == need_id and int(legs[at].lv) >= EVO:
				found.append(at)
				break
	return found if found.size() == 2 else []


func _offer_relics() -> void:
	var left := RELIC_ORDER.filter(func(id: String) -> bool: return id not in relics)
	left.shuffle()
	offer.clear()
	for id: String in left.slice(0, 3):
		offer.append({"type": "relic", "id": id, "lv": 1})
	state = "sec"
	happened.emit(&"offer", {"lv": 0})


func _offer(lv: int) -> void:
	offer.clear()
	for id in FUSE_ORDER:
		if not fuse_pair(id).is_empty() and offer.size() < 2:
			offer.append({"type": "fuse", "id": id, "lv": 1})
	var bag: Array[Dictionary] = []
	var weights: Array[float] = []
	var free := legs.any(func(leg: Dictionary) -> bool: return leg.id == "")
	for id in open_shoes():
		var owned := legs.any(func(leg: Dictionary) -> bool: return leg.id == id)
		bag.append({"type": "shoe", "id": id, "lv": lv})
		weights.append(2.6 if owned else 1.0 if free else 0.35)
	for id in SOLE_ORDER:
		bag.append({"type": "sole", "id": id, "lv": 1})
		weights.append(0.75 if level > 1 else 0.0)
	for id: String in TALENTS:
		bag.append({"type": "talent", "id": id, "lv": 1})
		weights.append(0.45 if level > 2 else 0.0)
	while offer.size() < 3 + house("vitrin"):
		var sum := 0.0
		for weight in weights:
			sum += weight
		if sum <= 0.0:
			break
		var roll := randf() * sum
		for i in bag.size():
			roll -= weights[i]
			if roll <= 0.0 and weights[i] > 0.0:
				offer.append(bag[i])
				weights[i] = 0.0
				break
	state = "sec"
	happened.emit(&"offer", {"lv": lv})


## Kartın gideceği bacağı ister mi? (yetenek ve kaynaşma kendi yerini bilir)
static func aims(card: Dictionary) -> bool:
	return card.type in ["shoe", "sole"]


func fits(card: Dictionary, at: int) -> bool:
	if card.type == "sole":
		return legs[at].sole != card.id
	return not FUSED.has(legs[at].id) and not (legs[at].id == card.id and int(legs[at].lv) >= TOP)


## Kartın en iyi bacağı: aynısının üstü, yoksa çıplak ayak, yoksa en zayıf.
func best_leg(card: Dictionary) -> int:
	var top := -INF
	var pick := 0
	for at in legs.size():
		if not fits(card, at):
			continue
		var leg := legs[at]
		var score := 0.0
		if card.type == "sole":
			score = leg.lv * 2.0 + (4.0 if FUSED.has(leg.id) else 0.0) - (3.0 if leg.sole != "" else 0.0) - (5.0 if leg.id == "" else 0.0)
		elif leg.id == card.id:
			# Huy değiştirene kadar üst üste, sonra önce çıplak ayaklar giyinir.
			score = 20.0 + leg.lv if int(leg.lv) < EVO else 5.0 - leg.lv
		elif leg.id == "":
			score = 10.0 + (2.0 if (at > 0 and legs[at - 1].id == card.id) or (at + 1 < legs.size() and legs[at + 1].id == card.id) else 0.0) - at * 0.01
		else:
			score = -leg.lv
		if score > top:
			top = score
			pick = at
	return pick


func take(card: Dictionary, at := -1) -> void:
	match card.type:
		"shoe":
			var leg := legs[at if at >= 0 else best_leg(card)]
			leg.lv = mini(TOP, int(card.lv) + (int(leg.lv) if leg.id == card.id else 0))
			leg.id = card.id
			_worn(leg)
		"sole":
			legs[at if at >= 0 else best_leg(card)].sole = card.id
			note("sole:" + card.id)
		"talent":
			talents[card.id] = talents.get(card.id, 0) + 1
			if card.id == "nasir":
				most_hp += 12.0
				heal(24.0)
		"relic":
			relics.append(card.id)
			note("relic:" + card.id)
		"fuse":
			var pair := fuse_pair(card.id)
			if pair.size() == 2:
				var keep := legs[pair[0]]
				var gone := legs[pair[1]]
				keep.lv = clampi(int(keep.lv) + int(gone.lv) - EVO * 2 + 1, 1, 3)
				keep.id = card.id
				if keep.sole == "":
					keep.sole = gone.sole
				legs[pair[1]] = _bare()
				note("fuse:" + card.id)
				happened.emit(&"fused", {"id": card.id, "leg": pair[0]})
	happened.emit(&"put", {"type": card.type, "id": card.id})
	skip()


func _worn(leg: Dictionary) -> void:
	note("shoe:" + leg.id)
	if int(leg.lv) >= EVO and not FUSED.has(leg.id):
		if note("evo:" + leg.id) or int(leg.lv) == EVO:
			happened.emit(&"evolved", {"id": leg.id})


## Seçim biter: Boss sonrasıysa yeni yere geçilir.
func skip() -> void:
	if state == "sec":
		if not offer.is_empty() and offer[0].type == "relic":
			_offer(2)
			return
		state = "yol"
		if not _pending.is_empty():
			_pending.clear()
			place += 1
			grow()
			_enter()


func swap(a: int, b: int) -> void:
	if a == b:
		return
	var keep := legs[a]
	legs[a] = legs[b]
	legs[b] = keep
	happened.emit(&"put", {"type": "swap", "id": ""})


## Yeni bulunan şeyi deftere yazar; ilk kezse true.
func note(id: String) -> bool:
	if id in seen:
		return false
	seen.append(id)
	var gift: int = FOUND_PAY.get(id.get_slice(":", 0), 0)
	laces += gift
	happened.emit(&"found", {"id": id, "gift": gift})
	return true


# ---------------------------------------------------------------- yol insanları

func _meet() -> void:
	var left: Array[int] = []
	for i in TRAVELERS.size():
		if i not in _met:
			left.append(i)
	if left.is_empty():
		_met.clear()
		left.assign([0, 1, 2, 3])
	traveler = left.pick_random()
	_met.append(traveler)
	state = "durak"
	happened.emit(&"meet", {"who": traveler})


func deal(risky: bool) -> void:
	if state != "durak":
		return
	state = "yol"
	var worn: Array[Dictionary] = []
	for leg in legs:
		if leg.id != "":
			worn.append(leg)
	worn.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.lv > b.lv)
	match TRAVELERS[traveler].id:
		"kunduraci":
			if risky:
				worn.reverse()
				hp = maxf(1.0, hp - most_hp * 0.25)
			worn = worn.filter(func(leg: Dictionary) -> bool: return int(leg.lv) < (3 if FUSED.has(leg.id) else TOP))
			for leg in worn.slice(0, 3 if risky else 1):
				leg.lv += 1
				_worn(leg)
		"eskici":
			if risky:
				for leg in worn:
					if not FUSED.has(leg.id):
						leg.id = open_shoes().pick_random()
						leg.lv = mini(TOP, int(leg.lv) + 1)
						_worn(leg)
			else:
				_offer(2)
				offer = offer.filter(func(card: Dictionary) -> bool: return card.type == "shoe")
				if offer.is_empty():
					offer.append({"type": "shoe", "id": open_shoes().pick_random(), "lv": 2})
		"kokucu":
			for leg in (legs if risky else worn.slice(0, 2)):
				leg.sole = SOLE_ORDER.pick_random()
				note("sole:" + leg.sole)
			if risky:
				rush = 6.0
				happened.emit(&"rush", {"big": false})
		"falci":
			if risky:
				hp = maxf(1.0, hp * 0.5)
				grow()
				grow()
			else:
				heal(most_hp * 0.5)
	happened.emit(&"dealt", {"who": traveler, "risky": risky})
	traveler = -1


func _over(won: bool) -> void:
	state = "son"
	wins += int(won)
	hp = maxf(hp, 1.0) if won else 0.0
	happened.emit(&"over", {"won": won})
	store()


# ---------------------------------------------------------------- kayıt

func store() -> void:
	if not on_disk:
		return
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"version": 2, "laces": laces, "houses": houses, "best": best, "wins": wins, "seen": seen, "speed": speed}))


func restore() -> void:
	if not on_disk or not FileAccess.file_exists(SAVE):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not data is Dictionary:
		return
	laces = maxi(0, _whole(data.get("laces")))
	wins = maxi(0, _whole(data.get("wins")))
	speed = clampi(_whole(data.get("speed")), 1, 3)
	var kept: Variant = data.get("houses")
	for item in HOUSES:
		houses[item.id] = clampi(_whole(kept.get(item.id)) if kept is Dictionary else 0, 0, int(item.most))
	seen.clear()
	# İlk prototipin rekoru ve defteri başka bir oyunu anlatır: yalnız bağcık, evler ve bitirişler taşınır.
	if _whole(data.get("version")) < 2:
		best = 3 if wins > 0 else 0
		return
	best = clampi(_whole(data.get("best")), 0, 3)
	if data.get("seen") is Array:
		for id: Variant in data.seen:
			if id is String and id not in seen:
				seen.append(id)


static func _whole(value: Variant) -> int:
	return int(value) if (value is float or value is int) and is_finite(float(value)) else 0


# ---------------------------------------------------------------- robot

## Sıradan oyuncu: kartı önerilen yere koyar, kırmızı alandan geri kaçar, sıkışınca TEPİNİR.
func bot() -> void:
	match state:
		"koy", "son":
			for turn in 30:
				var cheap := {}
				for item in homes():
					if house(item.id) < int(item.most) and (cheap.is_empty() or house_cost(item) < house_cost(cheap)):
						cheap = item
				if cheap.is_empty() or not build(cheap):
					break
			start()
		"sec":
			var top := -INF
			var pick := offer[0]
			for card in offer:
				var score := randf() * 1.5
				match card.type:
					"fuse":
						score += 20.0
					"shoe":
						score += 3.0 * float(legs.any(func(leg: Dictionary) -> bool: return leg.id == card.id)) + 2.0 * float(legs.any(func(leg: Dictionary) -> bool: return leg.id == ""))
					"sole":
						score += 1.8
					_:
						score += 1.6
				if score > top:
					top = score
					pick = card
			take(pick)
		"durak":
			deal(hp > most_hp * 0.8 and randf() < 0.4)
		"yol":
			way = 1
			var danger := false
			for spot in zones:
				if spot.b > tail() and spot.a < front() and spot.wait < 1.1:
					danger = true
					if spot.kind in ["kirbac", "ayna", "sakiz"]:
						way = -1
			if legs.any(func(leg: Dictionary) -> bool: return leg.tied > 4.0):
				way = -1
			if rage >= 1.0 and (foes.size() > 12 or hp < most_hp * 0.4 or (danger and zones.any(func(spot: Dictionary) -> bool: return spot.wait < 0.45))):
				stamp()
			running = foes.size() < 5 and breath > 0.3
			# Orta halli oyuncu: arada en iyi iki ayağını biriktirir, sürü burnuna gelince bırakır, izlerin üstüne çeker.
			var close := foes.filter(func(foe: Dictionary) -> bool: return foe.x > x and gap(foe) < 40.0).size()
			if held() > 0:
				if legs.all(func(leg: Dictionary) -> bool: return not leg.get("up", false) or leg.load >= 3) and close > 0:
					release()
			elif randf() < 0.01 and (close > 3 or not the_boss().is_empty()):
				var order := range(legs.size())
				order.sort_custom(func(a: int, b: int) -> bool: return legs[a].lv > legs[b].lv)
				for at: int in order.slice(0, 2):
					if legs[at].id != "":
						hold(at)
			if close > 5 and clock > _retreat + 9.0 and prints.filter(func(mark: Dictionary) -> bool: return mark.x > x - 50.0).size() >= 2:
				_retreat = clock
			if clock < _retreat + 0.7 and _retreat > 0.0:
				way = -1
