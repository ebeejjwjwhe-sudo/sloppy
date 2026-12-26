class_name W3GardiropUI
extends "res://scripts/menu_ui.gd"
## World 3 gardırobu. Hepsi bedava, fiyat ya da kilit yok.
## Seçimi changed(skin_id, trail_id) sinyaliyle bildirir; kayda kendisi yazmaz.

signal changed(skin_id: String, trail_id: String)

const THIN := preload("res://assets/fonts/sloppy.ttf")
const OFF_TITLE := "İz Kapalı"
const OFF_LINE := "Arkamda iz bırakmam. Zaten hafızam 1.44 MB."
const POSES: Array[String] = ["KOŞ", "BEKLE", "KES", "ZIPLA", "SIRT"]
const QUIPS: Array[String] = [
	"BELEŞ Mİ BU?",
	"YAKIŞTI MI?",
	"SÜRGÜM PARLIYOR",
	"SLOP DEĞİL TARZ",
	"DÖNÜP BAKTIM",
	"1.44 MB ŞIKLIK",
]
const CARD := Vector2(114, 84)
const GAP := Vector2(6, 6)
const NO_FRESH := "__yok__"

var game: W3Game
var skin_id := ""
var trail_id := ""

var _tab := 0
var _pose := 0
var _flip := 1
var _clock := 0.0
var _phase := -1
var _trail_tick := 0.0
var _poke := 0.0
var _bubble := ""
var _bubble_left := 0.0
var _hover_skin: String = NO_FRESH
var _hover_trail: String = NO_FRESH
var _fresh_skin: String = NO_FRESH
var _fresh_trail: String = NO_FRESH

var _stage := Control.new()
var _pose_buttons: Array[Button] = []
var _tab_skins: Button
var _tab_trails: Button
var _scroll := ScrollContainer.new()
var _shelf := Control.new()
var _skin_title: Label
var _skin_joke: Label
var _trail_title: Label
var _trail_joke: Label
var _live_cards: Array[Control] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.88)
	_place(shade, Rect2(0, 0, 640, 360))
	var window := _panel(Rect2(10, 10, 620, 340), RetroUI.make_window_style())
	var bar := RetroUI.dress_window(window, "KABİN.EXE   /   AVCI GARDIROBU", true)
	RetroUI.close_button(bar).pressed.connect(close)
	_build_stage()
	_build_info()
	_build_shelf()
	_sync_tabs()
	_sync_poses()
	_sync_info()
	_rebuild_shelf()


func _exit_tree() -> void:
	if visible and game != null:
		game.held = false


# ---------------------------------------------------------------- açılış / kapanış

## Dışarıdan mevcut seçimi yükler (sinyal yaymaz, kayda yazmaz).
func set_choice(new_skin: String, new_trail: String) -> void:
	skin_id = W3Skins.by_id(new_skin).id
	trail_id = new_trail if W3Iz.NAMES.has(new_trail) else ""
	if not is_node_ready():
		return
	_sync_info()
	_rebuild_shelf()
	_stage.queue_redraw()


func open() -> void:
	if visible:
		return
	if game != null and game.held:
		return
	visible = true
	if game != null:
		game.held = true
	_hover_skin = NO_FRESH
	_hover_trail = NO_FRESH
	_sync_tabs()
	_sync_poses()
	_sync_info()
	_rebuild_shelf()
	_stage.queue_redraw()
	AudioManager.play_ui(&"open")


func close() -> void:
	if not visible:
		return
	visible = false
	if game != null:
		game.held = false
	AudioManager.play_ui(&"close")


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func _input(event: InputEvent) -> void:
	if not visible or GameManager.is_admin_open or GameManager.guide_open:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


# ---------------------------------------------------------------- kurulum

func _put(parent: Control, item: Control, bounds: Rect2) -> void:
	item.position = bounds.position
	item.size = bounds.size
	parent.add_child(item)


func _build_stage() -> void:
	var frame := _panel(Rect2(18, 32, 216, 150), RetroUI.make_inset_style())
	_stage.clip_contents = true
	_stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stage.mouse_filter = Control.MOUSE_FILTER_STOP
	_stage.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_stage.draw.connect(_draw_stage)
	_stage.gui_input.connect(_on_stage_input)
	_put(frame, _stage, Rect2(4, 4, 208, 142))
	for i in POSES.size():
		var btn := _button(POSES[i], Rect2(18 + i * 44, 186, 40, 22), _set_pose.bind(i), PLAIN, 8)
		btn.focus_mode = Control.FOCUS_NONE
		_pose_buttons.append(btn)


