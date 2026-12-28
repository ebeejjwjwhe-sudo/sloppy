class_name W5Oda
extends RefCounted
## WORLD 5: ZEMİN KAT. Sıra tabanlı roguelike'ın kuralı (çizimsiz). Esin: Into the Breach (niyet önceden görünür, itmek vurmaktan iyidir) ve 868-HACK (küçük oda, az tuş).
## Türü kıran tek kural: CAN YOK, ZEMİN VAR. Yediğin her darbe odandan en uzak kareleri siler, kalan kareler sonraki odaya taşınır. Kare biterse düşersin.
## Kareyi sen de silebilirsin (SİL): üstünde duran düşer. Köprüyü silersen KOPAR: senden ayrılan parça üstündekilerle birlikte gider (_snap).
## Koparma, özel kareler, diskler, küp, sunak ve geri alma Neon'un docs/bekleyen_w45 ile docs/sloppy5 tasarımından gelir.

const WIDE := 11
const TALL := 7
const ROOMS := 12
const WAYS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const REACH := 3
## Oda bu kadar tur sürerse boşluk acıkır: iki turda bir en uzak kareyi yer (kopan ada en önce). Kimse beklemekle kazanamaz.
const HUNGER := 18
const CHARGE := 3
const CUBE_TURNS := 6
const ALTAR_COST := 3
## Bu odalarda BOŞLUK sofra kurar: üç ada, kalabalık, her tur bir SİL hakkı.
const FEASTS: Array[int] = [3, 8]
const SAVE := "user://sloppy_world5.json"
const FOES: Dictionary[String, Dictionary] = {
	"tik": {"name": "TIKLAYICI", "hp": 2, "power": 1, "text": "Yanına gelir, ısırır. 1 kare."},
	"okcu": {"name": "REKLAMCI", "hp": 3, "power": 2, "text": "Hizana girince bütün sırayı vurur. 2 kare."},
	"sisko": {"name": "ŞİŞKİN DOSYA", "hp": 4, "power": 3, "text": "Yavaş. Çevresini ezer. 3 kare."},
	"kurt": {"name": "SOLUCAN", "hp": 1, "power": 1, "text": "Bastığı kareyi yer. Onu oyalama."},
	"zip": {"name": "ZIPZIP", "hp": 2, "power": 2, "text": "Üstüne zıplar, 2 kare. Altında kare yoksa kendi düşer."},
	"itici": {"name": "PİSTON", "hp": 2, "power": 2, "text": "Kırmızı karedekini iki kare iter. Kenara dayanırsan 2 kare gider."},
	"miknatis": {"name": "MIKNATIS", "hp": 3, "power": 1, "text": "Hizasındaysan seni kendine çeker. Yanındaysan ısırır, 1 kare."},
	"defrag": {"name": "BİRLEŞTİRİCİ", "hp": 10, "power": 3, "boss": true, "text": "Bütün sırayı ezer. Altını sil, adasını kopar ya da üstüne düşman it."},
	"format": {"name": "FORMAT", "hp": 18, "power": 3, "boss": true, "text": "Canı azaldıkça odanın daha çoğunu siler. Üstüne düşman it, saldırısı bozulsun."},
}
## Boss halleri: ad ve o halde canın en çok kaçta kaçı kalmış olur.
const FORMS: Dictionary[String, Array] = {
	"defrag": [["BİRLEŞTİRİCİ", 1.0], ["BİRLEŞTİRİCİ: TELAŞLI", 0.5]],
	"format": [["HIZLI FORMAT", 1.0], ["TAM FORMAT", 0.67], ["SIFIRLAMA", 0.34]],
}
const TILES: Dictionary[String, Dictionary] = {
	"yay": {"name": "YAYLI KARE", "text": "Üstüne gelen bir kare daha uçar."},
	"pil": {"name": "SİLGİ PİLİ", "text": "Basınca bir SİL hakkı."},
	"geri": {"name": "YEŞEREN KARE", "text": "Üstünde düşman ölürse ya da silinirse 2 kare verir."},
	"buz": {"name": "BUZ KARE", "text": "Üstüne gelen durana kadar kayar. Düşman kenarda duramaz."},
	"catlak": {"name": "ÇATLAK KARE", "text": "Üstünden ayrılınca düşer. Köprüyse arkası da kopar."},
	"civi": {"name": "ÇİVİLİ KARE", "text": "Boşluk onu en son yer, çivili ada kopmaz. İtilen düşmana batar."},
}
const PATCHES: Dictionary[String, Dictionary] = {
	"yay": {"name": "YAYLI ELDİVEN", "text": "Vurunca iki kare iter."},
	"sadaka": {"name": "GERİ DÖNÜŞÜM", "text": "Düşen her düşman 2 kare geri verir."},
	"kenar": {"name": "UÇURUM CESARETİ", "text": "Boşluğun yanındayken +1 vurursun."},
	"kol": {"name": "UZUN İMLEÇ", "text": "SİL iki kare daha uzağa yetişir."},
	"genis": {"name": "KALIN SİLGİ", "text": "SİL yanındaki bir kareyi de götürür."},
	"atla": {"name": "BOŞLUK BASAMAĞI", "text": "Bir karelik boşluğun üstünden atlarsın."},
	"bant": {"name": "KOLİ BANDI", "text": "Her darbe 1 kare eksik siler."},
	"uclu": {"name": "ÜÇÜNCÜ TOKAT", "text": "Her üçüncü vuruş iki kat."},
	"sarj": {"name": "YEDEK SİLGİ", "text": "SİL hakkı en çok 5. İki düşmanda bir hak gelir."},
	"domino": {"name": "DOMİNO", "text": "İtilen düşman çarptığına da vurur, onu da iter."},
	"kopya": {"name": "GÖLGE KOPYA", "text": "Son karede bir kez 10 kare geri gelir."},
	"dolgu": {"name": "DOLGU MACUNU", "text": "Hemen 7 kare."},
}
## İki yama yan yana gelince kendiliğinden kaynaşır; eskiler de çalışmayı sürdürür.
const FUSED: Dictionary[String, Dictionary] = {
	"bilardo": {"of": ["yay", "domino"], "name": "BİLARDO", "text": "Çarpışan ikisi de 2 yara alır, çarpılan iki kare uçar."},
	"fay": {"of": ["kol", "genis"], "name": "FAY HATTI", "text": "SİL üç karelik bir yarık açar. Ada kesmek için birebir."},
	"devir": {"of": ["sadaka", "sarj"], "name": "DEVRİDAİM", "text": "Düşen her düşman bir SİL hakkı verir."},
	"dans": {"of": ["atla", "kenar"], "name": "UÇURUM DANSI", "text": "Atladıktan sonraki vuruş +2 ve iki kare fazla iter."},
	"yedek": {"of": ["bant", "kopya"], "name": "YEDEK DÜNYA", "text": "Gölge Kopya 14 kare verir, her Boss'tan sonra yenilenir."},
	"vakum": {"of": ["kol", "sadaka"], "name": "VAKUM", "text": "SİL dört yanındaki düşmanları deliğe çeker."},
	"deprem": {"of": ["uclu", "domino"], "name": "DEPREM TOKADI", "text": "Üçüncü vuruş çevrendeki herkesi senden iter."},
	"zirh": {"of": ["bant", "dolgu"], "name": "ALÇI ZEMİN", "text": "Darbe kareyi önce çatlatır, ikincide düşürür."},
}
## İki kaynaşmanın kaynaşması.
const FINALS: Dictionary[String, Dictionary] = {
	"kita": {"of": ["fay", "devir"], "name": "KITA KAYMASI", "text": "Kopardığın ada üstündekileri döker, iki tur sonra geri yapışır."},
	"kara": {"of": ["vakum", "bilardo"], "name": "KARA DELİK", "text": "SİL bütün odayı deliğe doğru bir kare çeker."},
	"hali": {"of": ["dans", "yedek"], "name": "YÜRÜYEN ZEMİN", "text": "Boşluğa basınca en uzaktaki kare gelip ayağının altına girer."},
}
## Yama düşmeyen odaların ödülü: hepsi yama verseydi her koşu aynı bitiyordu (12 yamanın 11'i toplanıyordu).
const SUPPLIES: Dictionary[String, Dictionary] = {
	"kare": {"name": "4 KARE", "text": "Zeminin hemen büyür."},
	"silgi": {"name": "2 SİL", "text": "Sonraki odaya iki hakla fazla girersin."},
	"cila": {"name": "CİLA", "text": "Sonraki odada özel kareler iki kat."},
}
## BOŞLUK her kapıda kira keser: kat kat 2, 3, 4 kare.
const RENT: Array[int] = [2, 3, 4]
const PATCH_ROOMS: Array[int] = [0, 1, 3, 5, 7, 8]
const DISK_ORDER: Array[String] = ["duz", "bozuk", "cift", "sanal"]
const DISKS: Dictionary[String, Dictionary] = {
	"duz": {"name": "1.44 MB", "floor": 28, "text": "28 kare. Ne eksik ne fazla."},
	"bozuk": {"name": "BOZUK SEKTÖR", "floor": 23, "text": "23 kare. 3 SİL ile başlar, boşluktan atlar, her koparma +2 kare."},
	"cift": {"name": "ÇİFT TARAFLI", "floor": 25, "text": "25 kare. Bir kare fazla iter ama SİL iki kareye yetişir."},
	"sanal": {"name": "SANAL BELLEK", "floor": 36, "text": "36 kare. Düşen her düşman +1 kare. Boşluk 12 turda acıkır."},
}
## Geri alma ve önizleme bunları kopyalar.
## TEZGÂH odaları (fikir Codex'in kayan halısı): zemin sıra sıra çekilir, düşman yerinde kalır.
const LOOMS: Array[Dictionary] = [
	{"room": 2, "name": "TEZGÂH", "text": "Zemini sıra sıra çek. Düşman yerinde kalır."},
	{"room": 6, "name": "MAKAS TEZGÂHI", "text": "Çektiğin sıranın karşısı ters yöne kayar."},
	{"room": 10, "name": "KAÇIK TEZGÂH", "text": "Sağa sola iki kare birden kayar."},
]
const FRAMES: Array[Vector2i] = [Vector2i(4, 3), Vector2i(5, 3), Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4), Vector2i(7, 5), Vector2i(8, 5), Vector2i(9, 5), Vector2i(9, 6), Vector2i(10, 6), Vector2i(11, 6), Vector2i(11, 7)]
## Günlük koşunun puanı: [ad, birinin değeri]
const SCORES: Array[Array] = [["Geçilen oda", 500], ["Bitirme", 1000], ["Boşluğa düşen", 35], ["Vurarak biten", 15], ["Kopan ada", 50], ["Kalan kare", 10], ["Tur", -5], ["Geri alma", -50]]
const DAYS_KEPT := 60
const KEPT: Array[String] = ["_dice", "loom", "cells", "kinds", "back", "me", "foes", "patches", "fused", "cube", "altar", "charge", "turn", "here", "kills", "falls", "cuts", "_next", "_punch", "_wiped", "_copied", "_leapt", "_fell"]

