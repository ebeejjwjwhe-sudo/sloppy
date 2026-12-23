extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")

var _rage := ProgressBar.new()
var _rage_text := Label.new()
var _vignette := Node2D.new()
var _rage_banner := Label.new()
var _ready_pulse: Tween
var _rage_flash: Tween
var _xp := ProgressBar.new()
var _xp_text := Label.new()
var _jp := Label.new()
var _level := Label.new()
var _glow: Tween

var _shield := ProgressBar.new()
var _shield_text := Label.new()
var _flash := ColorRect.new()
var _flash_tween: Tween
var _hp := ProgressBar.new()
var _hp_text := Label.new()
var _hp_fill := StyleBoxFlat.new()
var _boss := ProgressBar.new()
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
var _fill := StyleBoxFlat.new()
var _toast := Label.new()
var _animation: Tween
var _pending: Array[Callable] = []
var _settings := HBoxContainer.new()
var _sound := Button.new()
var _reset := Button.new()
var _confirm := Timer.new()


var _haste := Label.new()
var _zip := Label.new()


func _ready() -> void:
	_zip.position = Vector2(454, 45)
	_zip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zip.modulate = Color("ffdf48")
	_zip.add_theme_font_size_override("font_size", 11)
	_zip.add_theme_constant_override("outline_size", 3)
	_zip.hide()
	add_child(_zip)
	_haste.position = Vector2(454, 61)
	_haste.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_haste.modulate = Color("d494ff")
	_haste.add_theme_font_size_override("font_size", 11)
	_haste.add_theme_constant_override("outline_size", 3)
	_haste.text = "HASTE +%30"
	_haste.hide()
	add_child(_haste)
	for control: Button in [_upgrades, _finish, _sound, _reset]:
		PixelUI.button(control)
	PixelUI.meter(_storage, Color("158778"))
	_upgrades.position = Vector2(504, 12)
	_upgrades.focus_mode = Control.FOCUS_NONE
	_upgrades.add_theme_font_size_override("font_size", 13)
	_upgrades.size = Vector2(126, 32)
	_upgrades.pressed.connect(_toggle_tree)
	add_child(_upgrades)
	_upgrades.text = "UPGRADES [TAB]"
	GameManager.upgrades_changed.connect(_sync_run)
	GameManager.slopdex_discovered.connect(_notify_drop)
	GameManager.skill_tree_changed.connect(_on_panel_changed)
	GameManager.slopdex_panel_changed.connect(_on_panel_changed)

	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 15)
	_toast.position = Vector2(94, 266)
	_toast.size = Vector2(452, 36)
	_toast.hide()
	add_child(_toast)

	_storage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_storage.show_percentage = false
	_storage.step = 0.0
	add_child(_storage)
	_storage.size = Vector2(212, 21)
	_storage.position = Vector2(12, 7)

	_storage.add_child(_amount)
	_amount.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_amount.add_theme_font_size_override("font_size", 14)
	_amount.add_theme_constant_override("outline_size", 4)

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
	add_child(_rage)
	_rage.position = Vector2(12, 66)
	_rage.size = Vector2(212, 15)
	_rage.step = 0
	_rage.show_percentage = false
	_rage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	PixelUI.meter(_rage, Color("f56518"))
	_rage.add_child(_rage_text)
	_rage_text.size = _rage.size
	add_child(_vignette)
	_vignette.draw.connect(_draw_heat)
	add_child(_rage_banner)
	_rage_banner.position = Vector2(228, 54)
	_rage_banner.size = Vector2(184, 15)
	_rage_banner.text = "CAPS LOCK ACIK!"
	_rage_banner.hide()
	for label: Label in [_rage_text, _rage_banner]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 10 if label == _rage_text else 12)
		label.add_theme_constant_override("outline_size", 3)
		label.add_theme_color_override("font_color", Color("ffecad"))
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
	if _rage_flash != null:
		_rage_flash.kill()
	_rage_banner.show()
	_rage_banner.modulate = Color(2, 1.6, 1.2)
	_rage_flash = create_tween()
	_rage_flash.tween_property(_rage_banner, "modulate", Color("ff9833"), 0.35)
	_rage_flash.tween_property(_rage_banner, "modulate:a", 0.0, 0.45).set_delay(0.55)
	_rage_flash.tween_callback(_rage_banner.hide)


