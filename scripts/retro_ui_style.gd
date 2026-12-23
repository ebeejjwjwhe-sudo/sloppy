class_name RetroUI
extends RefCounted
## "Veresiye Defteri" temasının tek kaynağı: kâğıt, koli bandı, kesme çıkartma ve kahvehane kara tahtası.
## İskelet her dünyada aynıdır; dünyaya göre değişen tek şey masa örtüsü ve bant rengidir (WorldData.desk_*, tape_color).
## Dönen StyleBox'lar önbellektedir ve paylaşılır, üzerlerinde değişiklik yapma.

## Ekranı kapatan koyu zemin.
const BG_CRT := Color("#241b2c")
## Kâğıt ve kara tahta.
const PANEL_BEIGE := Color("#F4E7CB")
const PANEL_BIOS := Color("#22332E")
const BEVEL_LIGHT := Color("#FFF9EA")
const BEVEL_DARK := Color("#B3966A")
const ACCENT_GREEN := Color("#8ED454")
const ACCENT_RED := Color("#E2483D")
const ACCENT_AMBER := Color("#F7C331")
const INK_BLACK := Color("#1B1420")
## Başlık bandı bu renkle istenirse dünyanın bant rengi kullanılır.
const HEADER_DARK := Color("#2B2638")

const BEVEL_COOL := Color("#4D6359")
const CHIP := Color("#5A4A68")
const SHIELD_BLUE := Color("#4A9BE0")
const CARDBOARD := Color("#E3BE86")
const WOOD := Color("#9A6B3F")
## Karakterlerin ve simgelerin kesme kenarı.
const STICKER := Color("#FFFAF0")
## Kâğıt üstüne yazan kalemler (kara tahtada parlak ACCENT renkleri kullanılır).
const PEN_BLUE := Color("#2C56C0")
const PEN_GREEN := Color("#2E7D32")
const PEN_RED := Color("#C2331F")
const PEN_GOLD := Color("#A85E00")
const PEN_TEAL := Color("#0B7A80")
const PENCIL := Color("#8C8273")
const GRID_BLUE := Color("#C9D6DC")
## Kâğıttaki metin / kara tahtadaki metin / kara tahtadaki ikincil metin.
const TEXT_DARK := INK_BLACK
const TEXT_LIGHT := BEVEL_LIGHT
const TEXT_DIM := Color("#A5BBAF")

const TITLE_FONT := preload("res://assets/fonts/sloppy_kalin.ttf")
const SHADOW := 2
const TITLE_HEIGHT := 14

static var _boxes: Dictionary[String, StyleBoxTexture] = {}
static var _buttons: Dictionary[String, Dictionary] = {}
static var _textures: Dictionary[String, ImageTexture] = {}


# Elle kesilmiş kart: köşeleri çentikli, mürekkep konturlu, altta kalınlığı görünen, sert gölgeli 9-slice.
# frame > 0 ise gövdenin çevresine o renkte çerçeve (tahta çıta ya da beyaz çıkartma payı) girer.
static func _box(body: Color, light: Color, dark: Color, lip := 2, shadow := SHADOW, outline := INK_BLACK, frame := 0, frame_tint := WOOD, sink := 0) -> StyleBoxTexture:
	var key := "%s%s%s%s%d_%d_%d%s%d" % [body.to_html(), light.to_html(), dark.to_html(), outline.to_html(), lip, shadow, frame, frame_tint.to_html(), sink]
	if _boxes.has(key):
		return _boxes[key]
	# Kenar payı gölgenin başladığı yeri de içermeli, yoksa 9-slice gölgeyi yarıda keser.
	var edge := maxi(frame + maxi(lip, 1) + 1 + sink, shadow + 1)
	var side := edge * 2 + 2
	var image := Image.create_empty(side + shadow, side + shadow, false, Image.FORMAT_RGBA8)
	if shadow > 0:
		image.fill_rect(Rect2i(shadow + 1, shadow + 1, side - 2, side - 1), Color(INK_BLACK, 0.5))
	for y in range(sink, side):
		for x in side:
			var left := mini(x, side - 1 - x)
			var top := y - sink
			var bottom := side - 1 - y
			var near := mini(left, mini(top, bottom))
			if left + mini(top, bottom) == 0:
				continue
			var tint := body
			if near == 0 or left + mini(top, bottom) == 1:
				tint = outline
			elif near <= frame:
				tint = frame_tint.lightened(0.22) if top <= 1 else (frame_tint.darkened(0.25) if bottom <= 1 else frame_tint)
			elif bottom - frame <= lip:
				tint = dark
			elif top - frame <= 1:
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
		return _box(PANEL_BIOS, PANEL_BIOS, PANEL_BIOS.darkened(0.3), 1, SHADOW, INK_BLACK, 2)
	return _box(PANEL_BEIGE, BEVEL_LIGHT, BEVEL_DARK, 3)


