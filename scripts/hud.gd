extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const GREEN := RetroUI.ACCENT_GREEN
const RED := RetroUI.ACCENT_RED
const AMBER := RetroUI.ACCENT_AMBER

var _strip := Panel.new()
var _clock := Panel.new()
var _finish_full := false

var _rage := ProgressBar.new()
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
var _time := Label.new()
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
var _animation: Tween


var _haste := Label.new()
var _zip := Label.new()
## Barların üstündeki çıkartmalar: kalp ve prize yürüyen Boss kafası.
var _stickers := Control.new()
var _beat := 0.0
## ARAYÜZÜ KES ile sökülen gösterge (hud_cut.gd).
var _torn := ""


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


## Göstergeyi yerinden söker ya da ("" ile) geri yapıştırır; geri gelen hafif eğri durur.
func tear(id: String, straight: bool) -> void:
	var parts := {"can": _hp, "canta": _storage, "saat": _time}
	for key: String in parts:
		var control: Control = parts[key]
		control.pivot_offset = control.size * 0.5
		if straight:
			control.rotation = 0.0
		elif key == _torn and id.is_empty():
			control.rotation = 0.03 if key != "saat" else -0.05
	_torn = id
	_sync_run()


## Rıfkı oturunca bar yerinden sarkar ve tahterevalli gibi yatar.
func seat(drop: float, spin: float) -> void:
	_hp.pivot_offset = _hp.size * 0.5
	_hp.position = Vector2(206, 6 + drop)
	_hp.rotation = spin


func _ready() -> void:
	add_to_group(&"hud")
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
	_upgrades.position = Vector2(505, 23)
	_upgrades.focus_mode = Control.FOCUS_NONE
	_upgrades.add_theme_font_size_override("font_size", 11)
	_upgrades.size = Vector2(118, 24)
	_upgrades.pressed.connect(_open_tree)
	add_child(_upgrades)
	SettingsManager.binds_changed.connect(_label_keys)
	_label_keys()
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
	_stickers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stickers.size = Vector2(640, 360)
	_stickers.draw.connect(_draw_stickers)
	add_child(_stickers)
	GameManager.storage_changed.connect(_update_storage)
	GameManager.run_started.connect(_sync_run)
	GameManager.run_ended.connect(_on_end)
	GameManager.progress_restored.connect(_sync_run)
	GameManager.run_clock_changed.connect(_update_clock)
	_update_storage(GameManager.current_bytes, GameManager.max_storage)
	GameManager.progress_restored.connect(_clear_feedback)
	_on_panel_changed(GameManager.is_any_panel_open())


func _build_rage() -> void:
	_meter(_rage, Rect2(7,39,144,4), AMBER, false, false)
	_rage_fill = _rage.get_theme_stylebox("fill")
	GameManager.rage_changed.connect(_update_rage)
	_update_rage(GameManager.rage_current, GameManager.rage_max, GameManager.is_rage_active, GameManager.rage_time_left)


func _update_rage(current: float, limit: float, active: bool, left: float) -> void:
	_rage.visible = GameManager.rage_unlocked and not GameManager.is_any_panel_open()
	_rage.max_value = GameManager.rage_duration if active else limit
	_rage.value = left if active else current
	_rage_fill.bg_color = RED if active else AMBER
	_fit_strip()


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
	_meter(_hp, Rect2(206,6,228,14), GREEN)
	_meter(_shield, Rect2(206,21,228,8), RetroUI.SHIELD_BLUE)
	_hp.add_theme_stylebox_override("fill", _hp_fill)
	for bar: ProgressBar in [_hp, _shield]:
		var label := _hp_text if bar == _hp else _shield_text
		_label(bar, label, Rect2(0,-1,bar.size.x,bar.size.y + 2), 10 if bar == _hp else 7)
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
	GameManager.boss_progress_changed.connect(_update_boss)
	GameManager.revived.connect(func() -> void: _announce("", "CTRL+Z! OLUM GERI ALINDI"))
	GameManager.boss_ready.connect(_interrupt)
	GameManager.boss_landed.connect(_landed)
	GameManager.critical_changed.connect(_critical)
	_critical(false)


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
	_hp_fill.bg_color = GREEN if hp > maximum * 0.5 else (AMBER if hp > maximum * 0.25 else RED)
	# Can her karede akar, bu yüzden metin zıplatılmaz.
	_hp_text.text = "CAN %d / %d" % [ceili(hp), roundi(maximum)]
	_shield.max_value = maxf(1.0, limit)
	_shield.value = shield
	_shield_text.text = "KALKAN %d" % ceili(shield)


