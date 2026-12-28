extends RefCounted
## ETİKET SÖKME'nin DUVARI: eşyanın arkasındaki duvar kâğıdı da dev bir etikettir. Köşesi kalkar, oyuncu tutup bütün duvarı tek çekişte söker.
## Söktüğü duvar elinde yumak olur; altındaki odada yaşayan temizlenmiş eşyalar uyanır, etiketlerini o yumağa fırlatır.
## Raftaki her rulo kendi renginden etiket çağırır, evrimli ya da kaynaşmış olan odaya kendisi de dalar. Açılan duvar yerinde kalır.
## Ceza yoktur: köşe tutulmazsa duvar kendi düşer ama o zaman elde yumak olmaz.

const Rulo := preload("res://scripts/w3/kat/w3_etiket_rulo.gd")
const WALLS: Array[Dictionary] = [
	{"id": "", "name": "MOR DUVAR", "tint": Color("9a8cff")},
	{"id": "d_tepe", "name": "DUVAR KÂĞIDI", "tint": Color("96e06a")},
	{"id": "d_sari", "name": "SARI KORİDOR", "tint": Color("f0d880")},
	{"id": "d_uzay", "name": "UZAY", "tint": Color("c79bff")},
	{"id": "d_mavi", "name": "MAVİ EKRAN", "tint": Color("8cc9f7")},
]
const SHEET := Rect2(-6, 20, 652, 274)
const CORNER := Vector2(-6, 294)
## Köşe dururken bu kadar kıvrıktır.
const FLAP := Vector2(74, -58)
## Elin bir pikseli kâğıdı bu kadar çeker: bütün duvar tek hamleye sığsın.
const GEAR := 1.75
## Odadaki etiket küçülmüş eşyadan gelir, az öder: gösteri kasayı şişirmez.
const PAYS := 0.12
const FREE_AT := 0.6
## İlk duvar girişten bu kadar sonra, ötekiler bir öncekinin ardından.
const FIRST := 38.0
const AGAIN := 95.0
const PATIENCE := 14.0
const PARTY := 9.5
## Odadaki eşyaların yeri (ayak ucu).
const SPOTS: Array[Vector2] = [Vector2(250, 262), Vector2(92, 270), Vector2(410, 270), Vector2(166, 158), Vector2(338, 152)]

var k: Node2D
var wall := 0
## "" yok, "kose" köşe kalkık bekler ya da çekiliyor, "soy" kâğıt kopup savruluyor, "oda" eşyalar fırlatıyor.
var state := ""
var t := 0.0
var due := FIRST
var pull := Vector2.ZERO
## Köşeyi tutan el: {from (farenin yeri), base (o anki çekiş)}
var hold: Dictionary = {}
var share := 0.0
## Odadakiler: {n (eşya), at, hop, wait, away}
var crowd: Array[Dictionary] = []
var cleaned: Array[int] = []
var by_hand := false
var peeled := 0
var _notch := 0
var _idle := 0.0
var _rolls: Array[Dictionary] = []
var _tex: Array[Texture2D] = []


func busy() -> bool:
	return state != ""


func next_wall() -> int:
	return (wall + 1) % WALLS.size() if wall < WALLS.size() - 1 else 1


## Eşya temizlendi; sıradakinden önce duvarın köşesi kalksın mı?
func wants() -> bool:
	return state == "" and k.clock >= due and not k.wild() and not k.game.progress.wild_due(k.index)


func start() -> void:
	state = "kose"
	t = 0.0
	pull = Vector2.ZERO
	hold = {}
	share = 0.0
	by_hand = false
	_notch = 0
	_idle = 0.0
	k.labels.clear()
	crowd.clear()
	# Odada en son temizlenenler yaşar; az eşya temizlendiyse başkaları da gelir.
	var pool: Array[int] = cleaned.duplicate()
	for n: int in k.ESYA.size():
		if n not in pool:
			pool.append(n)
	for i in SPOTS.size():
		crowd.append({"n": pool[i], "at": SPOTS[i], "hop": 0.0, "wait": 0.5 + 0.22 * i, "away": 0.0})
	_dress()
	k.shout("DUVARIN KÖŞESİ KALKMIŞ", WALLS[next_wall()].tint)
	k.play("bant", 0.6)
	k.jolt(2.0, 0.2)


