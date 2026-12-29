extends RefCounted
## BİZİM KALE KAÇTI'nın büyük olayı RAKİP KALE DE KAÇTI: karşı kale ayaklanır, kendi lastik filesiyle aynı adamları avlar, boş duran filenden adam çalar.
## Fileni üstünden çekersen ya da şutunu ağzına sokarsan bir direği gevşer, yuttuklarının ikisi senin filene geçer (karışımlı şut iki direk sayılır). Beşi de gidince sersemler:
## fileni üstünden bir daha geçir, KALENİN TAMAMI filene girer; boş kalan yerine şutla. Sersemken şutlarsan topağa yapışıp gider. Kaybetmek yoktur: ısırılmasa da çok yiyip kendi sersemler.
## Topakları (`theirs`) fileyle tutulursa içindekiler ve VER KAÇ sana kalır. Görünüş de buradadır.

const Kadro := preload("res://scripts/w3/kat/w3_kale_kadro.gd")
const FULL := 5
const PIPS := 5
## Bu süreden sonra kendi kendine sersemler.
const GREED := 20.0
const HOME := Vector2(604, 212)
const TINT := Color("ff7ab0")

var k: Node2D
## 0 yerinde, 1 avda, 2 sersem, 3 bizim filede, 4 topakla uçuyor.
var phase := 0
var next := 58.0
var posts: Array[Vector2] = [HOME - Vector2(0, 44), HOME + Vector2(0, 44)]
var net: Array[Dictionary] = []
var pips := PIPS
var t := 0.0
## Isırıktan sonra kısa süre dokunulmaz.
var hurt := 0.0
var _lead := 0
var _step_t := 0.0
var _goal := Vector2.ZERO
var _steal := 0.0
var _gone_t := 0.0


func mid() -> Vector2:
	return (posts[0] + posts[1]) * 0.5


func hunting() -> bool:
	return phase == 1


func start() -> void:
	phase = 1
	t = 0.0
	pips = PIPS
	hurt = 0.8
	_steal = 3.0
	_step_t = 0.0
	net.clear()
	posts[0] = k.gate - Vector2(0, 44)
	posts[1] = k.gate + Vector2(0, 44)
	k.shout("RAKİP KALE DE KAÇTI", TINT)
	k.play("cakis_uyari")
	k.play("cokus", 1.3)
	k.jolt(6.0, 0.35)


## Her şeyi yerine koyar (coşku, deneme, süre bitti).
func stop() -> void:
	next = 80.0 * k.rush()
	if phase == 0:
		return
	phase = 0
	net.clear()
	k.net.assign(k.net.filter(func(one: Dictionary) -> bool: return not one.has("kale")))
	for shot: Dictionary in k.shots:
		shot.men = shot.men.filter(func(one: Dictionary) -> bool: return not one.has("kale"))
	k.gate = HOME
	k.keeper.out = 0.0


func step(delta: float) -> void:
	if phase == 0:
		if k.kadro.runs >= 5 and not k.wild():
			next -= delta * k.event_pace()
			if next <= 0.0 and k._event.is_empty() and k.bus.is_empty() and k.shots.is_empty():
				start()
		return
	t += delta
	hurt = maxf(0.0, hurt - delta)
	k.keeper.out = maxf(float(k.keeper.out), 0.2)
	match phase:
		1:
			_hunt(delta)
			_meet(delta)
			if phase == 1 and t > GREED and hurt <= 0.0:
				_dizzy("ÇOK YEDİ, SERSEMLEDİ")
		2:
			var c := mid()
			var side := Vector2.from_angle(PI * 0.5 + 0.5 * sin(k.clock * 3.0)) * 17.0
			posts[0] = posts[0].lerp(c - side, 1.0 - exp(-8.0 * delta))
			posts[1] = posts[1].lerp(c + side, 1.0 - exp(-8.0 * delta))
			if hurt <= 0.0:
				for shot: Dictionary in k.shots:
					if not shot.has("gone") and not shot.has("theirs") and not shot.ghost and not shot.auto and not shot.home and shot.at.distance_to(c) < 26.0 + float(shot.size):
						_stuck(shot)
						return
			if hurt <= 0.0 and _touched(16.0):
				_swallowed()
			elif t > 14.0:
				k._say(c, "KENDİ EVİNE DÖNDÜ", RetroUI.TEXT_LIGHT)
				stop()
		3:
			if k.net.all(func(one: Dictionary) -> bool: return not one.has("kale")):
				phase = 4
				_gone_t = 0.0
			elif t > 16.0:
				k._say(k.mid(), "FİLEDEN KAÇTI", TINT)
				stop()
		4:
			_gone_t += delta
			if k.net.any(func(one: Dictionary) -> bool: return one.has("kale")):
				phase = 3
			elif _gone_t > 0.4 and not k.shots.any(func(shot: Dictionary) -> bool: return shot.men.any(func(one: Dictionary) -> bool: return one.has("kale"))):
				stop()


