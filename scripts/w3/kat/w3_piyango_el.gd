extends RefCounted
## SİSTEM PİYANGOSU'nun altındaki sistem: KÂĞIT, EL, BAĞ, EVRİM, KAYNAŞMA ve SON ÇİVİ. Katın kendisi w3_kat_piyango.gd, burada "k".
## Zincir: her özel çivi bir TAKIMDANDIR ve çarpan topa o takımın kâğıdını takar -> beş kâğıt ya da düşüş EL açar (floş en iyisi)
## -> aynı takımdan yan yana iki çivi BAĞ kurar, bir çarpışta iki kâğıt verir -> aynı çivi üst üste seviye atlar, Sv.3 + geliştirme EVRİM
## -> Sv.2 çivinin üstüne başka takımdan çivi KAYNAŞIR (iki takım birden) -> iki ayrı kaynaşmış çivi SON ÇİVİ olur.
## Tek tarif yeri burasıdır: KATALOG'un TARİFLER sekmesi, kart ipuçları ve denetim buradan okur. Bulunanlar DEX'e (note) yazılır.

const ORDER: Array[String] = ["karo", "kupa", "sinek", "maca"]
const SUITS: Dictionary = {
	"karo": {"name": "KARO", "tint": Color("ffb52e")},
	"kupa": {"name": "KUPA", "tint": Color("ff6f96")},
	"sinek": {"name": "SİNEK", "tint": Color("5fd46a")},
	"maca": {"name": "MAÇA", "tint": Color("8f9dff")},
}
const OF_PIN: Dictionary[String, String] = {
	"altin": "karo", "sayan": "karo", "kumar": "karo", "koyun": "kupa", "kedi": "kupa", "obur": "kupa",
	"cogal": "sinek", "zipzip": "sinek", "durtuk": "sinek", "patlak": "maca", "simsek": "maca", "mavi": "maca",
}
## Zayıftan güçlüye. boost: topun değerine eklenen kat.
const HANDS: Dictionary = {
	"per": {"name": "PER", "boost": 0.2},
	"doper": {"name": "DÖPER", "boost": 0.3},
	"uc": {"name": "ÜÇ KÂĞIT", "boost": 0.45},
	"takim": {"name": "DÖRT TAKIM", "boost": 0.5},
	"ful": {"name": "FUL", "boost": 0.7},
	"kare": {"name": "KARE", "boost": 1.0},
	"flos": {"name": "FLOŞ", "boost": 1.6},
}
const FULL := 5
const FUSE := 2
const EVOLVE := 3
const NEED := 2
const MOST := 5
const BOND := 44.0
const REST := 0.7
const SHOW := 1.3
## Çivi -> {up: gereken geliştirme, name, text}
const EVOLVES: Dictionary = {
	"cogal": {"up": "cift", "name": "FOTOKOPİ MAKİNESİ", "text": "Tek topu dörde çoğaltır."},
	"patlak": {"up": "puan", "name": "ZİNCİRLEME HATA", "text": "Patlayınca üç özel çiviyi daha patlatır."},
	"koyun": {"up": "kova", "name": "SÜRÜ BAŞI", "text": "Her çarpışta tahtaya bir kuzu çağırır."},
	"obur": {"up": "cep", "name": "DİPSİZ MİDE", "text": "Yakındaki bütün topları yutar, üç kat tükürür."},
	"kumar": {"up": "makara", "name": "HİLELİ ZAR", "text": "Hiç kaybetmez. Arada beş kat atar."},
	"durtuk": {"up": "durt", "name": "DEPREM DÜĞMESİ", "text": "Dört saniyede bir kendi kendine tahtayı hoplatır."},
	"sayan": {"up": "makara", "name": "PARA MAKİNESİ", "text": "Sekizde değil dörtte bir makara döndürür."},
	"mavi": {"up": "top", "name": "SONSUZ DÖNGÜ", "text": "Top başa döner, kopyası düşmeye devam eder."},
	"zipzip": {"up": "durt", "name": "TRAMBOLİN", "text": "Topu tahtanın en üstüne fırlatır."},
	"simsek": {"up": "usta", "name": "TRAFO", "text": "Tahtadaki on özel çiviye birden çarpar."},
	"altin": {"up": "usta", "name": "KÜLÇE", "text": "Çevresindeki düz çivileri de altına çevirir."},
	"kedi": {"up": "kova", "name": "ALTI KOLLU PATİ", "text": "Yakından geçen her topu birden yukarı vurur."},
}
const EVO_ORDER: Array[String] = ["cogal", "patlak", "koyun", "obur", "kumar", "durtuk", "sayan", "mavi", "zipzip", "simsek", "altin", "kedi"]
const MIXES: Dictionary = {
	"karo+kupa": {"name": "YUMURTLAYAN KOYUN", "text": "Yürür, çarpınca altın yumurta top bırakır.", "tint": Color("ffd98a"), "wait": 1.5, "r": 10.5},
	"karo+sinek": {"name": "ÇARKIFELEK", "text": "Her çarpışta döner: kat, top, makara, çarpan. Boş yok.", "tint": Color("e2f07a"), "wait": 1.6, "r": 10.5},
	"karo+maca": {"name": "KASA SOYGUNU", "text": "Patlar, topun parasını o an öder. Top da sende kalır.", "tint": Color("ffb37a"), "wait": 2.4, "r": 10.5},
	"kupa+sinek": {"name": "TAVŞAN DELİĞİ", "text": "Top içine düşer, başka bir özel çivinin üstünden çıkar.", "tint": Color("c9f0a8"), "wait": 0.6, "r": 10.5},
	"kupa+maca": {"name": "BOMBACI KEDİ", "text": "Durmadan özel çivilere bomba atar.", "tint": Color("ff9ac0"), "wait": 1.2, "r": 10.5},
	"sinek+maca": {"name": "LANGIRT KOLU", "text": "Topu yukarı çakar. Sonraki çarpışlar üç kat.", "tint": Color("a8e0ff"), "wait": 0.5, "r": 10.5},
}
## İki kaynaşmış çivinin ORTAK takımı belirler; ortak yoksa dört takım birden JOKER olur.
const LASTS: Dictionary = {
	"joker": {"name": "JOKER", "text": "Topun elinde en çok ne varsa ondan iki kâğıt daha takar.", "tint": Color("d79bff"), "wait": 0.8, "r": 13.0},
	"kalp": {"name": "MAKİNENİN KALBİ", "text": "Her 40 çarpışta bir atar, bütün özel çiviler aynı anda çalar.", "tint": Color("ff4f7a"), "wait": 0.6, "r": 13.0},
	"delik": {"name": "KARA DELİK", "text": "Topları çevresinde döndürür, sonra hepsini değerlenmiş fırlatır.", "tint": Color("b07aff"), "wait": 0.6, "r": 13.0},
}
## KATALOG satırları. "huy_" olanlar hep açıktır; how: nasıl bulunur; does: ne yapar.
const RECIPES: Array[Dictionary] = [
	{"group": "TAKIM", "id": "huy_karo", "name": "KARO", "how": "Altın Çivi, Para Sayan, Kumarbaz.", "does": "Para takımı. Bu çivilere çarpan top bir KARO alır.", "sheet": "piyango_kagit", "frame": 0},
	{"group": "TAKIM", "id": "huy_kupa", "name": "KUPA", "how": "Koyun Çivi, Pati, Top Yiyen.", "does": "Canlı takımı. Bu çivilere çarpan top bir KUPA alır.", "sheet": "piyango_kagit", "frame": 1},
	{"group": "TAKIM", "id": "huy_sinek", "name": "SİNEK", "how": "Çoğaltan, Zıpzıp, Dürtük.", "does": "Hareket takımı. Bu çivilere çarpan top bir SİNEK alır.", "sheet": "piyango_kagit", "frame": 2},
	{"group": "TAKIM", "id": "huy_maca", "name": "MAÇA", "how": "Patlayan, Kaçak Elektrik, Mavi Ekran.", "does": "Kaza takımı. Bu çivilere çarpan top bir MAÇA alır.", "sheet": "piyango_kagit", "frame": 3},
	{"group": "EL", "id": "el_per", "how": "Topta aynı takımdan iki kâğıtla cebe düş."},
	{"group": "EL", "id": "el_doper", "how": "İki takımdan ikişer kâğıt."},
	{"group": "EL", "id": "el_uc", "how": "Aynı takımdan üç kâğıt."},
	{"group": "EL", "id": "el_takim", "how": "Dört takımın dördünden de birer kâğıt."},
	{"group": "EL", "id": "el_ful", "how": "Bir takımdan üç, öbüründen iki kâğıt."},
	{"group": "EL", "id": "el_kare", "how": "Aynı takımdan dört kâğıt."},
	{"group": "EL", "id": "el_flos", "how": "Beş kâğıdın beşi de aynı takımdan. Bağ kurmadan zor."},
	{"group": "BAĞ", "id": "bag_karo", "how": "İki KARO çivisini yan yana çak, birine top çarpsın."},
	{"group": "BAĞ", "id": "bag_kupa", "how": "İki KUPA çivisini yan yana çak, birine top çarpsın."},
	{"group": "BAĞ", "id": "bag_sinek", "how": "İki SİNEK çivisini yan yana çak, birine top çarpsın."},
	{"group": "BAĞ", "id": "bag_maca", "how": "İki MAÇA çivisini yan yana çak, birine top çarpsın."},
	{"group": "EVRİM", "id": "evrim_cogal", "how": "Çoğaltan Sv.3 + İKİZ TOP Sv.2."},
	{"group": "EVRİM", "id": "evrim_patlak", "how": "Patlayan Sv.3 + ÇİVİ CİLASI Sv.2."},
	{"group": "EVRİM", "id": "evrim_koyun", "how": "Koyun Çivi Sv.3 + AÇGÖZLÜ KOVA Sv.2."},
	{"group": "EVRİM", "id": "evrim_obur", "how": "Top Yiyen Sv.3 + DERİN CEPLER Sv.2."},
	{"group": "EVRİM", "id": "evrim_kumar", "how": "Kumarbaz Sv.3 + MAKARA YAĞI Sv.2."},
	{"group": "EVRİM", "id": "evrim_durtuk", "how": "Dürtük Sv.3 + DÜRTME HAKKI Sv.2."},
	{"group": "EVRİM", "id": "evrim_sayan", "how": "Para Sayan Sv.3 + MAKARA YAĞI Sv.2."},
	{"group": "EVRİM", "id": "evrim_mavi", "how": "Mavi Ekran Sv.3 + CEP DOLUSU TOP Sv.2."},
	{"group": "EVRİM", "id": "evrim_zipzip", "how": "Zıpzıp Sv.3 + DÜRTME HAKKI Sv.2."},
	{"group": "EVRİM", "id": "evrim_simsek", "how": "Kaçak Elektrik Sv.3 + ÇİVİ USTASI Sv.2."},
	{"group": "EVRİM", "id": "evrim_altin", "how": "Altın Çivi Sv.3 + ÇİVİ USTASI Sv.2."},
	{"group": "EVRİM", "id": "evrim_kedi", "how": "Pati Sv.3 + AÇGÖZLÜ KOVA Sv.2."},
	{"group": "KAYNAŞMA", "id": "kay_karo+kupa", "how": "Sv.2 KARO çivisinin üstüne KUPA çak. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_karo+sinek", "how": "Sv.2 KARO çivisinin üstüne SİNEK çak. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_karo+maca", "how": "Sv.2 KARO çivisinin üstüne MAÇA çak. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_kupa+sinek", "how": "Sv.2 KUPA çivisinin üstüne SİNEK çak. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_kupa+maca", "how": "Sv.2 KUPA çivisinin üstüne MAÇA çak. Tersi de olur."},
	{"group": "KAYNAŞMA", "id": "kay_sinek+maca", "how": "Sv.2 SİNEK çivisinin üstüne MAÇA çak. Tersi de olur."},
	{"group": "SON KAYNAŞMA", "id": "son_joker", "how": "Kaynaşmış iki çivi, dört takım bir arada. Örnek: KARO+KUPA ile SİNEK+MAÇA."},
	{"group": "SON KAYNAŞMA", "id": "son_kalp", "how": "Kaynaşmış iki çivi, ortak takımları KARO ya da KUPA."},
	{"group": "SON KAYNAŞMA", "id": "son_delik", "how": "Kaynaşmış iki çivi, ortak takımları SİNEK ya da MAÇA."},
]

