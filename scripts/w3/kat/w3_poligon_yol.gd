extends RefCounted
## SALON YÜRÜYOR: iyi bir seriden sonra halı yürür, şövalye SLOP GİRİŞİ'nden içeri girer. Üç koridor, sonunda HEDEF USTA. Kendi kendine biter, kaybetmek yok.
## Her şey dünya mesafesiyle durur (dist = halının gittiği yol); ekrandaki derinlik z = at - dist. Nişan, mermi ve ödeme kattakiyle aynıdır (k).
## Her koridor başka numara verir: DEPO'da yandan sarkan CE-E!, TUVALET'te "DOLU" kapıyı vurmak VURMA YAZIYORDU, AKVARYUM'da baloncuk İNİŞ İZNİ YOK.
## Hedefin çemberini yalnız özel atış kırar. Kenarından uzanan slop'un cinsi kılıftaki silahlardan gelir ve şarjöre doğrudan girer; BÜYÜK atış iki çember kırar.

## Koridorlar: başladığı yer (dünya mesafesi), adı, dip rengi.
const HALLS: Array[Dictionary] = [
	{"id": "depo", "at": 8, "name": "DEPO", "dim": Color("241a18")},
	{"id": "tuvalet", "at": 22, "name": "TUVALET", "dim": Color("2c5a5a")},
	{"id": "akvaryum", "at": 36, "name": "AKVARYUM", "dim": Color("0a2a4c")},
	{"id": "hedef", "at": 50, "name": "USTA", "dim": Color("1c0c22")},
]
## Halı bu kadar yol alınca salonun dip kapısından geçer.
const GATE := 6.55
const WALL_AT := 57.0
## Hedefin durduğu uzaklık.
const STAND := 3.6
const SPEED := 2.1
const HALF := 560.0
const TALL := 520.0
## Hedefin merkezi ve kalan çembere göre yarıçapı.
const MID_Y := 165.0
const RADIUS: Array[float] = [150.0, 215.0, 285.0, 355.0]
const PATIENCE := 16.0
const FIRST_WAIT := 46.0
const GAP := 135.0
const STREAK := 12.0
## Seri tutamayan da görsün: süre dolduktan bu kadar sonra tek vuruş yeter.
const GRACE := 18.0
const LAUGHS: Array[String] = ["GIDIKLANDIM!", "TIN TIN TIN!", "O NE, SİNEK Mİ?", "ÖZELİ YOK MU BUNUN?"]
const PAINS: Array[String] = ["AY! O ÖZELDİ!", "ÇEMBERİM!", "TAKSİDİ BİTMEMİŞTİ!"]

var k: Node2D
var active := false
var dist := 0.0
var speed := 0.0
var wait := FIRST_WAIT
var rings := 3
## Kaç kez yürüdü, kaç kez kırdı (ölçüm ve test).
var rides := 0
var wins := 0
var opened := false
## {kind: "yigin" / "kabin", x, at, half, tall, open, shut, foe, tone}
var props: Array[Dictionary] = []
var _next := 0.0
var _stay := 0.0
var _seen_specials := 0
var _hit_in := -1.0
var _hit_big := false
var _peek_wait := 0.0
var _ouch := 0.0
var _laugh := 0.0
var _hall := -1
var _darts: Array[Vector2] = []
## Koridordan salona dönerken inen karanlık.
var veil := 0.0


func fog() -> Color:
	return k.C_FOG if not inside() else HALLS[clampi(_hall, 0, 3)].dim


## Halı hareket halinde ve koridorda mıyız (salonun kendisi artık çizilmez)?
func inside() -> bool:
	return active and dist >= GATE


## Salonun dip duvarı ne kadar yaklaştı?
func push() -> float:
	return minf(dist, GATE) if active else 0.0


## Hedefin karşısında duruyoruz.
func facing() -> bool:
	return active and not opened and dist >= WALL_AT - STAND - 0.05


func radius() -> float:
	return RADIUS[clampi(rings, 0, 3)]


# ---------------------------------------------------------------- başla, bitir

func ready() -> bool:
	return not active and k.event < 0 and k.backwards <= 0.0 and not k.boss_on and not k.duel_on and k.down <= 0.0 and not k.wild() and k.wave_rest <= 0.0 and not k.dolap.busy() and k.dolap.tour.is_empty()


func start(at := 0.0) -> void:
	active = true
	rides += 1
	dist = at
	speed = 0.0 if at <= 0.0 else SPEED
	rings = 3
	opened = false
	props.clear()
	_darts.clear()
	_next = maxf(at, GATE) + 2.0
	_stay = 0.0
	_hit_in = -1.0
	_peek_wait = 0.0
	_ouch = 0.0
	_laugh = 0.0
	_hall = -1
	_seen_specials = k.dolap.specials
	k.bullets.clear()
	k.flock.clear()
	k.returning.clear()
	# Salondakiler yerinde kalır, yanlarından geçeriz.
	for foe: Object in k.foes:
		foe.fight = 0.0
		foe.rival = null
		if not foe.held.is_empty():
			foe.gone = true
			k._say(foe.x, 220.0, foe.z, "BİZ BURADA İNELİM.", 1.4)
		foe.hatch = 0.0
		foe.mode = "gecer"
		foe.shot = 0.0
	if at >= GATE:
		k.foes.clear()
		k.stones.clear()
	k.shout("SALON YÜRÜYOR", RetroUI.ACCENT_AMBER)
	k.play("kapi", 0.7)
	k.play("ileri", 0.8)
	k.jolt(6.0, 0.5)
	k._say(k.px, 120.0, 1.0, "HALI NEREYE GİDİYOR?", 2.0)