## Tahta çerçeveli kara tahta.
static func make_inset_style() -> StyleBox:
	return _box(PANEL_BIOS, PANEL_BIOS.darkened(0.35), PANEL_BIOS, 1, 0, INK_BLACK, 2)


## Kâğıdın üstüne kurşun kalemle çizilmiş bölme.
static func make_group_style() -> StyleBox:
	return _box(PANEL_BEIGE.lerp(CARDBOARD, 0.3), PANEL_BEIGE.lerp(CARDBOARD, 0.3), PANEL_BEIGE.lerp(CARDBOARD, 0.3), 1, 0, BEVEL_DARK)


static func make_strip_style() -> StyleBox:
	return make_window_style(true)


## Kara tahta üstünde vurgu renkli kart (kasa, envanter).
static func make_card_style(tint: Color, glow := 0.14) -> StyleBox:
	return _box(PANEL_BIOS.lerp(tint, glow), tint.lightened(0.15), tint.darkened(0.35), 2)


## Albüm çıkartması: beyaz kesme payı, içi açık tonda renk.
static func make_sticker_style(tint: Color) -> StyleBox:
	var body := PANEL_BEIGE.lerp(tint, 0.42)
	return _box(body, body.lightened(0.3), body.darkened(0.15), 1, SHADOW, INK_BLACK, 2, STICKER)


## Sarı yapışkan not.
static func make_note_style() -> StyleBox:
	return _box(Color("#FFE978"), Color("#FFF3AE"), Color("#E0BE3C"), 2)


static func make_band_style(tint: Color) -> StyleBox:
	return _box(tint, tint.lightened(0.5), tint.darkened(0.35), 3)


## Dünyanın bant rengi.
static func tape() -> Color:
	return GameManager.current_world.tape_color


## Pötikare masa örtüsü döşemesi (48x48).
static func cloth_texture(world: WorldData) -> ImageTexture:
	var key := "bez" + world.desk_color.to_html() + world.desk_stripe.to_html()
	if not _textures.has(key):
		var image := Image.create_empty(48, 48, false, Image.FORMAT_RGBA8)
		var mixed := world.desk_color.lerp(world.desk_stripe, 0.5)
		for y in 48:
			for x in 48:
				var bands := int(x < 24) + int(y < 24)
				var tint := world.desk_color if bands == 0 else (world.desk_stripe if bands == 2 else mixed)
				# Kesişmeyen yerlerde dokuma çizgisi görünür.
				if bands == 1 and (x + y) % 4 == 0:
					tint = world.desk_stripe
				image.set_pixel(x, y, tint)
		_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]


static func draw_cloth(canvas: CanvasItem, area: Rect2) -> void:
	canvas.draw_texture_rect(cloth_texture(GameManager.current_world), area, true)


## Küçük konuşma balonu. tip, balonun ucunun geldiği noktadır.
static func draw_bubble(canvas: CanvasItem, tip: Vector2, line: String) -> void:
	if line.is_empty():
		return
	var font := ThemeDB.fallback_font
	var width := ceilf(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x)
	var body := Rect2(tip + Vector2(-width * 0.5 - 4, -16), Vector2(width + 8, 12))
	# Balon ekranın dışına taşmaz.
	var origin := canvas.get_global_transform_with_canvas() if canvas is Node2D else Transform2D.IDENTITY
	var left := (origin * body.position).x
	var push := maxf(0.0, 4.0 - left) - maxf(0.0, left + body.size.x - 636.0)
	body.position.x += push
	canvas.draw_rect(body.grow(1), INK_BLACK)
	canvas.draw_colored_polygon(PackedVector2Array([tip + Vector2(-4, -4), tip + Vector2(4, -4), tip + Vector2(0, 2)]), INK_BLACK)
	canvas.draw_rect(body, STICKER)
	canvas.draw_colored_polygon(PackedVector2Array([tip + Vector2(-2, -4), tip + Vector2(2, -4), tip]), STICKER)
	canvas.draw_string(font, body.position + Vector2(4, 9), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, INK_BLACK)