## Avlanır: bir direği basar, öbürünü ileri atar; tıpkı oyuncunun eli gibi.
func _hunt(delta: float) -> void:
	_step_t -= delta
	var arrived: bool = posts[_lead].distance_to(_goal) < 8.0
	if _step_t <= 0.0 or arrived and _step_t < 0.3:
		_lead = 1 - _lead
		_step_t = 0.62
		var best: Dictionary = {}
		var thief: bool = _steal <= 0.0 and k.net.size() > 0 and k.grab < 0 and k.fly.is_empty()
		for man: Dictionary in k.men:
			if man.kind != "top" and int(man.state) != 1 and int(man.rod) < 0 and (best.is_empty() or man.at.distance_to(mid()) < best.at.distance_to(mid())):
				best = man
		var to: Vector2 = k.mid() if thief else (Vector2(best.at) if not best.is_empty() else Vector2(400, 212))
		var way := to - posts[_lead]
		_goal = (posts[_lead] + way.limit_length(maxf(60.0, way.length() + 24.0))).clamp(Vector2(70, 100), Vector2(600, 336))
		k.play("cirt", 0.8, 200, -9.0)
	posts[_lead] = posts[_lead].move_toward(_goal, (215.0 if hurt <= 0.0 else 90.0) * delta)
	var span := posts[1 - _lead] - posts[_lead]
	if span.length() > 128.0:
		posts[1 - _lead] = posts[_lead] + span.normalized() * 128.0
	elif span.length() < 46.0:
		posts[1 - _lead] += (span.normalized() if span.length() > 1.0 else Vector2.DOWN) * 90.0 * delta
	for man: Dictionary in k.men:
		if net.size() >= FULL:
			break
		if man.has("gone") or man.kind == "top" or int(man.rod) >= 0 or float(man.z) > 26.0 or float(man.hurt) > 0.0 or k.line_gap(man.at, posts[0], posts[1]) > 11.0:
			continue
		man.gone = true
		net.append({"t": int(man.t), "gold": bool(man.gold), "card": bool(man.card), "at": k.clock, "fan": man.kind == "taraftar"})
		k.play("gol_ham", 0.8, 80, -6.0)
	k.men.assign(k.men.filter(func(man: Dictionary) -> bool: return not man.has("gone")))
	if net.size() >= FULL:
		_spit()


## Dolunca bizim boş yerimize şut çeker; önüne fileni açarsan hepsi senindir.
func _spit() -> void:
	var from := mid()
	var way: Vector2 = (k.mid() - from).normalized()
	var shot: Dictionary = k._shot(from + way * 22.0, way * 350.0, net.duplicate(true), -1, 0.0)
	shot.theirs = true
	net.clear()
	k.play("firlat", 0.8, 60)
	k._say(from, "AL SANA!", TINT)