## Eşyaların üstüne etiketleri dizer: 12 karışık, üstüne raftaki her rulonun renginden 2 + seviye (evrimli ve kaynaşmış 2 fazla).
func _dress() -> void:
	var glues: Array[String] = []
	for i in 12:
		glues.append(Rulo.ORDER[i % 4])
	for roll: Dictionary in k.rulo.shelf:
		var own := Rulo.glues_of(roll.kind)
		for i in 2 + int(roll.lv) + (2 if _strong(roll) else 0):
			glues.append(own[i % own.size()])
	glues.shuffle()
	for i in mini(34, glues.size()):
		var body: Dictionary = crowd[i % crowd.size()]
		var size := 1 if i % 4 == 3 else 0
		var label: Dictionary = k._stick(body.at + Vector2(randf_range(-34, 34), randf_range(-58, -14)), size, glues[i])
		label.loose = 1.0
		label.tag = "oda"
		label.share = PAYS
		label.owner = i % crowd.size()


func _strong(roll: Dictionary) -> bool:
	return bool(roll.evo) or not Rulo.ROLLS.has(roll.kind)


func grab(at: Vector2) -> bool:
	if state != "kose":
		return false
	# Köşe büyüktür; bir kere kalkan kâğıt nereden tutulsa gelir.
	if pull.length() < 40.0 and at.distance_to(CORNER + FLAP * 0.6) > 96.0:
		k._word(CORNER + FLAP + Vector2(40, -14), "KÖŞE BURADA", RetroUI.ACCENT_AMBER, 11)
		return false
	hold = {"from": at, "base": pull}
	k.play("bant", 1.2, 60)
	return true


func step(delta: float) -> void:
	if state == "":
		return
	t += delta
	match state:
		"kose":
			_step_corner(delta)
		"soy":
			pull += pull.normalized() * 2900.0 * delta
			if t > 0.36:
				_open_up()
		"oda":
			_step_party(delta)


func _step_corner(delta: float) -> void:
	var pad: W3Pad = k.pad
	if hold.is_empty():
		_idle += delta
		# Elde yumak varsa köşeye değmesi yeter: ona da yapışır.
		if pad.tap or (pad.fire and not k.wad.is_empty() and pad.aim.distance_to(CORNER + FLAP * 0.6) < 70.0):
			grab(pad.aim)
		if _idle > PATIENCE:
			_tear_off()
		return
	if not pad.fire:
		hold = {}
		_idle = 0.0
		return
	_idle = 0.0
	var want: Vector2 = Vector2(hold.base) + (pad.aim - Vector2(hold.from)) * GEAR
	want = Vector2(maxf(want.x, 0.0), minf(want.y, 0.0))
	var was := pull
	pull += (want - pull).limit_length(980.0 * (1.0 + k.up("tirnak")) * k.swift() * delta)
	share = open_share()
	if pull.distance_to(was) > 1.0:
		k.play("kay", 0.6 + 0.7 * share, 80, 4.0)
	var notch := int(share * 12.0)
	if notch > _notch:
		_notch = notch
		k.play("cirt", 0.6 + 0.07 * notch, 60, -3.0)
		k.jolt(1.0 + 0.4 * notch, 0.12)
	if share >= FREE_AT:
		by_hand = true
		_tear_off()


func _tear_off() -> void:
	hold = {}
	state = "soy"
	t = 0.0
	if pull.length() < 10.0:
		pull = Vector2(60, -40)
	k.jolt(8.0, 0.45)
	k.play("cirt", 0.45)
	k.play("buyuk", 0.6)


func _open_up() -> void:
	state = "oda"
	t = 0.0
	peeled += 1
	wall = next_wall()
	var row := WALLS[wall]
	k.note(row.id, Vector2(320, 120))
	k.shout("ONLAR DA UYANDI", row.tint)
	k.play("uyandi", 0.9)
	_rolls.clear()
	for roll: Dictionary in k.rulo.shelf:
		if _strong(roll) and _rolls.size() < 2:
			_rolls.append({"kind": roll.kind, "evo": roll.evo, "lv": roll.lv, "wait": 1.6 + 1.4 * _rolls.size()})
	if not by_hand:
		return
	# Koca duvar elde top oldu: yumağın çekirdeği odur.
	k._start_wad(3)
	k.wad.stick = maxf(float(k.wad.stick), 5.0)
	k.wad.wall = wall
	k.wad.n = int(k.wad.n) + 3
	k.wad.sum = float(k.wad.sum) + k.WORTH[3] * 0.15
	k.wad.big = 1.0


