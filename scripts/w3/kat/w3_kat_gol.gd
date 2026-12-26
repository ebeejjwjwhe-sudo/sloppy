extends W3Kat
## KAT 1, İNDİRME GÖLÜ: balık tutma. Oltayı at, kancayı fareyle gölgeye götür, vurunca tıkla, çekme çubuğunda dosyayı yeşilin içinde tut.
## Tutulan dosya kovaya düşer; kova dolunca (ya da boşlukla) toptan satılır. Sudaki her şey _base dönüşümüyle çizilir ki "SUYU TERS ÇEVİR" gölü tavana asabilsin.

const NAME := "İNDİRME GÖLÜ"
const ICON := ["mp3", 0, 0.6, 6]
const HOW: Array[String] = [
	"Gölden dosya tut, kovaya at, kovayı sat.",
	"Sol tık basılı tut, bırak: olta uçar. Kanca fareni izler: gölgeye götür.",
	"[!] çıkınca tıkla. Sonra basılı tutunca yeşil yükselir, bırakınca iner.",
	"Dolu kova kendini satar, hem de pahalıya. BOŞLUK: hemen sat.",
]
const GOAL := 90.0
const GOAL_TEXT := "Tutulan dosya"

const BOARD: Array[Dictionary] = [
	{"id": "fiyat", "name": "PAZARLIKÇI AĞZI", "text": "Kova daha pahalıya satılır.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.18, "unit": "x", "sheet": "tohum", "frame": 0},
	{"id": "olta", "name": "KARBON OLTA", "text": "Dosya daha çabuk iner: çubuk hızlı dolar.", "cost": 6.0, "grow": 1.6, "most": 8, "value": 0.14, "unit": "x", "sheet": "disket_bicak", "frame": 0},
	{"id": "yesil", "name": "GENİŞ KEPÇE", "text": "Çubuktaki yeşil bölge uzar.", "cost": 9.0, "grow": 1.62, "most": 6, "value": 0.13, "unit": "%", "sheet": "dosya", "frame": 1},
	{"id": "yem", "name": "KOKMUŞ YEM", "text": "Gölgeler kancayı uzaktan duyar, çabuk ısırır.", "cost": 11.0, "grow": 1.6, "most": 6, "value": 0.2, "unit": "x", "sheet": "cerez", "frame": 0},
	{"id": "misina", "name": "UZUN MİSİNA", "text": "Bir kat daha derine iner. Dipte pahalı dosyalar yatar.", "cost": 40.0, "grow": 3.6, "most": 3, "value": 1.0, "unit": "+", "sheet": "dis", "frame": 2},
	{"id": "kova", "name": "DERİN KOVA", "text": "Kovaya bir dosya daha sığar. Her dosya toptan primini büyütür.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 1.0, "unit": "+", "base": 3.0, "sheet": "saksi", "frame": 1},
	{"id": "buyutec", "name": "BÜYÜTEÇ", "text": "Nadir dosya ve GB boyu ihtimali artar.", "cost": 28.0, "grow": 1.7, "most": 6, "value": 0.18, "unit": "%", "sheet": "cubuk", "frame": 0},
	{"id": "seri", "name": "TERTEMİZ ÇEKİŞ", "text": "Kusursuz çekiş primi, arka arkaya geldikçe katlanır.", "cost": 24.0, "grow": 1.7, "most": 6, "value": 0.03, "unit": "%", "sheet": "yaldiz", "frame": 0},
	{"id": "oltaci", "kind": "u", "name": "OLTANIN UCUNDA OLTACI", "text": "Kancaya minik bir oltacı asılır. Her tutuşta o da kendi oltasıyla bir dosya tutar.", "bad": "Ağırlık yapar: yeşil bölge biraz ağır kalkar.", "cost": 70.0, "grow": 1.0, "most": 1, "need": 14.0, "value": 1.0, "unit": "+", "sheet": "disket", "frame": 0},
	{"id": "canliyem", "kind": "u", "name": "YEM OLARAK BALIK", "text": "Kovadaki en ucuz dosya kancaya takılır. Onu yemeye gelen bir boy nadir ve yarı kat pahalıdır.", "bad": "Her atış kovadan bir dosya yer.", "cost": 150.0, "grow": 1.0, "most": 1, "need": 30.0, "value": 1.0, "unit": "+", "sheet": "mp3", "frame": 6},
	{"id": "ters", "kind": "u", "name": "SUYU TERS ÇEVİR", "text": "Göl arada bir tavana yapışır. O sırada tutulan her şey iki kat eder.", "bad": "Tersken yeşil bölge de ters çalışır.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 48.0, "value": 1.0, "unit": "+", "sheet": "boya_damla", "frame": 0},
	{"id": "binici", "kind": "u", "name": "BALIK SENİ ÇEKSİN", "text": "Kaçan dosya seni suya çeker. Sırtında gezer, fareyle sürer, çarptığın her dosyayı kovaya atarsın.", "bad": "Islak dönersin: kovanın en ucuzu suya düşer.", "cost": 450.0, "grow": 1.0, "most": 1, "need": 68.0, "value": 1.0, "unit": "+", "sheet": "film", "frame": 0},
	{"id": "dinamit", "kind": "u", "name": "CTRL+A", "text": "Sağ tık: imlecin çevresindeki bütün dosyaları seçer ve patlatarak yüzeye çıkarır. 14 saniyede bir.", "bad": "Patlayan dosya yarı fiyata gider.", "cost": 750.0, "grow": 1.0, "most": 1, "need": 95.0, "value": 1.0, "unit": "+", "sheet": "virus", "frame": 2},
	{"id": "ring", "kind": "u", "name": "KOVA RİNGİ", "text": "Kovadakiler kavga eder. Kazanan kaybedeni yutar, onun bir buçuk katı kadar değerlenir. Altı kez kazanan kendini sattırır.", "bad": "Kova geç dolar, gürültü hiç bitmez.", "cost": 1100.0, "grow": 1.0, "most": 1, "need": 125.0, "value": 1.0, "unit": "+", "sheet": "dosya", "frame": 5},
]

## Ek alanlar: layer 0-3 (sığ, orta, dip, çukur), worth değer, way çekilirken huyu, pace hızı, look çizimi.
const DEX: Array[Dictionary] = [
	{"id": "mp3", "name": "ŞARKI.MP3", "text": "Nakaratı üç gün kafandan çıkmaz.", "rare": 0, "sheet": "mp3", "frame": 0, "layer": 0, "worth": 3.0, "way": "sakin", "pace": 0.75, "look": "sayfa", "size": 0.62},
	{"id": "tmp", "name": "~GEÇİCİ.TMP", "text": "Geçiciydi. 2009'dan beri burada.", "rare": 0, "sheet": "dis", "frame": 0, "layer": 0, "worth": 2.6, "way": "titrek", "pace": 0.7, "look": "deniz", "size": 0.8},
	{"id": "kedi", "name": "KEDİ (214).JPG", "text": "İlk 213'ü de aynı kedi.", "rare": 0, "sheet": "altin_kedi", "frame": 0, "layer": 0, "worth": 3.4, "way": "ziplar", "pace": 0.8, "look": "sayfa", "size": 0.5},
	{"id": "txt", "name": "YENİ METİN BELGESİ.TXT", "text": "İçi boş. Yine de kaydetmişsin.", "rare": 1, "sheet": "cikti", "frame": 0, "layer": 0, "worth": 4.6, "way": "durur", "pace": 0.9, "look": "sayfa", "size": 0.75},
	{"id": "gif", "name": "HAREKETLİ.GIF", "text": "Üç karesi var. Üçü de çok hareketli.", "rare": 1, "sheet": "yalniz", "frame": 0, "layer": 0, "worth": 5.0, "way": "isinlanir", "pace": 1.0, "look": "govde", "size": 0.75, "tint": "ff8fd0", "mark": ">"},
	{"id": "lnk", "name": "KISAYOL.LNK", "text": "Koyun değil. Koyuna giden yol.", "rare": 2, "sheet": "koyun", "frame": 0, "layer": 0, "worth": 7.5, "way": "ziplar", "pace": 1.0, "look": "sayfa", "size": 0.6},
	{"id": "avi", "name": "FİLM.AVİ", "text": "Altyazısı başka filmin.", "rare": 0, "sheet": "film", "frame": 0, "layer": 1, "worth": 4.4, "way": "dalar", "pace": 0.85, "look": "sayfa", "size": 0.8},
	{"id": "ttf", "name": "KOMİK YAZI.TTF", "text": "Cenaze ilanında kullanılmış.", "rare": 0, "sheet": "dosya", "frame": 0, "layer": 1, "worth": 4.0, "way": "ziplar", "pace": 0.95, "look": "govde", "size": 0.8, "tint": "ffc93a", "mark": "A"},
	{"id": "zip", "name": "ARŞİV.ZİP", "text": "İçinde bir zip var. Onun içinde de.", "rare": 1, "sheet": "yarasa", "frame": 0, "layer": 1, "worth": 5.0, "way": "agir", "pace": 0.8, "look": "sayfa", "size": 0.8},
	{"id": "demo", "name": "DENEME SÜRÜMÜ", "text": "30 günün var. 29'u kurulumda geçti.", "rare": 1, "sheet": "beta_paket", "frame": 0, "layer": 1, "worth": 5.5, "way": "durur", "pace": 1.05, "look": "sayfa", "size": 0.65},
	{"id": "doc", "name": "SON_SON_V2.DOC", "text": "Hemen arkasından v3 geliyor.", "rare": 2, "sheet": "cikti", "frame": 1, "layer": 1, "worth": 7.0, "way": "isinlanir", "pace": 1.1, "look": "sayfa", "size": 0.95, "tint": "8fc4ff"},
	{"id": "torrent", "name": "TORRENT YILANI", "text": "Yüz parçadan doksan dokuzu tamam.", "rare": 2, "sheet": "firca_izi", "frame": 0, "layer": 1, "worth": 7.5, "way": "dalga", "pace": 1.0, "look": "yilan", "size": 0.9, "tint": "62d67a"},
	{"id": "crack", "name": "CRACK_%100_TEMİZ.EXE", "text": "Temiz olduğunu kendisi yazmış.", "rare": 3, "sheet": "korsan", "frame": 0, "layer": 1, "worth": 11.0, "way": "dalar", "pace": 1.3, "look": "sayfa", "size": 0.85},
	{"id": "iso", "name": "KURULUM.İSO", "text": "Sürücüsü olmayan bir çağa ait.", "rare": 0, "sheet": "yaldiz", "frame": 0, "layer": 2, "worth": 6.2, "way": "sakin", "pace": 1.1, "look": "tekerlek", "size": 0.9},
	{"id": "cerez", "name": "TAKİP ÇEREZİ", "text": "Dünden beri arkandaydı.", "rare": 1, "sheet": "cerez", "frame": 0, "layer": 2, "worth": 7.2, "way": "titrek", "pace": 1.1, "look": "govde", "size": 0.7, "tint": "c98a4b", "mark": "o"},
	{"id": "readme", "name": "BENİOKU (3 GB).TXT", "text": "Okuyan olmadı. Şişti.", "rare": 2, "sheet": "dosya", "frame": 1, "layer": 2, "worth": 9.5, "way": "agir", "pace": 0.95, "look": "balon", "size": 1.1, "tint": "f4e7cb"},
	{"id": "dll", "name": "KAYIP.DLL", "text": "Yıllardır aranıyordu. Burada saklanmış.", "rare": 2, "sheet": "carpi", "frame": 0, "layer": 2, "worth": 9.5, "way": "durur", "pace": 1.25, "look": "yengec", "size": 0.9, "tint": "e2683d"},
	{"id": "yazici", "name": "YAZICI SÜRÜCÜSÜ", "text": "Tutuldu ama bilgisayar görmüyor.", "rare": 3, "sheet": "antivirus", "frame": 0, "layer": 2, "worth": 14.0, "way": "durur", "pace": 1.4, "look": "govde", "size": 1.0, "tint": "9fb0c6", "mark": "?"},
	{"id": "fatura", "name": "FATURANIZ.PDF.EXE", "text": "Borcun yok. Artık var.", "rare": 3, "sheet": "virus", "frame": 0, "layer": 2, "worth": 16.0, "way": "isinlanir", "pace": 1.25, "look": "sayfa", "size": 0.6},
	{"id": "foto", "name": "SİLİNMİŞ FOTOĞRAF", "text": "Silmiştin. O seni silmedi.", "rare": 2, "sheet": "portre", "frame": 0, "layer": 3, "worth": 12.0, "way": "dalga", "pace": 1.25, "look": "hayalet", "size": 0.9, "tint": "bfe6ff"},
	{"id": "404", "name": "BALIK BULUNAMADI (404)", "text": "Tuttun mu, tutmadın mı, belli değil.", "rare": 3, "sheet": "hata", "frame": 0, "layer": 3, "worth": 17.0, "way": "kayip", "pace": 1.2, "look": "kesik", "size": 1.0, "tint": "ff6a5a"},
	{"id": "flac", "name": "KAYIPSIZ ŞARKI", "text": "Farkı duyan yok. Söyleyen çok.", "rare": 4, "sheet": "mp3", "frame": 0, "layer": 3, "worth": 26.0, "way": "ziplar", "pace": 1.45, "look": "sayfa", "size": 0.8, "tint": "ffe04a"},
	{"id": "rar", "name": "ŞİFRESİ UNUTULMUŞ.RAR", "text": "İpucu: köpeğinin adı. Köpeğin olmadı.", "rare": 4, "sheet": "cop", "frame": 0, "layer": 3, "worth": 29.0, "way": "agir", "pace": 1.35, "look": "sandik", "size": 1.0, "tint": "a86f3a"},
	{"id": "internet", "name": "İNTERNETİN TAMAMI", "text": "Yedek almak istemişler. Yüzmeye başlamış.", "rare": 5, "sheet": "tebrik", "frame": 2, "layer": 1, "worth": 60.0, "way": "dalar", "pace": 1.25, "look": "dev", "size": 1.0, "tint": "5b6fd6"},
]

const RULES: Dictionary = {
	"yuvarla": {"name": "YUVARLANAN DOSYA", "text": "Tuttuğun dosya top olup suyun dibinde yuvarlanır, ezdiği iki dosyayı kovaya getirir."},
	"buyume": {"name": "HORMONLU GÖL", "text": "Bekleyen dosyalar şişer, iki buçuk kat eder. Şişman dosya geç çekilir."},
	"tekrar": {"name": "DOSYA (1)", "text": "Tuttuğun dosyanın kopyası az sonra döner, kancayı kendisi ısırır."},
	"bulasma": {"name": "MAVİ SULAR", "text": "Tuttuğun dosyanın komşuları mavi ekran verir, karnı havada kovaya çıkar."},
	"kavga": {"name": "GÖL KAVGASI", "text": "Yan yana yüzenler dövüşür. Kazanan şişer, yarı kat daha eder."},
	"miknatis": {"name": "DEMİRLİ YEM", "text": "Bütün gölgeler kancana akar. Çubuktaki sandık da yeşile yapışır."},
	"yercekimsiz": {"name": "HAVADA GÖL", "text": "Dosyalar sudan çıkıp havada yüzer: tıkla, kap. Yeşil bölge tüy gibi süzülür."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "matruska", "a": "oltaci", "b": "canliyem", "name": "MATRUŞKA OLTA", "text": "Minik oltacı yemi kendi tutar. Kovadan dosya gitmez."},
	{"id": "toptan", "a": "kova", "b": "fiyat", "name": "TOPTANCI", "text": "Dolu kova primi iki katına çıkar."},
	{"id": "dayak", "a": "dinamit", "b": "ring", "name": "MEYDAN DAYAĞI", "text": "Patlayan dosyalar kızgın gelir: yarı fiyat değil, tam fiyat."},
	{"id": "sorf", "a": "ters", "b": "binici", "name": "TAVANDA SÖRF", "text": "Göl tersken sırtına bindiğin dosya iki kat uzun gezdirir."},
	{"id": "derin", "a": "dinamit", "b": "misina", "name": "DERİNLİK BOMBASI", "text": "CTRL+A çok daha geniş patlar. Göldeki devi de bir kez yorar."},
	{"id": "suru", "a": "yem", "b": "buyutec", "name": "BEDAVA İNDİRME", "text": "Arada bir ısırık sürü getirir: yanındaki de kancaya takılır."},
	{"id": "tava", "a": "fiyat", "b": "bufe:ocak", "name": "BALIK TAVA", "text": "Kovayı büfe alır. Kovadaki her ayrı tür fiyatı biraz daha artırır."},
]

const BAKI: Dictionary = {
	"istif": {"need": "kova", "name": "KOVANIN KOVASI", "text": "Kova dolunca satılmaz, iki katına kadar üst üste yığılır. Her dosya primi büyütür."},
	"hinc": {"need": "olta", "name": "KAÇANI UNUTMA", "text": "Kaçan dosya kırmızı işaretlenip geri gelir. Tutarsan üç kat eder."},
	"uyku": {"need": "yem", "name": "KESTİREN OLTACI", "text": "Isırık kendiliğinden takılır. Elini çekince yeşil bölge dosyayı ağır ağır kendi izler."},
	"kibir": {"need": "seri", "name": "ALKIŞLI ÇEKİŞ", "text": "Kusursuz çekişte iskele alkışlar, dosya iki kat eder. Kusurluda biri öksürür."},
	"obur": {"need": "canliyem", "name": "KOVADAN ATIŞTIRMA", "text": "Satışta en ucuz dosyayı yer. Yedikçe yeşil bölge uzar, dosya kaçınca acıkır."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "yagmur", "name": "MODEM YAĞMURU", "text": "Dosyalar cızırtıya bayılır: hemen ısırır, yarı kat fazla eder", "time": 14.0, "tint": "6fd6ff"},
	{"id": "korsan", "name": "KORSAN AKINI", "text": "Kovayı soyuyorlar! Üstlerine tıkla", "time": 13.0, "tint": "c77dff"},
	{"id": "kesildi", "name": "İNTERNET KESİLDİ", "text": "Göl boşaldı. TIKLA TIKLA pompala", "time": 12.0, "tint": "ff6a5a"},
	{"id": "gece", "name": "GECE YARISI TORRENTİ", "text": "Nadirler uyandı. Karanlıkta parlayana git", "time": 16.0, "tint": "9a8cff"},
	{"id": "takildi", "name": "İNDİRME %99'DA TAKILDI", "text": "Son %1'i tıklayarak it: tutulan iki kat eder", "time": 18.0, "tint": "ffc93a"},
	{"id": "klasor", "name": "KLASÖR DEVRİLDİ", "text": "Gökten dosya yağıyor. Havada tıkla, kap", "time": 11.0, "tint": "ff9a3c"},
	{"id": "reklam", "name": "REKLAM DALGASI", "text": "Pencereler gölü kapladı. Çarpıya bas, parasını al", "time": 13.0, "tint": "ff8fd0"},
]

enum { IDLE, CHARGE, FLY, WAIT, BITE, PULL, RIDE }

const SURFACE := 134.0
const BANDS: Array[Vector2] = [Vector2(148, 184), Vector2(194, 232), Vector2(242, 284), Vector2(294, 336)]
const BAND_NAME: Array[String] = ["SIĞ", "ORTA", "DİP", "ÇUKUR"]
const ODDS: Array[float] = [10.0, 5.5, 2.6, 1.1, 0.45]
const SIZE_NAME: Array[String] = ["KB", "MB", "GB", "TB"]
const SIZE_WORTH: Array[float] = [1.0, 1.5, 2.3, 4.0]
## Bütün dosyaların para ayarı.
const PRICE := 0.27
const SIZE_TINT: Array[Color] = [Color("dfe8ee"), Color("8ed454"), Color("f7c331"), Color("ff8fd0")]
const FEET := Vector2(108, 118)
const TIP := Vector2(152, 74)
const PAIL := Vector2(58, 109)
const CHUTE := Vector2(19, 104)
const NEAR := 172.0
const FAR := 616.0
const BAR := Rect2(574, 162, 20, 176)
const MOST_FISH := 15
const GIANT := 23
const GIANT_WAIT := 62.0
const GIANT_STAY := 17.0
const BOOM_WAIT := 14.0

const SKY_TINT := Color(0.86, 0.92, 1.0)
const WATER_TOP := Color("3d8fbf")
const WATER_LOW := Color("15305f")
const FLOOR_NEAR := Color("274273")
const FLOOR_FAR := Color("2b2b4a")
const SHADOW := Color(0.1, 0.17, 0.34, 0.88)
const KNOWN := Color(0.55, 0.7, 0.9, 0.92)
const FOAM := Color("bfeaf5")
const NIGHT := Color(0.03, 0.02, 0.14, 0.5)

## Dosya türü başına en büyük boy; oyun açık kaldıkça durur.
static var _records: Dictionary[String, float] = {}

var _state := IDLE
var _power := 0.0
var _power_way := 1.0
var _fly := 0.0
var _land := 300.0
var _hook := Vector2(300, 160)
var _hook_from := Vector2.ZERO
var _waited := 0.0
var _bite := 0.0
var _early := false
## Kancadaki dosya.
var _prey := {}
## {kind, at, vx, base, phase, grow, ghost, mark, sick, puff}
var _fish: Array[Dictionary] = []
var _born := 0.0

# Çekme çubuğu (0 dip, 1 tepe).
var _zone := 0.0
var _zone_v := 0.0
var _mark := 0.3
var _mark_goal := 0.3
var _mark_v := 0.0
var _mark_wait := 0.0
var _share := 0.35
var _off := 0.0
var _pulled := 0.0
var _chest := -1.0
var _chest_got := 0.0
var _stuck := 0
var _chain := 0
var _clean := 0
var _fed := 0

## {kind, worth, q, size, left}
var _pail: Array[Dictionary] = []
var _selling: Array[Dictionary] = []
var _sell_wait := 0.0
var _sell_rate := 1.0
var _sell_step := 0
var _ring_wait := 2.5
var _last_brawl := 0.0

## Havadakiler: {what: dosya | korsan | reklam, kind, at, vx, vy, spin, turn, life, worth, load}
var _air: Array[Dictionary] = []
var _event := {}
var _event_left := 0.0
var _event_next := 30.0
var _event_tick := 0.0
var _event_last := ""
var _pump := 0.0
var _hot := 0
var _level := 1.0
var _surface := SURFACE
var _night := 0.0
var _giant_wait := 25.0
var _giant_wins := 0
var _boom_wait := 0.0
var _boom := {}
var _flip_wait := 18.0
var _flip := 0.0
var _turned := false
var _ride_left := 0.0
var _ride_at := Vector2.ZERO
var _ride_way := Vector2.RIGHT
var _balls: Array[Dictionary] = []
var _brawl := 0.0
var _float_wait := 4.0
var _card := {}
var _caught := 0
var _cheer := 0.0
var _base := Transform2D.IDENTITY
var _lag := 0.0
var _bot_fire := false
var _bot_wait := 0.0
## Bu karenin sarsıntısı.
var _sway := Vector2.ZERO
## ARANIYOR ilanı: bu dosyayı getiren üç katını alır.
var _wanted := 0
var _wanted_left := 45.0
var _wanted_done := 0.0


func begin() -> void:
	_fish.clear()
	for i in 9:
		var fish := _spawn()
		fish.at = Vector2(215.0 + i * 44.0, float(fish.base))


# ---------------------------------------------------------------- yardımcılar

func _depth() -> int:
	return clampi(lv("misina"), 0, 3)


static func floor_y(x: float) -> float:
	return 172.0 + 170.0 * smoothstep(170.0, 470.0, x) + 3.0 * sin(x * 0.05) + 2.0 * sin(x * 0.13)


func _deepest(x: float) -> float:
	return minf(floor_y(x) - 6.0, BANDS[_depth()].y)


func _cap() -> int:
	return 3 + lv("kova")


func _tier() -> float:
	return 0.34 * (1.0 + up("fiyat")) * (1.0 + 0.6 * _depth())


func _is(event: String) -> bool:
	return not _event.is_empty() and _event.id == event


## Göl koordinatı <-> ekran (göl ters dönmüş olabilir).
func _see(at: Vector2) -> Vector2:
	return Vector2(at.x, 382.0 - at.y) if _turned else at


func _pick(layer: int, boost := 0.0) -> int:
	var sum := 0.0
	var lift := 1.0 + up("buyutec") + (luck() - 1.0) + boost + (1.6 if _is("gece") else 0.0)
	for i in GIANT:
		if int(DEX[i].layer) == layer:
			sum += ODDS[int(DEX[i].rare)] * pow(lift, float(DEX[i].rare) * 0.8)
	var roll := randf() * sum
	for i in GIANT:
		if int(DEX[i].layer) == layer:
			roll -= ODDS[int(DEX[i].rare)] * pow(lift, float(DEX[i].rare) * 0.8)
			if roll <= 0.0:
				return i
	return 0


func _spawn(kind := -1, at := Vector2.INF) -> Dictionary:
	var layer := randi_range(0, _depth())
	if randf() < 0.45:
		layer = _depth()
	if kind < 0:
		kind = _pick(layer)
	layer = int(DEX[kind].layer)
	var band := BANDS[mini(layer, 3)]
	if at == Vector2.INF:
		var side := randf() < 0.5
		at = Vector2(650.0 if side else randf_range(260.0, 600.0), randf_range(band.x, band.y))
	var fish := {"kind": kind, "at": at, "vx": (-1.0 if at.x > 400.0 else 1.0) * randf_range(12.0, 30.0) * float(DEX[kind].pace), "base": at.y, "phase": randf() * TAU, "grow": 1.0, "ghost": 0.0, "mark": false, "sick": 0.0, "puff": 0.0}
	_fish.append(fish)
	return fish


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_boom_wait -= delta
	_cheer = maxf(0.0, _cheer - delta)
	if not _card.is_empty():
		_card.left -= delta
		if _card.left <= 0.0:
			_card = {}
	_wanted_left -= delta
	_wanted_done = maxf(0.0, _wanted_done - delta)
	if _wanted_left <= 0.0:
		_new_wanted()
	_step_event(delta)
	_step_flip(delta)
	_surface = lerpf(214.0, SURFACE, _level)
	_step_fish(delta)
	_step_air(delta)
	_step_sale(delta)
	_step_pail(delta)
	_step_balls(delta)
	if pad.tap and _tap_air():
		pad.tap = false
	if pad.alt and has_up("dinamit"):
		_explode()
	if pad.hop and _state != PULL and not _pail.is_empty():
		_sell()
	match _state:
		IDLE:
			if pad.tap and not _is("kesildi"):
				_state = CHARGE
				_power = 0.0
				_power_way = 1.0
		CHARGE:
			_power += _power_way * delta * 1.05 * sqrt(swift())
			if _power >= 1.0 or _power <= 0.0:
				_power_way = -signf(_power - 0.5)
				_power = clampf(_power, 0.0, 1.0)
			if not pad.fire:
				_cast()
		FLY:
			_fly += delta * 2.6 * swift()
			if _fly >= 1.0:
				_state = WAIT
				_hook = Vector2(_land, _surface + 4.0)
				_waited = 0.0
				_prey = {}
				fx.ring(_see(Vector2(_land, _surface)), FOAM, 18.0)
				fx.burst(_see(Vector2(_land, _surface)), FOAM, 9, 70.0, Vector2(0, -60))
				play("balik", 1.5, 45, -6.0)
		WAIT:
			_step_wait(delta)
		BITE:
			_step_bite(delta)
		PULL:
			_step_pull(delta)
		RIDE:
			_step_ride(delta)


func _new_wanted() -> void:
	_wanted_left = 45.0
	var before := _wanted
	for i in 6:
		_wanted = _pick(randi_range(0, _depth()), 0.5)
		if _wanted != before:
			break
	# Aranan dosya gölde yoksa bir tane yüzmeye başlar.
	for fish in _fish:
		if int(fish.kind) == _wanted:
			return
	_spawn(_wanted)


func _cast() -> void:
	_land = lerpf(NEAR, FAR, _power)
	_state = FLY
	_fly = 0.0
	_early = false
	play("atil", 1.2, 45, -4.0)
	if has_up("canliyem"):
		_early = true
		if not combo("matruska"):
			if _pail.is_empty():
				_early = false
			else:
				_pail.erase(_cheapest())


func _cheapest() -> Dictionary:
	var low := _pail[0]
	for item in _pail:
		if float(item.worth) < float(low.worth):
			low = item
	return low


func _step_wait(delta: float) -> void:
	if _is("kesildi"):
		_state = IDLE
		return
	_waited += delta
	# Kanca fareye doğru süzülür: gölgeyi kovalamak oyuncunun işi.
	var goal := _unsee(pad.aim)
	goal.x = clampf(goal.x, _land - 95.0 * reach(), _land + 95.0 * reach())
	goal.x = clampf(goal.x, NEAR - 8.0, FAR + 8.0)
	goal.y = clampf(goal.y, _surface + 10.0, _deepest(goal.x))
	_hook = _hook.move_toward(goal, delta * 92.0 * swift())
	_hook.y = minf(_hook.y, _deepest(_hook.x))
	if _prey.is_empty():
		var near := INF
		var eye := 46.0 * (1.0 + up("yem")) * reach()
		if _is("yagmur") or _hot > 0:
			eye = 900.0
		# Kimse gelmiyorsa en yakındaki acır, gelir.
		if _waited > 1.5 / (1.0 + up("yem")):
			eye = 900.0
		for fish in _fish:
			var gap := _hook.distance_to(fish.at)
			if bool(fish.mark) or float(fish.ghost) > 0.0 or int(fish.kind) == GIANT:
				gap *= 0.4
			if gap < eye and gap < near and float(fish.sick) <= 0.0:
				near = gap
				_prey = fish
		if not _prey.is_empty():
			_prey.puff = 0.5
	else:
		var at: Vector2 = _prey.at
		var pace := (120.0 + 60.0 * up("yem") + _waited * 40.0) * swift()
		if _is("yagmur") or _hot > 0:
			pace *= 2.0
		_prey.vx = signf(_hook.x - at.x) * absf(float(_prey.vx))
		_prey.at = at.move_toward(_hook, pace * delta)
		_prey.base = _prey.at.y
		if at.distance_to(_hook) < 9.0:
			_state = BITE
			_bite = 0.0
			_hot = maxi(0, _hot - 1)
			play("mo", 1.7, 45, -4.0)
			fx.ring(_see(_hook), RetroUI.ACCENT_AMBER, 24.0)
	if pad.tap and _waited > 0.25 and _prey.is_empty():
		_state = IDLE


func _step_bite(delta: float) -> void:
	_bite += delta
	if pad.tap or (baki("uyku") and _bite > 0.35):
		_begin_pull(_bite < 0.28)
	elif _bite > 1.3:
		_prey.vx = -float(_prey.vx) * 1.6
		_prey = {}
		_chain = 0
		_state = IDLE
		fx.word(_see(_hook), "yemi yedi, gitti", RetroUI.TEXT_DIM, 9)
		play("ret")


func _begin_pull(sharp: bool) -> void:
	_state = PULL
	_hook_from = _hook
	if _early and int(_prey.kind) != GIANT:
		_prey.kind = _rarer(int(_prey.kind))
	_zone = 0.12
	_zone_v = 0.0
	_mark = 0.24
	_mark_goal = 0.35
	_mark_v = 0.0
	_mark_wait = 0.5
	_share = 0.5 if sharp else 0.36
	_off = 0.0
	_pulled = 0.0
	_stuck = 0
	_chest = randf_range(0.3, 0.9) if randf() < 0.3 else -1.0
	_chest_got = 0.0
	if sharp:
		fx.word(_see(_hook) - Vector2(0, 12), "TAM VAKTİNDE!", RetroUI.ACCENT_GREEN, 11)
	play("al", 1.2)


## Canlı yemle gelen: aynı katın bir üst nadirliği.
func _rarer(kind: int) -> int:
	var want := int(DEX[kind].rare) + 1
	var found := kind
	for i in GIANT:
		if int(DEX[i].layer) == int(DEX[kind].layer) and int(DEX[i].rare) == want:
			found = i
	return found


func _zone_size() -> float:
	var size := 0.27 * (1.0 + up("yesil")) * sqrt(reach())
	if baki("obur"):
		size *= 1.0 + 0.05 * _fed
	return minf(size, 0.66)


func _step_pull(delta: float) -> void:
	_pulled += delta
	var size := _zone_size()
	var push := pad.fire
	if _turned:
		push = not push
	var lift := 2.7 if not has_up("oltaci") else 2.35
	var drop := 2.3
	if rule("yercekimsiz"):
		lift *= 0.55
		drop *= 0.4
	if baki("uyku") and not pad.fire:
		var want := clampf(_mark - size * 0.5, 0.0, 1.0 - size)
		_zone_v = clampf((want - _zone) * 6.0, -0.42, 0.42)
	else:
		_zone_v += (lift if push else -drop) * delta
	_zone += _zone_v * delta
	if _zone < 0.0:
		_zone = 0.0
		_zone_v = absf(_zone_v) * 0.35 if absf(_zone_v) > 0.25 else 0.0
	elif _zone > 1.0 - size:
		_zone = 1.0 - size
		_zone_v = minf(0.0, _zone_v) * 0.3
	_step_mark(delta)
	var inside := _mark >= _zone - 0.03 and _mark <= _zone + size + 0.03
	var data := DEX[int(_prey.kind)]
	var hard := 1.0 + 0.13 * float(data.rare) + 0.35 * (float(_prey.grow) - 1.0)
	if _stuck > 0:
		_share = 0.99
		if pad.tap:
			_stuck -= 1
			play("yuzde", 1.5 - 0.1 * _stuck, 20, -6.0)
			jolt(1.5, 0.08)
			if _stuck == 0:
				_land_prey()
		return
	if inside:
		_share += delta * 0.36 * (1.0 + up("olta")) * sqrt(strength()) * sqrt(swift()) / hard
		if int(clock * 8.0) != int((clock - delta) * 8.0):
			play("tirnak", 0.9 + _share, 60, -12.0)
	else:
		_share -= delta * 0.21 * (0.6 if _caught < 3 else 1.0)
		if _pulled > 0.5:
			_off += delta
	if _chest >= 0.0:
		if rule("miknatis"):
			_chest = lerpf(_chest, _zone + size * 0.5, 1.0 - exp(-3.0 * delta))
		if _chest >= _zone - 0.02 and _chest <= _zone + size + 0.02:
			_chest_got += delta * 1.3
			if _chest_got >= 1.0:
				_chest = -1.0
				play("kopya", 1.3)
				pay(Vector2(BAR.position.x - 20, 200), (3.0 + 5.0 * randf()) * _tier(), true)
				fx.word(Vector2(BAR.position.x - 30, 180), "EK DOSYA!", RetroUI.ACCENT_AMBER, 12)
	_prey.at = _hook_from.lerp(Vector2(NEAR - 6.0, _surface + 12.0), clampf((_share - 0.36) * 1.4, 0.0, 1.0)) + Vector2(sin(clock * 9.0) * 5.0, cos(clock * 7.0) * 3.0) * (0.4 if inside else 1.4)
	_hook = _prey.at
	if _share >= 1.0:
		if _is("takildi") and int(_prey.kind) != GIANT:
			_stuck = 6
			play("cakis_uyari")
		else:
			_land_prey()
	elif _share <= 0.0:
		_lose_prey()


## Dosyanın çubuktaki huyu.
func _step_mark(delta: float) -> void:
	var data := DEX[int(_prey.kind)]
	var pace := float(data.pace) * (0.75 if _caught < 4 else 1.0) * (1.15 if float(_prey.ghost) <= 0.0 else 0.6)
	_mark_wait -= delta
	var way: String = data.way
	match way:
		"titrek":
			if _mark_wait <= 0.0:
				_mark_wait = randf_range(0.12, 0.3)
				_mark_goal = clampf(_mark + randf_range(-0.2, 0.2) + (0.5 - _mark) * 0.15, 0.02, 0.98)
		"ziplar":
			if _mark_wait <= 0.0:
				_mark_wait = randf_range(0.7, 1.2) / pace
				_mark_goal = randf_range(0.5, 0.98) if _mark < 0.4 else randf_range(0.02, 0.25)
		"dalar":
			if _mark_wait <= 0.0:
				_mark_wait = randf_range(0.9, 1.5) / pace
				_mark_goal = 0.03 if randf() < 0.55 else randf_range(0.4, 0.8)
		"durur":
			if _mark_wait <= 0.0:
				_mark_wait = randf_range(1.0, 1.9) / pace
				_mark_goal = fposmod(_mark + randf_range(0.35, 0.65), 1.0)
		"isinlanir":
			if _mark_wait <= 0.0:
				_mark_wait = randf_range(0.9, 1.4) / pace
				_mark = clampf(_mark + (0.3 if randf() < 0.5 else -0.3) * randf_range(0.6, 1.0), 0.04, 0.96)
				_mark_goal = _mark
		"dalga":
			_mark_goal = 0.5 + 0.44 * sin(_pulled * 1.5 * pace)
		"agir":
			if _mark_wait <= 0.0:
				_mark_wait = randf_range(1.6, 2.4)
				_mark_goal = randf_range(0.05, 0.95)
		_:
			if _mark_wait <= 0.0:
				_mark_wait = randf_range(0.8, 1.6) / pace
				_mark_goal = clampf(_mark + randf_range(-0.4, 0.4), 0.03, 0.97)
	var speed: float = {"ziplar": 1.0, "dalar": 0.8, "durur": 1.3, "agir": 0.36, "titrek": 0.9, "dalga": 1.4}.get(way, 0.55)
	_mark = move_toward(_mark, _mark_goal, speed * pace * delta * clampf(absf(_mark_goal - _mark) * 5.0 + 0.25, 0.25, 1.0))


func _lose_prey() -> void:
	var kind := int(_prey.kind)
	_fish.erase(_prey)
	_chain = 0
	_clean = 0
	_fed = 0
	play("ret")
	fx.burst(_see(_hook), FOAM, 10, 90.0)
	if baki("hinc"):
		var back := _spawn(kind, _hook)
		back.mark = true
	if has_up("binici") and not _is("kesildi"):
		_state = RIDE
		_ride_left = 3.6 * (2.0 if combo("sorf") and _turned else 1.0)
		_ride_at = _hook
		_ride_way = Vector2.RIGHT
		shout("BALIK SENİ TUTTU", Color("7fe8ff"))
		play("ray_yuz")
		return
	fx.word(_see(_hook), "KAÇTI. Zaten küçüktü.", RetroUI.ACCENT_RED, 10)
	_state = IDLE
	_prey = {}


func _land_prey() -> void:
	var kind := int(_prey.kind)
	var clean := _off < 0.12
	_state = IDLE
	_caught += 1
	if kind == GIANT:
		_fight_giant()
		return
	_fish.erase(_prey)
	_chain = mini(_chain + 1, 12)
	var mult := (1.0 + 0.05 * (_chain - 1)) * (1.0 + 0.85 * (float(_prey.grow) - 1.0))
	if clean:
		_clean += 1
		mult *= 1.25 + up("seri") * mini(_clean, 8)
		if baki("kibir"):
			mult *= 2.0
			_cheer = 1.6
			play("tokat", 1.4)
	else:
		_clean = 0
		if baki("kibir"):
			fx.word(_see(FEET) + Vector2(60, -30), "öhö.", RetroUI.TEXT_DIM, 9)
	if _is("takildi"):
		mult *= 2.0
	if _early:
		mult *= 1.5
	if float(_prey.ghost) > 0.0:
		mult *= 0.65
	if bool(_prey.mark):
		mult *= 3.0
	var at: Vector2 = _prey.at
	var item := _take(kind, at, mult, clean)
	_card = {"kind": kind, "left": 1.7, "clean": clean, "q": item.q, "size": item.size, "record": item.record, "worth": item.worth, "ghost": float(_prey.ghost) > 0.0, "chain": _chain}
	fx.burst(_see(Vector2(NEAR - 6.0, _surface)), FOAM, 14, 120.0, Vector2(0, -80))
	jolt(1.5 + float(DEX[kind].rare), 0.12)
	_after_catch(kind, at)
	_prey = {}


## Tutuştan sonra kurallar ve ucubeler.
func _after_catch(kind: int, at: Vector2) -> void:
	var was_ghost := float(_prey.ghost) > 0.0
	if has_up("oltaci"):
		_take(_pick(randi_range(0, _depth())), Vector2(NEAR + 10.0, _surface), 0.6)
		fx.word(_see(Vector2(NEAR + 24.0, _surface - 12.0)), "ben de!", Color("7fe8ff"), 9)
	if combo("suru") and randf() < 0.3:
		_take(_pick(int(DEX[kind].layer)), at + Vector2(12, 0), 0.8)
	if DEX[kind].id == "zip":
		for i in 2:
			_take(_pick(0), at, 0.7)
		fx.word(_see(at), "zip açıldı", RetroUI.TEXT_LIGHT, 9)
	elif DEX[kind].id == "doc" and not was_ghost and randf() < 0.7:
		_spawn(kind, _hook_from).ghost = 1.0
	if rule("tekrar") and not was_ghost and randf() < 0.45 * rule_power():
		var copy := _spawn(kind, _hook_from + Vector2(randf_range(-30, 30), 0))
		copy.ghost = 1.0
		copy.grow = _prey.grow
		play("hayalet", 1.0, 200, -4.0)
	if rule("bulasma"):
		var spread := 0
		for fish in _fish:
			if spread < 2 + int(rule_power()) and int(fish.kind) != GIANT and float(fish.sick) <= 0.0 and _hook_from.distance_to(fish.at) < 105.0:
				spread += 1
				fish.sick = 0.01
				fx.spores(_see(_hook_from), _see(fish.at), Color("4a7bff"))
		if spread > 0:
			play("bulas")
	if rule("yuvarla"):
		_balls.append({"kind": kind, "x": NEAR, "vx": 210.0, "turn": 0.0, "hits": 0})
		play("top")


## Kovaya bir dosya girer. Bütün yollar buradan geçer.
func _take(kind: int, at: Vector2, mult := 1.0, clean := false) -> Dictionary:
	var lift := up("buyutec") + (luck() - 1.0)
	var roll := randf()
	var q := 0
	if roll < 0.02 * (1.0 + 2.0 * lift):
		q = 3
	elif roll < 0.10 * (1.0 + 1.2 * lift):
		q = 2
	elif roll < 0.42 * (1.0 + 0.5 * lift):
		q = 1
	if clean and q < 3 and randf() < 0.35:
		q += 1
	var data := DEX[kind]
	var size := snappedf(randf_range(1.0, 9.9) * (10.0 if randf() < 0.3 else 1.0), 0.1)
	var weight := size * pow(1024.0, q)
	var record: bool = weight > _records.get(data.id, 0.0) and _records.has(data.id)
	_records[data.id] = maxf(weight, _records.get(data.id, 0.0))
	var worth := float(data.worth) * PRICE * SIZE_WORTH[q] * mult
	if _is("yagmur"):
		worth *= 1.5
	if _turned:
		worth *= 2.0
	if record:
		worth *= 1.3
	if kind == _wanted and _wanted_done <= 0.0 and kind != GIANT:
		worth *= 3.0
		_wanted_done = 1.6
		_wanted_left = 1.6
		fx.word(Vector2(250, 60), "ARANAN BULUNDU x3", RetroUI.ACCENT_AMBER, 13)
		play("basamak", 1.3, 100, -4.0)
	var item := {"kind": kind, "worth": worth, "q": q, "size": size, "record": record, "left": 30.0, "from": _see(at), "fall": 0.0}
	_pail.append(item)
	note(data.id, _see(at))
	feat()
	score()
	play("balik", randf_range(0.9, 1.2), 60)
	var most := _cap() * (2 if baki("istif") else 1)
	if _pail.size() >= most:
		_sell()
	return item


# ---------------------------------------------------------------- dev

func _fight_giant() -> void:
	_giant_wins += 1
	if int(_prey.get("kind", GIANT)) == GIANT:
		_prey = {}
		_state = IDLE
	jolt(7.0, 0.4)
	fx.burst(_see(_hook), Color("8fa0ff"), 40, 220.0)
	if _giant_wins < 3:
		shout("DEV YORULDU  %d/3" % _giant_wins, Color("8fa0ff"))
		play("ofke")
		pay(_see(_hook), 14.0 * _giant_wins * _tier(), true)
		feat()
		_drop_giant()
		_giant_wait = 16.0
		return
	_giant_wins = 0
	_drop_giant()
	_giant_wait = GIANT_WAIT * 1.5
	shout("İNTERNETİN TAMAMI TUTULDU", RetroUI.ACCENT_AMBER)
	play("basamak")
	_take(GIANT, _hook, 1.0, true)
	_card = {"kind": GIANT, "left": 2.8, "clean": true, "q": 3, "size": 9.9, "record": true, "worth": 150.0 * _tier(), "ghost": false, "chain": 0}
	pay(_see(_hook), 60.0 * _tier(), true)


func _drop_giant() -> void:
	for i in range(_fish.size() - 1, -1, -1):
		if int(_fish[i].kind) == GIANT:
			_fish.remove_at(i)


# ---------------------------------------------------------------- balıklar

func _step_fish(delta: float) -> void:
	_born -= delta
	var most := MOST_FISH if not _is("gece") else MOST_FISH + 3
	if _born <= 0.0 and _fish.size() < most and not _is("kesildi"):
		_born = 0.55
		_spawn()
	_giant_wait -= delta
	if _giant_wait <= 0.0 and _depth() >= 1 and _state != PULL:
		_giant_wait = GIANT_WAIT
		var fish := _spawn(GIANT, Vector2(700, BANDS[_depth()].x + 14.0))
		fish.vx = -34.0
		if _giant_wins == 0:
			shout("SUYUN ALTINDA BİR ŞEY VAR", Color("8fa0ff"))
		play("kapi")
	for i in range(_fish.size() - 1, -1, -1):
		var fish := _fish[i]
		if _state == PULL and is_same(fish, _prey):
			continue
		var at: Vector2 = fish.at
		fish.phase += delta
		fish.puff = maxf(0.0, float(fish.puff) - delta)
		var speed := float(fish.vx) * (0.8 + 0.4 * sin(float(fish.phase) * 1.7))
		if rule("miknatis") and _state == WAIT and int(fish.kind) != GIANT:
			var pull := (_hook - at).normalized() * 46.0 * rule_power()
			at.x += pull.x * delta
			fish.base = move_toward(float(fish.base), _hook.y, 40.0 * delta)
		at.x += speed * delta
		at.y = lerpf(at.y, float(fish.base) + 4.0 * sin(float(fish.phase) * 2.2), 1.0 - exp(-4.0 * delta))
		var low := floor_y(at.x) - 7.0
		if at.y > low:
			at.y = low
		at.y = maxf(at.y, _surface + 9.0)
		if at.x < 178.0 + maxf(0.0, float(fish.base) - 172.0) * 1.45 and speed < 0.0 and int(fish.kind) != GIANT:
			fish.vx = absf(float(fish.vx))
		elif at.x > 612.0 and speed > 0.0:
			fish.vx = -absf(float(fish.vx))
		if rule("buyume") and int(fish.kind) != GIANT:
			fish.grow = minf(2.5, float(fish.grow) + 0.045 * rule_power() * delta)
		if float(fish.sick) > 0.0:
			fish.sick += delta
			at.y -= 60.0 * delta
			fish.base = at.y
			if at.y <= _surface + 10.0 or float(fish.sick) > 2.5:
				fish.at = at
				_fish.remove_at(i)
				_take(int(fish.kind), at, 0.5 * float(fish.grow))
				fx.burst(_see(at), Color("4a7bff"), 8, 70.0)
				continue
		if int(fish.kind) == GIANT and at.x < 150.0:
			_fish.remove_at(i)
			if is_same(fish, _prey):
				_prey = {}
				_state = IDLE
			continue
		fish.at = at
	if rule("kavga"):
		_brawl -= delta
		if _brawl <= 0.0:
			_brawl = 0.5
			_fish_brawl()


func _fish_brawl() -> void:
	for i in _fish.size():
		for j in range(i + 1, _fish.size()):
			var a := _fish[i]
			var b := _fish[j]
			if int(a.kind) == GIANT or int(b.kind) == GIANT or is_same(a, _prey) or is_same(b, _prey):
				continue
			if (a.at as Vector2).distance_to(b.at) < 26.0:
				var win := a if randf() * float(DEX[int(a.kind)].worth) > randf() * float(DEX[int(b.kind)].worth) else b
				var lose := b if is_same(win, a) else a
				win.grow = minf(3.0, float(win.grow) + 0.5 * rule_power())
				win.puff = 0.6
				fx.burst(_see(lose.at), RetroUI.ACCENT_RED, 12, 90.0)
				fx.word(_see(lose.at), "KÜT", RetroUI.ACCENT_RED, 11)
				play("tokat", 1.0, 120, -4.0)
				_fish.erase(lose)
				return


## YUVARLA: tutulan dosya dipte yuvarlanıp önüne çıkanı toplar.
func _step_balls(delta: float) -> void:
	for i in range(_balls.size() - 1, -1, -1):
		var ball := _balls[i]
		ball.x += float(ball.vx) * delta
		ball.turn += float(ball.vx) * delta * 0.09
		var at := Vector2(ball.x, floor_y(ball.x) - 9.0)
		for j in range(_fish.size() - 1, -1, -1):
			var fish := _fish[j]
			var to: Vector2 = fish.at
			if int(fish.kind) != GIANT and not is_same(fish, _prey) and absf(to.x - at.x) < 16.0 and absf(to.y - at.y) < 75.0 and int(ball.hits) < 2:
				ball.hits += 1
				_fish.remove_at(j)
				_take(int(fish.kind), to, 0.6 * float(fish.grow) * rule_power())
				fx.burst(_see(to), RetroUI.ACCENT_AMBER, 10, 100.0)
		if ball.x > 660.0 or int(ball.hits) >= 2:
			_balls.remove_at(i)


func _step_ride(delta: float) -> void:
	_ride_left -= delta
	var goal := _unsee(pad.aim)
	var way := goal - _ride_at
	if way.length() > 8.0:
		_ride_way = _ride_way.lerp(way.normalized(), 1.0 - exp(-6.0 * delta)).normalized()
	_ride_at += _ride_way * 210.0 * delta
	_ride_at.x = clampf(_ride_at.x, 165.0, 630.0)
	_ride_at.y = clampf(_ride_at.y, _surface + 8.0, floor_y(_ride_at.x) - 6.0)
	for i in range(_fish.size() - 1, -1, -1):
		var fish := _fish[i]
		if int(fish.kind) != GIANT and _ride_at.distance_to(fish.at) < 24.0:
			_fish.remove_at(i)
			_take(int(fish.kind), fish.at, 0.8 * float(fish.grow))
			fx.burst(_see(fish.at), FOAM, 10, 110.0)
			jolt(2.0, 0.08)
	if _ride_left <= 0.0:
		_state = IDLE
		_prey = {}
		if not _pail.is_empty():
			_pail.erase(_cheapest())
			fx.word(PAIL - Vector2(0, 20), "biri düştü", RetroUI.TEXT_DIM, 9)
		play("kon")


func _explode() -> void:
	if _boom_wait > 0.0:
		return
	_boom_wait = BOOM_WAIT / swift()
	var at := _unsee(pad.aim)
	var wide := Vector2(74, 44) * reach() * (1.6 if combo("derin") else 1.0)
	var area := Rect2(at - wide, wide * 2.0)
	_boom = {"area": area, "left": 0.45}
	play("patla")
	jolt(6.0, 0.3)
	fx.burst(_see(at), RetroUI.ACCENT_AMBER, 40, 260.0)
	fx.burst(_see(at), FOAM, 30, 200.0, Vector2(0, -120))
	var many := 0
	for i in range(_fish.size() - 1, -1, -1):
		var fish := _fish[i]
		if not area.has_point(fish.at) or is_same(fish, _prey):
			continue
		if int(fish.kind) == GIANT:
			if combo("derin"):
				_hook = fish.at
				_fight_giant()
				return
			continue
		_fish.remove_at(i)
		many += 1
		_take(int(fish.kind), fish.at, float(fish.grow) * (1.0 if combo("dayak") else 0.5))
	if many >= 4:
		shout("%d DOSYA SEÇİLDİ" % many, RetroUI.SHIELD_BLUE)


# ---------------------------------------------------------------- kova

func _step_pail(delta: float) -> void:
	for i in range(_pail.size() - 1, -1, -1):
		var item := _pail[i]
		item.fall = minf(1.0, float(item.fall) + delta * 2.4)
		# Deneme sürümünün süresi dolar.
		if DEX[int(item.kind)].id == "demo":
			item.left -= delta
			if float(item.left) <= 0.0:
				item.left = 1e9
				item.worth = float(item.worth) * 0.5
				fx.word(PAIL - Vector2(0, 24), "deneme süresi doldu", RetroUI.TEXT_DIM, 9)
	_last_brawl = maxf(0.0, _last_brawl - delta)
	if has_up("ring") and _pail.size() >= 2:
		_ring_wait -= delta
		if _ring_wait <= 0.0:
			_ring_wait = 2.2
			_last_brawl = 0.5
			var low := _cheapest()
			_pail.erase(low)
			var top := _pail[0]
			for item in _pail:
				if float(item.worth) > float(top.worth):
					top = item
			top.worth = float(top.worth) + float(low.worth) * 1.5
			top.wins = int(top.get("wins", 0)) + 1
			if int(top.wins) >= 6:
				fx.word(PAIL - Vector2(-10, 44), "ŞAMPİYON SATILDI", RetroUI.ACCENT_AMBER, 11)
				_sell()
			fx.word(PAIL - Vector2(0, 26), "KÜT!", RetroUI.ACCENT_RED, 12)
			fx.burst(PAIL - Vector2(0, 14), RetroUI.ACCENT_AMBER, 9, 90.0)
			play("tokat", 0.9, 100, -3.0)


func _bonus() -> float:
	var many := _pail.size()
	var bonus := 1.0 + (0.08 if not baki("istif") else 0.14) * (many - 1)
	if many >= _cap():
		bonus += 0.25 * (2.0 if combo("toptan") else 1.0)
	if combo("tava"):
		var kinds := {}
		for item in _pail:
			kinds[item.kind] = true
		bonus += 0.06 * kinds.size()
	return bonus


func _sell() -> void:
	if _pail.is_empty():
		return
	_sell_rate = _bonus() * (1.0 + up("fiyat"))
	if _pail.size() >= _cap():
		fx.word(PAIL - Vector2(-20, 34), "TOPTAN x%.2f" % _bonus(), RetroUI.ACCENT_GREEN, 12)
	if baki("obur") and _pail.size() > 1:
		_pail.erase(_cheapest())
		_fed = mini(_fed + 1, 8)
		fx.word(_see(FEET) - Vector2(0, 50), "HAM", Color("a6f04a"), 12)
	for item in _pail:
		item.rate = _sell_rate
		_selling.append(item)
	_pail.clear()
	_sell_step = 0


func _step_sale(delta: float) -> void:
	_sell_wait -= delta
	if _selling.is_empty() or _sell_wait > 0.0:
		return
	_sell_wait = 0.1 if _selling.size() < 12 else 0.05
	var item: Dictionary = _selling.pop_front()
	_sell_step += 1
	pay(CHUTE + Vector2(10 + randf() * 20.0, -16), float(item.worth) * float(item.rate), int(item.q) >= 2)
	play("para", 0.9 + 0.06 * mini(_sell_step, 14), 30, 4.0)


# ---------------------------------------------------------------- olaylar

func _step_event(delta: float) -> void:
	_night = move_toward(_night, 1.0 if _is("gece") else 0.0, delta * 1.5)
	if _event.is_empty():
		_level = move_toward(_level, 1.0, delta * 0.8)
		_event_next -= delta
		if _event_next <= 0.0 and _state != PULL and _caught >= 3:
			var pool: Array[Dictionary] = []
			for item in EVENTS:
				if item.id != _event_last:
					pool.append(item)
			_start_event(pool.pick_random())
	else:
		_event_left -= delta
		_event_tick -= delta
		match str(_event.id):
			"kesildi":
				_level = move_toward(_level, 0.18 + 0.82 * _pump, delta * 1.6)
				if pad.tap:
					_pump += 0.09
					play("firca_yukari", 0.8 + _pump, 20)
					pay(_see(Vector2(PAIL.x + 100.0, 100)), 0.25 * _tier())
					fx.burst(_see(Vector2(170, _surface)), FOAM, 6, 80.0, Vector2(0, -60))
					if _pump >= 1.0:
						shout("BAĞLANDI", RetroUI.ACCENT_GREEN)
						play("ileri")
						pay(_see(Vector2(320, 150)), 5.0 * _tier(), true)
						_hot = 3
						_event_left = 0.0
			"klasor":
				if _event_tick <= 0.0:
					_event_tick = 0.65
					var kind := _pick(randi_range(0, _depth()))
					_air.append({"what": "dosya", "kind": kind, "at": Vector2(randf_range(170, 540), 24), "vx": randf_range(-20, 20), "vy": randf_range(48, 80), "spin": randf_range(-3, 3), "turn": 0.0, "life": 9.0, "worth": 0.6})
			"korsan":
				if _event_tick <= 0.0:
					_event_tick = 1.35
					_air.append({"what": "korsan", "kind": 12, "at": Vector2(660, randf_range(40, 100)), "vx": -randf_range(125, 165), "vy": 0.0, "spin": 0.0, "turn": 0.0, "life": 12.0, "worth": 1.0, "load": {}})
			"reklam":
				if _event_tick <= 0.0 and _event_left > 4.0:
					_event_tick = 1.0
					_air.append({"what": "reklam", "kind": randi_range(0, 2), "at": Vector2(randf_range(210, 520), randf_range(170, 300)), "vx": randf_range(-14, 14), "vy": randf_range(-6, 6), "spin": 0.0, "turn": randf_range(-0.1, 0.1), "life": _event_left, "worth": 1.0})
		if _event_left <= 0.0:
			_event = {}
			_event_next = randf_range(30.0, 42.0)
	if rule("yercekimsiz"):
		_float_wait -= delta
		if _float_wait <= 0.0 and _air.size() < 12:
			_float_wait = 3.4 / rule_power()
			for fish in _fish:
				if int(fish.kind) != GIANT and not is_same(fish, _prey):
					_fish.erase(fish)
					_air.append({"what": "dosya", "kind": fish.kind, "at": Vector2((fish.at as Vector2).x, _see(Vector2(0, _surface)).y), "vx": float(fish.vx) * 0.5, "vy": 13.0 if _turned else -13.0, "spin": randf_range(-0.8, 0.8), "turn": 0.0, "life": 9.0, "worth": 0.8 * float(fish.grow), "drift": true})
					break


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	_pump = 0.0
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	if what.id == "gece":
		for fish in _fish:
			if int(fish.kind) != GIANT and not is_same(fish, _prey):
				fish.kind = _pick(randi_range(0, _depth()), 1.0) if randf() < 0.5 else fish.kind
	elif what.id == "kesildi":
		_state = IDLE
		_prey = {}


func _step_air(delta: float) -> void:
	for i in range(_air.size() - 1, -1, -1):
		var item := _air[i]
		var at: Vector2 = item.at
		item.life -= delta
		item.turn += float(item.spin) * delta
		at += Vector2(item.vx, item.vy) * delta
		var gone := float(item.life) <= 0.0
		match str(item.what):
			"korsan":
				at.y += sin(clock * 6.0 + i) * 22.0 * delta
				if (item.load as Dictionary).is_empty():
					var goal := PAIL - Vector2(0, 22)
					at.y = move_toward(at.y, goal.y, 26.0 * delta)
					if at.x < goal.x + 14.0:
						item.vx = 95.0
						if _pail.is_empty():
							fx.word(goal, "kova boş mu?", Color("c77dff"), 9)
							item.load = {"none": true}
						else:
							item.load = _pail.pick_random()
							_pail.erase(item.load)
							ouch(goal)
							fx.word(goal, "ÇALINDI!", RetroUI.ACCENT_RED, 11)
				elif at.x > 655.0:
					gone = true
			"dosya":
				if item.get("drift", false):
					if at.y < 40.0:
						item.vy = absf(float(item.vy)) * 0.4
				elif at.y > _see(Vector2(0, _surface)).y and not _turned:
					# Yakalanmayan dosya göle düşer: göl doluyor, kayıp yok.
					gone = true
					if _fish.size() < MOST_FISH + 6:
						_spawn(int(item.kind), Vector2(maxf(at.x, 240.0), _surface + 12.0))
						fx.burst(Vector2(at.x, _surface), FOAM, 6, 60.0, Vector2(0, -50))
			"reklam":
				if at.x < 200.0 or at.x > 540.0:
					item.vx = -float(item.vx)
				if at.y < 170.0 or at.y > 310.0:
					item.vy = -float(item.vy)
		item.at = at
		if gone:
			_air.remove_at(i)


## Havadaki bir şeye tıklandı mı?
func _tap_air() -> bool:
	for i in range(_air.size() - 1, -1, -1):
		var item := _air[i]
		var at: Vector2 = item.at
		match str(item.what):
			"reklam":
				if Rect2(at + Vector2(16, -30), Vector2(26, 24)).has_point(pad.aim):
					_air.remove_at(i)
					pay(at, 1.6 * _tier(), true)
					fx.burst(at, Color("ff8fd0"), 16, 130.0)
					play("carpi")
					return true
				if Rect2(at - Vector2(36, 30), Vector2(72, 60)).has_point(pad.aim) and _state != PULL:
					fx.word(pad.aim, "çarpıya bas", RetroUI.TEXT_DIM, 9)
					return true
			_:
				if at.distance_to(pad.aim) < 26.0 * reach():
					_air.remove_at(i)
					fx.burst(at, FOAM, 12, 120.0)
					if item.what == "korsan":
						play("et_1")
						pay(at, 2.2 * _tier(), true)
						if (item.load as Dictionary).has("kind"):
							_pail.append(item.load)
							fx.word(at, "GERİ ALDIN", RetroUI.ACCENT_GREEN, 11)
					else:
						fx.word(at, "HAVADA KAPTIN", RetroUI.ACCENT_GREEN, 10)
						_take(int(item.kind), _unsee(at), float(item.worth))
					return true
	return false


func _unsee(at: Vector2) -> Vector2:
	return _see(at)


## SUYU TERS ÇEVİR.
func _step_flip(delta: float) -> void:
	if not _boom.is_empty():
		_boom.left -= delta
		if float(_boom.left) <= 0.0:
			_boom = {}
	_flip = maxf(0.0, _flip - delta * 2.0)
	if not has_up("ters"):
		_turned = false
		return
	_flip_wait -= delta
	if _flip_wait <= 0.0 and _state != PULL and _state != RIDE and _state != FLY:
		_turned = not _turned
		_flip = 1.0
		_flip_wait = 16.0 if _turned else 22.0
		jolt(4.0, 0.3)
		play("cirt")
		if _turned:
			shout("GÖL TERS DÖNDÜ  x2", Color("7fe8ff"))


# ---------------------------------------------------------------- robot

func bot(delta: float) -> void:
	pad.move = Vector2.ZERO
	_bot_wait -= delta
	pad.fire = false
	# Havadakileri de görür ama geç davranır.
	if not _air.is_empty() and _bot_wait <= 0.0 and _state != PULL:
		var item: Dictionary = _air[0]
		var at: Vector2 = item.at
		if at.x < 600.0 and at.y > 30.0:
			pad.aim = at + (Vector2(29, -18) if item.what == "reklam" else Vector2.ZERO)
			pad.tap = true
			_bot_wait = 0.7
			return
	if _is("kesildi"):
		if _bot_wait <= 0.0:
			_bot_wait = 0.2
			pad.tap = true
		return
	if has_up("dinamit") and _boom_wait <= 0.0 and _fish.size() > 6:
		pad.aim = _see(_fish[3].at)
		pad.alt = true
	match _state:
		IDLE:
			if _bot_wait <= 0.0:
				pad.tap = true
				pad.fire = true
				_bot_wait = 0.25
				_lag = randf_range(0.15, 0.9)
		CHARGE:
			pad.fire = absf(_power - _lag) > 0.03
		WAIT:
			var best := _hook + Vector2(0, 40)
			var gap := INF
			for fish in _fish:
				var far := _hook.distance_to(fish.at)
				if far < gap:
					gap = far
					best = fish.at
			pad.aim = _see(best)
			_bot_wait = 0.4
		BITE:
			pad.tap = _bite > 0.34
		PULL:
			if _stuck > 0:
				if _bot_wait <= 0.0:
					_bot_wait = 0.17
					pad.tap = true
				return
			_lag -= delta
			if _lag <= 0.0:
				_lag = 0.07
				var want := _mark - _zone_size() * 0.5
				_bot_fire = _zone + _zone_v * 0.3 < want + randf_range(-0.05, 0.05)
				if _turned:
					_bot_fire = not _bot_fire
			pad.fire = _bot_fire
		RIDE:
			if not _fish.is_empty():
				pad.aim = _see(_fish[0].at)


# ---------------------------------------------------------------- çizim

func _world() -> void:
	draw_set_transform_matrix(_base)


func _local(at: Vector2, turn := 0.0, size := Vector2.ONE) -> void:
	draw_set_transform_matrix(_base * Transform2D(turn, size, 0.0, at))


func _put(sheet: String, frame: int, at: Vector2, size := 1.0, tint := Color.WHITE, turn := 0.0, flip := false) -> void:
	if sheet in ["disket", "disket_el"]:
		_local(at, turn, Vector2(-1.0 if flip else 1.0, 1.0) * W3Art.PX * size)
		draw_hunter(sheet, frame, tint)
		_world()
		return
	var page := W3Art.texture(sheet)
	if page == null:
		return
	var from := W3Art.cell(sheet, frame)
	_local(at, turn, Vector2(-1.0 if flip else 1.0, 1.0) * W3Art.PX * size)
	draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from, tint)
	_world()


## Göldeki bir yere düz (ters dönmeyen) yazı.
func _say(at: Vector2, words: String, size := 9, tint := RetroUI.TEXT_LIGHT) -> void:
	draw_set_transform(_sway)
	text(_see(at), words, size, tint)
	_world()


func _draw() -> void:
	_sway = shift()
	var shake := _sway
	_base = Transform2D(0.0, shake)
	if _turned:
		_base = Transform2D(Vector2(1, 0), Vector2(0, -1), Vector2(shake.x, 382.0 + shake.y))
	if _flip > 0.0:
		# Dönerken göl bir an ezilir.
		var squash := absf(cos((1.0 - _flip) * PI))
		_base = Transform2D(Vector2(1, 0), Vector2(0, maxf(0.05, squash) * (-1.0 if _turned else 1.0)), Vector2(shake.x, 191.0 + (191.0 if _turned else -191.0) * maxf(0.05, squash)))
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, 0, 640, 360), Color("14305c"))
	_world()
	_draw_sky()
	_draw_water()
	_draw_fish_all()
	_draw_line()
	_draw_dock()
	if _night > 0.0:
		_draw_night()
	draw_set_transform(shake)
	_draw_air()
	_draw_front()
	draw_set_transform(Vector2.ZERO)


