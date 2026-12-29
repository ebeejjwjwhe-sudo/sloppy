extends RefCounted
## MÜZE HIRSIZI'nda TABLONUN İÇİNE: parlayan tabloya en az üç eserle atlanır. Hangi dünyaya girileceğini kulenin EN ÜSTÜNDEKİ eser seçer.
## İçeride de el aynıdır: fareye koş, sol tıkla don (ağaç olursun, resmin parçasısın). Peşindeki bekçiler de girer, onlar da çizim olur.
## Toplanan çizimler çerçeveden çıkınca kulede yeni eserdir; içeride kalan bekçiler tablonun üstünde kalır, o tablo daha pahalıdır. Çizim w3_muze_firca.gd.

const STYLES: Array[String] = ["KURU BOYA DÜNYASI", "MÜREKKEP DÜNYASI", "KIVRIM DÜNYASI", "KÜP DÜNYASI"]
const RULE: Array[String] = ["Koştuğun yer çizilir, bekçi çizgine takılır.", "Donunca mürekkep dökülür, bekçi içinde kalır.", "Donunca her şey çevrende döner, çizimler sana gelir.", "Donunca bekçi ikiye bölünür, sonra tuz buz olur."]
const NEED := 3
const STAY := 17.0
const IN := 0.6
const AREA := Rect2(26, 122, 588, 210)
const ENTRY := Vector2(52, 236)
const EXIT := Vector2(588, 214)
## Bekçiler girişten, alttan ve köşeden dalar.
const DOORS: Array[Vector2] = [Vector2(52, 236), Vector2(330, 330), Vector2(588, 322), Vector2(300, 126), Vector2(52, 322)]
const SPOTS: Array[Vector2] = [Vector2(170, 152), Vector2(262, 304), Vector2(352, 178), Vector2(456, 306), Vector2(500, 150), Vector2(130, 312), Vector2(392, 250)]

var k: Node2D
## Duvardaki parlayan tablo (yuva) ve sıradakine kalan süre.
var gate: Dictionary = {}
var next := 26.0
var on := false
var style := 0
## 0 giriş, 1 oyun, 2 çıkış
var phase := 0
var t := 0.0
var left := 0.0
var at := ENTRY
var vel := Vector2.ZERO
var frozen := false
var stone := 0.0
var safe := 0.0
var dizzy := 0.0
var gait := 0.0
var flip := false
var cool := 0.0
var blot := {"at": Vector2.ZERO, "r": 0.0, "t": 9.0}
## {at, vel, state: 0 giriyor, 1 kovalar, 2 arar, 3 yerde, 4 mürekkepte; wait, pace, size, spun}
var guards: Array[Dictionary] = []
## {at, home, t}
var items: Array[Dictionary] = []
var got: Array[Dictionary] = []
var trail: Array[Dictionary] = []
var lines: Array[Dictionary] = []
var went := 0
var _wait_hand := 0.0


func clear() -> void:
	on = false
	gate = {}
	frozen = false
	guards.clear()
	items.clear()
	got.clear()
	trail.clear()
	lines.clear()


## Üstteki eserin dünyası; kule boşsa portreninki.
func style_now() -> int:
	for i in range(k.worn.size() - 1, -1, -1):
		if int(k.worn[i].big) < 0:
			return int(k.worn[i].t)
	return 0


# ---------------------------------------------------------------- duvardaki kapı

func open() -> void:
	# Ortadaki yuva seçilmez: baş eserin camı yolunu keser.
	var walls: Array = [k.slots[1], k.slots[2], k.slots[4], k.slots[5]].filter(func(slot: Dictionary) -> bool: return not slot.art.is_empty())
	if walls.is_empty():
		return
	gate = walls.pick_random()
	k.shout("TABLO CANLANDI!", RetroUI.ACCENT_GREEN)
	k.play("paket_dogdu", 1.2)


func watch(delta: float) -> void:
	if gate.is_empty():
		if k.finale.is_empty() and not k.wild() and k.depo.runs >= 3:
			next -= delta * k.event_pace()
			if next <= 0.0:
				open()
		return
	if k.worn.size() < NEED or k.frozen or float(k.me.dizzy) > 0.0 or k.wild() or not k.finale.is_empty():
		return
	if absf(k.me.at.x - gate.home.x) < 30.0 and k.me.at.y < k.WALL + 34.0:
		enter()


