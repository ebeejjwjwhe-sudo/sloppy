extends Area2D

const RESPAWN_DELAY := 0.6

@export var data: SlopObjectData

var _first_stage: SlopObjectData
var _hp: float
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
	_first_stage = data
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
			_hit()
			get_viewport().set_input_as_handled()


func _contains_point(point: Vector2) -> bool:
	return is_visible_in_tree() and Rect2(-_shape.size / 2.0, _shape.size).has_point(point)


func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown <= 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and _contains_point(get_local_mouse_position()):
		_hit()


func _hit() -> void:
	if GameManager.is_skill_tree_open or _hp <= 0.0:
		return
	_cooldown = GameManager.hold_attack_interval
	_show_popup("-" + String.num(minf(_hp, GameManager.click_damage)).trim_suffix(".0"))
	_hp = maxf(0.0, _hp - GameManager.click_damage)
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
		var reward := data.byte_reward
		if randf() < GameManager.double_drop_chance:
			reward *= 2.0
			_show_popup("DEEPFAKE x2!", Color.GOLD, -20.0)
		ByteDrop.scatter(get_parent(), global_position, reward)
		_hit_tween.tween_callback(_advance_stage)


func _show_popup(message: String, color := Color.WHITE, offset_y := 0.0) -> void:
	var label := Label.new()
	label.text = message
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 14)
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
	if data.next_stage != null:
		_load_stage(data.next_stage)
		return
	hide()
	await get_tree().create_timer(RESPAWN_DELAY).timeout
	_load_stage(_first_stage)
