extends CanvasLayer

const Art := preload("res://scripts/pixel_art.gd")
const ZOOMS := [0.22, 0.5, 1.0, 1.5]
const DESKTOP := Color("12565c")
const CARD := Vector2(80, 58)
const ICON := 32.0
var _zoom := 2
var _drag := false
var _panning := false
var _down: Vector2
var _start: Vector2
var _zoom_label := Label.new()
var _reset := Button.new()
var _confirm := Timer.new()
var _regions: Array[Label] = []
const Icons := preload("res://scripts/upgrade_icons.gd")
const NEW := Color("339af0")
const READY := RetroUI.ACCENT_GREEN
const MAXED := RetroUI.ACCENT_AMBER
const WAITING := RetroUI.TEXT_LIGHT
const GOLD := RetroUI.ACCENT_AMBER
const CORE := Color("66fff0")
const UNKNOWN := "unknown"
## Kök kartın çocukları hangi bölgeye ait.
const BRANCHES := {
	"SALDIRI": ["attack_speed", "finger_7", "crit_chance", "jp_rage_unlock"],
	"EKONOMI": ["storage_capacity", "slop_farm"],
	"BOTLAR": ["swarm_bots", "guard"],
	"SAVUNMA": ["max_hp"],
}

var _window := Control.new()
var _canvas := Control.new()
var _count := Label.new()
var _names: Dictionary[String, Label] = {}
var _hover := ""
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
var _textures: Dictionary[String, Texture2D] = {}
var _mystery: Texture2D = Icons.texture(UNKNOWN)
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
	var bar := RetroUI.dress_window(toolbar, "MASAUSTU - Yetenekler", true)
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
	_label(_top, _balance, Vector2(0, 0), Vector2(78, 22), 10)
	_balance.add_theme_color_override("font_color", READY)
	_label(_top, _count, Vector2(82, 0), Vector2(80, 22), 9)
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
	_place_regions()
	GameManager.prestige_changed.connect(_refresh.unbind(1))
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
	_window.draw_rect(Rect2(Vector2.ZERO, _window.size), DESKTOP)
	for y in range(0, int(_window.size.y), 4):
		_window.draw_rect(Rect2(0, y, _window.size.x, 1), Color(0, 0, 0, 0.07))


func _place_regions() -> void:
	var tints := {"SALDIRI": RetroUI.ACCENT_RED.lightened(0.25), "EKONOMI": READY, "BOTLAR": GOLD, "SAVUNMA": RetroUI.TEXT_LIGHT}
	for caption: String in BRANCHES:
		var sum := Vector2.ZERO
		var reach := 0.0
		for data: UpgradeData in _by_id.values():
			var head := data
			while _by_id.has(head.parent_id) and _by_id[head.parent_id] != _root:
				head = _by_id[head.parent_id]
			if head.id in BRANCHES[caption]:
				sum += data.tree_position
				reach = maxf(reach, data.tree_position.length())
		_region(caption, sum.normalized() * (reach + 72.0) - Vector2(34, 8), tints[caption])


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
		label.add_theme_font_size_override("font_size", 40 if _zoom == 0 else (20 if _zoom == 1 else 13))
	for id in _names:
		_names[id].visible = _zoom > 1
		_levels[id].visible = _zoom > 1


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
			_set_hover(hovered.id if hovered != null else "")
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


func _set_hover(id: String) -> void:
	if id == _hover:
		return
	for key: String in [_hover, id]:
		if _cards.has(key):
			_cards[key].queue_redraw()
	_hover = id