func _build_info() -> void:
	var card := _panel(Rect2(18, 212, 216, 98), RetroUI.make_group_style())
	_skin_title = _card_label(card, Rect2(7, 5, 202, 15), 10, RetroUI.PEN_BLUE, true)
	_skin_joke = _card_label(card, Rect2(7, 20, 202, 28), 8, INK, false)
	_skin_joke.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_skin_joke.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_skin_joke.add_theme_constant_override("line_spacing", 1)
	var rule := ColorRect.new()
	rule.color = RetroUI.BEVEL_DARK
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_put(card, rule, Rect2(7, 50, 202, 1))
	_trail_title = _card_label(card, Rect2(7, 54, 202, 14), 9, RetroUI.PEN_TEAL, true)
	_trail_joke = _card_label(card, Rect2(7, 68, 202, 26), 8, INK, false)
	_trail_joke.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trail_joke.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_trail_joke.add_theme_constant_override("line_spacing", 1)
	var mix := _button("KARIŞTIR", Rect2(18, 314, 114, 25), _randomize, AMBER, 10)
	mix.focus_mode = Control.FOCUS_NONE
	var reset := _button("VARSAYILAN", Rect2(138, 314, 96, 25), _reset, PLAIN, 10)
	reset.focus_mode = Control.FOCUS_NONE


func _card_label(parent: Control, bounds: Rect2, font_size: int, tint: Color, bold: bool) -> Label:
	var item := Label.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.add_theme_font_size_override("font_size", font_size)
	if bold:
		item.add_theme_font_override("font", RetroUI.TITLE_FONT)
	item.add_theme_color_override("font_color", tint)
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.clip_text = true
	_put(parent, item, bounds)
	return item


func _build_shelf() -> void:
	_tab_skins = _button("KOSTÜMLER (%d)" % (W3Skins.all.size() + 1), Rect2(242, 32, 134, 24), _set_tab.bind(0), PLAIN, 10)
	_tab_skins.focus_mode = Control.FOCUS_NONE
	_tab_trails = _button("İZLER (%d)" % (W3Iz.NAMES.size() + 1), Rect2(382, 32, 108, 24), _set_tab.bind(1), PLAIN, 10)
	_tab_trails.focus_mode = Control.FOCUS_NONE
	var note := _label("HEPSİ BEDAVA", Rect2(496, 32, 126, 24), 9, RetroUI.PEN_GREEN, false)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	note.add_theme_font_override("font", RetroUI.TITLE_FONT)
	_panel(Rect2(242, 60, 380, 279), RetroUI.make_inset_style())
	_place(_scroll, Rect2(247, 65, 370, 269))
	_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	RetroUI.apply_scroll(_scroll.get_v_scroll_bar())
	_shelf.mouse_filter = Control.MOUSE_FILTER_PASS
	_shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_shelf)


# ---------------------------------------------------------------- etkileşim

func _set_tab(index: int) -> void:
	if _tab == index:
		return
	_tab = index
	_scroll.scroll_vertical = 0
	_hover_skin = NO_FRESH
	_hover_trail = NO_FRESH
	AudioManager.play_ui(&"page")
	_sync_tabs()
	_sync_info()
	_rebuild_shelf()


func _set_pose(index: int) -> void:
	_pose = clampi(index, 0, POSES.size() - 1)
	_sync_poses()
	_stage.queue_redraw()


func _sync_tabs() -> void:
	RetroUI.apply_button(_tab_skins, AMBER if _tab == 0 else PLAIN)
	RetroUI.apply_button(_tab_trails, AMBER if _tab == 1 else PLAIN)


func _sync_poses() -> void:
	for i in _pose_buttons.size():
		RetroUI.apply_button(_pose_buttons[i], AMBER if i == _pose else PLAIN)


func _on_stage_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_flip = -_flip
		_poke = 1.0
		_bubble = str(QUIPS.pick_random())
		_bubble_left = 1.4
		AudioManager.play_ui(&"sticker")
		_stage.queue_redraw()