signal happened(event: StringName, detail: Dictionary)

var on_disk := true
# Kalıcı
var best := 0
var wins := 0
## Boşluğa düşürülen toplam düşman.
var dropped := 0
var found: Array[String] = []
var disks: Array[String] = ["duz"]
var disk := "duz"
var starter := ""
var seen: Array[String] = []
## Günlük koşu rekorları: {"2026-12-28": puan}
var days: Dictionary[String, int] = {}
var top := 0
# Koşu
var state := "giris"
var won := false
var room := 0
## İkinci oda koparmayı öğreten hazır oda olsun mu (pencere açar).
var teach := false
var cells: Dictionary[Vector2i, bool] = {}
## Özel kareler: {yer: TILES anahtarı}
var kinds: Dictionary[Vector2i, String] = {}
## Birazdan geri gelecek kareler: {at: kalan tur}
var back: Dictionary[Vector2i, int] = {}
var me := Vector2i.ZERO
## Tezgâhın çerçevesi; boşsa oda tezgâh değildir.
var loom := Rect2i()
var foes: Array[Dictionary] = []
var patches: Array[String] = []
## Kaynaşmalar ve son kaynaşmalar.
var fused: Array[String] = []
var offer: Array[String] = []
## {at, left}: süresi dolmadan basılırsa zemin ve SİL verir, bir düşman uyandırır.
var cube: Dictionary = {}
## {at}: üstünde beklersen 3 kareye bir yama.
var altar: Dictionary = {}
var charge := 1
var undos := 1
var turn := 0
var here := 0
var kills := 0
var falls := 0
var cuts := 0
var _next := 1
var _punch := 0
var _wiped := false
var _copied := false
var _leapt := false
## Bu tur düşen düşman.
var _fell := 0
var _past := {}
var _polish := false
## Günlük koşudaysak tarihi, değilse boş. Kural ve odalar yalnız buna bağlıdır: kaydın, diskin ve bitirişin karışmaz.
var day := ""
## Hile kullanıldıysa rekor yazılmaz.
var clean := true
var rewinds := 0
## Son biten günlük koşu rekor mu kırdı.
var record := false
## Denetim için başka bir gün.
var calendar := ""
# Kuralların kendi zarı: geri alma onu da geri sarar, aynı hamle aynı sonucu verir. Pencere ve robot genel zarı kullanır.
var _rng := RandomNumberGenerator.new()
var _dice: int:
	get:
		return _rng.state
	set(value):
		_rng.state = value


func _init() -> void:
	_rng.seed = randi()


func _any(list: Array) -> Variant:
	return list[_rng.randi_range(0, list.size() - 1)]


func _mix(list: Array) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var held: Variant = list[i]
		list[i] = list[j]
		list[j] = held


# Günlük koşuda zar her odanın başında güne göre kurulur.
func _reseed(what: String) -> void:
	if day != "":
		_rng.seed = hash("%s %d %s" % [day, room, what])


func today() -> String:
	return calendar if calendar != "" else Time.get_date_string_from_system()


## Günün herkese aynı başlangıç yaması.
static func day_patch(date: String) -> String:
	var list: Array = PATCHES.keys().filter(func(id: String) -> bool: return id != "dolgu")
	return list[hash(date + " yama") % list.size()]


func daily_open() -> bool:
	return best >= 2 or "_kopardi" in seen


## Bugün ya da dünle biten, üst üste oynanmış gün sayısı.
func streak() -> int:
	var now := _day_number(today())
	var played := days.keys().map(_day_number)
	if now not in played:
		now -= 1
	var count := 0
	while now - count in played:
		count += 1
	return count


static func _day_number(date: String) -> int:
	return int(Time.get_unix_time_from_datetime_string(date)) / 86400


## SCORES sırasıyla kaçar tane.
func score_counts() -> Array[int]:
	return [ROOMS if state == "son" and won else room, int(state == "son" and won), falls, kills - falls, cuts, floor_left() if state == "son" and won else 0, turn, rewinds]


func points() -> int:
	var sum := 0
	var counts := score_counts()
	for i in counts.size():
		sum += counts[i] * int(SCORES[i][1])
	return maxi(0, sum)


# Günlük koşuda herkes aynı diskle, aynı zorlukta başlar.
func drive() -> String:
	return "duz" if day != "" else disk


func _veteran() -> int:
	return 0 if day != "" else mini(3, wins)


func has(id: String) -> bool:
	return id in patches or id in fused