var k: Node2D
## Kaynaşma gösterisi: {a, b, key, first, at}; left > 0 iken kat durur.
var show: Dictionary = {}
var show_left := 0.0
var last_hand := ""
var last_suits: Array = []
var last_age := 9.0
var hands := 0
## Yan yana aynı takım: {a, b, suit, flash}
var links: Array[Dictionary] = []

var _link_left := 0.0
var _charge := 0
var _seen_hits := 0
## Kalbin atışı: {at, age}
var _waves: Array[Dictionary] = []
## Kedinin bombaları: {from, pin, age}
var _bombs: Array[Dictionary] = []
## Açılan eller: {at, hand, suits, age}
var _fans: Array[Dictionary] = []


# ---------------------------------------------------------------- tarifler

static func pair(a: String, b: String) -> String:
	return a + "+" + b if ORDER.find(a) < ORDER.find(b) else b + "+" + a


static func suits_of(kind: String) -> Array:
	if OF_PIN.has(kind):
		return [OF_PIN[kind]]
	return Array(kind.split("+")) if MIXES.has(kind) else []


static func last_of(a: String, b: String) -> String:
	for suit: String in suits_of(a):
		if suit in suits_of(b):
			return "kalp" if suit in ["karo", "kupa"] else "delik"
	return "joker"


