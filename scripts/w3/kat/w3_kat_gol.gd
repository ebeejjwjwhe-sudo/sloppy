extends "res://scripts/w3/kat/w3_gol_cizim.gd"
## KAT 1, İNDİRME GÖLÜ: büyük balık küçük balığı yutar. Kancanı yutan balık SEN olursun, sonra bilerek daha büyüğüne yutulursun.
## Bir dalış: IDLE (iskele) -> CAST -> DIVE (yüz, ye, yutul) -> REEL (sol tık: iç içe balıklar yukarı) -> SKY (havada tıkla, matruşka gibi açılsın).
## Balığın alanları: kind (DEX sırası), tier (boy, 1-8), huy (nasıl yutar), way (sen o balıkken nasıl yüzersin). Görünüş ve durum w3_gol_cizim.gd'dedir.

const NAME := "İNDİRME GÖLÜ"
const ICON := ["gol_b3", 3, 0.42, 1]
const HOW: Array[String] = [
	"Kancayı balığın ağzına götür: seni yutar, artık o balık SENSİN.",
	"Küçükleri ye, büyüğün ağzına gir. Her yutuluş fiyatı katlar.",
	"Sol tık: iç içe bütün balıklar göğe fırlar. Hat bitmeden çek!",
	"Havada tıkla, içindeki çıksın. Suya yakın tıklarsan x2.",
]
const COUNT := "Yutulan dosya"
const JOBS: Array[Dictionary] = [
	{"id": "gurk", "text": "Mideni doldur, geğir", "need": 12},
	{"id": "kat", "text": "Tek dalışta 6 balığa yutul", "need": 6, "most": true},
	{"id": "son", "text": "Suya değmeden son anda aç", "need": 20},
	{"id": "temiz", "text": "Bütün katları düşürmeden aç", "need": 8},
	{"id": "marti", "text": "Hırsız martıyı kov", "need": 4},
	{"id": "aranan", "text": "Aranan dosyayı yakala", "need": 3},
	{"id": "tur", "text": "16 ayrı dosya tanı", "need": 16, "most": true},
]