func stop() -> void:
	if not active:
		return
	active = false
	wait = GAP * k.rush() * randf_range(0.9, 1.2)
	props.clear()
	k.foes.clear()
	k.bullets.clear()
	k.shots.clear()
	k.corpses.clear()
	k.balls.clear()
	k.stones.assign(k.PLINTHS)
	k.event_wait = maxf(k.event_wait, 7.0)
	k.spawn_wait = 0.0


## Bir kare. Yürümüyorsa sıradaki yürüyüşü bekler.
func step(delta: float) -> void:
	veil = maxf(0.0, veil - delta * 1.8)
	if not active:
		if k.wave_rest <= 0.0 and k.chain > 0.0:
			wait -= delta * k.event_pace()
		if wait <= 0.0 and k.chain >= (STREAK if wait > -GRACE else 1.0) and ready():
			start()
		return
	var before := dist
	if not opened:
		# Kapıya doğru hızlanır, sonunda hedefin önünde yumuşakça durur.
		var want := SPEED if dist > GATE else 4.6
		speed = move_toward(speed, want, delta * (2.6 if dist < GATE else 6.0))
		dist = minf(WALL_AT - STAND, dist + minf(speed, maxf(0.25, (WALL_AT - STAND - dist) * 2.2)) * delta)
	else:
		speed = move_toward(speed, 6.0, delta * 7.0)
		dist += speed * delta
		veil = clampf(1.0 - (WALL_AT - dist - 0.42) / 0.9, 0.0, 1.0)
	_scroll(dist - before)
	if before < GATE and dist >= GATE:
		k.play("kapi", 1.1)
		k.foes.clear()
		k.corpses.clear()
		k.stones.clear()
	var hall := -1
	for i in HALLS.size():
		if dist + 1.0 >= HALLS[i].at:
			hall = i
	if hall > _hall and dist >= GATE:
		_hall = hall
		if hall < 3:
			k.shout(HALLS[hall].name, [RetroUI.ACCENT_AMBER, k.C_PAPER, k.C_SPARK][hall])
		else:
			k.shout("HEDEF USTA", RetroUI.ACCENT_RED)
			k.play("ofke", 0.9)
	# Her yürüyüşte bir uçan kasa, akvaryumun başında.
	if before < HALLS[2].at - 3.0 and dist >= HALLS[2].at - 3.0:
		var crate: Object = k._spawn("kasa")
		crate.mode = "gecer"
		crate.x = randf_range(-150, 150)
		crate.y = 120.0
		crate.z = 6.8
	while dist >= GATE and _next < dist + 7.4 and _next < HALLS[3].at - 1.0:
		_station(_next)
		_next += 0.7 if k.foes.size() < 12 else 1.4
	_step_props(delta)
	_ouch = maxf(0.0, _ouch - delta)
	_laugh = maxf(0.0, _laugh - delta)
	if facing():
		_step_target(delta)
	elif opened and dist > WALL_AT - 0.42:
		stop()
		veil = 1.0
		k.play("al", 0.8)
		k._say(0.0, 250.0, 4.0, "AYNI SALON MU BU? EVET.", 2.2)
		for i in 4:
			var foe: Object = k._spawn("cikti")
			foe.z = 3.4 + i * 0.6


# Halı kayınca salondaki her şey bize doğru gelir; yanımızdan geçen gider, can yakmaz.
func _scroll(by: float) -> void:
	for foe: Object in k.foes:
		foe.z -= by
		if foe.z < 1.12:
			foe.gone = true
	for body: Dictionary in k.corpses:
		body.z = maxf(0.6, body.z - by)
	for coin: Dictionary in k.coins:
		coin.z -= by
		if coin.z < 1.2:
			coin.left = 99.0
	k.coins.assign(k.coins.filter(func(coin: Dictionary) -> bool: return coin.left < 90.0))
	if dist < GATE:
		for i in range(k.stones.size() - 1, -1, -1):
			k.stones[i].y -= by
			if k.stones[i].y < 1.1:
				k.stones.remove_at(i)
	props.assign(props.filter(func(prop: Dictionary) -> bool: return prop.at - dist > 0.75))


# ---------------------------------------------------------------- koridordakiler

func hall_at(at: float) -> int:
	var hall := 0
	for i in HALLS.size():
		if at >= HALLS[i].at:
			hall = i
	return hall