func _update_boss(ratio: float) -> void:
	_boss_progress.value = ratio * 100.0
	_boss_fill.bg_color = RED if ratio >= 0.8 else AMBER
	var caption := "BOSS  %%%d" % floori(ratio * 100.0 + 0.000001)
	if _boss_text.text != caption:
		_boss_text.text = caption


func _layout_boss(admin_open: bool) -> void:
	# Boss üst yarıda dolaşır, uyarı kafasını kapatmasın diye alttadır.
	_banner.position = Vector2(65 if admin_open else 195, 268)
	_banner.size = Vector2(250, 18)


func _build_king_bar() -> void:
	_meter(_king, Rect2(110,345,420,12), RED, true)
	for i in range(1, 20):
		var tick := ColorRect.new()
		# Altın çizgiler: %10 gardiyanlar, %50 öfke.
		tick.color = AMBER if i in [2, 10] else Color(RetroUI.INK_BLACK, 0.7)
		tick.size = Vector2(1,10)
		tick.position = Vector2(i * 21,1)
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_king.add_child(tick)
	var title := Label.new()
	_label(_king, title, Rect2(200,0,215,12), 9)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	GameManager.boss_named.connect(func(caption: String) -> void: _write(title, caption, 1.3))
	_label(_king, _phase, Rect2(5,0,200,12), 7)
	_phase.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_king.pivot_offset = Vector2(210,0)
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


func _critical(active: bool) -> void:
	_warning.visible = active
	_sync_run()


func _process(delta: float) -> void:
	_led.visible = Time.get_ticks_msec() % 1000 < 600
	# Can azaldıkça kalp hızlanır.
	_beat += delta * lerpf(13.0, 4.0, clampf(_hp.value / maxf(1.0, _hp.max_value), 0.0, 1.0))
	_stickers.visible = GameManager.is_gameplay_active()
	_stickers.queue_redraw()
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


func _draw_stickers() -> void:
	# Sarkan barı tavana bağlayan bantlar.
	if _hp.position.y > 7.0:
		for x: float in [3.0, 225.0]:
			var hook := Vector2(206 + x, 13)
			var end := _hp.get_transform() * Vector2(x, 2)
			_stickers.draw_line(hook, end, RetroUI.INK_BLACK, 7.0)
			_stickers.draw_line(hook, end, Color("c9b98a"), 4.0)
	var thump := pow(maxf(0.0, sin(_beat)), 6.0)
	_stickers.draw_set_transform(Vector2(203, 14), 0.12 * sin(_beat * 0.5))
	CastArt.stamp(_stickers, "heart", 1 if thump > 0.4 else 0, 0, CastArt.PX * (1.0 + 0.16 * thump))
	if _boss_progress.visible:
		var step := Time.get_ticks_msec() * 0.008
		var at := _boss_progress.position + Vector2(_boss_progress.size.x * _boss_progress.value / 100.0, 2.0 - absf(sin(step)) * 2.0)
		_stickers.draw_set_transform(at, 0.14 * sin(step))
		CastArt.stamp(_stickers, "boss_icon", 0, BossCockroach.version())
	_stickers.draw_set_transform(Vector2.ZERO)


