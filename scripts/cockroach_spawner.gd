class_name CockroachSpawner
extends Node2D

const INTERVALS := [4.5, 3.2, 2.3, 1.6]
const GROUP := &"roach_spawners"
var _arrows := Node2D.new()
var _warnings: Array[Dictionary] = []
var _window_left := 0.0
var _miss_delay := 0.0
var _aim := Vector2.ZERO
var _gold_delay := 0.0
var _combo := 0
var _hitstop_id := 0
var _warmup := 4.0
var _elapsed := 0.0
var _cooldown := 0.0


func _ready() -> void:
	add_to_group(GROUP)
	GameManager.rage_ended.connect(_nova)
	var overlay := CanvasLayer.new()
	overlay.layer = 4
	add_child(overlay)
	overlay.add_child(_arrows)
	_arrows.draw.connect(_draw_arrows)
	GameManager.boss_ready.connect(_begin_boss)
	GameManager.run_started.connect(_reset)
	GameManager.run_ended.connect(_reset.unbind(1))
	GameManager.progress_restored.connect(_reset)


var boss: BossCockroach


func _begin_boss() -> void:
	_reset()
	boss = BossCockroach.new()
	add_child(boss)


func _reset() -> void:
	boss = null
	_hitstop_id += 1
	Engine.time_scale = 1.0
	_window_left = 0
	_miss_delay = 0
	_gold_delay = 0
	_combo = 0
	_warmup = 4.0
	_elapsed = 0.0
	_cooldown = 0.0
	clear_roaches()


func clear_roaches() -> void:
	_warnings.clear()
	_arrows.queue_redraw()
	for child in get_children():
		if child is CanvasLayer or child == boss:
			continue
		child.queue_free()
		remove_child(child)


func _tier() -> int:
	return clampi(floori(4.0 * GameManager.boss_progress / GameManager.boss_goal), 0, 3)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_gold_delay = maxf(0, _gold_delay - delta)
	_miss_delay = maxf(0, _miss_delay - delta)
	if _window_left > 0 and not _catch_bullet():
		_window_left -= delta
		if _window_left <= 0:
			_miss_delay = 0.35
	for i in range(_warnings.size() - 1, -1, -1):
		var warning := _warnings[i]
		warning.left -= delta
		if warning.left <= 0:
			_spawn(warning.kind, warning.point)
			_warnings.remove_at(i)
		_arrows.queue_redraw()
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown <= 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_try_hit(get_local_mouse_position(), false)
	if GameManager.boss_active or not GameManager.is_gameplay_active():
		return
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
	if GameManager.boss_progress >= GameManager.boss_goal * 0.35 and _snipers().size() < 2 and randf() < 0.25:
		request_sniper()
	else:
		_warn(randi_range(0, tier) as Cockroach.Type)


func _snipers() -> Array[Cockroach]:
	var living: Array[Cockroach] = []
	for child in get_children():
		if child is Cockroach and child.kind == Cockroach.Type.SNIPER and child.can_take_damage():
			living.append(child)
	return living


func request_sniper() -> void:
	var count := _snipers().size()
	for warning in _warnings:
		if warning.kind == Cockroach.Type.SNIPER:
			count += 1
	if count < 2:
		_warn(Cockroach.Type.SNIPER)


func _warn(kind: Cockroach.Type) -> void:
	if not GameManager.is_gameplay_active():
		return
	if GameManager.boss_active:
		return
	var point := _edge()
	if kind == Cockroach.Type.FAST:
		point.y = minf(point.y, 148)
	_warnings.append({"kind": kind, "point": point, "left": 0.6})
	_arrows.queue_redraw()


func _draw_arrows() -> void:
	for warning in _warnings:
		var p: Vector2 = warning.point
		var angle := PI / 2 if p.y == 6 else (PI if p.x > 320 else 0.0)
		_arrows.draw_set_transform(p.round(), angle)
		var color := Color("ff303e") if int(warning.left * 12) % 2 else Color("ff303e40")
		for i in 3:
			_arrows.draw_rect(Rect2(i * 2 - 3, i - 3, 2, 6 - i * 2), color)


func _edge() -> Vector2:
	match randi_range(0, 2):
		0:
			return Vector2(6, randf_range(76, 310))
		1:
			return Vector2(634, randf_range(76, 310))
	return Vector2(randf_range(32, 132) if randf() < 0.5 else randf_range(508, 608), 6)


func _spawn(kind: Cockroach.Type, origin: Vector2, scatter := Vector2.ZERO) -> void:
	if not GameManager.is_gameplay_active():
		return
	var goal := BaseZone.contact_point(origin)
	if kind == Cockroach.Type.SNIPER:
		if _snipers().size() >= 2:
			return
		origin += Vector2.UP * 24 if origin.y == 6 else Vector2.RIGHT * signf(origin.x - 320) * 24
		goal = Vector2(randf_range(56, 300), randf_range(54, 210))
		if origin.x > 320:
			goal.x = 640 - goal.x
	var bug := Cockroach.new()
	bug.position = origin
	bug.setup(kind, goal, _tier() == 3, scatter)
	bug.brood.connect(_spawn_babies)
	add_child(bug)