## Yolun kenarına bir şey koyar.
func _station(at: float) -> void:
	if at < HALLS[0].at + 0.6:
		return
	var side := 1.0 if int(at * 10.0) % 2 == 0 else -1.0
	if randf() < 0.3:
		side = -side
	match str(HALLS[hall_at(at)].id):
		"depo":
			var stack := {"kind": "yigin", "x": side * randf_range(300, 400), "at": at, "half": 105.0, "tall": 210.0, "open": 0.0, "shut": false, "foe": null, "tone": randi() % 4}
			props.append(stack)
			# Yandan ya da üstten sarkar; sandığın önünde bazen varil durur.
			var foe := _add(at + 0.06, stack.x, "sark")
			foe.goal = stack.x
			foe.way = -side
			foe.give = "siper"
			foe.up = randf() < 0.35
			foe.peek_z = randf_range(3.2, 5.2)
			stack.foe = foe
			if randf() < 0.3:
				var barrel: Object = k._spawn("varil")
				barrel.mode = "gecer"
				barrel.x = -side * randf_range(170, 330)
				barrel.z = at - dist + 0.4
		"tuvalet":
			if randf() < 0.28:
				# Tavandan sarkan.
				var bat := _add(at, randf_range(-170, 170), "gecer")
				bat.roof = true
				bat.y = TALL
				return
			var cabin := {"kind": "kabin", "x": side * 330.0, "at": at, "half": 100.0, "tall": 290.0, "open": 0.0, "shut": true, "foe": null, "tone": randi() % 4}
			var guest := _add(at + 0.08, cabin.x, "kabin")
			guest.sunk = 1.0
			guest.peek_z = randf_range(2.6, 4.4)
			cabin.foe = guest
			props.append(cabin)
		"akvaryum":
			if randf() < 0.25:
				for i in 3:
					var fish: Object = k._spawn("ray")
					fish.mode = "yuzer"
					fish.give = "hava"
					fish.way = side
					fish.y = randf_range(70, 240)
					fish.z = at - dist
					fish.x = -side * (650.0 + i * 190.0)
				return
			for i in 2:
				var foe := _add(at + i * 0.3, randf_range(-330, 330), "kabar")
				foe.y = randf_range(-60, 40)
				foe.give = "hava"
				foe.speed = randf_range(45, 85)


func _add(at: float, x: float, mode: String) -> Object:
	var kind: String = k._pick_kind()
	while kind in ["ray", "kedi", "yarasa", "portre"]:
		kind = k._pick_kind()
	var foe: Object = k._spawn(kind)
	foe.mode = mode
	foe.x = x
	foe.y = 0.0
	foe.z = at - dist
	foe.sunk = 0.0
	foe.roof = false
	foe.up = false
	foe.tall = minf(foe.tall, 165.0)
	foe.hp *= 0.75
	foe.full = foe.hp
	foe.shot = foe.shot if mode == "sark" else 0.0
	return foe


## Katın _step_foes'u yürüyüş kiplerini buraya sorar.
func step_foe(foe: Object, delta: float) -> void:
	match str(foe.mode):
		"sark":
			# Yığının ardından çıkar: goal yığının yeri, way hangi yana, up üstünden mi.
			foe.out = move_toward(foe.out, 1.0 if foe.z < foe.peek_z else 0.0, delta * 4.5)
			var ease_out: float = 1.0 - pow(1.0 - foe.out, 3.0)
			if foe.up:
				foe.x = foe.goal
				foe.y = ease_out * 170.0
			else:
				foe.x = foe.goal + foe.way * ease_out * 165.0
				foe.tilt = foe.way * 0.32 * ease_out
			foe.sunk = 0.0 if foe.out > 0.25 else 1.0
		"kabar":
			foe.y = minf(foe.y + foe.speed * delta, 260.0)
			foe.x += sin(foe.age * 1.7) * 70.0 * delta
			foe.tilt = sin(foe.age * 1.3) * 0.3
		"yuzer":
			foe.x += foe.way * 330.0 * delta
			foe.y += cos(foe.age * 3.0) * 50.0 * delta
			if absf(foe.x) > 760.0 and signf(foe.x) == foe.way:
				foe.gone = true
		"kenar":
			# Hedefin ardından uzanır: goal açı, up çıkıyor mu.
			foe.wait -= delta
			if foe.wait <= 0.0 and foe.up:
				foe.up = false
			foe.out = move_toward(foe.out, 1.0 if foe.up else 0.0, delta * 4.0)
			var far: float = lerpf(radius() * 0.5, radius() + 76.0, 1.0 - pow(1.0 - foe.out, 3.0))
			foe.x = cos(foe.goal) * far
			foe.y = MID_Y + sin(foe.goal) * far - foe.tall * 0.5
			foe.tilt = cos(foe.goal) * 0.3
			foe.sunk = 0.0 if foe.out > 0.35 else 1.0
			if not foe.up and foe.out <= 0.0:
				foe.gone = true


func _step_props(delta: float) -> void:
	for prop in props:
		if prop.kind != "kabin":
			continue
		var guest: Object = prop.foe
		if prop.shut and guest != null and guest.z < guest.peek_z:
			_open(prop, false)
		if not prop.shut:
			prop.open = move_toward(prop.open, 1.0, delta * 5.0)


## Kapı açılır. Vurularak açılırsa içerdeki VURMA YAZIYORDU sayılır.
func _open(prop: Dictionary, knocked: bool) -> void:
	prop.shut = false
	var guest: Object = prop.foe
	if guest == null or guest.gone:
		return
	guest.sunk = 0.0
	k.play("kapi", 1.5, 60, -5.0)
	if knocked:
		guest.give = "varil"
		guest.flash = 1.0
		k._say(guest.x, guest.tall, guest.z, ["DOLU DEDİK!", "KİLİTLİYDİ!", "KÂĞIT VAR MI?"].pick_random(), 1.0)