func enter() -> void:
	style = style_now()
	on = true
	phase = 0
	t = 0.0
	left = STAY
	at = ENTRY
	vel = Vector2.ZERO
	frozen = false
	stone = 0.0
	safe = 1.0
	dizzy = 0.0
	cool = 0.0
	blot.t = 9.0
	went += 1
	guards.clear()
	items.clear()
	got.clear()
	trail.clear()
	lines.clear()
	# Peşindekiler arkandan atlar; kimse yoksa tablonun kendi bekçileri vardır.
	var chasers: Array = k.men.filter(func(man: Dictionary) -> bool: return man.kind == "bekci" and int(man.state) in [1, 5])
	chasers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_to(k.me.at) < b.at.distance_to(k.me.at))
	chasers = chasers.slice(0, 5)
	for man: Dictionary in chasers:
		man.gone = true
	k.men = k.men.filter(func(man: Dictionary) -> bool: return not man.has("gone"))
	for i in maxi(3, chasers.size()):
		_guard(DOORS[i % DOORS.size()], 0.7 + 0.55 * i, 1.0)
	var many := 5 + (2 if k.depo.evolved[style] else 0)
	var first := randi() % 4
	for i in many:
		items.append({"at": SPOTS[i], "home": SPOTS[i], "t": (first + i) % int(k._open)})
	k.note("tablo_%d" % style, k.me.at)
	k.shout(STYLES[style], RetroUI.ACCENT_AMBER)
	k.play("kaydir", 1.3)
	k.jolt(4.0, 0.25)


func _guard(where: Vector2, wait: float, size: float) -> Dictionary:
	var man := {"at": where, "vel": Vector2.ZERO, "state": 0, "wait": wait, "pace": 120.0, "size": size, "spun": 0.0, "id": guards.size()}
	guards.append(man)
	return man


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	t += delta
	match phase:
		0:
			if t >= IN:
				phase = 1
			return
		2:
			if t >= IN:
				_come_out()
			return
	left -= delta
	cool = maxf(0.0, cool - delta)
	safe = maxf(0.0, safe - delta)
	dizzy = maxf(0.0, dizzy - delta)
	_wait_hand = maxf(0.0, _wait_hand - delta)
	blot.t = float(blot.t) + delta
	_hand(delta)
	_step_guards(delta)
	_step_items(delta)
	for spot in trail:
		spot.t = float(spot.t) + delta
	trail = trail.filter(func(spot: Dictionary) -> bool: return float(spot.t) < 7.0)
	for bit in lines:
		bit.t = float(bit.t) + delta
	lines = lines.filter(func(bit: Dictionary) -> bool: return float(bit.t) < 0.7)
	if left <= 0.0:
		k.shout("BOYA KURUDU, DIŞARI!", RetroUI.TEXT_LIGHT)
		leave()
	elif at.distance_to(EXIT) < 30.0 and not frozen:
		leave()


func _hand(delta: float) -> void:
	var fire: bool = k.pad.fire
	if fire and not frozen and dizzy <= 0.0 and _wait_hand <= 0.0:
		_freeze()
	elif not fire and frozen:
		frozen = false
		_wait_hand = 0.2
		safe = maxf(safe, 0.45)
		k.play("hav", 1.4, 200)
		for man in guards:
			if float(man.spun) > 0.3:
				_down(man, (man.at - at).normalized() * 260.0)
			man.spun = 0.0
	if frozen:
		stone += delta
		vel = Vector2.ZERO
		return
	var goal: Vector2 = (k.pad.aim as Vector2).clamp(AREA.position, AREA.end)
	var gap := goal - at
	var wish := gap.normalized() * minf(k.speed_now(), gap.length() * 9.0) if dizzy <= 0.0 else Vector2.ZERO
	vel = vel.lerp(wish, 1.0 - exp(-13.0 * delta))
	at = (at + vel * delta).clamp(AREA.position, AREA.end)
	gait += vel.length() * delta * 0.06
	if absf(vel.x) > 14.0:
		flip = vel.x < 0.0
	if style == 0 and (trail.is_empty() or trail.back().at.distance_to(at) > 13.0):
		trail.append({"at": at, "t": 0.0})
		if trail.size() > 60:
			trail.pop_front()