func _pick_skin(id: String) -> void:
	var target := W3Skins.by_id(id).id
	if target == skin_id:
		_poke = 0.7
		AudioManager.play_ui(&"sticker")
		return
	skin_id = target
	if skin_id in ["saatci", "subaru"] and trail_id.is_empty():
		trail_id = "nabiz"
	elif skin_id == "kyouma" and trail_id.is_empty():
		trail_id = "sapma"
	elif skin_id in ["ryuk", "light"] and trail_id.is_empty():
		trail_id = "tuy"
	elif skin_id == "gojo" and trail_id.is_empty():
		trail_id = "mor"
	_poke = 1.0
	_bubble = str(QUIPS.pick_random())
	_bubble_left = 1.4
	_fresh_skin = skin_id
	_apply_live()
	AudioManager.play_ui(&"unequip" if skin_id.is_empty() else &"equip")
	changed.emit(skin_id, trail_id)
	_sync_info()
	_rebuild_shelf()
	_fresh_skin = NO_FRESH
	_stage.queue_redraw()


func _pick_trail(id: String) -> void:
	var target := id if W3Iz.NAMES.has(id) else ""
	if target == trail_id:
		AudioManager.play_ui(&"sticker")
		return
	trail_id = target
	_fresh_trail = trail_id
	_apply_live()
	AudioManager.play_ui(&"unequip" if trail_id.is_empty() else &"equip")
	changed.emit(skin_id, trail_id)
	_sync_info()
	_rebuild_shelf()
	_fresh_trail = NO_FRESH
	_stage.queue_redraw()


func _randomize() -> void:
	var skins: Array[String] = [""]
	for look: W3Skins.Look in W3Skins.all:
		skins.append(look.id)
	var trails: Array[String] = []
	for key: String in W3Iz.NAMES.keys():
		trails.append(key)
	skin_id = str(skins.pick_random())
	trail_id = str(trails.pick_random())
	_poke = 1.0
	_bubble = "UCUBE KOMBİN!"
	_bubble_left = 1.6
	_fresh_skin = skin_id
	_fresh_trail = trail_id
	_apply_live()
	AudioManager.play_ui(&"equip")
	UiFeel.sparkle(_stage, Vector2(104, 72), AMBER, 52.0)
	changed.emit(skin_id, trail_id)
	_sync_info()
	_rebuild_shelf()
	_fresh_skin = NO_FRESH
	_fresh_trail = NO_FRESH
	_stage.queue_redraw()


func _reset() -> void:
	if skin_id.is_empty() and trail_id.is_empty():
		AudioManager.play_ui(&"sticker")
		return
	skin_id = ""
	trail_id = ""
	_poke = 0.8
	_bubble = "ESKİ POŞETİM"
	_bubble_left = 1.4
	_fresh_skin = ""
	_fresh_trail = ""
	_apply_live()
	AudioManager.play_ui(&"unequip")
	changed.emit(skin_id, trail_id)
	_sync_info()
	_rebuild_shelf()
	_fresh_skin = NO_FRESH
	_fresh_trail = NO_FRESH
	_stage.queue_redraw()


func _apply_live() -> void:
	if game != null and is_instance_valid(game.player):
		W3Skins.wear(game.player, W3Skins.resolve(skin_id, game.progress.form).id, trail_id)


func _sync_info() -> void:
	var shown_skin := _hover_skin if _hover_skin != NO_FRESH else skin_id
	var look := W3Skins.by_id(shown_skin)
	_skin_title.text = look.title + ("  (üstünde)" if shown_skin == skin_id else "")
	_skin_joke.text = look.line
	if shown_skin in ["saatci", "subaru"] and game != null and game.progress.met_baki:
		_skin_joke.text = "Baki ile görünüm değişir. Şu an %s." % W3Skins.resolve(shown_skin, game.progress.form).title
	var shown_trail := _hover_trail if _hover_trail != NO_FRESH else trail_id
	var trail_name := OFF_TITLE if shown_trail.is_empty() else str(W3Iz.NAMES.get(shown_trail, OFF_TITLE))
	var trail_line := OFF_LINE if shown_trail.is_empty() else str(W3Iz.LINES.get(shown_trail, OFF_LINE))
	_trail_title.text = "İZ: " + trail_name + ("  (aktif)" if shown_trail == trail_id else "")
	_trail_joke.text = trail_line


# ---------------------------------------------------------------- raf kartları

