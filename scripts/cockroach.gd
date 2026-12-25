class_name Cockroach
extends Node2D

signal died(point: Vector2, chain_depth: int, visited: Dictionary)
signal brood(origin: Vector2)

enum Type { NORMAL, FAST, TANK, CARRIER, BABY, SNIPER }
const GROUP := &"cockroaches"
const Art := preload("res://scripts/pixel_art.gd")
const Slime := preload("res://scripts/bittekin_slime.gd")
const NAMES := ["Kira Odemeyen Kiraci", "Kanat Acan Psikopat", "Raid Icen Dayi", "Bocek Dolmusu", "Yavru", "Raid Sniper"]
const HEALTH := [15.0, 9.0, 52.0, 28.0, 6.0, 30.0]
const SHEETS := ["roach_normal", "roach_fast", "roach_tank", "roach_carrier", "roach_baby", "roach_sniper"]
## Vuruş yarıçapı görselden bağımsızdır: çizim değişse de denge değişmez.
const RADIUS := [13.4, 11.3, 21.2, 18.1, 6.8, 14.8]
## Saniyedeki adım karesi ve yürürken sallanma açısı.
const CADENCE := [9.0, 17.0, 6.0, 12.0, 14.0, 9.0]
const SWAY := [0.09, 0.16, 0.12, 0.04, 0.2, 0.06]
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
var _hurt := 0.0
var _playing_dead := false
var _birth := 0.0
var _dodge := Vector2.ZERO
var _scatter := Vector2.ZERO


func setup(type: Type, goal: Vector2, late: bool, scatter := Vector2.ZERO) -> void:
	kind = type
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
	_bite_timer = 0.75 if kind == Type.FAST else 1.0
	CastArt.dress(_sprite, SHEETS[kind])
	_sprite.draw.connect(_draw_accessory)
	_sprite.flip_h = goal.x < position.x
	add_child(_sprite)
	z_index = 5
	add_to_group(GROUP)


func _cast_id() -> String:
	return SHEETS[kind]


# _sprite'in kendi cizimine eklenir; olcek ve egim oradan gelir.
func _draw_accessory() -> void:
	if splat_age < 0.0:
		CastArt.accessorize(_sprite, "acc_enemy", _cast_id(), _sprite.frame % _sprite.hframes, 1.0, _sprite.flip_h)


func hp_ratio() -> float:
	return hp / max_hp


func body_radius() -> float:
	return RADIUS[kind] * scale.x


## Geceden kaçan böcek sonraki geceye büyüyerek gelir.
func grow(steps: int) -> void:
	set_meta(&"boy", steps)
	scale *= 1.0 + 0.2 * steps
	max_hp *= pow(1.5, steps)
	hp = max_hp
	reward *= pow(1.5, steps)
	bite_damage *= pow(1.2, steps)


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
	if splat_age < 0.0:
		delta *= Slime.drag(self)
	var before := position
	if splat_age < 0.0 and NightRaid.herd(self, delta):
		_phase += delta
		_animate(delta, position - before)
		return
	_act(delta)
	if is_queued_for_deletion() or not is_inside_tree():
		return
	if splat_age < 0.0:
		HudCut.obstruct(self, before, delta)
		_animate(delta, position - before)
	elif splat_age < 1.4:
		queue_redraw()


## Karakterler dik yürür: kare, yön, paytaklık ve doğuş zıplaması burada seçilir.
func _animate(delta: float, moved: Vector2) -> void:
	_hurt = maxf(0.0, _hurt - delta)
	_birth = minf(1.0, _birth + delta * 5.0)
	var beat := _phase * float(CADENCE[kind])
	var walking := moved.length_squared() > 0.0001
	if absf(moved.x) > 0.05 and _scatter.is_zero_approx():
		_sprite.flip_h = moved.x < 0.0
	var pose := int(beat) % 4 if walking else 0
	if _playing_dead:
		pose = 5
	elif _hurt > 0.0:
		pose = 4
	elif _fuse >= 0.0:
		pose = 5 if sin(_fuse * 36.0) > 0.0 else 4
	elif _flight > 0.0 or _charging or (kind == Type.NORMAL and _pause > 0.0):
		pose = 5
	CastArt.pose(_sprite, pose)
	_sprite.rotation = 0.0
	if _playing_dead:
		# Ölü taklidi: ara sıra bir gözünü açıp bakar gibi titrer.
		_sprite.rotation = 0.05 * sin(_phase * 40.0) if fmod(_phase, 0.8) < 0.16 else 0.0
	elif walking:
		_sprite.rotation = float(SWAY[kind]) * sin(beat * PI * 0.5)
	if _hop <= 0.0:
		var pop := 1.0 + 0.9 * sin(_birth * PI) if _birth < 1.0 else 1.0
		_sprite.position.y = -absf(sin(beat * PI * 0.5)) * 2.0 - (18.0 * (pop - 1.0) if _birth < 1.0 else 0.0) if walking else 0.0