func _spawn_babies(origin: Vector2) -> void:
	var count := randi_range(3, 4)
	var phase := randf() * TAU
	for i in count:
		_spawn(Cockroach.Type.BABY, origin, Vector2.from_angle(phase + TAU * i / count) * 300.0)


func debug_spawn() -> void:
	for i in 4:
		_warn(i as Cockroach.Type)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var point := make_canvas_position_local(event.position)
		if GameManager.is_gameplay_active() and GameManager.parry_unlocked and not GameManager.is_admin_open:
			if GameManager.boss_active or (_window_left <= 0 and _miss_delay <= 0):
				_window_left = 0.18 + 0.04 * GameManager.get_upgrade_level("jp_parry_window")
				_aim = point
				if _catch_bullet():
					_cooldown = GameManager.hold_attack_interval
					get_viewport().set_input_as_handled()
					return
		if _try_hit(point, true):
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		_aim = make_canvas_position_local(event.position)
		if not (event.button_mask & MOUSE_BUTTON_MASK_LEFT) or _cooldown > 0:
			return
		if _try_hit(make_canvas_position_local(event.position), false):
			get_viewport().set_input_as_handled()


func _try_hit(point: Vector2, pressed: bool) -> bool:
	if GameManager.is_admin_open or not GameManager.is_gameplay_active():
		return false
	if boss != null and boss.can_take_damage() and point.distance_to(boss.position) <= 24 * GameManager.hit_scale:
		if GameManager.boss_slow > 0 and _cooldown > 0:
			return true
		_cooldown = GameManager.hold_attack_interval
		var strike := GameManager.roll_player_hit_damage(GameManager.click_damage)
		GameManager.player_slapped.emit(boss.global_position, strike.is_crit)
		boss.take_damage(strike.damage)
		return true
	var level := GameManager.anne_terligi_level
	var closest := (14.0 + 10.0 * level) * GameManager.hit_scale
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
		var radius := (44.0 + 10.0 * level) * GameManager.hit_scale
		shockwave(target.position, radius)
		for bug in candidates:
			if bug != target and bug.position.distance_to(target.position) <= radius:
				bug.take_damage(hit.damage * (0.4 + 0.15 * (level - 1)))
	return true


func _catch_bullet() -> bool:
	if GameManager.is_admin_open or not GameManager.parry_unlocked:
		return false
	var radius := 16.0 + 5.0 * GameManager.get_upgrade_level("jp_parry_window")
	for child in get_children():
		if child is RaidProjectile and child.incoming() and child.position.distance_to(_aim) <= radius:
			_window_left = 0
			_combo += 1
			child.deflect(_aim, _combo)
			if _gold_delay <= 0 and randf() < GameManager.upgrade_bonus("jp_parry_golden"):
				_gold_delay = 3.0
				GameManager.golden_orb_requested.emit()
			_hitstop()
			return true
	return false


func _hitstop() -> void:
	_hitstop_id += 1
	var sequence := _hitstop_id
	Engine.time_scale = 0.08
	await get_tree().create_timer(0.05, true, false, true).timeout
	if sequence == _hitstop_id:
		Engine.time_scale = 1.0


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _nova(enabled: bool) -> void:
	if not enabled:
		return
	AudioManager.play_rage_nova()
	if boss != null:
		boss.take_damage(maxf(12, GameManager.click_damage * 5), true)
	shockwave(Vector2(320, 180), 380, Color("ff742a"), 0.48)
	shockwave(Vector2(320, 180), 380, Color("ffdf73"), 0.55)
	for group: StringName in [SlopObject.GROUP, Cockroach.GROUP]:
		for target in get_tree().get_nodes_in_group(group):
			target.take_damage(maxf(12, GameManager.click_damage * 5), false, true)
	GameManager.request_screen_shake.emit(8.0, 0.32)


func shockwave(origin: Vector2, radius: float, tint := Color("ffdb72"), duration := 0.2) -> void:
	var ring := Line2D.new()
	ring.position = origin
	ring.closed = true
	ring.width = 2.0
	ring.z_index = 6
	ring.default_color = tint
	for i in 32:
		ring.add_point(Vector2.from_angle(TAU * i / 32.0) * radius)
	add_child(ring)
	ring.scale = Vector2.ONE * 0.02
	var tween := ring.create_tween()
	tween.tween_property(ring, "scale", Vector2.ONE, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, duration)
	tween.tween_callback(ring.queue_free)
