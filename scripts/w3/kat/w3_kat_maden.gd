extends W3Kat
## ZİP MADENİ: yandan görünen kazı. WASD ile kaz, bagajı doldur, pil bitmeden vinçle çık. Derin ve dolu yük çok öder.
## Dünya yeri: x 0..504, y 0 yüzey, aşağısı artı. Ekrana _to() çevirir; TERS geliştirmesinde y aynalanır.

const NAME := "ZİP MADENİ"
const ICON := ["yarasa", 1, 0.6, 5]
const HOW: Array[String] = [
	"WASD ile kaz, bagajı doldur, pil bitmeden yüzeye dön.",
	"BOŞLUK: vinç yukarı çeker. Derin ve dolu yük kat kat öder.",
	"Sol tık: kanca, ışıktaki cevheri söker. Sağ tık: dinamit.",
	"Gürültü dolarsa solucan uyanır. Kuyruğu yumuşaktır, kaz.",
]
const GOAL := 170.0
const GOAL_TEXT := "Yüzeye çıkan cevher"
const BOARD: Array[Dictionary] = [
	{"id": "matkap", "name": "MATKAP", "text": "Toprağı daha hızlı deler. Uyarı etiketi söküldü.", "cost": 5.0, "grow": 1.55, "most": 10, "value": 0.22, "unit": "x", "sheet": "disket_bicak", "frame": 0},
	{"id": "bagaj", "name": "BAGAJ", "text": "Araca daha çok cevher sığar. Bagaj kapanmıyor, bağladık.", "cost": 6.0, "grow": 1.6, "most": 10, "value": 1.0, "unit": "+", "base": 6.0, "sheet": "cop", "frame": 0},
	{"id": "pil", "name": "PİL", "text": "Yerin altında daha uzun kalırsın.", "cost": 7.0, "grow": 1.5, "most": 10, "value": 4.0, "unit": "sn", "base": 30.0, "sheet": "hizlandirici", "frame": 0},
	{"id": "far", "name": "UZUN FAR", "text": "Işık ve kanca daha uzağa yetişir, kanca daha çabuk dolar.", "cost": 9.0, "grow": 1.5, "most": 7, "value": 0.14, "unit": "%", "sheet": "miknatis", "frame": 0},
	{"id": "deger", "name": "TARTI HİLESİ", "text": "Her cevher daha pahalıya gider. Tartıya basan parmak bizim.", "cost": 12.0, "grow": 1.7, "most": 10, "value": 0.2, "unit": "x", "sheet": "dis", "frame": 0},
	{"id": "vinc", "name": "VİNÇ VE KAPSÜL", "text": "Vinç hızlanır. İnerken kapsül ilk 3 satırı (her seviyede +3) delip geçer.", "cost": 15.0, "grow": 1.6, "most": 7, "value": 0.25, "unit": "x", "sheet": "kapan_el", "frame": 4},
	{"id": "dinamit", "name": "DİNAMİT", "text": "Her inişte daha çok dinamit. Fitili de kısalttık, hayırlısı.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 1.0, "unit": "+", "base": 1.0, "sheet": "hata", "frame": 0},
	{"id": "damar", "name": "DAMAR KOKUSU", "text": "Toprakta daha çok cevher çıkar, altın ve kalıntı sıklaşır.", "cost": 24.0, "grow": 1.65, "most": 8, "value": 0.12, "unit": "%", "sheet": "yaldiz", "frame": 0},
	{"id": "yarasa", "name": "AÇ YARASA", "text": "Matkabın ucuna yarasa bağla: çevreyi kendi kemirir, önce cevhere gider. Uçan yarasalar sana dokunmaz.", "cost": 60.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "yarasa", "frame": 1, "kind": "u", "bad": "Her 7. cevheri yutar. Geğirir de.", "need": 20.0},
	{"id": "obez", "name": "ŞİŞEN ARAÇ", "text": "Bagaj sınırı kalkar. Araç yük aldıkça büyür, büyüdükçe üç sıra birden kazar.", "cost": 140.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "inek", "frame": 0, "kind": "u", "bad": "Şiştikçe yavaşlar, pili daha hızlı içer.", "need": 45.0},
	{"id": "ters", "name": "TERS YERÇEKİMİ", "text": "Her ikinci inişte maden baş aşağı döner. Cevher 1.5 kat, dökülen cevher yüzeye kendi düşer.", "cost": 260.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "dosya", "frame": 2, "kind": "u", "bad": "Kayalar da yukarı düşer. Miden de.", "need": 75.0},
	{"id": "solucan", "name": "SOLUCAN EHLİYETİ", "text": "Solucanın sırtına değince binersin: 8 saniye sen sürersin, önüne geleni yer, hepsi bagaja.", "cost": 380.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "tohum", "frame": 0, "kind": "u", "bad": "Solucan iki kat sık uyanır. Ağız tarafı hâlâ ağız.", "need": 105.0},
	{"id": "salgin", "name": "PATLAYAN SALGIN", "text": "Mavi ekrana dönen cevher sönerken patlar, yanındakine bulaşır, o da patlar.", "cost": 600.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "virus", "frame": 0, "kind": "u", "bad": "Gürültü iki kat artar.", "need": 140.0},
	{"id": "sendika", "name": "MADENCİ SENDİKASI", "text": "Üç kâğıt işçi peşinden iner, kendi kazar, cevheri doğrudan yüzeye yollar.", "cost": 900.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "cikti", "frame": 0, "kind": "u", "bad": "Arada grev yaparlar. Yanlarına gidip özür dilemen gerekir.", "need": 180.0},
]
const DEX: Array[Dictionary] = [
	{"id": "zip", "name": ".ZIP", "text": "İçinden bir .zip daha çıktı.", "rare": 0, "sheet": "dosya", "frame": 0},
	{"id": "rar", "name": ".RAR", "text": "Deneme süresi 9.000 gün önce bitti.", "rare": 0, "sheet": "dosya", "frame": 3},
	{"id": "yedi", "name": ".7Z", "text": "Küçük, yoğun, kendini beğenmiş.", "rare": 1, "sheet": "dosya", "frame": 5},
	{"id": "sifreli", "name": "ŞİFRELİ ARŞİV", "text": "Şifre 1234'müş. Boşuna uğraştın.", "rare": 2, "sheet": "carpi", "frame": 0},
	{"id": "bozuk", "name": "BOZUK DİSK", "text": "Bazen beş para etmez, bazen beş kat eder.", "rare": 1, "sheet": "hata", "frame": 0},
	{"id": "altin", "name": "ALTIN SEKTÖR", "text": "Disk de olsa altın altındır.", "rare": 3, "sheet": "yaldiz", "frame": 0},
	{"id": "ram", "name": "RAM KRİSTALİ", "text": "Yalayınca pil doluyor. Nedenini sorma.", "rare": 1, "sheet": "yama", "frame": 0},
	{"id": "odev", "name": "1998 ÖDEVİ", "text": "Teslim tarihi biraz geçmiş.", "rare": 2, "sheet": "cikti", "frame": 0},
	{"id": "sonson", "name": "SON_SON_GERÇEK.ZIP", "text": "Yanında SON_SON_GERÇEK_2 de vardı.", "rare": 2, "sheet": "dosya", "frame": 1},
	{"id": "kemik", "name": "BULDOK'UN KEMİĞİ", "text": "Üstünde 'kime ne' yazıyor.", "rare": 3, "sheet": "buldok_k", "frame": 0},
	{"id": "corap", "name": "TEK ÇORAP.JPG", "text": "Diğer teki hiç indirilmemiş.", "rare": 3, "sheet": "tablo_raf", "frame": 0},
	{"id": "readme", "name": "BENİOKU.TXT", "text": "Yirmi yıldır kimse okumadı. Sen de okuma.", "rare": 2, "sheet": "dosya", "frame": 4},
	{"id": "bosluk", "name": "BOŞ KLASÖR", "text": "4 GB. İçi boş. Ağırlığı duygusal.", "rare": 4, "sheet": "dosya", "frame": 4},
	{"id": "dis", "name": "AKIL DİŞİ", "text": "Solucanın değil. Kimin olduğu araştırılıyor.", "rare": 4, "sheet": "dis", "frame": 0},
	{"id": "uyuyan", "name": "ZİP YARASASI", "text": "Fermuarı açık unutulmuş.", "rare": 1, "sheet": "yarasa", "frame": 1},
	{"id": "solucan", "name": "DİŞLİ SOLUCAN", "text": "Diskin tamamını okudu. Beğenmedi.", "rare": 4, "sheet": "tohum", "frame": 0},
	{"id": "gaz", "name": "SIKIŞMIŞ GAZ", "text": "Dosya fazla sıkıştırılınca böyle oluyor.", "rare": 1, "sheet": "tohum", "frame": 1},
	{"id": "islemci", "name": "KIZGIN İŞLEMCİ", "text": "Fanı 2011'de durmuş. O durmamış.", "rare": 2, "sheet": "yama", "frame": 1},
	{"id": "patron", "name": "SENDİKA TEMSİLCİSİ", "text": "Çay molası pazarlık konusu değil.", "rare": 3, "sheet": "cikti", "frame": 1},
	{"id": "dip", "name": "DEV FERMUAR", "text": "Açınca altından yeni bir maden çıktı. Mantıklı.", "rare": 5, "sheet": "tebrik", "frame": 0},
]
const RULES: Dictionary = {
	"yuvarla": {"name": "TOP CEVHER", "text": "Kırdığın cevher top olur, tünel açarak yuvarlanır, ezdiği toprağın cevherini de getirir."},
	"buyume": {"name": "HORMONLU DAMAR", "text": "Işığında bekleyen cevher şişer, üç katına kadar eder. İyice şişeni kırmak gürültü çıkarır."},
	"tekrar": {"name": "HAYALET KAZI", "text": "Kırdığın cevher az sonra hayalet olup bir daha gelir. Hayalet yer kaplamaz."},
	"bulasma": {"name": "MAVİ DAMAR", "text": "Cevher kırılınca yanındakiler mavi ekrana döner, zincirleme çözülüp sana uçar."},
	"kavga": {"name": "ARŞİV KAVGASI", "text": "Işıkta yan yana duran cevherler birbirine girer. Kazanan ötekini yutar, değeri toplanır."},
	"miknatis": {"name": "METAL HIRSI", "text": "Yakındaki cevherler topraktan kendileri sökülüp araca yapışır."},
	"yercekimsiz": {"name": "HAFİF YÜK", "text": "Kayalar düşmez, araç ve vinç hızlanır, bagaja sığmayan cevher yüzeye süzülüp kendi satılır."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "halat", "a": "vinc", "b": "bagaj", "name": "SÜPÜREN HALAT", "text": "Vinçle çıkarken yolun kenarındaki cevherler de sökülüp gelir."},
	{"id": "damardan", "a": "dinamit", "b": "damar", "name": "DAMARDAN DİNAMİT", "text": "Patlamayla çıkan cevher 1.5 kat eder."},
	{"id": "vitrin", "a": "far", "b": "deger", "name": "VİTRİN IŞIĞI", "text": "Kancayla sökülen cevher parlatılmış sayılır, 1.5 kat eder."},
	{"id": "kuduz", "a": "yarasa", "b": "salgin", "name": "KUDUZ YARASA", "text": "Yarasanın ısırdığı her yer mavi ekrana bulaşır."},
	{"id": "otobus", "a": "solucan", "b": "obez", "name": "SOLUCAN OTOBÜSÜ", "text": "Solucana 14 saniye binersin, topladığın cevher iki kat eder."},
	{"id": "tavan", "a": "ters", "b": "dinamit", "name": "TAVAN VURGUNU", "text": "Baş aşağı inişlerde +2 dinamit, dökülen cevher tam fiyat."},
	{"id": "mesai", "a": "sendika", "b": "pil", "name": "FAZLA MESAİ", "text": "İşçiler her cevherde sana 1.5 saniyelik pil getirir."},
	{"id": "grizu", "a": "dinamit", "b": "piyango:usta", "name": "GRİZU İKRAMİYESİ", "text": "Gaz cebi patlayınca üç cevher fışkırır. Yedide biri altındır."},
]
const BAKI: Dictionary = {
	"istif": {"need": "bagaj", "name": "SIRTTA TAŞIR", "text": "Baki de yüklenir: bagaj yarı yarıya büyür, vinç hiçbir şey düşüremez."},
	"hinc": {"need": "dinamit", "name": "KAN DAVASI", "text": "Sana dokunana Baki bedava dinamit fırlatır."},
	"uyku": {"need": "matkap", "name": "UYURGEZER KAZI", "text": "Elini çekince araç uykusunda en yakın cevhere kendi kazar."},
	"kibir": {"need": "far", "name": "TERTEMİZ ÇIKIŞ", "text": "Hiç darbe yemeden dolu çıkarsan alkış kopar, yük 1.6 kat eder."},
	"obur": {"need": "matkap", "name": "TOPRAK YİYEN", "text": "Topladığın her cevher matkabı %8 hızlandırır, iki katına kadar. Durunca acıkır."},
}

# ---------------------------------------------------------------- ölçüler
const COLS := 21
const ROWS := 64
const CELL := 24.0
const WIDE := COLS * CELL
const LEFT := 68.0
const MID := 191.0
const BAND := 12
const HALF := 9.0
const HOME := Vector2(WIDE * 0.5, -12.0)

enum { EMPTY, DIRT, ROCK, GAS, HOT, CORE }
enum { DIG, ROPE, DROP, RIDE }
enum { LOOSE, ROLL, FLY, FLOAT }

const ZIP := 1
const LOCKED := 4
const BROKEN := 5
const GOLD := 6
const RAM := 7
const RELIC := 8
const ORE_IDS: Array[String] = ["", "zip", "rar", "yedi", "sifreli", "bozuk", "altin", "ram", ""]
const ORE_WORTH: Array[float] = [0.0, 1.0, 1.6, 2.6, 5.0, 1.6, 6.0, 1.6, 6.0]
const ORE_TINT: Array[Color] = [Color.WHITE, Color("ffd04a"), Color("c98bff"), Color("f2f2ff"), Color("9fb4cc"), Color("ff7a8a"), Color("ffe36b"), Color("6dff9e"), Color("ffe9c4")]
## Katman başına cevher ağırlıkları.
const ORE_MIX: Array[Array] = [
	[10.0, 2.0, 0.0, 0.5, 1.0, 0.35, 1.0, 0.4], [7.0, 6.0, 1.0, 1.0, 1.5, 0.5, 1.2, 0.5], [4.0, 6.0, 4.0, 1.8, 2.0, 0.8, 1.2, 0.6],
	[2.0, 4.0, 6.0, 3.0, 2.0, 1.2, 1.2, 0.7], [1.0, 3.0, 6.0, 3.0, 2.0, 2.0, 1.4, 0.9],
]
const RELICS: Array[String] = ["odev", "sonson", "readme", "kemik", "corap", "bosluk", "dis"]
const BAND_NAMES: Array[String] = ["KARTON KATMANI", "ESKİ İNDİRMELER", "YEDEĞİN YEDEĞİ", "ŞİFRELİ BÖLGE", "KIZGIN ÇEKİRDEK"]
const BAND_HARD: Array[float] = [1.0, 1.6, 2.6, 4.2, 6.4]
const BAND_TINT: Array[Color] = [Color("a8693c"), Color("6a4fa3"), Color("2b7f86"), Color("a03a55"), Color("39405f")]
const NIGHT := Color("0d0a18")
const STEEL := Color("5b6484")
const STEEL_DARK := Color("363c58")
const STEEL_LIGHT := Color("93a0c4")
const BLUE_SCREEN := Color("3f7bff")

const EVENTS: Dictionary[String, Dictionary] = {
	"deprem": {"name": "DEPREM", "text": "Kayalar düşer, gizli damarlar açılır", "time": 11.0, "tint": Color("ff9a4a")},
	"arsiv": {"name": "ARŞİV KENDİNİ AÇTI", "text": "Duvarlardan dosya fışkırıyor, topla", "time": 11.0, "tint": Color("ffd84a")},
	"damar": {"name": "ALTIN DAMAR", "text": "Yakındaki toprak altına döndü, kaçmadan kaz", "time": 14.0, "tint": Color("ffe36b")},
	"kesinti": {"name": "ELEKTRİK KESİNTİSİ", "text": "Işık yok. Pil bitmez, cevher iki kat eder", "time": 13.0, "tint": Color("8fb0ff")},
	"sikisma": {"name": "YENİDEN SIKIŞTIRILIYOR", "text": "Tüneller kapanıyor, içi cevher dolu", "time": 12.0, "tint": Color("d79bff")},
	"goc": {"name": "YARASA GÖÇÜ", "text": "Kancala ya da matkapla: cepleri dolu", "time": 12.0, "tint": Color("e0b050")},
	"peri": {"name": "DİŞ PERİSİ", "text": "Yastık altı denetimi: kovala, diş saçıyor", "time": 13.0, "tint": Color("9fe6ff")},
}

# ---------------------------------------------------------------- durum
var _kind := PackedInt32Array()
var _hp := PackedFloat32Array()
var _ore := PackedInt32Array()
var _big := PackedFloat32Array()
var _lit: Array[int] = []
var _pos := HOME
var _face := Vector2.DOWN
var _mode := DIG
var _rush := 0.0
var _digging := false
var _spin := 0.0
var _idle := 0.0
var _fuel := 30.0
var _load: Array[Dictionary] = []
var _weight := 0
var _swallowed := 0
var _deep := 0
var _record := 0
var _band := 0
var _bombs := 1
var _clean := true
var _streak := 0
var _trip := 0
var _archive := 1
## Açılan madenler ve en derin yer, kattan çıkıp girince korunur.
static var _kept := Vector2i(1, 0)
static var _kept_for := 0
var _towed := false
var _safe := 0.0
var _noise := 0.0
var _hunger := 0.0
var _heat := 0.0
var _side := 1.0
var _side_goal := 1.0
var _cam := -24.0
var _pulse_left := 0.0
var _rule_left := 1.0
var _chew_left := 0.0
var _chain := 0
var _chain_left := 0.0
var _ride_left := 0.0
var _hook_left := 0.0
## {to, age, ore cell, bat}
var _hook := {}
var _lock := {}
var _worm := {}
var _fairy := {}
var _event := {}
var _next_event := 26.0
var _last_event := ""
var _event_beat := 0.0
var _vein: Array[int] = []
var _loose: Array[Dictionary] = []
var _falls: Array[Dictionary] = []
var _bats: Array[Dictionary] = []
var _sticks: Array[Dictionary] = []
var _fuses: Array[Dictionary] = []
var _blue: Array[Dictionary] = []
var _crew: Array[Dictionary] = []
## Yüzeyde satılmayı bekleyen: {ore, value}
var _belt: Array[Dictionary] = []
var _belt_left := 0.0
var _receipt := {}
var _sheet: ImageTexture
var _dark: GradientTexture2D
var _drawn := Vector2.ZERO
var _bot_goal := -1
var _bot_left := 0.0


func begin() -> void:
	if _kept_for == game.progress.get_instance_id():
		_archive = _kept.x
		_record = _kept.y
	_new_mine()
	_fuel = _fuel_max()
	_bombs = _bomb_max()
	if not quiet:
		_paint_sheet()
		_dark = GradientTexture2D.new()
		_dark.width = 256
		_dark.height = 256
		_dark.fill = GradientTexture2D.FILL_RADIAL
		_dark.fill_from = Vector2(0.5, 0.5)
		_dark.fill_to = Vector2(1.0, 0.5)
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.5, 0.78, 1.0])
		fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.6), Color(1, 1, 1, 1)])
		_dark.gradient = fade


