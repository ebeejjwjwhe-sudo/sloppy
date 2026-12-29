extends W3Kat
## HECE HACZİ. Aynı eğriyi hem çizim hem temas kullanır.
const Agiz := preload("res://scripts/w3/kat/w3_hece_agiz.gd")
const Cizim := preload("res://scripts/w3/kat/w3_hece_cizim.gd")
const Manset := preload("res://scripts/w3/kat/w3_hece_manset.gd")
const NAME := "HECE HACZİ"
const ICON := ["hece_rozet", 0, 1.0, 1]
const HOW: Array[String] = [
	"Avı göster. Basılı tut, KOL uzasın. Değince bırak!",
	"Kelime taşıyan avları kap. Üçü tamamlanınca haber gerçek olur.",
	"1-4 ya da sağ tıkla seç. Nefesin kalırsa iki söz birleşir.",
	"İki Sv.2 kaynaşır. Kalan ikisini de söyle, SON SÖZ gelsin!",
]
const COUNT := "Yakalanan av"
const SHOW := {
	"verb": "KELİMEYLE AV YAKALA", "pay": "Yakaladığın her av para verir. Altın olan iki kat.",
	"steps": [["fare", "Avı göster"], ["tut", "Basılı tut, KOL uzasın"], ["birak", "Ava değince bırak"]],
	"time": 8.0, "warm": 5, "goal": "5 av yakala",
}
const JOBS: Array[Dictionary] = [
	{"id": "vur", "text": "5 kez TAM vuruşta bırak", "need": 5, "did": "Tam vuruş", "how": [["tut", "Kelimeyi ava uzat"], ["birak", "Halka YEŞİL olunca bırak"]]},
	{"id": "haber", "text": "2 haberi tamamla", "need": 2, "did": "Yazılan haber", "how": [["bak", "Sırtında kelime olan avlar var"], ["birak", "Üç ayrı rengi de yakala"]]},
	{"id": "kay", "text": "BURUN'dan 12 av kaydır", "need": 12, "did": "Kayan av", "how": [["rakam", "[2] BURUN'u seç"], ["birak", "Avların üstüne köprü kur"]]},
	{"id": "dil", "text": "10 avı DİL'e yapıştır", "need": 10, "did": "Yapışan av", "how": [["rakam", "[3] DİL'i seç"], ["tut", "Yolda değdiği yapışır"], ["birak", "Hepsini çek"]]},
	{"id": "bir", "text": "8 kez iki kelime birleştir", "need": 8, "did": "Birleşen kelime", "how": [["birak", "Nefesin varken bırak"], ["rakam", "Hemen başka kelime seç"], ["tut", "İkisi birleşir"]]},
	{"id": "son", "text": "1 SON SÖZ söyle", "need": 1, "sec": 90, "did": "Son söz", "how": [["bak", "Sv.2 iki kelimeyi birleştir"], ["bak", "Kalan ikisini de birleştir"], ["birak", "Dördü birden çıkar"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]
const WILD := {"name": "ALTYAZI FIRLADI", "text": "Dilin üstündeki kelimeleri tut, uzat, bırak!"}
const PEEK := {"sheet": "hece_av", "frame": 20, "frames": 4, "line": "Altyazıydım. Ayaklandım."}
const RECIPES := Agiz.RECIPES
const DEMOS := Agiz.DEMOS
const DEX := Agiz.DEX + Manset.DEX + [
	{"id": "altin", "name": "YALDIZLI KONUK", "text": "Her lafı para.", "sheet": "hece_av", "frame": 0, "rare": 1},
	{"id": "uzun", "name": "KAÇAK ALTYAZI", "text": "Spikerin dilinden düştü.", "sheet": "hece_av", "frame": 20, "rare": 4},
]
const BOARD: Array[Dictionary] = [
	{"id": "avuc", "name": "GENİŞ AVUÇ", "text": "El daha geniş kapar.", "cost": 7, "grow": 1.64, "most": 5, "value": 3, "unit": "+", "sheet": "hece_alet", "frame": 0},
	{"id": "kemer", "name": "KEMER", "text": "Köprünün ömrü uzar.", "cost": 9, "grow": 1.64, "most": 5, "value": 0.55, "unit": "sn", "sheet": "hece_alet", "frame": 1, "base": 4},
	{"id": "sakiz", "name": "SAKIZ", "text": "Dilin yapışkan şeridi genişler.", "cost": 10, "grow": 1.64, "most": 5, "value": 2, "unit": "+", "sheet": "hece_alet", "frame": 2},
	{"id": "dis", "name": "KÖPEK DİŞİ", "text": "Çene daha geniş açılır.", "cost": 12, "grow": 1.64, "most": 6, "value": 3, "unit": "+", "sheet": "hece_alet", "frame": 3},
	{"id": "soluk", "name": "İKİNCİ CİĞER", "text": "Nefes daha hızlı dolar.", "cost": 15, "grow": 1.64, "most": 6, "value": 0.12, "unit": "x", "sheet": "hece_alet", "frame": 4},
	{"id": "ara", "name": "VİRGÜL", "text": "Yarım söz daha uzun kalır.", "cost": 18, "grow": 1.64, "most": 5, "value": 0.4, "unit": "sn", "sheet": "hece_alet", "frame": 5, "base": 2.8},
	{"id": "prim", "name": "REKLAM PAYI", "text": "Her av daha çok öder.", "cost": 21, "grow": 1.64, "most": 8, "value": 0.16, "unit": "x", "sheet": "hece_alet", "frame": 6},
	{"id": "ritim", "name": "ALKIŞ", "text": "Tam vuruşun primi artar.", "cost": 24, "grow": 1.64, "most": 5, "value": 0.21, "unit": "x", "sheet": "hece_alet", "frame": 7},
	{"id": "balon", "name": "HELYUM", "text": "Her dört avdan biri şişer. İki kat öder.", "cost": 55, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "hece_alet", "frame": 8, "kind": "u", "need": 12, "bad": "Şişenler yukarı kaçar."},
	{"id": "hap", "name": "HIÇKIRIK", "text": "Her beşinci bırakışta bir av daha yut.", "cost": 96, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "hece_alet", "frame": 9, "kind": "u", "need": 24, "bad": "Bir yudum nefes gider."},
	{"id": "ray", "name": "ÇİFTE KEMER", "text": "Her burun bir alt köprü daha kurar.", "cost": 135, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "hece_alet", "frame": 10, "kind": "u", "need": 42, "bad": "Köprü daha erken düşer."},
	{"id": "ac", "name": "AÇ MİKROFON", "text": "Dört saniyede bir en soldaki avı çalar.", "cost": 210, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "hece_alet", "frame": 11, "kind": "u", "need": 62, "bad": "Yarım ücret öder."},
	{"id": "cift", "name": "İKİNCİ KANAL", "text": "Birleşik söz fazladan bir av çağırır.", "cost": 300, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "hece_alet", "frame": 12, "kind": "u", "need": 86, "bad": "Yeni av hızlı yürür."},
	{"id": "reji", "name": "REJİ UYUDU", "text": "Her üç avlı söze altın konuk gelir.", "cost": 440, "grow": 1, "most": 1, "value": 1, "unit": "+", "sheet": "hece_alet", "frame": 13, "kind": "u", "need": 110, "bad": "Üç saniye sonra kaçar."},
]

const RULES := {
	"yuvarla": {"name": "YUT YUVARLA", "text": "Av yuvarlanıp yolundaki ilk avı da alır."},
	"buyume": {"name": "PUNTO", "text": "Bekleyen av büyür, daha çok öder."},
	"tekrar": {"name": "TEKRAR YAYINI", "text": "Söz bir saniye sonra aynı yerde tekrar kapanır."},
	"bulasma": {"name": "ESNEME", "text": "Komşularına altın bulaşır."},
	"kavga": {"name": "SÖZ DÜELLOSU", "text": "Çarpışan payı kapar. Kaçarsa ufak bir pay da senden alır."},
	"miknatis": {"name": "DİKKAT ÇEK", "text": "Avlar uzayan kelimeye yaklaşır."},
	"yercekimsiz": {"name": "HAVADAN SUDAN", "text": "Avlar havada süzülür, daha çok öder."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "don", "a": "avuc", "b": "soluk", "name": "GERİ SAR", "text": "Elle yakalayınca nefes kazan."},
	{"id": "pist", "a": "kemer", "b": "sakiz", "name": "BUZ PİSTİ", "text": "Köprüden kayan yerde kalır. Sonraki söz toplar."},
	{"id": "zil", "a": "dis", "b": "ritim", "name": "ÇENE ZİLİ", "text": "Tam vuruşta çene bir av daha kapar."},
	{"id": "konuk", "a": "balon", "b": "prim", "name": "KONUK SANATÇI", "text": "Şişen av altın olur."},
	{"id": "dur", "a": "ara", "b": "ac", "name": "SESSİZLİK", "text": "Mikrofon avlanınca yarım söz tazelenir."},
	{"id": "sahne", "a": "cift", "b": "reji", "name": "SAHNE SENİN", "text": "İkinci kanalın avı altın doğar."},
]

const BAKI := {
	"istif": {"need": "ara", "name": "CEP SÖZLÜĞÜ", "text": "Yarım söz 1,5 sn daha kalır."},
	"hinc": {"need": "avuc", "name": "GICIK", "text": "Boşa kapanan el sıradaki avı altına çevirir."},
	"uyku": {"need": "soluk", "name": "HORULTU", "text": "İki saniye dinlenince bir avı kendine çek."},
	"kibir": {"need": "prim", "name": "MANŞET", "text": "Her altıncı konuk altın gelir."},
	"obur": {"need": "dis", "name": "DOLU AĞIZ", "text": "Çene kapanınca bir komşu daha yutar."},
}
const EVENTS: Array[Dictionary] = [
	{"id": "altin", "name": "ALTIN SAAT", "text": "Yeni konuklar altın kaplı.", "time": 12, "tint": "ffc93a"},
	{"id": "agir", "name": "AĞIR ÇEKİM", "text": "Avlar ağır aksak yürüyor.", "time": 12, "tint": "6fd6ff"},
	{"id": "soluk", "name": "DİPSİZ NEFES", "text": "İstediğin kadar uzat!", "time": 12, "tint": "62d67a"},
	{"id": "koro", "name": "KORO", "text": "Sürü iki kat kalabalık.", "time": 12, "tint": "ff8fd0"},
	{"id": "balon", "name": "UÇAN YAZI", "text": "Avlar havalanıyor.", "time": 12, "tint": "9a8cff"},
	{"id": "mola", "name": "REKLAM ARASI", "text": "Her bırakış tam vuruş.", "time": 12, "tint": "ffc93a"},
	{"id": "yanki", "name": "YANKI", "text": "Her söz yankısını da toplar.", "time": 12, "tint": "dfe8ee"},
	{"id": "dev", "name": "BÜYÜK PUNTO", "text": "Avlar kocaman oldu!", "time": 12, "tint": "ff6a5a"},
	{"id": "tekrar", "name": "TEKRAR HATTI", "text": "Yarım söz seni bekler, nefes yavaş biter. Birleştir!", "time": 12, "tint": "6fd6ff"},
]

const PAY := 0.6
const ROOT := Vector2(101, 188)
const PERIOD := 0.86
const SNAP := 0.22
var agiz := Agiz.new()
var art := Cizim.new()
var manset := Manset.new()
var herd: Array[Dictionary] = []
var rails: Array[Dictionary] = []
var waves: Array[Dictionary] = []
var caught: Array[Dictionary] = []
var act: Dictionary = {}
var tip := ROOT
var goal := ROOT
var air := 1.0
var held := 0.0
var snap := 0.0
var stretch := 0.0
var holding := false
var first := true
var label := ""
var label_left := 0.0
var _event: Dictionary = {}
var left := 0.0
var wait := 31.0
var _serial := 0
var _said := 0
var _rail_id := 0
var _mic := 4.0
var _rest := 0.0
var _anger := false
var _demo := false
var _bot_wait := 0.86
var _bot_target: Dictionary = {}
var _bot_hold := 0.0
var _bot_aim := Vector2.ZERO
var flood := 0.0
var subtitles: Array[Dictionary] = []


func begin() -> void:
	manset.k = self
	agiz_load(game.progress.agiz)
	first = game.progress.feat(id) < 1
	for i in 6:
		_spawn(Vector2(285 + i * 62, [181, 254, 112, 205, 150, 258][i]))
	if not quiet:
		art.prepare()


func finish() -> void:
	game.progress.agiz = agiz_state()


func agiz_state() -> Dictionary:
	return agiz.pack()


func agiz_load(data: Variant) -> void:
	agiz = Agiz.new()
	if not agiz.unpack(data):
		agiz = Agiz.new()


func event(key: String) -> bool:
	return _event.get("id", "") == key


func _start_event(row: Dictionary) -> void:
	_event = row
	left = row.time
	shout(row.name)
	if row.id == "altin":
		for h in herd:
			h.gold = true


## Zincirde kelimeler işiyle açılır: önce KOL, BURUN'un işi gelince BURUN.
func asked(name_id: String) -> void:
	match name_id:
		"haber":
			manset.wait = 0.0
		"kay":
			agiz.unlock(self, 2)
		"dil":
			agiz.unlock(self, 3)
		"bir", "son":
			agiz.unlock(self, 4)


func _events(delta: float) -> void:
	if wild():
		return
	if left > 0.0:
		left -= delta
		if left <= 0.0:
			_event = {}
			wait = randf_range(15.0, 22.0) * rush()
	else:
		wait -= delta * event_pace()
		if wait <= 0.0:
			var key := fresh(EVENTS.map(func(row: Dictionary) -> String: return row.id).filter(func(what: String) -> bool: return what != "tekrar" or agiz.open_count() > 1))
			for row in EVENTS:
				if row.id == key:
					_start_event(row)
					break


func _spawn(at: Vector2, gold := false, fast := false, guest := false) -> void:
	if herd.size() >= 25:
		return
	_serial += 1
	var balloon := has_up("balon") and _serial % 4 == 0
	var rich := gold or event("altin") or (balloon and combo("konuk")) or (baki("kibir") and _serial % 6 == 0)
	var speed := randf_range(21.0, 47.0) * (1.8 if fast else 1.0)
	herd.append({"at": at, "base": at.y, "n": _serial, "speed": speed, "t": 0.0, "size": 1.0,
		"gold": rich or (_serial > 6 and randf() < 0.065 * luck()), "balloon": balloon, "guest": guest,
		"rail": -1, "slid": false, "glue": false, "stuck": false, "marked": false, "duel": 0, "worth": 1.0, "news": {}, "line": -1, "pull": false})


func _refill() -> void:
	var count := (6 if agiz.age < 30.0 else 9) * (2 if event("koro") or wild() else 1)
	while herd.size() < count:
		_spawn(Vector2(randf_range(455, 617), randf_range(108, 264)))


func beat() -> bool:
	return event("mola") or absf(phase()) < 0.13


func phase() -> float:
	return fposmod(clock + PERIOD * 0.5, PERIOD) - PERIOD * 0.5


func has_word(n: int) -> bool:
	return act.get("a", -1) == n or act.get("b", -1) == n


func fork() -> bool:
	return not act.is_empty() and (act.a == act.b or (has_word(1) and has_up("ray")))


func bend(n: int) -> float:
	return 63.0 if n == 2 else -9.0 if n == 1 else 8.0 * sin(clock * 12.0) if n == 0 else -15.0


func point(end: Vector2, u: float, bow: float) -> Vector2:
	var at := ROOT.lerp(end, u)
	at.y = clampf(at.y + bow * 4.0 * u * (1.0 - u), 83, 274)
	return at


func branch(end: Vector2) -> Vector2:
	return end + Vector2(0, -58 if end.y > 157 else 58)


func radius() -> float:
	var size := 23.0 + up("avuc") if has_word(0) else 19.0
	if has_word(3):
		size = 33.0 + 22.0 * stretch + up("dis") + (28.0 if agiz.evolved(self, 3) else 0.0)
	return size * clampf(reach(), 0.8, 1.5)


func _press() -> void:
	caught.clear()
	snap = 0.0
	holding = true
	held = 0.0
	stretch = 0.0
	act = agiz.plan(agiz.half, agiz.selected)
	agiz.half = -1
	tip = ROOT
	_demo = false
	if not quiet:
		play("tavan_cek", 1.1)


func _extend(delta: float) -> void:
	held += delta
	goal = pad.aim.clamp(Vector2(146, 93), Vector2(606, 261))
	if act.b == 2:
		goal.y = lerpf(goal.y, 268.0, 0.18)
	if not wild() and not event("soluk"):
		air = maxf(0.0, air - delta * (0.27 if event("tekrar") else 0.54))
	if air > 0.0 or held < 0.3:
		stretch = minf(1.0, stretch + delta * swift() * 485.0 / ROOT.distance_to(goal))
	tip = ROOT.lerp(goal, stretch)
	for h in herd:
		_contact(h)
	if act.mix == 1 or (has_word(2) and agiz.evolved(self, 2)):
		var sticky := herd.filter(func(h: Dictionary) -> bool: return h.stuck)
		for h in herd:
			for other: Dictionary in sticky:
				if h.at.distance_to(other.at) < (63.0 if act.mix == 1 else 42.0):
					h.stuck = true
					h.marked = true
					break


func _contact(h: Dictionary) -> void:
	var at: Vector2 = h.at
	var margin := 12.0 * float(h.size)
	var dist := tip.distance_to(at)
	if fork():
		dist = minf(dist, branch(tip).distance_to(at))
	h.marked = dist < radius() + margin
	if has_word(2):
		var u := clampf((at.x - ROOT.x) / maxf(1.0, tip.x - ROOT.x), 0.0, 1.0)
		var skin := point(tip, u, bend(2))
		var gap := at.distance_to(skin)
		if fork():
			var twin := point(branch(tip), u, bend(2))
			if at.distance_to(twin) < gap:
				skin = twin
				gap = at.distance_to(twin)
		if gap < 14.0 + margin + up("sakiz") + (21.0 if act.pair == 5 else 0.0) or (act.pair == 3 and h.rail >= 0):
			h.stuck = true
			h.at = skin if gap < 28 else h.at
		if act.pair == 1 and dist < 63 + margin:
			h.stuck = true
	if has_word(1):
		var u := clampf((at.x - ROOT.x) / maxf(1.0, tip.x - ROOT.x), 0.0, 1.0)
		var gap := point(tip, u, bend(1)).distance_to(at)
		if act.pair in [0, 4] and gap < (78.0 if act.mix == 4 else 34.0):
			h.marked = true
	if act.last in [0, 2] or (h.glue and h.rail < 0) or h.stuck:
		h.marked = true


func _bridge(end: Vector2) -> void:
	if end.x < 150:
		return
	var life := 4.0 + up("kemer") + (2.0 if agiz.evolved(self, 1) else 0.0)
	if has_up("ray"):
		life *= 0.74
	_rail_id += 1
	rails.append({"end": end, "time": life, "id": _rail_id,
		"wide": agiz.evolved(self, 1), "mix": act.get("mix", -1), "glue": combo("pist") or act.get("mix", -1) == 3})
	if rails.size() > 4:
		rails.pop_front()


func _release() -> void:
	holding = false
	_said += 1
	snap = SNAP
	var on_time := beat()
	var extra := 0
	if has_word(1):
		_bridge(tip)
		if fork():
			_bridge(branch(tip))
	if has_word(3) and (baki("obur") or (on_time and combo("zil"))):
		extra += 1
	if act.mix == 2:
		extra += 1
	if has_up("hap") and _said % 5 == 0:
		extra += 1
		air = maxf(0.0, air - 0.21)
	if act.last == 1:
		extra += 1
		air = 1.0
		for h in herd:
			h.gold = true
	for i in extra:
		var near := _nearest(tip)
		if not near.is_empty():
			near.marked = true
	var total := 0
	var price := 0.0
	var gold := false
	var where := tip
	var yaw := 1.0 + (0.35 + up("ritim") if on_time else 0.0)
	for i in range(herd.size() - 1, -1, -1):
		var h := herd[i]
		if not h.marked:
			continue
		if h.stuck:
			job("dil")
			if act.mix == 5:
				air = minf(1.0, air + 0.25)
		if not quiet:
			caught.append({"at": h.at, "frame": frame(h), "order": total})
		total += 1
		gold = gold or h.gold
		where = h.at
		price += _take(i)
	if total > 0:
		_reward(where, price * yaw, gold or on_time)
		first = false
		if on_time:
			job("vur")
		if has_word(0) and combo("don"):
			air = minf(1.0, air + 0.14)
		if has_up("reji") and total >= 3:
			_spawn(Vector2(550, 146), true, false, true)
		if act.pair >= 0 and has_up("cift"):
			_spawn(Vector2(600, 224), combo("sahne"), true)
		if wild():
			note("uzun", tip)
		if rule("yuvarla"):
			_wave(where, true, 0.0)
		if rule("tekrar") or event("yanki"):
			_wave(tip, false, 1.0)
		if not quiet:
			fx.ring(tip, RetroUI.ACCENT_AMBER, radius() + 12)
			fx.burst(tip, RetroUI.STICKER, 8)
			play("gol_ham" if has_word(3) else "avuc", 1.18 if on_time else 1.0)
			jolt(1.6 if total < 3 else 3.2)
	elif has_word(0) and baki("hinc"):
		_anger = true
	if act.last == 2:
		for i in 6:
			_spawn(Vector2(220 + i * 70, 112 + (i % 3) * 65))
	if wild() and total > 0:
		air = 1.0
	agiz.finish(self, act, total > 0, air > 0.0, where)
	if baki("istif"):
		agiz.left += 1.5
	if total > 0 and act.pair >= 0:
		job("bir")
	if total > 0 and act.last >= 0:
		job("son")
	game.progress.agiz = agiz_state()
	label = agiz.title(act.icon) if act.icon >= 4 else ("GAP!" if total > 0 else "KÖPRÜ" if has_word(1) else "")
	if total > 0 and on_time:
		label += "  TAM!"
	if total > 0 and act.icon < 4 and agiz.evolved(self, act.b):
		label = agiz.title(14 + act.b) + ("  TAM!" if on_time else "")
	label_left = 0.84


func _nearest(at: Vector2) -> Dictionary:
	var best := INF
	var result := {}
	for h in herd:
		var dist := at.distance_squared_to(h.at)
		if not h.marked and dist < best:
			result = h
			best = dist
	return result


func frame(h: Dictionary) -> int:
	var skin := 0 if h.gold else 1 + int(h.n) % 5
	return skin * 4 + int(float(h.t) * 9.0) % 4


func _take(i: int) -> float:
	var h := herd[i]
	herd.remove_at(i)
	manset.got(h.news, h.at)
	if _anger:
		h.gold = true
		_anger = false
	if rule("bulasma"):
		for other in herd:
			if other.at.distance_to(h.at) < 84.0:
				other.gold = true
	if h.gold:
		note("altin", h.at)
	score()
	feat()
	return float(h.worth) * float(h.size) * (1.85 if h.gold else 1.0) * (2.0 if h.balloon else 1.0) * (1.35 if rule("yercekimsiz") else 1.0)


func _reward(at: Vector2, value: float, big := false) -> void:
	pay(at, PAY * 0.21 * value * (1.0 + up("prim")) * strength(), big)


func _wave(at: Vector2, roll: bool, delay: float) -> void:
	waves.append({"at": Vector2(at.x, 261) if roll else at, "roll": roll, "time": delay, "dir": 1 if at.x < 360 else -1})


func _automate(delta: float) -> void:
	for i in range(waves.size() - 1, -1, -1):
		var w := waves[i]
		w.time -= delta
		if w.roll:
			w.at.x += delta * 255.0 * w.dir
		if w.time > 0:
			continue
		var h := _nearest(w.at)
		if not h.is_empty() and h.at.distance_to(w.at) < (48 if w.roll else 72):
			_reward(h.at, _take(herd.find(h)))
			waves.remove_at(i)
		elif not w.roll or w.at.x < 120 or w.at.x > 635:
			waves.remove_at(i)
	if has_up("ac"):
		_mic -= delta
		if _mic <= 0.0 and not herd.is_empty():
			_mic = 4.0
			var j := 0
			for i in herd.size():
				if herd[i].at.x < herd[j].at.x:
					j = i
			var at: Vector2 = herd[j].at
			_reward(at, _take(j) * 0.5)
			if combo("dur") and agiz.half >= 0:
				agiz.left = 2.8 + up("ara")
	if baki("uyku"):
		_rest = 0.0 if holding else _rest + delta
		if _rest > 2.0:
			_rest = 0.0
			var h := _nearest(ROOT)
			if not h.is_empty():
				_reward(h.at, _take(herd.find(h)))


func _walk(delta: float) -> void:
	for i in range(rails.size() - 1, -1, -1):
		rails[i].time -= delta
		if rails[i].time <= 0.0:
			rails.remove_at(i)
	var slow := 0.43 if event("agir") else 1.0
	var grow := rule("buyume")
	var drift := event("balon") or rule("yercekimsiz")
	var magnet := holding and (rule("miknatis") or (has_word(0) and agiz.evolved(self, 0)))
	for i in range(herd.size() - 1, -1, -1):
		var h := herd[i]
		h.t += delta
		if h.line >= 0 or h.pull:
			continue
		if h.stuck:
			continue
		if h.glue and h.rail < 0:
			# Bir sonraki sözü beklerken tek noktaya yığılmasın.
			h.at.x = move_toward(h.at.x, 167.0 + int(h.n) % 9 * 38.0, delta * 92.0)
			continue
		h.size = (1.45 if event("dev") or h.balloon else 1.0) + (minf(0.8, h.t * 0.08) if grow else 0.0)
		var at: Vector2 = h.at
		var pace := float(h.speed) * slow
		if first and h.n == 1 and not wild():
			pace = 0.0
		var rail := _rail(h)
		if not rail.is_empty():
			at.x -= delta * (125.0 + maxf(0.0, ROOT.y - rail.end.y))
			at.y = _height(rail, at.x)
			if rail.mix == 0:
				for other in herd:
					if absf(other.at.x - at.x) < 42 and other.at.y < at.y:
						other.base = at.y
			if at.x < 154:
				h.rail = -1
				if h.glue:
					h.at = Vector2(158 + int(h.n) % 5 * 18, 263)
					continue
				_reward(at, _take(i))
				continue
		else:
			at.x -= delta * pace
			var y := float(h.base) + sin(h.t * 2.8 + h.n) * 9
			if drift or h.balloon:
				y = 179 + 73 * sin(h.t * 1.7 + h.n)
			at.y = move_toward(at.y, y, delta * 96.0)
		if magnet and tip.distance_to(at) < 116.0:
			at = at.move_toward(tip, delta * 140.0)
		if at.x < 133 or (h.guest and h.t >= 3.0):
			if h.duel > 0 and not wild():
				ouch(ROOT, 0.002)
			herd.remove_at(i)
		else:
			h.at = at
	if rule("kavga"):
		_duel()


func _duel() -> void:
	for i in range(herd.size() - 1, 0, -1):
		var h := herd[i]
		if h.duel > 0 or h.stuck:
			continue
		for j in i:
			var other := herd[j]
			if other.duel == 0 and not other.stuck and h.at.distance_to(other.at) < 24:
				other.duel = 1
				other.worth += h.worth
				other.gold = true
				herd.remove_at(i)
				break


func _height(rail: Dictionary, x: float) -> float:
	var u := clampf((x - ROOT.x) / (rail.end.x - ROOT.x), 0.0, 1.0)
	return point(rail.end, u, -9.0).y - 21.0


func _rail(h: Dictionary) -> Dictionary:
	for rail in rails:
		if h.rail == rail.id:
			return rail
		if h.rail >= 0 or h.slid or h.at.x > rail.end.x + 14:
			continue
		if absf(h.at.y - _height(rail, h.at.x)) < (82.0 if rail.wide else 48.0):
			h.rail = rail.id
			h.glue = rail.glue
			h.slid = true
			job("kay")
			return rail
	h.rail = -1
	return {}


func step(delta: float) -> void:
	_events(delta)
	agiz.tick(self, delta)
	snap = maxf(0.0, snap - delta)
	label_left = maxf(0.0, label_left - delta)
	if snap <= 0.0:
		caught.clear()
	_walk(delta)
	manset.tick(delta)
	_automate(delta)
	_refill()
	if not holding and (pad.tap or (pad.fire and snap <= 0.0)):
		_press()
	if holding:
		if not wild() and game != null and game.progress.wild_due(W3Progress.room_index(id)):
			_wild_defer += delta
		_extend(delta)
		if not pad.fire:
			_release()
			_refill()
	else:
		air = minf(1.0, air + delta * 0.68 * (1.0 + up("soluk")))


var _wild_defer := 0.0


func wild_ready() -> bool:
	return wild() or quiet or not holding or _wild_defer >= 1.6


func wild_start() -> void:
	_wild_defer = 0.0
	first = false
	_event = {}
	left = 0.0
	wait = 12.0 * rush()
	air = 1.0
	flood = 0.0
	manset.clear()
	for i in 4:
		_subtitle(i, 187 + i * 115)


func _subtitle(n: int, x: float) -> void:
	subtitles.append({"n": n % 4, "at": Vector2(x, 302), "y": 106 + (n * 53) % 146, "age": 0.0})


func wild_step(delta: float) -> void:
	flood = minf(1.0, flood + delta * 1.5)
	air = 1.0
	for s in subtitles:
		s.age += delta
		s.at.x -= delta * (36 + s.n * 7)
		if s.at.x < 150:
			s.at.x = 592
		s.at.y = lerpf(302, s.y, minf(1.0, s.age * 1.8)) - absf(sin(s.age * 7)) * 12.0
		if holding:
			for h in herd:
				if h.at.distance_to(s.at) < 18 + stretch * 47:
					h.stuck = true


func wild_beat(n: int) -> void:
	_subtitle(n, 602)
	for i in n + 1:
		_spawn(Vector2(210 + i * 68, 117 + 52 * (i % 3)), true)


func wild_end() -> void:
	subtitles.clear()
	flood = 0.0
	for h in herd:
		if not holding:
			h.stuck = false


func hands() -> PackedVector2Array:
	var result := PackedVector2Array([pad.aim])
	if holding:
		result.append(tip)
		for s in subtitles:
			result.append(s.at)
	return result


func demo(key: String) -> void:
	rails.clear()
	waves.clear()
	caught.clear()
	label_left = 0.0
	agiz = Agiz.new()
	agiz.demo(self, key)
	manset.clear()
	manset.slots.fill(-1)
	manset.wait = 5.0
	first = false
	_demo = true
	holding = false
	snap = 0.0
	air = 1.0
	_bot_target = {}
	_bot_wait = 0.12
	herd.clear()
	for i in 7:
		_spawn(Vector2(210 + i * 54, 207 + 24 * (i % 3)))
	if key == "manset":
		_demo = false
		var shown := game.progress.shown
		var picks: Array[int] = []
		for slot in 3:
			picks.append(int(fresh(range(6).map(func(n: int) -> String: return "kel_%d_%d" % [slot, n])).get_slice("_", 2)))
		shown.erase("hece:son_%d_%d_%d" % picks)
		manset.start(picks[0], picks[1], picks[2], _said % 4)
		_said += 1
		manset.wait = 0.0


func bot(delta: float) -> void:
	const ORDER := [0, 1, 2, 3, 0, 2, 1, 3, 3, 0, 1, 2, 2, 0, 3, 1, 1, 0, 0, 2, 3, 1]
	pad.clear()
	_bot_wait -= delta
	if _bot_wait > 0 or snap > 0.0:
		return
	if not holding:
		if herd.is_empty():
			return
		var n: int = agiz.selected if _demo else ORDER[_said % ORDER.size()] % agiz.open_count()
		pad.digit = n + 1
		_bot_target = herd[0] if first or _demo else herd.pick_random()
		var told := herd.filter(func(h: Dictionary) -> bool: return not h.news.is_empty())
		if not told.is_empty() and randf() < 0.5:
			_bot_target = told.pick_random()
		elif n == 2 and not _demo:
			for h in herd:
				if h.at.y > 211:
					_bot_target = h
					break
		_bot_aim = Vector2(randf_range(-15, 15), randf_range(-12, 12))
		_bot_hold = randf_range(0.04, 0.19)
		pad.tap = true
	if not _bot_target.is_empty():
		pad.aim = _bot_target.at + _bot_aim
	if holding and (stretch >= 0.99 or air <= 0.0):
		_bot_hold -= delta
	pad.fire = _bot_hold > 0.0
	if not pad.fire:
		_bot_wait = randf_range(0.62, 1.06)


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return "söz %d  av %d  kelime %s  toplam %.1f" % [_said, herd.size(), str(agiz.xp), gained]


func _draw() -> void:
	if not quiet:
		art.draw(self)

