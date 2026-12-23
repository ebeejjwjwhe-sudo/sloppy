extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const GREEN := RetroUI.ACCENT_GREEN
const AMBER := RetroUI.ACCENT_AMBER

var _panel := Panel.new()
var _heading := Label.new()
var _details := Label.new()
var _stats := Label.new()
var _glove := Label.new()
var _tip := Label.new()
var _icon := TextureRect.new()
var _connect := Button.new()
var _case := Button.new()
var _badge := Label.new()
var _dex := Button.new()
var _notice := ColorRect.new()


func _ready() -> void:
	_panel.position = Vector2(109, 54)
	_panel.size = Vector2(422, 252)
	RetroUI.dress_window(_panel, "BAGLANTI_DURUMU.EXE")
	add_child(_panel)
	var screen := Panel.new()
	RetroUI.apply_panel(screen, RetroUI.make_inset_style())
	screen.position = Vector2(10, 22)
	screen.size = Vector2(402, 116)
	_panel.add_child(screen)
	_label(_heading, 25, 21, GREEN)
	_label(_details, 54, 14, RetroUI.TEXT_LIGHT)
	_label(_stats, 78, 11, AMBER)
	_label(_tip, 225, 10, RetroUI.TEXT_DARK)
	_tip.size.y = 22
	_tip.text = "Ipucu: Deflect.exe (Parry) acmadan Kral'in mermileri acimaz!"
	_label(_glove, 105, 13, RetroUI.TEXT_LIGHT)
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_icon)
	GameManager.glove_changed.connect(_show_glove)
	GameManager.skin_equipped.connect(func(_key: String, _id: String) -> void: _show_glove(GameManager.get_equipped_glove()))
	_show_glove(GameManager.get_equipped_glove())
	_button(_connect, Rect2(10, 145, 197, 44), GameManager.start_run, true)
	var upgrades := Button.new()
	_button(upgrades, Rect2(215, 145, 197, 44), _open_tree)
	upgrades.add_theme_font_size_override("font_size", 16)
	upgrades.text = "UPGRADES [TAB]"
	_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice.position = Vector2(180, 6)
	_notice.size = Vector2(7, 7)
	upgrades.add_child(_notice)
	var blink := create_tween().set_loops()
	blink.tween_property(_notice, "modulate:a", 0.35, 0.5)
	blink.tween_property(_notice, "modulate:a", 1.0, 0.5)
	GameManager.xp_changed.connect(_update_notice)
	GameManager.storage_changed.connect(_update_notice.unbind(2))
	_button(_dex, Rect2(10, 196, 197, 28), _open_dex)
	_dex.text = "SLOPDEX [I]"
	_button(_case, Rect2(215, 196, 197, 28), GameManager.case_requested.emit)
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_badge.add_theme_font_size_override("font_size", 11)
	_badge.add_theme_color_override("font_color", RetroUI.TEXT_DARK)
	_case.add_child(_badge)
	_badge.position = Vector2(152, 4)
	_badge.size = Vector2(38, 20)
	GameManager.keys_changed.connect(_keys)
	_keys(GameManager.boss_tokens)

	GameManager.victory_closed.connect(_sync)
	GameManager.run_started.connect(hide)
	GameManager.run_ended.connect(_show_result)
	GameManager.progress_restored.connect(_reset)
	GameManager.skill_tree_changed.connect(_sync.unbind(1))
	GameManager.slopdex_panel_changed.connect(_sync.unbind(1))
	GameManager.world_changed.connect(_sync.unbind(1))
	GameManager.prestige_changed.connect(_sync.unbind(1))
	GameManager.upgrades_changed.connect(_sync)
	_reset()


func _keys(count: int) -> void:
	_case.text = "KUSTURMATIK [C]       "
	_badge.text = str(count) if count <= 999 else "999+"
	_badge.add_theme_stylebox_override("normal", RetroUI.fill_style(AMBER if count else RetroUI.BEVEL_LIGHT))
	RetroUI.apply_button(_case, AMBER if count else Color.TRANSPARENT)


func _show_glove(glove: GloveData) -> void:
	var skin := SkinCatalog.by_id(GameManager.equipped_skins.cursor)
	_glove.text = "Imlec: " + (skin.display_name if skin else glove.glove_name)
	_glove.modulate = (skin.accent_color if skin else glove.accent_color).lightened(0.25)
	_icon.texture = SkinCatalog.icon(skin) if skin else Art.texture(glove.sprite_path)
	_icon.position = Vector2(roundf(211 - _glove.get_minimum_size().x * 0.5) - 30, 108)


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
	button.add_theme_font_size_override("font_size", 16 if primary else 12)
	RetroUI.apply_button(button, GREEN if primary else Color.TRANSPARENT)
	button.size = rect.size
	button.pressed.connect(action)
	_panel.add_child(button)


func _reset() -> void:
	_tip.hide()
	_heading.add_theme_font_size_override("font_size", 21)
	_heading.text = "BAGLANTI HAZIR"
	_heading.modulate = GREEN
	_stats.text = "Objeleri kir, imlecinle Byte topla!"
	_connect.text = "BAGLAN [SPACE]"
	_sync()


func _show_result(summary: Dictionary) -> void:
	_heading.text = "DEPO DOLDU — CIKIS YAPILDI" if summary.reason == "storage_full" else "TUR SONU"
	_heading.add_theme_font_size_override("font_size", 18)
	_tip.visible = summary.get("parry_tip", false)
	if summary.reason == "hp_zero":
		_heading.text = "BOSS SENI YEDI" if summary.get("boss_reached") else "CAN BITTI — BOSS %%%d" % floori(100.0 * summary.get("boss_progress", 0.0))
	_heading.modulate = RetroUI.ACCENT_RED.lightened(0.25) if summary.reason == "hp_zero" else AMBER
	_stats.text = "%d sn  |  +%s  |  +%d XP  |  %d obje  |  %d dusman  |  %d Slopdex" % [
		summary.get("time", 0.0), GameManager.format_bytes(summary.bytes), summary.xp, summary.objects, summary.roaches, summary.slopdex
	]
	_connect.text = "TEKRAR DENE [SPACE]"
	_sync()


func _sync() -> void:
	# İpucu yokken pencerenin altında boşluk kalmasın.
	_panel.size.y = 252 if _tip.visible else 234
	visible = not GameManager.victory_open and GameManager.run_state == GameManager.RunState.HUB and not GameManager.is_any_panel_open()
	_details.text = "SLOP v%d.0   /   %s   /   Boss %d/%d" % [GameManager.prestige + 1, GameManager.current_world.world_name, mini(GameManager.prestige, GameManager.current_world.boss_goal), GameManager.current_world.boss_goal]
	_update_notice()


func _update_notice() -> void:
	_notice.hide()
	if not visible:
		return
	for data in GameManager.get_upgrades():
		if GameManager.can_buy_upgrade(data):
			_notice.show()
			_notice.color = Color("339af0") if GameManager.get_upgrade_level(data.id) == 0 else Color("51cf66")
			return


func _input(event: InputEvent) -> void:
	if visible and not GameManager.reveal_open and event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		GameManager.start_run()


func _open_tree() -> void:
	GameManager.is_skill_tree_open = true


func _open_dex() -> void:
	GameManager.is_slopdex_open = true
