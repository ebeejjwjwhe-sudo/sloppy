extends W3Kat
## KAT 10, AKORDİYON ASFALT: tekerlekli küvetle otoyoldasın. Frene basınca YOL halı gibi önünde katlanır, trafik üstünde sana doğru çekilir;
## bırakınca akordiyon açılır, dalga ufka koşar ve önüne geleni fırlatır. Az kat: araba yerinde zıplar, altından geçersin. Çok kat: hurda kamyonuna, zepline atarsın.
## Her kat altındaki yolun rengini alır (renkler, karışımlar ve yolda kalan kasisler: w3_asfalt_yol.gd). Görünüş: w3_asfalt_cizim.gd.
## Ölçüler metre. s: yol boyunca yer, x: yolun eninde -1..1, y: yükseklik. "rel" araçtan uzaklık, "geo" katlandıktan sonraki uzaklık.

const Yol := preload("res://scripts/w3/kat/w3_asfalt_yol.gd")
const Cizim := preload("res://scripts/w3/kat/w3_asfalt_cizim.gd")
const RECIPES := Yol.RECIPES
const DEMOS: Array[Dictionary] = [
	{"id": "duvar", "name": "YOL AYAĞA KALKTI"},
	{"id": "kasis", "name": "KASİSLİ TUR"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ DÖRT RENK"},
	{"id": "kay", "name": "ALTI KAYNAŞMIŞ KEMER"},
	{"id": "son0", "name": "SON: YOL RULOSU"},
	{"id": "son1", "name": "SON: TERS HALKA"},
	{"id": "son2", "name": "SON: OTOBAN HAPŞIRDI"},
]

const NAME := "AKORDİYON ASFALT"
const ICON := ["asfalt_araba", 4, 0.7, 1]
const HOW: Array[String] = [
	"BASILI TUT: yol önünde katlanır, trafik sana çekilir.",
	"BIRAK: dalga gider, arabalar uçar. Çok kat, uzak atış.",
	"Fareyle (ya da A-D) şerit değiştir.",
	"Katlanan renkler karışır. Sağ tık: korna, herkes önüne gelsin.",
]
const COUNT := "Uçan araba"
const SHOW := {
	"verb": "YOLU KATLA, ARABA FIRLAT", "pay": "Uçan her araba para verir. Çok kat, uzak atış.",
	"steps": [["tut", "Basılı tut, yol katlansın"], ["birak", "Bırak, arabalar uçsun"], ["fare", "Şerit değiştir"]],
	"time": 8.0, "warm": 15, "goal": "15 araba uçur",
}
const JOBS: Array[Dictionary] = [
	{"id": "dalga", "text": "Tek dalgada 10 araba uçur", "need": 10, "most": true, "did": "Tek dalgadaki araba", "how": [["tut", "Arabalar yığılana kadar tut"], ["birak", "Bırak"]]},
	{"id": "karisim", "text": "4 ayrı renk karışımı yap", "need": 4, "most": true, "did": "Ayrı karışım", "how": [["fare", "Boyalı şeride geç"], ["tut", "İki rengi birlikte katla"], ["birak", "Bırak, karışsınlar"]]},
	{"id": "alt", "text": "Uçanın altından 6 kez geç", "need": 6, "did": "Altından geçiş", "how": [["birak", "Tek kat bırak, araba dik uçar"], ["fare", "Altından geç, turbo gelir"]]},
	{"id": "hedef", "text": "Kamyona, zepline 5 araba at", "need": 5, "did": "Hedefi vuran", "how": [["bak", "Hedef önünde gidiyor"], ["fare", "Onunla aynı hizaya gel"], ["birak", "Arabaları üstüne uçur"]]},
	{"id": "kasis", "text": "Kasisler 10 araba uçursun", "need": 10, "did": "Kasisin uçurduğu", "how": [["birak", "Renk karıştır, yolda kasis kalır"], ["sag", "Korna çal, trafik toplansın"]]},
	{"id": "birinci", "text": "Yarışı birinci bitir", "need": 1, "sec": 90, "did": "Birincilik", "how": [["tut", "Öndeki rakibi katla"], ["birak", "Uçur, yerine geç"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "UFUK KALKTI", "text": "Yol gökyüzüne kıvrıldı, trafik tavandan yağıyor. Katla, fırlat!", "wait": "KATI BIRAK, UFUK KALKIYOR"}
const PEEK := {"sheet": "asfalt_araba", "frame": 8, "frames": 2, "line": "Beş kişiyiz, tek ehliyet var. O da Necla'nın. Necla inmiş."}

const BOARD: Array[Dictionary] = [
	{"id": "jant", "name": "ÇELİK JANT", "text": "Her araba daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "asfalt_araba", "frame": 4},
	{"id": "balata", "name": "KALIN BALATA", "text": "Yol daha çabuk katlanır.", "cost": 8.0, "grow": 1.6, "most": 6, "value": 0.16, "unit": "x", "sheet": "asfalt_kuvet", "frame": 3},
	{"id": "trafik", "name": "İŞ ÇIKIŞI", "text": "Yolda daha çok araba olur.", "cost": 10.0, "grow": 1.62, "most": 7, "value": 2.0, "unit": "+", "base": 13.0, "sheet": "asfalt_araba", "frame": 8},
	{"id": "yay", "name": "SERT YAY", "text": "Arabalar daha yükseğe uçar.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.08, "unit": "x", "sheet": "asfalt_yol", "frame": 0},
	{"id": "motor", "name": "BÜYÜK MOTOR", "text": "Küvet daha hızlı gider.", "cost": 12.0, "grow": 1.62, "most": 6, "value": 0.06, "unit": "x", "sheet": "asfalt_kuvet", "frame": 0},
	{"id": "koruk", "name": "GENİŞ KÖRÜK", "text": "Yol bir kat daha katlanır.", "cost": 24.0, "grow": 2.7, "most": 3, "value": 1.0, "unit": "+", "base": 2.0, "sheet": "asfalt_yol", "frame": 8},
	{"id": "kasis", "name": "BELEDİYE İZNİ", "text": "Yolda bir kasis daha kalabilir.", "cost": 16.0, "grow": 1.75, "most": 5, "value": 1.0, "unit": "+", "base": 2.0, "sheet": "asfalt_yol", "frame": 18},
	{"id": "prim", "name": "HAVA PRİMİ", "text": "Aynı dalgada uçan her araba öbürlerinin parasını büyütür.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 0.015, "unit": "%", "base": 0.05, "sheet": "asfalt_sey", "frame": 6},
	{"id": "usta", "name": "YOL USTASI", "text": "Renkler daha çabuk büyür.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "asfalt_yol", "frame": 14},
	{"id": "dogur", "kind": "u", "name": "ARABALAR DOĞURSUN", "text": "Düşen minibüs ve tır üç küçük araba doğurur, onlar da zıplar.", "bad": "Yavrular yarım öder.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 60.0, "value": 1.0, "unit": "+", "sheet": "asfalt_araba", "frame": 0},
	{"id": "geri", "kind": "u", "name": "ARKAYA DA FIRLASIN", "text": "Dalga geriye de gider. Geçtiğin arabalar üstünden uçup önüne düşer.", "bad": "Bazısı kafana düşer, yavaşlarsın.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 130.0, "value": 1.0, "unit": "+", "sheet": "asfalt_araba", "frame": 5},
	{"id": "kuyruk", "kind": "u", "name": "HURDA KUYRUĞU", "text": "Ezilenler arkana takılır. Sıradaki dalgada hepsi mermi olur.", "bad": "Her hurda küveti biraz yavaşlatır.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 220.0, "value": 1.0, "unit": "+", "sheet": "asfalt_sey", "frame": 8},
	{"id": "ayak", "kind": "u", "name": "AYAK KENDİ BASSIN", "text": "Beş saniyede bir ayağın kendi başına frene basıp bırakır.", "bad": "Elindeki katı da bazen o bırakır.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 340.0, "value": 1.0, "unit": "+", "sheet": "asfalt_kuvet", "frame": 4},
	{"id": "agiz", "kind": "u", "name": "ASFALT ACIKTI", "text": "Yolda ağız açılır. İçine düşen araba bir buçuk kat fazla öder.", "bad": "Doyunca hıçkırır, tuttuğun kat dağılır.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 480.0, "value": 1.6, "unit": "x", "sheet": "asfalt_araba", "frame": 22},
	{"id": "ustyol", "kind": "u", "name": "ÜST YOL", "text": "Çok yükselen araba gökteki yola konar. Dolunca hepsi birden yağar, iki kat öder.", "bad": "Yağana kadar para yok.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 640.0, "value": 1.0, "unit": "+", "sheet": "asfalt_yol", "frame": 25},
]

const DEX_OWN: Array[Dictionary] = [
	{"id": "a_0", "name": "FARE ARABA", "text": "Tekerleği ortada. Sağ tıklayınca sağa dönüyor.", "rare": 0, "sheet": "asfalt_araba", "frame": 0},
	{"id": "a_1", "name": "TOST ARABA", "text": "Hava yastığı yerine ekmek çıkıyor.", "rare": 0, "sheet": "asfalt_araba", "frame": 2},
	{"id": "a_2", "name": "TAKSİ", "text": "Uçtuğu metreleri de yazdı.", "rare": 0, "sheet": "asfalt_araba", "frame": 4},
	{"id": "a_3", "name": "KUTUDAKİ KEDİ", "text": "Araba değil. Söylemeye kimse cesaret edemedi.", "rare": 1, "sheet": "asfalt_araba", "frame": 6},
	{"id": "a_4", "name": "MİNİBÜS", "text": "Arkadan bir öğrenci uzattılar. Öğrenciyi.", "rare": 1, "sheet": "asfalt_araba", "frame": 8},
	{"id": "a_5", "name": "YÜKLENEN TIR", "text": "Yüzde doksan dokuzda duruyor. Yolun ortasında.", "rare": 2, "sheet": "asfalt_araba", "frame": 10},
	{"id": "a_6", "name": "YARIŞÇI SIFIR", "text": "Numarası sıfır, çünkü saymayı da birinci bitirdi.", "rare": 1, "sheet": "asfalt_araba", "frame": 12},
	{"id": "a_7", "name": "RADARCI", "text": "Ceza kesecekti, rüzgâr aldı.", "rare": 2, "sheet": "asfalt_araba", "frame": 14},
	{"id": "a_8", "name": "ALTIN KÜVET BOZUNTUSU", "text": "Altın değil, sarı. Ama kendine güveniyor.", "rare": 3, "sheet": "asfalt_araba", "frame": 16},
	{"id": "a_9", "name": "BALON ARABA", "text": "Muayeneden geçti. Muayene iğnesizdi.", "rare": 2, "sheet": "asfalt_araba", "frame": 18},
	{"id": "a_10", "name": "KONİ", "text": "Yolu kapatmıyor, yol onu kapatıyor.", "rare": 1, "sheet": "asfalt_araba", "frame": 20},
	{"id": "h_kamyon", "name": "HURDA KAMYONU", "text": "Çöpü yemiyor, seçiyor.", "rare": 1, "sheet": "asfalt_araba", "frame": 22},
	{"id": "h_zeplin", "name": "ZEPLİN", "text": "İçinde kaptan yok. Dışında var, tutunuyor.", "rare": 2, "sheet": "asfalt_sey", "frame": 6},
	{"id": "alttan", "name": "ALTINDAN GEÇTİN", "text": "Şoför camdan el salladı. Teker yok, el var.", "rare": 1, "sheet": "asfalt_kuvet", "frame": 0},
	{"id": "yirmi", "name": "YİRMİLİK DALGA", "text": "Hava trafik kontrol aradı, meşguldük.", "rare": 4, "sheet": "asfalt_sey", "frame": 11},
	{"id": "duvar", "name": "DUVAR OLAN YOL", "text": "Yol yoruldu, ayağa kalktı. Trafik kalkamadı.", "rare": 2, "sheet": "asfalt_yol", "frame": 25},
	{"id": "tavan", "name": "TAVANDA SEYİR", "text": "Aşağısı gökyüzü. Emniyet kemeri yukarıda.", "rare": 3, "sheet": "asfalt_kuvet", "frame": 4},
	{"id": "kupa", "name": "BİRİNCİLİK", "text": "Rakiplerin gökteydi. Sayılır.", "rare": 3, "sheet": "asfalt_sey", "frame": 11},
]
const DEX: Array[Dictionary] = DEX_OWN + Yol.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "TEKER GİBİ", "text": "Düşen araba durmaz, yuvarlanıp öndekileri devirir."},
	"buyume": {"name": "ŞİŞEN TRAFİK", "text": "Yolda kalan araba büyür, iki kata kadar çok öder."},
	"tekrar": {"name": "YANKI DALGA", "text": "Her dalganın ardından hayaleti de geçer, kalanları atar."},
	"bulasma": {"name": "ZIPLAMA HASTALIĞI", "text": "Araba düşünce yanındaki de zıplamaya başlar."},
	"kavga": {"name": "TRAFİK KAVGASI", "text": "Yan yana giden iki arabadan biri öbürünü yutar, parasını da taşır."},
	"miknatis": {"name": "ŞERİDİN ÇEKİCİ", "text": "Trafik senin şeridine kayar, uçanlar hedefe çekilir."},
	"yercekimsiz": {"name": "HAVADA TRAFİK", "text": "Arabalar geç düşer. Havada geçen her saniye fazladan öder."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "tren", "a": "kuyruk", "b": "trafik", "name": "YÜK TRENİ", "text": "Hurda kuyruğu iki kat uzar, küveti yavaşlatmaz."},
	{"id": "ikiz", "a": "geri", "b": "yay", "name": "İKİ UÇLU YAY", "text": "Geriye giden dalga da tam güçte atar."},
	{"id": "ucuz", "a": "dogur", "b": "prim", "name": "BEŞİZLER", "text": "Üç yerine beş yavru doğar."},
	{"id": "duble", "a": "kasis", "b": "usta", "name": "DUBLE YOL", "text": "Kasislerin dalgası bir kat daha güçlü olur."},
	{"id": "agir", "a": "ayak", "b": "balata", "name": "AĞIR AYAK", "text": "Kendi basan ayak yolu iki kat katlar."},
	{"id": "mide", "a": "agiz", "b": "jant", "name": "DİPSİZ ÇUKUR", "text": "Ağız iki katından fazla öder, hiç hıçkırmaz."},
	{"id": "servis", "a": "motor", "b": "bufe:tabela", "name": "PAKET SERVİS", "text": "Hurda kamyonu iki kat sık gelir."},
]

const BAKI: Dictionary = {
	"istif": {"need": "koruk", "name": "BİR KAT SENDE", "text": "Dalgadan sonra son kat elinde kalır, sıradaki dalga onunla başlar."},
	"hinc": {"need": "balata", "name": "ÇARPINCA PATLAR", "text": "Çarptığın araba kaymaz, doğrudan havalanır."},
	"uyku": {"need": "kasis", "name": "UYKUDA YOL YAPAR", "text": "Dört saniyede bir öndeki araba uykusunda zıplar."},
	"kibir": {"need": "motor", "name": "BENDEN İLERİSİ YOK", "text": "Yarışta birinciyken her araba üçte bir fazla öder."},
	"obur": {"need": "jant", "name": "ASFALT DA YERİM", "text": "Her onuncu ezileni yer, beş kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "konvoy", "name": "KAÇAK KONVOY", "text": "On dört araba tek sıra. Tek dalga hepsine yeter", "time": 13.0, "tint": "ffc93a"},
	{"id": "tir", "name": "YOLU TIKAYAN TIR", "text": "Üç sağlam dalga ister. Her vuruşta yük döker", "time": 26.0, "tint": "9f8bff"},
	{"id": "polis", "name": "RADAR VAR", "text": "Üç radarcı zikzak yapıyor. En az iki katla uçur", "time": 18.0, "tint": "6fa8ff"},
	{"id": "yagmur", "name": "ARABA YAĞIYOR", "text": "Köprü bitmiş. Düşenler sekiyor, dalgayla geri yolla", "time": 13.0, "tint": "8fe0ff"},
	{"id": "koni", "name": "YOL ÇALIŞMASI", "text": "Kırk koni. Çalışan yok. Hepsini uçur", "time": 14.0, "tint": "ff9a3c"},
	{"id": "ters", "name": "TERS ŞERİT", "text": "Herkes üstüne geliyor, uçan iki kat öder", "time": 14.0, "tint": "ff7a7a"},
	{"id": "balon", "name": "ŞİŞİRME TRAFİK", "text": "Balon arabalar geç iner, altından geçmek kolay", "time": 14.0, "tint": "ff9fd6"},
	{"id": "altin", "name": "ALTIN ARABA", "text": "Şerit değiştirip kaçıyor. İki kat yeter", "time": 18.0, "tint": "ffd95a"},
	{"id": "boya", "name": "BOYA KAMYONU", "text": "Üç şerit, üç ayrı renk. Yolu katlarken şerit değiştir, renkler karışsın", "time": 13.0, "tint": "ff8fd0"},
]

## Araçlar, asfalt_araba sırasıyla: need = havalanması için gereken kat, size = boy çarpanı.
const CARS: Array[Dictionary] = [
	{"worth": 1.0, "need": 1, "size": 0.85}, {"worth": 1.1, "need": 1, "size": 0.9}, {"worth": 1.3, "need": 1, "size": 1.0}, {"worth": 1.5, "need": 1, "size": 0.95},
	{"worth": 2.8, "need": 2, "size": 1.15}, {"worth": 5.0, "need": 3, "size": 1.4}, {"worth": 3.5, "need": 2, "size": 1.0}, {"worth": 5.0, "need": 2, "size": 1.0},
	{"worth": 16.0, "need": 2, "size": 1.0}, {"worth": 1.8, "need": 1, "size": 1.0}, {"worth": 0.4, "need": 1, "size": 0.6}, {"worth": 0.0, "need": 9, "size": 1.45},
]
const LANES: Array[float] = [-0.62, 0.0, 0.62]
const LAP := Yol.LAP
const RACE_LAPS := 2
const PATCH := 25.0
const FAR := 150.0
const MOST_CARS := 62

const PAY := 0.08
const G := 20.0
const SPEED := 24.0
## Katlanan yol: burnun ZONE metre önünde başlar; bir kat FOLD metre yolu FLAT metreye sıkıştırır.
const ZONE := 4.0
const FOLD := 10.0
const FLAT := 2.0
const FOLD_TIME := 0.5
const OVER := 1.1
## Yol, bu kadar kat birikince ayağa kalkar; sonra dinlenir.
const STAND_FIRST := 18.0
const STAND_NEXT := 55.0
const STAND_REST := 60.0
const STAND_TIME: Dictionary = {"kalk": 2.8, "duvar": 8.5, "ters": 7.5, "in": 0.7}
const STAND_FAR := 70.0
const FALL_PAY := 0.2
const LAND_PAY := 0.25

var yol := Yol.new()
var art := Cizim.new()

var s := 0.0
var x := 0.0
var v := SPEED
var y := 0.0
var vy := 0.0
## Önünde toplanan kat (1.5 = bir buçuk) ve içlerindeki renkler (-1: çıplak asfalt).
var folds := 0.0
var mats: Array[int] = []
var holding := false
var turbo := 0.0
var slow := 0.0
var cars: Array[Dictionary] = []
var waves: Array[Dictionary] = []
## Yoldaki geçici şeyler: {kind "top"/"delik"/"yagmurcu", ...}
var things: Array[Dictionary] = []
var truck: Dictionary = {}
var zep: Dictionary = {}
var giant: Dictionary = {}
var rivals: Array[Dictionary] = []
var place := 6
var laps := 0
var jelly := 0.0
var sled := 0.0
var tail: Array[int] = []
var upper: Array[Dictionary] = []
## Son gösterisi: {kind 0-2, t}
var finale: Dictionary = {}
## 0 düz, 1 ufuk göğe kalkmış (coşku). loop: TERS HALKA'nın halkası.
var curl := 0.0
var loop := 0.0
var horn := 0.0

var _race_from := 0.0
var _spent := false
var _demo_hold := false
var _over := 0.0
var _curl_to := 0.0
var _keys := false
var _spawn := 0.0
var _truck_next := 16.0
var _zep_next := 24.0
var _foot := 5.0
var _sleep := 4.0
var _hiccup := 14.0
var _rule_wait := 1.5
var _eaten := 0
var _echo: Array[Dictionary] = []
var _event := {}
var _event_left := 0.0
var _event_next := 26.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""
var _bot_want := 1
var _bot_wait := 0.0
var _bot_x := 0.0
## YOL AYAĞA KALKTI: {phase "kalk"/"duvar"/"ters"/"in", t, from: duvarın dibi, torn: koparılan renkler}. Boşsa yol yerde.
var stand: Dictionary = {}
## Yoldan kopan parçalar ve yerlerinde kalan delikler.
var slabs: Array[Dictionary] = []
var holes: Array[Dictionary] = []
## Son katlanan renkler: ayağa kalkan yol bunlardan örülür.
var own_paint: Array[int] = []
var _stack := 0.0
var _stack_need := STAND_FIRST
var _stand_rest := 0.0


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	if not yol.unpack(game.progress.asfalt):
		yol = Yol.new()
	yol.mature(self)
	_event_next *= rush()
	for i in 5:
		var car := _car(6, 45.0 + i * 24.0, LANES[i % 3])
		car.rival = i
		rivals.append(car)
	for i in _want():
		_car(_roll(), 14.0 + i * 9.0, LANES[randi() % 3])
	# İlk araba tam önünde: ilk fren boşa gitmesin.
	_car(2, 17.0, 0.0)


func _keep() -> void:
	game.progress.asfalt = yol.pack()


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


# ---------------------------------------------------------------- yol

func most_folds() -> int:
	return 2 + int(up("koruk")) + (1 if wild() else 0)


func full() -> int:
	return int(folds + 0.001)


## Katlanan yolun yuttuğu metre.
func swallowed() -> float:
	return folds * (FOLD - FLAT)


## Yoldaki uzaklık -> gözün gördüğü uzaklık.
func geo(rel: float) -> float:
	if rel <= ZONE or folds <= 0.0:
		return rel
	if rel < ZONE + folds * FOLD:
		return ZONE + (rel - ZONE) * FLAT / FOLD
	return rel - swallowed()


## O uzaklıktaki katın yüksekliği.
func ridge(rel: float) -> float:
	if folds <= 0.0 or rel <= ZONE or rel >= ZONE + folds * FOLD:
		return 0.0
	var at := (rel - ZONE) / FOLD
	var grown := clampf(folds - floorf(at), 0.0, 1.0)
	# Arkadaki kat öndekinden yüksek: hepsi basamak basamak görünür.
	return (1.0 - absf(fposmod(at, 1.0) * 2.0 - 1.0)) * (1.0 + 0.62 * floorf(at)) * grown


func lane_of(at_x: float) -> int:
	return 0 if at_x < -0.31 else 2 if at_x > 0.31 else 1


## Yolun rengi (-1 çıplak). Tur boyunca hep aynı yerde: oyuncu yolu ezberleyebilir.
func mat_at(at: float, lane: int) -> int:
	if _is("boya"):
		# Kamyon üç rengi de getirir; dördüncüsü açıksa o da karışır.
		var open := maxi(3, yol.opened())
		return (lane + int(fposmod(at, LAP) / (PATCH * 3.0))) % open
	if not stand.is_empty() and at >= float(stand.from) and stand.phase != "in":
		return stand.paint[(int(at / 12.5) + lane) % stand.paint.size()]
	var n := int(fposmod(at, LAP) / PATCH)
	var pick := (n * 5 + lane * 7 + (n / 4) * 3 + (n * lane) % 3) % 6
	if pick > 3:
		return 0 if yol.runs < 3 and lane == n % 3 else -1
	return pick if pick < yol.opened() else (pick % maxi(1, yol.opened()) if n % 2 == 0 else -1)


func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


# ---------------------------------------------------------------- araçlar

func _want() -> int:
	return 13 + int(up("trafik")) + (8 if wild() else 0) + (9 if gripping() else 0)


func _roll() -> int:
	var luck_now := randf()
	if yol.runs < 3:
		return [0, 1, 2][randi() % 3]
	if luck_now < 0.08 and yol.runs > 8:
		return 5
	if luck_now < 0.26:
		return 4
	return [0, 1, 2, 2, 3][randi() % 5]


func _car(n: int, rel: float, at_x: float) -> Dictionary:
	var facts := CARS[n]
	var car := {
		"n": n, "s": s + rel, "x": at_x, "lane": at_x, "v": randf_range(10.0, 14.0), "y": 0.0, "vy": 0.0, "vs": 0.0, "vx": 0.0, "air": false, "hop": 0, "slip": 0.0, "bowl": 0,
		"turn": 0.0, "spin": 0.0, "worth": facts.worth, "need": facts.need, "size": facts.size, "flat": 0.0, "wave": {}, "grow": 0.0, "rival": -1, "fire": false, "tar": false, "boom": false,
		"ice": 0.0, "hang": 0.0, "under": rel > 1.5, "young": false, "gone": false, "rained": false, "swap": randf_range(2.0, 6.0),
	}
	if n != 6 and (_is("ters") or on_wall()):
		car.v = -9.0
	cars.append(car)
	return car


func _strength() -> float:
	var rate := PAY * (1.0 + up("jant")) * sqrt(strength())
	if baki("kibir") and place == 1:
		rate *= 1.34
	return rate


func _value(car: Dictionary) -> float:
	return float(car.worth) * (1.0 + float(car.grow)) * (0.5 if car.young else 1.0)


## Küçük kazançlar birikir, çeyrek saniyede bir tek yazıyla ödenir: yirmi araba düşerken ekran sayıyla dolmasın.
func _earn(at: Vector2, value: float, big := false) -> void:
	_bank += value
	_bank_big = _bank_big or big
	if value >= _bank_best:
		_bank_best = value
		_bank_at = at


func _pay_out(delta: float) -> void:
	_bank_wait -= delta
	if _bank > 0.0 and _bank_wait <= 0.0:
		_bank_wait = 0.24
		pay(_bank_at, _bank, _bank_big)
		_bank = 0.0
		_bank_best = 0.0
		_bank_big = false


var _bank := 0.0
var _bank_best := 0.0
var _bank_big := false
var _bank_at := Vector2(320, 180)
var _bank_wait := 0.0
var _said: Dictionary = {}


func _spot(car: Dictionary) -> Vector2:
	return Vector2(320, 180) if quiet else art.at_car(car).clamp(Vector2(20, 40), Vector2(620, 330))


func _say(car: Dictionary, words: String, tint: Color, size := 11) -> void:
	if quiet or clock < float(_said.get(words, 0.0)):
		return
	_said[words] = clock + 0.45
	fx.word(_spot(car) - Vector2(0, 22), words, tint, size, 0.9)


func crowd(wave: Dictionary) -> float:
	return 1.0 + maxi(0, int(wave.get("hits", 1)) - 1) * (0.05 + up("prim"))


## Araba dalgaya, kasise ya da başka arabaya yakalandı.
func _launch(car: Dictionary, power: int, wave: Dictionary, skew := 0.0) -> bool:
	if car.gone or float(car.flat) > 0.0 or car.air:
		return false
	if float(car.ice) > 0.0:
		_shatter(car)
		return true
	if gripping():
		# Duvarda herkes hafif: yer çekimi yardım eder.
		power += 1
	if power < int(car.need):
		if float(car.y) <= 0.0:
			car.air = true
			car.vy = 5.0
			car.vs = float(car.v)
			car.vx = 0.0
			car.hop = 0
			car.weak = true
			_say(car, "AĞIR", RetroUI.TEXT_LIGHT, 9)
		return false
	var lift := (6.8 + 2.9 * minf(power, 6.0)) * (1.0 + up("yay")) / (1.0 + 0.22 * (int(car.need) - 1)) * randf_range(0.93, 1.07)
	var paints: Array = wave.get("paints", [0, 0, 0, 0])
	car.weak = false
	car.air = true
	car.vy = lift
	car.vs = float(car.v) + 7.5 * maxf(0.0, power - 1.0) + 12.0 * int(paints[3])
	car.vx = skew * 0.35
	car.spin = randf_range(3.0, 7.0) * (1.0 if randf() < 0.5 else -1.0) * (0.4 if power == 1 else 1.0)
	car.hop = int(paints[0]) + (2 if wave.get("zip", false) else 0)
	car.bowl = (3 if yol.evolved[1] else 1) if int(paints[1]) > 0 else 0
	car.tar = int(paints[2]) > 0
	car.fire = int(paints[3]) > 0
	car.boom = wave.get("boom", false)
	car.hang = 0.0
	car.wave = wave
	car.under = float(car.s) - s > 1.5
	if power == 1:
		# Tek kat dümdüz yukarı atar: altından geçilsin.
		car.vy = lift * 1.3
		car.vs = float(car.v) * 0.25
	wave.hits = int(wave.get("hits", 0)) + 1
	if gripping():
		car.vy = randf_range(3.5, 6.0) if on_wall() else 2.0
		car.vs = 2.0 + 4.0 * minf(power, 5.0) if on_wall() else v * 0.6
		car.hop = 0
		car.bowl = 0
	else:
		_guide(car, power, bool(wave.get("sling", false)))
	if int(car.rival) >= 0:
		# Uçurduğun rakip arkada kalır, yerini alırsın.
		car.vs = minf(float(car.vs), v * 0.35)
	job("dalga", float(wave.hits))
	if wave.hits == 20:
		note("yirmi", _spot(car))
	if wave.get("bump", false):
		job("kasis")
	feat()
	note("a_%d" % int(car.n), _spot(car))
	if not quiet:
		fx.burst(_spot(car), Color("d8c8e8"), 6, 120.0)
		play("firlat", 0.9 + 0.05 * mini(12, int(wave.hits)), 40)
	if car.fire and yol.evolved[3]:
		for other in cars:
			if not is_same(other, car) and not other.air and absf(float(other.s) - float(car.s)) < 7.0 and int(other.need) <= power:
				_launch(other, power, {"paints": [0, 0, 0, 0], "hits": wave.hits}, skew)
				break
	return true


## Uçan arabayı yakındaki hedefe doğru iter: atış isabet etsin, oyuncu yönü ve gücü seçsin.
func _guide(car: Dictionary, power: int, sure: bool) -> void:
	var pull := 1.6 if rule("miknatis") else 1.0
	if car.fire:
		pull += 0.6
	if not zep.is_empty() and (power >= 3 or sure):
		var up_time := float(car.vy) / G * 0.8
		var miss := float(zep.s) + float(zep.v) * up_time - (float(car.s) + float(car.vs) * up_time)
		if sure or absf(miss) < 24.0 * pull:
			car.vs += miss / up_time
			car.vx = (float(zep.x) - float(car.x)) / up_time
			car.vy = maxf(float(car.vy), sqrt(2.0 * G * 8.6))
			return
	if not truck.is_empty() and (power >= 2 or sure):
		var time := 2.0 * float(car.vy) / _pull_down(car)
		var miss := float(truck.s) + float(truck.v) * time - (float(car.s) + float(car.vs) * time)
		if sure or absf(miss) < 20.0 * pull:
			car.vs += miss / time
			car.vx = (float(truck.x) - float(car.x)) / time


func _pull_down(car: Dictionary) -> float:
	return G * (0.55 if rule("yercekimsiz") else 1.0) * (0.4 if int(car.n) == 9 else 1.0)


## Arabanın sonu: parasını verir, ezilir.
func _crush(car: Dictionary, times := 1.0, quietly := false) -> void:
	if car.gone or float(car.flat) > 0.0:
		return
	var wave: Dictionary = car.wave
	var worth := _value(car) * times * crowd(wave) * _strength()
	if rule("yercekimsiz"):
		worth *= 1.0 + 0.25 * float(car.hang)
	if wave.get("bump", false):
		worth *= 0.6
	worth *= float(wave.get("share", 1.0))
	if car.tar:
		worth *= 2.0 if yol.evolved[2] else 1.4
	if _is("ters"):
		worth *= 2.0
	if has_up("agiz") and randf() < 0.5:
		worth *= 2.4 if combo("mide") else 1.6
		_say(car, "HAP", Color("ff8fa8"))
	_eaten += 1
	if baki("obur") and _eaten % 10 == 0:
		worth *= 5.0
		_say(car, "YEDİ", RetroUI.ACCENT_AMBER)
	_earn(_spot(car), worth, times >= 2.0)
	score("araba")
	car.flat = 1.0
	car.air = false
	car.y = 0.0
	car.turn = 0.0
	if not quiet and not quietly:
		fx.burst(_spot(car), Yol.TINT[randi() % 4], 10, 170.0)
		play("tokat", randf_range(0.8, 1.2), 60)
	if has_up("kuyruk") and tail.size() < (12 if combo("tren") else 6) and int(car.rival) < 0:
		tail.append(int(car.n))
	if has_up("dogur") and int(car.n) in [4, 5] and not car.young and cars.size() < MOST_CARS:
		for i in 5 if combo("ucuz") else 3:
			var pup := _car(randi() % 4, float(car.s) - s + randf_range(-2.0, 5.0), clampf(float(car.x) + randf_range(-0.5, 0.5), -0.8, 0.8))
			pup.young = true
			pup.size = float(pup.size) * 0.6
			_launch(pup, 1, wave)
	if rule("bulasma"):
		var near := _nearest_to(car, 12.0)
		if not near.is_empty():
			_launch(near, int(near.need), {"paints": [0, 0, 0, 0], "hits": int(wave.get("hits", 0))})


func _nearest_to(car: Dictionary, reach_m: float) -> Dictionary:
	var best := {}
	var gap := reach_m
	for other in cars:
		if is_same(other, car) or other.air or other.gone or float(other.flat) > 0.0:
			continue
		var far := absf(float(other.s) - float(car.s))
		if far < gap:
			gap = far
			best = other
	return best


func _shatter(car: Dictionary) -> void:
	car.ice = 0.0
	if not quiet:
		fx.burst(_spot(car), Yol.TINT[1], 18, 240.0)
		play("don_biter", randf_range(1.0, 1.4), 40)
	_crush(car, 2.0, true)


## Uçan araba yere geldi: zıplar, kayar, birinin üstüne düşer ya da ezilir.
func _land(car: Dictionary) -> void:
	car.y = 0.0
	if car.get("weak", false):
		car.air = false
		car.turn = 0.0
		return
	var hit := 0
	for other in cars:
		if hit < 2 and not is_same(other, car) and not other.air and not other.gone and float(other.flat) <= 0.0 and absf(float(other.s) - float(car.s)) < 4.5 and absf(float(other.x) - float(car.x)) < 0.42:
			hit += 1
			if _launch(other, int(other.need), {"paints": [0, 0, 0, 0], "hits": int(car.wave.get("hits", 0)), "bump": car.wave.get("bump", false), "share": car.wave.get("share", 1.0)}):
				_say(other, "ZİNCİR", RetroUI.ACCENT_AMBER)
	if not giant.is_empty() and absf(float(giant.s) - float(car.s)) < 9.0 and float(giant.sore) <= 0.0:
		_hurt_giant()
	if int(car.hop) > 0:
		car.hop = int(car.hop) - 1
		car.vy = maxf(7.0, float(car.vy) * (-1.1 if yol.evolved[0] else -0.78))
		car.under = float(car.s) - s > 1.5
		_earn(_spot(car), _value(car) * _strength() * (0.8 if yol.evolved[0] else 0.4) * crowd(car.wave))
		play("top", randf_range(1.0, 1.5), 50)
		return
	if int(car.bowl) > 0 or rule("yuvarla"):
		car.air = false
		car.slip = 1.6
		car.v = maxf(float(car.vs), v + 10.0)
		car.turn = 0.0
		if int(car.bowl) == 0:
			car.bowl = 1
		return
	_crush(car)


func _step_cars(delta: float) -> void:
	var nose := s
	var i := cars.size()
	while i > 0:
		i -= 1
		if i >= cars.size():
			continue
		var car := cars[i]
		var rel := float(car.s) - nose
		if float(car.flat) > 0.0:
			car.flat = float(car.flat) - delta
			car.s = float(car.s) + 4.0 * delta
			if float(car.flat) <= 0.0:
				if int(car.rival) >= 0:
					car.s = nose - randf_range(22.0, 48.0)
					car.wave = {}
				else:
					car.gone = true
		elif car.air:
			_fly(car, delta)
		else:
			_drive(car, rel, delta)
		if car.gone or (int(car.rival) < 0 and (rel < -46.0 or rel > FAR + 60.0)):
			cars.remove_at(i)


func _fly(car: Dictionary, delta: float) -> void:
	if gripping() and not car.get("weak", false):
		_fall(car, delta)
		return
	car.vy = float(car.vy) - _pull_down(car) * delta
	car.y = float(car.y) + float(car.vy) * delta
	car.s = float(car.s) + float(car.vs) * delta
	car.x = clampf(float(car.x) + float(car.vx) * delta, -0.95, 0.95)
	car.turn = float(car.turn) + float(car.spin) * delta
	car.hang = float(car.hang) + delta
	var rel := float(car.s) - s
	if car.tar:
		var wave: Dictionary = car.wave
		var mid: Vector2 = wave.get("mid", Vector2(car.s, car.x))
		wave.mid = mid.lerp(Vector2(car.s, car.x), 0.12)
		car.s = lerpf(float(car.s), mid.x, minf(1.0, delta * 2.4))
		car.x = lerpf(float(car.x), mid.y, minf(1.0, delta * 2.4))
	# Altından geçiş: yalnız yol araban olur, para ve kısa turbo.
	if car.under and geo(rel) < 1.0:
		car.under = false
		if float(car.y) > 1.2 and absf(float(car.x) - x) < 0.5 and not car.get("weak", false):
			job("alt")
			note("alttan", _spot(car))
			turbo = maxf(turbo, 0.7)
			_earn(_spot(car), _value(car) * _strength() * 1.2 * crowd(car.wave))
			_say(car, "ALTINDAN!", Color("8ff0ff"), 13)
			play("ray_bin", 1.3)
	if not zep.is_empty() and float(car.y) > 5.5 and absf(float(zep.s) - float(car.s)) < 6.0 and absf(float(zep.x) - float(car.x)) < 0.6:
		job("hedef")
		note("h_zeplin", _spot(car))
		zep.hurt = 0.3
		zep.hp = int(zep.hp) - 1
		_say(car, "ZEPLİNE", Color("ffc07a"), 13)
		_crush(car, 3.5)
		if int(zep.hp) <= 0:
			_burst_zep()
		return
	if car.boom and float(car.vy) < 0.0:
		var three := {"n": car.n}
		if not quiet:
			for tint in Yol.TINT:
				fx.burst(_spot(car), tint, 9, 260.0)
			fx.ring(_spot(car), Yol.TINT[int(three.n) % 4], 46.0, 0.35)
			play("patla", randf_range(1.2, 1.6), 60)
		_crush(car, 1.9 if car.wave.get("strong", false) else 1.6, true)
		return
	if has_up("ustyol") and float(car.y) > 8.5 and not car.rained and upper.size() < 14 and int(car.rival) < 0:
		upper.append({"n": car.n, "x": car.x, "worth": car.worth, "wave": car.wave})
		car.gone = true
		play("yapis", 1.3, 80)
		return
	if float(car.y) <= 0.0 and float(car.vy) < 0.0:
		if not truck.is_empty() and absf(float(truck.s) - float(car.s)) < 6.5 and absf(float(truck.x) - float(car.x)) < 0.5 and not car.get("weak", false):
			job("hedef")
			note("h_kamyon", _spot(car))
			truck.gulp = 0.35
			truck.ate = int(truck.ate) + 1
			_say(car, "YUTTU", Color("9be36b"), 13)
			play("gol_yut", randf_range(1.0, 1.3), 80)
			_crush(car, 3.0, true)
			car.gone = int(car.rival) < 0
			return
		_land(car)


func _drive(car: Dictionary, rel: float, delta: float) -> void:
	if float(car.ice) > 0.0:
		car.ice = float(car.ice) - delta
		if absf(geo(rel)) < 2.0 and absf(float(car.x) - x) < 0.45:
			_shatter(car)
		return
	var go := float(car.v)
	if int(car.rival) >= 0:
		go = 27.0 if rel < -4.0 else 23.0 if rel < 55.0 else 15.0
		go += 1.6 * sin(clock * 0.7 + int(car.rival) * 2.0)
		if asks("birinci"):
			go -= 3.0
		# Yanından geçerken yol verir, üst üste binmez.
		if absf(rel) < 11.0 and rel < 4.0 and lane_of(x) == lane_of(float(car.lane)):
			car.lane = LANES[(lane_of(x) + 1 + int(car.rival) % 2) % 3]
			car.swap = 2.0
		if rel < 2.0:
			car.x = move_toward(float(car.x), float(car.lane), 1.6 * delta)
	if float(car.slip) > 0.0:
		car.slip = float(car.slip) - delta
		car.turn = sin(clock * 30.0 + float(car.s)) * 0.25
		for other in cars:
			if not is_same(other, car) and not other.air and float(other.flat) <= 0.0 and float(other.slip) <= 0.0 and absf(float(other.s) - float(car.s)) < 2.6 and absf(float(other.x) - float(car.x)) < 0.4:
				if _launch(other, int(other.need), car.wave):
					car.bowl = int(car.bowl) - 1
					_say(other, "STRAYK", Color("8fe8ff"))
					play("nakavt", 1.3, 90)
					if int(car.bowl) <= 0:
						car.slip = 0.0
					break
		if float(car.slip) <= 0.0:
			car.turn = 0.0
			_crush(car)
			return
	car.s = float(car.s) + go * delta
	car.swap = float(car.swap) - delta
	if float(car.swap) <= 0.0:
		car.swap = randf_range(3.0, 7.0)
		car.lane = LANES[clampi(lane_of(float(car.x)) + [-1, 1][randi() % 2], 0, 2)]
	if int(car.n) == 8 or int(car.n) == 7:
		if rel < 34.0 and absf(float(car.x) - x) < 0.35 and float(car.swap) > 0.7:
			car.lane = LANES[(lane_of(x) + 1 + randi() % 2) % 3]
			car.swap = 0.7
		car.s = float(car.s) + (v * 0.55 - go * 0.4) * delta
	if sled > 0.0 or rule("miknatis"):
		car.lane = LANES[lane_of(x)]
	car.x = move_toward(float(car.x), float(car.lane) + sin(clock * 1.7 + float(car.worth) * 9.0) * 0.04, (1.6 if sled > 0.0 else 0.55) * delta)
	if rule("buyume"):
		car.grow = minf(1.0, float(car.grow) + 0.09 * delta)
	if jelly > 0.0 and rel > 4.0 and rel < 100.0 and randf() < delta * 1.1:
		_launch(car, maxi(1, int(car.need) if finale.is_empty() and randf() < 0.4 else 1), jelly_wave)
		return
	# Çarpışma: ceza yok, araba kayıp öndekileri devirir.
	if v > float(car.v) and absf(geo(rel) - 1.4) < 1.5 and absf(float(car.x) - x) < 0.36 and y < 1.2 and float(car.slip) <= 0.0:
		_bump_into(car)


var jelly_wave := {"paints": [0, 0, 0, 0], "hits": 0}


func _bump_into(car: Dictionary) -> void:
	if gripping():
		# Yağan trafik küvetten seker, para vermez: duvarda parayı katlamak getirir.
		car.lane = LANES[(lane_of(float(car.x)) + 1 + randi() % 2) % 3]
		car.x = move_toward(float(car.x), float(car.lane), 0.3)
		car.v = v + 4.0
		car.air = true
		car.weak = true
		car.vy = 6.0
		car.vs = v + 6.0
		car.vx = 0.0
		car.hop = 0
		v *= 0.85
		_say(car, "PARDON", RetroUI.TEXT_LIGHT, 10)
		play("tokat", 1.3, 80)
		return
	if turbo > 0.0 and _rocket > 0.0 or baki("hinc"):
		_launch(car, maxi(2, int(car.need)), {"paints": [0, 0, 0, 0], "hits": 0}, (float(car.x) - x) * 3.0)
		jolt(2.0, 0.1)
		return
	if int(car.need) >= 2:
		v *= 0.45
		slow = 0.35
		car.lane = LANES[(lane_of(float(car.x)) + 1) % 3]
		car.s = float(car.s) + 3.0
		jolt(3.0, 0.15)
		play("vur", 0.9, 120)
		return
	v *= 0.8
	car.slip = 1.1
	car.v = v + 15.0
	car.bowl = 1
	car.wave = {"paints": [0, 0, 0, 0], "hits": 0}
	jolt(1.5, 0.1)
	play("tokat", 0.8, 80)


var _rocket := 0.0


func _refill(delta: float) -> void:
	_spawn -= delta
	if _spawn > 0.0 or cars.size() >= MOST_CARS:
		return
	var ahead := cars.filter(func(car: Dictionary) -> bool: return float(car.s) > s and int(car.rival) < 0 and not car.air and float(car.flat) <= 0.0).size()
	if ahead < _want():
		_spawn = 0.12
		var car := _car(_roll(), randf_range(60.0, 120.0) if gripping() else randf_range(95.0, FAR), LANES[randi() % 3])
		if _is("balon"):
			car.n = 9
			car.need = 1
			car.worth = CARS[9].worth
			car.size = CARS[9].size


# ---------------------------------------------------------------- dalga

## Akordiyon açıldı.
func _release(power: int, colors: Array[int], own := true) -> void:
	var wave := {"s": s + ZONE, "from": s, "power": power, "paints": [0, 0, 0, 0], "hits": 0, "skew": clampf(_bend_now, -1.6, 1.6), "reach": 34.0 + 22.0 * power, "back": false}
	for m in colors:
		if m >= 0:
			wave.paints[m] += 1
	if own:
		_stack += power
		for m in colors:
			if m >= 0:
				own_paint.append(m)
		while own_paint.size() > 6:
			own_paint.pop_front()
		var rows := yol.mix(self, colors)
		for i in rows.size():
			_effect(rows[i], wave, i)
		if not rows.is_empty():
			var best: Dictionary = rows[-1]
			for row in rows:
				if row.fused:
					best = row
			var bump := yol.leave(s + ZONE + 8.0, best, 2 + int(up("kasis")))
			bump.fresh = 1.0
			for row in rows:
				job_kind("karisim", int(row.kind))
		_keep()
		if not tail.is_empty():
			for n in tail:
				var shot := _car(n, randf_range(5.0, 12.0), clampf(x + randf_range(-0.3, 0.3), -0.8, 0.8))
				shot.young = true
				shot.need = 1
				_launch(shot, power + 1, wave, float(wave.skew))
			tail.clear()
		if not giant.is_empty() and power >= 2 and float(giant.s) - s < wave.reach:
			_hurt_giant()
	waves.append(wave)
	if own and gripping():
		_tear(colors)
	if has_up("geri"):
		var back := wave.duplicate()
		back.back = true
		back.s = s
		if not combo("ikiz"):
			back.power = maxi(1, power - 1)
		back.reach = 45.0
		# Arkada her zaman korna çalan birileri vardır.
		for i in 2 + power:
			if cars.size() < MOST_CARS:
				_car(randi() % 4, randf_range(-30.0, -4.0), LANES[i % 3])
		waves.append(back)
	if rule("tekrar") and own:
		_echo.append({"left": 0.55, "power": maxi(1, power - 1)})
	if not quiet:
		jolt(1.0 + power, 0.12 + 0.04 * power)
		play("pit", 0.8, 30)
		play("ray_bin", 1.2 - 0.12 * power, 60)
		art.flash = 1.0


func asked(name_id: String) -> void:
	match name_id:
		"hedef":
			_truck_next = minf(_truck_next, 1.5)
		"birinci":
			_race_from = s
			_line_up()


## Karışımın işi. fused: aynı şeyin büyüğü; last: son gösteri.
func _effect(row: Dictionary, wave: Dictionary, nth := 0) -> void:
	var strong: bool = row.fused
	var k := 1.7 if strong else 1.0
	if strong:
		wave.strong = true
	var entry := Yol.entry_of(row.kind, strong)
	var tint: Color = Yol.tints(row.kind)[0]
	if not quiet:
		fx.word(Vector2(320, 128 + 22 * nth), Yol.name_of(entry) + ("!" if strong else ""), tint.lightened(0.25), 20 if strong else 15, 1.2)
		play("karisim" if strong else "sihir", 1.2, 200)
	match int(row.kind):
		0:
			jelly = maxf(jelly, 3.2 * k)
			jelly_wave = {"paints": [1, 0, 0, 0], "hits": 0, "bump": wave.get("bump", false)}
		1:
			wave.sling = true
			wave.reach = float(wave.reach) + 20.0 * k
		2:
			wave.boom = true
			wave.reach = float(wave.reach) + 20.0 * (k - 1.0)
		3:
			var frozen := 0
			for car in cars:
				var rel := float(car.s) - s
				if rel > 8.0 and rel < 90.0 * k and not car.air and float(car.flat) <= 0.0 and frozen < int(9 * k) and int(car.rival) < 0:
					car.ice = 6.0
					frozen += 1
			play("don", 1.1)
		4:
			sled = maxf(sled, 4.0 * k)
		5:
			for i in 3 + (2 if strong else 0):
				things.append({"kind": "delik", "s": s + 26.0 + 17.0 * i, "x": LANES[(lane_of(x) + i) % 3], "wait": 0.35 + 0.35 * i, "left": 1.5 + 0.35 * i, "wave": {"paints": [0, 0, 0, 0], "hits": 0, "bump": wave.get("bump", false)}, "power": 4 if strong else 3})
		6:
			wave.zip = true
		7:
			for car in cars:
				var rel := float(car.s) - s
				if rel > 6.0 and rel < 90.0 and not car.air and float(car.flat) <= 0.0 and int(car.need) <= 2 and int(car.rival) < 0 and randf() < 0.55:
					car.slip = randf_range(1.0, 2.0)
					car.v = float(car.v) + 16.0
					car.bowl = 3 if yol.evolved[1] else 2
					car.wave = {"paints": [0, 1, 0, 0], "hits": 0, "bump": wave.get("bump", false)}
		8:
			things.append({"kind": "top", "s": s + 8.0, "x": x, "left": 4.5, "ate": [], "wave": {"paints": [0, 0, 1, 0], "hits": 0, "bump": wave.get("bump", false)}})
		9:
			turbo = maxf(turbo, 2.4)
			_rocket = maxf(_rocket, 2.4)
	if int(row.last) >= 0:
		finale = {"kind": int(row.last), "t": 0.0, "beat": 0.0}
		shout(Yol.name_of("son_%d" % (24 + int(row.last))), RetroUI.ACCENT_AMBER)
		play("buyuk", 0.9)
		jolt(5.0, 0.5)


func _step_waves(delta: float) -> void:
	for i in range(waves.size() - 1, -1, -1):
		var wave := waves[i]
		var before := float(wave.s)
		wave.s = before + (-90.0 if wave.back else 92.0) * delta
		for car in cars.duplicate():
			var at := float(car.s)
			if (at < before and at >= float(wave.s) and at < s - 1.0) if wave.back else (at >= before - 0.5 and at < float(wave.s)):
				if car.air or int(car.rival) >= 0 and wave.back:
					continue
				var fade := 1 if absf(at - float(wave.from)) > float(wave.reach) * 0.75 else 0
				if _launch(car, maxi(1, int(wave.power) - fade), wave, float(wave.skew)) and wave.back:
					car.vs = v + randf_range(12.0, 22.0)
					car.vy = maxf(float(car.vy), 15.0)
					car.x = clampf(float(car.x), -0.8, 0.8)
					if randf() < 0.12:
						slow = 0.5
						_say(car, "KAFAMA DÜŞTÜ", RetroUI.ACCENT_RED)
		if absf(float(wave.s) - float(wave.from)) > float(wave.reach):
			waves.remove_at(i)


## Yolda kalan kasisler: üstünden geçince kendi dalgalarını atar, küveti de zıplatır.
func _cross_bumps(before: float) -> void:
	for bump in yol.bumps:
		bump.fresh = move_toward(float(bump.get("fresh", 0.0)), 0.0, 0.02)
		var next := before + fposmod(float(bump.at) - before, LAP)
		if next > s or s - before <= 0.0:
			continue
		var power := int(bump.lv) + (1 if bump.fused else 0) + (1 if combo("duble") else 0)
		var colors: Array = [int(bump.kind) - 6, int(bump.kind) - 6] if int(bump.kind) >= 6 else Yol.PAIRS[int(bump.kind)]
		var wave := {"s": s + 1.0, "from": s, "power": power, "paints": [0, 0, 0, 0], "hits": 0, "skew": 0.0, "reach": 30.0 + 16.0 * power, "back": false, "bump": true}
		for m: int in colors:
			wave.paints[m] += 1
		if bump.fused or randf() < 0.5:
			_effect({"kind": bump.kind, "fused": bump.fused, "last": -1}, wave)
		waves.append(wave)
		vy = 5.0 + 1.2 * int(bump.lv)
		y = maxf(y, 0.05)
		play("zipla", 0.9)
		jolt(1.5, 0.1)


# ---------------------------------------------------------------- hedefler ve şeyler

func _burst_zep() -> void:
	_earn(Vector2(320, 80), 22.0 * _strength(), true)
	if not quiet:
		fx.burst(Vector2(320, 90), Color("ffa04a"), 40, 300.0)
		play("patla", 0.8)
		jolt(4.0, 0.25)
	zep = {}


func _hurt_giant() -> void:
	giant.sore = 0.5
	giant.hp = int(giant.hp) - 1
	jolt(4.0, 0.2)
	play("nakavt", 0.8)
	for i in 5:
		var box_car := _car(randi() % 4, float(giant.s) - s + randf_range(-6.0, 8.0), randf_range(-0.8, 0.8))
		_launch(box_car, 2, {"paints": [1, 0, 0, 0], "hits": i})
	if int(giant.hp) <= 0:
		_earn(Vector2(320, 150), 40.0 * _strength(), true)
		note("a_5", Vector2(320, 150))
		if not quiet:
			shout("TIR DEVRİLDİ", Color("cbbcff"))
			fx.burst(Vector2(320, 150), Color("9f8bff"), 50, 320.0)
			play("cokus")
		giant = {}


func _step_things(delta: float) -> void:
	for i in range(things.size() - 1, -1, -1):
		var item := things[i]
		item.left = float(item.left) - delta
		match str(item.kind):
			"top":
				item.s = float(item.s) + (v + 13.0) * delta
				var prey := _nearest_to({"s": float(item.s) + 6.0}, 30.0)
				if not prey.is_empty():
					item.x = move_toward(float(item.x), float(prey.x), 1.5 * delta)
				for car in cars:
					if not car.air and float(car.flat) <= 0.0 and int(car.rival) < 0 and absf(float(car.s) - float(item.s)) < 3.0 and absf(float(car.x) - float(item.x)) < 0.5:
						item.ate.append(car.n)
						item.wave.hits += 1
						car.wave = item.wave
						car.tar = true
						_crush(car, 1.2, true)
						car.gone = true
						feat()
						if item.wave.bump:
							job("kasis")
						play("yapis", randf_range(0.9, 1.3), 60)
			"delik":
				item.wait = float(item.wait) - delta
				if float(item.wait) <= 0.0 and not item.get("done", false):
					item.done = true
					play("patla", 1.0, 60)
					jolt(2.5, 0.15)
					for car in cars.duplicate():
						if absf(float(car.s) - float(item.s)) < 11.0:
							_launch(car, int(item.power), item.wave, 0.0)
		if float(item.left) <= 0.0:
			if item.kind == "top" and not quiet:
				var at := art.spot(geo(float(item.s) - s), float(item.x), 1.0)
				fx.burst(at, Yol.TINT[2], 30, 260.0)
				play("patla", 0.9)
			things.remove_at(i)


func _step_targets(delta: float) -> void:
	if not stand.is_empty():
		return
	_truck_next -= delta * (2.0 if combo("servis") else 1.0) * push("hedef")
	if truck.is_empty() and _truck_next <= 0.0 and yol.runs >= 3:
		truck = {"s": s + 110.0, "x": 0.0, "v": 21.0, "left": 20.0, "gulp": 0.0, "ate": 0}
	elif not truck.is_empty():
		truck.left = float(truck.left) - delta
		truck.gulp = maxf(0.0, float(truck.gulp) - delta)
		var want := s + 42.0 + 14.0 * sin(clock * 0.5)
		truck.v = lerpf(float(truck.v), v + clampf(want - float(truck.s), -14.0, 14.0) * 0.8, minf(1.0, delta * 2.0)) if float(truck.left) > 0.0 else 44.0
		truck.s = float(truck.s) + float(truck.v) * delta
		truck.x = sin(clock * 0.45) * 0.62
		if float(truck.s) - s > 170.0 and float(truck.left) <= 0.0:
			truck = {}
			_truck_next = 11.0
	_zep_next -= delta * push("hedef")
	if zep.is_empty() and _zep_next <= 0.0 and most_folds() >= 3:
		zep = {"s": s + 130.0, "x": 0.0, "v": 20.0, "hp": 5, "left": 20.0, "hurt": 0.0}
	elif not zep.is_empty():
		zep.left = float(zep.left) - delta
		zep.hurt = maxf(0.0, float(zep.hurt) - delta)
		zep.v = lerpf(float(zep.v), v + clampf(s + 58.0 - float(zep.s), -14.0, 14.0) * 0.8, minf(1.0, delta * 2.0)) if float(zep.left) > 0.0 else 44.0
		zep.s = float(zep.s) + float(zep.v) * delta
		zep.x = sin(clock * 0.31 + 1.0) * 0.8
		if float(zep.left) <= 0.0 and float(zep.s) - s > 170.0:
			zep = {}
	if zep.is_empty() and _zep_next <= 0.0:
		_zep_next = 18.0
	if not giant.is_empty():
		giant.sore = maxf(0.0, float(giant.sore) - delta)
		giant.s = lerpf(float(giant.s), s + 40.0 + swallowed(), minf(1.0, delta * 1.5)) + v * delta
		giant.left = float(giant.left) - delta
		if float(giant.left) <= 0.0:
			giant = {}


func _step_show(delta: float) -> void:
	if finale.is_empty():
		loop = move_toward(loop, 0.0, delta * 1.4)
		return
	finale.t = float(finale.t) + delta
	finale.beat = float(finale.beat) - delta
	var t := float(finale.t)
	var wave: Dictionary = finale.get_or_add("wave", {"paints": [0, 0, 0, 0], "hits": 0})
	match int(finale.kind):
		0:
			var front := s + lerpf(FAR, 7.0, clampf(t / 2.4, 0.0, 1.0))
			finale.front = front
			for car in cars:
				if float(car.s) >= front and int(car.rival) < 0 and float(car.flat) <= 0.0:
					wave.hits += 1
					car.wave = wave
					_crush(car, 2.2, true)
					feat()
			if float(finale.beat) <= 0.0 and t < 2.2:
				finale.beat = 0.1
				_car(_roll(), randf_range(12.0, 60.0), LANES[randi() % 3])
				play("gulle", 0.7 + t * 0.2, 90)
				jolt(2.0, 0.1)
			if t >= 2.6:
				finale = {}
		1:
			loop = move_toward(loop, 1.0 if t < 3.4 else 0.0, delta * 1.6)
			if float(finale.beat) <= 0.0 and t > 0.5 and t < 3.6:
				finale.beat = 0.1
				_drop(randf_range(8.0, 55.0), wave, 2)
				play("top", randf_range(0.8, 1.4), 60)
			if t >= 4.2:
				finale = {}
		2:
			if t > 0.7 and not finale.has("done"):
				finale.done = true
				for i in 18:
					_car(_roll(), randf_range(8.0, 70.0), randf_range(-0.8, 0.8))
				wave.paints[0] = 1
				for car in cars.duplicate():
					if float(car.s) > s + 3.0 and float(car.s) < s + 100.0:
						if int(car.rival) < 0:
							car.worth = float(car.worth) * 1.6
						_launch(car, 5, wave, randf_range(-1.0, 1.0))
				jolt(8.0, 0.5)
				play("patla", 0.6)
				play("gol_gurk", 1.2)
			if t >= 1.6:
				finale = {}


## Gökten düşen araba.
func _drop(rel: float, wave: Dictionary, hops: int) -> Dictionary:
	if cars.size() >= MOST_CARS:
		return {}
	var car := _car(_roll(), rel, randf_range(-0.75, 0.75))
	car.air = true
	car.y = randf_range(13.0, 17.0)
	car.vy = -2.0
	car.vs = v * 0.75
	car.rained = true
	car.hop = hops
	car.wave = wave
	car.weak = false
	car.spin = randf_range(-5.0, 5.0)
	wave.hits = int(wave.hits) + 1
	feat()
	return car


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_steer(delta)
	_brake(delta)
	var want := SPEED * (1.0 + up("motor")) * minf(1.4, swift())
	if not combo("tren"):
		want *= 1.0 - 0.03 * tail.size()
	want *= 0.42 if holding else 1.6 if turbo > 0.0 else 1.0
	if slow > 0.0:
		want *= 0.5
	v = move_toward(v, want, (46.0 if holding else 30.0) * delta)
	turbo = maxf(0.0, turbo - delta)
	_rocket = maxf(0.0, _rocket - delta)
	slow = maxf(0.0, slow - delta)
	jelly = maxf(0.0, jelly - delta)
	sled = maxf(0.0, sled - delta)
	horn = maxf(0.0, horn - delta)
	var before := s
	s += v * delta
	if y > 0.0 or vy > 0.0:
		vy -= G * delta
		y = maxf(0.0, y + vy * delta)
		if y <= 0.0:
			vy = 0.0
	_cross_bumps(before)
	_step_waves(delta)
	_step_cars(delta)
	_refill(delta)
	_step_things(delta)
	_step_targets(delta)
	_step_show(delta)
	_step_stand(delta)
	_step_race()
	_step_extras(delta)
	_step_event(delta)
	_pay_out(delta)
	curl = move_toward(curl, _curl_to, delta * 0.35)
	if not quiet:
		art.tick(delta)


var _bend_now := 0.0


func _steer(delta: float) -> void:
	if absf(pad.move.x) > 0.1:
		_keys = true
	elif pad.aim.distance_to(_last_aim) > 3.0:
		_keys = false
	_last_aim = pad.aim
	var want := clampf(x + pad.move.x * 0.5, -0.85, 0.85) if _keys else clampf((pad.aim.x - 320.0) / 215.0, -0.85, 0.85)
	var old := x
	x = lerpf(x, want, minf(1.0, delta * (5.0 if holding else 8.0)))
	_bend_now = lerpf(_bend_now, (x - old) / maxf(delta, 0.001), minf(1.0, delta * 9.0))
	if pad.alt and horn <= 0.0:
		horn = 6.0
		play("duduk", 1.2)
		for car in cars:
			var rel := float(car.s) - s
			if rel > 5.0 and rel < 100.0 and not car.air:
				car.lane = LANES[lane_of(x)]
				car.swap = 5.0
				if not quiet and rel < 60.0:
					_say(car, "!", RetroUI.ACCENT_AMBER, 14)


var _last_aim := Vector2(320, 180)


func _brake(delta: float) -> void:
	var press := pad.fire or pad.jump
	if _demo_hold:
		if press:
			_demo_hold = false
		else:
			return
	if not press:
		_spent = false
	if press and not _spent:
		holding = true
		var before := full()
		var most := most_folds()
		folds = minf(float(most), folds + delta / FOLD_TIME * (1.0 + up("balata")) * minf(1.5, swift()))
		if full() > before:
			mats.append(mat_at(s + ZONE + 5.0, lane_of(x)))
			play("bant", 0.8 + 0.15 * full(), 30)
			jolt(1.0, 0.08)
		if full() >= most:
			_over += delta
			if _over > OVER and not wild():
				# Fazla geren kaçırır: dalga bir kat zayıf çıkar.
				_spent = true
				_let_go(true)
				if not quiet:
					fx.word(Vector2(320, 210), "YOL ELDEN KAÇTI", RetroUI.ACCENT_RED, 13, 1.0)
		return
	if holding:
		_let_go(false)
	elif folds > 0.0 and not (baki("istif") and folds <= 1.0):
		folds = maxf(1.0 if baki("istif") else 0.0, folds - delta * 14.0)
	elif baki("istif") and not mats.is_empty() and folds <= 1.0:
		folds = 1.0


func _let_go(slipped: bool) -> void:
	holding = false
	_over = 0.0
	var power := full()
	var colors := mats.duplicate()
	mats.clear()
	if power < 1:
		return
	if baki("istif") and not colors.is_empty():
		mats.append(colors[-1])
	if wild():
		power += 1
	_release(maxi(1, power - 1) if slipped else power, colors)


func _step_race() -> void:
	var before := place
	place = 1 + rivals.filter(func(car: Dictionary) -> bool: return float(car.s) > s and float(car.flat) <= 0.0 and not car.air).size()
	if place < before:
		art.cheer = 1.0
	var run := s - _race_from
	laps = int(run / LAP)
	if run < race_length():
		return
	_race_from = s
	_earn(Vector2(320, 150), (26.0 if place == 1 else 9.0 / place) * _strength(), place == 1)
	if place == 1:
		job("birinci")
		note("kupa", Vector2(320, 150))
		play("top", 0.8)
	shout("%d. BİTİRDİN" % place, RetroUI.ACCENT_AMBER if place == 1 else RetroUI.TEXT_LIGHT)
	_line_up()


## Yarış işi yarım turdur ve bitiş kapısı yolda durur: kaybeden hemen yeniden dener.
func race_length() -> float:
	return LAP * (0.5 if asks("birinci") else float(RACE_LAPS))


## Bitişe kalan metre.
func race_left() -> float:
	return maxf(0.0, _race_from + race_length() - s)


## Beş rakip önüne dizilir.
func _line_up() -> void:
	for i in rivals.size():
		var car := rivals[i]
		car.s = s + 40.0 + 22.0 * i
		car.flat = 0.0
		car.air = false
		car.y = 0.0


## Kendi kendine olanlar: ucubeler, formlar, yapıştırma kuralları.
func _step_extras(delta: float) -> void:
	for i in range(_echo.size() - 1, -1, -1):
		_echo[i].left -= delta
		if _echo[i].left <= 0.0:
			var bare: Array[int] = []
			_release(_echo[i].power, bare, false)
			_echo.remove_at(i)
	if has_up("ayak"):
		_foot -= delta
		if _foot <= 0.0:
			_foot = 5.0
			if holding:
				_spent = true
				_let_go(false)
			else:
				var colors: Array[int] = []
				for i in 2 if combo("agir") else 1:
					colors.append(mat_at(s + ZONE + 5.0 + i * FOLD, lane_of(x)))
				_release(colors.size(), colors)
	if baki("uyku"):
		_sleep -= delta
		if _sleep <= 0.0:
			_sleep = 4.0
			var near := _nearest_to({"s": s + 25.0}, 22.0)
			if not near.is_empty():
				_launch(near, int(near.need), {"paints": [1, 0, 0, 0], "hits": 0})
	if has_up("agiz") and not combo("mide"):
		_hiccup -= delta
		if _hiccup <= 0.0:
			_hiccup = 14.0
			play("gol_gurk", 0.9)
			jolt(3.0, 0.2)
			if holding:
				_spent = true
				_let_go(true)
	if has_up("ustyol") and (upper.size() >= 8 or not upper.is_empty() and fmod(clock, 9.0) < delta):
		for item in upper:
			var car := _drop(randf_range(10.0, 60.0), item.wave, 1)
			if not car.is_empty():
				car.n = item.n
				car.worth = float(item.worth) * 2.0
		upper.clear()
		play("gulle", 1.2)
	if rule("kavga"):
		_rule_wait -= delta
		if _rule_wait <= 0.0:
			_rule_wait = 1.2
			for car in cars:
				if car.air or int(car.rival) >= 0 or float(car.flat) > 0.0 or float(car.s) < s + 5.0:
					continue
				var foe := _nearest_to(car, 9.0)
				if foe.is_empty() or int(foe.rival) >= 0:
					continue
				car.worth = minf(40.0, (float(car.worth) + float(foe.worth)) * 1.25)
				car.size = minf(1.8, float(car.size) + 0.15)
				foe.gone = true
				_say(car, "YUTTU", RetroUI.ACCENT_RED, 9)
				break


# ---------------------------------------------------------------- yol ayağa kalktı

## Araba duvarda ya da tavanda: yer çekimi yola değil, yolun dışına çeker.
func gripping() -> bool:
	return not stand.is_empty() and stand.phase in ["duvar", "ters"]


func on_wall() -> bool:
	return not stand.is_empty() and stand.phase == "duvar"


## Yolun ufku ne kadar kalkmış (0-1): gösterge yerine yolun kendisi haber verir.
func stand_near() -> float:
	return clampf(_stack / _stack_need, 0.0, 1.0) if stand.is_empty() and _stand_rest <= 0.0 else 0.0


func _stand_start() -> void:
	# Duvar oyuncunun renklerinden örülür; tek renk kaldıysa açılmış ötekiler aralara girer.
	var paint := own_paint.duplicate()
	for m in yol.opened():
		if m not in paint:
			paint.insert((m * 2 + 1) % (paint.size() + 1), m)
	stand = {"phase": "kalk", "t": 0.0, "from": s + STAND_FAR, "torn": [], "paint": paint}
	_stack = 0.0
	_stack_need = STAND_NEXT
	truck = {}
	zep = {}
	shout("YOL AYAĞA KALKTI", Color("ffd95a"))
	play("ray_bin", 0.6)
	jolt(4.0, 0.7)


func _step_stand(delta: float) -> void:
	if stand.is_empty():
		_stand_rest = maxf(0.0, _stand_rest - delta)
		if _stand_rest <= 0.0 and _stack >= _stack_need and own_paint.size() >= 2 and not holding and not wild() and _event.is_empty() and finale.is_empty() and giant.is_empty() and curl < 0.02 and yol.runs >= 6:
			_stand_start()
		return
	stand.t = float(stand.t) + delta
	var done: bool = float(stand.t) >= float(STAND_TIME[stand.phase])
	if stand.phase == "kalk":
		stand.from = s + STAND_FAR * maxf(0.0, 1.0 - float(stand.t) / float(STAND_TIME.kalk))
	elif not finale.is_empty() and stand.phase != "in":
		# Son gösteri düz yol ister.
		done = true
		stand.phase = "ters"
	_step_slabs(delta)
	if not done:
		return
	stand.t = 0.0
	match str(stand.phase):
		"kalk":
			stand.phase = "duvar"
			note("duvar", Vector2(320, 180))
			play("bant", 0.5)
			jolt(3.0, 0.3)
			for car in cars:
				if int(car.rival) < 0 and not car.air:
					car.v = randf_range(-12.0, -6.0)
		"duvar":
			stand.phase = "ters"
			note("tavan", Vector2(320, 180))
			shout("ŞİMDİ DE TAVAN", Color("8ff0ff"))
			play("sihir", 0.6)
			for car in cars:
				if int(car.rival) < 0 and not car.air:
					car.v = randf_range(8.0, 13.0)
		"ters":
			stand.phase = "in"
			play("firlat", 0.6)
		"in":
			_stand_end()


## Yol yere oturur: çarpma dalgası koparılan renklerle gider, havada kalan her şey yağar.
func _stand_end() -> void:
	var torn: Array = stand.torn
	stand = {}
	slabs.clear()
	holes.clear()
	_stand_rest = STAND_REST
	_event_next = maxf(_event_next, 6.0)
	for car in cars:
		if car.air and not car.get("weak", false):
			car.vy = minf(float(car.vy), 0.0)
			car.y = minf(float(car.y), 12.0)
			car.wave.share = LAND_PAY
		elif float(car.v) < 0.0 and int(car.rival) < 0:
			car.v = randf_range(10.0, 14.0)
	vy = 6.0
	y = maxf(y, 0.05)
	var colors: Array[int] = []
	colors.assign(torn.slice(-2))
	if not wild():
		_release(3, colors, false)
		for wave in waves:
			wave.share = LAND_PAY
		play("cokus", 1.1)
		jolt(6.0, 0.4)


## Katlanan kısım renkleriyle birlikte yoldan kopar.
func _tear(colors: Array[int]) -> void:
	for i in colors.size():
		var m := maxi(0, colors[i])
		stand.torn.append(m)
		var paints := [0, 0, 0, 0]
		paints[m] = 1
		slabs.append({"m": m, "s": s + ZONE + 5.0 + i * 5.0, "x": clampf(x, -0.5, 0.5), "y": 0.4 + 0.3 * i, "vs": v + 20.0 + 7.0 * i, "vy": 2.5, "vx": 0.0, "turn": 0.0, "spin": randf_range(2.0, 4.0), "size": 1.0, "hop": 1, "age": 0.0, "wave": {"paints": paints, "hits": 0}})
	holes.append({"from": s + ZONE, "to": s + ZONE + minf(18.0, 9.0 * colors.size())})
	play("cokus", 1.5, 200)


## Parçalar trafiği süpürür. Pembe seker, buz ikiye bölünür, zift çeker, turbo durmadan gider.
func _step_slabs(delta: float) -> void:
	for i in range(holes.size() - 1, -1, -1):
		var hole := holes[i]
		if s >= float(hole.from) - 1.0 and y <= 0.0 and not hole.get("done", false):
			# Küvet deliği kendi atlar.
			hole.done = true
			vy = minf(9.0, G * (float(hole.to) - s + 2.0) / (2.0 * maxf(v, 12.0)))
			y = 0.05
			play("zipla", 1.1)
		if s > float(hole.to) + 4.0:
			holes.remove_at(i)
	for i in range(slabs.size() - 1, -1, -1):
		var slab := slabs[i]
		var m := int(slab.m)
		slab.age = float(slab.age) + delta
		slab.turn = float(slab.turn) + float(slab.spin) * delta
		var rel := float(slab.s) - s
		var over := false
		if on_wall():
			if m != 3:
				slab.vs = float(slab.vs) - 30.0 * delta
			slab.y = minf(3.0, float(slab.y) + float(slab.vy) * delta)
			if m == 0 and rel < 5.0 and float(slab.vs) < 0.0 and int(slab.hop) > 0:
				slab.hop = 0
				slab.vs = v + 28.0
				play("zipla", 1.3)
			over = rel < -6.0 or rel > 120.0
		else:
			if m != 3 or float(slab.age) > 0.9:
				slab.vy = float(slab.vy) + G * delta
			slab.vs = lerpf(float(slab.vs), v + 4.0, minf(1.0, delta * 1.5))
			slab.y = float(slab.y) + float(slab.vy) * delta
			if m == 0 and float(slab.y) > 10.0 and int(slab.hop) > 0:
				slab.hop = 0
				slab.vy = -21.0
				play("zipla", 1.3)
			slab.y = maxf(0.3, float(slab.y))
			over = float(slab.y) > 24.0
		slab.s = float(slab.s) + float(slab.vs) * delta
		slab.x = clampf(float(slab.x) + float(slab.vx) * delta, -0.8, 0.8)
		if m == 1 and float(slab.age) > 0.45 and int(slab.hop) > 0:
			slab.hop = 0
			slab.size = 0.7
			slab.vx = 0.9
			var twin := slab.duplicate(true)
			twin.vx = -0.9
			twin.wave = slab.wave
			slabs.append(twin)
			play("don_biter", 1.2, 60)
		if float(slab.y) < 4.0:
			for car in cars:
				if car.air or car.gone or float(car.flat) > 0.0 or int(car.rival) >= 0:
					continue
				var gap := absf(float(car.s) - float(slab.s))
				if m == 2 and gap < 16.0:
					car.x = move_toward(float(car.x), float(slab.x), 1.8 * delta)
				if gap < 4.5 and absf(float(car.x) - float(slab.x)) < 0.5 * float(slab.size) + 0.1:
					_launch(car, 3, slab.wave)
		if over:
			if not quiet and not on_wall():
				fx.burst(art.spot(maxf(4.0, geo(rel)), float(slab.x), 22.0).clamp(Vector2(20, 60), Vector2(620, 335)), Yol.TINT[m], 16, 200.0)
				play("patla", 1.4, 90)
				jolt(1.5, 0.1)
			slabs.remove_at(i)


## Duvardan kopan üstümüzden aşağı yağar, tavandan kopan gökyüzüne düşer. Para gözden kaybolunca gelir.
func _fall(car: Dictionary, delta: float) -> void:
	if on_wall():
		car.vs = float(car.vs) - 26.0 * delta
		car.vy = move_toward(float(car.vy), 0.8, 7.0 * delta)
		car.y = minf(3.4, float(car.y) + float(car.vy) * delta)
	else:
		car.vy = float(car.vy) + G * delta
		car.y = float(car.y) + float(car.vy) * delta
	car.s = float(car.s) + float(car.vs) * delta
	car.x = clampf(float(car.x) + float(car.vx) * delta, -0.95, 0.95)
	car.turn = float(car.turn) + float(car.spin) * delta
	car.hang = float(car.hang) + delta
	var rel := float(car.s) - s
	if car.under and rel < 1.0:
		car.under = false
		if absf(float(car.x) - x) < 0.5 and float(car.y) > 1.2:
			job("alt")
			note("alttan", _spot(car))
			turbo = maxf(turbo, 0.7)
			_say(car, "ALTINDAN!", Color("8ff0ff"), 13)
			play("ray_bin", 1.3)
	if rel < -6.0 or float(car.y) > 24.0:
		_crush(car, FALL_PAY, true)
		play("tokat", randf_range(0.7, 1.0), 60)
		car.gone = int(car.rival) < 0


func _step_event(delta: float) -> void:
	if _event.is_empty():
		if not stand.is_empty():
			return
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and yol.runs >= 4:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last and (what != "boya" or yol.opened() >= 3)))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _is("yagmur") and _event_tick <= 0.0:
		_event_tick = 0.28
		_drop(randf_range(8.0, 60.0), {"paints": [1, 0, 0, 0], "hits": 0}, 2)
	if _event_left <= 0.0 or (_event.id == "tir" and giant.is_empty() and not wild()):
		if _is("ters"):
			for car in cars:
				if float(car.v) < 0.0:
					car.v = 12.0
		_event = {}
		_also = ""
		_event_next = randf_range(17.0, 24.0) * rush()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"konvoy":
			for i in 14:
				_car([0, 1, 2, 3][i % 4], 30.0 + i * 4.6, LANES[lane_of(x)]).swap = 14.0
		"tir":
			giant = {"s": s + 80.0, "hp": 3, "sore": 0.0, "left": float(what.time)}
		"polis":
			for i in 3:
				_car(7, 45.0 + i * 16.0, LANES[i])
			play("duduk", 0.8)
		"koni":
			for i in 40:
				if cars.size() < MOST_CARS + 20:
					var cone := _car(10, 24.0 + (i / 4) * 9.0, -0.75 + 0.5 * (i % 4))
					cone.v = 0.0
					cone.swap = 99.0
		"ters":
			for car in cars:
				if int(car.rival) < 0 and float(car.s) > s + 30.0:
					car.v = -9.0
		"balon":
			for car in cars:
				if int(car.rival) < 0 and float(car.s) > s + 25.0 and not car.air:
					car.n = 9
					car.need = 1
					car.worth = CARS[9].worth
					car.size = CARS[9].size
		"altin":
			_car(8, 42.0, LANES[randi() % 3]).v = 20.0


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["konvoy", "yagmur"], ["koni", "balon"], ["ters", "polis"], ["altin", "yagmur"], ["tir", "konvoy"], ["yagmur", "koni"]]


func wild_start() -> void:
	if not stand.is_empty():
		_stand_end()
	_curl_to = 0.3
	play("bant", 0.5)


func wild_beat(n: int) -> void:
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	_also = ""
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	_curl_to = minf(1.0, 0.42 + 0.14 * n)
	if n >= 5:
		finale = {"kind": 2, "t": 0.0, "beat": 0.0}
	play("bant", 0.7 - 0.05 * n)
	jolt(2.0 + n, 0.3)


func wild_step(delta: float) -> void:
	_curl_rain -= delta
	if _curl_rain <= 0.0:
		_curl_rain = 0.4
		_drop(randf_range(8.0, 50.0), {"paints": [1, 0, 0, 0], "hits": 0}, 1)


var _curl_rain := 0.0


func wild_end() -> void:
	_curl_to = 0.0
	_also = ""
	_event = {}
	_event_next = 20.0
	giant = {}


func wild_skip() -> void:
	if not stand.is_empty():
		_stand_end()
	finale = {}
	_demo_hold = false
	yol.runs = maxi(yol.runs, 14)


func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim, Vector2(320, 300) if quiet else art.me()])


# ---------------------------------------------------------------- robot

## Orta karar sürücü: kalabalık şeride geçer, aklındaki kat sayısına kadar tutar, önü doluysa bırakır.
func bot(delta: float) -> void:
	_bot_wait -= delta
	if _bot_wait <= 0.0:
		_bot_wait = randf_range(0.5, 0.9)
		var best := -1.0
		for lane in 3:
			var here := 0.0
			for car in cars:
				var rel := float(car.s) - s
				if rel > 8.0 and rel < 75.0 and not car.air and lane_of(float(car.x)) == lane:
					here += float(car.worth) + (6.0 if int(car.rival) >= 0 and asks("birinci") else 0.0)
			if mat_at(s + 14.0, lane) >= 0:
				here += 2.5
			if here + randf() * 2.0 > best:
				best = here
				_bot_x = LANES[lane]
		if randf() < 0.12 and horn <= 0.0:
			pad.alt = true
	pad.aim.x = move_toward(pad.aim.x, 320.0 + _bot_x * 215.0, 420.0 * delta)
	pad.aim.y = 200.0
	if holding:
		if _demo_hold:
			pad.fire = true
			return
		pad.fire = full() < _bot_want
		if not pad.fire:
			_bot_rest = randf_range(0.35, 0.8)
		return
	_bot_rest -= delta
	if _bot_rest <= 0.0:
		_bot_want = randi_range(1, most_folds())
		pad.fire = cars.any(func(car: Dictionary) -> bool: return not car.air and float(car.s) > s + 6.0 and float(car.s) < s + 60.0)


var _bot_rest := 0.6


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	yol.xp.assign([16, 16, 16, 16])
	yol.bumps.clear()
	folds = 0.0
	mats.clear()
	match what:
		"duvar":
			own_paint.assign([0, 1, 2, 3, 0, 2])
			_event = {}
			giant = {}
			_stand_start()
		"kasis":
			for i in 6:
				yol.leave(s + 60.0 + i * 70.0, {"kind": i, "fused": false}, 7)
		"kay":
			for i in 6:
				yol.leave(s + 50.0 + i * 80.0, {"kind": i, "fused": true}, 7)
				note(Yol.entry_of(i, true))
		"evrim":
			yol.xp.assign([60, 60, 60, 60])
			for i in 4:
				game.progress.boards["asfalt:" + Yol.NEED[i]] = maxi(1, lv(Yol.NEED[i]))
			yol.mature(self)
		_:
			# Son: önündeki iki kat hazır, bir bırakış yeter.
			var kind := int(what.right(1))
			yol.glue.fill(2)
			yol.ready.fill(false)
			yol.ready[5 - kind] = true
			game.progress.boards["asfalt:koruk"] = maxi(1, lv("koruk"))
			mats.assign(Yol.PAIRS[kind])
			folds = 2.0
			holding = true
			_demo_hold = true
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return "yol %.0f  araç %d  hız %.0f  sıra %d  renk %s  kasis %d  toplam %.1f" % [s, cars.size(), v, place, str(yol.xp), yol.bumps.size(), gained]


func _draw() -> void:
	art.draw()
