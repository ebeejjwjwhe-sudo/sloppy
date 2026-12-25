class_name SlopObject
extends Area2D

signal object_destroyed(obj: SlopObject)

const Art := preload("res://scripts/pixel_art.gd")
const GROUP := &"slop_objects"

const MIN_POINT := Vector2(24, 68)
const MAX_POINT := Vector2(616, 292)
var split_generation := 0
var velocity := Vector2.from_angle(randf() * TAU) * randf_range(14, 28)
var impulse := Vector2.ZERO
var separation := Vector2.ZERO
var growth := 0.2
var boss_held := false
@export var data: SlopObjectData

var current_hp: float:
	get:
		return _hp

var _charge_left := 0.0
var is_overcharged: bool:
	get:
		return _charge_left > 0.0
var is_golden := false
var _tint := Color.WHITE
var _hp: float
var max_hp: float
var _hit_tween: Tween
var _shape := RectangleShape2D.new()
var _sprite := Sprite2D.new()
var _phase := 0.0
## Darbe yüzünün kalan süresi.
var _ouch := 0.0
var _health := ProgressBar.new()


func _ready() -> void:
	var collider := CollisionShape2D.new()
	collider.shape = _shape
	add_child(collider)
	add_child(_sprite)
	_phase = randf() * TAU
	_update_scale()
	create_tween().tween_property(self, "growth", 1.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health.show_percentage = false
	RetroUI.apply_meter(_health, RetroUI.ACCENT_GREEN)
	_health.step = 0.0
	add_child(_health)
	add_to_group(GROUP)
	_load_orb()
	if is_golden:
		_tint = Color(1.9, 1.22, 0.36)
		_sprite.modulate = _tint
		_show_popup("ALTIN ORB x5!", Color.GOLD, -18, 12)


func _load_orb() -> void:
	if data == null or data.max_hp <= 0.0 or data.size.x <= 0 or data.size.y <= 0:
		push_error("SlopObject için Data seçin. Max HP ve Size değerleri pozitif olmalı.")
		hide()
		set_process(false)
		return

	max_hp = data.max_hp * GameManager.orb_scale
	_hp = max_hp
	_shape.size = data.size
	CastArt.dress(_sprite, data.art)
	_sprite.position = Vector2.ZERO
	queue_redraw()
	_health.max_value = max_hp
	_health.value = _hp
	_health.size = Vector2(data.size.x, 6)
	_health.position = -data.size * 0.5 - Vector2(0, _health.size.y + 5)
	_health.hide()
	show()


func _contains_point(point: Vector2) -> bool:
	return is_visible_in_tree() and Rect2(-_shape.size * GameManager.hit_scale / 2.0, _shape.size * GameManager.hit_scale).grow(GameManager.hit_area_bonus / scale.x).has_point(point)


func apply_overcharge(duration: float) -> void:
	if not can_take_damage():
		return
	_charge_left = duration
	queue_redraw()


func _draw() -> void:
	if data == null:
		return
	if is_overcharged:
		var frame := Rect2(-data.size / 2, data.size).grow(5)
		draw_rect(frame, Color("17e7ff55"), false, 7)
		draw_rect(frame, Color("6affff"), false, 2)
		for i in 4:
			var spark := Vector2.from_angle(i * PI / 2 + _phase * 3)
			spark *= (frame.size * 0.5) / maxf(absf(spark.x), absf(spark.y))
			draw_rect(Rect2(spark.round() - Vector2.ONE * 2, Vector2(4, 4)), Color.WHITE)
	if is_golden:
		for i in 9:
			var p := (Vector2.from_angle(_phase * 0.4 + TAU * i / 9) * (data.size.x * 0.55 + sin(_phase + i) * 5)).round()
			draw_rect(Rect2(p, Vector2(2, 2)), Color.GOLD)
			if sin(_phase * 3 + i) > 0.35:
				draw_line(p - Vector2(2, 0), p + Vector2(3, 0), Color.LIGHT_YELLOW)
				draw_line(p - Vector2(0, 2), p + Vector2(0, 3), Color.LIGHT_YELLOW)
	CastArt.shadow(self, data.size.y * 0.5 + 2.0, data.size.x * 0.9)


func _update_scale() -> void:
	scale = Vector2.ONE * (1.12 if is_golden else 1.0) * growth


func _drift(delta: float) -> void:
	var previous := global_position
	position += (velocity + impulse + separation.limit_length(105)) * delta
	impulse *= exp(-9.0 * delta)
	var edge := position.clamp(MIN_POINT, MAX_POINT)
	if position.x != edge.x:
		velocity.x = absf(velocity.x) * (1 if position.x < edge.x else -1)
		impulse.x = 0
	if position.y != edge.y:
		velocity.y = absf(velocity.y) * (1 if position.y < edge.y else -1)
		impulse.y = 0
	position = edge
	var away := position - BaseZone.CENTER
	if away.length_squared() < 74.0 * 74.0:
		var normal := away.normalized()
		position += normal * (74.0 - away.length())
		if velocity.dot(normal) < 0:
			velocity = velocity.bounce(normal)
		impulse = impulse.slide(normal)
	for wall: FirewallWallPiece in get_tree().get_nodes_in_group(FirewallWallPiece.GROUP):
		var half := FirewallWallPiece.HALF + data.size * scale * 0.5
		var offset := global_position - wall.global_position
		if absf(offset.x) >= half.x or absf(offset.y) >= half.y:
			continue
		var from := previous - wall.global_position
		var axis := Vector2.UP if from.y <= 0 else Vector2.DOWN
		if absf(from.x) >= half.x and absf(from.y) < half.y:
			axis = Vector2.LEFT if from.x < 0 else Vector2.RIGHT
		global_position += axis * (half.dot(axis.abs()) - offset.dot(axis))
		if velocity.dot(axis) < 0:
			velocity = velocity.bounce(axis)
		impulse = impulse.slide(axis)


func _process(delta: float) -> void:
	_update_scale()
	if not GameManager.is_gameplay_active() or _hp <= 0:
		return
	if is_overcharged:
		_charge_left = maxf(0.0, _charge_left - delta)
		queue_redraw()
	if not boss_held:
		_drift(delta)
	_phase += delta * 3.0
	if is_golden:
		queue_redraw()
	_ouch = maxf(0.0, _ouch - delta)
	# Zıplayarak salınır; canı azalınca gözleri büyür ve titrer.
	var scared := _hp < max_hp * 0.45
	_sprite.position.y = -absf(sin(_phase * 0.8)) * 3.0
	_sprite.position.x = roundf(sin(_phase * 22.0)) if scared else 0.0
	_sprite.rotation = 0.09 * sin(_phase * 0.8)
	if _ouch > 0.0:
		_sprite.frame = 3
	elif scared:
		_sprite.frame = 2
	else:
		_sprite.frame = 1 if fmod(_phase, 9.0) < 0.4 else 0


func try_strike(point: Vector2) -> bool:
	if not can_take_damage() or not _contains_point(to_local(point)) or not GameManager.consume_player_attack():
		return false
	var hit := GameManager.roll_player_hit_damage(GameManager.click_damage, self)
	take_damage(hit.damage, false, false, hit.is_crit, hit.glitch_text, 1.0, point)
	GameManager.cursor_strike(self, point, hit)
	return true


func hp_ratio() -> float:
	return _hp / max_hp


func can_take_damage() -> bool:
	return _hp > 0.0 and is_visible_in_tree() and not is_queued_for_deletion()


func take_damage(amount: float, is_bot: bool = false, is_electric: bool = false, is_crit := false, glitch_text := "", reward_scale := 1.0, source := Vector2.INF) -> void:
	if not GameManager.is_gameplay_active() or amount <= 0.0 or not can_take_damage():
		return
	var origin := source if source.is_finite() else get_global_mouse_position()
	var away := origin.direction_to(global_position)
	impulse = (velocity.normalized() if away.is_zero_approx() else away) * 76.0
	var message := "-%d" % ceili(minf(_hp, amount))
	if is_electric:
		_show_popup(message, Color("66D9E8"), -3.0, 12)
	elif is_crit:
		AudioManager.play_crit()
		GameManager.request_screen_shake.emit(3.2, 0.13)
		if glitch_text.is_empty():
			_show_popup("-%d" % ceili(amount), Color("ffd43b"), -4.0, 21)
		else:
			_show_popup(glitch_text, Color("eb85ff"), -4.0, 20)
	else:
		AudioManager.play_hit(is_bot)
		if is_bot:
			_show_popup(message, Color("76f4ff"), -3.0, 11)
		else:
			_show_popup(message)
	_hp = maxf(0.0, _hp - amount)
	_health.value = _hp
	_health.show()
	_ouch = 0.16
	_sprite.frame = 3

	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()
	var base := Vector2.ONE * CastArt.PX
	_sprite.scale = base * Vector2(1.18, 0.8)
	_sprite.modulate = Color(3.2, 3.2, 3.2)
	_hit_tween = create_tween()
	_hit_tween.tween_property(_sprite, "scale", base * Vector2(0.94, 1.08), 0.05)
	_hit_tween.parallel().tween_property(_sprite, "modulate", _tint, 0.09)
	_hit_tween.tween_property(_sprite, "scale", base, 0.04)
	Art.burst(get_parent(), _sprite.global_position - Vector2(0, data.size.y * 0.25), Color("b8f5ff") if is_electric else Color("64ffec"), false, 4)
	if _hp > 0.0:
		if not is_crit:
			GameManager.request_screen_shake.emit(1.2, 0.09)
	else:
		Art.burst(get_parent(), _sprite.global_position, data.color, true)
		GameManager.request_screen_shake.emit(6.5, 0.22)
		var charge := 2.0 if is_overcharged else 1.0
		var reward := data.byte_reward * GameManager.reward_scale * GameManager.byte_multiplier * reward_scale * charge * HudCut.bag_pay(global_position)
		GameManager.add_xp(data.xp_reward * charge * (2.0 if is_golden else 1.0))
		reward *= 5.0 if is_golden else 1.0
		GameManager.add_bytes(reward)
		GameManager.record_orb_break()
		AudioManager.play_break(true)
		GameManager.try_roll_slopdex()
		get_tree().call_group(MelezDesk.GROUP, "drop_half", data.art, global_position)
		remove_from_group(GROUP)
		object_destroyed.emit(self)
		# Çıkartma gibi buruşup yok olur.
		_health.hide()
		_hit_tween.tween_property(_sprite, "scale", base * Vector2(1.5, 0.15), 0.07)
		_hit_tween.tween_callback(queue_free)


## Karanlıkta kemirilir; son canı oyuncuya kalır.
func gnaw(amount: float) -> void:
	_hp = maxf(minf(_hp, max_hp * 0.05), _hp - amount)
	_health.value = _hp
	_health.show()


func consume_material() -> void:
	remove_from_group(GROUP)
	object_destroyed.emit(self)
	queue_free()


func fork_feedback() -> void:
	_show_popup("FORK BOMB!", Color("67fff9"), -6, 11)


func _show_popup(message: String, color := Color.WHITE, offset_y := 0.0, font_size := 14) -> void:
	var label := Label.new()
	label.text = message
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 4)
	label.z_index = 3
	get_parent().add_child(label)
	var start := Vector2(randf_range(-10.0, 10.0), _health.position.y + offset_y)
	label.global_position = global_position + start - label.get_minimum_size() * Vector2(0.5, 1.0)
	label.global_position.x = clampf(label.global_position.x, 10.0, 630.0 - label.get_minimum_size().x)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", maxf(10.0, label.position.y - 32.0), 0.5)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.2)
	tween.tween_callback(label.queue_free)
