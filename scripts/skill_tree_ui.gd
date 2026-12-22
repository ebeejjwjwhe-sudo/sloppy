extends CanvasLayer

const CARD := Vector2(124, 64)
const LOCKED := Color("485165")
const READY := Color("69f5ad")
const MAXED := Color("74bfff")
const WAITING := Color("c0c9db")
const GOLD := Color("ffd374")

@export var upgrades: Array[UpgradeData] = []

var _panel := ColorRect.new()
var _balance := Label.new()
var _title := Label.new()
var _status := Label.new()
var _description := Label.new()
var _cards: Dictionary[String, Button] = {}
var _links: Dictionary[String, Line2D] = {}
var _by_id: Dictionary[String, UpgradeData] = {}
var _selected: UpgradeData


func _ready() -> void:
	_panel.color = Color("0a0f1bf5")
	_panel.size = Vector2(640, 360)
	add_child(_panel)
	_rect(Vector2.ZERO, Vector2(640, 54), Color("171f31"))
	_rect(Vector2(0, 53), Vector2(640, 1), Color("374662"))
	var heading := Label.new()
	_label(heading, Vector2(12, 4), Vector2(185, 23), 13)
	heading.text = "TROL SKILL TREE"
	_label(_balance, Vector2(12, 28), Vector2(185, 24), 13)
	_balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_balance.modulate = READY
	var close := Button.new()
	close.text = "X"
	close.focus_mode = Control.FOCUS_NONE
	close.position = Vector2(208, 12)
	close.size = Vector2(32, 30)
	close.pressed.connect(_close)
	_panel.add_child(close)

	_rect(Vector2(16, 260), Vector2(608, 87), Color("1b2439"))
	_rect(Vector2(16, 260), Vector2(4, 87), READY)
	_label(_title, Vector2(32, 266), Vector2(230, 26), 16)
	_label(_status, Vector2(262, 266), Vector2(346, 26), 14)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label(_description, Vector2(32, 293), Vector2(576, 46), 14)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.modulate = Color("d0daef")
	for data in upgrades:
		if data != null:
			_by_id[data.id] = data
			if _selected == null or data.required_upgrade_id.is_empty():
				_selected = data
	for data: UpgradeData in _by_id.values():
		_add_card(data)
	GameManager.skill_tree_changed.connect(_set_open)
	GameManager.storage_changed.connect(_on_storage_changed)
	GameManager.upgrades_changed.connect(_refresh)
	_set_open(GameManager.is_skill_tree_open)


func _rect(pos: Vector2, extent: Vector2, color: Color) -> void:
	var rect := ColorRect.new()
	rect.position = pos
	rect.size = extent
	rect.color = color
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
		var start := parent.tree_position + CARD * Vector2(1.0, 0.5)
		var end := data.tree_position + CARD * Vector2(0.0, 0.5)
		if parent.tree_position.x == data.tree_position.x:
			start = parent.tree_position + CARD * Vector2(0.5, 1.0)
			end = data.tree_position + CARD * Vector2(0.5, 0.0)
			line.points = PackedVector2Array([start, end])
		else:
			var mid := (start.x + end.x) * 0.5
			line.points = PackedVector2Array([start, Vector2(mid, start.y), Vector2(mid, end.y), end])
		line.width = 3.0
		_panel.add_child(line)
		_links[data.id] = line

	var button := Button.new()
	button.position = data.tree_position
	button.size = CARD
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 14)
	button.mouse_entered.connect(_inspect.bind(data))
	button.pressed.connect(_buy.bind(data))
	_panel.add_child(button)
	_cards[data.id] = button


func _close() -> void:
	GameManager.is_skill_tree_open = false


func _exit_tree() -> void:
	_close()


func _set_open(open: bool) -> void:
	visible = open
	if open:
		_refresh()


func _on_storage_changed(_current: float, _capacity: float) -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	_balance.text = "%s / %s" % [GameManager.format_bytes(GameManager.current_bytes), GameManager.format_bytes(GameManager.max_storage)]
	for data: UpgradeData in _by_id.values():
		var level: int = GameManager.get_upgrade_level(data.id)
		var locked: bool = not GameManager.is_upgrade_unlocked(data)
		var maxed := level >= data.max_level
		var available: bool = GameManager.can_buy_upgrade(data)
		var color := WAITING
		var price: String = GameManager.format_bytes(GameManager.get_upgrade_cost(data))
		if locked:
			color = LOCKED
			price = "Kilitli"
		elif maxed:
			color = MAXED
			price = "MAKS"
		elif available:
			color = READY
		if _links.has(data.id):
			_links[data.id].default_color = color
		var button := _cards[data.id]
		button.text = "%s\n%d/%d   ·   %s" % [data.title, level, data.max_level, price]
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if available else Control.CURSOR_ARROW
		var style := StyleBoxFlat.new()
		style.bg_color = Color("121a2b").lerp(color, 0.11)
		style.border_color = color
		style.set_border_width_all(2)
		style.set_corner_radius_all(5)
		button.add_theme_stylebox_override("normal", style)
		var hover := style.duplicate() as StyleBoxFlat
		hover.bg_color = style.bg_color.lightened(0.12)
		hover.border_color = GOLD
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", hover)
		button.add_theme_color_override("font_color", WAITING if locked else color)
		button.add_theme_color_override("font_hover_color", Color.WHITE)
	if _selected != null:
		_inspect(_selected)


func _inspect(data: UpgradeData) -> void:
	_selected = data
	var level: int = GameManager.get_upgrade_level(data.id)
	_title.text = "%s   %d/%d" % [data.title, level, data.max_level]
	_description.text = data.description
	var cost: String = GameManager.format_bytes(GameManager.get_upgrade_cost(data))
	_status.modulate = GOLD
	if level >= data.max_level:
		_status.text = "Maksimum seviye"
	elif not GameManager.is_upgrade_unlocked(data):
		var parent: UpgradeData = _by_id.get(data.required_upgrade_id)
		var requirement := parent.title if parent != null else data.required_upgrade_id
		_status.text = "Önce %s al   ·   %s" % [requirement, cost]
	elif GameManager.can_buy_upgrade(data):
		_status.text = "Satın almak için tıkla   ·   %s" % cost
		_status.modulate = READY
	else:
		_status.text = "Yetersiz Byte   ·   %s" % cost


func _buy(data: UpgradeData) -> void:
	_inspect(data)
	GameManager.buy_upgrade(data)