## Merminin yolundaki kapı, sandık ve hedef. true: mermi burada durur.
func blocks(at: Vector2, before: float, after: float, best: Object) -> bool:
	if not inside():
		return false
	for prop in props:
		var z: float = prop.at - dist
		if z < before or z > after or (best != null and best.z < z) or (prop.kind == "kabin" and not prop.shut):
			continue
		if _prop_area(prop).has_point(at):
			if prop.kind == "kabin":
				k.fx.word(at, "TAK TAK", k.C_PAPER, 9, 0.5)
				k.fx.burst(at, k.C_PAPER, 5, 90.0)
				_open(prop, true)
			else:
				k.fx.burst(at, RetroUI.CARDBOARD, 4, 80.0)
			return true
	var far := WALL_AT - dist
	if facing() and far >= before and far <= after and (best == null or best.z > far) and at.distance_to(center()) < radius() / far:
		if _darts.size() < 24:
			_darts.append((at - center()) * far)
		k.fx.word(at, "TIN", k.C_METAL, 8, 0.35)
		if _laugh <= 0.0:
			_laugh = 2.6
			k._say(-190.0, MID_Y + 200.0, far, LAUGHS.pick_random(), 1.6)
		return true
	return false


func _prop_area(prop: Dictionary) -> Rect2:
	var z: float = prop.at - dist
	var a: Vector2 = k._at(prop.x - prop.half, prop.tall, z)
	return Rect2(a, Vector2(prop.half * 2.0, prop.tall) / z)


# ---------------------------------------------------------------- HEDEF USTA

func center() -> Vector2:
	return k._at(0.0, MID_Y, maxf(0.3, WALL_AT - dist))


## Kılıftaki silahların cinsleri: hedefin kenarından bunlar uzanır.
func pool() -> Array:
	var all: Array = []
	for one: Dictionary in k.dolap.belt:
		if not one.is_empty():
			for cins: String in k.dolap.cins_of(one.kind):
				if cins not in all:
					all.append(cins)
	# Tek cinsle bile ikinci bir seçim olsun.
	if all.size() < 2:
		for cins: String in k.dolap.ORDER:
			if cins not in all:
				all.append(cins)
				break
	return all


func _step_target(delta: float) -> void:
	_stay += delta
	var made: int = k.dolap.specials
	if made > _seen_specials:
		_seen_specials = made
		_hit_in = 0.45
		_hit_big = k.dolap.last_big
	if _hit_in > 0.0:
		_hit_in -= delta
		if _hit_in <= 0.0:
			_crack(2 if _hit_big else 1)
			if opened:
				return
	var live := 0
	var used: Array = []
	for foe: Object in k.foes:
		if foe.mode == "kenar" and not foe.gone:
			live += 1
			used.append(foe.goal)
	_peek_wait -= delta
	if live < 3 and _peek_wait <= 0.0:
		_peek_wait = 0.35
		var spots := [PI * 0.96, PI * 0.04, PI * 1.2, -PI * 0.2, PI * 0.8, PI * 0.2].filter(func(spot: float) -> bool: return spot not in used)
		var foe := _add(WALL_AT + 0.08, 0.0, "kenar")
		var kinds := pool()
		foe.goal = spots.pick_random()
		foe.give = "cins:" + str(kinds[(rides + k.shot_count + live) % kinds.size()])
		foe.hp = k._might() * 0.4
		foe.full = foe.hp
		foe.up = true
		foe.wait = randf_range(2.6, 3.8)
		foe.tall = 150.0
	if _stay > PATIENCE:
		k._say(0.0, MID_Y, WALL_AT - dist, "SIKILDIM. GEÇ, GEÇ.", 1.6)
		_leave(false)


func _crack(many: int) -> void:
	var far := WALL_AT - dist
	var wide := radius() / far
	for i in 14:
		var way := Vector2.from_angle(i * TAU / 14.0)
		k.fx.burst(center() + way * wide, k.C_BAND if (rings + i) % 2 == 0 else k.C_PAPER, 4, 190.0)
	k.fx.ring(center(), RetroUI.ACCENT_AMBER, wide * 1.4, 0.45)
	rings = maxi(0, rings - many)
	_ouch = 0.7
	_darts.clear()
	k.jolt(8.0, 0.35)
	k.play("patla", 0.7)
	k.pay(center(), k._worth(3.0 * many), true)
	k.fx.word(center() - Vector2(0, 30), "İKİ ÇEMBER BİRDEN!" if many > 1 else "ÇEMBER KIRILDI!", RetroUI.ACCENT_AMBER, 15, 1.1)
	if rings > 0:
		k._say(-190.0, MID_Y + 200.0, far, PAINS.pick_random(), 1.8)
		return
	wins += 1
	k.note("usta", center())
	k.job("boss")
	k.pay(center(), k._worth(9.0), true)
	k.shout("USTA DELİNDİ: SİLAH BALONU", RetroUI.ACCENT_GREEN)
	k.play("basyapit_olum", 1.2)
	k.dolap.drop_box()
	_leave(true)


func _leave(_won: bool) -> void:
	opened = true
	rings = 0
	speed = 0.0
	for foe: Object in k.foes:
		if foe.mode == "kenar":
			foe.gone = true
			k.fx.burst(k._middle(foe), k.C_PAPER, 5)