func _meet(delta: float) -> void:
	_steal -= delta
	if hurt > 0.0:
		return
	# Şut ağzına girdi.
	for shot: Dictionary in k.shots:
		if shot.has("gone") or shot.has("theirs") or shot.ghost or shot.home or k.line_gap(shot.at, posts[0], posts[1]) > 10.0 + float(shot.size) * 0.5:
			continue
		var mix: bool = int(shot.kind) >= 0
		k._goal(shot)
		bite(shot.vel.normalized() * 60.0, 2 if mix and not shot.auto else 1)
		return
	if (k.grab >= 0 or not k.fly.is_empty()) and _touched(13.0):
		bite((mid() - k.mid()).normalized() * 70.0, 1)
	elif _steal <= 0.0 and k.grab < 0 and k.fly.is_empty() and not k.net.is_empty() and net.size() < FULL and k.line_gap(k.mid(), posts[0], posts[1]) < 24.0:
		# Boş duran filenden bir adam çalar.
		_steal = 4.0
		net.append(k.net.pop_back())
		k._say(k.mid(), "ADAMINI ÇALDI!", TINT, 12)
		k.play("tokat", 0.8)
		k.jolt(2.0, 0.12)


## Bizim file onun çizgisine değiyor mu?
func _touched(near: float) -> bool:
	var a: Vector2 = k.posts[0]
	var b: Vector2 = k.posts[1]
	if Geometry2D.segment_intersects_segment(a, b, posts[0], posts[1]) != null:
		return true
	return k.line_gap(posts[0], a, b) < near or k.line_gap(posts[1], a, b) < near or k.line_gap(mid(), a, b) < near


func bite(push: Vector2, strong: int) -> void:
	pips -= strong
	hurt = 1.1
	_steal = 3.0
	for i in 2:
		if not net.is_empty() and k.net.size() < k.room_for():
			var one: Dictionary = net.pop_back()
			one.at = k.clock
			k.net.append(one)
			k._learn(one.t, 1)
	k._earn(mid(), 1.6, true)
	k.play("tokat", 1.1)
	k.play("kirildi", 1.2, 60)
	k.jolt(4.0, 0.18)
	for i in 2:
		posts[i] = (posts[i] + push).clamp(Vector2(70, 100), Vector2(600, 336))
	_goal = posts[_lead]
	if not k.quiet:
		k.fx.burst(mid(), TINT, 14, 220.0)
	if pips <= 0:
		_dizzy("DİREKLERİ GEVŞEDİ")
	else:
		k._say(mid(), "SON DİREK!" if pips == 1 else "DİREĞİNİ ISIRDIN", RetroUI.ACCENT_AMBER, 13)


func _dizzy(why: String) -> void:
	phase = 2
	t = 0.0
	hurt = 0.7
	k.shout(why, RetroUI.ACCENT_AMBER)
	k.play("nakavt", 1.2)
	for one in net:
		var extra := {"state": 1, "vel": Vector2.from_angle(randf() * TAU) * 110.0, "vz": 130.0, "hurt": 0.5, "wait": 1.8, "gold": one.gold, "card": one.card}
		extra.t = one.t
		k._man(mid(), extra)
	net.clear()


## Topak sersem kaleyi de sırtlar, boş kalan yere götürür.
func _stuck(shot: Dictionary) -> void:
	phase = 4
	_gone_t = 0.0
	k.gate = HOME
	shot.men.append({"t": -1, "gold": false, "card": false, "at": k.clock, "fan": false, "kale": true})
	shot.size = float(shot.size) + 13.0
	shot.age = 0.0
	shot.at.x = minf(shot.at.x, HOME.x - 30.0)
	shot.vel = (HOME - shot.at).normalized() * 380.0
	k._say(shot.at, "KALE DE TOPAĞA YAPIŞTI", RetroUI.ACCENT_AMBER, 13)
	k.play("gol_ham", 0.6)
	k.jolt(5.0, 0.25)


func _swallowed() -> void:
	phase = 3
	t = 0.0
	k.net.append({"t": -1, "gold": false, "card": false, "at": k.clock, "fan": false, "kale": true})
	k.gate = HOME
	k.shout("KALEYİ YUTTUN! YERİNE ŞUTLA", RetroUI.ACCENT_AMBER)
	k.play("gol_ham", 0.6)
	k.play("gol_yut", 0.9)
	k.jolt(7.0, 0.3)
	if not k.quiet:
		k.fx.burst(mid(), TINT, 26, 260.0)


