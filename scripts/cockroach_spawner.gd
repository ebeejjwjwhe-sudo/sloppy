class_name CockroachSpawner
extends Node2D

const SPECIAL_PACKS := ["pack_arka_plan_isyani", "pack_arka_plan_isyani", "pack_firewall_alti"]
const INTERVALS := [2.1, 1.7, 1.4, 1.2]
const MIN_WAVE := [1, 2, 2, 3]
const MAX_ROACHES := 40
## Tür başına gereken sürüm (prestige) ve o sürümde Boss barının en az doluluğu.
const MINION_PRESTIGE := [0, 1, 2, 3]
const MINION_CHANCE := 0.22
const Targets := preload("res://scripts/chain_targets.gd")
const GROUP := &"roach_spawners"
var _arrows := Node2D.new()
var _warnings: Array[Dictionary] = []
var _window_left := 0.0
var _miss_delay := 0.0
var _aim := Vector2.ZERO
var _gold_delay := 0.0
var _combo := 0
var _hitstop_id := 0
var _last_punch := 0
var _special_elapsed: Array[float] = [0.0, 0.0, 0.0]
var _warmup := 1.2
var _elapsed := 0.0
var _holding := false


func _ready() -> void:
	add_to_group(GROUP)
	GameManager.chaos_wave_requested.connect(_chaos)
	GameManager.pulse_requested.connect(_fire_bolts)
	GameManager.rage_ended.connect(_nova)
	GameManager.player_slapped.connect(_punch)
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
	_special_elapsed.fill(0.0)
	boss = null
	_hitstop_id += 1
	Engine.time_scale = 1.0
	_window_left = 0
	_miss_delay = 0
	_gold_delay = 0
	_combo = 0
	_warmup = 1.2
	_elapsed = 0.0
	_holding = false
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
	return clampi(floori(4.0 * GameManager.difficulty_percent / 100.0), 0, 3)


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
	if not Input.is_action_pressed(&"attack"):
		_holding = false
	if _holding and GameManager.can_player_attack() and _try_hit(get_local_mouse_position()):
		_window_left = 0
	if GameManager.boss_active or not GameManager.is_gameplay_active():
		return
	var pace := NightRaid.spawn_pace()
	if pace <= 0.0:
		return
	if pace == 1.0:
		_tick_specials(delta)
	var tier := _tier()
	if _warmup > 0.0:
		_warmup -= delta
		if _warmup > 0.0:
			return
	else:
		_elapsed += delta * pace
		if _elapsed < INTERVALS[tier]:
			return
	_elapsed = 0.0
	for i in randi_range(MIN_WAVE[tier], 2 + ((tier + 1) >> 1)) + mini(3, (GameManager.prestige + 1) >> 1):
		var species := _roll_minion()
		if species >= 0:
			spawn_minion(species as SlopMinion.Species, _edge())
			continue
		if tier > 0 and GameManager.parry_unlocked and randf() < 0.25:
			request_sniper()
		else:
			_warn(randi_range(0, tier) as Cockroach.Type)


func _roll_minion() -> int:
	if randf() >= MINION_CHANCE:
		return -1
	var pool: Array[int] = []
	for i in MINION_PRESTIGE.size():
		if GameManager.prestige > MINION_PRESTIGE[i] or (GameManager.prestige == MINION_PRESTIGE[i] and _tier() >= 1):
			pool.append(i)
	return pool.pick_random() if not pool.is_empty() else -1


func spawn_minion(species: SlopMinion.Species, origin: Vector2, small := false, scatter := Vector2.ZERO, forced := false) -> void:
	if not GameManager.is_gameplay_active() or (GameManager.boss_active and not forced and not small):
		return
	if get_tree().get_node_count_in_group(Cockroach.GROUP) >= MAX_ROACHES:
		return
	var bug := SlopMinion.new()
	bug.configure(species, origin, BaseZone.contact_point(origin), small)
	bug._scatter = scatter
	NightRaid.raise(bug)
	bug.died.connect(_on_death)
	add_child(bug)


## Boss faz değiştirince yardıma çağırır.
func summon(count: int) -> void:
	for i in count:
		var origin := _edge()
		if GameManager.prestige >= 2 and i % 2 == 0:
			spawn_minion(SlopMinion.Species.POPUP, origin, false, Vector2.ZERO, true)
		else:
			_spawn((i % 2) as Cockroach.Type, origin, Vector2.ZERO, true)


