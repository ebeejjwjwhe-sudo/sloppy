extends CanvasLayer

const MUTED := Color("a1afc6")
const GOLD := Color("ffd43b")
const CARD_SIZE := Vector2(196, 272)

var _panel := ColorRect.new()
var _balance: Label
var _cards := Control.new()


func _ready() -> void:
	_panel.color = Color("090f1bf5")
	_panel.size = Vector2(640, 360)
	add_child(_panel)
	_label(_panel, 6, "DONANIM HARITASI", 15, Color.WHITE)
	_balance = _label(_panel, 30, "", 13, Color("70ffe1"))
	var close := Button.new()
	close.text = "X"
	close.position = Vector2(208, 12)
	close.size = Vector2(32, 30)
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(_close)
	_panel.add_child(close)
	_panel.add_child(_cards)
	GameManager.hardware_map_changed.connect(_set_open)
	GameManager.world_progress_changed.connect(_refresh)
	GameManager.slopdex_changed.connect(_refresh)
	GameManager.storage_changed.connect(_on_storage)
	GameManager.world_changed.connect(_on_world)
	_set_open(GameManager.is_hardware_map_open)


func _close() -> void:
	GameManager.is_hardware_map_open = false


func _exit_tree() -> void:
	_close()


func _set_open(open: bool) -> void:
	visible = open
	_refresh()


func _on_storage(_current: float, _capacity: float) -> void:
	_refresh()


func _on_world(_world: WorldData) -> void:
	_refresh()


func _refresh() -> void:
	if not visible:
		return
	_balance.text = "%s / %s" % [GameManager.format_bytes(GameManager.current_bytes),
		GameManager.format_bytes(GameManager.max_storage)]
	for child in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	for i in GameManager.worlds.size():
		_add_card(i, GameManager.worlds[i])
	_add_card(GameManager.worlds.size(), null)


func _add_card(index: int, world: WorldData) -> void:
	var card := Panel.new()
	card.position = Vector2(16 + index * 206, 66)
	card.size = CARD_SIZE
	_cards.add_child(card)
	var accent := world.accent_color if world != null else Color("66728b")
	var active: bool = world == GameManager.current_world
	var style := StyleBoxFlat.new()
	style.bg_color = Color("111928").lerp(accent, 0.09 if active else 0.03)
	style.border_color = accent if active else Color("344057")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	card.add_theme_stylebox_override("panel", style)

	var action := Button.new()
	action.position = Vector2(10, 226)
	action.size = Vector2(176, 34)
	action.focus_mode = Control.FOCUS_NONE
	action.add_theme_font_size_override("font_size", 13)
	card.add_child(action)
	if world == null:
		_label(card, 11, "W3: Saglam CD-RW", 16, MUTED)
		_label(card, 37, "Yakinda", 13, MUTED)
		_meter(card, 84, "Veri Kirma", 0, 0, accent)
		_meter(card, 132, "Slopdex", 0, 0, accent)
		_label(card, 184, "%0", 18, MUTED)
		action.text = "KILITLI"
		action.disabled = true
		return

	_label(card, 11, "W%d: %s" % [world.world_index, world.world_name], 16, accent)
	var subtitle := _label(card, 36, "", 13, MUTED)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.size = Vector2(172, 44)
	subtitle.text = world.subtitle
	_meter(card, 84, "Veri Kirma", GameManager.world_breaks.get(world.id, 0), world.break_goal, accent)
	_meter(card, 132, "Slopdex", GameManager.get_world_discoveries(world), world.slopdex_entries.size(), accent)
	var ratio: float = GameManager.get_world_completion_ratio(world)
	if ratio >= 1.0:
		var badge := _label(card, 184, "%100 TAMAM (+%25 Byte)", 13, GOLD)
		var gold := StyleBoxFlat.new()
		gold.bg_color = Color("45371b")
		gold.set_corner_radius_all(4)
		badge.add_theme_stylebox_override("normal", gold)
	else:
		_label(card, 184, "%%%d" % roundi(ratio * 100), 18, accent)
	if active:
		action.text = "AKTIF"
		action.disabled = true
		action.add_theme_color_override("font_disabled_color", accent)
	elif GameManager.unlocked_worlds.has(world.id):
		action.text = "GECIS YAP"
	else:
		action.text = "TRANSFER ET (%s)" % GameManager.format_bytes(world.unlock_cost_bytes)
		action.disabled = GameManager.current_bytes < world.unlock_cost_bytes
		if action.disabled and GameManager.max_storage < world.unlock_cost_bytes:
			action.tooltip_text = "Kapasiteyi artırmak için WinRAR al."
	action.pressed.connect(_travel.bind(world))


func _travel(world: WorldData) -> void:
	if GameManager.unlocked_worlds.has(world.id):
		GameManager.switch_world(world)
	elif not GameManager.unlock_world(world):
		return
	_close()


func _meter(card: Panel, y: int, title: String, count: int, goal: int, accent: Color) -> void:
	var progress := "%d/%d" % [mini(count, goal), goal] if goal > 0 else "--"
	var caption := _label(card, y, title, 13, MUTED)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var value := _label(card, y, progress, 13, MUTED)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var bar := ProgressBar.new()
	bar.position = Vector2(12, y + 25)
	bar.size = Vector2(172, 8)
	bar.show_percentage = false
	bar.max_value = maxi(1, goal)
	bar.value = count
	var fill := StyleBoxFlat.new()
	fill.bg_color = accent
	bar.add_theme_stylebox_override("fill", fill)
	card.add_child(bar)


func _label(parent: Control, y: int, content: String, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.position = Vector2(12, y)
	label.size = Vector2(172, 23)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	label.text = content
	parent.add_child(label)
	return label
