extends W3Kat
## KAT 15, SEN BAK BEN KORKAYIM: gece nöbeti, altı karanlık oda. Yaratığı TUT, görüntüsü eline gelsin; bir odaya BIRAK, ekran olsun.
## Kendini gören dehşete kapılır, görüntünün TERS yönüne kaçar ve düz gider; kaç oda koşarsa o kadar öder. Ötekiler görüntünün huyuna göre davranır (w3_korku_huy.gd).
## Kaçan, yolda bir daha kendini görürse döner. Bırakmadan önce oklar kimin nereye gideceğini gösterir. Görünüş: w3_korku_cizim.gd. `at` yaratığın ayağıdır, z yerden yükseklik.

const Huy := preload("res://scripts/w3/kat/w3_korku_huy.gd")
const Cizim := preload("res://scripts/w3/kat/w3_korku_cizim.gd")
const Koca := preload("res://scripts/w3/kat/w3_korku_koca.gd")
const RECIPES := Huy.RECIPES
const DEMOS: Array[Dictionary] = [
	{"id": "koca", "name": "HİÇBİR ŞEYDEN KORKMAYAN"},
	{"id": "acik", "name": "DÖRT HUY DA BİNADA"},
	{"id": "dongu", "name": "KENDİNDEN KAÇAN DÖNÜYOR"},
	{"id": "karisim", "name": "EKRAN HAZIR, ÜSTÜNE BIRAK"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ HUYLAR"},
	{"id": "kay", "name": "ÜÇ KAMERA NÖBETTE"},
	{"id": "son0", "name": "SON: KENDİNDEN KAÇAN BİNA"},
	{"id": "son1", "name": "SON: CANLI YAYIN"},
	{"id": "son2", "name": "SON: GÜNEŞİ GÖRDÜLER"},
]

const NAME := "SEN BAK BEN KORKAYIM"
const ICON := ["sb_yaratik", 1, 0.9, 1]
const HOW: Array[String] = [
	"Yaratığı TUT: görüntüsü elinde.",
	"Bir odaya BIRAK. Kendini gören ters yöne kaçar. Çok oda koşan çok öder.",
	"Bir görüntüyü duran ekranın üstüne bırak: ikisi karışır.",
	"Sağ tık: FLAŞ, herkes bir saniye donar. Ekrana çakarsan yönü döner.",
]
const COUNT := "Kaçan yaratık"
const SHOW := {
	"verb": "KORKUT, KAPIDAN KAÇSINLAR", "pay": "Kapıdan çıkan yaratık öder. Çok oda koşan çok öder.",
	"steps": [["tut", "Yaratığı tut, görüntüsünü al"], ["surukle", "Yaratıkların yanına götür"], ["birak", "Bırak, görüp kaçsınlar"]],
	"time": 10.0, "warm": 5, "goal": "5 yaratık kaçır",
}
const JOBS: Array[Dictionary] = [
	{"id": "panik", "text": "Tek ekranla 10 yaratık kaçır", "need": 10, "most": true, "did": "Tek ekranla kaçan", "how": [["bak", "Kalabalık odayı bul"], ["birak", "Görüntüyü ortalarına bırak"]]},
	{"id": "tur", "text": "Bir yaratığı 5 oda koştur", "need": 5, "most": true, "did": "En uzun koşu (oda)", "how": [["bak", "Ekrandan ters yöne kaçar"], ["birak", "Uzak kapıya doğru kaçır"]]},
	{"id": "surat", "text": "20 yaratığa kendini göster", "need": 20, "did": "Kendini gören", "how": [["tut", "Aynı cinsten birini tut"], ["birak", "Onların yanına bırak: 2 kat öder"]]},
	{"id": "karisim", "text": "3 ayrı görüntü karıştır", "need": 3, "most": true, "did": "Ayrı karışım", "how": [["birak", "Bir görüntü bırak"], ["tut", "Başka yaratığın görüntüsünü al"], ["birak", "Duran ekranın üstüne bırak"]]},
	{"id": "gece", "text": "2 geceyi bitir", "need": 2, "did": "Biten gece", "how": [["birak", "Yaratıkları kaçır"], ["bak", "Çubuk dolunca sabah olur, bina değişir"]]},
	{"id": "cift", "text": "Eş iki ekranı üst üste koy", "need": 2, "did": "Çift görüntü", "how": [["birak", "Bir görüntü bırak"], ["tut", "Aynı cinsten bir daha al"], ["birak", "Ekranının üstüne bırak"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "BİNANIN GÖZLERİ AÇILDI", "text": "Kameralar dev bir yaratığın gözleriymiş! Duvarlar yok: tek ekranı bütün bina görüyor. Sonunda o da kendini görecek.", "wait": "GÖSTERİ BİTSİN, BİNA UYANACAK"}
const PEEK := {"sheet": "sb_yaratik", "frame": 27, "frames": 2, "line": "Dolabın içinde canavar yok. Canavar dolap."}

const BOARD: Array[Dictionary] = [
	{"id": "bilet", "name": "KORKU BİLETİ", "text": "Kaçan yaratık daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "sb_sey", "frame": 8},
	{"id": "hiz", "name": "KAYGAN KORİDOR", "text": "Kaçanlar daha hızlı koşar.", "cost": 8.0, "grow": 1.6, "most": 6, "value": 0.12, "unit": "x", "sheet": "sb_yaratik", "frame": 1},
	{"id": "kalabalik", "name": "GECE KALABALIĞI", "text": "Binaya daha çok yaratık girer.", "cost": 9.0, "grow": 1.62, "most": 7, "value": 2.0, "unit": "+", "base": 14.0, "sheet": "sb_yaratik", "frame": 48},
	{"id": "omur", "name": "UZUN KAYIT", "text": "Ekran odada daha uzun kalır.", "cost": 10.0, "grow": 1.6, "most": 6, "value": 0.4, "unit": "sn", "base": 3.0, "sheet": "sb_sey", "frame": 1},
	{"id": "alan", "name": "GENİŞ AÇI", "text": "Ekran kapıdan taşar, yan odanın kenarı da görür.", "cost": 12.0, "grow": 1.6, "most": 5, "value": 16.0, "unit": "+", "sheet": "sb_yaratik", "frame": 12},
	{"id": "guc", "name": "DEHŞET KALİTESİ", "text": "Kendini gören daha çok öder.", "cost": 14.0, "grow": 1.65, "most": 5, "value": 0.25, "unit": "x", "base": 1.0, "sheet": "sb_yaratik", "frame": 25},
	{"id": "zincir", "name": "PANİK BULAŞIR", "text": "Aynı ekrandan kaçan her yaratık öbürlerinin parasını büyütür.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 0.02, "unit": "%", "base": 0.03, "sheet": "sb_sey", "frame": 9},
	{"id": "ekran", "name": "EK MONİTÖR", "text": "Binada aynı anda bir ekran daha durur.", "cost": 30.0, "grow": 3.0, "most": 2, "value": 1.0, "unit": "+", "base": 2.0, "sheet": "sb_simge", "frame": 4},
	{"id": "staj", "name": "KORKU OKULU", "text": "Huylar daha çabuk büyür, kameralar daha sık çalışır.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "sb_simge", "frame": 18},
	{"id": "geri", "kind": "u", "name": "GECİKMELİ KAYIT", "text": "Sönen ekran biraz sonra kendi kendine bir daha açılır.", "bad": "Tekrarını izleyen beşte bir az öder.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 45.0, "value": 1.0, "unit": "+", "sheet": "sb_sey", "frame": 1},
	{"id": "ayak", "kind": "u", "name": "EKRAN YÜRÜYOR", "text": "Ekranın ayakları çıkar, en yakın yaratığın üstüne yürür.", "bad": "Koyduğun yerde durmaz.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 110.0, "value": 1.0, "unit": "+", "sheet": "sb_sey", "frame": 11},
	{"id": "halka", "kind": "u", "name": "KORİDOR KENDİNE BAĞLI", "text": "Kaçan ilk kapıdan çıkınca binanın öbür ucundan geri girer.", "bad": "Paran daha geç gelir.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 190.0, "value": 1.0, "unit": "+", "sheet": "sb_sey", "frame": 15},
	{"id": "ozcekim", "kind": "u", "name": "KAÇARKEN ÖZÇEKİM", "text": "Kaçan yaratık bazen arkasında kendi ekranını bırakır.", "bad": "Nereye bırakacağını o seçer.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 290.0, "value": 1.0, "unit": "+", "sheet": "sb_yaratik", "frame": 40},
	{"id": "priz", "kind": "u", "name": "PRİZ DE KORKUTUYOR", "text": "Altı saniyede bir bir odanın prizi çarpar, içindeki herkes kaçar.", "bad": "Fenerin yarım saniye söner.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 430.0, "value": 1.0, "unit": "+", "sheet": "sb_sey", "frame": 14},
	{"id": "ikiz", "kind": "u", "name": "BİNA ÇİFT VARDİYA", "text": "İki gece aynı anda yaşanır: yaratık bir buçuk kat.", "bad": "Her yaratık beşte bir az öder.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 600.0, "value": 1.0, "unit": "+", "sheet": "sb_yaratik", "frame": 36},
]

## Sıra sb_yaratik ile aynıdır: her huydan üçer yaratık, sonra yedi özel.
const THINGS: Array[Dictionary] = [
	{"id": "tuylu", "name": "YATAK ALTI", "text": "Çocuk bakmasın diye dua ediyor.", "rare": 0, "sheet": "sb_yaratik", "frame": 0},
	{"id": "vampir", "name": "DİŞSİZ VAMPİR", "text": "Çorbayla besleniyor. Domates, rahat ol.", "rare": 0, "sheet": "sb_yaratik", "frame": 3},
	{"id": "orumcek", "name": "TİTREK ÖRÜMCEK", "text": "Sekiz bacağı var, altısı uyuşmuş.", "rare": 1, "sheet": "sb_yaratik", "frame": 6},
	{"id": "mumya", "name": "SÜSLÜ MUMYA", "text": "Üç bin yıldır hazırlanıyor. Az kaldı.", "rare": 0, "sheet": "sb_yaratik", "frame": 9},
	{"id": "tekgoz", "name": "TEK GÖZ", "text": "Göz kırpınca uyuyor sanıyorlar.", "rare": 1, "sheet": "sb_yaratik", "frame": 12},
	{"id": "kurbaga", "name": "PRENS KURBAĞA", "text": "Öpüldü. İki taraf da pişman.", "rare": 1, "sheet": "sb_yaratik", "frame": 15},
	{"id": "kabak", "name": "BOKSÖR KABAK", "text": "On iki maç, on iki çorba.", "rare": 0, "sheet": "sb_yaratik", "frame": 18},
	{"id": "kukla", "name": "KASLI KUKLA", "text": "İpleri bırakınca yere yığılıyor.", "rare": 1, "sheet": "sb_yaratik", "frame": 21},
	{"id": "gargoyl", "name": "HUYSUZ GARGOYL", "text": "Çatıdan indi. Asansöre kızgın.", "rare": 1, "sheet": "sb_yaratik", "frame": 24},
	{"id": "dolap", "name": "DOLAP", "text": "İçinde canavar var sandın. Yok, kışlıklar.", "rare": 0, "sheet": "sb_yaratik", "frame": 27},
	{"id": "hali", "name": "HALI", "text": "Üstüne basınca özür diliyor.", "rare": 1, "sheet": "sb_yaratik", "frame": 30},
	{"id": "saksi", "name": "SAKSI", "text": "Geceleri kendi kendini suluyor.", "rare": 1, "sheet": "sb_yaratik", "frame": 33},
	{"id": "ikiyuz", "name": "İKİ YÜZLÜ", "text": "Korkunca ikiye ayrıldı. İkisi de haklı çıktı.", "rare": 2, "sheet": "sb_yaratik", "frame": 36},
	{"id": "carsaf", "name": "ÇARŞAF", "text": "Duvardan geçiyor. Kırışık çıkıyor.", "rare": 2, "sheet": "sb_yaratik", "frame": 39},
	{"id": "surat", "name": "YAPIŞIK SURAT", "text": "Kameraya burnunu dayadı. Merceği yalıyor.", "rare": 2, "sheet": "sb_yaratik", "frame": 42},
	{"id": "taklit", "name": "TAKLİTÇİ", "text": "Kime baksa o. Aynadan kaçıyor.", "rare": 2, "sheet": "sb_yaratik", "frame": 45},
	{"id": "dev", "name": "KAPIYA SIĞMAYAN", "text": "İçeri nasıl girdiğini o da bilmiyor.", "rare": 2, "sheet": "sb_yaratik", "frame": 48},
	{"id": "uyur", "name": "UYURGEZER", "text": "Ekrana bakıyor ama gözü kapalı. Çarp da uyansın.", "rare": 2, "sheet": "sb_yaratik", "frame": 51},
	{"id": "bekci", "name": "ALTIN BEKÇİ", "text": "Senden önceki nöbetçi. Hiç çıkmamış.", "rare": 3, "sheet": "sb_yaratik", "frame": 54},
]
const DEX_REST: Array[Dictionary] = [
	{"id": "tur", "name": "SEKİZ ODALIK KAÇIŞ", "text": "Altı odalı binada sekiz oda koştu.", "rare": 3, "sheet": "sb_sey", "frame": 15},
	{"id": "kalabalik", "name": "YİRMİ KİŞİLİK PANİK", "text": "Bir ekran, yirmi terlik tek.", "rare": 4, "sheet": "sb_sey", "frame": 9},
	{"id": "kilit", "name": "KAPIDA KALDILAR", "text": "Kilit açılınca hepsi aynı anda çıktı. Pervaz çıkmadı.", "rare": 3, "sheet": "sb_sey", "frame": 8},
	{"id": "koca", "name": "HİÇBİR ŞEYDEN KORKMAYAN", "text": "Bir şeyden korkuyormuş. Çıkarken binayı da götürdü.", "rare": 4, "sheet": "sb_yaratik", "frame": 49},
	{"id": "sabah", "name": "ALTI GECE NÖBET", "text": "Bir fincan kahve. Hâlâ bitmedi.", "rare": 2, "sheet": "sb_sey", "frame": 13},
]
const DEX: Array[Dictionary] = THINGS + DEX_REST + Huy.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "TOPAÇ GİBİ KAÇIŞ", "text": "Kaçan yuvarlanır, geniş yer kaplar, daha çok kişiye bulaştırır."},
	"buyume": {"name": "KORKU BÜYÜTÜR", "text": "Kaçan her odada şişer, büyüdükçe daha çok öder."},
	"tekrar": {"name": "BAŞA SAR", "text": "Ekran sönmeden önce odadakilere bir kez daha gösterir."},
	"bulasma": {"name": "KORKU BULAŞIR", "text": "Kapıdan çıkan, arkasında kalan en yakın yaratığı da kaçırır."},
	"kavga": {"name": "KAÇAN KAÇANI YUTTU", "text": "Yan yana koşan iki kaçaktan biri öbürünü yutar, parasını da taşır."},
	"miknatis": {"name": "FENERE GELDİLER", "text": "Boşta gezen yaratıklar fenerinin odasına yürür."},
	"yercekimsiz": {"name": "HAVADA PANİK", "text": "Kaçan havalanır, ilk çıkış kapısından geri seker."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "ayna", "a": "geri", "b": "guc", "name": "NET TEKRAR", "text": "Tekrarını izleyen de tam öder."},
	{"id": "kosu", "a": "ayak", "b": "hiz", "name": "KOŞU BANDI EKRAN", "text": "Yürüyen ekran iki kat hızlanır."},
	{"id": "maraton", "a": "halka", "b": "zincir", "name": "BİNA MARATONU", "text": "Öbür uçtan giren iki oda fazla sayılır."},
	{"id": "tripod", "a": "ozcekim", "b": "omur", "name": "TRİPODLU ÖZÇEKİM", "text": "Kaçanın bıraktığı ekran iki kat uzun kalır."},
	{"id": "kacak", "a": "priz", "b": "alan", "name": "KAÇAK AKIM", "text": "Priz iki odayı birden çarpar."},
	{"id": "mesai", "a": "ikiz", "b": "kalabalik", "name": "ÇİFT MAAŞ", "text": "Çift vardiyanın yaratıkları tam öder."},
	{"id": "hasta", "a": "ekran", "b": "ameliyat:mesai", "name": "NÖBETÇİ HEMŞİRE GÖRDÜM", "text": "Kameralar üst katın gece nöbetine uyar, yarı sürede çalışır."},
]

const BAKI: Dictionary = {
	"istif": {"need": "omur", "name": "UZUN POZ", "text": "Görüntüyü elinde tuttukça parası büyür, bir buçuk kata çıkar."},
	"hinc": {"need": "guc", "name": "BU SEFER KORK", "text": "Kimseyi kaçırmayan ekrandan sonraki yarı güç fazla öder."},
	"uyku": {"need": "ekran", "name": "NÖBETTE UYUDUM", "text": "Üç saniye dokunmazsan ekranı kâbusun kurar."},
	"kibir": {"need": "zincir", "name": "KORKU USTASI", "text": "Bir ekranda onuncu yaratıktan sonrası üçte bir fazla öder."},
	"obur": {"need": "kalabalik", "name": "DOYMAYAN KAPI", "text": "Her onuncu kaçan beş kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "sigorta", "name": "SİGORTA ATTI", "text": "Fener söndü, korku iki kat ödüyor. Gözlere bak", "time": 12.0, "tint": "8fa8ff"},
	{"id": "tatbikat", "name": "YANGIN TATBİKATI", "text": "Bütün apartman koridorda. Kalabalığı kaçır", "time": 12.0, "tint": "ff8a5a"},
	{"id": "burun", "name": "KAMERAYA BURNUNU DAYADI", "text": "Üç koca surat. O odaya bir ekran bırak, kaçsınlar", "time": 14.0, "tint": "ffb088"},
	{"id": "bekci", "name": "ALTIN BEKÇİ DEVRİYEDE", "text": "Tut, kendini göster. Çok öder", "time": 16.0, "tint": "ffd95a"},
	{"id": "dolunay", "name": "DOLUNAY", "text": "Hepsi aynı yaratığa döndü. Bir görüntü herkese yeter", "time": 12.0, "tint": "d8e8ff"},
	{"id": "tur", "name": "KORKU EVİ TURU", "text": "Sıra sıra geçiyorlar. Önlerine çık", "time": 13.0, "tint": "6fd8a0"},
	{"id": "kilit", "name": "KAPILAR KİLİTLENDİ", "text": "Kaçan içeride döner, her oda sayılır. Sonra kapılar açılacak", "time": 10.0, "tint": "ff5a6a"},
	{"id": "sinema", "name": "KORKU FİLMİ GECESİ", "text": "Ekranlar kendi kendine açılıyor. Yol göster", "time": 13.0, "tint": "b89aff"},
	{"id": "ayna", "name": "AYNA KORİDORU", "text": "İki oda arasına dev ayna indi! Ekran yan odaya ters yansır", "time": 12.0, "tint": "9fe6ff"},
]

const ORIGIN := Vector2(14, 30)
const ROOM := Vector2(204, 160)
const HOUSE := Rect2(14, 30, 612, 320)
const PAY := 0.115
const MOST := 60
const NIGHT := 26
const TWOFACE := 12
const SHEET := 13
const STUCK := 14
const MIMIC := 15
const GIANT := 16
const SLEEPER := 17
const GOLD := 18
const THEMES: Array[String] = ["OFİS", "OTEL", "MARKET", "DENİZALTI"]
## Bir koşuda en çok bu kadar oda sayılır; sonrası düz çıkar.
const FAR := 14

var huy := Huy.new()
var art := Cizim.new()
## HİÇBİR ŞEYDEN KORKMAYAN.
var koca := Koca.new()
## Yaratık: state 0 gezer, 1 kaçar, 2 çağrıldı (goal), 3 saldırır (goal), 4 kutuda, 5 çıktı, 6 toz bulutunda.
var beasts: Array[Dictionary] = []
## Odadaki ekranlar: {uid, parts, who, at, left, life, age, boost, seen, kind (-1 ya da karışım), copy}
var shows: Array[Dictionary] = []
## Kendi çalışan kameralar: {uid, kind, at, wait, beat}
var crew: Array[Dictionary] = []
## Elindeki: {t, who, age} ya da {cam: kind, age}
var held: Dictionary = {}
var acts: Array[Dictionary] = []
var shot := {"hits": 0}
var cast: Array[int] = [0]
var nights := 0
var night_out := 0
var dawn := 0.0
var flash := 0.0
var flash_wait := 0.0
var blind := 0.0
var finale: Dictionary = {}
var locked := false
var moon := -1

var _uid := 0
var _open := 0
var _idle := 0.0
var _empty := false
var _count_out := 0
var _spawn_wait := 0.0
var _plug_wait := 4.0
var _fight_wait := 1.0
var _far_wait := 0.0
var _replay: Array[Dictionary] = []
var _event := {}
var _event_left := 0.0
var _event_next := 24.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""
var _koca_in := 40.0


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	koca.k = self
	if not huy.unpack(game.progress.kamera):
		huy = Huy.new()
	huy.mature(self)
	_event_next *= rush()
	_open = huy.opened()
	_recast()
	for kind in huy.saved:
		_camera(kind)
	for i in _want():
		_beast(_pick(), _floor_spot(Vector2i(i % 3, i / 3 % 2)))
	if huy.runs == 0:
		# İlk ders: ortada, yan yana üç aynı yaratık.
		for i in 3:
			beasts[i].at = Vector2(250.0 + i * 34.0, 134)
			beasts[i].wait = 9.0


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


func _keep() -> void:
	game.progress.kamera = huy.pack()


# ---------------------------------------------------------------- bina

static func cell(where: Vector2) -> Vector2i:
	return Vector2i(clampi(int((where.x - ORIGIN.x) / ROOM.x), 0, 2), clampi(int((where.y - ORIGIN.y) / ROOM.y), 0, 1))


static func space(at: Vector2i) -> Rect2:
	return Rect2(ORIGIN + Vector2(at) * ROOM, ROOM)


## Odanın yürünen yeri.
static func ground(at: Vector2i) -> Rect2:
	return Rect2(ORIGIN + Vector2(at) * ROOM + Vector2(22, 68), Vector2(160, 78))


static func door(at: Vector2i, way: Vector2i) -> Vector2:
	var corner := ORIGIN + Vector2(at) * ROOM
	if way.x != 0:
		return corner + Vector2(ROOM.x if way.x > 0 else 0.0, 104)
	return corner + Vector2(ROOM.x * 0.5, ROOM.y if way.y > 0 else 0.0)


static func _floor_spot(at: Vector2i) -> Vector2:
	var land := ground(at)
	return land.position + Vector2(randf() * land.size.x, randf() * land.size.y)


## Görüntüden uzağa bakan yön: yalnız sağ, sol, yukarı, aşağı.
static func away(from: Vector2, to: Vector2) -> Vector2i:
	var gap := to - from
	if gap.length() < 2.0:
		gap = Vector2.RIGHT
	if absf(gap.x) >= absf(gap.y) * 1.35:
		return Vector2i(1 if gap.x >= 0.0 else -1, 0)
	return Vector2i(0, 1 if gap.y >= 0.0 else -1)


# ---------------------------------------------------------------- yaratıklar

func _recast() -> void:
	cast.clear()
	for t in _open:
		cast.append(t * 3 + (nights + t) % 3)


static func temper(n: int) -> int:
	return n / 3 if n < 12 else [2, 0, 1, 0, 2, 3, 0][n - 12]


func _want() -> int:
	return mini(MOST - 16, int((14.0 + up("kalabalik")) * (1.5 if has_up("ikiz") else 1.0) * (1.6 if wild() else 1.0)))


func _pick() -> int:
	if moon >= 0:
		return moon
	if huy.runs > 30 and randf() < 0.13:
		return [TWOFACE, SHEET, MIMIC, GIANT, SLEEPER, SLEEPER].pick_random()
	return cast.pick_random()


func _beast(n: int, where: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var item := {
		"uid": _uid, "n": n, "at": where, "z": 0.0, "vz": 0.0, "state": 0, "dir": Vector2i.RIGHT, "lane": randf_range(-15.0, 15.0), "cell": cell(where), "rooms": 0, "own": false, "by": [], "hop": 0,
		"hp": 2 if n == GIANT else 1, "worth": 1.0, "size": 1.0, "goal": where, "left": 0.0, "next": Vector2i.ZERO, "seen": {}, "wait": randf_range(0.3, 2.0), "fast": 1.0, "age": 0.0, "fans": 0,
		"wrap": false, "bounce": 0, "boost": 1.0, "face": 1.0, "shock": 0.0,
	}
	match n:
		TWOFACE:
			item.worth = 1.6
		SHEET:
			item.worth = 2.5
		STUCK:
			item.merge({"worth": 7.0, "size": 2.3}, true)
		MIMIC:
			item.worth = 1.8
		GIANT:
			item.merge({"worth": 5.0, "size": 1.55}, true)
		SLEEPER:
			item.worth = 3.0
		GOLD:
			item.merge({"worth": 14.0, "size": 1.1}, true)
	item.merge(extra, true)
	beasts.append(item)
	return item


## Dışarıdan içeri: rastgele bir çıkış kapısından girer.
func _enter() -> void:
	var at := Vector2i(randi() % 3, randi() % 2)
	var way := Vector2i(0, -1 if at.y == 0 else 1)
	if at.x != 1 and randf() < 0.6:
		way = Vector2i(at.x - 1, 0)
	# Aynı yüzden üçü birlikte gelir: tek görüntü üçüne de yeter, hedef uzaktan bellidir.
	var who := _pick()
	var count := 3 if who < 12 and not wild() else 1
	var goal := _floor_spot(at)
	for i in count:
		var item := _beast(who, door(at, way) - Vector2(way) * 4.0)
		var land := ground(at)
		item.goal = (goal + Vector2.from_angle(TAU * i / 3.0) * 22.0).clamp(land.position, land.end) if count > 1 else goal
		item.wait = 0.0
		item.pace = 1.6
		item.group = i
	# Bina boşalınca yenileri iki kat çabuk gelir.
	_spawn_wait *= count * (0.5 if beasts.size() < 7 else 1.0)


## Bir yere yürü; başka odadaysa kapıdan geçer. Vardıysa true.
func _walk(j: Dictionary, goal: Vector2, speed: float, delta: float) -> bool:
	var here := cell(j.at)
	var there := cell(goal)
	var to := goal
	if here != there:
		var way := Vector2i(signi(there.x - here.x), 0) if there.x != here.x else Vector2i(0, there.y - here.y)
		to = door(here, way) + Vector2(way) * 9.0
	var gap: Vector2 = to - j.at
	if absf(gap.x) > 2.0:
		j.face = signf(gap.x)
	j.at += gap.limit_length(speed * delta)
	return here == there and gap.length() < 4.0


# ---------------------------------------------------------------- para

func _rate() -> float:
	return PAY * (1.0 + up("bilet")) * sqrt(strength())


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
		pay(_bank_at.clamp(Vector2(50, 60), Vector2(590, 320)), _bank, _bank_big)
		_bank = 0.0
		_bank_best = 0.0
		_bank_big = false


func _say(where: Vector2, words: String, tint: Color, size_now := 11) -> void:
	if not quiet:
		fx.word(where.clamp(Vector2(60, 70), Vector2(580, 320)) - Vector2(0, 34), words, tint, size_now)


## Kapıdan çıktı: öder, büyütür, sayar.
func _out(j: Dictionary) -> void:
	if int(j.state) == 5:
		return
	j.state = 5
	j.left = 0.5
	j.vz = randf_range(120.0, 190.0)
	shot.hits = int(shot.hits) + 1
	_count_out += 1
	var hits: int = shot.hits
	var rooms := mini(FAR, int(j.rooms))
	var worth: float = float(j.worth) * float(j.boost) * (1.0 + 0.25 * maxi(0, mini(rooms, 10) - 1)) * (1.0 + minf(1.6, hits * (0.03 + up("zincir"))))
	if j.own:
		worth *= 2.0 + up("guc")
		job("surat")
	if int(j.fans) > 0:
		worth *= 1.8 if huy.evolved[1] else 1.3
	if has_up("ikiz") and not combo("mesai"):
		worth *= 0.8
	if _is("sigorta"):
		worth *= 2.0
	if baki("kibir") and hits > 10:
		worth *= 1.34
	if baki("obur") and _count_out % 10 == 0:
		worth *= 5.0
	if wild():
		# Coşkuda bütün bina aynı ekranı görür; kalabalık parayı zaten katlıyor.
		worth *= 0.45
	_earn(j.at, worth * _rate(), hits % 10 == 0 or int(j.n) >= GOLD or rooms >= 6)
	feat()
	score()
	job("panik", float(hits))
	job("tur", float(rooms))
	note(THINGS[int(j.n)].id, j.at)
	var by: Array[int] = []
	by.assign(j.by)
	huy.gain(self, by, 1 + lv("staj") / 2)
	if rooms >= 8:
		note("tur", j.at)
	if hits == 20:
		note("kalabalik", j.at)
	if rooms >= 4 and _far_wait <= 0.0:
		_far_wait = 0.5
		_say(j.at, "%d ODA!" % rooms, RetroUI.ACCENT_AMBER, 9 + mini(8, rooms))
	if hits in [10, 20, 30, 50]:
		_say(j.at + Vector2(0, 16), "%d KAÇTI!" % hits, RetroUI.ACCENT_AMBER, 16)
		jolt(2.0, 0.12)
	play("top", 0.85 + 0.035 * mini(hits, 24), 36)
	if not quiet:
		fx.burst(j.at.clamp(Vector2(20, 40), Vector2(620, 340)), Color("5fe08a"), 6, 120.0)
	if rule("bulasma"):
		for other: Dictionary in _near(j.at, 120.0 * rule_power(), 1):
			_flee(other, j.dir, j.by, false, 1)
	if has_up("ozcekim") and randf() < 0.07 and int(j.n) < 12 and shows.size() < 5:
		_show(temper(j.n), int(j.n), _floor_spot(cell(j.at)), {"copy": true, "life": (2.0 + up("omur")) * (2.0 if combo("tripod") else 1.0)})
	night_out += 1
	if night_out >= NIGHT and not game.vardiya.calm() and not wild() and finale.is_empty() and not koca.on:
		_sunrise()
	_opened_new()


func _opened_new() -> void:
	while _open < huy.opened():
		var what := _open
		_open += 1
		cast.append(what * 3 + (nights + what) % 3)
		shout("YENİ HUY: " + Huy.HUY[what], Huy.TINT[what])
		play("paket_dogdu")
		for i in 4:
			_beast(cast[-1], _floor_spot(Vector2i(randi() % 3, randi() % 2)), {"z": 90.0 + i * 20.0})
		_keep()


## Gece bitti: bina değişir, yeni yaratıklar gelir.
func _sunrise() -> void:
	night_out = 0
	nights += 1
	dawn = 1.0
	_recast()
	job("gece")
	_earn(HOUSE.get_center(), 6.0 * _rate(), true)
	shout("GECE %d: %s" % [nights + 1, THEMES[nights % 4]], RetroUI.ACCENT_AMBER)
	play("ileri", 1.0)
	if nights == 6:
		note("sabah")
	_keep()


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_idle += delta
	_far_wait -= delta
	dawn = maxf(0.0, dawn - delta * 1.2)
	flash = maxf(0.0, flash - delta)
	flash_wait = maxf(0.0, flash_wait - delta * swift())
	blind = maxf(0.0, blind - delta)
	_hand(delta)
	_step_shows(delta)
	_step_beasts(delta)
	_step_acts(delta)
	_step_finale(delta)
	_step_extras(delta)
	if koca.on:
		koca.step(delta)
	else:
		_step_event(delta)
	_spawn_wait -= delta
	if _spawn_wait <= 0.0 and not koca.riding() and beasts.size() < _want() and not _is("tur"):
		_spawn_wait = 0.1 if wild() else 0.28
		_enter()
	_pay_out(delta)
	if not quiet:
		art.tick(delta)


func most_shows() -> int:
	return 2 + int(up("ekran"))


func life_of() -> float:
	return 3.0 + up("omur")


func _hand(delta: float) -> void:
	if pad.alt and flash_wait <= 0.0:
		flash = 1.0
		flash_wait = 5.0
		_idle = 0.0
		play("cit", 1.4)
		jolt(2.0, 0.1)
		# Flaş ekranın üstünde çakarsa ekran döner: gören bu kez öbür yana kaçar.
		for show in shows:
			if int(show.kind) < 0 and (show.at - Vector2(0, 14)).distance_to(pad.aim) < 44.0:
				show.left = float(show.left) + 1.2
				show.life = maxf(float(show.life), float(show.left))
				show.turned = not show.turned
				show.seen.clear()
				_say(show.at, "TERS YÖN!", Color("9fe6ff"), 11)
				break
	if not finale.is_empty() or koca.riding():
		held = {}
		return
	if pad.tap and held.is_empty():
		_idle = 0.0
		_grab(pad.aim)
	if held.is_empty():
		if baki("uyku") and _idle > 3.0:
			_idle = 1.4
			var full := _near(pad.aim, 700.0, 30).filter(func(j: Dictionary) -> bool: return int(j.n) < 12)
			if not full.is_empty():
				var j: Dictionary = full.pick_random()
				shot = {"hits": 0}
				_show(temper(j.n), int(j.n), j.at - Vector2(30, 0))
		return
	_idle = 0.0
	held.age = float(held.age) + delta
	if not pad.fire:
		var item := held
		held = {}
		_drop(item, pad.aim)


## Kamera ya da en yakın yaratık. Yaratığın kendisi yerinde kalır, eline görüntüsü gelir.
func _grab(where: Vector2) -> void:
	for one in crew:
		if where.distance_to(one.at) < 24.0:
			held = {"cam": int(one.kind), "uid": int(one.uid), "age": 0.0}
			play("al", 0.8)
			return
	if koca.on and koca.phase == "otur" and where.distance_to(koca.spot()) < 66.0:
		koca.hop = 0.6
		held = {"t": temper(koca.n), "who": koca.n, "age": 0.0, "koca": true}
		play("al", 0.7)
		return
	var best: Dictionary = {}
	var gap := 34.0
	for j in beasts:
		if int(j.state) >= 5:
			continue
		var off: float = where.distance_to(body(j)) / maxf(1.0, float(j.size) * 0.8)
		if off < gap:
			gap = off
			best = j
	if best.is_empty():
		play("tirnak", 0.8)
		return
	best.shock = 0.3
	held = {"t": mini(temper(best.n), _open - 1) if int(best.n) != MIMIC else randi() % _open, "who": int(best.n), "age": 0.0}
	play("al", 1.3)
	if not quiet:
		fx.ring(body(best), Huy.TINT[held.t], 40.0, 0.25)


static func body(j: Dictionary) -> Vector2:
	return j.at - Vector2(0, 17.0 * float(j.size) + float(j.z))


func _drop(item: Dictionary, where: Vector2) -> void:
	var spot := where.clamp(HOUSE.position + Vector2(16, 40), HOUSE.end - Vector2(16, 8))
	if item.has("cam"):
		_put_camera(item, spot)
		return
	shot = {"hits": 0}
	for old in shows:
		# Koca'nın görüntüsü kendi görüntüsüyle karışmaz: her oda ayrı sayılır.
		if int(old.kind) < 0 and old.at.distance_to(spot) < 34.0 and not old.copy and not (old.get("koca", false) and item.get("koca", false)):
			_join(old, item)
			return
	var show := _show(item.t, item.who, spot, {"koca": true, "life": Koca.LIFE + up("omur")} if item.get("koca", false) else {})
	if show.get("koca", false) and cell(spot) == koca.home:
		_say(spot, "UMURUMDA DEĞİL", RetroUI.TEXT_LIGHT, 12)
	if baki("istif"):
		show.boost = 1.0 + minf(0.5, float(item.age) * 0.3)
	if _empty and baki("hinc"):
		show.boost = float(show.boost) * 1.5
	_empty = true


func _show(t: int, who: int, where: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var life := life_of()
	var show := {"uid": _uid, "parts": [t], "who": [who], "at": where, "left": life, "life": life, "age": 0.0, "boost": 1.0, "seen": {}, "kind": -1, "copy": false, "again": false, "turned": false}
	show.merge(extra, true)
	show.left = show.life
	shows.append(show)
	var own := shows.filter(func(one: Dictionary) -> bool: return not one.copy and not one.get("koca", false))
	if own.size() > most_shows():
		own[0].left = 0.0
	play("pencere", 1.0 + 0.1 * t, 60)
	if mirror_col >= 0 and not show.copy:
		var c := cell(where)
		var wall_x := ORIGIN.x + ROOM.x * (mirror_col + 1)
		if c.x == mirror_col or c.x == mirror_col + 1:
			var refl := Vector2(clampf(wall_x * 2.0 - where.x, HOUSE.position.x + 18.0, HOUSE.end.x - 18.0), where.y)
			_show(t, who, refl, {"copy": true, "life": life * 0.75})
	if not quiet:
		fx.ring(where, Huy.TINT[t], 80.0, 0.3)
	return show


## İki görüntü üst üste: karışım.
func _join(old: Dictionary, item: Dictionary) -> void:
	var a: int = old.parts[0]
	var b: int = item.t
	var kind := Huy.pair(a, b)
	old.parts = [a, b]
	old.who = [int(old.who[0]), int(item.who)]
	old.kind = kind
	old.age = 0.0
	old.left = 2.2
	if koca.on and (old.get("koca", false) or item.get("koca", false)):
		# Karışıma giren görüntüsü iki göz sayılır, uzun kalır.
		old.koca = true
		old.left = Koca.LIFE
	old.life = old.left
	old.seen = {}
	_empty = false
	play("yapis", 1.0)
	jolt(3.0, 0.18)
	var entry := Huy.entry_of(kind)
	note(entry, old.at)
	job_kind("karisim", kind)
	if kind >= 6:
		job("cift")
	shout(Huy.name_of(entry), Huy.TINT[b])
	_effect(kind, old.at, [a, b], float(old.boost))
	if huy.sewn(self, kind):
		_born(kind, old.at)


func _camera(kind: int, where := Vector2.INF) -> void:
	_uid += 1
	var at := where
	if not at.is_finite():
		at = space(Vector2i(crew.size() % 3, crew.size() / 3)).position + Vector2(150, 78)
	crew.append({"uid": _uid, "kind": kind, "at": at, "wait": randf_range(1.0, 2.5), "beat": 1.0})


func _born(kind: int, where: Vector2) -> void:
	crew = crew.filter(func(one: Dictionary) -> bool: return int(one.kind) in huy.saved)
	_camera(kind, where)
	shout(Huy.name_of("kay_%d" % kind) + " TAKILDI", RetroUI.ACCENT_AMBER)
	play("paket_dogdu", 0.8)
	jolt(4.0, 0.25)
	if not quiet:
		fx.ring(where, RetroUI.ACCENT_AMBER, 120.0, 0.5)
		fx.burst(where, RetroUI.ACCENT_AMBER, 24, 240.0)
	_keep()


func _put_camera(item: Dictionary, spot: Vector2) -> void:
	for one in crew:
		if int(one.uid) != int(item.uid) and int(one.kind) + int(item.cam) == 5 and one.at.distance_to(spot) < 38.0:
			_last(mini(int(one.kind), int(item.cam)), one.at)
			return
	for one in crew:
		if int(one.uid) == int(item.uid):
			one.at = spot
			one.wait = minf(float(one.wait), 0.5)
			one.beat = 1.0
	play("kon", 1.2)


# ---------------------------------------------------------------- korku

## Bu ekranı kim görür: aynı oda, GENİŞ AÇI'da kapıdan biraz ötesi, coşkuda bütün bina.
func sees(where: Vector2, j: Dictionary) -> bool:
	if wild():
		return true
	return space(cell(where)).grow(up("alan") * (0.7 + 0.3 * reach())).has_point(j.at - Vector2(0, 2))


## Görünce ne yapar: "kac", "gel", "vur", "saklan" ya da "" (umursamaz). Oklar da buradan çizilir.
func answer(j: Dictionary, t: int, who: Array) -> String:
	if int(j.n) == SLEEPER:
		return ""
	if int(j.n) in who or int(j.n) == MIMIC or int(j.n) == STUCK:
		return "kac"
	return ["kac", "gel", "vur", "saklan"][t]


func _flee(j: Dictionary, way: Vector2i, by: Array, own := false, hop := 0) -> void:
	if int(j.state) in [1, 5, 6]:
		return
	if int(j.hp) > 1 and hop == 0:
		# KAPIYA SIĞMAYAN: ilk korkuda yerinde zıplar.
		j.hp = int(j.hp) - 1
		j.vz = 190.0
		j.shock = 0.8
		_say(j.at, "SIĞMIYORUM", RetroUI.TEXT_LIGHT, 12)
		play("tas", 0.8, 60)
		return
	j.state = 1
	j.dir = way
	j.by = by.duplicate()
	j.own = own
	j.hop = hop
	j.rooms = maxi(1, int(j.rooms))
	j.cell = cell(j.at)
	j.shock = 0.35
	j.vz = 90.0
	_empty = false
	play("me" if randf() < 0.3 else "zipla", randf_range(1.2, 1.9), 50, -4.0)
	if own and not quiet and randf() < 0.4:
		_say(j.at, ["BU KİM?!", "BENİM!", "AAA!", "ÇİRKİNMİŞ"].pick_random(), RetroUI.TEXT_LIGHT, 11)
	if int(j.n) == TWOFACE and not j.has("half"):
		j.half = true
		j.worth = float(j.worth) * 0.6
		j.size = 0.75
		var twin := _beast(TWOFACE, j.at, {"half": true, "worth": j.worth, "size": 0.75, "boost": j.boost})
		_flee(twin, -way, by, own, hop)


func _react(j: Dictionary, show: Dictionary) -> void:
	show.seen[int(j.uid)] = clock
	j.boost = float(show.boost) * (0.8 if show.again and not combo("ayna") else 1.0)
	var way := away(show.at, j.at) * (-1 if show.turned else 1)
	match answer(j, show.parts[0], show.who):
		"kac":
			_flee(j, way, show.parts, int(j.n) in show.who or int(j.n) == MIMIC)
		"gel":
			_call(j, show.at + Vector2.from_angle(randf() * TAU) * randf_range(16.0, 32.0), float(show.left) + 0.05, way if show.turned else Vector2i.ZERO, show.parts, show.at)
		"vur":
			j.state = 3
			j.goal = show.at
			j.left = 1.2
			j.back = show.turned
			j.by = show.parts.duplicate()
		"saklan":
			_hide(j, randf_range(0.8, 1.3), way, show.parts)


## Çağrıldı: oraya yürür, süre bitince `next` yönüne (yoksa merkezden dışa) kaçar.
func _call(j: Dictionary, goal: Vector2, left: float, next: Vector2i, by: Array, heart := Vector2.INF) -> void:
	if int(j.state) in [1, 5, 6]:
		return
	j.state = 2
	j.goal = goal
	j.left = left
	j.next = next
	j.by = by.duplicate()
	j.fans = 1
	j.heart = heart if heart.is_finite() else goal


func _hide(j: Dictionary, left: float, next: Vector2i, by: Array) -> void:
	if int(j.state) in [1, 5, 6]:
		return
	j.state = 4
	j.left = left
	j.next = next
	j.by = by.duplicate()
	play("kon", 1.6, 60, -4.0)


## BÖÖ: yakındaki herkes merkezden dışa kaçar.
func _boo(where: Vector2, far: float, by: Array, boost := 1.0) -> void:
	for j: Dictionary in _near(where, far, 60):
		j.boost = boost
		_flee(j, away(where, j.at), by, false, 1)
	if not quiet:
		fx.ring(where - Vector2(0, 14), Color("fff6c0"), far, 0.3)


## Oklar yalnız ilk yönü gösteriyordu: buraya bırakılırsa bu yaratık kaç oda koşar? Yoldaki ekranlarda döndüğü de sayılır.
func forecast(j: Dictionary, t: int, who: Array, where: Vector2) -> int:
	if answer(j, t, who) != "kac" or int(j.hp) > 1:
		return 0
	var way := away(where, j.at)
	var here := cell(j.at)
	var rooms := 1
	while rooms < 10:
		here += way
		if here.x < 0 or here.x > 2 or here.y < 0 or here.y > 1:
			return rooms
		rooms += 1
		for show in shows:
			if int(show.kind) < 0 and cell(show.at) == here and answer(j, show.parts[0], show.who) == "kac":
				var middle := ground(here).get_center()
				if show.at.distance_to(middle) > 24.0:
					way = away(show.at, middle)
				rooms += 1
				break
	return rooms


func _near(where: Vector2, far: float, most: int) -> Array[Dictionary]:
	var list := beasts.filter(func(j: Dictionary) -> bool: return int(j.state) in [0, 2, 3, 4] and j.at.distance_to(where) < far)
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_to(where) < b.at.distance_to(where))
	return list.slice(0, most)


func _inside(at: Vector2i) -> Array[Dictionary]:
	return beasts.filter(func(j: Dictionary) -> bool: return int(j.state) in [0, 2, 3, 4] and cell(j.at) == at)


func _step_shows(delta: float) -> void:
	for i in range(_replay.size() - 1, -1, -1):
		_replay[i].wait = float(_replay[i].wait) - delta
		if float(_replay[i].wait) <= 0.0:
			var old := _replay[i]
			_replay.remove_at(i)
			_show(old.parts[0], old.who[0], old.at, {"copy": true, "again": true, "life": 1.6, "boost": old.boost})
	for show: Dictionary in shows.duplicate():
		show.age = float(show.age) + delta
		show.left = float(show.left) - delta
		if int(show.kind) < 0:
			if has_up("ayak"):
				var goal := _near(show.at, 260.0, 1)
				if not goal.is_empty():
					show.at = show.at.move_toward(goal[0].at, (92.0 if combo("kosu") else 46.0) * delta).clamp(HOUSE.position + Vector2(16, 40), HOUSE.end - Vector2(16, 8))
			if rule("tekrar") and not show.has("twice") and float(show.left) < 0.5:
				show.twice = true
				show.seen = {}
			for j: Dictionary in beasts.duplicate():
				if int(j.state) == 0 and not show.seen.has(int(j.uid)) and float(j.z) < 24.0 and sees(show.at, j) and float(show.age) > j.at.distance_to(show.at) * 0.0022:
					_react(j, show)
		if float(show.left) <= 0.0:
			if has_up("geri") and not show.copy and int(show.kind) < 0:
				_replay.append({"wait": 0.9, "parts": show.parts, "who": show.who, "at": show.at, "boost": show.boost})
	shows = shows.filter(func(show: Dictionary) -> bool: return float(show.left) > 0.0)


# ---------------------------------------------------------------- yaratığın hareketi

func _step_beasts(delta: float) -> void:
	var riding := koca.riding()
	for j: Dictionary in beasts.duplicate():
		j.age = float(j.age) + delta
		j.shock = maxf(0.0, float(j.shock) - delta)
		if float(j.z) > 0.0 or float(j.vz) > 0.0:
			j.vz = float(j.vz) - 620.0 * delta
			j.z = maxf(0.0, float(j.z) + float(j.vz) * delta)
			if float(j.z) <= 0.0:
				j.vz = 0.0
		if riding and int(j.state) != 5:
			# Oda sallanıyor: herkes zıplar, kimse yürüyemez.
			if float(j.z) <= 0.0 and randf() < delta * 5.0:
				j.vz = 150.0
			continue
		match int(j.state):
			0:
				_roam(j, delta)
			1:
				_run(j, delta)
			2:
				j.left = float(j.left) - delta
				_walk(j, j.goal, 175.0, delta)
				if float(j.left) <= 0.0:
					j.state = 0
					_flee(j, j.next if j.next != Vector2i.ZERO else away(j.heart, j.at), j.by, false, 1)
			3:
				j.left = float(j.left) - delta
				var way := away(j.at, j.goal) * (-1 if j.get("back", false) else 1)
				if _walk(j, j.goal, 270.0, delta) or float(j.left) <= 0.0 or j.at.distance_to(j.goal) < 15.0:
					# Yumruğu yedi: geldiği yönde öbür yana uçar.
					j.state = 0
					j.rooms = 2 if huy.evolved[2] else 1
					_flee(j, way, j.by, false, 1)
					j.fast = 1.7
					j.vz = 190.0
					play("tokat", randf_range(0.9, 1.3), 60)
					if not quiet:
						fx.burst(j.goal, Huy.TINT[2], 7, 170.0)
			4:
				j.left = float(j.left) - delta
				if float(j.left) <= 0.0:
					j.state = 0
					var next: Vector2i = j.next if j.next != Vector2i.ZERO else away(j.at, j.at + Vector2.from_angle(randf() * TAU))
					_flee(j, next, j.by, false, 1)
					_boo(j.at, 92.0 if huy.evolved[3] else 50.0, j.by, j.boost)
					play("patla", 1.7, 60, -3.0)
			5:
				j.left = float(j.left) - delta
				j.at += Vector2(j.dir) * 260.0 * delta
	if rule("kavga"):
		_fight_wait -= delta
		if _fight_wait <= 0.0:
			_fight_wait = 0.5
			_fight()
	beasts = beasts.filter(func(j: Dictionary) -> bool: return int(j.state) != 5 or float(j.left) > 0.0)


func _roam(j: Dictionary, delta: float) -> void:
	if flash > 0.0 or int(j.n) == STUCK:
		return
	if _walk(j, j.goal, (90.0 if int(j.n) == GOLD else 30.0) * float(j.get("pace", 1.0)), delta):
		j.wait = float(j.wait) - delta
		if float(j.wait) <= 0.0:
			var here := cell(j.at)
			if j.has("tour"):
				# KORKU EVİ TURU: soldan sağa sırayla geçer.
				j.goal = Vector2(door(Vector2i(2, here.y), Vector2i.RIGHT).x + 20.0, j.at.y)
				if j.at.x > HOUSE.end.x - 12.0:
					j.state = 5
				return
			j.wait = randf_range(0.8, 3.0) if int(j.n) != GOLD else 0.1
			if rule("miknatis") and randf() < 0.6 * rule_power():
				j.goal = _floor_spot(cell(pad.aim))
			elif randf() < 0.3 or int(j.n) in [SLEEPER, GOLD]:
				var step_by: Vector2i = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].pick_random()
				j.goal = _floor_spot((here + step_by).clamp(Vector2i.ZERO, Vector2i(2, 1)))
			else:
				j.goal = _floor_spot(here)


func run_speed() -> float:
	return 200.0 * (1.0 + up("hiz")) * minf(1.3, swift())


## Kaçar: bulunduğu odanın o yöndeki kapısına, oradan öbür odaya, düz.
func _run(j: Dictionary, delta: float) -> void:
	var speed: float = run_speed() * float(j.fast)
	var way := Vector2(j.dir)
	var here := cell(j.at)
	if int(j.n) == SHEET:
		j.at += way * speed * delta
	else:
		var side := Vector2(-way.y, way.x)
		var gate := door(here, j.dir) + side * float(j.lane)
		var gap: Vector2 = gate + way * 14.0 - j.at
		# Önce kapının hizasına gelir, sonra düz koşar.
		var drift: float = clampf(gap.dot(side), -speed * delta, speed * delta)
		j.at += side * drift
		if absf(gap.dot(side)) < maxf(8.0, gap.dot(way)):
			j.at += way * speed * delta
	if absf(way.x) > 0.0:
		j.face = way.x
	if rule("yercekimsiz"):
		j.z = maxf(float(j.z), 10.0 + 4.0 * sin(float(j.age) * 8.0))
	for other in beasts:
		if int(other.state) in [0, 4] and int(j.hop) < 3 and other.at.distance_to(j.at) < _touch(j):
			other.boost = j.boost
			_flee(other, j.dir, j.by, false, int(j.hop) + 1)
	if not HOUSE.has_point(j.at):
		_leave(j)
		return
	var now := cell(j.at)
	if now == j.cell:
		return
	j.cell = now
	j.rooms = int(j.rooms) + 1
	if koca.sits(now) and int(j.rooms) < 6:
		# Koca'ya çarpan geri seker.
		j.dir = -j.dir
		j.at -= way * 12.0
		j.cell = cell(j.at)
		j.shock = 0.4
		j.vz = 130.0
		koca.hop = maxf(koca.hop, 0.5)
		play("dll_takas", 1.5, 90)
		return
	if rule("buyume"):
		j.size = minf(2.0, float(j.size) + 0.12)
		j.worth = float(j.worth) * (1.0 + 0.12 * rule_power())
	if int(j.rooms) < FAR:
		_meet(j)


func _touch(j: Dictionary) -> float:
	return (21.0 + (16.0 if huy.evolved[0] else 0.0) + (12.0 * rule_power() if rule("yuvarla") else 0.0)) * float(j.size)


## Koşarken yeni odada bir ekranla karşılaştı.
func _meet(j: Dictionary) -> void:
	for show in shows:
		if int(show.kind) >= 0 or cell(show.at) != j.cell or clock - float(show.seen.get(int(j.uid), -9.0)) < 0.9:
			continue
		var what := answer(j, show.parts[0], show.who)
		show.seen[int(j.uid)] = clock
		if what == "kac":
			j.own = j.own or int(j.n) in show.who
			var middle := ground(j.cell).get_center()
			var way := away(show.at, middle if show.at.distance_to(middle) > 24.0 else j.at)
			j.rooms = int(j.rooms) + 1
			if way != j.dir:
				j.dir = way
				j.shock = 0.4
				j.vz = 120.0
				play("zipla", 2.0, 60)
				if _far_wait <= 0.0:
					_far_wait = 0.4
					_say(j.at, "YİNE BEN!", RetroUI.TEXT_LIGHT, 12)
			return
		if what == "vur":
			j.fast = minf(2.2, float(j.fast) + 0.5)
			j.rooms = int(j.rooms) + 1
			j.vz = 160.0
			play("tokat", 1.2, 60)
			return


func _leave(j: Dictionary) -> void:
	if locked or int(j.bounce) > 0 or rule("yercekimsiz") and not j.has("hung"):
		j.bounce = maxi(0, int(j.bounce) - 1)
		j.hung = true
		j.dir = -j.dir
		j.at = j.at.clamp(HOUSE.position + Vector2(3, 3), HOUSE.end - Vector2(3, 3))
		j.rooms = int(j.rooms) + 1
		j.shock = 0.3
		play("dll_takas", 1.4, 60)
		return
	if has_up("halka") and not j.wrap and int(j.n) != SHEET:
		j.wrap = true
		j.rooms = int(j.rooms) + (3 if combo("maraton") else 1)
		if j.dir.x != 0:
			j.at.x = HOUSE.position.x + 3.0 if j.dir.x > 0 else HOUSE.end.x - 3.0
		else:
			j.at.y = HOUSE.position.y + 3.0 if j.dir.y > 0 else HOUSE.end.y - 3.0
		j.cell = cell(j.at)
		return
	_out(j)


func _fight() -> void:
	for j in beasts:
		if int(j.state) != 1 or float(j.size) > 1.9:
			continue
		for foe in beasts:
			if int(foe.state) == 1 and int(foe.uid) != int(j.uid) and foe.at.distance_to(j.at) < 24.0:
				j.worth = float(j.worth) + float(foe.worth) * 1.25
				j.size = minf(2.0, float(j.size) + 0.16)
				j.rooms = maxi(int(j.rooms), int(foe.rooms))
				foe.state = 5
				foe.left = 0.0
				_say(j.at, "YUTTU", RetroUI.ACCENT_RED, 9)
				play("gol_ham", 1.2, 80)
				return


# ---------------------------------------------------------------- karışımların işi

func _all() -> Array[Dictionary]:
	return beasts.filter(func(j: Dictionary) -> bool: return int(j.state) in [0, 2, 3, 4])


const WAYS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]


## 0-5 karışım, 6-9 çift. Kameralar ve coşku da buradan çalışır.
func _effect(kind: int, where: Vector2, by: Array, boost := 1.0) -> void:
	var here := cell(where)
	for j in _all():
		j.boost = boost
	match kind:
		0:  # KÖR RANDEVU: komşu odalar da gelir, sonra dörde ayrılıp kaçarlar.
			var list := beasts.filter(func(j: Dictionary) -> bool: return (cell(j.at) - here).length_squared() <= 1 and int(j.state) == 0)
			for i: int in list.size():
				_call(list[i], where + Vector2.from_angle(TAU * i / 8.0) * randf_range(14.0, 34.0), 1.4, WAYS[i % 4], by, where)
			acts.append({"kind": "kalp", "at": where, "t": 0.0, "life": 1.5})
			play("al", 0.8, 90)
		1:  # SÜRÜ: ekranın olduğu uçtan öbür uca, bütün kat.
			var way := 1.0 if where.x < 320.0 else -1.0
			acts.append({"kind": "suru", "at": Vector2(-30.0 if way > 0.0 else 670.0, ORIGIN.y + ROOM.y * here.y + 112.0), "way": way, "by": by, "t": 0.0, "life": 2.0})
			play("mo", 0.7, 90)
			jolt(3.0, 0.8)
		2:  # CEE: herkes saklanır, sonra BÖÖ.
			for j in _near(where, 230.0, 40):
				_hide(j, 0.75, away(where, j.at), by)
			acts.append({"kind": "cee", "at": where, "by": by, "t": 0.0, "life": 0.8})
			play("sihir", 1.4, 90)
		3:  # KISKANÇLIK KRİZİ: kapıdan iki kez döner.
			for j in _near(where, 190.0, 40):
				j.bounce = 2
				_flee(j, away(where, j.at), by, false, 1)
			play("tokat", 0.8, 90)
		4:  # GİZLİ HAYRAN: peşlerinden yürür.
			acts.append({"kind": "hayran", "at": where, "by": by, "t": 0.0, "life": 4.5, "way": Vector2.RIGHT})
			play("me", 1.4, 90)
		5:  # SÜRPRİZ KUTU: altı odaya birer kutu.
			for i in 6:
				acts.append({"kind": "kutu", "at": _floor_spot(Vector2i(i % 3, i / 3)), "by": by, "t": -0.1 * i, "life": 4.0 + 0.15 * i})
			play("sandik", 1.2, 90)
		6:  # PANİK ODASI
			for j in _all():
				_flee(j, away(where, j.at), by, false, 1)
				j.rooms = int(j.rooms) + 1
			acts.append({"kind": "siren", "at": where, "t": 0.0, "life": 1.6})
			play("duduk", 1.2, 90)
			jolt(4.0, 0.4)
		7:  # TOPLU NİŞAN
			var list := _all()
			for i: int in list.size():
				_call(list[i], where + Vector2.from_angle(TAU * i / 9.0) * randf_range(12.0, 46.0), 2.0, WAYS[i % 4], by, where)
				list[i].rooms = 3
			acts.append({"kind": "kalp", "at": where, "t": 0.0, "life": 2.0})
			play("kalp", 0.8, 90)
		8:  # MEYDAN KAVGASI
			acts.append({"kind": "kavga", "at": where, "by": by, "t": 0.0, "life": 2.6, "load": []})
			play("kirildi", 0.8, 90)
		_:  # SAKLAMBAÇ
			var list := _all()
			for i: int in list.size():
				_hide(list[i], 1.1 + 0.05 * i, Vector2i.ZERO, by)
				list[i].rooms = 4
			acts.append({"kind": "gece", "at": where, "t": 0.0, "life": 1.1})
			play("kilit", 0.8, 90)


func _step_acts(delta: float) -> void:
	for act: Dictionary in acts.duplicate():
		act.t = float(act.t) + delta
		match str(act.kind):
			"suru":
				act.at.x += float(act.way) * 430.0 * delta
				for j in _all():
					if cell(j.at).y == cell(act.at).y and absf(j.at.x - act.at.x) < 26.0:
						_flee(j, Vector2i(int(act.way), 0), act.by, false, 1)
						j.fast = 1.5
			"cee":
				if float(act.t) >= float(act.life):
					play("patla", 1.0, 60)
					jolt(4.0, 0.2)
					if not quiet:
						fx.ring(act.at, Color("fff6c0"), 200.0, 0.4)
			"hayran":
				var goal := _near(act.at, 700.0, 1)
				if not goal.is_empty():
					var gap: Vector2 = goal[0].at - act.at
					act.way = gap.normalized()
					_walk(act, goal[0].at, 215.0, delta)
					for j: Dictionary in _near(act.at, 30.0, 8):
						_flee(j, away(Vector2.ZERO, act.way * 10.0), act.by, false, 1)
						j.rooms = int(j.rooms) + 1
			"kutu":
				if float(act.t) > 0.3 and (float(act.t) >= float(act.life) or not _near(act.at, 24.0, 1).is_empty()):
					act.t = 99.0
					_boo(act.at, 105.0, act.by)
					play("patla", 1.3, 60)
					jolt(2.0, 0.12)
			"kavga":
				var goal := _near(act.at, 500.0, 1)
				if not goal.is_empty():
					_walk(act, goal[0].at, 230.0, delta)
				for j: Dictionary in _near(act.at, 34.0, 6):
					if act.load.size() < 18 and int(j.n) != STUCK:
						j.state = 6
						act.load.append(j)
						play("tokat", randf_range(0.8, 1.4), 60)
				if float(act.t) >= float(act.life):
					for i: int in act.load.size():
						var j: Dictionary = act.load[i]
						j.state = 0
						j.hp = 1
						j.at = act.at + Vector2(randf_range(-8, 8), randf_range(-8, 8))
						j.rooms = 1 + act.load.size() / 3
						_flee(j, WAYS[i % 4], act.by, false, 1)
						j.fast = 1.6
						j.vz = 200.0
					play("patla", 0.8, 60)
					jolt(5.0, 0.25)
					if not quiet:
						fx.ring(act.at, Huy.TINT[2], 150.0, 0.4)
	acts = acts.filter(func(act: Dictionary) -> bool: return float(act.t) < float(act.life))


# ---------------------------------------------------------------- SON

func _last(kind: int, where: Vector2) -> void:
	held = {}
	if not wild():
		crew = crew.filter(func(one: Dictionary) -> bool: return int(one.kind) != kind and int(one.kind) != 5 - kind)
		huy.saved = huy.saved.filter(func(which: int) -> bool: return which != kind and which != 5 - kind)
	finale = {"kind": kind, "t": 0.0, "beat": -1, "at": where, "wild": wild()}
	shot = {"hits": 0}
	note("son_%d" % kind)
	shout(Huy.name_of("son_%d" % kind), RetroUI.ACCENT_AMBER)
	play("buyuk_surum", 0.9)
	jolt(6.0, 0.4)
	_crowd_in(18)
	if not wild():
		_keep()


func _crowd_in(count: int) -> void:
	for i in count:
		if beasts.size() < MOST:
			_beast(_pick(), _floor_spot(Vector2i(i % 3, i / 3 % 2)), {"z": 60.0 + i * 5.0})


func _step_finale(delta: float) -> void:
	if finale.is_empty():
		return
	finale.t = float(finale.t) + delta
	var t: float = finale.t
	var beat := int(t / 0.45)
	var fresh_beat := beat > int(finale.beat)
	finale.beat = maxi(beat, int(finale.beat))
	match int(finale.kind):
		0:
			# Bina koşar: her adımda herkes bir yana savrulur.
			if fresh_beat and t < 3.4:
				var way := Vector2i.LEFT if beat % 2 == 0 else Vector2i.RIGHT
				for j in _all():
					if randf() < 0.6:
						j.rooms = 3
						_flee(j, way, [0, 1, 2, 3], true, 1)
				play("tas", 0.6, 60)
				jolt(6.0, 0.25)
				_crowd_in(7)
		1:
			# Herkes aynı anda ekrana çıkar: odalarda sırayla yeni yüzler.
			if fresh_beat and t < 3.2:
				for i in 2:
					_show(randi() % 4, cast.pick_random(), _floor_spot(Vector2i((beat + i * 2) % 3, (beat + i) % 2)), {"copy": true, "life": 0.9})
				_crowd_in(6)
		_:
			# Güneş soldan doğar; ışığın değdiği herkes sağa kaçar.
			var line := sun_at(t)
			for j in _all():
				if absf(j.at.x - line) < 22.0:
					j.rooms = 4
					_flee(j, Vector2i.RIGHT, [0, 1, 2, 3], true, 1)
			if fresh_beat and beat % 2 == 0:
				_crowd_in(5)
	if t > 3.8:
		finale = {}
		_earn(HOUSE.get_center(), 12.0 * _rate(), true)
		play("nakavt", 1.0)
		jolt(5.0, 0.3)


## Güneşin ışığı iki kez geçer.
func sun_at(t: float) -> float:
	return lerpf(-20.0, 660.0, fposmod(t, 1.9) / 1.9)


# ---------------------------------------------------------------- kameralar ve ucubeler

func _step_extras(delta: float) -> void:
	var haste := (1.0 + 0.25 * lv("staj")) * (2.0 if combo("hasta") else 1.0)
	for one in crew:
		one.beat = maxf(0.0, float(one.beat) - delta * 2.0)
		if not held.is_empty() and int(held.get("uid", -1)) == int(one.uid):
			continue
		if finale.is_empty() and huy.runs > 0:
			one.wait = float(one.wait) - delta * haste
		if float(one.wait) <= 0.0:
			if _inside(cell(one.at)).size() < 2:
				one.wait = 0.4
				continue
			one.wait = 5.0
			one.beat = 1.0
			_effect(one.kind, ground(cell(one.at)).get_center(), Huy.PAIRS[one.kind])
	if has_up("priz"):
		_plug_wait -= delta
		if _plug_wait <= 0.0:
			_plug_wait = 6.0
			blind = 0.5
			var first := randi() % 6
			for i in 2 if combo("kacak") else 1:
				var at := Vector2i((first + i) % 3, (first + i) / 3 % 2)
				acts.append({"kind": "priz", "at": space(at).position + Vector2(42, 62), "t": 0.0, "life": 0.5})
				for j in _inside(at):
					_flee(j, away(space(at).position + Vector2(42, 62), j.at), [randi() % _open], false, 1)
			play("cit", 0.8)


# ---------------------------------------------------------------- olaylar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


## Koca gitti (ya da binayı geri getirdi): kameralar hazır, düzen sürer.
func koca_done() -> void:
	_koca_in = randf_range(125.0, 155.0)
	_event_next = maxf(_event_next, 8.0)
	shows = shows.filter(func(show: Dictionary) -> bool: return not show.get("koca", false))
	for one in crew:
		one.wait = minf(float(one.wait), 0.6)


func _step_event(delta: float) -> void:
	_koca_in -= delta * event_pace()
	if _event.is_empty():
		if _koca_in <= 0.0 and not wild() and finale.is_empty() and huy.runs >= 24 and held.is_empty():
			koca.start()
			return
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and huy.runs >= 30:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _event_tick <= 0.0:
		if _is("sinema"):
			_event_tick = 1.5
			_show(randi() % _open, cast.pick_random(), _floor_spot(Vector2i(randi() % 3, randi() % 2)), {"copy": true, "life": 1.3})
		if _is("tur") and _event_left > 3.0:
			_event_tick = 0.42
			if beasts.size() < MOST:
				_beast(_pick(), Vector2(HOUSE.position.x + 6.0, ORIGIN.y + ROOM.y * (_uid % 2) + 104.0 + randf_range(-10, 10)), {"tour": true, "pace": 2.6, "wait": 0.0})
	if _event_left <= 0.0:
		_end_event()


## AYNA: bu sütun ile sağındaki arasında dev ayna var (-1 yok).
var mirror_col := -1


func _end_event() -> void:
	mirror_col = -1
	if locked:
		locked = false
		var stuck := beasts.filter(func(j: Dictionary) -> bool: return int(j.state) == 1).size()
		if stuck >= 5:
			note("kilit")
		play("dll_al", 0.7)
		jolt(3.0, 0.2)
	moon = -1
	for j in beasts:
		if int(j.n) == STUCK and int(j.state) == 0:
			j.n = cast.pick_random()
			j.size = 1.0
			j.worth = 1.0
	_event = {}
	_also = ""
	_event_next = randf_range(15.0, 21.0) * rush()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	mirror_col = -1
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"sigorta":
			play("cit", 0.6)
		"tatbikat":
			_crowd_in(24)
			play("duduk", 0.9)
		"burun":
			var first := randi() % 6
			for i in 3:
				var at := Vector2i((first + i * 2) % 3, (first + i) % 2)
				_beast(STUCK, ground(at).get_center() + Vector2(0, 26))
		"bekci":
			_beast(GOLD, door(Vector2i(0, 1), Vector2i.LEFT) + Vector2(6, 0))
		"dolunay":
			moon = cast.pick_random()
			for j in beasts:
				if int(j.state) == 0 and int(j.n) < 12:
					j.n = moon
					j.shock = 0.6
		"kilit":
			locked = true
			play("kilit", 0.6)
		"ayna":
			mirror_col = randi() % 2
			play("dll_takas", 1.1)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["tatbikat", "sigorta"], ["dolunay", "sinema"], ["burun", "tatbikat"], ["tur", "kilit"], ["dolunay", "tatbikat"], ["sinema", "tatbikat"]]


var _wild_last := false


func wild_ready() -> bool:
	return not koca.on and (finale.is_empty() or bool(finale.get("wild", false)))


func wild_start() -> void:
	_wild_last = false
	held = {}
	dawn = 1.0
	_open = maxi(_open, huy.opened())
	play("kaydir", 0.6)


func wild_beat(n: int) -> void:
	_end_event()
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	if n >= 5 and not _wild_last:
		_wild_last = true
		_end_event()
		_last(0, HOUSE.get_center())
	else:
		_effect([6, 8, 7, 1, 9][n % 5], ground(Vector2i(randi() % 3, randi() % 2)).get_center(), [randi() % _open, randi() % _open])
	jolt(2.0 + n, 0.3)


func wild_end() -> void:
	_wild_last = false
	_end_event()
	_event_next = 18.0
	dawn = 1.0


func wild_skip() -> void:
	_wild_last = false
	koca.stop()
	finale = {}
	huy.runs = maxi(huy.runs, 30)
	_opened_new()


# ---------------------------------------------------------------- robot

var _bot_wait := 0.4
var _bot_mode := 0
var _bot_from := Vector2.ZERO
var _bot_goal := Vector2.ZERO
var _bot_uid := -1
var _bot_drops := 0


## Orta karar oyuncu: kalabalık odadaki çoğunluğun görüntüsünü alır, binanın yakın ucuna yakın kenara bırakır ki uzun koşsunlar; arada iki ekranı üst üste koyar.
func bot(delta: float) -> void:
	_bot_wait -= delta
	pad.fire = _bot_mode == 2
	if not finale.is_empty() or koca.riding():
		pad.fire = false
		_bot_mode = 0
		return
	match _bot_mode:
		0:
			if _bot_wait <= 0.0:
				_bot_think()
		1:
			for j in beasts:
				if int(j.uid) == _bot_uid:
					_bot_from = body(j)
			pad.aim = pad.aim.move_toward(_bot_from, 640.0 * delta)
			if pad.aim.distance_to(_bot_from) < 5.0:
				pad.tap = true
				pad.fire = true
				_bot_mode = 2
		2:
			pad.aim = pad.aim.move_toward(_bot_goal, 560.0 * delta)
			if pad.aim.distance_to(_bot_goal) < 3.0:
				pad.fire = false
				_bot_mode = 0
				_bot_wait = randf_range(0.3, 0.8)


func _bot_think() -> void:
	if koca.on and koca.phase == "otur" and koca.t > 1.2:
		var seen: Dictionary = koca.eyes()
		for i in 6:
			var room := Vector2i((i + koca.home.x + 1) % 3, (i / 3 + koca.home.y) % 2)
			if room != koca.home and not seen.has(room):
				_bot_go(-1, koca.spot(), ground(room).get_center())
				return
	for one in crew:
		for other in crew:
			if int(one.kind) + int(other.kind) == 5 and int(one.uid) != int(other.uid):
				_bot_go(-1, one.at, other.at)
				return
	var free := beasts.filter(func(j: Dictionary) -> bool: return int(j.state) == 0 and int(j.n) != STUCK and int(j.n) != SLEEPER)
	if free.is_empty():
		return
	_bot_drops += 1
	var old := shows.filter(func(show: Dictionary) -> bool: return int(show.kind) < 0 and not show.copy and float(show.left) > 1.0)
	if not old.is_empty() and _bot_drops % 2 == 0 and huy.runs > 8:
		var j: Dictionary = free.pick_random()
		_bot_go(j.uid, body(j), old[0].at)
		return
	# Hangi odada aynı yüzden en çok var?
	var best: Dictionary = {}
	var top := 0
	for j: Dictionary in free:
		var here := cell(j.at)
		var sum := free.filter(func(other: Dictionary) -> bool: return int(other.n) == int(j.n) and cell(other.at) == here).size()
		if sum > top:
			top = sum
			best = j
	var at := cell(best.at)
	var land := ground(at)
	var left := at.x == 0 or at.x == 1 and randf() < 0.5
	_bot_go(best.uid, body(best), Vector2(land.position.x + 6.0 if left else land.end.x - 6.0, land.get_center().y))


func _bot_go(uid: int, from: Vector2, to: Vector2) -> void:
	_bot_uid = uid
	_bot_from = from
	_bot_goal = to
	_bot_mode = 1


func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim])


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	huy.runs = maxi(huy.runs, Huy.OPEN_AT[3])
	_opened_new()
	huy.xp.fill(Huy.XP[1])
	huy.saved.clear()
	crew.clear()
	acts.clear()
	shows.clear()
	beasts.clear()
	held = {}
	for i in 20:
		_beast(cast[i % 4], _floor_spot(Vector2i(i % 3, i / 3 % 2)))
	match what:
		"koca":
			koca.times = 0
			koca.start()
		"dongu":
			# İki uçta aynı yüz: ortadakiler arada gidip gelir.
			beasts.clear()
			for i in 9:
				_beast(cast[0], _floor_spot(Vector2i(i % 3, 0)), {"wait": 6.0})
			for i in 9:
				_beast(cast[i % 4], _floor_spot(Vector2i(i % 3, 1)))
			_show(0, cast[0], Vector2(40, 134), {"life": 9.0, "copy": true})
			_show(0, cast[0], Vector2(600, 134), {"life": 9.0, "copy": true})
		"karisim":
			_show(1, cast[1], Vector2(320, 300), {"life": 12.0})
		"evrim":
			huy.xp.fill(Huy.XP[2])
			for i in 4:
				game.progress.boards["korku:" + Huy.NEED[i]] = maxi(1, lv(Huy.NEED[i]))
			huy.mature(self)
		"kay":
			for i in 3:
				huy.saved.append(i)
				note("kay_%d" % i)
				_camera(i)
		"son0", "son1", "son2":
			var kind := int(what.right(1))
			for i in 2:
				var which := kind if i == 0 else 5 - kind
				huy.saved.append(which)
				note("kay_%d" % which)
				_camera(which, Vector2(250 + i * 140, 110))
				crew[i].wait = 9.0
	shot = {"hits": 0}
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	var states := [0, 0, 0, 0, 0, 0, 0]
	for j in beasts:
		states[int(j.state)] += 1
	return "gece %d  kaçan %d  haller %s  ekran %d  deneyim %s  dikiş %s  kamera %s  olay %s" % [nights, huy.runs, states, shows.size(), huy.xp, huy.glue, huy.saved, _event.get("id", "-")]


func _draw() -> void:
	art.draw()
