extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")

const Art := preload("res://scripts/pixel_art.gd")
const CARD := Vector2(190, 52)
const MARGIN := Vector2(9, 7)
const LOCKED := Color("485165")
const READY := Color("69f5ad")
const MAXED := Color("74bfff")
const WAITING := Color("c0c9db")
const GOLD := Color("ffd374")

var _window := Control.new()
var _canvas := Control.new()
var _bounds := Rect2()
var _dragging := false
var _moved := false
var _press_position := Vector2.ZERO
var _press_offset := Vector2.ZERO
var _root: UpgradeData

var _panel := Panel.new()
var _balance := Label.new()
var _title := Label.new()
var _status := Label.new()
var _description := Label.new()
var _hint := Label.new()
var _cards: Dictionary[String, Button] = {}
var _links: Dictionary[String, Line2D] = {}
var _by_id: Dictionary[String, UpgradeData] = {}
var _selected: UpgradeData


func _ready() -> void:
	_panel.add_theme_stylebox_override("panel", PixelUI.frame(Color("090f1bf5")))
	_panel.size = Vector2(640, 360)
	add_child(_panel)
	_rect(Vector2.ZERO, Vector2(640, 54), Color("171f31"))
	var heading := Label.new()
	_label(heading, Vector2(12, 4), Vector2(185, 23), 13)
	heading.text = "MEME SKILL TREE"
	_label(_balance, Vector2(12, 28), Vector2(185, 24), 13)
	_balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_balance.modulate = READY
	var close := Button.new()
	PixelUI.button(close)
	close.text = "X"
	close.focus_mode = Control.FOCUS_NONE
	close.position = Vector2(208, 12)
	close.size = Vector2(32, 30)
	close.pressed.connect(_close)
	_panel.add_child(close)

	var center := Button.new()
	PixelUI.button(center)
	center.text = "ORTALA"
	center.focus_mode = Control.FOCUS_NONE
	center.position = Vector2(504, 12)
	center.size = Vector2(126, 32)
	center.add_theme_font_size_override("font_size", 13)
	center.pressed.connect(_center)
	_panel.add_child(center)

	_window.position = Vector2(4, 54)
	_window.size = Vector2(632, 198)
	_window.clip_contents = true
	_window.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_panel.add_child(_window)
	_canvas.name = "TreeCanvas"
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.add_child(_canvas)

	_rect(Vector2(8, 254), Vector2(624, 100), Color("1b2439"))
	_label(_title, Vector2(20, 258), Vector2(306, 24), 15)
	_label(_status, Vector2(326, 258), Vector2(294, 24), 13)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label(_description, Vector2(20, 282), Vector2(600, 44), 14)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.modulate = Color("d0daef")
	_label(_hint, Vector2(20, 328), Vector2(600, 20), 12)
	_hint.modulate = Color("86b6cf")
	for data in GameManager.get_upgrades():
		_by_id[data.id] = data
		if data.required_upgrade_id.is_empty():
			_root = data
	for data: UpgradeData in _by_id.values():
		_add_card(data)
	GameManager.hardware_map_unlocked.connect(_show_unlock)
	GameManager.skill_tree_changed.connect(_set_open)
	GameManager.storage_changed.connect(_on_storage_changed)
	GameManager.upgrades_changed.connect(_refresh)
	GameManager.glove_changed.connect(_refresh.unbind(1))
	_set_open(GameManager.is_skill_tree_open)


func _rect(pos: Vector2, extent: Vector2, color: Color) -> void:
	var rect := Panel.new()
	rect.position = pos
	rect.size = extent
	rect.add_theme_stylebox_override("panel", PixelUI.frame(color))
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(rect)


func _label(label: Label, pos: Vector2, extent: Vector2, font_size: int) -> void:
	label.position = pos
	label.size = extent
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	_panel.add_child(label)


