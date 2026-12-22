extends CanvasLayer

const MUTED := Color("97a6c1")
const BONUS_NAMES := {"byte_mult": "Byte", "damage_mult": "Hasar", "slop_luck": "Slop Sansi"}
const HINT := "Açıklamayı görmek için keşfettiğin bir kartın üzerine gel."
# Her satır 8 piksel, en soldaki bit ilk sütun.
const ICONS := {
	"spagetti_adam": [0x54, 0x2a, 0x54, 0x2a, 0xff, 0x7e, 0x3c, 0x18],
	"alti_parmak_kedi": [0x81, 0xc3, 0xff, 0xff, 0x99, 0xff, 0x66, 0x3c],
	"karides_heykeli": [0x07, 0x3c, 0x76, 0xe7, 0xe0, 0x71, 0x3f, 0x03],
	"bozuk_captcha": [0xff, 0x81, 0x83, 0x87, 0xcd, 0xb9, 0x91, 0xff],
	"plastik_sise_at": [0x28, 0x3c, 0x7e, 0x5f, 0x39, 0x38, 0x78, 0xfc],
	"mavi_ekran_ejderi": [0x49, 0x6b, 0x7e, 0x5f, 0x7c, 0xeb, 0x70, 0xfc],
}

var _panel := ColorRect.new()
var _heading: Label
var _summary: Label
var _flavor: Label
var _cards: Array[Panel] = []


func _ready() -> void:
	_panel.color = Color("090f1bf5")
	_panel.size = Vector2(640, 360)
	add_child(_panel)
	_rect(_panel, Vector2.ZERO, Vector2(640, 54), Color("171f31"))
	_heading = _label(_panel, Rect2(16, 8, 244, 38), 20, Color.WHITE)
	var close := Button.new()
	close.text = "X"
	close.position = Vector2(284, 12)
	close.size = Vector2(32, 30)
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(_close)
	_panel.add_child(close)
	_summary = _label(_panel, Rect2(16, 54, 608, 36), 15, Color("70ffe1"))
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
	_refresh()


func _refresh() -> void:
	if not visible:
		return
	var total: int = GameManager.slopdex_entries.size()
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
	card.position = Vector2(16 + (i % 3) * 206, 90 + floori(i / 3.0) * 106)
	card.size = Vector2(196, 98)
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(5)
	style.set_border_width_all(2)
	style.border_color = entry.rarity_color if count else Color("344057")
	style.bg_color = Color("111928").lerp(entry.rarity_color, 0.09) if count else Color("161d2a")
	card.add_theme_stylebox_override("panel", style)
	_panel.add_child(card)
	_cards.append(card)
	var odds := "1/%d" % entry.drop_odds
	if count == 0:
		var unknown := _label(card, Rect2(0, 16, 196, 34), 22, MUTED)
		unknown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		unknown.text = "???"
		var hint := _label(card, Rect2(0, 52, 196, 24), 14, MUTED)
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.text = odds
		return
	card.mouse_entered.connect(_inspect.bind(entry))
	card.mouse_exited.connect(_clear_hover)
	var pixels: Array = ICONS.get(entry.id, [])
	for y in pixels.size():
		for x in 8:
			if pixels[y] & (128 >> x):
				_rect(card, Vector2(12 + x * 3, 10 + y * 3), Vector2(3, 3), entry.icon_color)
	_label(card, Rect2(44, 9, 76, 24), 13, entry.rarity_color).text = entry.rarity_tier.to_upper()
	var copies := _label(card, Rect2(120, 9, 64, 24), 13, MUTED)
	copies.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	copies.text = "x%d" % count
	_label(card, Rect2(12, 36, 172, 26), 15, Color.WHITE).text = entry.entry_name
	var bonus := _label(card, Rect2(12, 64, 128, 24), 13, entry.rarity_color)
	bonus.text = "+%%%d %s" % [roundi(entry.bonus_value * 100), BONUS_NAMES[entry.bonus_type]]
	var chance := _label(card, Rect2(140, 64, 44, 24), 12, MUTED)
	chance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	chance.text = odds


func _inspect(entry: SlopdexEntryData) -> void:
	_flavor.text = entry.flavor_text
	_flavor.modulate = entry.rarity_color


func _clear_hover() -> void:
	_flavor.text = HINT
	_flavor.modulate = MUTED


func _label(parent: Control, bounds: Rect2, font_size: int, tint: Color) -> Label:
	var label := Label.new()
	label.position = bounds.position
	label.size = bounds.size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.modulate = tint
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _rect(parent: Control, pos: Vector2, extent: Vector2, tint: Color) -> void:
	var rect := ColorRect.new()
	rect.position = pos
	rect.size = extent
	rect.color = tint
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)
