class_name RetroUI
extends RefCounted
## "Eski Kasa & Fosforlu Antivirüs" temasının tek kaynağı.
## Dönen StyleBox'lar önbellektedir ve paylaşılır, üzerlerinde değişiklik yapma.

const BG_CRT := Color("#141218")
const PANEL_BEIGE := Color("#C4BEAD")
const PANEL_BIOS := Color("#1E1B24")
const BEVEL_LIGHT := Color("#EFECE2")
const BEVEL_DARK := Color("#6E685B")
const ACCENT_GREEN := Color("#5CE65C")
const ACCENT_RED := Color("#E63946")
const ACCENT_AMBER := Color("#F4B41B")
const INK_BLACK := Color("#09080C")
const HEADER_DARK := Color("#2B2638")

const BEVEL_COOL := Color("#4A455A")
const TRACE := Color("#1F1C28")
const CHIP := Color("#262231")
const SHIELD_BLUE := Color("#3D8BD9")
## Bej yüzeydeki metin / koyu yüzeydeki metin / koyu yüzeydeki ikincil metin.
const TEXT_DARK := BG_CRT
const TEXT_LIGHT := BEVEL_LIGHT
const TEXT_DIM := Color("#A39DB3")

const SHADOW := 2
const TITLE_HEIGHT := 14

static var _boxes: Dictionary[String, StyleBoxTexture] = {}
static var _buttons: Dictionary[String, Dictionary] = {}
static var _dithers: Dictionary[String, ImageTexture] = {}


# StyleBoxFlat tek kenar rengi taşır ve shadow_size = 0 iken gölge çizmez.
# Bu yüzden kontur, iki renkli bevel ve sert gölge küçük bir 9-slice dokuya işlenir.
static func _box(body: Color, light: Color, dark: Color, bevel := 2, shadow := SHADOW, outline := INK_BLACK) -> StyleBoxTexture:
	var key := "%s%s%s%s%d_%d" % [body.to_html(), light.to_html(), dark.to_html(), outline.to_html(), bevel, shadow]
	if _boxes.has(key):
		return _boxes[key]
	var edge := bevel + 1
	var side := edge * 2 + 2
	var image := Image.create_empty(side + shadow, side + shadow, false, Image.FORMAT_RGBA8)
	if shadow > 0:
		image.fill_rect(Rect2i(shadow, shadow, side, side), INK_BLACK)
	for y in side:
		for x in side:
			var near := mini(x, y)
			var far := side - 1 - maxi(x, y)
			var tint := body
			if mini(near, far) == 0:
				tint = outline
			elif far <= bevel and far <= near:
				tint = dark
			elif near <= bevel:
				tint = light
			image.set_pixel(x, y, tint)
	var style := StyleBoxTexture.new()
	style.texture = ImageTexture.create_from_image(image)
	style.texture_margin_left = edge
	style.texture_margin_top = edge
	style.texture_margin_right = edge + shadow
	style.texture_margin_bottom = edge + shadow
	style.expand_margin_right = shadow
	style.expand_margin_bottom = shadow
	style.set_content_margin_all(edge)
	_boxes[key] = style
	return style


static func make_window_style(is_dark: bool = false) -> StyleBox:
	if is_dark:
		return _box(PANEL_BIOS, BEVEL_COOL, INK_BLACK)
	return _box(PANEL_BEIGE, BEVEL_LIGHT, BEVEL_DARK)


static func make_inset_style() -> StyleBox:
	return _box(PANEL_BIOS, INK_BLACK, BEVEL_DARK, 2, 0, INK_BLACK)


## Bej pencere içindeki ayar gruplarının oyuk çerçevesi.
static func make_group_style() -> StyleBox:
	return _box(PANEL_BEIGE, BEVEL_DARK, BEVEL_LIGHT, 2, 0, BEVEL_DARK)


## HUD şeritleri: bevel'siz BIOS siyahı, 1 px kontur, sert gölge.
static func make_strip_style() -> StyleBox:
	return _box(PANEL_BIOS, PANEL_BIOS, PANEL_BIOS, 0)


