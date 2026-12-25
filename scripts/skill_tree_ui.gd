extends CanvasLayer
## Yetenek defteri. World 2'nin ağacı (td/td_tree_ui.gd) bunu miras alır, aşağıdaki "kanca" işlevlerini değiştirir.

const Art := preload("res://scripts/pixel_art.gd")
const ZOOMS := [0.18, 0.5, 1.0, 1.5]
## Kareli defterin kare boyu (yakınlık 1 iken).
const SQUARE := 16.0
const CARD := Vector2(80, 58)
const ICON := 32.0
const NAME_SIZE := Vector2(78, 21)
const LEVEL_SIZE := Vector2(30, 12)
var _zoom := 2
var _drag := false
var _panning := false
var _down: Vector2
var _start: Vector2
var _zoom_label := Label.new()
var _reset := Button.new()
var _confirm := Timer.new()
var _regions: Array[Label] = []
const Icons := preload("res://scripts/upgrade_icons.gd")
## Alt ve üst kara tahtadaki tebeşir renkleri. Defterdeki yazılar RetroUI.PEN_* kullanır.
const READY := RetroUI.ACCENT_GREEN
const WAITING := RetroUI.TEXT_LIGHT
const GOLD := RetroUI.ACCENT_AMBER
const UNKNOWN := "unknown"
const REFUSE := 0.45
## Kök kartın çocukları hangi bölgeye ait.
const BRANCHES := {
	"SALDIRI": ["attack_speed", "finger_7", "crit_chance", "jp_rage_unlock"],
	"EKONOMI": ["storage_capacity", "slop_farm"],
	"BOTLAR": ["swarm_bots", "guard"],
	"SAVUNMA": ["max_hp"],
	"KES-YAPIŞTIR": ["kes_makas"],
}
const TINTS := {"SALDIRI": RetroUI.PEN_RED, "EKONOMI": RetroUI.PEN_GREEN, "BOTLAR": RetroUI.PEN_GOLD, "SAVUNMA": RetroUI.PEN_BLUE, "KES-YAPIŞTIR": RetroUI.PEN_TEAL}

var _window := Control.new()
var _canvas := Control.new()
var _count := Label.new()
var _names: Dictionary[String, Label] = {}
var _hover := ""
var _tag := Label.new()
var _frame := Control.new()
var _bar: Control
var _bought := {}
## Alinamayan kartlar: titrer ve ustleri kirmizi kalemle cizilir.
var _refused := {}
var _last_run := ""
var _start_button := Button.new()
var _dex := Button.new()
var _case := Button.new()
var _freaks := Button.new()
var _wardrobe := Button.new()
## Görülen filmleri ve anlatılanları yeniden oynatan pencere (replay_ui.gd).
var _cinema := Button.new()
var _phase := 0.0
var _root: UpgradeData

var _panel := Panel.new()
var _top := Control.new()
var _bottom := Control.new()
var _balance := Label.new()
var _title := Label.new()
var _status := Label.new()
var _description := Label.new()
var _hint := Label.new()
var _toggle := Button.new()
var _levels: Dictionary[String, Label] = {}
var _textures: Dictionary[String, Texture2D] = {}
var _mystery: Texture2D = RetroUI.sticker_texture(Icons.texture(UNKNOWN))
var _icons: Dictionary[String, TextureRect] = {}
var _cards: Dictionary[String, Button] = {}
var _links: Dictionary[String, Line2D] = {}
var _by_id: Dictionary[String, UpgradeData] = {}
var _selected: UpgradeData