## Simgenin çevresine beyaz kesme payı ekler. pad: her kenara eklenen piksel.
static func sticker_texture(source: Texture2D, pad := 1) -> ImageTexture:
	var key := "cikartma%d_%d" % [source.get_instance_id(), pad]
	if _textures.has(key):
		return _textures[key]
	var from := source.get_image()
	if from.is_compressed():
		from.decompress()
	from.convert(Image.FORMAT_RGBA8)
	var extent := from.get_size() + Vector2i.ONE * pad * 2
	var image := Image.create_empty(extent.x, extent.y, false, Image.FORMAT_RGBA8)
	for y in from.get_height():
		for x in from.get_width():
			if from.get_pixel(x, y).a > 0.5:
				image.fill_rect(Rect2i(x, y, pad * 2 + 1, pad * 2 + 1), STICKER)
	image.blend_rect(from, Rect2i(Vector2i.ZERO, from.get_size()), Vector2i(pad, pad))
	_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]


static func make_button_styles(accent: Color = Color.TRANSPARENT, is_dark := false) -> Dictionary:
	var key := accent.to_html() + str(is_dark)
	if _buttons.has(key):
		return _buttons[key]
	var body := accent if accent.a > 0.0 else CARDBOARD
	if is_dark:
		body = PANEL_BIOS.lightened(0.08)
	var dark := body.darkened(0.32)
	var off := PANEL_BIOS if is_dark else PANEL_BEIGE.lerp(BEVEL_DARK, 0.35)
	# Basılı düğme 2 px çöker, dudağı kaybolur; toplam boyu değişmez.
	var styles := {
		"normal": _box(body, body.lightened(0.45), dark, 3).duplicate(),
		"hover": _box(body.lightened(0.22), BEVEL_LIGHT, dark, 3).duplicate(),
		"pressed": _box(body.darkened(0.08), body.darkened(0.2), dark, 1, SHADOW, INK_BLACK, 0, WOOD, 2).duplicate(),
		"disabled": _box(off, off, off.darkened(0.15), 1).duplicate(),
	}
	for state: String in styles:
		var style: StyleBoxTexture = styles[state]
		var sink := 1 if state == "pressed" else 0
		style.content_margin_left = 4
		style.content_margin_right = 4
		style.content_margin_top = 1 + sink * 2
		style.content_margin_bottom = 3 - sink * 2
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
	button.add_theme_color_override("font_disabled_color", TEXT_DIM if is_dark else Color("#6E6350"))
	button.add_theme_font_override("font", TITLE_FONT)
	if not button.has_meta(&"wobble"):
		button.set_meta(&"wobble", true)
		button.mouse_entered.connect(_wobble.bind(button))


# İmleç gelince çıkartma gibi hafifçe yamulup yerine oturur.
static func _wobble(button: Button) -> void:
	if button.disabled or not button.is_inside_tree():
		return
	button.pivot_offset = button.size * 0.5
	var tween := button.create_tween()
	tween.tween_property(button, "rotation", deg_to_rad(120.0 / maxf(60.0, button.size.x)), 0.05)
	tween.tween_property(button, "rotation", 0.0, 0.28).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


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
	bar.add_theme_stylebox_override("background", _box(BG_CRT, BG_CRT, BG_CRT, 1, SHADOW if shadow else 0))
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


## Kara tahta üstündeki kaydırma çubuğu.
static func apply_scroll(bar: ScrollBar) -> void:
	bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bar.custom_minimum_size.x = 11
	bar.add_theme_stylebox_override("scroll", fill_style(PANEL_BIOS.darkened(0.35)))
	bar.add_theme_stylebox_override("scroll_focus", fill_style(PANEL_BIOS.darkened(0.35)))
	bar.add_theme_stylebox_override("grabber", _box(CARDBOARD, BEVEL_LIGHT, CARDBOARD.darkened(0.32), 2, 0))
	for state in ["grabber_highlight", "grabber_pressed"]:
		bar.add_theme_stylebox_override(state, _box(ACCENT_AMBER, BEVEL_LIGHT, ACCENT_AMBER.darkened(0.32), 2, 0))