## Kâğıtların en iyi eli; el yoksa boş.
static func best(cards: Array) -> String:
	var many: Array = ORDER.map(func(suit: String) -> int: return cards.count(suit))
	many.sort()
	many.reverse()
	if many[0] >= 5:
		return "flos"
	if many[0] == 4:
		return "kare"
	if many[0] == 3 and many[1] >= 2:
		return "ful"
	if many[3] >= 1:
		return "takim"
	if many[0] == 3:
		return "uc"
	if many[0] == 2:
		return "doper" if many[1] == 2 else "per"
	return ""


static func main_suit(cards: Array) -> String:
	var pick := ""
	for suit in ORDER:
		if cards.count(suit) > cards.count(pick):
			pick = suit
	return pick


static func info(kind: String) -> Dictionary:
	return MIXES[kind] if MIXES.has(kind) else LASTS[kind]


static func is_new(kind: String) -> bool:
	return MIXES.has(kind) or LASTS.has(kind)


func known(entry: String) -> bool:
	return k.game.progress.dex.has("piyango:" + entry)


## Kaynaşmışın adı; bulunmadıysa söylenmez.
func title(kind: String) -> String:
	return info(kind).name if known(("son_" if LASTS.has(kind) else "kay_") + kind) else "???"


## Eldeki çivi bu çivinin üstüne çakılırsa ne olur: "koy", "ayni", "besle", "kaynas", "sil", "dolu".
func what_if(held: String, pin: Dictionary) -> String:
	if pin.kind == k.PLAIN or pin.copy > 0.0:
		return "koy"
	if LASTS.has(pin.kind) or MIXES.has(pin.kind) and OF_PIN[held] in suits_of(pin.kind):
		return "besle" if pin.lv < MOST else "dolu"
	if MIXES.has(pin.kind):
		return "sil"
	if pin.kind == held:
		return "ayni" if pin.lv < MOST else "dolu"
	return "kaynas" if pin.lv >= FUSE and OF_PIN[held] != OF_PIN[pin.kind] else "sil"


## Tahtadaki iki ayrı kaynaşmış çivi son çiviye hazır mı? {a, b, key} ya da boş.
func last_plan() -> Dictionary:
	var list: Array = k._pins.filter(func(pin: Dictionary) -> bool: return MIXES.has(pin.kind))
	for i in list.size():
		for j in range(i + 1, list.size()):
			if list[i].kind != list[j].kind:
				var key := last_of(list[i].kind, list[j].kind)
				if not k._pins.any(func(pin: Dictionary) -> bool: return pin.kind == key):
					return {"a": list[i], "b": list[j], "key": key}
	return {}


## Kartın altındaki tek satır: bu çivi şimdi neye yarar?
func hint(kind: String) -> Array:
	if LASTS.has(kind):
		return ["İKİ ÇİVİ TEK OLUR", Color("7a2fb0")]
	var rank := 0
	var mates := 0
	var kin := 0
	for pin: Dictionary in k._pins:
		if pin.life >= 0.0 or pin.copy > 0.0:
			continue
		var what := what_if(kind, pin)
		if what == "ayni":
			rank = maxi(rank, pin.lv)
		elif what == "kaynas":
			mates += 1
		if OF_PIN[kind] in suits_of(pin.kind):
			kin += 1
	if rank >= EVOLVE - 1:
		var up: String = EVOLVES[kind].up
		return ["EVRİMLEŞİR!", RetroUI.PEN_RED] if k.lv(up) >= NEED else ["EVRİM: %s Sv.%d" % [W3Kats.row("piyango", up).name, NEED], RetroUI.PEN_RED]
	if mates > 0:
		return ["%d ÇİVİYLE KAYNAŞIR" % mates, Color("7a2fb0")]
	if rank > 0:
		return ["ÜSTÜNE ÇAK: Sv.%d" % (rank + 1), Color("23704a")]
	return ["%s BAĞI KURAR" % SUITS[OF_PIN[kind]].name, Color("23704a")] if kin > 0 else ["", Color.WHITE]


# ---------------------------------------------------------------- çakma

