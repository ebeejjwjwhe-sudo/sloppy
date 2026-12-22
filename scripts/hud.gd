extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")

var _hardware := Button.new()
var _world := Label.new()
var _upgrades := Button.new()
var _storage := ProgressBar.new()
var _amount := Label.new()
var _finish := Button.new()
var _bar := ProgressBar.new()
var _time := Label.new()
var _fill := StyleBoxFlat.new()
var _dex := Button.new()
var _toast := Label.new()
var _animation: Tween
var _pending: Array[Callable] = []
var _settings := HBoxContainer.new()
var _sound := Button.new()
var _reset := Button.new()
var _confirm := Timer.new()


func _ready() -> void:
	for control: Button in [_hardware, _upgrades, _dex, _finish, _sound, _reset]:
		PixelUI.button(control)
	PixelUI.meter(_storage, Color("158778"))
	_world.position = Vector2(12, 2)
	_world.add_theme_font_size_override("font_size", 12)
	_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world)
	_hardware.position = Vector2(248, 12)
	_hardware.focus_mode = Control.FOCUS_NONE
	_hardware.add_theme_font_size_override("font_size", 13)
	_hardware.size = Vector2(108, 32)
	_hardware.pressed.connect(_toggle_map)
	add_child(_hardware)
	_hardware.text = "DONANIM [M]"
	GameManager.hardware_map_changed.connect(_on_panel_changed)
	GameManager.world_changed.connect(_show_world)
	_show_world(GameManager.current_world)
	_upgrades.position = Vector2(504, 12)
	_upgrades.focus_mode = Control.FOCUS_NONE
	_upgrades.add_theme_font_size_override("font_size", 13)
	_upgrades.size = Vector2(126, 32)
	_upgrades.pressed.connect(_toggle_tree)
	add_child(_upgrades)
	_upgrades.text = "UPGRADES [TAB]"
	_dex.position = Vector2(362, 12)
	_dex.focus_mode = Control.FOCUS_NONE
	_dex.add_theme_font_size_override("font_size", 13)
	_dex.size = Vector2(136, 32)
	_dex.add_theme_color_override("font_color", Color("ffd374"))
	_dex.pressed.connect(_toggle_dex)
	add_child(_dex)
	GameManager.slopdex_changed.connect(_update_count)
	GameManager.upgrades_changed.connect(_sync_run)
	GameManager.upgrades_changed.connect(_update_count)
	GameManager.slopdex_discovered.connect(_notify_drop)
	GameManager.skill_tree_changed.connect(_on_panel_changed)
	GameManager.slopdex_panel_changed.connect(_on_panel_changed)
	_update_count()

	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 15)
	_toast.position = Vector2(94, 282)
	_toast.size = Vector2(452, 36)
	_toast.hide()
	add_child(_toast)

	_storage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_storage.show_percentage = false
	_storage.step = 0.0
	add_child(_storage)
	_storage.size = Vector2(226, 24)
	_storage.position = Vector2(12, 21)

	_storage.add_child(_amount)
	_amount.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_amount.add_theme_font_size_override("font_size", 14)
	_amount.add_theme_constant_override("outline_size", 4)

	_build_timer()
	GameManager.storage_changed.connect(_update_storage)
	GameManager.run_started.connect(_sync_run)
	GameManager.run_ended.connect(_on_end)
	GameManager.progress_restored.connect(_sync_run)
	GameManager.run_timer_changed.connect(_update_timer)
	_update_storage(GameManager.current_bytes, GameManager.max_storage)
	_build_settings()
	_on_panel_changed(GameManager.is_any_panel_open())


func _build_timer() -> void:
	add_child(_time)
	_time.position = Vector2(246, 10)
	_time.size = Vector2(148, 20)
	_time.pivot_offset = _time.size * 0.5
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_time.add_theme_font_size_override("font_size", 13)
	_time.add_theme_constant_override("outline_size", 3)
	_time.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_time.add_child(_bar)
	_bar.position.y = 21
	_bar.step = 0.0
	_bar.show_percentage = false
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track := StyleBoxFlat.new()
	track.bg_color = Color("394659")
	_bar.add_theme_stylebox_override("background", track)
	_bar.add_theme_stylebox_override("fill", _fill)
	_bar.size = Vector2(148, 6)
	add_child(_finish)
	_finish.position = Vector2(207, 330)
	_finish.size = Vector2(226, 24)
	_finish.focus_mode = Control.FOCUS_NONE
	_finish.add_theme_font_size_override("font_size", 12)
	_finish.pressed.connect(_end_manual)


func _update_timer(left: float, maximum: float) -> void:
	var urgent := left <= 3.0
	var tint := Color("ff585f") if urgent else Color("70ffe1")
	_fill.bg_color = tint
	_time.self_modulate = tint
	_time.text = "BAGLANTI   %.1fs" % maxf(0.1, left)
	_bar.max_value = maximum
	_bar.value = left
	_time.scale = Vector2.ONE * (1.0 + 0.065 * absf(cos(left * PI)) if urgent else 1.0)


func _sync_run() -> void:
	_finish.visible = GameManager.is_gameplay_active()
	_time.visible = _finish.visible
	var navigation := GameManager.run_state == GameManager.RunState.HUB and GameManager.is_any_panel_open() and not GameManager.is_skill_tree_open
	_hardware.visible = navigation and GameManager.is_hardware_map_unlocked
	_upgrades.visible = navigation and not GameManager.is_skill_tree_open
	_dex.visible = navigation


func _on_end(_summary: Dictionary) -> void:
	_clear_feedback()
	_sync_run()


func _end_manual() -> void:
	GameManager.end_run("manual" if GameManager.can_collect_bytes() else "storage_full")


