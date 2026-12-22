class_name CockroachSpawner
extends Node2D

const INTERVALS := [4.5, 3.2, 2.3, 1.6]
const GROUP := &"roach_spawners"
var _warmup := 4.0
var _elapsed := 0.0
var _cooldown := 0.0


func _ready() -> void:
	add_to_group(GROUP)
	GameManager.run_started.connect(_reset)
	GameManager.run_ended.connect(_reset.unbind(1))
	GameManager.progress_restored.connect(_reset)


func _reset() -> void:
	_warmup = 4.0
	_elapsed = 0.0
	_cooldown = 0.0
	clear_roaches()


func clear_roaches() -> void:
	for child in get_children():
		child.queue_free()
		remove_child(child)


func _tier() -> int:
	return clampi(floori(4.0 * GameManager.boss_progress / GameManager.boss_goal), 0, 3)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown <= 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_try_hit(get_local_mouse_position(), false)
	var tier := _tier()
	if _warmup > 0.0:
		_warmup -= delta
		if _warmup > 0.0:
			return
	else:
		_elapsed += delta
		if _elapsed < INTERVALS[tier]:
			return
	_elapsed = 0.0
	_spawn(randi_range(0, tier) as Cockroach.Type, _edge())


func _edge() -> Vector2:
	match randi_range(0, 2):
		0:
			return Vector2(-16, randf_range(76, 310))
		1:
			return Vector2(656, randf_range(76, 310))
	return Vector2(randf_range(30, 610), 376)


func _spawn(kind: Cockroach.Type, origin: Vector2, scatter := Vector2.ZERO) -> void:
	if not GameManager.is_gameplay_active():
		return
	var bug := Cockroach.new()
	bug.position = origin
	bug.setup(kind, Vector2(randf_range(165, 475), randf_range(116, 250)), _tier() == 3, scatter)
	bug.brood.connect(_spawn_babies)
	add_child(bug)


func _spawn_babies(origin: Vector2) -> void:
	var count := randi_range(3, 4)
	var phase := randf() * TAU
	for i in count:
		_spawn(Cockroach.Type.BABY, origin, Vector2.from_angle(phase + TAU * i / count) * 300.0)


func debug_spawn() -> void:
	for i in 4:
		_spawn(i as Cockroach.Type, Vector2(45 + 80 * i, 110 + 100 * (i % 2)))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _try_hit(make_canvas_position_local(event.position), true):
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT and _cooldown <= 0.0:
		if _try_hit(make_canvas_position_local(event.position), false):
			get_viewport().set_input_as_handled()


func _try_hit(point: Vector2, pressed: bool) -> bool:
	if GameManager.is_admin_open or not GameManager.is_gameplay_active():
		return false
	var level := GameManager.anne_terligi_level
	var closest := 14.0 + 10.0 * level
	var target: Cockroach
	var candidates: Array[Cockroach] = []
	for child in get_children():
		if child is Cockroach:
			var distance := point.distance_to(child.position)
			if child.can_take_damage():
				candidates.append(child)
				if distance <= closest:
					target = child
					closest = distance
			elif pressed and child.can_double_tap() and distance <= 13.0:
				child.double_tap()
				return true
	if target == null:
		return false
	_cooldown = GameManager.hold_attack_interval
	var hit := GameManager.roll_player_hit_damage(GameManager.click_damage)
	GameManager.player_slapped.emit(target.global_position, hit.is_crit)
	target.take_damage(hit.damage)
	if level > 0:
		var radius := 44.0 + 10.0 * level
		_shockwave(target.position, radius)
		for bug in candidates:
			if bug != target and bug.position.distance_to(target.position) <= radius:
				bug.take_damage(hit.damage * (0.4 + 0.15 * (level - 1)))
	return true


func _shockwave(origin: Vector2, radius: float) -> void:
	var ring := Line2D.new()
	ring.position = origin
	ring.closed = true
	ring.width = 2.0
	ring.z_index = 6
	ring.default_color = Color("ffdb72")
	for i in 32:
		ring.add_point(Vector2.from_angle(TAU * i / 32.0) * radius)
	add_child(ring)
	ring.scale = Vector2.ONE * 0.2
	var tween := ring.create_tween()
	tween.tween_property(ring, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.2)
	tween.tween_callback(ring.queue_free)