func fuse(pin: Dictionary, held: String) -> void:
	var key := pair(OF_PIN[held], OF_PIN[pin.kind])
	_present(pin.kind, held, key, "kay_" + key, pin.at, pin.evo)
	pin.lv = 2 if pin.evo or pin.lv >= 4 else 1
	pin.kind = key
	pin.evo = false
	_fresh_pin(pin)


func finish_last() -> void:
	var plan := last_plan()
	if plan.is_empty():
		return
	_present(plan.a.kind, plan.b.kind, plan.key, "son_" + plan.key, plan.a.at, false)
	plan.a.lv = 2 if plan.a.lv >= 3 and plan.b.lv >= 3 else 1
	plan.a.kind = plan.key
	_fresh_pin(plan.a)
	plan.b.kind = k.PLAIN
	plan.b.lv = 1
	_fresh_pin(plan.b)
	# İki çivi eksildi: son çivinin yanında üç bedava özel çivi biter, tahta boşalmaz.
	for n in 3:
		var near := {}
		var low := 80.0
		for pin: Dictionary in k._pins:
			var gap: float = (pin.home as Vector2).distance_to(plan.a.home)
			if pin.kind == k.PLAIN and pin.life < 0.0 and gap < low:
				low = gap
				near = pin
		if not near.is_empty():
			near.kind = k._roll_pin()
			near.lv = 1
			_fresh_pin(near)


func _fresh_pin(pin: Dictionary) -> void:
	pin.copy = 0.0
	pin.cool = 0.0
	pin.count = 0
	pin.beat = 0.0
	pin.flash = 0.5
	_link_left = 0.0


func _present(a: String, b: String, key: String, entry: String, at: Vector2, evo: bool) -> void:
	show = {"a": a, "b": b, "key": key, "first": not known(entry), "at": at, "evo": evo}
	show_left = SHOW if not k.quiet else 0.0
	k.job("birles")
	k.play("buyuk_surum", 1.1 if LASTS.has(key) else 1.35)
	k.jolt(9.0 if LASTS.has(key) else 5.0, 0.4)
	if k.quiet:
		k.note(entry, at)
	else:
		show["entry"] = entry


func _check_evolve(pin: Dictionary) -> void:
	if pin.evo or pin.lv < EVOLVE or pin.copy > 0.0 or not EVOLVES.has(pin.kind) or k.lv(EVOLVES[pin.kind].up) < NEED:
		return
	pin.evo = true
	_fresh_pin(pin)
	k.note("evrim_" + str(pin.kind), pin.at)
	k.shout(EVOLVES[pin.kind].name, RetroUI.ACCENT_AMBER)
	k.play("buyuk_surum", 1.5)
	k.jolt(5.0, 0.3)
	k.fx.ring(pin.at, RetroUI.ACCENT_AMBER, 60.0, 0.5)
	k.fx.burst(pin.at, RetroUI.ACCENT_AMBER, 22, 190.0)


# ---------------------------------------------------------------- kâğıt ve el

## Özel çivi çaldı: topa kâğıt takar, bağlıysa komşusununkini de.
func deal(ball: Dictionary, pin: Dictionary) -> void:
	if ball.flat or ball.mute or pin.rest > 0.0:
		return
	pin.rest = REST
	if pin.kind == "joker":
		var suit := main_suit(ball.cards)
		if suit == "":
			suit = ORDER.pick_random()
		for n in 2:
			_give_card(ball, suit)
		return
	for suit: String in suits_of(pin.kind):
		_give_card(ball, suit)
	var used: Array[String] = []
	for link in links:
		if link.suit in used or not is_same(link.a, pin) and not is_same(link.b, pin):
			continue
		used.append(link.suit)
		link.flash = 0.35
		var other: Dictionary = link.b if is_same(link.a, pin) else link.a
		other.flash = maxf(other.flash, 0.2)
		k.note("bag_" + str(link.suit), pin.at)
		_give_card(ball, link.suit)


func _give_card(ball: Dictionary, suit: String) -> void:
	ball.cards.append(suit)
	ball.card_age = 0.0
	if ball.cards.size() >= FULL:
		open_hand(ball, ball.at)


## Eli açar: kat ekler, sonra elin kendi numarası olur. El yoksa kâğıtlar yanar.
func open_hand(ball: Dictionary, at: Vector2) -> void:
	var cards: Array = ball.cards.duplicate()
	ball.cards.clear()
	var hand := best(cards)
	if hand == "":
		return
	var suit := main_suit(cards)
	var tint: Color = SUITS[suit].tint
	var first: bool = not known("el_" + hand)
	k.note("el_" + hand, at)
	hands += 1
	last_hand = hand
	last_suits = cards
	last_age = 0.0
	ball.boost += HANDS[hand].boost
	cards.sort_custom(func(a: String, b: String) -> bool: return ORDER.find(a) < ORDER.find(b))
	if _fans.size() < 5:
		_fans.append({"at": at, "hand": hand, "suits": cards, "age": 0.0})
	k.play("al", 1.0 + 0.12 * HANDS.keys().find(hand), 60, -3.0)
	if first:
		_teach(hand)
	match hand:
		"doper":
			k._spins += 1
		"uc":
			_trick(ball, suit, at)
		"takim":
			k._craft += 1
			k.fx.word(at + Vector2(0, -30), "ÇİVİ YAKLAŞTI", RetroUI.ACCENT_GREEN, 9)
		"ful":
			k._raise(0.5)
			k._spins += 1
		"kare":
			k.shout("KARE: BÜTÜN %s ÇİVİLERİ" % SUITS[suit].name, tint)
			k.jolt(5.0, 0.25)
			_chorus(ball, suit, at)
		"flos":
			k.shout("FLOŞ! %s YAĞIYOR" % SUITS[suit].name, tint)
			k.jolt(10.0, 0.5)
			k.play("yuzde", 1.2)
			k.fx.burst(at, tint, 30, 240.0)
			k._raise(0.4)
			for n in 9:
				_extra(Vector2(170 + n * 37, 40 + (n % 3) * 6), Vector2(randf_range(-40, 40), 10), 1.4)