func _ready() -> void:
	RetroUI.apply_panel(_panel, RetroUI.fill_style(RetroUI.BG_CRT))
	add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.clip_contents = true
	var toolbar := _build_strip(_top, false, 44)
	_bar = RetroUI.dress_window(toolbar, "")
	# Kâğıt çerçevenin içi kara tahta, durum renkleri burada okunaklı kalır.
	var screen := Panel.new()
	RetroUI.apply_panel(screen, RetroUI.make_inset_style())
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_strip(_bottom, true, 56).add_child(screen)
	screen.get_parent().move_child(screen, 0)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 3)
	for label: Label in [_balance, _count, _zoom_label]:
		RetroUI.apply_panel(label, RetroUI.make_inset_style())
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label(_top, _balance, Vector2(0, 0), Vector2(78, 22), 10)
	_balance.add_theme_color_override("font_color", READY)
	_label(_top, _count, Vector2(82, 0), Vector2(80, 22), 9)
	_count.add_theme_color_override("font_color", GOLD)
	_nav(_top, Button.new(), "-", 166, 24, _zoom_center.bind(-1))
	_label(_top, _zoom_label, Vector2(194, 0), Vector2(70, 22), 9)
	_nav(_top, Button.new(), "+", 268, 24, _zoom_center.bind(1))
	# Dördü de açılana kadar görünmez; yerleri sabittir ki sonradan kaymasın.
	_nav(_top, _freaks, "UCUBELER", 296, 72, _open_album.bind(1))
	add_child(_confirm)
	_confirm.one_shot = true
	_confirm.timeout.connect(_cancel)
	_nav(_top, _case, "", 372, 98, GameManager.case_requested.emit)
	_nav(_top, _dex, "", 474, 72, _open_album.bind(0))
	_nav(_top, _wardrobe, "GARDIROP", 550, 74, GameManager.wardrobe_requested.emit)
	_window.position = Vector2(10, 48)
	_window.size = Vector2(620, 254)
	_window.clip_contents = true
	_panel.add_child(_window)
	_canvas.name = "TreeCanvas"
	_canvas.size = _window.size
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.add_child(_canvas)
	_build_tag()
	_build_start()
	_build_reset()
	_window.draw.connect(_draw_grid)
	_window.gui_input.connect(_navigate)
	_window.mouse_exited.connect(_set_hover.bind(""))
	_window.mouse_default_cursor_shape = Control.CURSOR_DRAG
	GameManager.xp_changed.connect(_refresh)
	_center()
	_label(_bottom, _title, Vector2(4, 4), Vector2(278, 16), 10)
	_label(_bottom, _status, Vector2(286, 4), Vector2(334, 16), 10)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label(_bottom, _description, Vector2(4, 20), Vector2(612, 16), 9)
	_description.modulate = RetroUI.TEXT_LIGHT
	_label(_bottom, _hint, Vector2(4, 35), Vector2(612, 16), 9)
	_nav(_bottom, _toggle, "", 542, 78, func() -> void: _flip(_selected))
	_toggle.position.y = 25
	_toggle.hide()
	_hint.modulate = RetroUI.TEXT_DIM
	for data in GameManager.get_upgrades():
		_by_id[data.id] = data
		if data.parent_id.is_empty():
			_root = data
	for data: UpgradeData in _by_id.values():
		_add_card(data)
	_place_regions()
	GameManager.prestige_changed.connect(_refresh.unbind(1))
	GameManager.skill_tree_changed.connect(_set_open)
	GameManager.storage_changed.connect(_on_storage_changed)
	GameManager.upgrades_changed.connect(_refresh)
	GameManager.slopdex_changed.connect(_refresh)
	GameManager.keys_changed.connect(_refresh.unbind(1))
	GameManager.run_ended.connect(_remember_run)
	GameManager.progress_restored.connect(func() -> void: _last_run = "")
	_zoom_at(0, _window.size / 2)
	_set_open(GameManager.is_skill_tree_open)


func _build_strip(content: Control, bottom: bool, height: int) -> Panel:
	var background := Panel.new()
	_panel.add_child(background)
	RetroUI.apply_panel(background, RetroUI.make_window_style())
	background.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE if bottom else Control.PRESET_TOP_WIDE)
	if bottom:
		background.offset_top = -height
	else:
		background.offset_bottom = height
	var margins := MarginContainer.new()
	background.add_child(margins)
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not bottom:
		margins.offset_top = 18
	margins.add_theme_constant_override("margin_left", 8)
	margins.add_theme_constant_override("margin_right", 8)
	margins.clip_contents = true
	content.clip_contents = true
	margins.add_child(content)
	return background


# Yakinlik ne olursa olsun imlecin altindaki kartin tam adi okunur.
func _build_tag() -> void:
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.z_index = 2
	_frame.draw.connect(_draw_frame)
	_window.add_child(_frame)
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.z_index = 2
	_tag.add_theme_font_size_override("font_size", 10)
	_tag.add_theme_font_override("font", RetroUI.TITLE_FONT)
	_tag.add_theme_color_override("font_color", RetroUI.TEXT_DARK)
	RetroUI.apply_panel(_tag, RetroUI.make_note_style())
	_window.add_child(_tag)
	_frame.hide()
	_tag.hide()


func _build_start() -> void:
	RetroUI.apply_button(_start_button, RetroUI.ACCENT_GREEN)
	SettingsManager.binds_changed.connect(_label_keys)
	_label_keys()
	_start_button.focus_mode = Control.FOCUS_NONE
	_start_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_start_button.z_index = 3
	_start_button.position = Vector2(474, 260)
	_start_button.size = Vector2(150, 34)
	_start_button.pressed.connect(GameManager.request_run)
	_panel.add_child(_start_button)
	_nav(_panel, _cinema, "SİNEMA", 474, 78, func() -> void: get_parent().get_node("ReplayUI").open())
	_cinema.position.y = 242
	_cinema.size.y = 15
	_cinema.z_index = 3
	_cinema.add_theme_font_size_override("font_size", 8)


