extends RefCounted
## KIRIK DÖKÜK NAKLİYAT'ın büyük olayı EV TAŞINIYOR: bir ev kamyonun arkasına takılır, geçtiğin evler ve yolda uçurduğun her şey de peşine dizilir.
## Kuyruk kamyonun izini sürer: kamyon zıplayınca dalga evden eve geçer, sona doğru büyür. Vagonun boş yüzüne HANGİ ORGANI bıraksan alır, organ orada kendi işini yapar;
## yan yana iki organlı vagon korna çalınca karışır. Süre bitince hepsi üst üste boşalır, yeni site olur. Kaybetmek yoktur. Görünüş de buradadır.

const Parca := preload("res://scripts/w3/kat/w3_nakliyat_parca.gd")
const TIME := 26.0
const MOST := 8
const GAP := 54.0
const SIZE := 0.62
## Vagonda organın işi (göz, ağız, burun, el).
const WORK: Array[String] = ["PROJEKTÖR", "OBUR VAGON", "KUYRUK HAPŞUSU", "YOLDAN KAPAN"]
## Boşalınca kaçıncı eşya nereye düşer: dört, üç, bir.
const HEAP: Array[Vector2] = [Vector2(-96, 0), Vector2(32, 0), Vector2(-32, 0), Vector2(96, 0), Vector2(-64, -58), Vector2(64, -58), Vector2(0, -58), Vector2(0, -116)]

var k: Node2D
## 0 yok, 1 yolda, 2 boşalıyor.
var phase := 0
var left := 0.0
## Sıradaki taşınmaya kalan süre.
var next := 60.0
## {uid, ev, body, n, t, got, joy, at (ayağı), from, share (yerine oturma 0-1), wait, lean}
var wagons: Array[Dictionary] = []
## Boşalan yığın: {x, t, full, list: [{wagon, from, late, down}]}
var site: Dictionary = {}
var _trail: Array[Vector2] = []


func on() -> bool:
	return phase == 1


## Kamyon ekranda sağa kayar ki kuyruk görünsün.
func room() -> float:
	return minf(262.0, 44.0 * wagons.size() + 20.0) if phase == 1 else 0.0


## Boşaltırken ve site bitince kamyon bir an yavaşlar, seyredilsin.
func slow() -> bool:
	return phase == 2 or not site.is_empty() and site.full and float(site.t) < float(site.list.size()) * 0.2 + 2.2


func start() -> void:
	phase = 1
	left = TIME
	wagons.clear()
	_trail.clear()
	site = {}
	k.shout("EV TAŞINIYOR", Color("ffcfa0"))
	k.play("cakis_uyari")
	k.play("kaydir", 0.7)
	# En yakın ev yola çıkar, yoksa arkadan koşup yetişir.
	var pick: Dictionary = {}
	for home: Dictionary in k.homes:
		if int(home.done) == 0 and absf(float(home.x) - k.pos.x) < 330.0:
			pick = home
	if pick.is_empty():
		var x: float = k.cam.x - 50.0
		pick = {"x": x, "body": randi() % 6, "t": randi() % k._open}
	else:
		k.homes.erase(pick)
	_hook(true, pick.body, pick.t, Vector2(pick.x, k.land(pick.x)))


func stop() -> void:
	phase = 0
	wagons.clear()
	site = {}
	next = 80.0 * k.rush()


func _hook(ev: bool, body: int, t: int, from: Vector2) -> void:
	wagons.append({"uid": k._uid, "ev": ev, "body": body, "t": t, "got": {}, "joy": 0.6, "at": from, "from": from, "share": 0.0, "wait": 1.0, "lean": 0.0, "work": 0.0})
	k._uid += 1
	k.play("zincir", 0.9 + 0.06 * wagons.size(), 60)
	if wagons.size() == MOST:
		k.shout("KUYRUK DOLDU", RetroUI.ACCENT_AMBER)