## Üç Kâğıt her takımda başka numaradır.
func _trick(ball: Dictionary, suit: String, at: Vector2) -> void:
	match suit:
		"karo":
			ball.gold = minf(2.5, float(ball.gold) + 0.6)
			k.fx.burst(at, SUITS.karo.tint, 14)
		"kupa":
			for n in 2:
				_extra(Vector2(clampf(at.x + (n - 0.5) * 60.0, 150, 490), 46), Vector2(0, 20), 1.0, 1)
		"sinek":
			ball.vel = Vector2(randf_range(-120, 120), -380.0)
			for n in 2:
				_extra(at - Vector2(0, 8), Vector2((n - 0.5) * 260.0, -300.0), 1.0)
		"maca":
			k._booms.append({"at": at, "reach": 74.0, "power": 2.0, "left": 0.05})


func _extra(at: Vector2, vel: Vector2, gold: float, kind := 0) -> void:
	var ball: Dictionary = k._spawn(at, vel, 0.025 * (1.0 + k.up("puan")), kind)
	ball.gold = gold
	ball.mute = true


## O takımın bütün çivileri birden çalar.
func _chorus(ball: Dictionary, suit: String, at: Vector2) -> void:
	var many := 0
	for pin: Dictionary in k._pins:
		if suit in suits_of(pin.kind) and many < 14:
			many += 1
			k._bolts.append({"from": at, "to": pin.at, "left": 0.3, "tint": SUITS[suit].tint})
			k._count_hit(ball, pin, 3.0 * k._skill(pin))


func _teach(hand: String) -> void:
	k._quip_left = 0.0
	k._talk({
		"per": "İki aynı kâğıt: PER. Top biraz daha eder.",
		"doper": "DÖPER. Makarayı da çevirdin.",
		"uc": "Aynı takımdan üç: ÜÇ KÂĞIT. Adı üstünde.",
		"takim": "Dört takım birden. Yeni çivin yaklaştı.",
		"ful": "FUL! Bunu evde çalıştın sen.",
		"kare": "KARE. O takımın çivileri çıldırdı.",
		"flos": "FLOŞ MU? Müdürü arıyorum.",
	}[hand], 2 if hand in ["kare", "flos"] else 1)


# ---------------------------------------------------------------- çivinin işi

## Evrimleşmiş ve kaynaşmış çiviler. Doğru dönerse çivinin eski işi yapılmaz.
func ring(ball: Dictionary, pin: Dictionary) -> bool:
	if is_new(pin.kind):
		_ring_new(ball, pin)
		return true
	if not pin.evo:
		return false
	var at: Vector2 = pin.at
	var skill: float = k._skill(pin)
	var tint: Color = k.PINS[pin.kind].tint
	match str(pin.kind):
		"cogal":
			for n in 3:
				var twin: Dictionary = k._spawn(ball.at, Vector2.from_angle(-PI * (0.25 + 0.25 * n)) * 230.0, float(ball.worth) * minf(0.8, 0.4 * skill), ball.kind)
				twin.last = pin
				twin.last_age = 0.0
				twin.gold = ball.gold
				twin.mute = true
				twin.age = ball.age * 0.7
			k.fx.ring(at, tint, 34.0)
			k.play("dll_takas", 1.4)
			return true
		"patlak":
			var near: Array = _specials().filter(func(other: Dictionary) -> bool: return not is_same(other, pin))
			near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a.at as Vector2).distance_squared_to(at) < (b.at as Vector2).distance_squared_to(at))
			for n in mini(3, near.size()):
				k._booms.append({"at": near[n].at, "reach": 56.0, "power": skill, "left": 0.2 + n * 0.12})
		"koyun":
			if k._pins.filter(func(other: Dictionary) -> bool: return other.life >= 0.0).size() < 8:
				var lamb: Dictionary = k._new_pin(Vector2(clampf(at.x - pin.way * 26.0, 146, 494), pin.home.y + 14.0), "koyun")
				lamb.life = 10.0
				k._pins.append(lamb)
				k.play("me", 1.4, 120)
			return true
		"obur":
			for other: Dictionary in k._balls:
				if not other.flat and other.stuck <= 0.0 and (other.at as Vector2).distance_to(at) < 84.0:
					other.eaten = pin
					other.stuck = 0.8
					other.boost += minf(3.0, 1.6 * skill)
			k.play("mo", 1.2)
			k.fx.word(at, "HAP HAP HAP", tint, 12)
			return true
		"kumar":
			var big := randf() < 0.25
			ball.boost += 4.0 if big else 2.0
			k.fx.word(at, "x5!" if big else "x3!", RetroUI.ACCENT_AMBER, 17 if big else 14)
			k.fx.burst(at, RetroUI.ACCENT_AMBER, 12)
			k.play("yuzde", 1.3)
			return true
		"sayan":
			pin.count += 1
			if int(pin.count) % 4 == 0:
				k.note("sayan", at)
				k.pay(at, k._unit() * 2.0 * skill, true)
				k._spins += 1
				k.play("dll_al", 1.4)
			return true
		"mavi":
			var twin: Dictionary = k._spawn(ball.at, ball.vel, float(ball.worth) * 0.7, ball.kind)
			twin.last = pin
			twin.last_age = 0.0
			twin.boost = ball.boost
			twin.gold = ball.gold
			twin.age = ball.age
			twin.mute = true
		"zipzip":
			ball.vel = Vector2(randf_range(-150, 150), -500.0 * signf(k._down.y + 0.01))
			ball.boost += 0.15 * skill
			k._raise(0.05 * skill)
			k.fx.ring(at, tint, 30.0, 0.25)
			k.play("zipla", 0.9, 60, 4.0)
			return true
		"simsek":
			var list := _specials()
			list.shuffle()
			for other: Dictionary in list.slice(0, 10):
				if not is_same(other, pin):
					k._bolts.append({"from": at, "to": other.at, "left": 0.25})
					k._count_hit(ball, other, 2.0 * skill)
			k.play("sok", 1.4, 80)
			return true
		"altin":
			for other: Dictionary in k._pins:
				if other.kind == k.PLAIN and (other.at as Vector2).distance_to(at) < 62.0:
					other.gild = 5.0
			k.fx.ring(at, RetroUI.ACCENT_AMBER, 62.0, 0.35)
		"kedi":
			for other: Dictionary in k._balls:
				if not other.flat and other.stuck <= 0.0 and (other.at as Vector2).distance_to(at) < 84.0:
					other.vel = Vector2(randf_range(-150, 150), -390.0 * signf(k._down.y + 0.01))
					other.boost += 0.25 * skill
			k.fx.ring(at, tint, 84.0, 0.3)
			k.fx.word(at, "PATİ x6!", tint, 13)
			k.play("kedi_miyav", 1.0, 100)
			return true
	return false


