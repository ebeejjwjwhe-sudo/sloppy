extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const GREEN := RetroUI.ACCENT_GREEN
const RED := RetroUI.ACCENT_RED
const AMBER := RetroUI.ACCENT_AMBER

var _strip := Panel.new()
var _clock := Panel.new()
var _finish_full := false
var _shown_second := -1

var _rage := ProgressBar.new()
var _vignette := Node2D.new()
var _rage_banner := Label.new()
var _rage_flash: Tween
var _xp := ProgressBar.new()
var _jp := Label.new()
var _level := Label.new()
var _glow: Tween

var _shield := ProgressBar.new()
var _shield_text := Label.new()
var _flash := ColorRect.new()
var _flash_tween: Tween
var _hp := ProgressBar.new()
var _hp_text := Label.new()
var _hp_fill := RetroUI.fill_style(GREEN)
var _rage_fill: StyleBoxFlat
var _boss_fill: StyleBoxFlat
var _boss_progress := ProgressBar.new()
var _boss_text := Label.new()
var _warning := Panel.new()
var _banner := Label.new()
var _banner_timer := Timer.new()
var _upgrades := Button.new()
var _storage := ProgressBar.new()
var _amount := Label.new()
var _finish := Button.new()
var _bar := ProgressBar.new()
var _time := Label.new()
var _fill := RetroUI.fill_style(GREEN, false)
var _toast := Panel.new()
var _icon := TextureRect.new()
var _title: Control
var _item := Label.new()
var _detail := Label.new()
var _esc := Button.new()
var _led := ColorRect.new()
var _king := ProgressBar.new()
var _phase := Label.new()
var _intro := -1.0
var _tear := ColorRect.new()
var _frames := 0
var _caps_ready := false
var _animation: Tween
var _settings := Control.new()
var _reset := Button.new()
var _confirm := Timer.new()


var _haste := Label.new()
var _zip := Label.new()


func _label(parent: Node, label: Label, bounds: Rect2, pixels: int) -> void:
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_outline_color", RetroUI.INK_BLACK)
	label.add_theme_constant_override("outline_size", 3)
	parent.add_child(label)
	label.position = bounds.position
	label.size = bounds.size


# Metin yalnızca gerçekten değiştiğinde zıplar.
func _write(label: Label, caption: String, peak := 1.15) -> void:
	if label.text == caption:
		return
	label.text = caption
	RetroUI.pop_label(label, peak)


func _meter(bar: ProgressBar, bounds: Rect2, tint: Color, shadow := false, outlined := true) -> void:
	bar.show_percentage = false
	bar.step = 0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	RetroUI.apply_meter(bar, tint, shadow, outlined)
	add_child(bar)
	bar.position = bounds.position
	bar.size = bounds.size


func _ready() -> void:
	_zip.position = Vector2(454, 45)
	_zip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zip.modulate = AMBER
	_zip.add_theme_font_size_override("font_size", 11)
	_zip.add_theme_constant_override("outline_size", 3)
	_zip.hide()
	add_child(_zip)
	_haste.position = Vector2(454, 61)
	_haste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_haste.modulate = GREEN
	_haste.add_theme_font_size_override("font_size", 11)
	_haste.add_theme_constant_override("outline_size", 3)
	_haste.text = "HASTE +%30"
	_haste.hide()
	add_child(_haste)
	for control: Button in [_upgrades, _finish]:
		RetroUI.apply_button(control)
	RetroUI.apply_button(_reset, Color.TRANSPARENT, true)
	_upgrades.position = Vector2(505, 23)
	_upgrades.focus_mode = Control.FOCUS_NONE
	_upgrades.add_theme_font_size_override("font_size", 11)
	_upgrades.size = Vector2(118, 24)
	_upgrades.pressed.connect(_toggle_tree)
	add_child(_upgrades)
	_upgrades.text = "UPGRADES [TAB]"
	GameManager.upgrades_changed.connect(_sync_run)
	GameManager.slopdex_discovered.connect(_notify_drop)
	GameManager.skill_tree_changed.connect(_on_panel_changed)
	GameManager.slopdex_panel_changed.connect(_on_panel_changed)

	_build_toast()
	RetroUI.apply_panel(_strip, RetroUI.make_strip_style())
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strip.position = Vector2(4, 3)
	_strip.size = Vector2(150, 36)
	add_child(_strip)
	_meter(_storage, Rect2(7,6,144,13), GREEN.darkened(0.62))
	_label(_storage, _amount, Rect2(10,0,130,13), 9)
	_led.position = Vector2(4,4)
	_led.size = Vector2(4,4)
	_led.color = GREEN
	_led.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_storage.add_child(_led)
	_build_timer()
	_build_meters()
	_build_xp()
	_build_rage()
	GameManager.storage_changed.connect(_update_storage)
	GameManager.run_started.connect(_sync_run)
	GameManager.run_ended.connect(_on_end)
	GameManager.progress_restored.connect(_sync_run)
	GameManager.run_timer_changed.connect(_update_timer)
	_update_storage(GameManager.current_bytes, GameManager.max_storage)
	_build_settings()
	_on_panel_changed(GameManager.is_any_panel_open())


