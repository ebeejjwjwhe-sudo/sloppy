class_name W3Paper
extends Node2D
## Odanın okunması gereken şeyleri: duvardaki kural dosyası, yapıştırma yuvası, tezgâh ve katın oyununu açan makine. Karanlıktan etkilenmez.

const FONT := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")

## Etiket Sökme odasının duvarı reklamla kaplıdır: [sayfa, kare, kapıdan uzaklık, yerden yükseklik, dönüş].
const ADS: Array[Array] = [
	["etiket_l", 0, 58, 228, -0.05], ["etiket_l", 3, 132, 212, 0.07], ["etiket_m", 5, 30, 186, 0.1], ["etiket_l", 6, 212, 226, -0.08], ["etiket_m", 1, 96, 172, -0.06],
	["etiket_s", 4, 166, 178, 0.12], ["etiket_l", 9, 286, 214, 0.04], ["etiket_m", 8, 238, 178, 0.09], ["etiket_l", 11, 366, 226, -0.06], ["etiket_m", 2, 342, 180, -0.1],
	["etiket_l", 1, 444, 206, 0.08], ["etiket_m", 10, 404, 166, 0.05], ["etiket_s", 7, 466, 160, -0.12], ["etiket_l", 8, 432, 112, -0.05], ["etiket_m", 3, 400, 62, 0.1],
	["etiket_m", 6, 470, 66, -0.07], ["etiket_s", 0, 440, 30, 0.14], ["etiket_s", 9, 144, 128, -0.1], ["etiket_s", 2, 262, 124, 0.08],
]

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
	if room.data.id == "etiket":
		_draw_ads()
	if not room.data.wall_file().is_empty():
		_draw_file(W3Room.FILE_AT, room.data.wall_file(), true)
	# Dövüşte boş yuva görüşü kapatmaz.
	if game.boss == null or room != game.arena or game.pasted(room) != "":
		_draw_file(W3Room.SLOT_AT, game.pasted(room), false)
	if room != game.arena:
		_draw_shop()
		_draw_cabinet()


func _draw_ads() -> void:
	for row in ADS:
		draw_set_transform(Vector2(room.data.inward(row[2]), room.data.floor_y() - row[3]), row[4])
		W3Art.stamp(self, row[0], row[1], Vector2(2, 2), W3Art.PX, Color(0, 0, 0, 0.35))
		W3Art.stamp(self, row[0], row[1], Vector2.ZERO, W3Art.PX, Color(0.72, 0.68, 0.8))
	draw_set_transform(Vector2.ZERO)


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


# Tezgâh: tente, kasa, üstünde katın üç geliştirmesi.
func _draw_shop() -> void:
	var foot := Vector2(room.data.inward(W3Room.SHOP_AT), room.data.floor_y())
	var tint := room.data.coin_tint
	for x: float in [-33.0, 30.0]:
		draw_rect(Rect2(foot + Vector2(x, -70), Vector2(4, 70)), RetroUI.INK_BLACK)
		draw_rect(Rect2(foot + Vector2(x + 1, -70), Vector2(2, 70)), RetroUI.WOOD)
	draw_rect(Rect2(foot + Vector2(-36, -73), Vector2(73, 13)), RetroUI.INK_BLACK)
	for i in 6:
		var tone := tint if i % 2 == 0 else RetroUI.STICKER
		draw_rect(Rect2(foot + Vector2(-34.5 + i * 11.6, -71), Vector2(11.6, 8)), tone)
		draw_circle(foot + Vector2(-28.7 + i * 11.6, -63), 5.8, tone)
	draw_rect(Rect2(foot + Vector2(-37, -24), Vector2(75, 24)), RetroUI.INK_BLACK)
	draw_rect(Rect2(foot + Vector2(-35.5, -22.5), Vector2(72, 21)), RetroUI.WOOD)
	draw_rect(Rect2(foot + Vector2(-35.5, -22.5), Vector2(72, 4)), RetroUI.WOOD.lightened(0.3))
	var rows := W3Kats.board(room.data.id)
	for i in 3:
		W3Art.stamp(self, rows[i].sheet, rows[i].get("frame", 0), foot + Vector2(-23 + i * 23, -33 + sin(_clock * 2.0 + i)), W3Art.PX * 0.5)
	var ready := 0
	for item: Dictionary in rows:
		if game.progress.row_shown(room.data.id, item) and game.progress.row_cost(room.data.id, item) <= game.progress.wallet[room.index]:
			ready += 1
	_text(foot + Vector2(0, -8), "TEZGÂH", 9, RetroUI.TEXT_LIGHT, true)
	if ready > 0:
		_chip(foot + Vector2(0, -84 - 2.0 * absf(sin(_clock * 4.0))), "%d ALINIR" % ready, RetroUI.ACCENT_GREEN)