func _rebuild_shelf() -> void:
	for child: Node in _shelf.get_children():
		_shelf.remove_child(child)
		child.queue_free()
	_live_cards.clear()
	if _tab == 0:
		var list: Array[W3Skins.Look] = [W3Skins.original]
		list.append_array(W3Skins.all)
		for i in list.size():
			var rect := Rect2(Vector2(1, 1) + (CARD + GAP) * Vector2(i % 3, floori(float(i) / 3.0)), CARD)
			_add_skin_card(list[i], rect)
		var rows := ceili(float(list.size()) / 3.0)
		_shelf.custom_minimum_size = Vector2(355.0, rows * (CARD.y + GAP.y))
	else:
		var ids: Array[String] = [""]
		for key: String in W3Iz.NAMES.keys():
			ids.append(key)
		for i in ids.size():
			var rect := Rect2(Vector2(1, 1) + (CARD + GAP) * Vector2(i % 3, floori(float(i) / 3.0)), CARD)
			_add_trail_card(ids[i], rect)
		var rows := ceili(float(ids.size()) / 3.0)
		_shelf.custom_minimum_size = Vector2(355.0, rows * (CARD.y + GAP.y))


func _make_card_button(rect: Rect2, worn: bool, action: Callable) -> Button:
	var card := Button.new()
	card.focus_mode = Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var edge := GREEN if worn else AMBER
	RetroUI.apply_button(card, edge, true)
	card.add_theme_stylebox_override("normal", RetroUI.make_card_style(edge, 0.38 if worn else 0.12))
	card.pressed.connect(action)
	_put(_shelf, card, rect)
	return card


func _add_skin_card(look: W3Skins.Look, rect: Rect2) -> void:
	var worn := skin_id == look.id
	var card := _make_card_button(rect, worn, _pick_skin.bind(look.id))
	card.tooltip_text = look.line
	card.mouse_entered.connect(func() -> void:
		_hover_skin = look.id
		_sync_info()
	)
	card.mouse_exited.connect(func() -> void:
		if _hover_skin == look.id:
			_hover_skin = NO_FRESH
			_sync_info()
	)
	var art := Control.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.clip_contents = true
	art.draw.connect(_draw_skin_thumb.bind(art, look))
	_put(card, art, Rect2(3, 3, CARD.x - 6, 52))
	_live_cards.append(art)
	_card_caption(card, Rect2(3, 54, CARD.x - 6, 15), look.title, PAPER)
	_card_caption(card, Rect2(3, 68, CARD.x - 6, 13), "ÜSTÜNDE" if worn else "GİY", GREEN if worn else AMBER)
	if worn and _fresh_skin == look.id:
		UiFeel.sparkle(card, Vector2(CARD.x * 0.5, 30), GREEN, 34.0)
		RetroUI.pop_label(card, 1.08)


func _add_trail_card(id: String, rect: Rect2) -> void:
	var worn := trail_id == id
	var title := OFF_TITLE if id.is_empty() else str(W3Iz.NAMES[id])
	var joke := OFF_LINE if id.is_empty() else str(W3Iz.LINES.get(id, OFF_LINE))
	var card := _make_card_button(rect, worn, _pick_trail.bind(id))
	card.tooltip_text = joke
	card.mouse_entered.connect(func() -> void:
		_hover_trail = id
		_sync_info()
	)
	card.mouse_exited.connect(func() -> void:
		if _hover_trail == id:
			_hover_trail = NO_FRESH
			_sync_info()
	)
	var art := Control.new()
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.clip_contents = true
	art.draw.connect(_draw_trail_thumb.bind(art, id))
	_put(card, art, Rect2(5, 5, CARD.x - 10, 46))
	_live_cards.append(art)
	_card_caption(card, Rect2(3, 54, CARD.x - 6, 15), title, PAPER)
	_card_caption(card, Rect2(3, 68, CARD.x - 6, 13), "AKTİF" if worn else ("KAPAT" if id.is_empty() else "TAK"), GREEN if worn else (RetroUI.TEXT_DIM if id.is_empty() else AMBER))
	if worn and _fresh_trail == id:
		UiFeel.sparkle(card, Vector2(CARD.x * 0.5, 28), GREEN, 34.0)
		RetroUI.pop_label(card, 1.08)


func _card_caption(parent: Control, bounds: Rect2, text: String, tint: Color) -> void:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", tint)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	_put(parent, label, bounds)