func _build_timer() -> void:
	RetroUI.apply_panel(_clock, RetroUI.make_strip_style())
	_clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clock)
	_clock.position = Vector2(200, 3)
	_label(_clock, _time, Rect2(0,0,240,10), 8)
	_meter(_boss_progress, Rect2(110,347,420,9), AMBER, true)
	_boss_fill = _boss_progress.get_theme_stylebox("fill")
	_label(_boss_progress, _boss_text, Rect2(0,-2,420,12), 8)
	_update_boss(GameManager.boss_progress)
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


func _fit_strip() -> void:
	var last := _rage if _rage.visible else _xp
	_strip.size.y = last.position.y + last.size.y + 3 - _strip.position.y


func _update_clock(elapsed: float) -> void:
	_time.text = "%.1f sn   •   akis -%.1f/sn   •   SLOP v%d.0" % [elapsed, GameManager.drain_per_second, GameManager.prestige + 1]


func _sync_run() -> void:
	var active := GameManager.is_gameplay_active()
	if not GameManager.boss_active:
		_intro = -1
		_frames = 0
		_tear.hide()
		_boss_text.modulate = Color.WHITE
		_update_boss(GameManager.boss_progress)
	var fighting := GameManager.boss_active and _intro < 0
	_boss_progress.visible = active and not fighting
	_king.visible = active and fighting
	_clock.visible = active
	var armored := GameManager.max_shield > 0.0
	_clock.size = Vector2(240, 39 if armored else 30)
	_time.position.y = 27 if armored else 18
	_level.position.y = 70
	_esc.visible = active
	_update_storage(GameManager.current_bytes, GameManager.max_storage)
	_hp.visible = active and _torn != "can"
	_time.visible = _torn != "saat"
	_storage.visible = not GameManager.is_any_panel_open() and _torn != "canta"
	_xp.position.y = 23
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


func _clear_feedback() -> void:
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
	_finish.visible = GameManager.is_gameplay_active() and (full or GameManager.boss_active or GameManager.run_elapsed > 3.0)
	if full != _finish_full:
		_finish_full = full
		RetroUI.apply_button(_finish, AMBER if full else Color.TRANSPARENT)


func _label_keys() -> void:
	_upgrades.text = "UPGRADES [%s]" % SettingsManager.key_name(&"tree")
	_finish.text = "BITIR [%s]" % SettingsManager.key_name(&"finish")
	_finish.clip_text = true


func _input(event: InputEvent) -> void:
	if GameManager.is_gameplay_active():
		if event.is_action_pressed(&"rage"):
			if not GameManager.is_admin_open and GameManager.activate_rage():
				get_viewport().set_input_as_handled()
		elif event.is_action_pressed(&"finish"):
			get_viewport().set_input_as_handled()
			_end_manual()
		return
	if GameManager.victory_open or GameManager.reveal_open or GameManager.is_case_open:
		return
	if event.is_action(&"tree") or event.is_action(&"slopdex"):
		get_viewport().set_input_as_handled()
		if not event.is_pressed() or event.is_echo():
			return
		if event.is_action(&"tree") or GameManager.is_slopdex_open:
			_open_tree()
		elif GameManager.is_album_unlocked():
			GameManager.is_slopdex_open = true


func _open_tree() -> void:
	GameManager.is_skill_tree_open = true


func _on_panel_changed(open: bool) -> void:
	_sync_run()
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
	_title = RetroUI.dress_window(_toast, "YENİ ÇIKARTMA!", true, RED)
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
	# Ileride saniyede birkac orb kirilir: bilinen siradan kayitlar bildirim acmaz.
	if not is_new and entry.rarity_tier not in ["Epic", "Mythic", "Secret"]:
		return
	if _animation != null:
		_animation.kill()
	if not _toast.visible:
		_toast.position.y = 360
	var tint := GREEN
	match entry.rarity_tier:
		"Epic", "Legendary":
			tint = AMBER
		"Mythic", "Secret":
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
