class_name W3Ball
extends Node2D
## YUVARLA topu: ölen avlar birbirine yapışır, yuvarlanır, ezer, sonunda patlayıp biriktirdiğini öder. Bıçakla vurulunca fırlar.

const FULL := 12
const LIFE := 15.0

var game: W3Game
var room: W3Room
var mass := 0
var stored := 0.0
var vel := Vector2.ZERO
var gone := false
var _sheets: Array[String] = []
var _angle := 0.0
var _life := LIFE
var _hit: Dictionary[int, float] = {}
var _boss_wait := 0.0


func radius() -> float:
	return 11.0 + 5.4 * sqrt(mass)


func box() -> Rect2:
	var r := radius()
	return Rect2(position - Vector2(r, r), Vector2(r, r) * 2.0)


func feed(value: float, sheet: String) -> void:
	mass += 1
	stored += value
	_life = LIFE
	if _sheets.size() < 9:
		_sheets.append(sheet)
	if vel.x == 0.0:
		vel.x = [-70.0, 70.0].pick_random()
	if mass >= FULL:
		pop.call_deferred()


func kick(way: Vector2, power: float) -> void:
	vel += way * 250.0 * power + Vector2(0, -70)
	vel = vel.limit_length(420.0)
	game.fx.ring(position, W3Rules.tint("yuvarla"), radius() + 12.0, 0.2)
	game.audio.play("top", clampf(1.5 - mass * 0.06, 0.7, 1.5), 60)


func tick(delta: float) -> void:
	_life -= delta
	_boss_wait -= delta
	if _life <= 0.0:
		pop()
		return
	vel.y += 760.0 * delta
	position += vel * delta
	var r := radius()
	var ground := room.data.floor_y()
	if position.y > ground - r:
		position.y = ground - r
		if vel.y > 130.0 and not game.quiet:
			game.fx.dust(position + Vector2(0, r), 0.0, 4)
			if room.has_player():
				game.jolt(minf(3.0, mass * 0.4), 0.12)
		vel.y = -vel.y * 0.34 if vel.y > 60.0 else 0.0
	var span := room.span()
	if position.x < span.x + r or position.x > span.y - r:
		position.x = clampf(position.x, span.x + r, span.y - r)
		vel.x = -vel.x * 0.86
	vel.x = move_toward(vel.x, signf(vel.x) * 62.0, 70.0 * delta)
	_angle += vel.x / r * delta
	# Avın kendisi değil kimliği tutulur: ezilen av bu arada silinmiş olur.
	for id: int in _hit.keys():
		_hit[id] -= delta
		if _hit[id] <= 0.0:
			_hit.erase(id)
	var here := box()
	for item: W3Prey in room.prey.duplicate():
		if not item.gone and not item.ghost and not _hit.has(item.get_instance_id()) and here.intersects(item.box()):
			_hit[item.get_instance_id()] = 0.45
			item.hurt(game.blade(room) * (0.7 + 0.12 * mass) * game.progress.rule_power(), Vector2(signf(vel.x), -0.5).normalized(), 0.8)
	if game.boss != null and game.boss.den == room and _boss_wait <= 0.0 and absf(vel.x) > 120.0 and here.intersects(game.boss.box()):
		_boss_wait = 0.6
		game.boss.hurt(game.progress.damage() * (2.0 + 0.7 * mass) * game.progress.rule_power(), Vector2(signf(vel.x), 0), "TOP")
		vel.x = -vel.x * 0.7
		vel.y = -190.0
	if not game.quiet:
		queue_redraw()


func pop() -> void:
	if gone:
		return
	gone = true
	var value := stored * (1.0 + 0.08 * mass)
	room.pay(position, value, true)
	game.fx.burst(position, W3Rules.tint("yuvarla"), 12 + mass * 2, 190.0)
	game.fx.ring(position, W3Rules.tint("yuvarla"), radius() * 2.2, 0.35)
	if room.has_player():
		game.audio.play("patla", 1.3)
		game.jolt(2.0 + mass * 0.3, 0.2)
	room.drop_ball(self)


func _draw() -> void:
	var r := radius()
	draw_circle(Vector2.ZERO, r + 1.4, RetroUI.INK_BLACK)
	draw_circle(Vector2.ZERO, r, Color("6a4030"))
	draw_circle(Vector2(-r * 0.2, -r * 0.24), r * 0.72, Color("8f5a3c"))
	for i in _sheets.size():
		var a := _angle + i * 2.4
		var far := r * (0.16 + 0.66 * sqrt(float(i) / 9.0))
		draw_set_transform(Vector2.from_angle(a) * far, a * 1.0 + i, Vector2.ONE)
		var page: int = W3Art.FRAMES.get(_sheets[i], 1) - 1
		W3Art.stamp(self, _sheets[i], page if _sheets[i] != "yavru" else 0, Vector2.ZERO, W3Art.PX * (0.62 if mass > 3 else 0.8))
	draw_set_transform(Vector2.ZERO)
	draw_arc(Vector2.ZERO, r + 0.6, -2.7, -1.2, 10, Color(W3Rules.tint("yuvarla"), 0.8), 1.5)