func kind(at: Vector2i) -> String:
	return kinds.get(at, "")


func floor_left() -> int:
	return cells.size() + back.size()


func reach() -> int:
	return (2 if drive() == "cift" else REACH) + (2 if has("kol") else 0)


func most_charge() -> int:
	return (5 if has("sarj") else CHARGE) + int(drive() == "bozuk")


func hunger() -> int:
	return 12 if drive() == "sanal" else HUNGER - (2 if _veteran() >= 2 else 0)


func is_boss() -> bool:
	return room % 6 == 5


func is_feast() -> bool:
	return room in FEASTS


## Bu odanın LOOMS sırası, tezgâh değilse -1.
func loom_kind() -> int:
	return LOOMS.find_custom(func(item: Dictionary) -> bool: return item.room == room)


## 0 MASAÜSTÜ, 1 KAYIT DEFTERİ, 2 SIFIRINCI SEKTÖR
func layer() -> int:
	return clampi(room / 4, 0, 2)


static func row(id: String) -> Dictionary:
	return SUPPLIES[id] if SUPPLIES.has(id) else PATCHES[id] if PATCHES.has(id) else FUSED[id] if FUSED.has(id) else FINALS[id]


func start(daily := false) -> void:
	day = today() if daily else ""
	clean = true
	record = false
	rewinds = 0
	won = false
	room = 0
	kills = 0
	falls = 0
	cuts = 0
	turn = 0
	_punch = 0
	_copied = false
	_leapt = false
	_polish = false
	patches.clear()
	fused.clear()
	offer.clear()
	if disk not in disks:
		disk = "duz"
	charge = 2 if drive() == "bozuk" else 0
	if daily:
		patches.append(day_patch(day))
	elif starter != "" and starter in found and PATCHES.has(starter):
		patches.append(starter)
	_open(int(DISKS[drive()].floor) + (7 if has("dolgu") else 0))


# ---------------------------------------------------------------- oda

func _open(count: int) -> void:
	_reseed("oda")
	state = "oda"
	foes.clear()
	kinds.clear()
	back.clear()
	cube = {}
	altar = {}
	loom = Rect2i()
	undos = 1
	_past = {}
	_wiped = false
	_leapt = false
	_fell = 0
	here = 0
	charge = most_charge() if is_feast() else mini(most_charge(), charge + 1)
	count = clampi(count + (4 if is_feast() else 0), 4, WIDE * TALL)
	if teach and day == "" and room == 1 and count >= 14:
		_lesson(count)
	elif loom_kind() >= 0:
		_weave(count)
		_fill()
	else:
		_shape(count, 3 if is_feast() and count >= 22 else 2 if room > 0 and count >= 16 and _rng.randf() < 0.65 else 1)
		_fill()
	_plan()
	happened.emit(&"room", {"room": room})


## Adalar damla damla büyür, aralarını tek karelik köprü bağlar: kesilecek yer hep vardır.
func _shape(count: int, parts: int) -> void:
	cells.clear()
	var gaps: Array = [[], [5], [3, 7]][parts - 1]
	var far := Vector2i(_rng.randi_range(3, 7), _rng.randi_range(2, 4))
	cells[far] = true
	if parts > 1:
		cells.clear()
		var last := _rng.randi_range(1, 5)
		for i in gaps.size():
			var y: int = last if i == 0 else _rng.randi_range(1, 5)
			# Önceki köprüden bu köprüye yol.
			for step in range(mini(last, y), maxi(last, y) + 1):
				cells[Vector2i(gaps[i] - 1, step)] = true
			if i > 0:
				cells[Vector2i(gaps[i] - 2, last)] = true
				cells[Vector2i(gaps[i] - 3, last)] = true
			cells[Vector2i(gaps[i], y)] = true
			cells[Vector2i(gaps[i] + 1, y)] = true
			last = y
			far = Vector2i(gaps[i] + 1, y)
	var tries := 0
	while cells.size() < count:
		tries += 1
		var from: Vector2i = _any(cells.keys())
		var to: Vector2i = from + _any(WAYS)
		if inside(to) and (to.x not in gaps or tries > 1500):
			cells[to] = true
	if _rng.randf() < 0.5:
		var turned: Dictionary[Vector2i, bool] = {}
		for at in cells:
			turned[Vector2i(WIDE - 1 - at.x, at.y)] = true
		cells = turned
		far.x = WIDE - 1 - far.x
	me = _far_from(far)


## Tezgâh: delikli bir dikdörtgen. Kenardan çıkan kare karşıdan gelir.
func _weave(count: int) -> void:
	var size := FRAMES[-1]
	for frame in FRAMES:
		if frame.x * frame.y >= count * 1.2 + 2:
			size = frame
			break
	loom = Rect2i(Vector2i((WIDE - size.x) / 2, (TALL - size.y) / 2), size)
	cells.clear()
	for x in size.x:
		for y in size.y:
			cells[loom.position + Vector2i(x, y)] = true
	me = loom.position + Vector2i(_rng.randi_range(0, 1), _rng.randi_range(0, size.y - 1))
	# Tek parça kalarak delinir. Az karede bir tur yetmez: her turda en az bir uç kare gider.
	while cells.size() > count:
		var order := cells.keys()
		_mix(order)
		for at: Vector2i in order:
			if cells.size() <= count:
				return
			if at == me:
				continue
			cells.erase(at)
			if _distances(me).size() < cells.size():
				cells[at] = true


## Öğretici oda: karşı adada üç düşman, arada tek köprü.
func _lesson(count: int) -> void:
	cells.clear()
	for x in [6, 7]:
		for y in [2, 3, 4]:
			cells[Vector2i(x, y)] = true
	cells[Vector2i(5, 3)] = true
	me = Vector2i(3, 3)
	cells[me] = true
	cells[Vector2i(4, 3)] = true
	while cells.size() < count:
		var to: Vector2i = _any(cells.keys()) + _any(WAYS)
		if inside(to) and (to.x < 5 or cells.size() >= 42):
			cells[to] = true
	for at: Vector2i in [Vector2i(7, 2), Vector2i(7, 3), Vector2i(7, 4)]:
		_put("tik", at)
	charge = maxi(charge, 1)


func _fill() -> void:
	var menu: Array = ["tik"]
	if is_feast():
		menu = ["tik", "tik", "kurt", "zip"] if room < 6 else ["tik", "zip", "itici", "miknatis", "okcu"]
	elif room >= 6:
		menu = ["okcu", "kurt", "zip", "sisko", "sisko", "itici", "miknatis"]
	elif room >= 3:
		menu = ["tik", "okcu", "kurt", "zip", "itici"]
	elif room > 0:
		menu = ["tik", "okcu", "kurt"]
	# Her bitirişten sonra odalar biraz daha kalabalık.
	var many := 3 + room * 3 / 4 + _veteran()
	if room == 0:
		many = 2
	if is_feast():
		many = 8 + room / 3 + _veteran()
	if is_boss():
		_spawn("defrag" if room < 6 else "format")
		many = 2 + room / 8
	for i in mini(many, cells.size() * 2 / 5):
		_spawn(_any(menu), i % 2 == 0)
	if room == 0:
		return
	# Odada en çok iki çeşit özel kare: göz karışmasın.
	var bag: Array = [["yay", "pil", "geri"], ["buz", "catlak", "yay", "pil", "geri"], ["civi", "buz", "catlak", "pil", "geri"]][layer()]
	_mix(bag)
	var free: Array = cells.keys().filter(func(at: Vector2i) -> bool: return at != me and foe_at(at).is_empty())
	_mix(free)
	for i in mini((4 + layer()) * (2 if _polish else 1), free.size() - 6):
		kinds[free.pop_back()] = bag[i % 2]
	_polish = false
	if is_boss() or is_feast():
		return
	var far := _distances(me)
	free = free.filter(func(at: Vector2i) -> bool: return int(far.get(at, 99)) in [3, 4, 5])
	var luck := _rng.randf()
	if not free.is_empty() and (luck < 0.45 or loom.has_area()):
		cube = {"at": free[0], "left": CUBE_TURNS}
	elif not free.is_empty() and luck < 0.75:
		altar = {"at": free[0]}


