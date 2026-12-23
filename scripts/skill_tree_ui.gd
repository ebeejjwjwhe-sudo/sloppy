extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")

const Art := preload("res://scripts/pixel_art.gd")
const ZOOMS := [0.5, 1.0, 2.0]
var _zoom := 1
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
const LOCKED := Color("485165")
const READY := Color("51cf66")
const MAXED := Color("ffd43b")
const WAITING := Color("c0c9db")
const GOLD := Color("ffd374")

var _window := Control.new()
var _canvas := Control.new()
var _count := Label.new()
var _arrows: Dictionary[String, TextureRect] = {}
var _phase := 0.0
var _root: UpgradeData

var _panel := Panel.new()
var _balance := Label.new()
var _title := Label.new()
var _status := Label.new()
var _description := Label.new()
var _hint := Label.new()
var _toggle := Button.new()
var _starter := Button.new()
var _levels: Dictionary[String, Label] = {}
var _icons: Dictionary[String, TextureRect] = {}
var _cards: Dictionary[String, Button] = {}
var _links: Dictionary[String, Line2D] = {}
var _by_id: Dictionary[String, UpgradeData] = {}
var _selected: UpgradeData


func _ready() -> void:
	_panel.add_theme_stylebox_override("panel", PixelUI.frame(Color("090f1bf5")))
	_panel.size = Vector2(640, 360)
	add_child(_panel)
	_rect(Vector2.ZERO, Vector2(640, 28), Color("171f31"))
	_label(_balance, Vector2(8, 2), Vector2(84, 24), 10)
	_balance.modulate = READY
	_label(_count, Vector2(94, 2), Vector2(60, 24), 10)
	_count.modulate = GOLD
	_nav(Button.new(), "-", 153, 22, _zoom_center.bind(-1))
	_label(_zoom_label, Vector2(180, 2), Vector2(70, 24), 10)
	_nav(Button.new(), "+", 249, 22, _zoom_center.bind(1))
	_nav(Button.new(), "MERKEZ", 276, 96, _center)
	_nav(_reset, "JP SIFIRLA", 377, 128, _respec)
	add_child(_confirm)
	_confirm.one_shot = true
	_confirm.timeout.connect(_cancel)
	_nav(Button.new(), "SLOPDEX", 510, 89, func() -> void: GameManager.is_slopdex_open = true)
	_nav(Button.new(), "X", 604, 26, _close)
	_window.position = Vector2(10, 32)
	_window.size = Vector2(620, 272)
	_window.clip_contents = true
	_panel.add_child(_window)
	_canvas.name = "TreeCanvas"
	_canvas.size = _window.size
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.add_child(_canvas)
	_nav(_starter, "Eksik .cur", 14, 114, GameManager.equip_glove.bind("eksik_cur"))
	_starter.position.y = 278
	_window.draw.connect(_draw_grid)
	_window.gui_input.connect(_navigate)
	_window.mouse_default_cursor_shape = Control.CURSOR_DRAG
	GameManager.xp_changed.connect(_refresh)
	_center()
	_region("KUZEY  /  EKONOMI", Vector2(-184, -232), Color("78f6c3"))
	_region("BATI  /  IMLECLER", Vector2(-270, -130), Color("ffa28a"))
	_region("DOGU  /  BOTLAR", Vector2(170, -130), Color("67d8ff"))
	_region("GUNEY  /  SAVUNMA", Vector2(64, 112), Color("b7aeff"))
	_region("MERKEZ", Vector2(-24, 22), WAITING)

	_rect(Vector2(4, 306), Vector2(632, 52), Color("1b2439"))
	_label(_title, Vector2(14, 308), Vector2(286, 16), 11)
	_label(_status, Vector2(300, 308), Vector2(326, 16), 11)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label(_description, Vector2(14, 324), Vector2(612, 16), 10)
	_description.modulate = Color("d0daef")
	_label(_hint, Vector2(14, 340), Vector2(612, 15), 10)
	_nav(_toggle, "", 548, 78, func() -> void: GameManager.toggle_feature(_selected.id))
	_toggle.position.y = 329
	_toggle.hide()
	_hint.modulate = Color("86b6cf")
	for data in GameManager.get_upgrades():
		_by_id[data.id] = data
		if data.parent_id.is_empty():
			_root = data
	for data: UpgradeData in _by_id.values():
		_add_card(data)
	GameManager.skill_tree_changed.connect(_set_open)
	GameManager.storage_changed.connect(_on_storage_changed)
	GameManager.upgrades_changed.connect(_refresh)
	GameManager.glove_changed.connect(_refresh.unbind(1))
	_set_open(GameManager.is_skill_tree_open)


