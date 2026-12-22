extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")
const RED := Color("ff6b6b")
const GREEN := Color("70ffe1")

var _panel := Panel.new()
var _free: Button
var _reveal: Button
var _storage: Button
var _freeze: Button
var _reset: Button
var _confirm := Timer.new()


func _ready() -> void:
	hide()
	if not OS.is_debug_build():
		set_process_input(false)
		return
	_panel.position = Vector2(378, 1)
	_panel.size = Vector2(254, 358)
	var frame := PixelUI.frame(Color("0c1323"), RED)
	frame.set_corner_radius_all(0)
	_panel.add_theme_stylebox_override("panel", frame)
	add_child(_panel)
	_label("ADMIN / TEST PANEL [F1]", 6, RED)
	_button("+100 XP", 10, 24, 66, GameManager.add_xp.bind(100.0))
	_button("+5 JP", 80, 24, 46, GameManager.debug_add_jp)
	_button("Altin Orb Dogur", 130, 24, 114, GameManager.debug_golden_requested.emit)
	_button("+100 B", 10, 49, 50, GameManager.add_bytes.bind(100.0))
	_button("+1 KB", 64, 49, 46, GameManager.add_bytes.bind(1024.0))
	_button("+10 KB", 114, 49, 50, GameManager.add_bytes.bind(10240.0))
	_button("Depo Doldur", 168, 49, 76, _fill)
	_free = _button("", 10, 82, 234, _toggle_free)
	_reveal = _button("", 10, 106, 234, _toggle_reveal)
	_storage = _button("", 10, 131, 234, _toggle_storage)
	_freeze = _button("", 10, 154, 234, _toggle_freeze)
	_button("Raid Sniper Cagir", 10, 178, 112, _sniper)
	_button("Rage Fullle", 126, 178, 118, GameManager.add_rage.bind(100.0))
	_button("+25% Boss Bar", 10, 201, 112, GameManager.add_boss_progress.bind(25.0))
	_button("Overtime Baslat", 10, 255, 112, GameManager.debug_start_overtime)
	_button("Can Fullle", 126, 255, 118, _heal)
	_button("Tum Eldivenleri Ac", 126, 201, 118, GameManager.debug_unlock_gloves)
	_button("Rastgele Slopdex", 10, 228, 112, GameManager.debug_discover)
	_button("Turu Bitir (HUB)", 126, 228, 118, GameManager.end_run.bind("manual"))
	_button("4 Bocek Cagir", 10, 282, 112, _roaches.bind(true))
	_button("Bocek Temizle", 126, 282, 118, _roaches.bind(false))
	_button("Boss Baslat", 10, 308, 112, _start_boss)
	_button("Boss -%35 HP", 126, 308, 118, _damage_boss)
	_button("+1 Kasa Anahtari", 10, 332, 112, _token)
	_reset = _button("Save Sifirla", 126, 332, 118, _request_reset)
	GameManager.boss_victory.connect(_hide_admin.unbind(1))
	_reset.add_theme_color_override("font_color", RED)
	add_child(_confirm)
	_confirm.one_shot = true
	_confirm.timeout.connect(_cancel_reset)
	GameManager.progress_restored.connect(_refresh)
	_refresh()


func _label(caption: String, y: int, tint: Color) -> void:
	var label := Label.new()
	label.text = caption
	label.position = Vector2(10, y)
	label.add_theme_font_size_override("font_size", 13 if y == 6 else 10)
	label.modulate = tint
	_panel.add_child(label)


func _button(caption: String, x: int, y: int, width: int, action: Callable) -> Button:
	var button := Button.new()
	PixelUI.button(button)
	button.add_theme_font_size_override("font_size", 11)
	button.text = caption
	button.position = Vector2(x, y)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	_panel.add_child(button)
	button.size = Vector2(width, 23)
	return button


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_F1 and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		visible = not visible
		GameManager.is_admin_open = visible
		_cancel_reset()
		if visible:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_refresh()


func _exit_tree() -> void:
	if GameManager.is_admin_open:
		GameManager.is_admin_open = false


func _hide_admin() -> void:
	hide()
	GameManager.is_admin_open = false


func _start_boss() -> void:
	GameManager.start_run()
	GameManager.start_boss_fight()
	_hide_admin()


func _damage_boss() -> void:
	var king := get_tree().get_first_node_in_group(&"boss") as BossCockroach
	if king != null:
		king.take_damage(BossCockroach.BOSS_HP * 0.35, true, false, false, true)


func _token() -> void:
	GameManager.boss_tokens += 1
	GameManager.save_game()


func _sniper() -> void:
	var spawner := get_tree().get_first_node_in_group(CockroachSpawner.GROUP) as CockroachSpawner
	if spawner != null:
		spawner.request_sniper()


func _roaches(spawn: bool) -> void:
	var spawner := get_tree().get_first_node_in_group(CockroachSpawner.GROUP) as CockroachSpawner
	if spawner != null:
		if spawn:
			spawner.debug_spawn()
		else:
			spawner.clear_roaches()


func _heal() -> void:
	GameManager.heal_player(GameManager.max_hp)


func _fill() -> void:
	GameManager.add_bytes(GameManager.max_storage - GameManager.current_bytes)


func _toggle_free() -> void:
	GameManager.debug_free_upgrades = not GameManager.debug_free_upgrades
	GameManager.upgrades_changed.emit()
	_refresh()


func _toggle_reveal() -> void:
	GameManager.debug_reveal_all_upgrades = not GameManager.debug_reveal_all_upgrades
	GameManager.upgrades_changed.emit()
	_refresh()


func _toggle_storage() -> void:
	GameManager.debug_infinite_storage = not GameManager.debug_infinite_storage
	if not GameManager.debug_infinite_storage:
		GameManager.current_bytes = minf(GameManager.current_bytes, GameManager.max_storage)
		GameManager.save_game()
	GameManager.storage_changed.emit(GameManager.current_bytes, GameManager.max_storage)
	_refresh()


func _toggle_freeze() -> void:
	GameManager.debug_freeze_timer = not GameManager.debug_freeze_timer
	_refresh()


func _refresh() -> void:
	_state(_free, "Ucretsiz Upgrade", GameManager.debug_free_upgrades)
	_state(_reveal, "Tum Agaci Goster", GameManager.debug_reveal_all_upgrades)
	_state(_storage, "Sinirsiz Depo", GameManager.debug_infinite_storage)
	_state(_freeze, "Sureyi Dondur", GameManager.debug_freeze_timer)


func _state(button: Button, caption: String, enabled: bool) -> void:
	button.text = caption + (": ON" if enabled else ": OFF")
	button.add_theme_color_override("font_color", GREEN if enabled else Color("c0c9db"))


func _request_reset() -> void:
	if _confirm.is_stopped():
		_reset.text = "Onayla?"
		_confirm.start(3.0)
	else:
		_cancel_reset()
		GameManager.reset_save()


func _cancel_reset() -> void:
	_confirm.stop()
	_reset.text = "Save Sifirla"