## Vurgu renkli bevel taşıyan koyu kart (yetenek ağacı, kasa, envanter).
static func make_card_style(tint: Color, glow := 0.14) -> StyleBox:
	return _box(PANEL_BIOS.lerp(tint, glow), tint.lightened(0.15), tint.darkened(0.45))


static func make_band_style(tint: Color) -> StyleBox:
	return _box(tint, tint.lightened(0.5), tint.darkened(0.45))


static func make_button_styles(accent: Color = Color.TRANSPARENT, is_dark := false) -> Dictionary:
	var key := accent.to_html() + str(is_dark)
	if _buttons.has(key):
		return _buttons[key]
	var tinted := accent.a > 0.0
	var body := PANEL_BIOS if is_dark else PANEL_BEIGE
	var light := BEVEL_COOL if is_dark else BEVEL_LIGHT
	var dark := INK_BLACK if is_dark else BEVEL_DARK
	if tinted and not is_dark:
		body = accent
		light = accent.lightened(0.55)
		dark = accent.darkened(0.45)
	var edge := accent if tinted and is_dark else ACCENT_AMBER
	if tinted and not is_dark:
		edge = BEVEL_LIGHT
	var off := PANEL_BIOS if is_dark else PANEL_BEIGE.darkened(0.1)
	var styles := {
		"normal": _box(body, light, dark).duplicate(),
		"hover": _box(body.lightened(0.14), light.lightened(0.3), dark, 2, SHADOW, edge).duplicate(),
		"pressed": _box(body.darkened(0.1), dark, light).duplicate(),
		"disabled": _box(off, off.lightened(0.12), off.darkened(0.2)).duplicate(),
	}
	for state: String in styles:
		# Metin tam 1 px kaysın, düğmenin en küçük boyutu ise değişmesin.
		var sink := 1 if state == "pressed" else 0
		var style: StyleBoxTexture = styles[state]
		style.content_margin_left = 4 + sink
		style.content_margin_top = 2 + sink
		style.content_margin_right = 4 - sink
		style.content_margin_bottom = 2 - sink
	_buttons[key] = styles
	return styles


static func _focus_style() -> StyleBoxTexture:
	const KEY := "focus"
	if not _boxes.has(KEY):
		var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
		for i in range(4, 12):
			for p: Vector2i in [Vector2i(i, 4), Vector2i(i, 11), Vector2i(4, i), Vector2i(11, i)]:
				if (p.x + p.y) % 2 == 0:
					image.set_pixelv(p, INK_BLACK)
		var style := StyleBoxTexture.new()
		style.texture = ImageTexture.create_from_image(image)
		style.set_texture_margin_all(5)
		style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		style.set_content_margin_all(0)
		_boxes[KEY] = style
	return _boxes[KEY]


static func apply_button(button: Button, accent := Color.TRANSPARENT, is_dark := false) -> void:
	var styles := make_button_styles(accent, is_dark)
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for state: String in styles:
		button.add_theme_stylebox_override(state, styles[state])
	button.add_theme_stylebox_override("hover_pressed", styles.pressed)
	button.add_theme_stylebox_override("focus", _focus_style())
	var ink := TEXT_LIGHT if is_dark else TEXT_DARK
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, ink)
	button.add_theme_color_override("font_disabled_color", TEXT_DIM if is_dark else Color("#4D483C"))


static func apply_panel(panel: Control, style: StyleBox) -> void:
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("normal" if panel is Label else "panel", style)


static func fill_style(tint: Color, outlined := true) -> StyleBoxFlat:
	var fill := StyleBoxFlat.new()
	fill.bg_color = tint
	fill.anti_aliasing = false
	if outlined:
		fill.set_border_width_all(1)
		fill.border_color = INK_BLACK
	return fill


static func apply_meter(bar: ProgressBar, tint: Color, shadow := false, outlined := true) -> void:
	bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bar.add_theme_stylebox_override("background", _box(BG_CRT, BG_CRT, BG_CRT, 0, SHADOW if shadow else 0))
	bar.add_theme_stylebox_override("fill", fill_style(tint, outlined))