# ---------------------------------------------------------------- canlı çizim

func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_poke = maxf(0.0, _poke - delta * 3.8)
	_bubble_left = maxf(0.0, _bubble_left - delta)
	_stage.queue_redraw()
	if _tab == 0:
		var now := posmod(int(floorf(_clock / W3Skins.PERIOD)), W3Skins.PHASES)
		if now != _phase:
			_phase = now
			for art: Control in _live_cards:
				if is_instance_valid(art):
					art.queue_redraw()
	else:
		_trail_tick += delta
		if _trail_tick >= 0.05:
			_trail_tick = 0.0
			for art: Control in _live_cards:
				if is_instance_valid(art):
					art.queue_redraw()


func _draw_skin_thumb(art: Control, look: W3Skins.Look) -> void:
	if game != null:
		look = W3Skins.resolve(look.id, game.progress.form)
	var tex := W3Art.texture(look.body)
	if tex == null:
		return
	var phase := posmod(int(floorf(_clock / W3Skins.PERIOD)), W3Skins.PHASES)
	var src := W3Skins.frame_rect(look, 0, phase)
	var zoom := 0.56
	var center := Vector2(art.size.x * 0.5, art.size.y * 0.5 + 3.0)
	var dest := Rect2(center - src.size * zoom * 0.5 + look.offset * zoom, src.size * zoom)
	art.draw_texture_rect_region(tex, dest, src)
	var glow := W3Art.texture(look.body + "_e")
	if glow != null:
		art.draw_texture_rect_region(glow, dest, src)


func _draw_trail_thumb(art: Control, id: String) -> void:
	var box := Rect2(Vector2.ZERO, art.size)
	art.draw_rect(box, RetroUI.BG_CRT)
	art.draw_rect(box, RetroUI.INK_BLACK, false, 1.0)
	if id.is_empty():
		var y := art.size.y * 0.5
		for i in 7:
			art.draw_rect(Rect2(12.0 + i * 12.0, y, 6.0, 2.0), RetroUI.BEVEL_COOL)
		art.draw_string(THIN, Vector2(0, y + 4), "İZ YOK", HORIZONTAL_ALIGNMENT_CENTER, art.size.x, 8, RetroUI.TEXT_DIM)
		return
	var path := PackedVector2Array()
	for i in 13:
		var x := art.size.x - 14.0 - i * 6.5
		var y := art.size.y * 0.5 + sin(_clock * 4.0 - i * 0.45) * 4.5
		path.append(Vector2(x, y))
	W3Iz.new(art).draw(id, _clock, path)


