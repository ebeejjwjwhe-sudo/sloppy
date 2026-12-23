extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const ZOOMS := [0.3, 0.5, 1.0, 2.0]
var _zoom := 2
var _drag := false
var _panning := false
var _down: Vector2
var _start: Vector2
var _zoom_label := Label.new()
var _reset := Button.new()
var _confirm := Timer.new()
var _regions: Array[Label] = []
var _pulse: Array[Button] = []
const Icons := preload("res://scripts/upgrade_icons.gd")
const NEW := Color("339af0")
const LOCKED := RetroUI.BEVEL_COOL
const READY := RetroUI.ACCENT_GREEN
const MAXED := RetroUI.ACCENT_AMBER
const WAITING := RetroUI.TEXT_LIGHT
const GOLD := RetroUI.ACCENT_AMBER

var _window := Control.new()
var _canvas := Control.new()
var _count := Label.new()
var _arrows: Dictionary[String, TextureRect] = {}
var _phase := 0.0
var _root: UpgradeData

var _panel := Panel.new()
var _top := Control.new()
var _bottom := Control.new()
var _balance := Label.new()
var _title := Label.new()
var _status := Label.new()
var _description := Label.new()
var _hint := Label.new()
var _toggle := Button.new()
var _levels: Dictionary[String, Label] = {}
var _icons: Dictionary[String, TextureRect] = {}
var _cards: Dictionary[String, Button] = {}
var _links: Dictionary[String, Line2D] = {}
var _by_id: Dictionary[String, UpgradeData] = {}
var _selected: UpgradeData


func _ready() -> void:
	RetroUI.apply_panel(_panel, RetroUI.fill_style(RetroUI.BG_CRT))
	add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.clip_contents = true
	var toolbar := _build_strip(_top, false, 44)
	var bar := RetroUI.dress_window(toolbar, "YETENEK_AGACI.EXE", true)
	RetroUI.close_button(bar).pressed.connect(_close)
	# Bej çerçevenin içi BIOS siyahı, durum renkleri burada okunaklı kalır.
	var screen := Panel.new()
	RetroUI.apply_panel(screen, RetroUI.make_inset_style())
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_strip(_bottom, true, 56).add_child(screen)
	screen.get_parent().move_child(screen, 0)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
	for label: Label in [_balance, _count, _zoom_label]:
		RetroUI.apply_panel(label, RetroUI.make_inset_style())
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label(_top, _balance, Vector2(0, 0), Vector2(88, 22), 10)
	_balance.add_theme_color_override("font_color", READY)
	_label(_top, _count, Vector2(94, 0), Vector2(62, 22), 10)
	_count.add_theme_color_override("font_color", GOLD)
	_nav(_top, Button.new(), "-", 166, 24, _zoom_center.bind(-1))
	_label(_top, _zoom_label, Vector2(194, 0), Vector2(70, 22), 9)
	_nav(_top, Button.new(), "+", 268, 24, _zoom_center.bind(1))
	_nav(_top, Button.new(), "MERKEZ", 306, 88, _center)
	_nav(_top, _reset, "JP SIFIRLA", 402, 110, _respec)
	add_child(_confirm)
	_confirm.one_shot = true
	_confirm.timeout.connect(_cancel)
	_nav(_top, Button.new(), "SLOPDEX", 520, 102, func() -> void: GameManager.is_slopdex_open = true)
	_window.position = Vector2(10, 48)
	_window.size = Vector2(620, 254)
	_window.clip_contents = true
	_panel.add_child(_window)
	_canvas.name = "TreeCanvas"
	_canvas.size = _window.size
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.add_child(_canvas)
	_window.draw.connect(_draw_grid)
	_window.gui_input.connect(_navigate)
	_window.mouse_default_cursor_shape = Control.CURSOR_DRAG
	GameManager.xp_changed.connect(_refresh)
	_center()
	_region("KUZEY  /  EKONOMI", Vector2(-60, -364), RetroUI.ACCENT_GREEN)
	_region("BATI  /  SALDIRI", Vector2(-412, -105), RetroUI.ACCENT_RED.lightened(0.25))
	_region("DOGU  /  BOTLAR", Vector2(180, -156), RetroUI.ACCENT_AMBER)
	_region("GUNEY  /  SAVUNMA", Vector2(130, 192), RetroUI.TEXT_LIGHT)

	_label(_bottom, _title, Vector2(4, 4), Vector2(278, 16), 10)
	_label(_bottom, _status, Vector2(286, 4), Vector2(334, 16), 10)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label(_bottom, _description, Vector2(4, 20), Vector2(612, 16), 9)
	_description.modulate = RetroUI.TEXT_LIGHT
	_label(_bottom, _hint, Vector2(4, 35), Vector2(612, 16), 9)
	_nav(_bottom, _toggle, "", 542, 78, func() -> void: GameManager.toggle_feature(_selected.id))
	_toggle.position.y = 25
	_toggle.hide()
	_hint.modulate = RetroUI.TEXT_DIM
	for data in GameManager.get_upgrades():
		_by_id[data.id] = data
		if data.parent_id.is_empty():
			_root = data
	for data: UpgradeData in _by_id.values():
		_add_card(data)
	GameManager.skill_tree_changed.connect(_set_open)
	GameManager.storage_changed.connect(_on_storage_changed)
	GameManager.upgrades_changed.connect(_refresh)
	_set_open(GameManager.is_skill_tree_open)


