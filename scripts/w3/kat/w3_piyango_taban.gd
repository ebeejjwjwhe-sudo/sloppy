extends RefCounted
## SİSTEM PİYANGOSU'nun büyük olayı: TABAN ÇÖKTÜ. Katın kendisi w3_kat_piyango.gd, burada "k".
## Topun değdiği düz çivi LAMBA olur, topun son kâğıdının renginde yanar -> lambalar çoğaldıkça cepler çatlar -> taban çöker, çiviler korkudan
## yukarı sokulur (yakınlaşan çiviler bağ kurar), krupiye delikten çıkar. Sol tık: iki patisi birden şaplatır, top FAREYE uçar.
## Her pati, tahtada en çok çivin olan takımların kâğıdını takar; yanan lamba üç kat sayar, kendi kâğıdını verir ve söner.
## Süre bitince taban geri çakılır. Kimse para kaybetmez: deliğe düşen top da ödenir.

const NEED := 0.74
const CRACK := 1.0
const PLAY := 15.0
const CLOSE := 0.6
const REST := 50.0
const LOW := 0.26
const HIGH := -0.46
const BEAT := 0.24
const HEAD := Vector2(320, 292)
const HEAD_R := 30.0
const SNEEZE := 8
const HOLE := 354.0

var k: Node2D
## "": yok, "cat": çatlıyor, "oyun", "kapan": geri çakılıyor
var phase := ""
var left := 0.0
var cool := 0.0
var lift := 0.0
var slaps := 0
var bumps := 0
var hits := 0
var arms: Array[Dictionary] = [{"way": 1.0, "age": 9.0, "suit": "sinek"}, {"way": -1.0, "age": 9.0, "suit": "maca"}]
var _lamps := 0
var _count_left := 0.0
var _shoot_left := 0.0
var _squash := 0.0
var _bits: Array[Dictionary] = []
var _taught := false


func open() -> bool:
	return phase == "oyun" or phase == "kapan"


func busy() -> bool:
	return phase != ""


## Yanan lambaların payı: 1 olunca taban çöker.
func share() -> float:
	var plain := 0
	_lamps = 0
	for pin: Dictionary in k._pins:
		if pin.kind == k.PLAIN and pin.life < 0.0:
			plain += 1
			if pin.lamp != "":
				_lamps += 1
	return clampf(float(_lamps) / maxf(1.0, plain * NEED), 0.0, 1.0)


## Düz çiviye top değdi.
func touch(ball: Dictionary, pin: Dictionary) -> void:
	if phase == "oyun":
		if pin.lamp == "" or pin.lamp == "bos":
			return
		var suit: String = pin.lamp
		pin.lamp = "bos"
		k._count_hit(ball, pin, 3.0)
		if k.el.SUITS.has(suit):
			if not ball.mute:
				k.el._give_card(ball, suit)
			k.fx.burst(pin.at, k.el.SUITS[suit].tint, 6, 90.0)
		else:
			k.fx.burst(pin.at, Color("fff2b8"), 5, 80.0)
	elif phase == "" and cool <= 0.0 and pin.lamp == "" and not k.wild():
		pin.lamp = ball.cards[-1] if not ball.cards.is_empty() else "ak"


func start() -> void:
	phase = "cat"
	left = CRACK
	slaps = 0
	bumps = 0
	hits = 0
	_pick_suits()
	k._next_event = maxf(k._next_event, 6.0)
	k.play("kay", 0.6, 45, 6.0)
	k.jolt(5.0, CRACK)
	k.note("taban", Vector2(320, 330))


## Patilerin takımı: tahtada en çok çivin olan iki takım.
func _pick_suits() -> void:
	var counts := {}
	for suit: String in k.el.ORDER:
		counts[suit] = 0
	for pin: Dictionary in k._pins:
		if pin.kind != k.PLAIN and pin.life < 0.0:
			for suit: String in k.el.suits_of(pin.kind):
				counts[suit] += int(pin.lv)
	var list: Array = k.el.ORDER.duplicate()
	list.sort_custom(func(a: String, b: String) -> bool: return counts[a] > counts[b] or counts[a] == counts[b] and k.el.ORDER.find(a) < k.el.ORDER.find(b))
	arms[0].suit = list[0]
	arms[1].suit = list[1]


