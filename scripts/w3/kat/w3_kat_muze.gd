extends W3Kat
## 19. kat MÜZE HIRSIZI: gizlenme oyunu, ama saklanmazsın. Hırsız fareyi kovalar, değdiği eseri başına yığar; sol tıkı tutunca olduğu yerde HEYKEL olur.
## Bekçi koşan hırsızı kovalar, duran heykele hayran kalır, bilet öder. Koşan bekçi duramaz: birbirine, sana ve baş eserin camına çarpar. Yakalanmak yalnız en üstteki eseri geri verir.
## Arada bir duvardaki tablo canlanır, üç eserle içine atlanır (w3_muze_tablo.gd, boyası w3_muze_firca.gd).
## Kulenin en üstündeki iki eser, heykel olunca patlar. Ganimet, ışığı yanan kapıdaki kamyonete koşulur. Tarifler w3_muze_depo.gd, görünüş w3_muze_cizim.gd, resimler tools/build_muze.py.

const Depo := preload("res://scripts/w3/kat/w3_muze_depo.gd")
const Cizim := preload("res://scripts/w3/kat/w3_muze_cizim.gd")
const Tablo := preload("res://scripts/w3/kat/w3_muze_tablo.gd")
const RECIPES := Depo.RECIPES

const DEMOS: Array[Dictionary] = [
	{"id": "tablo0", "name": "TABLONUN İÇİNE: KURU BOYA"},
	{"id": "tablo1", "name": "TABLONUN İÇİNE: MÜREKKEP"},
	{"id": "tablo2", "name": "TABLONUN İÇİNE: KIVRIM"},
	{"id": "tablo3", "name": "TABLONUN İÇİNE: KÜP"},
	{"id": "dolu", "name": "KULE HAZIR, BEKÇİLER PEŞİNDE"},
	{"id": "karisim", "name": "DÖRT CİNS ESER DE MÜZEDE"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ ESERLER"},
	{"id": "kay", "name": "ÜÇ ESER SERGİDE KALDI"},
	{"id": "bas", "name": "BAŞ ESER, CAMI ÇATLAK"},
	{"id": "son0", "name": "SON: MÜZENİN SİFONU"},
	{"id": "son1", "name": "SON: ESERLER KAÇIYOR"},
	{"id": "son2", "name": "SON: DEV VİNÇ ELİ"},
]

const NAME := "MÜZE HIRSIZI"
const ICON := ["mz_hirsiz", 0, 0.62, 1]
const HOW: Array[String] = [
	"Hırsız fareye koşar. Esere değ, başına yığılsın.",
	"Sol tıkı TUT: HEYKEL ol. Bekçi seni eser sanır, para öder.",
	"Son anda don: koşan bekçiler duramaz, çarpışır.",
	"Işığı yanan kapıya koş, hepsini kamyonete at. Sağ tık: eser fırlat.",
]
const COUNT := "Kaçırılan eser"
const SHOW := {
	"verb": "ESER ÇAL, KAPIYA KAÇ", "pay": "Kapıdan çıkardığın her eser para verir.",
	"steps": [["fare", "Esere değ, başına yığılsın"], ["tut", "Bekçi gelince tut, heykel ol"], ["fare", "Işıklı kapıya koş"]],
	"time": 11.0, "warm": 3, "goal": "3 eser kaçır",
}
const JOBS: Array[Dictionary] = [
	{"id": "kule", "text": "Başına 5 eser yığ", "need": 5, "most": true, "did": "En yüksek kule", "how": [["fare", "5 esere art arda değ"], ["bak", "Yığın büyüdükçe yavaşlarsın"]]},
	{"id": "kacir", "text": "15 eser kaçır", "need": 15, "did": "Kaçırılan eser", "how": [["fare", "Eserleri topla"], ["fare", "Işığı yanan kapıya koş"]]},
	{"id": "sonan", "text": "2 kez SON ANDA heykel ol", "need": 2, "did": "Son anda duruş", "how": [["bak", "Bekçi burnuna kadar gelsin"], ["tut", "O an basılı tut, çarpar geçer"]]},
	{"id": "carp", "text": "15 bekçi devir", "need": 15, "did": "Devrilen bekçi", "how": [["tut", "Heykel ol, bekçiler çarpışsın"], ["sag", "Ya da eser fırlat"]]},
	{"id": "karisim", "text": "3 ayrı karışım yap", "need": 3, "most": true, "did": "Ayrı karışım", "how": [["fare", "İki AYRI renk eseri üst üste al"], ["bak", "Yan yana duran ikili iş görür"]]},
	{"id": "bas", "text": "Baş eseri kaçır", "need": 1, "sec": 80, "did": "Kaçan baş eser", "how": [["tut", "Camın önünde dur, bekçi cama çarpsın"], ["sag", "Eser fırlat"], ["fare", "Kırılınca al, kaç"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "BEDAVA MÜZE GECESİ", "text": "Kapılar açıldı, herkes içeride, eserler yağıyor! Yığ, don, kaçır.", "wait": "GÖSTERİ BİTSİN, KAPILAR AÇILACAK"}
const PEEK := {"sheet": "mz_bekci", "frame": 0, "frames": 2, "line": "Orada biri mi var? Yok, heykelmiş."}

const BOARD: Array[Dictionary] = [
	{"id": "ucret", "name": "BİLET GİŞESİ", "text": "Her eser ve her hayran daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "mz_eser", "frame": 0},
	{"id": "cep", "name": "DERİN CEP", "text": "Kuleye bir eser daha sığar.", "cost": 10.0, "grow": 1.75, "most": 7, "value": 1.0, "unit": "+", "base": 5.0, "sheet": "mz_sey", "frame": 10},
	{"id": "hiz", "name": "SESSİZ PATİK", "text": "Hırsız daha hızlı koşar.", "cost": 9.0, "grow": 1.6, "most": 5, "value": 0.07, "unit": "x", "sheet": "mz_hirsiz", "frame": 1},
	{"id": "poz", "name": "DONUK SURAT", "text": "Heykele bakanlar uzaktan gelir, çok öder.", "cost": 8.0, "grow": 1.6, "most": 6, "value": 0.25, "unit": "x", "sheet": "mz_hirsiz", "frame": 4},
	{"id": "depo", "name": "DEPO KAPISI", "text": "Boş yere yeni eser daha çabuk gelir.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.25, "unit": "x", "sheet": "mz_sey", "frame": 0},
	{"id": "bekci", "name": "KADROLU BEKÇİ", "text": "Müzeye bir bekçi daha gelir. Çarpışacak biri lazım.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 1.0, "unit": "+", "base": 4.0, "sheet": "mz_bekci", "frame": 0},
	{"id": "cila", "name": "CİLALI PARKE", "text": "Bekçiler daha çok kayar, devrilen çok öder.", "cost": 11.0, "grow": 1.62, "most": 6, "value": 0.25, "unit": "x", "sheet": "mz_bekci", "frame": 5},
	{"id": "rehber", "name": "SESLİ REHBER", "text": "Cinsler çabuk büyür, sergidekiler sık çalışır.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "mz_bekci", "frame": 7},
	{"id": "vantuz", "kind": "u", "name": "VANTUZLU PALTO", "text": "Yakındaki eserler kendiliğinden kuleye uçar.", "bad": "Kule çabuk dolar, seçemezsin.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 20.0, "value": 1.0, "unit": "+", "sheet": "mz_sey", "frame": 5},
	{"id": "teker", "kind": "u", "name": "TEKERLEKLİ KAİDE", "text": "Heykelken de fareye doğru kayarsın, çarptığın devrilir.", "bad": "Olduğun yerde duramazsın.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 50.0, "value": 1.0, "unit": "+", "sheet": "mz_hirsiz", "frame": 5},
	{"id": "sahte", "kind": "u", "name": "ALÇI KOPYA", "text": "Koşmaya başlayınca yerinde kopyan kalır, herkes ona bakar.", "bad": "Kopya yarı öder.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 85.0, "value": 1.0, "unit": "+", "sheet": "mz_hirsiz", "frame": 6},
	{"id": "el", "kind": "u", "name": "KLEPTOMAN KOL", "text": "Üçüncü bir kol uzanır, uzaktaki eseri kendi çalar.", "bad": "Kule doluysa çaldığını yere atar.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 125.0, "value": 1.0, "unit": "+", "sheet": "mz_sey", "frame": 4},
	{"id": "gardirop", "kind": "u", "name": "BEKÇİ DE ESER", "text": "Yerde yatan bekçiye değince onu da kuleye takarsın.", "bad": "Horlar, ötekiler uzaktan duyar.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 170.0, "value": 1.0, "unit": "+", "sheet": "mz_bekci", "frame": 6},
	{"id": "alarm", "kind": "u", "name": "ALARM TAKILDI", "text": "Alarm hiç susmaz: bütün bekçiler hep peşinde, hep çarpışır.", "bad": "Hiç kimse seni kaçırmaz.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 220.0, "value": 1.0, "unit": "+", "sheet": "mz_sey", "frame": 2},
]

const THINGS: Array[Dictionary] = [
	{"id": "sonan", "name": "SON ANDA", "text": "Bekçi yemin etti: burada biri koşuyordu.", "rare": 1, "sheet": "mz_sey", "frame": 7},
	{"id": "yakala", "name": "GERİ KOYDU", "text": "Bekçi eseri aldı, ters astı. Kimse fark etmedi.", "rare": 0, "sheet": "mz_bekci", "frame": 2},
	{"id": "tasbekci", "name": "TAŞ BEKÇİ", "text": "Altına künye yazdılar: Mesai, mermer.", "rare": 2, "sheet": "mz_bekci", "frame": 6},
	{"id": "yigin", "name": "BEŞ BEKÇİ BİR ARADA", "text": "Çağdaş sanat. Adı: Fren Yok.", "rare": 2, "sheet": "mz_bekci", "frame": 5},
	{"id": "kule", "name": "DENGE ESERİ", "text": "Yedi parça üst üste. Sanatçı kaçtı.", "rare": 2, "sheet": "mz_sey", "frame": 10},
	{"id": "bas", "name": "BAŞ ESER GİTTİ", "text": "Yerine bir muz bantladılar. Daha çok beğenildi.", "rare": 3, "sheet": "mz_eser", "frame": 18},
	{"id": "rakip", "name": "HIRSIZI SOYDUN", "text": "Polis çağıracaktı, vazgeçti.", "rare": 2, "sheet": "mz_bekci", "frame": 13},
	{"id": "supurge", "name": "SÜPÜRGE KUSTU", "text": "İçinden altı eser, bir çorap çıktı.", "rare": 2, "sheet": "mz_bekci", "frame": 14},
	{"id": "lazer", "name": "LAZER GÖRMEDİ", "text": "Heykelsen lazer de saygı duyuyor.", "rare": 1, "sheet": "mz_sey", "frame": 2},
	{"id": "tokmak", "name": "SATTIM", "text": "Seni kendi müzene sattılar.", "rare": 3, "sheet": "mz_sey", "frame": 11},
	{"id": "bekcili", "name": "BEKÇİLİ TABLO", "text": "Resimdeki bekçi dün müzedeydi. Hâlâ mesaide sayılıyor.", "rare": 3, "sheet": "mz_bekci", "frame": 4},
	{"id": "okul", "name": "OKUL GEZİSİ", "text": "Öğretmen sayıyor. Hep bir eksik.", "rare": 1, "sheet": "mz_bekci", "frame": 12},
]
const DEX: Array[Dictionary] = THINGS + Depo.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "ESER SEKER", "text": "Fırlattığın eser durmaz, bekçiden bekçiye seker."},
	"buyume": {"name": "KULEDE ŞİŞER", "text": "Kulede bekleyen eser şişer, yarı fazla öder."},
	"tekrar": {"name": "GÖSTERİ TEKRARI", "text": "Heykel karışımı biraz sonra bir daha patlar."},
	"bulasma": {"name": "PANİK BULAŞIR", "text": "Devrilen bekçi yanındakini de devirir."},
	"kavga": {"name": "SUÇ SENDE", "text": "Çarpışan bekçiler birbirine girer, üç kat öder."},
	"miknatis": {"name": "MÜZE MIKNATISI", "text": "Yerdeki eserler sana doğru kayar."},
	"yercekimsiz": {"name": "HAVADA ASILI", "text": "Devrilen bekçi uzun uzun süzülür, daha çok bekçiye çarpar."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "kalip", "a": "sahte", "b": "poz", "name": "ALÇI TUTMADI", "text": "Kopya kırılırken çevresini devirir."},
	{"id": "cekmece", "a": "el", "b": "cep", "name": "İKİ PARMAKTA İKİ ESER", "text": "Kleptoman kol her seferinde iki eser getirir."},
	{"id": "giyim", "a": "gardirop", "b": "bekci", "name": "ÜNİFORMA KOLEKSİYONU", "text": "Taktığın bekçi üç eser kadar öder."},
	{"id": "vakum", "a": "vantuz", "b": "hiz", "name": "KOŞAN SÜPÜRGE", "text": "Palto iki kat uzaktan çeker."},
	{"id": "siren", "a": "alarm", "b": "cila", "name": "SİRENDE BUZ PATENİ", "text": "Devrilen bekçi iki kat öder."},
	{"id": "kaykay", "a": "teker", "b": "rehber", "name": "GEZİCİ SERGİ", "text": "Heykelken de eser çalarsın."},
	{"id": "ring", "a": "cila", "b": "gures:guc", "name": "RİNGDEN GELEN BEKÇİ", "text": "Devrilen bekçi iki kat uzağa uçar."},
]

const BAKI: Dictionary = {
	"istif": {"need": "cep", "name": "TOPTAN HIRSIZLIK", "text": "Altı ve üstü eser birden kaçarsa dörtte bir fazla öder."},
	"hinc": {"need": "ucret", "name": "GERİ ALACAĞIM", "text": "Yakalanırsan sıradaki kaçırış iki kat öder."},
	"uyku": {"need": "rehber", "name": "UYURGEZER HIRSIZ", "text": "Fareyi üç saniye bırakırsan eser kendi gelir."},
	"kibir": {"need": "hiz", "name": "DONMADAN KAÇTI", "text": "Hiç heykel olmadan kaçırdığın üçte bir fazla öder."},
	"obur": {"need": "cila", "name": "YİRMİNCİ BEKÇİ", "text": "Devrilen her yirminci bekçi on kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "okul", "name": "OKUL GEZİSİ", "text": "Sekiz çocuk girdi, hepsi seni gösteriyor", "time": 14.0, "tint": "ffe07a"},
	{"id": "isik", "name": "IŞIKLAR KESİLDİ", "text": "Bekçi yalnız fenerinin ucunu görüyor", "time": 13.0, "tint": "8f9cff"},
	{"id": "boya", "name": "YERLER CİLALANDI", "text": "Kimse duramıyor, sen de", "time": 13.0, "tint": "ffd0a0"},
	{"id": "lazer", "name": "LAZER PROVASI", "text": "Işık gelince don, bekçiler çarpılsın", "time": 13.0, "tint": "ff7a8a"},
	{"id": "supurge", "name": "SÜPÜRGE KAÇTI", "text": "Eser yutuyor. Üstüne bekçi devir, kussun", "time": 16.0, "tint": "b8c4ff"},
	{"id": "rakip", "name": "RAKİP HIRSIZ", "text": "O da çalıyor. Değ, hepsini al", "time": 14.0, "tint": "c88fff"},
	{"id": "canli", "name": "ESERLER YÜRÜYOR", "text": "Duvardan inip geziyorlar, topla", "time": 13.0, "tint": "8fe0a8"},
	{"id": "acik", "name": "AÇIK ARTIRMA", "text": "Heykel ol, dur: fiyatın gittikçe artıyor", "time": 13.0, "tint": "ffd95a"},
	{"id": "turist", "name": "TURİST KAFİLESİ", "text": "Flaş çakarken HEYKEL ol: bekçiler kör olur, poz primi öder", "time": 13.0, "tint": "fff1a8"},
]

const PAY := 0.12
const WALL := 164.0
const LOW := 338.0
const HALLS: Array[String] = ["KLASİK SALON", "MODERN SALON", "KEMİK SALONU", "ÇATI DEPOSU"]
const BIGS: Array[String] = ["ALTI DİŞLİ DİNOZOR", "DEV ALTI PARMAK", "DEV BEBEK", "ALTIN ÖRDEK"]
const STALLS: Array[Vector2] = [Vector2(112, 218), Vector2(212, 296), Vector2(428, 296), Vector2(528, 218), Vector2(320, 188)]
const BIG_AT := Vector2(320, 244)
## Üst şeritteki sergi kartları ve sergidekilerin salondaki yerleri.
const SEATS: Array[Vector2] = [Vector2(276, 46), Vector2(320, 46), Vector2(364, 46)]
const HOMES: Array[Vector2] = [Vector2(60, 322), Vector2(580, 322), Vector2(320, 330)]

var depo := Depo.new()
var art := Cizim.new()
var tablo := Tablo.new()
## POZ ZİNCİRİ: 5 sn içinde art arda SON ANDA.
var sonan_chain := 0
var sonan_left := 0.0
## TURİST KAFİLESİ: son flaşın sönüşü ve sıradakine kalan süre.
var flash_t := 0.0
var _turist_t := 0.0
## Hırsız: at ayağın yeridir.
var me := {"at": Vector2(320, 300), "vel": Vector2.ZERO, "stone": 0.0, "dizzy": 0.0, "safe": 0.0, "pose": 4, "gait": 0.0, "flip": false, "slide": Vector2.ZERO, "slid": 0.0, "sway": 0.0}
var frozen := false
## Başındaki kule, alttan üste: {t, v (çeşit), gold, big (-1 ya da baş eser), man (takılmış bekçi), fired, held}
var worn: Array[Dictionary] = []
## Duvar ve kaide: {home, wall, art, wait}
var slots: Array[Dictionary] = []
## Yerdeki ve havadaki eserler: {art, at, vel, z, up, age, shot, walk}
var loose: Array[Dictionary] = []
## Bekçiler ve ziyaretçiler: {uid, kind, at, vel, z, up, face, state: 0 gezer, 1 kovalar, 2 hayran, 3 devrildi, 4 taş, 5 kayar; ...}
var men: Array[Dictionary] = []
var acts: Array[Dictionary] = []
var trail: Array[Dictionary] = []
var copies: Array[Dictionary] = []
var big: Dictionary = {}
var robot: Dictionary = {}
var door := 1
var alarm := 0.0
var finale: Dictionary = {}
var card := -1
var beams: Array[float] = [160.0, 480.0]
var price := 0.0

var _uid := 0
var _open := 0
var _idle := 0.0
var _old_aim := Vector2.ZERO
var _spawn := 0.0
var _falls := 0
var _to_big := 8
var _revenge := false
var _clean := true
var _alone := true
var _tick := 0.0
var _throw_wait := 0.0
var _pose_wait := 0.0
var _trail_wait := 0.0
var _arm := 2.0
var _heap := 0
var _heap_left := 0.0
var _auto: Array[float] = [3.0, 5.0, 7.0]
var _event := {}
var _event_left := 0.0
var _event_next := 20.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	art.brush.k = self
	tablo.k = self
	tablo.next *= rush() / 0.6
	if not depo.unpack(game.progress.sergi):
		depo = Depo.new()
	depo.mature(self)
	_event_next *= rush()
	_open = depo.opened()
	for i in 7:
		slots.append({"home": Vector2(66 + i * 84.6, 96), "wall": true, "art": _art(0), "wait": 0.0})
	for at in STALLS:
		slots.append({"home": at, "wall": false, "art": _art(-1), "wait": 0.0})
	for i in 3:
		_man("bekci", Vector2(130 + i * 190, 214 + i % 2 * 60))
	for i in 4:
		_man("ziyaretci", Vector2(80 + i * 160, 200 + i * 30))
	if depo.runs == 0:
		for man in men:
			man.calm = 4.0


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


func _keep() -> void:
	game.progress.sergi = depo.pack()


func _learn(t: int, amount: int) -> void:
	depo.gain(self, t, amount)


# ---------------------------------------------------------------- sayılar

func theme() -> int:
	return depo.wins % 4


func room_for() -> float:
	return 5.0 + up("cep") + (4.0 if wild() else 0.0)


## Vazo yarım yer tutar, evrimleşince hiç tutmaz; baş eser ve tablodan çıkan çizim yer tutmaz.
func weight(piece: Dictionary) -> float:
	if int(piece.big) >= 0 or piece.has("ink") and not piece.has("guards"):
		return 0.0
	if int(piece.t) == 2:
		return 0.0 if depo.evolved[2] else 0.5
	return 1.0


func load_now() -> float:
	var sum := 0.0
	for piece in worn:
		sum += weight(piece)
	return sum


## En çok 18 parça: bedava vazolar da sonsuz yığılmaz.
func full() -> bool:
	return load_now() >= room_for() - 0.4 or worn.size() >= 18


func speed_now() -> float:
	var pace := 188.0 * (1.0 + up("hiz")) * clampf(swift(), 0.8, 1.3)
	pace *= 1.0 - 0.012 * worn.size()
	return pace * (0.84 if has_big() else 1.0)


func has_big() -> bool:
	return worn.any(func(piece: Dictionary) -> bool: return int(piece.big) >= 0)


func slippery() -> bool:
	return _is("boya")


func value_of(piece: Dictionary) -> float:
	if int(piece.big) >= 0:
		return 16.0
	var worth := 1.0
	if piece.man:
		worth = 3.0 if combo("giyim") else 1.3
	if piece.gold:
		worth *= 4.0
	# Tablodan çıkan çizim; içinde bekçi kalan tablo.
	if piece.has("ink"):
		worth *= 1.6 + 0.4 * int(piece.get("guards", 0))
	if depo.evolved[piece.t]:
		worth *= 2.0 if int(piece.t) == 3 else 1.4
	if rule("buyume"):
		worth *= 1.0 + 0.5 * clampf(float(piece.held) / 6.0, 0.0, 1.0)
	return worth


func _want() -> int:
	return 4 + int(up("bekci")) + (4 if wild() else 0)


## Kulenin en üstündeki iki eser ne eder? -1: henüz yok ya da patladı.
func ready_pair() -> int:
	if worn.size() < 2 or worn.back().fired or int(worn.back().big) >= 0 or int(worn[worn.size() - 2].big) >= 0:
		return -1
	return Depo.pair(worn[worn.size() - 2].t, worn.back().t)


# ---------------------------------------------------------------- eserler

## t -1: kaideye konacak bir cins.
func _art(t: int) -> Dictionary:
	if t < 0:
		t = 0 if _open == 1 else randi_range(1, _open - 1)
	return {"t": t, "v": randi() % 3, "gold": randf() < 0.02 * luck(), "big": -1, "man": false, "fired": false, "held": 0.0}


func _big_art(n: int) -> Dictionary:
	return _art(1).merged({"big": n, "gold": false}, true)


func _drop(piece: Dictionary, at: Vector2, vel := Vector2.ZERO, extra := {}) -> Dictionary:
	piece.fired = false
	var item := {"art": piece, "at": at, "vel": vel, "z": 4.0, "up": 130.0, "age": 0.0, "shot": false, "walk": false, "hops": 0}
	item.merge(extra, true)
	loose.append(item)
	return item


func _take(piece: Dictionary, from: Vector2) -> void:
	piece.held = 0.0
	piece.fired = false
	# Baş eser hep en altta durur: yakalanınca ilk o gitmez.
	if int(piece.big) >= 0:
		worn.push_front(piece)
		alarm = 7.0
		shout("BAŞ ESER SENDE, KAPIYA KOŞ!", RetroUI.ACCENT_RED)
		play("cakis_uyari", 0.8)
	else:
		worn.append(piece)
		if int(piece.get("guards", 0)) > 0:
			note("bekcili", from)
		if not piece.man:
			_learn(piece.t, 2)
	job("kule", float(worn.size()))
	if worn.size() >= 7:
		note("kule", from)
	_earn(from, 0.15)
	play("al", 0.85 + 0.06 * minf(9.0, worn.size()), 40, -2.0)
	me.sway = 1.0
	if not quiet:
		fx.burst(from, Depo.TINT[piece.t], 5, 100.0)
		if full():
			_say(me.at - Vector2(0, 60), "KULE DOLU, KAPIYA!", RetroUI.ACCENT_AMBER)


## Kamyonete giden eser: sayılır ve öder.
func _gone(piece: Dictionary, at: Vector2, weak := 1.0) -> void:
	var worth := value_of(piece) * weak
	_earn(at, worth * 1.6, worth > 3.0)
	job("kacir")
	feat()
	depo.runs += 1
	_opened_new()
	if int(piece.big) >= 0:
		_famous(at)
		return
	_to_big -= 1
	if not piece.man:
		_learn(piece.t, 2 + int(up("rehber") * 0.5 + randf() * 0.5))


func door_at() -> Vector2:
	return Vector2(20.0 if door == 0 else 620.0, 250.0)


func _deliver() -> void:
	var n := worn.size()
	var bonus := 1.0 + 0.12 * (n - 1)
	if n >= 6 and baki("istif"):
		bonus *= 1.25
	if _clean and baki("kibir"):
		bonus *= 1.33
	if _revenge and baki("hinc"):
		bonus *= 2.0
	_revenge = false
	_clean = true
	for i in n:
		acts.append({"kind": 80, "at": me.at - Vector2(0, 44 + i * 13), "to": door_at() - Vector2(0, 24), "t": -0.05 * (n - 1 - i), "life": 0.42, "art": worn[i], "weak": bonus})
	worn.clear()
	door = 1 - door
	play("firlat", 0.9)
	play("para", 1.0)
	jolt(1.0 + minf(5.0, n), 0.15)
	if not quiet:
		_say(door_at_old() - Vector2(0, 40), "%d ESER KAÇTI" % n, RetroUI.ACCENT_GREEN, 12 + mini(8, n))
		art.joy = maxf(art.joy, 0.3 * n)


func door_at_old() -> Vector2:
	return Vector2(110.0 if door == 1 else 530.0, 250.0)


func _step_arts(delta: float) -> void:
	var palto := 0.0
	if has_up("vantuz"):
		palto = 62.0 * (2.0 if combo("vakum") else 1.0) * minf(1.4, reach())
	for slot in slots:
		if slot.art.is_empty():
			slot.wait = float(slot.wait) - delta * (1.0 + up("depo")) * (3.0 if wild() else 1.0)
			if float(slot.wait) <= 0.0:
				slot.art = _art(0 if slot.wall else -1)
				slot.wait = 0.0
			continue
		slot.wait = float(slot.wait) + delta
		if float(slot.wait) < 0.35 or not _can_steal() or is_same(slot, tablo.gate):
			continue
		var home: Vector2 = slot.home
		var near: bool
		if slot.wall:
			near = absf(home.x - me.at.x) < 25.0 + palto * 0.7 and me.at.y < 204.0 + palto
		else:
			near = home.distance_to(me.at) < 31.0 + palto
		if near:
			var piece: Dictionary = slot.art
			_empty(slot)
			_take(piece, home)
	for item in loose:
		item.age = float(item.age) + delta
		var piece: Dictionary = item.art
		if float(item.z) > 0.0 or float(item.up) > 0.0:
			item.up = float(item.up) - 620.0 * delta
			item.z = float(item.z) + float(item.up) * delta
			if float(item.z) <= 0.0:
				item.z = 0.0
				item.hops = int(item.hops) + 1
				var many := 5 if rule("yuvarla") else (3 if int(piece.t) == 2 else 1)
				item.up = 150.0 if item.shot and int(item.hops) < many else 0.0
				item.vel *= 0.8 if item.shot else 0.4
				if item.shot and float(item.up) <= 0.0:
					_lure(item.at)
					item.shot = false
		elif item.walk:
			if randf() < delta * 1.5:
				item.vel = Vector2.from_angle(randf() * TAU) * 60.0
		else:
			item.vel *= exp(-6.0 * delta)
		item.at += item.vel * delta
		if item.at.x < 24.0 or item.at.x > 616.0:
			item.vel.x = absf(item.vel.x) * (1.0 if item.at.x < 24.0 else -1.0)
		if item.at.y < WALL + 6.0 or item.at.y > LOW:
			item.vel.y = absf(item.vel.y) * (1.0 if item.at.y < WALL + 6.0 else -1.0)
		item.at = item.at.clamp(Vector2(22, WALL + 4), Vector2(618, LOW))
		if item.shot:
			for man in men:
				if int(man.state) != 3 and man.kind != "rakip" and man.at.distance_to(item.at) < 24.0:
					knock(man, item.vel * 0.8, 0.5)
					item.vel *= 0.92
			if _hit_big(item.at, 2.0):
				item.vel *= -0.6
			_hit_robot(item.at)
		elif rule("miknatis") and item.at.distance_to(me.at) < 190.0:
			item.at = item.at.move_toward(me.at, 95.0 * delta)
		if not item.shot and float(item.age) > 0.3 and item.at.distance_to(me.at) < 28.0 + palto and (_can_steal() or int(piece.big) >= 0 and not frozen and float(me.dizzy) <= 0.0):
			item.gone = true
			_take(piece, item.at)
		elif float(item.age) > 11.0 and int(piece.big) < 0 and not item.walk:
			item.gone = true
	loose = loose.filter(func(item: Dictionary) -> bool: return not item.has("gone"))


func _empty(slot: Dictionary) -> void:
	slot.art = {}
	slot.wait = randf_range(3.2, 5.2)


func _can_steal() -> bool:
	return float(me.dizzy) <= 0.0 and not full() and (not frozen or float(me.slid) > 0.0 or combo("kaykay"))


## Düşen eserin sesine bakarlar.
func _lure(at: Vector2) -> void:
	for man in men:
		if man.kind == "bekci" and int(man.state) < 2 and man.at.distance_to(at) < 170.0:
			man.state = 0
			man.goal = at
			man.think = 1.8
			man.calm = 1.3


# ---------------------------------------------------------------- bekçiler ve ziyaretçiler

func _man(kind: String, at: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var man := {"uid": _uid, "kind": kind, "look": randi() % 3, "at": at, "vel": Vector2.ZERO, "z": 0.0, "up": 0.0, "face": randf() * TAU, "state": 0, "wait": 0.0, "goal": at, "think": randf(), "calm": 0.0, "seen": 0.0, "hurt": 0.0, "pace": 0.0, "turn": 0.0, "age": 0.0}
	man.merge(extra, true)
	men.append(man)
	return man


func _enter(kind: String, extra := {}) -> Dictionary:
	var side := randi() % 2
	return _man(kind, Vector2(-14.0 if side == 0 else 654.0, randf_range(200, 320)), extra)


## Bekçi hırsızı görüyor mu? Duran heykeli kimse görmez.
func sees(man: Dictionary) -> bool:
	if frozen or worn.is_empty() or float(man.calm) > 0.0:
		return false
	var gap: Vector2 = me.at - man.at
	if alarm > 0.0:
		return true
	var far := sight() * (1.5 if worn.any(func(piece: Dictionary) -> bool: return piece.man) else 1.0)
	return gap.length() < 40.0 or gap.length() < far and absf(angle_difference(gap.angle(), float(man.face))) < 0.62


func sight() -> float:
	return 80.0 if _is("isik") else 138.0


## Devrilir: her çarpma buradan geçer.
func knock(man: Dictionary, push: Vector2, worth := 0.3, spread := true) -> void:
	if man.has("gone") or float(man.hurt) > 0.0 or int(man.state) == 4:
		return
	man.hurt = 0.4
	man.state = 3
	man.wait = 1.5
	man.up = 150.0 * (1.5 if rule("yercekimsiz") else 1.0)
	man.z = maxf(1.0, float(man.z))
	man.vel = (push * (1.7 if combo("ring") else 1.0)).limit_length(520.0)
	_falls += 1
	_heap += 1
	_heap_left = 0.8
	if _heap >= 5:
		note("yigin", man.at)
	if man.kind == "bekci":
		job("carp")
	score()
	worth *= 1.0 + up("cila")
	if combo("siren") and alarm > 0.0:
		worth *= 2.0
	if rule("kavga") and _heap > 1:
		worth *= 3.0
	if baki("obur") and _falls % 20 == 0:
		worth *= 10.0
	_earn(man.at, worth)
	play("tokat", randf_range(0.8, 1.2), 60, -3.0)
	if not quiet:
		fx.dust(man.at, 0.0, 3)
	if rule("bulasma") and spread:
		for other in men:
			if other != man and int(other.state) != 3 and other.at.distance_to(man.at) < 46.0:
				knock(other, push * 0.6, worth * 0.4, false)


func _step_men(delta: float) -> void:
	var gravity := 260.0 if rule("yercekimsiz") else 520.0
	for man in men:
		man.age = float(man.age) + delta
		man.hurt = maxf(0.0, float(man.hurt) - delta)
		man.calm = maxf(0.0, float(man.calm) - delta)
		match int(man.state):
			0: _roam(man, delta)
			1: _chase(man, delta)
			2: _admire(man, delta)
			3:
				if float(man.z) > 0.0 or float(man.up) > 0.0:
					man.up = float(man.up) - gravity * delta
					man.z = maxf(0.0, float(man.z) + float(man.up) * delta)
					man.turn = float(man.turn) + 9.0 * delta * signf(man.vel.x + 0.01)
					if float(man.z) <= 0.0:
						man.up = 0.0
						man.turn = 0.0
					# Havadaki bekçi önüne geleni devirir.
					if man.vel.length() > 130.0:
						for other in men:
							if other != man and int(other.state) != 3 and other.at.distance_to(man.at) < 20.0:
								knock(other, man.vel * 0.75, 0.3)
				else:
					man.vel *= exp(-(1.5 if slippery() else 5.0) * delta)
					man.wait = float(man.wait) - delta
					if float(man.wait) <= 0.0:
						man.state = 0
						man.think = 0.0
						man.calm = 0.5
				man.at += man.vel * delta
				if man.vel.length() > 90.0:
					if _hit_big(man.at, 1.0):
						man.vel *= -0.5
					_hit_robot(man.at)
				_fence(man)
			4:
				man.wait = float(man.wait) - delta
				if float(man.wait) <= 0.0:
					man.state = 0
					man.calm = 1.0
			5: _skid(man, delta)
	for man in men:
		if int(man.state) == 1 or int(man.state) == 5:
			_crash(man)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	_spawn -= delta
	if _spawn <= 0.0:
		_spawn = 0.5
		if _count_of("bekci") < _want():
			_enter("bekci")
		if _count_of("ziyaretci") < (10 if wild() else 4):
			_enter("ziyaretci")


func _count_of(kind: String) -> int:
	return men.filter(func(man: Dictionary) -> bool: return man.kind == kind).size()


func _fence(man: Dictionary) -> void:
	var hard: bool = int(man.state) == 3
	if man.at.x < 26.0 and man.vel.x < 0.0 or man.at.x > 614.0 and man.vel.x > 0.0:
		man.vel.x *= -0.7 if hard else 0.0
	if man.at.y < WALL + 6.0 and man.vel.y < 0.0 or man.at.y > LOW and man.vel.y > 0.0:
		man.vel.y *= -0.7 if hard else 0.0
	man.at.y = clampf(man.at.y, WALL + 5.0, LOW + 1.0)
	if float(man.age) > 1.5 or hard:
		man.at.x = clampf(man.at.x, 24.0, 616.0)


func _walk(man: Dictionary, goal: Vector2, pace: float, grip: float, delta: float) -> void:
	var gap: Vector2 = goal - man.at
	var wish := gap.normalized() * pace if gap.length() > 6.0 else Vector2.ZERO
	man.vel = (man.vel as Vector2).lerp(wish, 1.0 - exp(-grip * delta))
	man.at += man.vel * delta
	man.turn = 0.0
	if man.vel.length() > 12.0:
		man.face = lerp_angle(float(man.face), man.vel.angle(), 1.0 - exp(-8.0 * delta))
	_fence(man)


func _roam(man: Dictionary, delta: float) -> void:
	man.think = float(man.think) - delta
	if float(man.think) <= 0.0:
		man.think = randf_range(1.4, 3.2)
		man.goal = Vector2(randf_range(50, 590), randf_range(180, 326))
	var pace := 46.0
	match str(man.kind):
		"cocuk":
			man.goal = me.at + Vector2.from_angle(float(man.uid) * 2.4) * 44.0
			pace = 112.0
		"rakip":
			pace = 150.0
		"ziyaretci":
			pace = 150.0 if float(man.calm) > 0.0 else 34.0
		_:
			if float(man.calm) > 0.0:
				pace = 90.0
	_walk(man, man.goal, pace, 2.0 if slippery() else 7.0, delta)
	if man.kind == "bekci":
		if sees(man):
			man.seen = float(man.seen) + delta
			if float(man.seen) > 0.22:
				man.state = 1
				man.pace = 128.0
				man.wait = 7.0
				play("ofke", 1.1, 220, -6.0)
		else:
			man.seen = 0.0
	if frozen and man.kind != "rakip" and float(man.calm) <= 0.0 and man.at.distance_to(me.at) < pull() and price >= 0.0 and float(me.stone) < 3.0:
		man.state = 2


## Heykelin çektiği uzaklık.
func pull() -> float:
	return 130.0 * (1.0 + 0.5 * up("poz")) * (1.6 if _is("acik") else 1.0)


func _chase(man: Dictionary, delta: float) -> void:
	man.wait = float(man.wait) - delta
	if frozen:
		man.state = 5
		man.wait = 0.8 + 0.5 * up("cila")
		return
	if worn.is_empty() or float(man.wait) <= 0.0 and alarm <= 0.0:
		man.state = 0
		man.calm = 0.8
		return
	man.pace = minf(214.0, float(man.pace) + 22.0 * delta)
	_walk(man, me.at, man.pace, 1.4 if slippery() else 3.6 - minf(1.6, up("cila")), delta)
	if man.at.distance_to(me.at) < 20.0 and float(me.safe) <= 0.0:
		_caught(man)


## Hedefini yitirdi, duramıyor.
func _skid(man: Dictionary, delta: float) -> void:
	man.wait = float(man.wait) - delta
	man.vel *= exp(-(0.9 if slippery() else 1.7) * delta)
	man.at += man.vel * delta
	_fence(man)
	if float(man.wait) <= 0.0 or man.vel.length() < 34.0:
		man.state = 2 if frozen else 0
		man.think = 0.0


## Koşan ya da kayan bekçi neye çarptı?
func _crash(man: Dictionary) -> void:
	var fast: float = man.vel.length()
	if fast < 70.0 or int(man.state) == 3:
		return
	for i in range(trail.size() - 1, -1, -1):
		if man.at.distance_to(trail[i].at) < 15.0:
			trail.remove_at(i)
			knock(man, man.vel * 1.3, 0.35)
			return
	if fast > 100.0 and _hit_big(man.at, 1.0):
		knock(man, (man.at - BIG_AT).normalized() * 210.0, 0.4)
		return
	if frozen and man.at.distance_to(me.at) < 23.0:
		var bust := worn.filter(func(piece: Dictionary) -> bool: return int(piece.t) == 1).size()
		knock(man, (man.at - me.at).normalized() * (210.0 + 60.0 * minf(4.0, bust)), 0.45)
		me.sway = 1.0
		return
	for other in men:
		if other == man or other.has("gone") or int(other.state) == 3 or other.at.distance_to(man.at) > 17.0:
			continue
		if (other.vel - man.vel).length() > 62.0:
			var way: Vector2 = (other.at - man.at).normalized()
			knock(other, way * 190.0 + man.vel * 0.4, 0.4)
			knock(man, -way * 150.0 + man.vel * 0.2, 0.4)
			return


func _admire(man: Dictionary, delta: float) -> void:
	var spot := Vector2.INF
	if frozen:
		spot = me.at
	else:
		for copy in copies:
			if man.at.distance_to(copy.at) < 170.0:
				spot = copy.at
	if spot == Vector2.INF or frozen and _bored() and (int(man.uid) + int(clock * 2.0)) % 4 == 0:
		man.state = 0
		man.think = 0.0
		man.calm = 1.4
		return
	var from: Vector2 = man.at - spot
	var ring := 40.0 + float(int(man.uid) % 3) * 13.0
	_walk(man, spot + from.normalized() * ring, 84.0, 5.0, delta)
	man.face = (-from).angle()


func _bored() -> bool:
	return float(me.stone) > 3.6 and not _is("acik") and not wild()


## Dört ondalıkta bir: bakan herkes bilet öder.
func _tickets(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.4
	var fans := men.filter(func(man: Dictionary) -> bool: return int(man.state) == 2)
	if fans.is_empty():
		return
	var sum := 0.0
	for piece in worn:
		sum += minf(3.0, value_of(piece)) * (1.5 if int(piece.t) == 0 else 1.0)
	var interest := clampf(1.15 - float(me.stone) * 0.28, 0.1, 1.0)
	if _is("acik"):
		interest = 1.0 + float(me.stone) * 0.5
		if float(me.stone) > 3.4 and price < 1.0:
			price = 1.0
			note("tokmak", me.at)
			_say(me.at - Vector2(0, 70), "SATTIM!", RetroUI.ACCENT_AMBER, 18)
			play("cakis_uyari", 1.4)
			_earn(me.at, 6.0, true)
	if not frozen:
		interest = 0.5
	var each := 0.12 * (1.0 + 0.3 * sum) * (1.0 + up("poz")) * interest
	_earn(fans[0].at, each * fans.size())
	play("para", randf_range(0.9, 1.3), 120, -9.0)
	if not quiet:
		for man: Dictionary in fans:
			if randf() < 0.5:
				acts.append({"kind": 95, "at": man.at - Vector2(0, 46), "t": 0.0, "life": 0.7})


func _caught(man: Dictionary) -> void:
	me.safe = 1.5
	me.dizzy = 0.45
	me.vel = (me.at - man.at).normalized() * 180.0
	man.state = 0
	man.calm = 1.6
	_revenge = true
	play("vur", 0.8)
	jolt(4.0, 0.2)
	note("yakala", me.at)
	game.vardiya.hurt()
	var piece: Dictionary = worn.pop_back()
	if int(piece.big) >= 0:
		_drop(piece, me.at, (BIG_AT - me.at) * 0.9)
		_say(me.at - Vector2(0, 50), "BAŞ ESER DÜŞTÜ!", RetroUI.ACCENT_RED, 13)
		return
	_say(me.at - Vector2(0, 50), "BİRİNİ GERİ ALDI", RetroUI.ACCENT_RED)
	for slot in slots:
		if slot.art.is_empty() and bool(slot.wall) == (int(piece.t) == 0):
			slot.wait = 0.5
			acts.append({"kind": 81, "at": me.at - Vector2(0, 50), "to": slot.home, "t": 0.0, "life": 0.5, "art": piece})
			return


# ---------------------------------------------------------------- hırsız

func _hand(delta: float) -> void:
	_throw_wait = maxf(0.0, _throw_wait - delta)
	_pose_wait = maxf(0.0, _pose_wait - delta)
	me.dizzy = maxf(0.0, float(me.dizzy) - delta)
	me.safe = maxf(0.0, float(me.safe) - delta)
	me.sway = float(me.sway) * exp(-4.0 * delta)
	_idle = 0.0 if pad.aim.distance_to(_old_aim) > 2.0 or pad.fire else _idle + delta
	_old_aim = pad.aim
	for piece in worn:
		piece.held = float(piece.held) + delta
	if card >= 0:
		if not pad.fire:
			var seat := seat_at(pad.aim)
			if seat >= 0 and depo.saved[seat] == 5 - card:
				_last(mini(card, 5 - card))
			card = -1
		return
	if pad.tap and finale.is_empty():
		var seat := seat_at(pad.aim)
		if seat >= 0 and not frozen:
			card = depo.saved[seat]
			return
	if (pad.alt or pad.hop) and _throw_wait <= 0.0 and not frozen:
		_throw()
	if pad.fire and not frozen and float(me.dizzy) <= 0.0 and _pose_wait <= 0.0:
		_freeze()
	elif not pad.fire and frozen:
		_wake()
	if frozen:
		_stand(delta)
		return
	me.slid = 0.0
	var goal := Vector2(clampf(pad.aim.x, 14, 626), clampf(pad.aim.y, WALL + 6.0, LOW))
	var gap: Vector2 = goal - me.at
	var wish := gap.normalized() * minf(speed_now(), gap.length() * 9.0)
	if float(me.dizzy) > 0.0:
		wish = Vector2.ZERO
	me.vel = (me.vel as Vector2).lerp(wish, 1.0 - exp(-(2.2 if slippery() else 13.0) * delta))
	me.at += me.vel * delta
	me.gait = float(me.gait) + me.vel.length() * delta * 0.06
	if absf(me.vel.x) > 14.0:
		me.flip = me.vel.x < 0.0
	_keep_in()
	# Klozet akıtır.
	_trail_wait -= delta
	if _trail_wait <= 0.0 and me.vel.length() > 80.0 and worn.any(func(piece: Dictionary) -> bool: return int(piece.t) == 3):
		_trail_wait = 0.3
		trail.append({"at": me.at, "t": 0.0})
		if trail.size() > 14:
			trail.pop_front()
	var out := door_at()
	if not worn.is_empty() and absf(me.at.x - out.x) < 30.0 and absf(me.at.y - out.y) < 62.0:
		_deliver()
	for man in men:
		if man.at.distance_to(me.at) > 26.0 or man.has("gone"):
			continue
		if man.kind == "rakip" and int(man.state) != 3:
			_rob(man)
		elif man.kind == "bekci" and not full() and (int(man.state) == 4 or int(man.state) == 3 and float(man.z) <= 0.0 and has_up("gardirop")):
			if int(man.state) == 4:
				note("tasbekci", man.at)
			man.gone = true
			_take(_art(1).merged({"man": true, "gold": false}, true), man.at)


## Baş eserin camı ve salonun sınırı.
func _keep_in() -> void:
	if not big.is_empty():
		var gap: Vector2 = (me.at - BIG_AT) * Vector2(1.0, 1.7)
		if gap.length() < 36.0:
			gap = gap.normalized() if gap.length() > 0.1 else Vector2.DOWN
			me.at = BIG_AT + gap * 36.0 / Vector2(1.0, 1.7)
	me.at = me.at.clamp(Vector2(14, WALL + 4.0), Vector2(626, LOW))


func seat_at(where: Vector2) -> int:
	for i in depo.saved.size():
		if where.distance_to(SEATS[i]) < 20.0:
			return i
	return -1


## HEYKEL: burun buruna bekçi varsa SON ANDA.
func _freeze() -> void:
	frozen = true
	price = 0.0
	me.stone = 0.0
	me.slid = 0.0
	me.pose = 4 + randi() % 4
	_clean = false
	_tick = 0.25
	var close := 999.0
	var after := 0
	for man in men:
		if int(man.state) == 1:
			after += 1
			close = minf(close, man.at.distance_to(me.at))
	play("sis", 1.2, 60)
	if not quiet:
		fx.dust(me.at, 0.0, 6)
	if close < 62.0:
		note("sonan", me.at)
		job("sonan")
		sonan_chain = mini(3, sonan_chain + 1) if sonan_left > 0.0 else 1
		sonan_left = 5.0
		var chain_mult := 1.0 + 0.35 * (sonan_chain - 1)
		_earn(me.at, 0.8 * after * (1.0 + 0.2 * worn.size()) * chain_mult, true)
		_say(me.at - Vector2(0, 70), "SON ANDA!" if after < 3 else "SON ANDA x%d!" % after, RetroUI.ACCENT_GREEN, 16)
		if sonan_chain >= 2:
			_say(me.at - Vector2(0, 90), "POZ ZİNCİRİ x%d!" % sonan_chain, RetroUI.ACCENT_AMBER, 13)
			# Üstteki ikili bir kez daha patlar.
			if not worn.is_empty() and worn.back().fired and not worn.back().get("refired", false):
				worn.back().fired = false
				worn.back().refired = true
		jolt(3.0, 0.15)
		play("cakis_uyari", 1.5)
	if depo.evolved[1] and worn.any(func(piece: Dictionary) -> bool: return int(piece.t) == 1):
		_shock(me.at, 70.0, 230.0, 0.3)
	var kind := ready_pair()
	if kind >= 0:
		worn.back().fired = true
		var way: Vector2 = pad.aim - me.at
		if way.length() < 8.0:
			way = me.vel
		fuse(kind, me.at, way, 1.0, true)
	me.vel = Vector2.ZERO


func _stand(delta: float) -> void:
	me.stone = float(me.stone) + delta
	if float(me.slid) > 0.0:
		me.slid = float(me.slid) - delta
		me.at += me.slide * delta
		if me.at.x < 26.0 or me.at.x > 614.0:
			me.slide.x = absf(me.slide.x) * (1.0 if me.at.x < 26.0 else -1.0)
			play("kon", 1.2, 60)
		if me.at.y < WALL + 8.0 or me.at.y > LOW - 4.0:
			me.slide.y = absf(me.slide.y) * (1.0 if me.at.y < WALL + 8.0 else -1.0)
		_plow(30.0, me.slide)
		if _hit_big(me.at, 3.0):
			me.slide *= -1.0
	elif has_up("teker"):
		var gap: Vector2 = pad.aim - me.at
		me.vel = (me.vel as Vector2).lerp(gap.limit_length(1.0) * 96.0 if gap.length() > 10.0 else Vector2.ZERO, 1.0 - exp(-3.0 * delta))
		me.at += me.vel * delta
		if me.vel.length() > 50.0:
			_plow(20.0, me.vel * 2.2)
	_keep_in()


## Kayan kaide önündekini devirir.
func _plow(wide: float, push: Vector2) -> void:
	for man in men:
		if int(man.state) != 3 and man.kind != "rakip" and man.at.distance_to(me.at) < wide:
			knock(man, (man.at - me.at).normalized() * 130.0 + push * 0.8, 0.35, false)


## BÖÖ kaç kişiyi korkutur? Heykelken çevrendeki halkada yazar.
func boo_count() -> int:
	return men.filter(func(man: Dictionary) -> bool: return int(man.state) == 2 and man.at.distance_to(me.at) < 120.0).size()


## Tutulursa en üsttekiyle karışım yapacak yakındaki eser: {at, kind}
func next_mix() -> Dictionary:
	if frozen or worn.is_empty() or full() or int(worn.back().big) >= 0:
		return {}
	var best: Dictionary = {}
	var far := 92.0
	for slot in slots:
		if slot.art.is_empty() or is_same(slot, tablo.gate):
			continue
		var spot: Vector2 = Vector2(slot.home.x, WALL + 10.0) if slot.wall else slot.home
		if spot.distance_to(me.at) < far:
			far = spot.distance_to(me.at)
			best = {"at": slot.home + (Vector2.ZERO if slot.wall else Vector2(0, -52)), "kind": Depo.pair(worn.back().t, slot.art.t)}
	return best


## Heykel koşmaya başlar: bakanın ödü kopar.
func _wake() -> void:
	frozen = false
	_pose_wait = 0.22
	me.safe = maxf(float(me.safe), 0.35)
	var fans := men.filter(func(man: Dictionary) -> bool: return int(man.state) == 2 and man.at.distance_to(me.at) < 120.0)
	if float(me.stone) > 0.3 and not fans.is_empty():
		play("hav", 1.3)
		_say(me.at - Vector2(0, 66), "BÖÖ!" if fans.size() < 3 else "BÖÖÖÖ! x%d" % fans.size(), RetroUI.TEXT_LIGHT, 18 + mini(10, fans.size()))
		for man: Dictionary in fans:
			if man.kind == "bekci":
				knock(man, (man.at - me.at).normalized() * (120.0 + 32.0 * minf(8.0, fans.size())), 0.35, false)
			else:
				man.state = 0
				man.calm = 1.8
				man.think = 1.8
				man.goal = man.at + (man.at - me.at).normalized() * 220.0
	if has_up("sahte") and float(me.stone) > 0.2:
		copies.append({"at": me.at, "pose": me.pose, "flip": me.flip, "t": 0.0, "pile": worn.duplicate(true)})
		if copies.size() > 3:
			copies.pop_front()


## Sağ tık: en üstteki eseri fırlatır, düştüğü yere bakarlar.
func _throw() -> void:
	_throw_wait = 0.3
	if worn.is_empty() or int(worn.back().big) >= 0:
		play("tirnak", 0.7)
		return
	var piece: Dictionary = worn.pop_back()
	var way: Vector2 = pad.aim - me.at
	way = way.normalized() if way.length() > 4.0 else Vector2(-1.0 if me.flip else 1.0, 0)
	_drop(piece, me.at, way * 470.0, {"shot": true, "z": 34.0, "up": 90.0})
	play("firlat", 1.1, 60)


## Rakibin kulesi senin olur.
func _rob(man: Dictionary) -> void:
	note("rakip", man.at)
	_say(man.at - Vector2(0, 50), "HEPSİ BENİM!", RetroUI.ACCENT_GREEN, 15)
	for i in int(man.get("pile", 4)):
		var piece := _art(randi() % _open)
		if full():
			_drop(piece, man.at, Vector2.from_angle(randf() * TAU) * 120.0)
		else:
			_take(piece, man.at)
	man.kind = "ziyaretci"
	man.gone = true
	_earn(man.at, 4.0, true)
	_event_left = minf(_event_left, 1.5)


# ---------------------------------------------------------------- karışımlar

## Üstteki iki eser patladı.
func fuse(kind: int, at: Vector2, way: Vector2, weak: float, by_hand: bool) -> void:
	var strong := 1.0
	if kind < 6:
		strong = (depo.rank(Depo.PAIRS[kind][0]) + depo.rank(Depo.PAIRS[kind][1])) * 0.25 + 0.5
	_effect(kind, at, way, weak * strong, by_hand)
	if rule("tekrar") and weak > 0.5:
		acts.append({"kind": 90, "at": at, "t": 0.0, "life": 1.1, "what": kind, "way": way})
	if not by_hand:
		return
	note(Depo.entry_of(kind), at)
	job_kind("karisim", kind)
	shout(Depo.name_of(Depo.entry_of(kind)), Depo.TINT[Depo.PAIRS[kind][0] if kind < 6 else kind - 6])
	if depo.sewn(self, kind):
		_signed(kind)


## En kalabalık bekçi yeri.
func crowd(wide := 70.0) -> Vector2:
	var best := 0
	var where := Vector2(randf_range(180, 460), randf_range(210, 310))
	for man in men:
		if man.kind != "bekci":
			continue
		var count := men.filter(func(other: Dictionary) -> bool: return other.at.distance_to(man.at) < wide).size()
		if count > best:
			best = count
			where = man.at
	return where


func _shock(at: Vector2, wide: float, push: float, worth: float) -> void:
	for man in men:
		var gap: Vector2 = man.at - at
		if gap.length() < wide:
			knock(man, gap.normalized() * push, worth, false)
	if at.distance_to(BIG_AT) < wide + 26.0:
		_hit_big(BIG_AT, 1.0)
	if not robot.is_empty() and at.distance_to(robot.at) < wide:
		_hit_robot(robot.at)
	jolt(3.0, 0.15)
	play("patla", 0.9, 90, -3.0)
	if not quiet:
		fx.ring(at, RetroUI.ACCENT_AMBER, wide, 0.35)
		fx.dust(at, 0.0, 6)


func _effect(kind: int, at: Vector2, way: Vector2, weak: float, by_hand: bool) -> void:
	var side := 1.0 if way.x >= 0.0 else -1.0
	match kind:
		0: acts.append({"kind": 0, "at": at, "t": 0.0, "life": 2.2, "weak": weak, "mine": by_hand})
		1:
			for i in 6:
				acts.append({"kind": 1, "at": at + Vector2.from_angle(i * TAU / 6.0) * 20.0, "vel": Vector2.from_angle(i * TAU / 6.0) * 170.0, "t": -0.05 * i, "life": 2.6, "weak": weak})
		2: acts.append({"kind": 2, "at": at, "t": 0.0, "life": 1.5, "weak": weak})
		3: acts.append({"kind": 3, "at": Vector2(-50.0 if side > 0.0 else 690.0, clampf(at.y, 210.0, 310.0)), "way": side, "t": 0.0, "life": 2.6, "weak": weak, "back": 0})
		4:
			if by_hand:
				me.slid = 2.3
				me.slide = (way.normalized() if way.length() > 1.0 else Vector2.RIGHT) * 330.0
			else:
				acts.append({"kind": 3, "at": Vector2(-50.0 if side > 0.0 else 690.0, clampf(at.y, 210.0, 310.0)), "way": side, "t": 0.0, "life": 1.4, "weak": weak, "back": 1})
		5: acts.append({"kind": 5, "at": Vector2(-40.0 if side > 0.0 else 680.0, 0), "way": side, "t": 0.0, "life": 1.25, "weak": weak})
		6: acts.append({"kind": 6, "at": Vector2(-60.0 if side > 0.0 else 700.0, clampf(at.y, 210.0, 305.0)), "way": side, "t": 0.0, "life": 2.1, "weak": weak})
		7:
			var goals := men.filter(func(man: Dictionary) -> bool: return man.kind == "bekci")
			for i in 7:
				var spot: Vector2 = goals[i].at if i < goals.size() else Vector2(randf_range(60, 580), randf_range(190, 320))
				acts.append({"kind": 7, "at": spot, "t": -0.13 * i, "life": 0.62, "weak": weak, "look": randi() % 3})
		8:
			for i in 2:
				acts.append({"kind": 8, "at": at, "t": -0.3 * i, "life": 0.45, "wide": 105.0 + 70.0 * i, "weak": weak})
		9:
			var goals := men.duplicate()
			goals.shuffle()
			for i in mini(7, goals.size()):
				acts.append({"kind": 9, "at": goals[i].at, "t": -0.1 * i, "life": 0.9, "weak": weak})


func _step_acts(delta: float) -> void:
	for act: Dictionary in acts.duplicate():
		var was: float = act.t
		act.t = was + delta
		if float(act.t) < 0.0:
			continue
		var weak: float = act.get("weak", 1.0)
		var hit := func(moment: float) -> bool: return was < moment and float(act.t) >= moment
		match int(act.kind):
			0:
				if act.mine and frozen:
					act.at = me.at
				var angle: float = float(act.t) * 4.2
				for man in men:
					var gap: Vector2 = man.at - act.at
					if man.kind != "bekci" or gap.length() > 230.0 or int(man.state) == 4:
						continue
					if absf(angle_difference(gap.angle(), angle)) < 0.22 or absf(angle_difference(gap.angle(), angle + PI)) < 0.22:
						_petrify(man, weak)
			1:
				var goal: Dictionary = {}
				for man in men:
					if int(man.state) != 3 and int(man.state) != 4 and man.kind != "rakip" and (goal.is_empty() or man.at.distance_to(act.at) < goal.at.distance_to(act.at)):
						goal = man
				if not goal.is_empty():
					act.vel = (act.vel as Vector2).lerp((goal.at - act.at).normalized() * 260.0, 1.0 - exp(-5.0 * delta))
					if goal.at.distance_to(act.at) < 20.0:
						knock(goal, act.vel, 0.6 * weak, false)
						act.t = act.life
				act.at += act.vel * delta
			2:
				if float(act.t) < 1.05:
					for man in men:
						var gap: Vector2 = act.at - man.at
						if gap.length() < 175.0 and int(man.state) != 4:
							man.state = 3
							man.wait = 1.0
							man.vel = Vector2.ZERO
							man.at += (gap.normalized() * 150.0 + gap.normalized().orthogonal() * 210.0) * delta * minf(1.0, gap.length() / 18.0)
							man.turn = float(man.turn) + 14.0 * delta
				elif hit.call(1.05):
					for man in men:
						if man.at.distance_to(act.at) < 70.0:
							man.hurt = 0.0
							knock(man, Vector2.from_angle(randf() * TAU) * 330.0, 0.6 * weak, false)
							man.up = 260.0
					play("patla", 1.3)
					jolt(5.0, 0.2)
			3:
				act.at.x += float(act.way) * 480.0 * delta
				for man in men:
					if absf(man.at.x - act.at.x) < 40.0 and absf(man.at.y - act.at.y) < 46.0:
						knock(man, Vector2(float(act.way) * 420.0, randf_range(-140, 140)), 0.45 * weak, false)
				if absf(act.at.x - BIG_AT.x) < 40.0 and absf(act.at.y - BIG_AT.y) < 60.0:
					_hit_big(BIG_AT, 2.0)
				if (act.at.x > 700.0 or act.at.x < -60.0) and int(act.back) == 0:
					act.back = 1
					act.way = -float(act.way)
			5:
				act.at.x += float(act.way) * 600.0 * delta
				for man in men:
					if absf(man.at.x - act.at.x) < 30.0:
						knock(man, Vector2(float(act.way) * randf_range(330, 480), randf_range(-60, 60)), 0.35 * weak, false)
				if absf(act.at.x - BIG_AT.x) < 20.0:
					_hit_big(BIG_AT, 1.0)
			6:
				act.at.x += float(act.way) * 380.0 * delta
				for man in men:
					if man.kind == "bekci" and absf(man.at.x - act.at.x) < 60.0 and absf(man.at.y - act.at.y) < 50.0:
						knock(man, Vector2(float(act.way) * 300.0, randf_range(-90, 90)), 0.6 * weak, false)
				if absf(act.at.x - BIG_AT.x) < 30.0:
					_hit_big(BIG_AT, 1.0)
			7:
				if hit.call(0.4):
					_shock(act.at, 40.0, 240.0, 0.45 * weak)
			8:
				if hit.call(0.05):
					_shock(act.at, act.wide, 330.0, 0.4 * weak)
			9:
				if hit.call(0.15):
					for man in men:
						if man.at.distance_to(act.at) < 30.0:
							knock(man, Vector2.from_angle(randf() * TAU) * 90.0, 0.55 * weak, false)
							man.up = 300.0
					play("zipla", 0.7, 60)
			60:
				if hit.call(0.3):
					for piece: Dictionary in act.arts:
						if full():
							_drop(piece, me.at + Vector2(20, 0), Vector2.from_angle(randf() * TAU) * 90.0)
						else:
							_take(piece, act.at)
			70:
				if hit.call(0.35):
					fuse(act.what, act.at, crowd() - act.at, 0.45, false)
			80:
				if hit.call(0.38):
					_gone(act.art, act.to, act.weak)
			81:
				if hit.call(0.45):
					for slot in slots:
						if slot.home == act.to and slot.art.is_empty():
							slot.art = act.art
							slot.wait = 0.0
			90:
				if hit.call(1.0):
					fuse(act.what, act.at, act.way, 0.35, false)
	acts = acts.filter(func(act: Dictionary) -> bool: return float(act.t) < float(act.life))
	for spot in trail:
		spot.t = float(spot.t) + delta
	trail = trail.filter(func(spot: Dictionary) -> bool: return float(spot.t) < 5.0)
	for copy in copies:
		copy.t = float(copy.t) + delta
		if float(copy.t) >= 3.0 and combo("kalip"):
			_shock(copy.at, 85.0, 280.0, 0.4)
	copies = copies.filter(func(copy: Dictionary) -> bool: return float(copy.t) < 3.0)


func _petrify(man: Dictionary, weak: float) -> void:
	man.state = 4
	man.wait = 6.0
	man.vel = Vector2.ZERO
	man.z = 0.0
	man.up = 0.0
	man.turn = 0.0
	job("carp")
	_earn(man.at, 0.5 * weak)
	play("kilit", 1.2, 60)
	if not quiet:
		fx.burst(man.at - Vector2(0, 24), RetroUI.TEXT_LIGHT, 8, 90.0)


# ---------------------------------------------------------------- baş eser

func _step_big(delta: float) -> void:
	if not big.is_empty():
		big.hurt = maxf(0.0, float(big.hurt) - delta)
		return
	var about := has_big() or loose.any(func(item: Dictionary) -> bool: return int(item.art.big) >= 0) or acts.any(func(act: Dictionary) -> bool: return int(act.kind) == 80 and int(act.art.big) >= 0)
	if (_to_big <= 0 or asks("bas")) and not about and finale.is_empty() and not game.vardiya.calm():
		_call_big()


var big_hint := 0.0


func _call_big() -> void:
	var n := depo.wins % 4
	var most := minf(26.0, 5.0 + 3.0 * depo.wins)
	big = {"n": n, "hp": most, "most": most, "hurt": 0.0}
	big_hint = 4.5
	shout("BAŞ ESER: " + BIGS[n], RetroUI.ACCENT_AMBER)
	play("asansor", 1.0)
	jolt(4.0, 0.3)


## Cama bir şey çarptı mı?
func _hit_big(at: Vector2, amount: float) -> bool:
	if big.is_empty() or ((at - BIG_AT) * Vector2(1.0, 1.5)).length() > 40.0:
		return false
	if float(big.hurt) > 0.0:
		return true
	big.hurt = 0.14
	big.hp = float(big.hp) - amount
	_earn(BIG_AT, 0.5)
	play("cit", 0.9, 60)
	jolt(2.0, 0.1)
	if float(big.hp) > 0.0:
		return true
	var n: int = big.n
	big = {}
	_drop(_big_art(n), BIG_AT)
	alarm = 6.0
	shout("CAM KIRILDI, KAP KAÇ!", RetroUI.ACCENT_RED)
	play("patla", 1.4)
	jolt(8.0, 0.3)
	if not quiet:
		fx.burst(BIG_AT - Vector2(0, 40), RetroUI.SHIELD_BLUE, 40, 300.0)
	return true


func _famous(at: Vector2) -> void:
	depo.wins += 1
	_to_big = 14
	alarm = 0.0
	note("bas", at)
	job("bas")
	art.joy = 3.0
	shout("BAŞ ESER GİTTİ! " + HALLS[theme()], RetroUI.ACCENT_AMBER)
	play("paket_dogdu", 0.8)
	jolt(8.0, 0.4)
	_keep()


# ---------------------------------------------------------------- sergidekiler, kol, uyurgezer

func _signed(kind: int) -> void:
	shout("SERGİDE KALDI: " + Depo.name_of("kay_%d" % kind), RetroUI.ACCENT_AMBER)
	play("paket_dogdu", 0.8)
	jolt(4.0, 0.25)
	if not quiet:
		fx.burst(SEATS[depo.saved.size() - 1], RetroUI.ACCENT_AMBER, 24, 240.0)
	_keep()


func _step_depo(delta: float) -> void:
	for i in depo.saved.size():
		_auto[i] -= delta
		if _auto[i] > 0.0 or _count_of("bekci") < 2:
			continue
		_auto[i] = 7.5 / (1.0 + 0.2 * lv("rehber"))
		acts.append({"kind": 70, "at": HOMES[i], "t": 0.0, "life": 0.6, "what": depo.saved[i], "seat": i})
		play("zipla", 0.9, 80, -4.0)
	if has_up("el"):
		_arm -= delta
		if _arm <= 0.0:
			_arm = 2.4
			_reach_out(2 if combo("cekmece") else 1)
	if baki("uyku") and _idle > 3.0 and not frozen and not full():
		_idle = 2.2
		_reach_out(1)


## Üçüncü kol uzaktaki eseri alır.
func _reach_out(count: int) -> void:
	var got: Array[Dictionary] = []
	var from: Vector2 = me.at
	for i in count:
		var best: Dictionary = {}
		for slot in slots:
			if not slot.art.is_empty() and float(slot.wait) > 0.4 and slot.home.distance_to(me.at) < 330.0 and (best.is_empty() or slot.home.distance_to(me.at) < best.home.distance_to(me.at)):
				best = slot
		if best.is_empty():
			break
		got.append(best.art)
		from = best.home
		_empty(best)
	if not got.is_empty():
		acts.append({"kind": 60, "at": from, "t": 0.0, "life": 0.5, "arts": got})
		play("atil", 1.2, 80, -4.0)


func _opened_new() -> void:
	var now := depo.opened()
	if now <= _open:
		return
	_open = now
	shout("YENİ ESERLER: " + Depo.HUY[now - 1], Depo.TINT[now - 1])
	play("paket_dogdu")
	for slot in slots:
		if not slot.wall:
			slot.art = _art(now - 1)
			slot.wait = 0.0


# ---------------------------------------------------------------- son

func _last(kind: int) -> void:
	finale = {"kind": kind, "t": 0.0, "beat": -1, "at": Vector2(320, 250), "wild": wild()}
	if not wild():
		depo.saved.erase(kind)
		depo.saved.erase(5 - kind)
	note("son_%d" % kind)
	shout(Depo.name_of("son_%d" % kind), RetroUI.ACCENT_AMBER)
	play("kaydir", 0.5)
	jolt(8.0, 0.5)
	_keep()


func _step_finale(delta: float) -> void:
	if finale.is_empty():
		return
	finale.t = float(finale.t) + delta
	var t: float = finale.t
	var beat := floori(t / 0.8)
	var now: bool = beat != int(finale.beat) and t < 4.6
	if now:
		finale.beat = beat
		for i in 3:
			_enter("bekci")
	match int(finale.kind):
		0:
			for man in men:
				if man.kind == "rakip":
					continue
				var gap: Vector2 = finale.at - man.at
				man.state = 3
				man.wait = 0.8
				man.z = 0.0
				man.up = 0.0
				man.vel = Vector2.ZERO
				man.turn = float(man.turn) + 12.0 * delta
				man.at += (gap.normalized() * 95.0 + gap.normalized().orthogonal() * 300.0) * delta * Vector2(1.0, 0.6)
				if gap.length() < 26.0:
					man.gone = true
					job("carp")
					_earn(finale.at, 0.7)
			if now:
				_carry(3, finale.at)
				play("cokus", 1.3)
				jolt(6.0, 0.25)
		1:
			if now:
				_carry(4, door_at())
				for man in men:
					if randf() < 0.6:
						knock(man, Vector2(260.0 if door == 1 else -260.0, randf_range(-160, 160)), 0.5, false)
				play("zipla", 0.6)
				jolt(4.0, 0.2)
		_:
			if now:
				finale.at = crowd(110.0)
			if fposmod(t, 0.8) >= 0.3 and fposmod(t - delta, 0.8) < 0.3 and t < 4.7:
				for man in men:
					if man.at.distance_to(finale.at) < 130.0:
						man.hurt = 0.0
						knock(man, (man.at - finale.at).normalized() * randf_range(260, 480), 0.7, false)
				_carry(3, Vector2(finale.at.x, 30))
				jolt(9.0, 0.3)
				play("patla", 0.7)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	if not big.is_empty() and now:
		big.hurt = 0.0
		_hit_big(BIG_AT, 4.0)
	if t >= 4.8:
		_earn(Vector2(320, 200), 14.0, true)
		finale = {}
		art.joy = 2.5


## Duvardaki eserler kendi gider.
func _carry(count: int, to: Vector2) -> void:
	for slot in slots:
		if count <= 0:
			return
		if slot.art.is_empty():
			continue
		count -= 1
		acts.append({"kind": 80, "at": slot.home, "to": to, "t": 0.0, "life": 0.6, "art": slot.art, "weak": 0.8})
		_empty(slot)
		slot.wait = 0.9


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	# Tablonun içindeyken müze bekler.
	if tablo.on:
		tablo.step(delta)
		_pay_out(delta)
		if not quiet:
			art.tick(delta)
		return
	alarm = maxf(0.0, alarm - delta)
	big_hint = maxf(0.0, big_hint - delta)
	flash_t = maxf(0.0, flash_t - delta)
	if sonan_left > 0.0:
		sonan_left = maxf(0.0, sonan_left - delta)
		if sonan_left <= 0.0:
			sonan_chain = 0
	if has_up("alarm") and not worn.is_empty():
		alarm = maxf(alarm, 0.2)
	_heap_left -= delta
	if _heap_left <= 0.0:
		_heap = 0
	_hand(delta)
	_step_men(delta)
	_step_arts(delta)
	_step_acts(delta)
	_tickets(delta)
	_step_big(delta)
	if finale.is_empty():
		_step_depo(delta)
	_step_finale(delta)
	_step_event(delta)
	tablo.watch(delta)
	_pay_out(delta)
	if not quiet:
		art.tick(delta)


# ---------------------------------------------------------------- kazanç

func _rate() -> float:
	return PAY * (0.6 if wild() else 1.0) * (1.0 + up("ucret")) * sqrt(strength())


var _bank := 0.0
var _bank_best := 0.0
var _bank_big := false
var _bank_at := Vector2(320, 180)
var _bank_wait := 0.0


## Küçük kazançlar birikir, çeyrek saniyede bir tek yazıyla ödenir.
func _earn(where: Vector2, value: float, loud := false) -> void:
	_bank += value * _rate()
	_bank_big = _bank_big or loud
	if value >= _bank_best:
		_bank_best = value
		_bank_at = where


func _pay_out(delta: float) -> void:
	_bank_wait -= delta
	if _bank > (0.1 if delta > 0.0 else 0.0) and _bank_wait <= 0.0:
		_bank_wait = 0.24
		pay(_bank_at.clamp(Vector2(50, 90), Vector2(590, 320)), _bank, _bank_big)
		_bank = 0.0
		_bank_best = 0.0
		_bank_big = false


func _say(where: Vector2, words: String, tint: Color, size_now := 11) -> void:
	if not quiet:
		fx.word(where.clamp(Vector2(110, 130), Vector2(530, 320)) - Vector2(0, 14), words, tint, size_now, 1.1)


# ---------------------------------------------------------------- olaylar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


func _step_event(delta: float) -> void:
	if not robot.is_empty():
		_step_robot(delta)
	if _is("lazer"):
		_step_beams()
	if _event.is_empty():
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and depo.runs >= 6:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _is("turist"):
		_turist_t -= delta
		if _turist_t <= 0.0:
			_turist_t = 2.4
			flash_t = 0.45
			play("cit", 1.5)
			if frozen:
				# Kör bekçi olduğu yerde durur, görmez.
				for man in men:
					if man.kind == "bekci" and int(man.state) in [0, 1, 2, 5] and man.at.distance_to(me.at) < 200.0:
						man.state = 0
						man.seen = 0.0
						man.calm = 1.5
						man.think = 1.5
						man.goal = man.at
						man.vel = Vector2.ZERO
						_say(man.at - Vector2(0, 34), "GÖZÜM!", RetroUI.TEXT_LIGHT, 9)
				# Aynı poz bir kez para eder: bırak, yeniden don.
				if float(me.stone) < 2.4:
					_earn(me.at, 1.4 + 0.35 * minf(8.0, worn.size()), true)
					_say(me.at - Vector2(0, 70), "FLAŞ POZU!", RetroUI.ACCENT_AMBER, 13)
				else:
					_say(me.at - Vector2(0, 70), "YENİ POZ VER!", RetroUI.TEXT_LIGHT, 12)
	if _event_tick <= 0.0:
		_event_tick = 0.8
		if _is("canli") and loose.size() < 16:
			var ready := slots.filter(func(slot: Dictionary) -> bool: return not slot.art.is_empty())
			if not ready.is_empty():
				var slot: Dictionary = ready.pick_random()
				_drop(slot.art, Vector2(slot.home.x, maxf(slot.home.y, WALL + 16.0)), Vector2(0, 40), {"walk": true})
				_empty(slot)
				slot.wait = 1.4
	if _event_left <= 0.0:
		_end_event()


func _end_event() -> void:
	if _is("okul"):
		note("okul", me.at)
	robot = {}
	for man in men:
		if man.kind in ["cocuk", "rakip"] or man.has("tour"):
			man.gone = true
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	for item in loose:
		item.walk = false
		item.age = minf(float(item.age), 5.0)
	_event = {}
	_also = ""
	_event_next = randf_range(13.0, 19.0) * rush()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"okul":
			for i in 8:
				_man("cocuk", Vector2(-14 - i * 14, 260))
		"rakip": _man("rakip", Vector2(-14, 220), {"pile": 4})
		"supurge": robot = {"at": Vector2(60, 300), "vel": Vector2(120, -50), "hp": 3, "hurt": 0.0, "ate": 0}
		"turist":
			_turist_t = 2.4
			for i in 5:
				_man("ziyaretci", Vector2(-14 - i * 18, 230 + i % 2 * 40), {"tour": true, "calm": 3.0, "think": 3.0, "goal": Vector2(90.0 + i * 115.0, 316.0 - i % 2 * 70.0)})


func _step_robot(delta: float) -> void:
	robot.hurt = maxf(0.0, float(robot.hurt) - delta)
	if randf() < delta * 0.8:
		robot.vel = Vector2.from_angle(randf() * TAU) * 130.0
	robot.at += robot.vel * delta
	if robot.at.x < 50.0 or robot.at.x > 590.0:
		robot.vel.x = absf(robot.vel.x) * (1.0 if robot.at.x < 50.0 else -1.0)
	if robot.at.y < 190.0 or robot.at.y > 324.0:
		robot.vel.y = absf(robot.vel.y) * (1.0 if robot.at.y < 190.0 else -1.0)
	for man in men:
		if man.kind == "bekci" and int(man.state) != 3 and man.at.distance_to(robot.at) < 26.0:
			knock(man, robot.vel * 1.6, 0.35, false)
	for item in loose:
		if int(item.art.big) < 0 and not item.shot and item.at.distance_to(robot.at) < 26.0:
			item.gone = true
			robot.ate = int(robot.ate) + 1


func _hit_robot(at: Vector2) -> void:
	if robot.is_empty() or float(robot.hurt) > 0.0 or robot.at.distance_to(at) > 34.0:
		return
	robot.hurt = 0.45
	robot.hp = int(robot.hp) - 1
	_earn(robot.at, 1.2, true)
	play("vur", 0.7)
	if int(robot.hp) > 0:
		_say(robot.at - Vector2(0, 30), "%d DARBE KALDI" % int(robot.hp), RetroUI.ACCENT_AMBER)
		return
	var spot: Vector2 = robot.at
	var count := 6 + mini(6, int(robot.ate))
	robot = {}
	note("supurge", spot)
	_earn(spot, 5.0, true)
	for i in count:
		_drop(_art(randi() % _open), spot, Vector2.from_angle(i * TAU / count) * 210.0)
	_event_left = minf(_event_left, 1.0)


func _step_beams() -> void:
	beams = [320.0 + 270.0 * sin(clock * 0.9), 320.0 + 270.0 * sin(clock * 0.9 + 2.1)]
	for x in beams:
		if absf(me.at.x - x) < 9.0 and not worn.is_empty():
			if frozen:
				note("lazer", me.at)
			elif alarm < 1.0:
				alarm = 3.5
				play("cakis_uyari", 1.2)
				_say(me.at - Vector2(0, 60), "LAZER GÖRDÜ!", RetroUI.ACCENT_RED)
		for man in men:
			if man.kind == "bekci" and int(man.state) in [1, 5] and absf(man.at.x - x) < 8.0:
				knock(man, Vector2(randf_range(-200, 200), randf_range(-120, 120)), 0.5, false)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["okul", "canli"], ["boya", "canli"], ["lazer", "okul"], ["supurge", "boya"], ["acik", "canli"], ["okul", "boya"]]


var _wild_last := false


func wild_ready() -> bool:
	return not tablo.on and (finale.is_empty() or bool(finale.get("wild", false)))


func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim, me.at - Vector2(0, 30), me.at - Vector2(0, 60 + 13 * worn.size())])


func wild_start() -> void:
	tablo.clear()
	tablo.next = 20.0
	_wild_last = false
	_end_event()
	card = -1
	alarm = 3.0
	play("kaydir", 0.6)


func wild_beat(n: int) -> void:
	_end_event()
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	alarm = 3.0
	for i in 5:
		_drop(_art(randi() % _open), Vector2(randf_range(60, 580), randf_range(190, 320)), Vector2.ZERO, {"z": 230.0, "up": 0.0})
	if n >= 5 and not _wild_last:
		_wild_last = true
		_last(_falls % 3)
	else:
		_effect([6, 5, 3, 9, 1][n % 5], me.at, Vector2(1.0 if n % 2 == 0 else -1.0, 0), 0.6, false)
	jolt(2.0 + n, 0.3)


func wild_end() -> void:
	_wild_last = false
	_end_event()
	alarm = 0.0
	var many := 0
	for man in men:
		if man.kind == "ziyaretci":
			many += 1
			if many > 4:
				man.gone = true
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	_event_next = 16.0


func wild_skip() -> void:
	tablo.clear()
	_wild_last = false
	finale = {}
	depo.runs = maxi(depo.runs, Depo.OPEN_AT[3])
	_opened_new()


# ---------------------------------------------------------------- robot

var _bot_hold := 0.0
var _bot_near := 46.0
var _bot_mode := 0
var _bot_goal := Vector2.ZERO
var _bot_wait := 0.0


## Orta karar oyuncu: eser toplar, bekçi yaklaşınca donar, kule dolunca kapıya koşar.
func bot(delta: float) -> void:
	_bot_wait -= delta
	pad.fire = false
	if tablo.on:
		tablo.bot(delta)
		return
	if card >= 0:
		pad.fire = true
		pad.aim = pad.aim.move_toward(_bot_goal, 300.0 * delta)
		if pad.aim.distance_to(_bot_goal) < 3.0:
			pad.fire = false
		return
	if frozen or _bot_hold > 0.0:
		_bot_hold -= delta
		pad.fire = _bot_hold > 0.0
		return
	if finale.is_empty():
		for i in depo.saved.size():
			var pal := depo.saved.find(5 - depo.saved[i])
			if pal > i:
				pad.aim = SEATS[i]
				pad.tap = true
				pad.fire = true
				_bot_goal = SEATS[pal]
				return
	var close := 999.0
	var after := 0
	for man in men:
		if int(man.state) == 1:
			after += 1
			close = minf(close, man.at.distance_to(me.at))
	if after > 0 and close < _bot_near and float(me.dizzy) <= 0.0:
		pad.fire = true
		_bot_hold = randf_range(0.7, 1.5)
		_bot_near = randf_range(26.0, 64.0)
		return
	if ready_pair() >= 0 and _bot_wait <= 0.0 and me.at.distance_to(crowd()) < 130.0:
		pad.fire = true
		_bot_hold = randf_range(0.6, 1.2)
		_bot_wait = 2.2
		return
	var goal := me.at as Vector2
	var stolen := has_big()
	if full() or stolen or worn.size() >= 3 and big.is_empty() and me.at.distance_to(door_at()) < 120.0:
		goal = door_at()
	else:
		var best := 9999.0
		for slot in slots:
			if slot.art.is_empty() or is_same(slot, tablo.gate):
				continue
			var at: Vector2 = Vector2(slot.home.x, WALL + 14.0) if slot.wall else slot.home
			if at.distance_to(me.at) < best:
				best = at.distance_to(me.at)
				goal = at
		for item in loose:
			var far: float = item.at.distance_to(me.at) - (400.0 if int(item.art.big) >= 0 else 0.0)
			if far < best and not item.shot:
				best = far
				goal = item.at
	# Peşinde bekçi varken camın arkasından dolanır.
	if not big.is_empty() and after > 0 and not stolen:
		goal = BIG_AT + (BIG_AT - crowd()).normalized() * 74.0
	if not tablo.gate.is_empty() and worn.size() >= Tablo.NEED and not stolen:
		goal = Vector2(tablo.gate.home.x, WALL + 12.0)
	pad.aim = pad.aim.move_toward(goal, 620.0 * delta)
	if after > 1 and randf() < delta * 0.15:
		pad.aim = crowd()
		pad.alt = true


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	depo.xp.fill(Depo.XP[1])
	depo.saved.clear()
	acts.clear()
	loose.clear()
	worn.clear()
	big = {}
	card = -1
	for slot in slots:
		slot.art = _art(0 if slot.wall else (slots.find(slot) - 7) % 3 + 1)
		slot.wait = 0.0
	match what:
		"dolu":
			for t: int in [1, 0, 3, 2]:
				worn.append(_art(t))
			for i in 6:
				_man("bekci", Vector2(60 + (i % 3) * 22, 200 + i * 20))
			alarm = 6.0
		"karisim":
			for t: int in [0, 1]:
				worn.append(_art(t))
			for i in 4:
				_man("bekci", Vector2(180 + i * 95, 220))
		"evrim":
			depo.xp.fill(Depo.XP[2])
			for i in 4:
				game.progress.boards["muze:" + Depo.NEED[i]] = maxi(1, lv(Depo.NEED[i]))
			depo.mature(self)
		"kay":
			for i in 3:
				depo.saved.append(i)
				note("kay_%d" % i)
		"bas":
			_to_big = 14
			_call_big()
			big.hp = 2.0
			for i in 4:
				_man("bekci", Vector2(560, 200 + i * 34))
			worn.append(_art(0))
	if what.begins_with("tablo"):
		# Peşinde üç bekçiyle tablonun önünde başlar; kendi atlar.
		var t := int(what.right(1))
		for i in 3:
			worn.append(_art(t if i == 2 else i))
		tablo.gate = slots[3]
		me.at = Vector2(slots[3].home.x, WALL + 60.0)
		me.vel = Vector2.ZERO
		for i in 3:
			_man("bekci", me.at + Vector2(-60 + i * 60, 80), {"state": 1, "pace": 120.0, "wait": 7.0})
		tablo.enter()
	if what.begins_with("son"):
		var kind := int(what.right(1))
		for which: int in [kind, 5 - kind]:
			depo.saved.append(which)
			note("kay_%d" % which)
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return ("TABLO %d kalan %.0f çizim %d bekçi %d  " % [tablo.style, tablo.left, tablo.got.size(), tablo.guards.size()] if tablo.on else "") + "kaçan %d baş %d kule %d adam %d yerde %d devrilen %d baş eser %s deneyim %s dikiş %s sergi %s olay %s" % [depo.runs, depo.wins, worn.size(), men.size(), loose.size(), _falls, "%.0f" % float(big.hp) if not big.is_empty() else "-", depo.xp, depo.glue, depo.saved, _event.get("id", "-")]


func _draw() -> void:
	art.draw()