## Yarıda bırakılan yük boşa gitmesin: çıkarken de satılır.
func finish() -> void:
	_kept = Vector2i(_archive, _record)
	_kept_for = game.progress.get_instance_id()
	var many := _mult() * (1.0 + up("deger"))
	for item in _load:
		game.earn(index, float(item.worth) * many)
	for item in _belt:
		game.earn(index, float(item.value) * (1.0 + up("deger")))


# ---------------------------------------------------------------- maden

func _new_mine() -> void:
	var size := COLS * ROWS
	_kind.resize(size)
	_hp.resize(size)
	_ore.resize(size)
	_big.resize(size)
	_kind.fill(DIRT)
	_ore.fill(0)
	_big.fill(1.0)
	_blue.clear()
	_falls.clear()
	_fuses.clear()
	_bats.clear()
	_loose.clear()
	_vein.clear()
	for i in size:
		var row := i / COLS
		var roll := randf()
		if row >= 60:
			_kind[i] = CORE if row < 62 and absi(i % COLS - COLS / 2) <= 2 else DIRT
		elif row >= 4 and roll < 0.035:
			_kind[i] = ROCK
		elif row >= 9 and roll < 0.055:
			_kind[i] = GAS
		elif row >= 25 and roll < 0.075 + 0.0008 * row:
			_kind[i] = HOT
		_harden(i)
	for i in COLS * 60:
		if _kind[i] == DIRT and randf() < 0.024 * (1.0 + up("damar")):
			_cluster(i)
	# İlk kazma boşa gitmesin.
	for spot: Vector2i in [Vector2i(10, 1), Vector2i(12, 3), Vector2i(8, 4), Vector2i(10, 6), Vector2i(13, 7)]:
		_set_ore(spot.y * COLS + spot.x, ZIP)
	for row in range(8, 58, 6):
		_cave(row + randi() % 4, 2 + randi() % (COLS - 6))


func _harden(i: int) -> void:
	var hard := BAND_HARD[_band_of(i / COLS)] * (1.0 + 0.25 * (_archive - 1))
	match _kind[i]:
		ROCK:
			hard *= 2.4
		GAS:
			hard *= 0.6
		HOT:
			hard *= 1.6
		CORE:
			hard *= 9.0
	_hp[i] = hard


func _cave(row: int, col: int) -> void:
	for x in range(col, col + 4):
		for y in range(row, row + 2):
			var i := y * COLS + x
			_kind[i] = EMPTY
			_ore[i] = 0
	for n in 2:
		_bats.append({"at": Vector2(col * CELL + 24.0 + n * 40.0, row * CELL + 13.0), "vel": Vector2.ZERO, "state": 0, "age": randf() * 4.0, "bag": 1})


func _cluster(from: int) -> void:
	var kind := _pick_ore(from / COLS)
	var count := 1 if kind in [LOCKED, GOLD, RAM, RELIC] else 1 + randi() % 3
	var at := from
	for n in count:
		_set_ore(at, kind)
		var next := at + [1, -1, COLS, -COLS][randi() % 4] as int
		if next >= 0 and next < COLS * 60 and absi(next % COLS - at % COLS) <= 1 and _kind[next] == DIRT:
			at = next


func _set_ore(i: int, kind: int) -> void:
	if _kind[i] == DIRT:
		_ore[i] = kind
		_big[i] = 1.0


func _pick_ore(row: int) -> int:
	var mix := ORE_MIX[_band_of(row)]
	var rich := luck() * (1.0 + up("damar"))
	var sum := 0.0
	for n in mix.size():
		sum += float(mix[n]) * (rich if n + 1 in [LOCKED, GOLD, RELIC] else 1.0)
	var roll := randf() * sum
	for n in mix.size():
		roll -= float(mix[n]) * (rich if n + 1 in [LOCKED, GOLD, RELIC] else 1.0)
		if roll <= 0.0:
			return n + 1
	return ZIP


func _band_of(row: int) -> int:
	return clampi(row / BAND, 0, 4)


func _cell(at: Vector2) -> int:
	var x := floori(at.x / CELL)
	var y := floori(at.y / CELL)
	return y * COLS + x if x >= 0 and x < COLS and y >= 0 and y < ROWS else -1


func _center(i: int) -> Vector2:
	return Vector2((i % COLS + 0.5) * CELL, (i / COLS + 0.5) * CELL)


func _solid(at: Vector2) -> bool:
	if at.y < 0.0:
		return false
	var i := _cell(at)
	return i < 0 or _kind[i] != EMPTY


## Yüzeye her çıkışta tüneller biraz kapanır, toprakta yeni cevher belirir.
func _refill() -> void:
	var rich := 0
	var dirt := 0
	var nests := {}
	for bat in _bats:
		if int(bat.state) == 0:
			for x in range(-1, 2):
				nests[_cell(bat.at + Vector2(x * CELL, 0))] = true
				nests[_cell(bat.at + Vector2(x * CELL, CELL))] = true
	for i in range(COLS * 2, COLS * 60):
		if _kind[i] == EMPTY and i % COLS != COLS / 2 and not nests.has(i) and randf() < 0.3:
			_kind[i] = DIRT
			_ore[i] = 0
			_harden(i)
		if _kind[i] == DIRT:
			dirt += 1
			if _ore[i] > 0:
				rich += 1
	var want := int(dirt * minf(0.16, 0.06 * (1.0 + up("damar")))) - rich
	for n in maxi(0, want / 2):
		var i := COLS * 2 + randi() % (COLS * 58)
		if _kind[i] == DIRT and _ore[i] == 0:
			_cluster(i)


# ---------------------------------------------------------------- güçler

func _cap() -> int:
	var cap := 6 + int(up("bagaj"))
	return int(cap * 1.5) if baki("istif") else cap


func _fuel_max() -> float:
	return 30.0 + up("pil")


func _bomb_max() -> int:
	return 1 + int(up("dinamit")) + (2 if combo("tavan") and _side_goal < 0.0 else 0)


func _light() -> float:
	return 92.0 * (1.0 + up("far")) * reach() * (0.55 if _is("kesinti") else 1.0)


func _hook_reach() -> float:
	return 84.0 * (1.0 + up("far")) * reach()


func _drill() -> float:
	return 2.0 * (1.0 + up("matkap")) * strength() * (1.0 + _hunger)


func _rope_speed() -> float:
	return 170.0 * (1.0 + up("vinc")) * swift() * (1.5 if rule("yercekimsiz") else 1.0)


func _fat() -> float:
	return 1.0 + clampf(float(_weight) / _cap() * 0.55, 0.0, 1.5) if has_up("obez") else 1.0


func _is(event: String) -> bool:
	return _event.get("id", "") == event


## Vinçle çıkmaya yetecek pil.
func _need() -> float:
	return maxf(0.0, _pos.y) / _rope_speed() * 0.7


## Derinlik çarpanı: sığda gezen az, dibe inen çok alır.
func _depth_gain(row: int) -> float:
	return 0.35 + 0.021 * row


## Şu an boşaltılsa yükün çarpanı.
func _mult() -> float:
	var fill := minf(float(_weight) / _cap(), 2.5)
	var worth := _depth_gain(_deep) * (1.0 + 0.5 * fill) * (1.0 + 0.08 * mini(_streak, 6)) * (1.0 + 0.25 * (_archive - 1))
	if baki("kibir") and _clean and fill >= 1.0:
		worth *= 1.6
	return worth


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	_side = move_toward(_side, _side_goal, delta * 5.0)
	_safe = maxf(0.0, _safe - delta)
	_hook_left -= delta
	_hunger = maxf(0.0, _hunger - delta * 0.05)
	_heat = maxf(0.0, _heat - delta)
	_chain_left -= delta
	if _chain_left <= 0.0:
		_chain = 0
	_step_event(delta)
	_pulse_left -= delta
	if _pulse_left <= 0.0:
		_pulse_left = 0.2
		_pulse()
	match _mode:
		DIG:
			_step_dig(delta)
		ROPE:
			_step_rope(delta)
		DROP:
			_step_drop(delta)
		RIDE:
			_step_ride(delta)
	_step_fuel(delta)
	_step_hook(delta)
	_step_lock(delta)
	_step_sticks(delta)
	_step_loose(delta)
	_step_falls(delta)
	_step_blue(delta)
	_step_bats(delta)
	_step_worm(delta)
	_step_crew(delta)
	_step_belt(delta)
	var look := maxf(-24.0, _pos.y + 22.0)
	_cam = lerpf(_cam, look, 1.0 - exp(-delta * 7.0))


func _step_dig(delta: float) -> void:
	_digging = false
	var way := pad.move
	way.y *= _side_goal
	if way.length() < 0.3:
		_idle += delta
		if baki("uyku") and _idle > 0.8:
			way = _dream()
	else:
		_idle = 0.0
	if pad.hop and _pos.y > 0.0:
		_mode = ROPE
		_towed = false
		play("zincir", 1.2)
		return
	if _pos.y < 0.0 and way.y > 0.3 and has_up("vinc") and _record > 4:
		_mode = DROP
		_pos.x = clampf(_pos.x, HALF, WIDE - HALF)
		play("roket", 1.2)
		return
	var axis := _axis(way)
	if axis == Vector2.ZERO:
		_rush = 0.0
		return
	if axis != _face:
		_rush = 0.0
		_face = axis
	_spin += delta * 9.0
	# Tünelin ortasına otur.
	var spot := Vector2((floorf(_pos.x / CELL) + 0.5) * CELL, (floorf(_pos.y / CELL) + 0.5) * CELL)
	if axis.x != 0.0:
		_pos.y = move_toward(_pos.y, spot.y, 130.0 * delta)
	elif _pos.y >= 0.0 or _solid(_pos + Vector2(0, CELL)):
		_pos.x = move_toward(_pos.x, spot.x, 130.0 * delta)
	var front := _pos + axis * (HALF + 3.0)
	if axis.x != 0.0 and (front.x < 0.0 or front.x > WIDE):
		return
	if axis.y < 0.0 and _pos.y <= HOME.y:
		return
	if _solid(front):
		_rush = maxf(0.0, _rush - delta * 5.0)
		var i := _cell(front)
		if i >= 0:
			_digging = true
			_spin += delta * 14.0
			_bore(i, _drill() * delta)
			if _fat() > 1.45:
				var side := Vector2(axis.y, axis.x) * CELL
				for n: float in [-1.0, 1.0]:
					var j := _cell(front + side * n)
					if j >= 0 and _kind[j] != EMPTY and _ore[j] != LOCKED:
						_bore(j, _drill() * delta * 0.8)
	else:
		_rush = minf(1.0, _rush + delta * 1.5)
		var speed := 84.0 * swift() * (1.0 + 1.9 * _rush) / (1.0 + 0.22 * (_fat() - 1.0)) * (1.4 if rule("yercekimsiz") else 1.0)
		_pos += axis * minf(speed * delta, 8.0)
		_pos.x = clampf(_pos.x, HALF, WIDE - HALF)
		_pos.y = clampf(_pos.y, HOME.y, ROWS * CELL - HALF)
	if has_up("yarasa"):
		_step_chew(delta)
	_arrive()


## Çapraz basılınca açık yolu, yoksa son yönü seçer.
func _axis(way: Vector2) -> Vector2:
	var hor := Vector2(signf(way.x), 0) if absf(way.x) > 0.3 else Vector2.ZERO
	var ver := Vector2(0, signf(way.y)) if absf(way.y) > 0.3 else Vector2.ZERO
	if hor == Vector2.ZERO or ver == Vector2.ZERO:
		return hor + ver
	var free_hor := not _solid(_pos + hor * 14.0)
	var free_ver := not _solid(_pos + ver * 14.0)
	if free_hor != free_ver:
		return hor if free_hor else ver
	return _face if _face == hor or _face == ver else ver