func _build_settings() -> void:
	add_child(_settings)
	_settings.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_settings.position = get_viewport().get_visible_rect().size - Vector2(172, 30)
	_settings.add_theme_constant_override("separation", 4)
	for button: Button in [_sound, _reset]:
		_settings.add_child(button)
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(70 if button == _sound else 90, 22)
		button.add_theme_font_size_override("font_size", 11)
		button.modulate.a = 0.72
		button.mouse_entered.connect(func() -> void: button.modulate.a = 1.0)
		button.mouse_exited.connect(func() -> void: button.modulate.a = 0.72)
	_sound.add_theme_color_override("font_color", Color("70ffe1"))
	_sound.pressed.connect(_toggle_sound)
	AudioManager.mute_changed.connect(_show_mute)
	_show_mute(AudioManager.is_muted)
	add_child(_confirm)
	_confirm.one_shot = true
	_confirm.ignore_time_scale = true
	_confirm.timeout.connect(_cancel_reset)
	_reset.pressed.connect(_request_reset)
	_cancel_reset()
	GameManager.progress_restored.connect(_clear_feedback)


func _toggle_sound() -> void:
	AudioManager.toggle_mute()
	GameManager.save_game()


func _show_mute(muted: bool) -> void:
	_sound.text = "SFX: OFF" if muted else "SFX: ON"


func _request_reset() -> void:
	if not _confirm.is_stopped():
		GameManager.reset_save()
		return
	_reset.text = "EMIN MISIN?"
	_reset.self_modulate = Color("ff5757")
	_confirm.start(3.0)


func _cancel_reset() -> void:
	_confirm.stop()
	_reset.text = "SIFIRLA"
	_reset.self_modulate = Color.WHITE


func _clear_feedback() -> void:
	_cancel_reset()
	if _animation != null:
		_animation.kill()
	_pending.clear()
	_toast.hide()


func _update_storage(current: float, max_cap: float) -> void:
	_storage.max_value = max_cap
	_storage.value = 0.0 if GameManager.debug_infinite_storage else current
	_amount.text = "%s / %s" % [GameManager.format_bytes(current), GameManager.storage_limit_text()]
	var full := not GameManager.can_collect_bytes()
	_finish.text = "DEPO DOLU!   TURU BITIR [E]" if full else "TURU BITIR [E]"
	var tint := Color("ffba42") if full else Color("70ffe1")
	_finish.add_theme_color_override("font_color", tint)
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		_upgrades.add_theme_color_override(state, tint)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_E and event.pressed and not event.echo:
		if GameManager.is_gameplay_active():
			get_viewport().set_input_as_handled()
			_end_manual()
		return
	if event is InputEventKey and event.keycode in [KEY_TAB, KEY_I, KEY_M]:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			if event.keycode == KEY_TAB:
				_toggle_tree()
			elif event.keycode == KEY_M:
				_toggle_map()
			else:
				_toggle_dex()


func _toggle_tree() -> void:
	GameManager.is_skill_tree_open = not GameManager.is_skill_tree_open


func _toggle_dex() -> void:
	GameManager.is_slopdex_open = not GameManager.is_slopdex_open


func _update_count() -> void:
	var world := GameManager.worlds[0]
	if GameManager.is_hardware_map_unlocked:
		_dex.text = "SLOPDEX (%d/%d) [I]" % [GameManager.discovered_slopdex.size(), GameManager.slopdex_entries.size()]
	else:
		_dex.text = "SLOPDEX (%d/%d) [I]" % [GameManager.get_world_discoveries(world), world.slopdex_entries.size()]


func _on_panel_changed(open: bool) -> void:
	_sync_run()
	_settings.visible = not open
	if open:
		_cancel_reset()
	_storage.visible = not open
	_world.visible = not open
	if _animation != null and _animation.is_valid():
		_toast.visible = not open
		if open:
			_animation.pause()
		else:
			_animation.play()


func _notify_drop(entry: SlopdexEntryData, is_new: bool) -> void:
	if not is_new and entry.rarity_tier == "Common":
		return
	_pending.append(_show_toast.bind(entry, is_new, GameManager.discovered_slopdex[entry.id]))
	if _pending.size() == 1:
		_pending[0].call()


func _show_toast(entry: SlopdexEntryData, is_new: bool, count: int) -> void:
	var bg := Color("0d1322").lerp(entry.rarity_color, 0.14 if is_new else 0.04)
	var style := PixelUI.frame(bg, entry.rarity_color)
	if is_new:
		style.shadow_color = Color(entry.rarity_color, 0.6)
		style.shadow_size = 7
		_toast.text = "YENI SLOP!  [%s]  %s  (1/%d)" % [entry.rarity_tier.to_upper(), entry.entry_name, entry.drop_odds]
	else:
		_toast.text = "[%s]  %s  x%d" % [entry.rarity_tier.to_upper(), entry.entry_name, count]
	_toast.add_theme_stylebox_override("normal", style)
	_toast.add_theme_color_override("font_color", entry.rarity_color)
	_toast.modulate.a = 1.0
	_toast.show()
	_animation = create_tween()
	_animation.tween_interval(2.25 if is_new else 0.9)
	_animation.tween_property(_toast, "modulate:a", 0.0, 0.25)
	_animation.finished.connect(_finish_toast)
	if GameManager.is_any_panel_open():
		_toast.hide()
		_animation.pause()


func _finish_toast() -> void:
	_toast.hide()
	_pending.pop_front()
	if not _pending.is_empty():
		_pending[0].call()


func _show_world(world: WorldData) -> void:
	_world.text = "W%d: %s" % [world.world_index, world.world_name]
	_world.modulate = world.accent_color
	_hardware.add_theme_color_override("font_color", world.accent_color)


func _toggle_map() -> void:
	GameManager.is_hardware_map_open = not GameManager.is_hardware_map_open
