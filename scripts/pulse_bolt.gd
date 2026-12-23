class_name PulseBolt
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const SPEED := 290.0
var _target: Node2D
var _direction: Vector2
var _life := 2.6
var _damage: float


static func candidates(world: Node, point: Vector2) -> Array[Node2D]:
	var near: Array[Node2D] = []
	var far: Array[Node2D] = []
	var orbs := SlopObject.GROUP
	for group: StringName in [Cockroach.GROUP, &"boss_targets", orbs, CodeBlock.GROUP]:
		for obj: Node2D in world.get_tree().get_nodes_in_group(group):
			if obj.can_take_damage():
				var d := point.distance_squared_to(obj.global_position)
				if group == Cockroach.GROUP or group == &"boss_targets":
					near.append(obj)
				elif d > 20 * 20 and d <= 260 * 260 and near.is_empty():
					near.append(obj)
				else:
					far.append(obj)
	near.shuffle()
	far.shuffle()
	near.append_array(far)
	return near


func launch(point: Vector2, target: Node2D, angle: float) -> void:
	global_position = point
	z_index = 7
	_target = target
	_damage = GameManager.click_damage * 0.75 * GameManager.bot_power
	_direction = Vector2.from_angle(angle)
	if target != null and point != target.global_position:
		_direction = point.direction_to(target.global_position).rotated(sin(angle + 0.6) * 0.55)
	rotation = _direction.angle()


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_life -= delta
	if _life <= 0:
		queue_free()
		return
	if not is_instance_valid(_target) or not _target.can_take_damage():
		var choices := candidates(self, global_position)
		if choices.is_empty():
			global_position += _direction * SPEED * delta
			if _life < 2.4:
				queue_free()
			return
		_target = choices[0]
	var offset := _target.global_position - global_position
	var step := SPEED * delta
	if offset.length() <= 9 + step:
		Art.burst(get_parent(), _target.global_position, Color("83eaff"), false, 4)
		if _target is SlopObject:
			_target.take_damage(_damage, false, true, false, "", 1.0, global_position)
		else:
			_target.take_damage(_damage)
		queue_free()
		return
	var turn_speed := maxf(12.0, 2.0 * SPEED / offset.length())
	rotation = rotate_toward(rotation, offset.angle(), delta * turn_speed)
	_direction = Vector2.from_angle(rotation)
	global_position += _direction * step


func _draw() -> void:
	draw_rect(Rect2(-15, -2, 16, 4), Color("207fff55"))
	draw_rect(Rect2(-10, -1, 12, 2), Color("39caff"))
	draw_circle(Vector2.ZERO, 3, Color("309aff"))
	draw_rect(Rect2(-2, -1, 4, 2), Color.WHITE)