func _nav(button: Button, caption: String, x: int, width: int, action: Callable) -> void:
	PixelUI.button(button)
	button.add_theme_font_size_override("font_size", 10)
	button.clip_text = true
	button.position = Vector2(x, 3)
	button.text = caption
	button.size = Vector2(width, 22)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	_panel.add_child(button)


func _rect(pos: Vector2, extent: Vector2, color: Color) -> void:
	var rect := Panel.new()
	rect.position = pos
	rect.size = extent
	rect.add_theme_stylebox_override("panel", PixelUI.frame(color))
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(rect)


func _label(label: Label, pos: Vector2, extent: Vector2, font_size: int) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.clip_text = true
	label.position = pos
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(label)
	label.size = extent


func _draw_grid() -> void:
	for x in range(6, 620, 16):
		for y in range(8, 272, 16):
			_window.draw_rect(Rect2(x, y, 2, 2), Color("182437"))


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
	_zoom = 1
	_zoom_at(0, _window.size / 2)


func _zoom_center(step: int) -> void:
	_zoom_at(step, _window.size / 2)


func _zoom_at(step: int, focus: Vector2) -> void:
	var point := (focus - _canvas.position) / _canvas.scale
	_zoom = clampi(_zoom + step, 0, 2)
	_canvas.scale = Vector2.ONE * ZOOMS[_zoom]
	_canvas.position = focus - point * _canvas.scale
	_zoom_label.text = "Zoom: %.1fx" % ZOOMS[_zoom]
	for label in _regions:
		label.add_theme_font_size_override("font_size", 19 if _zoom == 0 else 11)
	for id in _levels:
		var badge := _levels[id]
		if _by_id[id].currency_type != "jp":
			badge.visible = _zoom > 0 or _by_id[id].is_toggleable_feature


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
	button.draw_colored_polygon(points, Color("35174e"))
	button.draw_polyline(points, GOLD, 3)


