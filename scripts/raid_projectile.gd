class_name RaidProjectile
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const Targets := preload("res://scripts/chain_targets.gd")
const SPEED := 125.0
const RETURN_SPEED := 275.0
var boss: BossCockroach
var finisher := false
var velocity: Vector2
var damage_ratio := 0.0
var _target: Cockroach
var _origin: Vector2
var speed := SPEED
var _age := 0.0
var _returning := false
var _perfect := false
var _cut: Array[int] = []
var _sprite := Sprite2D.new()
## Boss eşyası: uçuş biçimi sürüme göredir (0 terlik, 1 çanta, 2 kargo, 3 hamam tası, 4 ekran kartı).
var _style := 0
var _travel := 0.0
var _bend := 1.0
var _stall := 0.0


func launch_boss(source: BossCockroach, start: Vector2, fast: bool, block: bool) -> void:
	boss = source
	finisher = block
	damage_ratio = 0.12 if block else 0.07
	_origin = start
	_style = BossCockroach.version()
	_bend = 1.0 if start.x >= source.global_position.x else -1.0
	speed = 210.0 if fast else 145.0
	velocity = start.direction_to(BaseZone.CONTACT.get_center()) * speed
	_setup()
	global_position = start
	_sprite.hide()


func can_parry() -> bool:
	return incoming() and (boss == null or _flashing() or global_position.distance_to(BaseZone.CENTER) <= BaseZone.RADIUS)


func launch(shooter: Cockroach) -> void:
	_target = shooter
	_origin = shooter.global_position
	_setup()


func _setup() -> void:
	add_to_group(&"raid_bullets")
	global_position = _origin.move_toward(BaseZone.CONTACT.get_center(), 11)
	z_index = 7
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.texture = Art.texture("res://assets/sprites/roaches/raid_bullet.png")
	add_child(_sprite)


func incoming() -> bool:
	return not _returning and not is_queued_for_deletion()


func _flashing() -> bool:
	return (finisher and _age < 0.2) or fmod(_age, 0.64) >= 0.53


# Prize giden yol. share 0..1; her Boss'un eşyası başka türlü savrulur ama hepsi prizde biter.
func _path(share: float) -> Vector2:
	var goal := BaseZone.CONTACT.get_center()
	var across := velocity.normalized().orthogonal() * _bend
	match _style:
		0:
			return _origin.lerp(goal, share) + across * sin(PI * share) * 85.0
		3:
			return _origin.lerp(goal, share) + across * sin(share * TAU * 2.0) * 46.0 * (1.0 - share)
		4:
			# Ekran kartı takılarak ışınlanır.
			return _origin.lerp(goal, share if share >= 1.0 else floorf(share * 7.0) / 7.0)
	return _origin.lerp(goal, share)


func _fly(delta: float) -> void:
	var pace := 1.0
	match _style:
		1:
			# Çanta ağır kalkar, gittikçe hızlanır.
			pace = 0.55 + 1.5 * _travel
		2:
			# Kargo yolun yarısında "%99" da takılır, sonra fırlar.
			if _travel >= 0.5 and _stall < 0.45:
				_stall += delta
				return
			pace = 1.0 if _travel < 0.5 else 2.1
	_travel = minf(1.0, _travel + speed * pace * delta / maxf(1.0, _origin.distance_to(BaseZone.CONTACT.get_center())))
	global_position = _path(_travel)


func _draw() -> void:
	var tint := Color("44aaff") if _returning else Color("a2ff28")
	draw_circle(Vector2.ZERO, 7, Color(tint, 0.22))
	if _returning:
		draw_circle(Vector2.ZERO, 4, Color("32bbff"))
		draw_circle(Vector2.ZERO, 2, Color.WHITE)
		draw_arc(Vector2.ZERO, 5, 0, TAU, 14, Color.GOLD, 2)
	elif boss != null:
		var glow := Color.WHITE if can_parry() else (Color.GOLD if finisher else tint)
		if _style == 4 and _travel < 0.85:
			draw_arc(to_local(_path(_travel + 1.0 / 7.0)), 9, 0, TAU, 14, Color(0.4, 1, 1, 0.6), 1)
		else:
			for i in 3:
				draw_circle(to_local(_path(maxf(0.0, _travel - 0.05 * (i + 1)))), 6 - i * 1.5, Color(1, 1, 1, 0.3 - 0.08 * i))
		var spin := 0.25 * sin(_age * 40.0) if _stall > 0.0 and _stall < 0.45 else _age * (13.0 if speed > 180.0 else 9.0) * _bend
		draw_set_transform(Vector2.ZERO, spin, Vector2.ONE * (1.35 if finisher else 1.0))
		CastArt.stamp(self, "boss_item", 0, _style, 0.8)
		draw_set_transform(Vector2.ZERO)
		# Halka beyazlayınca savuşturulabilir, altın halka ağır eşyadır.
		draw_arc(Vector2.ZERO, 17 if finisher else 13, 0, TAU, 24, glow, 3 if can_parry() else 1)
	elif _flashing():
		draw_arc(Vector2.ZERO, 6, 0, TAU, 14, Color.WHITE, 1)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active() or is_queued_for_deletion():
		return
	_age += delta
	if _returning:
		_return_step(delta)
		return
	_sprite.self_modulate = Color(12, 12, 12) if _flashing() else Color.WHITE
	queue_redraw()
	if boss != null:
		_fly(delta)
	else:
		global_position = global_position.move_toward(BaseZone.CONTACT.get_center(), speed * delta)
	if BaseZone.CONTACT.has_point(global_position):
		queue_free()
		AudioManager.play_roach_bite()
		GameManager.screen_bitten.emit()
		GameManager.take_player_damage(GameManager.max_hp * damage_ratio if damage_ratio > 0.0 else 10.0 * GameManager.pressure, 0.0 if boss != null else 1.0)