# Kart = masaustu kisayolu. Secilince Windows'taki gibi mavi boyanir.
func _draw_card(data: UpgradeData) -> void:
	var button := _cards[data.id]
	var level := GameManager.get_upgrade_level(data.id)
	var maxed := level >= data.max_level
	var left := (CARD.x - ICON) * 0.5
	var tint := _tint(data)
	if GameManager.can_buy_upgrade(data):
		var glow := 0.20 + 0.14 * sin(_phase)
		button.draw_rect(Rect2(left - 5, -3, ICON + 10, ICON + 6), Color(tint, glow))
		button.draw_rect(Rect2(left - 5, -3, ICON + 10, ICON + 6), tint, false, 1)
	if data.id == _hover:
		button.draw_rect(Rect2(left - 5, -3, ICON + 10, ICON + 6), Color("ffffff44"))
		button.draw_rect(Rect2(1, ICON + 4, CARD.x - 2, 21), Color("0a2a9c"))
		button.draw_dashed_line(Vector2(1, ICON + 4), Vector2(CARD.x - 1, ICON + 4), Color.WHITE, 1, 2)
		button.draw_dashed_line(Vector2(1, ICON + 25), Vector2(CARD.x - 1, ICON + 25), Color.WHITE, 1, 2)
	if maxed and not data.is_toggleable_feature:
		button.draw_rect(Rect2(left - 3, -2, ICON + 6, ICON + 4), Color(MAXED, 0.8), false, 1)


# Kisayol oku: yalnizca alinabilecek kartlarda gorunur.
func _draw_mark(mark: Control, data: UpgradeData) -> void:
	if not GameManager.can_buy_upgrade(data):
		return
	mark.draw_rect(Rect2(0, 0, 10, 10), RetroUI.INK_BLACK)
	mark.draw_rect(Rect2(1, 1, 8, 8), Color.WHITE)
	var tint := _tint(data).darkened(0.25)
	mark.draw_line(Vector2(3, 7), Vector2(7, 3), tint, 1.6)
	mark.draw_polyline(PackedVector2Array([Vector2(3.5, 2.7), Vector2(7.3, 2.7), Vector2(7.3, 6.5)]), tint, 1.6)


func _tint(data: UpgradeData) -> Color:
	match data.currency_type:
		"jp":
			return GOLD
		"core":
			return CORE
	return NEW if GameManager.get_upgrade_level(data.id) == 0 else READY