# Göze batmasın diye YENİ TUR'un üstünde küçük ve soluk durur; sıfırlanacak JP kartı yoksa hiç görünmez.
func _build_reset() -> void:
	_nav(_panel, _reset, "JP SIFIRLA", 556, 68, _respec)
	_reset.position.y = 242
	_reset.size.y = 15
	_reset.z_index = 3
	_reset.add_theme_font_size_override("font_size", 8)
	_reset.modulate.a = 0.7
	_reset.hide()


func _open_album(page: int) -> void:
	GameManager.album_page = page
	GameManager.is_slopdex_open = true


func _label_keys() -> void:
	var key := SettingsManager.key_name(&"start")
	_start_button.text = "YENI TUR [%s]" % key
	_start_button.add_theme_font_size_override("font_size", 14 if key.length() <= 5 else 11)
	_dex.text = "SLOPDEX [%s]" % SettingsManager.key_name(&"slopdex")
	_refresh()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"start"):
		get_viewport().set_input_as_handled()
		GameManager.request_run()


func _remember_run(summary: Dictionary) -> void:
	_last_run = "   /   Son tur: %d sn, +%s, +%d XP, Boss %%%d" % [
		summary.time, GameManager.format_bytes(summary.bytes), summary.xp, floori(100.0 * summary.boss_progress)]


func _nav(parent: Control, button: Button, caption: String, x: int, width: int, action: Callable) -> void:
	RetroUI.apply_button(button)
	button.add_theme_font_size_override("font_size", 10)
	button.clip_text = true
	button.position = Vector2(x, 0)
	button.text = caption
	button.size = Vector2(width, 22)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	parent.add_child(button)


func _label(parent: Control, label: Label, pos: Vector2, extent: Vector2, font_size: int) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.clip_text = true
	label.position = pos
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	label.size = extent


# Kareli defter sayfası. Kareler tuvalle birlikte kayar, delikler ve kenar çizgisi yerinde durur.
func _draw_grid() -> void:
	var page := Rect2(Vector2.ZERO, _window.size)
	_window.draw_rect(page, RetroUI.PANEL_BEIGE)
	var step := SQUARE * _canvas.scale.x
	while step < 10.0:
		step *= 2.0
	var shift := _canvas.position.posmod(step)
	var x := shift.x
	while x < page.size.x:
		_window.draw_rect(Rect2(roundf(x), 0, 1, page.size.y), RetroUI.GRID_BLUE)
		x += step
	var y := shift.y
	while y < page.size.y:
		_window.draw_rect(Rect2(0, roundf(y), page.size.x, 1), RetroUI.GRID_BLUE)
		y += step
	_window.draw_rect(Rect2(20, 0, 1, page.size.y), Color(RetroUI.PEN_RED, 0.45))
	for i in 10:
		_window.draw_circle(Vector2(10, 16 + i * 25), 4, RetroUI.BEVEL_DARK)
		_window.draw_circle(Vector2(10, 17 + i * 25), 3, RetroUI.BG_CRT)