func _fall() -> void:
	phase = "oyun"
	left = PLAY
	_shoot_left = 0.2
	k._ammo = maxi(k._ammo, 4)
	k._flip = 0.0
	k._tilt = 0.0
	k.jolt(11.0, 0.5)
	k.play("patla", 0.6)
	k.shout("TABAN ÇÖKTÜ", Color("ffb84a"))
	k._quip_left = 0.0
	k._talk("Taban gitti. Ben tutarım, SEN ŞAPLAT.", 2)
	if not k.quiet:
		for n in 26:
			_bits.append({"at": Vector2(k.BOX.position.x + 8 + n * 14.6, k.POCKET_Y + randf_range(0, 24)), "vel": Vector2(randf_range(-70, 70), randf_range(-150, 10)), "turn": randf() * TAU, "size": randf_range(7, 17), "tint": k.POCKET_TINT[n * 7 / 26]})


func _close() -> void:
	phase = "kapan"
	left = CLOSE
	k.play("cit", 0.6)
	k.jolt(6.0, 0.3)
	for ball: Dictionary in k._balls:
		if ball.at.y > 250.0:
			ball.vel = Vector2(randf_range(-60, 60), -330.0)
	if hits >= 8:
		k._craft += 1
		k.fx.word(Vector2(320, 236), "%d ŞAPLAK: ÇİVİ YAKLAŞTI" % hits, RetroUI.ACCENT_GREEN, 12, 1.2)
	k._quip_left = 0.0
	k._talk("Geri çaktım. Kimseye anlatma.", 1)


## Bitti ya da yarıda kesildi (F2, coşku): lambalar söner, tahta dinlenir.
func stop() -> void:
	phase = ""
	left = 0.0
	cool = REST
	k._down = Vector2(0, 1)
	for pin: Dictionary in k._pins:
		pin.lamp = ""


func step(delta: float) -> void:
	_squash = maxf(0.0, _squash - delta * 2.6)
	lift = move_toward(lift, 1.0 if open() else 0.0, delta * 3.0)
	for n in range(_bits.size() - 1, -1, -1):
		var bit := _bits[n]
		bit.vel.y += 620.0 * delta
		bit.at += bit.vel * delta
		bit.turn += bit.vel.x * delta * 0.1
		if bit.at.y > 372.0:
			_bits.remove_at(n)
	for arm in arms:
		arm.age += delta
	if phase == "":
		cool = maxf(0.0, cool - delta)
		_count_left -= delta
		if _count_left <= 0.0:
			_count_left = 0.3
			if share() >= 1.0 and k._event.is_empty() and not k.wild() and k._offer.is_empty() and k._hold.is_empty() and not k._balls.is_empty():
				start()
		return
	left -= delta
	match phase:
		"cat":
			if left <= 0.0:
				_fall()
		"oyun":
			_shoot_left -= delta
			if k._ammo > 0 and _shoot_left <= 0.0:
				_shoot_left = 0.45
				k._angle = PI * 0.5 + randf_range(-0.8, 0.8)
				k._shoot()
			if k.pad.tap or k.pad.fire and arms[0].age > 0.42 and arms[1].age > 0.42:
				slap(0)
				slap(1)
			if k.pad.move.x < -0.5:
				slap(0)
			elif k.pad.move.x > 0.5:
				slap(1)
			for n in 2:
				if arms[n].age < 0.1:
					_sweep(n)
			if left <= 0.0 or k._ammo <= 0 and k._balls.is_empty():
				_close()
		"kapan":
			if left <= 0.0:
				k.play("cit", 0.9)
				k.jolt(4.0, 0.15)
				stop()


# ---------------------------------------------------------------- patiler

func _size() -> float:
	return minf(130.0, 106.0 * (1.0 + 0.24 * k.up("kova")) * k.reach())


func _root(n: int) -> Vector2:
	return Vector2(k.BOX.position.x + 4.0 if n == 0 else k.BOX.end.x - 4.0, 294.0)


## Kolun açısı: vuruşta bir anda kalkar, sonra iner.
func _angle(n: int) -> float:
	var age: float = arms[n].age
	if age < 0.13:
		return lerpf(LOW, HIGH, minf(1.0, age / 0.045))
	return lerpf(HIGH, LOW, clampf((age - 0.13) / 0.14, 0.0, 1.0))


func _tip(n: int, angle: float) -> Vector2:
	return _root(n) + Vector2(cos(angle) * arms[n].way, sin(angle)) * _size()


