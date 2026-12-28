extends RefCounted
## DUVAR YIKILDI: eşya kırıldıkça yan duvar çatlar; çatlak dolunca oraya sert çarpan köpek duvarı deler, tek uçuşta komşudan komşuya geçer.
## Kırdığı eşya üstüne yapışır, köpek büyür (Katamari); direklerde yine basılı tutup hız alır. Tasma bitince eve geri çekilir, üstündekiler salona saçılır.
## Ev h, dünyada 640 * h * yön'den başlar; kat o sırada kamerayı (cam) ve alanı (area) kaydırır, geri kalan her kural aynen işler. Kaybetmek yok.

const Tasma := preload("res://scripts/w3/kat/w3_gulle_tasma.gd")

enum {OFF, GO, SNAG, BACK}

const WIDE := 640.0
## Tasmanın yettiği ev: taban, en çok.
const HOUSES := 4
const MOST_HOUSES := 9
const MOST_STUCK := 26
const LONGEST := 19.0
## Komşuda kırılan eşyanın payı; turun kendi ödülü ev başına ayrıca gelir.
const PAY := 0.6
const PER_HOUSE := 3.0
## Çatlağın dolması: bu kadar eşya, ama en az bu kadar saniye.
const NEED: Array[float] = [30.0, 80.0]
const WAIT: Array[float] = [45.0, 62.0]
const WALL: Array[Color] = [Color("e0a878"), Color("f0d8a8"), Color("e8f2f8"), Color("ffe6b8"), Color("c8bedc"), Color("d8b080")]
const TALK: Array[String] = ["ZİL VARDI!", "KİM O?", "ÇAYA MI GELDİNİZ?", "KAPI ŞU TARAFTA", "BEN KİRACIYIM", "YİNE Mİ SİZ?", "AYAKKABINI ÇIKAR", "DUVAR YENİYDİ", "TERLİK VEREYİM Mİ?"]

var k: Node2D
var mode := OFF
## Duvarın çatlağı 0-1; due kırdıklarının hak ettiği yer, crack ona yavaş yetişir.
var crack := 0.0
var due := 0.0
## Çatlayan duvar: 1 sağ, -1 sol.
var side := 1
var tours := 0
var house := 0
var most := HOUSES
var t := 0.0
var fat := 0.0
var taken := 0
## Köpeğe yapışan eşyalar: {n, a, far}
var stuck: Array[Dictionary] = []
## Delinen duvarlar: {x, y, age}
var holes: Array[Dictionary] = []
## Sonuncu evde uyuyan dev komşu köpeği; awake uyanalı kaç saniye.
var giant := Vector2.INF
var awake := -1.0
var last_kind := -1
var shown_end := 0.0
var _home: Array[Dictionary] = []
var _boxes: Array[Dictionary] = []
var _from := Vector2.ZERO
var _long := 1.0
var _wind := 0.0


func on() -> bool:
	return mode != OFF


func ready() -> bool:
	return crack >= 1.0


## Bir eşya kırıldı.
func took(thing: Dictionary) -> void:
	if mode == OFF:
		due = minf(1.0, due + 1.0 / NEED[mini(tours, 1)])
		return
	taken += 1
	fat = minf(1.25, fat + (0.075 if k.tasma.has(3) else 0.045))
	if stuck.size() < MOST_STUCK:
		stuck.append({"n": thing.n, "a": randf() * TAU, "far": randf_range(0.55, 1.05)})


## Çatlak ne kadar evden sonra duvar iner: uzun tasma ve kaynaşmış kulübeler yolu uzatır.
func reach() -> int:
	var fused: int = k.tasma.glue.count(2)
	return mini(MOST_HOUSES, HOUSES + k.lv("uzun") / 2 + fused / 2 + (1 if k.combo("tazi") else 0))


