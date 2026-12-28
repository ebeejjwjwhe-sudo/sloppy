extends RefCounted
## ALTI PARMAK SERBEST'in DEV'i: ringdekiler üst üste çıkar, tek adam olur. Kafası, iki kolu, iki bacağı ayrı güreşçilerdir.
## Bir ucundan tut (elinle ya da zincirin eldiveniyle), çek, kopar: parça zincirine eklenir. Vurdukça gevşer, kendi de dökülür.
## Eksilen parça yürüyüşünü değiştirir: iki bacak yürür, tek bacak zıplar, bacaksız sürünür, yalnız kafası kalan yuvarlanır. Çizim w3_gures_cizim.gd.

const Ekip := preload("res://scripts/w3/kat/w3_gures_ekip.gd")
const HEAD := 0
const PARTS: Array[String] = ["KAFA", "KOL", "KOL", "BACAK", "BACAK"]
## Omuz, kalça ve boynun gövdeye göre yeri.
const ROOTS: Array[Vector2] = [Vector2(0, -30), Vector2(-36, -16), Vector2(36, -16), Vector2(-20, 26), Vector2(20, 26)]
const LAST: Array[String] = ["dev_kafa", "dev_kol", "dev_kol", "dev_bacak", "dev_bacak"]
const BUILD := 1.9
const STAY := 26.0
const SEG := 42.0

var k: Node2D
## Ayakta mı (kurulurken de)?
var on := false
var t := 0.0
var left := 0.0
var at := Vector2(320, 190)
var vel := Vector2.ZERO
var face := 1.0
var turn := 0.0
var wobble := 0.0
var loose := 0.0
var hurt := 0.0
var walk := 0.0
## Gövdedekiler ve parçalar: {part, men, pts (kökten uca), on}
var core: Array = []
var limbs: Array[Dictionary] = []
## Hangi parçayı çekiyoruz (-1 yok), ne kadar gerildi (1'de kopar).
var grip := -1
var strain := 0.0
## Bu ziyarette kaç dev geldi?
var came := 0


func ready() -> bool:
	return on and t >= BUILD


func remain() -> int:
	return limbs.filter(func(limb: Dictionary) -> bool: return limb.on).size()


func has(part: int) -> bool:
	return on and limbs[part].on


func legs() -> int:
	return int(has(3)) + int(has(4))


func clear() -> void:
	on = false
	grip = -1
	core.clear()
	limbs.clear()


# ---------------------------------------------------------------- kuruluş

## Kollar ve bacaklar, oyuncunun daha görmediği karışımlardan seçilir.
func _plan() -> Array:
	var kinds: Array = range(10).filter(func(kind: int) -> bool: return (Ekip.PAIRS[kind][1] if kind < 6 else kind - 6) < k._open)
	kinds.shuffle()
	var fresh: Array = kinds.filter(func(kind: int) -> bool: return not k.game.progress.dex.has("gures:" + Ekip.entry_of(kind)))
	kinds = fresh + kinds.filter(func(kind: int) -> bool: return not kind in fresh)
	var out: Array = [[randi() % int(k._open)]]
	for i in 4:
		var kind: int = kinds[i % kinds.size()]
		out.append((Ekip.PAIRS[kind] as Array).duplicate() if kind < 6 else [kind - 6, kind - 6])
	return out


## Ringdekiler koşup tırmanır; eksik olan tribünden atlar.
func build() -> void:
	clear()
	on = true
	came += 1
	t = 0.0
	left = STAY
	at = Vector2(320, k.land(320.0) - 106.0)
	vel = Vector2.ZERO
	turn = 0.0
	wobble = 0.0
	loose = 0.0
	strain = 0.0
	face = 1.0 if randf() < 0.5 else -1.0
	var free: Array = k.men.filter(func(man: Dictionary) -> bool: return man.kind == "guresci" and float(man.size) < 1.3)
	var order := 0
	for plan: Array in _plan():
		var team: Array = []
		for want: int in plan:
			team.append(_climber(free, want, order))
			order += 1
		limbs.append({"part": limbs.size(), "men": team, "pts": [], "on": true, "end": at})
	for i in 5:
		core.append(_climber(free, -1, i))
	k.men = k.men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	for limb: Dictionary in limbs:
		limb.end = _goal(limb)
	_pose(1.0)
	k.shout("ÜST ÜSTE ÇIKIYORLAR!", RetroUI.ACCENT_AMBER)
	k.play("kaydir", 0.6)