func _build_strip(content: Control, bottom: bool, height: int) -> Panel:
	var background := Panel.new()
	_panel.add_child(background)
	RetroUI.apply_panel(background, RetroUI.make_window_style())
	background.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE if bottom else Control.PRESET_TOP_WIDE)
	if bottom:
		background.offset_top = -height
	else:
		background.offset_bottom = height
	var margins := MarginContainer.new()
	background.add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not bottom:
		margins.offset_top = 18
	margins.add_theme_constant_override("margin_left", 8)
	margins.add_theme_constant_override("margin_right", 8)
	margins.clip_contents = true
	content.clip_contents = true
	margins.add_child(content)
	return background


func _nav(parent: Control, button: Button, caption: String, x: int, width: int, action: Callable) -> void:
	RetroUI.apply_button(button)
	button.add_theme_font_size_override("font_size", 10)
	button.clip_text = true
	button.position = Vector2(x, 0)
	button.text = caption
	button.size = Vector2(width, 22)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	parent.add_child(button)


func _label(parent: Control, label: Label, pos: Vector2, extent: Vector2, font_size: int) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.clip_text = true
	label.position = pos
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	label.size = extent


func _draw_grid() -> void:
	for x in range(6, 620, 16):
		for y in range(8, int(_window.size.y), 16):
			_window.draw_rect(Rect2(x, y, 2, 2), RetroUI.CHIP)


func _region(caption: String, pos: Vector2, tint: Color) -> void:
	var label := Label.new()
	label.text = caption
	label.z_index = 1
	label.position = pos
	label.modulate = tint
	label.add_theme_font_size_override("font_size", 11)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(label)
	_regions.append(label)


func _center() -> void:
	_canvas.position = _window.size / 2
	_canvas.scale = Vector2.ONE
	_zoom = 2
	_zoom_at(0, _window.size / 2)


func _zoom_center(step: int) -> void:
	_zoom_at(step, _window.size / 2)


func _zoom_at(step: int, focus: Vector2) -> void:
	var point := (focus - _canvas.position) / _canvas.scale
	_zoom = clampi(_zoom + step, 0, ZOOMS.size() - 1)
	_canvas.scale = Vector2.ONE * ZOOMS[_zoom]
	_canvas.position = _window.size / 2 if _zoom == 0 else focus - point * _canvas.scale
	_zoom_label.text = "Zoom: %.1fx" % ZOOMS[_zoom]
	for label in _regions:
		label.add_theme_font_size_override("font_size", 22 if _zoom == 0 else (17 if _zoom == 1 else 11))
	for id in _levels:
		var badge := _levels[id]
		if _by_id[id].currency_type != "jp":
			badge.visible = _zoom > 1 or _by_id[id].is_toggleable_feature


func _pick(point: Vector2) -> UpgradeData:
	var local := (point - _canvas.position) / _canvas.scale
	for id in _cards:
		var card := _cards[id]
		if card.visible and card.get_rect().has_point(local):
			return _by_id[id]
	return null