func _ring_new(ball: Dictionary, pin: Dictionary) -> void:
	var at: Vector2 = pin.at
	var tint: Color = info(pin.kind).tint
	var skill: float = k._skill(pin)
	match str(pin.kind):
		"karo+kupa":
			_egg(pin, float(ball.worth) * 0.5)
		"karo+sinek":
			pin.beat = 0.7
			var prize := randi() % 5
			match prize:
				0:
					ball.boost += minf(2.0, skill)
				1:
					k._ammo += 1
				2:
					k._spins += 1
				3:
					k._raise(0.2 * skill)
				4:
					ball.gold = minf(2.5, float(ball.gold) + 0.6)
			k.fx.word(at, ["x2", "+1 TOP", "MAKARA", "ÇARPAN", "ALTIN"][prize], tint, 13)
			k.play("cit", 1.5, 40)
		"karo+maca":
			var worth: float = float(ball.worth) * k._heat(ball) * (1.0 + k.up("cep")) * 0.35 * minf(2.0, skill)
			k.pay(at, worth, true)
			k._round_sum += worth
			k._booms.append({"at": at, "reach": 58.0, "power": skill, "left": 0.08})
			k.fx.word(at - Vector2(0, 14), "SOYGUN!", tint, 13)
			k.play("patla", 1.2, 80, -4.0)
		"kupa+sinek":
			var list := _specials().filter(func(other: Dictionary) -> bool: return not is_same(other, pin) and other.kind != "kupa+sinek" and other.cool <= 0.0)
			if list.is_empty():
				return
			var goal: Dictionary = list.pick_random()
			k.fx.spores(at, goal.at, tint)
			ball.at = (goal.at as Vector2) - Vector2(0, k._pin_r(goal) + 13.0)
			ball.vel = Vector2(randf_range(-20, 20), 70.0)
			ball.stuck = 0.2
			ball.boost += 0.15 * skill
			ball.age = minf(ball.age, 9.0)
			k.fx.ring(ball.at, tint, 22.0, 0.25)
			k.play("dll_takas", 1.7, 60)
		"kupa+maca":
			for n in 2:
				_throw(pin)
		"sinek+maca":
			pin.beat = 0.25
			ball.vel = Vector2(randf_range(-190, 190), -480.0 * signf(k._down.y + 0.01))
			ball.hot = maxi(ball.hot, 3 + int(pin.lv))
			k.fx.word(at, "ŞLAK!", tint, 12)
			k.play("tokat", 0.8, 50)
		"joker":
			k.fx.word(at, "JOKER!", tint, 12)
			k.play("sihir", 1.5, 90, -3.0)
		"kalp":
			_charge += 6
		"delik":
			pin.beat = maxf(pin.beat, 6.0)


func _egg(pin: Dictionary, worth: float) -> void:
	var egg: Dictionary = k._spawn((pin.at as Vector2) + Vector2(0, 14), Vector2(randf_range(-60, 60), 30), maxf(worth, 0.025 * (1.0 + k.up("puan"))))
	egg.gold = 1.3 + 0.1 * int(pin.lv)
	egg.mute = true
	egg.last = pin
	egg.last_age = 0.0
	k.play("me", 1.8, 160, -4.0)


func _throw(pin: Dictionary) -> void:
	var list := _specials().filter(func(other: Dictionary) -> bool: return not is_same(other, pin))
	if not list.is_empty() and _bombs.size() < 12:
		_bombs.append({"from": pin.at, "pin": list.pick_random(), "age": 0.0, "power": k._skill(pin)})


func _specials() -> Array:
	return k._pins.filter(func(pin: Dictionary) -> bool: return pin.kind != k.PLAIN and not pin.strike)


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	last_age += delta
	_link_left -= delta
	if _link_left <= 0.0:
		_link_left = 0.25
		_relink()
	for link in links:
		link.flash = maxf(0.0, link.flash - delta)
	for ball: Dictionary in k._balls:
		ball.card_age += delta
	if k._hits < _seen_hits:
		_seen_hits = 0
	_charge += k._hits - _seen_hits
	_seen_hits = k._hits
	var busy: bool = not k._balls.is_empty()
	for pin: Dictionary in k._pins:
		pin.gild = maxf(0.0, pin.gild - delta)
		if pin.kind == k.PLAIN:
			continue
		pin.rest = maxf(0.0, pin.rest - delta)
		_step_pin(pin, busy, delta)
	for list: Array in [_fans, _waves]:
		for n in range(list.size() - 1, -1, -1):
			list[n].age += delta
			if list[n].age > 1.3:
				list.remove_at(n)
	for n in range(_bombs.size() - 1, -1, -1):
		_bombs[n].age += delta
		if _bombs[n].age >= 0.55:
			var bomb := _bombs[n]
			_bombs.remove_at(n)
			k._booms.append({"at": bomb.pin.at + Vector2(1.5, 0), "reach": 50.0, "power": 1.2 * bomb.power, "left": 0.01})