func _draw_sky() -> void:
	var back := W3Art.texture("oda_selale_arka")
	draw_texture_rect_region(back, Rect2(0, 20, 640, 122), Rect2(60, 40, 640, 122), SKY_TINT)
	# Akan indirme şelaleleri.
	for i in 7:
		var x := 196.0 + i * 66.0 + 14.0 * sin(i * 2.3)
		var wide := 7.0 + 5.0 * absf(sin(i * 4.1))
		draw_rect(Rect2(x, 20, wide, _surface - 18), Color(0.62, 0.88, 0.98, 0.13))
		for j in 5:
			var y := 20.0 + fposmod(clock * (70.0 + 13.0 * (i % 3)) + j * 26.0 + i * 11.0, 112.0)
			draw_rect(Rect2(x + fposmod(j * 5.3, wide - 2.0), y, 2, 9), Color(0.85, 0.97, 1.0, 0.45))
	var mid := W3Art.texture("oda_selale_orta")
	draw_texture_rect_region(mid, Rect2(150, 34, 560, 104), Rect2(150, 268, 560, 104), Color(0.8, 0.88, 1.0))
	# Boşalan gölde açığa çıkan yatak.
	_draw_poster()
	if _surface > SURFACE + 1.0:
		draw_rect(Rect2(0, SURFACE, 640, _surface - SURFACE + 2.0), Color("2a2740"))
		for i in 14:
			draw_rect(Rect2(150 + i * 36, SURFACE + 8.0 + fposmod(i * 17.0, 40.0), 16, 2), Color("3b3757"))