func _navigate(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if _drag:
			if _down.distance_to(event.position) >= 4:
				_panning = true
			if _panning:
				_canvas.position = _start + event.position - _down
		else:
			var hovered := _pick(event.position)
			_window.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hovered else Control.CURSOR_DRAG
			if hovered != null:
				_inspect(hovered)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_down = event.position
				_start = _canvas.position
				_drag = true
				_panning = false
			elif _drag:
				_drag = false
				if _panning or _down.distance_to(event.position) >= 4:
					_canvas.position = _start + event.position - _down
				else:
					var data := _pick(_down)
					if data != null and _pick(event.position) == data:
						_buy(data)
		elif event.pressed and not _drag:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_zoom_at(1, event.position)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_zoom_at(-1, event.position)


func _cancel() -> void:
	_confirm.stop()
	_reset.text = "JP SIFIRLA"


func _respec() -> void:
	if _confirm.is_stopped():
		_reset.text = "ONAYLA?"
		_confirm.start(3)
	else:
		_cancel()
		GameManager.respec_jp_upgrades()


func _hex(button: Button) -> void:
	var points := PackedVector2Array([Vector2(9, 0), Vector2(27, 0), Vector2(36, 18),
		Vector2(27, 36), Vector2(9, 36), Vector2(0, 18), Vector2(9, 0)])
	button.draw_colored_polygon(points, RetroUI.HEADER_DARK)
	button.draw_polyline(points, GOLD, 3)


func _add_card(data: UpgradeData) -> void:
	var jp := data.currency_type == "jp"
	var parent: UpgradeData = _by_id.get(data.parent_id)
	if parent != null:
		var line := Line2D.new()
		var a := parent.tree_position
		var b := data.tree_position
		line.points = PackedVector2Array([a, b])
		line.width = 3 if jp else 2
		line.z_index = 0
		line.show_behind_parent = true
		_canvas.add_child(line)
		_links[data.id] = line
		if jp:
			var border := Line2D.new()
			border.points = line.points
			border.width = 7
			border.default_color = RetroUI.BEVEL_COOL
			border.show_behind_parent = true
			line.add_child(border)

	var button := Button.new()
	RetroUI.apply_button(button, Color.TRANSPARENT, true)
	button.z_index = 1
	button.size = Vector2.ONE * (36 if jp else 28)
	button.position = data.tree_position - button.size / 2
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if jp:
		button.flat = true
		button.draw.connect(_hex.bind(button))
	_canvas.add_child(button)
	_cards[data.id] = button
	var path := ""
	if data.effect_type == "electric_bot_count":
		path = "res://assets/sprites/electric_bot.png"
	elif data.effect_type == "unlock_orb":
		path = GameManager.ORBS[int(data.effect_value) - 1].sprite_path
	var icon := TextureRect.new()
	icon.texture = Art.texture(path) if not path.is_empty() else Icons.texture(data.id if Icons.PATTERNS.has(data.id) else data.effect_type)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.size = Vector2(16, 16)
	icon.position = Vector2(10, 10) if jp else Vector2(3, 6)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)
	_icons[data.id] = icon
	var badge := Label.new()
	badge.name = "Level"
	badge.position = Vector2(15, 14)
	badge.size = Vector2(12, 13)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_font_size_override("font_size", 9)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if jp:
		var tag := Panel.new()
		tag.position = Vector2(6, 37)
		tag.size = Vector2(24, 10)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(tag)
		tag.add_child(badge)
		badge.position = Vector2(0, -1)
		badge.add_theme_font_size_override("font_size", 7)
		var frame := RetroUI.fill_style(RetroUI.PANEL_BIOS)
		frame.border_color = GOLD
		frame.set_content_margin_all(0)
		tag.add_theme_stylebox_override("panel", frame)
		badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.size = Vector2(24, 12)
	else:
		button.add_child(badge)
	_levels[data.id] = badge
	var arrow := TextureRect.new()
	arrow.texture = Icons.texture("arrow")
	arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arrow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arrow.size = Vector2(8, 8)
	arrow.position = Vector2(18, 3)
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(arrow)
	_arrows[data.id] = arrow


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta * 6.0, TAU)
	for card in _pulse:
		card.modulate = Color.WHITE.lerp(Color(1.6, 1.4, 1.8), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.003))
	for arrow: TextureRect in _arrows.values():
		if arrow.visible:
			arrow.position.y = 3.0 + roundf(sin(_phase))
			arrow.self_modulate = Color.WHITE.lerp(Color(1.8, 1.5, 1.0), 0.5 + 0.5 * sin(_phase)) if arrow.modulate == NEW else Color.WHITE