func _step_party(delta: float) -> void:
	for i in crowd.size():
		var body := crowd[i]
		body.hop = maxf(0.0, float(body.hop) - delta * 2.6)
		if t > PARTY:
			body.away = float(body.away) + delta
			continue
		body.wait = float(body.wait) - delta
		if float(body.wait) <= 0.0:
			body.wait = randf_range(0.75, 1.15)
			_throw_from(i)
	for roll in _rolls:
		roll.wait = float(roll.wait) - delta
		if float(roll.wait) <= 0.0 and not roll.has("sent"):
			roll.sent = true
			k.rulo.send(roll.kind, bool(roll.evo), int(roll.lv), k.pad.aim)
			k._word(Vector2(420, 60), "%s DA DALDI" % Rulo.title_of(roll), Rulo.tint_of(roll.kind), 12)
	var left := 0
	for label: Dictionary in k.labels:
		if label.tag != "oda":
			continue
		left += 1
		if label.has("fly"):
			label.fly = minf(1.0, float(label.fly) + delta * 1.7)
			var share_now: float = label.fly
			var spot: Vector2 = Vector2(label.from).lerp(label.to, share_now) - Vector2(0, sin(share_now * PI) * 58.0)
			k._shift_label(label, spot - label.at)
			k._stale = true
			if share_now >= 1.0:
				label.erase("fly")
				label.air = false
				k.play("yapis", 1.8, 90, -8.0)
	if left == 0 and t < PARTY - 0.4:
		t = PARTY - 0.4
	if t > PARTY + 0.7:
		end()


## Eşya zıplar, üstündeki iki etiketi oyuncunun eline doğru savurur. Kaçan duvara yapışır, üstünden geçince yine gelir.
func _throw_from(i: int) -> void:
	var body := crowd[i]
	var sent := 0
	for label: Dictionary in k.labels:
		if label.get("owner", -1) != i or label.has("fly"):
			continue
		label.erase("owner")
		label.fly = 0.0
		label.from = label.at
		label.to = (k.pad.aim + Vector2(randf_range(-46, 46), randf_range(-34, 34))).clamp(Vector2(30, 50), Vector2(478, 280))
		label.air = true
		sent += 1
		if sent == 2:
			break
	if sent > 0:
		body.hop = 1.0
		k.play("firlat", 1.3 + 0.1 * i, 70, -5.0)


## Biter: kalan etiketler düşer (para vermez), eşyalar kaçar, rulolar dolar.
func end() -> void:
	if state == "":
		return
	state = ""
	due = k.clock + AGAIN
	hold = {}
	crowd.clear()
	for label: Dictionary in k.labels:
		k._chip(label, label.at + Vector2(0, 20))
	k.labels.clear()
	if peeled > 0:
		for roll: Dictionary in k.rulo.shelf:
			roll.load = minf(1.0, float(roll.load) + 0.5)
			roll.flash = 1.0


## Duvar şu an kopmadan bitirilir (F2, coşku).
func skip() -> void:
	if state == "":
		return
	if state != "oda":
		wall = next_wall()
	end()


# ---------------------------------------------------------------- kâğıt

func _sheet() -> PackedVector2Array:
	return PackedVector2Array([SHEET.position, Vector2(SHEET.end.x, SHEET.position.y), SHEET.end, CORNER])


func _tip() -> Vector2:
	var wave := Vector2(sin(k.clock * 5.0) * 7.0, cos(k.clock * 6.0) * 5.0) if hold.is_empty() and state == "kose" else Vector2.ZERO
	return CORNER + FLAP * minf(1.0, t * 3.0 if state == "kose" else 1.0) + wave + pull


func _folded() -> Dictionary:
	return k.fold(_sheet(), PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]), CORNER, _tip())


func open_share() -> float:
	return 1.0 - k._area(_folded().flat) / (SHEET.size.x * SHEET.size.y)


# ---------------------------------------------------------------- robot