const WILD := {"name": "GÖL KAYNADI", "text": "Hat bitmez. Olaylar ikişer ikişer gelir.", "wait": "KANCAYI AT, GÖL KAYNIYOR"}
const BOARD: Array[Dictionary] = [
	{"id": "fiyat", "name": "PAZARLIKÇI AĞZI", "text": "Havada açılan her balık daha pahalıya gider.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.18, "unit": "x", "sheet": "tohum", "frame": 0},
	{"id": "olta", "name": "KARBON MİSİNA", "text": "Hat geç kopar: dalış uzar, daha çok yutulursun.", "cost": 6.0, "grow": 1.6, "most": 8, "value": 0.1, "unit": "x", "sheet": "gol_kanca", "frame": 0},
	{"id": "yesil", "name": "BALLI KANCA", "text": "Büyüklerin ağzı seni daha kolay kapar.", "cost": 9.0, "grow": 1.62, "most": 6, "value": 0.12, "unit": "%", "sheet": "gol_kanca", "frame": 1},
	{"id": "yem", "name": "KOKMUŞ YEM", "text": "Büyükler kokunu uzaktan alır, ağzını açıp gelir.", "cost": 11.0, "grow": 1.6, "most": 6, "value": 0.2, "unit": "x", "sheet": "cerez", "frame": 0},
	{"id": "misina", "name": "UZUN MİSİNA", "text": "Bir kat daha derine in. Orada daha büyük balıklar var.", "cost": 40.0, "grow": 3.6, "most": 3, "value": 1.0, "unit": "+", "sheet": "gol_kanca", "frame": 2},
	{"id": "kova", "name": "GENİŞ MİDE", "text": "Yediğin her lokma daha pahalı.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 0.35, "unit": "x", "sheet": "gol_kanca", "frame": 3},
	{"id": "buyutec", "name": "BÜYÜTEÇ", "text": "Nadir dosya ve GB boyu ihtimali artar.", "cost": 28.0, "grow": 1.7, "most": 6, "value": 0.18, "unit": "%", "sheet": "cubuk", "frame": 0},
	{"id": "seri", "name": "SON ANDA", "text": "Suya değmeden hemen önce tıklanan balığın primi büyür.", "cost": 24.0, "grow": 1.7, "most": 6, "value": 0.15, "unit": "x", "sheet": "yaldiz", "frame": 0},
	{"id": "oltaci", "kind": "u", "name": "OLTANIN UCUNDA OLTACI", "text": "Kancaya minik bir oltacı asılır. Seni her yutan balığa o da kendi tuttuğunu atar.", "bad": "Ağırlık yapar: biraz yavaş yüzersin.", "cost": 70.0, "grow": 1.0, "most": 1, "need": 16.0, "value": 1.0, "unit": "+", "sheet": "disket", "frame": 0},
	{"id": "canliyem", "kind": "u", "name": "YEM OLARAK BALIK", "text": "Kancaya canlı balık takılır: dalışa doğrudan balık olarak başlarsın.", "bad": "Yem ürker: hat biraz kısa başlar.", "cost": 150.0, "grow": 1.0, "most": 1, "need": 34.0, "value": 1.0, "unit": "+", "sheet": "gol_b1", "frame": 0},
	{"id": "ters", "kind": "u", "name": "SUYU TERS ÇEVİR", "text": "Göl arada bir ters döner. O sırada seni yutan her balık iki kat eder.", "bad": "Tersken yukarısı aşağıdır.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 55.0, "value": 1.0, "unit": "+", "sheet": "boya_damla", "frame": 0},
	{"id": "binici", "kind": "u", "name": "BALIK SENİ ÇEKSİN", "text": "Hat kopunca Disket suya atlar, balığa elle tutunur. 5 saniye daha: hat yok, sınır yok, gördüğünü ye.", "bad": "Islanırsın: en dıştaki balık yarı fiyat.", "cost": 450.0, "grow": 1.0, "most": 1, "need": 78.0, "value": 1.0, "unit": "+", "sheet": "film", "frame": 0},
	{"id": "dinamit", "kind": "u", "name": "CTRL+A", "text": "Sağ tık: çevrendeki bütün küçükleri seçer, midene atar. 12 saniyede bir.", "bad": "Seçilen lokma yarı fiyat.", "cost": 750.0, "grow": 1.0, "most": 1, "need": 105.0, "value": 1.0, "unit": "+", "sheet": "virus", "frame": 2},
	{"id": "ring", "kind": "u", "name": "MİDE RİNGİ", "text": "Midendekiler dövüşür. Her üç lokmada bir şampiyon çıkar, o lokma üç kat eder.", "bad": "Karnın ağrır: arada bir hıçkırıp zıplarsın.", "cost": 1100.0, "grow": 1.0, "most": 1, "need": 140.0, "value": 1.0, "unit": "+", "sheet": "dosya", "frame": 5},
]

## Ek alanlar: tier boy, layer en sığ katı (0-3), worth değer, way sürüş huyu, huy yutma huyu, pace hızı, tint sıçrayan renk.
const DEX: Array[Dictionary] = [
	{"id": "mp3", "name": "ŞARKI.MP3", "text": "Nakaratı üç gün kafandan çıkmaz.", "rare": 0, "sheet": "gol_b1", "frame": 0, "tier": 1, "layer": 0, "worth": 3.0, "way": "sakin", "huy": "ac", "pace": 0.8, "tint": "ffb13b"},
	{"id": "tmp", "name": "~GEÇİCİ.TMP", "text": "Geçiciydi. 2009'dan beri burada.", "rare": 0, "sheet": "gol_b1", "frame": 4, "tier": 1, "layer": 0, "worth": 2.6, "way": "titrek", "huy": "ac", "pace": 0.7, "tint": "8fe6ff"},
	{"id": "kedi", "name": "KEDİ (214).JPG", "text": "İlk 213'ü de aynı kedi.", "rare": 0, "sheet": "gol_b1", "frame": 8, "tier": 1, "layer": 0, "worth": 3.4, "way": "ziplar", "huy": "korkak", "pace": 0.9, "tint": "ff9a4a"},
	{"id": "txt", "name": "YENİ METİN BELGESİ.TXT", "text": "İçi boş. Yine de kaydetmişsin.", "rare": 1, "sheet": "gol_b1", "frame": 12, "tier": 1, "layer": 0, "worth": 4.2, "way": "durur", "huy": "uykulu", "pace": 0.6, "tint": "f4efdd"},
	{"id": "gif", "name": "HAREKETLİ.GIF", "text": "Üç karesi var. Üçü de çok hareketli.", "rare": 1, "sheet": "gol_b2", "frame": 0, "tier": 2, "layer": 0, "worth": 5.4, "way": "isinlanir", "huy": "isin", "pace": 1.0, "tint": "ff8fd0"},
	{"id": "lnk", "name": "KISAYOL.LNK", "text": "Koyun değil. Koyuna giden yol.", "rare": 2, "sheet": "gol_b2", "frame": 4, "tier": 2, "layer": 0, "worth": 6.4, "way": "ziplar", "huy": "korkak", "pace": 1.0, "tint": "f0f3ff"},
	{"id": "ttf", "name": "KOMİK YAZI.TTF", "text": "Cenaze ilanında kullanılmış.", "rare": 0, "sheet": "gol_b2", "frame": 8, "tier": 2, "layer": 0, "worth": 4.6, "way": "dalga", "huy": "ac", "pace": 0.9, "tint": "ffd23f"},
	{"id": "demo", "name": "DENEME SÜRÜMÜ", "text": "30 günün var. 29'u kurulumda geçti.", "rare": 1, "sheet": "gol_b2", "frame": 12, "tier": 2, "layer": 0, "worth": 5.2, "way": "durur", "huy": "kapan", "pace": 0.7, "tint": "7fd0a0"},
	{"id": "avi", "name": "FİLM.AVİ", "text": "Altyazısı başka filmin.", "rare": 0, "sheet": "gol_b3", "frame": 0, "tier": 3, "layer": 0, "worth": 6.6, "way": "dalar", "huy": "ac", "pace": 0.9, "tint": "8a94c8"},
	{"id": "zip", "name": "ARŞİV.ZİP", "text": "İçinde bir zip var. Onun içinde de.", "rare": 1, "sheet": "gol_b3", "frame": 4, "tier": 3, "layer": 0, "worth": 7.6, "way": "agir", "huy": "kapan", "pace": 0.7, "tint": "e8b84a"},
	{"id": "doc", "name": "SON_SON_V2.DOC", "text": "Hemen arkasından v3 geliyor.", "rare": 2, "sheet": "gol_b3", "frame": 8, "tier": 3, "layer": 0, "worth": 8.8, "way": "isinlanir", "huy": "isin", "pace": 1.0, "tint": "6fa8ff"},
	{"id": "torrent", "name": "TORRENT YILANI", "text": "Yüz parçadan doksan dokuzu tamam.", "rare": 2, "sheet": "gol_b3", "frame": 12, "tier": 3, "layer": 1, "worth": 9.2, "way": "dalga", "huy": "ac", "pace": 1.1, "tint": "62d67a"},
	{"id": "crack", "name": "CRACK_%100_TEMİZ.EXE", "text": "Temiz olduğunu kendisi yazmış.", "rare": 3, "sheet": "gol_b4", "frame": 0, "tier": 4, "layer": 1, "worth": 14.0, "way": "ziplar", "huy": "korkak", "pace": 1.2, "tint": "b77dff"},
	{"id": "iso", "name": "KURULUM.İSO", "text": "Sürücüsü olmayan bir çağa ait.", "rare": 0, "sheet": "gol_b4", "frame": 4, "tier": 4, "layer": 1, "worth": 10.0, "way": "dalar", "huy": "ac", "pace": 1.0, "tint": "cfd9ea"},
	{"id": "cerez", "name": "TAKİP ÇEREZİ", "text": "Dünden beri arkandaydı.", "rare": 1, "sheet": "gol_b4", "frame": 8, "tier": 4, "layer": 1, "worth": 11.5, "way": "titrek", "huy": "ac", "pace": 1.1, "tint": "c98a4b"},
	{"id": "readme", "name": "BENİOKU (3 GB).TXT", "text": "Okuyan olmadı. Şişti.", "rare": 2, "sheet": "gol_b5", "frame": 0, "tier": 5, "layer": 1, "worth": 15.0, "way": "agir", "huy": "ac", "pace": 0.7, "tint": "f4e7cb"},
	{"id": "dll", "name": "KAYIP.DLL", "text": "Yıllardır aranıyordu. Burada saklanmış.", "rare": 2, "sheet": "gol_b5", "frame": 4, "tier": 5, "layer": 1, "worth": 16.5, "way": "durur", "huy": "kapan", "pace": 0.8, "tint": "e2683d"},
	{"id": "yazici", "name": "YAZICI SÜRÜCÜSÜ", "text": "Tutuldu ama bilgisayar görmüyor.", "rare": 3, "sheet": "gol_b5", "frame": 8, "tier": 5, "layer": 2, "worth": 20.0, "way": "durur", "huy": "uykulu", "pace": 0.7, "tint": "9fb0c6"},
	{"id": "fatura", "name": "FATURANIZ.PDF.EXE", "text": "Borcun yok. Artık var.", "rare": 3, "sheet": "gol_b6", "frame": 0, "tier": 6, "layer": 2, "worth": 27.0, "way": "ziplar", "huy": "ac", "pace": 0.9, "tint": "d8434a"},
	{"id": "foto", "name": "SİLİNMİŞ FOTOĞRAF", "text": "Silmiştin. O seni silmedi.", "rare": 2, "sheet": "gol_b6", "frame": 4, "tier": 6, "layer": 2, "worth": 23.0, "way": "dalga", "huy": "kayip", "pace": 1.0, "tint": "bfe6ff"},
	{"id": "404", "name": "BALIK BULUNAMADI (404)", "text": "Tuttun mu, tutmadın mı, belli değil.", "rare": 3, "sheet": "gol_b6", "frame": 8, "tier": 6, "layer": 2, "worth": 28.0, "way": "isinlanir", "huy": "isin", "pace": 1.0, "tint": "ff6a5a"},
	{"id": "flac", "name": "KAYIPSIZ ŞARKI", "text": "Farkı duyan yok. Söyleyen çok.", "rare": 4, "sheet": "gol_b7", "frame": 0, "tier": 7, "layer": 2, "worth": 38.0, "way": "dalga", "huy": "ac", "pace": 0.9, "tint": "ffe04a"},
	{"id": "rar", "name": "ŞİFRESİ UNUTULMUŞ.RAR", "text": "İpucu: köpeğinin adı. Köpeğin olmadı.", "rare": 4, "sheet": "gol_b7", "frame": 4, "tier": 7, "layer": 2, "worth": 41.0, "way": "agir", "huy": "kapan", "pace": 0.7, "tint": "a86f3a"},
	{"id": "internet", "name": "İNTERNETİN TAMAMI", "text": "Yedek almak istemişler. Yüzmeye başlamış.", "rare": 5, "sheet": "gol_b8", "frame": 0, "tier": 8, "layer": 3, "worth": 62.0, "way": "agir", "huy": "ac", "pace": 0.8, "tint": "5b8fe6"},
	{"id": "tipa", "name": "GÖLÜN TIPASI", "text": "Çektin. Göl gitti. Alttan başka göl çıktı.", "rare": 5, "sheet": "gol_sey", "frame": 6, "tier": 9, "layer": 9, "worth": 0.0, "way": "sakin", "huy": "ac", "pace": 0.0, "tint": "d8434a"},
]

const RULES: Dictionary = {
	"yuvarla": {"name": "TOPARLAK YUTULUŞ", "text": "Yutulunca top olursun: iki saniye hızlı yuvarlanır, küçükleri ezer geçersin."},
	"buyume": {"name": "HORMONLU GÖL", "text": "Sudaki balıklar bekledikçe şişer. Şişman balık daha pahalı, ağzı da daha kocaman."},
	"tekrar": {"name": "DOSYA (1)", "text": "Seni yutan balığın (1) kopyası çıkar. O da seni yutabilir: matruşka bir kat daha uzar."},
	"bulasma": {"name": "MAVİ SULAR", "text": "Yutulunca çevrendeki küçükler mavi ekran verir, kendiliğinden midene akar."},
	"kavga": {"name": "GÖL KAVGASI", "text": "Büyükler birbirine girer. Kazanan bir buçuk kat eder, ağzı hep açık gezer."},
	"miknatis": {"name": "DEMİRLİ YEM", "text": "Küçük balıklar ve kırıntılar sana doğru akar."},
	"yercekimsiz": {"name": "HAVADA GÖL", "text": "Göğe fırlayan balıklar tüy gibi iner. Kaçırsan da su onları bir kez geri zıplatır."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "matruska", "a": "oltaci", "b": "canliyem", "name": "MATRUŞKA OLTA", "text": "Minik oltacının attığı da kat sayılır: her yutuluş primi bir buçuk kat büyütür."},
	{"id": "toptan", "a": "kova", "b": "fiyat", "name": "TOPTANCI", "text": "Bütün katları düşürmeden açınca gelen prim iki katına çıkar."},
	{"id": "dayak", "a": "dinamit", "b": "ring", "name": "MEYDAN DAYAĞI", "text": "CTRL+A ile gelenler kızgın gelir: yarı fiyat değil, tam fiyat."},
	{"id": "sorf", "a": "ters", "b": "binici", "name": "TAVANDA SÖRF", "text": "Hat kopunca elle tutunma süresi iki katına çıkar."},
	{"id": "derin", "a": "dinamit", "b": "misina", "name": "DERİNLİK BOMBASI", "text": "CTRL+A çok daha geniş seçer, büyüklerin de ağzını açık bırakır."},
	{"id": "suru", "a": "yem", "b": "buyutec", "name": "BEDAVA İNDİRME", "text": "Arada bir, seni yutanı hemen bir başkası yutar: iki kat birden."},
	{"id": "tava", "a": "fiyat", "b": "bufe:ocak", "name": "BALIK TAVA", "text": "Balıkları büfe alır. Matruşkadaki her ayrı tür fiyatı biraz daha artırır."},
]

const BAKI: Dictionary = {
	"istif": {"need": "kova", "name": "MİDENİN MİDESİ", "text": "Miden on lokma alır. Geç dolar ama geğirince hattın tamamı dolar."},
	"hinc": {"need": "olta", "name": "KAÇANI UNUTMA", "text": "Suya düşen ya da hat kopunca kaçan balık kızarıp geri gelir. O seni yutarsa üç kat eder."},
	"uyku": {"need": "yem", "name": "KESTİREN OLTACI", "text": "Fareyi bırakınca balık kendi kendine en yakın ağza yüzer."},
	"kibir": {"need": "seri", "name": "ALKIŞLI AÇILIŞ", "text": "Son anda açtığın balığı iskele alkışlar, iki kat eder. Erken açarsan biri öksürür."},
	"obur": {"need": "canliyem", "name": "DOYMAYAN", "text": "Her lokma hattı biraz daha uzatır."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "yagmur", "name": "MODEM YAĞMURU", "text": "Cızırtıyı duyan ağzını açıp geliyor", "time": 9.0, "tint": "6fd6ff"},
	{"id": "korsan", "name": "KORSAN AKINI", "text": "Lokmanı çalarlar. Büyüksen ye onları", "time": 10.0, "tint": "c77dff"},
	{"id": "kesildi", "name": "İNTERNET KESİLDİ", "text": "Hepsi ağzı açık donakaldı. Seç birini, gir", "time": 6.0, "tint": "ff6a5a"},
	{"id": "gece", "name": "GECE YARISI TORRENTİ", "text": "Karanlıkta parlayanlar iki kat eder", "time": 10.0, "tint": "9a8cff"},
	{"id": "takildi", "name": "İNDİRME %99'DA TAKILDI", "text": "Yutulunca boğazda kalırsın: tıkla, ittir, x2", "time": 13.0, "tint": "ffc93a"},
	{"id": "klasor", "name": "KLASÖR DEVRİLDİ", "text": "Yukarıdan yemek yağıyor", "time": 8.0, "tint": "ff9a3c"},
	{"id": "reklam", "name": "REKLAM DALGASI", "text": "Çarpıya kafa at, parasını al", "time": 11.0, "tint": "ff8fd0"},
	{"id": "girdap", "name": "GERİ DÖNÜŞÜM GİRDABI", "text": "Herkes dönüyor, ağızlar açık", "time": 8.0, "tint": "62d67a"},
	{"id": "goc", "name": "BÜYÜK GÖÇ", "text": "Sürüyü yut: 14 lokmaya ikramiye", "time": 9.0, "tint": "ffe04a"},
	{"id": "dev", "name": "İNTERNETİN TAMAMI GEÇİYOR", "text": "Ağzına gir. Evet, ciddiyim", "time": 12.0, "tint": "8fb4ff"},
	{"id": "boyut", "name": "BOYUTLAR KARIŞTI", "text": "Küçükler dev, devler küçük oldu", "time": 10.0, "tint": "ff7ab0"},
	{"id": "rakip", "name": "RAKİP OLTALAR", "text": "Kancalarına takılma. Büyüksen oltacıyı suya çek", "time": 10.0, "tint": "ffb13b"},
]

const ODDS: Array[float] = [10.0, 5.5, 2.6, 1.4, 0.9, 0.5]
const SIZE_WORTH: Array[float] = [1.0, 1.5, 2.3, 4.0]
## Bütün dosyaların para ayarı.
const PRICE := 0.21
const CRUMB_WORTH := 0.5
## Her kattaki en büyük boy.
const TOPS: Array[int] = [3, 5, 7, 8]
const NEXT_EVENT := Vector2(7.0, 11.0)
const GRAVITY := 560.0

var _event_next := 6.0
var _event_tick := 0.0
var _event_last := ""
var _crumb_wait := 0.0
var _fill_wait := 0.0
var _flip_wait := 9.0
var _snack_age := 0.0
var _snack_run := 0
var _herd := 0
var _brawl := 1.0
var _hiccup := 5.0
var _drone_wait := 6.0
var _still := 0.0
var _last_aim := Vector2.ZERO
var _surfed := false
var _wet := false
var _reel_age := 0.0
var _reel_gulps := 0
var _tapped := false
var _saved := false
var _opened := 0
var _paid := 0.0
var _gull_wait := 0.0
var _pause := 0.0
var _bot_wait := 0.0
var _bot_line := 3.0
var _bot_low := 60.0
## Ölçüm: dalış, kat, kopan hat, suya düşen, son anda açılan, yenen, dalış süresi.
var _tally := {"dives": 0, "layers": 0, "snaps": 0, "wet": 0, "hot": 0, "eaten": 0, "under": 0.0, "air": 0.0}


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS: Array = [["yagmur", "klasor"], ["girdap", "goc"], ["gece", "korsan"], ["boyut", "reklam"], ["yagmur", "rakip"], ["boyut", "dev"]]


func wild_ready() -> bool:
	return _mode == DIVE and _lesson >= 9


func hands() -> PackedVector2Array:
	return PackedVector2Array([_to(_me.at), pad.aim])


func wild_skip() -> void:
	if _mode == IDLE:
		_cast()
		_cast_age = 1.0


func wild_step(_delta: float) -> void:
	_line = maxf(_line, _line_most() * 0.7)


func wild_beat(n: int) -> void:
	_also = ""
	for which: String in WILD_PAIRS[n % WILD_PAIRS.size()]:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = WILD_PAIRS[n % WILD_PAIRS.size()][0]


func wild_end() -> void:
	_also = ""
	_line = _line_most()


func begin() -> void:
	_data = DEX
	_lake = 1 + int(game.progress.dex.get("gol:tipa", 0))
	_lesson = 9 if "gol_ders" in game.progress.seen else 0
	_new_wanted()
	for i in 9:
		_spawn(_pick(randi_range(1, 2), 0), Vector2(randf_range(190.0, 860.0), randf_range(30.0, 190.0)))
	if _lesson == 0:
		_fish.clear()


# ---------------------------------------------------------------- sorular

func _pick(tier: int, zone: int, boost := 0.0) -> int:
	var lift := 1.0 + up("buyutec") + (luck() - 1.0) + boost + (1.6 if _is("gece") else 0.0)
	var sum := 0.0
	for pass_no in 2:
		var roll := randf() * sum
		for i in GIANT + 1:
			if int(DEX[i].tier) != tier or int(DEX[i].layer) > zone:
				continue
			var part := ODDS[int(DEX[i].rare)] * pow(lift, float(DEX[i].rare) * 0.7)
			if pass_no == 0:
				sum += part
			else:
				roll -= part
				if roll <= 0.0:
					return i
	return tier - 1


func _spawn(kind: int, at: Vector2, tier := -1) -> Dictionary:
	var fish := {"kind": kind, "tier": int(DEX[kind].tier) if tier < 0 else tier, "at": at, "vel": Vector2.ZERO, "face": -1.0 if at.x > _cam.x else 1.0, "phase": randf() * TAU, "open": 0.0, "awake": 0.0, "cool": randf(), "stun": 0.0, "grow": 1.0, "ghost": false, "mark": false, "fade": 0.0, "home": at.y, "sick": 0.0, "wild": false}
	_fish.append(fish)
	return fish


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_boom_wait = maxf(0.0, _boom_wait - delta)
	_cheer = maxf(0.0, _cheer - delta)
	_bite_wait = maxf(0.0, _bite_wait - delta)
	_snack_age += delta
	_flash = maxf(0.0, _flash - delta * 2.5)
	if not _card.is_empty():
		_card.left -= delta
		if float(_card.left) <= 0.0:
			_card = {}
	_wanted_left -= delta
	if _wanted_left <= 0.0:
		_new_wanted()
	if _mode != DIVE and _mode != IDLE and _mode != REEL:
		_turned = false
	_step_shells(delta)
	if _mode == SKY:
		_tally.air += delta
	elif _mode != IDLE:
		_tally.under += delta
	match _mode:
		IDLE:
			_step_sea(delta)
			if pad.tap and _pause <= 0.0:
				_cast()
			_pause = maxf(0.0, _pause - delta)
		CAST:
			_step_sea(delta)
			_cast_age += delta * 2.8 * sqrt(swift())
			if _cast_age >= 1.0:
				_enter_water()
		DIVE:
			_step_dive(delta)
		GULP:
			_step_gulp(delta)
		STUCK:
			_step_stuck(delta)
		REEL:
			_step_reel(delta)
		SKY:
			_step_sky(delta)
		BELLY:
			_step_belly(delta)
		DRAIN:
			_step_drain(delta)
	_step_lesson(delta)
	_step_camera(delta)


func _step_camera(delta: float) -> void:
	var goal := Vector2(320, 46)
	var wide := 1.0
	match _mode:
		DIVE, GULP, STUCK, REEL:
			wide = ZOOMS[clampi(_k(), 0, 8)]
			goal = _me.at + Vector2(0, -60.0 / wide if _mode == REEL else 0.0)
		SKY:
			goal = Vector2(320, -132)
		DRAIN:
			goal = Vector2(320, -30)
	var half := Vector2(320, 180) / wide
	var room_x := (SIDE.y - SIDE.x) * 0.5 + 60.0
	if half.x >= room_x:
		goal.x = (SIDE.x + SIDE.y) * 0.5
	elif _mode != SKY:
		goal.x = clampf(goal.x, SIDE.x - 60.0 + half.x, SIDE.y + 60.0 - half.x)
	if _mode in [DIVE, GULP, STUCK]:
		goal.y = clampf(goal.y, minf(46.0, half.y - 134.0), ZONES[3] + 90.0 - half.y)
	var was := _cam
	_zoom = lerpf(_zoom, wide, 1.0 - exp(-3.2 * delta))
	_cam = _cam.lerp(goal, 1.0 - exp((-9.0 if _mode == REEL else -6.0) * delta))
	_carry_fx((was - _cam) * _zoom * (Vector2.ONE if not _turned else Vector2(1, -1)))


## İskeledeyken: altta yüzenler kendi halinde.
func _step_sea(delta: float) -> void:
	_fill(delta)
	for fish in _fish:
		_cruise(fish, delta)


func _new_wanted() -> void:
	_wanted_left = 70.0
	var before := _wanted
	for i in 8:
		var zone := randi_range(0, _depth())
		_wanted = _pick(randi_range(1, TOPS[zone]), zone, 0.5)
		if _wanted != before:
			break


# ---------------------------------------------------------------- atış

func _cast() -> void:
	_mode = CAST
	_cast_age = 0.0
	var spot := _from(pad.aim)
	_land = clampf(spot.x, 190.0, 620.0)
	_stack.clear()
	_bag = 0.0
	_bites = 0
	_belly = 0
	_surf = 0.0
	_surfed = false
	_wet = false
	_plug = false
	_lured = 0.0
	_event = {}
	_event_next = randf_range(4.5, 7.0)
	_foes.clear()
	_ads.clear()
	_hooks.clear()
	_crumbs.clear()
	_line = _line_most()
	play("atil", 1.2, 45, -4.0)


func _enter_water() -> void:
	_mode = DIVE
	_me = {"at": Vector2(_land, 14.0), "vel": Vector2(0, 170.0), "face": 1.0, "phase": 0.0, "roll": 0.0, "hidden": false}
	fx.ring(_to(Vector2(_land, 0)), FOAM, 26.0)
	fx.burst(_to(Vector2(_land, 0)), FOAM, 14, 100.0, Vector2(0, -80))
	play("gol_dalis")
	if has_up("canliyem") and _lesson >= 9:
		_line *= 0.85
		var kind := _pick(1, 0)
		_stack.append(_layer({"kind": kind, "tier": 1, "ghost": false, "mark": false, "grow": 1.0}))
		_name_card(kind)
	if _lesson == 0:
		_lesson = 1
		_lesson_age = 0.0
		_fish.clear()
		var first := _spawn(0, Vector2(clampf(_land + 90.0, 240.0, 560.0), 110.0))
		first.face = -1.0 if first.at.x > _land else 1.0
		first.awake = 99.0


# ---------------------------------------------------------------- dalış

func _step_dive(delta: float) -> void:
	_step_event(delta)
	_step_flip(delta)
	_lured = maxf(0.0, _lured - delta)
	_drive(delta)
	_fill(delta)
	_step_fish(delta)
	_step_crumbs(delta)
	_step_foes(delta)
	if _mode != DIVE:
		return
	if _surf > 0.0:
		_surf -= delta
		if _surf <= 0.0:
			_wet = true
			_pull()
		return
	if _lesson >= 9 and not _is("kesildi"):
		_line -= delta * (1.0 + 0.11 * _stack.size())
		if _line < 4.0 and not quiet:
			play("gol_hat", 1.0 + (4.0 - _line) * 0.12, int(170.0 + _line * 110.0), -3.0)
	if _line <= 0.0:
		_snap()
		return
	if pad.alt and has_up("dinamit"):
		_select_all()
	if pad.tap or pad.hop:
		if _stack.is_empty():
			fx.word(_to(_me.at) - Vector2(0, 14), "önce bir balığa yutul", RetroUI.TEXT_DIM, 9)
		elif _lesson >= 5:
			_pull()


## Fare nereyse oraya; her balığın sürüşü ayrıdır.
func _drive(delta: float) -> void:
	var k := _k()
	var at: Vector2 = _me.at
	var goal := _from(pad.aim)
	if pad.move != Vector2.ZERO:
		goal = at + Vector2(pad.move.x, -pad.move.y if _turned else pad.move.y) * 200.0
	_still = 0.0 if pad.aim.distance_to(_last_aim) > 1.5 or pad.move != Vector2.ZERO else _still + delta
	_last_aim = pad.aim
	if baki("uyku") and _still > 0.7:
		var best := _nearest_mouth()
		if not best.is_empty():
			goal = _mouth(best)
	var gap := goal - at
	var way := gap.normalized() if gap.length() > 5.0 else Vector2.ZERO
	var speed := (158.0 + 21.0 * k) * swift() * (0.88 if has_up("oltaci") else 1.0) * (1.35 if _surf > 0.0 else 1.0)
	speed *= clampf(gap.length() / (26.0 + 5.0 * k), 0.25, 1.0)
	var how: String = "sakin" if _stack.is_empty() else str(DEX[int(_stack[-1].kind)].way)
	var vel: Vector2 = _me.vel
	_me.phase += delta
	_me.hidden = false
	var beat: float = _me.phase
	if float(_me.roll) > 0.0:
		_me.roll -= delta
		vel = vel.lerp((way if way != Vector2.ZERO else Vector2(_me.face, 0)) * speed * 1.7, 1.0 - exp(-4.0 * delta))
	else:
		match how:
			"titrek":
				vel = vel.lerp(way * speed + way.orthogonal() * sin(beat * 27.0) * 130.0, 1.0 - exp(-9.0 * delta))
			"ziplar":
				vel *= exp(-3.4 * delta)
				if fmod(beat, 0.46) < delta and way != Vector2.ZERO:
					vel = way * speed * 2.1
					play("gol_yuz", randf_range(1.1, 1.3), 90, -8.0)
			"durur":
				vel = vel.lerp(way * speed * 1.45 if fmod(beat, 1.35) < 0.98 else Vector2.ZERO, 1.0 - exp(-12.0 * delta))
			"isinlanir":
				vel = vel.lerp(way * speed * 0.6, 1.0 - exp(-7.0 * delta))
				if fmod(beat, 0.8) < delta and gap.length() > 24.0:
					fx.ring(_to(at), Color("ff8fd0"), 16.0)
					at += way * minf(gap.length(), 62.0 + 11.0 * k)
					play("gol_isin", randf_range(0.95, 1.1), 90, -5.0)
			"dalga":
				vel = vel.lerp(way * speed * 1.05 + way.orthogonal() * sin(beat * 6.5) * speed * 0.62, 1.0 - exp(-8.0 * delta))
			"dalar":
				vel = vel.lerp(way * speed * (1.4 if way.y > 0.15 else 0.95 if way.y > -0.3 else 0.75), 1.0 - exp(-6.0 * delta))
			"agir":
				vel = vel.lerp(way * speed * 1.12, 1.0 - exp(-2.6 * delta))
			"kayip":
				vel = vel.lerp(way * speed, 1.0 - exp(-7.0 * delta))
			_:
				vel = vel.lerp(way * speed, 1.0 - exp(-8.0 * delta))
	if has_up("ring") and k > 0:
		_hiccup -= delta
		if _hiccup <= 0.0:
			_hiccup = randf_range(4.0, 6.0)
			vel += Vector2.from_angle(randf() * TAU) * 190.0
			fx.word(_to(at) - Vector2(0, 14), "hıck", Color("ffd23f"), 9)
	at += (vel + _flow(at)) * delta
	var half := _half_me()
	at.x = clampf(at.x, SIDE.x + half, SIDE.y - half)
	at.y = clampf(at.y, 8.0 + half * 0.5, _limit() - half * 0.4)
	if absf(vel.x) > 14.0:
		_me.face = signf(vel.x)
	_me.at = at
	_me.vel = vel
	if _depth() == 3 and k >= 7 and not _plug and at.distance_to(PLUG) < half + 26.0:
		_plug = true
		jolt(6.0, 0.4)
		play("kilit")
		shout("TIPAYI ISIRDIN. SOL TIK: ÇEK!", RetroUI.ACCENT_RED)


## Akıntılar: inen sütun derine, çıkan sütun yukarı taşır.
func _flow(at: Vector2) -> Vector2:
	if _is("girdap"):
		var gap := _whirl - at
		var pull := clampf(1.0 - gap.length() / 330.0, 0.0, 1.0)
		return (gap.normalized() * 70.0 + gap.normalized().orthogonal() * 150.0) * pull
	for stream in _streams():
		var area: Rect2 = stream.area
		if area.has_point(at):
			return Vector2(0, 120.0 * float(stream.way))
	return Vector2.ZERO


func _nearest_mouth() -> Dictionary:
	var best := {}
	var near := INF
	for fish in _fish:
		if _can_swallow(fish):
			var gap := _mouth(fish).distance_squared_to(_me.at)
			if gap < near:
				near = gap
				best = fish
	return best


# ---------------------------------------------------------------- balıklar

## Göl oyuncunun çevresinde yaşar: uzakta kalan silinir, yenisi görüşün hemen dışında doğar.
func _fill(delta: float) -> void:
	_fill_wait -= delta
	if _fill_wait > 0.0:
		return
	_fill_wait = 0.16
	var view := _view()
	var far := view.grow(330.0)
	for i in range(_fish.size() - 1, -1, -1):
		if not far.has_point(_fish[i].at) and not bool(_fish[i].wild):
			_fish.remove_at(i)
	if _lesson < 9:
		return
	var k := _k() if _mode != IDLE and _mode != CAST else 1
	var zone := _zone_at(view.get_center().y)
	var top := TOPS[mini(zone, _depth())]
	var bigger := 0
	var giants := 0
	for fish in _fish:
		giants += int(int(fish.tier) == 8)
		if int(fish.tier) > k and int(fish.tier) <= k + 2:
			bigger += 1
	if _fish.size() >= (17 if _is("yagmur") else 14) and (bigger >= 2 or k >= top):
		return
	var roll := randf()
	var tier := k + 1 if roll < 0.28 or bigger < 2 and k < top else k + 2 if roll < 0.38 else k + 3 if roll < 0.43 else k if roll < 0.55 else randi_range(1, maxi(1, k - 1))
	tier = clampi(tier, 1, top)
	if tier == 8 and giants >= 2:
		tier = randi_range(3, 7)
	var half := HALF[tier]
	var spot := Vector2(randf_range(view.position.x, view.end.x), randf_range(view.position.y, view.end.y))
	if randf() < 0.75:
		spot.x = view.position.x - half - 12.0 if randf() < 0.5 else view.end.x + half + 12.0
	else:
		spot.y = view.end.y + half + 12.0 if randf() < 0.7 else view.position.y - half - 12.0
	spot.x = clampf(spot.x, SIDE.x + half, SIDE.y - half)
	spot.y = clampf(spot.y, 26.0 + half * 0.6, _limit() - half * 0.6)
	if _mode != IDLE and _mode != CAST and spot.distance_to(_me.at) < half + 70.0:
		return
	if (_mode == IDLE or _mode == CAST) and spot.x < 180.0:
		spot.x = 880.0
	var kind := GIANT if tier == 8 else _pick(tier, zone)
	var fish := _spawn(kind, spot)
	fish.face = 1.0 if spot.x < view.get_center().x else -1.0
	if _is("boyut"):
		_shuffle_size(fish)


func _cruise(fish: Dictionary, delta: float) -> void:
	fish.phase += delta
	fish.fade = minf(1.0, float(fish.fade) + delta * 2.5)
	fish.cool = maxf(0.0, float(fish.cool) - delta)
	var at: Vector2 = fish.at
	var pace := float(DEX[int(fish.kind)].pace) * (26.0 + 8.0 * int(fish.tier)) if not bool(fish.wild) else 150.0
	if at.x < SIDE.x + 30.0 or (_mode in [IDLE, CAST] and at.x < 185.0):
		fish.face = 1.0
	elif at.x > SIDE.y - 30.0:
		fish.face = -1.0
	var goal := Vector2(float(fish.face) * pace, 9.0 * sin(float(fish.phase) * 1.6))
	fish.vel = (fish.vel as Vector2).lerp(goal, 1.0 - exp(-3.0 * delta))
	fish.open = move_toward(float(fish.open), 0.0, delta * 4.0)
	fish.at = at + (fish.vel as Vector2) * delta
	fish.at.y = clampf(fish.at.y, 16.0 + HALF[int(fish.tier)] * 0.5, ZONES[3] - 20.0)


func _step_fish(delta: float) -> void:
	var me: Vector2 = _me.at
	var k := _k()
	var mine := _half_me()
	var fast := (_me.vel as Vector2).length() > 105.0
	var smell := (1.0 + up("yem")) * reach() * (2.2 if _is("yagmur") else 1.0)
	var power := rule_power()
	for i in range(_fish.size() - 1, -1, -1):
		if i >= _fish.size():
			continue
		var fish := _fish[i]
		var half := _half(fish)
		var gap: Vector2 = me - fish.at
		var far := gap.length()
		if rule("buyume") and int(fish.tier) < 8:
			fish.grow = minf(1.6, float(fish.grow) + 0.03 * power * delta)
		if float(fish.sick) > 0.0:
			fish.sick += delta
			fish.fade = 1.0
			fish.at = (fish.at as Vector2).move_toward(me, 330.0 * delta)
			if far < mine + 12.0:
				_eat(fish)
			continue
		if float(fish.stun) > 0.0:
			fish.stun -= delta
			fish.at += (fish.vel as Vector2) * delta
			fish.vel *= exp(-3.0 * delta)
			fish.open = move_toward(float(fish.open), 0.0, delta * 5.0)
			continue
		if _is("kesildi"):
			fish.open = 1.0
			fish.fade = 1.0
		elif _is("girdap") and _whirl.distance_to(fish.at) < 330.0 and int(fish.tier) < 8:
			fish.phase += delta
			fish.fade = 1.0
			fish.open = 1.0 if int(fish.tier) > k else 0.0
			fish.vel = _flow(fish.at)
			fish.at += (fish.vel as Vector2) * delta
			if absf(fish.vel.x) > 20.0:
				fish.face = signf(fish.vel.x)
		elif bool(fish.wild) and int(fish.kind) == GIANT:
			_step_giant(fish, delta)
		elif _can_swallow(fish):
			_hunt(fish, gap, far, half, fast, smell, delta)
		elif int(fish.tier) < k:
			_cruise(fish, delta)
			if rule("miknatis") and far < 260.0:
				fish.at += gap.normalized() * 95.0 * power * delta
			elif far < mine + 46.0 and not bool(fish.wild):
				fish.at -= gap.normalized() * (46.0 + 9.0 * int(fish.tier)) * delta
				fish.face = -signf(gap.x) if absf(gap.x) > 4.0 else fish.face
		else:
			_cruise(fish, delta)
		if _touch(fish, half, mine):
			return
	if rule("kavga"):
		_brawl -= delta
		if _brawl <= 0.0:
			_brawl = 1.4
			_fight()


## Yutabilecek boydaki balığın huyu.
func _hunt(fish: Dictionary, gap: Vector2, far: float, half: float, fast: bool, smell: float, delta: float) -> void:
	var tier := int(fish.tier)
	var sight := (84.0 + 1.5 * half) * smell + half
	var huy: String = DEX[int(fish.kind)].huy
	var pace := 58.0 + 11.0 * tier
	fish.awake = maxf(0.0, float(fish.awake) - delta)
	if _lured > 0.0 and far < 420.0 / _zoom:
		huy = "ac"
		sight = INF
		pace *= 1.9
	elif bool(fish.ghost) or bool(fish.mark) or _is("yagmur") or float(fish.awake) > 0.0:
		huy = "ac"
		sight = maxf(sight, 320.0)
		pace *= 1.35
	if far > sight:
		_cruise(fish, delta)
		if huy == "kapan":
			fish.open = 1.0 if fmod(float(fish.phase), 2.1) < 1.2 else 0.0
		return
	fish.phase += delta
	fish.fade = minf(1.0, float(fish.fade) + delta * 2.5)
	fish.cool = maxf(0.0, float(fish.cool) - delta)
	var chase := true
	match huy:
		"korkak":
			chase = not fast
		"uykulu":
			fish.open = 0.0
			fish.vel = (fish.vel as Vector2).lerp(Vector2(0, 5.0 * sin(float(fish.phase))), 1.0 - exp(-4.0 * delta))
			fish.at += (fish.vel as Vector2) * delta
			return
		"kapan":
			fish.open = move_toward(float(fish.open), 1.0 if fmod(float(fish.phase), 2.1) < 1.2 else 0.0, delta * 9.0)
			if absf(gap.x) > half * 0.4:
				fish.face = signf(gap.x)
			fish.vel = (fish.vel as Vector2).lerp(Vector2(float(fish.face) * 14.0, clampf(gap.y, -26.0, 26.0)), 1.0 - exp(-3.0 * delta))
			fish.at += (fish.vel as Vector2) * delta
			return
		"isin":
			if far < half + 64.0 and float(fish.cool) <= 0.0:
				fish.cool = 2.4
				fx.ring(_to(fish.at), Color("ff8fd0"), 22.0)
				fish.at = (_me.at as Vector2) + Vector2(signf(gap.x) * (half + 44.0), randf_range(-24.0, 24.0))
				fish.at.x = clampf(fish.at.x, SIDE.x + half, SIDE.y - half)
				fish.face = signf((_me.at as Vector2).x - fish.at.x)
				play("gol_isin", 0.8, 90, -4.0)
				return
	# Ağız öndedir: arkandaysan döner, önündeysen üstüne gelir.
	if absf(gap.x) > half * 0.35:
		fish.face = signf(gap.x) if chase else -signf(gap.x)
	var to_me := (_me.at as Vector2) - _mouth(fish)
	var way := to_me.normalized() if chase else -gap.normalized() * 1.5
	fish.vel = (fish.vel as Vector2).lerp(way * pace, 1.0 - exp(-3.4 * delta))
	fish.at += (fish.vel as Vector2) * delta
	fish.at.y = clampf(fish.at.y, 14.0 + half * 0.5, _limit() - half * 0.4)
	fish.open = move_toward(float(fish.open), 1.0 if chase else 0.0, delta * 5.0)


## Değme: ağza girersen yutulursun, gövdeye çarparsan sersemlersin, küçükse yersin. Yutulunca true.
func _touch(fish: Dictionary, half: float, mine: float) -> bool:
	var me: Vector2 = _me.at
	var tier := int(fish.tier)
	var k := _k()
	if tier < k:
		if me.distance_to(fish.at) < mine * 0.72 + half * 0.6 + 3.0:
			_eat(fish)
		return false
	if not _can_swallow(fish):
		return false
	if float(fish.open) > 0.45 and me.distance_to(_mouth(fish)) < _bite_size(fish):
		_gulp(fish)
		return true
	var gap: Vector2 = me - fish.at
	if float(fish.stun) <= 0.0 and Vector2(gap.x, gap.y * 1.7).length() < half * 0.7 + mine * 0.4 and _lured <= 0.0 and not _is("kesildi") and not _is("girdap"):
		var push := gap.normalized() if gap != Vector2.ZERO else Vector2.UP
		_me.vel = push * 210.0
		if DEX[int(fish.kind)].huy == "uykulu" and float(fish.awake) <= 0.0:
			fish.awake = 5.0
			fish.open = 1.0
			fish.face = signf(gap.x) if absf(gap.x) > 3.0 else fish.face
			fx.word(_to(fish.at) - Vector2(0, half * _zoom + 8.0), "UYANDI!", RetroUI.ACCENT_AMBER, 11)
			play("gol_hop", 0.8)
			_bite_wait = 0.12
		elif float(fish.cool) <= 0.0:
			fish.cool = 0.8
			fish.stun = 0.18
			fish.vel = -push * 60.0
			if _lesson >= 9:
				_line -= 0.6
			fx.word(_to(me) - Vector2(0, 12), "ağzından gir!", RetroUI.TEXT_LIGHT, 9)
			play("gol_hop", 1.3, 120, -5.0)
	return false


func _fight() -> void:
	for i in _fish.size():
		for j in range(i + 1, _fish.size()):
			var a := _fish[i]
			var b := _fish[j]
			if int(a.tier) <= _k() or int(b.tier) <= _k() or bool(a.wild) or bool(b.wild):
				continue
			if (a.at as Vector2).distance_to(b.at) < _half(a) + _half(b) + 30.0:
				var win := a if int(a.tier) > int(b.tier) or int(a.tier) == int(b.tier) and randf() < 0.5 else b
				var lose := b if is_same(win, a) else a
				win.grow = minf(1.7, float(win.grow) + 0.25 * rule_power())
				win.mark = true
				fx.burst(_to(lose.at), RetroUI.ACCENT_RED, 14, 110.0)
				fx.word(_to(lose.at), "KÜT", RetroUI.ACCENT_RED, 13)
				play("tokat", 0.9, 120, -4.0)
				_fish.erase(lose)
				return


# ---------------------------------------------------------------- yemek ve geğirmek

func _step_crumbs(delta: float) -> void:
	_crumb_wait -= delta
	var view := _view()
	if _crumb_wait <= 0.0 and _crumbs.size() < 20:
		_crumb_wait = 0.12
		var spot := Vector2(randf_range(view.position.x, view.end.x), randf_range(maxf(16.0, view.position.y), minf(view.end.y, _limit() - 8.0)))
		_crumbs.append({"at": spot, "phase": randf() * TAU, "fall": 7.0, "age": 0.0})
	var me: Vector2 = _me.at
	var grab := _half_me() * 0.75 + 7.0
	var pull := rule("miknatis")
	for i in range(_crumbs.size() - 1, -1, -1):
		var bit := _crumbs[i]
		bit.age += delta
		var at: Vector2 = bit.at
		at.y += float(bit.fall) * delta
		at.x += 5.0 * sin(clock * 1.5 + float(bit.phase)) * delta
		var gap := me - at
		if not _stack.is_empty() and (pull and gap.length() < 170.0 or gap.length() < grab + 14.0):
			at += gap.normalized() * 150.0 * delta
		bit.at = at
		if not _stack.is_empty() and gap.length() < grab:
			_crumbs.remove_at(i)
			_bag += CRUMB_WORTH * PRICE * (1.0 + up("kova"))
			_swallow_bit(at, Color("8ed454"), 0.5)
		elif not view.grow(90.0).has_point(at) or at.y > _limit() - 4.0:
			_crumbs.remove_at(i)


func _eat(fish: Dictionary, share := 1.0) -> void:
	_fish.erase(fish)
	var data := DEX[int(fish.kind)]
	var worth := float(data.worth) * PRICE * 0.4 * float(fish.grow) * (1.0 + up("kova")) * share
	_bites += 1
	_tally.eaten += 1
	if has_up("ring") and _bites % 3 == 0:
		worth *= 3.0
		fx.word(_to(fish.at) - Vector2(0, 14), "ŞAMPİYON", RetroUI.ACCENT_AMBER, 11)
		play("tokat", 1.2, 90, -4.0)
	_bag += worth
	if bool(fish.wild):
		_herd += 1
		if _herd == 14:
			shout("SÜRÜYÜ YEDİN", RetroUI.ACCENT_AMBER)
			play("gol_buyuk")
			pay(_to(_me.at), _prize(6.0), true)
			_line = _line_most()
	note(data.id, _to(fish.at))
	job("tur", _known())
	feat()
	score()
	_swallow_bit(fish.at, Color(str(data.tint)), 1.0)
	fx.burst(_to(fish.at), Color(str(data.tint)), 9, 90.0, Vector2.ZERO, 60.0)


## Ağıza giren her lokma: ses, seri, hat ve mide.
func _swallow_bit(at: Vector2, tint: Color, part: float) -> void:
	_snack_run = _snack_run + 1 if _snack_age < 1.3 else 0
	_snack_age = 0.0
	_chew = 1.0
	play("gol_ham", 0.9 + 0.05 * mini(_snack_run, 14), 28, -3.0)
	if _snack_run > 1 and _snack_run % 4 == 0:
		fx.word(_to(at), "HAM x%d" % (_snack_run + 1), tint, 10)
	if _lesson >= 9:
		_line = minf(_line_most(), _line + (0.2 if not baki("obur") else 0.6) * part)
	if _lured > 0.0:
		return
	_belly += 1
	if _belly >= _belly_most():
		_burp()


## Mide doldu: GURK. Büyükler kokuya ağzı açık koşar.
func _burp() -> void:
	_belly = 0
	_lured = 4.0
	if _lesson >= 9:
		_line = _line_most() if baki("istif") else minf(_line_most(), _line + 1.2)
	job("gurk")
	play("gol_gurk", maxf(0.6, 1.25 - 0.08 * _k()), 200)
	jolt(4.0, 0.25)
	var at := _to(_me.at)
	fx.ring(at, Color("a6f04a"), 150.0, 0.6)
	fx.ring(at, Color("a6f04a"), 90.0, 0.4)
	fx.word(at - Vector2(0, 18), "GURK!", Color("a6f04a"), 18, 1.0)
	# Kokuya gelen olmazsa bir tane yoldan geçer.
	var zone := _zone_at(_me.at.y)
	var top := TOPS[mini(zone, _depth())]
	for fish in _fish:
		if _can_swallow(fish) and (fish.at as Vector2).distance_to(_me.at) < 330.0 / _zoom:
			return
	if _lesson >= 9 or _lesson == 2:
		var tier := mini(_k() + 1, maxi(top, 2))
		var side := -1.0 if randf() < 0.5 else 1.0
		var spot: Vector2 = _me.at + Vector2(side * (300.0 / _zoom), randf_range(-40.0, 40.0))
		spot.x = clampf(spot.x, SIDE.x + 20.0, SIDE.y - 20.0)
		_spawn(GIANT if tier == 8 else _pick(tier, zone), spot)


## CTRL+A
func _select_all() -> void:
	if _boom_wait > 0.0 or _stack.is_empty():
		return
	var wide := Vector2(150, 95) * reach() * (1.6 if combo("derin") else 1.0) / _zoom
	var area := Rect2((_me.at as Vector2) - wide, wide * 2.0)
	# Seçecek küçük yoksa hak yanmaz.
	if not _fish.any(func(item: Dictionary) -> bool: return int(item.tier) < _k() and area.has_point(item.at)):
		_boom_wait = 0.4
		fx.word(_to(_me.at) - Vector2(0, 14), "yakında küçük yok", RetroUI.TEXT_DIM, 9)
		return
	_boom_wait = BOOM_WAIT / swift()
	_boom = {"area": area, "left": 0.5}
	play("patla", 1.2)
	jolt(5.0, 0.3)
	for i in range(_fish.size() - 1, -1, -1):
		var fish := _fish[i]
		if not area.has_point(fish.at):
			continue
		if int(fish.tier) < _k():
			fish.sick = 0.01
			fish.grow = float(fish.grow) * (1.0 if combo("dayak") else 0.5)
		elif combo("derin"):
			fish.awake = 4.0
			fish.open = 1.0


# ---------------------------------------------------------------- yutulmak

func _layer(fish: Dictionary) -> Dictionary:
	var data := DEX[int(fish.kind)]
	var lift := up("buyutec") + (luck() - 1.0)
	var roll := randf()
	var q := 0
	if roll < 0.02 * (1.0 + 2.0 * lift):
		q = 3
	elif roll < 0.10 * (1.0 + 1.2 * lift):
		q = 2
	elif roll < 0.42 * (1.0 + 0.5 * lift):
		q = 1
	var mult := float(fish.grow)
	if _is("yagmur"):
		mult *= 1.5
	if _is("gece") and int(data.rare) >= 2:
		mult *= 2.0
	if _turned:
		mult *= 2.0
	if bool(fish.mark):
		mult *= 3.0 if baki("hinc") else 1.5
	if bool(fish.ghost):
		mult *= 0.7
	if int(fish.kind) == _wanted:
		mult *= 3.0
		_wanted_left = minf(_wanted_left, 2.0)
		job("aranan")
		shout("ARANAN BULUNDU  x3", RetroUI.ACCENT_AMBER)
	return {"kind": int(fish.kind), "tier": int(fish.tier), "q": q, "size": snappedf(randf_range(1.0, 99.0), 0.1), "worth": float(data.worth) * PRICE * SIZE_WORTH[q] * mult * (1.0 + 0.35 * (_lake - 1)), "ghost": bool(fish.ghost), "gold": mult >= 2.0}


func _gulp(fish: Dictionary) -> void:
	_prey = fish
	_mode = GULP if _mode != REEL else REEL
	_gulp_age = 0.0
	_gulp_from = _me.at
	play("gol_yut", maxf(0.55, 1.35 - 0.1 * int(fish.tier)))
	if _mode == REEL:
		_become()


func _step_gulp(delta: float) -> void:
	_gulp_age += delta * 3.4
	_me.at = _gulp_from.lerp(_mouth(_prey), minf(1.0, _gulp_age * 1.4))
	_prey.open = 1.0 if _gulp_age < 0.55 else 0.0
	if _gulp_age >= 1.0:
		if _is("takildi"):
			_mode = STUCK
			_stuck = 6
			play("gol_takildi")
		else:
			_mode = DIVE
			_become()


## Boğazda kaldın: tıkla, ittir.
func _step_stuck(delta: float) -> void:
	_me.at = _mouth(_prey) - Vector2(float(_prey.face) * _half(_prey) * 0.3, 0)
	_me.phase += delta
	if pad.tap:
		_stuck -= 1
		play("yuzde", 1.6 - 0.12 * _stuck, 20, -5.0)
		jolt(2.5, 0.1)
		fx.burst(_to(_me.at), RetroUI.ACCENT_AMBER, 5, 90.0)
		if _stuck <= 0:
			_mode = DIVE
			_become(2.0)
			_event = {}
			shout("%100  x2", RetroUI.ACCENT_GREEN)


## Yutuldun: artık o balıksın.
func _become(bonus := 1.0) -> void:
	var fish := _prey
	var layer := _layer(fish)
	layer.worth = float(layer.worth) * bonus
	_stack.append(layer)
	_fish.erase(fish)
	_prey = {}
	var at: Vector2 = fish.at
	_me.at = at
	_me.face = fish.face
	_me.phase = 0.0
	_me.vel = Vector2(float(fish.face) * 60.0, 0)
	_bite_wait = 0.35
	_flash = 1.0
	_belly = 0
	if _lesson >= 9:
		_line = minf(_line_most(), _line + maxf(0.9, 3.7 - 0.35 * _stack.size()))
	var tint := Color(str(DEX[int(fish.kind)].tint))
	fx.ring(_to(at), tint, 30.0 + 12.0 * int(fish.tier), 0.4)
	fx.burst(_to(at), FOAM, 10 + 3 * int(fish.tier), 120.0, Vector2.ZERO, -60.0)
	fx.word(_to(at) - Vector2(0, 20.0 + _half_me() * _zoom), "%d KAT  x%.1f" % [_stack.size(), _chain(_stack.size())], RetroUI.ACCENT_AMBER, 11 + mini(8, _stack.size()), 1.1)
	jolt(1.5 + 0.7 * int(fish.tier), 0.18)
	play("gol_buyu", 0.8 + 0.09 * mini(_stack.size(), 10), 60)
	_name_card(int(fish.kind))
	note(DEX[int(fish.kind)].id, _to(at))
	job("tur", _known())
	feat()
	score()
	_after_gulp(fish)


# Tanınan ayrı dosya sayısı.
func _known() -> int:
	return DEX.filter(func(item: Dictionary) -> bool: return game.progress.dex.has("gol:" + str(item.id))).size()


## Yutuluştan sonra kurallar ve ucubeler.
func _after_gulp(fish: Dictionary) -> void:
	var at: Vector2 = _me.at
	if _mode == REEL:
		return
	if has_up("oltaci"):
		var kind := _pick(maxi(1, _k() - 1), _depth())
		_bag += float(DEX[kind].worth) * PRICE * 0.6 * (1.0 + up("kova"))
		fx.word(_to(at) + Vector2(26, -6), "ben de!", Color("7fe8ff"), 9)
		feat()
	if rule("tekrar") and not bool(fish.ghost) and _lesson >= 9 and randf() < 0.45 * rule_power():
		var copy := _spawn(int(fish.kind), at + Vector2(-float(fish.face) * (150.0 + _half_me()), randf_range(-50, 50)), int(fish.tier))
		copy.ghost = true
		copy.at.x = clampf(copy.at.x, SIDE.x + 30.0, SIDE.y - 30.0)
		play("hayalet", 1.0, 200, -4.0)
	if rule("yuvarla"):
		_me.roll = 2.0 * rule_power()
		play("top")
	if rule("bulasma"):
		var spread := 0
		for other in _fish:
			if int(other.tier) < _k() and spread < 3 + int(2.0 * rule_power()) and at.distance_to(other.at) < 240.0:
				spread += 1
				other.sick = 0.01
				fx.spores(_to(at), _to(other.at), Color("4a7bff"))
		if spread > 0:
			play("bulas")
	if combo("suru") and randf() < 0.28 and _k() + 1 <= TOPS[mini(_zone_at(at.y), _depth())]:
		var next := _spawn(_pick(_k() + 1, _zone_at(at.y)) if _k() < 7 else GIANT, at + Vector2(float(_me.face) * (HALF[_k() + 1] + 60.0), 0))
		next.face = -float(_me.face)
		next.awake = 3.0
		next.open = 1.0


func _name_card(kind: int) -> void:
	var ways := {"sakin": "uslu yüzer", "titrek": "titrer", "ziplar": "zıplaya zıplaya", "durur": "arada donar", "isinlanir": "ışınlanır", "dalga": "kıvrılır", "dalar": "aşağı hızlı", "agir": "ağır ama geçilmez"}
	_card = {"kind": kind, "left": 2.0, "how": ways.get(str(DEX[kind].way), "")}


# ---------------------------------------------------------------- dev, mide

## Dev, önüne geleni içine çeker.
func _step_giant(fish: Dictionary, delta: float) -> void:
	fish.phase += delta
	fish.fade = 1.0
	fish.at += Vector2(float(fish.face) * 74.0, 6.0 * sin(clock)) * delta
	fish.open = 1.0
	var gap := _mouth(fish) - (_me.at as Vector2)
	if gap.length() < 260.0 and signf(-gap.x) == float(fish.face):
		_me.at += gap.normalized() * 95.0 * delta
	if gap.length() < 60.0 and _bite_wait <= 0.0:
		if _k() >= 6:
			fish.wild = false
			_gulp(fish)
		else:
			_enter_belly(fish)
	elif absf((fish.at as Vector2).x - _me.at.x) > 900.0:
		fish.wild = false


func _enter_belly(fish: Dictionary) -> void:
	_mode = BELLY
	_giant = fish
	_belly_left = 7.5
	_in_at = Vector2(60, 180)
	_loot.clear()
	for i in 30:
		_loot.append({"kind": _pick(randi_range(1, TOPS[_depth()] - 1), _depth()) if i % 3 == 0 else -1, "at": Vector2(randf_range(120, 610), randf_range(60, 330)), "phase": randf() * TAU})
	shout("DEVİN MİDESİ: NE VARSA TOPLA", RetroUI.ACCENT_AMBER)
	play("gol_yut", 0.45)
	jolt(7.0, 0.5)


func _step_belly(delta: float) -> void:
	_belly_left -= delta
	var goal := pad.aim if pad.move == Vector2.ZERO else _in_at + pad.move * 120.0
	_in_at = _in_at.move_toward(goal, 330.0 * delta)
	_in_at = _in_at.clamp(Vector2(24, 40), Vector2(616, 340))
	_me.phase += delta
	for i in range(_loot.size() - 1, -1, -1):
		var item := _loot[i]
		item.at += Vector2(14.0 * sin(clock * 2.0 + float(item.phase)), 11.0 * cos(clock * 1.7 + float(item.phase))) * delta
		if _in_at.distance_to(item.at) < 27.0:
			_loot.remove_at(i)
			var kind := int(item.kind)
			if kind >= 0:
				_bag += float(DEX[kind].worth) * PRICE * 0.6 * (1.0 + up("kova"))
				note(DEX[kind].id, item.at)
				feat()
			else:
				_bag += _prize(0.35)
			fx.burst(item.at, Color("ffe04a"), 7, 90.0)
			play("gol_ham", 1.0 + 0.03 * (30 - _loot.size()), 25, -3.0)
	if _belly_left <= 0.0 or _loot.is_empty():
		if _loot.is_empty():
			pay(_in_at, _prize(5.0), true)
			shout("MİDE BOŞALDI. DEV ÇOK KIZDI", RetroUI.ACCENT_AMBER)
		_mode = DIVE
		_me.at = (_giant.at as Vector2) + Vector2(float(_giant.face) * 210.0, -20.0)
		_me.at.x = clampf(_me.at.x, SIDE.x + 30.0, SIDE.y - 30.0)
		_me.vel = Vector2(float(_giant.face) * 420.0, -60.0)
		_giant.wild = false
		_giant.stun = 2.0
		_giant = {}
		_bite_wait = 0.6
		_line = _line_most()
		_event = {}
		_event_next = randf_range(NEXT_EVENT.x, NEXT_EVENT.y)
		play("hapsu")
		jolt(8.0, 0.4)
		fx.word(_to(_me.at), "HAPŞU!", RetroUI.ACCENT_AMBER, 18)


## Olay ikramiyeleri oyuncunun gücüyle büyür.
func _prize(much: float) -> float:
	return much * PRICE * 3.0 * (1.0 + up("fiyat")) * (1.0 + 0.7 * _depth())


# ---------------------------------------------------------------- hat, çekiş

func _snap() -> void:
	_line = 0.0
	_tally.snaps += 1
	play("gol_koptu")
	jolt(6.0, 0.4)
	if has_up("binici") and not _surfed and not _stack.is_empty():
		_surfed = true
		_surf = 5.0 * (2.0 if combo("sorf") else 1.0)
		shout("HAT KOPTU. ELLE TUTUN!", Color("7fe8ff"))
		return
	if _stack.is_empty():
		_mode = IDLE
		_pause = 0.3
		fx.word(_to(_me.at), "yem gitti", RetroUI.TEXT_DIM, 10)
		return
	# Dıştaki yarısı kaçar, içtekiler Disket'e kalır.
	var lost := _stack.size() / 2
	for i in lost:
		var gone: Dictionary = _stack.pop_back()
		_escape(gone)
	shout("HAT KOPTU" if lost == 0 else "HAT KOPTU: %d BALIK KAÇTI" % lost, RetroUI.ACCENT_RED)
	_pull()


func _escape(layer: Dictionary) -> void:
	if baki("hinc"):
		var back := _spawn(int(layer.kind), (_me.at as Vector2) + Vector2(randf_range(-160, 160), randf_range(-40, 90)), int(layer.tier))
		back.mark = true
		back.wild = true


func _pull() -> void:
	_mode = REEL
	_reel_age = 0.0
	_reel_gulps = 0
	_surf = 0.0
	_event = {}
	_turned = false
	play("gol_cek")
	jolt(3.0, 0.2)
	if _lesson == 5:
		_lesson = 6


func _step_reel(delta: float) -> void:
	_reel_age += delta
	var at: Vector2 = _me.at
	var goal := _from(pad.aim).x if pad.move.x == 0.0 else at.x + pad.move.x * 200.0
	at.x = move_toward(at.x, clampf(goal, SIDE.x + 40.0, SIDE.y - 40.0), 330.0 * delta / sqrt(_zoom))
	at.y -= (330.0 + 620.0 * minf(1.0, _reel_age * 1.6)) * delta / sqrt(_zoom)
	_me.at = at
	_me.phase += delta
	_fill(delta)
	_step_crumbs(delta)
	var mine := _half_me()
	for i in range(_fish.size() - 1, -1, -1):
		if i >= _fish.size():
			continue
		var fish := _fish[i]
		_cruise(fish, delta)
		if int(fish.tier) < _k() and at.distance_to(fish.at) < mine + _half(fish) * 0.7 + 10.0:
			_eat(fish)
		elif _can_swallow(fish) and _reel_gulps < 2 and at.distance_to(fish.at) < _half(fish) * 0.7 + mine * 0.4:
			_reel_gulps += 1
			_gulp(fish)
			fx.word(_to(at) + Vector2(0, 20), "YOLDA YUTULDU", RetroUI.ACCENT_GREEN, 12, 1.0)
	if _me.at.y <= 0.0:
		_burst()


# ---------------------------------------------------------------- gökyüzü

func _burst() -> void:
	fx.burst(_to(Vector2(_me.at.x, 0)), FOAM, 46, 260.0, Vector2(0, -190))
	play("gol_firla")
	jolt(7.0, 0.35)
	_opened = 0
	_paid = 0.0
	_saved = false
	_gull = {}
	_gull_wait = randf_range(1.2, 3.0) if _stack.size() >= 4 and randf() < 0.45 else INF
	_top = _stack.size() - 1
	_haul = _stack.size()
	_tally.dives += 1
	_tally.layers += _haul
	job("kat", _haul)
	_mode = SKY
	_pause = 0.25
	if _wet:
		_stack[-1].worth = float(_stack[-1].worth) * 0.5
	if _plug:
		_mode = DRAIN
		_drain = 0.0
		note("tipa", Vector2(320, 200))
		shout("GÖLÜN TIPASI ÇIKTI", RetroUI.ACCENT_RED)
		play("gol_tipa")
		return
	_launch(Vector2(clampf(_me.at.x, 150.0, 560.0), -10.0), 235.0)


func _launch(at: Vector2, high: float) -> void:
	_air = {"at": at, "vel": Vector2(randf_range(-46.0, 46.0) * (1.0 + 0.12 * _opened), -sqrt(2.0 * _fall_rate() * high)), "turn": 0.0, "spin": randf_range(-1.6, 1.6), "wait": 0.14}


func _fall_rate() -> float:
	return GRAVITY * (0.45 if rule("yercekimsiz") else 1.0) * (0.6 if _lesson < 9 else 1.0) * (1.0 + 0.05 * mini(_opened, 10))


func _step_sky(delta: float) -> void:
	_pause = maxf(0.0, _pause - delta)
	if _top < 0:
		if _pause <= 0.0:
			_mode = IDLE
			_pause = 0.15
			_fish.clear()
		return
	var at: Vector2 = _air.at
	_air.wait = maxf(0.0, float(_air.wait) - delta)
	_air.vel.y += _fall_rate() * delta
	at += (_air.vel as Vector2) * delta
	# Balığın huyu havada da sürer.
	match str(DEX[int(_stack[_top].kind)].way):
		"isinlanir":
			if not bool(_air.get("jumped", false)) and float(_air.vel.y) > 0.0:
				_air.jumped = true
				fx.ring(_to(at), Color("ff8fd0"), 26.0)
				at.x = clampf(at.x + (150.0 if at.x < 320.0 else -150.0), 60.0, 580.0)
				play("gol_isin", 1.2, 60, -5.0)
		"titrek":
			at.x += 4.0 * sin(clock * 41.0)
		"dalga":
			at.x += 110.0 * sin(clock * 6.0) * delta
		"agir", "dalar":
			_air.vel.y += 160.0 * delta
	_air.turn += float(_air.spin) * delta
	if at.x < 40.0 or at.x > 600.0:
		_air.vel.x = -_air.vel.x
		at.x = clampf(at.x, 40.0, 600.0)
	_air.at = at
	_step_gull(delta)
	if _top < 0 or _mode != SKY:
		return
	if pad.tap:
		var aim := _from(pad.aim)
		if not _gull.is_empty() and aim.distance_to(_gull.at) < 34.0:
			_shoo()
		elif float(_air.wait) <= 0.0 and aim.distance_to(at) < _sky_half() + 14.0 * reach():
			_open_layer()
			return
	if at.y > -4.0 and _air.vel.y > 0.0:
		_splash()


## Suya ne kadar yakın: 2 son anda, 1 alçakta, 0 yüksekte.
func _brave(at: Vector2) -> int:
	var low := -at.y - _sky_half() * 0.35
	return 2 if low < 40.0 else 1 if low < 92.0 else 0


func _open_layer() -> void:
	var layer := _stack[_top]
	var at: Vector2 = _air.at
	var nerve := _brave(at)
	var mult: float = [1.0, 1.4, 2.0 + up("seri")][nerve]
	if baki("kibir"):
		if nerve == 2:
			mult *= 2.0
			_cheer = 1.4
			play("tokat", 1.4)
		else:
			fx.word(_to(Vector2(120, -60)), "öhö.", RetroUI.TEXT_DIM, 9)
	_opened += 1
	var share := _bag / maxf(1.0, _haul)
	var worth := (float(layer.worth) * mult * _chain(_haul) + share) * (1.0 + up("fiyat"))
	_paid += pay(_to(at), worth, nerve == 2 or bool(layer.gold))
	if nerve > 0:
		fx.word(_to(at) + Vector2(0, 18), "SON ANDA! x%.1f" % mult if nerve == 2 else "x1.4", RetroUI.ACCENT_GREEN if nerve == 2 else RetroUI.TEXT_LIGHT, 14 if nerve == 2 else 9, 0.9)
	var tint := Color(str(DEX[int(layer.kind)].tint))
	fx.burst(_to(at), tint, 12 + 4 * int(layer.tier), 190.0, Vector2(0, -60))
	fx.ring(_to(at), tint, 34.0 + 8.0 * int(layer.tier), 0.35)
	jolt(1.5 + 0.8 * int(layer.tier) + 1.5 * nerve, 0.16)
	play("gol_ac", 0.85 + 0.1 * _opened, 30)
	if nerve == 2:
		_tally.hot += 1
		job("son")
		play("gol_son", 1.0 + 0.05 * _opened, 30, -2.0)
	for side: float in [-1.0, 1.0]:
		_shells.append({"kind": int(layer.kind), "side": side, "at": at, "half": _sky_half(), "vel": Vector2(randf_range(-70, 70), side * 90.0 - 110.0), "turn": float(_air.turn), "spin": side * randf_range(3.0, 7.0), "left": 0.9, "face": 1.0})
	_top -= 1
	if _top < 0:
		_finish_haul(at)
		return
	_launch(at, clampf(randf_range(120.0, 200.0) + at.y * 0.35, 60.0, 200.0))
	_air.vel.x = randf_range(50.0, 105.0 + 12.0 * _opened) * (-1.0 if at.x > 320.0 else 1.0) * (1.0 if randf() < 0.75 else -1.0)


## Hepsi açıldı, en içten kanca çıktı.
func _finish_haul(at: Vector2) -> void:
	_pause = 0.75
	if _opened >= 3:
		job("temiz")
	if _opened >= 2:
		var prize := 0.2 * (2.0 if combo("toptan") else 1.0)
		var extra := _paid * prize / maxf(0.01, game.progress.unit(index) * game.progress.global_gain())
		_paid += pay(_to(at) - Vector2(0, 16), extra, true)
		fx.word(_to(at) - Vector2(0, 34), "TERTEMİZ  +%%%d" % roundi(prize * 100.0), RetroUI.ACCENT_GREEN, 16, 1.2)
		play("gol_buyuk", 0.9 + 0.04 * mini(_opened, 8))
	_best_haul = maxi(_best_haul, _haul)
	_sum = {"layers": _haul, "paid": _paid, "left": 2.6, "clean": true}


## Suya düştü: açılmayan katlar yarı fiyata gider.
func _splash() -> void:
	var at: Vector2 = _air.at
	fx.burst(_to(Vector2(at.x, 0)), FOAM, 30, 190.0, Vector2(0, -130))
	if rule("yercekimsiz") and not _saved:
		_saved = true
		_launch(Vector2(at.x, -10.0), 170.0)
		fx.word(_to(at) - Vector2(0, 20), "BOİNG", Color("7fe8ff"), 14)
		play("gol_hop", 0.7)
		return
	_tally.wet += 1
	play("gol_dalis", 0.8)
	var rest := 0.0
	for i in _top + 1:
		rest += float(_stack[i].worth) * _chain(_haul) * 0.5 + _bag / maxf(1.0, _haul) * 0.5
	if _top >= 0 and baki("hinc"):
		_escape(_stack[_top])
	_paid += pay(_to(Vector2(at.x, -14)), rest * (1.0 + up("fiyat")))
	fx.word(_to(Vector2(at.x, -30)), "ŞLOP. Islak: yarı fiyat", RetroUI.ACCENT_RED, 11, 1.0)
	_sum = {"layers": _haul, "paid": _paid, "left": 2.6, "clean": false}
	_top = -1
	_pause = 0.6


## Martı havadaki balığı kapıp gider; martıya tıkla, bıraksın.
func _step_gull(delta: float) -> void:
	if _gull.is_empty():
		_gull_wait -= delta
		if _gull_wait <= 0.0:
			_gull_wait = INF
			var side := -1.0 if randf() < 0.5 else 1.0
			_gull = {"at": Vector2(320.0 + side * 380.0, -200.0), "has": false}
			play("gol_marti")
		return
	var at: Vector2 = _gull.at
	if bool(_gull.has):
		at += Vector2(90.0 if at.x > 320.0 else -90.0, -120.0) * delta
		_air.at = at + Vector2(0, 16.0 + _sky_half() * 0.5)
		_air.vel = Vector2.ZERO
		if at.y < -340.0:
			_gull = {}
			fx.word(Vector2(320, 90), "MARTI KAPTI", RetroUI.ACCENT_RED, 14, 1.0)
			_top -= 1
			if _top >= 0:
				_launch(Vector2(320, -280), 10.0)
			else:
				_pause = 0.5
	else:
		at = at.move_toward(_air.at, 195.0 * delta)
		if at.distance_to(_air.at) < 16.0:
			_gull.has = true
			play("gol_marti", 1.3)
	if not _gull.is_empty():
		_gull.at = at


func _shoo() -> void:
	fx.burst(_to(_gull.at), Color.WHITE, 22, 170.0)
	job("marti")
	fx.word(_to(_gull.at), "GAK!", RetroUI.TEXT_LIGHT, 14)
	play("gol_marti", 0.7)
	pay(_to(_gull.at), _prize(2.5), true)
	if bool(_gull.has):
		_launch(_air.at, 60.0)
	_gull = {}


func _step_shells(delta: float) -> void:
	for i in range(_shells.size() - 1, -1, -1):
		var shell := _shells[i]
		shell.left -= delta
		shell.vel.y += 420.0 * delta
		shell.at += (shell.vel as Vector2) * delta
		shell.turn += float(shell.spin) * delta
		if float(shell.left) <= 0.0:
			_shells.remove_at(i)
	if not _sum.is_empty():
		_sum.left -= delta
		if float(_sum.left) <= 0.0:
			_sum = {}
	if not _boom.is_empty():
		_boom.left -= delta
		if float(_boom.left) <= 0.0:
			_boom = {}


## Tıpa çıktı: göl boşalır, içinde ne varsa göğe fırlar, alttan yeni göl çıkar.
func _step_drain(delta: float) -> void:
	var before := int(_drain * 7.0)
	_drain += delta
	if int(_drain * 7.0) > before and _drain < 3.6:
		var kind := _pick(randi_range(3, 7), 3)
		var at := Vector2(randf_range(120, 590), randf_range(-240, -30))
		pay(_to(at), _prize(3.0), true)
		fx.burst(_to(at), Color(str(DEX[kind].tint)), 16, 190.0)
		_shells.append({"kind": kind, "side": 0.0, "at": Vector2(at.x, 0), "half": 34.0, "vel": Vector2(randf_range(-60, 60), -330.0), "turn": 0.0, "spin": randf_range(-6, 6), "left": 1.3, "face": 1.0})
		jolt(3.0, 0.1)
		play("gol_ac", 0.8 + _drain * 0.2, 40)
	if _drain >= 4.2:
		_lake = 1 + int(game.progress.dex.get("gol:tipa", 0))
		shout("%d. GÖL: BALIKLAR DAHA PAHALI" % _lake, RetroUI.ACCENT_GREEN)
		play("gol_buyuk")
		_plug = false
		_mode = SKY
		_launch(Vector2(320, -10), 235.0)


# ---------------------------------------------------------------- olaylar

func _step_event(delta: float) -> void:
	if _lesson < 9:
		return
	if _event.is_empty():
		_event_next -= delta
		if _event_next <= 0.0 and not _stack.is_empty() and _surf <= 0.0:
			var pool: Array[Dictionary] = []
			for item in EVENTS:
				if item.id != _event_last and (item.id != "rakip" or _me.at.y < 700.0):
					pool.append(item)
			_start_event(pool.pick_random())
		return
	_event_left -= delta
	_event_tick -= delta
	var view := _view()
	match str(_event.id):
		"klasor":
			if _event_tick <= 0.0:
				_event_tick = 0.2
				var at := Vector2(randf_range(view.position.x, view.end.x), maxf(14.0, view.position.y - 10.0))
				if _k() >= 2 and randf() < 0.45:
					var fish := _spawn(_pick(randi_range(1, _k() - 1), _depth()), at)
					fish.vel = Vector2(0, 90.0)
				else:
					_crumbs.append({"at": at, "phase": randf() * TAU, "fall": randf_range(60.0, 110.0), "age": 0.0})
		"korsan":
			if _event_tick <= 0.0 and _foes.size() < 5:
				_event_tick = 1.6
				var side := -1.0 if randf() < 0.5 else 1.0
				_foes.append({"what": "korsan", "at": Vector2(view.get_center().x + side * (view.size.x * 0.5 + 30.0), _me.at.y + randf_range(-90, 90)), "vel": Vector2.ZERO, "phase": randf() * TAU, "has": false, "left": 9.0})
		"rakip":
			if _event_tick <= 0.0 and _hooks.size() < 5:
				_event_tick = 1.1
				_hooks.append({"x": _me.at.x + randf_range(-210, 210) / _zoom, "y": -20.0, "way": 1.0, "deep": _me.at.y + randf_range(20, 110)})
				play("atil", 0.8, 100, -7.0)
		"girdap":
			if _event_tick <= 0.0:
				_event_tick = 0.5
				play("gol_yuz", 0.6, 200, -6.0)
	if _event_left <= 0.0:
		_end_event()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	play("gol_olay")
	var view := _view()
	match str(what.id):
		"reklam":
			_ads.clear()
			for i in 6:
				var spot := Vector2(view.position.x + view.size.x * (0.12 + 0.15 * i), view.position.y + view.size.y * randf_range(0.2, 0.85))
				_ads.append({"at": spot, "vel": Vector2(randf_range(-16, 16), randf_range(-12, 12)), "kind": i % 3, "age": -0.12 * i})
		"girdap":
			_whirl = (_me.at as Vector2) + Vector2(randf_range(-90, 90), randf_range(-40, 60))
			_whirl.y = clampf(_whirl.y, 90.0, _limit() - 90.0)
		"goc":
			_herd = 0
			var tier := maxi(1, mini(_k() - 1, 3))
			var kind := _pick(tier, 3)
			var side := -1.0 if randf() < 0.5 else 1.0
			if _k() >= 2:
				var row := clampf(_me.at.y, 70.0, _limit() - 60.0)
				for i in 34:
					var fish := _spawn(kind, Vector2(view.get_center().x + side * (view.size.x * 0.5 + 20.0 + i * 15.0), row + 34.0 * sin(i * 0.45)))
					fish.face = -side
					fish.wild = true
					fish.vel = Vector2(-side * 60.0, 0)
			else:
				for i in 40:
					_crumbs.append({"at": Vector2(view.position.x + view.size.x * i / 40.0, _me.at.y + 40.0 * sin(i * 0.4)), "phase": 0.0, "fall": 0.0, "age": 0.0})
		"dev":
			var side := -1.0 if _me.at.x > 320.0 else 1.0
			var giant := _spawn(GIANT, Vector2(_me.at.x + side * (view.size.x * 0.5 + 190.0), clampf(_me.at.y, 120.0, _limit() - 40.0)))
			giant.face = -side
			giant.wild = true
			play("gol_dev")
			jolt(4.0, 0.8)
		"boyut":
			for fish in _fish:
				_shuffle_size(fish)
			fx.ring(_to(_me.at), Color("ff7ab0"), 260.0, 0.6)


## Boyutlar karıştı: küçük tür yutacak kadar büyür, büyük tür lokma kadar kalır.
func _shuffle_size(fish: Dictionary) -> void:
	if bool(fish.wild):
		return
	var k := _k()
	var own := int(DEX[int(fish.kind)].tier)
	fish.tier = mini(8, k + 1 + own % 2) if own <= maxi(1, k) else maxi(1, k - 1 - own % 2)
	fish.fade = 0.3


func _end_event() -> void:
	if _is("boyut"):
		for fish in _fish:
			if not bool(fish.wild):
				fish.tier = int(DEX[int(fish.kind)].tier)
	for foe in _foes:
		foe.left = minf(float(foe.left), 2.0)
	for fish in _fish:
		if int(fish.kind) != GIANT:
			fish.wild = false
	_ads.clear()
	for hook in _hooks:
		hook.way = -1.0
	_event = {}
	_event_next = randf_range(NEXT_EVENT.x, NEXT_EVENT.y)


## Göl ters döner: yukarısı aşağı.
func _step_flip(delta: float) -> void:
	if not has_up("ters") or _lesson < 9:
		_turned = false
		return
	_flip_wait -= delta
	if _flip_wait <= 0.0:
		_turned = not _turned
		_flip_wait = 7.0 if _turned else randf_range(14.0, 20.0)
		jolt(5.0, 0.35)
		play("gol_isin", 0.5)
		if _turned:
			shout("GÖL TERS DÖNDÜ  x2", Color("7fe8ff"))


## Korsanlar, reklam pencereleri, rakip kancalar, karantina robotu ve mayınlar.
func _step_foes(delta: float) -> void:
	var me: Vector2 = _me.at
	var mine := _half_me()
	var k := _k()
	var zone := _zone_at(me.y)
	_drone_wait -= delta
	if _drone_wait <= 0.0 and _lesson >= 9:
		_drone_wait = randf_range(5.0, 8.0)
		var view := _view()
		var side := -1.0 if randf() < 0.5 else 1.0
		var edge := Vector2(view.get_center().x + side * (view.size.x * 0.5 + 26.0), me.y + randf_range(-110, 110))
		if zone >= 2 and randf() < 0.5:
			_foes.append({"what": "karantina", "at": edge, "vel": Vector2.ZERO, "phase": 0.0, "has": false, "left": 8.0})
			play("cakis_uyari", 1.2, 200, -4.0)
		elif zone >= 1:
			_foes.append({"what": "mayin", "at": edge, "vel": Vector2(-side * randf_range(26, 48), randf_range(-8, 8)), "phase": randf() * TAU, "has": false, "left": 20.0})
	for i in range(_foes.size() - 1, -1, -1):
		var foe := _foes[i]
		foe.left -= delta
		foe.phase += delta
		var at: Vector2 = foe.at
		var gap := me - at
		var what: String = foe.what
		if what == "korsan":
			var goal := -gap if bool(foe.has) or float(foe.left) < 2.0 else gap
			foe.vel = (foe.vel as Vector2).lerp(goal.normalized() * (150.0 + 9.0 * k), 1.0 - exp(-3.0 * delta))
		elif what == "karantina":
			foe.vel = (foe.vel as Vector2).lerp(gap.normalized() * (124.0 + 10.0 * k), 1.0 - exp(-1.6 * delta))
		foe.at = at + (foe.vel as Vector2) * delta
		var reach_in := mine * 0.7 + 14.0
		if gap.length() < reach_in and not bool(foe.has):
			if k >= {"korsan": 4, "mayin": 5, "karantina": 7}[what] or float(_me.roll) > 0.0:
				_foes.remove_at(i)
				pay(_to(at), _prize(1.6), true)
				fx.burst(_to(at), Color("c77dff"), 18, 150.0)
				fx.word(_to(at), "ÇITIR", RetroUI.ACCENT_GREEN, 12)
				play("gol_ham", 0.7)
				continue
			_hurt_by(foe, what, gap)
			if what != "korsan":
				_foes.remove_at(i)
				continue
		if float(foe.left) <= 0.0:
			_foes.remove_at(i)
	for ad in _ads:
		ad.age += delta
		ad.at += (ad.vel as Vector2) * delta
	for i in range(_ads.size() - 1, -1, -1):
		var ad := _ads[i]
		var area := _ad_area(ad)
		if float(ad.age) < 0.2:
			continue
		if me.distance_to(Vector2(area.end.x - 9.0, area.position.y + 9.0)) < mine * 0.6 + 17.0:
			_ads.remove_at(i)
			pay(_to(ad.at), _prize(1.2), true)
			fx.burst(_to(ad.at), Color("ff8fd0"), 18, 140.0)
			play("carpi")
		elif area.grow(mine * 0.3).has_point(me):
			_me.vel *= exp(-7.0 * delta)
	_step_hooks(delta, me, mine, k)


func _hurt_by(foe: Dictionary, what: String, gap: Vector2) -> void:
	jolt(5.0, 0.25)
	_me.vel = gap.normalized() * 260.0
	match what:
		"korsan":
			foe.has = true
			_line -= 1.5
			_bag *= 0.75
			ouch(_to(foe.at), 0.0)
			fx.word(_to(foe.at), "ÇALINDI!", RetroUI.ACCENT_RED, 12)
		"mayin":
			_line -= 2.5
			ouch(_to(foe.at), 0.0)
			fx.burst(_to(foe.at), RetroUI.ACCENT_RED, 26, 190.0)
			fx.word(_to(foe.at), "VİRÜS!", RetroUI.ACCENT_RED, 12)
			play("patla", 1.3, 80, -4.0)
		"karantina":
			ouch(_to(foe.at), 0.0)
			play("gol_koptu", 1.3)
			if _stack.size() > 1:
				var gone: Dictionary = _stack.pop_back()
				_escape(gone)
				_bite_wait = 0.5
				fx.word(_to(foe.at), "KARANTİNA: BİR KAT GİTTİ", RetroUI.ACCENT_RED, 12, 1.0)
			else:
				_line -= 3.0


func _step_hooks(delta: float, me: Vector2, mine: float, k: int) -> void:
	for i in range(_hooks.size() - 1, -1, -1):
		var hook := _hooks[i]
		hook.y += float(hook.way) * (190.0 if float(hook.way) > 0.0 else 250.0) * delta
		if float(hook.way) > 0.0 and float(hook.y) > float(hook.deep):
			hook.way = -1.0
		var at := Vector2(hook.x, hook.y)
		if at.distance_to(me) < mine * 0.7 + 9.0:
			_hooks.remove_at(i)
			if k >= 4:
				pay(_to(me), _prize(2.2), true)
				fx.word(_to(me) - Vector2(0, 16), "OLTACI SUYA DÜŞTÜ", RetroUI.ACCENT_GREEN, 12, 1.0)
				play("gol_dalis", 1.2)
				_eat_bonus(at)
			else:
				_line -= 1.2
				_me.vel = Vector2(0, -330.0)
				fx.word(_to(me), "TAKILDIN", RetroUI.ACCENT_RED, 11)
				play("gol_hop")
		elif float(hook.y) < -24.0:
			_hooks.remove_at(i)


func _eat_bonus(at: Vector2) -> void:
	for i in 6:
		_crumbs.append({"at": at + Vector2.from_angle(i * TAU / 6.0) * 26.0, "phase": randf() * TAU, "fall": 10.0, "age": 0.0})


# ---------------------------------------------------------------- oynatarak öğretme

func _step_lesson(delta: float) -> void:
	if _lesson >= 9:
		_words = ""
		return
	_lesson_age += delta
	match _lesson:
		0:
			_words = "SOL TIK: KANCAYI SUYA AT"
		1:
			_words = "FAREYLE KANCAYI BALIĞIN AĞZINA GÖTÜR"
			if _stack.size() >= 1:
				_next_lesson()
		2:
			_words = "BU BALIK ARTIK SENSİN! KIRINTILARI YE, MİDEN DOLSUN"
			if _lured > 0.0:
				_next_lesson()
		3:
			_words = "GEĞİRDİN, KOKUYA DAHA BÜYÜĞÜ GELDİ. ONUN DA AĞZINA GİR"
			_lesson_fish(2)
			if _stack.size() >= 2:
				_next_lesson()
		4:
			_words = "HER BALIK AYRI YÜZER. BİR KERE DAHA YUTUL"
			_lesson_fish(3)
			if _stack.size() >= 3:
				_next_lesson()
		5:
			_words = "SOL TIK: İÇ İÇE HEPSİNİ YUKARI ÇEK"
		6:
			if _mode == SKY:
				_words = "BALIĞA TIKLA, İÇİNDEKİ ÇIKSIN. SUYA YAKIN TIKLARSAN x2"
			elif _mode == IDLE:
				_lesson = 9
				_words = ""
				game.progress.seen.append("gol_ders")
				shout("ŞİMDİ DAHA ÇOK KAT YAP", RetroUI.ACCENT_GREEN)
			else:
				_words = ""


func _next_lesson() -> void:
	_lesson += 1
	_lesson_age = 0.0
	play("gol_son")


## Derste sıradaki boy hep yakında bekler.
func _lesson_fish(tier: int) -> void:
	for fish in _fish:
		if int(fish.tier) == tier:
			fish.awake = 9.0
			return
	var side := 1.0 if _me.at.x < 320.0 else -1.0
	var fish := _spawn({2: 6, 3: 8}[tier], Vector2(_me.at.x + side * 260.0, clampf(_me.at.y, 90.0, 260.0)))
	fish.face = -side
	fish.awake = 99.0


# ---------------------------------------------------------------- robot

## Orta karar oyuncu: en yakın ağza yüzer, aralarda yer, hat azalınca çeker, havada biraz geç tıklar.
func bot(delta: float) -> void:
	pad.move = Vector2.ZERO
	_bot_wait -= delta
	match _mode:
		IDLE:
			pad.aim = Vector2(330, 260)
			if _bot_wait <= 0.0:
				pad.tap = true
				_bot_wait = 0.35
				_bot_line = randf_range(0.6, 4.2)
				_bot_low = randf_range(34.0, 130.0)
		DIVE:
			_bot_dive()
		STUCK:
			if _bot_wait <= 0.0:
				_bot_wait = 0.17
				pad.tap = true
		SKY:
			if _top >= 0 and _bot_wait <= 0.0 and not _air.is_empty():
				var at: Vector2 = _air.at
				if not _gull.is_empty() and bool(_gull.has):
					pad.aim = _to(_gull.at)
					pad.tap = true
					_bot_wait = 0.3
				elif _air.vel.y > 0.0 and -at.y < _bot_low:
					pad.aim = _to(at)
					pad.tap = true
					_bot_wait = 0.1
					# Arada bir geç kalır.
					_bot_low = randf_range(30.0, 130.0) if randf() < 0.95 else -20.0
		BELLY:
			if not _loot.is_empty():
				var best := _loot[0]
				for item in _loot:
					if _in_at.distance_to(item.at) < _in_at.distance_to(best.at):
						best = item
				pad.aim = best.at


func _bot_dive() -> void:
	var me: Vector2 = _me.at
	var target := _nearest_mouth()
	if _line < _bot_line and not _stack.is_empty() or _stack.size() >= MOST_LAYERS:
		pad.tap = _lesson >= 5
		return
	if _lesson == 5 and _lesson_age > 0.8:
		pad.tap = true
		return
	if has_up("dinamit") and _boom_wait <= 0.0:
		pad.alt = true
	var goal := me + Vector2(0, 90)
	if _k() >= TOPS[mini(_zone_at(me.y), _depth())] and target.is_empty():
		goal = Vector2(me.x, minf(_limit() - 40.0, me.y + 200.0))
		if _depth() == 3 and _k() >= 7:
			goal = PLUG
	elif not target.is_empty() and (_mouth(target).distance_to(me) < 230.0 / _zoom or _stack.is_empty()):
		goal = _mouth(target) + Vector2(float(target.face) * 6.0, 0)
	elif not _stack.is_empty():
		var near := INF
		for bit in _crumbs:
			var gap := me.distance_to(bit.at)
			if gap < near:
				near = gap
				goal = bit.at
		for fish in _fish:
			var gap := me.distance_to(fish.at) * 0.7
			if int(fish.tier) < _k() and gap < near:
				near = gap
				goal = fish.at
	# Elin titremesi.
	pad.aim = _to(goal) + Vector2(9.0 * sin(clock * 3.1), 9.0 * cos(clock * 2.3))


func trace() -> String:
	var many := maxf(1.0, _tally.dives)
	return "dalış %d  ort.kat %.1f  kopan %d  ıslak %d  sonanda %d  yenen/dalış %.1f  su %.1f sn  hava %.1f sn  | kip %d kat %d derin %.0f hat %.1f olay %s" % [_tally.dives, _tally.layers / many, _tally.snaps, _tally.wet, _tally.hot, _tally.eaten / many, _tally.under / many, _tally.air / many, _mode, _stack.size(), float(_me.at.y), _line, _event.get("id", "-")]