func _climber(free: Array, want: int, order: int) -> Dictionary:
	var pick := -1
	for i in free.size():
		if want < 0 or int(free[i].t) == want:
			pick = i
			break
	var man: Dictionary
	if pick >= 0:
		man = free.pop_at(pick)
	else:
		man = k._man(Vector2(-20.0 if order % 2 == 0 else 660.0, 210.0), {"state": 1, "t": randi() % int(k._open) if want < 0 else want})
	man.gone = true
	man.size = 1.0
	man.from = man.at
	man.late = 0.1 * order
	return man


# ---------------------------------------------------------------- duruş

func root(part: int) -> Vector2:
	return at + ROOTS[part].rotated(turn)


func long(limb: Dictionary) -> float:
	var sum := 0.0
	for man: Dictionary in limb.men:
		sum += SEG * (1.25 if int(man.t) == 1 else 1.0)
	return sum


## Parçanın ucu nereye gitmek istiyor?
func _goal(limb: Dictionary) -> Vector2:
	var part: int = limb.part
	var from := root(part)
	var side := -1.0 if part in [1, 3] else 1.0
	var reach := long(limb)
	if part == HEAD:
		return from + Vector2(5.0 * sin(t * 3.0) + 7.0 * wobble * sin(t * 30.0), -reach).rotated(turn)
	if part >= 3:
		if legs() == 1:
			# Tek bacak ortaya geçer, yay gibi kısalır.
			return Vector2(at.x + 8.0 * sin(walk), minf(at.y + 26.0 + reach, k.land(at.x) - 4.0))
		var phase := sin(walk + (0.0 if part == 3 else PI))
		var x := at.x + side * 28.0 + face * 24.0 * cos(walk + (0.0 if part == 3 else PI))
		return Vector2(x, k.land(x) - 4.0 - 20.0 * maxf(0.0, phase))
	if legs() == 0 and has(HEAD) or legs() == 0 and int(has(1)) + int(has(2)) > 0:
		# Kollarıyla sürünür.
		var phase := sin(walk + (0.0 if part == 1 else PI))
		var x := at.x + side * 40.0 + face * 38.0 * cos(walk + (0.0 if part == 1 else PI))
		return Vector2(x, k.land(x) - 6.0 - 46.0 * maxf(0.0, phase))
	if not has(HEAD):
		# Kafasını arıyor: önünü yoklar.
		return from + Vector2(side * 50.0 + 26.0 * cos(t * 5.0 + side), -10.0 + 34.0 * sin(t * 6.0 + side))
	if t >= BUILD and _near_arm() == part:
		# Tokalaşmak için elini uzatır.
		return from + (k.tail() - from).limit_length(reach * 0.92)
	return from + Vector2(side * 46.0, -44.0 + 16.0 * sin(t * 4.0 + side))


func _near_arm() -> int:
	var tip: Vector2 = k.tail()
	if tip.distance_to(at) > 210.0:
		return -1
	if has(1) and (not has(2) or tip.x < at.x):
		return 1
	return 2 if has(2) else -1


## Köküyle ucu arasında dirsek: çok uzaksa lastik gibi düz gerilir.
func _pose(share: float) -> void:
	for limb: Dictionary in limbs:
		if not limb.on:
			continue
		var part: int = limb.part
		if part != grip:
			limb.end = (limb.end as Vector2).lerp(_goal(limb), share)
		var from := root(part)
		var end: Vector2 = limb.end
		if limb.men.size() == 1:
			limb.pts = [from, end]
			continue
		var half := long(limb) * 0.5
		var gap := end - from
		var bend := sqrt(maxf(0.0, half * half - gap.length_squared() * 0.25))
		var side := -1.0 if part in [1, 3] else 1.0
		var out := gap.orthogonal().normalized() if gap.length() > 1.0 else Vector2.RIGHT
		if out.x * side < 0.0:
			out = -out
		limb.pts = [from, from + gap * 0.5 + out * minf(bend, 26.0), end]


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	if not on:
		return
	t += delta
	hurt = maxf(0.0, hurt - delta)
	wobble = maxf(0.0, wobble - delta * 1.6)
	if t < BUILD:
		if t + delta >= BUILD:
			k.shout("ADAMDAN DEV OLDU!", RetroUI.ACCENT_RED)
			k.play("cokus", 0.7)
			k.jolt(7.0, 0.35)
			_hop(at, 400.0, 300.0)
		return
	left -= delta
	if left <= 0.0 and grip < 0:
		k.shout("YORULDULAR, İNDİLER", RetroUI.TEXT_LIGHT)
		fall(false)
		return
	_move(delta)
	_pose(1.0 - exp(-13.0 * delta))