func _add_card(data: UpgradeData) -> void:
	var parent: UpgradeData = _by_id.get(data.required_upgrade_id)
	if parent != null:
		var line := Line2D.new()
		var start := parent.tree_position + CARD * 0.5
		var end := data.tree_position + CARD * 0.5
		var mid := (start.x + end.x) * 0.5
		line.points = PackedVector2Array([start, Vector2(mid, start.y), Vector2(mid, end.y), end])
		if parent.effect_type == "unlock_glove":
			var fork := (start.y + end.y) * 0.5
			line.points = PackedVector2Array([start, Vector2(start.x, fork), Vector2(end.x, fork), end])
		line.width = 3.0
		line.show_behind_parent = true
		_canvas.add_child(line)
		_links[data.id] = line

	var button := Button.new()
	button.position = data.tree_position
	button.size = CARD
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 12)
	button.mouse_entered.connect(_inspect.bind(data))
	_canvas.add_child(button)
	_cards[data.id] = button
	var path := ""
	if data.effect_type == "unlock_glove":
		var glove := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if glove != null:
			path = glove.sprite_path
	elif data.effect_type in ["companion_ps2", "companion_twitch_mod"]:
		path = "res://assets/sprites/gloves/%s.png" % data.id
	if not path.is_empty():
		var icon := TextureRect.new()
		icon.texture = Art.texture(path)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.position = Vector2(10, 23)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)


func _close() -> void:
	GameManager.is_skill_tree_open = false


func _exit_tree() -> void:
	_close()


func _set_open(open: bool) -> void:
	visible = open
	_dragging = false
	if open:
		_selected = _root
		_refresh()
		_center()


func _center() -> void:
	_canvas.position = ((_window.size - CARD) * 0.5 - _root.tree_position).round()
	_inspect(_root)


func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventMouse:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if not _window.get_global_rect().has_point(event.position):
				return
			_dragging = true
			_moved = false
			_press_position = event.position
			_press_offset = _canvas.position
		elif _dragging:
			_dragging = false
			if not _moved and _press_position.distance_to(event.position) < 5.0:
				for id in _cards:
					var card := _cards[id]
					if card.visible and card.get_global_rect().has_point(_press_position) and card.get_global_rect().has_point(event.position):
						_buy(_by_id[id])
						break
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _dragging:
		var offset: Vector2 = event.position - _press_position
		if _moved or offset.length() >= 5.0:
			_moved = true
			var origin := (_window.size - CARD) * 0.5 - _root.tree_position
			var low := (_window.size - _bounds.end - MARGIN).min(origin)
			var high := (MARGIN - _bounds.position).max(origin)
			_canvas.position = (_press_offset + offset).clamp(low, high).round()
		get_viewport().set_input_as_handled()


func _show_unlock() -> void:
	_status.text = "DONANIM [M] açıldı!"
	_status.modulate = READY


func _on_storage_changed(_current: float, _capacity: float) -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	_balance.text = "%s / %s" % [GameManager.format_bytes(GameManager.current_bytes), GameManager.format_bytes(GameManager.max_storage)]
	_bounds = Rect2(_root.tree_position, CARD)
	for data: UpgradeData in _by_id.values():
		var level: int = GameManager.get_upgrade_level(data.id)
		var locked: bool = not GameManager.is_upgrade_unlocked(data)
		var shown := level > 0 or not locked
		if data.effect_type == "unlock_hardware_map" and GameManager.is_hardware_map_unlocked and level == 0:
			shown = false
		_cards[data.id].visible = shown
		if _links.has(data.id):
			_links[data.id].visible = shown and not locked
		if not shown:
			continue
		_bounds = _bounds.merge(Rect2(data.tree_position, CARD))
		var maxed := level >= data.max_level
		var available: bool = GameManager.can_buy_upgrade(data)
		var color := WAITING
		var price: String = GameManager.format_bytes(GameManager.get_upgrade_cost(data))
		if locked and not maxed:
			color = LOCKED
			price = "Kilitli"
		elif maxed:
			color = MAXED
			price = "MAKS"
		elif available:
			color = READY
		var wearable := data.effect_type == "unlock_glove" and level > 0
		var equipped := wearable and data.id == "glove_" + GameManager.equipped_glove_id
		if wearable:
			color = GOLD if equipped else MAXED
			price = "TAKILI" if equipped else "TAK"
		if _links.has(data.id):
			_links[data.id].default_color = color
		var button := _cards[data.id]
		button.text = "%s\n%d/%d   ·   %s" % [data.title, level, data.max_level, price]
		if wearable:
			button.text = data.title + "\n" + price
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if available or (wearable and not equipped) else Control.CURSOR_ARROW
		PixelUI.button(button, color, Color("121a2b").lerp(color, 0.11))
		button.add_theme_color_override("font_color", WAITING if locked else color)
		button.add_theme_color_override("font_hover_color", Color.WHITE)
	if _selected != null:
		_inspect(_selected)


