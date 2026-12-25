class_name W3Paper
extends Node2D
## Odanın okunması gereken şeyleri: duvardaki kural dosyası, yapıştırma yuvası, yerdeki panolar, fiyatlar. Karanlıktan etkilenmez.

const FONT := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")

var game: W3Game
var room: W3Room
var _clock := 0.0


func setup(to_game: W3Game, to_room: W3Room) -> void:
	game = to_game
	room = to_room
	material = W3Art.bright()
	z_index = 28


func _process(delta: float) -> void:
	_clock += delta


func _draw() -> void:
	if not room.is_open():
		return
	if not room.data.rule.is_empty():
		_draw_file(W3Room.FILE_AT, room.data.rule, true)
	_draw_file(W3Room.SLOT_AT, game.pasted(room), false)
	if room != game.arena:
		for i in 4:
			_draw_pad(i)
		if room.has_player() and room.pad >= 0:
			_draw_note(room.pad)


# Kendi dosyası canlı renkte asılıdır; yuva boşsa kesik çizgili.
func _draw_file(at: float, rule: String, own: bool) -> void:
	var spot := Vector2(room.data.inward(at), room.data.floor_y() - W3Room.WALL_Y)
	var near := room.has_player() and (game.near_file() if own else game.near_slot())
	var bob := Vector2(0, 1.5 * sin(_clock * 2.0 + at))
	var frame: int = W3Rules.LIST[rule].icon if rule != "" else 4
	if rule != "":
		draw_circle(spot + bob, 25.0 + 2.0 * sin(_clock * 3.0), Color(W3Rules.tint(rule), 0.10 if own else 0.2))
	W3Art.stamp(self, "dosya", frame, spot + bob, W3Art.PX)
	var caption: String = W3Rules.LIST[rule].name if rule != "" else "BOŞ YUVA"
	_text(spot + Vector2(0, 31), caption, 8, W3Rules.tint(rule) if rule != "" else RetroUI.TEXT_DIM, true)
	if not near:
		return
	var line := ""
	if own and game.progress.carried != rule:
		line = "[C] KOPYALA"
	elif not own and game.progress.carried != "" and game.progress.carried != room.data.rule and game.progress.carried != rule:
		line = "[V] YAPIŞTIR"
	elif not own and rule != "":
		line = "[X] SÖK"
	if line != "":
		var lift := Vector2(0, -30.0 - 2.0 * absf(sin(_clock * 5.0)))
		_chip(spot + lift, line, W3Rules.tint(rule if own else (game.progress.carried if line.begins_with("[V]") else rule)))


func _draw_pad(at: int) -> void:
	var data := room.data
	var x := room.pad_x(at)
	var y := data.floor_y()
	var price := game.progress.pad_cost(data, at)
	var full := price == INF
	var rich := game.progress.wallet[room.index] >= price
	var on := room.has_player() and room.pad == at
	var push := 1.0 if on else 0.0
	if room.last_pad == at and room.pad_flash > 0.0:
		push = 2.0
	var half := W3Room.PAD_WIDE * 0.5
	var tint := RetroUI.PENCIL if full else (RetroUI.ACCENT_GREEN if rich else RetroUI.CHIP)
	draw_rect(Rect2(x - half - 1, y - 4 + push, half * 2 + 2, 5), RetroUI.INK_BLACK)
	draw_rect(Rect2(x - half, y - 3 + push, half * 2, 3), tint)
	draw_rect(Rect2(x - half, y - 3 + push, half * 2, 1), tint.lightened(0.45))
	if on:
		return
	var level := game.progress.dogs(room.index) if at == 3 else game.progress.board_level(data.id, at)
	var lift := 1.5 * sin(_clock * 3.0 + at) if rich and not full else 0.0
	_glyph(Vector2(x, y - 15 + lift), at, tint.lightened(0.35))
	_text(Vector2(x, y - 24 + lift), "TAM" if full else "%d" % level, 8, Color.WHITE if rich else RetroUI.TEXT_DIM, true)