## Kayaya çakılı ARANIYOR ilanı.
func _draw_poster() -> void:
	var at := Vector2(214, 97)
	_local(at, 0.04 * sin(clock * 1.3))
	draw_rect(Rect2(-24, -31, 51, 64), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(-26, -33, 51, 64), RetroUI.INK_BLACK)
	draw_rect(Rect2(-24.5, -31.5, 48, 61), Color("ecd9ae"))
	draw_rect(Rect2(-20, -19, 39, 29), Color("d2b983"))
	draw_circle(Vector2(0, -30), 2.5, RetroUI.ACCENT_RED)
	_creature(_wanted, at + Vector2(0, -4), 0.72, false, Color.WHITE if _wanted_done <= 0.0 else Color(1, 1, 1, 0.4), 0.0, clock)
	_say(at + Vector2(0, -21 if not _turned else -15), "ARANIYOR", 8, Color("ffd24a"))
	_say(at + Vector2(0, 21 if not _turned else 13), "x3", 12, RetroUI.ACCENT_AMBER if _wanted_done <= 0.0 else RetroUI.ACCENT_GREEN)
	draw_rect(Rect2(at + Vector2(-20, 25), Vector2(39.0 * clampf(_wanted_left / 45.0, 0.0, 1.0), 2)), RetroUI.ACCENT_RED)


