class_name Cockroach
extends Node2D

signal died(point: Vector2, chain_depth: int, visited: Dictionary)
signal brood(origin: Vector2)

enum Type { NORMAL, FAST, TANK, CARRIER, BABY, SNIPER }
const GROUP := &"cockroaches"
const Art := preload("res://scripts/pixel_art.gd")
const NAMES := ["Kira Odemeyen Kiraci", "Kanat Acan Psikopat", "Raid Icen Dayi", "Bocek Dolmusu", "Yavru", "Raid Sniper"]
const HEALTH := [15.0, 9.0, 52.0, 28.0, 6.0, 30.0]
const BODY := [1.6, 1.5, 2.1, 1.8, 1.35, 1.6]
const REWARD := [2.0, 2.0, 9.0, 5.0, 0.6, 6.0]
const SPEED := [38.0, 70.0, 20.0, 46.0, 42.0, 0.0]
const XP := [3.0, 3.0, 11.0, 7.0, 1.0, 8.0]
var _fuse := -1.0
var _origin: Vector2
var _wave := Vector2.ZERO
var _amplitude := randf_range(6, 9)
const BITE := [5.0, 7.0, 9.0, 18.0, 2.5, 0.0]
var bite_damage := 0.0
var reward := 0.0
var xp := 0.0

var kind: Type
var hp: float
var max_hp: float
var _charging := false
var destination: Vector2
var splat_age := -1.0
var _sprite := Sprite2D.new()
var _phase := 0.0
var _special_used := false
var _pause := 0.0
var _flight := 0.0
var _flight_origin: Vector2
var _bite_timer := 0.0
var _rage := false
var _pulse: Tween
var _dodge := Vector2.ZERO
var _scatter := Vector2.ZERO


func setup(type: Type, goal: Vector2, late: bool, scatter := Vector2.ZERO) -> void:
	kind = type
	scale = Vector2.ONE * BODY[kind]
	bite_damage = BITE[kind]
	reward = REWARD[kind]
	xp = XP[kind]
	name = NAMES[kind]
	destination = goal
	_origin = position
	_scatter = scatter
	hp = HEALTH[kind] * GameManager.enemy_scale * (1.0 + GameManager.run_elapsed * 0.01) * (1.2 if late and kind != Type.BABY else 1.0)
	max_hp = hp
	if kind == Type.SNIPER:
		_aim_point = goal
		destination = BaseZone.CONTACT.get_center()
		_sprite.rotation = position.direction_to(destination).angle() + PI * 0.5
	_bite_timer = 0.75 if kind == Type.FAST else 1.0
	_sprite.texture = Art.texture("res://assets/sprites/roaches/roach_%s.png" % Type.keys()[kind].to_lower())
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	z_index = 5
	add_to_group(GROUP)


func hp_ratio() -> float:
	return hp / max_hp


## Vuruş alanı artık görselin boyunu izler.
func body_radius() -> float:
	return (_sprite.texture.get_width() * 0.42 if _sprite.texture != null else 10.0) * scale.x


func _draw_health(y: float, width: float) -> void:
	if hp <= 0.0 or hp >= max_hp:
		return
	draw_rect(Rect2(-width * 0.5 - 1, y - 1, width + 2, 4), Color("0e0e14"))
	draw_rect(Rect2(-width * 0.5, y, width * hp / max_hp, 2), Color("ff5d5d"))


## Vurulan dusman geri sekilir ve yurumeye oradan devam eder.
func shove(from: Vector2, force: float) -> void:
	if not can_take_damage() or kind == Type.SNIPER or _flight > 0.0 or _fuse >= 0.0 or (kind == Type.FAST and _phase < 1.2):
		return
	var away := from.direction_to(global_position)
	_scatter += (Vector2.UP if away.is_zero_approx() else away) * force * (0.45 if kind == Type.TANK else 1.0)
	_scatter = _scatter.limit_length(460.0)


