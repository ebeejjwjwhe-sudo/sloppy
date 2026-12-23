extends Node2D

const MAX_ORBS := 26
const SEPARATION := 36.0
const MIN_DISTANCE := 40.0
var _feed := 0.0
var _pending: Dictionary[Vector2, float] = {}

var _active: Array[SlopObject] = []


func _ready() -> void:
	GameManager.data_leaked.connect(_leak)
	GameManager.chaos_wave_requested.connect(_chaos)
	GameManager.boss_ready.connect(_arena)
	GameManager.boss_landed.connect(_replenish)
	GameManager.debug_golden_requested.connect(_spawn_golden)
	GameManager.golden_orb_requested.connect(_spawn_golden)
	GameManager.world_changed.connect(_load_world)
	GameManager.run_started.connect(_start)
	GameManager.run_ended.connect(_finish)
	_start()


func _arena() -> void:
	_feed = 0.0
	_pending.clear()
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


func _load_world(_world: WorldData) -> void:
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


func _pick_starter(roll: float) -> SlopObjectData:
	var tier := GameManager.get_orb_tier()
	if tier == 1 or roll < 0.35:
		return GameManager.pick_orb(tier)
	if tier == 2 or roll < 0.80:
		return GameManager.pick_orb(tier - 1)
	var index := floori((roll - 0.80) * 5.0 * (tier - 2))
	return GameManager.pick_orb(mini(index, tier - 3) + 1)


func _spawn_golden() -> void:
	if GameManager.is_gameplay_active() and not GameManager.boss_active:
		_spawn(_find_point(), true)


func _chaos() -> void:
	for i in 10:
		if _active.size() < MAX_ORBS:
			spawn_orb_at(_find_point())


func _leak(point: Vector2) -> void:
	if spawn_orb_at(point) != null:
		get_tree().call_group(CockroachSpawner.GROUP, "shockwave", point, 22.0, Color("5eff93"))


func spawn_orb_at(point: Vector2, generation := 0) -> SlopObject:
	if not GameManager.is_gameplay_active() or GameManager.boss_active or generation > 2:
		return null
	return _spawn(point, false, generation)


func _spawn(point: Vector2, force_gold := false, generation := 0) -> SlopObject:
	if _active.size() >= MAX_ORBS:
		return null
	var obj := SlopObject.new()
	obj.is_golden = force_gold or (GameManager.golden_orb_chance > 0 and randf() < GameManager.golden_orb_chance)
	obj.data = _pick_starter(randf())
	obj.position = point
	obj.split_generation = generation
	obj.object_destroyed.connect(_on_destroyed)
	_active.append(obj)
	add_child(obj)
	return obj


func _find_point() -> Vector2:
	for attempt in 64:
		var point := Vector2(randi_range(36, 604), randi_range(68, 285))
		if _is_free(point):
			return point
	for y in range(68, 293, 42):
		for x in range(32, 610, 42):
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
	return gap.length_squared() < MIN_DISTANCE * MIN_DISTANCE


func _on_destroyed(obj: SlopObject) -> void:
	_active.erase(obj)
	if GameManager.boss_active:
		return
	if obj.split_generation < 2 and randf() < GameManager.upgrade_bonus("orb_split_chance"):
		var twins := GameManager.get_upgrade_level("orb_split_chance") >= 4 and randf() < 0.35
		var direction := Vector2.from_angle(randf() * TAU)
		for i in (2 if twins else 1):
			var child := spawn_orb_at(obj.position, obj.split_generation + 1)
			if child != null:
				child.impulse = direction * (135.0 if i == 0 else -135.0)
		obj.fork_feedback()
		get_tree().call_group(CockroachSpawner.GROUP, "shockwave", obj.position, 26.0, Color("67fff9"))
	if _active.size() + _pending.size() >= GameManager.max_active_orbs:
		return
	_pending[_find_point()] = GameManager.orb_respawn_time
	queue_redraw()


func _replenish() -> void:
	var mobile := 0
	for orb in _active:
		if not orb.boss_held:
			mobile += 1
	for i in maxi(0, 6 - mobile):
		_spawn(_find_point())


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	if GameManager.boss_active:
		_feed += delta
		if _feed >= 3.5:
			_feed -= 3.5
			_replenish()
	# Her çifti bir kez işle, iki Orb'a ters yönde kuvvet uygula.
	for obj in _active:
		obj.separation = Vector2.ZERO
	for i in _active.size():
		var a := _active[i]
		for j in range(i + 1, _active.size()):
			var b := _active[j]
			var gap := a.position - b.position
			if gap.length_squared() < SEPARATION * SEPARATION:
				var push := (gap.normalized() if not gap.is_zero_approx() else Vector2.RIGHT) * (SEPARATION - gap.length()) * 7.0
				a.separation += push
				b.separation -= push
	if _pending.is_empty():
		return
	for point: Vector2 in _pending.keys():
		_pending[point] -= delta
		if _pending[point] <= 0.0:
			_pending.erase(point)
			if _active.size() < GameManager.max_active_orbs:
				_spawn(point)
	queue_redraw()


func _draw() -> void:
	for point in _pending:
		var progress := 1.0 - _pending[point] / GameManager.orb_respawn_time
		for i in 16:
			var offset := (Vector2.UP.rotated(i * TAU / 16.0) * 11.0).round()
			var tint := Color("73ffdbce") if i < progress * 16 else Color("b6cde558")
			draw_rect(Rect2(point + offset - Vector2.ONE, Vector2(3, 3)), tint)