func _move(delta: float) -> void:
	var ground: float = k.land(at.x)
	vel.x *= exp(-3.0 * delta)
	var speed := 0.0
	var arms := int(has(1)) + int(has(2))
	match legs():
		2:
			var was := walk
			walk += delta * 3.4
			speed = 30.0
			at.y = lerpf(at.y, ground - 106.0 + 4.0 * absf(sin(walk)), 1.0 - exp(-9.0 * delta))
			turn = lerp_angle(turn, 0.06 * sin(walk) + 0.4 * wobble * sin(t * 22.0), 1.0 - exp(-12.0 * delta))
			if floori(was / PI) != floori(walk / PI):
				k.jolt(2.0, 0.1)
				k.play("kon", 0.6, 90, -4.0)
				_hop(Vector2(at.x, ground), 90.0, 190.0)
		1:
			# Tek bacak: yaylı sopa gibi zıplar.
			walk += delta * 3.0
			speed = 95.0
			vel.y += 900.0 * delta
			at.y += vel.y * delta
			turn = lerp_angle(turn, 0.22 * sin(walk * 1.7), 1.0 - exp(-8.0 * delta))
			if at.y > ground - 84.0 and vel.y > 0.0:
				at.y = ground - 84.0
				vel.y = -390.0
				k.jolt(4.0, 0.15)
				k.play("zipla", 0.6, 90)
				_hop(Vector2(at.x, ground), 130.0, 260.0)
		_:
			vel.y += 900.0 * delta
			at.y = minf(at.y + vel.y * delta, ground - 36.0)
			if at.y >= ground - 37.0:
				vel.y = 0.0
			if arms > 0:
				walk += delta * (5.0 if arms == 2 else 3.6)
				speed = 74.0 * maxf(0.0, sin(walk * 2.0))
				turn = lerp_angle(turn, face * 0.35 + 0.1 * sin(walk * 2.0), 1.0 - exp(-7.0 * delta))
			else:
				# Yalnız kafa: gövde top gibi yuvarlanır.
				speed = 165.0
				if grip < 0:
					turn = wrapf(turn + face * 165.0 / 42.0 * delta, -PI, PI)
				_hop(at, 62.0, 240.0)
	if grip >= 0:
		speed *= 0.15
	if not has(HEAD) and randf() < delta * 0.7:
		face = -face
	at.x += (face * speed + vel.x + k.tilt * 160.0) * delta
	if at.x < 120.0 and face < 0.0 or at.x > 520.0 and face > 0.0:
		face = -face
		if legs() == 0 or not has(HEAD):
			k.art.twang(at.x)
			k.play("yapis", 0.7, 140, -5.0)
	at.x = clampf(at.x, 104.0, 536.0)


## Ayağının yanındakiler hoplar. Para vermez, ringden de atmaz.
func _hop(where: Vector2, wide: float, force: float) -> void:
	for man: Dictionary in k.men:
		if int(man.state) == 0 and absf(man.at.x - where.x) < wide and man.kind != "sandalye":
			man.state = 1
			man.age = 0.0
			man.wait = 0.0
			man.vel = Vector2(randf_range(-90, 90), -force)


# ---------------------------------------------------------------- tutma, çekme, koparma

## Tutulabilecek en yakın parça; ucu ya da gövdesi yeter.
func nearest(where: Vector2, far: float) -> int:
	var best := -1
	if not ready():
		return best
	for limb: Dictionary in limbs:
		if not limb.on:
			continue
		var gap := INF
		for i in range(1, limb.pts.size()):
			gap = minf(gap, where.distance_to(limb.pts[i]))
			gap = minf(gap, where.distance_to((limb.pts[i] + limb.pts[i - 1]) * 0.5) + 6.0)
		if gap < far:
			far = gap
			best = limb.part
	return best


func grab(where: Vector2, far: float) -> bool:
	var part := nearest(where, far)
	if part < 0:
		return false
	grip = part
	strain = 0.0
	limbs[part].end = where
	k.play("al", 0.7, 60)
	k.jolt(1.0, 0.06)
	return true


func let_go() -> void:
	grip = -1
	strain = 0.0


## Uç nereye çekilirse parça oraya uzar; yeterince gerilince kopar.
func pull(where: Vector2, delta: float) -> void:
	if grip < 0 or not ready() or not limbs[grip].on:
		let_go()
		return
	var limb: Dictionary = limbs[grip]
	limb.end = where
	var gap := where - root(grip)
	var over := gap.length() / long(limb) - 1.0
	if over > 0.08:
		strain += delta * (0.7 + over * 3.2) * (1.0 + 2.0 * k.up("guc")) * (1.0 + loose)
		vel.x += signf(gap.x) * minf(over, 1.0) * 520.0 * delta
		wobble = maxf(wobble, minf(0.6, strain * 0.6))
		k.play("zincir", 0.7 + strain, 110, -5.0)
	else:
		strain = maxf(0.0, strain - delta * 1.5)
	if strain >= 1.0 or over > 1.5:
		_tear(limb, where)


