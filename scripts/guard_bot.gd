class_name GuardBot
extends Node2D
## "Site Güvenliği Dayı": prizin yanında plastik sandalyede oturur, yaklaşan düşmana terlik fırlatır.
## Orb'lara hiç karışmaz; oyuncu orb kırarken prizi o bekler.

const Art := preload("res://scripts/pixel_art.gd")
const RANGE := 235.0
const PUSH_RADIUS := 130.0
const SHOUTS := ["Hop hemserim!", "Nereye?", "Kart goster!", "Cay ictirmediniz", "Bas geri!", "Kimi aradin?", "Ziyaretci yasak"]


class Slipper extends Node2D:
	var target: Node2D
	var damage := 0.0
	var _life := 1.6
	var _heading := Vector2.UP

	func _process(delta: float) -> void:
		if not GameManager.is_gameplay_active():
			return
		_life -= delta
		if _life <= 0.0:
			queue_free()
			return
		rotation += delta * 22.0
		if is_instance_valid(target) and target.can_take_damage():
			_heading = global_position.direction_to(target.global_position)
			if global_position.distance_to(target.global_position) <= 430.0 * delta + 12.0:
				Art.burst(get_parent(), target.global_position, Color("ffd23f"), false, 6)
				if target is Cockroach:
					target.shove(global_position - _heading * 20.0, 190.0)
				target.take_damage(damage, true)
				queue_free()
				return
		global_position += _heading * 430.0 * delta

	func _draw() -> void:
		draw_rect(Rect2(-4, -9, 8, 18), Color("0e0e14"))
		draw_rect(Rect2(-3, -8, 6, 16), Color("a8693c"))
		draw_rect(Rect2(-3, -5, 6, 5), Color("ffd23f"))


var _cooldown := 0.6
var _throws := 0
var _swing := 0.0
var _clock := randf() * TAU
var _shout := ""
var _shout_left := 0.0
var _facing := 1.0


func _ready() -> void:
	z_index = 6


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_clock += delta
	_swing = maxf(0.0, _swing - delta * 4.5)
	_shout_left = maxf(0.0, _shout_left - delta)
	_cooldown -= delta * GameManager.bot_speed
	queue_redraw()
	if _cooldown > 0.0:
		return
	var targets := _targets()
	if targets.is_empty():
		return
	_cooldown = GameManager.guard_interval
	_throws += 1
	_swing = 1.0
	_facing = signf(targets[0].global_position.x - global_position.x + 0.01)
	for i in 1 + int(GameManager.stat("guard_multi")):
		var shot := Slipper.new()
		shot.target = targets[i % targets.size()]
		shot.damage = GameManager.guard_damage
		get_parent().add_child(shot)
		shot.global_position = global_position + Vector2(_facing * 9, -20 - i * 5)
	if _throws % 5 == 0 and GameManager.get_upgrade_level("jp_guard_push") > 0:
		_push()
	elif _shout_left <= 0.0 and randf() < 0.16:
		_say(SHOUTS.pick_random())


func _say(line: String) -> void:
	_shout = line
	_shout_left = 1.5


func _targets() -> Array[Node2D]:
	var center := BaseZone.CONTACT.get_center()
	var found: Array[Node2D] = []
	for bug: Node2D in get_tree().get_nodes_in_group(Cockroach.GROUP):
		if bug.can_take_damage() and bug.global_position.distance_to(center) <= RANGE:
			found.append(bug)
	found.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return center.distance_squared_to(a.global_position) < center.distance_squared_to(b.global_position))
	if found.is_empty():
		for boss: Node2D in get_tree().get_nodes_in_group(&"boss"):
			if boss.can_take_damage():
				found.append(boss)
	return found


