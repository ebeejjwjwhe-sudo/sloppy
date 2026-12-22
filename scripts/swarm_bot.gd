class_name SwarmBot
extends Node2D

const SPEED := 220.0
const HIT_INTERVAL := 0.75
const BOUNCE_TIME := 0.1

var approach := Vector2.RIGHT
var _cooldown := 0.0
var _bounce_left := 0.0


func _ready() -> void:
	z_index = 3


func _draw() -> void:
	draw_rect(Rect2(-8, -8, 16, 16), Color("ff527933"))
	draw_rect(Rect2(-6, -6, 12, 12), Color("501438"))
	draw_rect(Rect2(-5, -5, 10, 10), Color("ff488b"))
	draw_rect(Rect2(-5, -5, 10, 7), Color("ff9b35"))
	draw_rect(Rect2(-3, -2, 6, 3), Color("501438"))
	draw_rect(Rect2(-2, -2, 2, 2), Color.WHITE)
	draw_rect(Rect2(1, -2, 2, 2), Color.WHITE)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_cooldown = maxf(0.0, _cooldown - delta)
	if _bounce_left > 0.0:
		global_position += approach * 180.0 * minf(delta, _bounce_left)
		_bounce_left -= delta
		return

	var target := _nearest_target()
	if target == null:
		return
	var half_size := target.data.size * 0.5
	var direction := approach.abs() / half_size
	var edge := 1.0 / maxf(direction.x, direction.y)
	var contact := target.global_position + approach * (edge - 4.0)
	var destination := contact + approach * 10.0 if _cooldown > 0.05 else contact
	global_position = global_position.move_toward(destination, SPEED * delta)
	if _cooldown <= 0.0 and global_position.is_equal_approx(contact):
		target.take_damage(GameManager.swarm_damage, true)
		_cooldown = HIT_INTERVAL
		_bounce_left = BOUNCE_TIME


func _nearest_target() -> SlopObject:
	var nearest: SlopObject
	var best := INF
	for node in get_tree().get_nodes_in_group(SlopObject.GROUP):
		var obj := node as SlopObject
		if obj == null or not obj.can_take_damage():
			continue
		var distance := global_position.distance_squared_to(obj.global_position)
		if distance < best:
			best = distance
			nearest = obj
	return nearest