# ---------------------------------------------------------------- çizim

func _wall(side: float, low: float, high: float, near: float, far: float, tint: Color) -> void:
	k.draw_colored_polygon(PackedVector2Array([k._at(side * HALF, high, far), k._at(side * HALF, high, near), k._at(side * HALF, low, near), k._at(side * HALF, low, far)]), tint)


func _flat(a: float, b: float, y: float, near: float, far: float, tint: Color) -> void:
	k.draw_colored_polygon(PackedVector2Array([k._at(a, y, far), k._at(b, y, far), k._at(b, y, near), k._at(a, y, near)]), tint)


func draw_hall() -> void:
	k.draw_rect(Rect2(-12, -12, 664, 384), fog())
	var first := int(floorf(dist))
	for i in range(12, -1, -1):
		var at := first + i
		if at >= int(WALL_AT):
			continue
		var near := maxf(0.62, at - dist)
		var far := at + 1.0 - dist
		if far - near < 0.03:
			continue
		var hall := hall_at(at)
		_draw_part(hall, at, near, far)
		_draw_carpet(at, near, far)
		if at == int(HALLS[hall].at) and at - dist > 0.7:
			_draw_arch(hall, at - dist)
	var fade := clampf(1.0 - (dist - GATE) / 1.4, 0.0, 1.0)
	if fade > 0.0:
		k.draw_rect(Rect2(-12, 22, 664, 350), Color(Color("0d0814"), fade))


# Bir adımlık koridor parçası. Uzaktaki dip rengine karışır.
func _draw_part(hall: int, at: int, near: float, far: float) -> void:
	var dim: Color = HALLS[hall].dim
	var mist := clampf((near - 1.0) / 11.0, 0.0, 0.92)
	var odd := at % 2 == 0
	match hall:
		0:
			_flat(-HALF, HALF, 0.0, near, far, Color("6a5140" if odd else "5e4738").lerp(dim, mist))
			_flat(-HALF, HALF, TALL, near, far, Color("2e221e").lerp(dim, mist))
			if odd:
				_flat(-60, 60, TALL - 4.0, near, lerpf(near, far, 0.6), Color("ffdf9a").lerp(dim, mist))
			for side: float in [-1.0, 1.0]:
				_wall(side, 0.0, TALL, near, far, Color("3d2d27").lerp(dim, mist))
				for row in 3:
					var y := 20.0 + row * 160.0
					# Raftaki koliler.
					for n in 2:
						var tone := posmod(at * 7 + row * 5 + n * 3 + int(side), 5)
						if tone == 4:
							continue
						var a := lerpf(near, far, 0.06 + n * 0.48)
						var b := lerpf(near, far, 0.46 + n * 0.48)
						_wall(side, y + 12.0, y + 78.0 + tone * 14.0, a, b, [RetroUI.CARDBOARD, Color("a8763f"), Color("6f7fa0"), Color("a04a3a")][tone].lerp(dim, mist))
					_wall(side, y, y + 13.0, near, far, Color("c98a34").darkened(0.2).lerp(dim, mist))
				_wall(side, 0.0, TALL, near, lerpf(near, far, 0.05), Color("1c1412").lerp(dim, mist))
		1:
			_flat(-HALF, HALF, 0.0, near, far, Color("d6ece4").lerp(dim, mist))
			for n in 6:
				if (n + at) % 2 == 0:
					_flat(-HALF + n * HALF / 3.0, -HALF + (n + 1) * HALF / 3.0, 0.0, near, far, Color("4f9a94").lerp(dim, mist))
			_flat(-HALF, HALF, TALL, near, far, Color("a8d4cc").lerp(dim, mist))
			if odd:
				var lit := 0.0 if sin(k.clock * 23.0 + at * 5.0) > -0.86 else 0.5
				_flat(-150, 150, TALL - 4.0, near, lerpf(near, far, 0.5), Color("ffffe8").darkened(lit).lerp(dim, mist))
			for side: float in [-1.0, 1.0]:
				_wall(side, 0.0, TALL, near, far, Color("9ccfc6" if odd else "90c4bb").lerp(dim, mist))
				_wall(side, 0.0, 34.0, near, far, Color("2f6e6c").lerp(dim, mist))
				_wall(side, 200.0, 216.0, near, far, Color("e8604e").lerp(dim, mist))
				if odd:
					# Ayna ve lavabo.
					_wall(side, 250.0, 420.0, lerpf(near, far, 0.12), lerpf(near, far, 0.88), Color("2f6e6c").lerp(dim, mist))
					_wall(side, 262.0, 408.0, lerpf(near, far, 0.18), lerpf(near, far, 0.82), Color("dff8ff").lerp(dim, mist))
					_wall(side, 120.0, 170.0, lerpf(near, far, 0.2), lerpf(near, far, 0.8), Color.WHITE.lerp(dim, mist))
		2:
			_flat(-HALF, HALF, 0.0, near, far, Color("1d5a78" if odd else "194f6c").lerp(dim, mist))
			_flat(-HALF, HALF, TALL, near, far, Color("3fa8c8").lerp(dim, mist))
			var ray := HALF * 0.9 * sin(k.clock * 0.6 + at * 1.7)
			_flat(ray - 50.0, ray + 40.0, TALL - 2.0, near, far, Color("8fe4f0").lerp(dim, mist))
			_flat(-ray * 0.8 - 40.0, -ray * 0.8 + 50.0, 1.0, near, far, Color(0.6, 0.95, 1.0, 0.16 * (1.0 - mist)))
			for side: float in [-1.0, 1.0]:
				_wall(side, 0.0, TALL, near, far, Color("1f78a4").lerp(dim, mist))
				_wall(side, TALL * 0.55, TALL, near, far, Color("2e94bc").lerp(dim, mist))
				# Camın ardı: yosun ve bize bakan koca balıklar.
				var sway := 0.1 * sin(k.clock * 1.4 + at)
				_wall(side, 0.0, 120.0 + 50.0 * (at % 3), lerpf(near, far, 0.3 + sway), lerpf(near, far, 0.42 + sway), Color("1f8a5c").lerp(dim, mist))
				if posmod(at + int(side), 3) == 0 and near > 0.9:
					var mid := (near + far) * 0.5
					var spot: Vector2 = k._at(side * HALF, 290.0 + 60.0 * sin(k.clock * 0.9 + at), mid)
					k.stamp("mp3", int(k.clock * 5.0 + at) % 6, spot, 7.0 / mid, Color(0.32, 0.62, 0.8).lerp(dim, mist), 0.0, side > 0.0)
				_wall(side, 0.0, TALL, near, lerpf(near, far, 0.09), Color("0c2036").lerp(dim, mist))
				_wall(side, 0.0, 30.0, near, far, Color("0c2036").lerp(dim, mist))
			_flat(-HALF, HALF, TALL, near, lerpf(near, far, 0.09), Color("0c2036").lerp(dim, mist))
		_:
			_flat(-HALF, HALF, 0.0, near, far, Color("4a2030" if odd else "401a2a").lerp(dim, mist))
			_flat(-HALF, HALF, TALL, near, far, Color("1a0c20"))
			for side: float in [-1.0, 1.0]:
				_wall(side, 0.0, TALL, near, far, Color("7a1f34").lerp(dim, mist * 0.6))
				for n in 3:
					_wall(side, 0.0, TALL, lerpf(near, far, n * 0.33), lerpf(near, far, n * 0.33 + 0.12), Color("a02c44").lerp(dim, mist * 0.6))