func _build_rage() -> void:
	_meter(_rage, Rect2(7,39,144,4), AMBER, false, false)
	_rage_fill = _rage.get_theme_stylebox("fill")
	add_child(_vignette)
	_vignette.draw.connect(_draw_heat)
	_label(self, _rage_banner, Rect2(5,49,146,12), 9)
	_rage_banner.hide()
	GameManager.rage_changed.connect(_update_rage)
	GameManager.rage_triggered.connect(_announce_rage)
	_update_rage(GameManager.rage_current, GameManager.rage_max, GameManager.is_rage_active, GameManager.rage_time_left)


func _draw_heat() -> void:
	for i in 22:
		_vignette.draw_rect(Rect2(i, i, 640 - i * 2, 360 - i * 2), Color(1, 0.21, 0.04, 0.65 * pow(1 - i / 22.0, 2)), false, 1)
	for y in range(0, 360, 3):
		for x in [0, 608]:
			_vignette.draw_line(Vector2(x, y), Vector2(x + 32, y), Color("ff441022"))


func _announce_rage() -> void:
	if GameManager.is_rage_active:
		_rage_banner.text = "CAPS LOCK ACIK!"
	if _rage_flash != null:
		_rage_flash.kill()
	_rage_banner.show()
	_rage_banner.modulate = Color(2, 1.6, 1.2)
	_rage_flash = create_tween()
	_rage_flash.tween_property(_rage_banner, "modulate", AMBER, 0.35)
	_rage_flash.tween_property(_rage_banner, "modulate:a", 0.0, 0.45).set_delay(0.55)
	_rage_flash.tween_callback(_rage_banner.hide)


func _update_rage(current: float, limit: float, active: bool, left: float) -> void:
	_rage.visible = GameManager.rage_unlocked and not GameManager.is_any_panel_open()
	_vignette.visible = active
	_rage.max_value = GameManager.rage_duration if active else limit
	_rage.value = left if active else current
	_rage_fill.bg_color = RED if active else AMBER
	_fit_strip()
	var ready_now := current >= limit and not active and _rage.visible
	if ready_now and not _caps_ready:
		_rage_banner.text = "CAPS HAZIR"
		_announce_rage()
	_caps_ready = ready_now


func _build_xp() -> void:
	_meter(_xp, Rect2(7,31,74,4), AMBER, false, false)
	_label(_xp, _jp, Rect2(76,-4,68,12), 8)
	_jp.modulate = AMBER
	_label(self, _level, Rect2(210,41,220,14), 10)
	_level.hide()
	GameManager.xp_changed.connect(_sync_xp)
	GameManager.level_up.connect(_celebrate)
	GameManager.progress_restored.connect(_level.hide)
	_sync_xp()


func _sync_xp() -> void:
	_xp.max_value = GameManager.xp_to_next_level
	_xp.value = GameManager.current_xp
	_write(_jp, "LV %d • JP:%d" % [GameManager.player_level, GameManager.available_jp])


