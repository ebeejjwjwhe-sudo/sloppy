extends W3Kat
## BEYAN ESASTIR. Kâğıda vurulan damga yolcuyu değiştirir.
const Kase := preload("res://scripts/w3/kat/w3_beyan_kase.gd")
const Cizim := preload("res://scripts/w3/kat/w3_beyan_cizim.gd")
const NAME := "BEYAN ESASTIR"
const ICON := ["beyan_kase", 0, 1.0, 1]
const HOW: Array[String] = [
	"Belgeye tıkla. Kaç kol çizilmişse yolcuda o kadar kalır!",
	"Tepsiden bir parça sürükle. Hem huyu hem belgeyi değiştir.",
	"1-4 ile kaşe seç. Önceki mürekkeple karışır. Bavulu sıradaki taşır.",
	"Sağ tıkla kararı as. Aynı kusur gelince kaşe kendi basar.",
]
const COUNT := "Onaylanan beyan"
const JOBS: Array[Dictionary] = [
	{"id": "sok", "text": "60 parça sök", "need": 60},
	{"id": "tak", "text": "40 parça tak", "need": 40},
	{"id": "emsal", "text": "12 emsal uygula", "need": 12},
	{"id": "bavul", "text": "18 bavul taşıt", "need": 18},
	{"id": "damga", "text": "110 belge onayla", "need": 110},
	{"id": "olay", "text": "8 olaya katıl", "need": 8},
	{"id": "son", "text": "12 son kaşe bas", "need": 12},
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
	{"id": "vergi", "name": "DAMGA PULU", "text": "Her onay daha çok öder.", "cost": 7, "grow": 1.62, "most": 8, "value": 0.16, "unit": "x", "sheet": "beyan_kase", "frame": 2},
	{"id": "yay", "name": "HIZLI YAY", "text": "Yeni belge daha hızlı gelir.", "cost": 8, "grow": 1.62, "most": 5, "value": 0.16, "unit": "x", "sheet": "beyan_kase", "frame": 1},
	{"id": "bant", "name": "KOL BANDI", "text": "Takılan parçanın primi artar.", "cost": 10, "grow": 1.62, "most": 6, "value": 0.25, "unit": "x", "sheet": "beyan_kase", "frame": 14},
	{"id": "mercek", "name": "MERCEK", "text": "Fazla göz başına ek harç al.", "cost": 12, "grow": 1.62, "most": 5, "value": 0.3, "unit": "+", "sheet": "beyan_kase", "frame": 15},
	{"id": "bozuk", "name": "BOZUKLUK", "text": "Altın yolcunun primi artar.", "cost": 16, "grow": 1.62, "most": 5, "value": 0.22, "unit": "x", "sheet": "beyan_kase", "frame": 16},
	{"id": "astar", "name": "ASTAR", "text": "Birleşmiş beyanın primi artar.", "cost": 17, "grow": 1.62, "most": 6, "value": 0.2, "unit": "x", "sheet": "beyan_kase", "frame": 17},
	{"id": "raf", "name": "UZUN TEPSİ", "text": "Tepsiye bir parça daha sığar.", "cost": 20, "grow": 1.62, "most": 4, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 22, "base": 6},
	{"id": "raptiye", "name": "RAPTİYE", "text": "Emsal daha çabuk basar.", "cost": 24, "grow": 1.62, "most": 5, "value": 0.12, "unit": "x", "sheet": "beyan_kase", "frame": 23},
	{"id": "palto", "name": "TOPLU TAŞIMA", "text": "Her altıncı belge otuz kişiyi aynı paltoya sokar. Üç kat öder.", "cost": 65, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 24, "kind": "u", "need": 10, "bad": "Kolları paltoda kalır."},
	{"id": "zimmet", "name": "ZİMMETLİ EL", "text": "Boşta kalan bir el sıradakine kendi takılır.", "cost": 120, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 18, "kind": "u", "need": 22, "bad": "Altına denk gelirse altını alır."},
	{"id": "kumbara", "name": "AÇ KUMBARA", "text": "Taşan her üç parçadan altın bir yolcu basar.", "cost": 190, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 19, "kind": "u", "need": 36, "bad": "Her üç baskıda bir tepsiden de yer."},
	{"id": "ters", "name": "TERS KÂĞIT", "text": "Dördüncü belgede gözle bacağı değiştirir, çift öder.", "cost": 280, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 21, "kind": "u", "need": 49, "bad": "Karar asılı olsa da elle basılır."},
	{"id": "yut", "name": "BAVUL BAVULU YER", "text": "Dolu bavulu yeniden paketlersen üç kat prim alırsın.", "cost": 400, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 26, "kind": "u", "need": 64, "bad": "Tepsideki bir parçayı da götürür."},
	{"id": "robot", "name": "KAŞEYE AYAK ÇIKTI", "text": "Her beş saniyede bir kendi yürür ve basar.", "cost": 560, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "beyan_kase", "frame": 25, "kind": "u", "need": 83, "bad": "Seçili kaşenin ters rengini kullanır."},
]
const RULES := {
	"yuvarla":  {"name": "TOPUK TOPU", "text": "Kopan ayak yuvarlanıp diğer yolcuya takılır."},
	"buyume":  {"name": "BEKLEME HARCI", "text": "Bekledikçe şişer ve iki kata kadar öder."},
	"tekrar":  {"name": "SİLİK SURET", "text": "Üç karardan birini bir saniye sonra hayaleti de öder."},
	"bulasma":  {"name": "YALAN SALGINI", "text": "Beyandaki kusur sıradakine bulaşır. Emsal de işler."},
	"kavga":  {"name": "KOL GÜREŞİ", "text": "Kolu çok olan yarım harç daha alır. Kaybederse bir kol bırakır."},
	"miknatis":  {"name": "CEZBEDİCİ", "text": "Tepsiden bir parça kendiliğinden üstüne atlar."},
	"yercekimsiz":  {"name": "UÇAN UZUV", "text": "Parçalar havada gezer. Takarsan iki parça primi alırsın."},
}
const BAKI := {
	"istif":  {"name": "CEPLİ YELEK", "text": "Tepsiye üç göz daha ekler.", "need": "raf"},
	"hinc":  {"name": "İTİRAZ", "text": "Taşan parça bir sonraki harcı ikiye katlar.", "need": "vergi"},
	"uyku":  {"name": "UYUR MEMUR", "text": "Üç saniye bekleyince otomatik onay verir.", "need": "yay"},
	"kibir":  {"name": "ŞATAFAT", "text": "Beş onayda bir sıraya altın yolcu girer.", "need": "bozuk"},
	"obur":  {"name": "AYAKÜSTÜ", "text": "Tepsiden bir parça yiyince bavulu iki kat değerlenir.", "need": "astar"},
}
const COMBOS: Array[Dictionary] = [
	{"id": "cepli", "a": "raf", "b": "astar", "name": "YAN CEP", "text": "Bavulu bırakınca tepsiye bir göz gelir."},
	{"id": "ikiz", "a": "bant", "b": "mercek", "name": "İKİZ GÖZ", "text": "Elle takılan göz çift çıkar."},
	{"id": "seri", "a": "yay", "b": "raptiye", "name": "HAZIR İMZA", "text": "Emsal otomatik baskıda çift ödeme alır."},
	{"id": "bilet", "a": "palto", "b": "vergi", "name": "TOPLU BİLET", "text": "Kalabalığın arkasındaki yolcu altına dönüşür."},
	{"id": "tas", "a": "kumbara", "b": "bozuk", "name": "PARA ÜSTÜ", "text": "Kumbara her dolduğunda ayrıca harç çıkar."},
	{"id": "kacak", "a": "ters", "b": "yut", "name": "KAÇAK GEÇİŞ", "text": "Ters belgenin yanında bedava bavul gelir."},
]
const EVENTS: Array[Dictionary] = [
	{"id": "palto", "name": "OTUZ KİŞİ", "text": "Her palto bir otobüs.", "time": 12, "tint": "ff9a3c"},
	{"id": "altin", "name": "ALTIN KUYRUK", "text": "Herkes altın kaplı.", "time": 12, "tint": "ffc93a"},
	{"id": "goz", "name": "GÖZ SURATI", "text": "Gözler tepsiye yağıyor.", "time": 12, "tint": "6fd6ff"},
	{"id": "kol", "name": "ALKIŞ TUFANI", "text": "Herkes sekiz kollu.", "time": 12, "tint": "62d67a"},
	{"id": "yay", "name": "ZIP ZIP", "text": "Ayaklar yaylandı.", "time": 12, "tint": "ff8fd0"},
	{"id": "bag", "name": "BAGAJ GÜNÜ", "text": "Her yolcunun bavulu var.", "time": 12, "tint": "ff6a5a"},
	{"id": "pullar", "name": "PUL YAĞMURU", "text": "Her kaşe iki kez büyür.", "time": 12, "tint": "dfe8ee"},
	{"id": "makas", "name": "KIRPIK BELGE", "text": "Bir parçayı iki kez tak.", "time": 12, "tint": "9a8cff"},
	{"id": "mufettis", "name": "MÜFETTİŞ EMSALİ", "text": "İstenen parçayı yolcuya tak, emsal iki kat hızlı bassın.", "time": 14, "tint": "62d67a"},
]
const DEMOS: Array[Dictionary] = [
	{"id": "emsal", "name": "EMSAL VE SEKİZ KOL"},
	{"id": "evrim", "name": "DÖRT EVRİM"},
	{"id": "bavul", "name": "BAVULDA OTUZ KİŞİ"},
	{"id": "son0", "name": "SON KAŞE / TOPLU GEÇİŞ"},
	{"id": "son1", "name": "SON KAŞE / BÜYÜK İADE"},
	{"id": "son2", "name": "SON KAŞE / KAYIP VALİZ"},
]