func _step_pin(pin: Dictionary, busy: bool, delta: float) -> void:
	match str(pin.kind):
		"durtuk":
			if pin.evo and busy:
				pin.beat += delta
				if pin.beat >= 4.0:
					pin.beat = 0.0
					_hop(pin)
		"karo+kupa":
			if busy:
				pin.beat += delta
				if pin.beat >= 6.0:
					pin.beat = 0.0
					_egg(pin, 0.0)
		"karo+sinek", "sinek+maca":
			pin.beat = maxf(0.0, pin.beat - delta)
		"kupa+maca":
			if busy:
				pin.beat += delta * (1.0 + 0.2 * (int(pin.lv) - 1))
				if pin.beat >= 2.8:
					pin.beat = 0.0
					_throw(pin)
		"kalp":
			if _charge >= 40 and busy:
				_charge = 0
				_beat(pin)
		"delik":
			if busy or pin.beat > 6.0:
				pin.beat += delta
			if pin.beat > 6.0:
				_swirl(pin, delta)


## Deprem Düğmesi: yakındaki toplar hoplar.
func _hop(pin: Dictionary) -> void:
	for ball: Dictionary in k._balls:
		if not ball.flat and (ball.at as Vector2).distance_to(pin.at) < 120.0:
			ball.vel = Vector2(randf_range(-90, 90), -340.0 * signf(k._down.y + 0.01))
			ball.boost += 0.2 * k._skill(pin)
	k.jolt(4.0, 0.2)
	k.fx.ring(pin.at, k.PINS.durtuk.tint, 120.0, 0.35)
	k.play("kay", 0.7, 120)


## Kalp atar: bütün özel çiviler, sıradaki topların hanesine birer kez çalar.
func _beat(pin: Dictionary) -> void:
	_waves.append({"at": pin.at, "age": 0.0})
	k.jolt(6.0, 0.25)
	k.play("kalp", 0.8, 100)
	k.fx.word(pin.at - Vector2(0, 18), "GÜM GÜM", LASTS.kalp.tint, 14)
	var balls: Array = k._balls.filter(func(ball: Dictionary) -> bool: return not ball.flat)
	if balls.is_empty():
		return
	var n := 0
	for other: Dictionary in _specials().slice(0, 26):
		var ball: Dictionary = balls[n % balls.size()]
		n += 1
		k._count_hit(ball, other, 2.0 * k._skill(pin))
		if not is_same(other, pin):
			deal(ball, other)
	_seen_hits = k._hits


func _swirl(pin: Dictionary, delta: float) -> void:
	var over: bool = pin.beat >= 8.6
	for ball: Dictionary in k._balls:
		if ball.flat or ball.stuck > 0.0:
			continue
		var gap: Vector2 = ball.at - pin.at
		if over:
			ball.vel = gap.normalized() * 420.0
			ball.boost += 0.5 * k._skill(pin)
			ball.age = minf(ball.age, 8.0)
		else:
			var spin := gap.normalized().orthogonal() * 330.0 - gap.normalized() * (gap.length() - 58.0) * 5.0
			ball.vel = (ball.vel as Vector2).lerp(spin, 1.0 - exp(-delta * 8.0))
	if over:
		pin.beat = 0.0
		k.jolt(9.0, 0.35)
		k.fx.ring(pin.at, LASTS.delik.tint, 150.0, 0.5)
		k.fx.burst(pin.at, LASTS.delik.tint, 26, 260.0)
		k.play("patla", 0.7)


func _relink() -> void:
	var old := links
	links = []
	var list := _specials().filter(func(pin: Dictionary) -> bool: return pin.sulk <= 0.0 and (OF_PIN.has(pin.kind) or MIXES.has(pin.kind)))
	for i in list.size():
		for j in range(i + 1, list.size()):
			if (list[i].at as Vector2).distance_squared_to(list[j].at) > BOND * BOND:
				continue
			for suit: String in suits_of(list[i].kind):
				if suit in suits_of(list[j].kind):
					links.append({"a": list[i], "b": list[j], "suit": suit, "flash": 0.0})
	for link in links:
		for was in old:
			if was.flash > 0.0 and is_same(was.a, link.a) and is_same(was.b, link.b) and was.suit == link.suit:
				link.flash = was.flash


# ---------------------------------------------------------------- çizim

func icon(kind: String, evo: bool, at: Vector2, size: float, tint := Color.WHITE, turn := 0.0, flip := false) -> void:
	var n := -1
	if MIXES.has(kind):
		n = 12 + MIXES.keys().find(kind)
	elif LASTS.has(kind):
		n = 18 + LASTS.keys().find(kind)
	elif evo:
		n = EVO_ORDER.find(kind)
	if n >= 0:
		k.stamp("piyango_civi", n, at, size / (30.0 * W3Art.PX), tint, turn, flip)
	elif kind == "koyun":
		k.stamp("koyun", int(k.clock * 8.0) % 6, at, size / 44.0, tint, turn, flip)
	elif kind == "kedi":
		k.stamp("altin_kedi", int(k.clock * 5.0) % 6, at, size / 52.0, tint, turn, flip)
	else:
		k._pic(k.ORDER.find(kind), 0, at, size, tint)


func card_at(suit: String, at: Vector2, size: float, turn := 0.0) -> void:
	k.stamp("piyango_kagit", ORDER.find(suit), at, size / (30.0 * W3Art.PX), Color.WHITE, turn)


## Çivilerin altına: bağlar, kalp dalgası, deliğin çevresi.
func draw_low(off: Vector2) -> void:
	for link in links:
		var a: Vector2 = link.a.at + off
		var b: Vector2 = link.b.at + off
		var tint: Color = SUITS[link.suit].tint
		k.draw_line(a, b, Color(RetroUI.INK_BLACK, 0.6), 5.0)
		k.draw_line(a, b, Color.WHITE if link.flash > 0.0 else Color(tint, 0.75), 2.0 + 6.0 * link.flash)
	for wave in _waves:
		var r: float = 340.0 * wave.age
		k.draw_arc(wave.at + off, r, 0, TAU, 40, Color(LASTS.kalp.tint, 0.5 * maxf(0.0, 1.0 - wave.age)), 5.0)
	for pin: Dictionary in k._pins:
		if pin.kind != "delik":
			continue
		var at: Vector2 = pin.at + off
		var open := clampf((pin.beat - 6.0) * 2.0, 0.0, 1.0)
		for n in 5:
			var r := (24.0 + n * 11.0) * (0.35 + 0.65 * open)
			var from: float = k.clock * (3.0 + open * 5.0) + n * 1.3
			k.draw_arc(at, r, from, from + 2.4, 16, Color(LASTS.delik.tint, 0.2 + 0.35 * open), 3.0)