func _bore(i: int, power: float) -> void:
	if _ore[i] == LOCKED and _kind[i] == DIRT:
		if _lock.is_empty():
			_lock = {"cell": i, "turn": 0.0, "goal": randf() * TAU, "hits": 0, "miss": 0, "age": 0.0}
			play("kilit", 1.3, 200)
		return
	if _kind[i] == HOT:
		_heat = 0.3
		_fuel -= power / _drill() * _fuel_max() * 0.09
		if note("islemci", _to(_center(i))):
			shout("KIZGIN İŞLEMCİ: PİLİ YAKAR", Color("ff8a3c"))
	elif _kind[i] == GAS:
		_light_fuse(i, 0.55)
	_hp[i] -= power
	_noise += power / _drill() * (3.5 if i / COLS >= 8 else 0.0) * (2.0 if has_up("salgin") else 1.0)
	if not quiet and randf() < 0.35:
		fx.burst(_to(_pos + _face * 12.0), BAND_TINT[_band_of(i / COLS)], 1, 70.0, -_face * 40.0 * Vector2(1, _side))
	play("tirnak", 0.7 + 0.5 * randf(), 130, -9.0)
	if _hp[i] <= 0.0:
		_break(i, "matkap")


## Kare kırılır; içindeki cevher çıkar, kural ve kombolar burada başlar.
func _break(i: int, cause: String) -> void:
	var kind := _kind[i]
	if kind == EMPTY:
		return
	var ore := _ore[i]
	var big := _big[i]
	var at := _center(i)
	if kind == CORE:
		_open_core()
		return
	_kind[i] = EMPTY
	_ore[i] = 0
	_big[i] = 1.0
	if not quiet and _seen(at):
		fx.burst(_to(at), BAND_TINT[_band_of(i / COLS)], 5, 90.0)
	if kind == HOT:
		ore = GOLD if cause == "patlama" else RAM
	if kind == ROCK and randf() < 0.25:
		ore = _pick_ore(i / COLS)
	if ore == 0:
		play("et_1", 1.4, 60, -9.0)
		return
	var worth := big
	match cause:
		"patlama":
			worth *= 1.5 if combo("damardan") else 1.0
		"kanca":
			worth *= 1.5 if combo("vitrin") else 1.0
		"bulas":
			worth *= 1.0 + 0.08 * _chain
	if big > 2.2:
		_noise += 12.0
		jolt(3.0)
		fx.ring(_to(at), ORE_TINT[ore], 34.0)
	if _is("kesinti"):
		worth *= 2.0
	if _side_goal < 0.0:
		worth *= 1.5
	if _mode == RIDE and combo("otobus"):
		worth *= 2.0
	if cause == "isci":
		return
	if rule("yuvarla") and cause != "top" and ore != RELIC:
		_drop(at, ore, worth, ROLL, _face * 150.0, 4 + int(2.0 * rule_power()))
	else:
		_drop(at, ore, worth, FLY, Vector2.from_angle(randf() * TAU) * 60.0)
	if rule("tekrar"):
		_loose.append({"at": at, "vel": Vector2.ZERO, "ore": ore, "worth": worth * 0.5 * rule_power(), "mode": FLY, "age": -1.0, "free": true, "bite": 0})
	if rule("bulasma"):
		_infect(i, ore)


func _infect(from: int, ore: int) -> void:
	_chain += 1
	_chain_left = 1.2
	if _chain % 5 == 0:
		fx.word(_to(_center(from)), "ZİNCİR x%d" % _chain, BLUE_SCREEN.lightened(0.4), 12)
	for y in range(-1, 2):
		for x in range(-1, 2):
			var col := from % COLS + x
			var row := from / COLS + y
			if x == 0 and y == 0 or col < 0 or col >= COLS or row < 0 or row >= 60:
				continue
			var i := row * COLS + col
			if _kind[i] != DIRT or _ore[i] == LOCKED or _is_blue(i):
				continue
			if _ore[i] == ore or _ore[i] > 0 and randf() < 0.25 * rule_power():
				_blue.append({"cell": i, "left": 0.42})
			elif _ore[i] == 0 and randf() < 0.035 * rule_power():
				_ore[i] = ZIP
				_blue.append({"cell": i, "left": 0.6})


func _is_blue(i: int) -> bool:
	for item in _blue:
		if item.cell == i:
			return true
	return false


func _step_blue(delta: float) -> void:
	for n in range(_blue.size() - 1, -1, -1):
		_blue[n].left -= delta
		if _blue[n].left > 0.0:
			continue
		var i: int = _blue[n].cell
		_blue.remove_at(n)
		if _kind[i] != DIRT:
			continue
		play("bulas", 1.0 + minf(_chain, 14) * 0.05, 50)
		_break(i, "bulas")
		if has_up("salgin") and _fuses.size() < 12:
			_boom(_center(i), 1.15, "salgin")


func _drop(at: Vector2, ore: int, worth: float, mode: int, vel := Vector2.ZERO, bite := 0) -> void:
	if _loose.size() > 90:
		_loose.pop_front()
	_loose.append({"at": at, "vel": vel, "ore": ore, "worth": worth, "mode": mode, "age": 0.0, "free": false, "bite": bite})


func _step_loose(delta: float) -> void:
	var room_left := has_up("obez") or _weight < _cap() or _mode == RIDE
	var pull := 42.0 * reach() * (2.4 if rule("miknatis") else 1.0)
	for n in range(_loose.size() - 1, -1, -1):
		var item := _loose[n]
		item.age += delta
		var age: float = item.age
		if age < 0.0:
			continue
		var at: Vector2 = item.at
		var vel: Vector2 = item.vel
		var gap := _pos - at
		match int(item.mode):
			ROLL:
				at += vel * delta
				var hit := _cell(at + vel.normalized() * 6.0)
				if at.x < 4.0 or at.x > WIDE - 4.0 or at.y < 0.0 or age > 1.4 or int(item.bite) <= 0:
					item.mode = FLY
					item.age = 0.0
				elif hit >= 0 and _kind[hit] in [DIRT, ROCK] and _ore[hit] != LOCKED:
					item.bite = int(item.bite) - 1
					_break(hit, "top")
			FLY:
				vel = vel.lerp(gap.normalized() * (150.0 + 420.0 * age), 1.0 - exp(-delta * 9.0))
				at += vel * delta
				if gap.length() < 15.0 or age > 2.5:
					if _take(item):
						_loose.remove_at(n)
						continue
					item.mode = FLOAT if rule("yercekimsiz") else LOOSE
					item.age = 0.0
					vel = Vector2(randf_range(-40, 40), -50)
			FLOAT:
				at += Vector2(sin(clock * 2.0 + at.x) * 14.0, -70.0) * delta
			LOOSE:
				var weight := 1.0 if _side_goal > 0.0 else -1.0
				vel.y += 320.0 * weight * delta
				vel.x *= 1.0 - 2.0 * delta
				var next := at + vel * delta
				if _solid(next) and not _solid(at):
					vel = Vector2(vel.x * -0.3, vel.y * -0.2)
				elif next.y > 0.0 and _solid(at):
					at.y += 60.0 * weight * delta if _side_goal < 0.0 else 0.0
					vel = Vector2.ZERO
				else:
					at = next
				if gap.length() < pull and age > 0.35 and room_left:
					item.mode = FLY
					item.age = 0.0
				elif age > 45.0:
					_loose.remove_at(n)
					continue
		at.x = clampf(at.x, 4.0, WIDE - 4.0)
		if at.y < -6.0 and item.mode != FLY:
			# Kendi başına yüzeye çıkan da satılır.
			_sell(int(item.ore), float(item.worth) * (1.0 if item.mode == FLOAT else (1.0 if combo("tavan") else 0.7)) * _depth_gain(_deep))
			_loose.remove_at(n)
			continue
		item.at = at
		item.vel = vel


func _take(item: Dictionary) -> bool:
	var ore: int = item.ore
	if not item.free:
		if not has_up("obez") and _mode != RIDE and _weight >= _cap():
			if randf() < 0.3:
				fx.word(_to(_pos) - Vector2(0, 14), "BAGAJ DOLU", RetroUI.ACCENT_RED, 10)
			play("ret", 1.2, 700)
			return false
		if has_up("yarasa"):
			_swallowed += 1
			if _swallowed % 7 == 0:
				fx.word(_to(_pos), "HAP!", Color("e0b050"), 12)
				play("yarasa", 0.7, 200)
				return true
		_weight += 1
	var entry := ORE_IDS[ore] if ore != RELIC else RELICS[randi() % RELICS.size()]
	if note(entry, _to(_pos)):
		fx.ring(_to(_pos), ORE_TINT[ore], 46.0)
	if ore == RAM:
		_fuel = minf(_fuel_max(), _fuel + _fuel_max() * 0.14)
		fx.word(_to(_pos), "PİL +", RetroUI.ACCENT_GREEN, 11)
	_load.append({"ore": ore, "worth": float(item.worth) * ORE_WORTH[ore] * (randf_range(0.5, 4.0) if ore == BROKEN else 1.0), "free": item.free})
	if baki("obur"):
		_hunger = minf(1.0, _hunger + 0.08)
	score("cevher")
	fx.burst(_to(_pos), ORE_TINT[ore], 5, 80.0)
	play("zipac" if ore == ZIP else "dll_al", 1.0 + 0.04 * minf(_weight, 16), 40)
	if _weight == _cap() and not has_up("obez"):
		fx.word(_to(_pos) - Vector2(0, 16), "BAGAJ DOLU: +%50", RetroUI.ACCENT_AMBER, 13, 1.2)
		play("yuzde")
	return true


# ---------------------------------------------------------------- yüzey, vinç, kapsül

func _arrive() -> void:
	if _pos.y > -4.0:
		return
	if _load.is_empty() and _deep == 0:
		return
	var many := _mult()
	var sum := 0.0
	for item in _load:
		var value: float = float(item.worth) * many
		sum += value
		_sell(int(item.ore), value)
	if not _load.is_empty():
		var full := _weight >= _cap()
		_receipt = {"left": 3.4, "count": _load.size(), "many": many, "deep": _deep, "full": full, "clean": _clean, "sum": sum * (1.0 + up("deger"))}
		play("ileri")
		if _clean and full:
			_streak += 1
		if baki("kibir") and _clean and full:
			shout("ALKIŞ! TERTEMİZ ÇIKIŞ", W3Forms.tint("kibir"))
			play("buldok_0")
	if not _clean:
		_streak = 0
	_load.clear()
	_weight = 0
	_deep = 0
	_clean = true
	_noise *= 0.8
	_fuel = _fuel_max()
	_trip += 1
	_towed = false
	_refill()
	if has_up("ters"):
		_side_goal = -1.0 if _trip % 2 == 1 else 1.0
		if _side_goal < 0.0:
			shout("MADEN BAŞ AŞAĞI", Color("b8c4ff"))
			play("sihir")
	_bombs = _bomb_max()


func _sell(ore: int, value: float) -> void:
	_belt.append({"ore": ore, "value": value})
	_belt_left = minf(_belt_left, 0.05)


func _step_belt(delta: float) -> void:
	if not _receipt.is_empty():
		_receipt.left -= delta
		if _receipt.left <= 0.0:
			_receipt = {}
	if _belt.is_empty():
		return
	_belt_left -= delta
	if _belt_left > 0.0:
		return
	_belt_left = 0.8 / maxf(6.0, _belt.size())
	var item: Dictionary = _belt.pop_front()
	var at := _to(Vector2(WIDE * 0.5 + 92.0, -22.0))
	at.y = clampf(at.y, 40.0, 340.0)
	pay(at, float(item.value) * (1.0 + up("deger")), int(item.ore) in [GOLD, RELIC, LOCKED])
	feat()


func _step_rope(delta: float) -> void:
	_rush = 0.0
	_pos.y -= _rope_speed() * (1.3 if _towed else 1.0) * delta
	_pos.x = lerpf(_pos.x, HOME.x, delta * 1.5) if _pos.y < 60.0 else _pos.x
	if not _towed and pad.hop:
		_mode = DIG
		_pos.x = clampf(_pos.x, HALF, WIDE - HALF)
		return
	if combo("halat"):
		for x in range(-1, 2):
			var i := _cell(_pos + Vector2(x * CELL, -6.0))
			if i >= 0 and _ore[i] > 0 and _ore[i] != LOCKED:
				_break(i, "vinc")
	play("zincir", 1.6, 220, -8.0)
	if _pos.y <= HOME.y:
		_pos.y = HOME.y
		_mode = DIG
		play("kon")
		_arrive()


func _step_drop(delta: float) -> void:
	_face = Vector2.DOWN
	_pos.y += 360.0 * delta
	var stop := minf(3.0 * lv("vinc"), _record - 1.0) * CELL
	var i := _cell(_pos + Vector2(0, 8.0))
	if i >= 0 and _kind[i] != EMPTY:
		if _ore[i] == LOCKED or _kind[i] == GAS:
			_mode = DIG
			return
		_break(i, "kapsul")
	if _pos.y >= stop or pad.move.y * _side_goal < -0.3:
		_mode = DIG
		jolt(4.0)
		fx.dust(_to(_pos + Vector2(0, 10)), 0.0, 8)
		play("kon", 0.8)


func _step_fuel(delta: float) -> void:
	if _pos.y < 0.0:
		_fuel = _fuel_max()
		return
	var row := int(_pos.y / CELL)
	if row > _deep:
		_deep = row
		_record = maxi(_record, row)
	if _band_of(row) != _band:
		var sink := _band_of(row) > _band
		_band = _band_of(row)
		if sink:
			shout(BAND_NAMES[_band], BAND_TINT[_band].lightened(0.45))
	if _is("kesinti") or _mode == RIDE:
		return
	var thirst := 0.55 if _mode == DIG and not _digging and _rush == 0.0 else (0.7 if _mode == ROPE else 1.0)
	_fuel -= delta * thirst * (1.0 + 0.3 * (_fat() - 1.0))
	if _fuel < _need() + 3.0 and _mode == DIG:
		play("cakis_uyari", 1.2, 900, -6.0)
	if _fuel <= 0.0:
		_fuel = 0.0
		if _mode != ROPE or not _towed:
			_tow()


## Pil bitti: vinç gelir, yükün bir kısmı dökülür (sonraki inişte bulunur).
func _tow() -> void:
	_mode = ROPE
	_towed = true
	_lock = {}
	shout("PİL BİTTİ: VİNÇ GELDİ", RetroUI.ACCENT_RED)
	play("zincir_kop")
	if baki("istif"):
		return
	_clean = false
	_spill(ceili(_weight * 0.4))


func _spill(count: int) -> void:
	for n in count:
		for k in range(_load.size() - 1, -1, -1):
			if not _load[k].free:
				var item: Dictionary = _load[k]
				_load.remove_at(k)
				_weight -= 1
				_drop(_pos, int(item.ore), float(item.worth) / ORE_WORTH[int(item.ore)], LOOSE, Vector2(randf_range(-90, 90), -110))
				break


func _hurt(share: float, from: Vector2) -> void:
	if _safe > 0.0 or _mode == RIDE:
		return
	_safe = 0.9
	_clean = false
	_fuel -= _fuel_max() * share
	ouch(_to(_pos), 0.01)
	jolt(6.0, 0.25)
	fx.burst(_to(_pos), RetroUI.ACCENT_RED, 10)
	fx.word(_to(_pos), "PİL -", RetroUI.ACCENT_RED, 11)
	if baki("hinc"):
		_sticks.append({"at": _pos, "vel": (from - _pos).normalized() * 190.0, "fuse": 0.35, "free": true})
		fx.word(_to(_pos) - Vector2(0, 18), "SEN KİMSİN!", W3Forms.tint("hinc"), 12)


# ---------------------------------------------------------------- kanca, kilit, dinamit

func _aim_spot() -> Vector2:
	return Vector2(pad.aim.x - LEFT, _cam + (pad.aim.y - MID) * _side_goal)