static func _thumb(lit: bool) -> ImageTexture:
	var image := Image.create_empty(9, 17, false, Image.FORMAT_RGBA8)
	image.fill(INK_BLACK)
	image.fill_rect(Rect2i(1, 1, 7, 15), ACCENT_AMBER if lit else CARDBOARD)
	image.fill_rect(Rect2i(1, 13, 7, 3), CARDBOARD.darkened(0.32))
	image.fill_rect(Rect2i(4, 4, 1, 7), INK_BLACK)
	return ImageTexture.create_from_image(image)


## Koli bandı: uçları tırtıklı, üstünde ince çizgiler.
static func make_tape_texture(tint: Color, w: int, h: int) -> ImageTexture:
	w = maxi(8, w)
	h = maxi(4, h)
	var key := "bant%s%d_%d" % [tint.to_html(), w, h]
	if _textures.has(key):
		return _textures[key]
	var image := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		var tooth := absi(y % 6 - 3)
		for x in range(tooth, w - (3 - tooth)):
			var tone := tint
			if y == 0:
				tone = tint.lightened(0.35)
			elif y == h - 1:
				tone = tint.darkened(0.22)
			elif (x + y * 2) % 23 < 2:
				tone = tint.lightened(0.14)
			image.set_pixel(x, y, tone)
	_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]


## Boyutu çağıran verir. Kapatma düğmesi için close_button(bar), yazı değiştirmek için set_title kullan.
static func build_title_bar(title_text: String, bar_color: Color = HEADER_DARK, show_close: bool = false) -> Control:
	var bar := Control.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := TextureRect.new()
	back.name = "Back"
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bar.add_child(back)
	var caption := Label.new()
	caption.name = "Caption"
	caption.text = title_text
	caption.clip_text = true
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_override("font", TITLE_FONT)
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
		apply_button(close, ACCENT_RED)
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


static func set_title(bar: Control, text: String) -> void:
	var caption := bar.get_node("Caption") as Label
	if caption.text != text:
		caption.text = text
		_paint_title(bar)


static func close_button(bar: Control) -> Button:
	return bar.get_node("Close") as Button


static func tint_title_bar(bar: Control, bar_color: Color) -> void:
	bar.set_meta(&"tint", bar_color)
	_paint_title(bar)


static func _paint_title(bar: Control) -> void:
	var tint: Color = bar.get_meta(&"tint")
	if tint.is_equal_approx(HEADER_DARK):
		tint = tape()
	var caption := bar.get_node("Caption") as Label
	var back := bar.get_node("Back") as TextureRect
	# Bant yazı kadar uzundur, pencereyi boydan boya kaplamaz.
	var words := TITLE_FONT.get_string_size(caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, caption.get_theme_font_size("font_size")).x
	var width := minf(bar.size.x - (18 if bar.has_node("Close") else 0), words + 24)
	back.visible = not caption.text.is_empty() and width > 8
	if back.visible:
		back.texture = make_tape_texture(tint, int(width), int(bar.size.y))
		back.size = back.texture.get_size()
	caption.add_theme_color_override("font_color", TEXT_DARK if tint.get_luminance() > 0.3 else Color.WHITE)
	if bar.has_node("Close"):
		var close := close_button(bar)
		close.size = Vector2(14, minf(14, bar.size.y))
		close.position = Vector2(bar.size.x - 14, floorf((bar.size.y - close.size.y) / 2))


static func _draw_cross(button: Button) -> void:
	var shift := 1 if button.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED] else 0
	for i in 5:
		button.draw_rect(Rect2(4 + i, 3 + i + shift, 2, 1), STICKER)
		button.draw_rect(Rect2(8 - i, 3 + i + shift, 2, 1), STICKER)


## Pencere gövdesi ve üst çubuğu birlikte kurar, üst çubuğu döndürür.
static func dress_window(panel: Panel, title_text: String, show_close := false, bar_color := HEADER_DARK, is_dark := false) -> Control:
	apply_panel(panel, make_window_style(is_dark))
	var bar := build_title_bar(title_text, bar_color, show_close)
	panel.add_child(bar)
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 5
	bar.offset_right = -4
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