func _close() -> void:
	GameManager.is_skill_tree_open = false


func _exit_tree() -> void:
	_close()


func _set_open(open: bool) -> void:
	_drag = false
	_cancel()
	visible = open
	set_process(open)
	if open:
		_selected = _root
		_refresh()


func _on_storage_changed(_current: float, _capacity: float) -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	if not visible:
		return
	_balance.text = GameManager.format_bytes(GameManager.current_bytes)
	_count.text = "JP: %d" % GameManager.available_jp
	_pulse.clear()
	for data: UpgradeData in _by_id.values():
		var level := GameManager.get_upgrade_level(data.id)
		var locked := not GameManager.is_upgrade_unlocked(data)
		var shown := GameManager.debug_reveal_all_upgrades or level > 0 or not locked
		var button := _cards[data.id]
		button.modulate.a = 1.0 if shown else 0.5
		var maxed := level >= data.max_level
		var available := GameManager.can_buy_upgrade(data)
		var color := LOCKED if locked else RetroUI.BEVEL_DARK
		var state := str(level)
		if maxed:
			color = MAXED
			state = "★"
		elif available:
			color = NEW if level == 0 else READY
		if data.currency_type == "jp":
			button.modulate = Color.WHITE
			button.self_modulate = Color.WHITE if shown else RetroUI.TEXT_DIM
			_icons[data.id].modulate = button.self_modulate
			if available:
				_pulse.append(button)
			_arrows[data.id].hide()
			_levels[data.id].text = "OK" if maxed else "%d JP" % GameManager.get_upgrade_cost(data)
			_levels[data.id].add_theme_color_override("font_color", READY if maxed else GOLD)
			_links[data.id].modulate.a = 1.0 if shown else 0.25
			_links[data.id].default_color = GOLD
			continue
		_arrows[data.id].visible = available
		_arrows[data.id].modulate = color
		if _links.has(data.id):
			var line := _links[data.id]
			line.modulate.a = 1.0 if shown else 0.5
			line.default_color = color
		if data.is_toggleable_feature and maxed:
			var enabled := GameManager.is_feature_enabled(data.id)
			state = "ON" if enabled else "OFF"
			color = READY if enabled else RetroUI.TEXT_DIM
			var badge := _levels[data.id]
			badge.position = Vector2(9, 16)
			badge.add_theme_font_size_override("font_size", 8)
			badge.add_theme_constant_override("outline_size", 3)
		_levels[data.id].text = state
		button.add_theme_stylebox_override("normal", RetroUI.make_card_style(color))
		_levels[data.id].modulate = color if available or maxed else WAITING
	if _selected != null:
		_inspect(_selected if _cards[_selected.id].visible else _root)