# Pano simgesi: yukarı ok, kutu, elmas, pati.
func _glyph(at: Vector2, kind: int, tint: Color) -> void:
	match kind:
		0:
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, -5), at + Vector2(5, 1), at + Vector2(-5, 1)]), tint)
			draw_rect(Rect2(at + Vector2(-2, 1), Vector2(4, 4)), tint)
		1:
			draw_rect(Rect2(at + Vector2(-5, -1), Vector2(10, 2)), tint)
			draw_rect(Rect2(at + Vector2(-1, -5), Vector2(2, 10)), tint)
		2:
			draw_colored_polygon(PackedVector2Array([at + Vector2(0, -5), at + Vector2(5, 0), at + Vector2(0, 5), at + Vector2(-5, 0)]), tint)
		3:
			draw_circle(at + Vector2(0, 2), 3, tint)
			for i in 3:
				draw_circle(at + Vector2(-4 + i * 4, -2 - int(i == 1) * 2), 1.6, tint)


func _draw_note(at: int) -> void:
	var data := room.data
	var name := "YAVRU"
	var info := "Sen yokken de avlanır. Mamasını kendi bulur."
	var level := game.progress.pups[room.index]
	var most := W3Progress.MOST_PUPS
	if at < 3:
		var row := data.board_row(at)
		name = row[0]
		info = row[1]
		most = int(row[4])
		level = game.progress.board_level(data.id, at)
	var price := game.progress.pad_cost(data, at)
	var wide := maxf(150.0, THIN.get_string_size(info, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 16.0)
	var x := room.pad_x(at)
	var left := clampf(x - wide * 0.5, data.area.position.x + 4.0, data.area.end.x - wide - 4.0)
	var top := data.floor_y() - 88.0
	draw_rect(Rect2(left + 2, top + 2, wide, 42), Color(0, 0, 0, 0.4))
	draw_rect(Rect2(left - 1, top - 1, wide + 2, 44), RetroUI.INK_BLACK)
	draw_rect(Rect2(left, top, wide, 42), RetroUI.PANEL_BEIGE)
	draw_rect(Rect2(left, top, wide, 12), RetroUI.HEADER_DARK)
	_text(Vector2(left + 6, top + 9), name, 8, RetroUI.TEXT_LIGHT)
	_text(Vector2(left + wide - 6 - FONT.get_string_size("%d/%d" % [level, most], HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, top + 9), "%d/%d" % [level, most], 8, data.coin_tint)
	draw_string(THIN, Vector2(left + 6, top + 23), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_DARK)
	if price == INF:
		_plain(Vector2(left + 6, top + 36), "TAMAM. Daha fazlası ayıp.", RetroUI.PEN_RED)
		return
	W3Art.stamp(self, data.coin_sheet, 0, Vector2(left + 12, top + 33), W3Art.PX)
	var rich := game.progress.wallet[room.index] >= price
	_plain(Vector2(left + 22, top + 36), "%s %s" % [W3Progress.short(price), data.coin], RetroUI.PEN_GREEN if rich else RetroUI.PEN_RED)


func _plain(at: Vector2, words: String, tint: Color) -> void:
	draw_string(FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, tint)


func _chip(at: Vector2, words: String, tint: Color) -> void:
	var wide := FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 12.0
	var area := Rect2((at - Vector2(wide * 0.5, 9)).round(), Vector2(wide, 15))
	draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(area, tint)
	draw_rect(Rect2(area.position, Vector2(wide, 2)), tint.lightened(0.5))
	draw_string(FONT, area.position + Vector2(6, 11), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, RetroUI.INK_BLACK)


func _text(at: Vector2, words: String, size: int, tint: Color, centered := false) -> void:
	if centered:
		at.x -= FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	at = at.round()
	draw_string_outline(FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, RetroUI.INK_BLACK)
	draw_string(FONT, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)