## Robotun eli: köşeye gider, tutar, sağ yukarı çeker; odada ortada gezinir.
func bot(delta: float) -> void:
	var pad: W3Pad = k.pad
	if state == "kose":
		if hold.is_empty():
			var to := CORNER + FLAP * 0.6
			if pull.length() > 40.0:
				to = pad.aim
			pad.fire = not k.wad.is_empty()
			k._bot_aim(to, 330.0, delta)
			if pad.aim.distance_to(to) < 12.0 and t > 0.8:
				pad.tap = true
				pad.fire = true
		else:
			pad.fire = true
			k._bot_aim(Vector2(470, 40), 330.0, delta)
	elif state == "soy":
		pad.fire = true
	else:
		pad.fire = true
		if k.wad.is_empty() and fmod(t, 0.5) < delta:
			pad.tap = true
		var stuck: Array = k.labels.filter(func(label: Dictionary) -> bool: return not label.has("fly") and not label.has("owner"))
		k._bot_aim(stuck[0].at if not stuck.is_empty() else Vector2(250 + sin(t * 1.7) * 110.0, 170 + cos(t * 2.3) * 60.0), 250.0, delta)


# ---------------------------------------------------------------- çizim

func _page(n: int) -> Texture2D:
	while _tex.size() < WALLS.size():
		_tex.append(W3Art.texture("etiket_duvar_%d" % _tex.size()))
	return _tex[n]


## Arka duvar. Sökülürken altındaki görünür.
func draw_wall() -> void:
	var n := next_wall() if state in ["kose", "soy"] else wall
	k.draw_texture_rect(_page(n), SHEET, false)


## Odadakiler: temizlenmiş eşyalar, küçülmüş. Uyurken kımıldamaz, fırlatırken zıplar, bitince yana kaçar.
func draw_crowd() -> void:
	for body in crowd:
		var hop: float = body.hop
		var at: Vector2 = body.at
		at.x += (-1.0 if at.x < 250.0 else 1.0) * float(body.away) * 620.0
		at.y -= absf(sin(hop * PI)) * 26.0 + (absf(sin(t * 16.0)) * 9.0 if float(body.away) > 0.0 else 0.0)
		var squash := Vector2(1.0 + 0.16 * sin(hop * TAU), 1.0 - 0.16 * sin(hop * TAU))
		var cell := W3Art.cell("etiket_esya", int(body.n))
		var size := cell.size * W3Art.PX * 0.42
		k.draw_set_transform(Vector2(at.x, body.at.y) + k.shift(), 0.0, Vector2(1.0, 0.2))
		k.draw_circle(Vector2.ZERO, size.x * 0.42, Color(0, 0, 0, 0.35))
		for side: float in [-1.0, 1.0]:
			k.draw_set_transform(k.shift())
			var foot := Vector2(at.x + side * 16.0 + (sin(t * 22.0 + side) * 9.0 if float(body.away) > 0.0 else 0.0), at.y)
			k.draw_line(at + Vector2(side * 12.0, -16.0), foot, RetroUI.INK_BLACK, 5.0)
			k.draw_line(foot, foot + Vector2(side * 7.0, 0), RetroUI.INK_BLACK, 5.0)
		k.draw_set_transform(at - Vector2(0, 8.0) + k.shift(), sin(hop * TAU) * 0.12, squash)
		k.draw_texture_rect_region(k.art._page("etiket_esya"), Rect2(Vector2(-size.x * 0.5, -size.y), size), cell)
	k.draw_set_transform(k.shift())
	if state == "kose":
		for i in crowd.size():
			k._small(crowd[i].at + Vector2(40, -66 - fmod(k.clock * 9.0 + i * 5.0, 14.0)), "zzz", Color.WHITE)