## Resmin parçası olur. Koşarak gelen bekçiler tutunamaz; dünyanın kendi numarası da burada patlar.
func _freeze() -> void:
	frozen = true
	stone = 0.0
	k.play("sis", 1.2, 60)
	for man in guards.duplicate():
		if int(man.state) == 1 and man.at.distance_to(at) < 62.0:
			_down(man, (man.at - at).normalized() * 190.0)
	if cool > 0.0:
		return
	cool = 1.6
	match style:
		1:
			blot = {"at": at, "r": 118.0, "t": 0.0}
			k.play("patla", 0.6, 60, -4.0)
		3:
			for man in guards.duplicate():
				if man.at.distance_to(at) < 135.0 and int(man.state) != 0:
					_split(man)


func _split(man: Dictionary) -> void:
	_burst(man.at)
	_pay(man.at)
	var size: float = man.size
	if size < 0.8 or guards.size() >= 9:
		guards.erase(man)
		return
	man.size = size * 0.7
	var away: Vector2 = (man.at - at).normalized() * 230.0
	man.state = 3
	man.wait = 1.1
	man.vel = away.rotated(0.7)
	var twin := _guard(man.at, 1.4, size * 0.7)
	twin.state = 3
	twin.vel = away.rotated(-0.7)


func _pay(where: Vector2) -> void:
	k._earn(where, 0.45 * (1.0 + k.up("cila")))
	k.job("carp")
	k.score()
	k.play("tokat", randf_range(0.8, 1.2), 60, -3.0)


func _burst(where: Vector2) -> void:
	for i in 7:
		lines.append({"at": where - Vector2(0, 24), "way": Vector2.from_angle(i * TAU / 7.0 + 0.3), "t": 0.0})


func _down(man: Dictionary, push: Vector2) -> void:
	if int(man.state) in [0, 3, 4]:
		return
	man.state = 3
	man.wait = 1.5
	man.vel = push
	_pay(man.at)
	_burst(man.at)


func _step_guards(delta: float) -> void:
	for man in guards:
		match int(man.state):
			0:
				man.wait = float(man.wait) - delta
				if float(man.wait) <= 0.0:
					man.state = 1
					k.play("ofke", 1.2, 220, -6.0)
			1:
				if frozen:
					man.state = 2
					man.wait = 0.4
					continue
				man.pace = minf(176.0, float(man.pace) + 18.0 * delta)
				man.vel = (man.vel as Vector2).lerp((at - man.at).normalized() * float(man.pace) * (1.25 - 0.25 * float(man.size)), 1.0 - exp(-3.6 * delta))
				if style == 0:
					for spot in trail:
						if float(spot.t) > 0.55 and spot.at.distance_to(man.at) < 10.0:
							spot.t = 99.0
							_down(man, man.vel * 1.2)
							break
				if man.at.distance_to(at) < 19.0 and safe <= 0.0:
					_caught(man)
			2:
				man.vel *= exp(-2.2 * delta)
				if man.vel.length() > 80.0:
					for other in guards:
						if other != man and int(other.state) in [1, 2] and other.at.distance_to(man.at) < 15.0:
							_down(man, -man.vel * 0.7)
							break
				if style == 2 and frozen and stone < 2.4 and man.at.distance_to(at) < 200.0:
					# Her şey ağacın çevresinde döner.
					var gap: Vector2 = man.at - at
					man.spun = float(man.spun) + delta
					man.at += (gap.normalized().orthogonal() * 260.0 - gap.normalized() * 40.0 * signf(gap.length() - 60.0)) * delta
				if not frozen:
					man.wait = float(man.wait) - delta
					if float(man.wait) <= 0.0:
						man.state = 1
						man.pace = 115.0
			3, 4:
				man.vel *= exp(-4.0 * delta)
				man.wait = float(man.wait) - delta
				if float(man.wait) <= 0.0:
					man.state = 1
					man.pace = 115.0
		if int(man.state) != 0:
			man.at = (man.at + man.vel * delta).clamp(AREA.position, AREA.end)
		if style == 1 and float(blot.t) < 1.6 and int(man.state) in [1, 2] and man.at.distance_to(blot.at) < blot_r():
			_down(man, Vector2.ZERO)
			man.state = 4
			man.wait = 2.6


func blot_r() -> float:
	return float(blot.r) * clampf(float(blot.t) / 0.35, 0.0, 1.0)