func _push() -> void:
	_say("HOP HEMSERIM NEREYE?!")
	var center := BaseZone.CONTACT.get_center()
	get_tree().call_group(CockroachSpawner.GROUP, "shockwave", center, PUSH_RADIUS, Color("ffd23f"), 0.3)
	GameManager.request_screen_shake.emit(3.0, 0.15)
	for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
		if bug.can_take_damage() and bug.global_position.distance_to(center) <= PUSH_RADIUS:
			bug.shove(center, 420.0)
			bug.take_damage(GameManager.guard_damage, true)


func _draw() -> void:
	var ink := Color("0e0e14")
	var breath := sin(_clock * 2.4)
	draw_set_transform(Vector2(0, 13), 0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 14, Color("06081199"))
	draw_set_transform(Vector2.ZERO, 0, Vector2(_facing, 1))
	# Beyaz plastik sandalye.
	draw_rect(Rect2(-13, -14, 5, 27), ink)
	draw_rect(Rect2(-12, -13, 3, 25), Color("f3f5fb"))
	draw_rect(Rect2(-13, 1, 24, 5), ink)
	draw_rect(Rect2(-12, 2, 22, 3), Color("f3f5fb"))
	draw_rect(Rect2(7, 5, 4, 8), ink)
	draw_rect(Rect2(8, 5, 2, 7), Color("d5d9e6"))
	# Bacaklar, göbek, gömlek.
	draw_line(Vector2(0, 0), Vector2(11, 1), ink, 7)
	draw_line(Vector2(0, 0), Vector2(11, 1), Color("26358c"), 4)
	draw_line(Vector2(11, 1), Vector2(12, 11), ink, 6)
	draw_line(Vector2(11, 1), Vector2(12, 11), Color("26358c"), 3)
	draw_rect(Rect2(-9, -14, 15, 16), ink)
	draw_rect(Rect2(-8, -13, 13, 14), Color("8fb4e8"))
	draw_circle(Vector2(3, -4), 5.0 + 0.5 * breath, Color("8fb4e8"))
	draw_rect(Rect2(-2, -13, 2, 10), Color("26358c"))
	draw_rect(Rect2(2, -11, 3, 3), Color("ffd23f"))
	# Kafa, bıyık, şapka.
	var head := Vector2(0, -21 + 0.7 * breath)
	draw_rect(Rect2(head + Vector2(-7, -5), Vector2(14, 13)), ink)
	draw_rect(Rect2(head + Vector2(-6, -4), Vector2(12, 11)), Color("ffc59a"))
	draw_rect(Rect2(head + Vector2(0, -1), Vector2(2, 2)), ink)
	draw_rect(Rect2(head + Vector2(4, -1), Vector2(2, 2)), ink)
	draw_rect(Rect2(head + Vector2(-1, 3), Vector2(8, 3)), Color("3a2a22"))
	draw_rect(Rect2(head + Vector2(-8, -9), Vector2(16, 5)), ink)
	draw_rect(Rect2(head + Vector2(-7, -8), Vector2(14, 3)), Color("26358c"))
	draw_rect(Rect2(head + Vector2(4, -5), Vector2(7, 2)), ink)
	# Fırlatan kol.
	var arm := Vector2.from_angle(lerpf(0.5, -2.2, _swing)) * 13.0
	draw_line(Vector2(-3, -10), Vector2(-3, -10) + arm, ink, 6)
	draw_line(Vector2(-3, -10), Vector2(-3, -10) + arm, Color("8fb4e8"), 3)
	draw_circle(Vector2(-3, -10) + arm, 3, Color("ffc59a"))
	draw_set_transform(Vector2.ZERO)
	if _shout_left > 0.0:
		draw_string_outline(ThemeDB.fallback_font, Vector2(-70, -36), _shout, HORIZONTAL_ALIGNMENT_CENTER, 140, 10, 4, ink)
		draw_string(ThemeDB.fallback_font, Vector2(-70, -36), _shout, HORIZONTAL_ALIGNMENT_CENTER, 140, 10, Color("ffe98a"))