func _step_hook(delta: float) -> void:
	if not _hook.is_empty():
		_hook.age += delta
		if _hook.age >= 0.22:
			_hook = {}
	if not _lock.is_empty() or not (pad.fire or pad.tap) or _hook_left > 0.0 or _pos.y < 0.0:
		return
	var aim := _aim_spot()
	var far := _hook_reach()
	for bat in _bats:
		if int(bat.state) != 2 and (bat.at as Vector2).distance_to(aim) < 26.0 and (bat.at as Vector2).distance_to(_pos) < far:
			_throw_hook(bat.at)
			_kill_bat(bat)
			return
	for man in _crew:
		if man.strike > 0.0 and (man.at as Vector2).distance_to(aim) < 24.0:
			man.strike = 0.0
			_throw_hook(man.at)
			return
	if not _worm.is_empty() and (_worm.at as Vector2).distance_to(aim) < 40.0 and _pos.distance_to(_worm.at) < far:
		_throw_hook(_worm.at)
		_wound(1.0, _worm.at)
		return
	var pick := -1
	var low := 34.0
	for i in _lit:
		var gap := _center(i).distance_to(aim)
		if _ore[i] > 0 and gap < low and _center(i).distance_to(_pos) < far:
			low = gap
			pick = i
	if pick < 0:
		if pad.tap:
			_throw_hook(_pos + (aim - _pos).limit_length(far))
			_hook_left = 0.35
		return
	_throw_hook(_center(pick))
	if _ore[pick] == LOCKED:
		fx.word(_to(_center(pick)), "KİLİTLİ: YANINA GİT", ORE_TINT[LOCKED], 9)
		_hook_left = 0.5
		return
	_break(pick, "kanca")


func _throw_hook(to: Vector2) -> void:
	_hook = {"to": to, "age": 0.0}
	_hook_left = 2.2 / (1.0 + up("far")) / swift()
	play("cirt", 1.5)


## Şifreli arşiv: ibre yeşildeyken sol tık, üç kere. Kusursuzu iki kat öder.
func _step_lock(delta: float) -> void:
	if _lock.is_empty():
		return
	var i: int = _lock.cell
	_lock.age += delta
	_lock.turn = fmod(float(_lock.turn) + delta * (3.6 + 0.9 * int(_lock.hits)), TAU)
	if _pos.distance_to(_center(i)) > 44.0 or _ore[i] != LOCKED or _mode != DIG:
		_lock = {}
		return
	if not pad.tap:
		return
	if absf(angle_difference(_lock.turn, _lock.goal)) < 0.5:
		_lock.hits += 1
		_lock.goal = randf() * TAU
		play("cit", 1.0 + 0.2 * int(_lock.hits))
		fx.ring(_to(_center(i)), RetroUI.ACCENT_GREEN, 26.0)
		if int(_lock.hits) >= 3:
			var perfect := int(_lock.miss) == 0
			_big[i] *= 2.0 if perfect else 1.0
			_lock = {}
			_hook_left = 0.3
			fx.word(_to(_center(i)), "ŞİFRE 1234: x2" if perfect else "AÇILDI", RetroUI.ACCENT_GREEN, 13)
			play("kafes", 1.3)
			_break(i, "kilit")
	else:
		_lock.miss += 1
		_noise += 7.0
		play("ret", 0.8)
		jolt(2.0)
		fx.word(_to(_center(i)), "YANLIŞ", RetroUI.ACCENT_RED, 10)


func _step_sticks(delta: float) -> void:
	if pad.alt and _pos.y > 0.0 and _mode != ROPE:
		if _bombs > 0:
			_bombs -= 1
			_sticks.append({"at": _pos, "vel": (_aim_spot() - _pos).limit_length(100.0) * 2.4, "fuse": 0.7, "free": false})
			play("atil")
		else:
			fx.word(_to(_pos), "DİNAMİT YOK", RetroUI.TEXT_DIM, 9)
			play("ret", 1.0, 200)
	for n in range(_sticks.size() - 1, -1, -1):
		var item := _sticks[n]
		item.fuse -= delta
		var vel: Vector2 = item.vel
		if not rule("yercekimsiz"):
			vel.y += 260.0 * delta * _side_goal
		var next: Vector2 = item.at + vel * delta
		if _solid(next):
			vel = Vector2.ZERO
		else:
			item.at = next
		item.vel = vel
		if item.fuse <= 0.0:
			_sticks.remove_at(n)
			_boom(item.at, 2.1 * reach(), "baki" if item.free else "patlama")
	for n in range(_fuses.size() - 1, -1, -1):
		_fuses[n].left -= delta
		if _fuses[n].left <= 0.0:
			var i: int = _fuses[n].cell
			_fuses.remove_at(n)
			if _kind[i] == GAS:
				_kind[i] = EMPTY
				note("gaz", _to(_center(i)))
				_boom(_center(i), 2.3, "gaz")
				if combo("grizu"):
					for k in 3:
						_drop(_center(i), GOLD if randi() % 7 == 0 else _pick_ore(i / COLS), 1.0, LOOSE, Vector2(randf_range(-120, 120), randf_range(-160, -40)))


func _light_fuse(i: int, wait: float) -> void:
	for item in _fuses:
		if item.cell == i:
			return
	_fuses.append({"cell": i, "left": wait})
	play("sis", 1.4, 100)


func _boom(at: Vector2, radius: float, cause: String) -> void:
	var small := cause == "salgin"
	_noise += (2.0 if small else 9.0)
	jolt(3.0 if small else 8.0, 0.2)
	play("patla", 1.5 if small else 1.0, 60, -6.0 if small else 0.0)
	fx.ring(_to(at), Color("ffb84a") if not small else BLUE_SCREEN, radius * CELL, 0.35)
	fx.burst(_to(at), Color("ff9a3c") if not small else BLUE_SCREEN, 8 if small else 24, 190.0)
	var span := ceili(radius)
	for y in range(-span, span + 1):
		for x in range(-span, span + 1):
			if Vector2(x, y).length() > radius:
				continue
			var i := _cell(at + Vector2(x, y) * CELL)
			if i < 0 or _kind[i] == EMPTY:
				continue
			match _kind[i]:
				GAS:
					_light_fuse(i, 0.16)
				CORE:
					_hp[i] -= 6.0 * strength()
					if _hp[i] <= 0.0:
						_break(i, "patlama")
						return
				_:
					_break(i, "patlama")
	if small:
		return
	for bat in _bats:
		if int(bat.state) != 2 and (bat.at as Vector2).distance_to(at) < radius * CELL + 10.0:
			_kill_bat(bat)
	if not _worm.is_empty() and _worm_near(at, radius * CELL):
		_wound(4.0, at)
	if cause != "baki" and _pos.distance_to(at) < radius * CELL * 0.75:
		_hurt(0.1, at)


# ---------------------------------------------------------------- düşen kaya, kurallar

func _pulse() -> void:
	_lit.clear()
	var light := _light()
	var top := clampi(int(_pos.y / CELL) - 8, 0, ROWS - 1)
	var low := clampi(int(_pos.y / CELL) + 9, 0, ROWS - 1)
	var down := 1 if _side_goal > 0.0 else -1
	for i in range(top * COLS, low * COLS):
		if _ore[i] > 0 and _center(i).distance_to(_pos) < light:
			_lit.append(i)
			if rule("buyume") and _big[i] < 3.0:
				_big[i] = minf(3.0, _big[i] + 0.035 * rule_power())
		elif _kind[i] == ROCK and not rule("yercekimsiz"):
			var under := i + COLS * down
			if under >= 0 and under < _kind.size() and _kind[under] == EMPTY and _falls.size() < 24:
				_kind[i] = EMPTY
				_falls.append({"at": _center(i), "vel": 0.0, "wait": 0.55})
	_rule_left -= 0.2
	if _rule_left > 0.0 or _lit.is_empty() or _pos.y < 0.0:
		return
	_rule_left = 1.0 / rule_power()
	if rule("miknatis"):
		var close := _nearest(_lit, 78.0)
		if close >= 0 and _ore[close] != LOCKED and (_weight < _cap() or has_up("obez")):
			fx.spores(_to(_center(close)), _to(_pos), Color("ff7fb0"))
			_break(close, "miknatis")
	if rule("kavga"):
		for n in 8:
			var i := _lit[randi() % _lit.size()]
			var j := i + [1, -1, COLS, -COLS][randi() % 4] as int
			if j >= 0 and j < _ore.size() and absi(j % COLS - i % COLS) <= 1 and _ore[i] > 0 and _ore[j] > 0 and _ore[i] != LOCKED and _ore[j] != LOCKED:
				var sum := _big[i] * ORE_WORTH[_ore[i]] + _big[j] * ORE_WORTH[_ore[j]]
				_big[i] = minf(6.0, sum * 1.35 / ORE_WORTH[_ore[i]])
				_ore[j] = 0
				fx.burst(_to(_center(i)), Color("ff5c5c"), 12)
				fx.word(_to(_center(i)), "GÜM! x%.1f" % _big[i], Color("ff8a8a"), 11)
				play("tokat")
				break


func _nearest(list: Array[int], reach_to: float) -> int:
	var pick := -1
	var low := reach_to
	for i in list:
		var gap := _center(i).distance_to(_pos)
		if gap < low and _ore[i] > 0:
			low = gap
			pick = i
	return pick


func _step_falls(delta: float) -> void:
	var down := _side_goal
	for n in range(_falls.size() - 1, -1, -1):
		var item := _falls[n]
		if item.wait > 0.0:
			item.wait -= delta
			continue
		item.vel = minf(item.vel + 620.0 * delta, 340.0)
		var at: Vector2 = item.at
		at.y += item.vel * down * delta
		item.at = at
		if at.distance_to(_pos) < 18.0 and _mode != RIDE:
			if _safe <= 0.0 and _mode == DIG:
				fx.word(_to(_pos), "GÖÇÜK!", RetroUI.ACCENT_RED, 13)
				_spill(1)
			_hurt(0.12, at)
			_shatter(n)
			continue
		var hit := false
		for bat in _bats:
			if int(bat.state) != 2 and (bat.at as Vector2).distance_to(at) < 18.0:
				_kill_bat(bat)
				hit = true
		if not _worm.is_empty() and _worm_near(at, 16.0):
			_wound(5.0, at)
			hit = true
		if hit:
			_shatter(n)
			continue
		var under := _cell(at + Vector2(0, down * 13.0))
		if at.y < 0.0 or under < 0:
			_shatter(n)
		elif _kind[under] != EMPTY:
			var here := _cell(at)
			play("kon", 0.6)
			fx.dust(_to(at + Vector2(0, 10)), 0.0, 5)
			_falls.remove_at(n)
			if here >= 0 and _kind[here] == EMPTY and here != _cell(_pos):
				_kind[here] = ROCK
				_harden(here)


func _shatter(n: int) -> void:
	fx.burst(_to(_falls[n].at), Color("8b8fa8"), 10)
	play("et_2", 0.7)
	_falls.remove_at(n)


# ---------------------------------------------------------------- aç yarasa, uyurgezer

func _step_chew(delta: float) -> void:
	_chew_left -= delta
	if _chew_left > 0.0 or _pos.y < 0.0:
		return
	_chew_left = 0.5 / (1.0 + 0.5 * up("matkap")) * BAND_HARD[_band_of(int(_pos.y / CELL))] / 1.6
	var pick := _nearest(_lit, 58.0)
	if pick < 0 or _ore[pick] == LOCKED:
		pick = _cell(_pos + Vector2(randi_range(-1, 1), randi_range(-1, 1)) * CELL)
	if pick >= 0 and _kind[pick] in [DIRT, ROCK] and _ore[pick] != LOCKED:
		_hook = {"to": _center(pick), "age": 0.0, "bat": true}
		var had := _ore[pick]
		_break(pick, "yarasa")
		if combo("kuduz"):
			_infect(pick, had)


## UYKU: en yakın cevhere, yoksa aşağı. Pil azalınca vinci de çeker.
func _dream() -> Vector2:
	if _pos.y > 0.0 and (_fuel < _need() + 3.0 or _weight >= _cap() and not has_up("obez") or _weight >= _cap() * 2):
		_mode = ROPE
		_towed = false
		return Vector2.ZERO
	return _way_to_ore(150.0)


func _way_to_ore(far: float) -> Vector2:
	var pick := -1
	var low := far
	for i in _lit:
		var gap := _center(i) - _pos
		var cost := absf(gap.x) + absf(gap.y) + (30.0 if gap.y < -12.0 else 0.0)
		if cost < low and _ore[i] > 0 and _ore[i] != LOCKED:
			low = cost
			pick = i
	if pick < 0:
		var front := _cell(_pos + Vector2(0, CELL))
		if front >= 0 and _kind[front] in [HOT, GAS] and _pos.y > 0.0:
			return Vector2(1.0 if _pos.x < WIDE * 0.5 else -1.0, 0.0)
		return Vector2.DOWN
	var to := _center(pick) - _pos
	return Vector2(signf(to.x), 0) if absf(to.x) > 8.0 else Vector2(0, signf(to.y))


# ---------------------------------------------------------------- yarasalar

func _kill_bat(bat: Dictionary) -> void:
	bat.state = 2
	bat.age = 0.0
	bat.vel = Vector2(randf_range(-50, 50), -110.0)
	note("uyuyan", _to(bat.at))
	score("yarasa")
	play("ol", 1.2)
	fx.burst(_to(bat.at), Color("e0b050"), 12)
	for n in int(bat.bag):
		_drop(bat.at, ZIP if n == 0 else _pick_ore(int(_pos.y / CELL)), 1.0, FLY, Vector2(randf_range(-90, 90), -90))


func _step_bats(delta: float) -> void:
	for n in range(_bats.size() - 1, -1, -1):
		var bat := _bats[n]
		bat.age += delta
		var at: Vector2 = bat.at
		var vel: Vector2 = bat.vel
		var gap := _pos - at
		match int(bat.state):
			0:
				if gap.length() < 52.0 and _pos.y > 0.0:
					bat.state = 1
					bat.age = 0.0
					play("yarasa")
					fx.word(_to(at), "?!", Color("e0b050"), 13)
			1:
				var goal := gap.normalized() * 74.0
				if has_up("yarasa") or bat.age < 0.0:
					goal = -goal if gap.length() < 90.0 else Vector2.ZERO
				vel = vel.lerp(goal + Vector2(sin(clock * 5.0 + n), cos(clock * 7.0 + n)) * 34.0, 1.0 - exp(-delta * 3.0))
				at += vel * delta
				if gap.length() < 15.0:
					if _digging or _rush > 0.1 and _face.dot(-gap.normalized()) > 0.4:
						_kill_bat(bat)
						continue
					elif bat.age > 0.5 and not has_up("yarasa"):
						_hurt(0.05, at)
						bat.age = -1.6
				elif gap.length() > 340.0:
					bat.state = 0
					bat.vel = Vector2.ZERO
			2:
				vel.y += 380.0 * delta
				at += vel * Vector2(1, _side_goal) * delta
				if bat.age > 0.8:
					_bats.remove_at(n)
					continue
			3:
				at += (vel + Vector2(0, sin(clock * 6.0 + n) * 40.0)) * delta
				if gap.length() < 17.0 and (_digging or _rush > 0.05):
					_kill_bat(bat)
					continue
				if at.x < -40.0 or at.x > WIDE + 40.0:
					_bats.remove_at(n)
					continue
		bat.at = at
		bat.vel = vel


# ---------------------------------------------------------------- solucan

func _wake_worm() -> void:
	var side := -1.0 if randf() < 0.5 else 1.0
	var from := Vector2(WIDE * 0.5 + side * (WIDE * 0.5 + 30.0), _pos.y + randf_range(20.0, 90.0))
	var trail: Array[Vector2] = []
	for n in 90:
		trail.append(from + Vector2(side * n * 1.6, 0))
	_worm = {"at": from, "turn": PI if side > 0.0 else 0.0, "trail": trail, "hp": 9.0 + 3.0 * _band, "full": 9.0 + 3.0 * _band, "left": 16.0, "flee": 0.0, "parts": 11, "flash": 0.0}
	_noise = 0.0
	shout("SOLUCAN UYANDI", Color("ff7a9a"))
	jolt(6.0, 0.5)
	play("ofke", 1.1)


