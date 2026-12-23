class_name SwarmBot
extends Node2D
## "Stajyer": monitör kafalı, kravatlı maaşsız bot. Orb'lara koşar, zıplar ve klavyeyi kafasına indirir.

const Art := preload("res://scripts/pixel_art.gd")
const SPEED := 165.0
const WINDUP := 0.16
const RECOVER := 0.14
const SHOUTS := ["maas yatti mi?", "Ctrl+Orb!", "CV'me yazarim", "staj defteri!", "hallederiz abi", "bu benim isim mi?", "mesai kac?", "deploy ettim"]
const SHIRTS := [Color("5cc8ff"), Color("ff9d5c"), Color("9dff7a"), Color("ff7ad1"), Color("ffe45c")]
enum State { RUN, WINDUP, RECOVER }

var approach := Vector2.RIGHT
var _state := State.RUN
var _timer := 0.0
var _cooldown := 0.0
var _phase := randf() * TAU
var _facing := 1.0
var _target: Node2D
var _shout := ""
var _shout_left := 0.0
var _idle := false


func _ready() -> void:
	z_index = 3


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	queue_redraw()
	_phase += delta * 14.0
	_shout_left = maxf(0.0, _shout_left - delta)
	_cooldown = maxf(0.0, _cooldown - delta * GameManager.bot_speed)
	if _state != State.RUN:
		_timer -= delta * GameManager.bot_speed
		if _timer <= 0.0:
			if _state == State.WINDUP:
				_slam()
				_state = State.RECOVER
				_timer = RECOVER
			else:
				_state = State.RUN
		return
	if not is_instance_valid(_target) or not _target.can_take_damage():
		_target = _nearest_target()
	_idle = _target == null
	if _idle:
		return
	# Her stajyer hedefe kendi tarafından yanaşır, üst üste binmezler.
	var spot := _target.global_position + Vector2(signf(approach.x + 0.01) * 23.0, approach.y * 9.0)
	_facing = signf(_target.global_position.x - global_position.x + 0.01)
	global_position = global_position.move_toward(spot, SPEED * GameManager.bot_speed * delta)
	if _cooldown <= 0.0 and global_position.distance_to(spot) < 3.0:
		_state = State.WINDUP
		_timer = WINDUP


func _slam() -> void:
	_cooldown = GameManager.swarm_interval
	if not is_instance_valid(_target) or not _target.can_take_damage():
		return
	Art.burst(get_parent(), global_position + Vector2(_facing * 18, -4), Color("ffe45c"), false, 6)
	if _target is SlopObject:
		_target.take_damage(GameManager.swarm_damage, true, false, false, "", 1.0, global_position)
	else:
		_target.take_damage(GameManager.swarm_damage, true)
	if _shout_left <= 0.0 and randf() < 0.10:
		_shout = SHOUTS.pick_random()
		_shout_left = 1.4


func _nearest_target() -> Node2D:
	var nearest: Node2D
	var best := INF
	for group: StringName in [SlopObject.GROUP, CodeBlock.GROUP, &"boss"]:
		for obj: Node2D in get_tree().get_nodes_in_group(group):
			if not obj.can_take_damage():
				continue
			# Boss sahnedeyken stajyer cesaretlenir.
			var distance := global_position.distance_squared_to(obj.global_position) * (0.1 if obj is BossCockroach else 1.0)
			if distance < best:
				best = distance
				nearest = obj
	return nearest


func _draw() -> void:
	var run := _state == State.RUN and not _idle
	var hop := absf(sin(_phase)) * 3.0 if run else 0.0
	var arm := -0.5 + 0.25 * sin(_phase)
	var squash := Vector2.ONE
	if _state == State.WINDUP:
		var t := 1.0 - clampf(_timer / WINDUP, 0, 1)
		hop = 13.0 * sin(t * PI * 0.5)
		arm = -2.4 * t
		squash = Vector2(0.88, 1.15)
	elif _state == State.RECOVER:
		arm = 0.9
		squash = Vector2(1.25, 0.75)
	draw_set_transform(Vector2(0, 11), 0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 8, Color("06081199"))
	var ink := Color("0e0e14")
	draw_set_transform(Vector2(0, -hop), 0.10 * sin(_phase) if run else 0.0, Vector2(_facing, 1) * squash)
	for side: int in [-1, 1]:
		var step := sin(_phase + (PI if side > 0 else 0.0)) * 3.0 if run else 0.0
		draw_line(Vector2(side * 3, 6), Vector2(side * 3 + step, 11), ink, 3)
	# Gömlek ve kravat.
	draw_rect(Rect2(-6, -1, 12, 9), ink)
	draw_rect(Rect2(-5, 0, 10, 7), SHIRTS[get_index() % SHIRTS.size()])
	draw_rect(Rect2(-1, 0, 2, 6), Color("e63946"))
	# Tüplü monitör kafa.
	draw_rect(Rect2(-9, -16, 18, 15), ink)
	draw_rect(Rect2(-8, -15, 16, 13), Color("c4bead"))
	draw_rect(Rect2(-6, -13, 12, 9), Color("10261a"))
	var face := Color("5ce65c")
	if _idle:
		draw_line(Vector2(-4, -9), Vector2(-1, -9), face)
		draw_line(Vector2(2, -9), Vector2(5, -9), face)
	elif _state == State.WINDUP:
		draw_line(Vector2(-4, -11), Vector2(-1, -9), face)
		draw_line(Vector2(5, -11), Vector2(2, -9), face)
		draw_rect(Rect2(-2, -7, 5, 2), face)
	else:
		draw_rect(Rect2(-4, -11, 2, 3), face)
		draw_rect(Rect2(2, -11, 2, 3), face)
		draw_line(Vector2(-2, -6), Vector2(2, -6), face)
	# Klavye.
	var hand := Vector2(5, 2)
	var tip := hand + Vector2.from_angle(arm) * 16.0
	draw_line(hand, tip, ink, 8)
	draw_line(hand, tip, Color("efece2"), 5)
	for i in 4:
		draw_rect(Rect2(hand.lerp(tip, 0.2 + i * 0.22) - Vector2.ONE, Vector2(2, 2)), Color("6e685b"))
	draw_set_transform(Vector2.ZERO)
	var line := "zzz" if _idle else (_shout if _shout_left > 0.0 else "")
	if line != "":
		draw_string_outline(ThemeDB.fallback_font, Vector2(-40, -24 - hop), line, HORIZONTAL_ALIGNMENT_CENTER, 80, 8, 3, ink)
		draw_string(ThemeDB.fallback_font, Vector2(-40, -24 - hop), line, HORIZONTAL_ALIGNMENT_CENTER, 80, 8, Color("ffe98a"))