func _celebrate(_new_level: int) -> void:
	if _glow != null:
		_glow.kill()
	_level.text = "SEVIYE ATLADIN! +1 JUMPER PUANI (JP)"
	_level.show()
	_level.modulate = Color(2, 1.8, 1.4)
	_glow = create_tween()
	_glow.tween_property(_level, "modulate", Color.WHITE, 0.4)
	_glow.tween_property(_level, "modulate:a", 0.0, 0.4).set_delay(1.0)
	_glow.tween_callback(_level.hide)


func _build_meters() -> void:
	_meter(_hp, Rect2(7,20,144,9), GREEN)
	_meter(_shield, Rect2(80,20,71,9), RetroUI.SHIELD_BLUE)
	_hp.add_theme_stylebox_override("fill", _hp_fill)
	for bar: ProgressBar in [_hp, _shield]:
		var label := _hp_text if bar == _hp else _shield_text
		_label(bar, label, Rect2(0,-1,bar.size.x,11), 7)
		label.anchor_right = 1.0
		label.offset_right = 0
	_flash.color = RED
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.size = Vector2(640, 360)
	_flash.modulate.a = 0.0
	add_child(_flash)
	SettingsManager.changed.connect(func(key: StringName, value: Variant) -> void:
		if key == &"flash" and not value:
			if _flash_tween != null:
				_flash_tween.kill()
			_flash.modulate.a = 0.0
	)
	GameManager.screen_bitten.connect(_flash_damage)
	var frame := RetroUI.fill_style(Color.TRANSPARENT)
	frame.set_border_width_all(3)
	frame.border_color = RED
	RetroUI.apply_panel(_warning, frame)
	_warning.size = Vector2(640, 360)
	_warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_warning)
	_build_king_bar()
	GameManager.boss_banner.connect(_announce)
	GameManager.boss_vitals.connect(_vitals)
	_banner.add_theme_font_size_override("font_size", 10)
	RetroUI.apply_panel(_banner, RetroUI.make_window_style(true))
	_banner.add_theme_color_override("font_color", AMBER)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_banner)
	GameManager.admin_panel_changed.connect(_layout_boss)
	GameManager.admin_panel_changed.connect(_sync_toast.unbind(1))
	_layout_boss(GameManager.is_admin_open)
	_banner.hide()
	add_child(_banner_timer)
	_banner_timer.one_shot = true
	_banner_timer.timeout.connect(_banner.hide)
	GameManager.hp_changed.connect(_update_hp)
	GameManager.boss_timer_changed.connect(_update_boss)
	GameManager.boss_ready.connect(_interrupt)
	GameManager.boss_landed.connect(_landed)
	GameManager.overtime_changed.connect(_overtime)
	_overtime(false)


func _flash_damage() -> void:
	if not SettingsManager.get_value(&"flash"):
		return
	if _flash_tween != null:
		_flash_tween.kill()
	_flash.modulate.a = 0.24
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "modulate:a", 0.0, 0.17)


func _update_hp(hp: float, maximum: float, shield: float, limit: float) -> void:
	_hp.max_value = maximum
	_hp.value = hp
	_hp_fill.bg_color = GREEN if hp > maximum * 0.3 else RED
	_write(_hp_text, "HP %d/%d" % [ceili(hp), roundi(maximum)])
	_hp.size.x = 71 if limit > 0 else 144
	_shield.max_value = limit
	_shield.value = shield
	_write(_shield_text, "SHD %d/%d" % [ceili(shield), roundi(limit)])


func _update_boss(remaining: float, total: float) -> void:
	var percent := clampf(100.0 * (1.0 - remaining / total), 0.0, 100.0)
	_boss_progress.value = percent
	_boss_fill.bg_color = RED if percent >= 80.0 else AMBER
	var caption := "BOSS %%%d" % floori(percent + 0.000001)
	if _boss_text.text != caption:
		_boss_text.text = caption


func _layout_boss(admin_open: bool) -> void:
	_banner.position = Vector2(65 if admin_open else 195, 51)
	_banner.size = Vector2(250, 18)