func _add_card(data: UpgradeData) -> void:
	var special := data.currency_type != "byte"
	var parent: UpgradeData = _by_id.get(data.parent_id)
	var lift := Vector2(0, ICON * 0.5 - CARD.y * 0.5)
	if parent != null:
		var line := Line2D.new()
		line.points = PackedVector2Array([parent.tree_position + lift, data.tree_position + lift])
		line.width = 3 if special else 2
		line.show_behind_parent = true
		_canvas.add_child(line)
		_links[data.id] = line

	var button := Button.new()
	button.flat = true
	button.z_index = 1
	button.size = CARD
	button.position = data.tree_position - CARD / 2
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.draw.connect(_draw_card.bind(data))
	_canvas.add_child(button)
	_cards[data.id] = button
	var icon := TextureRect.new()
	_textures[data.id] = Art.texture(GameManager.ORBS[int(data.effect_value) - 1].sprite_path) if data.effect_type == "unlock_orb" else Icons.texture(data.id)
	icon.texture = _textures[data.id]
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size = Vector2(ICON, ICON)
	icon.position = Vector2((CARD.x - ICON) * 0.5, 0)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)
	_icons[data.id] = icon
	var mark := Control.new()
	mark.position = Vector2(icon.position.x - 2, ICON - 9)
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.draw.connect(_draw_mark.bind(mark, data))
	button.add_child(mark)
	button.draw.connect(mark.queue_redraw)
	var caption := Label.new()
	caption.text = data.title
	caption.position = Vector2(1, ICON + 4)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.max_lines_visible = 2
	caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 8)
	caption.add_theme_constant_override("line_spacing", -2)
	caption.add_theme_constant_override("outline_size", 3)
	caption.add_theme_color_override("font_outline_color", Color("06282b"))
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(caption)
	caption.size = Vector2(CARD.x - 2, 21)
	_names[data.id] = caption
	var badge := Label.new()
	badge.position = Vector2(icon.position.x + ICON - 13, ICON - 11)
	badge.size = Vector2(30, 12)
	badge.add_theme_font_size_override("font_size", 8)
	badge.add_theme_constant_override("outline_size", 4)
	badge.add_theme_color_override("font_outline_color", RetroUI.INK_BLACK)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(badge)
	_levels[data.id] = badge


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta * 4.0, TAU)
	for data: UpgradeData in _by_id.values():
		if _cards[data.id].visible and GameManager.can_buy_upgrade(data):
			_cards[data.id].queue_redraw()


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
	_count.text = "JP:%d  CEK:%d" % [GameManager.available_jp, GameManager.boss_cores]
	for data: UpgradeData in _by_id.values():
		var level := GameManager.get_upgrade_level(data.id)
		var locked := not GameManager.is_upgrade_unlocked(data)
		var shown := GameManager.debug_reveal_all_upgrades or level > 0 or not locked
		# Sis: açık kartların bir sonrası "?" görünür, daha ötesi gizlidir.
		var hinted := shown or _is_near(data)
		var button := _cards[data.id]
		button.visible = hinted
		button.queue_redraw()
		if _links.has(data.id):
			_links[data.id].visible = hinted
			_links[data.id].default_color = Color(_tint(data) if level > 0 or GameManager.can_buy_upgrade(data) else Color.WHITE, 0.75 if level > 0 else 0.25)
		var secret := hinted and not shown and not _peek(data)
		_icons[data.id].texture = _mystery if secret else _textures[data.id]
		_icons[data.id].modulate = Color.WHITE if shown else Color(0.55, 0.65, 0.68, 0.75)
		_names[data.id].text = "???" if secret else data.title
		_names[data.id].modulate = Color.WHITE if shown else Color(1, 1, 1, 0.5)
		var maxed := level >= data.max_level
		var state := "%d/%d" % [level, data.max_level] if shown else ("v%d" % (data.min_prestige + 1) if GameManager.prestige < data.min_prestige else "")
		var color := WAITING
		if data.is_toggleable_feature and maxed:
			var enabled := GameManager.is_feature_enabled(data.id)
			state = "ON" if enabled else "OFF"
			color = READY if enabled else RetroUI.TEXT_DIM
		elif maxed:
			state = "MAX"
			color = MAXED
		elif shown and data.currency_type != "byte":
			state = ("%d CK" if data.currency_type == "core" else "%d JP") % GameManager.get_upgrade_cost(data)
			color = _tint(data)
		elif GameManager.can_buy_upgrade(data):
			color = READY
		_levels[data.id].text = state
		_levels[data.id].modulate = color
	if _selected != null:
		_inspect(_selected if _cards[_selected.id].visible else _root)


## Bir önceki kartı alınmış ama sürümü (Boss) yetmeyen kartlar ne olduklarını gösterir.
func _peek(data: UpgradeData) -> bool:
	return data.parent_id.is_empty() or GameManager.get_upgrade_level(data.parent_id) > 0


func _is_near(data: UpgradeData) -> bool:
	var parent: UpgradeData = _by_id.get(data.parent_id)
	return parent == null or GameManager.get_upgrade_level(parent.id) > 0 or GameManager.is_upgrade_unlocked(parent)