func _inspect(data: UpgradeData) -> void:
	_selected = data
	var level: int = GameManager.get_upgrade_level(data.id)
	_title.text = "%s   %d/%d" % [data.title, level, data.max_level]
	_description.text = data.description
	_hint.text = "Gezmek için sürükle     /     Satın almak için karta tıkla"
	if data.effect_type == "unlock_glove":
		var item := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if item != null:
			_hint.text = "Eldivenler   /   Hasar +%s    Hız %+d%%    Kritik +%d%%    Kritik hasar +%.2fx    Byte +%d%%" % [
				String.num(item.damage_bonus, 1), roundi(item.attack_speed_bonus * 100.0),
				roundi(item.crit_chance_bonus * 100.0), item.crit_damage_bonus, roundi(item.byte_mult_bonus * 100.0)]
	elif data.effect_type == "companion_ps2":
		_hint.text = "Eldivenler   /   En yakın hedefe saldırır. Her seviyede daha hızlı ve güçlü vurur."
	elif data.effect_type == "companion_twitch_mod":
		_hint.text = "Eldivenler   /   Canı en yüksek hedefe saldırır. Her seviyede daha hızlı ve güçlü vurur."
	var cost: String = GameManager.format_bytes(GameManager.get_upgrade_cost(data))
	_status.modulate = GOLD
	if data.effect_type == "unlock_glove" and level > 0:
		var glove := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if glove != null:
			_description.text = glove.description
			_status.text = "[Su an takili]" if glove.id == GameManager.equipped_glove_id else "[Tikla: Tak]"
			_status.modulate = glove.accent_color
	elif level >= data.max_level:
		_status.text = "Maksimum seviye"
	elif not GameManager.is_upgrade_unlocked(data):
		var parent: UpgradeData = _by_id.get(data.required_upgrade_id)
		var requirement := parent.title if parent != null else data.required_upgrade_id
		_status.text = "Önce %s al   ·   %s" % [requirement, cost]
	elif GameManager.get_upgrade_cost(data) > GameManager.max_storage:
		_status.text = "Depoyu büyüt   ·   %s" % cost
	elif GameManager.can_buy_upgrade(data):
		_status.text = "Satın almak için tıkla   ·   %s" % cost
		_status.modulate = READY
	else:
		_status.text = "Yetersiz Byte   ·   %s" % cost


func _buy(data: UpgradeData) -> void:
	_inspect(data)
	if data.effect_type == "unlock_glove" and GameManager.get_upgrade_level(data.id) > 0:
		GameManager.equip_glove(data.id.trim_prefix("glove_"))
		return
	var hidden_children: Array[Button] = []
	for child: UpgradeData in _by_id.values():
		if child.required_upgrade_id == data.id and not _cards[child.id].visible:
			hidden_children.append(_cards[child.id])
	if not GameManager.buy_upgrade(data):
		return
	# Yeni kartlarla satın alınan kartı aynı görünümde tut.
	var branch := Rect2(data.tree_position, CARD)
	for card in hidden_children:
		if card.visible:
			branch = branch.merge(card.get_rect())
	_canvas.position = _canvas.position.clamp(MARGIN - branch.position, _window.size - branch.end - MARGIN)
