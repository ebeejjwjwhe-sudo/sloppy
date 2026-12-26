class_name W3Boss
extends Node2D
## ÜCRETSİZ_FULL_KURULUM.EXE'nin Kurulum Sihirbazı. Hamleleri:
## İLERİ (üç atılış, üstünden zıpla), ARAÇ ÇUBUĞU (yağar, yavru olur), SÖZLEŞME (taban metinle dolar, kutucuğa çık),
## Kafası sahanlıktır: üstüne inen çarpılmaz, orada durup kestiği her yöne vurur (HEAD_GAIN), RIDE sonra silkelenip atılır.
## ELLER (iki boydan uçan el), %99 (takılır: yumuşar). Yarı canda YENİDEN BAŞLATMA: hızlanır, %99 bu kez %100 olup patlar.

enum Move { REST, NEXT, BARS, DEAL, HANDS, STUCK, RAGE, DYING }

const HEALTH := 10000.0
const REST_TIME := 0.85
const HEAD_GAIN := 1.6
const RIDE := 3.4
const RIDE_WARN := 2.3
const NAMES := {Move.NEXT: "İLERİ  >  İLERİ  >  İLERİ", Move.BARS: "ARAÇ ÇUBUĞU DA GELSİN Mİ?", Move.DEAL: "SÖZLEŞMEYİ OKU", Move.HANDS: "ELDEN KURULUM", Move.STUCK: "%99", Move.RAGE: "YENİDEN BAŞLATMA GEREKİYOR"}

var game: W3Game
var hp := HEALTH
var max_hp := HEALTH
var rage := false
var mark := 0.0
var move := Move.REST
## Hamlenin içinde geçen süre.
var clock := 0.0
var face := -1
var vel := Vector2.ZERO
## Yağan çubuklar: {x, y, wait}; uçan eller: {at, way, wait, life}
var bars: Array[Dictionary] = []
var hands: Array[Dictionary] = []
var flood := 0.0
## Disket kafasının üstünde mi?
var ridden := false
var _ride := 0.0
var _order: Array[Move] = []
var _dash := 0
var _dash_way := -1
var _echoes: Array[Dictionary] = []
var _flash := 0.0
var _age := 0.0
var _touch := 0.0
var _rot := 0.0
var _body: Sprite2D
var _glow: PointLight2D
var _signs := Node2D.new()


func setup(to_game: W3Game, at: Vector2) -> void:
	game = to_game
	position = at
	max_hp = HEALTH * (1.0 + 0.8 * minf(6.0, game.progress.boss_wins))
	hp = max_hp
	z_index = 6
	_body = W3Art.sprite("sihirbaz")
	add_child(_body)
	_glow = W3Art.lamp(Color("9a8cff"), 130.0, 0.8)
	_glow.position.y = -60.0
	add_child(_glow)
	_signs.material = W3Art.bright()
	_signs.z_index = 3
	_signs.draw.connect(_draw_signs)
	add_child(_signs)


func ground() -> float:
	return game.arena.data.floor_y()


func center() -> Vector2:
	return position - Vector2(0, 52)


func low() -> bool:
	return move == Move.NEXT and clock > 0.0


func box() -> Rect2:
	return Rect2(position.x - 30, position.y - 100, 60, 100) if not low() else Rect2(position.x - 34, position.y - 78, 68, 78)


## Oyuncuya değen yer: atılırken eğilir, üstünden atlanabilir.
func bite_box() -> Rect2:
	return Rect2(position.x - 26, position.y - 84, 52, 84) if not low() else Rect2(position.x - 28, position.y - 34, 56, 34)


## Kafanın üstü (basılan yer). Ölürken ve yeniden başlarken yoktur.
func head() -> Rect2:
	if move == Move.DYING or move == Move.RAGE:
		return Rect2()
	return Rect2(position.x - 26, box().position.y, 52, 5)


func touch_point(from: Vector2) -> Vector2:
	var area := box()
	return from.clamp(area.position, area.end)


func pace() -> float:
	return 1.3 if rage else 1.0


## Alınan hasarın çarpanı: %99'da takılıyken yumuşar.
func softness() -> float:
	return 2.2 if move == Move.STUCK else 1.0


# ---------------------------------------------------------------- darbe

