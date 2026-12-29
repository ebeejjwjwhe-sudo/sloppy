extends W3Kat
## KAT 16, KIRIK DÖKÜK NAKLİYAT: YÜKÜN ARACINDIR. Yoldaki organı TUT, kamyona TAK; baktığı yöne göre işe başlar (w3_nakliyat_parca.gd JOBS16).
## Kamyon kare bir sandıktır, devrilince her organ yeni yönünün işini yapar. Yüzü eksik eve doğru organı verince para gelir, ama parça gider.
## Sağ tık KORNA: hepsi birden çalışır, yan yana duranlar karışır. Sandığa tıkla: bir tur devrilir. Görünüş: w3_nakliyat_cizim.gd.
## Dünya sonsuz sağa gider; `at` dünyadaki yerdir, cam ekranın sol üst köşesi.

const Parca := preload("res://scripts/w3/kat/w3_nakliyat_parca.gd")
const Cizim := preload("res://scripts/w3/kat/w3_nakliyat_cizim.gd")
const Tasin := preload("res://scripts/w3/kat/w3_nakliyat_tasin.gd")
const RECIPES := Parca.RECIPES
const DEMOS: Array[Dictionary] = [
	{"id": "tasin", "name": "EV TAŞINIYOR: SOKAK PEŞİNE TAKILIR"},
	{"id": "dolu", "name": "DÖRT ORGAN, DOLU KAMYON"},
	{"id": "devril", "name": "DEVRİL: HERKES İŞ DEĞİŞTİRİR"},
	{"id": "korna", "name": "KORNA HAZIR, ÜÇ KARIŞIM"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ ORGANLAR"},
	{"id": "kay", "name": "ÜÇ DEMİRBAŞ TAKILI"},
	{"id": "son0", "name": "SON: ASFALT YİYEN KAMYON"},
	{"id": "son1", "name": "SON: UÇAN NAKLİYAT"},
	{"id": "son2", "name": "SON: KAPIYA GELEN SOKAK"},
]

const NAME := "KIRIK DÖKÜK NAKLİYAT"
const ICON := ["nk_kamyon", 0, 0.8, 1]
const HOW: Array[String] = [
	"Organı TUT, kamyona TAK. Altta teker olur, önde far, arkada motor.",
	"Yüzü eksik eve o organı ver. Uzun yol gelen çok öder, ama parça gider.",
	"Sağ tık KORNA: hepsi çalışır, yan yana iki organ karışır.",
	"Sandığa tıkla ya da [A] iki kez: devrilir, işler değişir. [A] [D] fren, gaz.",
]
const COUNT := "Teslim edilen organ"
const SHOW := {
	"verb": "ORGANI TAK, EVE GÖTÜR", "pay": "Yüzü eksik ev, aldığı organa para verir.",
	"steps": [["tut", "Yoldaki organı tut"], ["birak", "Kamyonun üstüne bırak, takılsın"], ["surukle", "Sök, yüzü eksik eve ver"]],
	"time": 13.0, "warm": 2, "goal": "2 organ teslim et",
}
const JOBS: Array[Dictionary] = [
	{"id": "teslim", "text": "5 organ teslim et", "need": 5, "did": "Teslim edilen", "how": [["bak", "Evin yüzünde ne eksik?"], ["surukle", "Kamyondan sök, yüzüne bırak"]]},
	{"id": "is", "text": "Organlara 5 ayrı iş yaptır", "need": 5, "most": true, "did": "Bilinen iş", "how": [["surukle", "Alta tak: teker"], ["surukle", "Öne tak: far"], ["surukle", "Arkaya tak: motor"]]},
	{"id": "takla", "text": "Kamyonu 8 kez devir", "need": 8, "did": "Takla", "how": [["tikla", "Kamyonun sandığına tıkla"], ["bak", "Devrilince organların işi değişir"]]},
	{"id": "karisim", "text": "3 ayrı karışım yap", "need": 3, "most": true, "did": "Ayrı karışım", "how": [["surukle", "İki organı yan yana tak"], ["sag", "Korna çal, karışsınlar"]]},
	{"id": "tam", "text": "3 kez TAM FİYAT al", "need": 3, "did": "Tam fiyat", "how": [["bak", "Organ kamyonda gezdikçe pahalanır"], ["surukle", "Halkası dolunca teslim et"]]},
	{"id": "semt", "text": "2 semt geç", "need": 2, "did": "Geçilen semt", "how": [["ad", "[D] gaza bas"], ["surukle", "Alta organ tak, teker olsun"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "BİNALAR SIRTINA BİNDİ", "text": "Adresler bacaklandı, kamyonun üstüne çıkıyor! Kuleye hangi organı bıraksan alır. Sonunda kule yıkılacak.", "wait": "KAMYON DURULSUN, BİNALAR BİNECEK"}
const PEEK := {"sheet": "nk_organ", "frame": 3, "frames": 2, "line": "Üst kata kargonuz var. İçinde ben varım."}

const BOARD: Array[Dictionary] = [
	{"id": "ucret", "name": "NAVLUN", "text": "Her iş ve teslimat daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "nk_yol", "frame": 7},
	{"id": "hiz", "name": "YAĞLI DİNGİL", "text": "Kamyon daha hızlı gider.", "cost": 8.0, "grow": 1.6, "most": 6, "value": 0.08, "unit": "x", "sheet": "nk_organ", "frame": 1},
	{"id": "istif", "name": "AYAKTA YOLCU", "text": "Kamyona bir organ daha sığar.", "cost": 10.0, "grow": 1.75, "most": 6, "value": 1.0, "unit": "+", "base": 5.0, "sheet": "nk_yol", "frame": 12},
	{"id": "korna", "name": "HAVALI KORNA", "text": "Korna daha çabuk dolar.", "cost": 11.0, "grow": 1.62, "most": 6, "value": 0.25, "unit": "-sn", "base": 4.0, "sheet": "nk_yol", "frame": 16},
	{"id": "paket", "name": "KOLİ BOLLUĞU", "text": "Yola daha çok koli dökülür.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 1.0, "unit": "+", "base": 4.0, "sheet": "nk_yol", "frame": 6},
	{"id": "kidem", "name": "YOL PARASI", "text": "Uzun yol gelen organ daha pahalıya gider.", "cost": 14.0, "grow": 1.65, "most": 5, "value": 0.06, "unit": "x", "base": 0.3, "sheet": "nk_ev", "frame": 0},
	{"id": "zincir", "name": "KORNA ZİNCİRİ", "text": "Bir kornada bir karışım daha.", "cost": 30.0, "grow": 3.0, "most": 2, "value": 1.0, "unit": "+", "base": 1.0, "sheet": "nk_simge", "frame": 7},
	{"id": "staj", "name": "ŞOFÖR OKULU", "text": "Organlar daha çabuk büyür, demirbaşlar daha sık çalışır.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "nk_simge", "frame": 18},
	{"id": "tampon", "kind": "u", "name": "TRAMBOLİN TAMPON", "text": "Kamyon her sert inişte bir daha zıplar.", "bad": "Tekerler yolun yarısını havada geçirir.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 10.0, "value": 1.0, "unit": "+", "sheet": "nk_yol", "frame": 11},
	{"id": "kacak", "kind": "u", "name": "KAÇAK YOLCU", "text": "Yoldaki organlar kendi kendine biner.", "bad": "Nereye oturacağını onlar seçer.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 20.0, "value": 1.0, "unit": "+", "sheet": "nk_organ", "frame": 9},
	{"id": "romork", "kind": "u", "name": "HAYALET RÖMORK", "text": "Arkandan saydam bir kamyon gelir, kaçırdığın koliyi toplar.", "bad": "Kamyon onda bir yavaşlar.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 32.0, "value": 1.0, "unit": "+", "sheet": "nk_kamyon", "frame": 1},
	{"id": "iade", "kind": "u", "name": "İADE GELDİ", "text": "Teslim ettiğin üç organdan biri evden kaçıp kamyona döner.", "bad": "Müşteri yüzde on beş az öder.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 46.0, "value": 1.0, "unit": "+", "sheet": "nk_ev", "frame": 2},
	{"id": "takla", "kind": "u", "name": "TAKLACI ŞASİ", "text": "Kamyon yedi saniyede bir kendi devrilir, devrilmek para öder.", "bad": "Kimse işinde uzun kalamaz.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 62.0, "value": 1.0, "unit": "+", "sheet": "nk_kamyon", "frame": 0},
	{"id": "oto", "kind": "u", "name": "KORNA KENDİ ÇALIYOR", "text": "Korna sekiz saniyede bir kendiliğinden de çalar.", "bad": "Senin kornan dörtte bir geç dolar.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 80.0, "value": 1.0, "unit": "+", "sheet": "nk_yol", "frame": 23},
]

## Yoldaki şeyler: sıra nk_yol ile aynı (0-5 engel, sonra koliler ve kuş).
const THINGS: Array[Dictionary] = [
	{"id": "yigin", "name": "TERK EDİLMİŞ KOLİLER", "text": "Üstünde 'komşuya bırakıldı' yazıyor. Komşu yok.", "rare": 0, "sheet": "nk_yol", "frame": 0},
	{"id": "koni", "name": "BAKAN KONİ", "text": "Yol çalışması yok. Yalnızca bakıyor.", "rare": 0, "sheet": "nk_yol", "frame": 1},
	{"id": "cop", "name": "SOKAK KONTEYNERİ", "text": "İçinden parti şapkası çıktı.", "rare": 0, "sheet": "nk_yol", "frame": 2},
	{"id": "araba", "name": "ÇİFT PARK", "text": "'İki dakikaya geliyorum' yazmış. 2019.", "rare": 1, "sheet": "nk_yol", "frame": 3},
	{"id": "koltuk", "name": "YOL ORTASI KOLTUĞU", "text": "Trafik uzun sürünce koymuşlar.", "rare": 1, "sheet": "nk_yol", "frame": 4},
	{"id": "levha", "name": "ŞÜPHELİ LEVHA", "text": "Dikkat: ileride sen varsın.", "rare": 1, "sheet": "nk_yol", "frame": 5},
	{"id": "koli", "name": "İSİMSİZ KOLİ", "text": "İçinde bir küçük koli var. Onun içinde de.", "rare": 0, "sheet": "nk_yol", "frame": 6},
	{"id": "altin", "name": "ALTIN KOLİ", "text": "Kırılacak eşya. Kırıldı.", "rare": 2, "sheet": "nk_yol", "frame": 7},
	{"id": "kus", "name": "KARGOCU GÜVERCİN", "text": "Rakip firma. Benzin gideri yok.", "rare": 1, "sheet": "nk_yol", "frame": 8},
]
const DEX_REST: Array[Dictionary] = [
	{"id": "trambolin", "name": "ÇUKURDAN ÇIKAN", "text": "Belediye çukura trambolin koymuş. Ucuza gelmiş.", "rare": 1, "sheet": "nk_yol", "frame": 11},
	{"id": "havada", "name": "HAVADA İKİ TAKLA", "text": "İnince aynı yöne bakıyordu. Kimse inanmadı.", "rare": 3, "sheet": "nk_kamyon", "frame": 1},
	{"id": "dolu", "name": "DOKUZ KİŞİLİK SANDIK", "text": "Ruhsatta üç yazıyor.", "rare": 3, "sheet": "nk_kamyon", "frame": 0},
	{"id": "basket", "name": "KAPIYA FIRLATTIM", "text": "İmza yerine alkış aldı.", "rare": 2, "sheet": "nk_ev", "frame": 1},
	{"id": "musteri", "name": "YÜZÜ TAMAMLANDI", "text": "Üç gözü var. Memnun, beş yıldız verdi.", "rare": 3, "sheet": "nk_yol", "frame": 18},
	{"id": "tasin", "name": "YENİ SİTE", "text": "Sokak taşındı. Kapıcı da var, o eskiden koniydi.", "rare": 3, "sheet": "nk_ev", "frame": 4},
]
const DEX: Array[Dictionary] = THINGS + DEX_REST + Parca.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "SANDIK YUVARLANIR", "text": "Kamyon kolay devrilir, her devrilme koli saçar."},
	"buyume": {"name": "YOLDA BÜYÜR", "text": "Organ uzun yolda şişer, tam fiyatı daha yüksektir."},
	"tekrar": {"name": "KORNA YANKISI", "text": "Korna yarım saniye sonra zayıf bir daha çalar."},
	"bulasma": {"name": "KAZA BULAŞIR", "text": "Kırılan engel yanındakini de kırar."},
	"kavga": {"name": "ENGEL ENGELİ YUTTU", "text": "Çarpışan iki engel birleşir, iki kat öder."},
	"miknatis": {"name": "KOLİLER YAPIŞTI", "text": "Yakındaki koliler kamyona gelir."},
	"yercekimsiz": {"name": "HAVADA TESLİMAT", "text": "Kamyon havada uzun kalır, takla atar."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "salto", "a": "tampon", "b": "hiz", "name": "ÇİFTE SALTO", "text": "Havada dönen kamyon her turda iki kat öder."},
	{"id": "duzen", "a": "kacak", "b": "istif", "name": "SIRAYA GEÇİN", "text": "Kaçak yolcu eşinin yanına oturur."},
	{"id": "konvoy", "a": "romork", "b": "paket", "name": "KONVOY", "text": "Römorkun topladığı koli altın sayılır."},
	{"id": "sadik", "a": "iade", "b": "kidem", "name": "SADIK YOLCU", "text": "Geri dönen organ yolunun yarısını hatırlar."},
	{"id": "topac", "a": "takla", "b": "staj", "name": "TOPAÇ EĞİTİMİ", "text": "Her devrilme bütün organları biraz büyütür."},
	{"id": "bando", "a": "oto", "b": "zincir", "name": "BANDO", "text": "Kendi çalan korna da bütün karışımları yapar."},
	{"id": "sirk", "a": "korna", "b": "korku:ozcekim", "name": "KORKU TÜNELİ TURU", "text": "Korna çalınca yoldaki engeller korkudan havaya sıçrar."},
]

const BAKI: Dictionary = {
	"istif": {"need": "istif", "name": "İSTİF USTASI", "text": "Altı organdan fazlasını taşırken teslimat dörtte bir fazla öder."},
	"hinc": {"need": "ucret", "name": "BU SEFER ÇEKİL", "text": "Çarptığın engelden sonraki üç saniye her şey yarı güç fazla öder."},
	"uyku": {"need": "hiz", "name": "OTOMATİK PİLOT", "text": "Üç saniye dokunmazsan kamyon doğru organı kendisi teslim eder."},
	"kibir": {"need": "kidem", "name": "ÖZEL ŞOFÖR", "text": "Tam fiyatla giden organ üçte bir fazla öder."},
	"obur": {"need": "paket", "name": "YOLLUK", "text": "Her yirminci koli on kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "yokus", "name": "DİK YOKUŞ", "text": "Ağzı alta tak, asfaltı ısırarak tırmansın", "time": 14.0, "tint": "8fe07a"},
	{"id": "trafik", "name": "TERS ŞERİT", "text": "Herkes üstüne geliyor. Öne ağız ya da el koy", "time": 13.0, "tint": "ff7a6a"},
	{"id": "kopru", "name": "KÖPRÜLER YIKIK", "text": "Üste el tak, askılara tutunsun", "time": 14.0, "tint": "ffcf3a"},
	{"id": "kasirga", "name": "KASIRGA", "text": "Kamyon dönüp duruyor, koliler havada", "time": 11.0, "tint": "a8e8ff"},
	{"id": "dev", "name": "YÜZÜ EKSİK MÜŞTERİ", "text": "Yanında koşuyor. Yüzüne dört organ tak, ne olursa", "time": 18.0, "tint": "ffcfa0"},
	{"id": "altin", "name": "ZENGİN MAHALLE", "text": "Evler üç kat ödüyor", "time": 14.0, "tint": "ffd95a"},
	{"id": "bavul", "name": "BAVUL PATLADI", "text": "Gökten organ yağıyor. Tut, tak", "time": 11.0, "tint": "c79bff"},
	{"id": "kantar", "name": "KANTAR VAR", "text": "Sonunda tartılacaksın. Doldurabildiğin kadar doldur", "time": 13.0, "tint": "d8e8ff"},
	{"id": "gecit", "name": "ALÇAK ÜST GEÇİT", "text": "Üstteki organlar köprüye sürtüp öne fırlar, engelleri yıkar", "time": 13.0, "tint": "ffaa44"},
]

const PAY := 0.05
const HALF := 30.0
## Organın merkezi sandığın kenarından bu kadar uzakta.
const ARM := 12.0
const SLOT := 20.0
const SEG := 80.0
const CHUNK := 320.0
const GRAVITY := 780.0
const SEMT := 3000.0
const KM := 150.0
const THEMES: Array[String] = ["MAHALLE", "SAHİL", "SANAYİ", "DAĞ YOLU"]
## Evde yüz parçalarının yeri (evin ayağına göre): göz, ağız, burun, el.
const FACE: Array[Vector2] = [Vector2(13, -58), Vector2(0, -28), Vector2(0, -43), Vector2(42, -38)]

var sira := Parca.new()
var art := Cizim.new()
## Büyük olay: EV TAŞINIYOR.
var tasin := Tasin.new()
## 12 yer: yan * 3 + sıra. Yanlar sandığın kendi yönüdür (0 alt, 1 ön, 2 üst, 3 arka), çevreyi sırayla dolaşır. Boş yer {}.
## Parça: {uid, t, kay (-1 ya da demirbaş), km, done: işler, wait, beat, step}
var truck: Array[Dictionary] = []
var pos := Vector2(200, 200)
var vel := Vector2(60, 0)
var ang := 0.0
var spin := 0.0
var grounded := false
var air := 0.0
## Askıda sallanma: {at, t}
var swing: Dictionary = {}
## Yoldaki şeyler: {uid, kind: engel, koli, kus, organ; n, at, vel, state: 0 durur, 1 uçar, 2 kamyona koşar, turn, size, worth, ...}
var things: Array[Dictionary] = []
## {uid, x, t, body, done: 0 bekler, 1 mutlu, gold, joy, tip, got}
var homes: Array[Dictionary] = []
## {x0, x1, bar}
var pits: Array[Dictionary] = []
var points: Dictionary = {}
var made := 0
var cam := Vector2.ZERO
## Elindeki: {part, from (yer ya da -1), age}
var held: Dictionary = {}
var acts: Array[Dictionary] = []
var horn := 0.0
var horn_flash := 0.0
var finale: Dictionary = {}
## Coşkuda kamyonun üstüne binen evler: {body, t, hop, got}
var pile: Array[Dictionary] = []
## YÜZÜ EKSİK MÜŞTERİ: {got: [], at, joy}
var giant: Dictionary = {}
var semt := 0
var ghosts: Array[Vector2] = []

var _uid := 0
var _open := 0
var _idle := 0.0
var _quarter := 0
var _air_from := 0
var _kick := 0.0
var _last_home := 0.0
var _last_t := 0
var _rage := 0.0
var _mail := 0
var _loose_wait := 0.0
var _auto := 5.0
var _flip := 4.0
var _echo := 0.0
var _hand_vel := Vector2.ZERO
var _hand_old := Vector2.ZERO
var _event := {}
var _event_left := 0.0
var _event_next := 22.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""
var _word_at := -9.0


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	tasin.k = self
	tasin.next *= rush()
	if not sira.unpack(game.progress.yuk):
		sira = Parca.new()
	sira.mature(self)
	_event_next *= rush()
	_open = sira.opened()
	_clear_truck()
	_make(1100.0)
	pos = Vector2(180, land(180.0) - HALF)
	cam = Vector2(0, clampf(pos.y - 215.0, -400.0, 400.0))
	if sira.runs > 0:
		# Yola boş çıkılmaz: iki teker, yanında bir organ.
		for slot: int in [0, 2]:
			truck[slot] = _part(0)
	for kind in sira.saved:
		_mount(_part(Parca.PAIRS[kind][0], kind))
	if sira.runs > 0:
		_mount(_part(randi() % _open))


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


func _keep() -> void:
	game.progress.yuk = sira.pack()


func _clear_truck() -> void:
	truck.clear()
	for i in 12:
		truck.append({})


func _learn(t: int, amount: int) -> void:
	sira.gain(self, t, amount)


func _part(t: int, kay := -1) -> Dictionary:
	_uid += 1
	return {"uid": _uid, "t": t, "kay": kay, "km": 0.0, "done": [], "wait": randf_range(0.2, 0.9), "beat": 0.0, "step": 0.0}


# ---------------------------------------------------------------- yol

func land(x: float) -> float:
	var i := floori(x / SEG)
	var share := x / SEG - i
	share = share * share * (3.0 - 2.0 * share)
	return lerpf(points.get(i, 280.0), points.get(i + 1, 280.0), share)


func slope(x: float) -> float:
	return (land(x + 14.0) - land(x - 14.0)) / 28.0


func pit_at(x: float) -> Dictionary:
	for pit in pits:
		if x > float(pit.x0) and x < float(pit.x1):
			return pit
	return {}


## Önündeki yolu bölüm bölüm kurar.
func _make(to: float) -> void:
	while made * CHUNK < to:
		var x := made * CHUNK
		var steep := _is("yokus")
		for i in range(floori(x / SEG), floori((x + CHUNK) / SEG) + 1):
			if points.has(i):
				continue
			var tall: float = 0.0 if i < 8 else (74.0 if steep else [24.0, 14.0, 20.0, 40.0][semt % 4])
			points[i] = 280.0 + tall * sin(i * (0.52 if steep else 0.72)) + tall * 0.45 * sin(i * 1.37 + 1.0)
		var home := made > 0 and x - _last_home >= (420.0 if _is("altin") else 620.0) and not wild()
		var pit := made > 3 and sira.runs >= 3 and not home and not steep and randf() < (1.0 if _is("kopru") else 0.2)
		if home:
			_last_home = x
			_uid += 1
			homes.append({"uid": _uid, "x": x + 170.0, "t": _wanted(), "body": randi() % 6, "done": 0, "gold": _is("altin"), "joy": 0.0, "tip": false, "got": {}})
		if pit:
			var mid := x + 160.0
			var wide := randf_range(52.0, 74.0)
			pits.append({"x0": mid - wide, "x1": mid + wide, "bar": Vector2(mid - 6.0, land(mid) - 158.0), "used": false})
		if made > 2:
			var many := (3 if _is("trafik") else (1 if randf() < 0.75 else 2)) if not pit else 0
			for i in many:
				var spot := x + 40.0 + 240.0 * (i + randf()) / many
				if _is("trafik"):
					_thing("engel", 3, Vector2(spot, land(spot) - 20.0), {"vel": Vector2(-randf_range(90.0, 170.0), 0), "drive": true})
				else:
					var n := randi() % 6
					_thing("engel", n, Vector2(spot, land(spot) - 20.0))
		# Koli yayı: çukurun ya da yolun üstünde.
		if made > 1:
			var count := int(4.0 + up("paket"))
			var from := x + randf_range(20.0, 120.0)
			var high := randf_range(24.0, 60.0)
			for i in count:
				var spot := from + i * 26.0
				_thing("koli", 0, Vector2(spot, land(spot) - high - 46.0 * sin(PI * (i + 0.5) / count)))
		if made == 1:
			for i in 2:
				_loose(_part(0), Vector2(300.0 + i * 52.0, land(300.0 + i * 52.0) - 16.0))
		elif made > 1 and randf() < 0.8:
			_loose(_part(_needed()), Vector2(x + 250.0, land(x + 250.0) - 16.0))
		if sira.runs > 5 and randf() < 0.45:
			_thing("kus", 0, Vector2(x + 300.0, land(x + 300.0) - randf_range(120.0, 170.0)), {"vel": Vector2(-randf_range(20.0, 60.0), 0)})
		made += 1
	var back := cam.x - 260.0
	pits = pits.filter(func(pit: Dictionary) -> bool: return float(pit.x1) > back)
	homes = homes.filter(func(home: Dictionary) -> bool: return float(home.x) > back)
	for i: int in points.keys():
		if (i + 2) * SEG < back - 300.0:
			points.erase(i)


## Evin istediği: çoğunlukla kamyonda olan ya da yolda bulunacak bir organ, üst üste aynısı gelmez.
func _wanted() -> int:
	if _open == 1:
		return 0
	var pool: Array[int] = []
	for part in truck:
		if not part.is_empty() and int(part.kay) < 0:
			pool.append(int(part.t))
	for t in _open:
		pool.append(t)
	pool = pool.filter(func(t: int) -> bool: return t != _last_t)
	_last_t = pool.pick_random()
	return _last_t


func _needed() -> int:
	if randf() < 0.4:
		for home in homes:
			if int(home.done) == 0 and float(home.x) > pos.x:
				return int(home.t)
	return randi() % _open


func _thing(kind: String, n: int, at: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var item := {"uid": _uid, "kind": kind, "n": n, "at": at, "vel": Vector2.ZERO, "state": 0, "turn": 0.0, "size": 1.0, "worth": 1.0, "age": 0.0, "gold": false, "pull": false, "drive": false, "hits": 0}
	item.merge(extra, true)
	things.append(item)
	return item


func _loose(part: Dictionary, at: Vector2, extra := {}) -> Dictionary:
	var item := _thing("organ", int(part.t), at, extra)
	item.part = part
	return item


# ---------------------------------------------------------------- kamyon

## Yanın dünyadaki yönü: 0 alt, 1 ön, 2 üst, 3 arka.
func facing(slot: int) -> int:
	return posmod(slot / 3 - _quarter, 4)


static func side_dir(side: int) -> Vector2:
	return [Vector2.DOWN, Vector2.RIGHT, Vector2.UP, Vector2.LEFT][posmod(side, 4)]


## Yerin sandık merkezine göre konumu (dönmüş).
func arm(slot: int) -> Vector2:
	return (side_dir(slot / 3) * (HALF + ARM) + side_dir(slot / 3 + 1) * (slot % 3 - 1) * SLOT).rotated(ang)


func carried() -> int:
	return truck.filter(func(part: Dictionary) -> bool: return not part.is_empty()).size()


func room_for() -> int:
	return mini(12, 5 + int(up("istif")) + sira.saved.size() + (3 if wild() else 0))


func power(part: Dictionary) -> float:
	var best := 0.0
	for t: int in kinds(part):
		best = maxf(best, (1.0 + 0.3 * (sira.rank(t) - 1)) * (1.6 if sira.evolved[t] else 1.0))
	return best


static func kinds(part: Dictionary) -> Array:
	return Parca.PAIRS[part.kay] if int(part.kay) >= 0 else [part.t]


## Bu işi gören parçaların toplam gücü (demirbaş iki organ sayılır).
func force(t: int, face: int) -> float:
	var sum := 0.0
	for slot in 12:
		if not truck[slot].is_empty() and facing(slot) == face and t in kinds(truck[slot]):
			sum += power(truck[slot])
	return sum


func _who(t: int, face: int) -> int:
	for slot in 12:
		if not truck[slot].is_empty() and facing(slot) == face and t in kinds(truck[slot]) and float(truck[slot].wait) <= 0.0:
			return slot
	for slot in 12:
		if not truck[slot].is_empty() and facing(slot) == face and t in kinds(truck[slot]):
			return slot
	return -1


## Organ işini gördü: sayılır, türü büyür, organın değeri artar.
func did(slot: int, t: int, value := 0.0, where := Vector2.INF) -> void:
	if slot < 0 or truck[slot].is_empty():
		return
	var part := truck[slot]
	var what := t * 4 + facing(slot)
	job_kind("is", what)
	part.beat = 1.0
	if not what in part.done:
		part.done.append(what)
		# İş adı ilk görüşte her zaman, sonra ancak sıra gelirse yazılır; yoksa yazılar üst üste biner.
		if not quiet and (not sira.done[what] or clock - _word_at > 1.1):
			_word_at = clock
			fx.word(sc(pos + arm(slot) * 1.5), Parca.JOBS16[what].name, Parca.TINT[t], 11, 0.9)
	if not sira.done[what]:
		sira.done[what] = true
	_learn(t, 1 + int(up("staj") + randf()))
	if value > 0.0:
		_earn(pos if not where.is_finite() else where, value * power(part) * _rate())


func ride(at_ang: float) -> float:
	var deep := HALF * (absf(cos(at_ang)) + absf(sin(at_ang)))
	for slot in 12:
		if not truck[slot].is_empty():
			deep = maxf(deep, (arm(slot)).y + 14.0)
	return deep


func top_speed() -> float:
	var speed := 78.0
	if tasin.slow():
		return 58.0
	speed += minf(60.0, 14.0 * tasin.pull())
	speed += minf(130.0, 46.0 * force(0, 0)) + minf(100.0, 36.0 * force(3, 0)) + minf(70.0, 26.0 * force(1, 0)) + minf(80.0, 22.0 * force(2, 3))
	speed *= (1.0 + up("hiz")) * minf(1.25, swift()) * (0.9 if has_up("romork") else 1.0)
	if not pit_at(pos.x).is_empty():
		return maxf(130.0, speed)
	var rise := -slope(pos.x)
	if rise > 0.0:
		speed *= 1.0 - minf(0.62, rise * 1.1) * (0.0 if force(1, 0) > 0.0 else 1.0)
	else:
		speed *= 1.0 - rise * 0.8
	return minf(360.0, speed * (1.0 + 0.4 * clampf(pad.move.x, -1.0, 1.0)))


## EL FRENİ: [A] iki kez kısa basılınca sandık çeyrek tur devrilir. Basılı tutmak yalnız frendir.
var _brake_t := 0.0
var _tap_left := 0.0
## ALÇAK ÜST GEÇİT'in yeri (-1 yok).
var bridge_x := -1.0


func _hand_brake(delta: float) -> void:
	_tap_left = maxf(0.0, _tap_left - delta)
	if pad.move.x < -0.5:
		_brake_t += delta
		return
	var quick := _brake_t > 0.0 and _brake_t < 0.22
	_brake_t = 0.0
	if not quick:
		return
	if _tap_left <= 0.0:
		_tap_left = 0.35
		return
	_tap_left = 0.0
	if grounded and finale.is_empty() and _kick <= 0.0 and swing.is_empty():
		kick()
		_say(pos, "EL FRENİ!", RetroUI.ACCENT_AMBER)


func _drive(delta: float) -> void:
	_kick = maxf(0.0, _kick - delta)
	_hand_brake(delta)
	if not swing.is_empty():
		_swinging(delta)
		return
	var pit := pit_at(pos.x)
	var speed := top_speed()
	if grounded:
		vel.x = move_toward(vel.x, speed, (260.0 if vel.x < speed else 190.0) * delta)
	else:
		vel.x = move_toward(vel.x, maxf(110.0, speed), 60.0 * delta)
		air += delta
	vel.y += GRAVITY * (0.62 if rule("yercekimsiz") else 1.0) * delta
	pos += vel * delta
	ang += spin * delta
	var deep := ride(ang)
	if pit.is_empty():
		var floor_y := land(pos.x) - deep
		if pos.y >= floor_y - 1.5:
			_touch(floor_y, delta)
		else:
			if grounded:
				_air_from = _quarter
			grounded = false
	else:
		grounded = false
		# Çukurun dibi trambolindir: kamyon dönerek geri fırlar.
		var bed := land(float(pit.x0)) + 62.0 - deep
		if pos.y >= bed and vel.y > 0.0:
			pos.y = bed
			vel = Vector2(maxf(vel.x, 170.0), -430.0)
			_whirl(randf_range(5.5, 8.0))
			note("trambolin")
			play("dll_zipla", 1.0)
			jolt(3.0, 0.15)
			pit.used = true
	_turned()


func _touch(floor_y: float, delta: float) -> void:
	var hard := vel.y - slope(pos.x) * vel.x
	pos.y = minf(pos.y, floor_y) if hard > 0.0 else pos.y
	if not grounded:
		grounded = true
		if air > 0.45:
			var flips := absi(_quarter - _air_from)
			if flips >= 8:
				note("havada")
			if hard > 170.0:
				play("tas", 0.8, 80)
				jolt(minf(5.0, hard * 0.009), 0.15)
				if not quiet:
					fx.dust(sc(Vector2(pos.x, land(pos.x))), 0.0, 9)
				if has_up("tampon") and hard > 210.0:
					air = 0.0
					vel.y = -hard * 0.62
					spin += randf_range(1.0, 3.0)
					grounded = false
					play("dll_zipla", 1.3, 80)
					return
		air = 0.0
	vel.y = slope(pos.x) * vel.x
	# En yakın yüzüne oturur; hızlı dönüyorsa bir yüz daha devrilir.
	var tilt := atan(slope(pos.x))
	var gap := angle_difference(ang, roundf((ang - tilt) / (PI * 0.5)) * PI * 0.5 + tilt)
	spin += gap * 150.0 * delta
	spin *= exp(-(9.0 if absf(gap) < 0.5 else 1.6) * delta)


## Devrildi mi? Yeni yüz aşağı gelince bütün organların işi değişir.
func _turned() -> void:
	var now := roundi(ang / (PI * 0.5))
	if now == _quarter:
		return
	var turns := absi(now - _quarter)
	_quarter = now
	job("takla", turns)
	var pay_now := 0.5 * turns
	if has_up("takla"):
		pay_now += 1.6
	if combo("salto") and not grounded:
		pay_now *= 2.0
	if _is("kasirga"):
		pay_now += 0.8
	_earn(pos, pay_now * _rate())
	if combo("topac"):
		for part in truck:
			if not part.is_empty() and randf() < 0.35:
				_learn(kinds(part).pick_random(), 1)
	if rule("yuvarla"):
		_spill(pos, 2)
	for part in truck:
		if not part.is_empty():
			part.beat = 1.0
			part.wait = minf(float(part.wait), 0.25)
	play("kon", 0.7, 70, -3.0)
	if not quiet and sira.runs < 12 and carried() > 0 and clock - _word_at > 0.6:
		fx.word(sc(pos - Vector2(0, 70)), "YENİ İŞLER!", RetroUI.TEXT_LIGHT, 11)


func _whirl(speed: float) -> void:
	spin = clampf(spin + speed * (1.4 if rule("yuvarla") else 1.0), -14.0, 14.0)


## Sandığa tıklandı: bir yüz öne devrilir.
func kick() -> void:
	if _kick > 0.0 or not swing.is_empty():
		return
	_kick = 0.7
	vel.y = minf(vel.y, -190.0)
	spin = 3.6
	grounded = false
	pos.y -= 3.0
	_air_from = _quarter
	play("zipla", 0.9)
	if not quiet:
		fx.dust(sc(Vector2(pos.x, land(pos.x))), -1.0, 6)


func _swinging(delta: float) -> void:
	swing.t = float(swing.t) + delta * 1.7
	var t: float = minf(1.0, swing.t)
	var lean := lerpf(0.95, -1.05, t * t * (3.0 - 2.0 * t))
	pos = swing.at + Vector2(0, 104).rotated(lean)
	if t >= 1.0:
		vel = Vector2(330, -250)
		_whirl([-5.0, 6.0].pick_random())
		swing = {}
		grounded = false
		air = 0.1
		_air_from = _quarter
		play("dll_zipla", 1.2)
	_turned()


# ---------------------------------------------------------------- organların işi

func _work(delta: float) -> void:
	for slot in 12:
		var part := truck[slot]
		if part.is_empty():
			continue
		part.beat = maxf(0.0, float(part.beat) - delta * 3.0)
		part.wait = float(part.wait) - delta
		part.km = float(part.km) + maxf(0.0, vel.x) * delta / KM * (0.25 if int(part.kay) >= 0 else 1.0)
		for t: int in kinds(part):
			_task(slot, part, t, facing(slot), delta)


func _task(slot: int, part: Dictionary, t: int, face: int, delta: float) -> void:
	var ready: bool = float(part.wait) <= 0.0
	var mouth := pos + arm(slot)
	match t * 4 + face:
		0, 12:  # TEKER, BACAK
			if grounded:
				part.step = float(part.step) + absf(vel.x) * delta
				if float(part.step) > 330.0:
					part.step = 0.0
					did(slot, t, 0.12)
			if t == 3 and grounded and ready and _gap_ahead():
				part.wait = 0.8
				vel.y = -330.0
				grounded = false
				pos.y -= 3.0
				did(slot, 3, 0.8)
				play("zipla", 1.1)
		1:  # FAR
			if ready:
				for item in things:
					if item.kind == "koli" and not item.gold and item.at.x > pos.x and item.at.x < pos.x + 230.0 and absf(item.at.y - mouth.y) < 70.0:
						item.gold = true
						part.wait = 0.16 / power(part)
						did(slot, 0)
						if not quiet:
							fx.burst(sc(item.at), RetroUI.ACCENT_AMBER, 3, 60.0)
						break
		2:  # PERİSKOP
			if ready:
				part.wait = 3.0
				if homes.any(func(home: Dictionary) -> bool: return int(home.done) == 0 and float(home.x) > pos.x + 200.0):
					did(slot, 0, 0.2)
		3:  # DİKİZ
			if ready:
				for item in things:
					if item.kind in ["koli", "kus"] and not item.pull and item.at.x < pos.x - 40.0 and item.at.x > pos.x - 260.0:
						item.pull = true
						part.wait = 0.22 / power(part)
						did(slot, 0)
						break
		4:  # PALET
			if ready and grounded:
				part.wait = 0.55
				did(slot, 1, 0.22)
				if not quiet:
					fx.burst(sc(Vector2(mouth.x, land(mouth.x))), Color("5a5470"), 4, 90.0)
		6:  # KUŞ KAPANI
			if ready:
				var prey := _near(["kus", "koli"], mouth + Vector2(20, -50), 92.0)
				if not prey.is_empty():
					part.wait = 0.4 / power(part)
					var tasty: bool = prey.kind == "kus"
					_eat(prey, 1.4)
					did(slot, 1, 0.0)
					if tasty:
						play("gol_ham", 1.3, 50)
		7:  # DEDİKODU
			if ready and carried() < room_for() and _loose_wait <= 0.0:
				var fan := _near(["organ"], pos, 260.0, 0)
				if not fan.is_empty():
					part.wait = 1.6
					fan.state = 2
					did(slot, 1, 0.4)
					_say(fan.at, "NE DEDİ?", Parca.TINT[1])
		8:  # HAPŞU ZIPLAMA
			if ready and grounded and (_gap_ahead() or _block_ahead(130.0)):
				part.wait = 1.5
				_sneeze(mouth, Vector2.DOWN)
				vel.y = -330.0 - 25.0 * power(part)
				grounded = false
				pos.y -= 3.0
				spin += randf_range(-1.6, 2.4)
				did(slot, 2, 0.5)
		9:  # YOL SÜPÜRME
			if ready and _block_ahead(190.0):
				part.wait = 1.3
				_sneeze(mouth, Vector2.RIGHT)
				_blow(pos, 200.0, Vector2(300, -170), 1.0)
				vel.x *= 0.8
				did(slot, 2)
		10:  # VANTUZ
			for item in things:
				if item.kind == "koli" and not item.pull and item.at.distance_to(mouth) < 110.0 + 25.0 * power(part):
					item.pull = true
					did(slot, 2)
					break
		11:  # SÜMÜK ROKETİ
			if ready:
				part.wait = 1.7
				_sneeze(mouth, Vector2.LEFT)
				vel.x = minf(420.0, vel.x + 85.0 * power(part))
				did(slot, 2, 0.35)
		14:  # KANCA
			if swing.is_empty() and not wild():
				for pit in pits:
					var bar: Vector2 = pit.bar
					if not pit.used and pos.x > bar.x - 104.0 and pos.x < bar.x - 30.0 and pos.y > bar.y + 20.0:
						pit.used = true
						swing = {"at": bar, "t": 0.0}
						did(slot, 3, 2.4)
						play("al", 0.7)
						_say(pos, "TUTTUM", Parca.TINT[3])
						break
		15:  # BAHŞİŞ ELİ
			for home in homes:
				if not home.tip and absf(float(home.x) - pos.x) < 40.0:
					home.tip = true
					did(slot, 3, 1.6)
					_say(pos, "BAHŞİŞ", Parca.TINT[3])
					break


func _gap_ahead() -> bool:
	for pit in pits:
		if pos.x < float(pit.x0) + 8.0 and float(pit.x0) - pos.x < 26.0 + absf(vel.x) * 0.1:
			return true
	return false


func _block_ahead(far: float) -> bool:
	return things.any(func(item: Dictionary) -> bool: return item.kind == "engel" and int(item.state) == 0 and item.at.x > pos.x + 20.0 and item.at.x < pos.x + far and absf(item.at.y - pos.y) < 90.0)


func _near(what: Array, where: Vector2, far: float, state := -1) -> Dictionary:
	var best: Dictionary = {}
	for item in things:
		var off: float = item.at.distance_to(where)
		if item.kind in what and off < far and (state < 0 or int(item.state) == state):
			far = off
			best = item
	return best


func _sneeze(where: Vector2, way: Vector2) -> void:
	if quiet:
		return
	play("hapsu", randf_range(0.9, 1.4), 220, -5.0)
	acts.append({"kind": 100, "at": where, "way": way, "t": 0.0, "life": 0.4, "force": 1.0, "beat": 0})
	fx.burst(sc(where), Color("c8f0a8"), 9, 200.0, way * 130.0)


## Çevredeki engelleri savurur, savrulan para öder.
func _blow(where: Vector2, far: float, push: Vector2, worth: float) -> int:
	var count := 0
	for item: Dictionary in things.duplicate():
		if item.kind == "engel" and int(item.state) == 0 and item.at.distance_to(where) < far and item.at.x > where.x - far * 0.5:
			_fling(item, push * randf_range(0.8, 1.2), worth)
			count += 1
	return count


func _fling(item: Dictionary, push: Vector2, worth := 1.0) -> void:
	item.state = 1
	item.vel = push + Vector2(maxf(0.0, vel.x) * 0.6, 0)
	item.spin = randf_range(-12.0, 12.0)
	item.at.y -= 4.0
	_earn(item.at, 1.1 * worth * float(item.worth) * _rate())
	note(THINGS[int(item.n)].id, sc(item.at))
	if rule("bulasma") and not item.has("sick"):
		for other: Dictionary in things:
			if other.kind == "engel" and int(other.state) == 0 and other.at.distance_to(item.at) < 170.0:
				other.sick = true
				_fling(other, push * 0.8, 0.7 * rule_power())
				break


## Yendi, toplandı, ezildi: para öder ve yoldan kalkar.
func _eat(item: Dictionary, worth := 1.0) -> void:
	if int(item.state) == 9:
		return
	item.state = 9
	match str(item.kind):
		"koli":
			_mail += 1
			var value := 0.32 * (3.0 if item.gold else 1.0) * worth
			if baki("obur") and _mail % 20 == 0:
				value *= 10.0
			_earn(item.at, value * _rate())
			note("altin" if item.gold else "koli", sc(item.at))
			play("para", 0.9 + 0.03 * (_mail % 12), 45, -5.0)
		"kus":
			_earn(item.at, 1.3 * worth * _rate())
			note("kus", sc(item.at))
			_spill(item.at, 1)
		"engel":
			_earn(item.at, 1.3 * worth * float(item.worth) * _rate())
			note(THINGS[int(item.n)].id, sc(item.at))
			play("gol_ham", randf_range(0.8, 1.1), 50)
			if rule("bulasma"):
				for other in things:
					if other.kind == "engel" and int(other.state) == 0 and other.at.distance_to(item.at) < 170.0:
						other.sick = true
						_fling(other, Vector2(160, -220), 0.7 * rule_power())
						break
	if not quiet:
		fx.burst(sc(item.at), Color("e8b878"), 4 if item.kind == "koli" else 10, 130.0)


func _spill(where: Vector2, count: int, gold := false) -> void:
	for i in count:
		if things.size() > 90:
			return
		_thing("koli", 0, where, {"vel": Vector2(randf_range(40.0, 260.0), randf_range(-300.0, -160.0)), "state": 1, "gold": gold, "spin": 0.0})


# ---------------------------------------------------------------- yoldaki şeyler

func _step_things(delta: float) -> void:
	_loose_wait -= delta
	var left := cam.x - 60.0
	var pull_all := rule("miknatis")
	for item: Dictionary in things.duplicate():
		item.age = float(item.age) + delta
		if item.pull or pull_all and item.kind == "koli" and item.at.distance_to(pos) < 105.0 * rule_power():
			item.at = item.at.move_toward(pos, (330.0 + maxf(0.0, vel.x) + 260.0 * float(item.age) * float(item.pull)) * delta)
		match int(item.state):
			0:
				item.at += item.vel * delta
				if item.drive:
					item.at.y = land(item.at.x) - 20.0
			1:
				item.vel.y += 620.0 * delta
				item.at += item.vel * delta
				item.turn = float(item.turn) + float(item.get("spin", 6.0)) * delta
				if item.kind == "engel":
					_crash(item)
				var low: float = 16.0
				if item.vel.y > 0.0 and item.at.y > land(item.at.x) - low and pit_at(item.at.x).is_empty():
					item.at.y = land(item.at.x) - low
					if item.kind == "engel":
						if not tasin.take(item):
							_eat(item, 0.35)
							_spill(item.at, 1)
					elif item.vel.y > 120.0:
						item.vel = Vector2(item.vel.x * 0.6, -item.vel.y * 0.45)
					else:
						item.state = 0
						item.vel = Vector2.ZERO
						item.turn = 0.0
				elif item.at.y > land(item.at.x) + 160.0:
					item.state = 0 if item.kind == "organ" else 9
					item.vel = Vector2.ZERO
					item.at.y = land(item.at.x) - 16.0
			2:
				# Kamyonun peşinden koşar, yetişince biner.
				item.at = item.at.move_toward(pos, (vel.length() + 230.0) * delta)
				if item.at.distance_to(pos) < 52.0:
					if carried() < room_for() and _mount(item.part) >= 0:
						item.state = 9
						play("kon", 1.3, 60)
					else:
						item.state = 0
						item.at.y = land(item.at.x) - 16.0
						_loose_wait = 2.0
		if int(item.state) == 9:
			continue
		if item.kind in ["koli", "kus"]:
			if item.at.distance_to(pos) < HALF + (26.0 if item.kind == "koli" else 16.0) and float(item.age) > 0.15:
				_eat(item)
			elif has_up("romork") and item.kind == "koli" and not ghosts.is_empty() and item.at.distance_to(ghosts[0]) < 62.0 and item.at.x < pos.x - 40.0:
				item.gold = item.gold or combo("konvoy")
				_eat(item)
		elif item.kind == "engel" and int(item.state) == 0:
			_meet(item)
		elif item.kind == "organ":
			if int(item.state) == 0 and pit_at(item.at.x).is_empty() and item.vel == Vector2.ZERO:
				item.at.y = land(item.at.x) - 16.0
			if int(item.state) < 2 and _loose_wait <= 0.0 and carried() < room_for() and float(item.age) > 0.8 and item.at.distance_to(pos) < 170.0 and (has_up("kacak") or wild()):
				item.state = 2
				_loose_wait = 0.7
			# Uzun yol gelmiş organ geride kalmaz, peşinden koşar.
			if item.at.x < left + 40.0 and float(item.part.km) >= 3.0 and carried() < room_for():
				item.state = 2
		if item.at.x < left and int(item.state) != 2 and not item.pull and int(item.state) != 1:
			item.state = 9
	things = things.filter(func(item: Dictionary) -> bool: return int(item.state) != 9)


## Uçan engel ötekilere çarpar.
func _crash(item: Dictionary) -> void:
	for other in things:
		if other.kind != "engel" or int(other.uid) == int(item.uid) or other.at.distance_to(item.at) > 32.0:
			continue
		if int(other.state) == 0:
			item.hits = int(item.hits) + 1
			_fling(other, Vector2(maxf(120.0, item.vel.x * 0.5), -190.0), 1.0 + 0.4 * int(item.hits))
			play("kirildi", 1.2, 60)
			if rule("kavga"):
				item.worth = (float(item.worth) + float(other.worth)) * rule_power()
				item.size = minf(2.2, float(item.size) + 0.35)
				other.state = 9
			return


## Kamyon engelle karşılaştı: önündeki organ ne yapıyorsa o olur.
func _meet(item: Dictionary) -> void:
	var gap: Vector2 = item.at - pos
	if absf(gap.x) > HALF + 34.0 or absf(gap.y) > ride(ang) + 18.0:
		return
	var from_top := vel.y > 60.0 and gap.y > HALF * 0.9 and not grounded
	if from_top:
		if force(1, 0) > 0.0:
			did(_who(1, 0), 1)
		_eat(item, 0.8)
		vel.y = -230.0
		play("dll_zipla", 1.5, 60)
		return
	if gap.x < -10.0:
		return
	if force(1, 1) > 0.0:
		var slot := _who(1, 1)
		_eat(item, 1.6 * power(truck[slot]))
		did(slot, 1)
		return
	if force(3, 1) > 0.0:
		var slot := _who(3, 1)
		_fling(item, Vector2(330, -210) * randf_range(0.9, 1.15), 1.3 * power(truck[slot]))
		did(slot, 3)
		play("tokat", randf_range(0.9, 1.2), 50)
		jolt(2.0, 0.1)
		return
	if absf(gap.x) > HALF + 22.0:
		return
	# Korumasız kaza: engel uçar, kamyon takla atar, bir organ düşebilir.
	var fast := vel.x > 130.0
	_fling(item, Vector2(200, -190), 0.5)
	if baki("hinc"):
		_rage = 3.0
	play("kirildi", 0.8, 80)
	if fast:
		vel = Vector2(vel.x * 0.5, -190.0)
		_whirl(randf_range(3.4, 5.6))
		grounded = false
		pos.y -= 3.0
		_air_from = _quarter
		jolt(4.0, 0.2)
		art.hurt = 0.5
		if randf() < 0.35 and carried() > 2:
			_drop_one()
	else:
		vel.x *= 0.7


func _drop_one(slot := -1) -> void:
	if slot < 0:
		var full: Array = range(12).filter(func(i: int) -> bool: return not truck[i].is_empty() and int(truck[i].kay) < 0)
		if full.is_empty():
			return
		slot = full.pick_random()
	_loose(truck[slot], pos + arm(slot), {"state": 1, "vel": Vector2(vel.x + randf_range(20.0, 120.0), -270.0), "spin": 8.0})
	_say(pos + arm(slot), "DÜŞTÜM!", Parca.TINT[truck[slot].t])
	truck[slot] = {}


# ---------------------------------------------------------------- el: tut, tak, ver

func sc(at: Vector2) -> Vector2:
	return at - cam


func _hand(delta: float) -> void:
	_hand_vel = _hand_vel.lerp((pad.aim - _hand_old) / maxf(delta, 0.001), minf(1.0, delta * 14.0))
	_hand_old = pad.aim
	if pad.alt or pad.hop:
		_idle = 0.0
		if horn <= 0.0:
			honk(true)
		else:
			play("tirnak", 0.7)
	if pad.tap and held.is_empty() and finale.is_empty():
		_idle = 0.0
		_grab(pad.aim + cam)
	if held.is_empty():
		if baki("uyku") and _idle > 3.0:
			_pilot()
		return
	_idle = 0.0
	held.age = float(held.age) + delta
	if not pad.fire:
		var item := held
		held = {}
		_release(item, pad.aim + cam)


func _grab(where: Vector2) -> void:
	var best := 24.0
	var from := -1
	for slot in 12:
		if not truck[slot].is_empty() and where.distance_to(pos + arm(slot)) < best:
			best = where.distance_to(pos + arm(slot))
			from = slot
	var loose := loose_at(where, minf(best, 30.0) if from >= 0 else 38.0)
	if not loose.is_empty():
		loose.state = 9
		held = {"part": loose.part, "from": -1, "age": 0.0}
		things = things.filter(func(item: Dictionary) -> bool: return int(item.state) != 9)
	elif from >= 0:
		held = {"part": truck[from], "from": from, "age": 0.0}
		truck[from] = {}
	elif where.distance_to(pos) < HALF + 6.0:
		kick()
		return
	else:
		play("tirnak", 0.8)
		return
	play("al", 1.2)


## Yoldaki şey ekranda sola kayar: el, bir an önce durduğu yere de yetişmiş sayılır.
func loose_at(where: Vector2, far: float) -> Dictionary:
	var best: Dictionary = {}
	var lag := Vector2(maxf(0.0, vel.x) * 0.16, 0)
	for item in things:
		if item.kind != "organ" or int(item.state) == 9:
			continue
		var off := where.distance_to(Geometry2D.get_closest_point_to_segment(where, item.at, item.at + lag))
		if off < far:
			far = off
			best = item
	return best


## En yakın yer; dolu olan da sayılır.
func slot_at(where: Vector2, only_free := false) -> int:
	var best := -1
	var far := 999.0
	for slot in 12:
		if only_free and not truck[slot].is_empty():
			continue
		var off := where.distance_to(pos + arm(slot))
		if off < far:
			far = off
			best = slot
	return best


## Bu noktadaki kapı: {} ya da ev. Coşkuda kule, olayda müşteri ayrıca bakılır.
func home_at(where: Vector2) -> Dictionary:
	for home in homes:
		if int(home.done) == 0 and Rect2(float(home.x) - 52.0, land(home.x) - 112.0, 118.0, 118.0).has_point(where):
			return home
	return {}


func _release(item: Dictionary, where: Vector2) -> void:
	var part: Dictionary = item.part
	var near_truck := where.distance_to(pos) < 84.0
	if int(part.kay) < 0:
		if not giant.is_empty() and where.distance_to(giant.at) < 74.0:
			_feed_giant(part)
			return
		if wild() and not pile.is_empty() and absf(where.x - pos.x) < 60.0 and where.y < pos.y - 60.0:
			_feed_pile(part)
			return
		var wagon := tasin.at(where)
		if not wagon.is_empty() and where.distance_to(pos) > 46.0:
			tasin.give(wagon, part)
			return
		var home := home_at(where)
		if not home.is_empty() and where.distance_to(pos) > 62.0:
			if int(home.t) == int(part.t):
				_deliver(home, part, false)
				return
			_say(Vector2(home.x, land(home.x) - 90.0), "BU BENİM DEĞİL", RetroUI.TEXT_LIGHT)
			play("tirnak", 0.6)
			_return(item)
			return
	if near_truck:
		_stick(item, slot_at(where))
		return
	if int(part.kay) >= 0:
		_return(item)
		return
	# Fırlatıldı: eve isabet ederse BASKET.
	_loose(part, where, {"state": 1, "vel": (_hand_vel + Vector2(vel.x * 0.4, 0)).limit_length(620.0), "spin": 9.0, "thrown": true})
	play("zipla", 1.4)


func _return(item: Dictionary) -> void:
	if int(item.from) >= 0 and truck[item.from].is_empty():
		truck[item.from] = item.part
	elif _mount(item.part) < 0:
		_loose(item.part, pos + Vector2(60, -60), {"state": 1, "vel": Vector2(vel.x + 60.0, -220.0)})


## Parçayı yere takar. Dolu yere bırakılırsa ikisi yer değiştirir; tamamlayan iki demirbaş SON olur.
func _stick(item: Dictionary, slot: int) -> void:
	var part: Dictionary = item.part
	var old := truck[slot]
	if not old.is_empty() and int(part.kay) >= 0 and int(old.kay) >= 0 and int(part.kay) + int(old.kay) == 5:
		truck[slot] = {}
		_last(mini(int(part.kay), int(old.kay)))
		return
	if not old.is_empty():
		if int(item.from) >= 0:
			truck[item.from] = old
		else:
			var free := slot_at(pos + arm(slot), true)
			if free >= 0:
				truck[free] = old
	elif int(item.from) < 0 and carried() >= room_for():
		# Kamyon dolu: en eski sökülebilir organ düşer.
		var first := -1
		for i in 12:
			if not truck[i].is_empty() and int(truck[i].kay) < 0 and (first < 0 or int(truck[i].uid) < int(truck[first].uid)):
				first = i
		if first >= 0:
			_drop_one(first)
	truck[slot] = part
	_mounted(slot)


func _mounted(slot: int) -> void:
	var part := truck[slot]
	part.beat = 1.0
	part.wait = 0.2
	play("yapis", 1.1, 40)
	if carried() >= 9:
		note("dolu")
	if not quiet:
		var t := int(kinds(part)[0])
		fx.ring(sc(pos + arm(slot)), Parca.TINT[t], 30.0, 0.25)
		fx.word(sc(pos + arm(slot) * 1.7), Parca.JOBS16[t * 4 + facing(slot)].name, Parca.TINT[t], 12, 1.0)


## Boş yere kendi oturur. Önce işe yarayacağı yan, SIRAYA GEÇİN'de eşinin yanı.
func _mount(part: Dictionary) -> int:
	var free: Array = range(12).filter(func(slot: int) -> bool: return truck[slot].is_empty())
	if free.is_empty():
		return -1
	var pick: int = free.pick_random()
	if combo("duzen"):
		for slot: int in free:
			var next := truck[(slot + 1) % 12]
			var last := truck[(slot + 11) % 12]
			if not next.is_empty() and int(next.t) == int(part.t) or not last.is_empty() and int(last.t) == int(part.t):
				pick = slot
				break
	truck[pick] = part
	_mounted(pick)
	return pick


func full_km() -> float:
	return 8.0 + (4.0 * rule_power() if rule("buyume") else 0.0)


func worth(part: Dictionary) -> float:
	return 4.0 * (1.0 + (0.3 + up("kidem")) * minf(full_km(), float(part.km))) * (1.0 + 0.1 * mini(8, part.done.size())) * (1.0 + 0.2 * (sira.rank(part.t) - 1))


func _sold(part: Dictionary, where: Vector2, times := 1.0) -> void:
	var value := worth(part) * times
	var full := float(part.km) >= full_km()
	if full:
		job("tam")
		if baki("kibir"):
			value *= 1.34
	if force(0, 2) > 0.0:
		value *= 1.0 + minf(1.0, 0.3 * force(0, 2))
		did(_who(0, 2), 0)
	if baki("istif") and carried() > 6:
		value *= 1.25
	if has_up("iade"):
		value *= 0.85
	if wild():
		value *= 0.45
	_earn(where, value * _rate(), true)
	sira.runs += 1
	_learn(part.t, 5 + int(up("staj") * 3.0))
	_opened_new()
	feat()
	score()
	job("teslim")
	if not quiet:
		_say(where, "TAM FİYAT!" if full else ["TAM OLDU!", "GÖRÜYORUM!", "BEŞ YILDIZ", "OH BE"].pick_random(), RetroUI.ACCENT_AMBER if full else RetroUI.TEXT_LIGHT, 15 if full else 12)
		fx.burst(sc(where), Parca.TINT[part.t], 16, 210.0)
	play("top", 1.0 + 0.03 * mini(10, sira.runs), 60)


func _deliver(home: Dictionary, part: Dictionary, thrown: bool) -> void:
	home.done = 1
	home.joy = 1.0
	home.got = part
	var where := Vector2(home.x, land(home.x)) + FACE[part.t]
	if thrown:
		note("basket")
		_say(where - Vector2(0, 26), "BASKET!", RetroUI.ACCENT_AMBER, 15)
	_sold(part, where, (3.0 if home.gold else 1.0) * (1.4 if thrown else 1.0))
	if has_up("iade") and randf() < 0.34:
		var back := _part(part.t)
		if combo("sadik"):
			back.km = float(part.km) * 0.5
		_loose(back, where, {"state": 2})


func _feed_giant(part: Dictionary) -> void:
	giant.got.append(part)
	giant.joy = 1.0
	_sold(part, giant.at, 1.5)
	if giant.got.size() >= 4:
		note("musteri")
		shout("YÜZÜ TAMAM!", Color("ffcfa0"))
		_earn(giant.at, 22.0 * _rate(), true)
		_spill(giant.at, 14, true)
		play("nakavt", 1.1)
		jolt(5.0, 0.3)
		giant.bye = 1.2


func _feed_pile(part: Dictionary) -> void:
	var one: Dictionary = pile.pick_random()
	one.got = part
	one.hop = 1.0
	_sold(part, pos - Vector2(0, 110), 1.2)


func _opened_new() -> void:
	while _open < sira.opened():
		_open += 1
		var t := _open - 1
		shout("YENİ ORGAN: " + Parca.ORGAN[t], Parca.TINT[t])
		play("paket_dogdu", 1.0)
		_loose(_part(t), pos + Vector2(250, -190), {"state": 1, "vel": Vector2(vel.x * 0.5, 0)})


## OTOMATİK PİLOT: doğru organı kendi verir.
func _pilot() -> void:
	for home in homes:
		if int(home.done) == 0 and absf(float(home.x) - pos.x) < 60.0:
			for slot in 12:
				if not truck[slot].is_empty() and int(truck[slot].kay) < 0 and int(truck[slot].t) == int(home.t):
					var part := truck[slot]
					truck[slot] = {}
					_deliver(home, part, false)
					return


# ---------------------------------------------------------------- korna ve karışımlar

func horn_time() -> float:
	return maxf(1.6, 4.0 - up("korna")) * (1.25 if has_up("oto") else 1.0)


## Yan yana duran çiftler, çevre sırasıyla. Aynı karışım bir kornada bir kez.
func pairs_now() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var seen := {}
	for slot in 12:
		var next := (slot + 1) % 12
		if truck[slot].is_empty() or truck[next].is_empty() or int(truck[slot].kay) >= 0 or int(truck[next].kay) >= 0:
			continue
		var kind := Parca.pair(truck[slot].t, truck[next].t)
		if not seen.has(kind):
			seen[kind] = true
			list.append({"kind": kind, "a": slot, "b": next})
	# Hiç yapılmamış karışım ve kaynaşmaya yakın olan öne geçer.
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _keen(a.kind) > _keen(b.kind))
	return list


func _keen(kind: int) -> float:
	if not game.progress.dex.has("nakliyat:" + Parca.entry_of(kind)):
		return 100.0
	return 10.0 + sira.glue[kind] if kind < 6 and not kind in sira.saved else 1.0 + fmod(kind * 0.37 + sira.runs * 0.23, 1.0)


func honk(by_hand: bool, weak := 1.0) -> void:
	if by_hand:
		horn = horn_time()
		if rule("tekrar"):
			_echo = 0.5
	horn_flash = 0.35
	play("duduk", 0.8 if by_hand else 1.2, 100)
	jolt(2.0, 0.12)
	if not quiet:
		fx.ring(sc(pos), RetroUI.ACCENT_AMBER, 90.0, 0.3)
	for part in truck:
		if not part.is_empty():
			part.wait = 0.0
			part.beat = 1.0
	if grounded and force(2, 0) > 0.0:
		var slot := _who(2, 0)
		_sneeze(pos + arm(slot), Vector2.DOWN)
		vel.y = -330.0
		grounded = false
		pos.y -= 3.0
		did(slot, 2, 0.5)
	if grounded and force(3, 0) > 0.0:
		vel.y = -290.0
		grounded = false
		pos.y -= 3.0
		did(_who(3, 0), 3, 0.4)
	if combo("sirk"):
		_blow(pos + Vector2(200, 0), 330.0, Vector2(60, -330), 0.8)
	if not finale.is_empty():
		return
	var most := 1 + int(up("zincir"))
	if not by_hand and not combo("bando"):
		most = 1
	var done := 0
	for pair in pairs_now():
		if done >= most:
			break
		var kind: int = pair.kind
		# Önceki ikili dikilince yanındakinin yeri boşalmış olabilir.
		if truck[pair.a].is_empty() or truck[pair.b].is_empty():
			continue
		_effect(kind, weak * (power(truck[pair.a]) + power(truck[pair.b])) * 0.5, done * 0.3)
		done += 1
		if by_hand and sira.sewn(self, kind):
			_born(kind, pair.a, pair.b)
	if by_hand:
		tasin.honk()
	if by_hand and done == 0 and carried() >= 2 and sira.runs < 20:
		_say(pos, "İKİ ORGAN YAN YANA DURURSA KARIŞIR", RetroUI.TEXT_LIGHT)


func _effect(kind: int, strong: float, late := 0.0) -> void:
	var entry := Parca.entry_of(kind)
	note(entry)
	job_kind("karisim", kind)
	shout(Parca.name_of(entry), Parca.TINT[Parca.PAIRS[kind][1] if kind < 6 else kind - 6])
	acts.append({"kind": kind, "at": pos, "t": -late, "life": [1.7, 1.9, 1.3, 1.4, 1.4, 2.2, 4.0, 1.0, 1.3, 0.9][kind], "force": strong, "beat": 0, "way": Vector2.RIGHT})
	_spill(pos + Vector2(60, -40), 4)


func double() -> float:
	return 2.0 if acts.any(func(act: Dictionary) -> bool: return int(act.kind) == 6 and float(act.t) >= 0.0) else 1.0


func _step_acts(delta: float) -> void:
	for act: Dictionary in acts.duplicate():
		var before: float = act.t
		act.t = before + delta
		var t: float = act.t
		if t < 0.0:
			continue
		var strong: float = act.force
		var beat := int(t / 0.16)
		var fresh_beat := beat > int(act.beat) or before < 0.0
		act.beat = maxi(beat, int(act.beat))
		match int(act.kind):
			0:  # KOŞAN ÇENE: önden koşar, yolu temizler
				if before <= 0.0:
					act.at = pos + Vector2(40, 0)
				act.at.x += (maxf(120.0, vel.x) + 300.0) * delta
				act.at.y = land(act.at.x) - 26.0
				for item: Dictionary in things.duplicate():
					if item.kind != "organ" and item.at.distance_to(act.at) < 58.0:
						_eat(item, 1.5 * strong)
				if fresh_beat:
					_earn(act.at, 0.25 * strong * _rate())
			1:  # SULU GÖZ: dalga kamyonu taşır, önündekini süpürür
				vel.x = maxf(vel.x, 350.0)
				_blow(pos + Vector2(60, 0), 150.0, Vector2(240, -200), 1.2 * strong)
				if fresh_beat and beat % 2 == 0:
					_spill(pos + Vector2(120, -10), 1)
			2:  # EL FENERİ: ışığın değdiği her koli altın olup gelir
				for item in things:
					if item.kind in ["koli", "kus"] and not item.pull and item.at.x > pos.x - 60.0 and item.at.x < pos.x + 80.0 + 420.0 * t:
						item.gold = true
						item.pull = true
				if fresh_beat and beat % 2 == 0:
					_spill(pos + Vector2(180, -60), 1, true)
			3:  # ACI BİBER: alevle fırlar
				if before <= 0.0:
					vel = Vector2(390, minf(vel.y, -190.0))
					grounded = false
					pos.y -= 3.0
					_whirl(4.0)
					play("patla", 1.2)
				vel.x = maxf(vel.x, 330.0)
				for item: Dictionary in things.duplicate():
					if item.kind == "engel" and int(item.state) == 0 and item.at.distance_to(pos + Vector2(50, 20)) < 120.0:
						_eat(item, 1.7 * strong)
			4:  # ELDEN BESLEME
				if fresh_beat:
					var food := _near(["engel", "kus"], pos + Vector2(120, -20), 330.0)
					if food.is_empty():
						_earn(pos, 0.3 * strong * _rate())
					else:
						if not quiet:
							fx.spores(sc(food.at), sc(pos), Parca.TINT[3])
						_eat(food, 1.6 * strong)
			5:  # MENDİL PARAŞÜT: süzülür, altından koli yağar
				vel.y = minf(vel.y, 34.0) - (520.0 * delta if t < 0.6 else 0.0)
				if t < 0.6:
					grounded = false
				vel.x = maxf(vel.x, 200.0)
				if fresh_beat:
					_spill(pos + Vector2(40, -50), 1, randf() < 0.3 * strong)
			7:  # ÇENE ÇALMA: bütün yol dinlemeye gelir
				if before <= 0.0:
					for i in 2:
						_loose(_part(randi() % _open), pos + Vector2(230 + i * 60, -120), {"state": 1, "vel": Vector2(vel.x, -60)})
				for item in things:
					if item.kind == "organ" and int(item.state) < 2 and carried() < room_for() and float(item.age) > 0.3:
						item.state = 2
				if fresh_beat:
					_earn(pos, 0.45 * strong * _rate())
					_spill(pos + Vector2(140, -60), 1)
			8:  # ZİNCİRLEME HAPŞU
				if fresh_beat and beat % 2 == 0:
					_blow(pos + Vector2(70, 0), 300.0, Vector2(260, -260), 1.3 * strong)
					_sneeze(pos + Vector2.from_angle(randf() * TAU) * 40.0, Vector2.from_angle(randf() * TAU))
					vel.y = minf(vel.y, -170.0)
					grounded = false
					_whirl(1.6)
					_earn(pos, 0.7 * strong * _rate())
			9:  # ALKIŞ: iki dev el ekranı kapatır
				if before < 0.42 and t >= 0.42:
					var crushed := 0
					for item: Dictionary in things.duplicate():
						if item.kind in ["engel", "kus"] and absf(sc(item.at).x - 320.0) < 380.0:
							_eat(item, 1.5 * strong)
							_spill(item.at, 1)
							crushed += 1
					_earn(pos, (2.0 + crushed * 0.4) * strong * _rate())
					play("tokat", 0.6)
					jolt(6.0, 0.25)
	acts = acts.filter(func(act: Dictionary) -> bool: return float(act.t) < float(act.life))


## İki organ kaynaştı: sökülmeyen DEMİRBAŞ olur.
func _born(kind: int, a: int, b: int) -> void:
	for slot in 12:
		if not truck[slot].is_empty() and int(truck[slot].kay) >= 0 and not int(truck[slot].kay) in sira.saved:
			truck[slot] = {}
	truck[b] = {}
	truck[a] = _part(Parca.PAIRS[kind][0], kind)
	_mounted(a)
	shout(Parca.name_of("kay_%d" % kind) + " VİDALANDI", RetroUI.ACCENT_AMBER)
	play("paket_dogdu", 0.8)
	jolt(4.0, 0.25)
	if not quiet:
		fx.ring(sc(pos), RetroUI.ACCENT_AMBER, 120.0, 0.5)
		fx.burst(sc(pos), RetroUI.ACCENT_AMBER, 24, 240.0)
	_keep()


## İki demirbaş harcanır, bütün yol çıldırır.
func _last(kind: int) -> void:
	held = {}
	finale = {"kind": kind, "t": 0.0, "beat": 0, "wild": wild()}
	if not wild():
		sira.saved.erase(kind)
		sira.saved.erase(5 - kind)
		for slot in 12:
			if not truck[slot].is_empty() and int(truck[slot].kay) >= 0 and not int(truck[slot].kay) in sira.saved:
				truck[slot] = {}
	note("son_%d" % kind)
	shout(Parca.name_of("son_%d" % kind), RetroUI.ACCENT_AMBER)
	play("kaydir", 0.5)
	jolt(8.0, 0.5)
	_keep()


func _step_finale(delta: float) -> void:
	if finale.is_empty():
		return
	finale.t = float(finale.t) + delta
	var t: float = finale.t
	var beat := int(t / 0.3)
	var fresh_beat := beat > int(finale.beat)
	finale.beat = maxi(beat, int(finale.beat))
	var soft := 0.45 if wild() else 1.0
	match int(finale.kind):
		0:  # Yolu, engeli, her şeyi yutar
			vel.x = maxf(vel.x, 330.0)
			for item: Dictionary in things.duplicate():
				if item.kind != "organ" and item.at.distance_to(pos + Vector2(40, 0)) < 170.0:
					_eat(item, 1.6)
			if fresh_beat:
				_earn(pos, 2.2 * soft * _rate())
				var spot := pos.x + 380.0
				_thing("engel", randi() % 6, Vector2(spot, land(spot) - 20.0))
				play("gol_ham", 0.6, 60)
				jolt(4.0, 0.2)
		1:  # Uçar, koli yağar
			vel = Vector2(maxf(vel.x, 300.0), clampf((land(pos.x) - 200.0 + 40.0 * sin(t * 3.0) - pos.y) * 3.0, -260.0, 200.0))
			grounded = false
			if fresh_beat:
				_spill(pos + Vector2(200, -60), 3, beat % 2 == 0)
				for item in things:
					if item.kind in ["koli", "kus"]:
						item.pull = true
				_earn(pos, 1.0 * soft * _rate())
		_:  # Evler kapıya gelir, her biri kendi organını alır
			if fresh_beat and t < 3.6:
				_earn(pos + Vector2(randf_range(-140, 140), -40), 3.4 * soft * _rate(), true)
				_spill(pos + Vector2(100, -80), 1, true)
				play("top", 0.9 + 0.05 * beat, 60)
				jolt(3.0, 0.15)
	if t > 4.2:
		finale = {}
		_earn(pos, 9.0 * soft * _rate(), true)
		play("nakavt", 1.0)
		jolt(5.0, 0.3)


# ---------------------------------------------------------------- ana adım

func step(delta: float) -> void:
	_idle += delta
	_rage = maxf(0.0, _rage - delta)
	horn_flash = maxf(0.0, horn_flash - delta)
	_hand(delta)
	# Elinde organ varken dünya yavaşlar: yer seçmek acele işi değildir.
	var pace := delta * (0.45 if not held.is_empty() else 1.0)
	horn = maxf(0.0, horn - pace * swift())
	_drive(pace)
	_work(pace)
	_step_acts(pace)
	_step_finale(pace)
	if tasin.slow() and finale.is_empty():
		vel.x = minf(vel.x, 78.0)
	_step_things(pace)
	_step_homes(pace)
	tasin.step(pace)
	_step_extras(pace)
	_step_event(pace)
	ghosts.append(pos)
	if ghosts.size() > 32:
		ghosts.pop_front()
	var goal := Vector2(pos.x - 210.0 - tasin.room() + clampf(vel.x * 0.1, 0.0, 30.0), clampf(lerpf(land(pos.x + 60.0) - 282.0, pos.y - 150.0, 0.45 if pos.y < land(pos.x) - 150.0 else 0.0), -400.0, 400.0))
	if not pile.is_empty():
		# Kule sığsın diye kamera yukarı bakar.
		goal.y -= 38.0
	cam.x = goal.x if absf(goal.x - cam.x) > 900.0 else lerpf(cam.x, goal.x, 1.0 - exp(-7.0 * pace))
	cam.y = lerpf(cam.y, goal.y, 1.0 - exp(-4.0 * pace))
	_make(pos.x + 1000.0)
	var now := floori(pos.x / SEMT)
	if now > semt:
		semt = now
		job("semt")
		_earn(pos, 5.0 * _rate(), true)
		shout("YENİ SEMT: " + THEMES[semt % 4], Color("fff2a0"))
		play("dll_al", 1.0)
	for one in pile:
		one.hop = maxf(0.0, float(one.hop) - delta * 1.5)
	_pay_out(pace)
	if not quiet:
		art.tick(delta)


func _step_homes(delta: float) -> void:
	for home in homes:
		home.joy = maxf(0.0, float(home.joy) - delta * 0.7)
		if int(home.done) != 0:
			continue
		# Kaçırılan müşteri küsmez: kamyonda ya da elinde aradığı organ varsa bacaklanıp bir süre yanında koşar.
		var run: float = home.get("run", 2.6)
		if run > 0.0 and float(home.x) < pos.x - 96.0 and tasin.phase == 0 and _has(int(home.t)):
			home.run = run - delta
			home.x = maxf(float(home.x), pos.x - 96.5)
		# Fırlatılan organ kapıya değdi mi?
		var door := Rect2(float(home.x) - 48.0, land(home.x) - 108.0, 108.0, 108.0)
		for item: Dictionary in things:
			if item.kind == "organ" and item.has("thrown") and int(item.state) == 1 and int(item.part.t) == int(home.t) and door.has_point(item.at):
				item.state = 9
				_deliver(home, item.part, true)
				break
	if not giant.is_empty():
		giant.joy = maxf(0.0, float(giant.joy) - delta)
		giant.at = Vector2(cam.x + 500.0 + 16.0 * sin(clock * 2.0), land(cam.x + 500.0) - 74.0 - 9.0 * absf(sin(clock * 9.0)))
		if giant.has("bye"):
			giant.bye = float(giant.bye) - delta
			if float(giant.bye) <= 0.0:
				giant = {}


func _has(t: int) -> bool:
	return not held.is_empty() and int(held.part.kay) < 0 and int(held.part.t) == t or truck.any(func(part: Dictionary) -> bool: return not part.is_empty() and int(part.kay) < 0 and int(part.t) == t)


func _step_extras(delta: float) -> void:
	if _echo > 0.0:
		_echo -= delta
		if _echo <= 0.0:
			honk(false, 0.6 * rule_power())
	for slot in 12:
		var part := truck[slot]
		if part.is_empty() or int(part.kay) < 0:
			continue
		part.fuse = float(part.get("fuse", 4.0)) - delta * (1.0 + 0.5 * up("staj"))
		if float(part.fuse) <= 0.0 and finale.is_empty():
			part.fuse = 9.0
			part.beat = 1.0
			_effect(int(part.kay), 0.8 * power(part))
	if has_up("oto"):
		_auto -= delta
		if _auto <= 0.0:
			_auto = 8.0
			honk(false)
	if has_up("takla"):
		_flip -= delta
		if _flip <= 0.0 and grounded:
			_flip = 7.0
			_kick = 0.0
			kick()


# ---------------------------------------------------------------- para

func _rate() -> float:
	return PAY * (0.6 if wild() else 1.0) * (1.0 + up("ucret")) * sqrt(strength()) * double() * (1.5 if _rage > 0.0 else 1.0)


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
		_bank_at = sc(where)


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
		fx.word(sc(where).clamp(Vector2(70, 80), Vector2(570, 320)) - Vector2(0, 30), words, tint, size_now)


# ---------------------------------------------------------------- olaylar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


func _step_event(delta: float) -> void:
	if _event.is_empty():
		if tasin.phase != 0 or tasin.next <= 0.0:
			return
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and sira.runs >= 6:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _is("gecit") and bridge_x > 0.0 and absf(pos.x - bridge_x) < 28.0:
		var swept := 0
		for slot in 12:
			if not truck[slot].is_empty() and facing(slot) == 2 and int(truck[slot].kay) < 0:
				var part: Dictionary = truck[slot]
				truck[slot] = {}
				_loose(part, pos + arm(slot), {"state": 1, "vel": Vector2(vel.x + 340.0, -140.0), "spin": 10.0})
				swept += 1
		if swept > 0:
			_blow(pos + Vector2(180, 0), 220.0, Vector2(460, -180), 1.4)
			_earn(pos, 2.2 * swept * _rate() * (0.45 if wild() else 1.0), true)
			_say(pos, "KÖPRÜ FIRLATTI!", Color("ffaa44"), 14)
			play("patla", 1.1)
			jolt(5.0, 0.25)
		else:
			_say(pos, "SIĞDI!", RetroUI.TEXT_LIGHT, 12)
		bridge_x = _bridge(pos.x + 580.0) if _event_left > 3.0 else -1.0
	if _is("kasirga"):
		spin = clampf(spin + 13.0 * delta, -12.0, 12.0)
		if grounded and randf() < delta * 1.6:
			vel.y = -330.0
			grounded = false
			pos.y -= 3.0
		for item in things:
			if item.kind == "engel" and int(item.state) == 0 and sc(item.at).x < 520.0 and randf() < delta * 1.2:
				_fling(item, Vector2(randf_range(-60, 160), -330.0), 1.0)
	if _event_tick <= 0.0:
		_event_tick = 0.7
		if _is("bavul") and _event_left > 1.0:
			_loose(_part(randi() % _open), Vector2(cam.x + randf_range(240.0, 600.0), cam.y - 10.0), {"state": 1, "vel": Vector2(vel.x * 0.7, 60.0), "spin": 7.0})
		if _is("kasirga"):
			_spill(pos + Vector2(140, -60), 2)
		if _is("dev") and not giant.is_empty() and things.filter(func(item: Dictionary) -> bool: return item.kind == "organ").size() < 3:
			_loose(_part(randi() % _open), Vector2(cam.x + 380.0, cam.y + 40.0), {"state": 1, "vel": Vector2(vel.x * 0.8, 0)})
	if _event_left <= 0.0:
		_end_event()


func _end_event() -> void:
	if _is("kantar") and finale.is_empty():
		var count := carried()
		_earn(pos, count * (1.2 + 0.18 * count) * _rate() * (0.45 if wild() else 1.0), true)
		_say(pos, "KANTAR: %d ORGAN" % count, RetroUI.ACCENT_AMBER, 15)
		play("dll_al", 0.8)
	if not giant.has("bye"):
		giant = {}
	bridge_x = -1.0
	_event = {}
	_also = ""
	_event_next = randf_range(14.0, 20.0) * rush()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	bridge_x = -1.0
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"yokus", "kopru", "trafik", "altin":
			_remake()
		"dev":
			giant = {"got": [], "at": Vector2(cam.x + 700.0, land(cam.x + 700.0) - 74.0), "joy": 0.0}
		"gecit":
			bridge_x = _bridge(pos.x + 520.0)


## Köprü çukura ve ev önüne kurulmaz; ardında yıkılacak iki engel durur.
func _bridge(x: float) -> float:
	while pits.any(func(pit: Dictionary) -> bool: return x > float(pit.x0) - 70.0 and x < float(pit.x1) + 70.0) or homes.any(func(home: Dictionary) -> bool: return absf(float(home.x) - x) < 110.0):
		x += 40.0
	for far: float in [150.0, 230.0]:
		if pit_at(x + far).is_empty():
			_thing("engel", randi() % 6, Vector2(x + far, land(x + far) - 20.0))
	return x


## Olay yolu değiştirir: ekranın dışındaki bölümler yeniden kurulur.
func _remake() -> void:
	var first := ceili((cam.x + 660.0) / CHUNK)
	if first >= made:
		return
	made = first
	var x := made * CHUNK
	for i: int in points.keys():
		if i > floori(x / SEG):
			points.erase(i)
	things = things.filter(func(item: Dictionary) -> bool: return item.at.x < x)
	homes = homes.filter(func(home: Dictionary) -> bool: return float(home.x) < x)
	pits = pits.filter(func(pit: Dictionary) -> bool: return float(pit.x0) < x)
	_last_home = minf(_last_home, x - 300.0)
	_make(pos.x + 1000.0)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["bavul", "trafik"], ["kasirga", "altin"], ["yokus", "bavul"], ["dev", "bavul"], ["trafik", "kasirga"], ["kantar", "bavul"]]


var _wild_last := false


func wild_ready() -> bool:
	return (finale.is_empty() or bool(finale.get("wild", false))) and swing.is_empty() and tasin.phase == 0


func wild_start() -> void:
	_wild_last = false
	held = {}
	_end_event()
	tasin.stop()
	pile.clear()
	# Yoldaki evler ayaklanıp biner.
	for home in homes:
		if absf(sc(Vector2(home.x, 0)).x - 320.0) < 400.0 and pile.size() < 3:
			pile.append({"body": home.body, "hop": 1.0, "got": home.got, "t": home.t})
	homes.clear()
	play("kaydir", 0.6)


func wild_beat(n: int) -> void:
	_end_event()
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	if n >= 5 and not _wild_last and not pile.is_empty():
		_wild_last = true
		_end_event()
		_topple()
		_last(2)
	else:
		# Yıkılan kule dört evle yeniden kurulur, son dalgada bir daha yıkılır.
		for i in 4 if n >= 5 else 2:
			if pile.size() < 9:
				pile.append({"body": randi() % 6, "hop": 1.0, "got": {}, "t": randi() % _open})
		_effect([0, 8, 7, 4, 9][n % 5], 0.8)
	jolt(2.0 + n, 0.3)


## Kule yıkılır: evler dağılır, koli saçılır.
func _topple() -> void:
	for i in pile.size():
		_spill(pos - Vector2(0, 90.0 + i * 24.0), 3, true)
	if not quiet:
		art.fall = pile.duplicate()
		art.fall_t = 0.0
	pile.clear()
	jolt(8.0, 0.5)


func wild_end() -> void:
	_wild_last = false
	_end_event()
	pile.clear()
	_event_next = 16.0
	_last_home = pos.x - 200.0
	# Fazla binenler iner.
	while carried() > room_for():
		_drop_one()


func wild_skip() -> void:
	_wild_last = false
	finale = {}
	swing = {}
	tasin.stop()
	sira.runs = maxi(sira.runs, Parca.OPEN_AT[3])
	_opened_new()


# ---------------------------------------------------------------- robot

var _bot_wait := 0.4
var _bot_mode := 0
var _bot_goal := Vector2.ZERO
var _bot_what := ""
var _bot_id := 0
var _bot_slot := 0


## Orta karar oyuncu: geçtiği evin organını verir, yoldakini boş yana takar, korna dolunca çalar, arada sandığı devirir.
func bot(delta: float) -> void:
	_bot_wait -= delta
	pad.fire = _bot_mode == 2
	if not finale.is_empty():
		pad.fire = false
		_bot_mode = 0
		return
	if horn <= 0.0 and held.is_empty() and randf() < delta * 1.2:
		pad.alt = true
	match _bot_mode:
		0:
			if _bot_wait <= 0.0:
				_bot_think()
		1:
			var from := _bot_from()
			if not from.is_finite():
				_bot_mode = 0
				return
			pad.aim = pad.aim.move_toward(from, 700.0 * delta)
			if pad.aim.distance_to(from) < 7.0:
				pad.tap = true
				pad.fire = true
				_bot_mode = 2 if _bot_what != "kick" else 0
				_bot_wait = 1.2
		2:
			var goal := _bot_to()
			if not goal.is_finite() or held.is_empty() and _bot_wait < 1.0:
				pad.fire = false
				_bot_mode = 0
				_bot_wait = 0.3
				return
			pad.aim = pad.aim.move_toward(goal, 620.0 * delta)
			if pad.aim.distance_to(goal) < 5.0:
				pad.fire = false
				_bot_mode = 0
				_bot_wait = randf_range(0.25, 0.7)


func _bot_from() -> Vector2:
	match _bot_what:
		"kick":
			return sc(pos)
		"tak":
			for item in things:
				if int(item.uid) == _bot_id:
					return sc(item.at) if sc(item.at).x > 20.0 else Vector2.INF
			return Vector2.INF
	return sc(pos + arm(_bot_slot)) if not truck[_bot_slot].is_empty() else Vector2.INF


func _bot_to() -> Vector2:
	match _bot_what:
		"tak":
			return sc(pos + arm(_bot_slot))
		"dev":
			return sc(giant.at) if not giant.is_empty() else sc(pos + arm(_bot_slot))
		"kule":
			return sc(pos - Vector2(0, 76))
		"vagon":
			for wagon in tasin.wagons:
				if int(wagon.uid) == _bot_id:
					return sc(wagon.at + Vector2(0, -30))
			return sc(pos + arm(_bot_slot))
		"son":
			return sc(pos + arm(_bot_id))
	for home in homes:
		if int(home.uid) == _bot_id:
			return sc(Vector2(home.x, land(home.x)) + FACE[home.t]) if sc(Vector2(home.x, 0)).x > 30.0 else sc(pos + arm(_bot_slot))
	return sc(pos + arm(_bot_slot))


func _bot_think() -> void:
	var own: Array = range(12).filter(func(slot: int) -> bool: return not truck[slot].is_empty() and int(truck[slot].kay) < 0)
	var best: Array = own.duplicate()
	best.sort_custom(func(a: int, b: int) -> bool: return worth(truck[a]) > worth(truck[b]))
	for a in 12:
		for b in 12:
			if a != b and not truck[a].is_empty() and not truck[b].is_empty() and int(truck[a].kay) >= 0 and int(truck[a].kay) + int(truck[b].kay) == 5 and int(truck[b].kay) >= 0:
				_bot_go("son", b, a)
				return
	if not giant.is_empty() and not giant.has("bye") and own.size() > 1:
		_bot_go("dev", 0, best[0])
		return
	if wild() and not pile.is_empty() and own.size() > 3:
		_bot_go("kule", 0, best[0])
		return
	if tasin.on() and own.size() > 2:
		for wagon in tasin.wagons:
			if wagon.got.is_empty() and float(wagon.share) >= 1.0:
				_bot_go("vagon", wagon.uid, best[0])
				return
	for home in homes:
		var x := sc(Vector2(home.x, 0)).x
		if int(home.done) == 0 and x > 120.0 and x < 560.0:
			for slot: int in best:
				if int(truck[slot].t) == int(home.t) and (float(truck[slot].km) > 1.5 or sira.runs < 6):
					_bot_go("ver", home.uid, slot)
					return
	if carried() < room_for():
		var loose := things.filter(func(item: Dictionary) -> bool: return item.kind == "organ" and int(item.state) < 2 and sc(item.at).x > 60.0 and sc(item.at).x < 600.0)
		if not loose.is_empty():
			var free: Array = range(12).filter(func(slot: int) -> bool: return truck[slot].is_empty())
			if free.is_empty():
				return
			var low := free.filter(func(slot: int) -> bool: return facing(slot) == 0)
			_bot_go("tak", loose[0].uid, low[0] if not low.is_empty() and force(0, 0) + force(3, 0) + force(1, 0) < 2.0 else free.pick_random())
			return
	_bot_wait = 0.4
	if carried() > 2 and grounded and randf() < 0.12:
		_bot_go("kick", 0, 0)


func _bot_go(what: String, id_now: int, slot: int) -> void:
	_bot_what = what
	_bot_id = id_now
	_bot_slot = slot
	_bot_mode = 1


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	sira.xp.fill(Parca.XP[1])
	sira.saved.clear()
	acts.clear()
	held = {}
	_clear_truck()
	horn = 0.0
	var plan: Array = [0, 1, 0, 1, 3, -1, 3, -1, -1, 2, -1, -1]
	match what:
		"tasin":
			plan = [0, -1, 3, 1, 0, -1, 2, 1, -1, 3, -1, 2]
		"devril":
			plan = [0, -1, 0, 2, -1, 2, 3, -1, 3, 1, -1, 1]
			_flip = 1.0
		"korna":
			game.progress.boards["nakliyat:zincir"] = maxi(2, lv("zincir"))
			plan = [0, 1, 2, 3, 3, -1, -1, -1, -1, -1, 0, 0]
		"evrim":
			sira.xp.fill(Parca.XP[2])
			for i in 4:
				game.progress.boards["nakliyat:" + Parca.NEED[i]] = maxi(1, lv(Parca.NEED[i]))
			sira.mature(self)
		"kay":
			plan = [0, -1, 0, -1, 1, -1, -1, -1, -1, -1, -1, -1]
		"son0", "son1", "son2":
			plan = [0, -1, 0, -1, -1, -1, -1, -1, -1, -1, -1, -1]
	for slot in 12:
		if int(plan[slot]) >= 0:
			truck[slot] = _part(plan[slot])
			truck[slot].km = 4.0
	if what == "tasin":
		tasin.start()
	if what == "kay":
		for i in 3:
			sira.saved.append(i)
			note("kay_%d" % i)
			truck[[3, 7, 10][i]] = _part(Parca.PAIRS[i][0], i)
	elif what.begins_with("son"):
		var kind := int(what.right(1))
		for i in 2:
			var which := kind if i == 0 else 5 - kind
			sira.saved.append(which)
			note("kay_%d" % which)
			truck[[4, 7][i]] = _part(Parca.PAIRS[which][0], which)
			truck[[4, 7][i]].fuse = 14.0
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return "x %d hız %d semt %d teslim %d taşınan %d şey %d deneyim %s dikiş %s demirbaş %s iş %d olay %s" % [int(pos.x), int(vel.x), semt, sira.runs, carried(), things.size(), sira.xp, sira.glue, sira.saved, sira.done.count(true), _event.get("id", "-")]


func _draw() -> void:
	art.draw()