# Yürüyen halı: bütün koridorlarda altımızda.
func _draw_carpet(at: int, near: float, far: float) -> void:
	var mist := clampf((near - 1.0) / 12.0, 0.0, 0.9)
	var dim: Color = HALLS[hall_at(at)].dim
	_flat(-168.0, 168.0, 0.0, near, far, k.C_CARPET_EDGE.lerp(dim, mist))
	_flat(-146.0, 146.0, 0.0, near, far, (k.C_CARPET if at % 2 == 0 else k.C_CARPET.darkened(0.12)).lerp(dim, mist))
	var tip := lerpf(near, far, 0.25)
	var mid := lerpf(near, far, 0.6)
	var back := lerpf(near, far, 0.9)
	k.draw_colored_polygon(PackedVector2Array([k._at(0, 0, back), k._at(86, 0, mid), k._at(86, 0, tip), k._at(0, 0, lerpf(near, far, 0.55)), k._at(-86, 0, tip), k._at(-86, 0, mid)]), k.C_CARPET.lightened(0.22).lerp(dim, mist))


# Koridorun başındaki kapı kasası ve tabelası.
func _draw_arch(hall: int, z: float) -> void:
	var tint: Color = [k.C_CARPET_EDGE, Color("e8604e"), Color("0c2036"), k.C_BAND][hall]
	var a: Vector2 = k._at(-HALF, TALL, z)
	var b: Vector2 = k._at(HALF, 0.0, z)
	var post := 46.0 / z
	for x: float in [a.x, b.x - post]:
		k.draw_rect(Rect2(x, a.y, post, b.y - a.y).grow(1.0), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(x, a.y, post, b.y - a.y), tint)
	var beam := Rect2(a.x, a.y, b.x - a.x, 92.0 / z)
	k.draw_rect(beam.grow(1.0), RetroUI.INK_BLACK)
	k.draw_rect(beam, tint.darkened(0.15))
	var size := clampi(int(62.0 / z), 6, 40)
	if size > 7:
		k.text(Vector2(beam.get_center().x, beam.end.y - 20.0 / z), HALLS[hall].name, size, k.C_PAPER)


## Derinlik sırasına girecekler: k._draw_things bunları slop'larla birlikte dizer.
func things() -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	for prop in props:
		var z: float = prop.at - dist
		if prop.kind == "kabin":
			all.append({"z": z + 0.14, "what": 7, "item": prop})
		all.append({"z": z, "what": 8, "item": prop})
	if WALL_AT - dist < 12.0:
		all.append({"z": WALL_AT - dist + 0.3, "what": 9, "item": self})
		all.append({"z": WALL_AT - dist, "what": 10, "item": self})
	return all


