extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")

const GREEN := Color("66f5ac")
const CYAN := Color("86e5ff")

var _panel := Panel.new()
var _heading := Label.new()
var _details := Label.new()
var _stats := Label.new()
var _connect := Button.new()


func _ready() -> void:
	_panel.position = Vector2(109, 69)
	_panel.size = Vector2(422, 222)
	var frame := PixelUI.frame(Color("10192a"), Color("3e6074"))
	frame.shadow_size = 12
	frame.shadow_color = Color("00000070")
	_panel.add_theme_stylebox_override("panel", frame)
	add_child(_panel)
	_label(_heading, 13, 21, GREEN)
	_label(_details, 49, 16, Color.WHITE)
	_label(_stats, 79, 14, CYAN)
	_button(_connect, Rect2(18, 119, 386, 44), GameManager.start_run, true)
	var names := ["UPGRADES [TAB]", "SLOPDEX [I]", "DONANIM [M]"]
	var actions := [_open_tree, _open_dex, _open_map]
	for i in names.size():
		var button := Button.new()
		_button(button, Rect2(18 + i * 130, 174, 126, 32), actions[i])
		button.text = names[i]

	GameManager.run_started.connect(hide)
	GameManager.run_ended.connect(_show_result)
	GameManager.progress_restored.connect(_reset)
	GameManager.skill_tree_changed.connect(_sync.unbind(1))
	GameManager.slopdex_panel_changed.connect(_sync.unbind(1))
	GameManager.hardware_map_changed.connect(_sync.unbind(1))
	GameManager.world_changed.connect(_sync.unbind(1))
	GameManager.upgrades_changed.connect(_sync)
	_reset()


func _label(label: Label, y: float, font_size: int, tint: Color) -> void:
	label.position = Vector2(8, y)
	label.size = Vector2(406, 30)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.modulate = tint
	_panel.add_child(label)


func _button(button: Button, rect: Rect2, action: Callable, primary := false) -> void:
	button.position = rect.position
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 17 if primary else 12)
	PixelUI.button(button, GREEN if primary else Color("527294"), Color("10372f") if primary else Color("19283e"))
	button.add_theme_color_override("font_color", GREEN if primary else Color("e0efff"))
	button.size = rect.size
	button.pressed.connect(action)
	_panel.add_child(button)


func _reset() -> void:
	_heading.text = "BAGLANTI HAZIR"
	_heading.modulate = GREEN
	_stats.text = "Objeleri kir, imlecinle Byte topla!"
	_connect.text = "BAGLAN [SPACE]"
	_sync()


func _show_result(summary: Dictionary) -> void:
	_heading.text = "DEPO DOLDU — CIKIS YAPILDI" if summary.reason == "storage_full" else "BAGLANTI KOPTU!"
	_heading.modulate = Color("ffac83")
	_stats.text = "+%s     |     %d obje kirildi     |     %d Slopdex" % [
		GameManager.format_bytes(summary.bytes), summary.objects, summary.slopdex
	]
	_connect.text = "TEKRAR BAGLAN [SPACE]"
	_sync()


func _sync() -> void:
	visible = GameManager.run_state == GameManager.RunState.HUB and not GameManager.is_any_panel_open()
	var world: WorldData = GameManager.current_world
	_details.text = "W%d: %s    /    %d sn" % [world.world_index, world.world_name, GameManager.max_run_duration]


func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		GameManager.start_run()


func _open_tree() -> void:
	GameManager.is_skill_tree_open = true


func _open_dex() -> void:
	GameManager.is_slopdex_open = true


func _open_map() -> void:
	GameManager.is_hardware_map_open = true
