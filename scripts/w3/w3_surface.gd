class_name W3Surface
extends Node2D
## Masaüstü ve boşluk: çöp kutusu, Buldok'un yeri, kılık dolabı, kapılar, basamak ve kapı fiyatları, Boss simgesi.

const FONT := preload("res://assets/fonts/sloppy_kalin.ttf")
const DOG_AT := Vector2(132, 0)
const BIN_AT := Vector2(-190, 0)
## Kılık dolabının ayağı ([E] ile W3GardiropUI).
const CLOSET_AT := Vector2(-112, 0)

const WOOD := Color("9a6a42")

var game: W3Game
var dog := W3Art.sprite("buldok_k")
var lid := 0.0
var _ajar := 0.0
var _bin := W3Art.sprite("cop")
var _signs := Node2D.new()
var _clock := 0.0
var _sun: PointLight2D


func setup(to_game: W3Game) -> void:
	game = to_game
	z_index = 9
	dog.position = DOG_AT + Vector2(0, -25)
	add_child(dog)
	_bin.position = BIN_AT + Vector2(0, -40)
	add_child(_bin)
	_sun = W3Art.lamp(Color("fff0c8"), 300.0, 0.5)
	_sun.position = Vector2(60, -120)
	add_child(_sun)


func _ready() -> void:
	_signs.material = W3Art.bright()
	_signs.z_index = 40
	_signs.z_as_relative = false
	_signs.draw.connect(_draw_signs)
	# Yazılar yüzeyle birlikte gizlenmez.
	get_parent().add_child.call_deferred(_signs)


func _process(delta: float) -> void:
	_clock += delta
	if visible:
		dog.scale.x = W3Art.PX * (1.0 if game.player.position.x > dog.position.x else -1.0)
		var talking: bool = game.has_meta(&"dog_talks") and game.get_meta(&"dog_talks")
		W3Art.show_frame(dog, 2 if talking and int(_clock * 7.0) % 2 == 0 else (3 if fmod(_clock, 9.0) > 7.4 else int(_clock * 1.6) % 2))
		W3Art.show_frame(_bin, int(lid > 0.5))
		queue_redraw()
	_signs.queue_redraw()


# Tahta dolap: oyuncu yaklaşınca kapağı aralanır, içinden kılıklar görünür.
func _draw() -> void:
	var foot := CLOSET_AT
	var near := absf(game.player.position.x - foot.x) < 34.0 and game.player.position.y < 4.0
	_ajar = move_toward(_ajar, 1.0 if near else 0.12, 0.08)
	var body := Rect2(foot + Vector2(-21, -66), Vector2(42, 63))
	draw_rect(Rect2(foot + Vector2(-19, -4), Vector2(6, 4)), RetroUI.INK_BLACK)
	draw_rect(Rect2(foot + Vector2(13, -4), Vector2(6, 4)), RetroUI.INK_BLACK)
	draw_rect(body.grow(2.0), RetroUI.INK_BLACK)
	draw_rect(body, WOOD.darkened(0.6))
	for i in 4:
		var hang := body.position + Vector2(6.0 + i * 10.0, 8)
		draw_rect(Rect2(hang, Vector2(8, 26 + (i * 7) % 11)), [RetroUI.PEN_RED, RetroUI.ACCENT_AMBER, RetroUI.PEN_BLUE, RetroUI.ACCENT_GREEN][i])
		draw_line(hang + Vector2(4, 0), hang + Vector2(4, -4), RetroUI.INK_BLACK, 1.0)
	draw_line(body.position + Vector2(2, 4), body.position + Vector2(40, 4), RetroUI.CHIP, 1.5)
	var wide := 20.0 * (1.0 - 0.72 * _ajar)
	for side: float in [-1.0, 1.0]:
		var edge := foot.x + side * 21.0
		var door := Rect2(minf(edge, edge - side * wide), body.position.y, wide, body.size.y)
		draw_rect(door, WOOD)
		draw_rect(door, WOOD.darkened(0.45), false, 1.5)
		draw_circle(Vector2(edge - side * (wide - 3.0), foot.y - 34.0), 1.6, RetroUI.ACCENT_AMBER)
	draw_rect(Rect2(body.position + Vector2(-4, -6), Vector2(50, 6)), RetroUI.INK_BLACK)
	draw_rect(Rect2(body.position + Vector2(-3, -5), Vector2(48, 4)), WOOD.lightened(0.15))


func _draw_signs() -> void:
	if visible:
		_plate(CLOSET_AT + Vector2(0, -84), "KILIKLAR", "bedava")
	_draw_doors()
	_draw_steps()
	_draw_boss_things()