func slap(n: int) -> void:
	if arms[n].age < BEAT:
		return
	arms[n].age = 0.0
	slaps += 1
	k.play("tokat", 1.05 + n * 0.1, 60, -4.0)


## Kalkan pati, taradığı yerdeki bütün topları fareye doğru fırlatır.
func _sweep(n: int) -> void:
	var root := _root(n)
	for ball: Dictionary in k._balls:
		if ball.flat or ball.stuck > 0.0 or k.clock - float(ball.slap) < 0.3:
			continue
		var at: Vector2 = ball.at
		var near := INF
		for angle: float in [LOW, 0.0, HIGH]:
			near = minf(near, at.distance_to(Geometry2D.get_closest_point_to_segment(at, root, _tip(n, angle))))
		if near < 19.0 + k._ball_r(ball):
			_launch(ball, n)


func _launch(ball: Dictionary, n: int) -> void:
	var goal: Vector2 = k.pad.aim
	goal = Vector2(clampf(goal.x, k.BOX.position.x + 14.0, k.BOX.end.x - 14.0), clampf(goal.y, 60.0, 216.0))
	var way: Vector2 = goal - ball.at
	var time := way.length() / 500.0
	ball.vel = way.normalized() * 500.0 - Vector2(0, 0.5 * k.FALL * time)
	ball.slap = k.clock
	ball.age = 0.0
	ball.last = {}
	hits += 1
	k._raise(0.006)
	if not ball.mute:
		k.el._give_card(ball, arms[n].suit)
	k.fx.ring(ball.at, k.el.SUITS[arms[n].suit].tint, 20.0, 0.2)
	k.jolt(2.5, 0.08)
	if k._pins.any(func(pin: Dictionary) -> bool: return pin.kind == "sinek+maca"):
		# LANGIRT KOLU olanın patisi de sıcak vurur.
		ball.hot = maxi(ball.hot, 3)


## Top kola ya da krupiyenin kafasına değdi mi? Doğruysa top delikten düştü.
func collide(ball: Dictionary) -> bool:
	if phase != "oyun":
		return false
	var r: float = k._ball_r(ball)
	var gap: Vector2 = ball.at - HEAD
	if gap.length() < HEAD_R + r:
		var way := gap.normalized() if gap.length() > 0.1 else Vector2.UP
		ball.at = HEAD + way * (HEAD_R + r + 0.5)
		if (ball.vel as Vector2).dot(way) < 0.0:
			ball.vel = way * 250.0 + Vector2(randf_range(-40, 40), -170.0)
			ball.age = minf(ball.age, 6.0)
			_bump(ball)
	if not ball.flat:
		for n in 2:
			var root := _root(n)
			var near := Geometry2D.get_closest_point_to_segment(ball.at, root, _tip(n, _angle(n)))
			var off: Vector2 = ball.at - near
			if off.length() < 8.0 + r and ball.vel.y > -60.0:
				var up := off.normalized() if off.y < 0.0 and off.length() > 0.1 else Vector2.UP
				ball.at = near + up * (8.2 + r)
				var into: float = (ball.vel as Vector2).dot(up)
				if into < 0.0:
					ball.vel -= up * into * 1.25
				ball.vel.x += arms[n].way * 3.0
	return ball.at.y > HOLE


func _bump(ball: Dictionary) -> void:
	if _squash > 0.0:
		return
	_squash = 1.0
	bumps += 1
	k._raise(0.02)
	if bumps % SNEEZE != 0:
		k.fx.word(HEAD + Vector2(0, -38), ["AH", "KAFAM", "OF", "BURNUM", "YAPMA", "HA...", "HA... HA..."][(bumps - 1) % SNEEZE], Color("ffe0a8"), 10 + bumps % SNEEZE)
		k.play("avuc", 0.8, 60)
		return
	# Sekizinci kafa: krupiye hapşırır, bütün toplar havalanır.
	k.note("hapsu", HEAD)
	k.fx.word(HEAD + Vector2(0, -44), "HAPŞUU!", Color("8fe8ff"), 24, 1.0)
	k.fx.burst(HEAD, Color("8fe8ff"), 30, 300.0, Vector2(0, -120))
	k.jolt(9.0, 0.4)
	k.play("patla", 1.7)
	for other: Dictionary in k._balls:
		if other.flat or other.stuck > 0.0:
			continue
		other.vel = Vector2(randf_range(-190, 190), randf_range(-520, -420))
		other.age = 0.0
		other.boost += 0.2


