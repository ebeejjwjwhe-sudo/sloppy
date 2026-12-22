extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")

const MUTED := Color("97a6c1")
const BONUS_NAMES := {"byte_mult": "Byte", "damage_mult": "Hasar", "slop_luck": "Slop Sansi"}
const HINT := "Açıklamayı görmek için keşfettiğin bir kartın üzerine gel."
const Art := preload("res://scripts/pixel_art.gd")

var _panel := Panel.new()
var _heading: Label
var _summary: Label
var _flavor: Label
var _cards: Array[Panel] = []


func _ready() -> void:
	_panel.add_theme_stylebox_override("panel", PixelUI.frame(Color("090f1bf5")))
	_panel.size = Vector2(640, 360)
	add_child(_panel)
	_rect(_panel, Vector2.ZERO, Vector2(640, 54), Color("171f31"))
	_heading = _label(_panel, Rect2(16, 8, 184, 38), 18, Color.WHITE)
	var close := Button.new()
	PixelUI.button(close)
	close.text = "X"
	close.position = Vector2(208, 12)
	close.size = Vector2(32, 30)
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(_close)
	_panel.add_child(close)
	_summary = _label(_panel, Rect2(16, 54, 608, 36), 13, Color("70ffe1"))
	_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rect(_panel, Vector2(16, 304), Vector2(608, 44), Color("1b2439"))
	_flavor = _label(_panel, Rect2(24, 304, 592, 44), 14, MUTED)
	_flavor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameManager.slopdex_panel_changed.connect(_set_open)
	GameManager.slopdex_changed.connect(_refresh)
	GameManager.upgrades_changed.connect(_refresh)
	_set_open(GameManager.is_slopdex_open)


func _close() -> void:
	GameManager.is_slopdex_open = false


func _exit_tree() -> void:
	_close()


func _set_open(open: bool) -> void:
	visible = open
	if open:
		_refresh()


func _refresh() -> void:
	if not visible:
		return
	var total := GameManager.slopdex_entries.size()
	_heading.text = "SLOPDEX    %d/%d" % [GameManager.discovered_slopdex.size(), total]
	_summary.text = "Byte x%.2f     |     Hasar x%.2f     |     Sans x%.2f" % [
		GameManager.byte_multiplier, GameManager.damage_multiplier, GameManager.slop_luck]
	for card in _cards:
		card.queue_free()
	_cards.clear()
	_clear_hover()
	for i in total:
		_add_card(GameManager.slopdex_entries[total - 1 - i], i)


func _add_card(entry: SlopdexEntryData, i: int) -> void:
	var count: int = GameManager.discovered_slopdex.get(entry.id, 0)
	var card := Panel.new()
	card.position = Vector2(16 + (i % 5) * 123, 90 + floori(i / 5.0) * 106)
	card.size = Vector2(116, 98)
	var bg := Color("111928").lerp(entry.rarity_color, 0.09) if count else Color("26334a")
	var style := PixelUI.frame(bg, entry.rarity_color if count else Color("405674"))
	card.add_theme_stylebox_override("panel", style)
	_panel.add_child(card)
	_cards.append(card)
	var odds := "1/%d" % entry.drop_odds
	var icon := TextureRect.new()
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = Art.texture(entry.icon_path)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(46, 5 if count else 20)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.size = Vector2(24, 24)
	card.add_child(icon)
	if count == 0:
		icon.modulate = Color("0b1120")
		_center(card, 24, "?", Color.WHITE)
		_center(card, 56, odds, MUTED)
		return
	card.mouse_entered.connect(_inspect.bind(entry))
	card.mouse_exited.connect(_clear_hover)
	_center(card, 30, entry.rarity_tier.to_upper() + "   x%d" % count, entry.rarity_color)
	_center(card, 46, entry.entry_name, Color.WHITE)
	_center(card, 62, "+%%%d %s" % [roundi(entry.bonus_value * 100), BONUS_NAMES[entry.bonus_type]], entry.rarity_color)
	_center(card, 78, odds, MUTED)


func _center(card: Panel, y: int, caption: String, tint: Color) -> void:
	var label := _label(card, Rect2(2, y, 112, 16), 10, tint)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = caption


func _inspect(entry: SlopdexEntryData) -> void:
	_flavor.text = entry.flavor_text
	_flavor.modulate = entry.rarity_color


func _clear_hover() -> void:
	_flavor.text = HINT
	_flavor.modulate = MUTED


func _label(parent: Control, bounds: Rect2, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.position = bounds.position
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.modulate = tint
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	label.size = bounds.size
	return label


func _rect(parent: Control, pos: Vector2, extent: Vector2, tint: Color) -> void:
	var rect := Panel.new()
	rect.position = pos
	rect.size = extent
	rect.add_theme_stylebox_override("panel", PixelUI.frame(tint))
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