static func apply_slider(slider: Slider) -> void:
	slider.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slider.add_theme_stylebox_override("slider", make_inset_style())
	for state in ["grabber_area", "grabber_area_highlight"]:
		var fill := fill_style(ACCENT_GREEN)
		fill.set_content_margin_all(3)
		slider.add_theme_stylebox_override(state, fill)
	for state in ["grabber", "grabber_highlight"]:
		slider.add_theme_icon_override(state, _thumb(state == "grabber_highlight"))


static func _thumb(lit: bool) -> ImageTexture:
	var image := Image.create_empty(9, 17, false, Image.FORMAT_RGBA8)
	image.fill(ACCENT_AMBER if lit else INK_BLACK)
	image.fill_rect(Rect2i(1, 1, 7, 15), BEVEL_DARK)
	image.fill_rect(Rect2i(1, 1, 5, 13), BEVEL_LIGHT)
	image.fill_rect(Rect2i(3, 3, 3, 11), PANEL_BEIGE)
	return ImageTexture.create_from_image(image)


## Soldan sağa col_a -> col_b geçişi, 2x2 Bayer eşikleriyle.
static func make_dither_texture(col_a: Color, col_b: Color, w: int = 64, h: int = 16) -> ImageTexture:
	w = maxi(1, w)
	h = maxi(1, h)
	var key := "%s%s%d_%d" % [col_a.to_html(), col_b.to_html(), w, h]
	if _dithers.has(key):
		return _dithers[key]
	const BAYER := [0.125, 0.625, 0.875, 0.375]
	var image := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			image.set_pixel(x, y, col_b if float(x) / w > BAYER[(y % 2) * 2 + x % 2] else col_a)
	_dithers[key] = ImageTexture.create_from_image(image)
	return _dithers[key]


## Boyutu çağıran verir. Kapatma düğmesi için close_button(bar) kullan.
static func build_title_bar(title_text: String, bar_color: Color = Color("#2B2638"), show_close: bool = false) -> Control:
	var bar := Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.clip_contents = true
	var back := TextureRect.new()
	back.name = "Back"
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bar.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var led := ColorRect.new()
	led.name = "Led"
	led.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(led)
	led.size = Vector2(4, 4)
	var caption := Label.new()
	caption.name = "Caption"
	caption.text = title_text
	caption.clip_text = true
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_size_override("font_size", 9)
	bar.add_child(caption)
	# Etiketin en küçük yüksekliği şeritten büyük olabilir, merkeze sabitle.
	caption.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	caption.offset_left = 12
	caption.offset_right = -16 if show_close else -4
	caption.offset_top = -7
	caption.offset_bottom = 7
	if show_close:
		var close := Button.new()
		close.name = "Close"
		close.focus_mode = Control.FOCUS_NONE
		apply_button(close)
		for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
			var small := (close.get_theme_stylebox(state) as StyleBoxTexture).duplicate() as StyleBoxTexture
			small.set_content_margin_all(0)
			close.add_theme_stylebox_override(state, small)
		bar.add_child(close)
		close.draw.connect(_draw_cross.bind(close))
	bar.set_meta(&"tint", bar_color)
	bar.resized.connect(_paint_title.bind(bar))
	_paint_title(bar)
	return bar


static func close_button(bar: Control) -> Button:
	return bar.get_node("Close") as Button


static func tint_title_bar(bar: Control, bar_color: Color) -> void:
	bar.set_meta(&"tint", bar_color)
	_paint_title(bar)


static func _paint_title(bar: Control) -> void:
	var tint: Color = bar.get_meta(&"tint")
	var is_header := tint.is_equal_approx(HEADER_DARK)
	var back := bar.get_node("Back") as TextureRect
	back.texture = make_dither_texture(tint, BEVEL_COOL if is_header else tint.darkened(0.3), int(bar.size.x), int(bar.size.y))
	var bright := tint.get_luminance() > 0.45
	(bar.get_node("Caption") as Label).add_theme_color_override("font_color", TEXT_DARK if bright else Color.WHITE)
	# Tek sayılı yükseklikte de tam piksele otursun.
	var led := bar.get_node("Led") as ColorRect
	led.position = Vector2(4, floorf((bar.size.y - 4) / 2))
	if bar.has_node("Close"):
		var close := close_button(bar)
		close.size = Vector2(12, minf(12, bar.size.y))
		close.position = Vector2(bar.size.x - 13, floorf((bar.size.y - close.size.y) / 2))
	led.color = ACCENT_GREEN if is_header else (INK_BLACK if bright else BEVEL_LIGHT)