## Deliğe düşen top: ilk saniyelerde ortalık boşalmasın diye geri atılır, yoksa düz cep gibi öder.
func drain(ball: Dictionary) -> bool:
	if not ball.flat and not ball.saved and left > 3.0 and k._balls.size() <= 2:
		ball.saved = true
		ball.at = Vector2(randf_range(200, 440), 60.0)
		ball.vel = Vector2(randf_range(-60, 60), 20.0)
		ball.age = 0.0
		k.fx.word(Vector2(320, 70), "BUNU DÜŞÜRDÜN", Color("ffe0a8"), 11)
		return true
	k.fx.word(Vector2(clampf(ball.at.x, 160, 480), 344), "HAP", Color("ffe0a8"), 10)
	return k._cash(ball, 1.0, Vector2(ball.at.x, 340.0))


## Olay sürerken tahtadaki en çok top: ekran okunsun, para katlanmasın.
func most() -> int:
	return k.MOST_BALLS if phase == "" else 12 + 4 * int(k.up("top"))


func home(at: Vector2) -> Vector2:
	return at if lift <= 0.0 else at.lerp(Vector2(at.x, 80.0 + (at.y - 92.0) * 0.7), lift)


func bot() -> void:
	var list: Array = k._pins.filter(func(pin: Dictionary) -> bool: return pin.kind != k.PLAIN or pin.lamp not in ["", "bos"])
	if not list.is_empty() and int(k.clock * 60.0) % 40 == 0:
		k._bot_aim = list.pick_random().at
	k.pad.aim = k._bot_aim
	# Orta karar oyuncu: top kolun üstüne inince yarısında yetişir.
	k.pad.tap = k._balls.any(func(ball: Dictionary) -> bool: return ball.at.y > 284.0 and ball.vel.y > -20.0) and randf() < 0.09


# ---------------------------------------------------------------- çizim

## Yanan lamba: çivinin altındaki ışık.
func draw_lamp(pin: Dictionary, at: Vector2) -> void:
	var lamp: String = pin.lamp
	if lamp == "bos":
		k.draw_circle(at, 7.0, Color(0, 0, 0, 0.45))
		return
	var tint: Color = k.el.SUITS[lamp].tint if k.el.SUITS.has(lamp) else Color("ffe9a8")
	var beat := 1.0 + 0.12 * sin(k.clock * 5.0 + at.x * 0.1)
	k.draw_circle(at, 12.0 * beat, Color(tint, 0.16))
	k.draw_circle(at, 8.2, Color(tint, 0.75))


## Cepler çatlar: pay büyüdükçe çatlak uzar.
func draw_cracks(off: Vector2) -> void:
	var much := 1.0 if phase == "cat" else float(_lamps) / maxf(1.0, 71.0 * NEED)
	if phase != "" and phase != "cat" or cool > 0.0 or much < 0.25:
		return
	for n in 9:
		if much < 0.25 + n * 0.08:
			break
		var at := Vector2(k.BOX.position.x + 24.0 + (n * 157) % 340, k.POCKET_Y - 1.0) + off
		var line := PackedVector2Array([at])
		for i in 4:
			at += Vector2(((n * 7 + i * 5) % 11 - 5) * 1.6, 7.5)
			line.append(at)
		k.draw_polyline(line, RetroUI.INK_BLACK, 4.0)
		k.draw_polyline(line, Color("ffb84a") if phase == "cat" else Color("3a1020"), 1.5)


func draw_low(off: Vector2) -> void:
	var box: Rect2 = Rect2(k.BOX.position.x, k.POCKET_Y - 12.0, k.BOX.size.x, k.BOX.end.y - k.POCKET_Y + 12.0)
	box.position += off
	k.draw_rect(box, Color("08040c"))
	# Kırık kenar
	var edge := PackedVector2Array([box.position + Vector2(0, -8)])
	for n in 20:
		edge.append(box.position + Vector2(n * 20.0, 3.0 + (n * 53) % 9 if n % 2 == 0 else -5.0 - (n * 31) % 6))
	edge.append(Vector2(box.end.x, box.position.y - 8.0))
	k.draw_polyline(edge, RetroUI.INK_BLACK, 4.0)
	k.draw_polyline(edge, Color("c9385a"), 1.6)
	_draw_dog(off)