func inside(at: Vector2i) -> bool:
	if loom.has_area():
		return loom.has_point(at)
	return at.x >= 0 and at.y >= 0 and at.x < WIDE and at.y < TALL


func _far_from(at: Vector2i) -> Vector2i:
	var far := _distances(at)
	var top := at
	for cell: Vector2i in far:
		if far[cell] > far[top]:
			top = cell
	return top


## whole: birazdan dönecek kareler de yol sayılır.
func _distances(from: Vector2i, whole := false) -> Dictionary[Vector2i, int]:
	var result: Dictionary[Vector2i, int] = {from: 0}
	var line: Array[Vector2i] = [from]
	while not line.is_empty():
		var at: Vector2i = line.pop_front()
		for way in WAYS:
			var to := at + way
			if (cells.has(to) or whole and back.has(to)) and not result.has(to):
				result[to] = result[at] + 1
				line.append(to)
	return result


func _spawn(which: String, near := false) -> Dictionary:
	var far := _distances(me)
	var free: Array = cells.keys().filter(func(at: Vector2i) -> bool: return at != me and foe_at(at).is_empty() and int(far.get(at, 99)) >= 3)
	if free.is_empty():
		return {}
	# Yarısı oyuncunun yakınına düşer: tek kesikle bütün oda gitmesin.
	if near:
		free.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return int(far.get(a, 99)) < int(far.get(b, 99)))
		free = free.slice(0, 6)
	return _put(which, _any(free))


func _put(which: String, at: Vector2i) -> Dictionary:
	var hp := int(FOES[which].hp) + (_veteran() * 2 if FOES[which].has("boss") else 0)
	var foe := {"id": _next, "kind": which, "at": at, "hp": hp, "max": hp, "aim": [] as Array[Vector2i], "wait": 0, "stun": 0, "rest": 0, "form": 0, "boss": FOES[which].has("boss")}
	_next += 1
	foes.append(foe)
	return foe


func foe_at(at: Vector2i) -> Dictionary:
	for foe in foes:
		if foe.at == at:
			return foe
	return {}


# ---------------------------------------------------------------- oyuncunun hamlesi

## Yürür ya da önündekine vurur. ZERO: bekler (sunaktaysa adak verir). Hamle sayıldıysa true.
func act(way: Vector2i) -> bool:
	if state != "oda":
		return false
	var to := me + way
	var foe := foe_at(to) if way != Vector2i.ZERO else {}
	var over := to + way
	var walks := cells.has(to)
	var leaps: bool = not walks and (has("atla") or drive() == "bozuk") and cells.has(over) and foe_at(over).is_empty()
	var rolls: bool = not walks and not leaps and has("hali") and inside(to) and cells.size() > 2
	if foe.is_empty() and not (walks or leaps or rolls):
		return false
	if not _wiped:
		_past = _copy()
	if way == Vector2i.ZERO:
		if altar.get("at") == me and cells.size() > ALTAR_COST + 1:
			_offer_up()
	elif not foe.is_empty():
		_hit(foe, way)
	elif leaps:
		var from := me
		me = over
		_leapt = has("dans")
		happened.emit(&"jump", {"from": from, "to": me})
		_leave(from)
		_arrive()
	else:
		if rolls:
			_roll(to)
		_walk(way)
	_end_turn()
	return true


## Tezgâhta bir hamle: x 0 yatay 1 dikey, y sıra (çerçeve içinde), z yön (-1, 1).
func pulls() -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	for axis in 2 if loom.has_area() else 0:
		for line in (loom.size.y if axis == 0 else loom.size.x):
			for dir: int in [-1, 1]:
				if can_pull(Vector3i(axis, line, dir)):
					result.append(Vector3i(axis, line, dir))
	return result


## Oyuncunun bastığı sırayı yöne çeker.
func own_pull(way: Vector2i) -> Vector3i:
	return Vector3i(0, me.y - loom.position.y, way.x) if way.x != 0 else Vector3i(1, me.x - loom.position.x, way.y)


## Bu karenin hamlede kaç kare kayacağı.
func slip(at: Vector2i, move: Vector3i) -> Vector2i:
	var spot := at - loom.position
	var line := spot.y if move.x == 0 else spot.x
	var step := 0
	if line == move.y:
		step = move.z * (2 if room == LOOMS[2].room and move.x == 0 else 1)
	elif room == LOOMS[1].room and line + move.y == (loom.size.y if move.x == 0 else loom.size.x) - 1:
		step = -move.z
	return Vector2i(step, 0) if move.x == 0 else Vector2i(0, step)


func _slid(at: Vector2i, move: Vector3i) -> Vector2i:
	var spot := at - loom.position + slip(at, move)
	return loom.position + Vector2i(posmod(spot.x, loom.size.x), posmod(spot.y, loom.size.y))


## Kayınca düşmanın içine girilecekse çekilmez.
func can_pull(move: Vector3i) -> bool:
	if state != "oda" or not loom.has_area() or absi(move.z) != 1 or move.y < 0 or move.y >= (loom.size.y if move.x == 0 else loom.size.x):
		return false
	var to := _slid(me, move)
	return (to == me or foe_at(to).is_empty()) and cells.keys().any(func(at: Vector2i) -> bool: return slip(at, move) != Vector2i.ZERO)


## Zemini çeker; tur harcar.
func pull(move: Vector3i) -> bool:
	if not can_pull(move):
		return false
	if not _wiped:
		_past = _copy()
	_pull(move)
	_end_turn()
	return true


func _pull(move: Vector3i) -> void:
	var slides: Dictionary[Vector2i, Vector2i] = {}
	for list: Dictionary in [cells, kinds, back]:
		var old := list.duplicate()
		list.clear()
		for at: Vector2i in old:
			list[_slid(at, move)] = old[at]
			slides[_slid(at, move)] = slip(at, move)
	me = _slid(me, move)
	happened.emit(&"pull", {"slides": slides})
	for foe: Dictionary in foes.duplicate():
		if not cells.has(foe.at):
			_fall(foe)
	_snap()
	if state == "oda":
		_arrive()


func _walk(way: Vector2i) -> void:
	var slide := false
	for i in WIDE:
		var from := me
		me += way
		happened.emit(&"move", {"from": from, "to": me, "slide": i > 0})
		_leave(from)
		_arrive()
		slide = slide or kind(me) == "buz"
		var on := me + way
		if state != "oda" or not (slide or kind(me) == "yay") or not cells.has(on) or not foe_at(on).is_empty():
			return


func _leave(from: Vector2i) -> void:
	if kind(from) == "catlak" and cells.has(from):
		_drop(from)
		_snap()


func _arrive() -> void:
	if kind(me) == "pil" and charge < most_charge():
		kinds.erase(me)
		charge += 1
		happened.emit(&"charge", {"at": me})
	if cube.get("at") == me:
		cube = {}
		charge = mini(most_charge(), charge + 1)
		happened.emit(&"cube", {"at": me})
		grow(3)
		_spawn("tik")


