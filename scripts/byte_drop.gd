class_name ByteDrop
extends Node2D

const GROUP := &"byte_drops"
const MAX_DROPS := 60
const BOUNDS_MIN := Vector2(4, 4)
const BOUNDS_MAX := Vector2(636, 356)
const SCATTER_TIME := 0.14
const FRICTION := 1100.0
const PICKUP_RADIUS := 12.0

var byte_value := 1.0
var _velocity := Vector2.ZERO
var _scatter_left := SCATTER_TIME
var _pull_speed := 0.0


static func scatter(world: Node, origin: Vector2, reward: float) -> void:
	if reward <= 0.0:
		return
	var drops := world.get_tree().get_nodes_in_group(GROUP)
	var count := clampi(ceili(reward), 1, 8)
	var remaining := reward
	for i in count:
		if drops.size() >= MAX_DROPS:
			var closest := drops[0] as ByteDrop
			for node in drops:
				var candidate := node as ByteDrop
				if origin.distance_squared_to(candidate.global_position) < origin.distance_squared_to(closest.global_position):
					closest = candidate
			closest.byte_value += remaining
			return
		var drop := ByteDrop.new()
		drop.byte_value = remaining / (count - i)
		remaining -= drop.byte_value
		world.add_child(drop)
		drop.global_position = origin.clamp(BOUNDS_MIN, BOUNDS_MAX)
		drops.append(drop)


func _ready() -> void:
	add_to_group(GROUP)
	z_index = 2
	_velocity = Vector2.from_angle(randf_range(0.0, TAU)) * randf_range(270.0, 420.0)


func _draw() -> void:
	draw_rect(Rect2(-4, -4, 8, 8), Color("40faff42"))
	draw_rect(Rect2(-2, -2, 5, 5), Color("13aabb"))
	draw_rect(Rect2(-2, -2, 4, 4), Color("57fff3"))
	draw_rect(Rect2(-2, -2, 2, 2), Color.WHITE)


func _process(delta: float) -> void:
	_step(delta, get_global_mouse_position())


func _step(delta: float, cursor: Vector2) -> void:
	_scatter_left = maxf(0.0, _scatter_left - delta)
	var distance := global_position.distance_to(cursor)
	if _scatter_left <= 0.0 and GameManager.can_collect_bytes() and distance <= GameManager.magnet_radius:
		_velocity = Vector2.ZERO
		_pull_speed = move_toward(_pull_speed, GameManager.magnet_speed, 1800.0 * delta)
		global_position = global_position.move_toward(cursor, _pull_speed * delta).clamp(BOUNDS_MIN, BOUNDS_MAX)
		if global_position.distance_to(cursor) <= PICKUP_RADIUS:
			_collect()
		return

	_pull_speed = 0.0
	if _velocity != Vector2.ZERO:
		global_position = (global_position + _velocity * delta).clamp(BOUNDS_MIN, BOUNDS_MAX)
		_velocity = _velocity.move_toward(Vector2.ZERO, FRICTION * delta)


func _collect() -> void:
	var space: float = GameManager.max_storage - GameManager.current_bytes
	if byte_value > space:
		byte_value -= space
		GameManager.add_bytes(space)
		return
	remove_from_group(GROUP)
	queue_free()
	GameManager.add_bytes(byte_value)