func step(delta: float) -> void:
	shown_end = maxf(0.0, shown_end - delta)
	for hole in holes:
		hole.age = float(hole.age) + delta
	if mode == OFF:
		if not k.wild() and k.tasma.runs > 0:
			var was := crack
			if tours == 0:
				# İlk duvar yavaş oyuncuyu da bekletmez.
				due = minf(1.0, due + delta / 80.0)
			crack = minf(due, crack + delta / WAIT[mini(tours, 1)])
			if int(was * 4.0) < int(crack * 4.0):
				k.play("kesildi" if crack >= 1.0 else "cit", 0.7 + crack * 0.3)
				k.jolt(1.0 + 4.0 * crack, 0.2)
				if not k.quiet:
					k.fx.burst(Vector2(320 + side * 306, 190), WALL[k.rooms % 6], 14, 170.0, Vector2(-side * 90.0, 0))
				if crack >= 1.0:
					k.shout("DUVAR ÇATLADI, ORAYA FIRLAT!", RetroUI.ACCENT_AMBER)
		return
	t += delta
	match mode:
		GO:
			_go(delta)
		SNAG:
			k.at = _from + Vector2(sin(k.clock * 70.0) * 3.0, 0)
			if t > 0.55:
				mode = BACK
				t = 0.0
				k.play("zincir_kop", 0.8)
				k.play("hav", 1.5)
		BACK:
			_back()
	if mode == OFF:
		return
	if awake >= 0.0:
		awake += delta
	var goal: float = k.at.x - 320.0 + side * (120.0 if mode == GO else 0.0)
	goal = clampf(goal, 0.0, WIDE * most) if side > 0 else clampf(goal, -WIDE * most, 0.0)
	k.cam = lerpf(k.cam, goal, minf(1.0, delta * (6.0 if mode == GO else 16.0)))


## Ev h'nin sol kenarı.
func left_of(h: int) -> float:
	return WIDE * h * side


## Ev h'ye girerken geçilen duvar.
func wall_of(h: int) -> float:
	return left_of(h) if side > 0 else left_of(h) + WIDE


func start() -> void:
	mode = GO
	t = 0.0
	house = 0
	fat = 0.0
	taken = 0
	crack = 0.0
	due = 0.0
	awake = -1.0
	last_kind = -1
	most = reach()
	stuck.clear()
	holes.clear()
	giant = Vector2(left_of(most) + WIDE * 0.5 + side * 150.0, 196)
	_home.assign(k.things)
	_boxes.assign(k.boxes)
	k.things.clear()
	k.boxes.clear()
	k.fluff = minf(k.fluff, 0.3)
	k.area = Rect2(k.AREA.position.x - (0.0 if side > 0 else WIDE * most), k.AREA.position.y, k.AREA.size.x + WIDE * most, k.AREA.size.y)
	_furnish(1)
	_pass()
	k.vel = Vector2(side * maxf(620.0, absf(k.vel.x)), k.vel.y * 0.4)
	k.chain = 0
	k.shout("DUVAR YIKILDI", RetroUI.ACCENT_RED)
	k.note("duvar", k.at)


## Duvardan geçti: delik, moloz, sıradaki ev kurulur.
func _pass() -> void:
	house += 1
	var x := wall_of(house)
	holes.append({"x": x, "y": clampf(k.at.y, 92.0, 290.0), "age": 0.0, "big": 34.0 + 12.0 * fat})
	if house < most:
		_furnish(house + 1)
	if k.tasma.has(1):
		k.vel *= 1.06
		k._blast(Vector2(x + side * 40.0, k.at.y), 74.0, 2.0, k.shot, 320.0)
	else:
		k.vel *= 0.93
	k._stop = 0.05
	k.play("cokus", 0.9 + 0.06 * house)
	k.jolt(5.0, 0.22)
	# Uzaklaşan evin eşyası silinir.
	for thing: Dictionary in k.things:
		if (float(thing.at.x) - x) * side < -WIDE:
			thing.gone = true
	if not k.quiet:
		k.fx.burst(Vector2(x, k.at.y), WALL[(k.rooms + house - 1) % 6], 26, 260.0, Vector2(side * 220.0, 0))
		k.fx.burst(Vector2(x, k.at.y), Color("c85a48"), 16, 200.0, Vector2(side * 260.0, 0))
		k.fx.word(Vector2(x + side * 60.0, k.at.y - 40.0), "%d. EV" % house, RetroUI.ACCENT_AMBER, 16 + house, 1.0)


