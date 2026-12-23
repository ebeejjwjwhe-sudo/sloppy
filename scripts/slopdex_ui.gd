extends CanvasLayer

const INK := RetroUI.TEXT_DARK
const MUTED := RetroUI.TEXT_DIM
const BONUS_NAMES := {"byte_mult": "Byte", "damage_mult": "Hasar", "slop_luck": "Slop Sansi"}
const HINT := "Açıklamayı görmek için keşfettiğin bir kartın üzerine gel."
const Art := preload("res://scripts/pixel_art.gd")

var _panel := Panel.new()
var _heading: Label
var _summary: Label
var _flavor: Label
var _cards: Array[Panel] = []


func _ready() -> void:
	var back := ColorRect.new()
	back.color = RetroUI.BG_CRT
	back.size = Vector2(640, 360)
	add_child(back)
	var bar := RetroUI.dress_window(_panel, "SLOPDEX_KARANTINA.EXE", true)
	RetroUI.close_button(bar).pressed.connect(_close)
	_panel.size = Vector2(640, 360) - Vector2(6, 6)
	_panel.position = Vector2(2, 2)
	add_child(_panel)
	_heading = _label(_panel, Rect2(14, 20, 130, 26), 14, INK)
	_inset(Rect2(148, 21, 348, 24))
	_summary = _label(_panel, Rect2(150, 21, 344, 24), 10, RetroUI.ACCENT_GREEN)
	_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_inset(Rect2(13, 304, 608, 42))
	_flavor = _label(_panel, Rect2(19, 304, 596, 42), 12, MUTED)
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
	card.position = Vector2(13 + (i % 5) * 123, 53 + floori(i / 5.0) * 126)
	card.size = Vector2(116, 118)
	RetroUI.apply_panel(card, RetroUI.make_window_style() if count else RetroUI.make_inset_style())
	_panel.add_child(card)
	_cards.append(card)
	var odds := "1/%d" % entry.drop_odds
	var screen := Panel.new()
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.position = Vector2(39, 20)
	screen.size = Vector2(38, 34)
	card.add_child(screen)
	RetroUI.apply_panel(screen, RetroUI.make_inset_style() if count else RetroUI.fill_style(RetroUI.BEVEL_COOL))
	if count:
		var band := RetroUI.build_title_bar(entry.rarity_tier.to_upper() + "  x%d" % count, entry.rarity_color)
		card.add_child(band)
		band.position = Vector2(3, 3)
		band.size = Vector2(110, 12)
	var icon := TextureRect.new()
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = Art.texture(entry.icon_path)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(46, 25)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.size = Vector2(24, 24)
	card.add_child(icon)
	if count == 0:
		icon.modulate = RetroUI.INK_BLACK
		_center(card, 29, "?", Color.WHITE)
		_center(card, 66, "KILITLI", RetroUI.TEXT_LIGHT)
		_center(card, 82, odds, MUTED)
		return
	card.mouse_entered.connect(_inspect.bind(entry))
	card.mouse_exited.connect(_clear_hover)
	_center(card, 59, entry.entry_name, INK)
	_center(card, 77, "+%%%d %s" % [roundi(entry.bonus_value * 100), BONUS_NAMES[entry.bonus_type]], INK)
	_center(card, 95, odds, INK)


func _center(card: Panel, y: int, caption: String, tint: Color) -> void:
	var label := _label(card, Rect2(2, y, 112, 16), 10, tint)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text = caption


func _inspect(entry: SlopdexEntryData) -> void:
	_flavor.text = entry.flavor_text
	_flavor.modulate = entry.rarity_color.lightened(0.35)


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


func _inset(bounds: Rect2) -> void:
	var rect := Panel.new()
	rect.position = bounds.position
	rect.size = bounds.size
	RetroUI.apply_panel(rect, RetroUI.make_inset_style())
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(rect)