func _draw_dog(off: Vector2) -> void:
	var page := W3Art.texture("buldok_k")
	if page == null:
		return
	var rise := 1.0 if phase == "oyun" and left < PLAY - 0.35 else (clampf((PLAY - left) / 0.35, 0.0, 1.0) if phase == "oyun" else clampf(left / CLOSE, 0.0, 1.0))
	var frame := 2 if _squash > 0.0 or bumps % SNEEZE == SNEEZE - 1 else int(k.clock * 1.5) % 2
	var from := W3Art.cell("buldok_k", frame)
	from = Rect2(from.position + Vector2(17, 8), Vector2(50, 58))
	var wide := 104.0 * (1.0 + 0.16 * _squash)
	var tall := 104.0 * (1.0 - 0.16 * _squash)
	var down: float = k.BOX.end.y + 6.0
	var top := down - tall * rise
	var area := Rect2(HEAD.x - wide * 0.53 + off.x, top + off.y, wide, down - top)
	k.draw_texture_rect_region(page, area, Rect2(from.position, Vector2(from.size.x, from.size.y * rise)))


func draw_high(off: Vector2) -> void:
	for n in 2:
		_draw_arm(n, off)
	for bit in _bits:
		k.draw_set_transform(bit.at + off, bit.turn)
		k.draw_rect(Rect2(-bit.size * 0.5 - 1.5, -5.5, bit.size + 3.0, 11), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(-bit.size * 0.5, -4, bit.size, 8), bit.tint)
	k.draw_set_transform(Vector2.ZERO)
	if phase != "oyun":
		return
	# Süre: deliğin ağzında kısalan çizgi
	var wide: float = (k.BOX.size.x - 8.0) * clampf(left / PLAY, 0.0, 1.0)
	k.draw_rect(Rect2(320.0 - wide * 0.5 + off.x, k.BOX.end.y - 4.0 + off.y, wide, 3.0), Color("ffb84a") if left > 3.0 else RetroUI.ACCENT_RED)
	if hits < 3:
		var pulse := 0.75 + 0.25 * sin(k.clock * 8.0)
		k.text(Vector2(320, 238) + off, "SOL TIK: ŞAPLAT, TOP FAREYE UÇAR", 11, Color(1.0, 0.9, 0.5, pulse))
	# Topun uçacağı yer
	var aim: Vector2 = k.pad.aim
	if k.BOX.has_point(aim):
		aim.y = clampf(aim.y, 60.0, 216.0)
		k.draw_arc(aim + off, 9.0, 0, TAU, 16, RetroUI.INK_BLACK, 4.0)
		k.draw_arc(aim + off, 9.0, 0, TAU, 16, Color("ffb84a"), 2.0)


func _draw_arm(n: int, off: Vector2) -> void:
	var out := 1.0 if phase == "oyun" else clampf(left / CLOSE, 0.0, 1.0)
	if phase == "oyun":
		out = clampf((PLAY - left) / 0.25, 0.0, 1.0)
	var way: float = arms[n].way
	var root := _root(n) + off - Vector2(way * 130.0 * (1.0 - out), 0)
	var angle := _angle(n)
	var turn := Vector2(cos(angle) * way, sin(angle))
	var tip := root + turn * _size()
	var back := root - turn * 4.0
	var fur := Color("c98a4a")
	k.draw_line(back, tip, RetroUI.INK_BLACK, 21.0)
	k.draw_circle(tip, 14.5, RetroUI.INK_BLACK)
	k.draw_line(back, tip, fur, 17.0)
	k.draw_line(back + Vector2(0, -5), tip + Vector2(0, -5), fur.lightened(0.25), 5.0)
	# Gömlek kolu ve kol düğmesi
	k.draw_line(back, root + turn * 30.0, RetroUI.INK_BLACK, 25.0)
	k.draw_line(back, root + turn * 28.0, Color("8a1f3c"), 21.0)
	k.draw_line(root + turn * 28.0, root + turn * 33.0, Color("fff2dc"), 22.0)
	k.draw_circle(root + turn * 30.5, 2.4, RetroUI.ACCENT_AMBER)
	# Pati
	k.draw_circle(tip, 12.5, Color("fff0d6"))
	for i in 3:
		var toe := tip + turn.rotated((i - 1) * 0.75) * 9.0
		k.draw_circle(toe, 5.6, RetroUI.INK_BLACK)
		k.draw_circle(toe, 4.2, Color("fff0d6"))
	k.el.card_at(arms[n].suit, root + turn * (_size() * 0.62) + Vector2(0, -1), 19.0, angle * way)
