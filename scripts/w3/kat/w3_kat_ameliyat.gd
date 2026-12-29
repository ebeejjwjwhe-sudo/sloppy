extends W3Kat
## KAT 14, ÇİFT TIK AMELİYATI: imlecin bir organ. Hastanın organına ÇİFT TIKLA, eline gelsin: akciğer üfler, kalp çeker, mide yutar, göz utandırır (w3_ameliyat_organ.gd).
## Karnın içi bozuk dosya dolu. Parça kenardan hızla çıkarsa öder; yavaşsa yumuşak kenardan geri seker. Çarpan parça öbürünü de iter.
## Kesme yok, kan yok: her sorun dört organın her biriyle çözülür, yalnız yolu değişir. Görünüş: w3_ameliyat_cizim.gd. Ölçüler ekran pikseli; z yerden yükseklik.

const Organ := preload("res://scripts/w3/kat/w3_ameliyat_organ.gd")
const Cizim := preload("res://scripts/w3/kat/w3_ameliyat_cizim.gd")
const Ic := preload("res://scripts/w3/kat/w3_ameliyat_ic.gd")
const RECIPES := Organ.RECIPES
const DEMOS: Array[Dictionary] = [
	{"id": "matruska", "name": "HASTANIN İÇİNDEN HASTA ÇIKTI"},
	{"id": "acik", "name": "DÖRT ORGAN DA İÇERİDE"},
	{"id": "karisim", "name": "ELİNDE İKİ ORGAN DİKİLİ"},
	{"id": "cift", "name": "KAÇAK KALP: ÇİFT DİK"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ ORGANLAR"},
	{"id": "kay", "name": "ÜÇ HEMŞİRE MASADA"},
	{"id": "son0", "name": "SON: YÜRÜYEN YOĞUN BAKIM"},
	{"id": "son1", "name": "SON: TOPLU NAKİL"},
	{"id": "son2", "name": "SON: İÇİ DIŞINA ÇIKTI"},
]

const NAME := "ÇİFT TIK AMELİYATI"
const ICON := ["am_organ", 4, 0.9, 1]
const HOW: Array[String] = [
	"Bir organa ÇİFT TIKLA: artık imlecin o.",
	"BASILI TUT, güçlensin. BIRAK, işini yapsın. Parçalar kenardan dışarı!",
	"Elinde organ varken başka organa çift tıkla: ikisi dikilir.",
	"Sağ tık: elindekini boş yerine geri koy.",
]
const COUNT := "Çıkan parça"
const SHOW := {
	"verb": "HASTANIN İÇİNİ BOŞALT", "pay": "Kenardan dışarı çıkan her parça para verir.",
	"steps": [["cift", "Organa çift tıkla, eline gelsin"], ["tut", "Eşyaların yanında tut"], ["birak", "Bırak, dışarı uçsunlar"]],
	"time": 10.0, "warm": 12, "goal": "12 parça çıkar",
}
const JOBS: Array[Dictionary] = [
	{"id": "zincir", "text": "Tek basışta 12 parça çıkar", "need": 12, "most": true, "did": "Tek basışta çıkan", "how": [["tut", "Halka büyüyene kadar tut"], ["birak", "Kalabalığın yanında bırak"]]},
	{"id": "karisim", "text": "3 ayrı organ karışımı dik", "need": 3, "most": true, "did": "Ayrı karışım", "how": [["cift", "Bir organ al"], ["cift", "Elindeyken BAŞKA organa çift tıkla"], ["tut", "Yeni aleti kullan"]]},
	{"id": "hasta", "text": "3 hastayı taburcu et", "need": 3, "did": "Taburcu hasta", "how": [["birak", "İçinde eşya bırakma"], ["bak", "Bitince yeni hasta yatar"]]},
	{"id": "ye", "text": "MİDE'ye 25 parça yedir", "need": 25, "did": "Midenin yediği", "how": [["cift", "Yeşil MİDE'yi eline al"], ["tut", "Eşyaların üstünde tut, yutsun"]]},
	{"id": "dert", "text": "6 inatçı derdi çıkar", "need": 6, "did": "Çıkan inatçı dert", "how": [["bak", "Tıkaç, gaz, sakız, mikrop, buz"], ["birak", "Üstüne üst üste bas"]]},
	{"id": "cift", "text": "Aynı organdan ikisini dik", "need": 1, "did": "Çift dikiş", "how": [["cift", "Bir organı eline al"], ["cift", "Aynısının üstüne çift tıkla"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "HASTA KALKTI, SIRA SENDE", "text": "Hasta seni masaya yatırdı. Bu senin için! Durmadan bozuk dosya yağıyor, organların iki kat güçlü. Boşalt!", "wait": "GÖSTERİ BİTSİN, HASTA KALKACAK"}
const PEEK := {"sheet": "am_yuz", "frame": 3, "frames": 2, "line": "İki kafam var. İkisi de narkoz istemedi."}

const BOARD: Array[Dictionary] = [
	{"id": "sigorta", "name": "ÖZEL SİGORTA", "text": "Çıkan parça daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "am_yuz", "frame": 2},
	{"id": "guc", "name": "GÜÇLÜ BİLEK", "text": "Organ daha sert iter, daha sert atar.", "cost": 8.0, "grow": 1.6, "most": 6, "value": 0.12, "unit": "x", "sheet": "am_organ", "frame": 4},
	{"id": "alan", "name": "GENİŞ MASA", "text": "Organın yetiştiği yer büyür.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.1, "unit": "x", "sheet": "am_organ", "frame": 10},
	{"id": "dolu", "name": "KALABALIK KARIN", "text": "Hastanın içinden daha çok parça çıkar.", "cost": 10.0, "grow": 1.62, "most": 7, "value": 3.0, "unit": "+", "base": 24.0, "sheet": "am_esya", "frame": 2},
	{"id": "hiz", "name": "DERİN NEFES", "text": "Organ basılı tutunca daha çabuk güçlenir.", "cost": 12.0, "grow": 1.62, "most": 5, "value": 0.2, "unit": "x", "sheet": "am_organ", "frame": 1},
	{"id": "cilt", "name": "YAĞLI KENAR", "text": "Parça kenardan daha kolay çıkar.", "cost": 13.0, "grow": 1.65, "most": 5, "value": 0.08, "unit": "x", "sheet": "am_esya", "frame": 10},
	{"id": "zincir", "name": "SIRADAKİ GELSİN", "text": "Aynı basışta çıkan her parça öbürlerinin parasını büyütür.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 0.015, "unit": "%", "base": 0.05, "sheet": "am_esya", "frame": 12},
	{"id": "mesai", "name": "GECE NÖBETİ", "text": "Hemşireler ve içerideki organlar daha sık çalışır.", "cost": 20.0, "grow": 1.75, "most": 4, "value": 0.25, "unit": "x", "sheet": "am_organ", "frame": 12},
	{"id": "staj", "name": "STAJYER DOKTOR", "text": "Organlar daha çabuk büyür.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "am_sey", "frame": 0},
	{"id": "bacak", "kind": "u", "name": "PARÇALAR AYAKLANDI", "text": "Boşta kalan parça arada bacak çıkarıp kendi gider.", "bad": "Kendi giden yarım öder.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 45.0, "value": 1.0, "unit": "+", "sheet": "am_sey", "frame": 7},
	{"id": "koli", "kind": "u", "name": "KARGODAN ORGAN ÇIKTI", "text": "Her hastanın içinde fazladan bir organ bulunur.", "bad": "Fazla organ sana sormadan çalışır.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 110.0, "value": 1.0, "unit": "+", "sheet": "am_sey", "frame": 10},
	{"id": "gidik", "kind": "u", "name": "NARKOZ YERİNE GIDIK", "text": "Hasta ara sıra güler, karnı bütün parçaları zıplatır.", "bad": "Gülerken organ elinde titrer.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 190.0, "value": 1.0, "unit": "+", "sheet": "am_yuz", "frame": 14},
	{"id": "kaygan", "kind": "u", "name": "ORGAN ELDEN KAYDI", "text": "Tam güçte bırakınca organın bir hayaleti fırlar, seke seke parça çıkarır.", "bad": "Hayalet nereye gideceğini kendi seçer.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 290.0, "value": 1.0, "unit": "+", "sheet": "am_organ", "frame": 7},
	{"id": "fermuar", "kind": "u", "name": "KARNA FERMUAR", "text": "Kenarın bir yeri açık kalır, oraya değen parça çıkar gider.", "bad": "Açık yerden arada çöp de girer.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 430.0, "value": 1.0, "unit": "+", "sheet": "am_sey", "frame": 11},
	{"id": "ikiz", "kind": "u", "name": "HASTA İKİZMİŞ", "text": "İki hasta aynı karna sığmış: parça bir buçuk kat.", "bad": "Her parça beşte bir az öder.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 600.0, "value": 1.0, "unit": "+", "sheet": "am_yuz", "frame": 5},
]

## İlk 14 satır sıradan parça, sonraki altısı DERT; sıra am_esya ile aynıdır.
const THINGS: Array[Dictionary] = [
	{"id": "fis", "name": "PRİZSİZ FİŞ", "text": "Hasta 'enerjim yok' diyordu. Takılı değilmiş.", "rare": 0, "sheet": "am_esya", "frame": 0},
	{"id": "disket", "name": "YUTULMUŞ DİSKET", "text": "Üstünde 'yedek' yazıyor. Neyin yedeği, sorma.", "rare": 0, "sheet": "am_esya", "frame": 1},
	{"id": "patates", "name": "İKİNCİ PATATES", "text": "Birincisini hiç bulamadık.", "rare": 0, "sheet": "am_esya", "frame": 2},
	{"id": "anahtar", "name": "KAYIP ANAHTAR", "text": "Her yere baktım demişti. İçine bakmamış.", "rare": 0, "sheet": "am_esya", "frame": 3},
	{"id": "kaset", "name": "KASET", "text": "Karnından müzik geliyordu. B yüzü daha iyi.", "rare": 0, "sheet": "am_esya", "frame": 4},
	{"id": "ordek", "name": "ÖRDEK", "text": "Doktora vak dedi. Doktor da vaka dedi.", "rare": 0, "sheet": "am_esya", "frame": 5},
	{"id": "usb", "name": "TERS USB", "text": "Üç denemede girmiş. Çıkması daha kolay oldu.", "rare": 0, "sheet": "am_esya", "frame": 6},
	{"id": "pil", "name": "BİTİK PİL", "text": "Hastanın yüzde ikisi kalmıştı.", "rare": 1, "sheet": "am_esya", "frame": 7},
	{"id": "mektup", "name": "OKUNMAMIŞ MEKTUP", "text": "İçinden gelenleri yazmış. İçinde kalmış.", "rare": 1, "sheet": "am_esya", "frame": 8},
	{"id": "eldiven", "name": "ALTI PARMAK", "text": "Önceki doktor unutmuş. Sayınca o da şaşırdı.", "rare": 1, "sheet": "am_esya", "frame": 9},
	{"id": "muz", "name": "EĞRİ MUZ", "text": "Röntgende gülümseme sanmışlar.", "rare": 1, "sheet": "am_esya", "frame": 10},
	{"id": "koltuk", "name": "KOLTUK", "text": "İçine oturmuş diyorlardı. Koltuk da varmış.", "rare": 1, "sheet": "am_esya", "frame": 11},
	{"id": "saat", "name": "ÇALAR SAAT", "text": "Biyolojik saat. Pilli model.", "rare": 1, "sheet": "am_esya", "frame": 12},
	{"id": "surat", "name": "BOZUK SURAT", "text": "Hasta gülüyordu, içi başka söylüyordu.", "rare": 1, "sheet": "am_esya", "frame": 13},
	{"id": "tikac", "name": "TIKAÇ", "text": "Çıktı. Arkasındakiler sıra bekliyormuş.", "rare": 2, "sheet": "am_esya", "frame": 14},
	{"id": "gaz", "name": "GAZ SANCISI", "text": "Bir ismi var ama yemekte söylenmez.", "rare": 2, "sheet": "am_esya", "frame": 15},
	{"id": "sakiz", "name": "SAKIZ", "text": "Yedi yıl önce yutmuş. Yalnız gelmemiş.", "rare": 2, "sheet": "am_esya", "frame": 16},
	{"id": "gizli", "name": "GİZLİ DOSYA", "text": "Gizli öğeleri göster dedik. Göstermeseydik.", "rare": 2, "sheet": "am_esya", "frame": 17},
	{"id": "mikrop", "name": "MİKROP", "text": "Tek başına geldi. İkiye bölünüp sohbete başladı.", "rare": 2, "sheet": "am_esya", "frame": 18},
	{"id": "buz", "name": "BUZ KALIBI", "text": "Soğuk içme dedik. O ısırmış.", "rare": 2, "sheet": "am_esya", "frame": 19},
	{"id": "telefon", "name": "ALTIN TELEFON", "text": "Çalıyordu. Arayan hastanın kendisiymiş.", "rare": 3, "sheet": "am_esya", "frame": 20},
]
const DEX_REST: Array[Dictionary] = [
	{"id": "hirsiz", "name": "ORGAN HIRSIZI", "text": "Eli karnımızda yakaladık. Eli de bizde kaldı.", "rare": 3, "sheet": "am_esya", "frame": 22},
	{"id": "sok", "name": "ÜÇ, İKİ, BİR, ÇEKİL", "text": "Çekilmeyen bir koltuk vardı. Şimdi daha dinç.", "rare": 3, "sheet": "am_esya", "frame": 23},
	{"id": "yirmi", "name": "BOŞALAN KARIN", "text": "Yirmi parça tek nefeste. Hasta iki beden küçüldü.", "rare": 4, "sheet": "am_yuz", "frame": 14},
	{"id": "matruska", "name": "BEŞ KİŞİLİK HASTA", "text": "Tek randevu almışlar. En içteki sadece nezleymiş.", "rare": 4, "sheet": "am_yuz", "frame": 13},
	{"id": "altihasta", "name": "POLİKLİNİK", "text": "Altı hasta, sıfır randevu, bir sen.", "rare": 2, "sheet": "am_yuz", "frame": 9},
]
const DEX: Array[Dictionary] = THINGS + DEX_REST + Organ.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "BİLARDO KARIN", "text": "Çarpan parça hızını kaybetmez, önüne geleni de götürür."},
	"buyume": {"name": "ŞİŞEN ORGAN", "text": "Parça çıktıkça organının yetiştiği yer büyür, durunca iner."},
	"tekrar": {"name": "İKİNCİ GÖRÜŞ", "text": "Bıraktığın organın işi biraz sonra bir kez daha olur."},
	"bulasma": {"name": "SALGIN VAR", "text": "Çıkan parça yanındakileri de kenara iter."},
	"kavga": {"name": "PARÇA PARÇAYI YUTTU", "text": "Yan yana iki parçadan biri öbürünü yutar, parasını da taşır."},
	"miknatis": {"name": "MIKNATISLI ELDİVEN", "text": "Parçalar yavaşça imlecine doğru gelir."},
	"yercekimsiz": {"name": "KAYGAN KARIN", "text": "İtilen parça durmaz, kenardan kenara seker."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "maas", "a": "bacak", "b": "sigorta", "name": "AYAKTA TEDAVİ", "text": "Kendi giden parça da tam öder."},
	{"id": "bagis", "a": "koli", "b": "staj", "name": "ORGAN BAĞIŞI", "text": "Fazla organ, elindekinin aynısı olur: çift dikmek kolaylaşır."},
	{"id": "kahkaha", "a": "gidik", "b": "guc", "name": "KAHKAHA KRİZİ", "text": "Hasta iki kat sert güler."},
	{"id": "ordu", "a": "kaygan", "b": "alan", "name": "HAYALET ORDUSU", "text": "Bir yerine üç hayalet fırlar."},
	{"id": "kapi", "a": "fermuar", "b": "cilt", "name": "ACİL KAPISI", "text": "Fermuar iki yerden açılır."},
	{"id": "ucuz", "a": "ikiz", "b": "dolu", "name": "BİR ALANA BİR", "text": "İkiz hastanın parçaları tam öder."},
	{"id": "pencere", "a": "mesai", "b": "ust:yuru", "name": "NÖBETÇİ PENCERE", "text": "Hemşireler üst katın yürüyen penceresiyle gelir, yarı sürede çalışır."},
]

const BAKI: Dictionary = {
	"istif": {"need": "hiz", "name": "NEFESİNİ TUT", "text": "Basılı tuttukça güç yüzde yüzü geçer, bir buçuk kata çıkar."},
	"hinc": {"need": "guc", "name": "BOŞA GİTMEZ", "text": "Hiç parça çıkarmayan basıştan sonraki yarı güç fazla vurur."},
	"uyku": {"need": "mesai", "name": "UYKUDA AMELİYAT", "text": "Üç saniye dokunmazsan elindeki organ kendi çalışır."},
	"kibir": {"need": "zincir", "name": "ÜNLÜ CERRAH", "text": "Bir basışta onuncu parçadan sonrası üçte bir fazla öder."},
	"obur": {"need": "dolu", "name": "AÇIK BÜFE", "text": "Mide iki kat yer, her onuncu lokma beş kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "hapsirik", "name": "HASTA HAPŞIRDI", "text": "Her şey havada, içeriden yenisi de geldi. Üfle", "time": 9.0, "tint": "8fd8ff"},
	{"id": "mikrop", "name": "MİKROP TURU", "text": "Bir otobüs mikrop indi. Hepsini çıkar", "time": 14.0, "tint": "8fe05a"},
	{"id": "kalp", "name": "KALP DURDU", "text": "Şok halkasına tıkla. Üç kere", "time": 14.0, "tint": "ff5a6a"},
	{"id": "uyan", "name": "NARKOZ AZ GELDİ", "text": "Hasta dönüyor, parçalar kayıyor. Kaydığı yerden at", "time": 13.0, "tint": "ffb060"},
	{"id": "hirsiz", "name": "ORGAN HIRSIZI", "text": "Eli karında! Organı bırakana kadar vur", "time": 13.0, "tint": "b89aff"},
	{"id": "telefon", "name": "KARNINDA TELEFON ÇALIYOR", "text": "Altın telefonu çıkar, çok öder", "time": 16.0, "tint": "ffd95a"},
	{"id": "gidik", "name": "GIDIKLANDI", "text": "Hasta gülüyor, karnı zıplıyor. Zıplayanı üfle", "time": 10.0, "tint": "ff9fc0"},
	{"id": "kola", "name": "GAZLI İÇECEK İÇTİ", "text": "Parçalar köpükte yüzüyor, kenardan kolay çıkıyor", "time": 13.0, "tint": "e8a45a"},
	{"id": "rontgen", "name": "RÖNTGEN IŞIĞI", "text": "Tarama bandı gizli dosyaları açar, organ menzilini büyütür", "time": 13.0, "tint": "7fe3ff"},
]

const MID := Vector2(334, 196)
const HALF := Vector2(222, 124)
const SPOTS: Array[Vector2] = [Vector2(206, 138), Vector2(462, 138), Vector2(206, 254), Vector2(462, 254)]
const WALL := 165.0
const PAY := 0.07
const MOST := 74
const CORK := 14
const GAS := 15
const GUM := 16
const HIDDEN := 17
const GERM := 18
const ICE := 19
const PHONE := 20
const DOUBLE_CLICK := 0.42

var organ := Organ.new()
var art := Cizim.new()
## HASTANIN İÇİNDEN HASTA ÇIKTI.
var nest := Ic.new()
## {uid, n, at, vel, z, vz, r, mass, worth, size, state (0 içeride, 1 uçuyor, 2 koşuyor), left, shy, love, turn, born, seen, guest, split}
var junk: Array[Dictionary] = []
## Hastanın organları: {what (-1 boş), at, wait, beat}
var slots: Array[Dictionary] = []
## Masanın kenarında yürüyen hemşireler: {uid, kind, turn, at, wait, beat}
var crew: Array[Dictionary] = []
## Elindeki organlar: 0-3; hemşire tutuluyorsa 10 + karışım.
var hand: Array[int] = []
var power := 0.0
var acts: Array[Dictionary] = []
var shot := {"hits": 0}
var belly := 0
var patients := 0
var guest_skin := 0
## Masadan kayıp giden önceki hasta.
var last_skin := 0
var swap := 0.0
var cheer := 0.0
## Karnın altında kaç kat daha dolu: ilerleyen hastalar derin.
var layers := 0
var tilt := Vector2.ZERO
var laugh := 0.0
var drift := Vector2.ZERO
var puffed := 0.0
var finale: Dictionary = {}
var thief: Dictionary = {}
var pads: Dictionary = {}
var gate := 0.0

var _uid := 0
var _aim := Vector2(320, 180)
var _click := {"key": "", "at": -9.0}
var _pressed := false
var _idle := 0.0
var _open := 0
var _angry := false
var _eaten := 0
var _echo: Array[Dictionary] = []
var _wild_wait := 0.0
var _leg_wait := 2.0
var _laugh_wait := 5.0
var _gate_wait := 4.0
var _fight_wait := 1.2
var _event := {}
var _event_left := 0.0
var _event_next := 24.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""
## Bir sonraki iç içe hastaya kalan süre.
var _nest_in := 34.0
## Hapşırıkla sonraki hastaya kaçan organ (-1 yok).
var _gift := -1
## Son parçadan beri geçen süre; karın birkaç parçayla oyalanmasın.
var _dry := 0.0


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	nest.k = self
	if not organ.unpack(game.progress.nakil):
		organ = Organ.new()
	organ.mature(self)
	_event_next *= rush()
	_open = organ.opened()
	for kind in organ.saved:
		_nurse(kind)
	_admit()
	swap = 0.0


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


func _keep() -> void:
	game.progress.nakil = organ.pack()


# ---------------------------------------------------------------- hasta

## Karnın kenarına ne kadar yakın: 1 kenar, küçüğü içeride.
static func edge(where: Vector2) -> float:
	var x := (where.x - MID.x) / HALF.x
	var y := (where.y - MID.y) / HALF.y
	return pow(x * x * x * x + y * y * y * y, 0.25)


## Kenardaki nokta; scale 1 tam kenar.
static func rim(turn: float, scale := 1.0) -> Vector2:
	var c := cos(turn)
	var s := sin(turn)
	return MID + Vector2(c * HALF.x, s * HALF.y) * scale * pow(c * c * c * c + s * s * s * s, -0.25)


func _spot() -> Vector2:
	return rim(randf() * TAU, sqrt(randf()) * 0.84)


## İşin malzemesi masada hazır olsun: tek basışlık kalabalık, dikilecek eş organ.
func asked(name_id: String) -> void:
	match name_id:
		"zincir":
			for i in maxi(0, 18 - left_inside()):
				_piece(randi() % 14, _spot(), {"z": 60.0 + i * 5.0, "vz": -10.0})
		"cift":
			_twin()


## Karında aynı organdan iki tane bulunur.
func _twin() -> void:
	var kinds: Array = slots.map(func(one: Dictionary) -> int: return int(one.what)).filter(func(what: int) -> bool: return what >= 0 and what < 4)
	if kinds.is_empty() or slots.size() > SPOTS.size() or kinds.any(func(what: int) -> bool: return kinds.count(what) > 1):
		return
	slots.append({"what": kinds.pick_random(), "at": MID + Vector2(0, -6), "wait": randf_range(1.0, 3.0), "beat": 0.0, "gift": false})


func _want() -> int:
	return mini(MOST - 24, int((24.0 + up("dolu")) * (1.5 if has_up("ikiz") else 1.0)))


func _piece(n: int, where: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var item := {
		"uid": _uid, "n": n, "at": where, "vel": Vector2.ZERO, "z": 0.0, "vz": 0.0, "r": 13.0, "mass": 1.0, "worth": 1.0, "size": 1.0, "state": 0, "left": 0.0, "shy": 0.0, "love": 0,
		"turn": randf_range(-0.5, 0.5), "born": 0.0, "seen": n != HIDDEN, "guest": false, "split": randf_range(5.0, 9.0), "self": false, "hot": 0.0,
	}
	match n:
		11:
			item.mass = 1.5
		CORK:
			item.merge({"mass": 2.2, "worth": 4.0, "r": 18.0, "size": 1.35}, true)
		GAS:
			item.merge({"mass": 0.6, "worth": 2.5, "r": 15.0}, true)
		GUM:
			item.merge({"mass": 1.3, "worth": 3.0, "r": 16.0, "size": 1.15}, true)
		HIDDEN:
			item.worth = 5.0
		GERM:
			item.merge({"mass": 0.8, "worth": 0.8, "size": 0.8, "r": 10.0}, true)
		ICE:
			item.merge({"mass": 1.9, "worth": 2.0, "r": 18.0, "size": 1.3}, true)
		PHONE:
			item.merge({"mass": 1.2, "worth": 16.0, "size": 1.15}, true)
	item.merge(extra, true)
	junk.append(item)
	return item


## Yeni hasta: organların yeri yanlış çizilmiştir, her hastada karışır.
func _admit() -> void:
	last_skin = guest_skin
	guest_skin = patients % 6
	junk = junk.filter(func(j: Dictionary) -> bool: return int(j.state) == 1)
	slots.clear()
	var inside: Array[int] = []
	for i in _open:
		inside.append(i)
	var gift := _gift
	_gift = -1
	if gift >= 0:
		inside.append(gift)
	elif has_up("koli") and inside.size() < 5:
		inside.append(hand[0] if combo("bagis") and not hand.is_empty() and hand[0] < 4 else randi() % _open)
	var places := SPOTS.duplicate()
	if organ.runs > 0:
		places.shuffle()
	places.append(MID + Vector2(0, -6))
	for i in inside.size():
		slots.append({"what": inside[i], "at": places[i], "wait": randf_range(1.0, 3.0), "beat": 0.0, "gift": gift >= 0 and i == inside.size() - 1})
	if asks("cift"):
		_twin()
	for i in _want():
		_piece(randi() % 14, _spot(), {"z": 60.0 + i * 5.0, "vz": -10.0})
	if organ.runs >= 20:
		for i in 1 + mini(2, patients / 3):
			_piece([CORK, GAS, GUM, HIDDEN, GERM, ICE].pick_random(), rim(randf() * TAU, randf() * 0.6), {"z": 100.0})
	gate = randf() * TAU
	belly = 0
	layers = mini(2, (patients + 1) / 3)


func left_inside() -> int:
	var sum := 0
	for j in junk:
		if int(j.state) == 0 and not j.guest:
			sum += 1
	return sum


## Bir kat daha varmış: ortadan yukarı fışkırır, dağılır.
func _deeper() -> void:
	layers -= 1
	shout("ALTINDA BİR KAT DAHA VARMIŞ", RetroUI.ACCENT_AMBER)
	play("gol_tipa", 0.6)
	jolt(3.0, 0.2)
	if not quiet:
		fx.ring(MID, Color("fff1c8"), 150.0, 0.4)
	for i in _want():
		_piece(randi() % 14, MID, {"vel": Vector2.from_angle(randf() * TAU) * randf_range(60.0, 360.0), "z": 6.0, "vz": randf_range(140.0, 260.0)})
	for i in 1 + layers:
		_piece([CORK, GAS, GUM, HIDDEN, GERM, ICE].pick_random(), rim(randf() * TAU, randf() * 0.6), {"z": 100.0})


func _discharge() -> void:
	patients += 1
	job("hasta")
	_earn(MID, 7.0 * _rate(), true)
	shout("TABURCU", RetroUI.ACCENT_AMBER)
	play("ileri", 1.1)
	for j in junk:
		if int(j.state) == 0:
			j.vel = (j.at - MID).normalized() * 420.0 + Vector2.UP
			_out(j, true)
	if patients == 6:
		note("altihasta")
	_dry = 0.0
	cheer = 0.7
	_keep()


# ---------------------------------------------------------------- para

func _rate() -> float:
	return PAY * (1.0 + up("sigorta")) * sqrt(strength())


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
		pay(_bank_at.clamp(Vector2(60, 60), Vector2(580, 320)), _bank, _bank_big)
		_bank = 0.0
		_bank_best = 0.0
		_bank_big = false


func _say(where: Vector2, words: String, tint: Color, size_now := 11) -> void:
	if not quiet:
		fx.word(where.clamp(Vector2(60, 60), Vector2(580, 300)) - Vector2(0, 18), words, tint, size_now)


## Parça dışarı çıktı (ya da yutuldu): öder, büyütür, sayar.
func _out(j: Dictionary, free := false, eaten := false) -> void:
	if int(j.state) == 1:
		return
	j.state = 1
	j.left = 0.05 if eaten else 0.85
	j.vz = randf_range(120.0, 210.0)
	if free:
		return
	shot.hits = int(shot.hits) + 1
	_dry = 0.0
	if nest.on:
		nest.took(int(j.n))
	var hits: int = shot.hits
	var worth: float = float(j.worth) * (1.0 + minf(2.5, hits * (0.05 + up("zincir"))))
	if j.self and not combo("maas"):
		worth *= 0.5
	if has_up("ikiz") and not combo("ucuz"):
		worth *= 0.8
	if baki("kibir") and hits > 10:
		worth *= 1.34
	if eaten:
		_eaten += 1
		job("ye")
		worth *= 1.6 if organ.evolved[2] else 1.15
		if baki("obur") and _eaten % 10 == 0:
			worth *= 5.0
	_earn(j.at, worth * _rate(), hits % 10 == 0 or int(j.n) == PHONE)
	feat()
	score()
	job("zincir", float(hits))
	note(THINGS[int(j.n)].id, j.at)
	if int(j.n) >= CORK and int(j.n) <= ICE and (int(j.n) != GERM or not j.guest):
		job("dert")
	organ.gain(self, hand, 1 + lv("staj") / 2)
	if hits == 20:
		note("yirmi", j.at)
	if hits in [10, 20, 30, 50]:
		_say(j.at, "%d PARÇA!" % hits, RetroUI.ACCENT_AMBER, 16)
		jolt(2.0, 0.12)
	play("gol_ham" if eaten else "top", 0.85 + 0.035 * mini(hits, 24), 36)
	if not quiet:
		fx.burst(j.at, Color("fff1c8"), 5, 120.0)
	if rule("buyume"):
		puffed = minf(0.5, puffed + 0.015 * rule_power())
	if rule("bulasma"):
		_push(j.at, 46.0, 210.0 * rule_power())
	match int(j.n):
		CORK:
			# Arkasındakiler sıra bekliyormuş.
			acts.append({"kind": "bosal", "at": j.at, "t": 0.0, "life": 1.1})
			play("gol_tipa", 1.0)
		GUM:
			for other in junk:
				if int(other.state) == 0 and other.at.distance_to(j.at) < 58.0:
					other.vel = j.vel * 1.1 + (other.at - MID).normalized() * 260.0
					other.hot = 0.6
	_opened_new()


func _opened_new() -> void:
	while _open < organ.opened():
		var what := _open
		_open += 1
		shout("YENİ ORGAN: " + Organ.ORGAN[what], Organ.TINT[what])
		play("paket_dogdu")
		slots.append({"what": what, "at": SPOTS.filter(func(at: Vector2) -> bool: return not slots.any(func(one: Dictionary) -> bool: return one.at == at)).front() if slots.size() < 4 else MID, "wait": 2.0, "beat": 1.0})
		_keep()


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_idle += delta
	_dry += delta
	laugh = maxf(0.0, laugh - delta)
	puffed = maxf(0.0, puffed - 0.05 * delta) if rule("buyume") else 0.0
	_hand(delta)
	_step_organs(delta)
	_step_junk(delta)
	_step_acts(delta)
	_step_finale(delta)
	_step_extras(delta)
	_step_event(delta)
	_flow(delta)
	_pay_out(delta)
	if not quiet:
		art.tick(delta)


## Hastalar arası: sevinir, gider, yenisi gelir.
func _flow(delta: float) -> void:
	swap = maxf(0.0, swap - delta * 1.8)
	if wild():
		_wild_wait -= delta
		if _wild_wait <= 0.0 and junk.size() < 52:
			_wild_wait = 0.24
			for i in 2:
				_piece(randi() % 14 if randf() < 0.9 else [GAS, GUM, ICE, GERM].pick_random(), _spot(), {"z": 130.0, "guest": true})
		return
	if nest.on:
		nest.step(delta)
		return
	_nest_in -= delta * event_pace()
	if cheer > 0.0:
		cheer -= delta
		if cheer <= 0.0:
			swap = 1.0
			_admit()
	elif left_inside() <= 2 and finale.is_empty():
		if _nest_in <= 0.0 and organ.runs >= 45 and _event.is_empty():
			nest.start()
		elif layers > 0:
			_deeper()
		else:
			_discharge()
	elif _dry > 2.2 and left_inside() <= 9 and organ.runs >= 30 and finale.is_empty():
		_gather()


## Son birkaç parça dağınık kalınca hasta karnını içine çeker: hepsi bir yere toplanır, tek basışa gelir.
func _gather() -> void:
	_dry = -1.5
	var sum := Vector2.ZERO
	for j in junk:
		if int(j.state) == 0:
			sum += j.at - MID
	var goal := rim(sum.angle(), 0.66)
	acts.append({"kind": "topla", "at": goal, "t": 0.0, "life": 0.9})
	_say(goal, "KARNINI İÇİNE ÇEKTİ", RetroUI.TEXT_LIGHT, 11)
	play("gol_yut", 1.4)


## İç içe hastalar bitti: hepsi birden taburcu, dikili karışım bir kez daha işler, sonraki hastaya organ kaçar.
func nest_done() -> void:
	_nest_in = randf_range(115.0, 145.0)
	note("matruska")
	for i in 3:
		job("hasta")
	_discharge()
	shout("BEŞ HASTA BİRDEN TABURCU", RetroUI.ACCENT_AMBER)
	if hand.size() == 2:
		var kind := Organ.pair(hand[0], hand[1])
		if organ.sewn(self, kind):
			_born(kind, MID)
	_keep()


## Hapşırık anı: ilk tuttuğun organın eşi kaçar.
func nest_sneeze() -> void:
	_gift = _parts()[0] if not hand.is_empty() else randi() % _open


## RÖNTGEN bandının yeri (-1 yok).
var xray := -1.0


func reach_of() -> float:
	var scan := 1.5 if in_scan() else 1.0
	return (0.5 + 0.5 * nest.grow()) * (1.0 + up("alan") + puffed) * (0.7 + 0.3 * minf(1.7, reach())) * (1.4 if wild() else 1.0) * scan


func in_scan() -> bool:
	return xray >= 0.0 and absf(pad.aim.x - xray) < 48.0


func force_of() -> float:
	return (1.0 + up("guc")) * (1.35 if wild() else 1.0)


## Kenarı aşmak için gereken hız.
func wall() -> float:
	return WALL * (1.0 - up("cilt")) * (0.55 if _is("kola") else 1.0)


func _target(where: Vector2) -> Dictionary:
	if nest.on and nest.phase == "kapi" and where.distance_to(MID) < 84.0:
		return {"key": "ic", "kind": "ic", "item": {"at": MID}}
	for one in crew:
		if where.distance_to(one.at) < 25.0:
			return {"key": "c%d" % one.uid, "kind": "crew", "item": one}
	for i in slots.size():
		if int(slots[i].what) >= 0 and where.distance_to(slots[i].at) < 28.0:
			return {"key": "s%d" % i, "kind": "slot", "item": slots[i]}
	return {}


var _wait_dbl := false
var _dbl_t := 0.0
var _alt_hold := 0.0
var _alt_down := false


func _hand(delta: float) -> void:
	drift = drift.lerp((pad.aim - _aim) / maxf(delta, 0.001), 0.25)
	_aim = pad.aim
	if not finale.is_empty() or nest.busy():
		power = 0.0
		_pressed = false
		_wait_dbl = false
		_alt_down = false
		return
	if pad.alt:
		if hand.size() > 1:
			_drop_one()
			_alt_down = true
			_alt_hold = 0.0
		else:
			_drop()
			_alt_down = false
	elif _alt_down and not quiet:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			_alt_hold += delta
			if _alt_hold >= 0.3 and not hand.is_empty():
				_drop()
				_alt_down = false
		else:
			_alt_down = false
	if pad.tap:
		_idle = 0.0
		_pressed = true
		_wait_dbl = false
		_dbl_t = 0.0
		power = 0.0
		shot = {"hits": 0}
		if not pads.is_empty() and pad.aim.distance_to(pads.at) < 36.0:
			_shock()
		var what := _target(pad.aim)
		if what.is_empty():
			_click = {"key": "", "at": -9.0}
		elif _click.key == what.key and clock - float(_click.at) < DOUBLE_CLICK:
			_click = {"key": "", "at": -9.0}
			_pressed = false
			_take(what)
			return
		else:
			_click = {"key": what.key, "at": clock}
			_wait_dbl = true
			what.item.beat = 1.0
			play("tirnak", 1.4)
	if _pressed and pad.fire:
		_idle = 0.0
		if _wait_dbl:
			_dbl_t += delta
			if _dbl_t < 0.18:
				return
			_wait_dbl = false
		var top := 1.5 if baki("istif") else 1.0
		power = minf(top, power + delta * 1.5 * (1.0 + up("hiz")) * minf(1.4, swift()) * (1.5 if wild() else 1.0))
		for what in _parts():
			_hold(what, delta)
		if hand.is_empty():
			_push(pad.aim, 34.0, 420.0 * delta)
	elif _pressed:
		_pressed = false
		_wait_dbl = false
		if power > 0.08:
			_release(pad.aim, power)
		power = 0.0
	elif baki("uyku") and _idle > 3.0 and not hand.is_empty():
		_idle = 1.8
		_release(_crowd(), 0.8)


## Elindeki temel organlar; hemşire iki organ sayılır.
func _parts() -> Array[int]:
	var result: Array[int] = []
	for what in hand:
		if what >= 10:
			result.append_array(Organ.PAIRS[what - 10])
		else:
			result.append(what)
	return result


## Çift tık: organ eline gelir ya da elindekine dikilir.
func _take(what: Dictionary) -> void:
	var item: Dictionary = what.item
	var where: Vector2 = item.at
	power = 0.0
	if what.kind == "ic":
		nest.dive()
		return
	if what.kind == "crew":
		var kind: int = item.kind
		if hand.size() == 1 and hand[0] >= 10 and hand[0] - 10 == 5 - kind:
			_last(mini(kind, 5 - kind), where)
			return
		_drop(true)
		var uid: int = item.uid
		crew = crew.filter(func(one: Dictionary) -> bool: return int(one.uid) != uid)
		hand.assign([10 + kind])
		play("zipla", 1.2)
		_say(where, "GEL BURAYA", RetroUI.TEXT_LIGHT, 12)
		return
	var got: int = item.what
	if hand.size() >= 2 or hand.size() == 1 and hand[0] >= 10:
		_drop(true)
	item.what = -1
	hand.append(got)
	if not quiet:
		fx.ring(where, Organ.TINT[got], 60.0, 0.3)
		fx.burst(where, Organ.TINT[got], 12, 160.0)
	if hand.size() == 1:
		play("gol_tipa", 1.2)
		_say(where, "HOP", Organ.TINT[got], 14)
		return
	var kind := Organ.pair(hand[0], hand[1])
	play("yapis", 1.0)
	play("bant", 1.1)
	jolt(2.0, 0.15)
	note(Organ.entry_of(kind), where)
	job_kind("karisim", kind)
	if kind >= 6:
		job("cift")
	shout(Organ.name_of(Organ.entry_of(kind)), Organ.TINT[got])


## Yalnız son dikilen organı bırakır.
func _drop_one(silent := false) -> void:
	if hand.is_empty():
		return
	var what: int = hand.pop_back()
	if what >= 10:
		_nurse(what - 10, pad.aim)
	else:
		var empty := slots.filter(func(one: Dictionary) -> bool: return int(one.what) < 0)
		if empty.is_empty():
			acts.append({"kind": "hayalet", "what": what, "at": pad.aim, "vel": Vector2.from_angle(randf() * TAU) * 330.0, "t": 0.0, "life": 1.6, "wait": 0.0})
		else:
			empty.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_to(pad.aim) < b.at.distance_to(pad.aim))
			empty[0].what = what
			empty[0].beat = 1.0
	power = 0.0
	if not silent:
		play("kon", 1.2)


## Elindekini bırak: boş yer varsa oturur, yoksa fırlar gider.
func _drop(silent := false) -> void:
	if hand.is_empty():
		return
	for what in hand:
		if what >= 10:
			_nurse(what - 10, pad.aim)
			continue
		var empty := slots.filter(func(one: Dictionary) -> bool: return int(one.what) < 0)
		if empty.is_empty():
			acts.append({"kind": "hayalet", "what": what, "at": pad.aim, "vel": Vector2.from_angle(randf() * TAU) * 330.0, "t": 0.0, "life": 1.6, "wait": 0.0})
		else:
			empty.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_to(pad.aim) < b.at.distance_to(pad.aim))
			empty[0].what = what
			empty[0].beat = 1.0
	hand.clear()
	power = 0.0
	if not silent:
		play("kon", 1.1)


func _nurse(kind: int, where := Vector2.INF) -> void:
	_uid += 1
	var turn := (where - MID).angle() if where.is_finite() else randf() * TAU
	crew.append({"uid": _uid, "kind": kind, "turn": turn, "at": where if where.is_finite() else rim(turn, 1.12), "wait": randf_range(1.0, 2.5), "beat": 1.0, "way": 1.0 if randf() < 0.5 else -1.0})


# ---------------------------------------------------------------- organların işi

func _shove(j: Dictionary, by: Vector2) -> void:
	j.vel += by / float(j.mass)
	if by.length() < 90.0:
		return
	j.hot = 0.9
	j.seen = true
	if int(j.n) == GAS and by.length() > 200.0 and float(j.born) > 0.6:
		_pop(j)
	elif int(j.n) == ICE and by.length() > 260.0 and float(j.born) > 0.6:
		_crack(j)


## Merkezden dışa iter; yakın olan daha çok uçar.
func _push(where: Vector2, far: float, force: float, lean := Vector2.ZERO) -> void:
	for j: Dictionary in junk.duplicate():
		if int(j.state) == 1:
			continue
		var gap: Vector2 = j.at - where
		var off := gap.length()
		if off < far:
			var way := gap / off if off > 1.0 else Vector2.from_angle(randf() * TAU)
			_shove(j, (way + lean).normalized() * force * (1.0 - 0.5 * off / far))
	if not thief.is_empty() and force > 90.0 and where.distance_to(thief.at) < far + 20.0:
		_hit_thief()


func _pull(where: Vector2, far: float, force: float, delta: float) -> void:
	for j in junk:
		if int(j.state) == 1:
			continue
		var gap: Vector2 = where - j.at
		var off := gap.length()
		if off < far:
			j.seen = true
			if off > 16.0:
				j.vel += gap / off * force * delta / sqrt(float(j.mass))
			j.vel *= exp(-(6.0 if off < 34.0 else 1.5) * delta)


## GAZ patlar, çevresini savurur.
func _pop(j: Dictionary) -> void:
	_out(j)
	j.left = 0.02
	play("patla", 1.4, 60)
	if not quiet:
		fx.ring(j.at, Color("c8f08a"), 84.0, 0.3)
	_push(j.at, 84.0, 330.0)


## BUZ kırılır, içinden üç parça çıkar.
func _crack(j: Dictionary) -> void:
	_out(j)
	j.left = 0.02
	play("don_biter", 1.1, 60)
	if junk.size() < MOST:
		for i in 3:
			_piece(randi() % 14, j.at + Vector2.from_angle(TAU * i / 3.0) * 12.0, {"vel": Vector2.from_angle(TAU * i / 3.0) * 120.0, "vz": 120.0, "z": 4.0, "worth": 1.4, "guest": j.guest})


func _hold(what: int, delta: float) -> void:
	var far := reach_of()
	match what:
		0:
			_push(pad.aim, 74.0 * far, 260.0 * delta)
		1:
			_pull(pad.aim, (150.0 if organ.evolved[1] else 118.0) * far, 1150.0 * force_of(), delta)
		2:
			_pull(pad.aim, 62.0 * far, 520.0, delta)
			for j in junk:
				if belly >= belly_size():
					_burp(pad.aim)
					break
				if int(j.state) != 1 and j.at.distance_to(pad.aim) < 25.0 * far and float(j.z) < 30.0 and float(j.born) > 0.3:
					if int(j.n) == ICE:
						_crack(j)
						break
					belly += 1
					_out(j, false, true)
		_:
			for j in junk:
				if int(j.state) == 0 and j.at.distance_to(pad.aim) < 88.0 * far:
					_shame(j, delta * 1.7 * (1.0 + power))


func belly_size() -> int:
	return 999 if organ.evolved[2] else 9 * (2 if baki("obur") else 1)


func _burp(where: Vector2) -> void:
	var size := mini(belly, 20)
	belly = 0
	if size == 0:
		return
	play("gol_gurk", 1.3 - 0.03 * size)
	_say(where, "GARK", Organ.TINT[2], 10 + size)
	_push(where, 60.0 + 5.0 * size, 240.0 + 14.0 * size)
	if not quiet:
		fx.ring(where, Organ.TINT[2], 60.0 + 5.0 * size, 0.35)


## Bakılan parça utanır, bacak çıkarıp kaçar.
func _shame(j: Dictionary, amount: float) -> void:
	j.seen = true
	j.shy = float(j.shy) + amount / sqrt(float(j.mass))
	if float(j.shy) < 1.0 or int(j.state) != 0:
		return
	j.state = 2
	j.vel = Vector2.ZERO
	play("zipla", 1.5 + randf() * 0.4, 60)
	if organ.evolved[3]:
		for other in junk:
			if int(other.state) == 0 and other.at.distance_to(j.at) < 44.0:
				other.shy = maxf(float(other.shy), 0.6)


## Bırakınca: her organ kendi işini, ikisi dikiliyse karışımın işini yapar.
func _release(where: Vector2, strong: float) -> void:
	if nest.on:
		nest.tickle(where, strong, _parts())
	var push := force_of() * strong
	if _angry and baki("hinc"):
		push *= 1.5
	var before: int = shot.hits
	for what in _parts():
		_let(what, where, push)
	var kind := -1
	if hand.size() == 2:
		kind = Organ.pair(hand[0], hand[1])
	elif hand.size() == 1 and hand[0] >= 10:
		kind = hand[0] - 10
	if kind >= 0 and strong > 0.45:
		_effect(kind, where, _way(where), push)
		if hand.size() == 2 and organ.sewn(self, kind):
			_born(kind, where)
	if strong >= 0.98 and has_up("kaygan") and not hand.is_empty():
		for i in 3 if combo("ordu") else 1:
			acts.append({"kind": "hayalet", "what": _parts()[0], "at": where, "vel": Vector2.from_angle(randf() * TAU) * 330.0, "t": 0.0, "life": 1.8, "wait": 0.0})
	if rule("tekrar") and not hand.is_empty():
		_echo.append({"left": 0.7, "at": where, "push": push * 0.8, "parts": _parts()})
	_angry = int(shot.hits) == before
	if hand.is_empty():
		_push(where, 40.0, 190.0 * strong)
		play("el_vur", 1.0)


## Hızlı sallarsan oraya, yavaşsan dışarıya.
func _way(where: Vector2) -> Vector2:
	if drift.length() > 140.0:
		return drift.normalized()
	return (where - MID).normalized() if where.distance_to(MID) > 6.0 else Vector2.RIGHT


func _let(what: int, where: Vector2, push: float) -> void:
	var far := reach_of()
	match what:
		0:
			_push(where, (70.0 + 52.0 * minf(1.0, push)) * far, 190.0 + 330.0 * push, drift.limit_length(500.0) / 900.0)
			acts.append({"kind": "nefes", "at": where, "t": 0.0, "life": 0.35, "r": (70.0 + 52.0 * minf(1.0, push)) * far})
			if organ.evolved[0]:
				_echo.append({"left": 0.28, "at": where, "push": push * 0.8, "parts": [-1]})
			play("firlat", 0.7 + 0.2 * push)
		1:
			var way := _way(where)
			for j in junk:
				if int(j.state) != 1 and j.at.distance_to(where) < 62.0 * far:
					_shove(j, (way + (j.at - where) * 0.006).normalized() * (330.0 + 290.0 * push) * sqrt(float(j.mass)))
					if organ.evolved[1]:
						j.sure = true
			acts.append({"kind": "atis", "at": where, "way": way, "t": 0.0, "life": 0.3})
			play("kalp", 1.1)
		2:
			_burp(where)
		3:
			for j in junk:
				if int(j.state) == 0 and j.at.distance_to(where) < 88.0 * far and float(j.shy) > 0.45:
					_shame(j, 1.0)
			play("me", 1.6)


## Karışımların (0-5) ve çiftlerin (6-9) işi.
func _effect(kind: int, where: Vector2, way: Vector2, push: float) -> void:
	var hard := clampf(push, 0.6, 2.2)
	match kind:
		0:  # KÖRÜK POMPASI: geniş bir rüzgâr topu, yolundakini götürür.
			acts.append({"kind": "top", "at": where, "vel": way * 520.0, "t": 0.0, "life": 0.9, "r": 44.0})
			play("roket", 0.8, 90)
		1:  # GAZ BALONU: üç balon en yakın parçaları alıp uçurur.
			for i in 3:
				acts.append({"kind": "gaz", "at": where, "vel": Vector2.from_angle(way.angle() + (i - 1) * 0.9) * 130.0, "t": 0.0, "life": 2.4, "load": []})
			play("hav", 1.6, 90)
		2:  # HAPŞIRIK: damlalar her yana.
			for i in 14:
				acts.append({"kind": "damla", "at": where, "vel": Vector2.from_angle(TAU * i / 14.0 + randf() * 0.2) * randf_range(330.0, 460.0), "t": 0.0, "life": 0.75})
			play("hapsu", 1.0, 90)
			jolt(2.0, 0.12)
		3:  # DEV YUMAK: yutar, yuvarlanır, sonunda dağılır.
			acts.append({"kind": "yumak", "at": where, "vel": way * 210.0, "t": 0.0, "life": 2.2, "size": 1.0})
			play("gol_yut", 0.8, 90)
		4:  # İLK BAKIŞTA AŞK: yakındakiler el ele çıkar.
			var list := _near(where, 150.0 * reach_of(), 4 + int(5.0 * hard))
			for j: Dictionary in list:
				j.love = 1
				j.state = 2
				j.vel = Vector2.ZERO
				j.seen = true
			play("al", 1.4, 90)
		5:  # ASİTLİ BAKIŞ: ışın parçadan parçaya atlar, eritir.
			var last := where
			for j: Dictionary in _near(where, 230.0, 3 + int(4.0 * hard)):
				acts.append({"kind": "isin", "at": last, "to": j.at, "t": 0.0, "life": 0.35})
				last = j.at
				_out(j, false, true)
			play("sihir", 0.8, 90)
		6:  # HORTUM
			acts.append({"kind": "hortum", "at": where, "vel": way * 120.0, "t": 0.0, "life": 3.0, "wait": 0.0})
			play("gol_buyu", 0.8, 90)
		7:  # ÇARPINTI
			acts.append({"kind": "carpinti", "at": where, "t": 0.0, "life": 1.4, "beat": 0, "push": hard})
		8:  # MİDE FESADI
			acts.append({"kind": "fesat", "at": MID, "t": 0.0, "life": 2.4, "room": 14})
			play("gol_gurk", 0.6, 90)
		_:  # KIRPMAYAN GÖZLER
			acts.append({"kind": "bakis", "at": where, "t": 0.0, "life": 1.0})
			play("kilit", 0.7, 90)


func _near(where: Vector2, far: float, most: int) -> Array[Dictionary]:
	var list := junk.filter(func(j: Dictionary) -> bool: return int(j.state) == 0 and j.at.distance_to(where) < far)
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_to(where) < b.at.distance_to(where))
	return list.slice(0, most)


## En kalabalık yer (hemşire ve uykudaki el oraya bakar).
func _crowd() -> Vector2:
	var best := MID
	var top := 0
	for j in junk:
		if int(j.state) != 0:
			continue
		var sum := 0
		for other in junk:
			if int(other.state) == 0 and other.at.distance_to(j.at) < 60.0:
				sum += 1
		if sum > top:
			top = sum
			best = j.at
	return best


func _born(kind: int, where: Vector2) -> void:
	hand.clear()
	crew = crew.filter(func(one: Dictionary) -> bool: return int(one.kind) in organ.saved)
	_nurse(kind, where)
	shout(Organ.name_of("kay_%d" % kind) + " İŞE BAŞLADI", RetroUI.ACCENT_AMBER)
	play("paket_dogdu", 0.8)
	jolt(4.0, 0.25)
	if not quiet:
		fx.ring(where, RetroUI.ACCENT_AMBER, 120.0, 0.5)
		fx.burst(where, RetroUI.ACCENT_AMBER, 24, 240.0)
	_keep()


## İçeride kalan organlar kendi kendine, zayıfça çalışır; hemşireler kenarda yürür.
func _step_organs(delta: float) -> void:
	var haste := 1.0 + up("mesai")
	for one in slots:
		one.beat = maxf(0.0, float(one.beat) - delta * 3.0)
		one.wait = float(one.wait) - delta * haste
		if int(one.what) < 0 or float(one.wait) > 0.0 or organ.runs < 6 or swap > 0.0:
			continue
		one.wait = randf_range(2.4, 3.4)
		one.beat = 1.0
		match int(one.what):
			0:
				_push(one.at, 66.0, 150.0)
			1:
				acts.append({"kind": "cek", "at": one.at, "t": 0.0, "life": 0.4, "r": 84.0})
			2:
				for j: Dictionary in _near(one.at, 34.0, 1):
					_out(j, false, true)
			_:
				for j: Dictionary in _near(one.at, 70.0, 2):
					_shame(j, 0.6)
	for one in crew:
		one.beat = maxf(0.0, float(one.beat) - delta * 2.0)
		one.turn = float(one.turn) + float(one.way) * delta * 0.22
		one.at = one.at.lerp(rim(one.turn, 1.11), minf(1.0, delta * 5.0))
		if finale.is_empty():
			one.wait = float(one.wait) - delta * haste * (2.0 if combo("pencere") else 1.0)
		if float(one.wait) <= 0.0 and organ.runs > 0 and swap <= 0.0:
			one.wait = 4.2
			one.beat = 1.0
			var goal := _crowd()
			_effect(one.kind, goal, (goal - one.at).normalized(), 0.8)


# ---------------------------------------------------------------- parçalar

func _step_junk(delta: float) -> void:
	var drag := 0.25 if rule("yercekimsiz") or _is("kola") else (1.2 if rule("yuvarla") else 2.1)
	var place := nest.place()
	if place >= 0:
		drag = minf(drag, float(Ic.INSIDES[place].drag))
	var limit := wall()
	for j: Dictionary in junk.duplicate():
		j.born = float(j.born) + delta
		if float(j.z) > 0.0 or float(j.vz) > 0.0:
			j.vz = float(j.vz) - 560.0 * delta
			j.z = maxf(0.0, float(j.z) + float(j.vz) * delta)
			if float(j.z) <= 0.0:
				j.vz = 0.0 if float(j.vz) > -170.0 or int(j.state) == 1 else -float(j.vz) * 0.35
		if int(j.state) == 1:
			j.left = float(j.left) - delta
			j.at += j.vel * delta
			j.turn = float(j.turn) + delta * 9.0
			continue
		if int(j.state) == 2:
			_run(j, delta)
			continue
		j.shy = maxf(0.0, float(j.shy) - 0.25 * delta)
		j.hot = maxf(0.0, float(j.hot) - delta)
		if tilt != Vector2.ZERO:
			j.vel += tilt * delta
			j.hot = maxf(float(j.hot), 0.1)
		var speed: float = j.vel.length()
		if speed > 4.0:
			j.vel *= exp(-drag * delta)
			j.at += j.vel * delta
			j.turn = float(j.turn) + j.vel.x * delta * 0.02
		if speed > 130.0:
			_bump(j, speed)
		var rate := edge(j.at)
		if rate >= 1.0:
			if speed > limit or j.has("sure") or _gate_at(j.at):
				_out(j)
				if speed < 220.0:
					j.vel = (j.at - MID).normalized() * 260.0
			else:
				var back: Vector2 = (MID - j.at).normalized()
				j.at = MID + (j.at - MID) / rate * 0.99
				j.vel = j.vel.bounce(back) * (0.95 if rule("yercekimsiz") else 0.5) + back * 20.0
				if speed > 70.0 and not quiet:
					art.dent(j.at)
		match int(j.n):
			GERM:
				if randf() < delta * 1.6:
					j.vel += Vector2.from_angle(randf() * TAU) * 90.0
				j.split = float(j.split) - delta
				if float(j.split) <= 0.0:
					j.split = randf_range(6.0, 10.0)
					if junk.size() < 48 and not j.guest:
						_piece(GERM, j.at + Vector2(8, 0), {"guest": true, "vel": Vector2(70, 0)})
			PHONE:
				if float(j.z) <= 0.0 and randf() < delta * 3.0:
					j.vz = 110.0
					j.vel += Vector2.from_angle(randf() * TAU) * 60.0
					play("cit", 1.8, 200)
	junk = junk.filter(func(j: Dictionary) -> bool: return int(j.state) != 1 or float(j.left) > 0.0)


## Hızlı parça önündekine çarpar, hızını paylaşır.
func _bump(j: Dictionary, speed: float) -> void:
	for other in junk:
		if int(other.state) != 0 or int(other.uid) == int(j.uid) or float(other.hot) > 0.75:
			continue
		var gap: Vector2 = other.at - j.at
		if gap.length_squared() < pow(float(j.r) + float(other.r) - 4.0, 2.0) and gap.dot(j.vel) > 0.0:
			other.hot = 0.9
			_shove(other, (gap.normalized() + j.vel / speed).normalized() * speed * 0.82 * float(j.mass))
			if not rule("yuvarla") and nest.place() != 1:
				j.vel *= 0.8
			return


## Utanan ya da âşık olan parça bacaklanıp kenara yürür.
func _run(j: Dictionary, delta: float) -> void:
	var way: Vector2 = (j.at - MID).normalized() if j.at.distance_to(MID) > 3.0 else Vector2.RIGHT
	j.at += way * (150.0 if int(j.love) == 0 else 115.0) * delta
	if int(j.love) == 1:
		# Yolda rastladığı da âşık olur.
		for other in junk:
			if int(other.state) == 0 and other.at.distance_to(j.at) < 22.0 and randf() < delta * 5.0:
				other.love = 1
				other.state = 2
				other.seen = true
	if edge(j.at) >= 1.02:
		j.vel = way * 190.0
		_out(j)


func _gate_at(where: Vector2) -> bool:
	if not has_up("fermuar"):
		return false
	var turn := (where - MID).angle()
	return absf(angle_difference(turn, gate)) < 0.34 or combo("kapi") and absf(angle_difference(turn, gate + PI)) < 0.34


# ---------------------------------------------------------------- uçuşan işler

func _step_acts(delta: float) -> void:
	for i in range(_echo.size() - 1, -1, -1):
		_echo[i].left = float(_echo[i].left) - delta
		if float(_echo[i].left) <= 0.0:
			var again := _echo[i]
			_echo.remove_at(i)
			for what: int in again.parts:
				if what < 0:
					_push(again.at, 130.0 * reach_of(), 190.0 + 300.0 * float(again.push))
					acts.append({"kind": "nefes", "at": again.at, "t": 0.0, "life": 0.35, "r": 130.0})
				elif what != 2:
					_let(what, again.at, again.push)
	for act: Dictionary in acts.duplicate():
		act.t = float(act.t) + delta
		_step_act(act, delta)
	acts = acts.filter(func(act: Dictionary) -> bool: return float(act.t) < float(act.life))


func _step_act(act: Dictionary, delta: float) -> void:
	match str(act.kind):
		"top":
			act.at += act.vel * delta
			for j in junk:
				if int(j.state) == 0 and float(j.hot) < 0.7 and j.at.distance_to(act.at) < float(act.r):
					_shove(j, act.vel.normalized() * 470.0 * sqrt(float(j.mass)) + (j.at - act.at) * 2.0)
		"gaz":
			act.at += act.vel * delta
			if act.load.size() < 4:
				for j: Dictionary in _near(act.at, 34.0, 1):
					j.state = 1
					j.left = 9.0
					act.load.append(j)
			for i in act.load.size():
				var j: Dictionary = act.load[i]
				j.at = act.at + Vector2.from_angle(TAU * i / 4.0 + float(act.t) * 3.0) * 15.0
				j.vel = Vector2.ZERO
				j.z = 14.0
				j.vz = 9.0
			if edge(act.at) >= 1.06 or float(act.t) >= float(act.life):
				act.t = 99.0
				for j: Dictionary in act.load:
					j.state = 0
					j.vel = act.vel.normalized() * 240.0
					_out(j)
				_push(act.at, 60.0, 260.0)
				play("patla", 1.6, 60)
				if not quiet:
					fx.ring(act.at, Color("c8f08a"), 60.0, 0.3)
		"damla":
			act.at += act.vel * delta
			for j in junk:
				if int(j.state) == 0 and float(j.hot) < 0.6 and j.at.distance_to(act.at) < 17.0:
					_shove(j, act.vel * 0.85)
					act.t = 99.0
					break
		"yumak":
			act.at += act.vel * delta
			if edge(act.at) > 0.86:
				act.vel = act.vel.bounce((MID - act.at).normalized())
				act.at = act.at.move_toward(MID, 5.0)
			for j in junk:
				if int(j.state) == 0 and j.at.distance_to(act.at) < 20.0 + 15.0 * float(act.size) and int(j.n) != ICE:
					act.size = minf(3.0, float(act.size) + 0.1)
					_out(j, false, true)
			if float(act.t) >= float(act.life):
				_push(act.at, 120.0, 430.0)
				play("patla", 0.8, 60)
				jolt(3.0, 0.2)
				if not quiet:
					fx.ring(act.at, Color("ff9fc0"), 120.0, 0.4)
		"hayalet":
			act.at += act.vel * delta
			if edge(act.at) > 0.96:
				act.vel = act.vel.bounce((MID - act.at).normalized())
				act.at = act.at.move_toward(MID, 6.0)
			act.wait = float(act.wait) - delta
			if float(act.wait) <= 0.0:
				act.wait = 0.3
				_push(act.at, 58.0, 300.0)
		"hortum":
			act.at += act.vel * delta
			if edge(act.at) > 0.7:
				act.vel = (MID - act.at).normalized().rotated(randf_range(-0.9, 0.9)) * 130.0
			_pull(act.at, 130.0, 900.0, delta)
			act.wait = float(act.wait) - delta
			if float(act.wait) <= 0.0:
				act.wait = 0.16
				for j: Dictionary in _near(act.at, 40.0, 2):
					j.vz = 170.0
					j.sure = true
					_shove(j, Vector2.from_angle(randf() * TAU) * 520.0 * float(j.mass))
		"carpinti":
			if int(float(act.t) / 0.42) >= int(act.beat):
				act.beat = int(act.beat) + 1
				_push(act.at, 190.0, 300.0 + 120.0 * float(act.push))
				play("kalp", 0.8 + 0.15 * int(act.beat), 60)
				jolt(3.0, 0.14)
				if not quiet:
					fx.ring(act.at, Organ.TINT[1], 190.0, 0.4)
		"fesat":
			# Yeşil dalga alttan yukarı çıkar, değdiğini eritir.
			var line := MID.y + HALF.y - 2.0 * HALF.y * float(act.t) / float(act.life)
			for j in junk:
				if int(act.room) > 0 and int(j.state) == 0 and absf(j.at.y - line) < 9.0:
					act.room = int(act.room) - 1
					_out(j, false, true)
		"bakis":
			for j in junk:
				if int(j.state) == 0:
					j.vel *= exp(-12.0 * delta)
			if float(act.t) >= float(act.life):
				for j: Dictionary in _near(act.at, 270.0, 12):
					_shame(j, 3.0)
				play("boss_glitch", 1.4, 60)
		"cek":
			_pull(act.at, float(act.r), 420.0, delta)
		"topla":
			for j in junk:
				if int(j.state) == 0:
					j.vel = (act.at - j.at).limit_length(60.0) * 6.0 / sqrt(float(j.mass))
					j.hot = 0.8
					j.seen = true
		"bosal":
			# Tıkaç çıkınca herkes aynı delikten kaçar.
			for j in junk:
				if int(j.state) == 0 and j.at.distance_to(act.at) < 170.0:
					j.vel += (act.at - j.at).normalized() * 1050.0 * delta
					j.hot = 0.5
					if j.at.distance_to(act.at) < 30.0:
						_out(j)


# ---------------------------------------------------------------- SON

func _last(kind: int, where: Vector2) -> void:
	hand.clear()
	power = 0.0
	if not wild():
		crew = crew.filter(func(one: Dictionary) -> bool: return int(one.kind) != kind and int(one.kind) != 5 - kind)
		organ.saved = organ.saved.filter(func(which: int) -> bool: return which != kind and which != 5 - kind)
	finale = {"kind": kind, "t": 0.0, "beat": 0, "at": where, "wild": wild()}
	shot = {"hits": 0}
	note("son_%d" % kind)
	shout(Organ.name_of("son_%d" % kind), RetroUI.ACCENT_AMBER)
	play("buyuk_surum", 0.9)
	jolt(6.0, 0.4)
	_rain(20)
	if not wild():
		_keep()


func _rain(count: int) -> void:
	for i in count:
		if junk.size() < MOST:
			_piece(randi() % 14, _spot(), {"guest": true, "z": 90.0 + i * 5.0})


## Dev yatak soldan sağa yürür, her adımı yer sarsar.
func walker_at(t: float) -> Vector2:
	return Vector2(lerpf(-60.0, 700.0, clampf(t / 3.3, 0.0, 1.0)), 210.0)


func _step_finale(delta: float) -> void:
	if finale.is_empty():
		return
	finale.t = float(finale.t) + delta
	var t: float = finale.t
	var beat := int(t / 0.42)
	var fresh_beat := beat > int(finale.beat)
	finale.beat = maxi(beat, int(finale.beat))
	match int(finale.kind):
		0:
			var at := walker_at(t)
			for j in junk:
				if int(j.state) == 0 and absf(j.at.x - at.x) < 26.0:
					_shove(j, Vector2(330, randf_range(-420, 420)))
					_out(j)
			if fresh_beat:
				_push(at, 170.0, 330.0)
				play("tas", 0.7, 60)
				jolt(4.0, 0.16)
		1:
			# Gökten organ yağar; her biri düştüğü yerde kendi işini yapar.
			if fresh_beat and t < 3.2:
				for i in 2:
					var what := randi() % 4
					var at := _spot()
					acts.append({"kind": "dusen", "what": what, "at": at, "t": 0.0, "life": 0.5})
					_echo.append({"left": 0.5, "at": at, "push": 1.3, "parts": [what if what != 2 else -1]})
				play("top", 0.7 + 0.1 * (beat % 5), 60)
		_:
			# Karın dışa döner: üç dalgada her şey dışarı.
			if fresh_beat and beat % 2 == 0 and t < 3.3:
				_push(MID, 330.0, 640.0)
				for j in junk:
					j.sure = true
				play("patla", 0.7 + 0.1 * beat, 60)
				jolt(5.0, 0.2)
				if not quiet:
					fx.ring(MID, Color("ff9fb0"), 260.0, 0.5)
				if t < 2.4:
					_rain(14)
	if t > 3.6:
		finale = {}
		_earn(MID, 12.0 * _rate(), true)
		play("nakavt", 1.0)
		jolt(5.0, 0.3)


# ---------------------------------------------------------------- ucubeler, hırsız, şok

func _step_extras(delta: float) -> void:
	if has_up("bacak"):
		_leg_wait -= delta
		if _leg_wait <= 0.0:
			_leg_wait = 2.2
			for j: Dictionary in _near(_spot(), 90.0, 1):
				j.self = true
				_shame(j, 9.0)
	if has_up("gidik"):
		_laugh_wait -= delta
		if _laugh_wait <= 0.0:
			_laugh_wait = 6.0
			_giggle(2.0 if combo("kahkaha") else 1.0)
	if has_up("fermuar"):
		gate += delta * 0.12
		_gate_wait -= delta
		if _gate_wait <= 0.0:
			_gate_wait = 5.0
			if junk.size() < 50:
				_piece(randi() % 14, rim(gate, 0.94), {"guest": true, "vel": (MID - rim(gate, 0.94)).normalized() * 150.0})
	if rule("miknatis") and hand.size() + int(_pressed) > 0:
		for j in junk:
			if int(j.state) == 0 and j.at.distance_to(pad.aim) < 170.0:
				j.vel += (pad.aim - j.at).normalized() * 70.0 * rule_power() * delta
	if rule("kavga"):
		_fight_wait -= delta
		if _fight_wait <= 0.0:
			_fight_wait = 1.3
			_fight()
	if not thief.is_empty():
		_step_thief(delta)


func _giggle(hard: float) -> void:
	laugh = 0.6
	play("boss_laf", 1.8, 200)
	for j in junk:
		if int(j.state) == 0:
			j.vz = randf_range(110.0, 180.0)
			_shove(j, ((j.at - MID).normalized() + Vector2.from_angle(randf() * TAU) * 0.6) * 170.0 * hard)


func _fight() -> void:
	for j in junk:
		if int(j.state) != 0 or int(j.n) >= CORK or float(j.size) > 1.7:
			continue
		for foe in junk:
			if int(foe.state) == 0 and int(foe.n) < CORK and int(foe.uid) != int(j.uid) and foe.at.distance_to(j.at) < 30.0:
				j.worth = minf(9.0, (float(j.worth) + float(foe.worth)) * 1.2)
				j.size = minf(1.8, float(j.size) + 0.18)
				foe.state = 1
				foe.left = 0.0
				_say(j.at, "YUTTU", RetroUI.ACCENT_RED, 9)
				return


func _step_thief(delta: float) -> void:
	thief.t = float(thief.t) + delta
	if thief.away:
		thief.at += (thief.home - thief.at).normalized() * 230.0 * delta
		if thief.at.distance_to(thief.home) < 12.0:
			thief = {}
		return
	var goal: Vector2 = slots[thief.slot].at if int(thief.slot) < slots.size() else MID
	if thief.at.distance_to(goal) > 10.0:
		thief.at += (goal - thief.at).normalized() * 105.0 * delta
	elif float(thief.t) > 7.5:
		thief.away = true
		if int(thief.slot) < slots.size() and int(slots[thief.slot].what) >= 0:
			thief.what = slots[thief.slot].what
			slots[thief.slot].what = -1
			_say(goal, "BENİMDİ!", RetroUI.ACCENT_RED, 13)
			play("kay", 0.8)


func _hit_thief() -> void:
	if thief.away:
		return
	thief.away = true
	_earn(thief.at, 9.0 * _rate(), true)
	note("hirsiz", thief.at)
	_say(thief.at, "ELİNİ ÇEK", RetroUI.ACCENT_AMBER, 15)
	play("tokat", 1.0)
	jolt(3.0, 0.2)


func _shock() -> void:
	var where: Vector2 = pads.at
	pads.hits = int(pads.hits) + 1
	_push(where, 210.0, 470.0)
	play("cit", 0.7)
	play("patla", 1.0)
	jolt(4.0, 0.22)
	_say(where, ["", "ÜÇ", "İKİ", "BİR"][mini(3, int(pads.hits))], Color("ffe27a"), 18)
	if not quiet:
		fx.ring(where, Color("ffe27a"), 210.0, 0.4)
	if int(pads.hits) >= 3:
		_earn(where, 10.0 * _rate(), true)
		note("sok", where)
		pads = {}
	else:
		pads.at = rim(randf() * TAU, 0.55)


# ---------------------------------------------------------------- olaylar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


func _step_event(delta: float) -> void:
	if nest.on:
		return
	if _event.is_empty():
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and organ.runs >= 30:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _is("rontgen"):
		xray = 100.0 + pingpong(clock * 140.0, 468.0)
		for j in junk:
			if int(j.n) == HIDDEN and not j.seen and absf(float(j.at.x) - xray) < 44.0:
				j.seen = true
	else:
		xray = -1.0
	if _event_tick <= 0.0:
		if _is("uyan"):
			_event_tick = 2.6
			tilt = Vector2.from_angle(randf() * TAU) * 300.0
			play("tas", 0.6)
			jolt(3.0, 0.3)
		if _is("gidik"):
			_event_tick = 1.5
			_giggle(1.0)
	if _event_left <= 0.0:
		_event = {}
		_also = ""
		xray = -1.0
		tilt = Vector2.ZERO
		pads = {}
		_event_next = randf_range(15.0, 21.0) * rush()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	xray = -1.0
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"hapsirik":
			for j in junk:
				if int(j.state) == 0:
					j.vz = randf_range(190.0, 280.0)
					_shove(j, Vector2.from_angle(randf() * TAU) * 180.0)
			_rain(16)
			play("hapsu", 0.8)
			jolt(5.0, 0.3)
		"mikrop":
			var from := rim(randf() * TAU, 0.7)
			for i in 18:
				if junk.size() < MOST:
					_piece(GERM, from + Vector2.from_angle(TAU * i / 18.0) * randf_range(6.0, 40.0), {"guest": true, "vz": 120.0, "z": 5.0})
		"kalp":
			pads = {"at": rim(randf() * TAU, 0.5), "hits": 0}
			play("kalp", 0.6)
		"hirsiz":
			var home := rim(PI if randf() < 0.5 else 0.0, 1.5)
			var full: Array[int] = []
			for i in slots.size():
				if int(slots[i].what) >= 0:
					full.append(i)
			thief = {"at": home, "home": home, "slot": 99 if full.is_empty() else full.pick_random(), "t": 0.0, "away": false, "what": -1}
		"telefon":
			_piece(PHONE, MID, {"guest": true, "z": 140.0})
		"rontgen":
			for i in 3:
				if junk.size() < MOST:
					_piece(HIDDEN, _spot(), {"guest": true})
		"kola":
			_rain(8)
			play("gol_yuz", 0.8)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["gidik", "hapsirik"], ["mikrop", "kola"], ["uyan", "hapsirik"], ["telefon", "gidik"], ["kola", "hapsirik"], ["uyan", "mikrop"]]


var _wild_last := false


func wild_ready() -> bool:
	return not nest.on and (finale.is_empty() or bool(finale.get("wild", false)))


func wild_start() -> void:
	_wild_last = false
	power = 0.0
	_pressed = false
	swap = 1.0
	cheer = 0.0
	if hand.is_empty():
		hand.assign([0, 1])
	play("kaydir", 0.6)


func wild_beat(n: int) -> void:
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	_also = ""
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	if n >= 5 and not _wild_last:
		_wild_last = true
		_last(2, MID)
	else:
		_effect([6, 7, 9, 0, 2][n % 5], _crowd(), Vector2.from_angle(randf() * TAU), 1.4)
	jolt(2.0 + n, 0.3)


func wild_end() -> void:
	_wild_last = false
	_also = ""
	_event = {}
	xray = -1.0
	_event_next = 18.0
	tilt = Vector2.ZERO
	pads = {}
	swap = 1.0
	_admit()
	last_skin = 6


func wild_skip() -> void:
	_wild_last = false
	nest.stop()
	finale = {}
	organ.runs = maxi(organ.runs, 30)
	_opened_new()


# ---------------------------------------------------------------- robot

var _bot_wait := 0.5
var _bot_mode := 0
var _bot_goal := Vector2.ZERO
var _bot_hold := 0.0
var _bot_uses := 0
var _bot_taps := 0


## Orta karar oyuncu: bir organ alır, birkaç basış sonra ikincisini diker, kalabalığın iç yanına gidip basılı tutar, bırakır.
func bot(delta: float) -> void:
	_bot_wait -= delta
	pad.fire = _bot_mode == 2
	if not finale.is_empty() or swap > 0.3 or nest.busy():
		pad.fire = false
		_bot_mode = 0
		return
	match _bot_mode:
		0:
			if _bot_wait > 0.0:
				return
			_bot_think()
		1:
			# Hedefe git, bas.
			pad.aim = pad.aim.move_toward(_bot_goal, 620.0 * delta)
			if pad.aim.distance_to(_bot_goal) < 3.0:
				pad.tap = true
				pad.fire = true
				_bot_mode = 2
		2:
			_bot_hold -= delta
			if _bot_hold <= 0.0:
				pad.fire = false
				_bot_uses += 1
				_bot_mode = 0
				_bot_wait = randf_range(0.12, 0.35)
		3:
			# Organa çift tık.
			pad.aim = pad.aim.move_toward(_bot_goal, 620.0 * delta)
			if pad.aim.distance_to(_bot_goal) < 3.0 and _bot_wait <= 0.0:
				pad.tap = true
				_bot_taps += 1
				_bot_wait = 0.16
				if _bot_taps >= 2:
					_bot_mode = 0
					_bot_uses = 0
					_bot_wait = 0.3


func _bot_think() -> void:
	if nest.on and nest.phase == "kapi":
		_bot_double(MID)
		return
	if nest.on and nest.level == Ic.DEEP:
		_bot_go(MID + Vector2.from_angle(randf_range(-0.5, 0.5)) * 96.0, randf_range(0.45, 0.8))
		return
	if not pads.is_empty():
		_bot_go(pads.at, 0.1)
		return
	for one in crew:
		for other in crew:
			if int(one.kind) + int(other.kind) == 5 and int(one.kind) != int(other.kind) and hand.is_empty():
				_bot_double(one.at)
				return
		if hand.size() == 1 and hand[0] >= 10 and hand[0] - 10 + int(one.kind) == 5:
			_bot_double(one.at)
			return
	var full := slots.filter(func(one: Dictionary) -> bool: return int(one.what) >= 0)
	if not full.is_empty() and (hand.is_empty() or hand.size() == 1 and (_bot_uses >= 3 and organ.runs > 8 or hand[0] >= 10) or _bot_uses >= 9):
		_bot_double(full.pick_random().at)
		return
	var spot := _crowd()
	if not thief.is_empty() and not thief.away:
		spot = thief.at
	var parts := _parts()
	if 0 in parts and not 1 in parts:
		spot = spot.move_toward(MID, 26.0)
	_bot_go(spot, randf_range(0.45, 0.8))


func _bot_go(where: Vector2, hold: float) -> void:
	_bot_goal = where
	_bot_hold = hold
	_bot_mode = 1


func _bot_double(where: Vector2) -> void:
	_bot_goal = where
	_bot_taps = 0
	_bot_wait = 0.0
	_bot_mode = 3


func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim])


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	organ.runs = maxi(organ.runs, Organ.OPEN_AT[3])
	_opened_new()
	organ.xp.fill(Organ.XP[1])
	organ.saved.clear()
	crew.clear()
	acts.clear()
	junk.clear()
	hand.clear()
	_admit()
	for j in junk:
		j.z = 0.0
		j.born = 1.0
	match what:
		"matruska":
			hand.assign([0, 1])
			note(Organ.entry_of(0))
			junk.clear()
			nest.start()
		"karisim":
			hand.assign([0, 1])
			note(Organ.entry_of(0))
			for one in slots:
				if int(one.what) < 2:
					one.what = -1
		"cift":
			hand.assign([1])
		"evrim":
			organ.xp.fill(Organ.XP[2])
			for i in 4:
				game.progress.boards["ameliyat:" + Organ.NEED[i]] = maxi(1, lv(Organ.NEED[i]))
			organ.mature(self)
			hand.assign([0])
			slots[0].what = -1
		"kay":
			for i in 3:
				organ.saved.append(i)
				note("kay_%d" % i)
				_nurse(i)
				crew[i].turn = -2.2 + i * 1.1
				crew[i].at = rim(crew[i].turn, 1.11)
		"son0", "son1", "son2":
			var kind := int(what.right(1))
			for i in 2:
				var which := kind if i == 0 else 5 - kind
				organ.saved.append(which)
				note("kay_%d" % which)
				_nurse(which)
				crew[i].turn = -2.0 + i * 0.9
				crew[i].at = rim(crew[i].turn, 1.11)
				crew[i].way = 0.15
	shot = {"hits": 0}
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return "hasta %d  çıkan %d  içeride %d  el %s  yer %s  deneyim %s  dikiş %s  hemşire %s  olay %s" % [patients, organ.runs, left_inside(), hand, slots.map(func(one: Dictionary) -> int: return one.what), organ.xp, organ.glue, organ.saved, _event.get("id", "-")]


func _draw() -> void:
	art.draw()