static func _draw_cross(button: Button) -> void:
	var shift := 1 if button.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED] else 0
	for i in 5:
		button.draw_rect(Rect2(3 + i + shift, 3 + i + shift, 2, 1), INK_BLACK)
		button.draw_rect(Rect2(7 - i + shift, 3 + i + shift, 2, 1), INK_BLACK)


## Pencere gövdesi ve üst çubuğu birlikte kurar, üst çubuğu döndürür.
static func dress_window(panel: Panel, title_text: String, show_close := false, bar_color := HEADER_DARK, is_dark := false) -> Control:
	apply_panel(panel, make_window_style(is_dark))
	var bar := build_title_bar(title_text, bar_color, show_close)
	panel.add_child(bar)
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 3
	bar.offset_right = -3
	bar.offset_top = 3
	bar.offset_bottom = 3 + TITLE_HEIGHT
	return bar


static func pop_label(label: Control, peak_scale: float = 1.15) -> void:
	if not label.is_inside_tree():
		return
	if label.has_meta(&"retro_pop"):
		var previous := label.get_meta(&"retro_pop") as Tween
		if previous != null:
			previous.kill()
	label.pivot_offset = label.size * 0.5
	var tween := label.create_tween()
	label.set_meta(&"retro_pop", tween)
	tween.tween_property(label, "scale", Vector2.ONE * peak_scale, 0.05)
	tween.tween_property(label, "scale", Vector2.ONE, 0.09)


## Kendi alt düğümlerini kuran Godot pencereleri (FileDialog) için.
static func make_dialog_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 12
	var flat := StyleBoxFlat.new()
	flat.bg_color = PANEL_BEIGE
	flat.set_content_margin_all(8)
	for type in ["AcceptDialog", "PopupPanel", "PanelContainer"]:
		theme.set_stylebox("panel", type, flat)
	theme.set_stylebox("panel", "PopupMenu", make_window_style())
	theme.set_stylebox("hover", "PopupMenu", fill_style(ACCENT_GREEN))
	var styles := make_button_styles()
	for type in ["Button", "OptionButton", "MenuButton", "FlatButton", "FlatMenuButton"]:
		for state: String in styles:
			theme.set_stylebox(state, type, styles[state])
		theme.set_stylebox("hover_pressed", type, styles.pressed)
		theme.set_stylebox("focus", type, _focus_style())
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color",
				"icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color", "icon_focus_color"]:
			theme.set_color(state, type, TEXT_DARK)
		theme.set_color("font_disabled_color", type, BEVEL_DARK)
		theme.set_color("icon_disabled_color", type, BEVEL_DARK)
	for state in ["font_color", "font_hover_color"]:
		theme.set_color(state, "PopupMenu", TEXT_DARK)
	theme.set_color("font_color", "Label", TEXT_DARK)
	for type in ["LineEdit", "ItemList", "Tree"]:
		theme.set_stylebox("normal" if type == "LineEdit" else "panel", type, make_inset_style())
		theme.set_stylebox("focus", type, StyleBoxEmpty.new())
		theme.set_color("font_color", type, TEXT_LIGHT)
	theme.set_stylebox("read_only", "LineEdit", make_inset_style())
	for state in ["selected", "selected_focus", "hovered_selected", "hovered_selected_focus"]:
		for type in ["ItemList", "Tree"]:
			theme.set_stylebox(state, type, fill_style(ACCENT_GREEN))
	for type in ["ItemList", "Tree"]:
		theme.set_stylebox("hovered", type, fill_style(HEADER_DARK))
		theme.set_color("font_selected_color", type, TEXT_DARK)
		theme.set_color("font_hovered_selected_color", type, TEXT_DARK)
		theme.set_color("font_hovered_color", type, Color.WHITE)
	theme.set_color("folder_icon_color", "FileDialog", ACCENT_AMBER)
	theme.set_color("file_icon_color", "FileDialog", ACCENT_GREEN)
	return theme