func _part(n: int) -> Vector2:
	var trail: Array[Vector2] = _worm.trail
	return trail[mini(n * 8, trail.size() - 1)]


func _worm_near(at: Vector2, far: float) -> bool:
	for n in int(_worm.parts):
		if _part(n).distance_to(at) < far + 8.0:
			return true
	return false


func _wound(amount: float, at: Vector2) -> void:
	_worm.hp -= amount * strength()
	_worm.flash = 0.15
	play("et_0", 0.8, 80)
	fx.burst(_to(at), Color("ff7a9a"), 6)
	if _worm.hp > 0.0:
		return
	note("solucan", _to(_worm.at))
	shout("SOLUCAN GERİ DÖNÜŞÜME GİTTİ", RetroUI.ACCENT_GREEN)
	jolt(10.0, 0.4)
	play("dovus_ol")
	score("solucan")
	for n in int(_worm.parts):
		fx.burst(_to(_part(n)), Color("ff7a9a"), 6)
		if n < 7:
			_drop(_part(n), GOLD if n == 0 else _pick_ore(int(_pos.y / CELL)), 1.0, LOOSE, Vector2(randf_range(-70, 70), -80))
	pay(_to(_worm.at), 5.0 * _depth_gain(_deep) * (1.0 + up("deger")), true)
	_worm = {}


func _step_worm(delta: float) -> void:
	if _worm.is_empty():
		if _noise >= 100.0 / (2.0 if has_up("solucan") else 1.0) and _mode == DIG and _pos.y > 9.0 * CELL:
			_wake_worm()
		return
	var trail: Array[Vector2] = _worm.trail
	var head: Vector2 = _worm.at
	_worm.flash = maxf(0.0, _worm.flash - delta)
	_worm.left -= delta
	_worm.flee -= delta
	var speed := 82.0
	var goal := (_pos - head).angle()
	if _mode == RIDE:
		speed = 185.0
		var way := pad.move * Vector2(1, _side_goal)
		if way.length() < 0.3 and baki("uyku"):
			way = _way_to_ore(400.0)
		goal = way.angle() if way.length() > 0.3 else float(_worm.turn)
	elif _worm.flee > 0.0 or _worm.left <= 0.0 or _pos.y < 0.0 or _mode == ROPE:
		goal = (head - _pos).angle()
		speed = 130.0
	_worm.turn = rotate_toward(_worm.turn, goal, delta * (7.0 if _mode == RIDE else 2.3))
	head += Vector2.from_angle(_worm.turn) * speed * delta
	if _mode == RIDE:
		head = head.clamp(Vector2(10, 14), Vector2(WIDE - 10, 60 * CELL - 10))
	head.y = maxf(head.y, 12.0)
	_worm.at = head
	if head.distance_to(trail[0]) > 1.6:
		trail.push_front(head)
		if trail.size() > 120:
			trail.resize(110)
	# Yolundaki toprağı yer, cevheri dökülür.
	var i := _cell(head)
	if i >= 0 and _kind[i] in [DIRT, ROCK, HOT]:
		if _mode == RIDE:
			_break(i, "solucan")
			for side: Vector2 in [Vector2(CELL, 0), Vector2(-CELL, 0), Vector2(0, CELL), Vector2(0, -CELL)]:
				var j := _cell(head + side)
				if j >= 0 and _ore[j] > 0:
					_break(j, "solucan")
		elif _ore[i] > 0:
			var ore := _ore[i]
			_kind[i] = EMPTY
			_ore[i] = 0
			_drop(_center(i), ore, 1.0, LOOSE)
		else:
			_kind[i] = EMPTY
	if _mode == RIDE:
		return
	if _worm.left <= -5.0 or _worm.left < 0.0 and head.distance_to(_pos) > 260.0:
		_worm = {}
		return
	if _mode != DIG or _pos.y < 0.0:
		return
	if head.distance_to(_pos) < 17.0 and _worm.flee <= 0.0:
		if _safe <= 0.0:
			fx.word(_to(_pos), "HART!", Color("ff7a9a"), 16)
			_spill(2)
		_hurt(0.16, head)
		_worm.flee = 1.7
		return
	for n in range(2, int(_worm.parts)):
		if _part(n).distance_to(_pos) < 17.0:
			if has_up("solucan"):
				_mode = RIDE
				_ride_left = 14.0 if combo("otobus") else 8.0
				shout("SOLUCANA BİNDİN", RetroUI.ACCENT_GREEN)
				play("ray_bin")
				return
			if n >= 4:
				_wound(7.0 * delta * (1.0 + up("matkap") * 0.5), _part(n))
				return


func _step_ride(delta: float) -> void:
	_ride_left -= delta
	if _worm.is_empty() or _ride_left <= 0.0 or pad.hop:
		_mode = DIG
		_safe = 1.5
		_worm = {}
		_pos.x = clampf(_pos.x, HALF, WIDE - HALF)
		note("solucan", _to(_pos))
		fx.word(_to(_pos), "SOLUCAN YORULDU", RetroUI.TEXT_LIGHT, 12)
		play("ray_yuz", 0.8)
		return
	_pos = _part(2)
	_fuel = minf(_fuel_max(), _fuel + delta * 1.5)
	play("ray_kay", 0.8, 160, -6.0)


# ---------------------------------------------------------------- sendika

func _step_crew(delta: float) -> void:
	if not has_up("sendika"):
		return
	while _crew.size() < 3:
		_crew.append({"at": Vector2(WIDE * 0.5 + 40.0 * _crew.size(), 4.0), "cell": -1, "work": 0.0, "done": randi() % 3, "strike": 0.0})
	for man in _crew:
		if man.strike > 0.0:
			man.strike -= delta
			if (man.at as Vector2).distance_to(_pos) < 34.0:
				man.strike = 0.0
				note("patron", _to(man.at))
				fx.word(_to(man.at), "ÖZÜR KABUL", RetroUI.ACCENT_GREEN, 10)
			continue
		var i: int = man.cell
		if i < 0 or _ore[i] == 0:
			man.cell = -1
			man.work = 0.0
			for n in 14:
				var row := clampi(int(_pos.y / CELL) + randi_range(-5, 5), 1, 59)
				var j := row * COLS + randi() % COLS
				if _ore[j] > 0:
					man.cell = j
					break
			continue
		var goal := _center(i)
		man.at = (man.at as Vector2).move_toward(goal, 78.0 * swift() * delta)
		if (man.at as Vector2).distance_to(goal) > 6.0:
			continue
		man.work += delta
		if man.work < 0.8:
			continue
		var worth := ORE_WORTH[_ore[i]] * _big[i]
		var hue := ORE_TINT[_ore[i]]
		_break(i, "isci")
		man.cell = -1
		man.done += 1
		pay(_to(man.at).clamp(Vector2(80, 40), Vector2(560, 340)), worth * _depth_gain(i / COLS) * (1.0 + up("deger")))
		fx.burst(_to(man.at), hue, 5)
		feat(0.5)
		score("isci")
		if combo("mesai"):
			_fuel = minf(_fuel_max(), _fuel + 1.5)
		if int(man.done) % 9 == 0:
			man.strike = 14.0
			fx.word(_to(man.at), "GREV!", RetroUI.ACCENT_RED, 14, 1.2)
			play("duduk")


# ---------------------------------------------------------------- dip, olaylar

func _open_core() -> void:
	note("dip", _to(_pos))
	_archive += 1
	pay(_to(_pos), 40.0 * (1.0 + up("deger")), true)
	for n in 14:
		_sell(GOLD if n % 3 == 0 else 3, ORE_WORTH[GOLD if n % 3 == 0 else 3] * _mult())
	shout("DEV FERMUAR AÇILDI: %d. MADEN" % _archive, RetroUI.ACCENT_AMBER)
	jolt(14.0, 0.8)
	play("buyuk_surum")
	_worm = {}
	_new_mine()
	_crew.clear()
	_mode = ROPE
	_towed = true
	_fuel = _fuel_max()


func _step_event(delta: float) -> void:
	if _event.is_empty():
		if _pos.y > 0.0:
			_next_event -= delta
		if _next_event <= 0.0 and _mode == DIG:
			_start_event()
		return
	_event.left -= delta
	_event_beat -= delta
	if _event.left <= 0.0:
		if _is("damar"):
			for i in _vein:
				if _ore[i] == GOLD and _big[i] == 1.0:
					_ore[i] = ZIP
			_vein.clear()
		_fairy = {}
		_event = {}
		_next_event = randf_range(26.0, 42.0)
		return
	match str(_event.id):
		"deprem":
			jolt(2.5, 0.2)
			if _event_beat <= 0.0:
				_event_beat = 0.55
				var x := (clampi(int(_pos.x / CELL) + randi_range(-4, 4), 0, COLS - 1) + 0.5) * CELL
				var spot := Vector2(x, _pos.y - 90.0 * _side_goal)
				if spot.y > 0.0 and not rule("yercekimsiz"):
					var i := _cell(spot)
					if i >= 0:
						_kind[i] = EMPTY
						_ore[i] = 0
						_falls.append({"at": _center(i), "vel": 0.0, "wait": 0.6})
				_reveal(2)
		"arsiv":
			if _event_beat <= 0.0:
				_event_beat = 0.55
				var angle := randf() * TAU
				_drop(_pos + Vector2.from_angle(angle) * 70.0, _pick_ore(int(_pos.y / CELL)), 1.0, LOOSE, -Vector2.from_angle(angle) * 130.0 + Vector2(0, -60))
				play("zipac", 1.3)
		"sikisma":
			if _event_beat <= 0.0:
				_event_beat = 0.25
				for n in 5:
					var i := _cell(_pos + Vector2(randf_range(-150, 150), randf_range(-120, 120)))
					if i >= 0 and _kind[i] == EMPTY and _center(i).distance_to(_pos) > 40.0:
						_kind[i] = DIRT
						_harden(i)
						if randf() < 0.5:
							_ore[i] = _pick_ore(i / COLS)
		"goc":
			if _event_beat <= 0.0:
				_event_beat = 0.9
				var side := -1.0 if randf() < 0.5 else 1.0
				_bats.append({"at": Vector2(-30.0 if side > 0.0 else WIDE + 30.0, _pos.y + randf_range(-70, 70)), "vel": Vector2(side * randf_range(90, 130), 0), "state": 3, "age": 0.0, "bag": 2})
		"peri":
			var at: Vector2 = _fairy.at
			var gap := at - _pos
			var goal := gap.normalized() * 88.0 if gap.length() < 90.0 else -gap.normalized() * 40.0
			_fairy.vel = (_fairy.vel as Vector2).lerp(goal + Vector2(cos(clock * 3.0), sin(clock * 4.0)) * 50.0, 1.0 - exp(-delta * 3.0))
			at += _fairy.vel * delta
			_fairy.at = at.clamp(Vector2(16, 20), Vector2(WIDE - 16, 58 * CELL))
			if gap.length() < 20.0 and _event_beat <= 0.0:
				_event_beat = 0.45
				pay(_to(at), 1.6 * _depth_gain(_deep) * (1.0 + up("deger")), true)
				score("peri")
				fx.burst(_to(at), Color("dff6ff"), 12)
				play("kedi_miyav", 1.4)


func _start_event() -> void:
	var pool := EVENTS.keys()
	pool.erase(_last_event)
	var pick: String = pool[randi() % pool.size()]
	_last_event = pick
	_event = {"id": pick, "left": float(EVENTS[pick].time), "full": float(EVENTS[pick].time)}
	_event_beat = 0.4
	shout(EVENTS[pick].name, EVENTS[pick].tint)
	play("gorev", 0.8)
	if pick == "damar":
		for n in 60:
			var i := _cell(_pos + Vector2(randf_range(-110, 110), randf_range(-60, 110)))
			if i >= 0 and i < COLS * 60 and _kind[i] == DIRT and _ore[i] in [0, ZIP] and _vein.size() < 12:
				_ore[i] = GOLD
				_big[i] = 1.0
				_vein.append(i)
	elif pick == "peri":
		_fairy = {"at": _pos + Vector2(0, -60), "vel": Vector2.ZERO}
	elif pick == "kesinti":
		play("cakis_uyari", 0.6)


func _reveal(count: int) -> void:
	for n in count * 5:
		var i := _cell(_pos + Vector2(randf_range(-100, 100), randf_range(-90, 100)))
		if i >= 0 and i < COLS * 60 and _kind[i] == DIRT and _ore[i] == 0:
			_ore[i] = _pick_ore(i / COLS)
			count -= 1
			if count <= 0:
				return


# ---------------------------------------------------------------- robot

func bot(delta: float) -> void:
	pad.move = Vector2.ZERO
	pad.fire = false
	_bot_left -= delta
	pad.aim = _to(_pos + _face * 60.0)
	if _mode == ROPE or _mode == DROP:
		return
	if _pos.y < 0.0:
		pad.move = Vector2(0, _side_goal)
		return
	if not _lock.is_empty():
		if absf(angle_difference(_lock.turn, _lock.goal)) < 0.3 and _bot_left <= 0.0:
			pad.tap = true
			_bot_left = 0.4
		return
	var full := _weight >= _cap() * (2 if has_up("obez") else 1)
	if (full or _fuel < _need() + 2.5) and _mode == DIG:
		pad.hop = true
		return
	var way := _way_to_ore(130.0)
	if not _worm.is_empty() and _mode == DIG:
		var gap: Vector2 = _pos - _worm.at
		if gap.length() < 110.0:
			pad.aim = _to(_worm.at)
			if _bombs > 0 and _bot_left <= 0.0:
				pad.alt = true
				_bot_left = 1.2
			if gap.length() < 60.0:
				way = Vector2(signf(gap.x), 0) if absf(gap.x) > absf(gap.y) else Vector2(0, signf(gap.y))
	elif _bot_left <= 0.0:
		var pick := _nearest(_lit, _hook_reach())
		if pick >= 0 and _ore[pick] != LOCKED:
			pad.aim = _to(_center(pick))
			pad.fire = true
	pad.move = way * Vector2(1, _side_goal)


# ---------------------------------------------------------------- çizim

func _to(at: Vector2) -> Vector2:
	return Vector2(LEFT + at.x, MID + (at.y - _cam) * _side)


func _seen(at: Vector2) -> bool:
	return absf(at.y - _cam) < 200.0


## Piksel karolar tek seferlik boyanır: 5 katman x 6 (4 toprak, 2 zemin), sonra özel kareler ve cevherler. Kare 36 piksel.
const TILE := 36

func _paint_sheet() -> void:
	var page := Image.create(TILE * 10, TILE * 7, false, Image.FORMAT_RGBA8)
	var dice := RandomNumberGenerator.new()
	dice.seed = 12
	for band in 5:
		for n in 6:
			_paint_dirt(page, n * TILE, band * TILE, band, n, dice)
	_paint_rock(page, 6 * TILE, 0, dice)
	_paint_gas(page, 7 * TILE, 0)
	_paint_hot(page, 8 * TILE, 0)
	_paint_core(page, 9 * TILE, 0)
	for ore in range(1, 9):
		_paint_ore(page, ore * TILE, 5 * TILE, ore)
	_sheet = ImageTexture.create_from_image(page)