func _caught(man: Dictionary) -> void:
	safe = 1.6
	dizzy = 0.35
	vel = (at - man.at).normalized() * 180.0
	man.state = 2
	man.wait = 1.0
	man.vel = Vector2.ZERO
	k.play("vur", 0.8)
	k.jolt(3.0, 0.15)
	if got.is_empty():
		return
	# Çizimi siler, çizim yerinde yeniden belirir. Dışarıdan getirdiğin eserlere dokunamaz.
	var piece: Dictionary = got.pop_back()
	items.append({"at": piece.home, "home": piece.home, "t": piece.t})
	k._say(at - Vector2(0, 40), "SİLGİYLE SİLDİ!", RetroUI.ACCENT_RED, 13)


func _step_items(delta: float) -> void:
	var far := 27.0 + (45.0 if k.has_up("vantuz") else 0.0)
	for item in items:
		if style == 2 and frozen and stone < 2.4 and item.at.distance_to(at) < 230.0:
			var gap: Vector2 = item.at - at
			item.at += (gap.normalized().orthogonal() * 190.0 - gap.normalized() * 95.0) * delta
		if item.at.distance_to(at) < far and dizzy <= 0.0 and (not frozen or style == 2) and k.worn.size() + got.size() < 18:
			item.gone = true
			var piece: Dictionary = k._art(item.t)
			piece.ink = style
			piece.gold = false
			piece.home = item.home
			got.append(piece)
			_burst(item.at)
			k._earn(item.at, 0.3)
			k.play("al", 1.0 + 0.1 * got.size(), 40)
	items = items.filter(func(item: Dictionary) -> bool: return not item.has("gone"))


# ---------------------------------------------------------------- çıkış

func leave() -> void:
	if phase == 2:
		return
	phase = 2
	t = 0.0
	frozen = false
	k.play("kaydir", 1.6)


func _come_out() -> void:
	var slot := gate
	var n := guards.filter(func(man: Dictionary) -> bool: return int(man.state) != 0).size()
	var all := items.is_empty()
	var count := got.size()
	for piece in got:
		piece.erase("home")
		k.worn.append(piece)
		k._learn(piece.t, 2)
	k.job("kule", float(k.worn.size()))
	k.me.at = Vector2(slot.home.x, k.WALL + 40.0)
	k.me.vel = Vector2(0, 90)
	k.me.safe = 1.4
	k.me.sway = 1.0
	k.frozen = false
	k._pose_wait = 0.25
	k._old_aim = k.pad.aim
	# Tablo değişti: giren bekçiler resimde kaldı.
	slot.art = k._art(0).merged({"ink": style, "guards": n, "gold": false}, true)
	slot.wait = -0.8
	clear()
	next = 55.0 * k.rush() / 0.6
	k.play("dll_al", 1.0)
	k.jolt(3.0, 0.2)
	if all:
		k._earn(k.me.at, 3.0, true)
	if count > 0:
		k.shout(("TABLO BOŞALDI, %d" if all else "%d") % count + " ÇİZİM GERÇEK OLDU!", RetroUI.ACCENT_GREEN)
	if n > 0:
		k._say(Vector2(slot.home.x, 300), "%d BEKÇİ TABLODA KALDI, ONU DA ÇAL" % n, RetroUI.TEXT_LIGHT, 12)


# ---------------------------------------------------------------- robot

var _bot_hold := 0.0


func bot(delta: float) -> void:
	k.pad.fire = false
	if phase != 1:
		return
	_bot_hold -= delta
	if _bot_hold > 0.0:
		k.pad.fire = true
		return
	for man in guards:
		if int(man.state) == 1 and man.at.distance_to(at) < 46.0 and safe <= 0.0 and _wait_hand <= 0.0:
			_bot_hold = randf_range(0.5, 1.1)
			k.pad.fire = true
			return
	# Dünyanın numarasını da dener.
	if cool <= 0.0 and safe <= 0.0 and _wait_hand <= 0.0 and randf() < delta * 1.5 and guards.any(func(man: Dictionary) -> bool: return int(man.state) == 1 and man.at.distance_to(at) < 110.0):
		_bot_hold = 1.0
		k.pad.fire = true
		return
	var goal := EXIT
	var best := 9999.0
	for item in items:
		if item.at.distance_to(at) < best and left > 3.5:
			best = item.at.distance_to(at)
			goal = item.at
	k.pad.aim = (k.pad.aim as Vector2).move_toward(goal, 620.0 * delta)