func _draw_water() -> void:
	var top := _surface
	draw_polygon(PackedVector2Array([Vector2(-9, top), Vector2(649, top), Vector2(649, 250), Vector2(-9, 250)]), PackedColorArray([WATER_TOP, WATER_TOP, Color("23588c"), Color("23588c")]))
	draw_polygon(PackedVector2Array([Vector2(-9, 250), Vector2(649, 250), Vector2(649, 382), Vector2(-9, 382)]), PackedColorArray([Color("23588c"), Color("23588c"), WATER_LOW, WATER_LOW]))
	# Suya giren ışık.
	for i in 6:
		var x := 190.0 + i * 82.0 + 12.0 * sin(clock * 0.4 + i)
		var pale := Color(0.7, 0.95, 1.0, 0.07 + 0.03 * sin(clock * 0.9 + i * 1.7))
		draw_polygon(PackedVector2Array([Vector2(x, top), Vector2(x + 26, top), Vector2(x - 24, 320), Vector2(x - 74, 320)]), PackedColorArray([pale, pale, Color(pale, 0.0), Color(pale, 0.0)]))
	# Uzak dip: batık pencereler.
	for i in 5:
		var at := Vector2(250 + i * 88, 214 + 26 * (i % 3) + i * 14)
		draw_rect(Rect2(at, Vector2(38, 28)), Color(0.08, 0.16, 0.33, 0.55))
		draw_rect(Rect2(at + Vector2(3, 7), Vector2(32, 18)), Color(0.14, 0.27, 0.48, 0.5))
		draw_rect(Rect2(at + Vector2(3, 2), Vector2(20, 3)), Color(0.3, 0.5, 0.72, 0.4))
	# Taban, iki sıra.
	var far := PackedVector2Array([Vector2(-16, 400)])
	var close := PackedVector2Array([Vector2(-16, 400)])
	for i in 33:
		var x := i * 21.0 - 16.0
		far.append(Vector2(x, floor_y(x + 40.0) - 9.0 + 4.0 * sin(x * 0.09)))
		close.append(Vector2(x, floor_y(x)))
	far.append(Vector2(656, 400))
	close.append(Vector2(656, 400))
	draw_colored_polygon(far, FLOOR_NEAR)
	draw_colored_polygon(close, FLOOR_FAR)
	_draw_ground(close)
	for i in 16:
		var x := 176.0 + i * 29.0
		var y := floor_y(x)
		# Kablo yosunları.
		var tall := 12.0 + 9.0 * absf(sin(i * 3.7))
		var weed := PackedVector2Array()
		for j in 5:
			weed.append(Vector2(x + 3.0 * sin(clock * 1.4 + i + j * 0.9) * j * 0.4, y + 2.0 - tall * j * 0.25))
		draw_polyline(weed, Color("0e1832"), 4.0)
		draw_polyline(weed, Color("2f7f73") if i % 3 else Color("b0573f"), 2.0)
		draw_rect(Rect2(weed[4] - Vector2(2, 3), Vector2(4, 4)), Color("d7c76a") if i % 3 else Color("e08a5a"))
	_put("cop", 1, Vector2(560, floor_y(560) - 12), 0.42, Color(0.36, 0.48, 0.7), 1.2)
	_put("saksi", 0, Vector2(236, floor_y(236) - 9), 0.6, Color(0.5, 0.6, 0.8), -0.3)
	# Misinanın yetmediği derinlik karanlıktır.
	var limit := BANDS[_depth()].y + 5.0
	if _depth() < 3:
		draw_polygon(PackedVector2Array([Vector2(0, limit), Vector2(640, limit), Vector2(640, limit + 30), Vector2(0, limit + 30)]), PackedColorArray([Color(0.02, 0.03, 0.1, 0.0), Color(0.02, 0.03, 0.1, 0.0), Color(0.02, 0.03, 0.1, 0.5), Color(0.02, 0.03, 0.1, 0.5)]))
		draw_rect(Rect2(0, limit + 30, 640, 352 - limit), Color(0.02, 0.03, 0.1, 0.5))
		for i in 15:
			draw_rect(Rect2(196 + i * 30, limit, 14, 1), Color(0.75, 0.93, 1.0, 0.35))
		# Aşağıda bekleyen gözler.
		for i in 3:
			var at := Vector2(420 + i * 66 + 16 * sin(clock * 0.5 + i * 2.0), limit + 30 + 9 * i)
			if fmod(clock + i * 1.3, 4.0) > 0.25:
				draw_rect(Rect2(at, Vector2(3, 3)), Color(1, 0.86, 0.4, 0.8))
				draw_rect(Rect2(at + Vector2(8, 0), Vector2(3, 3)), Color(1, 0.86, 0.4, 0.8))
		_say(Vector2(520, limit + (24 if not _turned else 16)), "MİSİNA YETMİYOR", 8, Color(0.75, 0.9, 1.0, 0.75))
	for i in 12:
		var y := fposmod(-clock * (14.0 + i % 4 * 5.0) + i * 41.0, 190.0)
		draw_arc(Vector2(200 + i * 36 + 4.0 * sin(clock * 2.0 + i), top + 4.0 + y), 1.5 + i % 3, 0, TAU, 8, Color(0.8, 0.97, 1.0, 0.4), 1.0)
	# Su yüzü.
	var wave := PackedVector2Array()
	for i in 65:
		wave.append(Vector2(i * 10.0, top + 1.6 * sin(clock * 2.0 + i * 0.7) + 1.0 * sin(clock * 3.1 + i * 0.31)))
	draw_polyline(wave, Color("1f5f92"), 5.0)
	draw_polyline(wave, FOAM, 2.0)
	for i in 9:
		var x := fposmod(i * 79.0 + clock * 9.0, 660.0) - 10.0
		draw_rect(Rect2(x, top + 6.0 + (i % 3) * 4.0, 18 + i % 4 * 6, 1), Color(0.8, 0.97, 1.0, 0.4))