## Çatlak karedeysem yürüyünce to tarafında kalmayacak, düşecek kareler.
func cracks(to: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if kind(me) != "catlak" or not cells.has(to) or not foe_at(to).is_empty():
		return result
	result.append(me)
	var grid := cells.duplicate()
	grid.erase(me)
	for part in _loose(grid, to):
		result.append_array(part)
	return result


# YÜRÜYEN ZEMİN: en uzak boş kare ayağın altına gelir.
func _roll(to: Vector2i) -> void:
	var far := _distances(me)
	var top := me
	for cell: Vector2i in cells:
		if cell != me and foe_at(cell).is_empty() and (top == me or int(far.get(cell, 99)) > int(far.get(top, 99))):
			top = cell
	if top != me:
		cells.erase(top)
		kinds.erase(top)
	back.erase(to)
	cells[to] = true
	happened.emit(&"roll", {"from": top, "to": to})


func _offer_up() -> void:
	_reseed("sunak")
	altar = {}
	happened.emit(&"altar", {"at": me})
	_eat(ALTAR_COST)
	if state == "oda":
		var pool := _pool()
		var id: String = "dolgu" if pool.is_empty() else pool[0]
		if id == "dolgu":
			grow(7)
		gain(id)


func punch() -> int:
	var hit := 1
	if has("kenar") and WAYS.any(func(way: Vector2i) -> bool: return not cells.has(me + way)):
		hit += 1
	if _leapt:
		hit += 2
	if has("uclu") and _punch % 3 == 2:
		hit *= 2
	return hit


func _hit(foe: Dictionary, way: Vector2i) -> void:
	var third := has("uclu") and _punch % 3 == 2
	var hit := punch()
	var far := (2 if has("yay") else 1) + int(drive() == "cift") + (2 if _leapt else 0)
	_leapt = false
	_punch += 1
	happened.emit(&"punch", {"at": foe.at, "way": way, "amount": hit, "heavy": hit > 2})
	_harm(foe, hit)
	_push(foe, way, far)
	if third and has("deprem"):
		happened.emit(&"quake", {"at": me})
		for other: Dictionary in foes.duplicate():
			var gap: Vector2i = other.at - me
			if other != foe and maxi(absi(gap.x), absi(gap.y)) == 1:
				_push(other, Vector2i(signi(gap.x), 0) if gap.x != 0 else Vector2i(0, signi(gap.y)), 1)
	_snap()


func _harm(foe: Dictionary, amount: int) -> void:
	if foe not in foes:
		return
	foe.hp -= amount
	if foe.hp <= 0:
		foes.erase(foe)
		happened.emit(&"dead", {"at": foe.at, "kind": foe.kind, "form": foe.form})
		_count_kill()
		if kind(foe.at) == "geri":
			kinds.erase(foe.at)
			_gift(2)
	elif foe.boss:
		var form := 0
		var list := FORMS[foe.kind]
		for i in list.size():
			if foe.hp <= foe.max * float(list[i][1]):
				form = i
		if form > foe.form:
			foe.form = form
			foe.aim = [] as Array[Vector2i]
			foe.stun = 1
			happened.emit(&"form", {"at": foe.at, "kind": foe.kind, "form": form})


func _count_kill() -> void:
	kills += 1
	if has("sarj") and kills % 2 == 0:
		charge = mini(most_charge(), charge + 1)


## Boss itilmez. Boşluğa itilen düşer. Boss'a çarpan düşman onun saldırısını bozar.
func _push(foe: Dictionary, way: Vector2i, far: int) -> void:
	if foe.boss:
		return
	while far > 0 and foe in foes:
		far -= 1
		var from: Vector2i = foe.at
		var to := from + way
		var other := foe_at(to)
		if not other.is_empty():
			var hurt := 2 if has("bilardo") else 1
			if other.boss:
				happened.emit(&"crash", {"at": to})
				_harm(foe, 1)
				_harm(other, 1 + hurt)
				_break(other)
			elif has("domino"):
				happened.emit(&"crash", {"at": to})
				_harm(foe, hurt)
				_harm(other, hurt)
				if other in foes:
					_push(other, way, hurt)
			return
		if to == me:
			return
		foe.at = to
		foe.aim = [] as Array[Vector2i]
		if kind(from) == "catlak":
			_drop(from)
		if not cells.has(to):
			_fall(foe)
			return
		match kind(to):
			"yay":
				far += 1
			"buz":
				far = maxi(far, 1)
			"civi":
				happened.emit(&"spike", {"at": to})
				_harm(foe, 1)


## Kurulmuş saldırıyı bozar: Boss bir tur sersemler, 1 kare sana döner.
func _break(foe: Dictionary) -> void:
	if foe in foes and not foe.aim.is_empty():
		foe.stun = 1
		foe.aim = [] as Array[Vector2i]
		happened.emit(&"broke", {"at": foe.at})
		_gift(1)


func _fall(foe: Dictionary, bite := 2, cut := false) -> void:
	if foe not in foes:
		return
	if foe.boss:
		# Boss düşmez: tutunur, canı yanar, senin yanındaki adaya çıkar.
		happened.emit(&"cling", {"at": foe.at, "bite": bite})
		var free: Array = cells.keys().filter(func(at: Vector2i) -> bool: return at != me and foe_at(at).is_empty())
		if free.is_empty():
			cells[foe.at] = true
		else:
			foe.at = _any(free)
		_harm(foe, bite)
		_break(foe)
		return
	foes.erase(foe)
	falls += 1
	dropped += 1
	_fell += 1
	happened.emit(&"fall", {"at": foe.at, "kind": foe.kind, "cut": cut})
	_count_kill()
	if _fell == 3:
		charge = mini(most_charge(), charge + 1)
		happened.emit(&"double", {"at": foe.at})
	if has("devir"):
		charge = mini(most_charge(), charge + 1)
	var gift := (2 if has("sadaka") else 0) + int(drive() == "sanal")
	# Koparmanın iadesi zaten var; bağış yalnız tek tek düşende.
	if gift > 0 and not cut:
		_gift(gift)
	if dropped >= 15:
		_unlock("cift")


func _unlock(id: String) -> void:
	if id not in disks and on_disk:
		disks.append(id)
		happened.emit(&"disk", {"id": id})


# ---------------------------------------------------------------- SİL ve KOPARMA

func can_wipe(at: Vector2i) -> bool:
	return state == "oda" and charge > 0 and not _wiped and cells.has(at) and at != me and absi(at.x - me.x) + absi(at.y - me.y) <= reach()


## SİL'in götüreceği kareler.
func _targets(at: Vector2i) -> Array[Vector2i]:
	var list: Array[Vector2i] = [at]
	if has("fay"):
		var side := Vector2i.DOWN if absi(at.x - me.x) >= absi(at.y - me.y) else Vector2i.RIGHT
		for to: Vector2i in [at + side, at - side]:
			if cells.has(to) and to != me:
				list.append(to)
	elif has("genis"):
		var near: Array = WAYS.map(func(way: Vector2i) -> Vector2i: return at + way).filter(func(to: Vector2i) -> bool: return cells.has(to) and to != me)
		for to: Vector2i in near:
			if not foe_at(to).is_empty():
				near = [to]
				break
		if not near.is_empty():
			list.append(near[0])
	return list


## SİL: tur harcamaz, turda bir kez. Kare kalıcı gider.
func wipe(at: Vector2i) -> bool:
	if not can_wipe(at):
		return false
	_past = _copy()
	_wiped = true
	charge -= 1
	var list := _targets(at)
	happened.emit(&"wipe", {"at": at, "cells": list})
	var gift := 0
	for spot in list:
		gift += 2 if kind(spot) == "geri" else 0
		_drop(spot)
	if has("kara") or has("vakum"):
		_suck(at)
	_snap()
	_gift(gift)
	_check()
	return true


# VAKUM dört yanı, KARA DELİK bütün odayı bir kare çeker.
func _suck(hole: Vector2i) -> void:
	happened.emit(&"suck", {"at": hole, "all": has("kara")})
	var order := foes.duplicate()
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a.at - hole).length_squared() < (b.at - hole).length_squared())
	for foe: Dictionary in order:
		var gap: Vector2i = hole - foe.at
		if foe not in foes or foe.boss or absi(gap.x) + absi(gap.y) > (99 if has("kara") else 1):
			continue
		var to: Vector2i = foe.at + (Vector2i(signi(gap.x), 0) if absi(gap.x) >= absi(gap.y) else Vector2i(0, signi(gap.y)))
		if to == me or not foe_at(to).is_empty():
			continue
		foe.at = to
		foe.aim = [] as Array[Vector2i]
		if not cells.has(to):
			_fall(foe)