func hurt(amount: float, way: Vector2, _word := "") -> void:
	if move == Move.DYING or move == Move.RAGE:
		return
	amount *= softness()
	hp -= amount
	_flash = 0.08
	if move == Move.REST or move == Move.STUCK:
		vel.x += way.x * 26.0
	game.rules.fire(game.arena.rules, "boss_hurt", self, amount)
	_check()


func rot(amount: float) -> void:
	hp -= amount
	_rot += amount
	if _rot > max_hp * 0.01:
		game.fx.word(center() + Vector2(0, -50), W3Progress.short(_rot), W3Rules.tint("bulasma"), 9)
		_rot = 0.0
	_check()


## TEKRAR: vuruşun yankısı.
func echo(amount: float) -> void:
	if _echoes.size() < 30:
		_echoes.append({"left": 1.0, "amount": amount})


func _check() -> void:
	if move == Move.DYING:
		return
	if hp <= 0.0:
		hp = 0.0
		_enter(Move.DYING)
		bars.clear()
		hands.clear()
		flood = 0.0
		game.audio.play("ofke", 0.6)
		game.jolt(9.0, 1.4)
		game.tell(&"boss_dying")
	elif not rage and hp < max_hp * 0.5:
		rage = true
		_order.clear()
		bars.clear()
		hands.clear()
		flood = 0.0
		_enter(Move.RAGE)
		game.audio.play("ofke")
		game.jolt(7.0, 0.9)
		game._music()
		game.tell(&"rage")


func player_hit() -> void:
	game.arena.hit_player()


# ---------------------------------------------------------------- hamleler

func _enter(to: Move) -> void:
	move = to
	clock = 0.0
	_dash = 0
	if to in [Move.NEXT, Move.BARS, Move.DEAL, Move.HANDS, Move.STUCK]:
		game.audio.play("sihir", 1.0 + 0.1 * int(to), 100)


func _pick() -> Move:
	if _order.is_empty():
		_order = [Move.NEXT, Move.BARS, Move.HANDS, Move.DEAL]
		_order.shuffle()
		_order.append(Move.STUCK)
	return _order.pop_front()


func tick(delta: float) -> void:
	_age += delta
	_flash = maxf(0.0, _flash - delta)
	_touch -= delta
	clock += delta * pace()
	var hunter := game.player
	var from_x := position.x
	var top := head()
	ridden = top.has_area() and hunter.grounded and absf(hunter.position.y - top.position.y) < 1.5 and absf(hunter.position.x - position.x) < 26.0 + W3Player.HALF
	if move != Move.NEXT and move != Move.DYING:
		face = 1 if hunter.position.x > position.x else -1
	match move:
		Move.REST:
			var goal := clampf(hunter.position.x - face * 120.0, -270.0, 270.0)
			vel.x = move_toward(vel.x, clampf(goal - position.x, -60.0, 60.0), 240.0 * delta)
			if clock > REST_TIME:
				_enter(_pick())
		Move.NEXT:
			_tick_next(delta)
		Move.BARS:
			_tick_bars()
		Move.DEAL:
			_tick_deal(delta)
		Move.HANDS:
			_tick_hands()
		Move.STUCK:
			_tick_stuck(delta)
		Move.RAGE:
			vel.x = 0.0
			if clock > 1.9:
				_enter(Move.REST)
		Move.DYING:
			vel.x = 0.0
			if fmod(clock, 0.14) < delta:
				game.fx.burst(center() + Vector2(randf_range(-34, 34), randf_range(-46, 46)), Color("9a8cff"), 12, 190.0)
				game.audio.play("patla", randf_range(0.8, 1.5), 90)
			if clock > 1.7:
				_die()
				return
	position.x = clampf(position.x + vel.x * delta, -292.0, 292.0)
	_carry(delta, position.x - from_x)
	_move_bars(delta)
	_move_hands(delta)
	for i in range(_echoes.size() - 1, -1, -1):
		_echoes[i].left -= delta
		if _echoes[i].left <= 0.0:
			var blow: float = _echoes[i].amount
			_echoes.remove_at(i)
			hp -= blow
			game.fx.slash(center(), randf() * TAU, 46.0, 1.0, W3Rules.tint("tekrar"), 0.2)
			_check()
	if move != Move.DYING and move != Move.RAGE and move != Move.STUCK and _touch <= 0.0 and not ridden and hunter.position.y > box().position.y + 18.0 and bite_box().intersects(hunter.box()):
		_touch = 0.5
		game.shove(center(), 1.2)
	if not game.quiet:
		_dress(delta)