func _draw_stage() -> void:
	var w := _stage.size.x
	var h := _stage.size.y
	var floor_y := 112.0
	var look := W3Skins.resolve(skin_id, game.progress.form if game != null else "")
	var phase := posmod(int(floorf(_clock / W3Skins.PERIOD)), W3Skins.PHASES)
	var face := float(_flip)
	# Koyu tahta arka plan ve kayan kılavuz ızgarası
	_stage.draw_rect(Rect2(0, 0, w, h), RetroUI.PANEL_BIOS)
	var scroll_x := fposmod(-face * _clock * 78.0, 24.0) if _pose in [0, 3] else 0.0
	var scroll_y := fposmod(_clock * 54.0, 24.0) if _pose == 4 else 0.0
	for gx in range(-1, 10):
		var x := gx * 24.0 + scroll_x
		_stage.draw_line(Vector2(x, 0), Vector2(x, floor_y), Color(RetroUI.BEVEL_COOL, 0.2), 1.0)
	for gy in range(-1, 6):
		var y := gy * 24.0 + scroll_y
		if y <= floor_y:
			_stage.draw_line(Vector2(0, y), Vector2(w, y), Color(RetroUI.BEVEL_COOL, 0.16), 1.0)
	if _pose == 4:
		_draw_stage_ladder(w * 0.5, floor_y)
	# Zemin bandı
	_stage.draw_rect(Rect2(0, floor_y, w, h - floor_y), RetroUI.BG_CRT)
	_stage.draw_rect(Rect2(0, floor_y, w, 2.0), RetroUI.BEVEL_COOL)
	for tick in range(-1, 12):
		var tx := tick * 20.0 + (fposmod(-face * _clock * 96.0, 20.0) if _pose in [0, 3] else 0.0)
		_stage.draw_rect(Rect2(tx, floor_y + 5.0, 8.0, 2.0), Color(RetroUI.TEXT_DIM, 0.35))
	# Karakter konumu ve poz hesabı
	var px := w * 0.5 + (face * 22.0 if _pose in [0, 3] else 0.0)
	var lift := 0.0
	var pose := 0
	var body_rot := 0.0
	var hand_pos := Vector2(face * 18.0, -22.0 + 1.6 * sin(_clock * 3.4))
	var hand_rot := (0.5 if face > 0.0 else PI - 0.5) + 0.05 * sin(_clock * 3.4)
	var knife_frame := 0
	var slash_t := -1.0
	var slash_angle := 0.0
	var slash_side := 1.0
	match _pose:
		0: # KOŞ
			pose = 4 + posmod(int(_clock * 11.0), 8)
			body_rot = face * 0.07
			hand_pos = Vector2(-face * 16.0, -25.0 + 2.8 * sin(_clock * 16.0))
			hand_rot = (PI - 0.35) if face > 0.0 else 0.35
		1: # BEKLE
			pose = posmod(int(_clock * 4.0), 4)
		2: # KES
			var period := 0.58
			var cycle := fmod(_clock, period)
			var swing_len := 0.22
			var count := int(_clock / period)
			if cycle < swing_len:
				slash_t = cycle / swing_len
				pose = 18 + mini(3, int(slash_t * 4.0))
				slash_side = 1.0 if count % 2 == 0 else -1.0
				slash_angle = 0.0 if face > 0.0 else PI
				var eased := 1.0 - pow(1.0 - slash_t, 2.4)
				hand_rot = slash_angle + (eased - 0.5) * 2.5 * slash_side
				hand_pos = Vector2(0, -26) + Vector2.from_angle(hand_rot) * 24.0
				knife_frame = 1
			else:
				pose = posmod(int(_clock * 4.0), 4)
				knife_frame = 2 if count % 2 == 1 else 0
		3: # ZIPLA
			var u := fmod(_clock, 0.92) / 0.92
			lift = sin(u * PI) * 22.0
			pose = 12 if u < 0.5 else 13
			hand_pos = Vector2(face * 16.0, -24.0)
			hand_rot = (0.35 if face > 0.0 else PI - 0.35)
		4: # SIRT (merdiven)
			px = w * 0.5
			lift = 8.0
			pose = 14 + posmod(int(_clock * 7.0), 4)
			hand_pos = Vector2(-14.0, -30.0)
			hand_rot = 1.9
	var feet := Vector2(px, floor_y - lift)
	# Ayak gölgesi
	var shadow_w := maxf(10.0, 26.0 - lift * 0.45)
	_stage.draw_rect(Rect2(px - shadow_w * 0.5, floor_y + 1.0, shadow_w, 3.0), Color(RetroUI.INK_BLACK, 0.5))
	# Canlı iz (Disket'in arkasında)
	if not trail_id.is_empty():
		_draw_stage_trail(feet + Vector2(0, -30.0), face, lift)
	# Squash & stretch tepkisi
	var bounce := sin(_poke * PI) * 0.22 if _poke > 0.0 else 0.0
	var sx := 1.0 + bounce
	var sy := 1.0 - bounce * 0.7
	var body_pos := feet + Vector2(0, -44.0 * sy)
	# Gövde + ışıltı katmanı
	var body_tex := W3Art.texture(look.body)
	if body_tex != null:
		var src := W3Skins.frame_rect(look, pose, phase)
		var dst := Rect2(-src.size * 0.5 + look.offset, src.size)
		_stage.draw_set_transform(body_pos, body_rot, Vector2(face * sx, sy))
		_stage.draw_texture_rect_region(body_tex, dst, src)
		var body_glow := W3Art.texture(look.body + "_e")
		if body_glow != null:
			_stage.draw_texture_rect_region(body_glow, dst, src)
	# Bıçak ve el + ışıltı
	var world_hand := feet + hand_pos
	var blade_tex := W3Art.texture(look.knife)
	if blade_tex != null:
		var bw := blade_tex.get_width() / 3.0
		var bh := float(blade_tex.get_height())
		var bsrc := Rect2(knife_frame * bw, 0.0, bw, bh)
		var bdst := Rect2(Vector2(21.0 - bw * 0.5, -bh * 0.5), Vector2(bw, bh))
		var bflip := -1.0 if cos(hand_rot) < 0.0 else 1.0
		_stage.draw_set_transform(world_hand, hand_rot, Vector2(1.0, bflip))
		_stage.draw_texture_rect_region(blade_tex, bdst, bsrc)
		var blade_glow := W3Art.texture(look.knife + "_e")
		if blade_glow != null:
			_stage.draw_texture_rect_region(blade_glow, bdst, bsrc)
	var glove_tex := W3Art.texture(look.hand)
	if glove_tex != null:
		var gw := glove_tex.get_width() / 3.0
		var gh := float(glove_tex.get_height())
		var gsrc := Rect2(0.0, 0.0, gw, gh)
		_stage.draw_set_transform(world_hand, hand_rot, Vector2.ONE)
		_stage.draw_texture_rect_region(glove_tex, Rect2(-Vector2(gw, gh) * 0.5, Vector2(gw, gh)), gsrc)
	_stage.draw_set_transform(Vector2.ZERO)
	# Kesme yay efekti
	if slash_t >= 0.0:
		_draw_stage_slash(feet + Vector2(0, -26.0), slash_angle, slash_side, slash_t)
	# Balon ve küçük ipucu
	if _bubble_left > 0.0 and not _bubble.is_empty():
		RetroUI.draw_bubble(_stage, Vector2(clampf(px, 60.0, w - 60.0), 22.0), _bubble)
	_stage.draw_string(THIN, Vector2(6, h - 6), "Tıkla: döndür", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_DIM)
	var side_text := "SAĞ" if _flip > 0 else "SOL"
	_stage.draw_string(THIN, Vector2(w - 30, h - 6), side_text, HORIZONTAL_ALIGNMENT_RIGHT, 24, 8, RetroUI.TEXT_DIM)


