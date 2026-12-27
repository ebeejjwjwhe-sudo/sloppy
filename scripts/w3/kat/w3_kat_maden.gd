extends "res://scripts/w3/kat/w3_maden_cizim.gd"
## DEV MADENİ: uyuyan devin içinde dişçi matkabıyla yüz. Izgara, yürüme, can ve eve dönme yok.
## Tek kural: KENDİ İZİNİ KAPAT, çevrelediğin koca parça kopup gelir, içindeki her şey senindir. Dev uyanınca hapşırır, dışarı uçarsın; satış kendiliğinden olur.
## Zemin: w3_maden_zemin.gd. Görünüş ve ekranda duran durum: w3_maden_cizim.gd. Burada kurallar var.

const NAME := "DEV MADENİ"
const ICON := ["maden_matkap", 0, 1.0, 4]
const HOW: Array[String] = [
	"Matkap fareyi izler, etin içinde yüzer. Hiç durmaz.",
	"KENDİ İZİNE DEĞ: çevirdiğin parça kopar, içindeki her şey senin.",
	"SOL TIK turbo. SAĞ TIK kola atar, patladığı yer kesilir.",
	"Dev uyanana kadar kes. Hapşırınca dışarı uçarsın.",
]
const COUNT := "Kesip çıkarılan diş"
const JOBS: Array[Dictionary] = [
	{"id": "onluk", "text": "Tek halkada 10 şey kes", "need": 10},
	{"id": "yirmi", "text": "Tek halkada 20 şey kes", "need": 1},
	{"id": "tek", "text": "Dev eşyayı tek parça kes", "need": 3},
	{"id": "kola", "text": "Kolayı kolayla patlat", "need": 5},
	{"id": "seri", "text": "Kesim serisini 8 yap", "need": 8, "most": true},
	{"id": "canli", "text": "Halkayla canlı yakala", "need": 16},
	{"id": "derin", "text": "3. kata in", "need": 3, "most": true},
]
const WILD := {"name": "DEVİN KARNI COŞTU", "text": "Uyanmaz, turbo bitmez. Kes kes çıkar.", "wait": "DAL, DEVİN KARNI GURULDUYOR"}
const PEEK := {"sheet": "maden_yaratik", "frame": 0, "frames": 1, "line": "Şşşt! Altımızda bir dev uyuyor. Dişini çalıyoruz, gelsene."}
const BOARD: Array[Dictionary] = [
	{"id": "matkap", "name": "MATKAP GÜCÜ", "text": "Daha hızlı döner, sert katmanı da yarar. Alt katlar bunsuz çok ağır gider.", "cost": 4.0, "grow": 1.75, "most": 10, "value": 0.5, "unit": "x", "sheet": "maden_matkap", "frame": 0},
	{"id": "bagaj", "name": "UZUN İZ", "text": "İzin daha geç kapanır: daha BÜYÜK parça kesersin.", "cost": 5.0, "grow": 1.6, "most": 12, "value": 75.0, "unit": "+", "base": 380.0, "sheet": "maden_esya", "frame": 22},
	{"id": "pil", "name": "NİNNİ KASETİ", "text": "Dev daha uzun uyur. Kaset sarınca bitiyor, sarma.", "cost": 7.0, "grow": 1.7, "most": 10, "value": 4.0, "unit": "sn", "base": 35.0, "sheet": "maden_dis", "frame": 10},
	{"id": "oran", "name": "SERİ KESİM", "text": "Arka arkaya kestikçe artan çarpan daha hızlı büyür.", "cost": 9.0, "grow": 1.8, "most": 8, "value": 0.02, "unit": "%", "base": 0.0, "sheet": "maden_yaratik", "frame": 13},
	{"id": "deger", "name": "TARTI HİLESİ", "text": "Her şey daha pahalıya gider. Tartıya basan parmak bizim.", "cost": 12.0, "grow": 1.85, "most": 10, "value": 0.15, "unit": "x", "sheet": "dis", "frame": 0},
	{"id": "vinc", "name": "TURBO DEPOSU", "text": "Turbo daha uzun sürer, daha çabuk dolar.", "cost": 10.0, "grow": 1.8, "most": 7, "value": 0.3, "unit": "x", "sheet": "maden_esya", "frame": 14},
	{"id": "far", "name": "GENİŞ UÇ", "text": "Matkap büyür. Çarptığın dişin de daha çoğu cebine kalır.", "cost": 13.0, "grow": 1.8, "most": 7, "value": 0.09, "unit": "%", "base": 0.0, "sheet": "maden_esya", "frame": 19},
	{"id": "kask", "name": "PORSELEN KASK", "text": "Mikroba çarpınca dev daha az irkilir.", "cost": 12.0, "grow": 2.3, "most": 4, "value": 0.18, "unit": "-%", "sheet": "maden_esya", "frame": 9},
	{"id": "dinamit", "name": "ÇALKALANMIŞ KOLA", "text": "Her dalışta bir kola daha. Patladığı yeri yuvarlak keser.", "cost": 16.0, "grow": 1.9, "most": 6, "value": 1.0, "unit": "+", "base": 1.0, "sheet": "maden_esya", "frame": 8},
	{"id": "damar", "name": "DİŞ GÜBRESİ", "text": "Devin içinde daha çok ve daha iyi diş biter.", "cost": 22.0, "grow": 1.85, "most": 8, "value": 0.12, "unit": "%", "sheet": "maden_dis", "frame": 5},
	{"id": "makas", "name": "UÇAN MAKAS", "text": "Her kesimden üç makas fırlar, yakındaki dişleri kendileri keser.", "cost": 60.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_yaratik", "frame": 13, "kind": "u", "bad": "Makasın kestiği %40 ucuza gider.", "need": 90.0},
	{"id": "yapistir", "name": "KES YAPIŞTIR", "text": "Kestiğin parça az sonra yerine geri yapışır. Bir daha kes!", "cost": 130.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "dosya", "frame": 0, "kind": "u", "bad": "Kopya diş yarı fiyata gider.", "need": 200.0},
	{"id": "ikiz", "name": "İKİZ MATKAP", "text": "Dış yanında hayalet bir matkap uçar: senin halkanın çevresine bir halka daha çizer.", "cost": 220.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_matkap", "frame": 2, "kind": "u", "bad": "Payını alır: onun kestiği %30 ucuzdur.", "need": 330.0},
	{"id": "kara", "name": "KARA DELİK", "text": "Kestiğin yerde kara delik açılır, çevredeki dişleri yutup cebine atar.", "cost": 340.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_esya", "frame": 13, "kind": "u", "bad": "Mikropları da üstüne çeker.", "need": 480.0},
	{"id": "devuc", "name": "OBUR UÇ", "text": "Matkap kocaman olur. Değdiği dişi fazla fiyata yutar, taşı bile kırar.", "cost": 500.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_kalp", "frame": 2, "kind": "u", "bad": "Koca kafayla daha geniş dönersin.", "need": 650.0},
	{"id": "suru", "name": "KURTÇUK SENDİKASI", "text": "Üç evcil diş kurdu yanında gezer, kendi halkasını kendi keser.", "cost": 700.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_esya", "frame": 23, "kind": "u", "bad": "Yarı fiyata çalışırlar. Sendikalılar.", "need": 850.0},
]
const DEX: Array[Dictionary] = [
	{"id": "sut", "name": "SÜT DİŞİ", "text": "Düşünce yenisi çıkıyor. Dev bunu durduramıyor.", "rare": 0, "sheet": "maden_dis", "frame": 1},
	{"id": "kesici", "name": "KESİCİ DİŞ", "text": "Kes-yapıştırı ilk bulan diş.", "rare": 0, "sheet": "maden_dis", "frame": 2},
	{"id": "kopek", "name": "KÖPEK DİŞİ", "text": "Buldok 'benim değil' diyor. Terliyor.", "rare": 1, "sheet": "maden_dis", "frame": 3},
	{"id": "azi", "name": "AZI DİŞİ", "text": "Dolgusu var, siniri yok, keyfi hiç yok.", "rare": 1, "sheet": "maden_dis", "frame": 4},
	{"id": "altin", "name": "ALTIN DİŞ", "text": "Yapay zekâ gülüşü pahalı göstersin diye koymuş.", "rare": 2, "sheet": "maden_dis", "frame": 5},
	{"id": "elmas", "name": "ELMAS DİŞ", "text": "Fırçalamana gerek yok. Fırçayı kırıyor.", "rare": 3, "sheet": "maden_dis", "frame": 6},
	{"id": "kral", "name": "KRAL DİŞİ", "text": "Dişlerin kralı. Vergi istiyor.", "rare": 4, "sheet": "maden_dis", "frame": 7},
	{"id": "ninni", "name": "NİNNİ KASETİ", "text": "B yüzünde aynı ninni, daha sinirli.", "rare": 1, "sheet": "maden_dis", "frame": 10},
	{"id": "tost", "name": "TOST MAKİNESİ", "text": "Yutulduğundan beri iki dilim ekmek bekliyor. Hazır.", "rare": 1, "sheet": "maden_yutulan", "frame": 0},
	{"id": "televizyon", "name": "TELEVİZYON", "text": "Hâlâ açık. Devin karnında yayın çekiyor.", "rare": 1, "sheet": "maden_yutulan", "frame": 1},
	{"id": "klozet", "name": "KLOZET", "text": "Neden ağızda? Sormadık. Sen de sorma.", "rare": 1, "sheet": "maden_yutulan", "frame": 2},
	{"id": "buzdolabi", "name": "BUZDOLABI", "text": "Gece acıkmış, dolabı da yemiş.", "rare": 2, "sheet": "maden_yutulan", "frame": 3},
	{"id": "piyano", "name": "PİYANO", "text": "Dişlerine benzettiği için yanlışlıkla fırçalamış.", "rare": 2, "sheet": "maden_yutulan", "frame": 4},
	{"id": "kulube", "name": "TELEFON KULÜBESİ", "text": "İçinden biri hâlâ 'alo' diyor.", "rare": 2, "sheet": "maden_yutulan", "frame": 5},
	{"id": "taksi", "name": "TAKSİ", "text": "Taksimetre 4 milyonda. Şoför bozuk para istiyor.", "rare": 3, "sheet": "maden_yutulan", "frame": 6},
	{"id": "disci", "name": "ÖNCEKİ DİŞÇİ", "text": "'Biraz daha geniş açar mısınız' demiş. Açmış.", "rare": 3, "sheet": "maden_yutulan", "frame": 7},
	{"id": "ufo", "name": "UFO", "text": "Dünyayı istilaya geldiler. İlk gördükleri ağız buydu.", "rare": 3, "sheet": "maden_yutulan", "frame": 8},
	{"id": "dino", "name": "DİNOZOR", "text": "Dev sandığımızdan yaşlıymış.", "rare": 4, "sheet": "maden_yutulan", "frame": 9},
	{"id": "saat", "name": "SARKAÇLI SAAT", "text": "Dev bu yüzden hep tam vaktinde acıkıyor.", "rare": 4, "sheet": "maden_yutulan", "frame": 10},
	{"id": "gemi", "name": "KORSAN GEMİSİ", "text": "Hazine arıyorlardı. Kendileri hazine oldu.", "rare": 4, "sheet": "maden_yutulan", "frame": 11},
	{"id": "ev", "name": "EV", "text": "Işığı yanıyor. İçeridekiler kirayı ödemiş.", "rare": 5, "sheet": "maden_yutulan", "frame": 12},
	{"id": "ay", "name": "AY", "text": "Dün gece gökte yoktu ya. Bak nerede.", "rare": 5, "sheet": "maden_yutulan", "frame": 13},
	{"id": "mikrop", "name": "MİKROP", "text": "Gülümsüyor çünkü izini kemirecek.", "rare": 1, "sheet": "maden_yaratik", "frame": 0},
	{"id": "antikor", "name": "ANTİKOR", "text": "Seni mikrop sanıyor. Haklı olabilir.", "rare": 2, "sheet": "maden_yaratik", "frame": 4},
	{"id": "sinir", "name": "SİNİR TOPU", "text": "Bir şeye sinirlenmiş. Neye olduğunu unutmuş.", "rare": 2, "sheet": "maden_yaratik", "frame": 8},
	{"id": "tenya", "name": "TENYA", "text": "Kiracı. On yıldır çıkmıyor.", "rare": 3, "sheet": "maden_yaratik", "frame": 10},
	{"id": "kralantikor", "name": "KRAL ANTİKOR", "text": "Taç giyince bağışıklık da kazanmış.", "rare": 4, "sheet": "maden_esya", "frame": 12},
	{"id": "kesik", "name": "İLK KESİK", "text": "İzini kapattın, parça koptu. Resim artık eksik.", "rare": 1, "sheet": "maden_yaratik", "frame": 13},
	{"id": "onluk", "name": "ONLUK KESİM", "text": "Tek halkada on şey. Makas alkışladı.", "rare": 2, "sheet": "maden_yaratik", "frame": 14},
	{"id": "yirmilik", "name": "YİRMİLİK KESİM", "text": "Yirmi şey birden. Yirmilik diş bile bu kadar acıtmaz.", "rare": 4, "sheet": "maden_dis", "frame": 4},
	{"id": "tekparca", "name": "TEK PARÇA", "text": "Koca eşyayı tek halkada çıkardın. Kargo bunu yapamıyor.", "rare": 3, "sheet": "maden_yutulan", "frame": 3},
	{"id": "zincir", "name": "KOLA ZİNCİRİ", "text": "Bir kola ötekini patlattı. Gaz yaptı.", "rare": 2, "sheet": "maden_esya", "frame": 24},
	{"id": "hapsu", "name": "HAPŞU", "text": "Saatte 400 kilometre. Mendil yetmedi.", "rare": 1, "sheet": "maden_esya", "frame": 20},
	{"id": "dip", "name": "TAŞ KALP", "text": "Kalbini çaldın. Şimdi seni arkadaşıyla tanıştırdı: o da dev.", "rare": 5, "sheet": "maden_kalp", "frame": 3},
]
const RULES: Dictionary = {
	"yuvarla": {"name": "ET TOPU", "text": "Kopan parça top olup aşağı yuvarlanır, ezdiği dişleri de toplar."},
	"buyume": {"name": "HORMONLU DİŞ", "text": "Ekranda duran diş şişer, iki buçuk katına kadar eder. Hemen kesmek mi, beklemek mi?"},
	"tekrar": {"name": "HAYALET KESİM", "text": "Kestiğin şekil az sonra hayalet olup önünde bir daha keser."},
	"bulasma": {"name": "KOPAN KENAR", "text": "Halkanın hemen dışındaki dişler de sallanıp parçayla birlikte gelir."},
	"kavga": {"name": "MİKROP GÜREŞİ", "text": "Yaratıklar birbirine girer. Kazanan ötekini yutar, şişer, daha çok eder."},
	"miknatis": {"name": "TEL TEDAVİSİ", "text": "Yakındaki dişler etin içinden sana doğru kayar. Küçük halka yeter."},
	"yercekimsiz": {"name": "HAFİF ÇENE", "text": "Boşlukta düşmezsin, havada da etin içindeki gibi yüzersin."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "roket", "a": "vinc", "b": "bagaj", "name": "ROKET İP", "text": "Turbodayken izin hiç kapanmaz. İki kat uzun halka çiz."},
	{"id": "damardan", "a": "dinamit", "b": "damar", "name": "GÜBRELİ KOLA", "text": "Kolanın kestiği her şey 1.5 kat eder."},
	{"id": "tok", "a": "far", "b": "oran", "name": "YOL ÜSTÜ ATIŞTIRMA", "text": "Çarptığın diş de seriyi canlı tutar."},
	{"id": "kiyma", "a": "makas", "b": "kara", "name": "KIYMA MAKİNESİ", "text": "Kara delik kapanırken çevresini de yuvarlak keser."},
	{"id": "dans", "a": "ikiz", "b": "vinc", "name": "ÇİFTE TURBO", "text": "İkizin kestiği tam fiyata gider, turbonu da doldurur."},
	{"id": "matruska", "a": "yapistir", "b": "deger", "name": "SAHTE EVRAK", "text": "Geri yapışan dişler tam fiyata satılır. Kimse anlamaz."},
	{"id": "mesai", "a": "suru", "b": "pil", "name": "GECE VARDİYASI", "text": "Beş kurt olurlar. Her kesimleri deve ninni söyler."},
	{"id": "grizu", "a": "dinamit", "b": "piyango:usta", "name": "GAZOZ İKRAMİYESİ", "text": "Her yedi patlamadan biri çevreye altın diş saçar."},
]
const BAKI: Dictionary = {
	"istif": {"need": "bagaj", "name": "İPİN UCUNU TUTAR", "text": "Baki izin ucundan tutar: iz üçte bir uzar."},
	"hinc": {"need": "kask", "name": "KAN DAVASI", "text": "Sana çarpan her şey olduğu yerde patlar, orası kesilir."},
	"uyku": {"need": "pil", "name": "ORTAK UYKU", "text": "Baki devin yanına yatar: her kesim uykuyu iki kat uzatır."},
	"kibir": {"need": "oran", "name": "KUSURSUZ KESİM", "text": "Tek halkada sekiz şeyden çok çevirirsen 1.6 kat eder. Üçten az çevirirsen Baki yüzünü ekşitir, yarısı gider."},
	"obur": {"need": "far", "name": "DİŞ YİYEN", "text": "Çarptığın her diş matkabı biraz büyütür. Durunca acıkır."},
}

const RATE := 172.0
const TURN := 4.9
const FALL := 380.0
const GAP := 5.0
## Katmanların sertliği: güç buna yetmezse matkap ağırlaşır.
const HARD: Array[float] = [1.0, 1.8, 3.0, 4.3, 5.8]
const EVENTS: Dictionary[String, Dictionary] = {
	"hickirik": {"name": "HIÇKIRIK!", "text": "Ekrandaki dişler şişti, 1.6 kat ediyor.", "tint": Color("ffb0c8"), "time": 3.0},
	"kriz": {"name": "ŞEKER KRİZİ", "text": "Turbo bitmiyor. Yetiş kendine.", "tint": Color("ff8fd0"), "time": 7.0},
	"yutkunma": {"name": "DEV YİNE BİR ŞEY YUTTU", "text": "Tepeden geliyor. Çevir, senin olsun.", "tint": Color("8ff0ff"), "time": 4.0},
	"baskin": {"name": "ANTİKOR BASKINI", "text": "Hepsini tek halkaya al!", "tint": Color("e8f2ff"), "time": 6.0},
	"altin": {"name": "ALTIN DOLGU", "text": "Yakındaki dişler altına döndü.", "tint": Color("ffd23f"), "time": 3.0},
	"kral": {"name": "KRAL ANTİKOR", "text": "Üç kez çevir, tacı düşsün.", "tint": Color("ff8a6a"), "time": 4.0},
	"gidik": {"name": "GIDIKLANDI", "text": "Gülüyor, uyanmıyor. Ağzından diş dökülüyor.", "tint": Color("a6f07a"), "time": 6.0},
	"gaz": {"name": "KARNI GAZLI", "text": "Kola balonları doldu. Bir tanesine çarp, gerisi gelir.", "tint": Color("ff9a4a"), "time": 4.0},
}
const TITLES: Array = [[35, "ORGAN NAKLİ!"], [22, "AMELİYAT!"], [14, "DEV KESİM!"], [8, "KOCA KESİM!"], [5, "GÜZEL KESİM"]]

## Yalnız kuralların gördüğü durum.
var _length := 0.0
var _near: Array[Dictionary] = []
var _near_left := 0.0
var _hint_left := 0.0
var _next_event := 9.0
var _last_event := ""
var _quake_left := 0.0
var _freeze := 0.0
var _keys := false
var _mouse := Vector2.ZERO
var _hunger := 0.0
var _booms := 0
var _finds_later: Array[String] = []
var _late: Array[Dictionary] = []
var _layer_seen := -1
var _hum := 0.0
var _way := 0.0
var _kept_alt := false
var _trip := 0.0
var _lesson_age := 0.0
var _saw_boost := 0.0
var _best := 0
var _ring_empty := 0.0
var _told: Array[int] = []
var _sink_to := 0.0
var _bot := {}
var _bot_left := 0.0


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_SETS: Array = [["altin", "hickirik", "yutkunma"], ["gaz", "altin"], ["hickirik", "yutkunma"], ["baskin", "gaz", "gidik"], ["kral", "altin", "yutkunma"], ["gaz", "altin", "hickirik", "baskin", "gidik"]]


func wild_ready() -> bool:
	return _mode == DIVE and _lesson >= 9


func hands() -> PackedVector2Array:
	return PackedVector2Array([_to(_pos), pad.aim])


func wild_skip() -> void:
	if _mode == REST:
		_dive()


func wild_step(_delta: float) -> void:
	_sleep = maxf(_sleep, _sleep_max() * 0.6)
	_next_event = 6.0


func wild_beat(n: int) -> void:
	for which: String in WILD_SETS[n % WILD_SETS.size()]:
		_start_event(which)


func begin() -> void:
	_giant = 1 + int(game.progress.dex.get("maden:dip", 0))
	_lesson = 9 if "maden_ders3" in game.progress.seen else 0
	_count_layers()
	_from_layer = _open_layers - 1
	_new_giant()
	_sleep = _sleep_max()
	if not quiet:
		_build_stage()
		_show_stage(9.0)


## Yarıda bırakılan parçalar boşa gitmesin.
func finish() -> void:
	for piece in _pieces:
		for loot in piece.haul:
			if not loot.popped:
				game.earn(index, loot.worth)
	_pieces.clear()
	_report_finds()


func _layer_key(n: int) -> String:
	return "maden_kat_%d_%d" % [_giant, n]


func _count_layers() -> void:
	_open_layers = 1
	for n in range(1, LAYERS):
		if _layer_key(n) in game.progress.seen:
			_open_layers = n + 1


# ---------------------------------------------------------------- güçler

func _power() -> float:
	return (1.0 + up("matkap")) * strength()


## Katman matkaba ağır mı geliyor? 1 = hiç yavaşlatmaz.
func _bite_rate(level: int) -> float:
	return clampf(_power() / (HARD[level] * (1.0 + 0.3 * (_giant - 1))), 0.3, 1.0)


func _rate() -> float:
	var rate := RATE * (1.0 + 0.055 * lv("matkap")) * swift()
	return rate * (1.3 if _event_now("kriz") else 1.0) * (1.0 + 0.4 * _hunger)


func _girth() -> float:
	return (15.0 + 0.7 * lv("far")) * (1.5 if has_up("devuc") else 1.0) * (1.0 + 0.6 * _hunger)


func _trail_most() -> float:
	return (380.0 + up("bagaj")) * (1.33 if baki("istif") else 1.0) * reach()


func _sleep_max() -> float:
	return 35.0 + up("pil")


func _combo_time() -> float:
	return 3.4 + 0.2 * lv("oran")


func _combo_gain() -> float:
	return 1.0 + (0.06 + up("oran")) * mini(maxi(_combo - 1, 0), 12)


## Her satışın ortak çarpanı.
func _mult() -> float:
	var worth := (1.0 + up("deger")) * (1.0 + 0.6 * (_giant - 1))
	return worth * (2.0 if _mode == DIVE and _sleep < FRENZY and _lesson >= 9 else 1.0)


func _event_now(which: String) -> bool:
	return _event.get("id", "") == which and _event.age < _event.time or which == "kriz" and wild()


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	if _freeze > 0.0 and not quiet:
		_freeze -= delta
		_kept_alt = _kept_alt or pad.alt
		_show_stage(delta)
		return
	pad.alt = pad.alt or _kept_alt
	_kept_alt = false
	_top_age += delta
	_safe = maxf(0.0, _safe - delta)
	_hunger = maxf(0.0, _hunger - delta * 0.12)
	_quake_left = maxf(0.0, _quake_left - delta)
	match _mode:
		REST:
			_step_top()
		SINK:
			_step_sink(delta)
		DIVE:
			_step_dive(delta)
		BLOWN:
			_step_blown(delta)
	_step_mend(delta)
	_step_pieces(delta)
	_quake = 3.0 if _mode == BLOWN else (4.0 * minf(1.0, _quake_left * 2.0) if _quake_left > 0.0 else (1.0 if _alarm() > 0.0 else 0.0))
	_show_stage(delta)


func _step_top() -> void:
	_pos = START + Vector2(0, sin(clock * 3.0) * 1.5)
	_vel = Vector2.ZERO
	_head = 0.0
	if _open_layers > 1:
		if pad.move.y != 0.0 and _hum <= 0.0:
			_from_layer = clampi(_from_layer + int(signf(pad.move.y)), 0, _open_layers - 1)
			play("cit", 1.2)
			_hum = 0.18
		elif pad.move.y == 0.0:
			_hum = 0.0
		_hum -= 1.0 / 60.0
		if pad.tap:
			for n in _open_layers:
				if _layer_row(n).grow(3.0).has_point(pad.aim):
					_from_layer = n
					play("cit", 1.2)
					return
	if _top_age > 0.5 and (pad.tap or pad.hop):
		_dive()


func _dive() -> void:
	_mode = SINK
	_sink_to = 34.0 if _from_layer == 0 else _from_layer * LAYER + 46.0
	_pos = START
	_head = PI * 0.5
	_vel = Vector2(0, 700)
	_sleep = _sleep_max()
	_turbo = 1.0
	_combo = 0
	_combo_left = 0.0
	_cans = 1 + int(up("dinamit"))
	_dive_age = 0.0
	_next_event = 9.0
	_event = {}
	_layer_seen = -1
	_told.clear()
	_tally = {"cuts": 0, "teeth": 0, "finds": 0, "best": 0, "worth": 0.0, "record": false, "from": gained}
	_worms.clear()
	if has_up("suru"):
		for n in (5 if combo("mesai") else 3):
			_worms.append({"at": _pos, "vel": Vector2.ZERO, "wait": 1.0 + n * 0.7, "age": n * 1.3, "goal": {}})
	if has_up("ikiz"):
		_twin = {"at": _pos, "head": _head, "line": PackedVector2Array(), "bites": [] as Array[PackedInt32Array], "length": 0.0, "side": -1.0}
	play("roket", 1.15)
	if _lesson == 0:
		_set_lesson_field()


## Dalış: katmanın başına kadar roket gibi iner.
func _step_sink(delta: float) -> void:
	_vel.y = minf(_vel.y + 2600.0 * delta, 2100.0)
	_pos.y += _vel.y * delta
	if _pos.y >= _sink_to:
		_pos.y = _sink_to
		_vel = Vector2(0, _rate())
		_mode = DIVE
		jolt(6.0, 0.25)
		play("patla", 1.3)
		fx.burst(_to(_pos), COLORS[_layer_at(_pos.y) * 5 + 1], 26, 200.0)


func _step_dive(delta: float) -> void:
	_dive_age += delta
	_near_left -= delta
	if _near_left <= 0.0:
		_near_left = 0.2
		_find_near()
	_step_drill(delta)
	_step_twin(delta)
	_step_things(delta)
	if _lesson >= 4:
		_step_foes(delta)
	_step_tools(delta)
	_step_event(delta)
	_step_hint(delta)
	_step_combo(delta)
	_step_lesson(delta)
	if _lesson >= 9 and not _event_now("gidik"):
		_sleep -= delta
		if _sleep < FRENZY and int(_sleep * 1.4) != int((_sleep + delta) * 1.4):
			play("kalp", 1.0 + 0.05 * (FRENZY - _sleep))
			_quake_left = maxf(_quake_left, 0.12)
		if _sleep <= 0.0:
			_wake_up()


func _step_combo(delta: float) -> void:
	if _combo > 0:
		_combo_left -= delta
		if _combo_left <= 0.0:
			_combo = 0


func _find_near() -> void:
	_near.clear()
	for n in range(_things.size() - 1, -1, -1):
		var item := _things[n]
		if item.gone:
			_things.remove_at(n)
		elif absf(item.at.x - _pos.x) < 400.0 and absf(item.at.y - _pos.y) < 280.0:
			_near.append(item)


# ---------------------------------------------------------------- matkap

## Klavye de fare de olur; hangisine son dokunulduysa o.
func _wanted() -> Vector2:
	if pad.move.length() > 0.2:
		_keys = true
		return pad.move.normalized() * 60.0
	if pad.aim.distance_to(_mouse) > 3.0:
		_keys = false
	_mouse = pad.aim
	return Vector2.ZERO if _keys else _from(pad.aim) - _pos


func _step_drill(delta: float) -> void:
	var want := _wanted()
	var level := _layer_at(_pos.y)
	var full := _event_now("kriz")
	_boosting = (pad.fire or pad.jump) and (_turbo > 0.0 or full)
	if _boosting and not full:
		_turbo = maxf(0.0, _turbo - delta / (1.1 * (1.0 + up("vinc"))))
		if _turbo <= 0.0:
			_turbo = -0.12
	elif not _boosting:
		_turbo = minf(1.0, _turbo + delta * 0.16 * (1.0 + up("vinc")))
	var before := _head
	if want.length() > 12.0:
		var turn := TURN * (0.8 if has_up("devuc") else 1.0) * (0.85 if _boosting else 1.0) * sqrt(_rate() / RATE)
		_head = rotate_toward(_head, want.angle(), turn * delta)
	_way = lerpf(_way, angle_difference(before, _head) / maxf(delta, 0.001), 0.1)
	var dir := Vector2.from_angle(_head)
	var inside := _soil(_pos + dir * 6.0) or _soil(_pos)
	var rate := _rate() * (1.75 if _boosting else 1.0)
	if inside or rule("yercekimsiz") and _pos.y > 0.0:
		_vel = _vel.move_toward(dir * rate * _bite_rate(level), 1500.0 * delta)
	else:
		# Boşlukta yunus gibi uçar: itiş zayıf, ağırlık var.
		_vel.y += FALL * delta
		_vel += dir * (640.0 if _boosting else 330.0) * delta
		_vel = _vel.limit_length(rate * 1.5)
	var from := _pos
	_pos += _vel * delta
	_bump()
	if _pos.x < EDGE or _pos.x > WIDE - EDGE:
		_pos.x = clampf(_pos.x, EDGE, WIDE - EDGE)
		_vel.x *= -0.4
	if _pos.y > DEEP - EDGE:
		_pos.y = DEEP - EDGE
		_vel.y *= -0.4
	if _pos.y < -150.0:
		_vel.y = maxf(_vel.y, 0.0)
	_munch_age += delta
	if _munch_age > 0.7:
		_munch = 0.0
	_trip += from.distance_to(_pos)
	if inside:
		_hum -= delta
		if _hum <= 0.0:
			_hum = 0.13
			# Hep çalan ses yorar: gezerken fısıltı, turboda belirgin.
			play("matkap", (0.8 + 0.4 * _vel.length() / RATE) * randf_range(0.92, 1.08), 240, 0.0 if _boosting else -7.0)
			fx.burst(_to(_pos + dir * 14.0), COLORS[level * 5 + 1 + randi() % 2], 3, 90.0, -dir * 70.0)
	_lay_trail()
	var at := _closing(_line, _pos, 90.0, 8.0 + _girth() * 0.55)
	if at >= 0:
		_close(at)
	if pad.alt and _cans > 0 and _lesson >= 9:
		_cans -= 1
		var throw := (_from(pad.aim) - _pos).limit_length(190.0)
		_sticks.append({"at": _pos, "vel": throw / 0.32, "left": 0.32})
		play("firlat", 1.1)
	if level != _layer_seen and _pos.y > 0.0:
		_enter_layer(level)


func _enter_layer(level: int) -> void:
	_layer_seen = level
	job("derin", level + 1)
	if not level in _told:
		_told.append(level)
		_banner = str(level)
		_banner_age = 0.0
	if level >= _open_layers and _bite_rate(level) > 0.6:
		_open_layers = level + 1
		game.progress.seen.append(_layer_key(level))
	elif _bite_rate(level) < 0.6 and _title_age > 2.0:
		_call_out("ÇOK SERT! MATKAP GÜCÜ LAZIM", RetroUI.ACCENT_RED)


## Taşın ve dev eşyanın çevresinden kayar: gövdesi halkanın rayı olur.
func _bump() -> void:
	var fat := 11.0
	for item in _near:
		if item.gone or item.rx <= 0.0:
			continue
		if item.kind == ROCK and has_up("devuc"):
			if item.at.distance_to(_pos) < item.r + 14.0:
				_snack(item, 1.0)
			continue
		var gap: Vector2 = _pos - item.at
		if absf(gap.x) > item.rx + fat or absf(gap.y) > item.ry + fat:
			continue
		var flat := Vector2(gap.x / (item.rx + fat), gap.y / (item.ry + fat))
		var far := flat.length()
		if far >= 1.0 or far < 0.01:
			continue
		_pos = item.at + gap / far
		var out := Vector2(flat.x / (item.rx + fat), flat.y / (item.ry + fat)).normalized()
		var into := _vel.dot(out)
		if into < 0.0:
			_vel -= out * into
			var along := out.orthogonal()
			if along.dot(Vector2.from_angle(_head)) < 0.0:
				along = -along
			_head = rotate_toward(_head, along.angle(), 0.16)
			if into < -60.0:
				play("tas", randf_range(0.9, 1.1), 160, -4.0)
				fx.burst(_to(_pos - out * fat), Color("fff4c0"), 4, 120.0)


func _lay_trail() -> void:
	if not _line.is_empty() and _line[-1].distance_to(_pos) < GAP:
		return
	if not _line.is_empty():
		_length += _line[-1].distance_to(_pos)
	_line.append(_pos)
	_bites.append(_bite(_pos, _girth()) if _pos.y > -20.0 else PackedInt32Array())
	var most := _trail_most() * (2.2 if combo("roket") and _boosting else 1.0)
	if combo("roket") and _boosting:
		return
	while _length > most and _line.size() > 2:
		_length -= _line[0].distance_to(_line[1])
		_heal(_bites[0])
		_line.remove_at(0)
		_bites.remove_at(0)


## Uç, izin eski bir yerine değiyor mu? En eski (en büyük halka) noktanın sırasını verir, yoksa -1.
func _closing(line: PackedVector2Array, at: Vector2, gap: float, touch: float) -> int:
	var far := 0.0
	var found := -1
	for n in range(line.size() - 1, 0, -1):
		far += line[n].distance_to(line[n - 1])
		if far > gap and line[n - 1].distance_to(at) < touch:
			found = n - 1
	if found >= 0 and absf(_area(line.slice(found))) < 1100.0:
		return -1
	return found


func _area(shape: PackedVector2Array) -> float:
	var sum := 0.0
	for n in shape.size():
		sum += shape[n].cross(shape[(n + 1) % shape.size()])
	return sum * 0.5


func _close(from: int) -> void:
	var shape := _line.slice(from)
	shape.append(_pos)
	for n in range(from, _bites.size()):
		_keep_open(_bites[n])
	_drop_trail()
	var got := _cut_out(shape, "el")
	_line.append(_pos)
	_bites.append(PackedInt32Array())
	_after_cut(shape, got)


func _drop_trail() -> void:
	for list in _bites:
		_heal(list)
	_line.clear()
	_bites.clear()
	_length = 0.0
	_hint = {}


## Mikrop izi kemirdi: kemirilen yerden gerisi söner.
func _snap(upto: int) -> void:
	for n in upto:
		_length -= _line[n].distance_to(_line[n + 1])
		_heal(_bites[n])
	_line = _line.slice(upto)
	_bites = _bites.slice(upto)
	fx.word(_to(_line[0]), "İZİ KEMİRDİ", RetroUI.ACCENT_RED, 11)
	play("zincir_kop", 1.2)


func _step_twin(delta: float) -> void:
	if _twin.is_empty():
		return
	# Hep dönüşün dış yanında uçar: senin halkanın çevresine bir halka daha çizer.
	if absf(_way) > 1.2:
		_twin.side = move_toward(_twin.side, -signf(_way), 3.0 * delta)
	var goal := _pos + Vector2.from_angle(_head + PI * 0.5) * 52.0 * float(_twin.side)
	var before: Vector2 = _twin.at
	_twin.at = before.lerp(goal, 1.0 - exp(-7.0 * delta))
	var moved: Vector2 = _twin.at - before
	if moved.length() > 0.2:
		_twin.head = lerp_angle(_twin.head, moved.angle(), 0.25)
	var line: PackedVector2Array = _twin.line
	var bites: Array[PackedInt32Array] = _twin.bites
	if line.is_empty() or line[-1].distance_to(_twin.at) >= GAP:
		if not line.is_empty():
			_twin.length += line[-1].distance_to(_twin.at)
		line.append(_twin.at)
		bites.append(_bite(_twin.at, 12.0) if _twin.at.y > 0.0 else PackedInt32Array())
		while _twin.length > _trail_most() * 2.4 and line.size() > 2:
			_twin.length -= line[0].distance_to(line[1])
			_heal(bites[0])
			line.remove_at(0)
			bites.remove_at(0)
		_twin.line = line
		var at := _closing(line, _twin.at, 90.0, 16.0)
		if at >= 0:
			var shape := line.slice(at)
			for n in range(at, bites.size()):
				_keep_open(bites[n])
			for list in bites:
				_heal(list)
			bites.clear()
			_twin.line = PackedVector2Array()
			_twin.length = 0.0
			_cut_out(shape, "ikiz")
			if combo("dans"):
				_turbo = 1.0


# ---------------------------------------------------------------- KESİM

func _share_of(source: String) -> float:
	match source:
		"makas":
			return 0.6
		"ikiz":
			return 1.0 if combo("dans") else 0.7
		"kurt":
			return 0.5
		"hayalet":
			return 0.45
		"kola":
			return 1.5 if combo("damardan") else 1.0
	return 1.0


## Bütün kesimler buradan geçer: çokgenin içindeki her şey parçayla birlikte kopar. Döner: kaç şey geldi.
func _cut_out(shape: PackedVector2Array, source: String) -> int:
	var low := shape[0]
	var high := shape[0]
	for at in shape:
		low = low.min(at)
		high = high.max(at)
	var center := (low + high) * 0.5
	var area := Rect2(low, high - low).grow(110.0)
	var haul: Array[Dictionary] = []
	var whole := false
	for item in _things:
		if item.gone or not area.has_point(item.at):
			continue
		var worth: float = item.worth * item.grown
		if item.rx > 0.0:
			var old: int = item.marks
			for n in 9:
				if _inside(shape, item.at + _probe(n) * Vector2(item.rx, item.ry)):
					item.marks |= 1 << n
			if _marked(item) < 0.85:
				continue
			if item.kind == HEART:
				_crack_heart(item)
				continue
			if old == 0 and item.kind == SWALLOWED:
				worth *= 2.0
				whole = true
		elif not _inside(shape, item.at):
			if not rule("bulasma") or not _beside(shape, item.at):
				continue
			worth *= 0.6
		item.gone = true
		item.hot = 0.0
		haul.append({"item": item, "off": item.at - center, "worth": worth, "popped": false})
	for n in range(_foes.size() - 1, -1, -1):
		var foe := _foes[n]
		if not _caught(shape, foe):
			continue
		if foe.kind == "kral" and foe.hp > 1:
			foe.hp -= 1
			foe.wait = 1.2
			_call_out("KRALIN KABUĞU GİTTİ: %d KALDI" % foe.hp, Color("ff8a6a"))
			continue
		_foes.remove_at(n)
		_later_note("kralantikor" if foe.kind == "kral" else foe.kind)
		score(foe.kind)
		job("canli")
		haul.append({"item": _foe_item(foe), "off": foe.at - center, "worth": foe.worth * foe.fat, "popped": false})
	var count := haul.size()
	var gain := _share_of(source) * _mult() * (1.0 + 0.08 * mini(maxi(count - 1, 0), 40))
	if source == "el" and count > 0:
		_combo += 1
		job("seri", _combo)
		_combo_left = _combo_time()
		_pop = 1.0
		if baki("kibir"):
			gain *= 1.6 if count >= 8 else (0.5 if count < 3 else 1.0)
	gain *= _combo_gain()
	var teeth := 0
	for loot in haul:
		loot.worth *= gain
		teeth += int(loot.item.kind <= KING)
	if teeth > 0:
		feat(teeth)
	var data := _tear(shape)
	_count_cut(count, teeth, haul, source, whole)
	var piece := {"node": null, "center": center, "shape": shape, "age": 0.0, "haul": haul, "next": 0.14, "gap": clampf(0.7 / maxf(count, 1.0), 0.018, 0.075), "done": 0, "turn": randf_range(-0.22, 0.22), "count": count, "data": data, "source": source, "sum": 0.0, "kick": 0.0}
	if not quiet:
		piece.node = _piece_node(data)
		piece.center = data.from + Vector2(data.wide, data.high) * TX * 0.5
		for loot in haul:
			loot.off += center - piece.center
	_pieces.append(piece)
	return count


func _probe(n: int) -> Vector2:
	if n == 0:
		return Vector2.ZERO
	return Vector2.from_angle((n - 1) * PI * 0.25) * 0.72


func _beside(shape: PackedVector2Array, at: Vector2) -> bool:
	var near := 26.0 * (1.0 + 0.5 * (rule_power() - 1.0))
	for n in shape.size():
		if Geometry2D.get_closest_point_to_segment(at, shape[n], shape[(n + 1) % shape.size()]).distance_to(at) < near:
			return true
	return false


func _caught(shape: PackedVector2Array, foe: Dictionary) -> bool:
	if _inside(shape, foe.at):
		return true
	if foe.kind != "tenya":
		return false
	var sum := 0
	for at: Vector2 in foe.body:
		sum += int(_inside(shape, at))
	return sum >= 6


func _foe_item(foe: Dictionary) -> Dictionary:
	return {"kind": 100, "at": foe.at, "rx": 0.0, "ry": 0.0, "size": 1.0, "grown": 1.0, "copy": true, "turn": 0.0, "seed": 0.0, "hot": 0.0, "marks": 0, "frame": {"mikrop": 0, "antikor": 4, "kral": 4, "sinir": 8, "tenya": 10}[foe.kind], "foe": true}


func _piece_node(data: Dictionary) -> ColorRect:
	var node := ColorRect.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size = Vector2(data.wide, data.high) * TX
	var paint := _new_paint()
	paint.set_shader_parameter("mass", ImageTexture.create_from_image(Image.create_from_data(data.wide, data.high, false, Image.FORMAT_L8, data.mass)))
	paint.set_shader_parameter("piece", 1.0)
	paint.set_shader_parameter("extent", node.size)
	paint.set_shader_parameter("origin", data.from)
	paint.set_shader_parameter("mass_from", data.from)
	paint.set_shader_parameter("mass_size", node.size)
	node.material = paint
	_bench.add_child(node)
	return node


func _count_cut(count: int, teeth: int, haul: Array[Dictionary], source: String, whole: bool) -> void:
	if _tally.is_empty():
		return
	_tally.cuts += 1
	_tally.teeth += teeth
	for loot in haul:
		if loot.item.kind == SWALLOWED:
			_tally.finds += 1
			_later_note(SWALLOW[loot.item.frame].id)
		elif loot.item.kind == TAPE:
			_later_note("ninni")
		elif loot.item.kind <= KING:
			_later_note(ORE_IDS[loot.item.kind])
	if source != "el":
		return
	if count >= 2:
		_later_note("kesik")
	if count > _tally.best:
		_tally.best = count
	if count > _best:
		_tally.record = _best > 0
		_best = count
	if count >= 10:
		_later_note("onluk")
		job("onluk")
	if count >= 20:
		_later_note("yirmilik")
		job("yirmi")
	if whole:
		_later_note("tekparca")
		job("tek")
		_call_out("TEK PARÇA!  x2", Color("8ff0ff"))
	else:
		for row: Array in TITLES:
			if count >= row[0]:
				_call_out(row[1], [RetroUI.ACCENT_GREEN, Color("8ff0ff"), RetroUI.ACCENT_AMBER, Color("ff8fd0"), Color("ff6f5a")][4 - TITLES.find(row)])
				break


## Yalnız oyuncunun kendi kesiminin ardından gelenler: süre, turbo, makas, kara delik, hayalet, top.
func _after_cut(shape: PackedVector2Array, count: int) -> void:
	var center: Vector2 = _pieces[-1].center
	if _lesson >= 9:
		var gift := minf(0.32 * count, 4.5) / (1.0 + _dive_age / 70.0) * (2.0 if baki("uyku") else 1.0)
		_sleep = minf(_sleep + gift, _sleep_max())
	_turbo = minf(1.0, _turbo + 0.15 + 0.05 * count)
	_freeze = minf(0.05 + 0.006 * count, 0.13)
	jolt(minf(3.0 + count * 0.5, 11.0), 0.22)
	play("kesildi", clampf(1.25 - count * 0.022, 0.6, 1.25), 30)
	if count >= 8:
		play("buyuk", 1.0, 200)
	fx.ring(_to(center), Color.WHITE, 40.0 + count * 4.0, 0.35)
	if has_up("makas"):
		_throw_blades(center, 3)
	if has_up("kara") and count > 0:
		_voids.append({"at": center, "age": 0.0})
		play("hayalet", 0.7)
	if rule("tekrar"):
		var moved := PackedVector2Array()
		for at in shape:
			moved.append(at - center)
		_echo.append({"shape": moved, "left": 1.0})
	if rule("yuvarla"):
		_balls.append({"at": center, "vel": Vector2(_vel.x * 0.4, 40.0), "r": clampf(sqrt(absf(_area(shape)) / PI) * 0.7, 14.0, 46.0), "left": 2.4, "turn": 0.0, "gain": _mult() * 0.7})


func _step_pieces(delta: float) -> void:
	for n in range(_pieces.size() - 1, -1, -1):
		var piece := _pieces[n]
		piece.age += delta
		piece.kick = maxf(0.0, piece.kick - delta * 9.0)
		var center: Vector2 = _to(piece.center) + Vector2(0, -12)
		while piece.done < piece.haul.size() and piece.age >= piece.next:
			var loot: Dictionary = piece.haul[piece.done]
			piece.done += 1
			piece.next += piece.gap
			loot.popped = true
			var spot: Vector2 = center + loot.off
			var big: bool = loot.item.kind == SWALLOWED or loot.worth > 8.0
			piece.sum += _cash(spot.clamp(Vector2(20, 40), Vector2(620, 350)), loot.worth, big)
			piece.kick = 1.0
			play("pit", 0.9 + minf(piece.done, 24) * 0.05, 18)
			fx.burst(spot, ORE_TINT[loot.item.kind] if loot.item.kind <= KING else Color("fff1ad"), 14 if big else 4, 220.0 if big else 120.0)
			if big:
				jolt(7.0, 0.2)
				fx.ring(spot, Color("ffe36b"), 60.0, 0.4)
				play("sandik", 0.9)
			match loot.item.kind:
				COLA:
					_fuses.append({"at": piece.center + loot.off, "left": 0.12, "chain": true})
				TAPE:
					_sleep = minf(_sleep + 6.0, _sleep_max())
					fx.word(spot, "+6 SN UYKU", Color("8f9aff"), 13)
					play("odak")
		if piece.done >= piece.haul.size() and piece.age > maxf(0.42, piece.next + 0.06):
			_pieces.remove_at(n)
			if piece.sum > 0.0:
				fx.word(center + Vector2(0, 14), "+" + _short(piece.sum), RetroUI.ACCENT_GREEN if piece.source == "el" else room.data.coin_tint, 20 if piece.source == "el" else 11)
			fx.burst(center, COLORS[_layer_at(piece.center.y) * 5 + 1], 16, 210.0)
			fx.burst(center, COLORS[_layer_at(piece.center.y) * 5 + 2], 8, 160.0)
			if piece.node != null:
				piece.node.queue_free()
			if has_up("yapistir") and _mode == DIVE and piece.source != "hayalet" and piece.haul.size() > 0:
				_late.append({"piece": piece, "left": 1.1})


## Kesimin ve atıştırmanın parası tek tek yazmaz: tek sayaç büyür (_sum / _munch).
func _give(at: Vector2, value: float, loud: bool, tint: Color) -> float:
	if not _tight:
		return super(at, value, loud, tint)
	var amount := game.earn(index, value)
	gained += amount
	if not quiet:
		fx.pay(at, room.data.coin_sheet, 3 if loud else 1)
	return amount


func _cash(at: Vector2, value: float, big := false) -> float:
	_tight = true
	var amount := pay(at, value, big)
	_tight = false
	_tally_worth(amount)
	return amount


func _munched(at: Vector2, value: float) -> void:
	_munch += _cash(at, value)
	_munch_age = 0.0


func _tally_worth(amount: float) -> void:
	if not _tally.is_empty():
		_tally.worth += amount


## KES YAPIŞTIR: parça yerine döner, dişler kopyadır (kopyanın kopyası olmaz).
func _paste(piece: Dictionary) -> void:
	_glue(piece.data)
	play("yapis", 1.2, 120)
	fx.ring(_to(piece.center), Color("8ff0ff"), 60.0, 0.4)
	for loot in piece.haul:
		var item: Dictionary = loot.item
		if item.has("foe") or item.copy or not item.kind in [MILK, CUTTER, DOG, MOLAR, GOLD, GEM, KING, SWALLOWED, ROCK]:
			continue
		var twin := item.duplicate()
		twin.gone = false
		twin.copy = true
		twin.marks = 0
		twin.worth *= 1.0 if combo("matruska") else 0.5
		_things.append(twin)
	_near_left = 0.0


# ---------------------------------------------------------------- dişler

## Yolda çarpılan diş: küçük pay, hemen.
func _snack(item: Dictionary, share: float) -> void:
	item.gone = true
	var spot := _to(item.at)
	_munched(spot, item.worth * item.grown * share * _mult() * _combo_gain())
	play("pit", 0.75, 25, -3.0)
	fx.burst(spot, ORE_TINT[item.kind] if item.kind <= KING else Color("cbb27a"), 6, 130.0)
	if item.kind <= KING:
		_later_note(ORE_IDS[item.kind])
		if has_up("devuc"):
			feat()
	if combo("tok") and _combo > 0:
		_combo_left = _combo_time()
	if baki("obur"):
		_hunger = minf(1.0, _hunger + 0.09)


func _step_things(delta: float) -> void:
	var wide := _girth()
	var share := 0.3 + up("far")
	var grows := rule("buyume")
	var pulls := rule("miknatis")
	for item in _near:
		if item.gone or item.rx > 0.0:
			continue
		var gap: Vector2 = _pos - item.at
		var far := gap.length()
		if grows and item.kind <= KING and item.grown < 2.5 and absf(gap.x) < 330.0 and absf(gap.y) < 180.0:
			item.grown = minf(2.5, item.grown + 0.15 * rule_power() * delta)
		if pulls and far < 95.0 and far > 4.0:
			item.at += gap / far * 34.0 * rule_power() * delta
		if far < wide + 5.0:
			match item.kind:
				COLA:
					item.gone = true
					_boom(item.at, false)
				TAPE:
					item.gone = true
					_sleep = minf(_sleep + 4.0, _sleep_max())
					fx.word(_to(item.at), "+4 SN UYKU", Color("8f9aff"), 13)
					play("odak")
					_later_note("ninni")
				_:
					_snack(item, 1.3 if has_up("devuc") else share)


# ---------------------------------------------------------------- patlama ve aletler

func _circle(at: Vector2, r: float) -> PackedVector2Array:
	var shape := PackedVector2Array()
	for n in 22:
		shape.append(at + Vector2.from_angle(n * TAU / 22.0) * r)
	return shape


func _boom(at: Vector2, chained: bool) -> void:
	_booms += 1
	var r := (50.0 + 5.0 * lv("dinamit")) * reach()
	if at.y > -r * 0.4:
		_cut_out(_circle(at, r), "kola")
	if chained:
		_later_note("zincir")
		job("kola")
	jolt(9.0, 0.3)
	play("patla", randf_range(0.95, 1.1), 60)
	fx.ring(_to(at), Color("ff9a4a"), r + 20.0, 0.4)
	fx.burst(_to(at), Color("a8482f"), 22, 260.0)
	if combo("grizu") and _booms % 7 == 0:
		_call_out("GAZOZ İKRAMİYESİ!", RetroUI.ACCENT_AMBER)
		for n in 9:
			_thing(GOLD, at + Vector2.from_angle(n * TAU / 9.0) * (r + 16.0))
	if _pos.distance_to(at) < r:
		_vel += (_pos - at).normalized() * 220.0


func _throw_blades(from: Vector2, count: int) -> void:
	var picks: Array[Dictionary] = []
	for item in _near:
		if not item.gone and item.kind <= KING and item.at.distance_to(from) < 270.0:
			picks.append(item)
	picks.shuffle()
	for n in mini(count, picks.size()):
		_blades.append({"at": from, "vel": (picks[n].at - from).normalized() * 430.0, "goal": picks[n].at, "left": 0.9})


func _step_tools(delta: float) -> void:
	for n in range(_sticks.size() - 1, -1, -1):
		var stick := _sticks[n]
		stick.left -= delta
		stick.at += stick.vel * delta
		if stick.left <= 0.0:
			_sticks.remove_at(n)
			_boom(stick.at, false)
	for n in range(_fuses.size() - 1, -1, -1):
		var fuse := _fuses[n]
		fuse.left -= delta
		if fuse.left <= 0.0:
			_fuses.remove_at(n)
			_boom(fuse.at, fuse.chain)
	for n in range(_blades.size() - 1, -1, -1):
		var blade := _blades[n]
		blade.left -= delta
		blade.at += blade.vel * delta
		if blade.at.distance_to(blade.goal) < 9.0 or blade.left <= 0.0:
			_blades.remove_at(n)
			_cut_out(_circle(blade.goal, 32.0), "makas")
			play("kes_%d" % (randi() % 3), 1.2, 40)
	for n in range(_voids.size() - 1, -1, -1):
		var hole := _voids[n]
		hole.age += delta
		if hole.age > 1.7:
			_voids.remove_at(n)
			if combo("kiyma"):
				_cut_out(_circle(hole.at, 62.0), "makas")
			continue
		_pull_in(hole, delta)
	for n in range(_echo.size() - 1, -1, -1):
		var ghost := _echo[n]
		ghost.left -= delta
		if ghost.left <= 0.0:
			_echo.remove_at(n)
			var moved := PackedVector2Array()
			for at: Vector2 in ghost.shape:
				moved.append(at + _pos + Vector2.from_angle(_head) * 46.0)
			_cut_out(moved, "hayalet")
			play("hayalet", 1.2)
	for n in range(_late.size() - 1, -1, -1):
		_late[n].left -= delta
		if _late[n].left <= 0.0:
			_paste(_late[n].piece)
			_late.remove_at(n)
	for n in range(_balls.size() - 1, -1, -1):
		var ball := _balls[n]
		ball.left -= delta
		ball.vel.y = minf(ball.vel.y + 300.0 * delta, 210.0)
		ball.at += ball.vel * delta
		ball.at.x = clampf(ball.at.x, EDGE, WIDE - EDGE)
		ball.turn += delta * 7.0
		if _soil(ball.at):
			_hollow(ball.at, ball.r)
		for item in _near:
			if not item.gone and item.rx <= 0.0 and item.at.distance_to(ball.at) < ball.r + 8.0 and item.kind <= KING:
				item.gone = true
				feat()
				_munched(_to(item.at), item.worth * item.grown * ball.gain)
				play("pit", 0.7, 25)
		if ball.left <= 0.0 or ball.at.y > DEEP - 30.0:
			_balls.remove_at(n)
			fx.burst(_to(ball.at), COLORS[_layer_at(ball.at.y) * 5 + 1], 20, 200.0)
	_step_worms(delta)
	for n in range(_zaps.size() - 1, -1, -1):
		_zaps[n].age += delta
		if _zaps[n].age > 0.5:
			_zaps.remove_at(n)


func _pull_in(hole: Dictionary, delta: float) -> void:
	for item in _near:
		if item.gone or item.rx > 0.0 or item.kind > KING:
			continue
		var gap: Vector2 = hole.at - item.at
		var far := gap.length()
		if far > 165.0:
			continue
		if far < 16.0:
			item.gone = true
			feat()
			_munched(_to(hole.at), item.worth * item.grown * 0.7 * _mult() * _combo_gain())
			play("pit", 0.6, 22)
		else:
			item.at += (gap / far * 190.0 + gap.orthogonal() / far * 90.0) * delta
	for foe in _foes:
		var gap: Vector2 = hole.at - foe.at
		if gap.length() < 165.0 and gap.length() > 10.0:
			foe.at += gap.normalized() * 60.0 * delta


## Sendikalı kurtlar: peşinden gelir, sırası gelince yakındaki bir dişin çevresini keser.
func _step_worms(delta: float) -> void:
	for worm in _worms:
		worm.age += delta
		worm.wait -= delta
		var goal: Vector2 = _pos + Vector2.from_angle(worm.age * 1.1) * 62.0
		if worm.wait <= 0.0:
			if worm.goal.is_empty() or worm.goal.gone:
				worm.goal = {}
				var best := 260.0
				for n in 10:
					if _near.is_empty():
						break
					var item := _near[randi() % _near.size()]
					if not item.gone and item.kind <= KING and item.at.distance_to(worm.at) < best:
						best = item.at.distance_to(worm.at)
						worm.goal = item
			if not worm.goal.is_empty():
				goal = worm.goal.at
				if worm.at.distance_to(goal) < 10.0:
					worm.wait = 3.0
					worm.goal = {}
					_cut_out(_circle(goal, 30.0), "kurt")
					play("kes_0", 1.4, 60, -4.0)
					if combo("mesai"):
						_sleep = minf(_sleep + 0.5, _sleep_max())
		var old: Vector2 = worm.at
		worm.at = old.move_toward(goal, 230.0 * delta)
		worm.vel = (worm.at - old) / maxf(delta, 0.001)


# ---------------------------------------------------------------- yaratıklar

func _step_foes(delta: float) -> void:
	for n in range(_foes.size() - 1, -1, -1):
		var foe := _foes[n]
		foe.age += delta
		foe.wait = maxf(0.0, foe.wait - delta)
		var gap: Vector2 = _pos - foe.at
		var far := gap.length()
		if far > 640.0:
			continue
		if foe.wait <= 0.0:
			match foe.kind:
				"mikrop":
					if fmod(foe.age, 1.7) < delta:
						foe.vel = Vector2.from_angle(randf() * TAU) * (26.0 + 5.0 * _layer_at(foe.at.y))
				"antikor", "kral":
					if far < 300.0:
						foe.vel = foe.vel.move_toward(gap / maxf(far, 1.0) * (78.0 if foe.kind == "antikor" else 64.0), 150.0 * delta)
				"tenya":
					var aim: float = gap.angle() + sin(foe.age * 1.6) * 1.1 if far < 340.0 else foe.vel.angle() + sin(foe.age) * 0.02
					foe.vel = Vector2.from_angle(rotate_toward(foe.vel.angle(), aim, 1.7 * delta)) * 82.0
				"sinir":
					foe.vel = Vector2.ZERO
					foe.charge = foe.charge + delta / 2.6 if far < 220.0 else maxf(0.0, foe.charge - delta)
					if foe.charge >= 1.0:
						foe.charge = 0.0
						_zaps.append({"at": foe.at, "reach": 66.0, "age": 0.0})
						play("zincir", 1.4, 120, -4.0)
						if far < 72.0:
							_hurt(foe, 3.0)
			foe.at += foe.vel * delta
			if foe.at.x < 24.0 or foe.at.x > WIDE - 24.0:
				foe.vel.x *= -1.0
				foe.at.x = clampf(foe.at.x, 24.0, WIDE - 24.0)
			if foe.at.y < 24.0 or foe.at.y > DEEP - 24.0:
				foe.vel.y *= -1.0
				foe.at.y = clampf(foe.at.y, 24.0, DEEP - 24.0)
		if foe.kind == "tenya":
			_drag_body(foe)
		if far < foe.r + _girth() * 0.75 and foe.wait <= 0.0:
			if (_boosting or has_up("devuc")) and foe.kind != "kral":
				_ram(foe)
				_foes.remove_at(n)
				continue
			_hurt(foe, 4.0)
		else:
			_gnaw(foe)
	if rule("kavga"):
		_wrestle()


func _drag_body(foe: Dictionary) -> void:
	var line: PackedVector2Array = foe.body
	var ahead: Vector2 = foe.at
	for k in line.size():
		var gap := line[k] - ahead
		if gap.length() > 13.0:
			line[k] = ahead + gap.normalized() * 13.0
		ahead = line[k]
	foe.body = line


## İze değen yaratık izi kemirir (uca yakın yer sayılmaz).
func _gnaw(foe: Dictionary) -> void:
	if foe.wait > 0.0 or foe.kind in ["sinir", "antikor"]:
		return
	for k in range(_line.size() - 16, 0, -1):
		if absf(_line[k].x - foe.at.x) < 13.0 and _line[k].distance_to(foe.at) < 13.0:
			foe.wait = 2.6
			foe.fat = minf(foe.fat + 0.35, 3.0)
			_snap(k)
			return


func _ram(foe: Dictionary) -> void:
	_later_note(foe.kind)
	score(foe.kind)
	_tally_worth(pay(_to(foe.at), foe.worth * foe.fat * 0.5 * _mult() * _combo_gain(), true))
	fx.burst(_to(foe.at), Color("c8ff8a") if foe.kind == "mikrop" else Color("e8f2ff"), 18, 240.0)
	fx.ring(_to(foe.at), Color.WHITE, 40.0)
	play("ol", 1.1)
	jolt(5.0, 0.15)
	_freeze = 0.04


func _hurt(foe: Dictionary, seconds: float) -> void:
	if _safe > 0.0:
		return
	_safe = 1.1
	foe.wait = 1.4
	_combo = 0
	var lost := seconds * (1.0 - minf(0.8, up("kask")))
	if _lesson >= 9:
		_sleep -= lost
	ouch(_to(_pos), 0.0)
	fx.word(_to(_pos) + Vector2(0, -20), "-%d SN UYKU" % roundi(lost), RetroUI.ACCENT_RED, 14)
	jolt(7.0, 0.25)
	_vel = (_pos - foe.at).normalized() * 260.0
	_head = _vel.angle()
	if baki("hinc"):
		_fuses.append({"at": foe.at, "left": 0.05, "chain": false})


## MİKROP GÜREŞİ: yan yana gelen iki yaratıktan biri ötekini yutar.
func _wrestle() -> void:
	for a in _foes.size():
		for b in range(a + 1, _foes.size()):
			var one := _foes[a]
			var two := _foes[b]
			if one.kind in ["mikrop", "antikor"] and two.kind in ["mikrop", "antikor"] and one.at.distance_to(two.at) < 150.0:
				one.at = one.at.move_toward(two.at, 0.8)
				two.at = two.at.move_toward(one.at, 0.8)
				if one.at.distance_to(two.at) < 14.0:
					one.fat = minf(one.fat + two.fat * 1.6, 9.0)
					one.r = minf(12.0 * sqrt(one.fat), 30.0)
					_foes.remove_at(b)
					fx.burst(_to(one.at), Color("c8ff8a"), 12, 160.0)
					play("ol", 0.8, 200, -5.0)
					return


# ---------------------------------------------------------------- taş kalp

func _crack_heart(item: Dictionary) -> void:
	_shell += 1
	item.marks = 0
	item.rx -= 6.0
	item.ry -= 6.0
	var gain := ORE_WORTH[KING] * 2.0 * _mult() * _shell
	_tally_worth(pay(_to(item.at), gain, true))
	jolt(12.0, 0.5)
	play("kirildi", 0.6)
	play("buyuk", 0.8)
	fx.burst(_to(item.at), Color("ffb92e"), 40, 300.0)
	_quake_left = 0.8
	if _shell < 3:
		_call_out("KABUK ÇATLADI: %d KALDI" % (3 - _shell), Color("ff8a6a"))
		return
	item.gone = true
	_call_out("KALBİNİ ÇALDIN!", Color("ffd23f"))
	note("dip", _to(item.at))
	for n in 12:
		_tally_worth(pay(_to(item.at) + Vector2.from_angle(n * TAU / 12.0) * 60.0, gain * 0.25, true))
	_sleep = minf(_sleep, 1.2)


# ---------------------------------------------------------------- olaylar

func _step_event(delta: float) -> void:
	if not _event.is_empty():
		_event.age += delta
		match str(_event.id):
			"yutkunma":
				_fall_in(delta)
			"gidik":
				_quake_left = maxf(_quake_left, 0.1)
				_event.beat -= delta
				if _event.beat <= 0.0 and _event.age < _event.time:
					_event.beat = 0.3
					var at := _pos + Vector2(randf_range(-230, 230), randf_range(-120, 120))
					if at.y > 20.0 and at.y < DEEP - 20.0 and at.x > EDGE and at.x < WIDE - EDGE:
						_thing(_ore_of(_layer_at(at.y), 0.2), at)
						fx.ring(_to(at), Color("a6f07a"), 20.0)
						play("pit", 1.4, 60, -5.0)
		if _event.age > _event.time:
			_event = {}
	if _lesson < 9 or _sleep < FRENZY:
		return
	_next_event -= delta
	if _next_event <= 0.0 and _event.is_empty():
		_next_event = randf_range(9.0, 13.0)
		var picks: Array[String] = ["hickirik", "kriz", "yutkunma", "baskin", "altin", "gidik", "gaz"]
		if _pos.y > LAYER:
			picks.append("kral")
		picks.erase(_last_event)
		_start_event(picks.pick_random())


func _start_event(which: String) -> void:
	_last_event = which
	_event = {"id": which, "age": 0.0, "beat": 0.0}
	_event.merge(EVENTS[which])
	play("zipac" if which == "gidik" else "ileri", 1.0)
	match which:
		"hickirik":
			_quake_left = 0.9
			jolt(9.0, 0.4)
			play("uyandi", 1.8)
			for item in _near:
				if item.kind <= KING and _seen(item.at, 0.0):
					item.grown = maxf(item.grown, 1.0) * 1.6
		"yutkunma":
			var level := mini(_layer_at(_pos.y), LAYERS - 1)
			var options: Array[int] = []
			for n in SWALLOW.size():
				if SWALLOW[n].layer == level:
					options.append(n)
			var x := clampf(_pos.x + (170.0 if randf() < 0.5 else -170.0), 100.0, WIDE - 100.0)
			var item := _swallow(options.pick_random(), Vector2(x, _pos.y - 230.0))
			_event.item = item
			_event.goal = clampf(_pos.y + 30.0, 70.0, DEEP - 90.0)
		"baskin":
			for n in 7:
				var foe := _foe("antikor", (_pos + Vector2.from_angle(n * TAU / 7.0) * 210.0).clamp(Vector2(30, 30), Vector2(WIDE - 30, DEEP - 30)))
				foe.wait = 0.8
		"altin":
			var count := 0
			for item in _near:
				if item.kind <= MOLAR and item.at.distance_to(_pos) < 210.0 and count < 9:
					count += 1
					item.kind = maxi(GOLD, item.kind)
					item.worth = maxf(ORE_WORTH[item.kind] * (0.35 + 0.16 * _layer_at(_pos.y)), item.worth * 1.6)
					item.size = 1.03
					fx.burst(_to(item.at), Color("ffd23f"), 6, 100.0)
		"kral":
			var foe := _foe("kral", (_pos + Vector2(0, -190)).clamp(Vector2(60, 60), Vector2(WIDE - 60, DEEP - 60)))
			foe.hp = 3
			foe.wait = 1.0
		"gaz":
			for n in 9:
				var at := _pos + Vector2.from_angle(n * 0.7) * (70.0 + n * 17.0)
				if at.y > 30.0 and at.x > EDGE and at.x < WIDE - EDGE and at.y < DEEP - 30.0:
					_thing(COLA, at, {"r": 13.0, "size": 1.0})
	_near_left = 0.0


## Yutulan eşya tepeden tünel açarak iner.
func _fall_in(delta: float) -> void:
	var item: Dictionary = _event.get("item", {})
	if item.is_empty() or item.gone or item.at.y >= _event.goal:
		return
	item.at.y = minf(item.at.y + 330.0 * delta, _event.goal)
	_event.beat -= delta
	if _event.beat <= 0.0 and item.at.y > 0.0:
		_event.beat = 0.05
		_hollow(item.at - Vector2(0, item.ry * 0.4), item.rx * 0.8)
	if item.at.y >= _event.goal:
		jolt(8.0, 0.3)
		play("gulle", 1.0)
		fx.burst(_to(item.at + Vector2(0, item.ry)), COLORS[_layer_at(item.at.y) * 5 + 1], 24, 200.0)


# ---------------------------------------------------------------- ipucu halkası

## Şimdi kapatsan içeride kaç şey kalır? Yakın eski iz noktasına çizgi çeker, içeridekileri işaretler.
func _step_hint(delta: float) -> void:
	_hint_left -= delta
	if _hint_left > 0.0 or quiet:
		return
	_hint_left = 0.07
	for item in _near:
		item.hot = 0.0
	_hint = {}
	var far := 0.0
	var best := 150.0
	var to := -1
	for n in range(_line.size() - 1, 0, -1):
		far += _line[n].distance_to(_line[n - 1])
		if far > 110.0 and _line[n - 1].distance_to(_pos) < best:
			best = _line[n - 1].distance_to(_pos)
			to = n - 1
	if to < 0:
		return
	var shape := _line.slice(to)
	shape.append(_pos)
	if absf(_area(shape)) < 1100.0:
		return
	var count := 0
	for item in _near:
		if not item.gone and _inside(shape, item.at):
			item.hot = 1.0
			count += 1
	for foe in _foes:
		count += int(_inside(shape, foe.at))
	_hint = {"to": _line[to], "count": count}


# ---------------------------------------------------------------- uyanış

func _wake_up() -> void:
	_mode = BLOWN
	_wake = 0.0
	_sleep = 0.0
	_boosting = false
	_event = {}
	_drop_trail()
	if not _twin.is_empty():
		for list: PackedInt32Array in _twin.bites:
			_heal(list)
		_twin = {}
	_worms.clear()
	_sticks.clear()
	_late.clear()
	play("uyandi", 0.9)


func _step_blown(delta: float) -> void:
	var before := _wake
	_wake += delta
	if _wake < 0.9:
		_vel = _vel.move_toward(Vector2(0, 40), 500.0 * delta)
		_pos += _vel * delta
		jolt(2.0 + 5.0 * _wake, 0.1)
		return
	if before < 0.9:
		play("hapsu", 1.0)
		jolt(13.0, 0.7)
		_vel = Vector2(0, -1500)
	_vel.y = maxf(_vel.y - 3200.0 * delta, -3000.0)
	_pos.y += _vel.y * delta
	_head = -PI * 0.5
	if not quiet and randf() < 0.8:
		fx.burst(_to(_pos + Vector2(randf_range(-60, 60), 30)), [Color("d8fbff"), Color("c8ff8a")][randi() % 2], 3, 200.0, Vector2(0, -260))
	if _pos.y > 0.0:
		_hollow(_pos, 24.0)
	for item in _things:
		if not item.gone and item.kind <= KING and absf(item.at.x - _pos.x) < 62.0 and absf(item.at.y - _pos.y) < 60.0:
			item.gone = true
			_munched(_to(item.at), item.worth * item.grown * 0.5 * _mult())
			fx.burst(_to(item.at), ORE_TINT[item.kind], 3, 160.0)
	if _pos.y < -190.0 or _wake > 4.0:
		_surface()


func _surface() -> void:
	# Havada kalan parçalar da sayılsın.
	for piece in _pieces:
		for loot in piece.haul:
			if not loot.popped:
				loot.popped = true
				_tally_worth(pay(Vector2(320, 120), loot.worth))
		if piece.node != null:
			piece.node.queue_free()
	_pieces.clear()
	for list: Array in [_blades, _voids, _balls, _echo, _fuses, _zaps]:
		list.clear()
	_mode = REST
	_top_age = 0.0
	_pos = START
	_vel = Vector2.ZERO
	_later_note("hapsu")
	var was := _giant
	_giant = 1 + int(game.progress.dex.get("maden:dip", 0))
	_count_layers()
	_from_layer = mini(_from_layer, _open_layers - 1) if was == _giant else 0
	_new_giant()
	_near.clear()
	if not quiet:
		if was != _giant:
			_paint.set_shader_parameter("pal", _new_paint().get_shader_parameter("pal"))
			shout("YENİ DEV: BU SEFER ETİ BAŞKA RENK", RetroUI.ACCENT_AMBER)
		play("asansor", 1.2)
	_report_finds()
	game.progress.save()


## Buluntu kartları dalışı kapatmasın: yüzeyde gösterilir.
func _later_note(entry: String) -> void:
	if not entry in _finds_later and int(game.progress.dex.get(id + ":" + entry, 0)) == 0:
		_finds_later.append(entry)


func _report_finds() -> void:
	for entry in _finds_later:
		note(entry, Vector2(320, 190))
	_finds_later.clear()


func _call_out(words: String, tint: Color) -> void:
	_title = words
	_title_tint = tint
	_title_age = 0.0


# ---------------------------------------------------------------- oynatarak ders

## İlk dalış: başlangıcın altı boşaltılır, öğretecek öbekler dizilir. Bu dalışta dev uyanmaz.
func _set_lesson_field() -> void:
	for item in _things:
		if item.at.y < 420.0 and absf(item.at.x - START.x) < 330.0:
			item.gone = true
	for n in range(_foes.size() - 1, -1, -1):
		if _foes[n].at.y < 460.0 and absf(_foes[n].at.x - START.x) < 380.0:
			_foes.remove_at(n)
	_lesson_teeth(Vector2(START.x + 90, 150), 5)
	_lesson_teeth(Vector2(START.x - 110, 250), 9)
	_lesson = 1


func _lesson_teeth(at: Vector2, count: int) -> void:
	for item in _things:
		if item.at.distance_to(at) < 60.0:
			item.gone = true
	for n in count:
		_thing(CUTTER if n % 3 == 2 else MILK, at + Vector2.from_angle(n * 2.4) * (5.0 + 9.0 * sqrt(float(n))))
	_near_left = 0.0


## Halkanın içindeki dişler üzerinden geçilip bittiyse yenileri dizilir.
func _lesson_ring(at: Vector2, r: float, count: int) -> void:
	_guide = Vector3(at.x, at.y, r)
	var left := 0
	for item in _things:
		left += int(not item.gone and item.kind <= KING and item.at.distance_to(at) < r)
	_ring_empty = _ring_empty + 1.0 / 60.0 if left < count - 2 else 0.0
	if _ring_empty > 0.9 and _pos.distance_to(at) > r * 0.7:
		_ring_empty = 0.0
		_glue_disc(at, r)
		_lesson_teeth(at, count)


func _step_lesson(delta: float) -> void:
	if _lesson >= 9:
		_lesson_words = ""
		return
	_lesson_age += delta
	var done := false
	match _lesson:
		1:
			_lesson_words = "FAREYİ ÇEVİR: MATKAP PEŞİNDEN GİDER"
			done = _trip > 260.0 and _lesson_age > 2.0
		2:
			_lesson_ring(Vector2(START.x + 90, 150), 44.0, 5)
			_lesson_words = "ÇİZGİYİ İZLE, DİŞLERİN ÇEVRESİNDE DÖN, KENDİ İZİNE DEĞ"
			done = _tally.teeth >= 3
		3:
			_lesson_ring(Vector2(START.x - 110, 250), 50.0, 9)
			_lesson_words = "BİR HALKADA NE KADAR ÇOK, O KADAR DEĞERLİ: 6 DİŞ BİRDEN"
			done = _tally.best >= 6 or _lesson_age > 45.0
		4:
			_guide.z = 0.0
			_lesson_words = "SOL TIK BASILI: TURBO. TURBOYLA MİKROBU EZERSİN"
			_saw_boost += delta * float(_boosting)
			done = _saw_boost > 0.6
		5:
			_lesson_words = "TAMAM! DEV UYANMADAN KES, SATIŞ KENDİLİĞİNDEN OLUR"
			done = _lesson_age > 2.6
	if done:
		_lesson += 1
		_lesson_age = 0.0
		play("al", 1.1)
		if _lesson == 6:
			_lesson = 9
			_guide.z = 0.0
			_lesson_words = ""
			_sleep = _sleep_max()
			game.progress.seen.append("maden_ders3")


# ---------------------------------------------------------------- robot

## Öbek seçer, çevresinde daire çizer; insan gibi biraz titrek.
func bot(delta: float) -> void:
	pad.clear()
	if _mode == REST:
		var best := 0
		for n in _open_layers:
			if _bite_rate(n) > 0.75:
				best = n
		_from_layer = best
		pad.tap = _top_age > 1.6
		return
	if _mode != DIVE:
		return
	_bot_left -= delta
	if _bot.is_empty() or _bot_left <= 0.0 or _tally.cuts != _bot.cuts:
		_bot = _bot_pick()
		_bot_left = 5.0
	var mid: Vector2 = _bot.at
	var gap := _pos - mid
	# Çembere teğet gider, dışarıdaysa içeri, içerideyse dışarı kırar.
	var off := clampf((gap.length() - _bot.r) / 40.0, -1.0, 1.0)
	var way: float = gap.angle() + _bot.side * (PI * 0.5 + 1.35 * off)
	var ahead := _pos + Vector2.from_angle(way) * 90.0
	pad.aim = _to(ahead) + Vector2(sin(clock * 3.1), cos(clock * 2.3)) * 6.0
	if quiet:
		_look = _pos - PORT.size * 0.5
		pad.aim = _to(ahead)
	pad.fire = _turbo > 0.55 and gap.length() > 130.0 or _lesson == 4
	if _cans > 0 and _dive_age > 6.0 and fmod(_dive_age, 5.0) < delta:
		pad.alt = true


func _bot_pick() -> Dictionary:
	var longest := _trail_most() / TAU * 0.82
	var best := {"at": _pos + Vector2.from_angle(randf() * TAU) * 80.0, "r": 40.0, "side": 1.0, "cuts": _tally.cuts}
	var top := 0.0
	if _guide.z > 0.0:
		best.at = Vector2(_guide.x, _guide.y)
		best.r = _guide.z
		return best
	for n in 26:
		if _near.is_empty():
			break
		var item := _near[randi() % _near.size()]
		if item.gone or item.kind in [COLA, ROCK]:
			continue
		var mid: Vector2 = item.at
		var r := maxf(item.rx, item.ry) + 24.0
		var worth: float = item.worth
		if item.rx <= 0.0:
			var sum := Vector2.ZERO
			var pals := 0
			for other in _near:
				if not other.gone and other.rx <= 0.0 and other.at.distance_to(item.at) < 46.0:
					sum += other.at
					pals += 1
			mid = sum / maxf(pals, 1.0)
			worth = 0.0
			r = 36.0
			for other in _near:
				if not other.gone and other.rx <= 0.0 and other.at.distance_to(mid) < 60.0:
					worth += other.worth
					r = maxf(r, minf(other.at.distance_to(mid) + 27.0 + _girth() * 0.4, 74.0))
		r = minf(r, longest)
		if mid.y < 40.0 or mid.x < r + EDGE or mid.x > WIDE - r - EDGE:
			continue
		var value := worth / (90.0 + mid.distance_to(_pos))
		if value > top:
			top = value
			best.at = mid
			best.r = r
	best.side = 1.0 if (_pos - best.at).cross(Vector2.from_angle(_head)) >= 0.0 else -1.0
	return best


## W3_IZ: robot ne yapıyor?
func trace() -> String:
	return "kip %d katman %d uyku %.0f seri %d iz %.0f kesim %d diş %d en %d şey %d" % [_mode, _layer_at(_pos.y), _sleep, _combo, _length, _tally.get("cuts", 0), _tally.get("teeth", 0), _tally.get("best", 0), _things.size()]