func _build_king_bar() -> void:
	_meter(_king, Rect2(200,4,240,15), RED, true)
	for i in range(1, 20):
		var tick := ColorRect.new()
		tick.color = Color(RetroUI.INK_BLACK, 0.7)
		tick.size = Vector2(1,13)
		tick.position = Vector2(i * 12,1)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_king.add_child(tick)
	var title := Label.new()
	_label(_king, title, Rect2(0,0,240,15), 9)
	title.text = BossCockroach.TITLE
	_label(_king, _phase, Rect2(0,18,240,12), 8)
	_king.pivot_offset = Vector2(120,0)
	_king.hide()
	_tear.size = Vector2(640,360)
	_tear.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
void fragment(){
	float shift = step(abs(UV.y - 0.42), 0.008) - step(abs(UV.y - 0.61), 0.015);
	COLOR = texture(screen_tex, SCREEN_UV + vec2(shift * 0.026, 0.0));
	COLOR.rgb += abs(shift) * vec3(0.24,0.04,0.12);
}"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	_tear.material = mat
	_tear.hide()
	add_child(_tear)


func _interrupt() -> void:
	_intro = 0
	_frames = 2 if SettingsManager.get_value(&"flash") else 0
	_boss_text.text = "SYSTEM_INTERRUPT"
	_boss_text.modulate = AMBER
	_sync_run()


func _landed() -> void:
	_intro = -1
	_sync_run()
	_king.scale.x = 0.52
	create_tween().tween_property(_king, "scale:x", 1.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _vitals(ratio: float, phase: String, _balance: float) -> void:
	_king.value = ratio * 100
	_phase.text = "%s  %d%%" % [phase, ceili(ratio * 100)]


func _announce(_title: String, quote: String) -> void:
	_banner.text = quote
	_banner.show()
	_banner_timer.start(2.0)


func _overtime(active: bool) -> void:
	_warning.visible = active
	_sync_run()
	if active:
		_write(_time, "OVERTIME!")
		_time.self_modulate = RED.lightened(0.2)


func _process(delta: float) -> void:
	_led.visible = Time.get_ticks_msec() % 1000 < 600
	_finish.modulate = Color.WHITE * (1.15 + 0.15 * sin(Time.get_ticks_msec() * 0.008)) if _finish_full else Color.WHITE
	_finish.modulate.a = 1.0
	_tear.visible = _frames > 0
	_frames = maxi(0, _frames - 1)
	if _intro >= 0 and GameManager.is_gameplay_active():
		_intro += delta
		_boss_text.modulate.a = 0.15 if _intro < 0.5 and int(_intro * 8) % 2 and SettingsManager.get_value(&"flash") else 1.0
	_haste.visible = GameManager.daemon_haste_time_left > 0.0
	_zip.visible = GameManager.zip_buff_time_left > 0.0
	if _zip.visible:
		_zip.text = "ZIP +%%25  %.1f sn" % GameManager.zip_buff_time_left
	if not _warning.visible:
		return
	var wave := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.009)
	_warning.modulate.a = 0.25 + wave * 0.72
	_time.self_modulate.a = 0.5 + wave * 0.5


func _build_timer() -> void:
	RetroUI.apply_panel(_clock, RetroUI.make_strip_style())
	_clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clock)
	_label(_clock, _time, Rect2(0,1,148,13), 10)
	_meter(_boss_progress, Rect2(246,25,148,12), AMBER, true)
	_boss_fill = _boss_progress.get_theme_stylebox("fill")
	_label(_boss_progress, _boss_text, Rect2(0,0,148,12), 8)
	_update_boss(GameManager.boss_timer_remaining, GameManager.BOSS_TIMER_DURATION)
	_meter(_bar, Rect2(0,0,122,3), GREEN, false, false)
	_bar.reparent(_clock, false)
	_bar.add_theme_stylebox_override("fill", _fill)
	_layout_clock(false)
	RetroUI.apply_button(_esc)
	_esc.text = "[ESC]"
	_esc.pressed.connect(GameManager.pause_requested.emit)
	for button: Button in [_finish, _esc]:
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 9)
		add_child(button)
		button.position = Vector2(533 if button == _finish else 596, 4)
		button.size = Vector2(60 if button == _finish else 39, 17)
	_finish.pressed.connect(_end_manual)