func _update_rage(current: float, limit: float, active: bool, left: float) -> void:
	_rage.visible = GameManager.rage_unlocked and not GameManager.is_any_panel_open()
	_vignette.visible = active
	if not active:
		_rage_banner.hide()
	_rage.max_value = GameManager.rage_duration if active else limit
	_rage.value = left if active else current
	if current >= limit and not active:
		_rage_text.text = "CAPS LOCK   HAZIR! [SAG TIK / SPACE]"
		if _ready_pulse == null:
			_ready_pulse = create_tween().set_loops()
			_ready_pulse.tween_property(_rage, "modulate", Color(1.6, 1.8, 1.3), 0.32)
			_ready_pulse.tween_property(_rage, "modulate", Color.WHITE, 0.32)
		return
	if _ready_pulse != null:
		_ready_pulse.kill()
		_ready_pulse = null
		_rage.modulate = Color.WHITE
	_rage_text.text = "CAPS LOCK   %.1f sn" % left if active else "CAPS LOCK   %d%%" % floori(current)


func _build_xp() -> void:
	_xp.position = Vector2(12, 48)
	_xp.show_percentage = false
	_xp.step = 0
	_xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	PixelUI.meter(_xp, Color("8544ca"))
	add_child(_xp)
	_xp.size = Vector2(164, 15)
	_xp.add_child(_xp_text)
	_xp.add_child(_jp)
	_jp.position = Vector2(167, 0)
	add_child(_level)
	_level.position = Vector2(166, 78)
	_level.size = Vector2(308, 21)
	_level.hide()
	for label: Label in [_xp_text, _jp, _level]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 12 if label == _level else 10)
		label.add_theme_constant_override("outline_size", 2)
		label.add_theme_color_override("font_color", Color("ffe28e"))
		if label != _xp_text:
			label.add_theme_stylebox_override("normal", PixelUI.frame(Color("311a4e"), Color("ffc451")))
	_xp_text.size = _xp.size
	_jp.size = Vector2(45, 15)
	GameManager.xp_changed.connect(_sync_xp)
	GameManager.level_up.connect(_celebrate)
	GameManager.progress_restored.connect(_level.hide)
	_sync_xp()


func _sync_xp() -> void:
	_xp.max_value = GameManager.xp_to_next_level
	_xp.value = GameManager.current_xp
	_xp_text.text = "LV %d — Kacak Tecrube (XP)" % GameManager.player_level
	_jp.text = "JP: %d" % GameManager.available_jp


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
	for meter: ProgressBar in [_hp, _boss, _shield]:
		meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		meter.show_percentage = false
		meter.step = 0.0
		add_child(meter)
	_shield.position = Vector2(121, 30)
	_shield.size = Vector2(103, 15)
	PixelUI.meter(_shield, Color("16ddea"))
	_flash.color = Color("ff2335")
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.size = Vector2(640, 360)
	_flash.modulate.a = 0.0
	add_child(_flash)
	GameManager.screen_bitten.connect(_flash_damage)
	_hp.position = Vector2(12, 30)
	_hp.size = Vector2(212, 15)
	_hp.add_theme_stylebox_override("background", PixelUI.frame(Color("632936"), Color("392534")))
	_hp.add_theme_stylebox_override("fill", _hp_fill)
	_boss.position = Vector2(246, 40)
	_boss.size = Vector2(148, 13)
	PixelUI.meter(_boss, Color("9146ac"))
	for label: Label in [_hp_text, _boss_text, _shield_text]:
		var meter := _hp if label == _hp_text else (_shield if label == _shield_text else _boss)
		meter.add_child(label)
		label.add_theme_font_size_override("font_size", 10)
		label.add_theme_constant_override("outline_size", 3)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := PixelUI.frame(Color.TRANSPARENT, Color("ff303e"))
	frame.set_border_width_all(5)
	frame.border_blend = true
	_warning.add_theme_stylebox_override("panel", frame)
	_warning.size = Vector2(640, 360)
	_warning.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_warning)
	_build_king_bar()
	GameManager.boss_banner.connect(_announce)
	GameManager.boss_vitals.connect(_vitals)
	_banner.add_theme_font_size_override("font_size", 13)
	_banner.add_theme_stylebox_override("normal", PixelUI.frame(Color("341428"), Color("ff785a")))
	_banner.modulate = Color("ffe577")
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
	GameManager.boss_progress_changed.connect(_update_boss)
	GameManager.boss_ready.connect(_sync_run)
	GameManager.overtime_changed.connect(_overtime)
	_overtime(false)