## Yoldaki şey kuyruğa takılır. Yer yoksa false.
func take(item: Dictionary) -> bool:
	if phase != 1 or wagons.size() >= MOST or left < 2.0:
		return false
	item.state = 9
	_hook(false, int(item.n), randi() % k._open, item.at + Vector2(0, 18))
	k._say(item.at, ["BEN DE GELİYORUM", "BENİ DE AL", "TAŞINIYOR MUYUZ?"].pick_random(), RetroUI.TEXT_LIGHT)
	k._earn(item.at, 0.5 * k._rate())
	return true


func place(i: int) -> float:
	return k.pos.x - 74.0 - GAP * i


## Kamyon o noktadan geçerken yerden ne kadar yüksekteydi?
func _lift(x: float) -> float:
	for i in range(_trail.size() - 1, 0, -1):
		if _trail[i - 1].x <= x:
			var wide := _trail[i].x - _trail[i - 1].x
			return lerpf(_trail[i - 1].y, _trail[i].y, clampf((x - _trail[i - 1].x) / maxf(wide, 0.01), 0.0, 1.0))
	return 0.0


func spot(wagon: Dictionary) -> Vector2:
	return wagon.at + (Vector2(k.FACE[wagon.t]) * SIZE if wagon.ev else Vector2(0, -36))


