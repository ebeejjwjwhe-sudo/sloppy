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
		CastArt.stamp(self, "slipper")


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
	if GameManager.lights_out:
		if _shout_left <= 0.0 and randf() < delta * 0.8:
			_say("GÖREMİYOM HEMŞERİM!")
		return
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
		for boss: Node2D in get_tree().get_nodes_in_group(&"boss_targets"):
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
	var pose := int(_clock * 1.6) % 2
	if _swing > 0.35:
		pose = 5
	elif _shout_left > 0.0:
		pose = 6
	elif _cooldown > 0.0 and _cooldown < 0.2:
		pose = 4
	elif fmod(_clock, 5.0) > 3.9:
		# Boş kalınca çayından bir yudum alır.
		pose = 2 + int(_clock * 3.0) % 2
	CastArt.shadow(self, 16, 34)
	# Fırlatırken sandalye arka ayaklarına kalkar.
	draw_set_transform(Vector2(0, -7), -0.16 * _swing * _facing, Vector2(_facing, 1) * Vector2(1.0 + 0.08 * _swing, 1.0 - 0.06 * _swing))
	CastArt.stamp(self, "guard", pose)
	CastArt.accessorize(self, "acc_bot", "guard", pose)
	draw_set_transform(Vector2.ZERO)
	RetroUI.draw_bubble(self, Vector2(0, -34), _shout if _shout_left > 0.0 else "")