# Kafasındakini taşır, sonra silkeler.
func _carry(delta: float, moved: float) -> void:
	if not ridden:
		_ride = maxf(0.0, _ride - delta * 1.5)
		return
	var me := game.player
	var top := head()
	if not top.has_area():
		return
	if _ride <= 0.0:
		game.tell(&"riding")
	me.position = Vector2(me.position.x + moved, top.position.y)
	var before := _ride
	_ride += delta
	if before < RIDE_WARN and _ride >= RIDE_WARN:
		game.audio.play("ret", 0.7)
		game.fx.word(me.center() - Vector2(0, 34), "SİLKELENİYOR!", RetroUI.ACCENT_RED, 11, 0.9)
	if _ride >= RIDE:
		_ride = 0.0
		ridden = false
		me.bounce(92.0)
		me.vel.x = -face * 150.0
		me.safe = maxf(me.safe, 0.4)
		game.audio.play("top", 0.8)
		game.jolt(3.0, 0.15)
		game.fx.ring(me.position, Color("9a8cff"), 46.0, 0.3)


# Ok yönü yanar, sonra atılır; öfkede dört kez.
func _tick_next(delta: float) -> void:
	const WARN := 0.55
	const RUSH := 0.62
	if clock < WARN:
		if clock <= delta * pace() + 0.001:
			_dash_way = 1 if game.player.position.x > position.x else -1
			face = _dash_way
			game.audio.play("ileri", 1.0 + 0.12 * _dash, 60)
		vel.x = -_dash_way * 40.0
		return
	vel.x = _dash_way * 440.0 * pace()
	if fmod(_age, 0.05) < delta:
		game.fx.dust(position, -_dash_way, 2)
	if clock > WARN + RUSH or absf(position.x + vel.x * delta) >= 290.0:
		_dash += 1
		clock = 0.0
		vel.x = 0.0
		game.jolt(3.0, 0.15)
		if _dash >= (4 if rage else 3):
			_enter(Move.REST)


func _tick_bars() -> void:
	vel.x = 0.0
	if bars.is_empty() and clock < 0.1:
		for i in (7 if rage else 5):
			var x := game.player.position.x if i == 0 else randf_range(-280.0, 280.0)
			bars.append({"x": clampf(x, -290.0, 290.0), "y": game.arena.data.area.position.y + 20.0, "wait": 0.65 + i * 0.2, "vel": 0.0})
	if clock > 2.6:
		_enter(Move.REST)


func _move_bars(delta: float) -> void:
	for i in range(bars.size() - 1, -1, -1):
		var bar := bars[i]
		bar.wait -= delta * pace()
		if bar.wait > 0.0:
			continue
		bar.vel += 1100.0 * delta
		bar.y += bar.vel * delta
		if Rect2(bar.x - 19.0, bar.y - 9.0, 38.0, 18.0).intersects(game.player.box()):
			game.shove(Vector2(bar.x, bar.y), 0.9)
		if bar.y >= ground() - 9.0:
			bars.remove_at(i)
			game.fx.dust(Vector2(bar.x, ground()), 0.0, 5)
			game.jolt(1.6, 0.1)
			game.audio.play("kon", 0.7, 60)
			if game.arena.count(["cubuk"]) < (4 if rage else 3):
				game.arena.add_prey("cubuk", Vector2(bar.x, ground()))


# Metin tabandan yükselir; kutucuklu raflar güvenlidir.
func _tick_deal(delta: float) -> void:
	const WARN := 1.25
	const HOLD := 1.5
	vel.x = move_toward(vel.x, 0.0, 300.0 * delta)
	if clock < WARN:
		flood = 0.0
	elif clock < WARN + HOLD:
		flood = move_toward(flood, 1.0, delta * 6.0)
		if flood > 0.4 and game.player.position.y > ground() - 26.0:
			game.shove(game.player.position + Vector2(-game.player.face * 10.0, 10), 1.3)
	else:
		flood = move_toward(flood, 0.0, delta * 5.0)
		if flood <= 0.0:
			_enter(Move.REST)