func _add_card(data: UpgradeData) -> void:
	var jp := data.currency_type == "jp"
	var parent: UpgradeData = _by_id.get(data.parent_id)
	if parent != null:
		var line := Line2D.new()
		var a := parent.tree_position
		var b := data.tree_position
		line.points = PackedVector2Array([a, b])
		# Eski bölgeler arası önkoşulları kartların çevresinden geçir.
		match data.id:
			"block_kayan_0101":
				line.points = PackedVector2Array([a, Vector2(-40, -114), b])
			"roach_spawn_orb_chance":
				line.points = PackedVector2Array([a, Vector2(-444, 114), Vector2(-444, -266), Vector2(284, -266), b])
			"jp_pulse_bolts":
				line.points = PackedVector2Array([a, Vector2(248, -30), Vector2(328, -30), b])
			"swarm_armor_per_enemy":
				line.points = PackedVector2Array([a, Vector2(132, 230), Vector2(132, 290), b])
			"run_duration":
				line.points = PackedVector2Array([a, Vector2(-26, -30), Vector2(-26, 80), b])
			"swarm_it":
				line.points = PackedVector2Array([a, Vector2(-182, -104), Vector2(182, -104), b])
			"ps2_mouse_kiri":
				line.points = PackedVector2Array([a, Vector2(-102, 94), Vector2(112, 94), b])
			"glove_end_task":
				line.points = PackedVector2Array([a, Vector2(-184, 80), Vector2(-184, 194), b])
			"anne_terligi":
				line.points = PackedVector2Array([a, Vector2(-178, 30), Vector2(-270, 30), b])
			"jp_chain_overload":
				line.points = PackedVector2Array([a, Vector2(249, 32), b])
			"max_shield":
				line.points = PackedVector2Array([a, Vector2(122, 174), b])
		line.width = 3 if jp else 2
		line.z_index = 0
		line.show_behind_parent = true
		_canvas.add_child(line)
		_links[data.id] = line
		if jp:
			var border := Line2D.new()
			border.points = line.points
			border.width = 7
			border.default_color = Color("672994")
			border.show_behind_parent = true
			line.add_child(border)

	var button := Button.new()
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
	elif data.effect_type == "unlock_glove":
		var glove := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if glove != null:
			path = glove.sprite_path
	elif data.effect_type in ["companion_ps2", "companion_twitch_mod"]:
		path = "res://assets/sprites/gloves/%s.png" % data.id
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
		var frame := PixelUI.frame(Color("21142f"), GOLD)
		frame.set_border_width_all(1)
		frame.set_corner_radius_all(0)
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
	_starter.text = "Eksik .cur TAKILI" if GameManager.equipped_glove_id == "eksik_cur" else "Imlec: Eksik .cur"
	_balance.text = GameManager.format_bytes(GameManager.current_bytes)
	_count.text = "JP: %d" % GameManager.available_jp
	_pulse.clear()
	for data: UpgradeData in _by_id.values():
		var level := GameManager.get_upgrade_level(data.id)
		var locked := not GameManager.is_upgrade_unlocked(data)
		var shown := GameManager.debug_reveal_all_upgrades or level > 0 or not locked
		var button := _cards[data.id]
		button.modulate.a = 1.0 if shown else 0.38
		var maxed := level >= data.max_level
		var available := GameManager.can_buy_upgrade(data)
		var color := LOCKED if locked else Color("586580")
		var state := str(level)
		if maxed:
			color = MAXED
			state = "★"
		elif available:
			color = NEW if level == 0 else READY
		if data.currency_type == "jp":
			button.modulate = Color.WHITE
			button.self_modulate = Color.WHITE if shown else Color("827792")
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
		var wearable := data.effect_type == "unlock_glove" and level > 0
		var equipped := wearable and data.id == "glove_" + GameManager.equipped_glove_id
		if equipped:
			state = "✓"
		if _links.has(data.id):
			var line := _links[data.id]
			line.modulate.a = 1.0 if shown else 0.35
			line.default_color = color
		if data.is_toggleable_feature and maxed:
			var enabled := GameManager.is_feature_enabled(data.id)
			state = "ON" if enabled else "OFF"
			color = READY if enabled else Color("9aa5b5")
			var badge := _levels[data.id]
			badge.position = Vector2(9, 16)
			badge.add_theme_font_size_override("font_size", 8)
			badge.add_theme_constant_override("outline_size", 3)
		_levels[data.id].text = state
		PixelUI.button(button, color, Color("121a2b").lerp(color, 0.11))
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
			return "Canlı böcek başına   %%%d   /   Ek zırh en fazla %%45   /   Toplam sınır %%75" % (level * 2)
		"orb_count":
			var count := GameManager.max_active_orbs
			var next := "  →  %d" % (count + int(data.effect_value)) if level < data.max_level else ""
			return "Maksimum Orb   %d%s" % [count, next]
		"orb_respawn":
			var delay := GameManager.orb_respawn_time
			var next := "  →  %.2f sn" % maxf(0.25, delay - data.effect_value) if level < data.max_level else ""
			return "Yeniden doğma   %.2f sn%s" % [delay, next]
		"max_storage":
			return "Depo kapasitesi   " + GameManager.storage_limit_text()
		"run_duration":
			return "Tur süresi   %.1f sn" % GameManager.max_run_duration
		"magnet_radius", "magnet_power":
			return "Mıknatıs yarıçapı   %d px" % GameManager.magnet_radius
		"crit_chance", "crit_damage", "ai_font_crit":
			return "Kritik şansı   %d%%     /     Kritik hasar   %.2fx     /     AI Font   %d" % [
				roundi(GameManager.crit_chance * 100), GameManager.crit_multiplier, GameManager.ai_font_crit_level]
		"slop_luck":
			return "Slop şansı   %.2fx" % GameManager.slop_luck
		"double_drop":
			return "Çift Byte şansı   %d%%" % roundi(GameManager.double_drop_chance * 100)
		"electric_bot_count", "chain_length", "chain_range_pct", "electric_damage_pct":
			return "Elektrik botu   %d     /     Sekme   %d     /     Menzil   %.2f px     /     Hasar   %.2f" % [
				GameManager.electric_bot_count, GameManager.chain_length, GameManager.chain_range, GameManager.electric_damage]
		"swarm_count":
			return "Bot sayısı   %d" % GameManager.swarm_count
		"max_shield", "shield_regen":
			return "Kalkan   %d SHD     /     Yenileme   +%d SHD / 9 sn" % [GameManager.max_shield, GameManager.shield_regen_amount]
		"orb_lifesteal", "roach_lifesteal":
			return "Orb başına +%.1f HP     /     Böcek başına +%.1f HP" % [GameManager.lifesteal_per_break, GameManager.roach_lifesteal]
		"overtime_resist":
			return "Overtime direnci   %%%d     /     Üst sınır %%75" % roundi(GameManager.overtime_resistance * 100)
		"anne_terligi":
			return "Temas +%d px     /     Alan hasarı %%%d" % [10 * level, 25 + 15 * level if level > 0 else 0]
		"double_tap":
			return "1,3 sn içinde lekeye tıkla     /     +%d B     /     2,5 sn boyunca +%%%d hız" % [2 * level, 20 * level]
		"pecete_ganimet":
			return "Böcek başına +%d B     /     Havada ezersen toplam ödül ikiye katlanır" % level
		"max_hp_pct", "damage_reduction", "hp_regen":
			return "Can   %d HP     /     Yenileme   %.1f HP/sn     /     Hasar azaltma   %%%d" % [
				GameManager.max_hp, GameManager.hp_regen, roundi(GameManager.damage_reduction * 100)]
	return "Tokat hasarı   %.2f     /     Vuruş aralığı   %.2f sn" % [GameManager.click_damage, GameManager.hold_attack_interval]