func _tear(limb: Dictionary, where: Vector2) -> void:
	var part: int = limb.part
	let_go()
	limb.on = false
	var away := signf(at.x - where.x + 0.01)
	vel.x += away * 190.0
	wobble = 1.0
	if k.rope.men.is_empty():
		k.rope = {"men": [], "pts": [k.pad.aim], "vel": [Vector2.ZERO], "loop": false}
	var team: Array = limb.men
	for i in range(team.size() - 1, -1, -1):
		var man: Dictionary = team[i]
		man.at = (limb.pts[i] + limb.pts[i + 1]) * 0.5
		k._join(man, k.tail())
	k._earn(where, 1.2, true)
	k.play("zincir_kop", 0.8)
	k.jolt(5.0, 0.2)
	if not k.quiet:
		k.fx.burst(where, RetroUI.ACCENT_AMBER, 18, 260.0)
	k._say(where, PARTS[part] + " SENDE!", RetroUI.ACCENT_GREEN, 16)
	_after(part)


## Zincirle vurdukça gevşer, gevşeyen parça kendi düşer.
func hit(where: Vector2, speed: Vector2, heavy: float) -> void:
	if not ready() or hurt > 0.0 or grip >= 0 or speed.length() < 200.0 or where.distance_to(at) > 54.0:
		return
	hurt = 0.22
	vel.x += clampf(speed.x, -500.0, 500.0) * 0.4
	k._earn(where, 0.4)
	k.job("tokat")
	k.play("vur", 0.75, 70)
	shake(0.24 * heavy)


func shake(amount: float) -> void:
	if not ready():
		return
	loose += amount
	wobble = maxf(wobble, 0.7)
	k.jolt(2.0, 0.1)
	if loose < 1.0 or grip >= 0:
		return
	loose = 0.0
	var alive := limbs.filter(func(limb: Dictionary) -> bool: return limb.on)
	var limb: Dictionary = alive.pick_random()
	limb.on = false
	for i in limb.men.size():
		k._free(limb.men[i], (limb.pts[i] + limb.pts[i + 1]) * 0.5, Vector2(randf_range(-200, 200), -260))
	k._say(limb.end, PARTS[limb.part] + " DÜŞTÜ!", RetroUI.ACCENT_AMBER, 15)
	k.play("zincir_kop", 1.0)
	_after(limb.part)


func _after(part: int) -> void:
	match remain():
		0:
			k.note("dev", at)
			k.note(LAST[part], at)
			fall(true)
		1:
			var rest: Dictionary = limbs.filter(func(limb: Dictionary) -> bool: return limb.on)[0]
			k.shout("YALNIZ %s KALDI!" % ["KAFASI", "KOLU", "KOLU", "BACAĞI", "BACAĞI"][rest.part], RetroUI.ACCENT_AMBER)
			left = maxf(left, 9.0)


## Dağılır: herkes ringe düşer. Parçalarını sen aldıysan fıskiye gibi, süre bittiyse sessizce.
func fall(win: bool) -> void:
	if not on:
		return
	var where := at
	var all: Array = core.duplicate()
	for limb: Dictionary in limbs:
		if limb.on:
			all.append_array(limb.men)
	var up := 1.0 if win else 0.5
	for i in all.size():
		var man: Dictionary = all[i]
		# Ringe eşit serpilirler, kimse ipi aşmaz.
		var goal := lerpf(130.0, 510.0, (i + 0.5) / all.size())
		k._free(man, where + Vector2.from_angle(i * 1.3) * 26.0, Vector2((goal - where.x) / (1.35 if win else 0.95), -430.0 * up - 30.0 * (i % 3)))
		man.wait = 2.6 if win else 0.6
	clear()
	if not win:
		return
	k._earn(where, 7.0, true)
	k.shout("DEV DAĞILDI, TOPLA!", RetroUI.ACCENT_GREEN)
	k.art.joy = 2.5
	k.play("patla", 0.7)
	k.jolt(9.0, 0.4)
	if not k.quiet:
		k.fx.burst(where, RetroUI.ACCENT_AMBER, 36, 330.0)
		k.fx.ring(where, RetroUI.ACCENT_AMBER, 190.0, 0.45)