## Bütün onay kazancının çarpanı (tempo: 10-20 saniyede bir geliştirme).
const PAY := 0.07
const TARGET := Vector2(189, 143)
const PAPER := Rect2(296, 55, 148, 202)
const WALL := Rect2(456, 230, 170, 49)
const PERSON := Rect2(73, 62, 212, 159)
const WAITING := Rect2(457, 122, 175, 87)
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
var ink := 0
var label := ""
var result := -1
var label_time := 0.0
var _event: Dictionary = {}
var left := 0.0
var wait := 14.0
## Müfettişin istediği parça (0 kol, 1 göz, 2 ayak); takılınca olay bitene kadar emsal onundur. Kaşe takımına dokunmaz.
var ask := -1
var approved := false
var building := false
var pocket := 0.0
var pocketed := false
var _ticket := 0
var _played := false
var _lost := false
var _bank := 0
var _robot := 5.0
var _haunts: Array[Dictionary] = []
var _auto_part := false
var _bot_age := 0.0
var _bot_drag := 0.0
var _bot_placed := false
var _bot_time := 1.6
var _slide := 0.0
var _intro := true


func begin() -> void:
	_intro = game.progress.feat(id) < 1
	kase_load(game.progress.kase)
	for i in 3:
		line.append(_make())
	guest = line[0]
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
	var want := [randi_range(1, 3), randi_range(1, 3), randi_range(1, 3)]
	var body := want.duplicate()
	var t := randi_range(0, 2)
	body[t] = mini(6, int(want[t]) + randi_range(1, 3)) if randf() < 0.7 else 0
	if i == 0 and _intro:
		body = [8, 2, 2]
		want = [2, 2, 2]
	return {"body": body, "want": want, "face": i % 8, "tag": i + 1, "gold": i > 2 and randf() < minf(0.22, 0.06 * luck()),
		"crowd": i > 0 and i % 11 == 0, "bag": [], "mood": -1, "parts": 0, "flip": false, "case": false,
		"gift": 0, "tip": 1.0, "boost": false, "pending": -1}


