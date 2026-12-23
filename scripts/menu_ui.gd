extends CanvasLayer

const UI := preload("res://scripts/pixel_ui.gd")
const MINT := Color("65f5c4")
const BLUE := Color("91cfff")
const DIM := Color("94acc7")
const RED := Color("ff8986")
const EDGE := Color("344d69")


func _place(item: Control, bounds: Rect2) -> void:
	add_child(item)
	item.position = bounds.position
	item.size = bounds.size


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


func _button(caption: String, bounds: Rect2, action: Callable, tint := Color("dcecff"), font := 12) -> Button:
	var button := Button.new()
	button.text = caption
	button.add_theme_font_size_override("font_size", font)
	button.add_theme_color_override("font_color", tint)
	UI.button(button, MINT if tint == MINT else EDGE, Color("103832") if tint == MINT else Color("192940"))
	button.pressed.connect(action)
	_place(button, bounds)
	return button