func _effect_text(data: UpgradeData, level: int) -> String:
	match data.effect_type:
		"orb_split_chance", "roach_explode_chance", "roach_spawn_orb_chance":
			var chance := roundi(100 * data.effect_value * level)
			var extra := "  /  İki Orb şansı %35" if data.id == "orb_split_chance" and level >= 4 else ""
			return "Tetiklenme şansı   %%%d%s" % [chance, extra]
		"swarm_armor_per_enemy":
			return "Canlı düşman başına %%%.1f   /   Üst sınır %%35" % (level * 1.5)
		"unlock_orb":
			var orb := GameManager.ORBS[int(data.effect_value) - 1]
			return "%d HP   /   %d B   /   %d XP" % [orb.max_hp, orb.byte_reward, orb.xp_reward]
		"orb_count":
			var count := GameManager.max_active_orbs
			var next := "  →  %d" % (count + int(data.effect_value)) if level < data.max_level else ""
			return "Maksimum Orb   %d%s" % [count, next]
		"run_duration":
			var duration := GameManager.max_run_duration
			var next := "  →  %d sn" % (duration + data.effect_value) if level < data.max_level else ""
			return "Bağlantı süresi   %d sn%s" % [duration, next]
		"max_storage":
			return "Depo kapasitesi   " + GameManager.storage_limit_text()
		"magnet_radius":
			return "Mıknatıs yarıçapı   %d px" % GameManager.magnet_radius
		"crit_chance", "crit_damage":
			return "Kritik şansı %d%%   /   Kritik hasar %.2fx" % [roundi(GameManager.crit_chance * 100), GameManager.crit_multiplier]
		"electric_bot_count", "bot_damage", "bot_speed":
			return "Bot %d   /   Sekme %d   /   Hasar %.2f   /   Aralık %.2f sn" % [GameManager.electric_bot_count, GameManager.chain_length, GameManager.electric_damage, GameManager.electric_attack_interval]
		"swarm_count":
			return "Bot sayısı   %d" % GameManager.swarm_count
		"max_shield", "max_hp":
			return "Can %d   /   Kalkan %d" % [GameManager.max_hp, GameManager.max_shield]
		"lifesteal":
			return "Can çalma %%%.1f/sn" % (100 * GameManager.lifesteal_rate)
		"overtime_resist":
			return "Overtime direnci %%%d" % roundi(GameManager.overtime_resistance * 100)
		"hit_area":
			return "Yarıçap %d px" % GameManager.cursor_radius()
	return "Tokat hasarı   %.2f     /     Vuruş aralığı   %.2f sn" % [GameManager.click_damage, GameManager.hold_attack_interval]


func _inspect(data: UpgradeData) -> void:
	_selected = data
	var level: int = GameManager.get_upgrade_level(data.id)
	_title.text = "%s   %d/%d" % [data.title, level, data.max_level]
	_toggle.visible = data.is_toggleable_feature and level > 0
	_description.size = Vector2(526, 32) if data.is_toggleable_feature else Vector2(612, 16)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if data.is_toggleable_feature else TextServer.AUTOWRAP_OFF
	_hint.visible = not data.is_toggleable_feature
	_description.text = data.description
	_hint.text = _effect_text(data, level)
	if data == _root:
		_hint.text += "    /    Sürükle: Gez    •    Tekerlek: Yakınlaştır"
	var cost: String = GameManager.format_bytes(GameManager.get_upgrade_cost(data))
	if data.currency_type == "jp":
		cost = "%d JP" % GameManager.get_upgrade_cost(data)
		_hint.text = "JP sıfırlama ücretsizdir. Byte yükseltmeleri korunur."
		if GameManager.is_choice_locked(data):
			_hint.text = "[Diger secim alindigi icin kilitli — JP Sifirla ile degistir]"
		elif not data.secondary_required_id.is_empty():
			_hint.text = "Gerekenler   /   %s + %s" % [_by_id[data.parent_id].title, _by_id[data.secondary_required_id].title]
	_status.modulate = GOLD
	if _toggle.visible:
		var enabled := GameManager.is_feature_enabled(data.id)
		_status.text = "AKTIF" if enabled else "KAPALI"
		_status.modulate = READY if enabled else WAITING
		_toggle.text = "KAPAT" if enabled else "AC"
	elif level >= data.max_level:
		_status.text = "Maksimum seviye"
	elif GameManager.is_choice_locked(data):
		_status.text = "Seçim kilitli"
	elif not GameManager.is_upgrade_unlocked(data):
		var missing := data.parent_id if GameManager.get_upgrade_level(data.parent_id) == 0 else data.secondary_required_id
		var parent: UpgradeData = _by_id.get(missing)
		var requirement := parent.title if parent != null else data.parent_id
		_status.text = "Önce %s al   ·   %s" % [requirement, cost]
	elif data.currency_type == "byte" and not GameManager.debug_infinite_storage and GameManager.get_upgrade_cost(data) > maxf(GameManager.current_bytes, GameManager.max_storage):
		_status.text = "Depoyu büyüt   ·   %s" % cost
	elif GameManager.can_buy_upgrade(data):
		_status.text = "Satın almak için tıkla   ·   %s" % cost
		_status.modulate = READY
	else:
		_status.text = "Yetersiz %s   ·   %s" % ["JP" if data.currency_type == "jp" else "Byte", cost]


func _buy(data: UpgradeData) -> void:
	_inspect(data)
	if _toggle.visible:
		GameManager.toggle_feature(data.id)
		return
	GameManager.buy_upgrade(data)