func _paint_dirt(page: Image, x0: int, y0: int, band: int, n: int, dice: RandomNumberGenerator) -> void:
	var base := BAND_TINT[band]
	var back := n >= 4
	if back:
		base = base.darkened(0.68).lerp(Color("151026"), 0.35)
	# Sıkışmış dosya yaprakları: kalınlığı değişen yatay şeritler.
	var y := 0
	while y < TILE:
		var tall := dice.randi_range(3, 7)
		var hue := base.lightened(dice.randf_range(0.0, 0.11)) if dice.randf() < 0.5 else base.darkened(dice.randf_range(0.0, 0.14))
		page.fill_rect(Rect2i(x0, y0 + y, TILE, mini(tall, TILE - y)), hue)
		page.fill_rect(Rect2i(x0, y0 + y, TILE, 1), base.darkened(0.3 if not back else 0.18))
		if not back:
			var from := dice.randi_range(0, 22)
			page.fill_rect(Rect2i(x0 + from, y0 + mini(y + 1, TILE - 1), dice.randi_range(5, 13), 1), hue.lightened(0.2))
		var cut := dice.randi_range(4, 30)
		page.fill_rect(Rect2i(x0 + cut, y0 + y, 1, mini(tall, TILE - y)), base.darkened(0.25))
		y += tall
	for k in 14 if not back else 5:
		var dot := Vector2i(x0 + dice.randi_range(0, 34), y0 + dice.randi_range(0, 34))
		page.fill_rect(Rect2i(dot, Vector2i(dice.randi_range(1, 2), dice.randi_range(1, 2))), base.darkened(0.35) if k % 2 == 0 else base.lightened(0.18))
	if back:
		return
	match band:
		0:
			if n == 1:
				page.fill_rect(Rect2i(x0 + 6, y0 + 12, 16, 11), base.darkened(0.35))
				page.fill_rect(Rect2i(x0 + 7, y0 + 13, 14, 9), base.lightened(0.24))
				page.fill_rect(Rect2i(x0 + 9, y0 + 16, 9, 1), base.darkened(0.2))
				page.fill_rect(Rect2i(x0 + 9, y0 + 18, 6, 1), base.darkened(0.2))
		1:
			if n == 1 or n == 3:
				for k in 9:
					page.fill_rect(Rect2i(x0 + (15 if k % 2 == 0 else 19), y0 + k * 4, 4, 3), Color("d9a93c"))
		2:
			if n % 2 == 0:
				for k in 5:
					page.fill_rect(Rect2i(x0 + 5 + k * 6, y0 + 8, 5, 18), base.darkened(0.35))
					page.fill_rect(Rect2i(x0 + 6 + k * 6, y0 + 9, 3, 16), base.lightened(0.1 + 0.06 * (k % 3)))
		3:
			for k in 10:
				var spot := Vector2i(x0 + 3 + (k % 5) * 7, y0 + (6 if k < 5 else 22))
				if dice.randf() < 0.5:
					page.fill_rect(Rect2i(spot, Vector2i(1, 7)), base.lightened(0.35))
				elif dice.randf() < 0.7:
					page.fill_rect(Rect2i(spot, Vector2i(4, 7)), base.lightened(0.35))
					page.fill_rect(Rect2i(spot + Vector2i(1, 1), Vector2i(2, 5)), base.darkened(0.15))
		4:
			var neon := Color("4dffb0") if n % 2 == 0 else Color("ff8a3c")
			var lane := dice.randi_range(8, 26)
			page.fill_rect(Rect2i(x0, y0 + lane, 17, 2), neon.darkened(0.45))
			page.fill_rect(Rect2i(x0 + 16, y0 + mini(lane, 18), 2, absi(lane - 18) + 2), neon.darkened(0.45))
			page.fill_rect(Rect2i(x0 + 15, y0 + 17, 4, 4), neon)


func _paint_rock(page: Image, x0: int, y0: int, dice: RandomNumberGenerator) -> void:
	var ink := RetroUI.INK_BLACK
	var base := Color("7d8299")
	for y in range(1, 35):
		var cut := maxi(0, 6 - y) + maxi(0, y - 29)
		page.fill_rect(Rect2i(x0 + 1 + cut, y0 + y, 34 - cut * 2, 1), ink)
		if y > 2 and y < 33:
			var hue := base.lightened(0.22) if y < 9 else (base if y < 23 else base.darkened(0.28))
			page.fill_rect(Rect2i(x0 + 3 + cut, y0 + y, 30 - cut * 2, 1), hue)
			page.fill_rect(Rect2i(x0 + 3 + cut, y0 + y, 2, 1), base.lightened(0.3))
	for k in 5:
		var spot := Vector2i(x0 + dice.randi_range(8, 25), y0 + dice.randi_range(9, 26))
		page.fill_rect(Rect2i(spot, Vector2i(dice.randi_range(3, 6), 1)), base.darkened(0.45))
		page.fill_rect(Rect2i(spot, Vector2i(1, dice.randi_range(3, 5))), base.darkened(0.45))


func _disc(page: Image, x: int, y: int, r: float, hue: Color) -> void:
	for dy in range(-ceili(r), ceili(r) + 1):
		var half := sqrt(maxf(0.0, r * r - dy * dy))
		if half >= 0.5:
			page.fill_rect(Rect2i(x - roundi(half), y + dy, roundi(half) * 2 + 1, 1), hue)


func _paint_gas(page: Image, x0: int, y0: int) -> void:
	page.fill_rect(Rect2i(x0, y0, TILE, TILE), Color("1f3a2a"))
	for spot: Vector3 in [Vector3(12, 13, 8), Vector3(25, 22, 7), Vector3(11, 27, 5), Vector3(26, 8, 4)]:
		_disc(page, x0 + int(spot.x), y0 + int(spot.y), spot.z + 1.5, RetroUI.INK_BLACK)
		_disc(page, x0 + int(spot.x), y0 + int(spot.y), spot.z, Color("58c25a"))
		_disc(page, x0 + int(spot.x) - 1, y0 + int(spot.y) - 1, spot.z * 0.7, Color("9cf07a"))
		_disc(page, x0 + int(spot.x) - 2, y0 + int(spot.y) - 3, spot.z * 0.25, Color.WHITE)


func _paint_hot(page: Image, x0: int, y0: int) -> void:
	page.fill_rect(Rect2i(x0, y0, TILE, TILE), Color("2a1a24"))
	for k in 6:
		for side in 2:
			page.fill_rect(Rect2i(x0 + 3 + k * 5, y0 + side * 32, 3, 4), Color("d9a93c"))
			page.fill_rect(Rect2i(x0 + side * 32, y0 + 3 + k * 5, 4, 3), Color("d9a93c"))
	page.fill_rect(Rect2i(x0 + 4, y0 + 4, 28, 28), RetroUI.INK_BLACK)
	page.fill_rect(Rect2i(x0 + 6, y0 + 6, 24, 24), Color("b32d1c"))
	page.fill_rect(Rect2i(x0 + 9, y0 + 9, 18, 18), Color("ff6a2a"))
	page.fill_rect(Rect2i(x0 + 12, y0 + 12, 12, 12), Color("ffc74a"))
	page.fill_rect(Rect2i(x0 + 15, y0 + 15, 6, 6), Color("fff6cf"))


func _paint_core(page: Image, x0: int, y0: int) -> void:
	page.fill_rect(Rect2i(x0, y0, TILE, TILE), Color("6e4a14"))
	page.fill_rect(Rect2i(x0, y0 + 2, TILE, 32), Color("c98a24"))
	page.fill_rect(Rect2i(x0, y0 + 3, TILE, 3), Color("ffe08a"))
	page.fill_rect(Rect2i(x0, y0 + 15, TILE, 7), RetroUI.INK_BLACK)
	for k in 5:
		page.fill_rect(Rect2i(x0 + 1 + k * 7, y0 + (10 if k % 2 == 0 else 17), 5, 10), Color("ffd45a"))
		page.fill_rect(Rect2i(x0 + 1 + k * 7, y0 + (10 if k % 2 == 0 else 17), 5, 2), Color("fff2b8"))


func _block(page: Image, x: int, y: int, w: int, h: int, hue: Color) -> void:
	page.fill_rect(Rect2i(x - 1, y - 1, w + 2, h + 2), RetroUI.INK_BLACK)
	page.fill_rect(Rect2i(x, y, w, h), hue)
	page.fill_rect(Rect2i(x, y, w, 2), hue.lightened(0.35))
	page.fill_rect(Rect2i(x, y + h - 2, w, 2), hue.darkened(0.25))


func _paint_ore(page: Image, x0: int, y0: int, ore: int) -> void:
	var ink := RetroUI.INK_BLACK
	match ore:
		1:
			_block(page, x0 + 6, y0 + 7, 11, 6, Color("e0a52e"))
			_block(page, x0 + 5, y0 + 11, 26, 18, Color("ffd04a"))
			for k in 5:
				page.fill_rect(Rect2i(x0 + (16 if k % 2 == 0 else 19), y0 + 12 + k * 3, 3, 2), ink)
			page.fill_rect(Rect2i(x0 + 16, y0 + 26, 6, 5), Color("c9d2e8"))
		2:
			for k in 3:
				_block(page, x0 + 6 + k % 2, y0 + 7 + k * 8, 23, 6, [Color("b05cff"), Color("4fc46a"), Color("4a8be0")][k])
				page.fill_rect(Rect2i(x0 + 25 + k % 2, y0 + 8 + k * 8, 3, 4), Color("fff2dc"))
			page.fill_rect(Rect2i(x0 + 14, y0 + 6, 5, 25), Color("7a4526"))
			page.fill_rect(Rect2i(x0 + 13, y0 + 15, 7, 7), Color("ffd45a"))
			page.fill_rect(Rect2i(x0 + 15, y0 + 17, 3, 3), ink)
		3:
			_block(page, x0 + 6, y0 + 8, 24, 20, Color("f2f2ff"))
			page.fill_rect(Rect2i(x0 + 9, y0 + 13, 7, 2), ink)
			page.fill_rect(Rect2i(x0 + 14, y0 + 15, 2, 4), ink)
			page.fill_rect(Rect2i(x0 + 12, y0 + 19, 2, 5), ink)
			page.fill_rect(Rect2i(x0 + 19, y0 + 16, 7, 2), ink)
			page.fill_rect(Rect2i(x0 + 22, y0 + 18, 2, 2), ink)
			page.fill_rect(Rect2i(x0 + 20, y0 + 20, 2, 2), ink)
			page.fill_rect(Rect2i(x0 + 19, y0 + 22, 7, 2), ink)
		4:
			_block(page, x0 + 3, y0 + 3, 30, 30, Color("8194b0"))
			_block(page, x0 + 7, y0 + 7, 22, 22, Color("5b6a88"))
			_disc(page, x0 + 18, y0 + 15, 6.0, ink)
			_disc(page, x0 + 18, y0 + 15, 3.4, Color("5b6a88"))
			_block(page, x0 + 11, y0 + 16, 15, 10, Color("ffc93a"))
			page.fill_rect(Rect2i(x0 + 17, y0 + 19, 3, 5), ink)
		5:
			_disc(page, x0 + 18, y0 + 18, 14.0, ink)
			_disc(page, x0 + 18, y0 + 18, 12.6, Color("ff8fa0"))
			_disc(page, x0 + 16, y0 + 16, 9.0, Color("ffc0c8"))
			_disc(page, x0 + 18, y0 + 18, 4.0, ink)
			_disc(page, x0 + 18, y0 + 18, 2.4, Color("fff2dc"))
			for k in 7:
				page.fill_rect(Rect2i(x0 + 20 + k + k % 2, y0 + 20 + k, 2, 2), ink)
				page.fill_rect(Rect2i(x0 + 13 - k, y0 + 12 - k + k % 2, 2, 2), ink)
		6:
			_disc(page, x0 + 18, y0 + 18, 14.0, ink)
			_disc(page, x0 + 18, y0 + 18, 12.6, Color("d98e1f"))
			_disc(page, x0 + 17, y0 + 17, 11.0, Color("ffd23f"))
			_disc(page, x0 + 16, y0 + 15, 7.0, Color("fff0a0"))
			_disc(page, x0 + 18, y0 + 18, 4.0, ink)
			_disc(page, x0 + 18, y0 + 18, 2.4, Color("fffbe0"))
		7:
			_block(page, x0 + 4, y0 + 11, 28, 14, Color("3fbf6a"))
			for k in 3:
				_block(page, x0 + 7 + k * 8, y0 + 14, 6, 6, Color("2b2638"))
			for k in 8:
				page.fill_rect(Rect2i(x0 + 5 + k * 3 + (2 if k > 3 else 0), y0 + 25, 2, 3), Color("ffd45a"))
		8:
			for spot: Vector2i in [Vector2i(9, 9), Vector2i(8, 14), Vector2i(26, 21), Vector2i(25, 27)]:
				_disc(page, x0 + spot.x, y0 + spot.y, 5.0, ink)
			for k in 14:
				page.fill_rect(Rect2i(x0 + 8 + k, y0 + 9 + k, 8, 6), ink)
			for spot: Vector2i in [Vector2i(9, 9), Vector2i(8, 14), Vector2i(26, 21), Vector2i(25, 27)]:
				_disc(page, x0 + spot.x, y0 + spot.y, 3.6, Color("ffe9c4"))
			for k in 14:
				page.fill_rect(Rect2i(x0 + 10 + k, y0 + 11 + k, 5, 3), Color("ffe9c4") if k % 5 != 0 else Color("e0bf90"))


func _tile(x: int, y: int, at: Vector2, size: Vector2, tint := Color.WHITE) -> void:
	draw_texture_rect_region(_sheet, Rect2(at - size * 0.5, size), Rect2(x * TILE, y * TILE, TILE, TILE), tint)


func _icon(ore: int, at: Vector2, size: float, tint := Color.WHITE) -> void:
	_tile(ore, 5, at, Vector2(size, size), tint)


func _draw() -> void:
	if _sheet == null:
		return
	_drawn = shift()
	_draw_sky()
	_draw_ground()
	_draw_things()
	_draw_night()
	_draw_lights()
	draw_set_transform(Vector2.ZERO)
	_draw_panels()
	_draw_banner()