func fault(g: Dictionary) -> int:
	if g.crowd:
		return 6
	for j in 3:
		if g.body[j] != g.want[j]:
			return j * 2 + (1 if g.body[j] > g.want[j] else 0)
	return -1


func _enter() -> void:
	line.pop_front()
	line.append(_make())
	guest = line[0]
	age = 0.0
	_bot_age = 0.0
	_bot_placed = false
	_bot_time = randf_range(1.05, 1.65)
	_auto_part = false
	_slide = 0.24
	_apply_event()
	if has_up("palto") and (served + 1) % 6 == 0:
		guest.crowd = true
	if has_up("ters") and (served + 1) % 4 == 0:
		var eyes: int = guest.want[1]
		guest.want[1] = guest.want[2]
		guest.want[2] = eyes
		guest.flip = true
		if combo("kacak"):
			guest.bag = [1, 2, 1]
	if fault(guest) == -1:
		guest.body[0] = 8 if guest.want[0] < 8 else 1
	if guest.gift > 0:
		kit.under = 0
		_attach(0, false)
	# Kuyrukta takılan parça kendi belgesinin altına iz bırakır.
	if guest.pending >= 0:
		kit.under = guest.pending


func _start_event(row: Dictionary) -> void:
	_intro = false
	_event = row
	left = float(row.time)
	wait = randf_range(21.0, 25.0) * rush()
	_played = false
	ask = -1
	approved = false
	if delay <= 0.0:
		_apply_event()
	if not quiet:
		play("duduk", 1.2, 200, -7.0)