func _tick_specials(delta: float) -> void:
	var due := -1
	var overdue := 0.0
	for i in SPECIAL_PACKS.size():
		if not GameManager.is_feature_enabled(SPECIAL_PACKS[i]):
			_special_elapsed[i] = 0.0
			continue
		_special_elapsed[i] += delta
		var wait: float = _special_elapsed[i] - SpecialEnemy.INTERVALS[i]
		if wait >= overdue:
			due = i
			overdue = wait
	if due >= 0 and _spawn_special(due as SpecialEnemy.Species):
		_special_elapsed[due] = 0.0


func debug_special(which: SpecialEnemy.Species) -> void:
	_spawn_special(which)


func _spawn_special(which: SpecialEnemy.Species) -> bool:
	if not GameManager.is_gameplay_active() or GameManager.boss_active:
		return false
	if get_tree().get_node_count_in_group(SpecialEnemy.SPECIAL_GROUP) >= 2 or get_tree().get_node_count_in_group(Cockroach.GROUP) >= MAX_ROACHES:
		return false
	var bug := SpecialEnemy.new()
	var point := Vector2(66 if randf() < 0.5 else 574, randf_range(90, 150))
	if which == SpecialEnemy.Species.CAPACITOR:
		point = _edge()
	elif which == SpecialEnemy.Species.FIREWALL:
		point.y = 87
	bug.configure(which, point)
	bug.died.connect(_on_death)
	add_child(bug)
	return true


func _chaos() -> void:
	for i in 10:
		_spawn((i % 4) as Cockroach.Type, _edge())


func _fire_bolts(point: Vector2, count: int) -> void:
	var targets := PulseBolt.candidates(self, point)
	AudioManager.play_pulse_bolt()
	for i in count:
		var bolt := PulseBolt.new()
		add_child(bolt)
		bolt.launch(point, targets[i % targets.size()] if not targets.is_empty() else null, TAU * i / count)


func _on_death(point: Vector2, chain_depth: int, visited: Dictionary) -> void:
	if chain_depth < Targets.MAX_DEPTH and randf() < GameManager.stat("bsod_chance"):
		AudioManager.play_bsod_pop()
		shockwave(point, 58, Color("348aff"), 0.28)
		shockwave(point, 55, Color("defaff"), 0.17)
		var power := GameManager.click_damage * 1.6
		var orbs := SlopObject.GROUP
		for category in [orbs, Cockroach.GROUP, CodeBlock.GROUP]:
			for obj: Node2D in get_tree().get_nodes_in_group(category):
				if obj.global_position.distance_squared_to(point) <= 58 * 58:
					Targets.hit(obj, power, point, chain_depth + 1, visited)
	if not GameManager.boss_active and randf() < GameManager.upgrade_bonus("roach_spawn_orb_chance"):
		GameManager.data_leaked.emit(point)


func request_sniper() -> void:
	_warn(Cockroach.Type.SNIPER)


func _warn(kind: Cockroach.Type) -> void:
	if not GameManager.is_gameplay_active():
		return
	if GameManager.boss_active or _warnings.size() + get_tree().get_node_count_in_group(Cockroach.GROUP) >= MAX_ROACHES:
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


func _spawn(kind: Cockroach.Type, origin: Vector2, scatter := Vector2.ZERO, forced := false) -> void:
	if (GameManager.boss_active and not forced) or not GameManager.is_gameplay_active():
		return
	if get_tree().get_node_count_in_group(Cockroach.GROUP) >= MAX_ROACHES:
		return
	var goal := BaseZone.contact_point(origin)
	if kind == Cockroach.Type.SNIPER:
		origin += Vector2.UP * 24 if origin.y == 6 else Vector2.RIGHT * signf(origin.x - 320) * 24
		goal = Vector2(randf_range(56, 300), randf_range(54, 210))
		if origin.x > 320:
			goal.x = 640 - goal.x
	var bug := Cockroach.new()
	bug.position = origin
	bug.setup(kind, goal, _tier() == 3, scatter)
	NightRaid.raise(bug)
	bug.died.connect(_on_death)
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
	if event is InputEventMouseMotion:
		_aim = make_canvas_position_local(event.position)
		return
	if not event.is_action(&"attack") or event.is_echo():
		return
	_holding = event.is_pressed() and GameManager.is_gameplay_active() and not GameManager.is_admin_open
	if not _holding:
		return
	_aim = make_canvas_position_local(event.position) if event is InputEventMouse else get_local_mouse_position()
	_window_left = 0
	if _catch_bullet() or _try_hit(_aim):
		get_viewport().set_input_as_handled()
	elif GameManager.parry_unlocked and (GameManager.boss_active or _miss_delay <= 0):
		_window_left = 0.18 + 0.04 * GameManager.get_upgrade_level("jp_parry_window")