## Tuvalet kabininin içi (slop'un arkası).
func draw_back(prop: Dictionary) -> void:
	var area := _prop_area(prop)
	k.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	k.draw_rect(area, Color("2f6e6c").lerp(HALLS[1].dim, 0.25))
	k.draw_rect(Rect2(area.position + area.size * Vector2(0.3, 0.42), area.size * Vector2(0.4, 0.3)), Color("e8f4f0"))
	k.draw_rect(Rect2(area.position + area.size * Vector2(0.22, 0.7), area.size * Vector2(0.56, 0.3)), Color.WHITE)


func draw_front(prop: Dictionary) -> void:
	var area := _prop_area(prop)
	var z: float = prop.at - dist
	var mist: Color = k._fog(z)
	if prop.kind == "yigin":
		# Koridora bakan yan yüz.
		var side := signf(prop.x)
		var edge: float = prop.x - side * prop.half
		k.draw_colored_polygon(PackedVector2Array([k._at(edge, prop.tall, z), k._at(edge, prop.tall, z + 0.45), k._at(edge, 0, z + 0.45), k._at(edge, 0, z)]), RetroUI.CARDBOARD.darkened(0.55) * mist)
		k.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
		for row in 2:
			for n in 2:
				var tone: int = (prop.tone + row * 2 + n) % 4
				var box := Rect2(area.position + area.size * Vector2(0.5 * n, 0.5 * row), area.size * 0.5)
				k.draw_rect(box, [RetroUI.CARDBOARD, RetroUI.CARDBOARD.darkened(0.15), RetroUI.WOOD, RetroUI.CARDBOARD.lightened(0.12)][tone] * mist)
				k.draw_rect(Rect2(box.position + box.size * Vector2(0.4, 0), box.size * Vector2(0.2, 1)), RetroUI.PANEL_BEIGE.darkened(0.15) * mist)
				k.draw_rect(box, RetroUI.INK_BLACK, false, 1.0)
		if z < 3.4:
			k.text(area.get_center() + Vector2(0, 14.0 / z), "KIRILMAZ", clampi(int(26.0 / z), 7, 20), RetroUI.ACCENT_RED, true, 2)
		return
	# Kabin: kasa hep durur, kapı açılınca dışa savrulur.
	var post := 14.0 / z
	for x: float in [area.position.x, area.end.x - post]:
		k.draw_rect(Rect2(x, area.position.y, post, area.size.y), Color("e8604e") * mist)
	k.draw_rect(Rect2(area.position, Vector2(area.size.x, post * 1.4)), Color("e8604e") * mist)
	var gap := 40.0 / z
	if prop.open < 1.0 or not prop.shut:
		var wide: float = (area.size.x - post * 2.0) * lerpf(1.0, 0.16, prop.open)
		var lift: float = 22.0 / z * prop.open
		var left: bool = prop.x > 0.0
		var hinge: float = area.end.x - post if left else area.position.x + post
		var tip: float = hinge - wide if left else hinge + wide
		var door := PackedVector2Array([Vector2(hinge, area.position.y + post), Vector2(tip, area.position.y + post - lift), Vector2(tip, area.end.y - gap + lift), Vector2(hinge, area.end.y - gap)])
		k.draw_colored_polygon(door, Color("f2c14e") * mist)
		door.append(door[0])
		k.draw_polyline(door, RetroUI.INK_BLACK, 1.5)
		if prop.shut:
			var lock := Rect2(area.get_center() - Vector2(38, 20) / z, Vector2(76, 34) / z)
			k.draw_rect(lock.grow(1.0), RetroUI.INK_BLACK)
			k.draw_rect(lock, k.C_BAND)
			if z < 4.6:
				k.text(lock.get_center() + Vector2(0, 9.0 / z), "DOLU", clampi(int(28.0 / z), 6, 22), k.C_PAPER, true, 0)
			# Kapının altından görünen gözler.
			var eye := Vector2(area.get_center().x, area.end.y - gap * 0.5)
			if sin(k.clock * 2.0 + prop.at) > -0.8:
				for way: float in [-1.0, 1.0]:
					k.draw_circle(eye + Vector2(way * 11.0 / z, 0), maxf(1.0, 6.0 / z), RetroUI.ACCENT_AMBER)


## Hedefin ardındaki duvar.
func draw_end() -> void:
	var z := maxf(0.42, WALL_AT - dist)
	var a: Vector2 = k._at(-HALF, TALL, z)
	var b: Vector2 = k._at(HALF, 0, z)
	k.draw_rect(Rect2(a, b - a), Color("5a1830"))
	for i in 9:
		var x := lerpf(a.x, b.x, i / 9.0)
		k.draw_rect(Rect2(x, a.y, (b.x - a.x) / 18.0, b.y - a.y), Color("7a2440"))
	k.draw_rect(Rect2(a.x, b.y - 40.0 / z, b.x - a.x, 40.0 / z), k.C_CARPET_EDGE.darkened(0.3))
	# Projektörler.
	for side: float in [-1.0, 1.0]:
		var lamp: Vector2 = k._at(side * 520.0, TALL - 10.0, z)
		var mid: Vector2 = k._at(0.0, MID_Y, z)
		var off := Vector2(0, 330.0 / z)
		k.draw_colored_polygon(PackedVector2Array([lamp, mid - off, mid + off]), Color(1.0, 0.86, 0.55, 0.07 + 0.02 * sin(k.clock * 3.0 + side)))