## Kesit: diskin tabanı katman katmandır, içine eski şeyler gömülüdür.
func _draw_ground(edge: PackedVector2Array) -> void:
	for depth: float in [16.0, 44.0, 78.0, 116.0]:
		var seam := PackedVector2Array()
		for i in 33:
			seam.append(edge[i + 1] + Vector2(0, depth + 4.0 * sin(i * 0.8 + depth)))
		draw_polyline(seam, Color("373659") if depth != 44.0 else Color("4a3b5c"), 2.0)
	for i in 46:
		var x := 6.0 + fposmod(i * 73.0, 628.0)
		var y := floor_y(x) + 10.0 + fposmod(i * 37.0, 150.0)
		draw_rect(Rect2(x, y, 3 + i % 3 * 2, 2), Color("3f3d66") if i % 2 else Color("201f3a"))
	# Gömülü disketler, bir kemik, bir pencere.
	for i in 3:
		var at := Vector2(46 + i * 88, 226 + i * 38 - (i % 2) * 22)
		_local(at, 0.4 - i * 0.5)
		draw_rect(Rect2(-11, -11, 22, 22), RetroUI.INK_BLACK)
		draw_rect(Rect2(-9.5, -9.5, 19, 19), Color(["4d5d8f", "7a4d6a", "4f7a70"][i]))
		draw_rect(Rect2(-5, -9.5, 10, 7), Color("8a93b8"))
		draw_rect(Rect2(-6, 1, 12, 8), Color("a79f94"))
	_local(Vector2(30, 302), -0.25)
	draw_rect(Rect2(0, 0, 74, 46), RetroUI.INK_BLACK)
	draw_rect(Rect2(1.5, 1.5, 71, 43), Color("5c5670"))
	draw_rect(Rect2(1.5, 1.5, 71, 9), Color("4b5f94"))
	draw_rect(Rect2(62, 3, 7, 6), Color("9c4248"))
	for i in 3:
		draw_rect(Rect2(8, 17 + i * 8, 48 - i * 12, 3), Color("7d7690"))
	_local(Vector2(168, 330), 0.5)
	draw_line(Vector2(-14, 0), Vector2(14, 0), RetroUI.INK_BLACK, 8.0)
	for side: float in [-14.0, 14.0]:
		for y: float in [-3.5, 3.5]:
			draw_circle(Vector2(side, y), 5.5, RetroUI.INK_BLACK)
			draw_circle(Vector2(side, y), 4.0, Color("b9b2a6"))
	draw_line(Vector2(-14, 0), Vector2(14, 0), Color("b9b2a6"), 5.0)
	_world()
	var rim := edge.slice(1, 34)
	draw_polyline(rim, RetroUI.INK_BLACK, 7.0)
	draw_polyline(rim, Color("5f7f9c"), 3.5)
	for i in 32:
		if i % 3 != 1:
			draw_line(rim[i] - Vector2(0, 1.5), rim[i].lerp(rim[i + 1], 0.6) - Vector2(0, 1.5), Color("93bfcd"), 1.5)