func _flash_damage() -> void:
	if _flash_tween != null:
		_flash_tween.kill()
	_flash.modulate.a = 0.24
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "modulate:a", 0.0, 0.17)


func _update_hp(hp: float, maximum: float, shield: float, limit: float) -> void:
	_hp.max_value = maximum
	_hp.value = hp
	_hp_fill.bg_color = Color("2eaa68") if hp > maximum * 0.3 else Color("eb454c")
	_hp_text.text = "HP: %d/%d" % [ceili(hp), roundi(maximum)]
	_hp.size.x = 106 if limit > 0 else 212
	_shield.max_value = limit
	_shield.value = shield
	_shield_text.text = "SHD: %d/%d" % [ceili(shield), roundi(limit)]


func _update_boss(progress: float, goal: float) -> void:
	_boss.max_value = goal
	_boss.value = progress
	_boss_text.text = "BOSS   %d%%" % floori(100.0 * progress / goal)


func _layout_boss(admin_open: bool) -> void:
	_banner.position = Vector2(12 if admin_open else 90, 151)
	_banner.size = Vector2(354 if admin_open else 460, 46)
	_boss.position.x = 228.0 if admin_open else 246.0


var _king := ProgressBar.new()
var _king_text := Label.new()
var _balance := ProgressBar.new()
var _balance_text := Label.new()


func _build_king_bar() -> void:
	for bar: ProgressBar in [_king, _balance]:
		var health := bar == _king
		var label := _king_text if health else _balance_text
		bar.position = Vector2(231, 7 if health else 36)
		bar.size = Vector2(302, 27 if health else 14)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.show_percentage = false
		bar.step = 0
		PixelUI.meter(bar, Color("aa2134") if health else Color("d5942a"))
		bar.add_theme_stylebox_override("background", PixelUI.frame(Color("310f1c"),Color("e8b55b")))
		add_child(bar)
		bar.add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 9)
		label.add_theme_constant_override("outline_size", 3)
		bar.hide()


func _vitals(ratio: float, phase: String, balance: float) -> void:
	_king.value = ratio * 100
	_king_text.text = "%s\n%s   %d%%" % [BossCockroach.TITLE, phase, ceili(ratio * 100)]
	_balance.visible = balance >= 0
	_balance.value = balance
	_balance_text.text = "KANAT DENGESI   %d / 100" % balance


func _announce(title: String, quote: String) -> void:
	_banner.text = title + "\n" + quote
	_banner.show()
	_banner_timer.start(2.0)


func _overtime(active: bool) -> void:
	_warning.visible = active
	_bar.visible = not active
	if active:
		_time.text = "OVERTIME!"
		_time.scale = Vector2.ONE
		_time.self_modulate = Color("ff454f")


func _process(_delta: float) -> void:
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
	_finish.position = Vector2(438, 10)
	_finish.size = Vector2(190, 26)
	_finish.focus_mode = Control.FOCUS_NONE
	_finish.clip_text = true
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
	_time.visible = _finish.visible and not GameManager.boss_active
	_king.visible = GameManager.boss_active
	if not GameManager.boss_active:
		_balance.hide()
	_finish.position.x = 541 if GameManager.boss_active else 438
	_finish.size.x = 87 if GameManager.boss_active else 190
	_update_storage(GameManager.current_bytes, GameManager.max_storage)
	_hp.visible = _finish.visible
	_xp.position.y = 48 if _finish.visible else 30
	_rage.visible = GameManager.rage_unlocked and not GameManager.is_any_panel_open()
	_rage.position.y = _xp.position.y + 18
	_rage.size.x = 212 if _finish.visible else 92
	_rage_text.size.x = _rage.size.x
	_shield.visible = _finish.visible and GameManager.max_shield > 0.0
	_boss.visible = _time.visible
	if not _finish.visible:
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
	_finish.text = "BITIR [E]" if GameManager.boss_active else ("DEPO DOLU!   TURU BITIR [E]" if full else "TURU BITIR [E]")
	var tint := Color("ffba42") if full else Color("70ffe1")
	_finish.add_theme_color_override("font_color", tint)
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		_upgrades.add_theme_color_override(state, tint)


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
	_sync_toast()


func _finish_toast() -> void:
	_toast.hide()
	_pending.pop_front()
	if not _pending.is_empty():
		_pending[0].call()
