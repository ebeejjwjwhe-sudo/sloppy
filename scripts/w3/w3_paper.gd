class_name W3Paper
extends Node2D
## Odanın okunması gereken şeyleri: duvardaki kural dosyası, yapıştırma yuvası, uzak duvardaki parkur tabelası. Karanlıktan etkilenmez.
## Basmalı tezgâhlar parkurun başındadır (W3Stand).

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
	if not room.data.wall_file().is_empty():
		_draw_file(W3Room.FILE_AT, room.data.wall_file(), true)
	_draw_file(W3Room.SLOT_AT, game.pasted(room), false)
	if room != game.arena:
		_draw_way_out()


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


# Odanın öbür ucu parkurdur: ok ve son durum.
func _draw_way_out() -> void:
	var side := room.data.side()
	var spot := Vector2(room.data.inward(room.data.area.size.x - 46.0), room.data.floor_y() - 74.0)
	var fresh: bool = game.progress.laps[room.index] == 0
	_chip(spot, "PARKUR", RetroUI.ACCENT_AMBER if fresh else RetroUI.SHIELD_BLUE)
	var tip := spot + Vector2(side * (34.0 + (5.0 * absf(sin(_clock * 4.0)) if fresh else 0.0)), -1)
	draw_colored_polygon(PackedVector2Array([tip + Vector2(side * 9, 0), tip + Vector2(0, -7), tip + Vector2(0, 7)]), RetroUI.ACCENT_AMBER)
	_text(spot + Vector2(0, 17), "tezgâhlar da orada" if fresh else "%d tur, %d kopya" % [game.progress.laps[room.index], game.progress.copies(room.index)], 8, RetroUI.TEXT_LIGHT, true)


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