func _draw_fish_all() -> void:
	for fish in _fish:
		var kind := int(fish.kind)
		var at: Vector2 = fish.at
		var held := is_same(fish, _prey) and _state == PULL
		var known := game.progress.dex.has("gol:" + str(DEX[kind].id))
		var tint := KNOWN if known else SHADOW
		if held:
			tint = Color.WHITE
		if float(fish.ghost) > 0.0:
			tint = Color(0.55, 0.9, 1.0, 0.6 + 0.2 * sin(clock * 6.0))
		elif bool(fish.mark):
			tint = Color(1.0, 0.35, 0.3)
		elif float(fish.sick) > 0.0:
			tint = Color(0.35, 0.5, 1.0)
		var size := (0.62 + 0.38 * float(fish.grow)) * (1.0 + 0.3 * float(fish.puff))
		var turn := 0.08 * sin(float(fish.phase) * 3.0)
		if held:
			turn = -0.6 + 0.4 * sin(clock * 14.0)
		elif float(fish.sick) > 0.0:
			turn = PI
		if int(DEX[kind].rare) >= 3 and not held:
			var glow := 0.16 + 0.08 * sin(clock * 4.0 + float(fish.phase))
			draw_circle(at, 22.0 * size, Color(1.0, 0.85, 0.35, glow * 0.6))
			draw_arc(at, 25.0 * size + 2.0 * sin(clock * 3.0), clock, clock + 4.0, 24, Color(1.0, 0.9, 0.5, glow * 2.0), 1.5)
		_creature(kind, at, size, float(fish.vx) < 0.0, tint, turn, float(fish.phase))
		if float(fish.ghost) > 0.0:
			_say(at + Vector2(0, -16), "(1)", 8, Color("a8ecff"))
		if is_same(fish, _prey) and _state == WAIT:
			_say(at + Vector2(0, -18), "?", 12, RetroUI.ACCENT_AMBER)
	for ball in _balls:
		var at := Vector2(ball.x, floor_y(ball.x) - 9.0)
		draw_circle(at, 13.0, RetroUI.INK_BLACK)
		draw_circle(at, 11.5, Color("ff9a3c"))
		_creature(int(ball.kind), at, 0.7, false, Color.WHITE, ball.turn, clock)
	if _state == RIDE:
		_creature(int(_prey.get("kind", 6)) if not _prey.is_empty() else 6, _ride_at, 1.5, _ride_way.x < 0.0, Color.WHITE, _ride_way.angle() if _ride_way.x >= 0.0 else _ride_way.angle() - PI, clock)
		_put("disket", 12, _ride_at + Vector2(-4, -24), 0.6, Color.WHITE, 0.2 * sin(clock * 12.0), _ride_way.x < 0.0)
	if not _boom.is_empty():
		var area: Rect2 = _boom.area
		draw_rect(area, Color(RetroUI.SHIELD_BLUE, 0.4))
		draw_rect(area, Color("bfe0ff"), false, 2.0)
		_say(area.get_center(), "CTRL+A", 16, Color.WHITE)


