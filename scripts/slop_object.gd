class_name SlopObject
extends Area2D

signal object_destroyed(obj: SlopObject)

const PixelUI := preload("res://scripts/pixel_ui.gd")
const Art := preload("res://scripts/pixel_art.gd")
const GROUP := &"slop_objects"

const MIN_POINT := Vector2(24, 46)
const MAX_POINT := Vector2(616, 292)
var split_generation := 0
var velocity := Vector2.from_angle(randf() * TAU) * randf_range(14, 28)
var impulse := Vector2.ZERO
var separation := Vector2.ZERO
var growth := 0.2
var bridge := false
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
var _stage_index := 0
var _cooldown := 0.0
var _hit_tween: Tween
var _shape := RectangleShape2D.new()
var _sprite := Sprite2D.new()
var _phase := 0.0
var _health := ProgressBar.new()


func _ready() -> void:
	var collider := CollisionShape2D.new()
	collider.shape = _shape
	add_child(collider)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_phase = randf() * TAU
	_update_scale()
	create_tween().tween_property(self, "growth", 1.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health.show_percentage = false
	PixelUI.meter(_health, Color("66f5ac"))
	_health.step = 0.0
	add_child(_health)
	add_to_group(&"bridge_orbs" if bridge else GROUP)
	_load_stage(data)
	if is_golden:
		_tint = Color(1.9, 1.22, 0.36)
		_sprite.modulate = _tint
		_show_popup("ALTIN ORB x5!", Color.GOLD, -18, 12)


func _load_stage(stage: SlopObjectData) -> void:
	if stage == null or stage.max_hp <= 0.0 or stage.size.x <= 0 or stage.size.y <= 0:
		push_error("SlopObject için Data seçin. Max HP ve Size değerleri pozitif olmalı.")
		hide()
		set_process(false)
		return

	data = stage
	_hp = data.max_hp
	_shape.size = data.size
	_sprite.texture = Art.texture(data.sprite_path)
	_sprite.scale = data.size / 32.0
	_sprite.position = Vector2.ZERO
	queue_redraw()
	_health.max_value = data.max_hp
	_health.value = _hp
	_health.size = Vector2(data.size.x, 6)
	_health.position = -data.size * 0.5 - Vector2(0, _health.size.y + 5)
	show()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _contains_point(make_canvas_position_local(event.position)):
			_player_hit(get_canvas_transform().affine_inverse() * event.position)
			get_viewport().set_input_as_handled()

	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		if _cooldown <= 0.0 and _contains_point(make_canvas_position_local(event.position)):
			_player_hit(get_canvas_transform().affine_inverse() * event.position)


func _contains_point(point: Vector2) -> bool:
	return is_visible_in_tree() and Rect2(-_shape.size * GameManager.hit_scale / 2.0, _shape.size * GameManager.hit_scale).has_point(point)


func apply_overcharge(duration: float) -> void:
	if bridge or is_golden or not can_take_damage():
		return
	_charge_left = duration
	queue_redraw()


func _draw() -> void:
	if data == null:
		return
	if is_overcharged:
		var frame := Rect2(-data.size / 2, data.size).grow(3)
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
	for i in range(-2, 3):
		var half := roundf(data.size.x * 0.36) - i * i * 2
		draw_rect(Rect2(-half, data.size.y * 0.46 + i, half * 2, 1), Color("06081199"))


func _update_scale() -> void:
	scale = Vector2.ONE * (0.74 if is_golden else 0.66) * growth * (1.0 + 0.025 * sin(_phase))


func _drift(delta: float) -> void:
	var previous := global_position
	position += (velocity + impulse + separation.limit_length(52)) * delta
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
	_drift(delta)
	_phase += delta * 3.0
	if is_golden:
		queue_redraw()
	_sprite.position.y = roundf(sin(_phase) * 2.0)
	_sprite.position.x = roundf(sin(_phase * 22.0)) if _hp < data.max_hp * 0.3 else 0.0
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown <= 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and _contains_point(get_local_mouse_position()):
		_player_hit(get_global_mouse_position())


func _player_hit(point: Vector2) -> void:
	if GameManager.is_admin_open or not GameManager.is_gameplay_active() or not can_take_damage():
		return
	_cooldown = GameManager.hold_attack_interval
	var hit := GameManager.roll_player_hit_damage(GameManager.click_damage)
	take_damage(hit.damage, false, false, hit.is_crit, hit.glitch_text, 1.0, point)
	GameManager.cursor_strike(self, point, hit)


func can_take_damage() -> bool:
	return _hp > 0.0 and is_visible_in_tree() and not is_queued_for_deletion()


func take_damage(amount: float, is_bot: bool = false, is_electric: bool = false, is_crit := false, glitch_text := "", reward_scale := 1.0, source := Vector2.INF) -> void:
	if not GameManager.is_gameplay_active() or amount <= 0.0 or not can_take_damage():
		return
	var origin := source if source.is_finite() else get_global_mouse_position()
	var away := origin.direction_to(global_position)
	impulse = (velocity.normalized() if away.is_zero_approx() else away) * 76.0
	var message := "-" + String.num(minf(_hp, amount), 2).trim_suffix(".0")
	if is_electric:
		_show_popup(message, Color("66D9E8"), -3.0, 12)
	elif is_crit:
		AudioManager.play_crit()
		GameManager.request_screen_shake.emit(3.2, 0.13)
		if glitch_text.is_empty():
			_show_popup("-" + String.num(amount, 2), Color("ffd43b"), -4.0, 21)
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

	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()
	var base := data.size / 32.0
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
		if bridge:
			object_destroyed.emit(self)
			queue_free()
			return
		var final_stage := data.next_stage == null
		GameManager.request_screen_shake.emit(6.5 if final_stage else 3.5, 0.22 if final_stage else 0.14)
		var xp := 4.0 if final_stage else (1.0 if _stage_index == 0 else 2.0)
		if is_crit:
			xp *= 1.0 + GameManager.crit_xp_bonus
		var charge_bonus := 2.0 if is_overcharged else 1.0
		GameManager.add_xp(xp * charge_bonus * (2.0 if is_golden else 1.0))
		GameManager.record_layer_break(final_stage, _stage_index > 0 or data == GameManager.current_world.advanced_object)
		AudioManager.play_break(data.next_stage == null)
		var stage_luck := 1.0
		if _stage_index > 0:
			stage_luck = 2.5 if data.next_stage == null else 1.5
		GameManager.try_roll_slopdex(stage_luck)
		var reward: float = data.byte_reward * GameManager.byte_multiplier * reward_scale * charge_bonus
		if is_golden:
			reward *= 5.0
			_show_popup("ALTIN ORB x5!", Color.GOLD, -8, 12)
		if randf() < GameManager.double_drop_chance:
			GameManager.request_screen_shake.emit(6.5, 0.22)
			reward *= 2.0
			_show_popup("DEEPFAKE x2!", Color.GOLD, -20.0)
		ByteDrop.scatter(get_parent(), global_position, reward)
		if data.next_stage == null:
			remove_from_group(GROUP)
			object_destroyed.emit(self)
			_hit_tween.tween_callback(queue_free)
		else:
			_hit_tween.tween_callback(_advance_stage)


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


func _advance_stage() -> void:
	_stage_index += 1
	_load_stage(data.next_stage)