func _draw_doors() -> void:
	for room in game.rooms:
		var y := room.data.floor_y()
		var side := room.data.side()
		if y > game.shaft.depth + 1.0 and room.index != game.progress.opened:
			continue
		var x := side * (W3Shaft.HALF + 4.0)
		if room.is_open():
			_name_plate(Vector2(side * 24.0, y - W3Shaft.DOOR - 6.0), MelezCatalog.upper(room.data.title), room.data.coin_tint)
			if game.here == null and game.progress.boss_waiting(room.index) != "":
				var words := "< BOSS BURADA" if side < 0.0 else "BOSS BURADA >"
				var spot := Vector2(side * (30.0 + 3.0 * sin(_clock * 5.0)) - FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x * 0.5, y - W3Shaft.DOOR - 17.0).round()
				_signs.draw_string_outline(FONT, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 5, RetroUI.INK_BLACK)
				_signs.draw_string(FONT, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, RetroUI.ACCENT_RED)
			continue
		if room.index != game.progress.opened or y > game.shaft.depth + 1.0:
			continue
		var top := y - W3Shaft.DOOR
		var share := game.progress.door_paid / game.progress.door_cost()
		_signs.draw_rect(Rect2(x - 4, top, 8, W3Shaft.DOOR), RetroUI.INK_BLACK)
		_signs.draw_rect(Rect2(x - 3, top + 1, 6, W3Shaft.DOOR - 2), RetroUI.CHIP)
		_signs.draw_rect(Rect2(x - 3, y - 1 - (W3Shaft.DOOR - 2) * share, 6, (W3Shaft.DOOR - 2) * share), RetroUI.ACCENT_GREEN)
		if game.progress.door_guard() != "":
			var words: Array = {"duzelt": ["KAPA", "önce sözlük"], "acik": ["DONDU", "önce ekran"], "kus": ["ÇATI AÇIK", "önce kuş"]}.get(game.progress.door_guard(), ["BOYA ISLAK", "önce ressam"])
			_plate(Vector2(0, top - 14.0 + sin(_clock * 3.0)), words[0], words[1])
			continue
		_price(Vector2(side * 22.0, top - 12.0 + sin(_clock * 3.0)), game.progress.door_cost() - game.progress.door_paid, game.progress.door_coin(), "KAPI")


func _draw_steps() -> void:
	if not game.shaft.has_deck():
		return
	var at := Vector2(0, game.shaft.depth + 24.0)
	if game.progress.can_dig():
		_plate(at + Vector2(0, 2), "BASAMAK HAZIR: %d" % game.progress.spare_steps(), "[%s] diz" % W3Lines.key_name("w3_act"))
	elif game.progress.dig_block() >= 0:
		var id := W3Progress.rooms()[game.progress.dig_block()].id
		_plate(at + Vector2(0, 2), "%d İŞ DAHA" % (W3Progress.NEED - game.progress.jobs_done(game.progress.dig_block())), str(W3Kats.fact(id, "NAME")))
	elif game.progress.hatch_next() and game.progress.at_hatch_depth():
		_price(at, game.progress.door_cost() - game.progress.door_paid, game.progress.door_coin(), "KAPAK")
	elif game.progress.opened >= game.rooms.size() and game.progress.leg() < 0:
		_plate(at + Vector2(0, 2), "EN DİP", "usta izinde")


func _price(at: Vector2, cost: float, coin: int, caption: String) -> void:
	var data := game.rooms[coin].data
	var words := W3Progress.short(ceilf(cost))
	var wide := FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 20.0
	wide = maxf(wide, FONT.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 8.0)
	var area := Rect2((at - Vector2(wide * 0.5, 10)).round(), Vector2(wide, 24))
	var rich := game.progress.wallet[coin] >= cost
	_signs.draw_rect(area.grow(1.0), RetroUI.INK_BLACK)
	_signs.draw_rect(area, RetroUI.HEADER_DARK)
	_signs.draw_rect(Rect2(area.position, Vector2(wide, 1)), RetroUI.ACCENT_GREEN if rich else RetroUI.CHIP)
	_signs.draw_string(FONT, area.position + Vector2(4, 9), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_DIM)
	W3Art.stamp(_signs, data.coin_sheet, 0, area.position + Vector2(9, 17), W3Art.PX * 0.75)
	_signs.draw_string(FONT, area.position + Vector2(17, 21), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, RetroUI.ACCENT_GREEN if rich else RetroUI.TEXT_LIGHT)


func _name_plate(at: Vector2, words: String, tint: Color) -> void:
	if absf(game.player.position.y - at.y) > 70.0 or game.here != null:
		return
	var wide := FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var spot := (at - Vector2(wide * 0.5, 0)).round()
	_signs.draw_string_outline(FONT, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 3, RetroUI.INK_BLACK)
	_signs.draw_string(FONT, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, tint)