func _is(key: String) -> bool:
	return _event.get("id", "") == key


func _apply_event() -> void:
	match _event.get("id", ""):
		"palto": guest.crowd = true
		"altin": guest.gold = true
		"goz": guest.body[1] = 6 if guest.want[1] != 6 else 5
		"kol": guest.body[0] = 8
		"yay": guest.body[2] = 6 if guest.want[2] != 6 else 5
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
		wait -= delta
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


func _shed(kind: int, count := 1) -> void:
	var cap := 6 + lv("raf") + (3 if baki("istif") else 0)
	for j in count:
		if tray.size() >= cap:
			tray.pop_front()
			_overflow()
		tray.append({"kind": kind, "t": 0.0, "seed": randf() * TAU, "start": TARGET + Vector2(randf_range(-36, 36), randf_range(-20, 22))})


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


func _attach(kind: int, hand: bool, seat := 0) -> void:
	var person := line[seat]
	var n := 2 if hand and ((_is("makas") or wild()) or (kind == 1 and combo("ikiz"))) else 1
	person.body[kind] = mini(8 if kind == 0 else 6, person.body[kind] + n)
	person.parts += n
	person.mood = kind
	# Kol tutar, göz bir fazlasını ister, ayak ise sıradaki belgeye sıçrar.
	match kind:
		0: person.want[0] = mini(6, person.want[0] + 1)
		1: person.want[1] = mini(6, person.body[1] + 1)
		2:
			person.want[2] = 1
			if seat < 2:
				line[seat + 1].want[2] = 4
	if fault(person) < 0:
		person.want[(kind + 1) % 3] = 1 if person.body[(kind + 1) % 3] != 1 else 2
	if hand:
		if _is("mufettis") and kind == ask and not approved:
			approved = true
			if not quiet:
				fx.word(screen_at(WALL.get_center() - Vector2(0, 34)), "MÜFETTİŞ ONAYLADI", RetroUI.ACCENT_AMBER, 11)
				play("yuzde", 1.3, 80)
		if seat == 0:
			kit.under = kind
		else:
			person.pending = kind
		job("tak")
		if not quiet:
			play("pit", 1.0 + kind * 0.2)
			fx.ring(screen_at(TARGET if seat == 0 else queue_at(seat)), HUES[kind])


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
	return true


func _put(at: Vector2) -> void:
	if not building and delay <= 0.0 and (PERSON.has_point(at) or PAPER.has_point(at)):
		_attach(held.kind, true)
	elif not building and WAITING.has_point(at):
		_attach(held.kind, true, 1 if at.x < WAITING.get_center().x else 2)
	else:
		tray.append(held)
	held = {}


func queue_at(seat: int) -> Vector2:
	return Vector2(500 + (seat - 1)*88 + _slide*80, 168)

