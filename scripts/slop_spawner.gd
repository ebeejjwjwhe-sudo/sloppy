extends Node2D

const MIN_DISTANCE := 75.0
var _pending: Dictionary[Vector2, float] = {}

var _world: WorldData

var _active: Array[SlopObject] = []


func _ready() -> void:
	GameManager.boss_ready.connect(_arena)
	GameManager.debug_golden_requested.connect(_spawn_golden)
	GameManager.golden_orb_requested.connect(_spawn_golden)
	GameManager.world_changed.connect(_load_world)
	GameManager.run_started.connect(_start)
	GameManager.run_ended.connect(_finish)
	_start()


func _arena() -> void:
	for obj in _active:
		obj.queue_free()
	_active.clear()
	_pending.clear()
	for x in [160, 480]:
		_spawn(Vector2(x, 200))
	queue_redraw()


func _start() -> void:
	_load_world(GameManager.current_world)


func _finish(_summary: Dictionary) -> void:
	modulate.a = 0.42
	for child in get_children():
		if child is ByteDrop:
			child.discard()
	_pending.clear()
	queue_redraw()


func _load_world(world: WorldData) -> void:
	_world = world
	_active.clear()
	_pending.clear()
	queue_redraw()
	# Bu düğüm yalnızca dünyaya ait nesneleri, efektleri ve zamanlayıcıları taşır.
	for child in get_children():
		if child is ByteDrop:
			child.discard()
			continue
		remove_child(child)
		child.queue_free()
	modulate.a = 0.42 if GameManager.run_state == GameManager.RunState.HUB else 1.0
	for i in GameManager.max_active_orbs:
		_spawn(Vector2(320, 180) if i == 0 else _find_point())


func _pick_starter(progress: float, roll: float) -> SlopObjectData:
	var chance := 0.75 if progress >= 70.0 else (0.5 if progress >= 35.0 else 0.0)
	if _world.advanced_object != null and roll < chance:
		return _world.advanced_object
	return _world.starter_object


func _spawn_golden() -> void:
	if GameManager.is_gameplay_active() and not GameManager.boss_active:
		_spawn(_find_point(), true)


func _spawn(point: Vector2, force_gold := false) -> void:
	if not GameManager.boss_active and not force_gold and _active.size() >= GameManager.max_active_orbs:
		return
	var obj := SlopObject.new()
	obj.is_golden = force_gold or (GameManager.golden_orb_chance > 0 and randf() < GameManager.golden_orb_chance)
	obj.bridge = GameManager.boss_active
	if obj.bridge:
		obj.is_golden = false
	obj.data = _world.starter_object if obj.bridge else _pick_starter(GameManager.boss_progress, randf())
	obj.position = point
	obj.scale = Vector2.ONE * 0.15
	obj.object_destroyed.connect(_on_destroyed)
	_active.append(obj)
	add_child(obj)
	var tween := obj.create_tween()
	tween.tween_property(obj, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _find_point() -> Vector2:
	for attempt in 64:
		var point := Vector2(randi_range(70, 570), randi_range(104, 292))
		if _is_free(point):
			return point
	# Her dolu konum, 21 adaydan en fazla dördünü engeller.
	for y in range(128, 293, 82):
		for x in range(74, 567, 82):
			if _is_free(Vector2(x, y)):
				return Vector2(x, y)
	return Vector2(320, 180)


func _is_free(point: Vector2) -> bool:
	if absf(point.x - 320) < 88 and point.y > 270:
		return false
	if absf(point.x - 320.0) < 150.0 and point.y < 120.0:
		return false
	for obj in _active:
		if _too_close(obj.position, point):
			return false
	for reserved in _pending:
		if _too_close(reserved, point):
			return false
	return true


func _too_close(a: Vector2, b: Vector2) -> bool:
	var gap := (a - b).abs()
	return gap.length() < MIN_DISTANCE or (gap.x < 66.0 and gap.y < 78.0)


func _on_destroyed(obj: SlopObject) -> void:
	_active.erase(obj)
	if GameManager.boss_active:
		if obj.bridge:
			_pending[obj.position] = 6.0
		return
	if _active.size() + _pending.size() >= GameManager.max_active_orbs:
		return
	_pending[_find_point()] = GameManager.orb_respawn_time
	queue_redraw()


func _process(delta: float) -> void:
	if _pending.is_empty() or not GameManager.is_gameplay_active():
		return
	for point: Vector2 in _pending.keys():
		_pending[point] -= delta
		if _pending[point] <= 0.0:
			_pending.erase(point)
			_spawn(point)
	queue_redraw()


func _draw() -> void:
	for point in _pending:
		var progress := 1.0 - _pending[point] / (6.0 if GameManager.boss_active else GameManager.orb_respawn_time)
		for i in 16:
			var offset := (Vector2.UP.rotated(i * TAU / 16.0) * 11.0).round()
			var tint := Color("73ffdbce") if i < progress * 16 else Color("b6cde558")
			draw_rect(Rect2(point + offset - Vector2.ONE, Vector2(3, 3)), tint)
