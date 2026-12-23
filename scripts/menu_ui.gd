extends CanvasLayer

const INK := RetroUI.TEXT_DARK
const PAPER := RetroUI.TEXT_LIGHT
const GREEN := RetroUI.ACCENT_GREEN
const AMBER := RetroUI.ACCENT_AMBER
const RED := RetroUI.ACCENT_RED
const PLAIN := Color.TRANSPARENT


func _place(item: Control, bounds: Rect2) -> void:
	add_child(item)
	item.position = bounds.position
	item.size = bounds.size


func _panel(bounds: Rect2, style: StyleBox) -> Panel:
	var panel := Panel.new()
	RetroUI.apply_panel(panel, style)
	_place(panel, bounds)
	return panel


func _label(caption: String, bounds: Rect2, font: int, tint: Color, centered := true) -> Label:
	var label := Label.new()
	label.text = caption
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = tint
	_place(label, bounds)
	return label


func _button(caption: String, bounds: Rect2, action: Callable, accent := PLAIN, font := 12) -> Button:
	var button := Button.new()
	button.text = caption
	button.add_theme_font_size_override("font_size", font)
	RetroUI.apply_button(button, accent)
	button.pressed.connect(action)
	_place(button, bounds)
	return button
