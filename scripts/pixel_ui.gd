extends RefCounted


static func frame(bg: Color, edge := Color("405674")) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(2)
	style.anti_aliasing = false
	return style


static func button(control: Button, edge := Color("527294"), bg := Color("19283e")) -> void:
	control.add_theme_stylebox_override("normal", frame(bg, edge))
	control.add_theme_stylebox_override("hover", frame(bg.lightened(0.09), edge.lightened(0.55)))
	control.add_theme_stylebox_override("pressed", frame(bg.darkened(0.25), Color("65efcd")))
	control.add_theme_stylebox_override("hover_pressed", frame(bg, Color("acfff1")))
	control.add_theme_stylebox_override("disabled", frame(Color("101828"), Color("334158")))
	control.add_theme_color_override("font_disabled_color", Color("8693ac"))


static func meter(bar: ProgressBar, tint: Color) -> void:
	bar.add_theme_stylebox_override("background", frame(Color("0e0e14"), Color("334158")))
	var fill := StyleBoxFlat.new()
	fill.bg_color = tint
	bar.add_theme_stylebox_override("fill", fill)