## Benden kopan parçalar. Çivili parça havada durur; birazdan dönecek kareler bağ sayılır.
func _loose(grid: Dictionary, home := me) -> Array[Array]:
	var left := {}
	for at: Vector2i in grid:
		left[at] = true
	for at in back:
		left[at] = true
	var result: Array[Array] = []
	var start_at := home
	while true:
		var part: Array[Vector2i] = [start_at]
		var nailed := false
		left.erase(start_at)
		var i := 0
		while i < part.size():
			nailed = nailed or kind(part[i]) == "civi"
			for way in WAYS:
				if left.erase(part[i] + way):
					part.append(part[i] + way)
			i += 1
		if start_at != home and not nailed:
			result.append(part)
		if left.is_empty():
			return result
		start_at = left.keys()[0]
	return result


static func refund(count: int, size: int) -> int:
	return size if count > 2 else [0, 1, 3][count]


## KOPARMA: benden ayrılan her parça üstündekilerle birlikte düşer. Üç düşman götüren koparma bedavadır.
func _snap() -> void:
	# Bu hamlede daha önce düşenler de sayılır (VAKUM'un çektiği, karenin üstündeki).
	var before := _fell
	for part: Array[Vector2i] in _loose(cells):
		var riders: Array = foes.filter(func(foe: Dictionary) -> bool: return foe.at in part)
		var gift := 0
		var solid := part.filter(func(at: Vector2i) -> bool: return cells.has(at))
		for at in part:
			gift += 2 if kind(at) == "geri" else 0
			cells.erase(at)
			back.erase(at)
			kinds.erase(at)
			_lose_things(at)
			happened.emit(&"drop", {"at": at})
			if has("kita"):
				back[at] = 2
		var count := 0
		var big := false
		for foe: Dictionary in riders:
			big = big or foe.boss
			count += int(not foe.boss)
			_fall(foe, 4, true)
		if count > 0 or big:
			cuts += 1
			gift += (1 if big else 0) + (2 if drive() == "bozuk" else 0)
			if not has("kita"):
				gift += refund(before + count, solid.size())
			if before + count >= 2:
				_unlock("bozuk")
		happened.emit(&"cut", {"cells": part, "count": before + count, "boss": big, "gift": gift if here < hunger() else 0})
		_gift(gift)


func _drop(at: Vector2i) -> void:
	cells.erase(at)
	kinds.erase(at)
	_lose_things(at)
	happened.emit(&"drop", {"at": at})
	var foe := foe_at(at)
	if not foe.is_empty():
		_fall(foe)


func _lose_things(at: Vector2i) -> void:
	for thing: Dictionary in [cube, altar]:
		if thing.get("at") == at:
			thing.clear()
			happened.emit(&"lost", {"at": at})


## Darbe: benden en uzak kareler silinir, üstündeki düşman da gider.
func lose(count: int) -> void:
	count = maxi(1, count - int(has("bant")))
	happened.emit(&"ouch", {"count": count, "at": me})
	_eat(count, has("zirh"))


func _eat(count: int, soft := false) -> void:
	var done := false
	for i in count:
		var far := _distances(me, true)
		var top := me
		var most := -1
		for cell: Vector2i in cells:
			# Kopuk kalan parça en önce, çivili kare en son gider.
			var away := int(far.get(cell, 99)) + (0 if kind(cell) == "civi" else 200)
			# Boss'un bastığı kare yenmez: yoksa beklemek onu bedavaya öldürüyordu.
			if cell != me and away > most and not foe_at(cell).get("boss", false):
				most = away
				top = cell
		if top == me:
			done = true
			break
		if soft and not kinds.has(top):
			kinds[top] = "catlak"
			happened.emit(&"crack", {"at": top})
		else:
			_drop(top)
	if (done or cells.size() <= 1) and state == "oda":
		if has("kopya") and not _copied:
			_copied = true
			happened.emit(&"copy", {})
			grow(14 if has("yedek") else 10)
		else:
			_over(false)


## BOŞLUK'un iadesi. Acıkınca vermez: yoksa Boss'un çağırdıklarını düşürerek sonsuza dek zemin biriktiriliyordu.
func _gift(count: int) -> void:
	if here < hunger():
		grow(count)


## Kare geri gelir: odanın kenarından büyür.
func grow(count: int) -> void:
	for i in count:
		var edge: Array[Vector2i] = []
		for cell: Vector2i in cells:
			for way in WAYS:
				if inside(cell + way) and not cells.has(cell + way) and not back.has(cell + way):
					edge.append(cell + way)
		if edge.is_empty():
			return
		var at: Vector2i = _any(edge)
		cells[at] = true
		happened.emit(&"grow", {"at": at})


# ---------------------------------------------------------------- geri alma ve önizleme