## Derin Boss'un kapısı: odanın dibindeki ıslak tuval. Yenilince oyuncunun imzası orada asılı kalır.
func _draw_deep() -> void:
	if game.here == null or game.here == game.arena or game.kat != null:
		return
	var id := game.progress.deep_in(game.here.index)
	if id.is_empty():
		return
	var foot := Vector2(game.here.data.inward(W3Room.DEEP_AT), game.here.data.floor_y())
	var won: bool = game.progress.deep_wins.has(id)
	if id == "duzelt":
		preload("res://scripts/w3/kat/w3_duzelt_cizim.gd").draw_desk(_signs, foot, won, _clock)
		_plate(foot + Vector2(0, -114.0 + 2.0 * sin(_clock * 2.4)), "%s%s" % ["" if won else "BOSS: ", W3Kats.fact(id, "NAME")], "TEKRAR DÖVÜŞ" if won else "BUNU MU DEMEK İSTEDİN?")
		return
	if id == "acik":
		preload("res://scripts/w3/kat/w3_acik_cizim.gd").draw_desk(_signs, foot, won, _clock)
		_plate(foot + Vector2(0, -132.0 + 2.0 * sin(_clock * 2.4)), "%s%s" % ["" if won else "BOSS: ", W3Kats.fact(id, "NAME")], "TEKRAR UYANDIR" if won else "HİÇ KAPANMADI")
		return
	if id == "kus":
		preload("res://scripts/w3/kat/w3_kus_cizim.gd").draw_desk(_signs, foot, won, _clock)
		_plate(foot + Vector2(0, -156.0 + 2.0 * sin(_clock * 2.4)), "%s%s" % ["" if won else "BOSS: ", W3Kats.fact(id, "NAME")], "BİR EL DAHA" if won else "KİMSE ÇAĞIRMADI")
		return
	for side: float in [-1.0, 1.0]:
		_signs.draw_line(foot + Vector2(side * 6.0, -70), foot + Vector2(side * 22.0, 0), RetroUI.INK_BLACK, 6.0)
		_signs.draw_line(foot + Vector2(side * 6.0, -70), foot + Vector2(side * 22.0, 0), RetroUI.WOOD, 3.0)
	var area := Rect2(foot + Vector2(-31, -76), Vector2(62, 48))
	_signs.draw_rect(area.grow(4.0), RetroUI.INK_BLACK)
	_signs.draw_rect(area.grow(3.0), Color("ffb13c") if won else RetroUI.WOOD)
	_signs.draw_rect(area, RetroUI.STICKER)
	if won and not game.progress.imza.is_empty():
		preload("res://scripts/w3/kat/w3_basyapit_cizim.gd").draw_sign(_signs, game.progress.imza, area.get_center(), 19.0, 1.6)
	else:
		W3Art.stamp(_signs, "basyapit", [0, 1, 2, 3][int(_clock * 5.0) % 4], area.get_center(), W3Art.PX * 0.36)
	_plate(foot + Vector2(0, -92.0 + 2.0 * sin(_clock * 2.4)), "%s%s" % ["" if won else "BOSS: ", W3Kats.fact(id, "NAME")], "TEKRAR DÖVÜŞ" if won else "ÇİZİMLERİNİ ÇALDI")


func _draw_boss_things() -> void:
	_draw_deep()
	if game.here != game.arena:
		return
	var floor_y := game.arena.data.floor_y()
	if game.boss == null and game.arena.after < 0.0:
		var icon := game.arena.icon_box()
		var bob := 2.0 * sin(_clock * 2.4)
		W3Art.stamp(_signs, "exe", 0, icon.get_center() + Vector2(0, bob - 4.0))
		var words := "KURULUM.EXE" if game.progress.boss_wins == 0 else "ONAR (tekrar dövüş)"
		_plate(Vector2(icon.get_center().x, floor_y - 66.0 + bob), words, "KESEREK ÇİFT TIKLA")
	if game.progress.boss_wins > 0 and game.boss == null:
		_plate(Vector2(W3Arena.DOOR_X - 12.0, floor_y - 82.0), "C:\\Resimlerim", "KAPI SÜS, YOL AŞAĞIDA")
		_plate(Vector2(0, floor_y - 58.0), "AŞAĞISI AÇIK", "[%s] ile in" % W3Lines.key_name("w3_down"))


func _plate(at: Vector2, words: String, under: String) -> void:
	for i in 2:
		var line: String = [words, under][i]
		var size: int = [10, 8][i]
		var wide := FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var spot := (at + Vector2(-wide * 0.5, i * 10.0)).round()
		_signs.draw_string_outline(FONT, spot, line, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, RetroUI.INK_BLACK)
		_signs.draw_string(FONT, spot, line, HORIZONTAL_ALIGNMENT_LEFT, -1, size, [RetroUI.TEXT_LIGHT, RetroUI.ACCENT_AMBER][i])