# Cetvelsiz çekilmiş kalem çizgisi.
func _scribble(from: Vector2, to: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	# Kilitli simgeler yarı saydamdır, çizgi simgenin altına girmez.
	var gap := from.direction_to(to) * minf(23.0, from.distance_to(to) * 0.3)
	from += gap
	to -= gap
	var side := gap.normalized().orthogonal()
	var count := maxi(3, int(from.distance_to(to) / 16.0))
	for i in count + 1:
		var t := float(i) / count
		points.append(from.lerp(to, t) + side * sin(t * PI) * (4.0 * sin(from.x + to.y) + 1.4 * sin(i * 2.3 + to.x)))
	return points


# Satın alma: çıkartma sayfaya şak diye yapışır.
func _celebrate(data: UpgradeData) -> void:
	_bought[data.id] = 0.0
	var icon := _icons[data.id]
	icon.scale = Vector2.ONE * 1.9
	icon.create_tween().tween_property(icon, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	RetroUI.pop_label(_status, 1.12)


func _place_regions(branches := BRANCHES, tints := TINTS) -> void:
	for caption: String in branches:
		var sum := Vector2.ZERO
		var reach := 0.0
		for data: UpgradeData in _by_id.values():
			var head := data
			while _by_id.has(head.parent_id) and _by_id[head.parent_id] != _root:
				head = _by_id[head.parent_id]
			if head.id in branches[caption]:
				sum += data.tree_position
				reach = maxf(reach, data.tree_position.length())
		_region(caption, sum.normalized() * (reach + 72.0) - Vector2(34, 8), tints[caption])


func _region(caption: String, pos: Vector2, tint: Color) -> void:
	var label := Label.new()
	label.text = caption
	label.z_index = 1
	label.position = pos
	label.size = Vector2(maxf(68.0, RetroUI.TITLE_FONT.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 4.0), 16)
	label.pivot_offset = label.size * 0.5
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = tint
	label.add_theme_font_override("font", RetroUI.TITLE_FONT)
	label.add_theme_font_size_override("font_size", 14)
	label.rotation = -0.06
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(label)
	_regions.append(label)


func _center() -> void:
	_canvas.position = _window.size / 2
	_canvas.scale = Vector2.ONE
	_zoom = 2
	_zoom_at(0, _window.size / 2)


func _zoom_center(step: int) -> void:
	_zoom_at(step, _window.size / 2)


func _zoom_at(step: int, focus: Vector2) -> void:
	var point := (focus - _canvas.position) / _canvas.scale
	_zoom = clampi(_zoom + step, 0, ZOOMS.size() - 1)
	_canvas.scale = Vector2.ONE * ZOOMS[_zoom]
	_canvas.position = _window.size / 2 if _zoom == 0 else focus - point * _canvas.scale
	_zoom_label.text = "Zoom: %.1fx" % ZOOMS[_zoom]
	# Yazi buyutulmus dokuyla degil, o boyutta yeniden cizilir: her yakinlikta net kalir.
	var zoom: float = ZOOMS[_zoom]
	for label in _regions:
		label.scale = Vector2.ONE / zoom
	for id in _names:
		_names[id].visible = _zoom > 1 and id != _hover
		_levels[id].visible = _zoom > 1
		if _zoom > 1:
			_sharpen(_names[id], NAME_SIZE, zoom)
			_sharpen(_levels[id], LEVEL_SIZE, zoom)
	_window.queue_redraw()
	_place_tag()


func _sharpen(label: Label, extent: Vector2, zoom: float) -> void:
	label.scale = Vector2.ONE / zoom
	label.add_theme_font_size_override("font_size", roundi(8 * zoom))
	label.add_theme_constant_override("outline_size", roundi(4 * zoom))
	label.size = extent * zoom


func _pick(point: Vector2) -> UpgradeData:
	var local := (point - _canvas.position) / _canvas.scale
	for id in _cards:
		var card := _cards[id]
		if card.visible and card.get_rect().has_point(local):
			return _by_id[id]
	return null


func _navigate(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if _drag:
			if _down.distance_to(event.position) >= 4:
				_panning = true
			if _panning:
				_canvas.position = _start + event.position - _down
				_window.queue_redraw()
		else:
			var hovered := _pick(event.position)
			_window.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if hovered else Control.CURSOR_DRAG
			_set_hover(hovered.id if hovered != null else "")
			if hovered != null:
				_inspect(hovered)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_down = event.position
				_start = _canvas.position
				_drag = true
				_panning = false
			elif _drag:
				_drag = false
				if _panning or _down.distance_to(event.position) >= 4:
					_canvas.position = _start + event.position - _down
				else:
					var data := _pick(_down)
					if data != null and _pick(event.position) == data:
						_buy(data)
		elif event.pressed and not _drag:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_zoom_at(1, event.position)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_zoom_at(-1, event.position)


func _cancel() -> void:
	_confirm.stop()
	_reset.text = "JP SIFIRLA"


func _respec() -> void:
	if _confirm.is_stopped():
		_reset.text = "ONAYLA?"
		_confirm.start(3)
	else:
		_cancel()
		GameManager.respec_jp_upgrades()


func _set_hover(id: String) -> void:
	if id == _hover:
		return
	if _names.has(_hover):
		_names[_hover].visible = _zoom > 1
	_hover = id
	_dress_tag()


func _dress_tag() -> void:
	if _names.has(_hover):
		_names[_hover].hide()
		_tag.text = _names[_hover].text
		_tag.reset_size()
	_place_tag()


func _place_tag() -> void:
	var card: Button = _cards.get(_hover)
	_tag.visible = card != null and card.visible
	_frame.visible = _tag.visible
	if not _tag.visible:
		return
	var zoom := _canvas.scale.x
	var side := ICON * zoom
	var spot := _canvas.position + (card.position + Vector2((CARD.x - ICON) * 0.5, 0)) * zoom
	_frame.position = (spot - Vector2(5, 5)).round()
	_frame.size = Vector2.ONE * roundf(side + 10)
	_frame.queue_redraw()
	var y := spot.y + side + 6
	if y + _tag.size.y > _window.size.y - 4:
		y = spot.y - _tag.size.y - 8
	_tag.position = Vector2(clampf(spot.x + (side - _tag.size.x) * 0.5, 2, _window.size.x - _tag.size.x - 4), y).round()


# İmlecin altındaki kart kırmızı kalemle daire içine alınır.
func _draw_frame() -> void:
	var center := _frame.size * 0.5
	var reach := center * 1.12 + Vector2(3, 1)
	var loop := PackedVector2Array()
	for i in 34:
		var a := -2.2 + i * TAU / 28
		loop.append(center + Vector2.from_angle(a) * (reach + Vector2.ONE * (i * 0.13 + 1.2 * sin(i * 1.7 + floorf(_phase * 1.3)))))
	_frame.draw_polyline(loop, RetroUI.PEN_RED, 2.0)


# ---- Kancalar: ağacın hangi oyuna baktığı yalnızca burada yazar.

func _level_of(id: String) -> int:
	return GameManager.get_upgrade_level(id)


func _can_buy(data: UpgradeData) -> bool:
	return GameManager.can_buy_upgrade(data)


func _is_open(data: UpgradeData) -> bool:
	return GameManager.is_upgrade_unlocked(data)


func _reveal_all() -> bool:
	return GameManager.debug_reveal_all_upgrades


## Henüz açılmamış kartın köşesindeki sürüm yazısı.
func _stage_mark(data: UpgradeData) -> String:
	return "v%d" % (data.min_prestige + 1) if GameManager.prestige < data.min_prestige else ""


func _price_mark(data: UpgradeData) -> String:
	return ("%d CK" if data.currency_type == "core" else "%d JP") % GameManager.get_upgrade_cost(data)


func _art_of(data: UpgradeData) -> Texture2D:
	var orb := GameManager.orb_of_card(data)
	if orb != null:
		# Orb çizimleri zaten beyaz kesme payıyla gelir.
		return CastArt.portrait(orb.art)
	var plain := Icons.texture(data.id)
	return RetroUI.sticker_texture(plain, maxi(1, plain.get_width() >> 4))


# Kart = deftere yapıştırılmış çıkartma. Alınabilen fosforlu kalemle taranır, biten çift çerçevelenir.
func _draw_card(data: UpgradeData) -> void:
	var button := _cards[data.id]
	var level := _level_of(data.id)
	var left := (CARD.x - ICON) * 0.5
	if _can_buy(data):
		var glow := 0.55 + 0.25 * sin(_phase)
		var marker := Color("fff04d") if data.currency_type == "byte" else (Color("ffb84d") if data.currency_type == "jp" else Color("6fe6e0"))
		for i in 4:
			var y := -3.0 + i * 10.5
			button.draw_line(Vector2(left - 9 + (i % 2) * 3, y + 3), Vector2(left + ICON + 8 - (i % 2) * 2, y), Color(marker, glow), 11.0)
	elif level >= data.max_level:
		for grow: float in [4.0, 7.0]:
			button.draw_rect(Rect2(left, 0, ICON, ICON).grow(grow), Color(RetroUI.PEN_RED, 0.8), false, 1)
	if _refused.has(data.id):
		var ink := Color(RetroUI.PEN_RED, 1.0 - _refused[data.id] / REFUSE)
		var box := Rect2(left - 2, -2, ICON + 4, ICON + 4)
		button.draw_line(box.position, box.end, ink, 3.0)
		button.draw_line(Vector2(box.end.x, box.position.y), Vector2(box.position.x, box.end.y), ink, 3.0)
	if _bought.has(data.id):
		var t: float = _bought[data.id] / 0.6
		for i in 12:
			var ray := Vector2.from_angle(i * TAU / 12 + 0.2)
			var at := Vector2(CARD.x * 0.5, ICON * 0.5)
			button.draw_line(at + ray * (24 + 26 * t), at + ray * (30 + 34 * t), Color(_tint(data), 1.0 - t), 3.0)


# Alınabilen kartın köşesindeki "+" etiketi.
func _draw_mark(mark: Control, data: UpgradeData) -> void:
	if not _can_buy(data):
		return
	var lift := Vector2(0, -1.5 * absf(sin(_phase)))
	mark.draw_circle(Vector2(6, 6) + lift, 7, RetroUI.STICKER)
	mark.draw_circle(Vector2(6, 6) + lift, 6, RetroUI.INK_BLACK)
	mark.draw_circle(Vector2(6, 6) + lift, 5, _tint(data))
	mark.draw_rect(Rect2(Vector2(3, 5) + lift, Vector2(6, 2)), Color.WHITE)
	mark.draw_rect(Rect2(Vector2(5, 3) + lift, Vector2(2, 6)), Color.WHITE)


# Deftere yazılan kalemin rengi para birimini anlatır.
func _tint(data: UpgradeData) -> Color:
	match data.currency_type:
		"jp":
			return RetroUI.PEN_GOLD
		"core":
			return RetroUI.PEN_TEAL
	return RetroUI.PEN_BLUE if _level_of(data.id) == 0 else RetroUI.PEN_GREEN


func _add_card(data: UpgradeData) -> void:
	var special := data.currency_type != "byte"
	var parent: UpgradeData = _by_id.get(data.parent_id)
	var lift := Vector2(0, ICON * 0.5 - CARD.y * 0.5)
	if parent != null:
		var line := Line2D.new()
		line.points = _scribble(parent.tree_position + lift, data.tree_position + lift)
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.width = 3 if special else 2
		line.show_behind_parent = true
		_canvas.add_child(line)
		_links[data.id] = line

	var button := Button.new()
	button.flat = true
	button.z_index = 1
	button.size = CARD
	button.position = data.tree_position - CARD / 2
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.draw.connect(_draw_card.bind(data))
	_canvas.add_child(button)
	_cards[data.id] = button
	var icon := TextureRect.new()
	_textures[data.id] = _art_of(data)
	icon.texture = _textures[data.id]
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Kesme payı simgenin dışına taşar.
	icon.size = Vector2(ICON + 4, ICON + 4)
	icon.position = Vector2((CARD.x - ICON) * 0.5 - 2, -2)
	icon.pivot_offset = icon.size * 0.5
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)
	_icons[data.id] = icon
	var mark := Control.new()
	mark.position = Vector2(icon.position.x - 3, -6)
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.draw.connect(_draw_mark.bind(mark, data))
	button.add_child(mark)
	button.draw.connect(mark.queue_redraw)
	var caption := Label.new()
	caption.text = data.title
	caption.position = Vector2(1, ICON + 4)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.max_lines_visible = 2
	caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_constant_override("line_spacing", -2)
	caption.add_theme_color_override("font_color", RetroUI.TEXT_DARK)
	caption.add_theme_color_override("font_outline_color", RetroUI.PANEL_BEIGE)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(caption)
	_names[data.id] = caption
	var badge := Label.new()
	badge.position = Vector2(icon.position.x + ICON - 10, ICON - 11)
	badge.add_theme_font_override("font", RetroUI.TITLE_FONT)
	badge.add_theme_color_override("font_outline_color", RetroUI.STICKER)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(badge)
	_levels[data.id] = badge


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta * 4.0, TAU)
	_place_tag()
	_frame.queue_redraw()
	for id: String in _bought.keys():
		_bought[id] += delta
		_cards[id].queue_redraw()
		if _bought[id] > 0.6:
			_bought.erase(id)
	for id: String in _refused.keys():
		_refused[id] += delta
		var left := maxf(0.0, 1.0 - _refused[id] / REFUSE)
		_icons[id].position.x = (CARD.x - ICON) * 0.5 - 2 + 5.0 * left * sin(_refused[id] * 55.0)
		_cards[id].queue_redraw()
		if left <= 0.0:
			_refused.erase(id)
	for id in _icons:
		var icon := _icons[id]
		icon.rotation = lerp_angle(icon.rotation, 0.13 * sin(_phase * 2.0) if id == _hover else 0.0, minf(1.0, delta * 12.0))
	for data: UpgradeData in _by_id.values():
		if _cards[data.id].visible and _can_buy(data):
			_cards[data.id].queue_redraw()


func _exit_tree() -> void:
	GameManager.is_skill_tree_open = false


func _set_open(open: bool) -> void:
	_drag = false
	_cancel()
	visible = open
	set_process(open)
	var cinema := get_parent().get_node_or_null("ReplayUI")
	_cinema.visible = cinema != null and cinema.has_any()
	if open:
		_selected = _root
		_refresh()


func _on_storage_changed(_current: float, _capacity: float) -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	if not visible:
		return
	var goal := GameManager.current_world.boss_goal
	RetroUI.set_title(_bar, "VERESİYE DEFTERİ   /   SLOP v%d.0   /   Boss %d/%d%s" % [GameManager.prestige + 1, mini(GameManager.prestige, goal), goal, _last_run])
	_dex.visible = GameManager.is_slopdex_unlocked()
	_freaks.visible = not GameManager.melez_found.is_empty()
	_case.visible = GameManager.is_case_unlocked()
	_wardrobe.visible = GameManager.is_wardrobe_unlocked()
	_reset.visible = _by_id.values().any(func(data: UpgradeData) -> bool: return data.currency_type == "jp" and _level_of(data.id) > 0)
	var keys := 0 if GameManager.is_case_finished() else GameManager.boss_tokens
	_case.text = "KUSTURMATIK x%d" % keys if keys > 0 else "KUSTURMATIK [%s]" % SettingsManager.key_name(&"case")
	RetroUI.apply_button(_case, GOLD if keys > 0 else Color.TRANSPARENT)
	_balance.text = GameManager.format_bytes(GameManager.current_bytes)
	_count.text = "JP:%d  CEK:%d" % [GameManager.available_jp, GameManager.boss_cores]
	_refresh_cards()


func _refresh_cards() -> void:
	for data: UpgradeData in _by_id.values():
		var level := _level_of(data.id)
		var locked := not _is_open(data)
		var shown := _reveal_all() or level > 0 or not locked
		# Sis: açık kartların bir sonrası "?" görünür, daha ötesi gizlidir.
		var hinted := shown or _is_near(data)
		var button := _cards[data.id]
		button.visible = hinted
		button.queue_redraw()
		if _links.has(data.id):
			_links[data.id].visible = hinted
			_links[data.id].default_color = _tint(data) if level > 0 else Color(RetroUI.PENCIL, 0.45)
		var secret := hinted and not shown and not _peek(data)
		_icons[data.id].texture = _mystery if secret else _textures[data.id]
		_icons[data.id].modulate = Color.WHITE if shown else Color(0.86, 0.82, 0.76, 0.55)
		_names[data.id].text = "???" if secret else data.title
		_names[data.id].modulate = Color.WHITE if shown else Color(1, 1, 1, 0.5)
		var maxed := level >= data.max_level
		var state := "%d/%d" % [level, data.max_level] if shown else _stage_mark(data)
		var color := RetroUI.TEXT_DARK
		if data.is_toggleable_feature and maxed:
			var enabled := GameManager.is_feature_enabled(data.id)
			state = "ON" if enabled else "OFF"
			color = RetroUI.PEN_GREEN if enabled else RetroUI.PENCIL
		elif maxed:
			state = "TAMAM"
			color = RetroUI.PEN_RED
		elif shown and data.currency_type != "byte":
			state = _price_mark(data)
			color = _tint(data)
		elif _can_buy(data):
			color = RetroUI.PEN_GREEN
		_levels[data.id].text = state
		_levels[data.id].add_theme_color_override("font_color", color)
	_dress_tag()
	if _selected != null:
		_inspect(_selected if _cards[_selected.id].visible else _root)


## Bir önceki kartı alınmış ama sürümü (Boss) yetmeyen kartlar ne olduklarını gösterir.
func _peek(data: UpgradeData) -> bool:
	return data.parent_id.is_empty() or _level_of(data.parent_id) > 0


func _is_near(data: UpgradeData) -> bool:
	var parent: UpgradeData = _by_id.get(data.parent_id)
	return parent == null or _level_of(parent.id) > 0 or _is_open(parent)


func _effect_text(data: UpgradeData, _level: int) -> String:
	var g := GameManager
	match data.effect_type:
		"dmg_flat", "dmg_pct", "dmg_mult":
			return "El hasari   %d" % roundi(g.click_damage)
		"attack_speed":
			return "Vurus araligi   %.2f sn   (saniyede %.1f vurus)" % [g.hold_attack_interval, 1.0 / g.hold_attack_interval]
		"unlock_orb", "orb_kind":
			var orb := g.orb_of_card(data)
			return "%d HP   /   %s   /   %d XP" % [orb.max_hp * g.orb_scale, g.format_bytes(orb.byte_reward * g.reward_scale), orb.xp_reward]
		"orb_count":
			return "Sahnedeki orb   %d" % g.max_active_orbs
		"orb_respawn":
			return "Orb gelme suresi   %.2f sn" % g.orb_respawn_time
		"storage":
			return "Canta   %s   →   her seviye x2.2" % g.storage_limit_text()
		"byte_pct", "byte_mult":
			return "Toplam Byte carpani   x%.2f" % g.byte_multiplier
		"crit_chance", "crit_damage":
			return "Kritik sansi %%%d   /   Kritik hasar x%.2f" % [roundi(g.crit_chance * 100), g.crit_multiplier]
		"max_hp", "max_shield":
			return "Can %d   /   Kalkan %d" % [g.max_hp, g.max_shield]
		"drain":
			return "Can akisi -%%%d   /   su an basta %.1f/sn" % [roundi(g.drain_resist * 100), g.BASE_DRAIN * g.pressure * (1.0 - g.drain_resist)]
		"interns", "intern_dmg", "intern_speed":
			return "Stajyer %d   /   Hasar %d   /   Aralik %.2f sn" % [g.swarm_count, g.swarm_damage, g.swarm_interval]
		"reply_bots", "bot_damage", "bot_speed", "chain":
			return "Bot %d   /   Mail %d hedefe   /   Hasar %d   /   Aralik %.2f sn" % [g.electric_bot_count, g.chain_length + 1, g.electric_damage, g.electric_attack_interval]
		"turret", "turret_rate":
			return "%d mermi   /   %.2f sn arayla" % [int(g.stat("turret")), 1.7 / (1.0 + g.stat("turret_rate"))]
		"bot_all", "bot_mult":
			return "Bot hasar carpani   x%.2f" % g.bot_power
		"passive":
			return "Turda saniyede   %s" % g.format_bytes(g.stat("passive") * g.get_current_orb_base_byte() * g.byte_multiplier)
		"guard", "guard_dmg", "guard_speed", "guard_multi":
			return "Dayi %d   /   Terlik %d   /   Hasar %d   /   Aralik %.2f sn" % [int(g.stat("guard")), 1 + int(g.stat("guard_multi")), g.guard_damage, g.guard_interval]
		"slop_luck":
			return "Nadir esya sansi   x%.2f   (her Boss +%%%d)" % [g.slop_luck, roundi(g.LUCK_PER_BOSS * 100)]
		"hit_area":
			return "Vurus yaricapi   %d px" % g.cursor_radius()
		"heal_kill", "heal_orb", "shield_kill", "recoil", "revive", "flag", "unlock_chaos_pack":
			return ""
	return "Su anki toplam   +%%%d" % roundi(g.stat(data.effect_type) * 100)


func _inspect(data: UpgradeData) -> void:
	_selected = data
	var shown_text := GameManager.debug_reveal_all_upgrades or _peek(data)
	if not shown_text:
		var before: UpgradeData = _by_id.get(data.parent_id)
		_title.text = "???"
		_description.text = "Once '%s' kartini al." % (before.title if before != null else "?")
		_hint.text = ""
		_status.text = ""
		_toggle.hide()
		return
	var level: int = GameManager.get_upgrade_level(data.id)
	_title.text = "%s   %d/%d" % [data.title, level, data.max_level]
	_toggle.visible = data.is_toggleable_feature and level > 0
	_description.size = Vector2(526, 32) if data.is_toggleable_feature else Vector2(612, 16)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if data.is_toggleable_feature else TextServer.AUTOWRAP_OFF
	_hint.visible = not data.is_toggleable_feature
	_description.text = data.description.replace("[Caps Lock]", "[%s]" % SettingsManager.key_name(&"rage"))
	_hint.text = _effect_text(data, level)
	if data == _root:
		_hint.text += "    /    Sürükle: Gez    •    Tekerlek: Yakınlaştır"
	var cost: String = GameManager.format_bytes(GameManager.get_upgrade_cost(data))
	if data.currency_type == "core":
		cost = "%d CEKIRDEK" % GameManager.get_upgrade_cost(data)
		_hint.text = "Cekirdek yalnizca Boss keserek kazanilir."
	elif data.currency_type == "jp":
		cost = "%d JP" % GameManager.get_upgrade_cost(data)
		_hint.text = "JP sıfırlama ücretsizdir. Byte yükseltmeleri korunur."
		if GameManager.is_choice_locked(data):
			_hint.text = "[Diger secim alindigi icin kilitli — JP Sifirla ile degistir]"
		elif not data.secondary_required_id.is_empty():
			_hint.text = "Gerekenler   /   %s + %s" % [_by_id[data.parent_id].title, _by_id[data.secondary_required_id].title]
	_status.modulate = GOLD
	if _toggle.visible:
		var enabled := GameManager.is_feature_enabled(data.id)
		_status.text = "AKTIF" if enabled else "KAPALI"
		_status.modulate = READY if enabled else WAITING
		_toggle.text = "KAPAT" if enabled else "AC"
	elif level >= data.max_level:
		_status.text = "Maksimum seviye"
	elif GameManager.prestige < data.min_prestige:
		_status.text = "%d. Boss'u kes (SLOP v%d.0)" % [data.min_prestige, data.min_prestige + 1]
	elif GameManager.is_choice_locked(data):
		_status.text = "Seçim kilitli"
	elif not GameManager.is_upgrade_unlocked(data):
		var missing := data.parent_id if GameManager.get_upgrade_level(data.parent_id) == 0 else data.secondary_required_id
		var parent: UpgradeData = _by_id.get(missing)
		var requirement := parent.title if parent != null else data.parent_id
		_status.text = "Önce %s al   ·   %s" % [requirement, cost]
	elif data.currency_type == "byte" and not GameManager.debug_infinite_storage and GameManager.get_upgrade_cost(data) > maxf(GameManager.current_bytes, GameManager.max_storage):
		_status.text = "Depoyu büyüt   ·   %s" % cost
	elif GameManager.can_buy_upgrade(data):
		_status.text = "Satın almak için tıkla   ·   %s" % cost
		_status.modulate = READY
	else:
		_status.text = "Yetersiz %s   ·   %s" % [{"jp": "JP", "core": "Cekirdek"}.get(data.currency_type, "Byte"), cost]


func _buy(data: UpgradeData) -> void:
	_inspect(data)
	if _toggle.visible:
		_flip(data)
		return
	if GameManager.buy_upgrade(data):
		_celebrate(data)
		return
	if GameManager.get_upgrade_level(data.id) >= data.max_level:
		AudioManager.play_ui(&"sticker")
		return
	_refused[data.id] = 0.0
	if GameManager.is_upgrade_unlocked(data):
		AudioManager.play_ui(&"broke")
		# Yetmeyen para kirmizi yanip soner.
		var purse := _balance if data.currency_type == "byte" else _count
		RetroUI.pop_label(purse, 1.15)
		purse.create_tween().tween_property(purse, "modulate", Color.WHITE, 0.5).from(Color(3.0, 0.6, 0.6))
		GameManager.purchase_denied.emit()
	else:
		AudioManager.play_ui(&"locked")


func _flip(data: UpgradeData) -> void:
	GameManager.toggle_feature(data.id)
	AudioManager.play_ui(&"on" if GameManager.is_feature_enabled(data.id) else &"off")