func _copy() -> Dictionary:
	var result := {}
	for key in KEPT:
		var value: Variant = get(key)
		result[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	return result


func _paste(data: Dictionary) -> void:
	for key: String in data:
		set(key, data[key])


## Oda başına bir kez, turun başına döner.
func undo() -> bool:
	if state != "oda" or undos < 1 or _past.is_empty():
		return false
	undos -= 1
	rewinds += 1
	_paste(_past)
	_past = {}
	happened.emit(&"undo", {})
	return true


## Hamleyi bir kopyada gerçekten oynatır; kural iki kez yazılmaz. {foes: {id: {at, hp, gone}}, lost: kareler, gain: gelen kare}
func preview(way: Vector2i, wiped := Vector2i(-1, -1), move := Vector3i.ZERO) -> Dictionary:
	var twin := W5Oda.new()
	twin.on_disk = false
	twin.disk = disk
	twin.day = day
	twin.wins = wins
	twin.room = room
	twin.state = state
	twin._paste(_copy())
	var gain := [0]
	# İade kareleri rastgele yere biter: düşen bir karenin yerine gelirse de o kare düşmüş sayılır.
	var gone := {}
	twin.happened.connect(func(event: StringName, detail: Dictionary) -> void:
		gain[0] += int(event == &"grow")
		if event == &"drop":
			gone[detail.at] = true)
	if move.z != 0:
		if not can_pull(move):
			return {}
		twin._pull(move)
	elif way != Vector2i.ZERO:
		var foe := twin.foe_at(me + way)
		if foe.is_empty():
			return {}
		twin._hit(foe, way)
	elif not twin.wipe(wiped):
		return {}
	var lost: Array = gone.keys() if move.z != 0 else cells.keys().filter(func(at: Vector2i) -> bool: return gone.has(at) or not twin.cells.has(at))
	var result := {"foes": {}, "lost": lost, "gain": gain[0], "me": twin.me}
	for foe in foes:
		result.foes[foe.id] = {"at": foe.at, "hp": 0, "gone": true}
		for other in twin.foes:
			if other.id == foe.id:
				result.foes[foe.id] = {"at": other.at, "hp": other.hp, "gone": false}
	return result


# ---------------------------------------------------------------- düşmanın turu

func _end_turn() -> void:
	turn += 1
	here += 1
	_wiped = false
	for at: Vector2i in back.keys():
		back[at] -= 1
		if back[at] <= 0:
			back.erase(at)
			cells[at] = true
			happened.emit(&"grow", {"at": at})
	if _check():
		return
	for foe: Dictionary in foes.duplicate():
		if foe in foes and state == "oda":
			_foe_turn(foe)
	if state == "oda" and not cube.is_empty():
		cube.left -= 1
		if cube.left <= 0:
			_lose_things(cube.at)
	if state == "oda" and is_feast():
		charge = mini(most_charge(), charge + 1)
	if state == "oda" and here >= hunger() and (here - hunger()) % 2 == 0:
		happened.emit(&"hungry", {"first": here == hunger()})
		_eat(1)
	_fell = 0
	if state == "oda" and not _check():
		_plan()


func _foe_turn(foe: Dictionary) -> void:
	if foe.stun > 0:
		foe.stun -= 1
		return
	if not foe.aim.is_empty():
		_strike(foe)
		return
	foe.wait += 1
	if foe.kind == "sisko" and foe.wait % 2 == 1 or foe.kind == "zip":
		return
	_step(foe)


## Kırmızı kare herkesi vurur: oraya itilen düşman da yer.
func _strike(foe: Dictionary) -> void:
	var aim: Array[Vector2i] = foe.aim
	foe.aim = [] as Array[Vector2i]
	var hit := me in aim
	var power := int(FOES[foe.kind].power)
	happened.emit(&"strike", {"kind": foe.kind, "at": foe.at, "cells": aim, "hit": hit})
	if foe.boss:
		# Son sıfırlamadan sonra kare tek turda döner: adada mahsur kalma uzun sürmez.
		var gone := 3 if foe.kind == "defrag" or foe.form == 0 else 1
		for at in aim:
			# FORMAT dört yanını bırakır: yoksa çapraz desen oyuncuyu tek karede bırakıyor, beklemekten başka hamle kalmıyordu.
			var beside: bool = foe.kind == "format" and absi(at.x - me.x) + absi(at.y - me.y) == 1
			if cells.has(at) and at != me and at != foe.at and not beside and kind(at) != "civi":
				cells.erase(at)
				back[at] = gone
				happened.emit(&"drop", {"at": at})
				var other := foe_at(at)
				if not other.is_empty():
					_fall(other)
		foe.rest = 1
		if hit:
			lose(power)
		if foe.kind == "format" and foe in foes and foes.size() < 3 + foe.form and state == "oda":
			_spawn(_any(["tik", "zip", "itici"]))
		return
	if foe.kind == "itici":
		var way: Vector2i = aim[0] - foe.at
		if hit:
			_shove(way, 2, true)
		else:
			var other := foe_at(aim[0])
			if not other.is_empty():
				_push(other, way, 2)
		return
	if foe.kind == "miknatis":
		if hit and me == aim[0]:
			lose(1)
		elif hit:
			_shove(aim[0] - aim[1], 1, false)
		return
	for other: Dictionary in foes.duplicate():
		if other != foe and other.at in aim:
			_harm(other, maxi(1, power - 1))
	if hit:
		lose(power)
	if foe.kind == "zip" and foe in foes and not hit and state == "oda":
		if not cells.has(aim[0]):
			foe.at = aim[0]
			_fall(foe)
		elif foe_at(aim[0]).is_empty():
			foe.at = aim[0]


# Oyuncu itilir ya da çekilir: kenarda tutunur, düşmez.
func _shove(way: Vector2i, far: int, pay: bool) -> void:
	for i in far:
		var to := me + way
		var foe := foe_at(to)
		if not foe.is_empty():
			_harm(foe, 1)
			return
		if not cells.has(to):
			if pay:
				lose(2)
			return
		var from := me
		me = to
		happened.emit(&"move", {"from": from, "to": me, "slide": true})
		_leave(from)
		_arrive()
		if state != "oda":
			return


func _step(foe: Dictionary) -> void:
	var far := _distances(me)
	var to: Vector2i = foe.at
	for way in WAYS:
		var at: Vector2i = foe.at + way
		if cells.has(at) and at != me and foe_at(at).is_empty() and int(far.get(at, 99)) < int(far.get(to, 99)):
			to = at
	if to == foe.at:
		return
	var from: Vector2i = foe.at
	foe.at = to
	# Solucan köprüyü yemez: ada koparmak yalnız oyuncunun işidir.
	if foe.kind == "kurt" and floor_left() > 6:
		var grid := cells.duplicate()
		grid.erase(from)
		if _loose(grid).is_empty():
			cells.erase(from)
			kinds.erase(from)
			_lose_things(from)
			happened.emit(&"drop", {"at": from})


# Her düşman bir sonraki turda nereye vuracağını şimdiden gösterir.
func _plan() -> void:
	for foe in foes:
		if not foe.aim.is_empty() or foe.stun > 0:
			continue
		var gap: Vector2i = me - foe.at
		var near := absi(gap.x) + absi(gap.y) == 1
		var way := Vector2i(signi(gap.x), signi(gap.y))
		var aim: Array[Vector2i] = []
		match foe.kind:
			"tik", "kurt", "itici":
				if near:
					aim = [me]
			"okcu", "miknatis":
				if gap.x == 0 or gap.y == 0:
					var at: Vector2i = foe.at + way
					while inside(at):
						aim.append(at)
						if at == me and foe.kind == "miknatis":
							break
						at += way
			"sisko":
				if maxi(absi(gap.x), absi(gap.y)) <= 1:
					for dx in range(-1, 2):
						for dy in range(-1, 2):
							if dx != 0 or dy != 0:
								aim.append(foe.at + Vector2i(dx, dy))
			"zip":
				if absi(gap.x) + absi(gap.y) <= 4:
					aim = [me]
				else:
					aim = [foe.at + Vector2i(signi(gap.x) * mini(2, absi(gap.x)), signi(gap.y) * mini(1, absi(gap.y)))]
			"defrag", "format":
				if foe.rest > 0:
					foe.rest -= 1
				else:
					aim = _boss_aim(foe)
		foe.aim = aim


func _line(across: bool, at: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for i in WIDE if across else TALL:
		result.append(Vector2i(i, at) if across else Vector2i(at, i))
	return result


## Hâl arttıkça alan büyür ama her saldırıdan tek adımla çıkılır.
func _boss_aim(foe: Dictionary) -> Array[Vector2i]:
	var ways: Array = WAYS.filter(func(way: Vector2i) -> bool: return cells.has(me + way) and foe_at(me + way).is_empty())
	var out: Vector2i = _any(ways) if not ways.is_empty() else Vector2i.UP
	# Kaçış yönü out: sıra ona dik geçer.
	var across := out.x == 0
	var aim := _line(across, me.y if across else me.x)
	if foe.kind == "defrag":
		if foe.form > 0:
			for at in _line(not across, foe.at.x if across else foe.at.y):
				if at != me + out and at not in aim:
					aim.append(at)
		return aim
	if foe.form == 0:
		aim.append_array(_line(across, me.y - out.y if across else me.x - out.x))
		return aim
	aim.clear()
	if foe.form == 1:
		for at: Vector2i in cells:
			if (at.x + at.y - me.x - me.y) % 2 == 0:
				aim.append(at)
		return aim
	# SIFIRLAMA: yanındaki iki kare dışında her yer. Biri Boss'a en yakın olandır, yoksa ona hiç varılmaz.
	ways.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (me + a - foe.at).length_squared() < (me + b - foe.at).length_squared())
	var safe: Array = ways.slice(0, 2).map(func(way: Vector2i) -> Vector2i: return me + way)
	if safe.is_empty():
		safe = [me]
	for at: Vector2i in cells:
		if at not in safe:
			aim.append(at)
	return aim


func danger(at: Vector2i) -> int:
	var sum := 0
	for foe in foes:
		if at in foe.aim:
			sum += int(FOES[foe.kind].power)
	return sum


func _check() -> bool:
	if state != "oda":
		return true
	if not foes.is_empty():
		return false
	for at: Vector2i in back:
		cells[at] = true
	back.clear()
	if day == "":
		best = maxi(best, room + 1)
	if is_boss() and has("yedek"):
		_copied = false
	if room + 1 >= ROOMS:
		_over(true)
		return true
	state = "yama"
	_reseed("yama")
	if room in PATCH_ROOMS:
		offer.assign(_pool().slice(0, 3))
		if offer.size() < 3 and "dolgu" not in offer:
			offer.append("dolgu")
	else:
		offer.assign(SUPPLIES.keys())
	happened.emit(&"clear", {"room": room})
	store()
	return true


## Alınmamış yamalar karışık; çoğu zaman en başta eldekiyle kaynaşacak bir tane durur.
func _pool() -> Array:
	var pool: Array = PATCHES.keys().filter(func(id: String) -> bool: return not has(id))
	_mix(pool)
	if _rng.randf() < 0.75:
		for id: String in pool:
			if fuses(id) != "":
				pool.erase(id)
				pool.push_front(id)
				break
	return pool


## Bu yama alınırsa açılacak kaynaşma.
func fuses(patch: String) -> String:
	for id in FUSED:
		var of: Array = FUSED[id].of
		if patch in of and id not in fused and not has(patch) and has(of[0] if of[1] == patch else of[1]):
			return id
	return ""


func gain(patch: String) -> void:
	_note(patch)
	if not has(patch):
		patches.append(patch)
	for table: Dictionary in [FUSED, FINALS]:
		for id: String in table:
			if id not in fused and has(table[id].of[0]) and has(table[id].of[1]):
				fused.append(id)
				var fresh := id not in found
				_note(id)
				happened.emit(&"fuse", {"id": id, "final": table == FINALS, "fresh": fresh})


func _note(id: String) -> void:
	if id not in found:
		found.append(id)


func pick(patch: String) -> void:
	if state != "yama" or patch not in offer:
		return
	if PATCHES.has(patch):
		gain(patch)
	elif patch == "silgi":
		charge = mini(most_charge(), charge + 2)
	_polish = patch == "cila"
	room += 1
	# Boss'tan sonra zemin gelir.
	_open(maxi(4, floor_left() - RENT[layer()]) + (6 if room % 6 == 0 else 0) + (7 if patch == "dolgu" else 4 if patch == "kare" else 0))


func _over(good: bool) -> void:
	state = "son"
	won = good
	wins += int(won and day == "")
	if day != "" and clean:
		record = points() > int(days.get(day, 0))
		days[day] = maxi(points(), int(days.get(day, 0)))
		top = maxi(top, points())
	if won:
		_unlock("sanal")
	happened.emit(&"over", {"won": won})
	store()


# ---------------------------------------------------------------- kayıt

func store() -> void:
	if not on_disk:
		return
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"best": best, "wins": wins, "dropped": dropped, "found": found, "disks": disks, "disk": disk, "starter": starter, "seen": seen, "days": days, "top": top}))