func can_take_damage() -> bool:
	return hp > 0.0 and not is_queued_for_deletion() and is_visible_in_tree()


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_phase += delta
	if splat_age >= 0.0:
		splat_age += delta
		modulate.a = clampf((2.5 - splat_age) / 1.5, 0.0, 1.0)
		if splat_age >= 2.5:
			queue_free()
		return
	if kind == Type.SNIPER:
		if _evade(delta):
			_phase = 0
			return
		if _phase >= 2.8 and not _charging:
			_charging = true
			AudioManager.play_sniper_charge()
		if _charging:
			queue_redraw()
			if _phase >= 3.35:
				_phase -= 3.35
				_charging = false
				var bullet := RaidProjectile.new()
				get_parent().add_child(bullet)
				bullet.launch(self)
		return
	if not _scatter.is_zero_approx():
		position += _scatter * delta
		_scatter = _scatter.move_toward(Vector2.ZERO, 1200.0 * delta)
		position = position.clamp(Vector2(8, 65), Vector2(632, 318))
		return
	if kind == Type.CARRIER and (_fuse >= 0 or position.distance_to(destination) <= 34.01):
		if _fuse < 0:
			_fuse = 0.8
			_popup("PATLIYOR!", Color("ff754e"), 0.8)
		_fuse -= delta
		_sprite.scale = Vector2.ONE * (1.8 - _fuse)
		_sprite.self_modulate = Color(8, 8, 8) if sin(_fuse * 36) > 0 else Color.WHITE
		if _fuse <= 0:
			hp = 0
			remove_from_group(GROUP)
			Art.burst(get_parent(), global_position, Color.ORANGE_RED, true)
			brood.emit(position)
			queue_free()
			_bite()
			if is_inside_tree():
				died.emit(position, 0, {})
		return
	if kind == Type.NORMAL and not _special_used and get_local_mouse_position().length() < 52.0:
		_special_used = true
		_pause = 0.45
		_popup("!", Color.GOLD, 0.45)
	if _pause > 0.0:
		_pause -= delta
		if kind == Type.TANK:
			_sprite.rotation += sin(_phase * 50.0) * delta * 7.0
			queue_redraw()
		if _pause <= 0.0:
			if kind == Type.TANK:
				_sprite.flip_v = false
				_rage = true
				_flash(Color(3, 0.2, 0.2))
			else:
				var side := position.direction_to(destination).orthogonal()
				_dodge = side * 16.0 * (-1.0 if randf() < 0.5 else 1.0)
		return
	if not _dodge.is_zero_approx():
		var step := _dodge.limit_length(150.0 * delta)
		position += step
		_dodge -= step
		return
	if position == destination and _flight <= 0.0 and BaseZone.CONTACT.has_point(position):
		_bite_timer -= delta
		if _bite_timer <= 0.0:
			_bite_timer += 0.75 if kind == Type.FAST else 1.0
			_bite()
		return
	var previous := position
	if kind == Type.FAST and _phase < 1.2:
		var t := _phase / 1.2
		position = _origin + Vector2(signf(320 - _origin.x) * 78 * t, 24 * t - minf(16, _origin.y) * sin(t * PI))
		_sprite.rotation = (position - previous).angle() + PI * 0.5
		return
	if kind == Type.FAST and not _special_used and position.distance_to(destination) <= 160.0:
		_special_used = true
		_flight = 1.2
		_flight_origin = position
	if _flight > 0.0:
		_flight = maxf(0.0, _flight - delta)
		var t := 1.0 - _flight / 1.2
		var side := _flight_origin.direction_to(destination).orthogonal()
		position = _flight_origin.lerp(destination, t) + side * sin(t * TAU * 3.0) * 17.0
		if _flight == 0.0:
			position = destination
		queue_redraw()
	else:
		var path := position - _wave
		var step: float = SPEED[kind] * (2.3 if _rage else 1.0) * delta
		if kind == Type.CARRIER:
			step = minf(step, path.distance_to(destination) - 34.0)
		path = path.move_toward(destination, step)
		if kind in [Type.NORMAL, Type.BABY]:
			var sway := _amplitude * sin(_phase * 3.5) * minf(1, path.distance_to(destination) / 28)
			_wave = path.direction_to(destination).orthogonal() * sway
		position = path + _wave
	_sprite.rotation = (position - previous).angle() + PI * 0.5 + 0.09 * sin(_phase * 30.0)


var evade_cooldown := 0.0
var _aim_point: Vector2
var _hop := 0.0


func _evade(delta: float) -> bool:
	queue_redraw()
	if _hop > 0:
		var previous := _hop
		_hop = maxf(0, _hop - delta)
		var t := clampf(1.0 - _hop / 0.35, 0, 1)
		position = _origin.lerp(_aim_point, t) + Vector2.UP * sin(PI * t) * 24
		_sprite.scale = Vector2(1.1, 0.65) if _hop > 0.35 else Vector2.ONE * (1 + 0.22 * sin(PI * t))
		if previous > 0.21 and _hop <= 0.21:
			var shot := RaidProjectile.new()
			get_parent().add_child(shot)
			shot.speed = 195.0
			shot.launch(self)
		if _hop <= 0:
			position = _aim_point
			evade_cooldown = 4.5
			Art.burst(get_parent(), global_position, Color.TAN, false)
		return true
	if position != _aim_point:
		_sprite.rotation = position.direction_to(_aim_point).angle() + PI / 2 + sin(Time.get_ticks_msec() * 0.04) * 0.12
		position = position.move_toward(_aim_point, 108 * delta)
		return true
	_sprite.rotation = position.direction_to(destination).angle() + PI / 2
	evade_cooldown = maxf(0, evade_cooldown - delta)
	var away := -get_local_mouse_position()
	if evade_cooldown > 0 or away.length() > 68:
		return false
	_origin = position
	var distance := randf_range(95, 145)
	for i in 25:
		var angle := away.angle() + ceilf(i / 2.0) * PI / 12 * (-1 if i % 2 else 1)
		_aim_point = (position + Vector2.from_angle(angle) * distance).clamp(Vector2(56,54), Vector2(584,210))
		if position.distance_to(_aim_point) >= 95:
			break
	_charging = false
	_hop = 0.42
	_flash(Color(4, 3, 2))
	AudioManager.play_sniper_evade()
	return true


