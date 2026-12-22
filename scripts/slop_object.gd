class_name SlopObject
extends Area2D

signal object_destroyed(obj: SlopObject)

const GROUP := &"slop_objects"

@export var data: SlopObjectData

var _hp: float
var _stage_index := 0
var _cooldown := 0.0
var _hit_tween: Tween
var _shape := RectangleShape2D.new()
var _block := ColorRect.new()
var _health := ProgressBar.new()


func _ready() -> void:
	var collider := CollisionShape2D.new()
	collider.shape = _shape
	add_child(collider)
	_block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_block)
	_health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health.show_percentage = false
	_health.step = 0.0
	add_child(_health)
	add_to_group(GROUP)
	_load_stage(data)


func _load_stage(stage: SlopObjectData) -> void:
	if stage == null or stage.max_hp <= 0.0 or stage.size.x <= 0 or stage.size.y <= 0:
		push_error("SlopObject için Data seçin. Max HP ve Size değerleri pozitif olmalı.")
		hide()
		set_process(false)
		return

	data = stage
	_hp = data.max_hp
	_shape.size = data.size
	_block.size = data.size
	_block.position = -data.size / 2.0
	_block.pivot_offset = data.size / 2.0
	_block.color = data.color
	_health.max_value = data.max_hp
	_health.value = _hp
	_health.size = Vector2(data.size.x, 6)
	_health.position = _block.position - Vector2(0, _health.size.y + 5)
	show()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _contains_point(make_canvas_position_local(event.position)):
			_player_hit()
			get_viewport().set_input_as_handled()

	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		if _cooldown <= 0.0 and _contains_point(make_canvas_position_local(event.position)):
			_player_hit()


func _contains_point(point: Vector2) -> bool:
	return is_visible_in_tree() and Rect2(-_shape.size / 2.0, _shape.size).has_point(point)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown <= 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and _contains_point(get_local_mouse_position()):
		_player_hit()


func _player_hit() -> void:
	if not GameManager.is_gameplay_active() or not can_take_damage():
		return
	_cooldown = GameManager.hold_attack_interval
	take_damage(GameManager.click_damage)


func can_take_damage() -> bool:
	return _hp > 0.0 and is_visible_in_tree() and not is_queued_for_deletion()


func take_damage(amount: float, is_bot: bool = false) -> void:
	if not GameManager.is_gameplay_active() or amount <= 0.0 or not can_take_damage():
		return
	AudioManager.play_hit(is_bot)
	var message := "-" + String.num(minf(_hp, amount), 2).trim_suffix(".0")
	if is_bot:
		_show_popup(message, Color("76f4ff"), -3.0, 11)
	else:
		_show_popup(message)
	_hp = maxf(0.0, _hp - amount)
	_health.value = _hp

	if _hit_tween != null and _hit_tween.is_valid():
		_hit_tween.kill()
	_block.scale = Vector2(1.18, 0.8)
	_block.color = Color.WHITE
	_hit_tween = create_tween()
	_hit_tween.tween_property(_block, "scale", Vector2(0.94, 1.08), 0.05)
	_hit_tween.parallel().tween_property(_block, "color", data.color, 0.09)
	_hit_tween.tween_property(_block, "scale", Vector2.ONE, 0.04)

	if _hp <= 0.0:
		GameManager.run_objects_broken += 1
		AudioManager.play_break(data.next_stage == null)
		var stage_luck := 1.0
		if _stage_index > 0:
			stage_luck = 2.5 if data.next_stage == null else 1.5
		GameManager.try_roll_slopdex(stage_luck)
		var reward: float = data.byte_reward * GameManager.byte_multiplier
		if randf() < GameManager.double_drop_chance:
			reward *= 2.0
			_show_popup("DEEPFAKE x2!", Color.GOLD, -20.0)
		ByteDrop.scatter(get_parent(), global_position, reward)
		if data.next_stage == null:
			object_destroyed.emit(self)
			_hit_tween.tween_callback(queue_free)
		else:
			_hit_tween.tween_callback(_advance_stage)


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
	label.global_position = to_global(start) - label.get_minimum_size() * Vector2(0.5, 1.0)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 32.0, 0.5)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.2)
	tween.tween_callback(label.queue_free)


func _advance_stage() -> void:
	_stage_index += 1
	_load_stage(data.next_stage)