## Dört diziliş sırayla: yol, bovling, cam, iri eşya. Hepsinde iki direk vardır; yolun üstü hep doludur.
func _furnish(h: int) -> void:
	var x := left_of(h)
	var up := 1 if h % 2 == 0 else 0
	for i in 2:
		k.spots.append(Vector2(x + (210.0 if i == 0 else 450.0), 128.0 if i == up else 250.0))
	var first: int = ((k.rooms + h) % k.ROOMS.size()) * 4
	var plan := h % 4
	if h == most:
		plan = 1
	for i in 15:
		var n: int = first + [2, 3, 1, 2, 3, 0][i % 6]
		var where := Vector2(x + 70.0 + 36.0 * i, 190.0 + sin(i * 0.8 + h) * 78.0)
		match plan:
			1:
				if i < 10:
					# Bovling: üçgen dizilmiş misafirler.
					var row: int = [0, 1, 1, 2, 2, 2, 3, 3, 3, 3][i]
					var nth: int = [0, 0, 1, 0, 1, 2, 0, 1, 2, 3][i]
					n = k.GUEST
					where = Vector2(x + 320.0 + side * (row - 1.5) * 30.0, 190.0 + (nth - row * 0.5) * 34.0)
				else:
					where = Vector2(x + 320.0 + (i - 12) * 105.0, 96.0 if i % 2 == 0 else 286.0)
			2:
				n = k.VASE if i % 5 != 4 else first
				where = Vector2(x + 90.0 + 115.0 * (i % 5), 100.0 + 88.0 * (i / 5))
			3:
				n = first + (0 if i % 2 == 0 else 1)
				where = Vector2(x + 110.0 + 105.0 * (i % 5) + 30.0 * (i / 5), 104.0 + 84.0 * (i / 5))
		if h == most and where.distance_to(giant) < 70.0:
			continue
		var clear := true
		for m in 2:
			clear = clear and where.distance_to(k.spots[-1 - m]) > 32.0
		if clear:
			var thing: Dictionary = k._thing(n, where, {"guest": true, "born": 0.0})
			thing.hp = float(thing.hp) * 0.5
			if n == k.GUEST and i == 0 or plan != 1 and i == 7:
				thing.talk = TALK[(h + tours * 3) % TALK.size()]


func _go(_delta: float) -> void:
	var at: Vector2 = k.at
	while house < most and (at.x - wall_of(house + 1)) * side > -k.radius() * 0.6:
		_pass()
	if awake < 0.0 and house == most and at.distance_to(giant) < 92.0 + k.radius():
		# Komşunun köpeği uyandı: bir havlar, bizimki eve kadar gider.
		awake = 0.0
		k.acts.append({"kind": "dalga", "at": giant, "t": 0.0, "life": 0.5, "r": 230.0, "dmg": 6.0, "seen": [], "big": true, "shot": k.shot})
		k.play("hav", 0.45)
		k.shout("KOMŞUNUN KÖPEĞİ UYANDI", RetroUI.ACCENT_RED)
		k.note("devkomsu", giant)
		_end()
		return
	var slow: bool = k.mode == k.REST or k.mode == k.FLY and k.vel.length() < 165.0
	if slow or t > LONGEST or (at.x - left_of(most) - WIDE * 0.5) * side > WIDE * 0.5 - 40.0:
		k._say(at, "TASMA BİTTİ", RetroUI.ACCENT_AMBER, 15)
		_end()


func _end() -> void:
	mode = SNAG
	t = 0.0
	_from = k.at
	_long = clampf(0.32 * house, 0.7, 1.7)
	k.mode = k.REST
	k.vel = Vector2.ZERO
	k.orbit = {}
	k.play("zincir", 0.8)
	k.jolt(4.0, 0.3)


## Lastik gibi geri: bütün deliklerden aynı yoldan geçer.
func _back() -> void:
	var share := minf(1.0, t / _long)
	var was: float = k.at.x
	var x := lerpf(_from.x, 320.0, share * share * (3.0 - 2.0 * share) if share < 1.0 else 1.0)
	k.at = Vector2(x, _path(x))
	k.face = float(side)
	k.spin -= absf(x - was) * 0.03 * side
	for thing: Dictionary in k.things:
		if not thing.gone and k.at.distance_to(thing.at) < 46.0 + k.radius():
			k._hit(thing, 9.0, Vector2(-side * 300.0, 0), k.shot)
	if share >= 1.0:
		_land()


## Dönüş yolu: deliklerin ortasından geçen çizgi.
func _path(x: float) -> float:
	var a := Vector2(320, k.SPOTS[0].y + 44.0)
	for hole in holes:
		var b := Vector2(hole.x, hole.y)
		if (x - b.x) * side < 0.0:
			return lerpf(a.y, b.y, clampf((x - a.x) / (b.x - a.x), 0.0, 1.0))
		a = b
	return lerpf(a.y, _from.y, clampf((x - a.x) / (_from.x - a.x), 0.0, 1.0)) if absf(_from.x - a.x) > 1.0 else a.y