func _draw() -> void:
	if splat_age < 0.0 and _sprite.texture != null:
		_draw_health(_sprite.texture.get_height() * 0.5 + 2, _sprite.texture.get_width() * 0.8)
	if evade_cooldown > 0 and hp > 0:
		draw_rect(Rect2(-10,-16,20,2), Color.DIM_GRAY)
		draw_rect(Rect2(-10,-16,20 * evade_cooldown / 4.5,2), Color.GOLD)
	if _charging and hp > 0:
		var mouth := position.direction_to(destination) * 11.0
		draw_dashed_line(mouth, (destination - position) / scale, Color("ffee84bb"), 1.0, 5.0)
		draw_circle(mouth, 4 + sin(_phase * 46), Color("fff025"))
		draw_circle(mouth, 2.5, Color.WHITE)
	if _sprite.flip_v and hp > 0.0:
		draw_set_transform(Vector2.ZERO, _sprite.rotation)
		for i in 3:
			for side: int in [-1, 1]:
				var joint := Vector2(side * 7, i * 5 - 5)
				var foot := joint + Vector2(side * 6, 3 * signf(sin(_phase * 36.0 + i * PI)))
				draw_line(joint, foot, Color("0e0e14"), 3.0)
				draw_line(joint, foot, Color("ce99a0"), 1.0)
	if _flight > 0.0 or _hop > 0:
		draw_set_transform(Vector2.ZERO, _sprite.rotation)
		for side: int in [-1, 1]:
			var spread := side * (13.0 + roundf(sin((_phase + _hop) * 44.0) * 3.0))
			draw_colored_polygon(PackedVector2Array([Vector2(0, -4), Vector2(spread, 1),
				Vector2(spread, 7), Vector2(0, 4)]), Color("ffdf8edd"))


func _bite() -> void:
	_flash(Color(2, 0.55, 0.45))
	AudioManager.play_roach_bite()
	GameManager.screen_bitten.emit()
	GameManager.request_screen_shake.emit(1.7, 0.12)
	if GameManager.boss_active:
		GameManager.take_player_damage(GameManager.max_hp * 0.02, 0.0)
		return
	GameManager.take_player_damage(bite_damage * GameManager.pressure)


func _flash(tint: Color) -> void:
	if _pulse != null:
		_pulse.kill()
	_sprite.scale = Vector2(1.38, 0.64)
	_sprite.modulate = tint
	_pulse = create_tween().set_parallel()
	_pulse.tween_property(_sprite, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	_pulse.tween_property(_sprite, "modulate", Color.WHITE, 0.18)


func take_damage(amount: float, _bot := false, electric := false, parried := false, chain_depth := 0, visited: Dictionary = {}) -> void:
	if not can_take_damage() or not GameManager.is_gameplay_active() or amount <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	_flash(Color(1, 3, 4) if electric else Color(3, 3, 3))
	if hp <= 0.0:
		remove_from_group(GROUP)
		_squish(electric, parried)
		died.emit(position, chain_depth, visited)
		return
	if not electric:
		AudioManager.play_hit(false)
	if kind == Type.TANK and not _special_used:
		_special_used = true
		_sprite.flip_v = true
		_pause = 2.0
		_popup("OLU TAKLIDI?", Color.GOLD)
	else:
		queue_redraw()
		_popup("-%d" % ceili(amount), Color("91efff") if electric else Color.WHITE)


func _squish(electric: bool, parried: bool) -> void:
	var airborne := _flight > 0.0 or _hop > 0
	_hop = 0
	_flight = 0.0
	queue_redraw()
	splat_age = 0.0
	z_index = 1
	_sprite.texture = Art.texture("res://assets/sprites/roaches/roach_splat.png")
	_sprite.scale = Vector2(1.75, 0.5)
	AudioManager.play_roach_squish()
	_sprite.self_modulate = Color.WHITE
	GameManager.add_xp(xp * GameManager.xp_scale)
	GameManager.on_roach_killed(electric, airborne, parried, 0.0, self, reward)
	Art.burst(get_parent(), global_position, Color("76ebff") if electric else Color("badb45"), kind == Type.CARRIER)
	if airborne:
		_popup("HAVADA EZDIN!", Color.GOLD)
	if kind == Type.CARRIER:
		if electric:
			_popup("KIZARDI!", Color("73ffff"))
		else:
			brood.emit(position)


func _popup(message: String, tint: Color, duration := 0.75) -> void:
	var label := Label.new()
	label.text = message
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_constant_override("outline_size", 3)
	label.modulate = tint
	label.z_index = 8
	get_parent().add_child(label)
	var width := label.get_minimum_size().x
	label.position = Vector2(clampf(position.x - width * 0.5, 3, 637 - width), clampf(position.y - 29, 65, 310))
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 17, duration)
	tween.parallel().tween_property(label, "modulate:a", 0.0, duration * 0.4).set_delay(duration * 0.6)
	tween.tween_callback(label.queue_free)