## Bir dosya balığı; sayfası olan sayfayla, olmayan elle çizilir. size 1 ≈ 50 piksel.
func _creature(kind: int, at: Vector2, size: float, flip: bool, tint: Color, turn := 0.0, time := 0.0) -> void:
	var data := DEX[kind]
	var full := size * float(data.size)
	var look: String = data.look
	var paint := Color(str(data.get("tint", "ffffff"))) * tint
	if look == "sayfa":
		var sheet: String = data.sheet
		var frames := {"cikti": 4, "virus": 1, "yarasa": 1, "altin_kedi": 6}
		var frame := int(time * 8.0) % int(frames.get(sheet, 6))
		_put(sheet, frame, at, full, paint, turn, flip)
		if sheet == "koyun" or sheet == "altin_kedi":
			# Şnorkel: karada yaşayan her şey nefes alır.
			_local(at, turn, Vector2(-full if flip else full, full))
			draw_polyline(PackedVector2Array([Vector2(16, 0), Vector2(26, 2), Vector2(27, -24)]), RetroUI.INK_BLACK * tint, 5.0)
			draw_polyline(PackedVector2Array([Vector2(16, 0), Vector2(26, 2), Vector2(27, -23)]), Color("ff7a4a") * tint, 2.5)
		_world()
		return
	_local(at, turn, Vector2(-full if flip else full, full))
	var ink := Color(RetroUI.INK_BLACK, tint.a)
	var wag := 4.0 * sin(time * 9.0)
	match look:
		"govde", "kesik":
			if look == "kesik" and fmod(time, 1.1) > 0.75:
				_world()
				return
			_shape(PackedVector2Array([Vector2(-13, 0), Vector2(-29, -11 + wag), Vector2(-24, wag), Vector2(-29, 11 + wag)]), paint.darkened(0.2), ink)
			_shape(PackedVector2Array([Vector2(-4, -11), Vector2(4, -20), Vector2(9, -10)]), paint.darkened(0.15), ink)
			_shape(_oval(19, 12.5), paint, ink)
			if look == "kesik":
				for i in 4:
					draw_rect(Rect2(-14 + i * 8, -12, 3, 24), Color("1d4a7c", tint.a))
			else:
				draw_rect(Rect2(-13, 4, 24, 4), Color(paint.darkened(0.25), tint.a))
				draw_string(BOLD, Vector2(-9, 5), data.mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
			_eye(Vector2(11, -3), tint, ink)
		"deniz":
			var pale := Color(0.72, 0.95, 1.0, 0.85) * tint
			for i in 4:
				var leg := PackedVector2Array()
				for j in 5:
					leg.append(Vector2(-9 + i * 6 + 2.5 * sin(time * 5.0 + j + i), j * 5))
				draw_polyline(leg, ink, 3.5)
				draw_polyline(leg, pale.darkened(0.2), 1.8)
			_shape(PackedVector2Array([Vector2(-14, 2), Vector2(-13, -8), Vector2(-7, -15), Vector2(7, -15), Vector2(13, -8), Vector2(14, 2)]), pale, ink)
			_eye(Vector2(5, -5), tint, ink)
			_eye(Vector2(-4, -5), tint, ink)
		"yilan":
			var body := PackedVector2Array()
			for i in 14:
				body.append(Vector2(26 - i * 5, 6.0 * sin(time * 7.0 - i * 0.7) * (0.3 + i * 0.06)))
			draw_polyline(body, ink, 13.0)
			draw_polyline(body, paint, 9.0)
			for i in range(1, 14, 2):
				draw_circle(body[i], 2.6, paint.darkened(0.35) if i % 4 == 1 else Color("f7c331") * tint)
			draw_circle(body[0], 8.0, ink)
			draw_circle(body[0], 6.4, paint)
			_eye(body[0] + Vector2(2, -2), tint, ink)
		"tekerlek":
			_shape(PackedVector2Array([Vector2(-14, 0), Vector2(-29, -10 + wag), Vector2(-29, 10 + wag)]), Color("8a96ad") * tint, ink)
			draw_circle(Vector2.ZERO, 17.5, ink)
			draw_circle(Vector2.ZERO, 16.0, Color("cfd9ea") * tint)
			for i in 3:
				var a := time * 3.0 + i * TAU / 3.0
				draw_arc(Vector2.ZERO, 11.5, a, a + 0.9, 8, Color(["ff8fd0", "8ed454", "6fd6ff"][i]) * tint, 6.0)
			draw_circle(Vector2.ZERO, 5.0, ink)
			draw_circle(Vector2.ZERO, 3.0, Color("1d4a7c") * tint)
			_eye(Vector2(11, -8), tint, ink)
		"balon":
			for i in 12:
				var a := i * TAU / 12.0
				var puff := 17.0 + 2.0 * sin(time * 3.0)
				draw_line(Vector2.from_angle(a) * puff, Vector2.from_angle(a) * (puff + 6.0), ink, 3.0)
			_shape(PackedVector2Array([Vector2(-15, 0), Vector2(-28, -7 + wag), Vector2(-28, 7 + wag)]), paint.darkened(0.2), ink)
			_shape(_oval(19 + sin(time * 3.0), 18 + sin(time * 3.0)), paint, ink)
			for i in 4:
				draw_rect(Rect2(-12, -7 + i * 5, 18 - i * 3, 2), Color(paint.darkened(0.45), tint.a))
			_eye(Vector2(11, -6), tint, ink)
		"yengec":
			for side: float in [-1.0, 1.0]:
				for i in 3:
					draw_line(Vector2(side * 8, 4), Vector2(side * (17 + i * 2), 9 + i * 3 + 2 * sin(time * 8.0 + i)), ink, 3.0)
				_shape(PackedVector2Array([Vector2(side * 13, -4), Vector2(side * 22, -15 + wag * 0.5), Vector2(side * 27, -7 + wag * 0.5), Vector2(side * 20, 0)]), paint.lightened(0.15), ink)
			_shape(PackedVector2Array([Vector2(-15, -7), Vector2(15, -7), Vector2(17, 5), Vector2(10, 11), Vector2(-10, 11), Vector2(-17, 5)]), paint, ink)
			draw_string(BOLD, Vector2(-9, 8), "dll", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, ink)
			_eye(Vector2(-6, -10), tint, ink)
			_eye(Vector2(6, -10), tint, ink)
		"hayalet":
			var cloth := PackedVector2Array([Vector2(16, 12), Vector2(17, -8), Vector2(10, -16), Vector2(-10, -16), Vector2(-17, -8)])
			for i in 5:
				cloth.append(Vector2(-18 + i * 7, 16 + (5 if i % 2 else -2) + 2 * sin(time * 6.0 + i)))
			_shape(cloth, Color(paint, 0.7 * tint.a), ink)
			draw_rect(Rect2(-11, -10, 22, 17), ink)
			draw_rect(Rect2(-9, -8, 18, 13), Color("f4c9a0") * tint)
			draw_circle(Vector2(0, 0), 4.0, Color("6a4b8a") * tint)
			_eye(Vector2(-3, -2), tint, ink)
			_eye(Vector2(4, -2), tint, ink)
		"sandik":
			_shape(PackedVector2Array([Vector2(-14, 2), Vector2(-28, -8 + wag), Vector2(-28, 10 + wag)]), paint.darkened(0.3), ink)
			_shape(PackedVector2Array([Vector2(-17, 13), Vector2(-17, -6), Vector2(-11, -13), Vector2(11, -13), Vector2(17, -6), Vector2(17, 13)]), paint, ink)
			draw_rect(Rect2(-17, -4, 34, 4), Color("f7c331") * tint)
			draw_rect(Rect2(-4, -5, 9, 10), ink)
			draw_rect(Rect2(-2, -3, 5, 6), Color("f7c331") * tint)
			_eye(Vector2(11, -9), tint, ink)
		"dev":
			_shape(PackedVector2Array([Vector2(-60, 0), Vector2(-92, -26 + wag * 2), Vector2(-80, wag * 2), Vector2(-92, 26 + wag * 2)]), paint.darkened(0.25), ink)
			_shape(PackedVector2Array([Vector2(-20, -28), Vector2(4, -48), Vector2(20, -27)]), paint.darkened(0.2), ink)
			_shape(_oval(66, 31), paint, ink)
			# Karnı pencerelerle dolu.
			for i in 6:
				var spot := Vector2(-46 + i * 13, -10 + 11 * (i % 3))
				draw_rect(Rect2(spot, Vector2(11, 9)), ink)
				draw_rect(Rect2(spot + Vector2(1, 3), Vector2(9, 5)), Color(["6fd6ff", "ff8fd0", "f7c331", "8ed454", "ff9a3c", "ffffff"][i]) * tint)
			for i in 6:
				draw_colored_polygon(PackedVector2Array([Vector2(36 + i * 5, 7), Vector2(41 + i * 5, 7), Vector2(38.5 + i * 5, 15)]), Color.WHITE * tint)
			draw_line(Vector2(34, 7), Vector2(66, 6), ink, 2.5)
			draw_circle(Vector2(42, -8), 9.0, ink)
			draw_circle(Vector2(42, -8), 7.2, Color.WHITE * tint)
			draw_circle(Vector2(44, -7), 3.4, Color("e2483d") * tint)
	_world()


func _shape(points: PackedVector2Array, tint: Color, ink: Color) -> void:
	draw_colored_polygon(points, tint)
	points.append(points[0])
	draw_polyline(points, ink, 2.2)


static func _oval(wide: float, tall: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 14:
		points.append(Vector2(cos(i * TAU / 14.0) * wide, sin(i * TAU / 14.0) * tall))
	return points


func _eye(at: Vector2, tint: Color, ink: Color) -> void:
	draw_circle(at, 4.4, ink)
	draw_circle(at, 3.2, Color.WHITE * tint)
	draw_circle(at + Vector2(1, 0.4), 1.6, ink)


func _draw_line() -> void:
	var tip := _tip()
	if _state == CHARGE:
		var x := lerpf(NEAR, FAR, _power)
		var hop := 5.0 * absf(sin(clock * 8.0))
		for i in 9:
			var t := (i + 1) / 10.0
			draw_circle(tip.lerp(Vector2(x, _surface), t) - Vector2(0, sin(t * PI) * 44.0), 1.8, Color(1, 1, 1, 0.75))
		_shape(PackedVector2Array([Vector2(x - 8, _surface - 18 - hop), Vector2(x + 8, _surface - 18 - hop), Vector2(x, _surface - 6 - hop)]), RetroUI.ACCENT_AMBER, RetroUI.INK_BLACK)
		draw_line(Vector2(x, _surface), Vector2(x, _deepest(x)), Color(1, 0.9, 0.5, 0.35), 2.0)
		draw_rect(Rect2(x - 8, _deepest(x), 16, 2), Color(1, 0.9, 0.5, 0.6))
		return
	if _state == IDLE or _state == RIDE:
		draw_line(tip, tip + Vector2(2.0 * sin(clock * 2.0), 24), Color("e8f4ff"), 1.0)
		_hook_shape(tip + Vector2(2.0 * sin(clock * 2.0), 24))
		return
	var end := _hook
	if _state == FLY:
		end = tip.lerp(Vector2(_land, _surface), _fly) - Vector2(0, sin(_fly * PI) * 44.0)
	var slack := 14.0 if _state != PULL else 0.0
	var line := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		line.append(tip.lerp(end, t) + Vector2(0, sin(t * PI) * slack))
	draw_polyline(line, Color(0.06, 0.1, 0.2, 0.5), 3.0)
	draw_polyline(line, Color("ff8a7a") if _state == PULL and _share < 0.25 else Color("e8f4ff"), 1.0)
	if _state == WAIT or _state == BITE:
		var bob := line[5]
		if _state == WAIT:
			var gleam := 0.3 + 0.2 * sin(clock * 5.0)
			draw_arc(end, 46.0 * (1.0 + up("yem")) * reach(), 0, TAU, 40, Color(1, 0.95, 0.6, gleam * 0.5), 1.0)
		draw_circle(bob, 4.0, RetroUI.INK_BLACK)
		draw_circle(bob, 2.8, RetroUI.ACCENT_RED)
	if _state != PULL:
		_hook_shape(end)
		if has_up("canliyem") and _early:
			_creature(0, end + Vector2(0, 7), 0.6, false, Color.WHITE, 1.4, clock)
	if has_up("oltaci"):
		# Kancaya asılı minik oltacı ve onun oltası.
		var sway := 0.3 * sin(clock * 4.0)
		_put("disket", 1, end + Vector2(-8, 12), 0.32, Color.WHITE, sway)
		draw_line(end + Vector2(-2, 8), end + Vector2(12, 2), RetroUI.WOOD, 2.0)
		draw_line(end + Vector2(12, 2), end + Vector2(13, 20 + 3 * sin(clock * 3.0)), Color("e8f4ff"), 1.0)


func _hook_shape(at: Vector2) -> void:
	draw_arc(at + Vector2(-3, 1), 4.0, -0.2, PI, 8, RetroUI.INK_BLACK, 4.0)
	draw_arc(at + Vector2(-3, 1), 4.0, -0.2, PI, 8, Color("e8eef4"), 1.8)


func _tip() -> Vector2:
	match _state:
		CHARGE:
			return TIP + Vector2(-70.0 - 12.0 * _power, -6.0 - 10.0 * _power)
		PULL:
			return TIP + Vector2(4.0 + 2.0 * sin(clock * 22.0), 14.0 + 3.0 * sin(clock * 17.0))
		BITE:
			return TIP + Vector2(2, 9.0 * absf(sin(clock * 14.0)))
	return TIP


func _draw_dock() -> void:
	# Direkler, tahtalar.
	for x: float in [14.0, 78.0, 142.0]:
		draw_rect(Rect2(x - 1.5, 116, 11, 90), RetroUI.INK_BLACK)
		draw_rect(Rect2(x, 116, 8, 88), Color("6b4a35"))
		draw_rect(Rect2(x, 116, 3, 88), Color("8b6245"))
		draw_rect(Rect2(x, _surface, 8, 72), Color(0.12, 0.3, 0.52, 0.55))
		draw_rect(Rect2(x - 3, _surface - 1.0, 14, 2), FOAM)
	draw_rect(Rect2(-4, 116, 164, 11), RetroUI.INK_BLACK)
	for i in 11:
		draw_rect(Rect2(-2 + i * 14.6, 117.5, 13.2, 7.5), Color("a9764a") if i % 2 else Color("9a6b3f"))
		draw_rect(Rect2(-2 + i * 14.6, 117.5, 13.2, 2), Color("c99866"))
		draw_rect(Rect2(3 + i * 14.6, 121, 2, 2), Color("5d3f28"))
	# Satış klasörü.
	var gulp := 1.0 if not _selling.is_empty() else 0.0
	box(Rect2(4, 84, 34, 32), Color("e8b84a"))
	draw_rect(Rect2(4, 79, 16, 6), RetroUI.INK_BLACK)
	draw_rect(Rect2(5.5, 80.5, 13, 5), Color("e8b84a"))
	draw_rect(Rect2(8, 92 - 3 * gulp, 26, 5 + 6 * gulp), RetroUI.INK_BLACK)
	draw_rect(Rect2(4, 110, 34, 6), Color("b9862c"))
	_say(Vector2(21, 109), "SAT", 9, RetroUI.TEXT_LIGHT)
	_draw_pail()
	# Oltacı.
	var frame := int(clock * 5.0) % 4
	var lean := 0.0
	var arm := FEET + Vector2(12, -26)
	match _state:
		CHARGE:
			lean = -0.12 - 0.12 * _power
			frame = 25
		FLY:
			lean = 0.16
			frame = 21
		PULL:
			lean = -0.16 + 0.04 * sin(clock * 20.0)
			frame = 24
		BITE:
			frame = 21
	if _state != RIDE:
		draw_colored_polygon(_moved(_oval(17, 3), FEET + Vector2(-2, 1)), Color(0.06, 0.04, 0.1, 0.4))
		_put("disket", frame, FEET + Vector2(-4, -26), 0.82, Color.WHITE, lean)
		var tip := _tip()
		var bend := (arm + tip) * 0.5 + Vector2(-4, -8 if _state != PULL else -20)
		var rod := PackedVector2Array()
		for i in 9:
			var t := i / 8.0
			rod.append(arm.lerp(bend, t).lerp(bend.lerp(tip, t), t))
		draw_polyline(rod, RetroUI.INK_BLACK, 4.5)
		draw_polyline(rod, Color("c98a4b") if lv("olta") < 3 else Color("5b6478"), 2.2)
		_put("disket_el", 0, arm + Vector2(1, 1), 0.8, Color.WHITE, 0.0)
		draw_circle(arm + Vector2(6, 3), 4.0, RetroUI.INK_BLACK)
		draw_circle(arm + Vector2(6, 3), 2.5, Color("d7dde6"))
	if _cheer > 0.0:
		for i in 5:
			_put("cikti", i % 4, Vector2(18 + i * 30, 112 - 9 * absf(sin(clock * 9.0 + i))), 0.6)
		_say(Vector2(82, 62), "BRAVO", 12, Color("ff8fd0"))
	if _state == BITE:
		var pop := 22.0 + 7.0 * sin(clock * 24.0)
		_say(FEET + Vector2(0, -66 if not _turned else -50), "!", int(pop), RetroUI.ACCENT_AMBER)
		_say(_hook + Vector2(0, -14), "TIKLA!", 13, RetroUI.ACCENT_AMBER)


func _draw_pail() -> void:
	var at := PAIL
	var angry := _last_brawl > 0.0
	if angry:
		at += Vector2(2.0 * sin(clock * 60.0), 0)
	var cap := _cap()
	# Kovadakiler başlarını çıkarır.
	for i in mini(_pail.size(), 14):
		var item := _pail[i]
		var spot := at + Vector2(-9 + (i % 3) * 9, -12 - floorf(i / 3.0) * 7.0)
		var from := _see(item.from) if _turned else (item.from as Vector2)
		var t: float = item.fall
		var place := from.lerp(spot, t) - Vector2(0, sin(t * PI) * 40.0)
		_creature(int(item.kind), place, 0.62, false, Color.WHITE, -1.2 + 0.25 * sin(clock * 5.0 + i * 2.0) + (1.0 - t) * 6.0, clock + i)
	_shape(PackedVector2Array([at + Vector2(-16, -12), at + Vector2(16, -12), at + Vector2(12, 8), at + Vector2(-12, 8)]), Color("7f93ad"), RetroUI.INK_BLACK)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-13, -10), at + Vector2(-6, -10), at + Vector2(-5, 6), at + Vector2(-10, 6)]), Color("b4c4d8"))
	draw_rect(Rect2(at + Vector2(-17, -14), Vector2(34, 4)), RetroUI.INK_BLACK)
	draw_rect(Rect2(at + Vector2(-16, -13), Vector2(32, 2)), Color("d5e0ec"))
	_say(at + Vector2(1, 4 if not _turned else -4), "%d/%d" % [_pail.size(), cap], 9, RetroUI.ACCENT_GREEN if _pail.size() >= cap - 1 else RetroUI.TEXT_LIGHT)