# Boss savaşında sayaç sağ üstte küçülür, süre ve Overtime görünür kalır.
func _layout_clock(fighting: bool) -> void:
	_clock.position = Vector2(446, 4) if fighting else Vector2(246, 3)
	_clock.size = Vector2(80 if fighting else 148, 19)
	_time.add_theme_font_size_override("font_size", 8 if fighting else 10)
	_time.size = Vector2(_clock.size.x, 13)
	_time.position = Vector2(0, 1)
	_bar.position = Vector2(6, 14)
	_bar.size = Vector2(_clock.size.x - 12, 3)


func _fit_strip() -> void:
	var last := _rage if _rage.visible else _xp
	_strip.size.y = last.position.y + last.size.y + 3 - _strip.position.y


func _update_timer(left: float, maximum: float) -> void:
	var urgent := left <= 3.0
	var tint := RED.lightened(0.2) if urgent else GREEN
	_fill.bg_color = tint
	_time.self_modulate = tint
	_time.text = "BAGLANTI  %.1fs" % maxf(0.1, left)
	if ceili(left) != _shown_second:
		_shown_second = ceili(left)
		RetroUI.pop_label(_time, 1.15)
	_bar.max_value = maximum
	_bar.value = left


func _sync_run() -> void:
	var active := GameManager.is_gameplay_active()
	if not GameManager.boss_active:
		_intro = -1
		_frames = 0
		_tear.hide()
		_time.modulate = Color.WHITE
		_boss_text.modulate = Color.WHITE
		_update_boss(GameManager.boss_timer_remaining, GameManager.BOSS_TIMER_DURATION)
	var fighting := GameManager.boss_active and _intro < 0
	_boss_progress.visible = active and not fighting
	_king.visible = active and fighting
	_clock.visible = active
	_bar.visible = active and not GameManager.is_overtime
	_layout_clock(fighting)
	_level.position.y = 74 if fighting else 41
	_esc.visible = active
	_update_storage(GameManager.current_bytes, GameManager.max_storage)
	_hp.visible = active
	_xp.position.y = 32 if active else 23
	_rage.visible = GameManager.rage_unlocked and not GameManager.is_any_panel_open()
	_rage.position.y = _xp.position.y + 7
	_strip.visible = not GameManager.is_any_panel_open()
	_fit_strip()
	_shield.visible = active and GameManager.max_shield > 0.0
	if not active:
		_banner.hide()
		_banner_timer.stop()
	var navigation := GameManager.run_state == GameManager.RunState.HUB and GameManager.is_any_panel_open() and not GameManager.is_skill_tree_open
	_upgrades.visible = navigation and not GameManager.is_skill_tree_open


func _on_end(_summary: Dictionary) -> void:
	_clear_feedback()
	_sync_run()


func _end_manual() -> void:
	GameManager.end_run("manual" if GameManager.can_collect_bytes() else "storage_full")


func _build_settings() -> void:
	add_child(_settings)
	_settings.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_settings.position = Vector2(544,332)
	_settings.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_settings.add_child(_reset)
	_reset.focus_mode = Control.FOCUS_NONE
	_reset.custom_minimum_size = Vector2(90, 22)
	_reset.add_theme_font_size_override("font_size", 11)
	add_child(_confirm)
	_confirm.one_shot = true
	_confirm.ignore_time_scale = true
	_confirm.timeout.connect(_cancel_reset)
	_reset.pressed.connect(_request_reset)
	_cancel_reset()
	GameManager.progress_restored.connect(_clear_feedback)


func _request_reset() -> void:
	if not _confirm.is_stopped():
		GameManager.reset_save()
		return
	_reset.text = "EMIN MISIN?"
	RetroUI.apply_button(_reset, RED)
	_confirm.start(3.0)


func _cancel_reset() -> void:
	_confirm.stop()
	_reset.text = "SIFIRLA"
	RetroUI.apply_button(_reset, Color.TRANSPARENT, true)


func _clear_feedback() -> void:
	_cancel_reset()
	if _animation != null:
		_animation.kill()
	_toast.hide()