## İçinde kale olan topak dağıldı: sersem kale oracıkta kalır, yeniden yutulur.
func drop(where: Vector2) -> void:
	phase = 2
	t = 0.0
	hurt = 0.8
	posts[0] = where - Vector2(0, 17)
	posts[1] = where + Vector2(0, 17)


## Gol olan topakta kale vardı.
func scored() -> void:
	phase = 0
	next = 80.0 * k.rush()
	k.note("kalegol", HOME)
	k.shout("KALEYE KALE ATTIN!", RetroUI.ACCENT_AMBER)
	k._earn(HOME - Vector2(60, 0), 9.0, true)
	for i in k._open:
		k._learn(i, 3)
	k.art.joy = 2.5
	k.play("patla", 0.8)
	k.play("nakavt", 1.0)
	k.jolt(9.0, 0.45)
	k.keeper.out = 1.2
	if not k.quiet:
		k.fx.burst(HOME, TINT, 40, 320.0, Vector2(-1, 0))


# ---------------------------------------------------------------- görünüş

## Ayaklı kale: iki direk, üst direk, sarkan file, kızgın gözler. at çizgisi a-b, size yükseklik oranı.
func body(a: Vector2, b: Vector2, bag: Vector2, size: float, dizzy: bool, tense := 0.0) -> void:
	var up := Vector2(0, -34.0 * size)
	var count := 7
	var net_tint := Color(TINT.lightened(0.55), 0.85)
	var row := PackedVector2Array()
	var half_row := PackedVector2Array()
	for i in count + 1:
		var s := i / float(count)
		var low := a.lerp(b, s) + bag * 4.0 * s * (1.0 - s) + Vector2(0, 3)
		var high := a.lerp(b, s) + up
		k.draw_line(high, low, net_tint, 1.5)
		row.append(low)
		half_row.append(high.lerp(low, 0.5))
	k.draw_polyline(row, net_tint, 1.5)
	k.draw_polyline(half_row, net_tint, 1.5)
	var bar := PackedVector2Array()
	for i in 9:
		var s := i / 8.0
		bar.append(a.lerp(b, s) + up + Vector2(0, (3.0 * tense + (3.0 if dizzy else 0.0)) * sin(k.clock * 26.0 + i * 1.5)))
	k.draw_polyline(bar, RetroUI.INK_BLACK, 9.0 * size)
	k.draw_polyline(bar, TINT, 5.0 * size)
	for i in 2:
		var foot := a if i == 0 else b
		var lean := Vector2(7.0 * sin(k.clock * 9.0 + i * 2.0), 0) if dizzy else Vector2.ZERO
		k.draw_line(foot, foot + up + lean, RetroUI.INK_BLACK, 9.0 * size)
		k.draw_line(foot, foot + up + lean, Color("ff4f96"), 5.0 * size)
		k.stamp("kl_sey", 2, foot + Vector2(0, 1.0), 0.42 * size, Color(1.0, 0.7, 0.8), 0.0, true)
	var eyes := a.lerp(b, 0.5) + up
	var look: Vector2 = (k.mid() - eyes).normalized()
	for side: float in [-1.0, 1.0]:
		var eye := eyes + (b - a).normalized() * side * minf(11.0, a.distance_to(b) * 0.2) + Vector2(0, -3)
		k.stamp("kl_sey", 3, eye, 0.32 * size, Color.WHITE, look.angle() if not dizzy else k.clock * 9.0 * side)
		if not dizzy:
			k.draw_line(eye + Vector2(-7.0, -9.0 - side * 3.0), eye + Vector2(7.0, -9.0 + side * 3.0), RetroUI.INK_BLACK, 3.0)


