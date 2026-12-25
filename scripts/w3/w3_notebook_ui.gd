extends "res://scripts/menu_ui.gd"
## KARIŞIM DEFTERİ [I]: oda x kural tablosu. Bulunan karışımın adı ve şakası yazılır, bulunmayan "???" kalır.

## Kural sütunları ORIGIN'den sağ kenara kadar bölüşülür.
const FULL := 472.0
## Bütün oda satırlarının toplam boyu.
const TALL := 204.0
const ORIGIN := Vector2(142, 84)

var game: W3Game
var _sheet := Control.new()
var _hover := Vector2i(-1, -1)
## Bir hücre: oda arttıkça satır kısalır.
var _cell := Vector2(FULL / W3Rules.LIST.size(), TALL / W3Progress.COINS)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.86)
	_place(shade, Rect2(0, 0, 640, 360))
	var bar := RetroUI.dress_window(_panel(Rect2(18, 26, 604, 314), RetroUI.make_window_style()), "FARKLI KAYDET DEFTERİ", true)
	RetroUI.close_button(bar).pressed.connect(toggle)
	_place(_sheet, Rect2(0, 0, 640, 360))
	_sheet.draw.connect(_draw_sheet)
	_sheet.gui_input.connect(_on_input)


func _input(event: InputEvent) -> void:
	if GameManager.is_admin_open or GameManager.guide_open:
		return
	if event.is_action_pressed(&"slopdex") or (visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"))):
		get_viewport().set_input_as_handled()
		toggle()


func toggle() -> void:
	if not visible and game.held:
		return
	visible = not visible
	game.held = visible
	AudioManager.play_ui(&"page" if visible else &"close")
	_sheet.queue_redraw()


func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var spot: Vector2 = (event.position - ORIGIN) / _cell
		var cell := Vector2i(spot.floor())
		if spot.x < 0 or spot.y < 0 or cell.x >= W3Rules.LIST.size() or cell.y >= W3Progress.COINS:
			cell = Vector2i(-1, -1)
		if cell != _hover:
			_hover = cell
			_sheet.queue_redraw()


func _draw_sheet() -> void:
	var bold := RetroUI.TITLE_FONT
	var ids := W3Rules.LIST.keys()
	for x in ids.size():
		var rule: Dictionary = W3Rules.LIST[ids[x]]
		W3Art.stamp(_sheet, "dosya", rule.icon, ORIGIN + Vector2(x * _cell.x + 16, -20), 0.45)
		_sheet.draw_string(bold, ORIGIN + Vector2(x * _cell.x + 30, -14), rule.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, (rule.tint as Color).darkened(0.45))
	for y in W3Progress.COINS:
		var data := W3Progress.rooms()[y]
		var open := y < game.progress.opened
		_sheet.draw_multiline_string(bold, ORIGIN + Vector2(-112, y * _cell.y + 14), data.title if open else "???", HORIZONTAL_ALIGNMENT_LEFT, 106, 10, 2, RetroUI.TEXT_DARK)
		for x in ids.size():
			_draw_cell(data, ids[x], Rect2(ORIGIN + Vector2(x, y) * _cell + Vector2(1, 1), _cell - Vector2(3, 3)), Vector2i(x, y) == _hover)
	var line := "Bir odanın dosyasını [C] ile kopyala, başka odanın boş yuvasına [V] ile yapıştır. Her karışım bir kez ödül, sonra hep +%5 verir (28'den sonra +%2)."
	if _hover.x >= 0:
		var id := W3Progress.rooms()[_hover.y].id + "+" + str(ids[_hover.x])
		if id in game.progress.found:
			line = "%s: %s   (yavru geliri +%%%d)" % [W3Rules.MIXES[id].name, W3Rules.MIXES[id].joke, roundi(W3Rules.MIXES[id].auto * 100)]
		elif W3Rules.MIXES.has(id):
			line = "Henüz denenmedi. Denemesi bedava, sonucu değil."
		else:
			line = "%s: %s" % [W3Rules.LIST[ids[_hover.x]].name, W3Rules.LIST[ids[_hover.x]].text]
	_sheet.draw_multiline_string(ThemeDB.fallback_font if bold == null else preload("res://assets/fonts/sloppy.ttf"), Vector2(34, 304), line, HORIZONTAL_ALIGNMENT_LEFT, 572, 10, 2, RetroUI.TEXT_DARK)


func _draw_cell(data: W3RoomData, rule: String, area: Rect2, lit: bool) -> void:
	var tint := W3Rules.tint(rule)
	var id := data.id + "+" + rule
	if data.rule == rule:
		_sheet.draw_rect(area, tint.lerp(RetroUI.PANEL_BEIGE, 0.62))
		_center(area, "kendi kuralı", 9, RetroUI.PENCIL)
	elif id in game.progress.found:
		_sheet.draw_rect(area, RetroUI.STICKER)
		_sheet.draw_rect(Rect2(area.position, Vector2(4, area.size.y)), tint)
		_center(area, W3Rules.MIXES[id].name, 10 if area.size.y > 34.0 else 8, RetroUI.TEXT_DARK)
	else:
		_sheet.draw_rect(area, RetroUI.BEVEL_DARK.lerp(RetroUI.PANEL_BEIGE, 0.55))
		_center(area, "???", 13, RetroUI.PENCIL)
	_sheet.draw_rect(area, RetroUI.PEN_RED if lit else RetroUI.INK_BLACK, false, 2.0 if lit else 1.0)
	if game.progress.pastes.get(data.id, "") == rule:
		_sheet.draw_circle(area.end - Vector2(8, area.size.y - 8), 4, RetroUI.ACCENT_GREEN)


func _center(area: Rect2, words: String, size: int, tint: Color) -> void:
	var font := RetroUI.TITLE_FONT
	var wide := area.size.x - 6.0
	var tall := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, wide, size).y
	# Uzun ad iki satıra sığana kadar küçülür.
	while size > 6 and tall > font.get_height(size) * 2.5:
		size -= 1
		tall = font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, wide, size).y
	_sheet.draw_multiline_string(font, area.position + Vector2(5, (area.size.y - tall) * 0.5 + size * 0.9), words, HORIZONTAL_ALIGNMENT_CENTER, wide, size, 2, tint)