# Eller önce titrer, sonra dümdüz uçar: biri yerden, biri kafa hizasından.
func _tick_hands() -> void:
	vel.x = 0.0
	var shots := 5 if rage else 3
	if hands.is_empty() and clock < 0.1:
		for i in shots:
			var way := -1.0 if i % 2 == 0 else 1.0
			hands.append({"at": Vector2(-way * 312.0, ground() - (16.0 if i % 2 == 0 else 46.0)), "way": way, "wait": 0.7 + i * 0.55, "life": 3.0})
	if clock > 1.4 + shots * 0.55:
		_enter(Move.REST)


func _move_hands(delta: float) -> void:
	for i in range(hands.size() - 1, -1, -1):
		var hand := hands[i]
		hand.wait -= delta * pace()
		if hand.wait > 0.0:
			continue
		hand.at.x += hand.way * 330.0 * pace() * delta
		if Rect2(hand.at - Vector2(13, 9), Vector2(26, 18)).intersects(game.player.box()):
			game.shove(hand.at, 1.0)
		if absf(hand.at.x) > 330.0:
			hands.remove_at(i)


func _tick_stuck(delta: float) -> void:
	vel.x = move_toward(vel.x, 0.0, 200.0 * delta)
	if clock > 0.8 and clock - delta * pace() <= 0.8:
		game.audio.play("yuzde")
		game.tell(&"stuck")
	if clock > 4.2:
		if rage:
			# Bu kez %100 olur: çevresi patlar.
			game.fx.ring(center(), RetroUI.ACCENT_RED, 124.0, 0.4)
			game.fx.burst(center(), Color("ffb05a"), 50, 300.0)
			game.audio.play("patla", 0.7)
			game.jolt(8.0, 0.5)
			if game.player.center().distance_to(center()) < 118.0:
				game.shove(center(), 1.5)
		_enter(Move.REST)


func _die() -> void:
	game.fx.split(_body, 0.5, Color("9a8cff"))
	game.fx.burst(center(), RetroUI.ACCENT_AMBER, 80, 340.0)
	game.fx.ring(center(), Color.WHITE, 200.0, 0.7)
	game.freeze(0.3)
	game.audio.play("kapi", 0.8)
	game.arena.win()
	queue_free()


# ---------------------------------------------------------------- görünüş

func _dress(_delta: float) -> void:
	var pose := int(_age * 3.0) % 2
	match move:
		Move.NEXT:
			pose = 2 if clock < 0.55 else 3
		Move.BARS, Move.DEAL, Move.HANDS:
			pose = 4
		Move.STUCK:
			pose = 5
		Move.RAGE, Move.DYING:
			pose = 7
	if _flash > 0.0 and move != Move.NEXT:
		pose = 6
	W3Art.show_frame(_body, pose)
	var tall := _body.texture.get_height() * W3Art.PX if _body.texture != null else 120.0
	var bob := 3.0 * sin(_age * 2.4) if move != Move.STUCK else 0.0
	_body.position = Vector2(randf_range(-2, 2) if move in [Move.RAGE, Move.DYING] or ridden and _ride > RIDE_WARN else 0.0, -tall * 0.5 + bob)
	_body.scale = Vector2(face, 1.0) * W3Art.PX
	_body.rotation = vel.x * 0.0004
	_body.modulate = Color(5, 5, 5) if _flash > 0.0 else (Color(1.25, 0.82, 0.86) if rage else Color.WHITE)
	_glow.color = Color("ff6a5a") if rage else Color("9a8cff")
	_signs.queue_redraw()