func _act(delta: float) -> void:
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
		_sprite.scale = Vector2.ONE * (1.8 - _fuse) * CastArt.PX
		_sprite.self_modulate = Color(2.2, 1.6, 1.6) if sin(_fuse * 36) > 0 else Color.WHITE
		if _fuse <= 0:
			hp = 0
			remove_from_group(GROUP)
			Art.burst(get_parent(), global_position, Color.ORANGE_RED, true)
			brood.emit(position)
			queue_free()
			# Çuvala koşan orada patlar; prize ulaşmayan patlama oyuncuyu ısırmaz.
			if not HudCut.absorb(self) and position.distance_to(destination) <= 40.0:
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
		if _pause <= 0.0:
			if kind == Type.TANK:
				_playing_dead = false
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
	if kind == Type.FAST and _phase < 1.2:
		var t := _phase / 1.2
		position = _origin + Vector2(signf(320 - _origin.x) * 78 * t, 24 * t - minf(16, _origin.y) * sin(t * PI))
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
		_sprite.scale = (Vector2(1.1, 0.65) if _hop > 0.35 else Vector2.ONE * (1 + 0.22 * sin(PI * t))) * CastArt.PX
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
		position = position.move_toward(_aim_point, 108 * delta)
		return true
	_sprite.flip_h = destination.x < position.x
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
	if splat_age >= 0.0:
		# Ruhu halesiyle göğe yükselir.
		if splat_age < 1.4:
			var rise := splat_age / 1.4
			CastArt.stamp(self, "ghost", 0, 0, CastArt.PX, Color(1, 1, 1, 0.9 * (1.0 - rise)), Vector2(sin(splat_age * 7.0) * 5.0, -8.0 - 42.0 * rise))
		return
	if hp <= 0.0 or _sprite.texture == null:
		return
	var extent := CastArt.cell(SHEETS[kind]) * CastArt.PX
	CastArt.shadow(self, extent.y * 0.5 - 2.0, extent.x * 0.7)
	_draw_health(extent.y * 0.5 + 1.0, extent.x * 0.7)
	if evade_cooldown > 0:
		draw_rect(Rect2(-13,-25,26,3), RetroUI.INK_BLACK)
		draw_rect(Rect2(-12,-24,24 * evade_cooldown / 4.5,1), Color.GOLD)
	if _charging:
		var mouth := Vector2(-15.0 if _sprite.flip_h else 15.0, 4.0)
		draw_dashed_line(mouth, destination - position, Color("ffee84bb"), 1.0, 5.0)
		draw_circle(mouth, 4 + sin(_phase * 46), Color("fff025"))
		draw_circle(mouth, 2.5, Color.WHITE)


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
	_sprite.scale = Vector2(1.38, 0.64) * CastArt.PX
	_sprite.modulate = tint
	_pulse = create_tween().set_parallel()
	_pulse.tween_property(_sprite, "scale", Vector2.ONE * CastArt.PX, 0.18).set_trans(Tween.TRANS_BACK)
	_pulse.tween_property(_sprite, "modulate", Color.WHITE, 0.18)


func take_damage(amount: float, _bot := false, electric := false, parried := false, chain_depth := 0, visited: Dictionary = {}) -> void:
	if not can_take_damage() or not GameManager.is_gameplay_active() or amount <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	_hurt = 0.18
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
		_playing_dead = true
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
	CastArt.toss_accessory(get_parent(), "acc_enemy", global_position)
	get_tree().call_group(MelezDesk.GROUP, "drop_half", _cast_id(), global_position, true)
	z_index = 1
	if _pulse != null:
		_pulse.kill()
	CastArt.dress(_sprite, "roach_splat")
	_sprite.modulate = Color.WHITE
	_sprite.rotation = randf_range(-0.25, 0.25)
	_sprite.position = Vector2.ZERO
	# Gözleme gibi yayılır: önce ince uzun, sonra yerine oturur.
	var flat := Vector2.ONE * CastArt.PX * clampf(body_radius() / 14.0, 0.6, 1.4)
	_sprite.scale = flat * Vector2(1.7, 0.4)
	create_tween().tween_property(_sprite, "scale", flat, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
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