func _try_hit(point: Vector2) -> bool:
	if GameManager.is_admin_open or not GameManager.is_gameplay_active() or not GameManager.can_player_attack():
		return false
	var world := to_global(point)
	if boss != null:
		GameManager.barrier_slow = boss.near_barrier(world)
		if boss.act != null and boss.act.strike(world):
			return true
		if boss.strike_lever(world):
			return true
		if boss.strike_material(world):
			return true
	for prop: BossHazard in get_tree().get_nodes_in_group(BossHazard.PROPS):
		if prop.try_strike(world):
			return true
	for wall: FirewallWallPiece in get_tree().get_nodes_in_group(FirewallWallPiece.GROUP):
		if wall.try_strike(world):
			return true
	for block: CodeBlock in get_tree().get_nodes_in_group(CodeBlock.GROUP):
		if block.try_strike(world):
			return true
	for guard: Node2D in get_tree().get_nodes_in_group(BossCockroach.Guardian.GROUP):
		if guard.can_take_damage() and point.distance_to(guard.position) <= BossCockroach.Guardian.HIT_RADIUS * GameManager.hit_scale + GameManager.hit_area_bonus:
			if not GameManager.consume_player_attack():
				return false
			var blow := GameManager.roll_player_hit_damage(GameManager.click_damage, guard)
			guard.take_damage(blow.damage)
			GameManager.cursor_strike(guard, world, blow)
			return true
	if boss != null and boss.shielded() and point.distance_to(boss.position) <= BossCockroach.HIT_RADIUS:
		if not GameManager.consume_player_attack():
			return false
		boss.deny(world)
		return true
	if boss != null and boss.can_take_damage() and point.distance_to(boss.position) <= BossCockroach.HIT_RADIUS * GameManager.hit_scale + GameManager.hit_area_bonus:
		if not GameManager.consume_player_attack():
			return false
		var strike := GameManager.roll_player_hit_damage(GameManager.click_damage, boss)
		var primary := boss
		primary.take_damage(strike.damage)
		GameManager.cursor_strike(primary, to_global(point), strike)
		GameManager.boss_recoil()
		return true
	var closest := GameManager.cursor_radius() * 0.5
	var target: Cockroach
	for child in get_children():
		if child is Cockroach:
			var distance: float = point.distance_to(child.position) - child.body_radius()
			if child.can_take_damage():
				if distance <= closest:
					target = child
					closest = distance
	if target == null:
		for orb: SlopObject in get_tree().get_nodes_in_group(SlopObject.GROUP):
			if orb.try_strike(world):
				return true
		return false
	if not GameManager.consume_player_attack():
		return false
	var hit := GameManager.roll_player_hit_damage(GameManager.click_damage, target)
	target.shove(world, 235.0 if hit.is_crit else 150.0)
	target.take_damage(hit.damage)
	GameManager.cursor_strike(target, to_global(point), hit)
	return true


func _catch_bullet() -> bool:
	if GameManager.is_admin_open or not GameManager.parry_unlocked:
		return false
	var radius := 16.0 + 4.0 * GameManager.get_upgrade_level("jp_parry_window")
	for child in get_children():
		if child is RaidProjectile and child.can_parry() and child.position.distance_to(_aim) <= radius:
			_holding = false
			_window_left = 0
			_combo += 1
			child.deflect(_aim, _combo)
			if _gold_delay <= 0 and randf() < GameManager.upgrade_bonus("jp_parry_golden"):
				_gold_delay = 3.0
				GameManager.golden_orb_requested.emit()
			hitstop()
			return true
	if boss != null and boss.parry_wave(to_global(_aim), radius):
		_window_left = 0
		_holding = false
		_combo += 1
		AudioManager.play_parry(_combo, true)
		GameManager.reward_perfect_parry()
		GameManager.player_slapped.emit(to_global(_aim), true)
		hitstop()
		return true
	return false


## Her vurusta cok kisa bir donma: darbe agir hissettirir. Hizli saldirida ust uste binmez.
func _punch(_point: Vector2, critical: bool) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_punch < 220 or not GameManager.is_gameplay_active():
		return
	_last_punch = now
	hitstop(0.05 if critical else 0.025)


func hitstop(seconds := 0.05) -> void:
	_hitstop_id += 1
	var sequence := _hitstop_id
	Engine.time_scale = 0.08
	await get_tree().create_timer(seconds, false, false, true).timeout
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
	for guard: Node2D in get_tree().get_nodes_in_group(BossCockroach.Guardian.GROUP):
		guard.take_damage(maxf(12, GameManager.click_damage * 5), true)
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