func _draw_stage_ladder(cx: float, floor_y: float) -> void:
	var ladder := W3Art.texture("merdiven")
	var scroll := fposmod(_clock * 56.0, 48.0)
	if ladder != null:
		for row in range(-1, 4):
			var y := row * 48.0 + scroll
			if y < floor_y:
				_stage.draw_texture(ladder, Vector2(cx - ladder.get_width() * 0.5, y))
		return
	for sx: float in [-14.0, 14.0]:
		_stage.draw_rect(Rect2(cx + sx - 2.0, 0.0, 4.0, floor_y), RetroUI.WOOD)
	for i in 10:
		var ry := fposmod(i * 14.0 + scroll, floor_y)
		_stage.draw_rect(Rect2(cx - 14.0, ry, 28.0, 3.0), RetroUI.ACCENT_AMBER)


func _draw_stage_trail(anchor: Vector2, face: float, lift: float) -> void:
	var path := PackedVector2Array()
	for i in 13:
		var spot := anchor
		match _pose:
			0:
				spot = anchor + Vector2(-face * i * 7.2, sin(_clock * 9.0 - i * 0.45) * 1.6)
			3:
				var past_u := fposmod(_clock - i * 0.032, 0.92) / 0.92
				var past_lift := sin(past_u * PI) * 22.0
				spot = anchor + Vector2(-face * i * 6.4, lift - past_lift)
			4:
				spot = anchor + Vector2(sin(_clock * 5.0 - i * 0.4) * 1.5, i * 5.5)
			_:
				spot = anchor + Vector2(-face * i * 6.0, sin(_clock * 4.5 - i * 0.5) * 3.8)
		path.append(spot)
	W3Iz.new(_stage).draw(trail_id, _clock, path, W3Forms.tint(game.progress.form if game != null else ""))


func _draw_stage_slash(origin: Vector2, angle: float, side: float, t: float) -> void:
	var reach := 56.0
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 11:
		var k := float(i) / 10.0
		var a := angle + (k - 0.5) * 2.4 * side
		var thick := sin(k * PI) * pow(k, 0.6) * 20.0 * (1.0 - t)
		var far := reach * (0.92 + 0.14 * t)
		var dir := Vector2.from_angle(a)
		outer.append(origin + dir * far)
		inner.append(origin + dir * maxf(4.0, far - thick - 1.0))
	inner.reverse()
	var alpha := 1.0 - t * t
	if alpha > 0.05:
		_stage.draw_colored_polygon(outer + inner, Color(RetroUI.ACCENT_AMBER, 0.62 * alpha))