func _draw_signs() -> void:
	var here := -position
	var font := W3Fx.FONT
	if move == Move.NEXT and clock < 0.55:
		for i in 4:
			var x := _dash_way * (46.0 + i * 26.0 + fmod(_age * 60.0, 26.0))
			var ink := Color(RetroUI.ACCENT_GREEN, 1.0 - i * 0.2)
			_signs.draw_colored_polygon(PackedVector2Array([Vector2(x, -30), Vector2(x + _dash_way * 14, -18), Vector2(x, -6)]), ink)
	if move == Move.NEXT and clock >= 0.55:
		for i in 5:
			_signs.draw_line(Vector2(-_dash_way * (30 + i * 9), -8 - i * 15), Vector2(-_dash_way * (76 + i * 13), -8 - i * 15), Color(1, 1, 1, 0.5 - i * 0.08), 2.0)
	for bar in bars:
		if bar.wait > 0.0:
			var k: float = 1.0 - clampf(bar.wait / 0.65, 0.0, 1.0)
			_signs.draw_rect(Rect2(here + Vector2(bar.x - 19.0 * k, ground() - 3.0), Vector2(38.0 * k, 3)), Color(RetroUI.ACCENT_RED, 0.8))
			_signs.draw_rect(Rect2(here + Vector2(bar.x - 0.5, game.arena.data.area.position.y + 20.0), Vector2(1, 206)), Color(RetroUI.ACCENT_RED, 0.25 * k))
		W3Art.stamp(_signs, "cubuk", 0, here + Vector2(bar.x + (randf_range(-1, 1) if bar.wait > 0.0 else 0.0), bar.y))
	for hand in hands:
		var spot: Vector2 = here + hand.at
		if hand.wait > 0.0:
			if hand.wait < 0.7:
				_signs.draw_rect(Rect2(here + Vector2(-330, hand.at.y - 1.0), Vector2(660, 2)), Color(RetroUI.ACCENT_RED, 0.5 * (1.0 - hand.wait / 0.7)))
				spot.x += hand.way * 14.0 + randf_range(-2, 2)
			else:
				continue
		_signs.draw_set_transform(spot, 0.0, Vector2(hand.way, 1))
		W3Art.stamp(_signs, "sihirbaz_el", 1, Vector2.ZERO)
		_signs.draw_set_transform(Vector2.ZERO)
	if move == Move.DEAL:
		_draw_deal(here, font)
	if move == Move.STUCK:
		var share := minf(0.99, clock / 0.8)
		if rage and clock > 3.4:
			_signs.draw_arc(Vector2(0, -52), 118.0, 0, TAU, 40, Color(RetroUI.ACCENT_RED, 0.4 + 0.4 * sin(_age * 30.0)), 2.0)
			share = 1.0
		_signs.draw_rect(Rect2(-42, -142, 84, 12), RetroUI.INK_BLACK)
		_signs.draw_rect(Rect2(-40, -140, 80, 8), Color("2b2638"))
		_signs.draw_rect(Rect2(-40, -140, 80 * share, 8), RetroUI.ACCENT_GREEN if share < 1.0 else RetroUI.ACCENT_RED)
		_signs.draw_string_outline(font, Vector2(-16, -146), "%%%d" % int(share * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, RetroUI.INK_BLACK)
		_signs.draw_string(font, Vector2(-16, -146), "%%%d" % int(share * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)


func _draw_deal(here: Vector2, font: Font) -> void:
	const LINES := ["MADDE 1: RUHUN BİZİM", "MADDE 14: BÖBREK OPSİYONEL", "MADDE 88: İLERİ = EVET", "MADDE 404: BULUNAMADI", "KÜÇÜK YAZI: ÇOK KÜÇÜK"]
	var y := here.y + ground()
	var warn := 0.35 + 0.3 * sin(_age * 22.0)
	if flood <= 0.0:
		_signs.draw_rect(Rect2(here.x - 330, y - 26, 660, 26), Color(RetroUI.ACCENT_RED, warn * 0.5))
		return
	var tall := 30.0 * flood
	_signs.draw_rect(Rect2(here.x - 330, y - tall, 660, tall), Color("fbf3df"))
	_signs.draw_rect(Rect2(here.x - 330, y - tall, 660, 2), RetroUI.INK_BLACK)
	for row in 3:
		if tall < 10.0 + row * 9.0:
			break
		var shift := fmod(_age * (40.0 + row * 14.0), 180.0)
		for i in 5:
			_signs.draw_string(font, Vector2(here.x - 330 - shift + i * 180.0 + 180.0, y - tall + 9.0 + row * 9.0), LINES[(i + row) % 5], HORIZONTAL_ALIGNMENT_LEFT, 168, 8, Color("5a4a68"))