## HEDEF USTA'nın kendisi; delinince ardındaki karanlık.
func draw_target() -> void:
	var z := maxf(0.42, WALL_AT - dist)
	var at: Vector2 = k._at(0.0, MID_Y, z)
	if opened:
		k.draw_circle(at, (RADIUS[0] + 22.0) / z, k.C_CARPET_EDGE)
		k.draw_circle(at, RADIUS[0] / z, Color("0d0814"))
		return
	var shake := Vector2(sin(k.clock * 70.0), cos(k.clock * 61.0)) * 5.0 * _ouch
	at += shake
	var wide := radius() / z
	k._oval(k._at(0.0, 0.0, z), Vector2(wide * 0.9, wide * 0.14), Color(0, 0, 0, 0.4))
	# Ayaklar.
	for side: float in [-1.0, 1.0]:
		var foot: Vector2 = k._at(side * 90.0, 0.0, z)
		k.draw_line(at + Vector2(side * 60.0 / z, 40.0 / z), foot, RetroUI.INK_BLACK, 24.0 / z)
		k.draw_line(at + Vector2(side * 60.0 / z, 40.0 / z), foot, k.C_PAPER, 14.0 / z)
		k.draw_rect(Rect2(foot + Vector2(-30, -16) / z, Vector2(60, 20) / z).grow(1.0), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(foot + Vector2(-30, -16) / z, Vector2(60, 20) / z), RetroUI.WOOD)
	k.draw_circle(at, wide + 2.5, RetroUI.INK_BLACK)
	for ring in range(rings, -1, -1):
		var r := RADIUS[ring] / z
		k.draw_circle(at, r, k.C_BAND if ring % 2 == 1 else k.C_PAPER)
		k.draw_arc(at, r, 0, TAU, 40, RetroUI.INK_BLACK, 1.5)
		if ring > 0:
			# Kırılacak çemberin perçinleri.
			for i in 6:
				k.draw_circle(at + Vector2.from_angle(i * TAU / 6.0 + ring * 0.5) * (r - 24.0 / z), maxf(1.5, 7.0 / z), k.C_METAL)
	for dart in _darts:
		if dart.length() < radius():
			k.draw_rect(Rect2(at + dart / z - Vector2(1.5, 1.5), Vector2(3, 3)), RetroUI.INK_BLACK)
	# Yüz: gözleri nişanı izler.
	for side: float in [-1.0, 1.0]:
		var eye := at + Vector2(side * 54.0, -32.0) / z
		k.draw_circle(eye, 40.0 / z + 1.5, RetroUI.INK_BLACK)
		k.draw_circle(eye, 40.0 / z, Color.WHITE)
		if _ouch > 0.0:
			k.draw_line(eye - Vector2(18, 10 * side) / z, eye + Vector2(18, 10 * side) / z, RetroUI.INK_BLACK, 3.0)
		else:
			k.draw_circle(eye + (k.pad.aim - eye).limit_length(20.0 / z), 16.0 / z, RetroUI.INK_BLACK)
	var mouth := at + Vector2(0, 66.0 / z)
	if _ouch > 0.0:
		k.draw_circle(mouth, 24.0 / z, RetroUI.INK_BLACK)
		k.draw_circle(mouth + Vector2(0, 7.0 / z), 13.0 / z, k.C_BAND)
	else:
		k.draw_arc(mouth - Vector2(0, 14.0 / z), 30.0 / z, 0.3, PI - 0.3, 12, RetroUI.INK_BLACK, 3.0)
	# Bıyık.
	for side: float in [-1.0, 1.0]:
		k.draw_colored_polygon(PackedVector2Array([at + Vector2(0, 20) / z, at + Vector2(side * 50, 28) / z, at + Vector2(side * 88, 4) / z, at + Vector2(side * 44, 52) / z]), Color("3a2418"))


## Üstte koridorun adı ve kalan yol, hedefin altında ne yapılacağı.
func draw_hud() -> void:
	var words := "SALON YÜRÜYOR"
	if _hall >= 0:
		words = HALLS[_hall].name if _hall < 3 else "HEDEF USTA: %d ÇEMBER" % rings
	k.text(Vector2(320, 42), words, 10, RetroUI.ACCENT_AMBER)
	k.gauge(Rect2(230, 45, 180, 4), clampf(dist / (WALL_AT - STAND), 0.0, 1.0), RetroUI.ACCENT_AMBER)
	for hall in HALLS:
		k.draw_rect(Rect2(230.0 + 180.0 * hall.at / (WALL_AT - STAND) - 1.0, 43, 2, 8), RetroUI.INK_BLACK)
	if not facing():
		return
	var full: bool = k.dolap.mag.size() >= 2
	var line := "ŞİMDİ ATEŞ ET: ÖZEL ATIŞ ÇEMBER KIRAR!" if full else ("BİR RENKLİ SLOP DAHA VUR" if k.dolap.mag.size() == 1 else "KENARDAN UZANAN SLOP'LARI VUR: ŞARJÖR DOLAR")
	var wide: float = k.BOLD.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 16.0
	var area := Rect2(roundf(320.0 - wide * 0.5), 246, wide, 16)
	k.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	k.draw_rect(area, RetroUI.ACCENT_AMBER if not full or int(k.clock * 8.0) % 2 == 0 else k.C_PAPER)
	k.text(Vector2(320, 258), line, 10, RetroUI.INK_BLACK, true, 0)