## Eve çakılır: üstüne yapışanlar salona saçılır, kalan eşyayı da götürür.
func _land() -> void:
	var by := {"hits": 0}
	var reached := house
	var full := awake >= 0.0
	stop()
	tours += 1
	k.shot = by
	k.dazed = 0.45
	k._blast(k.at, 330.0, 5.0 + reached, by, 420.0)
	k._earn(k.at, PER_HOUSE * reached * (1.35 if full else 1.0) * k._rate(), true)
	# Tur tarif zincirini besler: takılı uzuvlar büyür, her üç evden bir koku kutusu gelir.
	for limb: int in k.tasma.limbs.duplicate():
		k.tasma.grow(k, limb, reached)
	var limbs := range(k.tasma.opened())
	limbs.shuffle()
	for i in mini(limbs.size(), 1 + reached / 4):
		if k.boxes.size() < 2:
			k.boxes.append({"limb": limbs[i], "at": Vector2(320.0 + (i * 2 - 1) * 74.0, 236), "age": 0.0})
	shown_end = 2.2
	if not k.quiet:
		for i in mini(12, stuck.size()):
			var thing := stuck[i]
			k.art.shatter({"n": thing.n, "at": k.at, "r": 14.0, "vel": Vector2.from_angle(float(thing.a)) * 420.0})
		k.fx.ring(k.at, RetroUI.ACCENT_AMBER, 150.0, 0.4)
	stuck.clear()
	k.shout("%d EV, %d EŞYA" % [reached, taken], RetroUI.ACCENT_AMBER)
	k.play("cokus", 0.7)
	k.play("patla", 0.8)
	k.jolt(8.0, 0.4)
	k._keep()
	if last_kind >= 0:
		k._last(last_kind, k.at)
		last_kind = -1


## Turu gösterisiz kapatır: ev eski haline gelir.
func stop() -> void:
	if mode == OFF:
		return
	mode = OFF
	k.things.assign(_home)
	k.boxes.assign(_boxes)
	_home.clear()
	_boxes.clear()
	k.area = k.AREA
	k.cam = 0.0
	k.orbit = {}
	k.spots.resize(k.SPOTS.size())
	k.mode = k.REST
	k.vel = Vector2.ZERO
	k._rest = 0.0
	k.at = Vector2(320, k.SPOTS[0].y + 44.0)
	k.me = k.at + Vector2(-20, 6)
	k.lock = 0.0
	k.shots.clear()
	k.fires.clear()
	holes.clear()
	fat = 0.0
	giant = Vector2.INF
	side = -side
	if not k.quiet:
		k.fx.position.x = 0.0
		k.fx.goal.x = 18.0
		k.art.trail.clear()
		k.art.scraps.clear()


## Turda uçarken: yavaş durur, fareye doğru hafif süzülür, geri dönmez.
func steer(delta: float) -> void:
	var speed: float = k.vel.length()
	speed = maxf(0.0, speed - (speed * (0.05 if k.tasma.has(0) else 0.13) + 16.0) * delta)
	var tilt := clampf((k.pad.aim.y - k.at.y) / 110.0, -1.0, 1.0) * 0.75
	var goal := Vector2(cos(tilt) * side, sin(tilt)).angle()
	k.vel = Vector2.from_angle(rotate_toward(k.vel.angle(), goal, 3.2 * delta)) * speed


## Direkten bırakınca hep ileri: elini erken ya da geç çekmek cezalandırmaz.
func release(vel: Vector2) -> Vector2:
	var speed := maxf(330.0, vel.length())
	var tilt := clampf(asin(clampf(vel.y / maxf(1.0, vel.length()), -1.0, 1.0)), -0.7, 0.7)
	return Vector2(cos(tilt) * side, sin(tilt)) * speed


# ---------------------------------------------------------------- çizim

func _on_screen(x: float, wide := 60.0) -> bool:
	return x > k.cam - wide and x < k.cam + 640.0 + wide


func draw_floors(shake: Vector2) -> void:
	if mode == OFF:
		return
	for h in range(1, most + 1):
		if _on_screen(left_of(h) + 320.0, 330.0):
			k.art._page(k.rooms + h, Vector2(left_of(h), 22) + shake)