## Elin altındaki boş vagon.
func at(where: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var far := 40.0
	if phase == 1:
		for wagon in wagons:
			var off: float = minf(where.distance_to(wagon.at + Vector2(0, -30)), where.distance_to(spot(wagon)))
			if wagon.got.is_empty() and off < far:
				far = off
				best = wagon
	return best


func give(wagon: Dictionary, part: Dictionary) -> void:
	wagon.got = part
	wagon.joy = 1.0
	wagon.wait = 0.3
	k._sold(part, spot(wagon), 0.75 if int(part.t) == int(wagon.t) else 0.6)
	k.play("yapis", 1.2)
	if not k.quiet:
		k._say(spot(wagon) - Vector2(0, 24), WORK[part.t], Parca.TINT[part.t], 13)


## Yan yana iki organlı vagon: korna bunları da karıştırır.
func pairs() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var seen := {}
	if phase != 1:
		return list
	for i in wagons.size() - 1:
		if wagons[i].got.is_empty() or wagons[i + 1].got.is_empty():
			continue
		var kind := Parca.pair(wagons[i].got.t, wagons[i + 1].got.t)
		if not seen.has(kind):
			seen[kind] = true
			list.append({"kind": kind, "i": i})
	return list


## Korna kuyruğa da gider: en çok iki karışım, dikişe sayılır ama son dikiş kamyonda atılır.
func honk() -> void:
	var done := 0
	for pair in pairs():
		if done >= 2:
			break
		var kind: int = pair.kind
		done += 1
		k._effect(kind, 0.6, 0.25 + 0.35 * done)
		for n in 2:
			wagons[int(pair.i) + n].joy = 1.0
		if kind < 6 and not kind in k.sira.saved and k.sira.rank(Parca.PAIRS[kind][0]) > 1 and k.sira.rank(Parca.PAIRS[kind][1]) > 1:
			k.sira.glue[kind] = mini(Parca.GLUE - 1, int(k.sira.glue[kind]) + 1)
	for wagon in wagons:
		wagon.wait = minf(float(wagon.wait), 0.1)


func step(delta: float) -> void:
	if not site.is_empty():
		_unload(delta)
	if phase == 0:
		if k.sira.runs >= 4 and not k.wild() and k.finale.is_empty():
			next -= delta * k.event_pace()
			if next <= 0.0 and k._event.is_empty() and k.giant.is_empty():
				start()
		return
	if phase == 2:
		return
	left -= delta
	_trail.append(Vector2(k.pos.x, maxf(0.0, k.land(k.pos.x) - k.ride(k.ang) - k.pos.y)))
	while _trail.size() > 2 and _trail[1].x < k.pos.x - 80.0 - GAP * MOST:
		_trail.pop_front()
	if wagons.size() < MOST and left > 2.0:
		for home: Dictionary in k.homes:
			if int(home.done) == 0 and float(home.x) < k.pos.x - 30.0:
				k.homes.erase(home)
				_hook(true, home.body, home.t, Vector2(home.x, k.land(home.x)))
				k._say(Vector2(home.x, k.land(home.x) - 80.0), "BİZ DE TAŞINIYORUZ", RetroUI.TEXT_LIGHT)
				break
	for item: Dictionary in k.things:
		if item.kind == "engel" and int(item.state) == 0 and item.at.x < k.pos.x - 34.0 and item.at.x > k.pos.x - 260.0:
			if not take(item):
				break
	for i in wagons.size():
		var wagon := wagons[i]
		wagon.share = minf(1.0, float(wagon.share) + delta * 1.7)
		wagon.joy = maxf(0.0, float(wagon.joy) - delta * 0.8)
		wagon.work = maxf(0.0, float(wagon.work) - delta * 2.0)
		var x := place(i)
		# Dalga sona doğru büyür.
		var goal := Vector2(x, k.land(x) - minf(150.0, _lift(x) * (1.0 + 0.09 * i)))
		var share := smoothstep(0.0, 1.0, float(wagon.share))
		var old: float = wagon.at.y
		wagon.at = Vector2(wagon.from).lerp(goal, share) - Vector2(0, 60.0 * sin(PI * share) if share < 1.0 else 0.0)
		wagon.lean = lerpf(float(wagon.lean), clampf(atan(k.slope(x)) - (float(wagon.at.y) - old) * 0.04, -0.6, 0.6), 1.0 - exp(-12.0 * delta))
		_work(i, wagon, delta)
	if left <= 0.0:
		_arrive()


func pull() -> float:
	var sum := 0.0
	if phase == 1:
		for wagon in wagons:
			if not wagon.got.is_empty() and int(wagon.got.t) == 3:
				sum += k.power(wagon.got)
	return sum


func _work(i: int, wagon: Dictionary, delta: float) -> void:
	wagon.wait = float(wagon.wait) - delta
	if wagon.got.is_empty() or float(wagon.wait) > 0.0:
		return
	var strong: float = k.power(wagon.got)
	var here := spot(wagon)
	match int(wagon.got.t):
		0:  # Işığın değdiği koli altın olur, kamyona uçar
			for item: Dictionary in k.things:
				if item.kind in ["koli", "kus"] and not item.pull and absf(item.at.x - here.x) < 110.0:
					item.gold = true
					item.pull = true
					wagon.wait = 0.5 / strong
					wagon.work = 1.0
					break
		1:  # Yanından geçen her şeyi yer
			var food: Dictionary = k._near(["engel", "kus", "koli"], here, 95.0)
			if not food.is_empty() and int(food.state) != 9:
				k._eat(food, 1.2)
				wagon.wait = 0.9 / strong
				wagon.work = 1.0
		2:  # Hapşırır: arkasındaki bütün kuyruk zıplar
			wagon.wait = 2.6 / strong
			wagon.work = 1.0
			k._sneeze(here, Vector2.LEFT)
			k._spill(here, 1)
			for point in _trail.size():
				var off := place(i) - _trail[point].x
				if off > 0.0 and off < 130.0:
					_trail[point].y += 46.0 * sin(PI * off / 130.0)
		3:  # Yoldan bir şey kapar, kuyruğa takar
			var prey: Dictionary = k._near(["engel"], here, 190.0, 0)
			if not prey.is_empty() and take(prey):
				wagon.wait = 1.6 / strong
				wagon.work = 1.0
			elif prey.is_empty():
				wagon.wait = 0.3


# ---------------------------------------------------------------- boşaltma

func _arrive() -> void:
	phase = 2
	k.shout("ADRES BURASI, BOŞALT!", RetroUI.ACCENT_AMBER)
	k.play("kaydir", 0.6)
	k.jolt(5.0, 0.3)
	k.vel.x = minf(k.vel.x, 120.0)
	var x: float = k.pos.x + 200.0
	for tries in 8:
		if k.pits.any(func(pit: Dictionary) -> bool: return x > float(pit.x0) - 130.0 and x < float(pit.x1) + 130.0) or k.homes.any(func(home: Dictionary) -> bool: return absf(float(home.x) - x) < 170.0):
			x += 40.0
	site = {"x": x, "t": 0.0, "full": false, "list": []}
	# Kuyruğun sonu en önce uçar; kamçının ucudur.
	for n in wagons.size():
		var wagon := wagons[wagons.size() - 1 - n]
		site.list.append({"wagon": wagon, "from": wagon.at, "late": n * 0.2, "down": false})
	wagons.clear()


func _heap(n: int) -> Vector2:
	var x: float = float(site.x) + HEAP[n].x
	return Vector2(x, k.land(site.x if n > 3 else x) + 4.0 + HEAP[n].y)


func _unload(delta: float) -> void:
	site.t = float(site.t) + delta
	for one: Dictionary in site.list:
		one.wagon.joy = maxf(0.0, float(one.wagon.joy) - delta * 0.6)
		if one.down or float(site.t) < float(one.late) + 0.75:
			continue
		one.down = true
		var n: int = site.list.find(one)
		var place_now := _heap(n)
		one.wagon.joy = 1.0
		k.play("tas", 0.8 + 0.07 * n, 40)
		k.jolt(3.0 + 0.4 * n, 0.15)
		if not one.wagon.got.is_empty():
			k._earn(place_now + Vector2(0, -40), (1.1 + 0.2 * n) * k._rate(), true)
		if not k.quiet:
			k.fx.dust(k.sc(place_now), 0.0, 6)
	if phase == 2 and site.list.all(func(one: Dictionary) -> bool: return one.down):
		phase = 0
		next = 80.0 * k.rush()
		site.full = true
		var faces: int = site.list.filter(func(one: Dictionary) -> bool: return not one.wagon.got.is_empty()).size()
		k.note("tasin")
		k.shout("YENİ SİTE: %d DAİRE" % site.list.size(), Color("ffcfa0"))
		if faces > 0:
			k._earn(Vector2(site.x, k.land(site.x) - 120.0), 1.6 * faces * k._rate(), true)
			k._spill(Vector2(site.x, k.land(site.x) - 130.0), faces, faces >= 5)
		k.play("nakavt", 1.1)
		k.jolt(6.0, 0.3)
	if site.full and float(site.x) < k.cam.x - 260.0:
		site = {}


# ---------------------------------------------------------------- görünüş

func _one(art: RefCounted, wagon: Dictionary, foot: Vector2, lean: float, run: bool) -> void:
	var got: Dictionary = wagon.got
	var work: float = wagon.work
	var hop := Vector2(0, -5.0 * absf(sin(float(wagon.joy) * 14.0)))
	var beat: float = k.clock * 17.0 + float(wagon.uid) * 1.7
	if run:
		for side: float in [-1.0, 1.0]:
			var hip := foot + Vector2(side * 11.0, -10)
			var toe := foot + Vector2(side * 11.0 + 9.0 * sin(beat + side * 1.6), -4.0 * maxf(0.0, cos(beat + side * 1.6)))
			k.draw_line(hip, toe, RetroUI.INK_BLACK, 6.0)
			k.draw_line(hip, toe, Color("ffe2c4"), 2.5)
			k.draw_line(toe, toe + Vector2(7, 0), Color("e8574f"), 5.0)
		foot.y -= 7.0
	var where: Vector2 = foot + hop + (Vector2(k.FACE[wagon.t]) * SIZE if wagon.ev else Vector2(0, -36)).rotated(lean)
	if not got.is_empty() and int(got.t) == 0 and work > 0.0:
		k.draw_colored_polygon(PackedVector2Array([where, where + Vector2(-58, -170), where + Vector2(58, -170)]), Color(1.0, 0.95, 0.55, 0.32 * work))
	if wagon.ev:
		art.face(wagon.body, foot, int(wagon.t) if got.is_empty() else -1, wagon.joy, {}, SIZE, lean)
	else:
		k.stamp("nk_yol", wagon.body, foot + hop + Vector2(0, -19), 0.72, Color.WHITE, lean)
		if got.is_empty():
			k.draw_circle(where, 9.0, Color(RetroUI.INK_BLACK, 0.6))
			k.draw_arc(where, 10.0, k.clock * 2.0, k.clock * 2.0 + 4.6, 14, RetroUI.TEXT_LIGHT, 2.0)
	if not got.is_empty():
		art.organ(got, where, Vector2.DOWN if int(got.t) == 2 else Vector2.UP, 0.46 + 0.22 * work + 0.1 * float(wagon.joy), 1 if work > 0.2 else 0)


func draw(art: RefCounted) -> void:
	if not site.is_empty():
		for n in site.list.size():
			var one: Dictionary = site.list[n]
			var share := clampf((float(site.t) - float(one.late)) / 0.75, 0.0, 1.0)
			var foot := Vector2(one.from).lerp(_heap(n), share) - Vector2(0, 150.0 * sin(PI * share))
			_one(art, one.wagon, art.sc(foot), share * TAU if share < 1.0 else 0.05 * sin(n * 2.3), false)
		if site.full:
			var top: Vector2 = art.sc(Vector2(site.x, k.land(site.x) - (196.0 if site.list.size() > 7 else (138.0 if site.list.size() > 4 else 80.0))))
			k.box(Rect2(top.x - 46.0, top.y - 9.0, 92.0, 16.0), Color("e8574f"))
			k.text(top + Vector2(0, 4), "YENİ SİTE", 11)
	if phase != 1:
		return
	# Vagonları birbirine bağlayan çamaşır ipi.
	var last: Vector2 = art.sc(k.pos)
	for wagon in wagons:
		var hook: Vector2 = art.sc(wagon.at + Vector2(0, -22))
		if float(wagon.share) > 0.4:
			var mid := (last + hook) * 0.5 + Vector2(0, 7)
			for line in [[RetroUI.INK_BLACK, 5.0], [Color("ffe6a8"), 2.0]]:
				k.draw_polyline(PackedVector2Array([last, mid, hook]), line[0], line[1])
		last = hook
	for i in range(wagons.size() - 1, -1, -1):
		_one(art, wagons[i], art.sc(wagons[i].at), wagons[i].lean, true)
	if not k.held.is_empty() and int(k.held.part.kay) < 0:
		var pick := at(k.pad.aim + k.cam)
		for wagon in wagons:
			if wagon.got.is_empty():
				var mine: bool = not pick.is_empty() and int(pick.uid) == int(wagon.uid)
				k.draw_arc(art.sc(wagon.at + Vector2(0, -30)), 32.0 if mine else 27.0, 0, TAU, 28, RetroUI.ACCENT_AMBER if mine else Color(RetroUI.TEXT_LIGHT, 0.6), 4.0 if mine else 2.0)
				if mine:
					k.text(art.sc(wagon.at) + Vector2(0, -74), WORK[k.held.part.t], 14, Parca.TINT[k.held.part.t])
	if k.horn <= 0.0:
		for pair in pairs():
			k.draw_line(art.sc(spot(wagons[pair.i])), art.sc(spot(wagons[int(pair.i) + 1])), Color(1.0, 0.88, 0.35, 0.5 + 0.4 * sin(k.clock * 8.0)), 4.0)
	k.text(Vector2(320, 44), "EV TAŞINIYOR  %d" % maxi(0, ceili(left)), 11, Color("ffcfa0"))
	if wagons.all(func(wagon: Dictionary) -> bool: return wagon.got.is_empty()):
		k.text(Vector2(320, 62), "BOŞ YÜZLERE ORGAN BIRAK, YOLDA ÇALIŞSINLAR", 13)
	elif left > 6.0 and not pairs().is_empty() and k.horn <= 0.0:
		k.text(Vector2(320, 62), "SAĞ TIK: KUYRUK DA KARIŞSIN", 13)