func _inspect(data: UpgradeData) -> void:
	_selected = data
	var level: int = GameManager.get_upgrade_level(data.id)
	_title.text = "%s   %d/%d" % [data.title, level, data.max_level]
	if data.effect_type == "unlock_special_enemy":
		_title.text += "   ·   %d sn" % SpecialEnemy.INTERVALS[int(data.effect_value) - 1]
	_toggle.visible = data.is_toggleable_feature and level > 0
	_description.size = Vector2(526, 32) if data.is_toggleable_feature else Vector2(612, 16)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if data.is_toggleable_feature else TextServer.AUTOWRAP_OFF
	_hint.visible = not data.is_toggleable_feature
	_description.text = data.description
	_hint.text = _effect_text(data, level)
	if data == _root:
		_hint.text += "    /    Sürükle: Gez    •    Tekerlek: Yakınlaştır"
	if data.effect_type == "unlock_glove":
		var item := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if item != null:
			_hint.text = "Imlec  /  Hasar x%.2f   Aralik x%.2f   Alan x%.2f   Kritik +%d%%   Kritik hasar +%.2fx   Byte +%d%%" % [
				item.damage_mult, item.interval_mult, item.aoe_radius_mult, roundi(item.crit_chance_bonus * 100),
				item.crit_damage_bonus, roundi(item.byte_mult_bonus * 100)]
	elif data.effect_type == "companion_ps2":
		_hint.text = "Yardimcilar   /   En yakın hedefe saldırır. Her seviyede daha hızlı ve güçlü vurur."
	elif data.effect_type == "companion_twitch_mod":
		_hint.text = "Yardimcilar   /   Canı en yüksek hedefe saldırır. Her seviyede daha hızlı ve güçlü vurur."
	var cost: String = GameManager.format_bytes(GameManager.get_upgrade_cost(data))
	if data.currency_type == "jp":
		cost = "%d JP" % GameManager.get_upgrade_cost(data)
		_hint.text = "JP sıfırlama ücretsizdir. Byte yükseltmeleri korunur."
		if data.id == "jp_pulse_bolts":
			_hint.text = "Her üçüncü vuruşta %d mermi   /   Mermi başına %%75 hasar" % (level + 1 if level else 0)
		if GameManager.is_choice_locked(data):
			_hint.text = "[Diger secim alindigi icin kilitli — JP Sifirla ile degistir]"
		elif not data.secondary_required_id.is_empty():
			_hint.text = "Gerekenler   /   %s + %s" % [_by_id[data.parent_id].title, _by_id[data.secondary_required_id].title]
	_status.modulate = GOLD
	if data.effect_type == "unlock_glove" and level > 0:
		var glove := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if glove != null:
			_description.text = glove.description
			_status.text = "[TAKILI]" if glove.id == GameManager.equipped_glove_id else "[Tikla: Tak]"
			_status.modulate = glove.accent_color
	elif _toggle.visible:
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
	if data.effect_type == "unlock_glove" and GameManager.get_upgrade_level(data.id) > 0:
		GameManager.equip_glove(data.id.trim_prefix("glove_"))
		return
	GameManager.buy_upgrade(data)