func _draw_sky() -> void:
	draw_rect(Rect2(LEFT, TOP, WIDE, 338), Color("1b1530"))
	var edge := _to(Vector2.ZERO).y
	if edge < TOP - 4.0 or edge > 364.0:
		return
	var page := W3Art.texture("oda_zip_arka")
	if page != null:
		var tall := 240.0
		draw_texture_rect_region(page, Rect2(LEFT, edge - tall if _side > 0.0 else edge, WIDE, tall), Rect2(20, 0, 756, 360))
	# İstasyon: vinç kulesi, bant, diş yığını.
	draw_set_transform(_to(Vector2(WIDE * 0.5, 0)) + _drawn, 0.0, Vector2(1, _side))
	for n in 9:
		draw_rect(Rect2(-230 + n * 52, -10 - (n * 37) % 13, 30, 14), Color("2c2347"))
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(side * 40, 0), Vector2(side * 9, -78), RetroUI.INK_BLACK, 7.0)
		draw_line(Vector2(side * 40, 0), Vector2(side * 9, -78), RetroUI.WOOD, 4.0)
		draw_line(Vector2(side * 38, -4), Vector2(side * 10, -76), RetroUI.CARDBOARD, 1.0)
	draw_line(Vector2(-28, -30), Vector2(28, -30), RetroUI.INK_BLACK, 6.0)
	draw_line(Vector2(-28, -30), Vector2(28, -30), RetroUI.WOOD.darkened(0.1), 3.0)
	draw_circle(Vector2(0, -80), 11.0, RetroUI.INK_BLACK)
	draw_circle(Vector2(0, -80), 9.0, STEEL)
	draw_circle(Vector2(0, -80), 3.0, STEEL_LIGHT)
	var spin := _pos.y * 0.06
	for n in 3:
		draw_line(Vector2(0, -80), Vector2(0, -80) + Vector2.from_angle(spin + n * TAU / 3.0) * 8.0, STEEL_DARK, 2.0)
	# Satış kulübesi
	draw_rect(Rect2(-206, -62, 92, 62), RetroUI.INK_BLACK)
	draw_rect(Rect2(-204, -60, 88, 60), Color("4a3b70"))
	for n in 6:
		draw_rect(Rect2(-204 + n * 15, -60, 1, 60), Color("3a2d5c"))
	draw_rect(Rect2(-212, -70, 104, 12), RetroUI.INK_BLACK)
	for n in 10:
		draw_rect(Rect2(-210 + n * 10, -68, 10, 8), RetroUI.ACCENT_AMBER if n % 2 == 0 else RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(-196, -46, 44, 24), RetroUI.INK_BLACK)
	draw_rect(Rect2(-194, -44, 40, 20), Color("ffe9a8"))
	draw_rect(Rect2(-142, -40, 20, 40), RetroUI.INK_BLACK)
	draw_rect(Rect2(-140, -38, 16, 38), RetroUI.WOOD)
	# Bant ve diş yığını
	draw_rect(Rect2(50, -15, 110, 10), RetroUI.INK_BLACK)
	draw_rect(Rect2(52, -13, 106, 6), STEEL_DARK)
	for n in 9:
		draw_rect(Rect2(52 + fmod(n * 12.0 + clock * 30.0, 104.0), -13, 3, 6), STEEL)
	for x: float in [58.0, 104.0, 148.0]:
		draw_rect(Rect2(x, -6, 5, 6), RetroUI.INK_BLACK)
	draw_rect(Rect2(166, -34, 52, 34), RetroUI.INK_BLACK)
	draw_rect(Rect2(168, -32, 48, 32), RetroUI.WOOD)
	draw_rect(Rect2(168, -22, 48, 2), RetroUI.WOOD.darkened(0.35))
	draw_rect(Rect2(168, -10, 48, 2), RetroUI.WOOD.darkened(0.35))
	draw_set_transform(Vector2.ZERO)
	stamp("cikti", int(clock * 3.0) % 4, _to(Vector2(WIDE * 0.5 - 174, -30)) + _drawn, 0.62, Color.WHITE, 0.0, false)
	if _side > 0.9:
		text(_to(Vector2(WIDE * 0.5 - 160, -76)) + _drawn, "CEVHER ALINIR, SORULMAZ", 8, RetroUI.ACCENT_AMBER)
	for n in 9:
		stamp("dis", (n * 3) % 4, _to(Vector2(WIDE * 0.5 + 176 + (n * 13) % 34, -36 - (n % 3) * 5)) + _drawn, 0.75)
	for n in mini(_belt.size(), 8):
		_icon(int(_belt[n].ore), _to(Vector2(WIDE * 0.5 + 152 - n * 13.0, -21.0)) + _drawn, 14.0)


func _draw_ground() -> void:
	var top := clampi(floori((_cam - 190.0) / CELL), 0, ROWS - 1)
	var low := clampi(floori((_cam + 190.0) / CELL) + 1, 0, ROWS)
	var size := Vector2(CELL, CELL * absf(_side)) + Vector2(0.4, 0.4)
	var ink := RetroUI.INK_BLACK
	for row in range(top, low):
		var band := _band_of(row)
		for col in COLS:
			var i := row * COLS + col
			var at := _to(_center(i)) + _drawn
			if at.y < TOP - 14.0 or at.y > 374.0:
				continue
			var kind := _kind[i]
			var mark := (i * 7919 + row * 31) % 101
			if kind == EMPTY:
				_tile(4 + mark % 2, band, at, size)
				continue
			match kind:
				ROCK:
					_tile(4, band, at, size)
					_tile(6, 0, at, size)
				GAS:
					_tile(7, 0, at + Vector2(sin(clock * 30.0 + i), 0) * (1.5 if _on_fuse(i) else 0.0), size)
				HOT:
					_tile(8, 0, at, size)
				CORE:
					_tile(9, 0, at, size)
				_:
					_tile(mark % 4, band, at, size)
	# Tünel kenarları, cevherler
	for row in range(top, low):
		var hue := BAND_TINT[_band_of(row)].lightened(0.3)
		for col in COLS:
			var i := row * COLS + col
			if _kind[i] == EMPTY or _kind[i] == ROCK:
				continue
			var at := _to(_center(i)) + _drawn
			if at.y < TOP - 14.0 or at.y > 374.0:
				continue
			var half := size * 0.5
			var up_open := _side_open(i, 0, -1 if _side > 0.0 else 1)
			if up_open:
				draw_rect(Rect2(at - half, Vector2(CELL, 3.5)), ink)
				draw_rect(Rect2(at - half + Vector2(0, 1.5), Vector2(CELL, 2.5)), hue)
			if _side_open(i, 0, 1 if _side > 0.0 else -1):
				draw_rect(Rect2(at + Vector2(-half.x, half.y - 2.0), Vector2(CELL, 2.0)), ink)
			if _side_open(i, -1, 0):
				draw_rect(Rect2(at - half, Vector2(2.0, size.y)), ink)
			if _side_open(i, 1, 0):
				draw_rect(Rect2(at + Vector2(half.x - 2.0, -half.y), Vector2(2.0, size.y)), ink)
			var ore := _ore[i]
			if ore > 0 and _kind[i] == DIRT:
				var big := 20.0 + 5.0 * (_big[i] - 1.0)
				var wob := Vector2.ZERO
				if _big[i] > 1.4:
					wob = Vector2(sin(clock * 5.0 + i), cos(clock * 6.0 + i)) * 0.8
				_icon(ore, at + wob, minf(big, 38.0))
			var hard := _hp[i]
			if _digging and i == _cell(_pos + _face * (HALF + 3.0)):
				var share := 1.0 - clampf(hard / (BAND_HARD[_band_of(row)] * 1.2), 0.0, 1.0)
				for n in int(1.0 + share * 5.0):
					var way := Vector2.from_angle(n * 2.1 + i)
					draw_line(at + way * 2.0, at + way * (5.0 + 7.0 * share) + Vector2(way.y, way.x) * 2.0, ink, 1.5)
	for item in _blue:
		var at := _to(_center(item.cell)) + _drawn
		draw_rect(Rect2(at - Vector2(12, 12), Vector2(24, 24)), Color(BLUE_SCREEN, 0.75))
		for dot: Vector2 in [Vector2(-6, -4), Vector2(-6, 2), Vector2(0, -3), Vector2(0, 1), Vector2(2, -6), Vector2(2, 4)]:
			draw_rect(Rect2(at + dot, Vector2(2.5, 3.0)), Color.WHITE)


func _side_open(i: int, x: int, y: int) -> bool:
	var col := i % COLS + x
	var row := i / COLS + y
	if row < 0:
		return true
	return col >= 0 and col < COLS and row < ROWS and _kind[row * COLS + col] in [EMPTY, ROCK]


func _on_fuse(i: int) -> bool:
	for item in _fuses:
		if item.cell == i:
			return true
	return false


func _draw_things() -> void:
	for item in _falls:
		var wob := Vector2(sin(clock * 50.0) * 1.5, 0) if item.wait > 0.0 else Vector2.ZERO
		_tile(6, 0, _to(item.at) + wob + _drawn, Vector2(CELL, CELL))
	for man in _crew:
		var at := _to(man.at) + _drawn
		if not _seen(man.at):
			continue
		if man.strike > 0.0:
			stamp("cikti", 0, at, 0.75)
			box(Rect2(at + Vector2(-15, -31), Vector2(30, 12)), RetroUI.PANEL_BEIGE)
			text(at + Vector2(0, -22), "GREV", 9, RetroUI.ACCENT_RED, true, 0)
			draw_line(at + Vector2(0, -18), at + Vector2(6, -6), RetroUI.WOOD, 2.0)
		else:
			stamp("cikti", int(clock * 9.0) % 4, at, 0.75, Color.WHITE, sin(clock * 14.0) * 0.2 if man.work > 0.0 else 0.0)
			draw_rect(Rect2(at + Vector2(-7, -16), Vector2(14, 5)), RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(-6, -15), Vector2(12, 3)), RetroUI.ACCENT_AMBER)
	for item in _loose:
		if item.age < 0.0 or not _seen(item.at):
			continue
		var at := _to(item.at) + _drawn
		var tint := Color(0.55, 0.85, 1.0, 0.6) if item.free else Color.WHITE
		if item.mode == ROLL:
			draw_circle(at, 12.0, RetroUI.INK_BLACK)
			draw_circle(at, 10.5, ORE_TINT[item.ore].darkened(0.2))
			draw_set_transform(at, clock * 14.0)
			_icon(item.ore, Vector2.ZERO, 15.0)
			draw_set_transform(Vector2.ZERO)
		else:
			_icon(item.ore, at, 15.0, tint)
	for item in _sticks:
		var at := _to(item.at) + _drawn
		draw_set_transform(at, clock * 6.0)
		draw_rect(Rect2(-7, -3.5, 14, 7), RetroUI.INK_BLACK)
		draw_rect(Rect2(-6, -2.5, 12, 5), RetroUI.ACCENT_RED)
		draw_rect(Rect2(-2, -2.5, 3, 5), RetroUI.PANEL_BEIGE)
		draw_set_transform(Vector2.ZERO)
	for bat in _bats:
		if not _seen(bat.at):
			continue
		var at := _to(bat.at) + _drawn
		match int(bat.state):
			0:
				stamp("yarasa", 0, at + Vector2(0, sin(clock * 2.0 + bat.age)), 0.62)
			2:
				stamp("yarasa", 6, at, 0.6, Color(1, 1, 1, 1.0 - bat.age), bat.age * 5.0)
			_:
				stamp("yarasa", 1 + int(clock * 12.0) % 5, at, 0.6, Color.WHITE, 0.0, (bat.vel as Vector2).x < 0.0)
	_draw_worm()
	if _mode == ROPE:
		var at := _to(_pos) + _drawn
		var end := maxf(TOP, _to(Vector2(0, -78)).y) if _side > 0.0 else minf(360.0, _to(Vector2(0, -78)).y)
		draw_line(Vector2(at.x, end), at, RetroUI.INK_BLACK, 4.0)
		draw_line(Vector2(at.x, end), at, STEEL_LIGHT, 2.0)
	if not _hook.is_empty():
		var share := sin(clampf(_hook.age / 0.22, 0.0, 1.0) * PI)
		var tip: Vector2 = _to(_pos).lerp(_to(_hook.to), share) + _drawn
		if _hook.has("bat"):
			stamp("yarasa", 1 + int(clock * 16.0) % 5, tip, 0.5, Color.WHITE, 0.0, _hook.to.x < _pos.x)
		else:
			draw_line(_to(_pos) + _drawn, tip, RetroUI.INK_BLACK, 3.5)
			draw_line(_to(_pos) + _drawn, tip, STEEL_LIGHT, 1.5)
			stamp("disket_el", 1, tip, 0.9, Color.WHITE, (tip - _to(_pos)).angle())
	if not _fairy.is_empty():
		var at := _to(_fairy.at) + _drawn
		draw_circle(at, 22.0 + 3.0 * sin(clock * 6.0), Color(0.7, 0.95, 1.0, 0.25))
		stamp("altin_kedi", int(clock * 10.0) % 6, at, 0.6, Color("dff6ff"), sin(clock * 4.0) * 0.2, (_fairy.vel as Vector2).x < 0.0)
		stamp("dis", int(clock * 8.0) % 4, at + Vector2(0, -20), 0.9)
	_draw_car()


func _draw_car() -> void:
	var at := _to(_pos) + _drawn
	var fat := _fat() * 1.12
	var way := Vector2(_face.x, _face.y * _side)
	var shake := Vector2(randf_range(-0.8, 0.8), randf_range(-0.8, 0.8)) if _digging else Vector2.ZERO
	if _safe > 0.0 and int(clock * 18.0) % 2 == 0 and _mode != RIDE:
		return
	at += shake
	var ink := RetroUI.INK_BLACK
	# Matkap ya da yarasa
	if has_up("yarasa"):
		if _hook.is_empty():
			stamp("yarasa", 1 + int(clock * 10.0) % 5, at + way * (15.0 * fat), 0.46 * fat, Color.WHITE, 0.0, way.x < 0.0)
	else:
		draw_set_transform(at + way * 7.0 * fat, way.angle(), Vector2.ONE * fat)
		draw_colored_polygon(PackedVector2Array([Vector2(0, -8.5), Vector2(0, 8.5), Vector2(15.5, 0)]), ink)
		draw_colored_polygon(PackedVector2Array([Vector2(0, -6.5), Vector2(0, 6.5), Vector2(12.5, 0)]), STEEL_LIGHT)
		for n in 3:
			var x := fmod(n * 4.2 + _spin * 1.4, 12.0)
			var half := 6.3 * (1.0 - x / 12.5)
			draw_line(Vector2(x, -half), Vector2(x - 1.5, half), STEEL_DARK, 1.6)
	# Gövde
	draw_set_transform(at, 0.0, Vector2.ONE * fat)
	draw_rect(Rect2(-11, 3, 22, 8), ink)
	draw_rect(Rect2(-9.5, 4.5, 19, 5), Color("3a3346"))
	for n in 5:
		draw_rect(Rect2(-9.5 + fposmod(n * 4.0 + _spin * 1.5 * signf(_face.x + 0.01), 18.0), 4.5, 1.5, 5), STEEL)
	draw_set_transform(Vector2.ZERO)
	stamp("disket", 0, at + Vector2(0, -9.0 * fat), 0.4 * fat, Color.WHITE, 0.0, way.x < 0.0)
	draw_set_transform(at, 0.0, Vector2.ONE * fat)
	draw_rect(Rect2(-10, -3, 20, 8), ink)
	draw_rect(Rect2(-9, -2, 18, 6), Color("e0523f") if _heat <= 0.0 else Color("ffb04a"))
	draw_rect(Rect2(-9, -2, 18, 1.5), Color("ff9a86"))
	draw_rect(Rect2(-2, 0, 4, 2.5), Color("fff2b8"))
	draw_set_transform(Vector2.ZERO)
	if not game.progress.form.is_empty():
		stamp("baki", W3Forms.index(game.progress.form) * 3 + int(clock * 3.0) % 3, at + Vector2(-13 if way.x >= 0.0 else 13, -15) * fat, 0.3)
	if _mode == DIG and _pos.y > 0.0 and _face.y * _side < 0.0 and not _digging:
		fx.dust(at + Vector2(0, 10), 0.0, 1)


func _draw_worm() -> void:
	if _worm.is_empty():
		return
	var parts := int(_worm.parts)
	var flash: bool = _worm.flash > 0.0
	for n in range(parts - 1, 0, -1):
		var at := _to(_part(n)) + _drawn
		var wide := 11.0 - 0.45 * n + sin(clock * 9.0 - n) * 0.8
		draw_circle(at, wide + 2.0, RetroUI.INK_BLACK)
		var skin := Color("ff8fae") if n % 2 == 0 else Color("e0607f")
		if n >= 4 and not has_up("solucan"):
			skin = skin.lerp(Color("ffe08a"), 0.35 + 0.3 * sin(clock * 6.0))
		draw_circle(at, wide, Color.WHITE if flash else skin)
		draw_circle(at + Vector2(-2, -3), wide * 0.45, Color("ffc3d2"))
	var head := _to(_worm.at) + _drawn
	var turn := Vector2.from_angle(_worm.turn) * Vector2(1, _side)
	draw_circle(head, 15.0, RetroUI.INK_BLACK)
	draw_circle(head, 13.0, Color.WHITE if flash else Color("ff8fae"))
	var gape := 6.0 + 2.5 * sin(clock * 12.0)
	draw_circle(head + turn * 5.0, gape + 1.5, RetroUI.INK_BLACK)
	draw_circle(head + turn * 5.0, gape, Color("5a1026"))
	for n in 8:
		var way := Vector2.from_angle(n * TAU / 8.0 + clock * 2.0)
		draw_line(head + turn * 5.0 + way * (gape + 0.5), head + turn * 5.0 + way * (gape - 3.5), Color("fff9ea"), 2.2)
	for side: float in [-1.0, 1.0]:
		var eye := head - turn * 4.0 + Vector2(-turn.y, turn.x) * 7.0 * side
		draw_circle(eye, 4.6, RetroUI.INK_BLACK)
		draw_circle(eye, 3.4, Color.WHITE)
		draw_circle(eye + turn * 1.4, 1.6, RetroUI.INK_BLACK)
	if _mode != RIDE:
		gauge(Rect2(head + Vector2(-16, -25), Vector2(32, 3)), _worm.hp / _worm.full, Color("ff7a9a"))