func deflect(point: Vector2, combo: int) -> void:
	if not incoming() or not GameManager.parry_unlocked or not GameManager.is_gameplay_active():
		return
	_returning = true
	_perfect = _flashing() or global_position.distance_to(BaseZone.CENTER) <= BaseZone.RADIUS
	_sprite.hide()
	queue_redraw()
	GameManager.add_xp(4)
	GameManager.add_rage(35 if _perfect else 22)
	if _perfect:
		GameManager.reward_perfect_parry()
	AudioManager.play_parry(combo, _perfect)
	GameManager.request_screen_shake.emit(3.5, 0.14)
	var world_point := global_position + point - position
	GameManager.player_slapped.emit(world_point, _perfect)
	Art.burst(get_parent(), world_point, Color("43ffeb"), true)
	var label := Label.new()
	label.text = "PERFECT PARRY!" if _perfect else "PARRY!"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_constant_override("outline_size", 4)
	label.modulate = Color.GOLD if _perfect else Color("68fff3")
	label.z_index = 9
	get_parent().add_child(label)
	label.position = point - Vector2(label.get_minimum_size().x * 0.5, 34)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 24, 0.65)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.25).set_delay(0.4)
	tween.tween_callback(label.queue_free)


func _return_step(delta: float) -> void:
	if is_instance_valid(boss):
		global_position = global_position.move_toward(boss.global_position, 320 * delta)
		if global_position.distance_to(boss.global_position) <= 18:
			queue_free()
			boss.reflected(finisher)
		return
	if not is_instance_valid(_target) or not _target.can_take_damage():
		var living: Array[Node2D] = []
		for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
			if bug.can_take_damage():
				living.append(bug)
		_target = Targets.nearest(global_position, living) as Cockroach
	var goal := _target.global_position if _target != null else _origin
	var previous := global_position
	global_position = previous.move_toward(goal, RETURN_SPEED * delta)
	for wall: FirewallWallPiece in get_tree().get_nodes_in_group(FirewallWallPiece.GROUP):
		var half := FirewallWallPiece.HALF + Vector2(3, 3)
		var bounds := Rect2(wall.global_position - half, half * 2)
		if _crosses_wall(bounds, previous, global_position):
			wall.take_damage(GameManager.click_damage)
			queue_free()
			return
	for orb: SlopObject in get_tree().get_nodes_in_group(SlopObject.GROUP):
		if not orb.can_take_damage() or orb.get_instance_id() in _cut:
			continue
		var bounds := Rect2(-orb.data.size / 2, orb.data.size).grow(4)
		var nearest := Geometry2D.get_closest_point_to_segment(orb.global_position, previous, global_position)
		if bounds.has_point(orb.to_local(nearest)):
			_cut.append(orb.get_instance_id())
			orb.take_damage(orb.current_hp, false, true, false, "", 1.5 if _perfect else 1.0, previous)
			if is_queued_for_deletion():
				return
	if global_position.distance_to(goal) <= 5:
		_impact()
		queue_free()


func _crosses_wall(bounds: Rect2, start: Vector2, end: Vector2) -> bool:
	if bounds.has_point(start) or bounds.has_point(end):
		return true
	var corners := [bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)]
	for i in 4:
		if Geometry2D.segment_intersects_segment(start, end, corners[i], corners[(i + 1) % 4]) != null:
			return true
	return false


func _impact() -> void:
	Art.burst(get_parent(), global_position, Color.GOLD, true)
	var visited := {}
	if _target != null:
		Targets.hit(_target, _target.max_hp * (1.0 if _perfect else 0.65), global_position, 0, visited, false, false, true)
	if not is_inside_tree():
		return
	var hops := 2 if _perfect else 0
	hops += int(GameManager.upgrade_bonus("jp_parry_lightning"))
	var explosion := GameManager.get_upgrade_level("jp_parry_explode") > 0
	if explosion:
		var spawner := get_parent() as CockroachSpawner
		if spawner != null:
			spawner.shockwave(position, 70, Color("ff9250"))
	var candidates: Array[Node2D] = []
	for group: StringName in [Cockroach.GROUP, SlopObject.GROUP]:
		for node: Node2D in get_tree().get_nodes_in_group(group):
			if explosion and global_position.distance_to(node.global_position) <= 70:
				Targets.hit(node, maxf(5, GameManager.click_damage * 2), global_position, 1, visited, false, false, true)
				if not is_inside_tree():
					return
			if not visited.has(node) and node.can_take_damage():
				candidates.append(node)
	if hops <= 0:
		return
	var path := Targets.build(self, candidates, hops, GameManager.chain_range)
	if path.size() < 2:
		return
	var points: Array[Vector2] = [global_position]
	for i in range(1, path.size()):
		points.append(path[i].global_position)
		Targets.hit(path[i], GameManager.electric_damage, points[-2], i, visited, true, false, true)
		if not is_inside_tree():
			return
	var bolt := ChainLightningVFX.new()
	get_parent().add_child(bolt)
	bolt.setup(points)
	AudioManager.play_electric_zap(path.size() - 1)