## Yan duvar: çatlak burada büyür, arasından komşu bakar.
func draw_walls(shake: Vector2) -> void:
	if mode == OFF:
		if k.tasma.runs > 0 and not k.wild():
			_home_wall(shake)
		return
	for h in range(1, most + 1):
		var x := wall_of(h)
		if not _on_screen(x):
			continue
		var tint := WALL[(k.rooms + h - 1) % 6]
		var hole: Dictionary = holes[h - 1] if h <= holes.size() else {}
		if hole.is_empty():
			_strip(Rect2(x - 8.0 + shake.x, 22, 16, 338), tint)
			continue
		var half: float = hole.big
		_strip(Rect2(x - 8.0 + shake.x, 22, 16, hole.y - half - 22.0), tint)
		_strip(Rect2(x - 8.0 + shake.x, hole.y + half, 16, 360.0 - hole.y - half), tint)
		for i in 5:
			var brick := Vector2(x + sin(i * 9.0) * 13.0, hole.y + (-half - 3.0 if i % 2 == 0 else half + 3.0) + cos(i * 5.0) * 4.0) + shake
			k.box(Rect2(brick - Vector2(5, 3), Vector2(10, 6)), Color("c85a48"), 1.0)


func _strip(area: Rect2, tint: Color) -> void:
	if area.size.y < 2.0:
		return
	k.draw_rect(area.grow_individual(2, 0, 2, 0), RetroUI.INK_BLACK)
	k.draw_rect(area, tint)
	k.draw_rect(Rect2(area.position, Vector2(4, area.size.y)), tint.lightened(0.3))
	for i in int(area.size.y / 24.0):
		k.draw_rect(Rect2(area.position + Vector2(0, 12 + i * 24), Vector2(area.size.x, 1.5)), tint.darkened(0.3))


func _home_wall(shake: Vector2) -> void:
	var full := ready()
	var beat: float = 0.5 + 0.5 * sin(k.clock * 9.0)
	var x := (626.0 if side > 0 else 14.0) + shake.x
	if full:
		x += sin(k.clock * 60.0) * 1.2
	_strip(Rect2(x - 12.0, 22, 24, 298), WALL[k.rooms % 6])
	if crack < 0.08:
		return
	# Tuğlalar döküldükçe arkadaki karanlık ev görünür; içinden gözler bakar.
	var tall := 24.0 + 96.0 * crack
	var gap := PackedVector2Array()
	for i in 14:
		var a := TAU * i / 14.0
		var r := 0.72 + 0.28 * sin(i * 4.7)
		gap.append(Vector2(x + cos(a) * (3.0 + 9.0 * crack) * r, 190.0 + sin(a) * tall * r))
	k.draw_colored_polygon(gap, Color("2a1c40"))
	gap.append(gap[0])
	k.draw_polyline(gap, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, beat) if full else RetroUI.INK_BLACK, 3.0 if full else 2.0)
	for i in 3 + int(5.0 * crack):
		var from := Vector2(x, 190.0 + sin(i * 2.4) * tall * 0.8)
		var to := from + Vector2(-side * (8.0 + 26.0 * crack * absf(cos(i * 1.7))), sin(i * 5.1) * 22.0)
		k.draw_polyline(PackedVector2Array([from, from.lerp(to, 0.5) + Vector2(0, 5 if i % 2 == 0 else -5), to]), RetroUI.INK_BLACK, 2.0)
	if crack > 0.3 and fposmod(k.clock, 3.6) > 0.25:
		var look: Vector2 = (k.at - Vector2(x, 190)).normalized() * 2.0
		for m in 1 + int(crack * 2.99):
			var y: float = 190.0 + [0.0, -38.0, 36.0][m]
			for e: float in [-4.0, 4.0]:
				k.draw_circle(Vector2(x + e, y), 3.8, Color.WHITE)
				k.draw_circle(Vector2(x + e, y) + look * 0.7, 1.8, RetroUI.INK_BLACK)
	if full:
		for i in 3:
			var tip := Vector2(x - side * (34.0 + i * 16.0 - beat * 8.0), 190)
			var row := PackedVector2Array([tip + Vector2(-side * 8.0, -9), tip, tip + Vector2(-side * 8.0, 9)])
			k.draw_polyline(row, RetroUI.INK_BLACK, 7.0)
			k.draw_polyline(row, RetroUI.ACCENT_AMBER, 3.5)
		if k.mode != k.FLY:
			k.text(Vector2(320, 317), "DUVARI DEL: %s FIRLAT" % ("SAĞA" if side > 0 else "SOLA"), 14, RetroUI.ACCENT_AMBER)