func _draw_night() -> void:
	var deep := clampf((_pos.y / CELL - 0.5) / 7.0, 0.0, 1.0) * 0.95
	if _is("kesinti"):
		deep = maxf(deep, 0.9)
	if deep <= 0.01:
		return
	var light := _light() * 1.25 * (1.0 + 0.012 * sin(clock * 9.0))
	var at := _to(_pos)
	var hue := Color(NIGHT, deep)
	var hole := Rect2(at - Vector2(light, light), Vector2(light, light) * 2.0)
	draw_texture_rect(_dark, hole, false, hue)
	var end := 362.0
	draw_rect(Rect2(LEFT, TOP, WIDE, maxf(0.0, hole.position.y - TOP)), hue)
	draw_rect(Rect2(LEFT, hole.end.y, WIDE, maxf(0.0, end - hole.end.y)), hue)
	var y0 := maxf(TOP, hole.position.y)
	var tall := maxf(0.0, minf(end, hole.end.y) - y0)
	draw_rect(Rect2(LEFT, y0, maxf(0.0, hole.position.x - LEFT), tall), hue)
	draw_rect(Rect2(hole.end.x, y0, maxf(0.0, LEFT + WIDE - hole.end.x), tall), hue)


func _glow(at: Vector2, reach_to: float, hue: Color) -> void:
	for n in 3:
		draw_circle(at, reach_to * (1.0 - n * 0.28), Color(hue, hue.a * (0.35 + 0.25 * n)))


## Karanlığın üstünde parlayanlar: kızgın işlemci, altın, fitil, solucan gözü.
func _draw_lights() -> void:
	var top := clampi(floori((_cam - 180.0) / CELL), 0, ROWS - 1)
	var low := clampi(floori((_cam + 180.0) / CELL) + 1, 0, ROWS)
	var bare := _is("kesinti")
	for i in range(top * COLS, low * COLS):
		var kind := _kind[i]
		var ore := _ore[i]
		if kind != HOT and kind != CORE and ore == 0:
			continue
		var at := _to(_center(i)) + _drawn
		if kind == HOT:
			_glow(at, 24.0 + 3.0 * sin(clock * 3.0 + i), Color(1.0, 0.45, 0.1, 0.16))
			draw_rect(Rect2(at - Vector2(5, 5), Vector2(10, 10)), Color(1.0, 0.8, 0.35, 0.55 + 0.3 * sin(clock * 4.0 + i)))
		elif kind == CORE:
			_glow(at, 20.0, Color(1.0, 0.8, 0.3, 0.14))
		elif bare:
			_icon(ore, at, 20.0, Color(1.4, 1.4, 1.4))
		elif ore == GOLD or ore == RELIC or (i * 13 + int(clock * 1.5)) % 17 == 0:
			# Uzaktaki cevher arada bir göz kırpar.
			var beat := maxf(0.0, sin(clock * 3.0 + i * 1.7))
			var s := 1.0 + 4.0 * beat
			var hue := Color(ORE_TINT[ore], 0.35 + 0.6 * beat)
			draw_rect(Rect2(at - Vector2(s, 0.75), Vector2(s * 2.0, 1.5)), hue)
			draw_rect(Rect2(at - Vector2(0.75, s), Vector2(1.5, s * 2.0)), hue)
	for item in _fuses:
		_glow(_to(_center(item.cell)), 30.0, Color(0.6, 1.0, 0.4, 0.3))
	for item in _sticks:
		_glow(_to(item.at) + Vector2.from_angle(clock * 6.0) * 8.0, 9.0, Color(1.0, 0.8, 0.3, 0.7))
	if not _lock.is_empty():
		_draw_lock()
	if _pos.y < 0.0 and _side > 0.9 and _trip < 2 and _belt.is_empty():
		var key := _to(Vector2(WIDE * 0.5, 14)) + Vector2(0, 4.0 * absf(sin(clock * 4.0)))
		text(key, "[S] BASILI TUT, KAZ", 12, RetroUI.ACCENT_GREEN)
		draw_colored_polygon(PackedVector2Array([key + Vector2(-7, 6), key + Vector2(7, 6), key + Vector2(0, 14)]), RetroUI.ACCENT_GREEN)
	elif _mode == DIG and _pos.y > 24.0 and (_fuel < _need() + 5.0 or _weight >= _cap() and not has_up("obez")):
		text(_to(_pos) + Vector2(0, -32), "[BOŞLUK] VİNÇ", 11, RetroUI.ACCENT_RED if _fuel < _need() + 5.0 else RetroUI.ACCENT_AMBER)
	if not _receipt.is_empty():
		_draw_receipt()


func _draw_lock() -> void:
	var at := _to(_center(_lock.cell)) + Vector2(0, -34.0)
	at.y = clampf(at.y, 60.0, 320.0)
	draw_circle(at, 25.0, RetroUI.INK_BLACK)
	draw_circle(at, 23.0, STEEL_DARK)
	draw_arc(at, 18.0, _lock.goal - 0.5, _lock.goal + 0.5, 12, RetroUI.ACCENT_GREEN, 8.0)
	draw_arc(at, 23.0, 0, TAU, 28, STEEL_LIGHT, 1.5)
	var tip := Vector2.from_angle(_lock.turn)
	draw_line(at, at + tip * 22.0, RetroUI.INK_BLACK, 4.5)
	draw_line(at, at + tip * 21.0, RetroUI.ACCENT_AMBER, 2.5)
	draw_circle(at, 7.0, RetroUI.INK_BLACK)
	text(at + Vector2(0, 4), str(3 - int(_lock.hits)), 11, RetroUI.TEXT_LIGHT, true, 0)
	text(at + Vector2(0, -30), "YEŞİLDE SOL TIK", 9, RetroUI.ACCENT_GREEN)


func _draw_receipt() -> void:
	var age := 3.4 - float(_receipt.left)
	var slide := 1.0 - clampf(minf(age, _receipt.left) * 5.0, 0.0, 1.0)
	var area := Rect2(LEFT + 8.0 - 150.0 * slide, 32, 128, 62)
	if area.position.x < LEFT - 60.0:
		return
	box(area, RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(area.position, Vector2(128, 13)), RetroUI.HEADER_DARK)
	text(area.position + Vector2(6, 10), "FİŞ: %d cevher" % _receipt.count, 9, RetroUI.TEXT_LIGHT, false, 0)
	var at := area.position + Vector2(6, 24)
	draw_string(THIN, at, "Derinlik %d m%s" % [int(_receipt.deep) * 10, "  Dolu bagaj" if _receipt.full else ""], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_DARK)
	draw_string(THIN, at + Vector2(0, 11), ("Temiz çıkış serisi %d" % _streak if _receipt.clean else "Hasarlı, seri bozuldu"), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.PEN_GREEN if _receipt.clean else RetroUI.PEN_RED)
	text(at + Vector2(0, 28), "x%.2f" % float(_receipt.many), 14, RetroUI.PEN_GOLD, false, 0)


func _draw_panels() -> void:
	for side in 2:
		var x := 0.0 if side == 0 else LEFT + WIDE
		draw_rect(Rect2(x, TOP, LEFT, 338), Color("2a2440"))
		for n in 9:
			draw_rect(Rect2(x, TOP + n * 40.0, LEFT, 1), Color("352d50"))
		var inner := LEFT - 4.0 if side == 0 else LEFT + WIDE
		draw_rect(Rect2(inner, TOP, 4, 338), RetroUI.INK_BLACK)
		draw_rect(Rect2(inner + (0.0 if side == 0 else 2.5), TOP, 1.5, 338), STEEL)
		for n in 2:
			var bolt := Vector2(x + 10 + n * 44, 352)
			draw_circle(bolt, 3.0, RetroUI.INK_BLACK)
			draw_circle(bolt, 2.0, STEEL_LIGHT)
	# PİL: çizgi, vinçle çıkmaya yetecek sınır
	var full := _fuel_max()
	var low := _pos.y > 0.0 and _fuel < _need() + 3.0
	var blink := low and int(clock * 7.0) % 2 == 0
	text(Vector2(17, 38), "PİL", 9, RetroUI.ACCENT_RED if blink else RetroUI.TEXT_LIGHT)
	var tube := Rect2(9, 45, 16, 132)
	draw_rect(Rect2(13, 41, 8, 4), RetroUI.INK_BLACK)
	box(tube, RetroUI.HEADER_DARK)
	var share := clampf(_fuel / full, 0.0, 1.0)
	var hue := RetroUI.ACCENT_RED if low else (RetroUI.ACCENT_AMBER if share < 0.45 else RetroUI.ACCENT_GREEN)
	draw_rect(Rect2(9, 45 + 132 * (1.0 - share), 16, 132 * share), hue)
	draw_rect(Rect2(10.5, 45 + 132 * (1.0 - share), 3, 132 * share), hue.lightened(0.4))
	for n in 5:
		draw_rect(Rect2(9, 45 + n * 26.4, 16, 1), Color(0, 0, 0, 0.35))
	if _pos.y > 0.0:
		var y := 45 + 132 * (1.0 - clampf(_need() / full, 0.0, 1.0))
		draw_rect(Rect2(6, y - 1, 22, 2.5), Color.WHITE)
	text(Vector2(17, 190), "%d" % ceili(_fuel), 10, hue)
	# BAGAJ
	var cap := _cap()
	text(Vector2(46, 38), "BAGAJ", 8, RetroUI.TEXT_LIGHT)
	text(Vector2(46, 50), "%d/%s" % [_weight, "~" if has_up("obez") else str(cap)], 10, RetroUI.ACCENT_AMBER if _weight >= cap else RetroUI.TEXT_LIGHT)
	box(Rect2(31, 55, 30, 122), RetroUI.HEADER_DARK)
	var cols := 2 if maxi(cap, _load.size()) <= 16 else 3
	var cell := 30.0 / cols
	var rows := ceili(120.0 / cell)
	for n in mini(cap, cols * rows):
		var at := Vector2(31 + (n % cols + 0.5) * cell, 177 - (n / cols + 0.5) * cell)
		draw_rect(Rect2(at - Vector2(cell, cell) * 0.5 + Vector2(0.75, 0.75), Vector2(cell - 1.5, cell - 1.5)), Color("3b3452"))
	var from := maxi(0, _load.size() - cols * rows)
	for n in range(from, _load.size()):
		var k := n - from
		_icon(int(_load[n].ore), Vector2(31 + (k % cols + 0.5) * cell, 177 - (k / cols + 0.5) * cell), cell, Color(0.6, 0.9, 1.0, 0.75) if _load[n].free else Color.WHITE)
	text(Vector2(46, 190), "x%.1f" % _mult(), 11, RetroUI.ACCENT_AMBER)
	# DİNAMİT, KANCA
	text(Vector2(34, 210), "DİNAMİT", 8, RetroUI.TEXT_DIM)
	for n in mini(_bombs, 10):
		var at := Vector2(10 + (n % 5) * 10.5, 216 + (n / 5) * 17)
		draw_rect(Rect2(at, Vector2(7, 13)), RetroUI.INK_BLACK)
		draw_rect(Rect2(at + Vector2(1, 1), Vector2(5, 11)), RetroUI.ACCENT_RED)
		draw_rect(Rect2(at + Vector2(1, 5), Vector2(5, 3)), RetroUI.PANEL_BEIGE)
	if _bombs == 0:
		text(Vector2(34, 228), "yok", 9, RetroUI.TEXT_DIM)
	text(Vector2(34, 264), "KANCA", 8, RetroUI.TEXT_DIM)
	var wait := 2.2 / (1.0 + up("far")) / swift()
	gauge(Rect2(9, 269, 50, 6), 1.0 - clampf(_hook_left / wait, 0.0, 1.0), RetroUI.SHIELD_BLUE if _hook_left > 0.0 else RetroUI.ACCENT_GREEN)
	text(Vector2(34, 292), "GÜRÜLTÜ", 8, RetroUI.TEXT_DIM)
	var loud := _noise / (50.0 if has_up("solucan") else 100.0)
	gauge(Rect2(9, 297, 50, 6), loud, Color("ff7a9a") if loud < 0.8 or int(clock * 8.0) % 2 == 0 else Color.WHITE)
	if _hunger > 0.05:
		text(Vector2(34, 320), "OBUR +%%%d" % roundi(_hunger * 100.0), 8, W3Forms.tint("obur"))
	elif _streak > 0:
		text(Vector2(34, 320), "SERİ %d" % _streak, 9, RetroUI.ACCENT_GREEN)
	# DERİNLİK cetveli
	text(Vector2(606, 38), "DERİNLİK", 8, RetroUI.TEXT_DIM)
	text(Vector2(606, 51), "%d m" % maxi(0, int(_pos.y / CELL) * 10), 11, RetroUI.TEXT_LIGHT)
	var rail := Rect2(590, 60, 14, 262)
	box(rail, RetroUI.HEADER_DARK)
	for n in 5:
		var y := 60 + n * 262.0 / 5.0
		draw_rect(Rect2(590, y, 14, 262.0 / 5.0), BAND_TINT[n])
		draw_rect(Rect2(590, y, 14, 1.5), RetroUI.INK_BLACK)
		draw_rect(Rect2(590, y + 1.5, 3, 262.0 / 5.0 - 1.5), BAND_TINT[n].lightened(0.3))
	draw_rect(Rect2(586, 60 + 262.0 * _record / 60.0, 22, 1.5), RetroUI.TEXT_LIGHT)
	_icon(GOLD, Vector2(597, 330), 14.0)
	var mark := 60 + 262.0 * clampf(_pos.y / CELL / 60.0, 0.0, 1.0)
	if not _worm.is_empty():
		var bite := 60 + 262.0 * clampf(_worm.at.y / CELL / 60.0, 0.0, 1.0)
		draw_circle(Vector2(583, bite), 4.5, RetroUI.INK_BLACK)
		draw_circle(Vector2(583, bite), 3.2, Color("ff7a9a"))
	draw_colored_polygon(PackedVector2Array([Vector2(604, mark), Vector2(613, mark - 6), Vector2(613, mark + 6)]), RetroUI.INK_BLACK)
	draw_colored_polygon(PackedVector2Array([Vector2(606, mark), Vector2(612, mark - 4), Vector2(612, mark + 4)]), RetroUI.ACCENT_AMBER)
	stamp("disket", 0, Vector2(622, mark - 2), 0.26)
	text(Vector2(606, 350), "%d. MADEN" % _archive, 8, RetroUI.ACCENT_AMBER)


func _draw_banner() -> void:
	if _mode == RIDE:
		text(Vector2(320, 336), "SOLUCAN SÜRÜYORSUN: WASD  %.0f" % ceilf(_ride_left), 12, RetroUI.ACCENT_GREEN)
	if _event.is_empty():
		return
	var info := EVENTS[_event.id]
	var wide := maxf(BOLD.get_string_size(info.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x, THIN.get_string_size(info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x) + 20.0
	var area := Rect2(320.0 - wide * 0.5, 30, wide, 27)
	box(area, RetroUI.HEADER_DARK)
	draw_rect(Rect2(area.position, Vector2(wide * _event.left / _event.full, 2.5)), info.tint)
	text(Vector2(320, 43), info.name, 11, info.tint, true, 0)
	draw_string(THIN, Vector2(320.0 - THIN.get_string_size(info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x * 0.5, 53), info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_LIGHT)