func _update_storage(current: float, max_cap: float) -> void:
	_storage.max_value = max_cap
	_storage.value = 0.0 if GameManager.debug_infinite_storage else current
	var amount := GameManager.format_bytes(current)
	var capacity := GameManager.storage_limit_text()
	if amount.get_slice(" ", 1) == capacity.get_slice(" ", 1):
		amount = amount.get_slice(" ", 0)
	_write(_amount, "%s / %s" % [amount, capacity])
	var full := not GameManager.can_collect_bytes()
	_finish.text = "BITIR [E]"
	_finish.visible = GameManager.is_gameplay_active() and (full or GameManager.boss_active or GameManager.is_overtime)
	if full != _finish_full:
		_finish_full = full
		RetroUI.apply_button(_finish, AMBER if full else Color.TRANSPARENT)


func _input(event: InputEvent) -> void:
	if GameManager.is_gameplay_active() and not GameManager.is_admin_open:
		var space: bool = event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.echo
		var right: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed
		if (space or right) and GameManager.activate_rage():
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.keycode == KEY_E and event.pressed and not event.echo:
		if GameManager.is_gameplay_active():
			get_viewport().set_input_as_handled()
			_end_manual()
		return
	if event is InputEventKey and event.keycode in [KEY_TAB, KEY_I]:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			if event.keycode == KEY_TAB:
				_toggle_tree()
			else:
				GameManager.is_slopdex_open = not GameManager.is_slopdex_open


func _toggle_tree() -> void:
	GameManager.is_skill_tree_open = not GameManager.is_skill_tree_open


func _on_panel_changed(open: bool) -> void:
	_sync_run()
	_settings.visible = not open
	if open:
		_cancel_reset()
	_storage.visible = not open
	_xp.visible = not open
	if open:
		_level.hide()
	_sync_toast()


func _sync_toast() -> void:
	if _animation == null or not _animation.is_valid():
		return
	var blocked := GameManager.is_any_panel_open() or GameManager.is_admin_open
	_toast.visible = not blocked
	if blocked:
		_animation.pause()
	else:
		_animation.play()


func _build_toast() -> void:
	_toast.size = Vector2(154,46)
	_toast.position = Vector2(480,360)
	_toast.mouse_filter = Control.MOUSE_FILTER_STOP
	_toast.gui_input.connect(_dismiss)
	_toast.hide()
	add_child(_toast)
	_title = RetroUI.dress_window(_toast, "[!] SLOPDEX.EXE", true, RED)
	_title.offset_bottom = 14
	RetroUI.close_button(_title).pressed.connect(_drop_toast)
	var screen := Panel.new()
	RetroUI.apply_panel(screen, RetroUI.make_inset_style())
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.position = Vector2(5,16)
	screen.size = Vector2(28,26)
	_toast.add_child(screen)
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.position = Vector2(9,19)
	_icon.size = Vector2(20,20)
	_toast.add_child(_icon)
	_label(_toast, _item, Rect2(37,16,113,13), 9)
	_label(_toast, _detail, Rect2(37,29,113,12), 8)
	for label: Label in [_item, _detail]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.clip_text = true
		label.add_theme_constant_override("outline_size", 0)
		label.add_theme_color_override("font_color", RetroUI.TEXT_DARK)


func _dismiss(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_toast.accept_event()
		_drop_toast()


func _drop_toast() -> void:
	_animation.kill()
	_toast.hide()


func _notify_drop(entry: SlopdexEntryData, is_new: bool) -> void:
	if _animation != null:
		_animation.kill()
	if not _toast.visible:
		_toast.position.y = 360
	var tint := GREEN
	match entry.rarity_tier:
		"Epic", "Legendary":
			tint = AMBER
		"Mythic":
			tint = RED
	RetroUI.tint_title_bar(_title, tint)
	_icon.texture = Art.texture(entry.icon_path)
	_item.text = entry.entry_name
	_detail.text = "+1 YENI KAYIT" if is_new else "[%s] x%d" % [entry.rarity_tier.to_upper(), GameManager.discovered_slopdex[entry.id]]
	_toast.show()
	_animation = create_tween()
	_animation.tween_property(_toast, "position:y", 282.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_animation.tween_interval(2.8)
	_animation.tween_property(_toast, "position:y", 360.0, 0.2)
	_animation.tween_callback(_toast.hide)
	_sync_toast()