static func _moved(points: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	for i in points.size():
		points[i] += by
	return points


func _draw_night() -> void:
	draw_rect(Rect2(0, 0, 640, 400), Color(NIGHT, NIGHT.a * _night))
	for fish in _fish:
		var rare := int(DEX[int(fish.kind)].rare)
		if rare >= 1:
			var at: Vector2 = fish.at
			var glow := Color([Color("8ed454"), Color("8ed454"), Color("6fd6ff"), Color("c77dff"), Color("f7c331"), Color("ff8fd0")][rare], 0.3 * _night)
			draw_circle(at, 20.0 + 3.0 * sin(clock * 5.0 + float(fish.phase)), glow)
			_creature(int(fish.kind), at, 0.62 + 0.38 * float(fish.grow), float(fish.vx) < 0.0, Color(1, 1, 1, _night), 0.0, float(fish.phase))
	draw_circle(_see(Vector2(470, 52)) if not _turned else Vector2(470, 52), 13.0, Color(0.95, 0.95, 0.8, 0.9 * _night))


func _draw_air() -> void:
	if _is("yagmur"):
		for i in 60:
			var x := fposmod(i * 47.0 - clock * 60.0, 660.0)
			var y := 24.0 + fposmod(i * 71.0 + clock * 330.0, 110.0)
			draw_line(Vector2(x, y), Vector2(x - 3, y + 10), Color(0.75, 0.95, 1.0, 0.6), 1.0)
		for i in 5:
			var ripple := fposmod(clock * 1.6 + i * 0.37, 1.0)
			draw_arc(_see(Vector2(210 + fposmod(i * 97.0 + floorf(clock * 1.6 + i * 0.37) * 53.0, 400.0), _surface + 3.0)), 3.0 + ripple * 12.0, 0, TAU, 12, Color(FOAM, 1.0 - ripple), 1.0)
	_base = Transform2D(0.0, _sway)
	for item in _air:
		var at: Vector2 = item.at
		match str(item.what):
			"korsan":
				_put("korsan", int(clock * 10.0) % 6, at, 1.0, Color.WHITE, 0.15 * sin(clock * 8.0), float(item.vx) < 0.0)
				if (item.load as Dictionary).has("kind"):
					_creature(int(item.load.kind), at + Vector2(0, 16), 0.6, false, Color.WHITE, 1.4, clock)
				draw_arc(at, 27.0, clock * 3.0, clock * 3.0 + 4.4, 20, RetroUI.ACCENT_RED, 1.5)
			"reklam":
				var pop := minf(1.0, (13.0 - float(item.life)) * 5.0) if float(item.life) > 1.0 else 1.0
				_put(["tebrik", "yalniz", "virus"][int(item.kind)], int(clock * 3.0) % 2, at, maxf(0.2, pop), Color.WHITE, item.turn)
				_put("carpi", int(clock * 5.0) % 2, at + Vector2(29, -18), 1.0)
			_:
				draw_circle(at, 19.0, Color(1, 1, 1, 0.14))
				_creature(int(item.kind), at, 0.9, false, Color.WHITE, item.turn, clock)
				draw_arc(at, 20.0, 0, TAU, 20, Color(1, 1, 1, 0.5), 1.0)


# ---------------------------------------------------------------- ön yüz

func _draw_front() -> void:
	if _state == PULL:
		_draw_bar()
	if not _event.is_empty():
		var tint := Color(str(_event.tint))
		var area := Rect2(184, 26, 262, 27)
		draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(area, Color(RetroUI.HEADER_DARK, 0.95))
		draw_rect(Rect2(area.position + Vector2(0, 25), Vector2(area.size.x * clampf(_event_left / float(_event.time), 0.0, 1.0), 2)), tint)
		text(area.position + Vector2(131, 11), _event.name, 10, tint)
		_small(area.position + Vector2(131, 21), _event.text, RetroUI.TEXT_LIGHT)
	if _is("kesildi"):
		var place := Rect2(270, 118, 100, 12)
		gauge(place, _pump, RetroUI.ACCENT_GREEN)
		text(Vector2(320, 113), "TIKLA, POMPALA!", 13 + int(2.0 * absf(sin(clock * 9.0))), RetroUI.ACCENT_AMBER)
	if _turned:
		text(Vector2(320, 352), "GÖL TERS: her şey x2, yeşil bölge de ters", 9, Color("7fe8ff"))
	if _state == RIDE:
		text(Vector2(320, 84), "FAREYLE SÜR, DOSYALARA ÇARP", 12, RetroUI.ACCENT_AMBER)
	if not _card.is_empty():
		_draw_card()
	elif _event.is_empty() and _caught < 3:
		_draw_hint()
	if has_up("dinamit"):
		var full := 1.0 - clampf(_boom_wait / BOOM_WAIT, 0.0, 1.0)
		gauge(Rect2(8, 344, 74, 9), full, RetroUI.SHIELD_BLUE)
		text(Vector2(45, 352), "SAĞ TIK: CTRL+A", 8, RetroUI.TEXT_LIGHT if full >= 1.0 else RetroUI.TEXT_DIM)
	if _chain > 1:
		text(Vector2(8, 336 if has_up("dinamit") else 350), "SERİ %d  +%%%d%s" % [_chain, (_chain - 1) * 5, "   KUSURSUZ x%d" % _clean if _clean > 1 else ""], 10, RetroUI.ACCENT_GREEN, false)
	if _giant_wins > 0:
		text(Vector2(8, 322 if has_up("dinamit") else 336), "DEV %d/3" % _giant_wins, 9, Color("a9b6ff"), false)


func _small(at: Vector2, words: String, tint: Color, size := 8) -> void:
	at.x -= THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	draw_string(THIN, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


## İlk üç dosyada ne yapılacağı büyük yazar.
func _draw_hint() -> void:
	var words := ""
	match _state:
		IDLE: words = "SOL TIKA BASILI TUT"
		CHARGE: words = "OK BİR GÖLGENİN ÜSTÜNDEYKEN BIRAK"
		WAIT: words = "FARENLE KANCAYI GÖLGEYE GÖTÜR"
		PULL: words = "BASILI TUT: YEŞİL ÇIKAR,  BIRAK: İNER"
	if words.is_empty():
		return
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 20.0
	var area := Rect2(roundf(310.0 - wide * 0.5), 30, wide, 18)
	draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(area, RetroUI.ACCENT_AMBER)
	text(Vector2(310, 43), words, 11, RetroUI.INK_BLACK, true, 0)


func _draw_card() -> void:
	var kind := int(_card.kind)
	var rise := 1.0 - pow(1.0 - clampf((1.7 - float(_card.left)) * 6.0, 0.0, 1.0), 3.0)
	var fade := clampf(float(_card.left) * 4.0, 0.0, 1.0)
	var area := Rect2(8.0 - 250.0 * (1.0 - rise), 268.0 if not _turned else 60.0, 238, 50)
	var q := int(_card.q)
	draw_rect(Rect2(area.position + Vector2(3, 3), area.size), Color(0, 0, 0, 0.35 * fade))
	draw_rect(area.grow(2.0), Color(RetroUI.INK_BLACK, fade))
	draw_rect(area, Color(RetroUI.PANEL_BEIGE, fade))
	draw_rect(Rect2(area.position, Vector2(56, 50)), Color(Color("2c5f8f"), fade))
	draw_rect(Rect2(area.position + Vector2(56, 0), Vector2(2, 50)), Color(RetroUI.INK_BLACK, fade))
	_creature(kind, area.position + Vector2(28, 26), 0.95 if kind != GIANT else 0.32, false, Color(1, 1, 1, fade), 0.12 * sin(clock * 8.0), clock)
	var title := str(DEX[kind].name) + ("(1)" if bool(_card.ghost) else "")
	text(area.position + Vector2(64, 14), title, 11 if title.length() < 20 else 9, Color(RetroUI.TEXT_DARK, fade), false, 0)
	text(area.position + Vector2(64, 29), "%s %s" % [str(_card.size), SIZE_NAME[q]], 13, Color(SIZE_TINT[q].darkened(0.45), fade), false, 0)
	text(area.position + Vector2(232 - BOLD.get_string_size("+%.0f" % (float(_card.worth) * (1.0 + up("fiyat"))), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x, 29), "+%.0f" % (float(_card.worth) * (1.0 + up("fiyat"))), 13, Color(RetroUI.PEN_GREEN, fade), false, 0)
	var line := ""
	if bool(_card.clean):
		line = "KUSURSUZ ÇEKİŞ"
	if bool(_card.record):
		line += ("  " if not line.is_empty() else "") + "REKOR BOY!"
	if line.is_empty():
		line = "seri %d" % int(_card.chain)
	text(area.position + Vector2(64, 43), line, 9, Color(RetroUI.PEN_RED if bool(_card.clean) else RetroUI.TEXT_DARK, fade), false, 0)


func _draw_bar() -> void:
	var size := _zone_size()
	var kind := int(_prey.kind)
	var known := game.progress.dex.has("gol:" + str(DEX[kind].id))
	var inside := _mark >= _zone - 0.03 and _mark <= _zone + size + 0.03
	var shell := Rect2(BAR.position - Vector2(9, 20), BAR.size + Vector2(34, 34))
	draw_rect(Rect2(shell.position + Vector2(3, 3), shell.size), Color(0, 0, 0, 0.35))
	draw_rect(shell.grow(2.0), RetroUI.INK_BLACK)
	draw_rect(shell, RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(shell.position, Vector2(shell.size.x, 13)), Color("2c6fb0"))
	draw_rect(Rect2(shell.position, Vector2(shell.size.x, 3)), Color("6aa8dc"))
	_small(shell.position + Vector2(27, 10), str(DEX[kind].name).left(12) if known else "bilinmeyen", Color.WHITE)
	box(BAR, Color("16325c"))
	for i in 9:
		draw_rect(Rect2(BAR.position + Vector2(0, 10 + i * 20), Vector2(20, 1)), Color(0.5, 0.75, 1.0, 0.18))
	var foot := BAR.end.y
	var tall := BAR.size.y
	# Yeşil bölge.
	var green := Rect2(BAR.position.x + 1, foot - (_zone + size) * tall, 18, size * tall)
	var tone := RetroUI.ACCENT_GREEN if inside else RetroUI.ACCENT_GREEN.darkened(0.3)
	draw_rect(green.grow(1.0), RetroUI.INK_BLACK)
	draw_rect(green, tone)
	draw_rect(Rect2(green.position, Vector2(18, 3)), tone.lightened(0.5))
	draw_rect(Rect2(green.position + Vector2(0, green.size.y - 3), Vector2(18, 3)), tone.darkened(0.3))
	draw_rect(Rect2(green.position + Vector2(2, 4), Vector2(3, maxf(1.0, green.size.y - 9))), tone.lightened(0.3))
	if _chest >= 0.0:
		var spot := Vector2(BAR.position.x + 10, foot - _chest * tall)
		draw_rect(Rect2(spot - Vector2(8, 6), Vector2(16, 12)), RetroUI.INK_BLACK)
		draw_rect(Rect2(spot - Vector2(6.5, 4.5), Vector2(13, 9)), Color("e8b84a"))
		draw_rect(Rect2(spot - Vector2(6.5, 1), Vector2(13, 2)), Color("8a5a20"))
		if _chest_got > 0.0:
			draw_arc(spot, 11.0, -PI * 0.5, -PI * 0.5 + TAU * _chest_got, 16, Color.WHITE, 2.0)
	var fish := Vector2(BAR.position.x + 10, foot - _mark * tall)
	var wobble := 0.0 if inside else 2.0 * sin(clock * 40.0)
	var seen := str(DEX[kind].way) != "kayip" or fmod(_pulled, 1.6) < 0.9
	if seen:
		draw_circle(fish + Vector2(wobble, 0), 11.0, Color(1, 1, 1, 0.25))
		_creature(kind, fish + Vector2(wobble, 0), 0.62 if kind != GIANT else 0.24, false, Color.WHITE, 0.0, clock)
	else:
		text(fish + Vector2(0, 4), "?", 11)
	# İndirme yüzdesi.
	var fill := Rect2(BAR.end.x + 7, BAR.position.y, 8, tall)
	box(fill, RetroUI.HEADER_DARK)
	var high := tall * clampf(_share, 0.0, 1.0)
	draw_rect(Rect2(fill.position.x, foot - high, 8, high), RetroUI.ACCENT_RED.lerp(RetroUI.ACCENT_AMBER, clampf(_share * 2.0, 0.0, 1.0)).lerp(RetroUI.ACCENT_GREEN, clampf(_share * 2.0 - 1.0, 0.0, 1.0)))
	text(shell.position + Vector2(27, 208), "%%%d" % int(clampf(_share, 0.0, 0.99) * 100.0), 10, RetroUI.TEXT_DARK, true, 0)
	if _stuck > 0:
		text(Vector2(shell.position.x - 70, 240), "%99'DA TAKILDI", 13, RetroUI.ACCENT_AMBER)
		text(Vector2(shell.position.x - 70, 256), "TIKLA x%d" % _stuck, 15 + int(2.0 * absf(sin(clock * 12.0))), RetroUI.ACCENT_RED)
	elif _off <= 0.12 and _pulled > 0.6:
		text(Vector2(shell.position.x - 6, 346), "kusursuz", 8, RetroUI.ACCENT_GREEN)
