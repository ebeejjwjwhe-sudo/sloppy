extends W3Kat
## 18. kat ALTI PARMAK SERBEST: güreş, ama rakibi rakiple tutarsın. Birinin elini tut; onun boşta kalan eli kırmızı eldivenin olur, değdiğini yakalar.
## Zincir fareden sallanır, savruldukça etrafı tokatlar. Bırakınca bütün zincir uçar, el ele duran ikililer sırayla patlar; ringin dışına giden öder. Sağ tık yalnız uçtakini atar.
## Arada bir ringdekiler üst üste çıkıp ADAMDAN DEV olur (w3_gures_dev.gd): parçaları tek tek koparılır, zincire takılır.
## Tarifler ve deneyim w3_gures_ekip.gd, görünüş w3_gures_cizim.gd, resimler tools/build_gures.py.

const Ekip := preload("res://scripts/w3/kat/w3_gures_ekip.gd")
const Cizim := preload("res://scripts/w3/kat/w3_gures_cizim.gd")
const Dev := preload("res://scripts/w3/kat/w3_gures_dev.gd")
const RECIPES := Ekip.RECIPES

const DEMOS: Array[Dictionary] = [
	{"id": "adamdev", "name": "ADAMDAN DEV: ÇEK, KOPAR"},
	{"id": "dolu", "name": "DÖRT HUY YAN YANA DİZİLİ"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ GÜREŞÇİLER"},
	{"id": "kay", "name": "ÜÇ ORTAK KÖŞEDE"},
	{"id": "kemer", "name": "ŞAMPİYON RİNGDE, BAŞI DÖNDÜ"},
	{"id": "son0", "name": "SON: DEV ELDİVEN"},
	{"id": "son1", "name": "SON: HALKA HALKA"},
	{"id": "son2", "name": "SON: KEMER TÖRENİ"},
]

const NAME := "ALTI PARMAK SERBEST"
const ICON := ["gr_sey", 0, 0.62, 1]
const HOW: Array[String] = [
	"Birini TUT. Boşta kalan eli eldivenin olur, değdiğini yakalar.",
	"SAVUR, BIRAK: zincir ringden uçsun. El ele ikililer patlar.",
	"Sağ tık yalnız uçtakini atar, zincir elinde kalır.",
	"Ucu kendi eline değdir: ÇEMBER olur, bırakınca yuvarlanır.",
]
const COUNT := "Ringden uçan"
const SHOW := {
	"verb": "TUT, SAVUR, RİNGDEN AT", "pay": "Ringden uçan her güreşçi para verir.",
	"steps": [["tut", "Bir güreşçiyi tut"], ["surukle", "Savur"], ["birak", "İpin dışına bırak"]],
	"time": 8.0, "warm": 6, "goal": "6 güreşçiyi ringden at",
}
const JOBS: Array[Dictionary] = [
	{"id": "zincir", "text": "4 kişilik zincir kur", "need": 4, "most": true, "did": "En uzun zincir", "how": [["tut", "Birini tut"], ["surukle", "Boş elini başkasına değdir, o da tutunsun"]]},
	{"id": "tokat", "text": "80 tokat at", "need": 80, "did": "Tokat", "how": [["tut", "Birini tut"], ["surukle", "Hızlıca savur, ayaktakilere çarpsın"]]},
	{"id": "ring", "text": "40 güreşçiyi ringden at", "need": 40, "did": "Ringden uçan", "how": [["surukle", "Zincir kur"], ["birak", "İpe doğru savururken bırak"], ["sag", "Yalnız uçtakini at"]]},
	{"id": "karisim", "text": "4 ayrı karışım yap", "need": 4, "most": true, "did": "Ayrı karışım", "how": [["surukle", "İki AYRI rengi el ele tutuştur"], ["birak", "Fırlat, huyları patlasın"]]},
	{"id": "cember", "text": "2 kez zincirden çember yap", "need": 2, "did": "Yuvarlanan çember", "how": [["surukle", "Zincirin ucunu kendi eline değdir"], ["birak", "Bırak, yuvarlansın"]]},
	{"id": "kemer", "text": "Şampiyonu devir, kemeri al", "need": 1, "sec": 80, "did": "Alınan kemer", "how": [["surukle", "Zincirle şampiyona vur"], ["birak", "İpe doğru it"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "RİNG TAHTEREVALLİ", "text": "Ring sallanıyor, seyirci sahaya indi! Hepsini zincire tak, eğim hangi yanaysa oraya savur.", "wait": "GÖSTERİ BİTSİN, RİNG SALLANACAK"}
const PEEK := {"sheet": "gr_guresci", "frame": 23, "frames": 2, "line": "Elimi tutar mısın? Altı parmağım var."}

const BOARD: Array[Dictionary] = [
	{"id": "ucret", "name": "GİŞE HASILATI", "text": "Her tokat ve uçan güreşçi daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "gr_simge", "frame": 26},
	{"id": "kol", "name": "UZUN ZİNCİR", "text": "Zincire bir güreşçi daha takılır.", "cost": 10.0, "grow": 1.75, "most": 7, "value": 1.0, "unit": "+", "base": 5.0, "sheet": "gr_simge", "frame": 6},
	{"id": "guc", "name": "BİLEK GÜCÜ", "text": "Fırlatılan zincir daha hızlı uçar.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.1, "unit": "x", "sheet": "gr_sey", "frame": 1},
	{"id": "tokat", "name": "NASIRLI AVUÇ", "text": "Tokat daha geniş, daha çok öder.", "cost": 8.0, "grow": 1.6, "most": 6, "value": 0.2, "unit": "x", "sheet": "gr_sey", "frame": 0},
	{"id": "kalaba", "name": "KALABALIK SOYUNMA ODASI", "text": "Ringe bir güreşçi daha çıkar.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 1.0, "unit": "+", "base": 8.0, "sheet": "gr_guresci", "frame": 0},
	{"id": "ip", "name": "GERGİN İP", "text": "İpler daha hızlı geri atar, aşmak kolaylaşır.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.12, "unit": "x", "sheet": "gr_sey", "frame": 12},
	{"id": "sayi", "name": "ALTIYA KADAR SAY", "text": "Tuşta hakem saydıkça daha çok öder.", "cost": 11.0, "grow": 1.62, "most": 6, "value": 0.4, "unit": "x", "sheet": "gr_guresci", "frame": 16},
	{"id": "koc", "name": "KÖŞE KOÇU", "text": "Huylar çabuk büyür, ortaklar sık dalar.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "gr_sey", "frame": 14},
	{"id": "zamk", "kind": "u", "name": "ZAMKLI FORMA", "text": "Zincirin gövdesine değen de sona yapışır.", "bad": "Zamklı el tokatta yavaş kalkar.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 40.0, "value": 1.0, "unit": "+", "sheet": "gr_sey", "frame": 10},
	{"id": "sol", "kind": "u", "name": "SOL ELDİVEN", "text": "Mavi bir eldiven kendi başına yakalar, fırlatır.", "bad": "Bazen ringin içine fırlatır.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 110.0, "value": 1.0, "unit": "+", "sheet": "gr_sey", "frame": 3},
	{"id": "iade", "kind": "u", "name": "TRİBÜN İADE EDER", "text": "Uçan her dördüncü adam geri fırlatılır, düştüğü yeri devirir.", "bad": "Arada sandalye de gelir.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 200.0, "value": 1.0, "unit": "+", "sheet": "gr_sey", "frame": 13},
	{"id": "golge", "kind": "u", "name": "ZİNCİRİN GÖLGESİ", "text": "Fırlattığın zincirin aynası da ters yana uçar.", "bad": "Gölge yarıdan az öder.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 300.0, "value": 1.0, "unit": "+", "sheet": "gr_simge", "frame": 12},
	{"id": "dev", "kind": "u", "name": "HORMONLU KADRO", "text": "Her altıncı gelen dev olur, üç kat öder.", "bad": "Zincirde iki yer kaplar.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 420.0, "value": 1.0, "unit": "+", "sheet": "gr_simge", "frame": 14},
	{"id": "zil", "kind": "u", "name": "GONG ŞAŞIRDI", "text": "Gong durmadan çalar, herkesi havaya zıplatır.", "bad": "Gong çalınca yerdeki tuş da bozulur.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 560.0, "value": 1.0, "unit": "+", "sheet": "gr_sey", "frame": 8},
]

const THINGS: Array[Dictionary] = [
	{"id": "hakem", "name": "HAKEM DE UÇTU", "text": "Kuralları anlatıyordu. Havada devam etti.", "rare": 1, "sheet": "gr_guresci", "frame": 17},
	{"id": "tus", "name": "ALTI DEDİ", "text": "Hakem altıya kadar saydı. Parmağı o kadar.", "rare": 1, "sheet": "gr_guresci", "frame": 16},
	{"id": "ip", "name": "İP GERİ VERDİ", "text": "Attın, ip beğenmedi, geri yolladı.", "rare": 0, "sheet": "gr_sey", "frame": 12},
	{"id": "sandalye", "name": "SANDALYE DE GÜREŞÇİ", "text": "Lisansı var. Fotoğrafı da benziyor.", "rare": 1, "sheet": "gr_sey", "frame": 4},
	{"id": "uzun", "name": "BEŞLİ ZİNCİR", "text": "El ele tutuştular. İlk kez anlaştılar.", "rare": 1, "sheet": "gr_simge", "frame": 6},
	{"id": "cember", "name": "ÇEMBER OLDU", "text": "Baştaki kimdi, sondaki kimdi, unuttular.", "rare": 2, "sheet": "gr_simge", "frame": 25},
	{"id": "yolcu", "name": "YOLCU ALDI", "text": "Boş kol görünce tutundular. Durak yoktu.", "rare": 1, "sheet": "gr_guresci", "frame": 13},
	{"id": "seyirci", "name": "BİLETİ YANMADI", "text": "Ön sıradan aldı, ringe kadar girdi.", "rare": 1, "sheet": "gr_guresci", "frame": 23},
	{"id": "kola", "name": "REKLAM ARASI", "text": "Kutu yuvarlandı, sponsor memnun.", "rare": 2, "sheet": "gr_sey", "frame": 7},
	{"id": "kemer", "name": "UÇAN KEMER", "text": "Sahibini bulamadı, eline kondu.", "rare": 3, "sheet": "gr_sey", "frame": 5},
	{"id": "dev", "name": "BEŞ PARÇALIK ADAM", "text": "Üst üste çıktılar, tek adam oldular. Dağılınca kimse kiminle geldiğini bilemedi.", "rare": 3, "sheet": "gr_simge", "frame": 25},
	{"id": "sampiyon", "name": "ESKİ ŞAMPİYON", "text": "Bir dakika öncesine kadar yenisiydi.", "rare": 3, "sheet": "gr_guresci", "frame": 22},
]
const DEX: Array[Dictionary] = THINGS + Ekip.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "MİNDERDE SEKER", "text": "Fırlatılan zincir yerde durmaz, seke seke gider."},
	"buyume": {"name": "TUTULDUKÇA ŞİŞER", "text": "Zincirde bekleyen güreşçi şişer, yarı fazla öder."},
	"tekrar": {"name": "RÖVANŞ GÖRÜNTÜSÜ", "text": "Her fırlatışın saydam bir tekrarı da uçar."},
	"bulasma": {"name": "TOKAT BULAŞIR", "text": "Tokat yiyen, yanındakine de tokat atar."},
	"kavga": {"name": "İKİSİ BİR OLDU", "text": "Üst üste düşen iki güreşçi tek dev olur, üç kat öder."},
	"miknatis": {"name": "ELDİVEN ÇEKİYOR", "text": "Yakındaki güreşçiler zincirin ucuna kayar."},
	"yercekimsiz": {"name": "AY MİNDERİ", "text": "Tokat yiyen uzun uzun süzülür, ipi kolay aşar."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "zincir", "a": "zamk", "b": "kol", "name": "ZAMKLI ZİNCİR", "text": "Zincire iki güreşçi daha takılır."},
	{"id": "iki", "a": "sol", "b": "guc", "name": "İKİ EL DE SENİN", "text": "Sol eldivenin fırlattığı iki kat öder."},
	{"id": "tribun", "a": "iade", "b": "tokat", "name": "TRİBÜN DE DÖVÜYOR", "text": "Geri fırlatılan adam geniş dalgayla iner."},
	{"id": "bilet", "a": "golge", "b": "ucret", "name": "GÖLGE BİLET ALDI", "text": "Gölge zincir tam öder."},
	{"id": "devler", "a": "dev", "b": "kalaba", "name": "DEVLER LİGİ", "text": "Her üçüncü gelen dev olur."},
	{"id": "gong", "a": "zil", "b": "sayi", "name": "GONG DA SAYIYOR", "text": "Gong çalınca yerdeki herkes ödeme yapar."},
	{"id": "takim", "a": "kalaba", "b": "kale:sut", "name": "FUTBOLDAN GELENLER", "text": "Şampiyon çıkınca altı güreşçi birden ringe dalar."},
]

const BAKI: Dictionary = {
	"istif": {"need": "kol", "name": "KALABALIK UÇUŞ", "text": "Beş ve üstü zincirden uçanlar dörtte bir fazla öder."},
	"hinc": {"need": "ucret", "name": "RÖVANŞ", "text": "Kimse uçmazsa sıradaki fırlatış iki kat öder."},
	"uyku": {"need": "koc", "name": "UYURKEN GÜREŞ", "text": "Üç saniye dokunmazsan eldiven kendi güreşir."},
	"kibir": {"need": "guc", "name": "TEK HAMLEDE", "text": "Bir saniye içinde ringden çıkan üçte bir fazla öder."},
	"obur": {"need": "tokat", "name": "YİRMİNCİ TOKAT", "text": "Her yirminci tokat on kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "sandalye", "name": "SANDALYE DAĞITIYORLAR", "text": "Gökten sandalye iniyor, zincire tak, savur", "time": 13.0, "tint": "ff9a8a"},
	{"id": "yag", "name": "MİNDER YAĞLANDI", "text": "Kimse ayakta duramıyor, hepsi kayıyor", "time": 12.0, "tint": "ffe07a"},
	{"id": "ay", "name": "AY MAÇI", "text": "Yerçekimi izinli, hafif bir tokat yeter", "time": 12.0, "tint": "c8d8ff"},
	{"id": "hormon", "name": "HERKES HORMONLU", "text": "Yeni gelenlerin hepsi dev", "time": 13.0, "tint": "b8e05a"},
	{"id": "tahta", "name": "RİNG SALLANIYOR", "text": "Eğim nereye, sen oraya savur", "time": 13.0, "tint": "8fe8f0"},
	{"id": "seyirci", "name": "SEYİRCİ ATLADI", "text": "Bileti olan ringe giriyor, geri yolla", "time": 13.0, "tint": "8fe0a8"},
	{"id": "kemer", "name": "KEMER UÇUYOR", "text": "Şampiyonluk kemeri sahipsiz, yakala", "time": 14.0, "tint": "ffd95a"},
	{"id": "kola", "name": "REKLAM ARASI", "text": "Dev kutu yuvarlanıyor. Üç kez vur, patlasın", "time": 16.0, "tint": "ff7a7a"},
	{"id": "kose", "name": "KÖŞE DİREĞİ", "text": "Parlayan köşeye zincirin ucunu değdir, bırak: yüksekten in!", "time": 12.0, "tint": "ffd95a"},
]

const PAY := 0.05
const LEFT := 52.0
const RIGHT := 588.0
const OUT_L := 6.0
const OUT_R := 634.0
const FLOOR := 300.0
const STAND := 20.0
const HEAVY := 900.0
const SALONS: Array[String] = ["MERKEZ SALON", "TEL KAFES", "PLAJ", "ÇATI KATI"]
const CHAMPS: Array[String] = ["KOCA BURUN", "BEBEK YÜZ", "HALI GÖĞÜS", "KATLANIR ADAM", "ALTI PARMAK"]
## Üst şeritteki ortak kartları ve ringin çevresindeki yerleri.
const SEATS: Array[Vector2] = [Vector2(276, 46), Vector2(320, 46), Vector2(364, 46)]
const HOMES: Array[Vector2] = [Vector2(24, 268), Vector2(616, 268), Vector2(130, 330)]

var ekip := Ekip.new()
var art := Cizim.new()
var dev := Dev.new()
## KÖŞE DİREĞİ: hangi yan parlıyor (0 sol, 1 sağ, -1 yok), zincirin ucu şu an değiyor mu?
var corner_side := -1
var corner_ready := false
## Eldeki zincir: {men, pts (men + 1 nokta, ilki farede), vel, loop}
var rope: Dictionary = {"men": [], "pts": [], "vel": [], "loop": false}
var holding := false
## Uçan zincirler: rope gibi, ek olarak {age, n, outs, weak, ghost, fire}
var flocks: Array[Dictionary] = []
## Serbest duranlar: {uid, t (-1 sandalye), kind, at (gövde ortası), vel, state: 0 yürür, 1 uçar, 2 yerde; wait, size, ...}
var men: Array[Dictionary] = []
var acts: Array[Dictionary] = []
var champ: Dictionary = {}
var pin: Dictionary = {}
var belt: Dictionary = {}
var can: Dictionary = {}
var tilt := 0.0
var kick := 0.0
var sol := {"at": Vector2(560, 150), "wait": 2.0, "man": {}}
var finale: Dictionary = {}
var card := -1
var throw_wait := 0.0

var _uid := 0
var _open := 0
var _idle := 0.0
var _old_aim := Vector2(320, 150)
var _spawn := 0.0
var _came := 0
var _slaps := 0
var _back := 0
var _to_champ := 9
## Ringe kaç kez şampiyon ya da dev çağrıldı.
var _calls := 0
var _revenge := false
var _gong := 9.0
var _auto: Array[float] = [3.0, 5.0, 7.0]
var _catch_wait := 0.0
var _event := {}
var _event_left := 0.0
var _event_next := 20.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	dev.k = self
	if not ekip.unpack(game.progress.ring):
		ekip = Ekip.new()
	ekip.mature(self)
	_event_next *= rush()
	_open = ekip.opened()
	for i in 6:
		_man(Vector2(170 + i * 62, 0), {"calm": 3.0 if ekip.runs == 0 else 0.0, "state": 0})
	_man(Vector2(520, 0), {"kind": "hakem", "t": 0})


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


func _keep() -> void:
	game.progress.ring = ekip.pack()


func _learn(t: int, amount: int) -> void:
	if t < 0:
		return
	ekip.gain(self, t, amount)


# ---------------------------------------------------------------- sayılar

func land(x: float) -> float:
	return FLOOR + tilt * (x - 320.0)


func room_for() -> int:
	return 5 + int(up("kol")) + (2 if combo("zincir") else 0) + (4 if wild() else 0) + (6 if dev.on else 0)


func theme() -> int:
	return ekip.wins % 4


func gravity() -> float:
	return HEAVY * (0.4 if _is("ay") else 1.0)


func throw_power() -> float:
	return 1.25 * (1.0 + up("guc")) * minf(1.25, swift())


## Bu hızın altındaki ipten döner. Fırlatılan zincir kolay aşar, tokat yiyen zor.
func out_speed(thrown := false) -> float:
	return (290.0 if thrown else 540.0) * (1.0 - 0.5 * up("ip")) * (0.75 if rule("yercekimsiz") or _is("ay") else 1.0)


func length_of(man: Dictionary) -> float:
	var base := 58.0 if int(man.t) == 1 else 46.0
	if int(man.t) == 1 and ekip.evolved[1]:
		base = 72.0
	return base * (1.0 + (float(man.size) - 1.0) * 0.6)


## Zincirde kaç yer dolu (dev iki sayılır, yolcular sayılmaz).
func load_of(list: Array) -> int:
	var sum := 0
	for man: Dictionary in list:
		sum += 2 if man.size > 1.3 and man.kind != "sampiyon" else 1
	return sum


func tail() -> Vector2:
	return pad.aim if rope.men.is_empty() else rope.pts[rope.pts.size() - 1]


func tail_speed() -> Vector2:
	return Vector2.ZERO if rope.men.is_empty() else rope.vel[rope.vel.size() - 1]


## El ele duran ikililer: {kind, at (nokta sırası)}
func pairs_of(list: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in list.size() - 1:
		if int(list[i].t) >= 0 and int(list[i + 1].t) >= 0:
			out.append({"kind": Ekip.pair(list[i].t, list[i + 1].t), "at": i + 1})
	return out


func _want() -> int:
	return 8 + int(up("kalaba")) + (4 if wild() else 0)


# ---------------------------------------------------------------- güreşçiler

func _man(at: Vector2, extra := {}) -> Dictionary:
	_uid += 1
	var man := {"uid": _uid, "kind": "guresci", "t": randi() % _open, "at": at, "vel": Vector2.ZERO, "state": 0, "wait": 0.0, "goal": at.x, "think": randf(), "turn": 0.0, "size": 1.0, "gold": false, "hurt": 0.0, "calm": 0.0, "age": 0.0, "held": 0.0, "yan": [], "thrown": 0.0, "hop": randf_range(1.0, 4.0)}
	man.merge(extra, true)
	if int(man.state) == 0:
		man.at.y = land(man.at.x) - STAND * float(man.size)
	men.append(man)
	return man


## Yeni güreşçi iplerin üstünden atlayarak gelir.
func _enter(extra := {}) -> Dictionary:
	_came += 1
	var side := -1.0 if randf() < 0.5 else 1.0
	var more := {"state": 1, "vel": Vector2(-side * randf_range(150, 300), randf_range(-190, -90))}
	if _is("hormon") or has_up("dev") and _came % (3 if combo("devler") else 6) == 0:
		more.size = 1.6
	if randf() < 0.02 * luck():
		more.gold = true
	more.merge(extra, true)
	return _man(Vector2(320.0 + side * 330.0, 190.0), more)


func value_of(man: Dictionary) -> float:
	var worth := 1.0
	match str(man.kind):
		"sampiyon": worth = 14.0
		"hakem": worth = 2.0
		"seyirci": worth = 0.8
		"sandalye": worth = 0.6
	if man.gold:
		worth *= 4.0
	if float(man.size) > 1.3 and man.kind != "sampiyon":
		worth *= 3.0
	if int(man.t) >= 0 and man.kind == "guresci" and ekip.evolved[man.t]:
		worth *= 1.35
	if rule("buyume"):
		worth *= 1.0 + 0.5 * clampf(float(man.held) / 5.0, 0.0, 1.0)
	return worth


## Tokat: serbest duran uçar. Her çarpma buradan geçer.
func knock(man: Dictionary, push: Vector2, worth := 0.25, spread := true) -> void:
	if man.has("gone") or float(man.hurt) > 0.0:
		return
	man.hurt = 0.35
	man.state = 1
	man.vel = (push * (1.25 if rule("yercekimsiz") else 1.0)).limit_length(900.0)
	man.wait = 1.1
	if not pin.is_empty() and int(pin.uid) == int(man.uid):
		pin = {}
	_slaps += 1
	job("tokat")
	score()
	worth *= 1.0 + up("tokat")
	if baki("obur") and _slaps % 20 == 0:
		worth *= 10.0
	_earn(man.at, worth)
	play("tokat", randf_range(0.85, 1.25), 60, -3.0)
	if not quiet:
		fx.dust(man.at, 0.0, 3)
	if rule("bulasma") and spread:
		for other in men:
			if other != man and int(other.state) != 1 and other.at.distance_to(man.at) < 44.0:
				knock(other, push * 0.7, worth * 0.5, false)


## Ringin dışına gitti: seyirci tutar, para öder.
func _out(man: Dictionary, at: Vector2, from: Dictionary) -> void:
	man.gone = true
	var weak: float = from.get("weak", 1.0)
	var n: int = from.get("n", 1)
	var worth := value_of(man) * (1.0 + 0.14 * (n - 1)) * weak
	if n >= 5 and baki("istif"):
		worth *= 1.25
	if baki("kibir") and float(from.get("age", 9.0)) < 1.0:
		worth *= 1.33
	if from.get("angry", false):
		worth *= 2.0
	var side := 0.0 if at.x < 320.0 else 1.0
	var spot := Vector2(lerpf(46.0, 594.0, side), clampf(at.y, 110.0, 290.0))
	_earn(spot, worth, worth > 2.0)
	play("basamak", randf_range(0.8, 1.2), 70, -2.0)
	if acts.filter(func(act: Dictionary) -> bool: return int(act.kind) == 80).size() < 9:
		acts.append({"kind": 80, "at": Vector2(spot.x, 236.0), "vel": Vector2(randf_range(20, 60) * (1.0 if side < 0.5 else -1.0), 0), "t": 0.0, "life": 1.6, "man": man})
	if from.get("ghost", false):
		return
	job("ring")
	feat()
	ekip.runs += 1
	_opened_new()
	from.outs = int(from.get("outs", 0)) + 1
	if man.kind == "guresci":
		_learn(man.t, 1 + int(up("koc") * 0.5 + randf() * 0.5))
	match str(man.kind):
		"hakem": note("hakem", spot)
		"seyirci": note("seyirci", spot)
		"sandalye": note("sandalye", spot)
		"sampiyon": _crowned(spot)
	if man.kind != "sampiyon":
		_to_champ -= 1
	for other: Dictionary in man.yan:
		_out(other, at, from)
	man.yan = []
	if has_up("iade") and man.kind != "sampiyon":
		_back += 1
		if _back % 4 == 0:
			_enter({"thrown": 1.0, "vel": Vector2(randf_range(280, 420) * (1.0 if side < 0.5 else -1.0), -220), "at": Vector2(lerpf(10.0, 630.0, side), 190.0)} if randf() < 0.75 else {"kind": "sandalye", "t": -1, "thrown": 1.0})


func _step_men(delta: float) -> void:
	var tip := tail()
	var slip := _is("yag")
	for man in men:
		if man.has("gone"):
			continue
		man.age = float(man.age) + delta
		man.hurt = maxf(0.0, float(man.hurt) - delta)
		var size: float = man.size
		var ground := land(man.at.x) - STAND * size
		if int(man.state) == 1:
			man.vel.y += gravity() * (0.75 if rule("yercekimsiz") or int(man.t) == 2 else 1.0) * delta
			man.at += man.vel * delta
			man.turn = float(man.turn) + man.vel.x * 0.022 * delta * 2.0
			if _sides(man):
				continue
			if man.at.y >= ground and man.vel.y > 0.0:
				_landed(man, ground)
			continue
		if int(man.state) == 2:
			man.wait = float(man.wait) - delta
			man.vel.x += tilt * 900.0 * delta
			man.at.x += man.vel.x * delta
			man.vel.x *= exp(-(0.7 if slip else 5.0) * delta)
			man.at.y = land(man.at.x) - (9.0 if man.kind != "sandalye" else STAND * size)
			if _sides(man):
				continue
			if float(man.wait) <= 0.0:
				if man.kind == "sampiyon":
					_woke(man)
					continue
				man.state = 0
				man.turn = 0.0
			continue
		if man.kind == "sandalye":
			man.at.x = clampf(man.at.x + tilt * 200.0 * delta, LEFT + 12.0, RIGHT - 12.0)
			man.at.y = ground
			continue
		_walk(man, delta, ground, tip, slip)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	_spawn -= delta
	if _spawn <= 0.0 and not dev.on:
		_spawn = 0.3
		if men.filter(func(man: Dictionary) -> bool: return man.kind == "guresci").size() < _want():
			_enter()
		if ekip.runs > 3 and not men.any(func(man: Dictionary) -> bool: return man.kind == "hakem") and not rope.men.any(func(man: Dictionary) -> bool: return man.kind == "hakem") and randf() < 0.1:
			_enter({"kind": "hakem", "t": 0, "size": 1.0, "gold": false})


## Kenarlar: hızlıysa dışarı, yavaşsa ipten geri. true: ringden çıktı.
func _sides(man: Dictionary) -> bool:
	if man.at.x < OUT_L and man.vel.x < 0.0 or man.at.x > OUT_R and man.vel.x > 0.0:
		_out(man, man.at, {})
		return true
	var out_way: bool = man.at.x < LEFT and man.vel.x < 0.0 or man.at.x > RIGHT and man.vel.x > 0.0
	if out_way and absf(man.vel.x) < out_speed() and man.at.y > land(man.at.x) - 110.0:
		man.at.x = clampf(man.at.x, LEFT, RIGHT)
		man.vel.x *= -(0.8 + up("ip"))
		man.vel.y = minf(man.vel.y, -90.0)
		if absf(man.vel.x) > 120.0:
			note("ip", man.at)
			play("yapis", 0.8, 140, -6.0)
			art.twang(man.at.x)
	return false


func _landed(man: Dictionary, ground: float) -> void:
	man.at.y = ground
	if float(man.thrown) > 0.0:
		man.thrown = 0.0
		_shock(man.at, 105.0 if combo("tribun") else 58.0, 260.0, 0.3)
	if absf(man.vel.y) > 260.0 and man.kind != "sandalye":
		man.vel.y *= -0.38
		man.vel.x *= 0.8
		play("kon", 1.0, 90, -8.0)
		return
	man.vel.y = 0.0
	man.state = 2 if man.kind != "sandalye" else 0
	man.turn = 0.0
	if man.kind == "sandalye" or man.kind == "sampiyon":
		return
	if float(man.age) < 1.6 and float(man.hurt) <= 0.0 and man.wait <= 0.0:
		# Kendi atlayıp geldi: ayağa iner.
		man.state = 0
		return
	for other in men:
		if other == man or other.has("gone") or int(other.state) != 2 or other.at.distance_to(man.at) > 24.0 or other.kind == "sampiyon":
			continue
		if rule("kavga") and man.kind == "guresci" and other.kind == "guresci" and float(man.size) < 1.3:
			other.gone = true
			man.size = 1.6
			play("yapis", 0.7)
			return
		if pin.is_empty():
			pin = {"uid": man.uid, "low": other.uid, "at": man.at, "t": 0.0, "n": 0}
			man.wait = 2.6
			other.wait = 2.6
			return


func _walk(man: Dictionary, delta: float, ground: float, tip: Vector2, slip: bool) -> void:
	man.at.y = ground
	man.calm = maxf(0.0, float(man.calm) - delta)
	man.think = float(man.think) - delta
	man.hop = float(man.hop) - delta
	if float(man.calm) > 0.0:
		return
	if float(man.think) <= 0.0:
		man.think = randf_range(0.9, 2.4)
		man.goal = randf_range(LEFT + 24.0, RIGHT - 24.0)
		if slip and randf() < 0.5:
			man.state = 2
			man.wait = 1.4
			man.vel = Vector2(randf_range(-150, 150), 0)
			return
	var speed: float = [30.0, 52.0, 66.0, 44.0][maxi(0, man.t)]
	if rule("miknatis") and holding and absf(tip.x - man.at.x) < 130.0:
		man.goal = tip.x
		speed = 120.0
	var wish := signf(float(man.goal) - man.at.x) * speed if absf(float(man.goal) - man.at.x) > 5.0 else 0.0
	man.vel.x = lerpf(man.vel.x, wish + tilt * 420.0, 1.0 - exp(-(1.5 if slip else 8.0) * delta))
	man.at.x = clampf(man.at.x + man.vel.x * delta, LEFT + 10.0, RIGHT - 10.0)
	if int(man.t) == 2 and float(man.hop) <= 0.0 and man.kind == "guresci":
		man.hop = randf_range(2.5, 5.0)
		man.state = 1
		man.wait = 0.0
		man.age = 0.0
		man.vel = Vector2(randf_range(-120, 120), -330.0)


# ---------------------------------------------------------------- zincir

## Zincirin bir adımı: noktalar uçar, boylar korunur, minderin altına inilmez. hold sonluysa ilk nokta oradadır.
func _solve(line: Dictionary, delta: float, hold: Vector2, pull := 1.0) -> void:
	var pts: Array = line.pts
	var vel: Array = line.vel
	var list: Array = line.men
	var held := hold.is_finite()
	var last := pts.size() - 1
	var part := delta * 0.5
	if part <= 0.0 or list.is_empty():
		return
	for turn in 2:
		var old := pts.duplicate()
		for i in pts.size():
			if i == 0 and held:
				pts[0] = (pts[0] as Vector2).move_toward(hold, 1700.0 * pull * part)
				continue
			vel[i].y += gravity() * float(line.get("light", 1.0)) * part
			pts[i] += vel[i] * part
		for go in 7:
			for i in list.size():
				var span: Vector2 = pts[i + 1] - pts[i]
				var far := maxf(1.0, span.length())
				var fix := span * ((far - length_of(list[i])) / far)
				if i == 0 and held:
					pts[1] -= fix
				else:
					pts[i] += fix * 0.5
					pts[i + 1] -= fix * 0.5
			if line.loop:
				if held:
					pts[last] = pts[0]
				else:
					var both: Vector2 = (pts[0] + pts[last]) * 0.5
					pts[0] = both
					pts[last] = both
		for i in pts.size():
			if not (i == 0 and held) and pts[i].x > LEFT - 14.0 and pts[i].x < RIGHT + 14.0:
				pts[i].y = minf(pts[i].y, land(pts[i].x) - 7.0)
			vel[i] = ((pts[i] - old[i]) / part).limit_length(1300.0) * 0.996


func _hand(delta: float) -> void:
	throw_wait = maxf(0.0, throw_wait - delta)
	_catch_wait = maxf(0.0, _catch_wait - delta)
	if card >= 0:
		_idle = 0.0
		if not pad.fire:
			var seat := seat_at(pad.aim)
			if seat >= 0 and ekip.saved[seat] == 5 - card:
				_last(mini(card, 5 - card))
			card = -1
		return
	if not finale.is_empty():
		holding = false
		return
	if pad.tap and rope.men.is_empty():
		_idle = 0.0
		var seat := seat_at(pad.aim)
		if seat >= 0:
			card = ekip.saved[seat]
			return
		if not dev.grab(pad.aim, 62.0):
			_grab(84.0)
	if (pad.alt or pad.hop) and throw_wait <= 0.0:
		_idle = 0.0
		if rope.men.is_empty():
			play("tirnak", 0.7)
		else:
			_flick()
	holding = pad.fire
	if holding:
		_idle = 0.0
		if not rope.men.is_empty():
			_swing(delta)
			# Zincirin ucundaki eldiven de devin parçasını tutar.
			if dev.grip < 0 and not rope.men.is_empty() and not rope.loop and _catch_wait <= 0.0 and load_of(rope.men) < room_for():
				if not dev.grab(tail(), 34.0) and has_up("zamk"):
					for i in range(1, rope.pts.size() - 1):
						if dev.grip < 0:
							dev.grab(rope.pts[i], 24.0)
			dev.pull(tail(), delta)
		elif dev.grip >= 0:
			dev.pull(pad.aim, delta)
		elif not dev.grab(pad.aim, 40.0):
			_grab(36.0)
		return
	dev.let_go()
	if not rope.men.is_empty():
		release()
	else:
		_idle += delta
		_sleepwalk()


func seat_at(where: Vector2) -> int:
	for i in ekip.saved.size():
		if where.distance_to(SEATS[i]) < 20.0:
			return i
	return -1


## Farenin yanındaki elini verir.
func _grab(far: float) -> void:
	if _catch_wait > 0.0:
		return
	var best: Dictionary = {}
	for man in men:
		if not man.has("gone") and man.at.distance_to(pad.aim) < far + 12.0 * (float(man.size) - 1.0) and (best.is_empty() or man.at.distance_to(pad.aim) < best.at.distance_to(pad.aim)):
			best = man
	if best.is_empty():
		return
	rope.pts = [pad.aim]
	rope.vel = [Vector2.ZERO]
	rope.men = []
	rope.loop = false
	_join(best, pad.aim)


## Güreşçi zincirin sonuna takılır; öbür eli yeni uç olur.
func _join(man: Dictionary, from: Vector2) -> void:
	man.gone = true
	man.held = 0.0
	if not pin.is_empty() and int(man.uid) in [int(pin.uid), int(pin.low)]:
		pin = {}
	rope.men.append(man)
	var way: Vector2 = man.at - from
	way = way.normalized() if way.length() > 2.0 else Vector2.DOWN
	rope.pts.append(from + way * length_of(man))
	rope.vel.append(man.vel * 0.5)
	_catch_wait = 0.09
	var n: int = rope.men.size()
	job("zincir", float(n))
	if n >= 5:
		note("uzun", from)
	if man.kind == "guresci":
		_learn(man.t, 1)
	_earn(man.at, 0.3 * value_of(man))
	play("zincir", 0.85 + 0.08 * minf(9.0, n), 40, -2.0)
	jolt(0.8, 0.06)
	if not quiet:
		fx.burst(from, Ekip.TINT[maxi(0, man.t)], 5, 100.0)
		if load_of(rope.men) >= room_for():
			_say(from, "ZİNCİR DOLU, SAVUR!", RetroUI.ACCENT_AMBER)


func _swing(delta: float) -> void:
	var heavy: bool = rope.men.any(func(man: Dictionary) -> bool: return man.kind == "sampiyon")
	_solve(rope, delta, pad.aim, 0.6 if heavy else 1.0)
	for man: Dictionary in rope.men:
		man.held = float(man.held) + delta
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	var last: int = rope.pts.size() - 1
	var tip: Vector2 = rope.pts[last]
	# Değince hazır olur, uç sallanıp uzaklaşınca söner.
	var touched := corner_side >= 0 and tip.distance_to(corner_at()) < (72.0 if corner_ready else 38.0)
	if touched and not corner_ready:
		play("kon", 1.3)
	corner_ready = touched
	# Uç kendi eline değerse çember olur.
	if not rope.loop and rope.men.size() >= 4 and dev.grip < 0:
		var gap := tip.distance_to(pad.aim)
		if gap < 58.0 and gap >= 34.0:
			rope.pts[last] = tip.move_toward(pad.aim, 140.0 * delta)
			tip = rope.pts[last]
		if tip.distance_to(pad.aim) < 34.0:
			rope.loop = true
			note("cember", tip)
			_say(tip, "ÇEMBER! BIRAK, YUVARLANSIN", RetroUI.ACCENT_GREEN, 13)
			play("zincir_kop", 1.3)
	var full := load_of(rope.men) >= room_for()
	if not rope.loop and _catch_wait <= 0.0 and not full and dev.grip < 0:
		var far := 25.0 + 14.0 * up("tokat") * 0.5
		for man in men:
			if man.at.distance_to(tip) < far + 14.0 * (float(man.size) - 1.0):
				_join(man, tip)
				men = men.filter(func(other: Dictionary) -> bool: return not other.has("gone"))
				return
	_beat_with(rope, full or rope.loop)


## Savrulan gövdeler ve uç, serbest duranlara çarpar.
func _beat_with(line: Dictionary, tip_too: bool) -> void:
	var list: Array = line.men
	var weak: float = line.get("weak", 1.0)
	for i in list.size():
		var man: Dictionary = list[i]
		if man.has("out"):
			continue
		var at: Vector2 = (line.pts[i] + line.pts[i + 1]) * 0.5
		var vel: Vector2 = (line.vel[i] + line.vel[i + 1]) * 0.5
		_hit_champ(at, vel, line)
		dev.hit(at, vel, (1.0 if line == rope else 2.0) * (1.5 if int(man.t) == 0 else 1.0) * weak)
		_hit_can(at, vel)
		if vel.length() < 170.0:
			continue
		for other in men:
			if other.has("gone") or float(other.hurt) > 0.0 or other.at.distance_to(at) > 23.0 * maxf(float(man.size), float(other.size)):
				continue
			if line == rope and has_up("zamk") and load_of(rope.men) < room_for() and not rope.loop:
				other.hurt = 0.2
				_join(other, tail())
				return
			if int(man.t) == 3 and man.yan.size() < (4 if ekip.evolved[3] else 2) and other.kind != "sampiyon" and not line.get("ghost", false):
				other.gone = true
				man.yan.append(other)
				note("yolcu", at)
				_earn(at, 0.3)
				play("al", 1.2, 60)
				continue
			knock(other, vel * (1.15 if int(man.t) == 0 else 0.85) + Vector2(0, -120), 0.25 * weak * (1.5 if int(man.t) == 0 else 1.0))
	if tip_too and not list.is_empty():
		var tip: Vector2 = line.pts[line.pts.size() - 1]
		var speed: Vector2 = line.vel[line.vel.size() - 1]
		if speed.length() > 190.0:
			for other in men:
				if other.at.distance_to(tip) < 27.0 + 40.0 * up("tokat") * 0.25:
					knock(other, speed * 0.9 + Vector2(0, -140), 0.35 * weak)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))


func corner_at() -> Vector2:
	return Vector2(LEFT if corner_side == 0 else RIGHT, FLOOR - 74.0)


## Köşeden atlayış: zincir yükselir, bir saniyede minderin ortasına iner. Olay başına bir kez.
func _dive() -> void:
	var middle := Vector2.ZERO
	for at: Vector2 in rope.pts:
		middle += at / rope.pts.size()
	var light := 0.6 if rope.men.any(func(man: Dictionary) -> bool: return int(man.t) == 2) else 1.0
	var way := Vector2(320.0 - middle.x, FLOOR - 40.0 - middle.y - 0.5 * gravity() * light)
	for i in rope.vel.size():
		rope.vel[i] = way
	rope.loop = false
	var flock := _send(rope.men, rope.pts, way, 1.0)
	flock.light = light
	flock.dive = true
	corner_side = -1
	corner_ready = false
	_event_left = minf(_event_left, 2.0)
	shout("KÖŞEDEN ATLAYIŞ!", RetroUI.ACCENT_AMBER)
	_drop_rope()


func _dive_down(flock: Dictionary) -> void:
	flock.erase("dive")
	# Zincir minderde çözülür.
	flock.age = 99.0
	_shock(Vector2(320.0, FLOOR - 18.0), 230.0, 560.0, 0.5)
	_earn(Vector2(320.0, FLOOR - 30.0), 4.0 + minf(6.0, flock.n), true)
	play("cokus", 1.1)
	jolt(8.0, 0.35)


## Şimdi bırakılsa zincir ringden çıkar mı? -1 sol, 1 sağ, 0 çıkmaz. O yanın ipi yeşil yanar.
func clear_side() -> int:
	if rope.men.is_empty() or rope.loop or dev.grip >= 0:
		return 0
	var speed := Vector2.ZERO
	for vel: Vector2 in rope.vel:
		speed += vel / rope.vel.size()
	var way := (speed.lerp(tail_speed(), 0.45) * throw_power()).limit_length(980.0)
	if absf(way.x) <= 120.0:
		return 0
	var middle := Vector2.ZERO
	for at: Vector2 in rope.pts:
		middle += at / rope.pts.size()
	var up_speed := way.y - 150.0
	var pace := maxf(absf(way.x), 380.0)
	var fall := gravity() * 0.8
	var air := (-up_speed + sqrt(maxf(0.0, up_speed * up_speed + 2.0 * fall * maxf(0.0, FLOOR - middle.y)))) / fall
	var gap := middle.x - OUT_L if way.x < 0.0 else OUT_R - middle.x
	return int(signf(way.x)) if pace * maxf(0.0, air) > gap * 0.95 else 0


## Eldivene en yakın, sonradan takılınca karışım yapacak güreşçi: {man, kind}
func next_mix() -> Dictionary:
	if rope.men.is_empty() or rope.loop or dev.grip >= 0 or load_of(rope.men) >= room_for():
		return {}
	var last: int = rope.men.back().t
	if last < 0:
		return {}
	var tip := tail()
	var best: Dictionary = {}
	for man in men:
		if int(man.t) >= 0 and man.at.distance_to(tip) < 130.0 and (best.is_empty() or man.at.distance_to(tip) < best.at.distance_to(tip)):
			best = man
	return {} if best.is_empty() else {"man": best, "kind": Ekip.pair(last, best.t)}


## Bırakınca: hepsi son hızıyla birlikte uçar.
func release() -> void:
	var list: Array = rope.men
	var speed := Vector2.ZERO
	for vel: Vector2 in rope.vel:
		speed += vel / rope.vel.size()
	var tip := tail_speed()
	speed = speed.lerp(tip, 0.45)
	if corner_ready and corner_side >= 0:
		_dive()
		return
	if rope.loop:
		_wheel(speed)
		_drop_rope()
		return
	var power := throw_power()
	for man: Dictionary in list:
		if int(man.t) == 1:
			power *= 1.07
	var way := (speed * power).limit_length(980.0)
	if way.length() > 160.0:
		# Biraz yukarı ve dışa yardım: yatay savuruş ipi aşar.
		way.y -= 150.0
		if absf(way.x) > 120.0:
			way.x = signf(way.x) * maxf(absf(way.x), 380.0)
	_send(list, rope.pts, way, 1.0)
	_drop_rope()


func _drop_rope() -> void:
	rope = {"men": [], "pts": [], "vel": [], "loop": false}
	corner_ready = false
	_catch_wait = 0.25


func _send(list: Array, pts: Array, way: Vector2, weak: float, ghost := false) -> Dictionary:
	var vel: Array = []
	for i in pts.size():
		var own: Vector2 = rope.vel[i] if i < rope.vel.size() and not ghost else way
		vel.append(own.lerp(way, 0.75))
	var flock := {"men": list, "pts": pts.duplicate(), "vel": vel, "loop": false, "age": 0.0, "n": list.size(), "outs": 0, "weak": weak, "ghost": ghost, "fire": [], "light": 0.6 if list.any(func(man: Dictionary) -> bool: return int(man.t) == 2) else 0.8, "angry": _revenge and baki("hinc") and not ghost}
	if not ghost:
		_revenge = false
		var links := pairs_of(list)
		links.reverse()
		for i in mini(5, links.size()):
			flock.fire.append({"t": 0.12 + 0.17 * i, "kind": links[i].kind, "at": links[i].at})
	flocks.append(flock)
	play("firlat", 1.0 if weak >= 1.0 else 1.4, 60)
	jolt(1.0 + minf(5.0, list.size()), 0.15)
	if not ghost:
		if has_up("golge"):
			_ghost(list, pts, Vector2(-way.x, way.y), 1.0 if combo("bilet") else 0.4)
		if rule("tekrar"):
			acts.append({"kind": 90, "at": pts[0], "t": 0.0, "life": 0.4, "men": list, "pts": pts.duplicate(), "way": way})
	return flock


func _ghost(list: Array, pts: Array, way: Vector2, weak: float) -> void:
	var copy: Array = list.map(func(man: Dictionary) -> Dictionary: return man.merged({"yan": [], "kind": "guresci"}, true).duplicate())
	_send(copy, pts, way, weak, true)


## Sağ tık: yalnız uçtaki gider, ikilinin karışımını patlatır.
func _flick() -> void:
	throw_wait = 0.28
	if rope.loop:
		rope.loop = false
	var n: int = rope.men.size()
	if n == 1:
		release()
		return
	var man: Dictionary = rope.men.pop_back()
	var end: Vector2 = rope.pts.pop_back()
	var speed: Vector2 = rope.vel.pop_back()
	var from: Vector2 = rope.pts[n - 1]
	var way := speed
	if way.length() < 200.0:
		way = Vector2(signf(end.x - pad.aim.x + 0.01) * 480.0, -130.0)
	way = way.normalized() * maxf(620.0, way.length()) * throw_power() * 0.85
	way.y -= 60.0
	var flock := _send([man], [from, end], way, 1.0)
	flock.n = n
	var before: Dictionary = rope.men[n - 2]
	if int(before.t) >= 0 and int(man.t) >= 0:
		flock.fire.append({"t": 0.16, "kind": Ekip.pair(before.t, man.t), "at": 1})
	_catch_wait = 0.2


func _step_flocks(delta: float) -> void:
	for flock: Dictionary in flocks.duplicate():
		flock.age = float(flock.age) + delta
		_solve(flock, delta, Vector2.INF)
		for link: Dictionary in flock.fire:
			link.t = float(link.t) - delta
			if float(link.t) <= 0.0:
				var spot: Vector2 = flock.pts[mini(link.at, flock.pts.size() - 1)]
				fuse(link.kind, spot, flock.vel[0], 1.0, true)
		flock.fire = flock.fire.filter(func(link: Dictionary) -> bool: return float(link.t) > 0.0)
		_bounce(flock)
		if not flock.ghost:
			_beat_with(flock, true)
		if flock.has("dive") and float(flock.age) > 0.5 and (float(flock.age) > 1.4 or flock.pts.any(func(at: Vector2) -> bool: return at.y > land(at.x) - 14.0)):
			_dive_down(flock)
		var left := 0
		var pace := 0.0
		for i in flock.men.size():
			var man: Dictionary = flock.men[i]
			if man.has("out"):
				continue
			var at: Vector2 = (flock.pts[i] + flock.pts[i + 1]) * 0.5
			pace = maxf(pace, flock.vel[i].length())
			if at.x < OUT_L or at.x > OUT_R:
				man.out = true
				_out(man, at, flock)
				continue
			left += 1
		if left == 0 or float(flock.age) > (3.4 if rule("yuvarla") else 2.1) or pace < 90.0 and float(flock.age) > 0.5:
			flock.gone = true
			_loosen(flock)
	flocks = flocks.filter(func(flock: Dictionary) -> bool: return not flock.has("gone"))


## Uçan zincirin kenarları: alçak ve yavaşsa ipten döner.
func _bounce(flock: Dictionary) -> void:
	for i in flock.pts.size():
		var at: Vector2 = flock.pts[i]
		var vel: Vector2 = flock.vel[i]
		if at.y > land(at.x) - 9.0 and at.x > LEFT and at.x < RIGHT and not rule("yuvarla"):
			flock.vel[i] = Vector2(vel.x * 0.985, vel.y)
		if rule("yuvarla") and at.y > land(at.x) - 9.0:
			flock.vel[i] = Vector2(vel.x, -240.0)
		if (at.x < LEFT and vel.x < 0.0 or at.x > RIGHT and vel.x > 0.0) and absf(vel.x) < out_speed(true) and at.y > land(at.x) - 74.0:
			flock.vel[i] = Vector2(-vel.x * (0.9 + up("ip")), minf(vel.y, -120.0))
			flock.pts[i] = Vector2(clampf(at.x, LEFT, RIGHT), at.y)
			art.twang(at.x)
			note("ip", at)


## Zincir çözülür, kalanlar yere serilir.
func _loosen(flock: Dictionary) -> void:
	if flock.ghost:
		return
	if int(flock.outs) == 0:
		_revenge = true
	for i in flock.men.size():
		var man: Dictionary = flock.men[i]
		if man.has("out"):
			continue
		_free(man, (flock.pts[i] + flock.pts[i + 1]) * 0.5, flock.vel[i] * 0.6)


func _free(man: Dictionary, at: Vector2, vel: Vector2) -> void:
	man.erase("gone")
	man.at = at
	man.vel = vel
	man.state = 1
	man.wait = 9.0 if man.kind == "sampiyon" else 1.2
	man.hurt = 0.25
	men.append(man)
	for other: Dictionary in man.yan:
		_free(other, at, vel + Vector2(randf_range(-90, 90), -90))
	man.yan = []


## Çember: el ele halka yuvarlanır, önüne geleni ezer.
func _wheel(speed: Vector2) -> void:
	var list: Array = rope.men
	var round_long := 0.0
	for man: Dictionary in list:
		round_long += length_of(man)
	var r := clampf(round_long / TAU, 26.0, 92.0)
	var middle := Vector2.ZERO
	for at: Vector2 in rope.pts:
		middle += at / rope.pts.size()
	var way := signf(speed.x) if absf(speed.x) > 40.0 else (1.0 if middle.x > 320.0 else -1.0)
	acts.append({"kind": 50, "at": middle, "vel": Vector2(way * maxf(330.0, absf(speed.x) * 0.8) * (1.0 + up("guc")), minf(0.0, speed.y)), "r": r, "turn": 0.0, "t": 0.0, "life": 6.0, "men": list, "n": list.size(), "outs": 0})
	job("cember")
	for link in pairs_of(list).slice(0, 3):
		acts.append({"kind": 91, "at": middle, "t": -0.2 * int(link.at), "life": 0.02, "what": link.kind, "way": way})
	play("gulle", 0.8)
	jolt(4.0, 0.2)


# ---------------------------------------------------------------- karışımlar

## El ele ikili patladı.
func fuse(kind: int, at: Vector2, way: Vector2, weak: float, by_hand: bool) -> void:
	var strong := 1.0
	if kind < 6:
		strong = (ekip.rank(Ekip.PAIRS[kind][0]) + ekip.rank(Ekip.PAIRS[kind][1])) * 0.25 + 0.5
	var spot := Vector2(clampf(at.x, LEFT + 10.0, RIGHT - 10.0), clampf(at.y, 80.0, 292.0))
	_effect(kind, spot, signf(way.x) if absf(way.x) > 1.0 else 1.0, weak * strong)
	if not by_hand:
		return
	note(Ekip.entry_of(kind), spot)
	job_kind("karisim", kind)
	shout(Ekip.name_of(Ekip.entry_of(kind)), Ekip.TINT[Ekip.PAIRS[kind][0] if kind < 6 else kind - 6])
	if ekip.sewn(self, kind):
		_signed(kind)


## En kalabalık yer.
func crowd(wide := 60.0) -> float:
	var best := 0
	var where := randf_range(180.0, 460.0)
	for man in men:
		var count := men.filter(func(other: Dictionary) -> bool: return absf(other.at.x - man.at.x) < wide).size()
		if count > best:
			best = count
			where = man.at.x
	return where


func _shock(at: Vector2, wide: float, push: float, worth: float) -> void:
	for man in men:
		var gap: Vector2 = man.at - at
		if gap.length() < wide:
			knock(man, Vector2(signf(gap.x + 0.01) * push, -push * 0.85), worth, false)
	if not champ.is_empty() and champ.at.distance_to(at) < wide + 20.0:
		_hurt_champ(2.0)
	if dev.on and dev.at.distance_to(at) < wide + 40.0:
		dev.shake(0.12)
	jolt(4.0, 0.2)
	play("patla", 0.9, 90, -3.0)
	if not quiet:
		fx.ring(at, RetroUI.ACCENT_AMBER, wide, 0.35)
		fx.dust(at, 0.0, 6)


func _effect(kind: int, at: Vector2, way: float, weak: float) -> void:
	match kind:
		0: acts.append({"kind": 0, "at": at, "vel": Vector2(way * 210.0, -300.0), "t": 0.0, "life": 4.5, "hits": 0, "weak": weak})
		1: acts.append({"kind": 1, "at": Vector2(crowd(), 0), "from": at, "t": 0.0, "life": 1.3, "weak": weak})
		2: acts.append({"kind": 2, "at": Vector2(at.x, minf(at.y, 230.0)), "t": 0.0, "life": 1.25, "weak": weak})
		3: acts.append({"kind": 3, "at": Vector2(at.x, 0), "vel": Vector2(way * 640.0, 0), "t": 0.0, "life": 3.0, "hits": 0, "weak": weak})
		4: acts.append({"kind": 4, "at": Vector2(at.x, 246), "vel": Vector2(way * 120.0, 0), "t": 0.0, "life": 2.6, "weak": weak})
		5:
			for i in 8:
				acts.append({"kind": 5, "at": Vector2(crowd() + randf_range(-60, 60) if i % 2 == 0 else randf_range(80, 560), 0), "t": -0.12 * i, "life": 0.55, "weak": weak})
		6:
			kick = 0.16 * (1.0 if at.x > 320.0 else -1.0)
			for man in men:
				knock(man, Vector2(randf_range(-140, 140) + (man.at.x - 320.0) * 0.7, randf_range(-470, -330)), 0.3 * weak, false)
			acts.append({"kind": 6, "at": Vector2(at.x, FLOOR), "t": 0.0, "life": 0.7})
			jolt(9.0, 0.4)
			play("cokus", 0.9)
		7: acts.append({"kind": 7, "at": at, "t": 0.0, "life": 1.1, "weak": weak})
		8:
			for side: float in [-1.0, 1.0]:
				acts.append({"kind": 1, "at": Vector2(320.0 + side * randf_range(60, 170), 0), "from": Vector2(320.0 + side * 270.0, 230), "t": 0.0, "life": 1.3, "weak": weak})
		9: acts.append({"kind": 9, "at": Vector2(crowd(100.0), 220), "t": 0.0, "life": 1.2, "weak": weak})


func _step_acts(delta: float) -> void:
	for act: Dictionary in acts.duplicate():
		var was: float = act.t
		act.t = was + delta
		if float(act.t) < 0.0:
			continue
		var weak: float = act.get("weak", 1.0)
		match int(act.kind):
			0:
				act.vel.y += 900.0 * delta
				act.at += act.vel * delta
				if act.at.x < LEFT + 20.0 and act.vel.x < 0.0 or act.at.x > RIGHT - 20.0 and act.vel.x > 0.0:
					act.vel.x *= -1.0
				if act.at.y > land(act.at.x) - 24.0 and act.vel.y > 0.0:
					act.vel.y = -380.0
					act.hits = int(act.hits) + 1
					_shock(act.at, 74.0, 330.0, 0.35 * weak)
					if int(act.hits) >= 5:
						act.t = act.life
			1:
				if was < 0.95 and float(act.t) >= 0.95:
					_shock(Vector2(act.at.x, land(act.at.x) - 16.0), 120.0, 470.0, 0.5 * weak)
			2:
				if float(act.t) < 0.85:
					for man in men:
						if man.at.distance_to(act.at) < 185.0 and man.kind != "sampiyon":
							man.at = man.at.move_toward(act.at, 330.0 * delta)
							man.state = 1
							man.vel = Vector2.ZERO
							man.wait = 1.0
				elif was < 0.85:
					var side := -1.0
					for man in men:
						if man.at.distance_to(act.at) < 60.0:
							side = -side
							knock(man, Vector2(side * randf_range(520, 680), randf_range(-300, -200)), 0.4 * weak, false)
					play("patla", 1.3)
					jolt(5.0, 0.2)
			3:
				act.at.x += act.vel.x * delta
				act.at.y = land(act.at.x) - 30.0
				if act.at.x < LEFT and act.vel.x < 0.0 or act.at.x > RIGHT and act.vel.x > 0.0:
					act.vel.x *= -1.0
					act.hits = int(act.hits) + 1
					art.twang(act.at.x)
					play("yapis", 1.0 + 0.15 * int(act.hits), 40)
					if int(act.hits) >= 4:
						act.t = act.life
				for man in men:
					if man.at.distance_to(act.at) < 30.0:
						knock(man, Vector2(act.vel.x * 0.75, -260.0), 0.35 * weak, false)
				if not champ.is_empty() and absf(champ.at.x - act.at.x) < 30.0:
					_hurt_champ(1.0)
			4:
				act.at.x = clampf(act.at.x + act.vel.x * delta, LEFT + 20.0, RIGHT - 20.0)
				for man in men:
					if man.at.distance_to(act.at) < 72.0:
						knock(man, Vector2(signf(man.at.x - act.at.x + 0.01) * 430.0, -290.0), 0.35 * weak, false)
				if not champ.is_empty() and champ.at.distance_to(act.at) < 80.0:
					_hurt_champ(1.0)
			5:
				if was < 0.4 and float(act.t) >= 0.4:
					_shock(Vector2(act.at.x, land(act.at.x) - 14.0), 40.0, 300.0, 0.5 * weak)
			7:
				if was < 0.7 and float(act.t) >= 0.7:
					for man in men:
						knock(man, Vector2((460.0 if man.at.x < 320.0 else -460.0) * randf_range(0.9, 1.4), randf_range(-280, -150)), 0.35 * weak, false)
					art.twang(0.0)
					art.twang(640.0)
					play("yapis", 0.6)
					jolt(5.0, 0.2)
			9:
				if was < 0.75 and float(act.t) >= 0.75:
					for man in men:
						if absf(man.at.x - act.at.x) < 125.0:
							knock(man, Vector2(randf_range(-520, 520), randf_range(-620, -430)), 0.55 * weak, false)
					play("tokat", 0.5)
					jolt(8.0, 0.3)
			50:
				_roll(act, delta)
			70:
				# Köşedeki ortak dalar.
				if was < 0.55 and float(act.t) >= 0.55:
					_shock(Vector2(act.at.x, land(act.at.x) - 14.0), 50.0, 280.0, 0.25)
					fuse(act.what, act.at, Vector2(320.0 - act.at.x, 0), 0.45, false)
			80:
				act.at += act.vel * delta
			90:
				if was < 0.3 and float(act.t) >= 0.3:
					_ghost(act.men, act.pts, act.way, 0.35)
			91:
				if not act.get("done", false) and float(act.t) >= 0.0:
					act.done = true
					fuse(act.what, act.at, Vector2(act.way, 0), 1.0, true)
	acts = acts.filter(func(act: Dictionary) -> bool: return float(act.t) < float(act.life))
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))


func _roll(act: Dictionary, delta: float) -> void:
	var r: float = act.r
	act.vel.y += 900.0 * delta
	act.at += act.vel * delta
	act.turn = float(act.turn) + act.vel.x / r * delta
	var ground := land(act.at.x) - r - 6.0
	if act.at.y > ground:
		act.at.y = ground
		act.vel.y = -absf(act.vel.y) * 0.3
	for man in men:
		if man.at.distance_to(act.at) < r + 22.0:
			knock(man, Vector2(signf(act.vel.x) * randf_range(420, 620), randf_range(-330, -190)), 0.45, false)
	if not champ.is_empty() and champ.at.distance_to(act.at) < r + 36.0:
		_hurt_champ(4.0)
	if act.at.x < -r or act.at.x > 640.0 + r:
		for man: Dictionary in act.men:
			act.weak = 1.3
			_out(man, act.at, act)
		act.t = act.life


# ---------------------------------------------------------------- şampiyon

func _step_champ(delta: float) -> void:
	if champ.is_empty():
		var waiting: bool = men.any(func(man: Dictionary) -> bool: return man.kind == "sampiyon") or rope.men.any(func(man: Dictionary) -> bool: return man.kind == "sampiyon") or flocks.any(func(flock: Dictionary) -> bool: return flock.men.any(func(man: Dictionary) -> bool: return man.kind == "sampiyon"))
		if (_to_champ <= 0 or asks("kemer")) and not waiting and finale.is_empty() and not dev.on and not game.vardiya.calm():
			if _dev_turn():
				_call_dev()
			else:
				_call_champ()
		return
	champ.hurt = maxf(0.0, float(champ.hurt) - delta)
	champ.beat = maxf(0.0, float(champ.beat) - delta * 3.0)
	champ.next = float(champ.next) - delta
	var ground := land(champ.at.x) - 40.0
	if champ.at.y < ground or float(champ.fall) < 0.0:
		champ.fall = float(champ.fall) + 900.0 * delta
		champ.at.y += float(champ.fall) * delta
		if champ.at.y >= ground:
			champ.at.y = ground
			champ.fall = 0.0
			jolt(5.0, 0.2)
			play("kon", 0.6)
			# Her inişte ringdekiler havaya hoplar: vurması kolaylaşır.
			for man in men:
				if int(man.state) == 0:
					man.state = 1
					man.age = 0.0
					man.wait = 0.0
					man.vel = Vector2(randf_range(-60, 60), randf_range(-270, -180))
		return
	champ.at.y = ground
	# Sert vurulan kayar; ipe çarparsa ip de ona vurur.
	if absf(float(champ.push)) > 20.0:
		champ.at.x += float(champ.push) * delta
		champ.push = float(champ.push) * exp(-1.8 * delta)
		if (champ.at.x < LEFT + 50.0 and float(champ.push) < 0.0 or champ.at.x > RIGHT - 50.0 and float(champ.push) > 0.0) and absf(float(champ.push)) > 110.0:
			champ.push = -float(champ.push) * 0.85
			art.twang(champ.at.x)
			play("yapis", 0.6, 60)
			champ.hurt = 0.0
			_hurt_champ(2.0)
			if champ.is_empty():
				return
	champ.at.x = clampf(champ.at.x + signf(float(champ.goal) - champ.at.x) * 26.0 * delta + tilt * 120.0 * delta, LEFT + 50.0, RIGHT - 50.0)
	if float(champ.next) <= 0.0:
		champ.next = randf_range(2.6, 4.0)
		champ.goal = randf_range(140.0, 500.0)
		champ.fall = -330.0


## Her üç çağrının ikincisinde şampiyon yerine DEV kurulur. Ağır oynayan da ilk 75 saniyede görür.
func _dev_turn() -> bool:
	return not asks("kemer") and ekip.runs >= Ekip.OPEN_AT[2] and not wild() and _event.is_empty() and (_calls % 3 == 1 or dev.came == 0 and clock > 60.0)


func _call_dev() -> void:
	_calls = 2
	_to_champ = 7
	_event_next = maxf(_event_next, 6.0)
	dev.build()


func _call_champ() -> void:
	_calls += 1
	var n := ekip.wins % 5
	var most := minf(56.0, 11.0 + 6.0 * ekip.wins)
	champ = {"n": n, "at": Vector2(320, -60), "fall": 1.0, "hp": most, "most": most, "hurt": 0.0, "beat": 0.0, "next": 3.0, "goal": 320.0, "push": 0.0}
	shout("ŞAMPİYON: " + CHAMPS[n], RetroUI.ACCENT_RED)
	play("cakis_uyari", 0.8)
	if combo("takim"):
		for i in 6:
			_enter()


func _hit_champ(at: Vector2, vel: Vector2, line: Dictionary) -> void:
	if champ.is_empty() or vel.length() < 160.0 or champ.at.distance_to(at) > 48.0:
		return
	if float(champ.hurt) <= 0.0:
		champ.push = clampf(float(champ.push) + vel.x * 0.75, -460.0, 460.0)
	_hurt_champ((1.0 + vel.length() / 500.0) * (1.0 if line == rope else 2.0) * float(line.get("weak", 1.0)))


func _hurt_champ(amount: float) -> void:
	if champ.is_empty() or float(champ.hurt) > 0.0:
		return
	champ.hurt = 0.16
	champ.beat = 1.0
	champ.hp = float(champ.hp) - amount
	_earn(champ.at, 0.4)
	job("tokat")
	play("vur", 0.8, 70)
	jolt(2.0, 0.1)
	if float(champ.hp) > 0.0:
		return
	var at: Vector2 = champ.at
	_man(at, {"kind": "sampiyon", "t": int(champ.n) % 4, "face": champ.n, "size": 1.7, "state": 2, "wait": 14.0, "vel": Vector2.ZERO})
	champ = {}
	shout("BAŞI DÖNDÜ, FIRLAT!", RetroUI.ACCENT_AMBER)
	play("cokus", 1.2)
	jolt(7.0, 0.3)


## Yerden atılmadı: kalkar, yarı canla sürer.
func _woke(man: Dictionary) -> void:
	man.gone = true
	var most := minf(56.0, 11.0 + 6.0 * ekip.wins)
	champ = {"n": int(man.face), "at": man.at - Vector2(0, 20), "fall": 0.0, "hp": most * 0.5, "most": most, "hurt": 0.0, "beat": 0.0, "next": 2.0, "goal": 320.0, "push": 0.0}


func _crowned(at: Vector2) -> void:
	ekip.wins += 1
	_to_champ = 14
	note("sampiyon", at)
	job("kemer")
	art.joy = 3.0
	shout("KEMER SENİN! " + SALONS[theme()], RetroUI.ACCENT_AMBER)
	play("paket_dogdu", 0.8)
	jolt(8.0, 0.4)
	_keep()


# ---------------------------------------------------------------- tuş, gong, sol eldiven, ortaklar

## Hakem altıya kadar sayar; altı parmağı var.
func _step_pin(delta: float) -> void:
	if pin.is_empty():
		return
	var both := men.filter(func(man: Dictionary) -> bool: return int(man.uid) in [int(pin.uid), int(pin.low)] and int(man.state) == 2)
	if both.size() < 2:
		pin = {}
		return
	pin.at = both[0].at
	pin.t = float(pin.t) + delta
	if float(pin.t) >= 0.36 * (int(pin.n) + 1):
		pin.n = int(pin.n) + 1
		_earn(pin.at, 0.25 * int(pin.n) * (1.0 + up("sayi")), int(pin.n) == 6)
		_say(pin.at - Vector2(0, 14), "%d" % int(pin.n), RetroUI.ACCENT_AMBER, 14 + int(pin.n) * 2)
		play("vur", 0.9 + 0.08 * int(pin.n), 40, -4.0)
		if int(pin.n) >= 6:
			note("tus", pin.at)
			_say(pin.at - Vector2(0, 30), "ALTI! TUŞ!", RetroUI.ACCENT_GREEN, 18)
			play("dll_al", 1.2)
			for man: Dictionary in both:
				man.wait = 0.2
			pin = {}


func gong() -> void:
	play("kapi", 1.4)
	jolt(3.0, 0.2)
	for man in men:
		if combo("gong") and int(man.state) == 2:
			_earn(man.at, 0.8)
		if int(man.state) != 1 and man.kind != "sampiyon":
			man.state = 1
			man.age = 0.0
			man.wait = 0.0
			man.vel = Vector2(randf_range(-150, 150), randf_range(-400, -300))
	if not quiet:
		fx.ring(Vector2(320, 110), RetroUI.ACCENT_AMBER, 260.0, 0.5)


## Sol eldiven: iner, tutar, dışarı atar.
func _step_sol(delta: float) -> void:
	if not has_up("sol"):
		return
	sol.wait = float(sol.wait) - delta
	if not sol.man.is_empty():
		sol.at = sol.at.move_toward(Vector2(sol.at.x, 130), 420.0 * delta)
		sol.man.at = sol.at + Vector2(0, 26)
		if sol.at.y <= 131.0:
			var way := 1.0 if sol.at.x > 320.0 else -1.0
			if randf() < 0.15:
				way = -way * 0.5
			var pts: Array = [sol.at, sol.at + Vector2(0, 40)]
			_send([sol.man], pts, Vector2(way * 700.0, -170.0), 2.0 if combo("iki") else 0.8)
			sol.man = {}
			sol.wait = 2.4
		return
	if float(sol.wait) > 0.0:
		sol.at = sol.at.lerp(Vector2(320.0 + 200.0 * sin(clock * 0.8), 120.0), 1.0 - exp(-3.0 * delta))
		return
	var best: Dictionary = {}
	for man in men:
		if man.kind != "sampiyon" and int(man.state) != 1 and (best.is_empty() or man.at.distance_to(sol.at) < best.at.distance_to(sol.at)):
			best = man
	if best.is_empty():
		return
	sol.at = sol.at.move_toward(best.at, 460.0 * delta)
	if sol.at.distance_to(best.at) < 8.0:
		best.gone = true
		sol.man = best
		play("al", 0.8, 80)
	men = men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))


## Uykuda güreş: el boşken ayrı bir savuruş kendi olur.
func _sleepwalk() -> void:
	if dev.on or not baki("uyku") or _idle < 3.0 or men.is_empty():
		return
	_idle = 1.4
	var man: Dictionary = men.pick_random()
	if man.kind == "sampiyon":
		return
	man.gone = true
	var way := 1.0 if man.at.x > 320.0 else -1.0
	_send([man], [man.at - Vector2(0, 40), man.at], Vector2(way * 640.0, -240.0), 1.0)
	men = men.filter(func(other: Dictionary) -> bool: return not other.has("gone"))


func _signed(kind: int) -> void:
	shout("ORTAK OLDULAR: " + Ekip.name_of("kay_%d" % kind), RetroUI.ACCENT_AMBER)
	play("paket_dogdu", 0.8)
	jolt(4.0, 0.25)
	if not quiet:
		fx.burst(SEATS[ekip.saved.size() - 1], RetroUI.ACCENT_AMBER, 24, 240.0)
	_keep()


func _step_ekip(delta: float) -> void:
	for i in ekip.saved.size():
		_auto[i] -= delta
		if _auto[i] > 0.0 or men.size() < 3:
			continue
		_auto[i] = 7.5 / (1.0 + 0.2 * lv("koc"))
		acts.append({"kind": 70, "at": Vector2(crowd(), 0), "from": HOMES[i], "t": 0.0, "life": 0.9, "what": ekip.saved[i], "seat": i})
		play("zipla", 0.9, 80, -4.0)


func _opened_new() -> void:
	var now := ekip.opened()
	if now <= _open:
		return
	_open = now
	shout("YENİ HUY: " + Ekip.HUY[now - 1], Ekip.TINT[now - 1])
	play("paket_dogdu")
	for i in 3:
		_enter({"t": now - 1})


# ---------------------------------------------------------------- son

func _last(kind: int) -> void:
	if not rope.men.is_empty():
		release()
	dev.fall(false)
	finale = {"kind": kind, "t": 0.0, "beat": -1, "wild": wild()}
	if not wild():
		ekip.saved.erase(kind)
		ekip.saved.erase(5 - kind)
	note("son_%d" % kind)
	shout(Ekip.name_of("son_%d" % kind), RetroUI.ACCENT_AMBER)
	play("kaydir", 0.5)
	jolt(8.0, 0.5)
	_keep()


## Dev çemberin yeri: iki kez gider gelir.
static func ring_x(t: float) -> float:
	return -110.0 + 860.0 * pingpong(t / 1.55, 1.0)


func _step_finale(delta: float) -> void:
	if finale.is_empty():
		return
	finale.t = float(finale.t) + delta
	var t: float = finale.t
	var beat := floori(t / 0.8)
	var fresh_beat: bool = beat != int(finale.beat) and t < 4.6
	if fresh_beat:
		finale.beat = beat
		for i in 4:
			_enter()
	match int(finale.kind):
		0:
			# Dev eldiven ringi tuzluk gibi sallar.
			tilt = 0.3 * sin(t * 7.8)
			if fresh_beat:
				for man in men:
					_fling(man, Vector2(signf(sin(t * 7.8) + 0.01) * randf_range(380, 760), randf_range(-420, -200)))
				play("cokus", 1.3)
				jolt(8.0, 0.25)
		1:
			var x := ring_x(t)
			for man in men:
				if Vector2(x, land(320.0) - 92.0).distance_to(man.at) < 118.0:
					_fling(man, Vector2(randf_range(-500, 500), randf_range(-700, -380)), true)
		_:
			if fresh_beat and beat > 0:
				finale.x = crowd(110.0)
				for man in men:
					if absf(man.at.x - float(finale.x)) < 170.0:
						_fling(man, Vector2(signf(man.at.x - float(finale.x) + 0.01) * randf_range(520, 800), randf_range(-420, -240)))
				jolt(9.0, 0.3)
				play("patla", 0.7)
	if not champ.is_empty():
		champ.hurt = 0.0
		_hurt_champ(14.0 * delta)
	if t >= 4.8:
		_earn(Vector2(320, 180), 14.0, true)
		if not wild():
			feat(4.0)
			job("ring", 4.0)
			ekip.runs += 4
			_opened_new()
		finale = {}
		tilt = 0.0
		art.joy = 2.5


## Son saldırıda güreşçi doğrudan ringden gider.
func _fling(man: Dictionary, push: Vector2, straight := false) -> void:
	if man.has("gone") or man.kind == "sampiyon":
		return
	if straight:
		_out(man, man.at, {"n": 4, "outs": 0})
		return
	man.hurt = 0.0
	knock(man, push, 0.4, false)


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	kick *= exp(-2.5 * delta)
	if finale.is_empty() or int(finale.kind) != 0:
		var want := 0.0
		if _is("tahta") or wild():
			want = 0.2 * sin(clock * 1.15)
		tilt = lerpf(tilt, want + kick, 1.0 - exp(-6.0 * delta))
	_hand(delta)
	_step_men(delta)
	dev.step(delta)
	_step_flocks(delta)
	_step_acts(delta)
	_step_pin(delta)
	if finale.is_empty():
		_step_champ(delta)
		_step_sol(delta)
		_step_ekip(delta)
		if has_up("zil"):
			_gong -= delta
			if _gong <= 0.0:
				_gong = 9.0
				gong()
	_step_finale(delta)
	_step_event(delta)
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
func _earn(where: Vector2, value: float, big := false) -> void:
	_bank += value * _rate()
	_bank_big = _bank_big or big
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
		fx.word(where.clamp(Vector2(110, 110), Vector2(530, 320)) - Vector2(0, 26), words, tint, size_now, 1.1)


# ---------------------------------------------------------------- olaylar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


func _step_event(delta: float) -> void:
	if not belt.is_empty():
		_step_belt(delta)
	if not can.is_empty():
		_step_can(delta)
	if _event.is_empty():
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and not dev.on and ekip.runs >= 8:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _event_tick <= 0.0:
		_event_tick = 0.6
		if _is("sandalye") and men.size() < 30:
			_man(Vector2(randf_range(90, 550), -20), {"kind": "sandalye", "t": -1, "state": 1, "vel": Vector2.ZERO})
		if _is("seyirci") and men.size() < 32:
			for i in 2:
				_enter({"kind": "seyirci", "t": randi() % 2, "gold": false})
	if _event_left <= 0.0:
		_end_event()


func _end_event() -> void:
	belt = {}
	can = {}
	corner_side = -1
	corner_ready = false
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
		"kemer": belt = {"at": Vector2(320, 110), "vel": Vector2(190, 60), "turn": 0.0}
		"kola": can = {"at": Vector2(-30, 240), "vel": 230.0, "turn": 0.0, "hp": 3, "hurt": 0.0}
		"kose":
			corner_side = randi() % 2
			corner_ready = false


func _step_belt(delta: float) -> void:
	belt.at += belt.vel * delta
	belt.turn = 0.3 * sin(clock * 9.0)
	if belt.at.x < 70.0 or belt.at.x > 570.0:
		belt.vel.x = absf(belt.vel.x) * (1.0 if belt.at.x < 70.0 else -1.0)
	if belt.at.y < 100.0 or belt.at.y > 240.0:
		belt.vel.y = absf(belt.vel.y) * (1.0 if belt.at.y < 100.0 else -1.0)
	var near: bool = belt.at.distance_to(tail()) < 32.0 and holding
	for flock in flocks:
		for at: Vector2 in flock.pts:
			near = near or at.distance_to(belt.at) < 34.0
	if not near:
		return
	note("kemer", belt.at)
	_earn(belt.at, 11.0, true)
	_say(belt.at, "KEMER YAKALANDI!", RetroUI.ACCENT_AMBER, 16)
	play("dll_al", 1.1)
	art.joy = 2.0
	if not quiet:
		fx.burst(belt.at, RetroUI.ACCENT_AMBER, 30, 260.0)
	belt = {}
	_event_left = minf(_event_left, 1.0)


func _step_can(delta: float) -> void:
	can.hurt = maxf(0.0, float(can.hurt) - delta)
	can.at.x += float(can.vel) * delta
	can.at.y = land(can.at.x) - 32.0
	can.turn = float(can.turn) + float(can.vel) / 34.0 * delta
	if can.at.x > 540.0 and float(can.vel) > 0.0 or can.at.x < 100.0 and float(can.vel) < 0.0:
		can.vel = -float(can.vel)
	for man in men:
		if man.at.distance_to(can.at) < 42.0:
			knock(man, Vector2(signf(float(can.vel)) * 400.0, -300.0), 0.3, false)


func _hit_can(at: Vector2, vel: Vector2) -> void:
	if can.is_empty() or float(can.hurt) > 0.0 or vel.length() < 150.0 or can.at.distance_to(at) > 46.0:
		return
	can.hurt = 0.5
	can.hp = int(can.hp) - 1
	can.vel = signf(vel.x + 0.01) * 300.0
	_earn(can.at, 1.4, true)
	play("vur", 0.7)
	jolt(4.0, 0.2)
	if int(can.hp) > 0:
		_say(can.at, "%d VURUŞ KALDI" % int(can.hp), RetroUI.ACCENT_AMBER)
		return
	var spot: Vector2 = can.at
	can = {}
	note("kola", spot)
	_earn(spot, 8.0, true)
	_shock(spot, 210.0, 560.0, 0.5)
	if not quiet:
		fx.burst(spot, RetroUI.ACCENT_RED, 44, 340.0)
	_event_left = minf(_event_left, 1.0)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["seyirci", "tahta"], ["sandalye", "tahta"], ["seyirci", "ay"], ["hormon", "yag"], ["seyirci", "sandalye"], ["hormon", "ay"]]


var _wild_last := false


func wild_ready() -> bool:
	return not dev.on and (finale.is_empty() or bool(finale.get("wild", false)))


## Eldeki zincir de istilacıları patlatır.
func hands() -> PackedVector2Array:
	var out := PackedVector2Array([pad.aim])
	for at: Vector2 in rope.pts:
		out.append(at)
	return out


func wild_start() -> void:
	dev.fall(false)
	_wild_last = false
	_end_event()
	card = -1
	play("kaydir", 0.6)
	gong()


func wild_beat(n: int) -> void:
	_end_event()
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	if n >= 5 and not _wild_last:
		_wild_last = true
		_last(_came % 3)
	else:
		gong()
		_effect([6, 7, 9, 4, 2][n % 5], Vector2(320, 230), 1.0, 0.6)
	jolt(2.0 + n, 0.3)


func wild_end() -> void:
	_wild_last = false
	_end_event()
	men = men.filter(func(man: Dictionary) -> bool: return man.kind != "seyirci" or randf() < 0.3)
	_event_next = 16.0


func wild_skip() -> void:
	dev.fall(false)
	_wild_last = false
	finale = {}
	ekip.runs = maxi(ekip.runs, Ekip.OPEN_AT[3])
	_opened_new()


# ---------------------------------------------------------------- robot

var _bot_mode := 0
var _bot_wait := 0.5
var _bot_time := 0.0
var _bot_loop := false
var _bot_goal := Vector2.ZERO


## Orta karar oyuncu: birini tutar, ucu ötekilere götürür, dolunca iki yana savurup dışarı bırakır; arada çember yapar.
func bot(delta: float) -> void:
	_bot_time += delta
	_bot_wait -= delta
	if not finale.is_empty():
		pad.fire = false
		_bot_mode = 0
		return
	pad.fire = _bot_mode > 0
	match _bot_mode:
		0:
			if _bot_wait > 0.0:
				return
			for i in ekip.saved.size():
				var pal := ekip.saved.find(5 - ekip.saved[i])
				if pal > i:
					pad.aim = SEATS[i]
					pad.tap = true
					pad.fire = true
					_bot_goal = SEATS[pal]
					_bot_mode = 4
					return
			var best := _bot_pick(pad.aim)
			if best.is_empty():
				return
			pad.aim = pad.aim.move_toward(best.at, 640.0 * delta)
			if pad.aim.distance_to(best.at) < 12.0:
				pad.tap = true
				pad.fire = true
				_bot_mode = 1
				_bot_time = 0.0
				_bot_loop = randf() < 0.25
		1:
			if dev.grip >= 0:
				# Parçayı tuttu: gövdeden uzağa çeker.
				var away: Vector2 = tail() - dev.at
				pad.aim = (pad.aim + Vector2(signf(away.x + 0.01), -0.25) * 480.0 * delta).clamp(Vector2(20, 90), Vector2(620, 290))
				return
			if rope.men.is_empty():
				_bot_mode = 0
				_bot_wait = 0.2
				return
			var full := load_of(rope.men) >= room_for()
			if rope.men.size() >= 2 and randf() < delta * 0.25:
				pad.alt = true
			if _bot_loop and rope.men.size() >= 4 and not rope.loop:
				pad.aim = pad.aim.move_toward(tail(), 520.0 * delta)
				if _bot_time > 6.0:
					_bot_mode = 2
					_bot_time = 0.0
				return
			if full or _bot_time > 3.6 or rope.loop:
				_bot_mode = 2
				_bot_time = 0.0
				return
			var best := _bot_pick(tail())
			if not best.is_empty():
				var way: Vector2 = best.at - tail()
				pad.aim = (pad.aim + way.normalized() * 330.0 * delta).clamp(Vector2(60, 90), Vector2(580, 290))
		2:
			# Savur: yana git, dön, hızlanınca bırak.
			var swing := sin(_bot_time * 6.4)
			var goal := Vector2(320.0 + 190.0 * swing, 150.0 - 40.0 * absf(swing))
			pad.aim = pad.aim.move_toward(goal, 1100.0 * delta)
			var speed := tail_speed()
			if _bot_time > 0.75 and absf(speed.x) > 430.0 and speed.y < 120.0 or _bot_time > 2.6:
				pad.fire = false
				_bot_mode = 0
				_bot_wait = randf_range(0.5, 0.9)
		4:
			pad.aim = pad.aim.move_toward(_bot_goal, 300.0 * delta)
			if pad.aim.distance_to(_bot_goal) < 3.0:
				pad.fire = false
				_bot_mode = 0
				_bot_wait = 0.5


func _bot_pick(from: Vector2) -> Dictionary:
	if dev.ready():
		var part: int = dev.nearest(from, 999.0)
		return {"at": dev.limbs[part].pts[-1], "kind": "dev"}
	var best: Dictionary = {}
	for man in men:
		var gap: float = man.at.distance_to(from) - (200.0 if man.kind == "sampiyon" else 0.0)
		if best.is_empty() or gap < best.at.distance_to(from) - (200.0 if best.kind == "sampiyon" else 0.0):
			best = man
	return best


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	ekip.xp.fill(Ekip.XP[1])
	ekip.saved.clear()
	acts.clear()
	flocks.clear()
	men.clear()
	champ = {}
	pin = {}
	_drop_rope()
	card = -1
	for i in 9:
		_man(Vector2(110 + i * 52, 0), {"t": i % 4})
	match what:
		"adamdev":
			_call_dev()
		"dolu", "evrim":
			if what == "evrim":
				ekip.xp.fill(Ekip.XP[2])
				for i in 4:
					game.progress.boards["gures:" + Ekip.NEED[i]] = maxi(1, lv(Ekip.NEED[i]))
				ekip.mature(self)
			# Dördü sıraya dizilir: birini tut, ucu ötekilere değdir.
			for i in 4:
				men[i].calm = 6.0
		"kay":
			for i in 3:
				ekip.saved.append(i)
				note("kay_%d" % i)
		"kemer":
			_to_champ = 14
			_call_champ()
			champ.at = Vector2(320, 250)
			champ.hp = 0.1
			_hurt_champ(1.0)
	if what.begins_with("son"):
		var kind := int(what.right(1))
		for which: int in [kind, 5 - kind]:
			ekip.saved.append(which)
			note("kay_%d" % which)
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return "uçan %d kemer %d zincir %d adam %d uçuş %d tokat %d dev %s şampiyon %s deneyim %s dikiş %s ortak %s olay %s" % [ekip.runs, ekip.wins, rope.men.size(), men.size(), flocks.size(), _slaps, dev.remain() if dev.on else "-", "%.0f" % float(champ.hp) if not champ.is_empty() else "-", ekip.xp, ekip.glue, ekip.saved, _event.get("id", "-")]


func _draw() -> void:
	art.draw()
