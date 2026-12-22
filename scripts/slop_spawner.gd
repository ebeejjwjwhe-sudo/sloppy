extends Node2D

const MIN_DISTANCE := 75.0
const RESPAWN_DELAY := 0.5

var _world: WorldData

var _active: Array[SlopObject] = []


func _ready() -> void:
	GameManager.world_changed.connect(_load_world)
	GameManager.run_started.connect(_start)
	GameManager.run_ended.connect(_finish)
	_start()


func _start() -> void:
	_load_world(GameManager.current_world)


func _finish(_summary: Dictionary) -> void:
	modulate.a = 0.42
	for child in get_children():
		if child is ByteDrop:
			child.discard()
		elif child is Timer:
			child.stop()
			child.queue_free()


func _load_world(world: WorldData) -> void:
	_world = world
	_active.clear()
	# Bu düğüm yalnızca dünyaya ait nesneleri, efektleri ve zamanlayıcıları taşır.
	for child in get_children():
		if child is ByteDrop:
			child.discard()
			continue
		remove_child(child)
		child.queue_free()
	if GameManager.run_state == GameManager.RunState.HUB:
		return
	modulate.a = 1.0
	for i in world.max_active_objects:
		_spawn()


func _spawn() -> void:
	if _active.size() >= _world.max_active_objects:
		return
	for attempt in 64:
		var point := Vector2(randi_range(70, 570), randi_range(104, 292))
		if not _is_free(point):
			continue
		var obj := SlopObject.new()
		obj.data = _world.starter_object
		obj.position = point
		obj.scale = Vector2.ONE * 0.15
		obj.object_destroyed.connect(_on_destroyed)
		_active.append(obj)
		add_child(obj)
		var tween := obj.create_tween()
		tween.tween_property(obj, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	_schedule_spawn()


func _is_free(point: Vector2) -> bool:
	# En büyük katman ve üstündeki can çubuğu için de boşluk bırak.
	if absf(point.x - 320.0) < 150.0 and point.y < 120.0:
		return false
	for obj in _active:
		var gap := (obj.position - point).abs()
		if gap.length() < MIN_DISTANCE or (gap.x < 66.0 and gap.y < 78.0):
			return false
	return true


func _on_destroyed(obj: SlopObject) -> void:
	_active.erase(obj)
	GameManager.record_world_break()
	_schedule_spawn()


func _schedule_spawn() -> void:
	var timer := Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.timeout.connect(_spawn)
	timer.timeout.connect(timer.queue_free)
	timer.start(RESPAWN_DELAY)