func _carry(target: Dictionary, parts: Array) -> void:
	if target.bag.is_empty():
		target.bag = parts.duplicate()
	else:
		for j in 3:
			target.bag[j] = mini(8, target.bag[j] + parts[j])
	for j in 3:
		target.want[j] = mini(6, target.want[j] + parts[j])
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
		0: next.want = guest.want.duplicate()
		1: mult += 0.12 * tray.size()
		2: next.gift = 1
		3:
			next.gold = true
			line[2].gold = true
		4: _shed(1, 3)
		5:
			next.tip *= 2.0
			line[2].tip *= 2.0
	if last >= 0:
		job("son")
		mult += 2.0
		match last:
			0:
				next.crowd = true
				_carry(next, line[2].want)
				line[2] = _make()
			1:
				for j in 3:
					_shed(j, 2)
			2:
				_carry(next, [6, 6, 6])
				next.crowd = true
	return mult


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
	var tutorial := _first()
	var next := line[1]
	var defect := fault(guest)
	ink = color
	var mark := kit.imprint(self, ink)
	if _is("pullar"):
		kit.xp[ink] = mini(16, kit.xp[ink] + 1)
		kit.mature(self)
	_keep()
	var amount := 2.5 + kit.rank(ink) * 0.5
	var removed := 0
	for j in 3:
		var extra: int = maxi(0, guest.body[j] - guest.want[j])
		removed += extra
		if j == 1:
			amount += extra * up("mercek")
		if j == 2 and extra > 0 and rule("yuvarla"):
			next.body[2] = mini(6, next.body[2] + 1)
			next.tip += 0.4
			extra -= 1
		if not (guest.crowd and has_up("palto") and j == 0):
			_shed(j, extra)
	if removed > 0:
		job("sok", removed)
	if rule("kavga"):
		if guest.body[0] >= next.body[0]:
			amount *= 1.5
		else:
			_shed(0)
	if rule("bulasma") and defect >= 0:
		if defect == 6:
			next.crowd = true
		else:
			var j := floori(defect / 2.0)
			next.body[j] = guest.body[j]
			next.want[j] = guest.want[j]
	if guest.crowd:
		amount *= 3.0 if has_up("palto") else 1.6
		note("kalabalik")
		if combo("bilet"):
			next.gold = true
	if guest.gold:
		amount *= 1.5 + up("bozuk")
	if guest.flip:
		amount *= 2.0
	if not guest.bag.is_empty():
		job("bavul")
		amount *= 1.35 + up("astar")
		if combo("cepli"):
			_shed(1)
		if baki("obur") and not tray.is_empty():
			tray.pop_back()
			amount *= 2
	if guest.parts > 0:
		amount += float(guest.parts) * (1.0 + up("bant")) * (2.0 if rule("yercekimsiz") else 1.0)
		match guest.mood:
			0: _shed(0)
			1: next.body[1] = mini(6, next.body[1] + 1)
			2:
				next.boost = true
				next.want[2] = 4
	if rule("buyume"):
		amount *= 1.0 + minf(1.0, age * 0.24)
	if auto:
		job("emsal")
		if combo("seri"):
			amount *= 2.0
	if _lost and baki("hinc"):
		amount *= 2.0
	_lost = false
	served += 1
	match ink:
		0:
			# İlk altı kolun tamamı tepside kalsın.
			if not tutorial:
				_shed(0)
			if kit.evolved[0]:
				next.gift = 1
		1:
			next.body[1] = mini(6, next.body[1] + 1)
			if kit.evolved[1]:
				next.want[1] = mini(6, next.want[1] + 1)
		2:
			amount += removed * 0.8 + 0.5
			if kit.evolved[2] and served % 3 == 0:
				next.gold = true
		3:
			guest.case = true
			note("canta")
			_carry(next, guest.want)
			if kit.evolved[3]:
				_carry(next, [0, 0, 2])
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
	if not _event.is_empty() and not _played:
		_played = true
		job("olay")
	guest.body = guest.want.duplicate()
	guest.crowd = false
	result = 24 + mark.last if mark.last >= 0 else (18 + mark.mix if mark.mix >= 0 else (4 + mark.pair if mark.pair >= 0 else ink))
	label = ("EMSAL • " if auto else "") + str(Kase.DEX[result - 4].name if result >= 4 else "ŞRAK!")
	label_time = 1.1
	amount *= PAY * minf(5, guest.tip) * (1 + up("vergi")) * sqrt(strength())
	pay(screen_at(TARGET + Vector2(55, -38)), amount, mark.last >= 0)
	if rule("tekrar") and served % 3 == 0:
		_haunts.append({"left": 1.0, "amount": amount})
	score("beyan")
	feat()
	job("damga")
	duration = 0.76 / ((1.0 + up("yay")) * swift()) if not wild() else 0.38
	duration = maxf(duration, 0.36)
	delay = duration
	if not quiet:
		play("el_vur", 0.83 + ink * 0.1, 35, 4.0)
		play("karisim" if mark.mix >= 0 else "cit", 1.1, 80, -4.0)
		jolt(3.0 if mark.last >= 0 else 1.7, 0.11)
		fx.burst(screen_at(TARGET), HUES[ink], 18, 123)
		fx.ring(screen_at(PAPER.get_center()), HUES[ink], 65)


func screen_at(point: Vector2) -> Vector2:
	return Vector2(320, 191) + (point - Vector2(320, 191)) * (1.0 - 0.24 * pocket)


func cursor() -> Vector2:
	return Vector2(320, 191) + (pad.aim - Vector2(320, 191)) / (1.0 - 0.24 * pocket)


