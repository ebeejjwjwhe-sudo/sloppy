extends CanvasLayer

var _upgrades := Button.new()
var _storage := ProgressBar.new()
var _amount := Label.new()
var _warning := Label.new()


func _ready() -> void:
	_upgrades.text = "UPGRADES [TAB]"
	_upgrades.position = Vector2(482, 12)
	_upgrades.size = Vector2(146, 30)
	_upgrades.focus_mode = Control.FOCUS_NONE
	_upgrades.add_theme_font_size_override("font_size", 14)
	_upgrades.pressed.connect(_toggle_tree)
	add_child(_upgrades)
	GameManager.skill_tree_changed.connect(_on_tree_changed)
	_on_tree_changed(GameManager.is_skill_tree_open)

	_storage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_storage.show_percentage = false
	_storage.step = 0.0
	add_child(_storage)
	_storage.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_storage.size = Vector2(240, 26)
	_storage.position = Vector2((get_viewport().get_visible_rect().size.x - 240) / 2.0, 12)

	_storage.add_child(_amount)
	_amount.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_amount.add_theme_constant_override("outline_size", 4)

	_storage.add_child(_warning)
	_warning.text = "DEPOLAMA DOLU!"
	_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_warning.position = Vector2(0, 32)
	_warning.size.x = _storage.size.x
	_warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_warning.add_theme_font_size_override("font_size", 22)
	_warning.add_theme_color_override("font_color", Color.ORANGE_RED)
	_warning.add_theme_constant_override("outline_size", 6)

	GameManager.storage_changed.connect(_update_storage)
	GameManager.storage_full.connect(_warning.show)
	_update_storage(GameManager.current_bytes, GameManager.max_storage)


func _update_storage(current: float, max_cap: float) -> void:
	_storage.max_value = max_cap
	_storage.value = current
	_amount.text = "%s / %s B" % [_format_bytes(current), _format_bytes(max_cap)]
	_warning.visible = current >= max_cap
	var tint := Color("ffba42") if _warning.visible else Color("70ffe1")
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		_upgrades.add_theme_color_override(state, tint)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_TAB:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			_toggle_tree()


func _toggle_tree() -> void:
	GameManager.is_skill_tree_open = not GameManager.is_skill_tree_open


func _on_tree_changed(open: bool) -> void:
	_storage.visible = not open


func _format_bytes(value: float) -> String:
	return String.num(value).trim_suffix(".0")