func restore() -> void:
	if not on_disk or not FileAccess.file_exists(SAVE):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not data is Dictionary:
		return
	best = clampi(W4Yol._whole(data.get("best")), 0, ROOMS)
	wins = maxi(0, W4Yol._whole(data.get("wins")))
	dropped = maxi(0, W4Yol._whole(data.get("dropped")))
	found.assign(_ids(data.get("found"), PATCHES.keys() + FUSED.keys() + FINALS.keys()))
	disks.assign(_ids(data.get("disks"), DISK_ORDER))
	if "duz" not in disks:
		disks.push_front("duz")
	if wins > 0 and "sanal" not in disks:
		disks.append("sanal")
	seen.assign(_ids(data.get("seen"), []))
	days.clear()
	top = maxi(0, W4Yol._whole(data.get("top")))
	if data.get("days") is Dictionary:
		var dates: Array = data.days.keys().filter(func(date: Variant) -> bool: return date is String and date.length() == 10 and _day_number(date) > 0)
		dates.sort()
		for date: String in dates.slice(-DAYS_KEPT):
			days[date] = maxi(0, W4Yol._whole(data.days[date]))
			top = maxi(top, days[date])
	disk = str(data.get("disk", "duz"))
	if disk not in disks:
		disk = "duz"
	starter = str(data.get("starter", ""))
	if starter not in found or not PATCHES.has(starter):
		starter = ""


## Kayıttan yalnız tanınan adlar; allowed boşsa hepsi.
static func _ids(list: Variant, allowed: Array) -> Array:
	var result := []
	if list is Array:
		for id: Variant in list:
			if id is String and id not in result and (allowed.is_empty() or id in allowed):
				result.append(id)
	return result


# ---------------------------------------------------------------- robot

## Orta karar oyuncu: işaretli kareden çekilir, boşluğa itebiliyorsa iter, köprü kesmeye değiyorsa keser.
func bot() -> void:
	match state:
		"giris", "son":
			var own: Array = found.filter(func(id: String) -> bool: return PATCHES.has(id))
			starter = own.pick_random() if not own.is_empty() else ""
			start()
		"yama":
			var good: Array = offer.filter(func(id: String) -> bool: return fuses(id) != "")
			pick(good[0] if not good.is_empty() else offer.pick_random())
		"oda":
			if charge > 0 and not _wiped and floor_left() > 6:
				_bot_wipe()
				if state != "oda":
					return
			var top := -INF
			var go := Vector2i.ZERO
			for way: Vector2i in WAYS + ([Vector2i.ZERO] as Array[Vector2i]):
				var to := me + way
				var foe := foe_at(to) if way != Vector2i.ZERO else {}
				var score := randf() * 0.3
				if not foe.is_empty():
					var sure: bool = foe.hp <= punch() or not foe.boss and not cells.has(to + way)
					score += (5.0 if sure else 2.4) - 2.0 * danger(me) + (2.0 * danger(me) if sure and foes.size() == 1 else 0.0)
				elif way != Vector2i.ZERO and not cells.has(to):
					continue
				else:
					score -= 2.0 * danger(to) + 0.5 * cracks(to).size()
					var close := 99
					for other in foes:
						close = mini(close, absi(other.at.x - to.x) + absi(other.at.y - to.y))
					score -= 0.25 * close
					if cube.has("at"):
						score -= 0.35 * (absi(cube.at.x - to.x) + absi(cube.at.y - to.y))
				if score > top:
					top = score
					go = way
			var drag := Vector3i.ZERO
			for move in pulls():
				var ahead := preview(Vector2i.ZERO, Vector2i(-1, -1), move)
				var score: float = 4.2 * ahead.foes.values().filter(func(row: Dictionary) -> bool: return row.gone).size() - ahead.lost.size() + ahead.gain - 2.0 * danger(ahead.me) - 1.0
				if score > top:
					top = score
					drag = move
			if drag.z != 0:
				pull(drag)
			else:
				act(go)


func _bot_wipe() -> void:
	var top := 2.5
	var best_at := me
	for at: Vector2i in cells:
		if not can_wipe(at):
			continue
		var gone := {}
		for spot in _targets(at):
			gone[spot] = true
		var grid := cells.duplicate()
		for spot: Vector2i in gone:
			grid.erase(spot)
		var score := 0.0
		for part in _loose(grid):
			var count := foes.filter(func(foe: Dictionary) -> bool: return (foe.at in part or foe.at in _targets(at)) and not foe.boss).size()
			score += refund(count, part.size()) - part.size()
			for spot: Vector2i in part:
				gone[spot] = true
		for foe in foes:
			if gone.has(foe.at):
				score += 4.5 if foe.boss else minf(4.0, 1.5 + foe.hp) if foes.size() > 1 or foe.hp > 1 else 0.0
		if score > top:
			top = score
			best_at = at
	if best_at != me:
		wipe(best_at)