func slot(i: int) -> Rect2:
	var n := 1 if _first() else 4
	var w := 616.0 / n
	return Rect2(15 + i * w, 291, w - 6, 46)


func _first() -> bool:
	return served == 0 and kit.under < 0 and _intro


func _controls() -> void:
	var at := cursor()
	if not held.is_empty():
		if not pad.fire:
			_put(at)
		return
	var count := 1 if _first() else 4
	if pad.digit >= 1 and pad.digit <= count:
		kit.selected = pad.digit - 1
	if pad.tap:
		for i in count:
			if slot(i).has_point(at):
				kit.selected = i
				if _first():
					_imprint(i)
				return
	if delay > 0:
		return
	if building:
		if pad.tap or pad.hop or pad.alt:
			_imprint(kit.selected)
		return
	if pad.tap and WALL.has_point(at):
		if kit.wall >= 0:
			kit.wall = -1
			_keep()
		else:
			kit.wall = fault(guest)
			kit.order = kit.selected
			_imprint(kit.selected)
		return
	if pad.alt:
		kit.wall = fault(guest)
		kit.order = kit.selected
		_imprint(kit.selected)
		return
	if pad.tap and _pick(at):
		return
	if pad.hop or (pad.tap and (PAPER.has_point(at) or PERSON.has_point(at))):
		_imprint(kit.selected)


func _assist() -> void:
	if not _auto_part and age > 0.64 and not tray.is_empty() and (rule("miknatis") or has_up("zimmet")):
		for i in tray.size():
			if rule("miknatis") or tray[i].kind == 0:
				if has_up("zimmet") and tray[i].kind == 0:
					guest.gold = false
				_attach(tray.pop_at(i).kind, false)
				_auto_part = true
				break
	# Onaylı müfettiş, asılı kararın tutmadığı yolcuyu da seçili kaşeyle basar.
	var own := kit.wall >= 0 and fault(guest) == kit.wall
	if (own or emsal_pace() > 1.0) and not guest.flip and age > 1.06 / ((1.0 + up("raptiye")) * emsal_pace()):
		_imprint(kit.order if own else kit.selected, true)
	elif baki("uyku") and age > 3.0 and not guest.flip:
		_imprint(kit.selected)
	elif has_up("robot") and _robot <= 0 and not guest.flip:
		_robot = 5.0
		_imprint(3 - kit.selected)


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
	if delay > 0:
		delay -= delta
		if delay <= 0:
			_enter()
	else:
		age += delta
		_robot -= delta
	_controls()
	if building and quiet:
		_imprint(kit.selected)
	if delay <= 0 and held.is_empty() and not building:
		_assist()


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
	line[1].crowd = n % 2 == 0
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
		guest.crowd = true
		kit.selected = 3
		_carry(guest, [2, 2, 2])
	elif key in ["son0", "son1", "son2"]:
		var n := int(key.right(1))
		kit.glue.fill(2)
		kit.ready.fill(false)
		kit.ready[5 - n] = true
		kit.under = 0
		kit.selected = n + 1


func bot(delta: float) -> void:
	pad.clear()
	if delay > 0.0:
		return
	_bot_age += delta
	if building:
		pad.aim = screen_at(PAPER.get_center())
		pad.tap = true
		return
	if not held.is_empty():
		_bot_drag += delta
		pad.fire = _bot_drag < 0.28
		pad.aim = screen_at(Vector2(123, 251).lerp(TARGET, minf(1.0, _bot_drag / 0.28)))
		return
	if not _bot_placed and _bot_age > 0.57 and served % 3 == 1 and not tray.is_empty():
		pad.aim = screen_at(part_at(tray.size() - 1))
		pad.fire = true
		pad.tap = true
		_bot_placed = true
		_bot_drag = 0.0
		return
	# Karışımları sırayla dener, her zaman en kârlısını seçmez.
	const ORDER := [0, 1, 2, 3, 1, 0, 3, 2, 0, 2, 1, 3, 3, 0, 0, 1, 1, 2, 2, 3]
	pad.digit = ORDER[served % ORDER.size()] + 1
	pad.aim = screen_at(PAPER.get_center())
	if _bot_age >= _bot_time:
		pad.alt = served > 1 and (kit.wall < 0 or served % 17 == 0)
		pad.tap = not pad.alt


func _draw() -> void:
	if not quiet and not line.is_empty():
		art.draw(self)