func _effect_text(data: UpgradeData, _level: int) -> String:
	var g := GameManager
	match data.effect_type:
		"dmg_flat", "dmg_pct", "dmg_mult":
			return "El hasari   %d" % roundi(g.click_damage)
		"attack_speed":
			return "Vurus araligi   %.2f sn   (saniyede %.1f vurus)" % [g.hold_attack_interval, 1.0 / g.hold_attack_interval]
		"unlock_orb":
			var orb: SlopObjectData = g.ORBS[int(data.effect_value) - 1]
			return "%d HP   /   %s   /   %d XP" % [orb.max_hp * g.orb_scale, g.format_bytes(orb.byte_reward * g.reward_scale), orb.xp_reward]
		"orb_count":
			return "Sahnedeki orb   %d" % g.max_active_orbs
		"orb_respawn":
			return "Orb gelme suresi   %.2f sn" % g.orb_respawn_time
		"storage":
			return "Canta   %s   →   her seviye x2.2" % g.storage_limit_text()
		"byte_pct", "byte_mult":
			return "Toplam Byte carpani   x%.2f" % g.byte_multiplier
		"crit_chance", "crit_damage":
			return "Kritik sansi %%%d   /   Kritik hasar x%.2f" % [roundi(g.crit_chance * 100), g.crit_multiplier]
		"max_hp", "max_shield":
			return "Can %d   /   Kalkan %d" % [g.max_hp, g.max_shield]
		"drain":
			return "Can akisi -%%%d   /   su an basta %.1f/sn" % [roundi(g.drain_resist * 100), g.BASE_DRAIN * g.pressure * (1.0 - g.drain_resist)]
		"interns", "intern_dmg", "intern_speed":
			return "Stajyer %d   /   Hasar %d   /   Aralik %.2f sn" % [g.swarm_count, g.swarm_damage, g.swarm_interval]
		"reply_bots", "bot_damage", "bot_speed", "chain":
			return "Bot %d   /   Mail %d hedefe   /   Hasar %d   /   Aralik %.2f sn" % [g.electric_bot_count, g.chain_length + 1, g.electric_damage, g.electric_attack_interval]
		"turret", "turret_rate":
			return "%d mermi   /   %.2f sn arayla" % [int(g.stat("turret")), 1.7 / (1.0 + g.stat("turret_rate"))]
		"bot_all", "bot_mult":
			return "Bot hasar carpani   x%.2f" % g.bot_power
		"passive":
			return "Turda saniyede   %s" % g.format_bytes(g.stat("passive") * g.get_current_orb_base_byte() * g.byte_multiplier)
		"guard", "guard_dmg", "guard_speed", "guard_multi":
			return "Dayi %d   /   Terlik %d   /   Hasar %d   /   Aralik %.2f sn" % [int(g.stat("guard")), 1 + int(g.stat("guard_multi")), g.guard_damage, g.guard_interval]
		"slop_luck":
			return "Nadir esya sansi   x%.2f   (her Boss +%%%d)" % [g.slop_luck, roundi(g.LUCK_PER_BOSS * 100)]
		"hit_area":
			return "Vurus yaricapi   %d px" % g.cursor_radius()
		"heal_kill", "heal_orb", "shield_kill", "recoil", "revive", "flag", "unlock_chaos_pack":
			return ""
	return "Su anki toplam   +%%%d" % roundi(g.stat(data.effect_type) * 100)


func _inspect(data: UpgradeData) -> void:
	_selected = data
	var shown_text := GameManager.debug_reveal_all_upgrades or _peek(data)
	if not shown_text:
		var before: UpgradeData = _by_id.get(data.parent_id)
		_title.text = "???"
		_description.text = "Once '%s' kartini al." % (before.title if before != null else "?")
		_hint.text = ""
		_status.text = ""
		_toggle.hide()
		return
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
	if data.currency_type == "core":
		cost = "%d CEKIRDEK" % GameManager.get_upgrade_cost(data)
		_hint.text = "Cekirdek yalnizca Boss keserek kazanilir."
	elif data.currency_type == "jp":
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
	elif GameManager.prestige < data.min_prestige:
		_status.text = "%d. Boss'u kes (SLOP v%d.0)" % [data.min_prestige, data.min_prestige + 1]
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
		_status.text = "Yetersiz %s   ·   %s" % [{"jp": "JP", "core": "Cekirdek"}.get(data.currency_type, "Byte"), cost]


func _buy(data: UpgradeData) -> void:
	_inspect(data)
	if _toggle.visible:
		GameManager.toggle_feature(data.id)
		return
	GameManager.buy_upgrade(data)