## Komşunun dev köpeği: uyur, uyanınca kabarır.
func draw_giant(shake: Vector2) -> void:
	if mode == OFF or not _on_screen(giant.x, 150.0):
		return
	var at := giant + shake
	var puff := minf(1.0, awake * 5.0) if awake >= 0.0 else 0.0
	k.art._shadow(at + Vector2(0, 50), 64.0)
	k.stamp("gulle_kopek", 11, at + Vector2(0, sin(k.clock * (40.0 if puff > 0.0 else 2.0)) * 2.0), 2.3 + 0.7 * puff, Color.WHITE if puff > 0.0 else Color(0.72, 0.7, 0.9), 0.0, side > 0)
	if puff <= 0.0:
		for i in 3:
			var up := fposmod(k.clock * 0.6 + i / 3.0, 1.0)
			k.text(at + Vector2(40.0 + up * 26.0, -50.0 - up * 44.0), "Z", 10 + int(up * 10.0), Color(RetroUI.TEXT_LIGHT, 1.0 - up))
	else:
		k.text(at + Vector2(0, 92), "HAAAAAV!", 30, RetroUI.ACCENT_RED)


## Köpeğin üstüne yapışan mobilya topu.
func draw_ball(mid: Vector2, front: bool) -> void:
	for i in stuck.size():
		if (i % 3 == 0) == front:
			continue
		var item := stuck[i]
		var a: float = float(item.a) + k.spin
		var far: float = (9.0 + 0.9 * stuck.size()) * float(item.far)
		k.stamp("gulle_esya", item.n, mid + Vector2.from_angle(a) * far, 0.34 + 0.12 * minf(1.0, fat), Color.WHITE, a)


## Gergin tasma: köpekten bütün deliklerin içinden eve.
func draw_leash(shake: Vector2) -> void:
	var dots := PackedVector2Array([k.at + shake - Vector2(0, 10)])
	for i in range(holes.size() - 1, -1, -1):
		if (k.at.x - float(holes[i].x)) * side > 0.0:
			dots.append(Vector2(holes[i].x, holes[i].y) + shake)
	dots.append(Vector2(320, k.SPOTS[0].y + 30.0) + shake)
	var tremble := 3.0 if mode == SNAG else 1.0
	for i in dots.size():
		if i > 0:
			dots[i].y += sin(k.clock * 50.0 + i) * tremble
	k.draw_polyline(dots, RetroUI.INK_BLACK, 5.0)
	k.draw_polyline(dots, Color("e8434f").lightened(0.3 if mode == SNAG else 0.0), 2.4)


func draw_talk(shake: Vector2) -> void:
	if mode != GO:
		return
	for thing: Dictionary in k.things:
		if thing.has("talk") and not thing.gone and _on_screen(thing.at.x, -30.0):
			var words: String = thing.talk
			var wide := W3Kat.BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 10.0
			var at: Vector2 = (thing.at + shake + Vector2(0, -46)).round()
			k.box(Rect2(at - Vector2(wide * 0.5, 9), Vector2(wide, 14)), Color("fff6e4"))
			k.text(at + Vector2(0, 2), words, 9, RetroUI.INK_BLACK, true, 0)


## Tur göstergesi: tasmanın yettiği evler, delindikçe dolar.
func draw_panel() -> void:
	var wide := 26.0 * most + 10.0
	k.box(Rect2(320.0 - wide * 0.5, 27, wide, 24), Color(RetroUI.HEADER_DARK, 0.9))
	for i in most:
		var at := Vector2(320.0 - wide * 0.5 + 18.0 + 26.0 * i, 42)
		var got := i < house
		var tint := RetroUI.ACCENT_AMBER if got else Color("5c5574")
		k.draw_rect(Rect2(at + Vector2(-7, -3), Vector2(14, 9)), tint)
		k.draw_colored_polygon(PackedVector2Array([at + Vector2(-10, -3), at + Vector2(0, -12), at + Vector2(10, -3)]), tint.darkened(0.25))
		k.draw_rect(Rect2(at + Vector2(-2, 0), Vector2(4, 6)), RetroUI.INK_BLACK)
	if mode == GO and tours < 2 and k.mode == k.FLY:
		k.text(Vector2(320, 317), "FAREYLE SÜZÜL, DİREKTE BASILI TUT", 13, RetroUI.ACCENT_AMBER)