## Topun üstündeki kâğıtlar.
func draw_cards(ball: Dictionary, at: Vector2, r: float) -> void:
	var n: int = ball.cards.size()
	var pop := 1.0 + 0.5 * maxf(0.0, 1.0 - ball.card_age * 5.0)
	for i in n:
		var spot := at + Vector2((i - (n - 1) * 0.5) * 6.5, -r - 9.0)
		card_at(ball.cards[i], spot, 13.0 * (pop if i == n - 1 else 1.0), (i - (n - 1) * 0.5) * 0.12)


func draw_high(off: Vector2) -> void:
	for bomb in _bombs:
		var t: float = bomb.age / 0.55
		var at: Vector2 = (bomb.from as Vector2).lerp(bomb.pin.at, t) - Vector2(0, sin(t * PI) * 46.0) + off
		k.draw_circle(at, 5.5, RetroUI.INK_BLACK)
		k.draw_circle(at, 4.0, Color("4a3560"))
		k.draw_circle(at + Vector2(3, -4), 1.8, Color("ff9a3c"))
	for fan in _fans:
		var n: int = fan.suits.size()
		var rise: float = minf(1.0, fan.age * 6.0)
		var fade := clampf((1.3 - fan.age) * 3.0, 0.0, 1.0)
		var at: Vector2 = Vector2(clampf(fan.at.x, 180, 460), clampf(fan.at.y - 34.0 * rise, 80, 300)) + off
		for i in n:
			var lean := (i - (n - 1) * 0.5) * 0.2 * rise
			k.stamp("piyango_kagit", ORDER.find(fan.suits[i]), at + Vector2((i - (n - 1) * 0.5) * 13.0 * rise, absf(lean) * 14.0), 1.1, Color(1, 1, 1, fade), lean)
		var rank: int = HANDS.keys().find(fan.hand)
		k.text(at + Vector2(0, -15), HANDS[fan.hand].name, 11 + rank * 2, Color(SUITS[main_suit(fan.suits)].tint, fade))


func draw_panel(area: Rect2) -> void:
	k._panel(area, "SON EL", Color("23704a"))
	if last_hand == "":
		k.text(area.position + Vector2(area.size.x * 0.5, 25), "ÇİVİ KÂĞIT TAKAR", 8, RetroUI.TEXT_DIM, true, 0)
		return
	for i in last_suits.size():
		card_at(last_suits[i], area.position + Vector2(9 + i * 8, 22), 15.0)
	k.text(area.position + Vector2(77, 25), HANDS[last_hand].name, 9 if last_hand != "takim" else 7, RetroUI.ACCENT_AMBER if last_age < 1.0 else RetroUI.TEXT_LIGHT, true, 0)


func draw_show() -> void:
	var t := 1.0 - show_left / SHOW
	var mid := Vector2(320, 176)
	k.draw_rect(Rect2(-12, 22, 664, 350), Color(0.06, 0.02, 0.1, 0.74))
	var row := info(show.key)
	var hit := 0.36
	if t < hit:
		var pull := 1.0 - pow(t / hit, 3.0)
		for n in 2:
			var kind: String = show.a if n == 0 else show.b
			var at := mid + Vector2((-1.0 if n == 0 else 1.0) * 190.0 * pull, sin(t * 40.0) * 3.0)
			for suit: String in suits_of(kind):
				k.draw_circle(at, 34.0, Color(SUITS[suit].tint, 0.25))
			icon(kind, n == 0 and show.evo, at, 50.0)
		return
	var age := (t - hit) / (1.0 - hit)
	var tints: Array = (suits_of(show.key) if MIXES.has(show.key) else ORDER).map(func(suit: String) -> Color: return SUITS[suit].tint)
	for i in 16:
		var a := i * TAU / 16.0 + age * 0.8
		k.draw_colored_polygon(PackedVector2Array([mid, mid + Vector2.from_angle(a - 0.09) * 260.0, mid + Vector2.from_angle(a) * 270.0, mid + Vector2.from_angle(a + 0.09) * 260.0]), Color(tints[i % tints.size()], 0.3))
	var pop := 1.0 + 0.6 * pow(maxf(0.0, 1.0 - age * 3.0), 2.0)
	k.draw_circle(mid, 52.0 * pop, Color(tints[0], 0.35))
	icon(show.key, false, mid, 80.0 * pop)
	k.text(mid + Vector2(0, -66), "SON KAYNAŞMA" if LASTS.has(show.key) else "KAYNAŞMA", 12, RetroUI.TEXT_LIGHT)
	k.text(mid + Vector2(0, 66), row.name, 22, RetroUI.ACCENT_AMBER)
	k.text(mid + Vector2(0, 84), row.text, 9, RetroUI.TEXT_LIGHT)
	if show.first:
		k.text(mid + Vector2(0, 102), "İLK KEZ! KATALOG'a yazıldı.", 10, RetroUI.ACCENT_GREEN)
	if age < 0.2:
		k.draw_rect(Rect2(-12, 22, 664, 350), Color(1, 1, 1, 0.9 * (1.0 - age * 5.0)))


## Gösteri sırasında zaman: bulundu haberi birleşme anında gelir.
func step_show(delta: float) -> void:
	show_left -= delta
	if show.has("entry") and 1.0 - show_left / SHOW > 0.36:
		k.note(show.entry, show.at)
		show.erase("entry")