## Kalkan duvar kâğıdı: düz kısmı, gölgesi, ters dönen arkası, kıvrımda uzayan yapışkan.
func draw_sheet() -> void:
	if state not in ["kose", "soy"]:
		return
	var now := _folded()
	var tint: Color = WALLS[wall].tint
	if now.flat.size() >= 3 and k._area(now.flat) > 20.0:
		k.draw_polygon(now.flat, PackedColorArray([Color.WHITE]), now.flat_uv, _page(wall))
	if now.line.size() == 2:
		var way := (_tip() - CORNER).normalized()
		for i in 22:
			var from: Vector2 = now.line[0].lerp(now.line[1], (i + 0.5) / 22.0)
			var glue: Color = Rulo.GLUES[Rulo.ORDER[i % 4]].tint
			var long := 12.0 + 26.0 * share * (0.6 + 0.4 * sin(k.clock * 9.0 + i * 2.3))
			k.draw_line(from, from - way * long, RetroUI.INK_BLACK, 5.0)
			k.draw_line(from, from - way * long, glue, 3.0)
			k.draw_circle(from - way * long, 3.5, glue)
	if now.curl.size() >= 3 and k._area(now.curl) > 20.0:
		k.draw_colored_polygon(k.art._moved(now.curl, Vector2(10, 12)), Color(0.05, 0.02, 0.1, 0.35))
		var shade := PackedColorArray()
		var way := (_tip() - CORNER).normalized()
		var mid := (_tip() + CORNER) * 0.5
		var pale := Color("fff0cf").lerp(tint, 0.08)
		for point: Vector2 in now.curl:
			shade.append(pale.darkened(0.24 * (1.0 - clampf((point - mid).dot(way) / 150.0, 0.0, 1.0))))
		k.draw_polygon(now.curl, shade)
		# Arkasındaki tutkal izleri, kıvrıma koşut.
		if now.line.size() == 2:
			for i in 3:
				var off := way * (26.0 + 34.0 * i)
				var a: Vector2 = now.line[0].lerp(now.line[1], 0.14 + 0.05 * i) + off
				var b: Vector2 = now.line[0].lerp(now.line[1], 0.86 - 0.05 * i) + off
				if Geometry2D.is_point_in_polygon(a, now.curl) and Geometry2D.is_point_in_polygon(b, now.curl):
					k.draw_line(a, b, Rulo.GLUES[Rulo.ORDER[(i + peeled) % 4]].tint, 7.0)
		k.art._loop(now.curl, RetroUI.INK_BLACK, 3.0)
	if now.line.size() == 2:
		k.draw_line(now.line[0], now.line[1], Color.WHITE, 4.0)


## Elde top olmuş duvar: yumağın içinde kendi resmi görünür.
func draw_core(at: Vector2, r: float, turn: float, n: int) -> void:
	k.draw_circle(at + Vector2(4, 7), r + 4.0, Color(0, 0, 0, 0.3))
	var ring := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 13:
		var rough := r * (1.0 + 0.09 * sin(i * 2.4))
		ring.append(at + Vector2.from_angle(turn + TAU * i / 13.0) * rough)
		uv.append(Vector2(0.5, 0.5) + Vector2.from_angle(TAU * i / 13.0) * Vector2(0.3, 0.48))
	k.draw_polygon(ring, PackedColorArray([Color.WHITE]), uv, _page(WALLS.size() - 1 if n == 1 and peeled > WALLS.size() - 1 else maxi(0, n - 1)))
	k.art._loop(ring, RetroUI.INK_BLACK, 3.0)
	for i in 4:
		var a := turn + i * 1.7
		k.draw_line(at + Vector2.from_angle(a) * r * 0.25, at + Vector2.from_angle(a + 0.7) * r * 0.85, Color(1, 1, 1, 0.55), 2.0)


func draw_front() -> void:
	if state == "kose":
		var tip := _tip()
		if hold.is_empty():
			var bob := absf(sin(k.clock * 5.0)) * 9.0
			var at := (tip if pull.length() < 40.0 else tip.clamp(Vector2(40, 60), Vector2(440, 280))) + Vector2(10 + bob, -10 - bob)
			k.stamp("disket_el", 0, at + Vector2(12, -10) + k.shift(), 1.7)
			k.draw_set_transform(k.shift())
			_note("TUT, BÜTÜN DUVARI ÇEK" if pull.length() < 40.0 else "BIRAKMA, ÇEKMEYE DEVAM", WALLS[next_wall()].tint)
			k.draw_arc(CORNER + FLAP * 0.6, 40.0 + bob, -PI * 0.5, 0.0, 14, RetroUI.ACCENT_AMBER, 3.0)
		else:
			var at: Vector2 = k.pad.aim
			k.draw_circle(at, 9.0, RetroUI.INK_BLACK)
			k.draw_circle(at, 6.0, RetroUI.ACCENT_AMBER)
			k.gauge(Rect2(at + Vector2(-30, -24), Vector2(60, 6)), share / FREE_AT, RetroUI.ACCENT_GREEN)
	elif state == "oda" and t < PARTY:
		_note("YUMAĞINLA HEPSİNİ TOPLA" if not k.wad.is_empty() else "BAS VE TOPLA, SANA ATIYORLAR", WALLS[wall].tint)
		k.gauge(Rect2(150, 46, 200, 4), 1.0 - t / PARTY, WALLS[wall].tint)


func _note(words: String, tint: Color) -> void:
	k.draw_rect(Rect2(140, 26, 220, 18).grow(1.5), RetroUI.INK_BLACK)
	k.draw_rect(Rect2(140, 26, 220, 18), RetroUI.HEADER_DARK)
	k.text(Vector2(250, 39), words, 11, tint)
