extends W3Kat
## KAT 13, ÜST ÜSTE: masaüstünde dört pencere, dört dünya. Pencereyi sürükle, öbürünün üstüne bindir: kesişen yer yaşar (w3_ust_masa.gd).
## Masada gezen canlıların balonunda istedikleri kesişim durur: iki renk ve biçim (şerit ya da kare). İstediğini alan sevinir, öder, yanındakine de bulaştırır.
## Hiç oynamayan kesişim DONAR; pencereyi oynatınca çözülür. Görünüş: w3_ust_cizim.gd. Ölçüler ekran pikseli; z yerden yükseklik.

const Masa := preload("res://scripts/w3/kat/w3_ust_masa.gd")
const Delik := preload("res://scripts/w3/kat/w3_ust_delik.gd")
const Cizim := preload("res://scripts/w3/kat/w3_ust_cizim.gd")
const RECIPES := Masa.RECIPES
const DEMOS: Array[Dictionary] = [
	{"id": "delik", "name": "EKRAN DELİNDİ"},
	{"id": "acik", "name": "DÖRT PENCERE AÇIK"},
	{"id": "cift", "name": "KOPYA, ASLININ ÜSTÜNE"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ PENCERELER"},
	{"id": "kay", "name": "YAPIŞIK PENCERELER"},
	{"id": "son0", "name": "SON: EKRAN KORUYUCU"},
	{"id": "son1", "name": "SON: MAVİ EKRAN"},
	{"id": "son2", "name": "SON: HEPSİNİ AÇ"},
]

const NAME := "ÜST ÜSTE"
const ICON := ["ust_simge", 5, 1.1, 1]
const HOW: Array[String] = [
	"PENCEREYİ SÜRÜKLE, öbürünün üstüne bindir. Kesişen yer yaşar.",
	"Azıcık binerse ŞERİT, çok binerse GENİŞ. Balondaki biçime bak.",
	"Fırlatılan pencere kayar. Boş yere bas, canlılar gelsin.",
	"Sağ tık: pencereyi kopyala. Kopyayı aslının üstüne bırak.",
]
const COUNT := "Sevinen canlı"
const SHOW := {
	"verb": "PENCERELERİ ÜST ÜSTE BİNDİR", "pay": "Kesişen yere değen canlı sevinir, para verir.",
	"steps": [["tut", "Pencereyi tut"], ["surukle", "Öbürünün üstüne sürükle"], ["bak", "Kesiştikleri yer canlanır"]],
	"time": 10.0, "warm": 6, "goal": "6 canlı sevindir",
}
const JOBS: Array[Dictionary] = [
	{"id": "dilek", "text": "12 canlıya istediğini ver", "need": 12, "did": "Dileği olan canlı", "how": [["bak", "Balonda iki renk var"], ["surukle", "O iki pencereyi bindir"], ["surukle", "Kesişimi canlıya götür"]]},
	{"id": "zincir", "text": "Tek çekişte 5 canlı sevindir", "need": 5, "most": true, "did": "Tek çekişte sevinen", "how": [["tut", "Pencereyi bırakma"], ["surukle", "Canlıların üstünde gezdir"]]},
	{"id": "karisim", "text": "5 ayrı kesişim yap", "need": 5, "most": true, "did": "Ayrı kesişim", "how": [["surukle", "Azıcık bindir: ŞERİT"], ["surukle", "Çok bindir: GENİŞ"]]},
	{"id": "cift", "text": "Kopyayı 2 kez aslına bindir", "need": 2, "did": "Bindirilen kopya", "how": [["sag", "Pencereye sağ tıkla, kopyası çıkar"], ["surukle", "Kopyayı aslının üstüne bırak"]]},
	{"id": "masa", "text": "2 masaüstünü bitir", "need": 2, "sec": 75, "did": "Biten masaüstü", "how": [["surukle", "Canlıları sevindir"], ["bak", "Aşağıdaki çubuk dolunca masa biter"]]},
	{"id": "don", "text": "Donan pencereyi 2 kez çöz", "need": 2, "did": "Çözülen pencere", "how": [["bak", "Kımıldamayan kesişim donar"], ["surukle", "Donan pencereyi oynat"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "OYUN DA PENCEREYMİŞ", "text": "Oyunun kendi penceresi küçülüyor, herkes içeride sıkıştı. Hiçbir şey donmuyor. Sürükle!", "wait": "GÖSTERİ BİTSİN, OYUN KÜÇÜLECEK"}
const PEEK := {"sheet": "ust_canli", "frame": 18, "frames": 2, "line": "Yukarısı sıcak mı? Ben kardan adamım, tatile gidiyorum."}

const BOARD: Array[Dictionary] = [
	{"id": "vergi", "name": "MUTLULUK VERGİSİ", "text": "Sevinen canlı daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "ust_canli", "frame": 3},
	{"id": "boy", "name": "BÜYÜK EKRAN", "text": "Pencereler büyür.", "cost": 8.0, "grow": 1.6, "most": 6, "value": 0.06, "unit": "x", "sheet": "ust_simge", "frame": 2},
	{"id": "hizli", "name": "HIZLI İNTERNET", "text": "Canlılar kesişimde daha çabuk sevinir.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.15, "unit": "x", "sheet": "ust_canli", "frame": 21},
	{"id": "kalabalik", "name": "DAVETİYE", "text": "Masaüstüne daha çok canlı gelir.", "cost": 10.0, "grow": 1.62, "most": 7, "value": 2.0, "unit": "+", "base": 16.0, "sheet": "ust_canli", "frame": 11},
	{"id": "kayar", "name": "YAĞLI MASAÜSTÜ", "text": "Fırlatılan pencere daha hızlı ve uzağa kayar.", "cost": 12.0, "grow": 1.62, "most": 5, "value": 0.18, "unit": "x", "sheet": "ust_canli", "frame": 1},
	{"id": "ram", "name": "EK BELLEK", "text": "Kesişim daha geç donar.", "cost": 13.0, "grow": 1.65, "most": 5, "value": 1.0, "unit": "+", "base": 5.0, "sheet": "ust_sey", "frame": 5},
	{"id": "zincir", "name": "BULAŞICI SEVİNÇ", "text": "Aynı sürüklemede sevinen her canlı öbürlerinin parasını büyütür.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 0.015, "unit": "%", "base": 0.05, "sheet": "ust_canli", "frame": 15},
	{"id": "kopya", "name": "HIZLI KOPYALAMA", "text": "Yeni kopya daha çabuk hazır olur, daha uzun kalır.", "cost": 20.0, "grow": 1.75, "most": 4, "value": 0.2, "unit": "x", "sheet": "ust_simge", "frame": 16},
	{"id": "egitim", "name": "EĞİTİM VİDEOSU", "text": "Pencereler daha çabuk büyür.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "ust_sey", "frame": 9},
	{"id": "mitoz", "kind": "u", "name": "SEVİNÇTEN İKİYE BÖLÜNDÜ", "text": "İstediğini alan canlı bazen geride bir yavru bırakır.", "bad": "Yavrular yarım öder.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 45.0, "value": 1.0, "unit": "+", "sheet": "ust_canli", "frame": 13},
	{"id": "titre", "kind": "u", "name": "PENCERE HAPŞIRDI", "text": "Donan kesişim çözülünce patlar, etrafını sevindirir.", "bad": "Kesişim daha çabuk donar.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 110.0, "value": 1.0, "unit": "+", "sheet": "ust_sey", "frame": 5},
	{"id": "ucuncu", "kind": "u", "name": "ÜÇÜ BİR ARADA", "text": "Üç pencerenin birden bindiği yer herkesin istediği yerdir.", "bad": "Orada sevinen yarım öder.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 190.0, "value": 1.0, "unit": "+", "sheet": "ust_simge", "frame": 32},
	{"id": "reklam", "kind": "u", "name": "REKLAM DA PENCERE", "text": "Reklam pencereleri açılır. Üstünden pencere geçir, kapansın, ödesin.", "bad": "Açık kaldıkça önünü kapatır.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 290.0, "value": 1.0, "unit": "+", "sheet": "ust_sey", "frame": 0},
	{"id": "yuru", "kind": "u", "name": "PENCEREYE BACAK", "text": "Boştaki pencereler kalkıp en yakın canlıya yürür.", "bad": "Bıraktığın yerde durmaz.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 430.0, "value": 1.0, "unit": "+", "sheet": "ust_sey", "frame": 11},
	{"id": "cam", "kind": "u", "name": "CAMI ÇERÇEVEYİ İNDİR", "text": "Hızlı fırlatılan pencere öbürüne çarpınca cam kırıkları saçılır, değdiğini sevindirir.", "bad": "Kırılan pencere bir an boş kalır.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 600.0, "value": 1.0, "unit": "+", "sheet": "ust_sey", "frame": 6},
]

const DEX_OWN: Array[Dictionary] = [
	{"id": "c_0", "name": "SÖRFÇÜ BALIK", "text": "Yürümeyi öğrenmişti. Boşa gitti.", "rare": 1, "sheet": "ust_canli", "frame": 1},
	{"id": "c_1", "name": "TATİLCİ DEVE", "text": "Hörgücünde su vardı. Söylemeyi unuttu.", "rare": 1, "sheet": "ust_canli", "frame": 3},
	{"id": "c_2", "name": "TAVUKNOT", "text": "Uçamaz dediler. Geyzer onlara sormadı.", "rare": 1, "sheet": "ust_canli", "frame": 5},
	{"id": "c_3", "name": "AVİZE ANASI", "text": "Artık bir salonda asılı. Kirayı ışıkla ödüyor.", "rare": 1, "sheet": "ust_canli", "frame": 7},
	{"id": "c_4", "name": "AYDINLANMIŞ AMPUL", "text": "Aklına bir fikir geldi. Kendisiymiş.", "rare": 1, "sheet": "ust_canli", "frame": 9},
	{"id": "c_5", "name": "TEMİZ KOYUN", "text": "Yıkanınca çekti. Bir beden küçük.", "rare": 1, "sheet": "ust_canli", "frame": 11},
	{"id": "c_6", "name": "KAVUŞAN DİNOZOR", "text": "Altmış beş milyon yıldır onu bekliyordu. Sarıldılar.", "rare": 2, "sheet": "ust_canli", "frame": 13},
	{"id": "c_7", "name": "ÇORABIN TEKİ", "text": "Öbür teki kara delikteymiş. Hepsi oradaymış.", "rare": 2, "sheet": "ust_canli", "frame": 15},
	{"id": "c_8", "name": "PATLAMIŞ MISIR", "text": "İçine kapanıktı. Açıldı.", "rare": 2, "sheet": "ust_canli", "frame": 17},
	{"id": "c_9", "name": "BRONZ KARDAN ADAM", "text": "Güneş kremi sürdü. Faktör sıfır.", "rare": 2, "sheet": "ust_canli", "frame": 19},
	{"id": "c_10", "name": "TURBO SALYANGOZ", "text": "Hız cezası geldi. Evine tebliğ ettiler, sırtında.", "rare": 2, "sheet": "ust_canli", "frame": 21},
	{"id": "c_11", "name": "DİSKO VAMPİRİ", "text": "Aynada kendini göremiyor. Topta bin tane gördü.", "rare": 2, "sheet": "ust_canli", "frame": 23},
	{"id": "yanlis", "name": "YANLIŞ AMA OLDU", "text": "Bunu istememişti. Şapkayı görünce sustu.", "rare": 0, "sheet": "ust_sey", "frame": 8},
	{"id": "donuk", "name": "YANIT VERMİYOR", "text": "Dürttük. Yanıt verdi. Keşke vermeseydi.", "rare": 1, "sheet": "ust_sey", "frame": 5},
	{"id": "reklam", "name": "KAPANAN REKLAM", "text": "Çarpısı gerçekmiş. Müzeye kaldırıldı.", "rare": 1, "sheet": "ust_sey", "frame": 1},
	{"id": "altin", "name": "ALTIN İMLEÇ", "text": "Herkese tıkladı, kimse ona tıklamadı.", "rare": 3, "sheet": "ust_sey", "frame": 3},
	{"id": "logo", "name": "SEKEN LOGO", "text": "Köşeye tam girdi. Tek şahidi sensin.", "rare": 3, "sheet": "ust_sey", "frame": 4},
	{"id": "dev", "name": "KARARSIZ DEV", "text": "Üç şey istedi, üçünü de aldı. Şimdi düşünüyor.", "rare": 3, "sheet": "ust_canli", "frame": 12},
	{"id": "delik", "name": "EKRANIN ARKASI", "text": "Arkada bir masaüstü daha varmış. Onun da arkası var.", "rare": 3, "sheet": "ust_simge", "frame": 11},
	{"id": "dipsiz", "name": "DİPSİZ KLASÖR", "text": "Otuz canlı yuttu, yer kalmadı demedi.", "rare": 4, "sheet": "ust_simge", "frame": 18},
	{"id": "yirmi", "name": "TOPLU SEVİNÇ", "text": "Yirmi canlı aynı anda sevindi. Masaüstü sallandı.", "rare": 4, "sheet": "ust_canli", "frame": 17},
	{"id": "dortmasa", "name": "DÖRT MEVSİM", "text": "Dört duvar kâğıdı gördün. Hiçbiri duvarda değil.", "rare": 2, "sheet": "ust_simge", "frame": 0},
]
const DEX: Array[Dictionary] = DEX_OWN + Masa.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "YOKUŞ AŞAĞI MASA", "text": "Fırlayan canlı durmaz, yuvarlanıp önüne gelene bulaştırır."},
	"buyume": {"name": "ŞİŞEN PENCERE", "text": "Pencereler canlı sevindirdikçe büyür, durunca yavaşça iner."},
	"tekrar": {"name": "GERİ AL TUŞU", "text": "Kesişimin yaptığı iş biraz sonra bir kez daha olur."},
	"bulasma": {"name": "GÜLME KRİZİ", "text": "Sevinen canlı yanındakileri de yarıya kadar sevindirir."},
	"kavga": {"name": "SIRA KAVGASI", "text": "Yan yana iki canlıdan biri öbürünü yutar, parasını da taşır."},
	"miknatis": {"name": "MERAKLI CANLILAR", "text": "Yakındaki canlılar kesişime kendileri yürür."},
	"yercekimsiz": {"name": "SÜRTÜNME YOK", "text": "Fırlatılan pencere durmaz, kenardan kenara seker."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "kres", "a": "mitoz", "b": "kalabalik", "name": "KREŞ MASASI", "text": "Yavrular da tam öder."},
	{"id": "nezle", "a": "titre", "b": "ram", "name": "BİLGİSAYAR NEZLESİ", "text": "Hapşırık iki kat uzağa gider."},
	{"id": "corba", "a": "ucuncu", "b": "vergi", "name": "KARIŞIK ÇORBA", "text": "Üç pencerenin arasında sevinen tam öder."},
	{"id": "tikla", "a": "reklam", "b": "zincir", "name": "TEBRİKLER KAZANDINIZ", "text": "Kapanan reklam yakınındaki canlıları da sevindirir."},
	{"id": "kos", "a": "yuru", "b": "kayar", "name": "PENCERE MARATONU", "text": "Pencereler iki kat hızlı yürür."},
	{"id": "vitrin", "a": "cam", "b": "boy", "name": "VİTRİN İNDİ", "text": "İki kat çok cam kırığı saçılır."},
	{"id": "tasma", "a": "kopya", "b": "gulle:mama", "name": "(2) PENCEREYE GİRDİ", "text": "Yeni masaüstünde üst kattaki köpek koşup herkesi sevindirir."},
]

const BAKI: Dictionary = {
	"istif": {"need": "ram", "name": "BEKLEYEN SEVİNÇ", "text": "Hiç dokunmadan geçen süre birikir, sonraki ilk canlılar iki kat öder."},
	"hinc": {"need": "hizli", "name": "ÇÖZÜLÜNCE PARLAR", "text": "Donan kesişim çözülünce altı saniye bir buçuk kat ödenir."},
	"uyku": {"need": "kayar", "name": "UYURGEZER PENCERE", "text": "Üç saniye dokunmazsan pencereler canlılara kendileri kayar."},
	"kibir": {"need": "zincir", "name": "HERKES BANA BAKSIN", "text": "Bir sürüklemede onuncu canlıdan sonrası üçte bir fazla öder."},
	"obur": {"need": "vergi", "name": "PENCERE ACIKTI", "text": "Her onuncu canlıyı pencere yutar, beş kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "goc", "name": "GÖÇ BAŞLADI", "text": "Aynı canlıdan yirmi tane geçiyor. Önlerine kesişim koy", "time": 14.0, "tint": "8fe06a"},
	{"id": "dev", "name": "KARARSIZ DEV GELDİ", "text": "Üç şey isteyecek. Hepsini ver, çok öder", "time": 26.0, "tint": "ff9f5a"},
	{"id": "logo", "name": "EKRAN KORUYUCU KAÇTI", "text": "Seken logoyu kesişimden geçir", "time": 15.0, "tint": "ff5fb0"},
	{"id": "altin", "name": "ALTIN İMLEÇ", "text": "Kaçıyor. Üstüne pencere kapat", "time": 14.0, "tint": "ffd95a"},
	{"id": "egik", "name": "MASAÜSTÜ SALLANIYOR", "text": "Herkes bir o yana bir bu yana kayıyor. Kesişimi ortaya koy", "time": 13.0, "tint": "ff7a7a"},
	{"id": "klon", "name": "KOPYALA YAPIŞTIR", "text": "Bütün canlılardan birer tane daha", "time": 9.0, "tint": "8fe0ff"},
	{"id": "tek", "name": "ORTAK DİLEK", "text": "Herkes aynı şeyi istiyor", "time": 14.0, "tint": "c8a8ff"},
	{"id": "reklam", "name": "REKLAM BASKINI", "text": "Reklamların üstünden pencere geçir", "time": 14.0, "tint": "ffb060"},
	{"id": "simge", "name": "SİMGELEŞTİ", "text": "Alt kenarda simge var. Üstünden pencere kaydır, tam ekran patlasın", "time": 14.0, "tint": "7fe3ff"},
]

const AREA := Rect2(12, 40, 616, 274)
const BASE := Vector2(136, 90)
## Bundan ince kesişim ŞERİT sayılır.
const WIDE := 42.0
const PAY := 0.05
const DESK := 34
const MOST := 70
const BAR := 11.0

var masa := Masa.new()
var art := Cizim.new()
var delik := Delik.new()
## Sonuncusu en üstte: {uid, id 0-3 ya da 10 + çift, at, vel, size, copy, left, still, off, age, puff}
var windows: Array[Dictionary] = []
## Bu karedeki canlı kesişimler: {key, kind, also, area, along, age, frozen, soup, a, b}
var zones: Array[Dictionary] = []
## Pencereden bağımsız kalan yerler (vaha, köpük, ayna): {kind, area, left}
var spots: Array[Dictionary] = []
var critters: Array[Dictionary] = []
var acts: Array[Dictionary] = []
var ads: Array[Dictionary] = []
var shards: Array[Dictionary] = []
var logo: Dictionary = {}
var cursor: Dictionary = {}
var held: Dictionary = {}
var shot := {"hits": 0}
var copy_wait := 0.0
var desks := 0
var done := 0
var menu: Array[int] = []
var fresh_desk := 0.0
var dance := 0.0
var call_left := 0.0
var call_at := Vector2.ZERO
var party := 0.0
var party_at := Vector2.ZERO
var tilt := Vector2.ZERO
var bright := 0.0
var stock := 0.0
var finale: Dictionary = {}
var puffed := 0.0
var squeeze := 0.0
var drags := 0

var _offset := Vector2.ZERO
var _last_aim := Vector2.ZERO
var _uid := 0
var _memory: Dictionary = {}
var _idle := 0.0
var _spawn_wait := 0.0
var _ad_wait := 5.0
var _rule_wait := 1.3
var _echo: Array[Dictionary] = []
var _eaten := 0
var _open := 0
var _event := {}
var _event_left := 0.0
var _event_next := 24.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	delik.k = self
	if not masa.unpack(game.progress.pencere):
		masa = Masa.new()
	masa.mature(self)
	_event_next *= rush()
	_open = masa.opened()
	const HOME: Array[Vector2] = [Vector2(170, 130), Vector2(452, 210), Vector2(452, 104), Vector2(170, 248)]
	for i in _open:
		_window(i, HOME[i])
	for i in masa.saved.size():
		_window(10 + masa.saved[i], Vector2(210 + i * 110, 180))
	_pick_menu()
	for i in 9 if masa.runs == 0 else _want():
		_critter(menu[0] if masa.runs == 0 else menu.pick_random(), _free_spot())


func _keep() -> void:
	game.progress.pencere = masa.pack()


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


func area() -> Rect2:
	return AREA.grow_individual(-96.0 * squeeze, -34.0 * squeeze, -96.0 * squeeze, -34.0 * squeeze)


func window_size(item: Dictionary) -> Vector2:
	return BASE * (1.0 + up("boy") + 0.15 * (minf(1.6, reach()) - 1.0) + puffed) * (0.78 if int(item.id) >= 10 else 1.0)


func rect_of(item: Dictionary) -> Rect2:
	return Rect2(item.at - item.size * 0.5, item.size)


func _window(what: int, where: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var item := {"uid": _uid, "id": what, "at": where, "vel": Vector2.ZERO, "size": BASE, "copy": false, "left": 0.0, "still": 0.0, "off": 0.0, "age": 0.0, "hit": 0.0}
	item.merge(extra, true)
	item.size = window_size(item)
	windows.append(item)
	return item


# ---------------------------------------------------------------- canlılar

func _want() -> int:
	return mini(MOST - 20, 16 + int(up("kalabalik")) + (12 if wild() else 0))


func _free_spot() -> Vector2:
	var land := area().grow(-16.0)
	return Vector2(randf_range(land.position.x, land.end.x), randf_range(land.position.y + 14.0, land.end.y))


func _critter(wish: int, where: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var item := {
		"uid": _uid, "wish": wish, "at": where, "vel": Vector2.ZERO, "z": 70.0, "vz": 0.0, "joy": 0.0, "state": 0, "left": 0.0, "worth": 1.0, "walk": Vector2.ZERO, "wait": randf_range(0.2, 1.4),
		"face": 1.0 if randf() < 0.5 else -1.0, "born": 0.0, "size": 1.0, "match": false, "touch": 0, "kind": -1, "guest": false, "big": [], "gold": false, "slam": false,
	}
	item.merge(extra, true)
	critters.append(item)
	return item


## Bu masaüstünün istekleri: en az görülen kesişimlerden, en çok dört çeşit.
func _pick_menu() -> void:
	var list := masa.kinds()
	if masa.runs < 8:
		menu.assign([0] if masa.runs == 0 else [0, 1])
		return
	list.shuffle()
	var dex := game.progress.dex
	list.sort_custom(func(a: int, b: int) -> bool: return int(dex.get("ust:c_%d" % a, 0)) < int(dex.get("ust:c_%d" % b, 0)))
	# Yarısı az görülenlerden, yarısı rastgele: dört istek birbirine benzemesin.
	var rest := list.slice(2)
	rest.shuffle()
	menu.assign(list.slice(0, 2) + rest.slice(0, 1 if list.size() < 6 else 2))


func _step_critters(delta: float) -> void:
	var land := area()
	for c in critters:
		c.born = float(c.born) + delta
		if float(c.z) > 0.0 or float(c.vz) > 0.0:
			c.vz = float(c.vz) - (520.0 if finale.is_empty() else 380.0) * delta
			c.z = maxf(0.0, float(c.z) + float(c.vz) * delta)
			if float(c.z) <= 0.0:
				c.vz = 0.0
				if c.slam:
					c.slam = false
					_blast(c.at, 44.0, int(c.kind), 1.1)
				if not quiet and float(c.born) < 0.8:
					fx.dust(c.at, 0.0, 2)
		var speed: float = c.vel.length()
		if int(c.state) == 0 and float(c.z) <= 0.0 and speed < 30.0:
			_stroll(c, delta)
		c.vel = c.vel * exp(-(0.7 if rule("yuvarla") else 2.6) * delta) + tilt * delta
		c.at += (c.vel + (c.walk if int(c.state) == 0 else Vector2.ZERO)) * delta
		for axis in 2:
			if c.at[axis] < land.position[axis] + 6.0 or c.at[axis] > land.end[axis] - 2.0:
				c.at[axis] = clampf(c.at[axis], land.position[axis] + 6.0, land.end[axis] - 2.0)
				c.vel[axis] = -c.vel[axis] * 0.7
				c.walk[axis] = -c.walk[axis]
		# Fırlayan sevinçli canlı değdiğine bulaştırır.
		if int(c.state) == 1 and speed > 110.0 and int(c.touch) > 0:
			for other in critters:
				if int(other.state) == 0 and other.at.distance_to(c.at) < 19.0 and float(other.z) < 24.0:
					other.vel += c.vel * 0.7
					_touch(other, 1.0, int(c.kind))
					c.touch = int(c.touch) - (0 if rule("yuvarla") else 1)
					break
		if int(c.state) == 1:
			c.left = float(c.left) - delta
	critters = critters.filter(_stays)


func _stays(c: Dictionary) -> bool:
	if int(c.state) == 1 and float(c.left) <= 0.0:
		if not quiet:
			fx.burst(c.at - Vector2(0, 12), Color("fff1c8"), 5, 90.0)
		return false
	return true


func _stroll(c: Dictionary, delta: float) -> void:
	c.wait = float(c.wait) - delta
	if dance > 0.0:
		c.walk = (pad.aim - c.at).limit_length(1.0) * 54.0
	elif party > 0.0:
		c.walk = (party_at - c.at).limit_length(1.0) * 78.0
	elif call_left > 0.0 and c.at.distance_to(call_at) < 150.0:
		c.walk = (call_at - c.at).limit_length(1.0) * 86.0
	elif c.has("march"):
		c.walk = c.march
	elif float(c.wait) <= 0.0:
		c.wait = randf_range(0.8, 2.4)
		c.walk = Vector2.from_angle(randf() * TAU) * randf_range(10.0, 26.0) if randf() < 0.65 else Vector2.ZERO
		if rule("miknatis") and not zones.is_empty():
			var near := _near_zone(c.at)
			if near.distance_to(c.at) < 190.0:
				c.walk = (near - c.at).limit_length(1.0) * 48.0 * rule_power()
	if absf(c.walk.x) > 4.0:
		c.face = signf(c.walk.x)


func _near_zone(where: Vector2) -> Vector2:
	var best := Vector2(9999, 9999)
	for zone in zones:
		var spot: Vector2 = zone.area.get_center()
		if spot.distance_to(where) < best.distance_to(where):
			best = spot
	return best


func _spawn(delta: float) -> void:
	_spawn_wait -= delta
	var alive := critters.filter(func(c: Dictionary) -> bool: return int(c.state) == 0 and not c.guest).size()
	if _spawn_wait > 0.0 or alive >= _want() or not finale.is_empty():
		return
	_spawn_wait = 0.14 if alive < _want() / 2 else 0.4
	var wish: int = menu.pick_random()
	if _is("tek"):
		wish = menu[0]
	# Aynı isteği olanlar yakın iner: bir kesişim birkaçına birden yetsin.
	var where := _free_spot()
	var kin := critters.filter(func(c: Dictionary) -> bool: return int(c.wish) == wish and int(c.state) == 0)
	if not kin.is_empty() and randf() < 0.6:
		where = kin.pick_random().at + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 46.0)
	_critter(wish, where.clamp(area().position + Vector2(14, 22), area().end - Vector2(14, 6)))


# ---------------------------------------------------------------- sevinç ve kazanç

func _rate() -> float:
	return PAY * (1.0 + up("vergi")) * sqrt(strength())


var _bank := 0.0
var _bank_best := 0.0
var _bank_big := false
var _bank_at := Vector2(320, 180)
var _bank_wait := 0.0


## Küçük kazançlar birikir, çeyrek saniyede bir tek yazıyla ödenir.
func _earn(where: Vector2, value: float, big := false) -> void:
	_bank += value
	_bank_big = _bank_big or big
	if value >= _bank_best:
		_bank_best = value
		_bank_at = where


func _pay_out(delta: float) -> void:
	_bank_wait -= delta
	if _bank > 0.0 and _bank_wait <= 0.0:
		_bank_wait = 0.24
		pay(_bank_at, _bank, _bank_big)
		_bank = 0.0
		_bank_best = 0.0
		_bank_big = false


func _say(where: Vector2, words: String, tint: Color, size_now := 11) -> void:
	if not quiet:
		fx.word(where.clamp(Vector2(60, 60), Vector2(580, 300)) - Vector2(0, 18), words, tint, size_now)


func _touch(c: Dictionary, amount: float, kind: int) -> void:
	if int(c.state) != 0 or float(c.born) < 0.3:
		return
	c.joy = float(c.joy) + amount
	if float(c.joy) >= 1.0:
		_cheer(c, kind, kind < 0 or kind == int(c.wish), {})


func _blast(where: Vector2, far: float, kind: int, amount: float, push := 170.0) -> void:
	for c in critters:
		var gap: Vector2 = c.at - where
		if int(c.state) == 0 and gap.length() < far:
			c.vel += gap.normalized() * push
			_touch(c, amount, kind)
	if not quiet:
		fx.ring(where, _tint(kind), far, 0.3)


func _tint(kind: int) -> Color:
	return Color("fff1c8") if kind < 0 else Masa.TINT[Masa.PAIRS[kind / 2][kind % 2]]


## Canlı sevindi. zone boşsa bulaşmadır.
func _cheer(c: Dictionary, kind: int, fits: bool, zone: Dictionary) -> void:
	if not c.big.is_empty():
		# Dev: her istek ayrı ödenir, sonuncusunda gerçekten sevinir.
		c.joy = 0.0
		_earn(c.at, 5.0 * _rate(), true)
		c.big.pop_front()
		if not c.big.is_empty():
			c.wish = c.big[0]
			_say(c.at, "BİR DE ŞU...", RetroUI.TEXT_LIGHT, 13)
			play("al", 0.7)
			jolt(2.0, 0.12)
			return
		fits = true
		note("dev", c.at)
	c.state = 1
	c.match = fits
	c.kind = kind
	c.left = 1.0 if fits else 0.75
	c.touch = 3
	c.joy = 1.0
	c.vz = maxf(float(c.vz), 130.0 if fits else 80.0)
	shot.hits = int(shot.hits) + 1
	var hits: int = shot.hits
	var worth: float = float(c.worth) * (3.0 if fits else 0.8)
	worth *= 1.0 + minf(2.5, hits * (0.05 + up("zincir")))
	if zone.get("soup", false) and not combo("corba"):
		worth *= 0.5
	if dance > 0.0:
		worth *= 1.5
	if bright > 0.0:
		worth *= 1.5
	if baki("kibir") and hits > 10:
		worth *= 1.34
	if stock > 0.0 and baki("istif"):
		stock = maxf(0.0, stock - 1.0)
		worth *= 2.0
	_eaten += 1
	if baki("obur") and _eaten % 10 == 0:
		worth *= 5.0
		c.left = 0.2
		_say(c.at, "HAM", RetroUI.ACCENT_AMBER, 14)
	var which := kind / 2 if kind >= 0 else -1
	if which >= 0 and (masa.evolved[3] and 3 in Masa.PAIRS[which]):
		worth *= 1.5
	_earn(c.at, worth * _rate(), hits % 10 == 0 or c.gold)
	feat()
	score()
	job("zincir", float(hits))
	var ripe := masa.cheer(self, which, (2 if fits else 1) + lv("egitim") / 2)
	if masa.runs == 3 or masa.runs == 8:
		_pick_menu()
	if fits:
		job("dilek")
		note("c_%d" % int(c.wish), c.at)
	else:
		note("yanlis", c.at)
	if not zone.is_empty() and kind >= 0:
		note("kes_%d" % kind, zone.area.get_center())
		job_kind("karisim", kind)
	if hits == 20:
		note("yirmi", c.at)
	if hits in [10, 20, 30, 50]:
		_say(c.at, "%d CANLI!" % hits, RetroUI.ACCENT_AMBER, 16)
		jolt(2.0, 0.12)
	play("al" if fits else "top", 0.85 + 0.035 * mini(hits, 24), 36)
	if not quiet:
		fx.burst(c.at - Vector2(0, 12), _tint(kind), 8 if fits else 4, 120.0)
	if rule("buyume"):
		puffed = minf(0.35, puffed + 0.012 * rule_power())
	if rule("bulasma"):
		for other in critters:
			if int(other.state) == 0 and other.at.distance_to(c.at) < 50.0:
				other.joy = minf(0.98, float(other.joy) + 0.5 * rule_power())
	if fits and has_up("mitoz") and randf() < 0.34 and critters.size() < MOST:
		_critter(c.wish, c.at + Vector2(randf_range(-20, 20), 8), {"size": 0.66, "z": 20.0, "worth": 1.0 if combo("kres") else 0.5})
	if ripe:
		_fused(which)
	_opened_new()
	if not c.guest:
		done += 1
	if done >= DESK and finale.is_empty() and not delik.on() and not game.vardiya.calm():
		_next_desk()


## Yeni pencere sırası geldiyse açılır, istekler de değişir.
func _opened_new() -> void:
	while _open < masa.opened():
		var fresh_one := _window(_open, Vector2(320, 70), {"vel": Vector2(randf_range(-120, 120), 260)})
		shout("YENİ PENCERE: " + Masa.WINDOW[_open], Masa.TINT[_open])
		play("paket_dogdu")
		_open += 1
		menu.assign(masa.kinds().filter(func(kind: int) -> bool: return Masa.PAIRS[kind / 2][1] == int(fresh_one.id)).slice(0, 3))
		menu.append([0, 1].pick_random())
		_keep()


func _fused(which: int) -> void:
	var where := Vector2(320, 180)
	for zone in zones:
		if int(zone.kind) / 2 == which:
			where = zone.area.get_center()
	windows = windows.filter(func(item: Dictionary) -> bool: return int(item.id) < 10 or int(item.id) - 10 in masa.saved)
	_window(10 + which, where, {"vel": Vector2(randf_range(-90, 90), -160)})
	shout(Masa.name_of("kay_%d" % which) + " DOĞDU", RetroUI.ACCENT_AMBER)
	play("yapis", 0.7)
	play("paket_dogdu", 0.8)
	jolt(4.0, 0.25)
	if not quiet:
		fx.ring(where, RetroUI.ACCENT_AMBER, 120.0, 0.5)
		fx.burst(where, RetroUI.ACCENT_AMBER, 24, 240.0)
	_keep()


func _next_desk() -> void:
	done = 0
	desks += 1
	job("masa")
	_earn(Vector2(320, 150), 6.0 * _rate(), true)
	if not delik.on():
		shout("MASAÜSTÜ TERTEMİZ", RetroUI.ACCENT_AMBER)
	play("ileri", 1.1)
	fresh_desk = 1.0
	if desks == 4:
		note("dortmasa")
	_pick_menu()
	if combo("tasma"):
		var y := randf_range(100.0, 280.0)
		shards.append({"at": Vector2(-20, y), "vel": Vector2(390, 0), "left": 1.9, "dog": true, "r": 26.0})
		play("hav", 1.0)
	_keep()


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_idle += delta
	copy_wait = maxf(0.0, copy_wait - delta)
	dance = maxf(0.0, dance - delta)
	party = maxf(0.0, party - delta)
	call_left = maxf(0.0, call_left - delta)
	bright = maxf(0.0, bright - delta)
	fresh_desk = maxf(0.0, fresh_desk - delta)
	puffed = maxf(0.0, puffed - 0.02 * delta) if rule("buyume") else 0.0
	squeeze = move_toward(squeeze, 1.0 if wild() else 0.0, delta * 0.35)
	_hand(delta)
	_step_windows(delta)
	_find_zones(delta)
	_step_zones(delta)
	_step_critters(delta)
	_step_acts(delta)
	_step_finale(delta)
	_step_extras(delta)
	delik.step(delta)
	if not delik.on():
		_step_event(delta)
	_spawn(delta)
	_pay_out(delta)
	if not quiet:
		art.tick(delta)


## İmlecin altındaki en üst pencere; yoksa çok yakındaki.
func window_at(where: Vector2) -> Dictionary:
	for grow: float in [0.0, 14.0]:
		for i in range(windows.size() - 1, -1, -1):
			var space := rect_of(windows[i]).grow_individual(0, BAR, 0, 0).grow(grow)
			if space.has_point(where) and float(windows[i].off) <= 0.0:
				return windows[i]
	return {}


func _hand(delta: float) -> void:
	if not finale.is_empty() or delik.on():
		held = {}
		if delik.on():
			_idle = 0.0
		return
	if pad.alt and copy_wait <= 0.0:
		var from := window_at(pad.aim)
		if not from.is_empty() and int(from.id) < 10 and not from.copy:
			_copy(from)
	if pad.tap:
		held = window_at(pad.aim)
		_last_aim = pad.aim
		_idle = 0.0
		if held.is_empty():
			call_left = 1.3
			call_at = pad.aim
			play("tirnak", 1.3)
			if not quiet:
				fx.ring(pad.aim, RetroUI.TEXT_LIGHT, 60.0, 0.3)
		else:
			_offset = held.at - pad.aim
			held.vel = Vector2.ZERO
			shot = {"hits": 0}
			drags += 1
			# Tutulan pencere en üste çıkar.
			var uid: int = held.uid
			windows = windows.filter(func(item: Dictionary) -> bool: return int(item.uid) != uid)
			windows.append(held)
			play("tirnak", 0.9)
	if held.is_empty():
		return
	_idle = 0.0
	if pad.fire:
		var goal := _inside(pad.aim + _offset, held.size)
		var speed: Vector2 = (goal - held.at) / maxf(delta, 0.001)
		held.at = goal
		held.vel = held.vel.lerp(speed, 0.3)
	else:
		held.vel = (held.vel * (0.72 + up("kayar"))).limit_length(980.0 * (1.0 + up("kayar")))
		if held.vel.length() > 200.0:
			play("firlat", 0.8 + held.vel.length() / 1400.0)
		held = {}


func _inside(where: Vector2, wide: Vector2) -> Vector2:
	var land := area()
	return where.clamp(land.position + Vector2(wide.x * 0.3, wide.y * 0.4), land.end - Vector2(wide.x * 0.3, wide.y * 0.4))


func _copy(from: Dictionary) -> void:
	var side := -1.0 if from.at.x > 320.0 else 1.0
	_window(int(from.id), _inside(from.at + Vector2(from.size.x * 0.82 * side, -14.0 if from.at.y > 170.0 else 14.0), from.size), {"copy": true, "left": 10.0 * (1.0 + up("kopya"))})
	copy_wait = 7.0 / (1.0 + up("kopya"))
	play("kopya", 1.0)
	_say(from.at, "KOPYA (2)", RetroUI.TEXT_LIGHT, 12)


func _step_windows(delta: float) -> void:
	for item in windows:
		item.age = float(item.age) + delta
		item.off = maxf(0.0, float(item.off) - delta)
		item.hit = maxf(0.0, float(item.hit) - delta)
		item.size = window_size(item)
		if item.copy:
			item.left = float(item.left) - delta
		if not is_same(item, held):
			var land := area()
			var half: Vector2 = item.size * Vector2(0.3, 0.4)
			item.at += item.vel * delta
			for axis in 2:
				if item.at[axis] < land.position[axis] + half[axis] or item.at[axis] > land.end[axis] - half[axis]:
					item.at[axis] = clampf(item.at[axis], land.position[axis] + half[axis], land.end[axis] - half[axis])
					if absf(item.vel[axis]) > 120.0:
						play("kon", 1.2, 90)
					item.vel[axis] = -item.vel[axis] * (1.0 if rule("yercekimsiz") else 0.55)
			item.vel *= exp(-(0.22 if rule("yercekimsiz") else 2.6 / (1.0 + up("kayar"))) * delta)
			if rule("yercekimsiz") and item.vel.length() < 40.0:
				item.vel = Vector2.ZERO
			if (has_up("yuru") and float(item.still) > 0.8 or baki("uyku") and _idle > 3.0) and finale.is_empty():
				_walk(item, delta)
		if item.vel.length() > 26.0 and (not is_same(item, held) or pad.fire):
			item.still = 0.0
		else:
			item.still = float(item.still) + delta
		# SAĞANAK: hareket eden yağmur önündekini de sevindirir.
		if int(item.id) == 0 and masa.evolved[0] and item.vel.length() > 90.0:
			var space := rect_of(item).grow(8.0)
			for c in critters:
				if int(c.state) == 0 and space.has_point(c.at):
					c.vel += item.vel.normalized() * 300.0 * delta
					_touch(c, 0.9 * delta, 0)
	windows = windows.filter(func(item: Dictionary) -> bool: return not item.copy or float(item.left) > 0.0)
	if not held.is_empty() and held.copy and float(held.left) <= 0.0:
		held = {}
	if has_up("cam"):
		_shatter()


func _walk(item: Dictionary, delta: float) -> void:
	var best := Vector2(9999, 9999)
	for c in critters:
		if int(c.state) == 0 and c.at.distance_to(item.at) < best.distance_to(item.at) and c.at.distance_to(item.at) > 40.0:
			best = c.at
	if best.x < 9000.0:
		item.at = _inside(item.at + (best - item.at).limit_length(1.0) * (52.0 if combo("kos") else 26.0) * delta, item.size)


func _shatter() -> void:
	for item in windows:
		if item.vel.length() < 380.0 or float(item.off) > 0.0 or float(item.hit) > 0.0 or is_same(item, held):
			continue
		for other in windows:
			if is_same(item, other) or float(other.off) > 0.0 or not rect_of(item).grow(-14.0).intersects(rect_of(other).grow(-14.0)):
				continue
			var where := rect_of(item).intersection(rect_of(other)).get_center()
			item.off = 1.1
			item.hit = 2.4
			for i in 20 if combo("vitrin") else 10:
				shards.append({"at": where, "vel": Vector2.from_angle(TAU * i / 10.0 + randf() * 0.5) * randf_range(200.0, 380.0), "left": 0.75, "dog": false, "r": 13.0})
			item.vel *= 0.3
			play("kirildi", 1.0)
			_say(where, "ŞANGIR", Color("c8f0ff"), 14)
			jolt(3.0, 0.18)
			break


# ---------------------------------------------------------------- kesişimler

func freeze_time() -> float:
	return maxf(2.0, 5.0 + up("ram") - (1.5 if has_up("titre") else 0.0))


func _find_zones(delta: float) -> void:
	zones.clear()
	if delik.on() and delik.mode != Delik.SPIT:
		return
	var next := {}
	var meet := {}
	for i in windows.size():
		var one := windows[i]
		if float(one.off) > 0.0:
			continue
		if int(one.id) >= 10:
			var which := int(one.id) - 10
			var key := "k%d" % which
			var turn := int(clock / 2.2) % 2
			_zone(next, key, which * 2 + turn, rect_of(one), one, one, delta, {"also": which * 2 + 1 - turn, "frozen": false})
		for j in range(i + 1, windows.size()):
			var two := windows[j]
			if float(two.off) > 0.0:
				continue
			var cross := rect_of(one).intersection(rect_of(two))
			if cross.size.x < 11.0 or cross.size.y < 11.0:
				continue
			var a := int(one.id)
			var b := int(two.id)
			if a >= 10 and b >= 10:
				if a + b == 25 and cross.get_area() > 0.3 * rect_of(one).get_area() and finale.is_empty() and not delik.on():
					meet = {"a": one, "b": two, "kind": mini(a, b) - 10, "at": cross.get_center()}
			elif a == b:
				if cross.get_area() > 0.42 * rect_of(one).get_area() and (one.copy or two.copy) and float(one.age) > 0.25 and float(two.age) > 0.25:
					_double(a, cross.get_center(), one if one.copy else two)
					return
			elif a < 10 and b < 10:
				var wide := minf(cross.size.x, cross.size.y) >= WIDE
				_zone(next, "%d:%d" % [mini(one.uid, two.uid), maxi(one.uid, two.uid)], Masa.pair(a, b) * 2 + int(wide), cross, one, two, delta)
	if has_up("ucuncu"):
		_soup()
	_memory = next
	if not meet.is_empty():
		_last(meet)


func _zone(next: Dictionary, key: String, kind: int, space: Rect2, one: Dictionary, two: Dictionary, delta: float, extra := {}) -> void:
	var old: Dictionary = _memory.get(key, {"age": 0.0, "wait": 0.0, "frozen": false, "kind": kind})
	var still := minf(one.still, two.still)
	var sun := masa.evolved[1] and (int(one.id) == 1 or int(two.id) == 1)
	var land := area()
	var corner := (space.position.x <= land.position.x + 18.0 or space.end.x >= land.end.x - 18.0) and (space.position.y <= land.position.y + 18.0 or space.end.y >= land.end.y - 18.0)
	# KÖŞE: donma sayacı yarı hızda işler. Hiç donmasa boşa bırakılan masa para basardı.
	var most := freeze_time() * (2.0 if corner else 1.0) * (0.4 if asks("don") else 1.0)
	var frozen: bool = still > most and not wild() and not sun and masa.runs > 6
	var mind := {"age": float(old.age) + delta if int(old.kind) == kind or int(one.id) >= 10 else 0.0, "wait": maxf(0.0, float(old.wait) - delta), "frozen": frozen, "kind": kind, "corner": corner}
	var zone := {"key": key, "kind": kind, "also": -1, "area": space, "along": _along(space, one, two), "age": mind.age, "frozen": frozen, "soup": false, "a": one, "b": two, "left": 1.0 - still / most}
	if corner and not old.get("corner", false) and int(one.id) < 10 and finale.is_empty() and masa.runs > 6:
		_say(space.get_center(), "KÖŞEYE OTURDU", RetroUI.SHIELD_BLUE, 11)
	if corner and not frozen and finale.is_empty():
		var mid := space.get_center()
		for c in critters:
			if int(c.state) == 0 and int(c.wish) == kind and c.at.distance_to(mid) < 160.0:
				c.at = c.at.move_toward(mid, 45.0 * delta)
	zone.merge(extra, true)
	mind.frozen = zone.frozen
	next[key] = mind
	zones.append(zone)
	if old.frozen and not frozen and int(one.id) < 10:
		_thaw(zone)


func _along(space: Rect2, one: Dictionary, two: Dictionary) -> Vector2:
	var drift: Vector2 = one.vel if one.vel.length() > two.vel.length() else two.vel
	if space.size.x >= space.size.y:
		return Vector2(-1.0 if drift.x < -20.0 else 1.0, 0)
	return Vector2(0, -1.0 if drift.y < -20.0 else 1.0)


func _thaw(zone: Dictionary) -> void:
	job("don")
	note("donuk", zone.area.get_center())
	_say(zone.area.get_center(), "ÇÖZÜLDÜ", Color("a8e0ff"), 13)
	play("don_biter", 1.0)
	if baki("hinc"):
		bright = 6.0
	if has_up("titre"):
		_blast(zone.area.get_center(), 220.0 if combo("nezle") else 110.0, zone.kind, 1.2, 260.0)
		play("hapsu", 1.1)
		jolt(4.0, 0.2)


## ÜÇÜ BİR ARADA: üç ayrı pencerenin birden bindiği yer.
func _soup() -> void:
	var base := windows.filter(func(item: Dictionary) -> bool: return int(item.id) < 10 and float(item.off) <= 0.0)
	for i in base.size():
		for j in range(i + 1, base.size()):
			for n in range(j + 1, base.size()):
				var cross := rect_of(base[i]).intersection(rect_of(base[j])).intersection(rect_of(base[n]))
				if cross.size.x < 11.0 or cross.size.y < 11.0 or int(base[i].id) == int(base[j].id) or int(base[j].id) == int(base[n].id) or int(base[i].id) == int(base[n].id):
					continue
				zones.push_front({"key": "", "kind": -1, "also": -1, "area": cross, "along": Vector2.RIGHT, "age": 1.0, "frozen": false, "soup": true, "a": base[i], "b": base[j], "left": 1.0})


func _step_zones(delta: float) -> void:
	var speed := (1.0 + up("hizli")) * minf(1.5, swift()) * (3.0 if dance > 0.0 else 1.0) * (1.6 if wild() else 1.0)
	for i in range(spots.size() - 1, -1, -1):
		spots[i].left = float(spots[i].left) - delta
		if float(spots[i].left) <= 0.0:
			spots.remove_at(i)
	for c in critters:
		if int(c.state) != 0 or float(c.born) < 0.35 or float(c.z) > 26.0:
			continue
		var inside := {}
		var fits := false
		for zone in zones:
			if zone.frozen or not zone.area.grow(5.0).has_point(c.at):
				continue
			if zone.soup or int(zone.kind) == int(c.wish) or int(zone.also) == int(c.wish):
				inside = zone
				fits = true
				break
			if inside.is_empty():
				inside = zone
		if not fits:
			for spot in spots:
				if spot.area.has_point(c.at) and (inside.is_empty() or int(spot.kind) == int(c.wish)):
					inside = {"key": "", "kind": spot.kind, "also": -1, "area": spot.area, "along": Vector2.RIGHT, "soup": false}
					fits = int(spot.kind) == int(c.wish)
		c.likes = fits
		c.near = not inside.is_empty()
		if inside.is_empty():
			c.joy = maxf(0.0, float(c.joy) - 0.35 * delta)
			continue
		_drift(c, inside, delta)
		c.joy = float(c.joy) + delta * speed / ((0.34 if fits else 1.25) * (2.0 if not c.big.is_empty() else 1.0))
		if float(c.joy) < 1.0:
			continue
		var kind: int = int(c.wish) if fits else int(inside.kind)
		_cheer(c, kind, fits, inside)
		if inside.key != "" and int(c.state) == 1 and _memory.has(inside.key) and float(_memory[inside.key].wait) <= 0.0:
			_memory[inside.key].wait = 1.3
			_effect(kind, inside.area, inside.along, c.at)
			if rule("tekrar"):
				_echo.append({"left": 0.9, "kind": kind, "area": inside.area, "along": inside.along, "at": c.at})
	# GALAKSİ: uzay penceresinin içindekiler kesişime süzülür.
	if masa.evolved[2]:
		for item in windows:
			if int(item.id) == 2 and not zones.is_empty():
				var goal := _near_zone(item.at)
				for c in critters:
					if int(c.state) == 0 and rect_of(item).grow(30.0).has_point(c.at) and c.at.distance_to(goal) > 14.0:
						c.vel += (goal - c.at).normalized() * 240.0 * delta


## Kesişimin içindeki akıntı.
func _drift(c: Dictionary, zone: Dictionary, delta: float) -> void:
	var mid: Vector2 = zone.area.get_center()
	match int(zone.kind):
		0, 10:
			c.vel += zone.along * 260.0 * delta
		3, 7:
			c.vel += (mid - c.at) * 5.0 * delta
		2:
			if float(c.z) <= 0.0:
				c.vz = 90.0


# ---------------------------------------------------------------- kesişimin işi

func _effect(kind: int, space: Rect2, along: Vector2, where: Vector2) -> void:
	var mid := space.get_center()
	match kind:
		0:  # NEHİR: içindekileri ucundan fırlatır.
			for c in critters:
				if space.grow(8.0).has_point(c.at):
					c.vel = along * randf_range(330.0, 430.0) + Vector2(randf_range(-30, 30), randf_range(-30, 30))
					c.touch = 4
			play("gol_dalis", 1.2, 120)
		1:  # VAHA: olduğu yerde küçük bir göl kalır.
			spots.append({"kind": 1, "area": Rect2(where - Vector2(34, 24), Vector2(68, 48)), "left": 4.0})
			play("gol_ham", 1.2, 120)
		2:  # GEYZER: havaya fırlatır, düştükleri yer sarsılır.
			for c in critters:
				if space.grow(8.0).has_point(c.at) and float(c.z) < 30.0:
					c.vz = randf_range(230.0, 310.0)
					c.vel = Vector2.from_angle(randf() * TAU) * randf_range(60.0, 170.0)
					c.slam = true
					c.kind = 2
					if int(c.state) == 1:
						c.left = 1.4
			play("gol_firla", 1.1, 120)
		3:  # GELGİT: çevresini ortasına toplar.
			acts.append({"kind": "cek", "at": mid, "r": 170.0, "t": 0.0, "life": 0.9, "power": 300.0})
			play("gol_hop", 0.8, 120)
		4:  # ÇARPILDI: en yakındakilere atlar.
			_bolts(where, 3)
		5:  # KÖPÜK: yeri terk etsen de kalır.
			spots.append({"kind": 5, "area": space.grow(16.0), "left": 2.8})
			play("sis", 1.4, 120)
		6:  # METEOR: üç canlının üstüne düşer.
			for i in 3:
				var prey := _random_prey()
				acts.append({"kind": "dus", "at": prey, "t": -0.14 * i, "life": 0.6})
		7:  # KARA DELİK: yutar, sonra tükürür.
			acts.append({"kind": "delik", "at": mid, "r": 210.0, "t": 0.0, "life": 1.1, "power": 460.0})
			play("gol_yut", 0.6, 120)
		8:  # LAZER: şerit boyunca bütün ekranı geçer.
			var way := Vector2.RIGHT if space.size.x >= space.size.y else Vector2.DOWN
			acts.append({"kind": "lazer", "at": mid, "way": way, "t": 0.0, "life": 0.45})
			for c in critters:
				if int(c.state) == 0 and absf((c.at - mid).cross(way)) < 15.0:
					_touch(c, 1.0, 8)
			play("roket", 1.5, 120)
			jolt(2.0, 0.12)
		9:  # PLAJ: herkes partiye yürür.
			party = 2.4
			party_at = mid
			play("duduk", 1.2, 200)
		10:  # GÖKKUŞAĞI: canlıdan canlıya seken yıldız.
			acts.append({"kind": "yildiz", "at": where, "t": 0.0, "life": 3.0, "left": 5, "dots": []})
			play("dll_al", 1.3, 120)
		11:  # AYNA: kesişim ekranın öbür yanında da belirir.
			var other := Vector2(640.0 - mid.x, mid.y if absf(mid.x - 320.0) > 70.0 else 354.0 - mid.y)
			spots.append({"kind": 11, "area": Rect2(other - space.size * 0.5, space.size), "left": 1.8})
			play("dll_takas", 1.2, 120)
	if spots.size() > 9:
		spots.pop_front()


func _random_prey() -> Vector2:
	var list := critters.filter(func(c: Dictionary) -> bool: return int(c.state) == 0)
	return _free_spot() if list.is_empty() else list.pick_random().at


func _bolts(from: Vector2, count: int) -> void:
	var list := critters.filter(func(c: Dictionary) -> bool: return int(c.state) == 0 and c.at.distance_to(from) < 210.0)
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_to(from) < b.at.distance_to(from))
	var last := from
	for c: Dictionary in list.slice(0, count):
		acts.append({"kind": "simsek", "at": last, "to": c.at, "t": 0.0, "life": 0.3})
		last = c.at
		_touch(c, 1.0, 4)
	if not list.is_empty():
		play("cit", 1.3, 80)


## Kopya aslının üstüne bindi.
func _double(what: int, where: Vector2, copy: Dictionary) -> void:
	if is_same(copy, held):
		held = {}
	var uid: int = copy.uid
	windows = windows.filter(func(item: Dictionary) -> bool: return int(item.uid) != uid)
	_memory.clear()
	job("cift")
	note("cift_%d" % what, where)
	shout(Masa.name_of("cift_%d" % what), Masa.TINT[what])
	play("patla", 0.9)
	jolt(4.0, 0.25)
	if not quiet:
		fx.ring(where, Masa.TINT[what], 150.0, 0.45)
	masa.xp[what] = mini(Masa.XP[2], masa.xp[what] + 4)
	masa.mature(self)
	match what:
		0:
			acts.append({"kind": "tufan", "at": Vector2(0, 180), "t": 0.0, "life": 1.5, "way": 1.0 if where.x < 320.0 else -1.0})
			play("gol_buyu", 0.7)
		1:
			for i in 8:
				_critter(menu.pick_random(), _inside(where + Vector2.from_angle(TAU * i / 8.0) * 62.0, Vector2.ZERO), {"gold": true, "worth": 2.6, "z": 40.0 + i * 8.0, "guest": true})
			play("sandik", 1.0)
		2:
			for c in critters:
				if int(c.state) == 0:
					c.vz = randf_range(230.0, 300.0)
					c.slam = true
					c.kind = 2 if randf() < 0.5 else 3
			play("gol_isin", 0.7)
		_:
			dance = 4.5
			play("duduk", 0.9)


func _step_acts(delta: float) -> void:
	for i in range(_echo.size() - 1, -1, -1):
		_echo[i].left = float(_echo[i].left) - delta
		if float(_echo[i].left) <= 0.0:
			var again := _echo[i]
			_echo.remove_at(i)
			_effect(again.kind, again.area, again.along, again.at)
	for act in acts:
		var before: float = act.t
		act.t = before + delta
		if float(act.t) < 0.0:
			continue
		match str(act.kind):
			"cek", "delik":
				for c in critters:
					var gap: Vector2 = act.at - c.at
					if gap.length() < float(act.r) and gap.length() > 9.0:
						c.vel += gap.normalized() * float(act.power) * delta
						if act.kind == "delik":
							c.vel += gap.orthogonal().normalized() * 220.0 * delta
				if float(act.t) >= float(act.life) and act.kind == "delik":
					_blast(act.at, 90.0, 7, 1.0, 330.0)
					play("gol_gurk", 0.8)
			"dus":
				if float(act.t) >= float(act.life):
					_blast(act.at, 46.0, 6, 1.0, 200.0)
					play("patla", 1.3, 60)
					jolt(2.0, 0.1)
			"tufan":
				var front := 640.0 * float(act.t) / float(act.life)
				var x := front if float(act.way) > 0.0 else 640.0 - front
				act.at.x = x
				for c in critters:
					if int(c.state) == 0 and absf(c.at.x - x) < 22.0:
						c.vel.x = float(act.way) * 330.0
						_touch(c, 1.0, int(c.wish) if int(c.wish) < 6 else 0)
			"yildiz":
				_star(act, delta)
	acts = acts.filter(func(act: Dictionary) -> bool: return float(act.t) < float(act.life))
	for bit in shards:
		bit.left = float(bit.left) - delta
		bit.at += bit.vel * delta
		for c in critters:
			if int(c.state) == 0 and c.at.distance_to(bit.at) < float(bit.r):
				c.vel += bit.vel * 0.4
				_touch(c, 1.0, -1 if bit.dog else int(c.wish))
	shards = shards.filter(func(bit: Dictionary) -> bool: return float(bit.left) > 0.0)


func _star(act: Dictionary, delta: float) -> void:
	var best := {}
	var far := 260.0
	for c in critters:
		var gap: float = c.at.distance_to(act.at)
		if int(c.state) == 0 and gap < far and float(c.born) > 0.3:
			far = gap
			best = c
	if best.is_empty() or int(act.left) <= 0:
		act.t = act.life
		return
	act.at = act.at.move_toward(best.at, 520.0 * delta)
	act.dots.append(act.at)
	if act.dots.size() > 16:
		act.dots.pop_front()
	if act.at.distance_to(best.at) < 10.0:
		act.left = int(act.left) - 1
		_touch(best, 1.0, 10)


# ---------------------------------------------------------------- SON

func _last(meet: Dictionary) -> void:
	var kind: int = meet.kind
	held = {}
	var gone: Array[int] = [meet.a.uid, meet.b.uid]
	windows = windows.filter(func(item: Dictionary) -> bool: return not int(item.uid) in gone)
	if not wild():
		masa.saved = masa.saved.filter(func(which: int) -> bool: return which != kind and which != 5 - kind)
	_memory.clear()
	zones.clear()
	finale = {"kind": kind, "t": 0.0, "beat": 0, "at": meet.at, "vel": Vector2(430, 320), "trail": [], "wild": wild()}
	shot = {"hits": 0}
	note("son_%d" % kind)
	shout(Masa.name_of("son_%d" % kind), RetroUI.ACCENT_AMBER)
	play("buyuk_surum", 0.9)
	jolt(6.0, 0.4)
	for i in 22:
		_critter(masa.kinds().pick_random(), _free_spot(), {"guest": true, "z": 90.0 + i * 5.0, "worth": 1.2})
	if not wild():
		_keep()


func _step_finale(delta: float) -> void:
	if finale.is_empty():
		return
	finale.t = float(finale.t) + delta
	var t: float = finale.t
	match int(finale.kind):
		0:
			# Üç logo köşeden köşeye seker.
			for i in 3:
				var where := saver_at(i, t)
				_reap(where, 46.0, 260.0)
			if int(t / 0.35) > int(finale.beat):
				finale.beat = int(t / 0.35)
				play("top", 0.8 + 0.1 * (int(finale.beat) % 5), 60)
		1:
			# Mavi ekran soldan sağa, sonra yukarıdan aşağıya siler.
			var front := t / 1.3
			for c in critters:
				if int(c.state) == 0 and (c.at.x < 640.0 * front if t < 1.3 else c.at.y < 360.0 * (t - 1.5) / 1.1):
					_touch(c, 1.0, -1)
			if int(finale.beat) < 1 or t > 1.5 and int(finale.beat) < 2:
				finale.beat = int(finale.beat) + 1
				play("boss_mavi", 1.0 + 0.2 * int(finale.beat))
				if int(finale.beat) == 2:
					for i in 18:
						_critter(menu.pick_random(), _free_spot(), {"guest": true, "z": 30.0, "born": 0.4})
		_:
			# Pencereler iz bıraka bıraka açılır.
			var land := area().grow(-20.0)
			finale.at += finale.vel * delta
			for axis in 2:
				if finale.at[axis] < land.position[axis] or finale.at[axis] > land.end[axis]:
					finale.at[axis] = clampf(finale.at[axis], land.position[axis], land.end[axis])
					finale.vel[axis] = -finale.vel[axis]
			if int(t / 0.05) > int(finale.beat):
				finale.beat = int(t / 0.05)
				finale.trail.append(finale.at)
				play("pencere", 0.8 + 0.02 * (int(finale.beat) % 40), 70, -5.0)
			_reap(finale.at, 62.0, 200.0)
	if t > 3.6:
		finale = {}
		_earn(Vector2(320, 170), 12.0 * _rate(), true)
		play("nakavt", 1.0)
		jolt(5.0, 0.3)
		_blast(Vector2(320, 180), 420.0, -1, 1.0, 200.0)


func saver_at(i: int, t: float) -> Vector2:
	var land := area().grow(-24.0)
	var x := pingpong(t * (430.0 + 60.0 * i) + 170.0 * i, land.size.x)
	var y := pingpong(t * (330.0 - 40.0 * i) + 90.0 * i, land.size.y)
	return land.position + Vector2(x, y)


func _reap(where: Vector2, far: float, push: float) -> void:
	for c in critters:
		if int(c.state) == 0 and c.at.distance_to(where) < far:
			c.vel += (c.at - where).normalized() * push
			_touch(c, 1.0, -1)


# ---------------------------------------------------------------- reklam, logo, imleç, kurallar

func _step_extras(delta: float) -> void:
	if baki("istif") and _idle > 0.4 and held.is_empty():
		stock = minf(8.0, stock + delta)
	if has_up("reklam"):
		_ad_wait -= delta
		if _ad_wait <= 0.0:
			_ad_wait = 8.0
			if ads.size() < 3:
				_ad(_free_spot())
	for ad in ads:
		ad.age = float(ad.age) + delta
		for item in windows:
			if float(ad.age) > 0.3 and (is_same(item, held) or item.vel.length() > 60.0) and rect_of(item).has_point(ad.at):
				ad.gone = true
				_earn(ad.at, 4.0 * _rate(), true)
				note("reklam", ad.at)
				play("carpi", 1.2)
				_say(ad.at, "KAPANDI", RetroUI.TEXT_LIGHT, 12)
				if combo("tikla"):
					_blast(ad.at, 90.0, -1, 1.0)
				if not quiet:
					fx.burst(ad.at, Color("fff6e4"), 14, 180.0)
				break
	ads = ads.filter(func(ad: Dictionary) -> bool: return not ad.gone and float(ad.age) < 16.0)
	if not logo.is_empty():
		var land := area().grow(-22.0)
		logo.at += logo.vel * delta
		logo.hit = maxf(0.0, float(logo.hit) - delta)
		logo.left = float(logo.left) - delta
		for axis in 2:
			if logo.at[axis] < land.position[axis] or logo.at[axis] > land.end[axis]:
				logo.at[axis] = clampf(logo.at[axis], land.position[axis], land.end[axis])
				logo.vel[axis] = -logo.vel[axis]
				logo.tone = int(logo.tone) + 1
		for zone in zones:
			if float(logo.hit) <= 0.0 and not zone.frozen and zone.area.grow(12.0).has_point(logo.at):
				logo.hit = 0.4
				logo.vel *= 1.07
				_earn(logo.at, 3.0 * _rate(), true)
				note("logo", logo.at)
				play("top", 1.3)
				_say(logo.at, "DEĞDİ", Color("ff9fd0"), 13)
		if float(logo.left) <= 0.0:
			logo = {}
	if not cursor.is_empty():
		_step_cursor(delta)
	if rule("kavga"):
		_rule_wait -= delta
		if _rule_wait <= 0.0:
			_rule_wait = 1.4
			_quarrel()


func _ad(where: Vector2) -> void:
	ads.append({"at": where, "n": randi() % 3, "age": 0.0, "gone": false})
	play("pencere", 1.2)


func _step_cursor(delta: float) -> void:
	cursor.left = float(cursor.left) - delta
	cursor.wait = float(cursor.wait) - delta
	if float(cursor.wait) <= 0.0:
		cursor.wait = randf_range(0.5, 1.0)
		cursor.vel = (_free_spot() - cursor.at).normalized() * randf_range(90.0, 150.0)
	cursor.at = (cursor.at + cursor.vel * delta).clamp(area().position + Vector2.ONE * 14.0, area().end - Vector2.ONE * 14.0)
	var covered := false
	for item in windows:
		covered = covered or float(item.off) <= 0.0 and rect_of(item).has_point(cursor.at) and (is_same(item, held) or item.vel.length() > 40.0 or float(cursor.under) > 0.0)
	cursor.under = float(cursor.under) + delta if covered else 0.0
	if float(cursor.under) > 0.35:
		_earn(cursor.at, 12.0 * _rate(), true)
		note("altin", cursor.at)
		_say(cursor.at, "YAKALANDI", RetroUI.ACCENT_AMBER, 15)
		play("sandik", 1.1)
		if not quiet:
			fx.burst(cursor.at, RetroUI.ACCENT_AMBER, 22, 220.0)
		cursor = {}
	elif float(cursor.left) <= 0.0:
		cursor = {}


func _quarrel() -> void:
	for c in critters:
		if int(c.state) != 0 or c.guest or float(c.size) > 1.7:
			continue
		for foe in critters:
			if int(foe.state) == 0 and not foe.guest and int(foe.uid) != int(c.uid) and c.at.distance_to(foe.at) < 32.0:
				c.worth = minf(9.0, (float(c.worth) + float(foe.worth)) * 1.2)
				c.size = minf(1.8, float(c.size) + 0.18)
				var uid: int = foe.uid
				critters = critters.filter(func(item: Dictionary) -> bool: return int(item.uid) != uid)
				_say(c.at, "YUTTU", RetroUI.ACCENT_RED, 9)
				return


# ---------------------------------------------------------------- olaylar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


## SİMGELEŞTİ olayının alt kenardaki simgesi: {id, at, wait}
var tray_win: Dictionary = {}


func _step_event(delta: float) -> void:
	if not tray_win.is_empty():
		tray_win.wait = maxf(0.0, float(tray_win.wait) - delta)
		for item in windows:
			if float(tray_win.wait) > 0.0 or item.vel.length() < 60.0 or not rect_of(item).grow(12.0).has_point(tray_win.at):
				continue
			# Simge ile üstünden geçen pencere kesişir; aynı pencereyse masanın istediği olur.
			var pair := int(item.id) - 10 if int(item.id) >= 10 else (menu[0] / 2 if int(item.id) == int(tray_win.id) else Masa.pair(tray_win.id, item.id))
			spots.append({"kind": pair * 2 + 1, "area": area().grow(-24.0), "left": 3.0})
			tray_win = {}
			_event_left = minf(_event_left, 3.0)
			shout("TAM EKRAN!", Color("7fe3ff"))
			play("buyuk_surum", 1.1)
			jolt(5.0, 0.25)
			break
	if _event.is_empty():
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and masa.runs >= 12:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _event_tick <= 0.0:
		if _is("egik"):
			# Beşik gibi sallanır: kimse kenarda yığılıp kalmaz, hepsi ortadan geçer.
			_event_tick = 1.7
			tilt = Vector2.from_angle(randf_range(-0.3, 0.3)) * (-430.0 if tilt.x > 0.0 else 430.0)
			play("tas", 0.6)
			jolt(3.0, 0.3)
		if _is("reklam") and ads.size() < 6:
			_event_tick = 0.9
			_ad(_free_spot())
	if _event_left <= 0.0:
		_event = {}
		_also = ""
		tray_win = {}
		tilt = Vector2.ZERO
		_event_next = randf_range(15.0, 21.0) * rush()
		for c in critters:
			if not c.big.is_empty():
				c.state = 1
				c.left = 0.1
			c.erase("march")


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	tray_win = {}
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"goc":
			var wish: int = menu.pick_random()
			var y := randf_range(110.0, 250.0)
			for i in 20:
				_critter(wish, Vector2(22.0 + 12.0 * (i % 5), y + 12.0 * (i / 5) - 18.0), {"guest": true, "z": 10.0 + 14.0 * (i % 5), "born": 0.0, "march": Vector2(46.0 + 3.0 * (i % 5), randf_range(-4, 4))})
		"dev":
			var list := masa.kinds()
			list.shuffle()
			var big: Array = (list + list).slice(0, 3)
			_critter(big[0], Vector2(320, 190), {"guest": true, "size": 2.7, "z": 190.0, "worth": 7.0, "big": big})
		"logo":
			logo = {"at": Vector2(320, 120), "vel": Vector2(150, 118), "left": what.time, "hit": 0.0, "tone": 0}
		"altin":
			cursor = {"at": _free_spot(), "vel": Vector2.ZERO, "left": what.time, "wait": 0.0, "under": 0.0}
		"klon":
			for c in critters.duplicate():
				if int(c.state) == 0 and c.big.is_empty() and critters.size() < MOST:
					_critter(c.wish, c.at + Vector2(16, -8), {"guest": true, "z": 24.0})
			play("kopya", 0.8)
		"tek":
			var wish: int = menu.pick_random()
			menu.erase(wish)
			menu.push_front(wish)
			for c in critters:
				if c.big.is_empty():
					c.wish = wish
		"simge":
			tray_win = {"id": randi() % maxi(1, _open), "at": Vector2(randf_range(150.0, 490.0), 302.0), "wait": 0.6}


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["tek", "klon"], ["goc", "reklam"], ["logo", "klon"], ["egik", "goc"], ["altin", "reklam"], ["tek", "goc"]]


var _wild_last := false


func wild_ready() -> bool:
	return not delik.on() and (finale.is_empty() or bool(finale.get("wild", false)))


func wild_start() -> void:
	_wild_last = false
	held = {}
	play("kaydir", 0.6)


func wild_beat(n: int) -> void:
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	_also = ""
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	if n == 2:
		dance = 4.0
	if n >= 5 and not _wild_last:
		_wild_last = true
		_last({"kind": 2, "at": Vector2(320, 180), "a": {"uid": -1}, "b": {"uid": -1}})
	jolt(2.0 + n, 0.3)


func wild_end() -> void:
	_wild_last = false
	_also = ""
	_event = {}
	tray_win = {}
	_event_next = 18.0
	tilt = Vector2.ZERO
	ads.clear()


func wild_skip() -> void:
	_wild_last = false
	delik.stop()
	finale = {}
	held = {}
	masa.runs = maxi(masa.runs, 20)
	_opened_new()


# ---------------------------------------------------------------- robot

## Orta karar oyuncu: en kalabalık isteği seçer, iki pencereyi oraya taşır, sonra ikincisini gezdirir.
func bot(delta: float) -> void:
	_bot_wait -= delta
	if delik.on():
		# Deliği en yakın canlıya sürükler.
		_bot_plan.clear()
		_bot_step = 0
		var near := delik._nearest()
		pad.fire = delik.mode == Delik.OPEN and near != Vector2.INF
		if near != Vector2.INF:
			pad.aim = pad.aim.move_toward(near, 420.0 * delta)
		return
	pad.fire = _bot_step == 1
	if _bot_wait > 0.0 or not finale.is_empty():
		if not finale.is_empty():
			pad.fire = false
			_bot_plan.clear()
			_bot_step = 0
		return
	if _bot_step == 1:
		# Tutuyor: hedefe doğru götür.
		pad.fire = true
		if held.is_empty():
			_bot_step = 0
			return
		var goal: Vector2 = _bot_plan[0].to - _offset
		pad.aim = pad.aim.move_toward(goal, 520.0 * delta)
		_bot_calm = _bot_calm + delta if pad.aim.distance_to(goal) < 2.0 else 0.0
		if _bot_calm > 0.14:
			_bot_calm = 0.0
			_bot_plan.pop_front()
			if _bot_plan.is_empty() or int(_bot_plan[0].uid) != int(held.uid):
				pad.fire = false
				_bot_step = 0
				_bot_wait = randf_range(0.1, 0.3)
		return
	if _bot_plan.is_empty():
		_bot_think()
		return
	var item := _by_uid(int(_bot_plan[0].uid))
	if item.is_empty():
		_bot_plan.clear()
		return
	# Üstünde başka pencere olmayan bir köşesinden tut; hepsi kapalıysa örten pencereyi çek.
	var free := false
	for corner: Vector2 in [Vector2.ZERO, Vector2(-0.38, -0.36), Vector2(0.38, -0.36), Vector2(-0.38, 0.36), Vector2(0.38, 0.36)]:
		var spot: Vector2 = item.at + item.size * corner
		if is_same(window_at(spot), item):
			pad.aim = spot
			free = true
			break
	if not free:
		var over := window_at(item.at)
		_bot_plan.clear()
		if over.is_empty():
			return
		pad.aim = item.at
		_bot_plan.append({"uid": over.uid, "to": _inside(over.at + Vector2(170.0 if over.at.x < 320.0 else -170.0, 0), over.size)})
	pad.tap = true
	pad.fire = true
	_bot_step = 1


var _bot_wait := 0.6
var _bot_step := 0
var _bot_calm := 0.0
var _bot_plan: Array[Dictionary] = []


func _by_uid(uid: int) -> Dictionary:
	for item in windows:
		if int(item.uid) == uid:
			return item
	return {}


func _base(what: int) -> Dictionary:
	for item in windows:
		if int(item.id) == what and not item.copy:
			return item
	return {}


func _bot_think() -> void:
	_bot_wait = randf_range(0.15, 0.4)
	if delik.mode == Delik.READY and randf() < 0.4:
		var ids := range(_open)
		ids.shuffle()
		var places: Array[Vector2] = [Vector2(-32, -14), Vector2(32, -14), Vector2(0, 20)]
		for i in 3:
			var one := _base(ids[i])
			if not one.is_empty():
				_bot_plan.append({"uid": one.uid, "to": _inside(delik.spot + places[i], one.size)})
		return
	for item in windows:
		var other := _base(25 - int(item.id))
		if int(item.id) in [10, 11, 12] and not other.is_empty():
			_bot_plan.append({"uid": item.uid, "to": other.at})
			return
		if item.copy:
			_bot_plan.append({"uid": item.uid, "to": _base(item.id).at})
			return
	if copy_wait <= 0.0 and masa.runs > 20 and randf() < 0.16:
		var from := _base(randi() % _open)
		if is_same(window_at(from.at), from):
			pad.aim = from.at
			pad.alt = true
			return
	var best := {}
	var top := -1.0
	for c in critters:
		if int(c.state) != 0:
			continue
		var sum := randf() * 1.5 + (4.0 if not c.big.is_empty() else 0.0)
		for other in critters:
			if int(other.state) == 0 and int(other.wish) == int(c.wish) and other.at.distance_to(c.at) < 60.0:
				sum += 1.0
		if sum > top:
			top = sum
			best = c
	if best.is_empty():
		return
	var both: Array = Masa.PAIRS[int(best.wish) / 2]
	var one := _base(both[0])
	var two := _base(both[1])
	if one.is_empty() or two.is_empty():
		return
	var spot: Vector2 = best.at
	var lap := Vector2(64, 54) if int(best.wish) % 2 == 1 else Vector2(120, 24)
	var side := Vector2(1.0 if spot.x < 320.0 else -1.0, 1.0 if spot.y < 180.0 else -1.0)
	var gap: Vector2 = (one.size - lap) * 0.5 * side
	if int(best.wish) % 2 == 0:
		gap.x = 4.0
	_bot_plan.append({"uid": one.uid, "to": _inside(spot - gap, one.size)})
	_bot_plan.append({"uid": two.uid, "to": _inside(spot + gap, two.size)})
	# Varınca biraz gezdir.
	_bot_plan.append({"uid": two.uid, "to": _inside(spot + gap + Vector2(randf_range(-34, 34), 0), two.size)})


func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim])


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	masa.runs = maxi(masa.runs, Masa.OPEN_AT[3])
	_opened_new()
	masa.xp.fill(Masa.XP[1])
	acts.clear()
	spots.clear()
	ads.clear()
	windows = windows.filter(func(item: Dictionary) -> bool: return int(item.id) < 10 and not item.copy)
	masa.saved.clear()
	const HOME: Array[Vector2] = [Vector2(120, 110), Vector2(520, 110), Vector2(120, 250), Vector2(520, 250)]
	for item in windows:
		item.at = HOME[item.id]
		item.vel = Vector2.ZERO
	menu.assign([0, 7, 8, 11])
	critters.clear()
	for i in _want():
		_critter(menu.pick_random(), _free_spot(), {"born": 0.4, "z": 0.0})
	match what:
		"delik":
			# Üç pencere hazır, ikisi pikselin üstünde: üçüncüyü oyuncu sürükler.
			for kind in 12:
				game.progress.dex["ust:kes_%d" % kind] = maxi(1, int(game.progress.dex.get("ust:kes_%d" % kind, 0)))
			delik.appear(Vector2(320, 184))
			_base(0).at = Vector2(286, 168)
			_base(1).at = Vector2(356, 168)
			_base(2).at = Vector2(250, 262)
			_event_next = maxf(_event_next, 20.0)
		"cift":
			masa.glue.fill(0)
			_copy(_base(3))
		"evrim":
			masa.xp.fill(Masa.XP[2])
			for i in 4:
				game.progress.boards["ust:" + Masa.NEED[i]] = maxi(1, lv(Masa.NEED[i]))
			masa.mature(self)
		"kay":
			for i in 3:
				masa.saved.append(i)
				note("kay_%d" % i)
				_window(10 + i, Vector2(230 + i * 90, 150 + 50 * (i % 2)))
		"son0", "son1", "son2":
			var kind := int(what.right(1))
			for i in 2:
				var which := kind if i == 0 else 5 - kind
				masa.saved.append(which)
				note("kay_%d" % which)
				_window(10 + which, Vector2(245 + i * 150, 180))
	shot = {"hits": 0}
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return "masa %d  sevinen %d  canlı %d  istek %s  deneyim %s  yapışma %s  kayıtlı %s  kesişim %s  olay %s" % [desks, masa.runs, critters.size(), menu, masa.xp, masa.glue, masa.saved, zones.map(func(zone: Dictionary) -> String: return "%d%s" % [zone.kind, "*" if zone.frozen else ""]), _event.get("id", "-")]


func _draw() -> void:
	art.draw()