## Kale kaçınca kaleci terliklerini direk yapar; hedef orasıdır.
func hole(shake: Vector2) -> void:
	var at := HOME + shake
	var call_now: bool = phase >= 3
	for side: float in [-1.0, 1.0]:
		var foot := at + Vector2(-2, side * 44.0)
		if call_now:
			k.draw_arc(foot, 13.0 + 2.0 * sin(k.clock * 8.0), 0, TAU, 20, RetroUI.ACCENT_AMBER, 2.0)
		k.stamp("kl_sey", 2, foot, 0.44, Color("8fd8ff"), PI * 0.5)
	k.draw_dashed_line(at + Vector2(-2, -36), at + Vector2(-2, 36), RetroUI.ACCENT_AMBER if call_now else Color(RetroUI.TEXT_LIGHT, 0.7), 3.0, 7.0)
	k.stamp("kl_oyuncu", 17, at + Vector2(-6, 12.0 * sin(k.clock * 7.0) - 14.0), 0.74, Color.WHITE, 0.12 * sin(k.clock * 14.0), true)
	k.text(at + Vector2(-22, -56), "TERLİK DİREK", 8, RetroUI.TEXT_LIGHT, true, 2)


func draw(shake: Vector2) -> void:
	if phase == 0 or phase > 2:
		return
	var a := posts[0] + shake
	var b := posts[1] + shake
	for foot: Vector2 in [a, b]:
		k.draw_set_transform(foot + Vector2(0, 3), 0.0, Vector2(1.0, 0.4))
		k.draw_circle(Vector2.ZERO, 12.0, Color(RetroUI.INK_BLACK, 0.35))
		k.draw_set_transform(Vector2.ZERO)
	var bag := Vector2(26, 6)
	for i in net.size():
		var s := (i + 1.0) / (net.size() + 1.0)
		k.art._body(int(net[i].t), a.lerp(b, s) + bag * 3.0 * s * (1.0 - s) - Vector2(0, 9.0 + 3.0 * absf(sin(k.clock * 9.0 + i))), 0.5, 0.4 * sin(k.clock * 8.0 + i), net[i].gold, net[i].card, net[i].fan, 1)
	# Atılan adım havaya kalkar.
	var lifted := Vector2(0, -9.0 * absf(sin(k.clock * 10.0))) if phase == 1 else Vector2.ZERO
	var blink: bool = hurt > 0.0 and fmod(k.clock, 0.16) < 0.06
	if not blink:
		body(a + (lifted if _lead == 0 else Vector2.ZERO), b + (lifted if _lead == 1 else Vector2.ZERO), bag, 1.2, phase == 2, clampf((posts[0].distance_to(posts[1]) - 60.0) / 70.0, 0.0, 1.0))
	var head := (a + b) * 0.5 - Vector2(0, 68)
	if phase == 1:
		for i in PIPS:
			k.box(Rect2(head.x - 20.0 + i * 14.0, head.y, 10, 5), TINT if i < pips else RetroUI.HEADER_DARK)
	else:
		for i in 4:
			var turn: float = k.clock * 4.0 + i * TAU / 4.0
			k.draw_circle(head + Vector2(cos(turn) * 22.0, 8.0 + sin(turn) * 7.0), 3.0, RetroUI.ACCENT_AMBER)
		k.draw_arc((a + b) * 0.5 - Vector2(0, 14), 38.0 + 4.0 * sin(k.clock * 7.0), 0, TAU, 32, RetroUI.ACCENT_AMBER, 3.0)


func hint() -> void:
	var words := ""
	match phase:
		1:
			words = "RAKİP KALE: FİLENİ ÜSTÜNDEN ÇEK, YA DA ŞUTLA" if pips == PIPS else "ISIR, ADAMLARI SENİN OLSUN"
		2:
			words = "SERSEM: FİLENİ ÜSTÜNDEN GEÇİR YA DA ŞUTLA"
		3:
			words = "OKU TERLİKLERİN ARASINA ÇEVİR, BIRAK"
	if words != "":
		k.text(Vector2(320, 352), words, 12, RetroUI.ACCENT_AMBER)