# Katın oyunu: eski bir atari dolabı, ekranında o katın kahramanı oynar.
func _draw_cabinet() -> void:
	var data := room.data
	var foot := Vector2(data.inward(W3Room.PLAY_AT), data.floor_y())
	var tint := data.coin_tint
	var lit := 0.5 + 0.5 * sin(_clock * 5.0)
	draw_circle(foot + Vector2(0, -56), 58.0 + 3.0 * lit, Color(tint, 0.10))
	draw_colored_polygon(PackedVector2Array([foot + Vector2(-46, 0), foot + Vector2(-46, -96), foot + Vector2(-38, -106), foot + Vector2(38, -106), foot + Vector2(46, -96), foot + Vector2(46, 0)]), RetroUI.INK_BLACK)
	draw_rect(Rect2(foot + Vector2(-43, -95), Vector2(86, 95)), RetroUI.HEADER_DARK.lerp(tint, 0.25))
	draw_rect(Rect2(foot + Vector2(-43, -95), Vector2(5, 95)), tint.darkened(0.2))
	draw_rect(Rect2(foot + Vector2(38, -95), Vector2(5, 95)), tint.darkened(0.45))
	draw_rect(Rect2(foot + Vector2(-38, -103), Vector2(76, 14)), tint)
	draw_rect(Rect2(foot + Vector2(-38, -103), Vector2(76, 3)), tint.lightened(0.5))
	var title := str(W3Kats.fact(data.id, "NAME"))
	var size := 9
	while size > 6 and FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > 74.0:
		size -= 1
	draw_string(FONT, (foot + Vector2(-FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5, -92)).round(), title, HORIZONTAL_ALIGNMENT_LEFT, -1, size, RetroUI.INK_BLACK)
	var glass := Rect2(foot + Vector2(-33, -85), Vector2(66, 46))
	draw_rect(glass.grow(2.0), RetroUI.INK_BLACK)
	draw_rect(glass, Color("101830").lerp(tint, 0.2))
	var icon: Array = W3Kats.fact(data.id, "ICON")
	W3Art.stamp(self, icon[0], icon[1] + int(_clock * 5.0) % int(icon[3]), glass.get_center() + Vector2(9.0 * sin(_clock * 1.6), 3.0 * sin(_clock * 3.1)), W3Art.PX * float(icon[2]))
	for i in 11:
		draw_rect(Rect2(glass.position + Vector2(0, i * 4.2), Vector2(glass.size.x, 1)), Color(0, 0, 0, 0.22))
	draw_rect(Rect2(foot + Vector2(-38, -34), Vector2(76, 9)), RetroUI.CHIP)
	draw_line(foot + Vector2(-20, -34), foot + Vector2(-20 + 3.0 * sin(_clock * 2.0), -44), RetroUI.INK_BLACK, 3.0)
	draw_circle(foot + Vector2(-20 + 3.0 * sin(_clock * 2.0), -45), 4.0, RetroUI.ACCENT_RED)
	for i in 3:
		draw_circle(foot + Vector2(4 + i * 12, -30), 3.4, [RetroUI.ACCENT_AMBER, RetroUI.ACCENT_GREEN, RetroUI.SHIELD_BLUE][i])
	if not game.progress.cleared(room.index):
		_text(foot + Vector2(0, -12), "İŞ %d/%d" % [game.progress.jobs_done(room.index), W3Progress.NEED], 9, RetroUI.ACCENT_AMBER, true)
	else:
		_text(foot + Vector2(0, -12), "YOL AÇIK", 9, RetroUI.ACCENT_GREEN, true)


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