extends W3Kat
## BEYAN ESASTIR: duvar gelir, yolcu duvardaki deliğe uymalı.
## Fazla kolu, gözü, ayağı süpürüp kopar (tepsiye düşer), eksiği tepsiden tak, uyunca kapıyı indir.
## Tam oturan yolcu öder ve seriyi uzatır; sığmayanı duvar kırpar, seri biter. Seri uzadıkça duvar hızlanır.
## Kapı dört kaşeden biriyle iner: rengi sonrakine iyilik yapar, art arda iki renk karışır (w3_beyan_kase.gd).
## EMSAL: asılı kusuru duvar kendi düzeltir. Kaşeler ile emsal, işleri gelince açılır (shown).
const Kase := preload("res://scripts/w3/kat/w3_beyan_kase.gd")
const Cizim := preload("res://scripts/w3/kat/w3_beyan_cizim.gd")
const NAME := "BEYAN ESASTIR"
const ICON := ["beyan_kase", 0, 1.0, 1]
const HOW: Array[String] = [
	"Duvardaki deliğe bak. Yolcunun kolu, gözü, ayağı onunla aynı olsun.",
	"Fazla parçayı basılı tutup süpür. Eksik parçayı tepsiden tıkla.",
	"Uyunca kapıyı indir. Üst üste tam geçiş çok öder, duvar da hızlanır.",
	"Sağ tıkla emsal as. O kusuru artık duvar kendi düzeltir.",
]
const COUNT := "Tam geçen yolcu"
const SHOW := {
	"verb": "DELİĞE UYDUR", "pay": "Tam oturan yolcu para verir. Üst üste tam, daha çok para.",
	"steps": [["tut", "Basılı tut, fazlaları süpür"], ["tikla", "Eksik parçayı tepsiden tıkla"], ["bosluk", "Uyunca kapıyı indir"]],
	"time": 9.0, "warm": 4, "goal": "4 yolcuyu deliğe uydur",
}
const JOBS: Array[Dictionary] = [
	{"id": "sok", "text": "15 fazla parça kopar", "need": 15, "did": "Koparılan parça", "how": [["tut", "Basılı tut, kızaran parçaları süpür"], ["bak", "Lazım olanı koparma"]]},
	{"id": "seri", "text": "Üst üste 5 yolcuyu tam geçir", "need": 5, "most": true, "did": "En uzun seri", "how": [["bak", "Etiketlerin üçü de yeşil olsun"], ["bosluk", "Sonra kapıyı indir"]]},
	{"id": "tak", "text": "6 eksik parça tak", "need": 6, "did": "Takılan parça", "how": [["bak", "Delikte olup yolcuda olmayanı bul"], ["tikla", "Tepside yeşil yanan parçayı tıkla"]]},
	{"id": "palto", "text": "3 paltoyu boşalt", "need": 3, "event": "palto", "did": "Boşalan palto", "how": [["tut", "Paltoyu bir sağa bir sola süpür"], ["bosluk", "Boşalınca kapıyı indir"]]},
	{"id": "emsal", "text": "4 kusuru EMSAL düzeltsin", "need": 4, "did": "Emsalin düzelttiği", "how": [["sag", "Kusurlu yolcuda sağ tıkla, emsal as"], ["bak", "Aynı kusur gelince duvar düzeltir"]]},
	{"id": "karisim", "text": "4 ayrı kaşe karışımı bas", "need": 4, "most": true, "did": "Ayrı karışım", "how": [["rakam", "Kapıyı 1-4 ile indir"], ["rakam", "Her seferinde başka renge bas"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "CEBİMDE GÜMRÜK", "text": "Binayı onayla. Gişeyi cebine koysun!"}
const PEEK := {"sheet": "beyan_yolcu", "frame": 0, "frames": 1, "line": "İki kol yazdım. Kalan altısı el bagajı."}
const RECIPES := Kase.RECIPES
const DEX := Kase.DEX + [
	{"id": "kalabalik", "name": "PALTO TURİZM", "text": "Otuz kişi bindiler, bir kişi indiler.", "sheet": "beyan_yolcu", "frame": 5, "rare": 2},
	{"id": "canta", "name": "YÜRÜYEN BAVUL", "text": "Kendi kendini taşıyor.", "sheet": "beyan_parca", "frame": 3, "rare": 1},
	{"id": "cep", "name": "TAŞINIR MÜLK", "text": "Gişenin tapusu da cebinde.", "sheet": "beyan_parca", "frame": 4, "rare": 5},
]
const BOARD: Array[Dictionary] = [
	{"id": "vergi", "name": "DAMGA PULU", "text": "Her tam geçiş daha çok öder.", "cost": 7, "grow": 1.62, "most": 8, "value": 0.16, "unit": "x", "sheet": "beyan_kase", "frame": 2},
	{"id": "yay", "name": "HIZLI YAY", "text": "Yeni yolcu daha hızlı gelir.", "cost": 8, "grow": 1.62, "most": 5, "value": 0.16, "unit": "x", "sheet": "beyan_kase", "frame": 1},
	{"id": "bant", "name": "KOL BANDI", "text": "Takılan parçanın primi artar.", "cost": 10, "grow": 1.62, "most": 6, "value": 0.25, "unit": "x", "sheet": "beyan_kase", "frame": 14},
	{"id": "mercek", "name": "MERCEK", "text": "Koparılan her göz ek para verir.", "cost": 12, "grow": 1.62, "most": 5, "value": 0.3, "unit": "+", "sheet": "beyan_kase", "frame": 15},
	{"id": "bozuk", "name": "BOZUKLUK", "text": "Altın yolcunun primi artar.", "cost": 16, "grow": 1.62, "most": 5, "value": 0.22, "unit": "x", "sheet": "beyan_kase", "frame": 16},
	{"id": "astar", "name": "ASTAR", "text": "Bavul taşıyan yolcu daha çok öder.", "cost": 17, "grow": 1.62, "most": 6, "value": 0.2, "unit": "x", "sheet": "beyan_kase", "frame": 17},
	{"id": "raf", "name": "UZUN TEPSİ", "text": "Tepsiye bir parça daha sığar.", "cost": 20, "grow": 1.62, "most": 4, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 22, "base": 6},
	{"id": "raptiye", "name": "RAPTİYE", "text": "Emsal daha çabuk düzeltir.", "cost": 24, "grow": 1.62, "most": 5, "value": 0.12, "unit": "x", "sheet": "beyan_kase", "frame": 23},
	{"id": "palto", "name": "TOPLU TAŞIMA", "text": "Her altıncı yolcu paltosunda otuz kişiyle gelir. Üç kat öder.", "cost": 65, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 24, "kind": "u", "need": 10, "bad": "Önce paltoyu boşaltman gerekir."},
	{"id": "zimmet", "name": "ZİMMETLİ EL", "text": "Eksik kolu tepsiden kendi takar.", "cost": 120, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 18, "kind": "u", "need": 22, "bad": "Altına denk gelirse altını alır."},
	{"id": "kumbara", "name": "AÇ KUMBARA", "text": "Taşan her üç parçadan altın bir yolcu basar.", "cost": 190, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 19, "kind": "u", "need": 36, "bad": "Her üç baskıda bir tepsiden de yer."},
	{"id": "ters", "name": "TERS KÂĞIT", "text": "Dördüncü delikte gözle ayağı değiştirir, çift öder.", "cost": 280, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 21, "kind": "u", "need": 49, "bad": "Emsal ona karışmaz."},
	{"id": "yut", "name": "BAVUL BAVULU YER", "text": "Dolu bavulu yeniden paketlersen üç kat prim alırsın.", "cost": 400, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 26, "kind": "u", "need": 64, "bad": "Tepsideki bir parçayı da götürür."},
	{"id": "robot", "name": "KAŞEYE AYAK ÇIKTI", "text": "Beş saniyede bir yolcuyu kendi düzeltir, basar.", "cost": 560, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 25, "kind": "u", "need": 83, "bad": "Seçili kaşenin ters rengini kullanır."},
]
const RULES := {
	"yuvarla":  {"name": "TOPUK TOPU", "text": "Kopan ayak yuvarlanıp diğer yolcuya takılır."},
	"buyume":  {"name": "BEKLEME HARCI", "text": "Bekledikçe şişer ve iki kata kadar öder."},
	"tekrar":  {"name": "SİLİK SURET", "text": "Üç karardan birini bir saniye sonra hayaleti de öder."},
	"bulasma":  {"name": "YALAN SALGINI", "text": "Kusur sıradakine de bulaşır. Emsal de işler."},
	"kavga":  {"name": "KOL GÜREŞİ", "text": "Kolu çok olan yarım harç daha alır. Kaybederse bir kol bırakır."},
	"miknatis":  {"name": "CEZBEDİCİ", "text": "Eksik parça tepsiden kendiliğinden üstüne atlar."},
	"yercekimsiz":  {"name": "UÇAN UZUV", "text": "Parçalar havada gezer. Takarsan iki parça primi alırsın."},
}
const BAKI := {
	"istif":  {"name": "CEPLİ YELEK", "text": "Tepsiye üç göz daha ekler.", "need": "raf"},
	"hinc":  {"name": "İTİRAZ", "text": "Taşan parça bir sonraki harcı ikiye katlar.", "need": "vergi"},
	"uyku":  {"name": "UYUR MEMUR", "text": "Üç saniye beklersen yolcuyu kendi düzeltir, basar.", "need": "yay"},
	"kibir":  {"name": "ŞATAFAT", "text": "Beş onayda bir sıraya altın yolcu girer.", "need": "bozuk"},
	"obur":  {"name": "AYAKÜSTÜ", "text": "Tepsiden bir parça yiyince bavulu iki kat değerlenir.", "need": "astar"},
}
const COMBOS: Array[Dictionary] = [
	{"id": "cepli", "a": "raf", "b": "astar", "name": "YAN CEP", "text": "Bavulu bırakınca tepsiye bir göz gelir."},
	{"id": "ikiz", "a": "bant", "b": "mercek", "name": "İKİZ GÖZ", "text": "Elle takılan gözün eşi tepside kalır."},
	{"id": "seri", "a": "yay", "b": "raptiye", "name": "HAZIR İMZA", "text": "Emsal otomatik baskıda çift ödeme alır."},
	{"id": "bilet", "a": "palto", "b": "vergi", "name": "TOPLU BİLET", "text": "Kalabalığın arkasındaki yolcu altına dönüşür."},
	{"id": "tas", "a": "kumbara", "b": "bozuk", "name": "PARA ÜSTÜ", "text": "Kumbara her dolduğunda ayrıca harç çıkar."},
	{"id": "kacak", "a": "ters", "b": "yut", "name": "KAÇAK GEÇİŞ", "text": "Ters belgenin yanında bedava bavul gelir."},
]
const EVENTS: Array[Dictionary] = [
	{"id": "palto", "name": "OTUZ KİŞİ", "text": "Her palto bir otobüs. Süpür, boşalt!", "time": 12, "tint": "ff9a3c"},
	{"id": "altin", "name": "ALTIN KUYRUK", "text": "Herkes altın kaplı.", "time": 12, "tint": "ffc93a"},
	{"id": "goz", "name": "GÖZ SURATI", "text": "Herkes altı gözlü. Süpür!", "time": 12, "tint": "6fd6ff"},
	{"id": "kol", "name": "ALKIŞ TUFANI", "text": "Herkes sekiz kollu. Süpür!", "time": 12, "tint": "62d67a"},
	{"id": "yay", "name": "ZIP ZIP", "text": "Herkes altı ayaklı. Süpür!", "time": 12, "tint": "ff8fd0"},
	{"id": "bag", "name": "BAGAJ GÜNÜ", "text": "Her yolcunun bavulu var.", "time": 12, "tint": "ff6a5a"},
	{"id": "pullar", "name": "PUL YAĞMURU", "text": "Her kaşe iki kez büyür.", "time": 12, "tint": "dfe8ee"},
	{"id": "makas", "name": "KIRPIK BELGE", "text": "Her süpürüş iki parça koparır.", "time": 12, "tint": "9a8cff"},
	{"id": "mufettis", "name": "MÜFETTİŞ EMSALİ", "text": "İstenen parçayı yolcuya tak, duvar sana çalışsın.", "time": 14, "tint": "62d67a"},
]
const DEMOS: Array[Dictionary] = [
	{"id": "emsal", "name": "EMSAL VE SEKİZ KOL"},
	{"id": "evrim", "name": "DÖRT EVRİM"},
	{"id": "bavul", "name": "BAVULDA OTUZ KİŞİ"},
	{"id": "son0", "name": "SON KAŞE / TOPLU GEÇİŞ"},
	{"id": "son1", "name": "SON KAŞE / BÜYÜK İADE"},
	{"id": "son2", "name": "SON KAŞE / KAYIP VALİZ"},
]

## Bütün kazancın çarpanı (tempo: 10-20 saniyede bir geliştirme).
const PAY := 0.12
const TARGET := Vector2(189, 143)
## Öndeki yolcunun ölçeği; duvardaki delik de aynı ölçektedir.
const FRONT := 1.74
const PERSON := Rect2(73, 62, 212, 159)
const WALL := Rect2(456, 230, 170, 49)
## Duvarın eni ve yola çıktığı yer.
const GATE := Vector2(172, 158)
const GATE_FAR := 396.0
const MOST: Array[int] = [8, 6, 6]
## İmleç parçaya bu kadar yaklaşınca koparır (kol, göz, ayak).
const TOUCH: Array[float] = [19.0, 11.0, 14.0]
## Paltonun içindekiler: süpürürken her 8 pikselde biri çıkar.
const PEOPLE := 30
## Emsal kusuru bu kadar saniyede düzeltir.
const RULING := 0.6
## Bu kadar tam geçişten sonra eksik parçalı yolcu da gelir.
const LACK_FROM := 8.0
const HUES := [RetroUI.ACCENT_GREEN, RetroUI.SHIELD_BLUE, RetroUI.ACCENT_AMBER, RetroUI.ACCENT_RED]
var kit := Kase.new()
var art := Cizim.new()
var line: Array[Dictionary] = []
var tray: Array[Dictionary] = []
var held: Dictionary = {}
var guest: Dictionary
var age := 0.0
var delay := 0.0
var duration := 0.5
var served := 0
## Üst üste tam geçiş.
var seri := 0
## Son yolcu tam mı oturdu?
var fits := true
var ink := 0
var label := ""
var result := -1
var label_time := 0.0
## Paltodan kaçan küçük yolcular (yalnız çizim).
var runners: Array[Dictionary] = []
var _event: Dictionary = {}
var left := 0.0
var wait := 14.0
## Müfettişin istediği parça (0 kol, 1 göz, 2 ayak); takılınca olay bitene kadar duvar kendi iner. Kaşe takımına dokunmaz.
var ask := -1
var approved := false
var building := false
var pocket := 0.0
var pocketed := false
var _ticket := 0
var _lost := false
var _bank := 0
var _robot := 5.0
var _haunts: Array[Dictionary] = []
var _auto_part := false
## Emsal bu yolcuda işini gördü mü?
var _ruled := false
var _gate_from := GATE_FAR
var _tear_at := Vector2(-99, -99)
var _held_from := Vector2.ZERO
var _bot_rest := 0.5
var _bot_lazy := false
var _slide := 0.0
var _intro := true


func begin() -> void:
	_intro = game.progress.feat(id) < 1
	kase_load(game.progress.kase)
	for i in 3:
		line.append(_make())
	guest = line[0]
	_arrive(guest)
	if not quiet:
		art.prepare()


## Kaşe takımı her onayda ve emsal inince kayda yazılır.
func kase_state() -> Dictionary:
	return kit.pack()


func _keep() -> void:
	game.progress.kase = kase_state()


func kase_load(data: Variant) -> void:
	kit = Kase.new()
	if not kit.unpack(data):
		kit = Kase.new()
	if not _first():
		kit.mature(self)


func _make() -> Dictionary:
	var i := _ticket
	_ticket += 1
	var known := game.progress.feat(id)
	var want: Array[int] = [randi_range(1, 4), randi_range(1, 3), randi_range(1, 3)]
	var body := want.duplicate()
	var kinds := [0, 1, 2]
	kinds.shuffle()
	# İlk yolcuların yalnız kolu fazladır; sonra göz, ayak, eksik parça ve birden çok kusur gelir.
	if known < 3.0:
		kinds = [0]
	var many := 1 + int(known > 12.0 and randf() < 0.45) + int(known > 45.0 and randf() < 0.3)
	for t: int in kinds.slice(0, many):
		if asks("tak") or known >= LACK_FROM and randf() < 0.35:
			body[t] = maxi(0, want[t] - randi_range(1, 2))
		else:
			body[t] = mini(MOST[t], want[t] + randi_range(1, 3))
	if i == 0 and _intro:
		body = [8, 2, 2]
		want = [2, 2, 2]
	var g := {"body": body, "want": want, "face": i % 8, "tag": i + 1, "gold": i > 2 and randf() < minf(0.22, 0.06 * luck()),
		"crowd": false, "mob": false, "people": 0, "bag": [], "mood": -1, "parts": 0, "torn": 0, "eyes": 0, "flip": false, "case": false,
		"ready": [], "tip": 1.0, "boost": false, "came": [], "origin": -1, "work": 0}
	# Emsal işinde asılı kusur sık gelir: ne işe yaradığı görülsün.
	if asks("emsal") and kit.wall >= 0 and randf() < 0.7:
		_spoil(g, kit.wall)
	if known > 20.0 and i % 11 == 0:
		_pack(g)
	return g


## Yolcuya yalnız bu kusuru verir.
func _spoil(g: Dictionary, which: int) -> void:
	if which == 6:
		_pack(g)
		return
	g.body = g.want.duplicate()
	var t := which / 2
	g.body[t] = mini(MOST[t], int(g.want[t]) + 2) if which % 2 == 1 else maxi(0, int(g.want[t]) - 1)


## Otuz kişi aynı paltoya girer; içindekinin kendi kusuru olmaz.
func _pack(g: Dictionary) -> void:
	g.body = g.want.duplicate()
	g.crowd = true
	g.mob = true
	g.people = PEOPLE


## Yolcunun ilk kusuru: 2j az, 2j+1 çok (0 kol, 1 göz, 2 ayak), 6 palto, -1 deliğe uyuyor.
func fault(g: Dictionary) -> int:
	if g.crowd:
		return 6
	for j in 3:
		if g.body[j] != g.want[j]:
			return j * 2 + (1 if g.body[j] > g.want[j] else 0)
	return -1


func has_fault(g: Dictionary, which: int) -> bool:
	if which < 0:
		return false
	if which == 6:
		return g.crowd
	var gap: int = g.body[which / 2] - g.want[which / 2]
	return gap > 0 if which % 2 == 1 else gap < 0


func _work(g: Dictionary) -> int:
	return 5 if g.crowd else absi(g.body[0] - g.want[0]) + absi(g.body[1] - g.want[1]) + absi(g.body[2] - g.want[2])


func _in_tray(kind: int) -> int:
	return tray.filter(func(part: Dictionary) -> bool: return part.kind == kind).size()


## Parçanın yolcu üstündeki yeri (gövdenin ortasına göre, ölçeksiz). Çizim, süpürme ve robot buradan okur.
static func spot(kind: int, i: int, many: int) -> Vector2:
	match kind:
		0:
			return Vector2(-29 if i % 2 == 0 else 29, (floorf(i / 2.0) - (ceilf(many / 2.0) - 1.0) * 0.5) * 11.0 + 5.0)
		1:
			var cols := clampi(many, 1, 3)
			return Vector2((i % cols - (cols - 1) * 0.5) * (11.0 if cols == 3 else 14.0), -3.0 + (floorf(i / 3.0) * 8.5 - 4.0 if many > 3 else 0.0))
	return Vector2((i - (many - 1) * 0.5) * minf(19.0, 42.0 / many), 26.0)


## Kapı yolcuya kaç saniyede varır? İşi çok olana zaman çok; seri uzadıkça kısalır.
func limit() -> float:
	var sum := 4.4 + 0.5 * float(guest.work)
	if game.vardiya.calm():
		return sum * 2.4
	return sum / ((1.0 + 0.035 * mini(seri, 14)) * minf(1.3, swift()))


## Duvarın ortası. Basılınca yolcunun üstüne kapanır, sonra onunla birlikte sola gider.
func gate_x() -> float:
	if delay > 0.0:
		var done := 1.0 - delay / duration
		return lerpf(_gate_from, TARGET.x, minf(1.0, done / 0.14)) - pow(maxf(0.0, (done - 0.65) / 0.35), 2.0) * 270.0
	return lerpf(GATE_FAR, TARGET.x + 8.0, minf(1.0, age / limit()))


## Zincirde kaşeler ile emsal, işleri gelene kadar gizlidir: önce yalnız delik öğrenilsin.
func shown(name_id: String) -> bool:
	return not game.vardiya.chain or asks(name_id) or game.progress.job_count(id, name_id) > 0.0


func inks() -> int:
	return 4 if not _first() and (shown("karisim") or kit.xp.slice(1).max() > 0) else 1


func asked(name_id: String) -> void:
	match name_id:
		"seri":
			seri = 0
		"tak":
			for i in 2:
				line[i + 1] = _make()


func _enter() -> void:
	line.pop_front()
	line.append(_make())
	guest = line[0]
	age = 0.0
	_ruled = false
	_auto_part = false
	_bot_rest = randf_range(0.25, 0.5)
	_bot_lazy = randf() < 0.07 and not game.showing
	_slide = 0.24
	_apply_event()
	if has_up("palto") and (served + 1) % 6 == 0:
		_pack(guest)
	if has_up("ters") and (served + 1) % 4 == 0 and not guest.crowd:
		var eyes: int = guest.want[1]
		guest.want[1] = guest.want[2]
		guest.want[2] = eyes
		guest.flip = true
		if combo("kacak"):
			guest.bag = [1, 2, 1]
	for kind: int in guest.ready:
		guest.body[kind] = guest.want[kind]
	_arrive(guest)


## Eksik parça tepside yoksa yolcu yapılamaz: tepsi yetmeyince eksik kapanır. Takma işinde tersine, parça tepsiye düşer.
func _arrive(g: Dictionary) -> void:
	for j in 3:
		var short: int = g.want[j] - g.body[j] - _in_tray(j)
		if short > 0 and asks("tak"):
			_shed(j, short)
		elif short > 0:
			g.body[j] += short
	if fault(g) < 0 and g.ready.is_empty():
		g.body[0] = mini(MOST[0], int(g.want[0]) + randi_range(1, 3))
	g.came = g.body.duplicate()
	g.origin = fault(g)
	g.work = _work(g)


func _start_event(row: Dictionary) -> void:
	_intro = false
	_event = row
	left = float(row.time)
	wait = randf_range(21.0, 25.0) * rush()
	ask = -1
	approved = false
	if delay <= 0.0:
		_apply_event()
		_arrive(guest)
		age = 0.0
	if not quiet:
		play("duduk", 1.2, 200, -7.0)


func _is(key: String) -> bool:
	return _event.get("id", "") == key


func _apply_event() -> void:
	match _event.get("id", ""):
		"palto": _pack(guest)
		"altin": guest.gold = true
		"goz": guest.body[1] = 6
		"kol": guest.body[0] = 8
		"yay": guest.body[2] = 6
		"bag": guest.bag = [2, 1, 1]


## Müfettiş hep tepside (ya da elde) olan bir parçayı ister; tepsi boşsa bir parça düşer.
func _inspect() -> void:
	if not _is("mufettis") or approved or tray.any(func(part: Dictionary) -> bool: return part.kind == ask):
		return
	if not held.is_empty():
		if ask < 0:
			ask = held.kind
		return
	if tray.is_empty():
		_shed(randi() % 3)
	ask = tray.pick_random().kind


func emsal_pace() -> float:
	return 2.0 if _is("mufettis") and approved else 1.0


func _events(delta: float) -> void:
	if not _event.is_empty():
		left -= delta
		if left <= 0.0:
			_event = {}
	else:
		wait -= delta * event_pace()
		if wait <= 0.0:
			var ids := EVENTS.map(func(row: Dictionary) -> String: return row.id)
			var key := fresh(ids)
			for row in EVENTS:
				if row.id == key:
					_start_event(row)
					break


func _overflow() -> void:
	_lost = true
	if has_up("kumbara"):
		_bank += 1
		if _bank >= 3:
			_bank = 0
			line[1].gold = true
			if combo("tas"):
				pay(screen_at(Vector2(110, 248)), 2.0 * PAY)


func _shed(kind: int, count := 1, from := TARGET) -> void:
	var cap := 6 + lv("raf") + (3 if baki("istif") else 0)
	for j in count:
		if tray.size() >= cap:
			tray.pop_front()
			_overflow()
		tray.append({"kind": kind, "t": 0.0, "seed": randf() * TAU, "start": from + (Vector2(randf_range(-36, 36), randf_range(-20, 22)) if from == TARGET else Vector2.ZERO)})


func part_at(i: int) -> Vector2:
	var p := tray[i]
	var x := 24.0 + (i + 0.5) * 244.0 / maxi(6, tray.size())
	var phase := clock * 4.0 + float(p.seed)
	var end := Vector2(x + sin(phase) * 4, 257 - absf(cos(phase)) * 3)
	if rule("yercekimsiz"):
		end.y -= 10 + 8 * sin(phase)
	var f := clampf(float(p.t) / 0.62, 0, 1)
	var h := 80.0 * sin(f * PI) + 11.0 * absf(sin(maxf(0, float(p.t) - 0.62) * 13)) * maxf(0, 1.2 - float(p.t))
	return (p.start as Vector2).lerp(end, f) - Vector2(0, h)


# ---------------------------------------------------------------- süpür, tak

## Basılı imleç yolcunun üstünden geçerken değdiği parçayı koparır. Yeni parça için biraz yol almak gerekir.
func _sweep(at: Vector2) -> void:
	if pad.tap:
		_tear_at = Vector2(-99, -99)
	if at.distance_to(_tear_at) < 8.0:
		return
	if guest.crowd:
		if PERSON.has_point(at):
			_pull(at)
		return
	var best := -1
	var near := 1.0
	for kind in 3:
		var many: int = guest.body[kind]
		for i in many:
			var gap: float = at.distance_to(TARGET + spot(kind, i, many) * FRONT) / (TOUCH[kind] * reach())
			if gap < near:
				near = gap
				best = kind
	if best >= 0:
		_tear(best, at)


func _tear(kind: int, at: Vector2) -> void:
	_tear_at = at
	var extra: int = guest.body[kind] - guest.want[kind]
	var n := 2 if extra >= 2 and _is("makas") else 1
	for j in n:
		guest.body[kind] -= 1
		if kind == 2 and rule("yuvarla") and line[1].body[2] < MOST[2]:
			line[1].body[2] += 1
			line[1].tip += 0.4
		else:
			_shed(kind, 1, at)
	if extra > 0:
		guest.torn += n
		guest.eyes += n if kind == 1 else 0
		job("sok", n)
	if quiet:
		return
	play("pit", 0.9 + 0.12 * kind + 0.07 * mini(6, guest.torn), 25)
	fx.burst(screen_at(at), HUES[kind], 7, 90.0)
	if extra <= 0:
		# Gerekli parça da kopabilir: geri takılması gerek.
		fx.word(screen_at(at - Vector2(0, 14)), "O LAZIMDI", RetroUI.ACCENT_RED, 11)
	elif fault(guest) < 0:
		_fitted()


func _fitted() -> void:
	play("yuzde", 1.5, 60, -4.0)
	fx.ring(screen_at(TARGET), RetroUI.ACCENT_GREEN, 58)


## Paltodan bir kişi çeker.
func _pull(at: Vector2) -> void:
	_tear_at = at
	guest.people -= 1
	if not quiet and runners.size() < 14:
		runners.append({"face": randi() % 8, "t": 0.0, "at": at, "way": randf_range(-1.0, 1.0)})
		play("pit", 1.0 + 0.02 * (PEOPLE - int(guest.people)), 40)
	if guest.people > 0:
		return
	guest.crowd = false
	job("palto")
	note("kalabalik", screen_at(TARGET))
	if not quiet:
		play("patla", 1.4)
		shout("PALTO BOŞALDI", RetroUI.ACCENT_AMBER)


## Tepsideki parçayı öndeki yolcuya takar.
func _attach(kind: int, hand: bool) -> void:
	var lacks: bool = guest.body[kind] < guest.want[kind]
	guest.body[kind] = mini(MOST[kind], int(guest.body[kind]) + 1)
	guest.parts += 1
	guest.mood = kind
	kit.under = kind
	if not hand:
		return
	if _is("mufettis") and kind == ask and not approved:
		# Müfettişin istediği fazlalık sayılmaz, delik de büyür.
		approved = true
		if not lacks:
			guest.want[kind] = guest.body[kind]
		if not quiet:
			fx.word(screen_at(WALL.get_center() - Vector2(0, 34)), "MÜFETTİŞ ONAYLADI", RetroUI.ACCENT_AMBER, 11)
			play("yuzde", 1.3, 80)
	if lacks:
		job("tak")
	if kind == 1 and combo("ikiz"):
		_shed(1)
	if not quiet:
		play("pit", 0.7 + kind * 0.2)
		fx.ring(screen_at(TARGET), HUES[kind])
		if fault(guest) < 0:
			_fitted()


func _pick(at: Vector2) -> bool:
	var best := -1
	var dist := 17.0 * reach()
	for i in tray.size():
		var d := at.distance_to(part_at(i))
		if d < dist:
			dist = d
			best = i
	if best < 0:
		return false
	held = tray.pop_at(best)
	_held_from = at
	return true


## Tıklanan parça kendi uçar, sürüklenen bırakıldığı yere takılır.
func _put(at: Vector2) -> void:
	if not building and delay <= 0.0 and not guest.crowd and (PERSON.has_point(at) or at.distance_to(_held_from) < 14.0):
		_attach(held.kind, true)
	else:
		tray.append(held)
	held = {}


## Bir kusuru kendiliğinden düzeltir (emsal, robot, uyur memur).
func _mend(which: int) -> void:
	if which == 6:
		guest.crowd = false
		return
	var t := which / 2
	var gap: int = guest.body[t] - guest.want[t]
	if gap > 0:
		_shed(t, gap)
		guest.torn += gap
	else:
		for n in -gap:
			for i in tray.size():
				if tray[i].kind == t:
					tray.remove_at(i)
					break
	guest.body[t] = guest.want[t]


func _mend_all() -> void:
	for n in 4:
		if fault(guest) < 0:
			return
		_mend(fault(guest))


func queue_at(seat: int) -> Vector2:
	return Vector2(500 + (seat - 1) * 88 + _slide * 80, 168)


# ---------------------------------------------------------------- kaşe ve kapı

func _carry(target: Dictionary, parts: Array) -> void:
	if target.bag.is_empty():
		target.bag = parts.duplicate()
	else:
		for j in 3:
			target.bag[j] = mini(8, target.bag[j] + parts[j])
	target.tip = minf(4, target.tip + 0.5)


func _react(p: int, mix: int, last: int, next: Dictionary) -> float:
	var mult := 1.0
	match p:
		0:
			_shed(0)
			_shed(1)
		1: next.gold = true
		2: _carry(next, [1, 0, 0])
		3: mult += float(guest.body[1]) * 0.18
		4: _carry(next, [0, guest.want[1], 0])
		5: next.tip *= 2.0
		6: _shed(0, 2)
		7: _shed(1, 2)
		8: mult += 1
		9: _carry(line[2], guest.want)
	match mix:
		0:
			next.want = guest.want.duplicate()
			next.ready = [0, 1, 2]
		1: mult += 0.12 * tray.size()
		2: next.ready.append(0)
		3:
			next.gold = true
			line[2].gold = true
		4: _shed(1, 3)
		5:
			next.tip *= 2.0
			line[2].tip *= 2.0
	if last >= 0:
		mult += 2.0
		match last:
			0:
				_pack(next)
				_carry(next, line[2].want)
				line[2] = _make()
			1:
				for j in 3:
					_shed(j, 2)
			2:
				_carry(next, [6, 6, 6])
				_pack(next)
	return mult


## Kapı iner: yolcu deliğe uyuyorsa tam geçiş, uymuyorsa duvar kırpar.
func _imprint(color: int, auto := false) -> void:
	if building:
		building = false
		pocketed = true
		note("cep")
		if not quiet:
			play("zipac")
			jolt(4.0)
		return
	if delay > 0.0:
		return
	_gate_from = gate_x()
	ink = color
	# Coşkuda duvar kimseyi geri çevirmez.
	if wild():
		_mend_all()
	fits = fault(guest) < 0
	served += 1
	label_time = 1.1
	duration = maxf(0.36, 0.76 / ((1.0 + up("yay")) * swift())) if not wild() else 0.38
	if not fits:
		_bonk()
		return
	delay = duration
	var next := line[1]
	var early := 0.0 if auto else clampf(1.0 - age / limit(), 0.0, 1.0)
	var mark := kit.imprint(self, ink)
	if _is("pullar"):
		kit.xp[ink] = mini(16, kit.xp[ink] + 1)
		kit.mature(self)
	_keep()
	if mark.pair >= 0:
		job_kind("karisim", mark.pair)
	var amount := 2.5 + kit.rank(ink) * 0.5 + float(guest.eyes) * up("mercek")
	if rule("kavga"):
		if guest.body[0] >= next.body[0]:
			amount *= 1.5
		else:
			_shed(0)
	if rule("bulasma") and guest.origin >= 0:
		if guest.origin == 6:
			_pack(next)
		else:
			var j := int(guest.origin) / 2
			next.body[j] = guest.came[j]
			next.want[j] = guest.want[j]
	if guest.mob:
		amount *= 3.0 if has_up("palto") else 1.8
		if combo("bilet"):
			next.gold = true
	if guest.gold:
		amount *= 1.5 + up("bozuk")
	if guest.flip:
		amount *= 2.0
	if not guest.bag.is_empty():
		amount *= 1.35 + up("astar")
		if combo("cepli"):
			_shed(1)
		if baki("obur") and not tray.is_empty():
			tray.pop_back()
			amount *= 2
	if guest.parts > 0:
		amount += float(guest.parts) * (1.0 + up("bant")) * (2.0 if rule("yercekimsiz") else 1.0)
	if rule("buyume"):
		amount *= 1.0 + minf(1.0, age * 0.24)
	if auto and combo("seri"):
		amount *= 2.0
	if _lost and baki("hinc"):
		amount *= 2.0
	_lost = false
	match ink:
		0:
			_shed(0)
			if kit.evolved[0]:
				next.ready.append(0)
		1:
			_shed(1)
			if kit.evolved[1]:
				next.ready.append(1)
		2:
			amount += guest.torn * 0.8 + 0.5
			if kit.evolved[2] and served % 3 == 0:
				next.gold = true
		3:
			guest.case = true
			note("canta")
			_carry(next, guest.want)
			if kit.evolved[3]:
				next.ready.append(2)
			if has_up("yut") and not guest.bag.is_empty():
				amount *= 3.0
				if not tray.is_empty():
					tray.pop_front()
	amount *= _react(mark.pair, mark.mix, mark.last, next)
	if baki("kibir") and served % 5 == 0:
		next.gold = true
	if has_up("kumbara") and served % 3 == 0 and not tray.is_empty():
		tray.pop_back()
		_overflow()
	seri += 1
	job("seri", seri)
	result = 24 + mark.last if mark.last >= 0 else (18 + mark.mix if mark.mix >= 0 else (4 + mark.pair if mark.pair >= 0 else ink))
	label = ("EMSAL • " if auto else "") + str(Kase.DEX[result - 4].name if result >= 4 and inks() > 1 else "TAM OTURDU!")
	amount *= PAY * minf(5, guest.tip) * (1 + up("vergi")) * sqrt(strength()) * (1.0 + 0.1 * mini(seri, 15)) * (1.0 + 0.5 * early)
	pay(screen_at(TARGET + Vector2(55, -38)), amount, mark.last >= 0 or seri % 5 == 0)
	if rule("tekrar") and served % 3 == 0:
		_haunts.append({"left": 1.0, "amount": amount})
	score("beyan")
	feat()
	if not quiet:
		play("el_vur", 0.83 + ink * 0.1, 35, 4.0)
		play("karisim" if mark.mix >= 0 else "cit", 1.0 + 0.04 * mini(seri, 12), 80, -4.0)
		jolt(3.0 if mark.last >= 0 else 1.7, 0.11)
		fx.burst(screen_at(TARGET), HUES[ink], 18, 123)
		fx.ring(screen_at(TARGET), HUES[ink], 65)
		if seri % 5 == 0:
			shout("SERİ %d" % seri, RetroUI.ACCENT_AMBER)


## Sığmadı: duvar fazlaları kırpar, seri biter, yolcu ezile büzüle geçer.
func _bonk() -> void:
	delay = duration * 1.3
	duration = delay
	label = "SIĞMADI!"
	result = -1
	for j in 3:
		var extra := maxi(0, int(guest.body[j]) - int(guest.want[j]))
		guest.body[j] -= extra
		_shed(j, extra)
	guest.crowd = false
	pay(screen_at(TARGET + Vector2(55, -38)), 0.6 * PAY)
	if seri > 2 and not quiet:
		fx.word(screen_at(TARGET - Vector2(0, 70)), "SERİ BİTTİ", RetroUI.ACCENT_RED, 13)
	seri = 0
	if not quiet:
		play("kapi", 0.8)
		play("vur", 0.9)
		jolt(5.0, 0.22)
		fx.burst(screen_at(TARGET), RetroUI.ACCENT_RED, 16, 140)


func screen_at(point: Vector2) -> Vector2:
	return Vector2(320, 191) + (point - Vector2(320, 191)) * (1.0 - 0.24 * pocket)


func cursor() -> Vector2:
	return Vector2(320, 191) + (pad.aim - Vector2(320, 191)) / (1.0 - 0.24 * pocket)


func slot(i: int) -> Rect2:
	var n := inks()
	var w := 616.0 / n if n > 1 else 262.0
	return Rect2((15.0 if n > 1 else 189.0) + i * w, 291, w - 6, 46)


func _first() -> bool:
	return served == 0 and kit.under < 0 and _intro


func _hang() -> void:
	var which := fault(guest)
	kit.wall = which if which >= 0 else int(guest.origin)
	kit.order = kit.selected
	_keep()
	play("cit", 0.8, 80, -4.0)


func _controls() -> void:
	var at := cursor()
	if not held.is_empty():
		if not pad.fire:
			_put(at)
		return
	# Kaşeye basmak hem seçer hem kapıyı indirir.
	var press := pad.digit - 1 if pad.digit >= 1 and pad.digit <= inks() else -1
	if pad.tap:
		for i in inks():
			if slot(i).has_point(at):
				press = i
	if press >= 0:
		kit.selected = press
		_imprint(press)
		return
	if delay > 0:
		return
	if building:
		if pad.tap or pad.hop or pad.alt:
			_imprint(kit.selected)
		return
	if shown("emsal"):
		if pad.tap and WALL.has_point(at):
			if kit.wall >= 0:
				kit.wall = -1
				_keep()
			else:
				_hang()
			return
		if pad.alt:
			_hang()
			return
	if pad.tap and _pick(at):
		return
	if pad.hop or pad.tap and not PERSON.has_point(at) and absf(at.x - gate_x()) < GATE.x * 0.5 and absf(at.y - TARGET.y) < GATE.y * 0.5:
		_imprint(kit.selected)
	elif pad.fire:
		_sweep(at)


func _assist() -> void:
	if not _auto_part and age > 0.64 and not guest.crowd and (rule("miknatis") or has_up("zimmet")):
		for i in tray.size():
			var kind: int = tray[i].kind
			if guest.body[kind] < guest.want[kind] and (rule("miknatis") or kind == 0):
				if has_up("zimmet") and kind == 0:
					guest.gold = false
				tray.remove_at(i)
				_attach(kind, false)
				_auto_part = true
				break
	var due := RULING / ((1.0 + up("raptiye")) * emsal_pace())
	if not guest.flip and age > due and has_fault(guest, kit.wall):
		_mend(kit.wall)
		_ruled = true
		job("emsal")
		if not quiet:
			play("cit", 1.3, 60, -4.0)
			fx.word(screen_at(TARGET - Vector2(0, 62)), "EMSAL DÜZELTTİ", RetroUI.ACCENT_GREEN, 11)
	if (_ruled or emsal_pace() > 1.0) and not guest.flip and age > due + 0.3 and fault(guest) < 0:
		_imprint(kit.order if _ruled else kit.selected, true)
	elif baki("uyku") and age > 3.0 and not guest.flip:
		_mend_all()
		_imprint(kit.selected, true)
	elif has_up("robot") and _robot <= 0 and not guest.flip:
		_robot = 5.0
		_mend_all()
		_imprint(3 - kit.selected, true)


func step(delta: float) -> void:
	label_time = maxf(0.0, label_time - delta)
	_slide = maxf(0.0, _slide - delta)
	for part in tray:
		part.t += delta
	for i in range(_haunts.size() - 1, -1, -1):
		_haunts[i].left -= delta
		if _haunts[i].left <= 0:
			pay(screen_at(TARGET), _haunts.pop_at(i).amount)
	if not wild() and not _first():
		_events(delta)
		_inspect()
	for i in range(runners.size() - 1, -1, -1):
		runners[i].t += delta
		if runners[i].t > 0.9:
			runners.remove_at(i)
	if delay > 0:
		delay -= delta
		if delay <= 0:
			_enter()
	elif not (_first() and guest.torn == 0):
		# İlk yolcuda duvar, oyuncu bir parça koparana kadar bekler.
		age += delta
		_robot -= delta
	_controls()
	if building and quiet:
		_imprint(kit.selected)
	if delay <= 0 and held.is_empty() and not building:
		_assist()
	if delay <= 0 and not building and age >= limit():
		if not held.is_empty():
			tray.append(held)
			held = {}
		_imprint(kit.selected)


func wild_ready() -> bool:
	return not building


func wild_start() -> void:
	_intro = false
	if _is("mufettis"):
		_event = {}
	building = true
	pocketed = false
	pocket = 0.0
	if not held.is_empty():
		tray.append(held)
		held = {}


func wild_step(delta: float) -> void:
	if pocketed:
		pocket = move_toward(pocket, 1.0, delta * 1.7)


func wild_beat(n: int) -> void:
	if not pocketed:
		return
	for j in 2 + n:
		_shed(j % 3)
	line[1].gold = true
	if n % 2 == 0:
		_pack(line[1])
	if n >= 2:
		_carry(line[1], [n, 2, n])


func wild_end() -> void:
	pocket = 0.0
	building = false
	pocketed = false


func demo(key: String) -> void:
	_intro = false
	kit.wall = -1
	if key == "emsal":
		guest.body = [8, 2, 2]
		guest.want = [2, 2, 2]
		guest.crowd = false
		kit.under = 0
		kit.wall = 1
		_start_event(EVENTS[3])
		return
	kit.xp.fill(16)
	kit.under = 1
	if key == "evrim":
		for need: String in Kase.NEED:
			game.progress.boards[id + ":" + need] = maxi(1, lv(need))
		kit.mature(self)
	elif key == "bavul":
		_pack(guest)
		_arrive(guest)
		kit.selected = 3
		_carry(guest, [2, 2, 2])
	elif key in ["son0", "son1", "son2"]:
		var n := int(key.right(1))
		kit.glue.fill(2)
		kit.ready.fill(false)
		kit.ready[5 - n] = true
		kit.under = 0
		kit.selected = n + 1
		_mend_all()


## Robot da Buldok'un gösterisi de böyle oynar: fazlayı kopar, eksiği tak, uyunca indir. Arada bir bakmadan basar.
func bot(delta: float) -> void:
	var aim := pad.aim
	pad.clear()
	pad.aim = aim
	if delay > 0.0:
		return
	var goal := screen_at(Vector2(maxf(gate_x(), 300.0), 110))
	if building:
		pad.aim = goal
		pad.tap = true
		return
	_bot_rest -= delta
	var act := ""
	# Asılı emsalin işine karışmaz.
	if has_fault(guest, kit.wall) and not guest.flip and age < RULING + 0.2:
		return
	if not guest.crowd and not _bot_lazy:
		for j in 3:
			var many: int = guest.body[j]
			if many > guest.want[j]:
				act = "kopar"
				goal = screen_at(TARGET + spot(j, many - 1, many) * FRONT)
				break
			if many < guest.want[j]:
				for i in tray.size():
					if tray[i].kind == j:
						act = "tak"
						goal = screen_at(part_at(i))
	elif guest.crowd:
		act = "bosalt"
		goal = screen_at(TARGET + Vector2(48.0 * sin(clock * 11.0), 12.0))
	pad.aim = aim.move_toward(goal, (900.0 if guest.crowd else 620.0) * delta)
	if act == "bosalt":
		pad.fire = true
		return
	if _bot_rest > 0.0 or act != "" and pad.aim.distance_to(goal) > 5.0:
		return
	match act:
		"kopar", "tak":
			pad.tap = true
			pad.fire = act == "kopar"
			_bot_rest = randf_range(0.1, 0.2)
			# Tıklama: parça alınır, sonraki karede bırakılır.
		_:
			_bot_rest = 0.3
			pad.alt = shown("emsal") and guest.origin >= 0 and (kit.wall < 0 or served % 17 == 0)
			if pad.alt:
				return
			# Karışımları sırayla dener, her zaman en kârlısını seçmez.
			const ORDER := [0, 1, 2, 3, 1, 0, 3, 2, 0, 2, 1, 3, 3, 0, 0, 1, 1, 2, 2, 3]
			if inks() > 1:
				pad.digit = ORDER[served % ORDER.size()] + 1
			else:
				pad.hop = true


func _draw() -> void:
	if not quiet and not line.is_empty():
		art.draw(self)

