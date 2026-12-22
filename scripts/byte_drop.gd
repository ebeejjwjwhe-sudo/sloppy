class_name ByteDrop
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const GROUP := &"byte_drops"
const MAX_DROPS := 60
const BOUNDS_MIN := Vector2(4, 4)
const BOUNDS_MAX := Vector2(636, 356)
const SCATTER_TIME := 0.14
const FRICTION := 1100.0
const COLLECT_DISTANCE := 18.0
const PULL_ACCELERATION := 1200.0
const MAX_PULL_SPEED := 1400.0

var _sprite := Sprite2D.new()
var byte_value := 1.0
var is_magnetized := false
var _previous_cursor: Vector2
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
	_sprite.texture = Art.texture("res://assets/sprites/byte_drop.png")
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	add_to_group(GROUP)
	z_index = 2
	_previous_cursor = get_global_mouse_position()
	GameManager.storage_full.connect(_release_magnet)
	_velocity = Vector2.from_angle(randf_range(0.0, TAU)) * randf_range(270.0, 420.0)


func _draw() -> void:
	if is_magnetized:
		draw_line(Vector2.ZERO, -_velocity.normalized() * 12.0, Color("8fffc399"), 1.0)
		draw_rect(Rect2(-7, -7, 14, 14), Color("adff632b"))


func _process(delta: float) -> void:
	_step(delta, get_global_mouse_position())


func _step(delta: float, cursor: Vector2) -> void:
	if GameManager.is_admin_open or not GameManager.is_gameplay_active():
		_previous_cursor = cursor
		return
	_scatter_left = maxf(0.0, _scatter_left - delta)
	if not GameManager.can_collect_bytes():
		_release_magnet()
	elif not is_magnetized or GameManager.magnet_radius <= 0.0:
		var closest := cursor
		if cursor != _previous_cursor:
			closest = Geometry2D.get_closest_point_to_segment(global_position, _previous_cursor, cursor)
		var distance := global_position.distance_to(closest)
		if GameManager.magnet_radius <= 0.0:
			_release_magnet()
			if distance <= 20.0:
				_previous_cursor = cursor
				_collect()
				return
		elif distance <= GameManager.magnet_radius:
			is_magnetized = true
			_sprite.scale = Vector2.ONE * 1.2
			_sprite.modulate = Color(1.6, 1.6, 1.6)
			_pull_speed = GameManager.magnet_speed + GameManager.magnet_speed_bonus
			queue_redraw()
	_previous_cursor = cursor

	# Saçılma sırasında da süpürmeyi kaydet, ardından imlece yönel.
	if is_magnetized and _scatter_left <= 0.0:
		_pull_speed = minf(_pull_speed + PULL_ACCELERATION * delta, MAX_PULL_SPEED)
		_velocity = global_position.direction_to(cursor) * _pull_speed
		queue_redraw()
		var next_position := global_position.move_toward(cursor, _pull_speed * delta)
		global_position = next_position.clamp(BOUNDS_MIN, BOUNDS_MAX)
		if next_position.distance_to(cursor) <= COLLECT_DISTANCE:
			_velocity = Vector2.ZERO
			_collect()
		return

	if _velocity != Vector2.ZERO:
		global_position = (global_position + _velocity * delta).clamp(BOUNDS_MIN, BOUNDS_MAX)
		_velocity = _velocity.move_toward(Vector2.ZERO, FRICTION * delta)


func _release_magnet() -> void:
	if not is_magnetized:
		return
	is_magnetized = false
	_sprite.scale = Vector2.ONE
	_sprite.modulate = Color.WHITE
	_pull_speed = 0.0
	_velocity = _velocity.limit_length(GameManager.magnet_speed)
	queue_redraw()


func _collect() -> void:
	var space: float = byte_value if GameManager.debug_infinite_storage else GameManager.max_storage - GameManager.current_bytes
	if space <= 0.0 or byte_value <= 0.0:
		return
	AudioManager.play_collect()
	if byte_value > space:
		byte_value -= space
		GameManager.add_bytes(space)
		return
	discard()
	GameManager.add_bytes(byte_value)


func discard() -> void:
	hide()
	if is_in_group(GROUP):
		remove_from_group(GROUP)
	set_process(false)
	queue_free()
