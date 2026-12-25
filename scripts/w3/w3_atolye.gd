class_name W3Atolye
extends W3Arena
## BAŞYAPIT'ın atölyesi: Boş Tuval'in altında, soldaki kapı. Duvardaki tabloyu iki kez kesince içinden çıkar (W3Master).
## Yenilene kadar iskele kapıdan aşağı inmez. Yenince tablosuna geri döner; istenirse yine kesilir.

## İçeri uzaklık, genişlik, yükseklik. Ortadaki, tablonun üst çerçevesidir. Resmi tools/build_kat3_oda.py çizer.
const SHELVES := [[196.0, 70.0, 56.0], [330.0, 96.0, 112.0], [462.0, 66.0, 56.0]]
const CANVAS_AT := 330.0
const CANVAS := Vector2(84, 88)

var _torn := 0.0
var _clock := 0.0


static func info() -> W3RoomData:
	var result := W3RoomData.new()
	result.id = "atolye"
	result.title = "Atölye"
	result.path = "C:\\Resimlerim\\Atölye (GİRİLMEZ)"
	result.coin = "LEKE"
	result.coin_sheet = "leke"
	result.coin_tint = Color("ff8fc0")
	# Tabanı, kapısının önünde duran basamakla aynı hizadadır (resimde AREAS["atolye"]).
	result.area = Rect2(-552, W3Progress.depth_at(W3Progress.steps_above(W3Progress.MASTER_LEG) + W3Progress.MASTER_STEP, true) - 230.0, 500, 230)
	result.worth = 1.0
	result.hp = 1.0
	result.ambient = Color("5c6284")
	result.light = Color("ffe0b0")
	result.music = "boss_5"
	return result


func is_open() -> bool:
	return game.progress.master_open()


func wins() -> int:
	return game.progress.master_wins


func inward(distance: float) -> float:
	return data.inward(distance)


func ledges() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for shelf: Array in SHELVES:
		result.append(Rect2(data.inward(shelf[0]) - shelf[1] * 0.5, data.floor_y() - shelf[2], shelf[1], 6.0))
	return result


## Tuvalin yeri (tablonun içi).
func canvas() -> Rect2:
	return Rect2(data.inward(CANVAS_AT) - CANVAS.x * 0.5, data.floor_y() - 16.0 - CANVAS.y, CANVAS.x, CANVAS.y)


func icon_box() -> Rect2:
	return canvas()


func poke() -> void:
	if game.boss == null and after < 0.0:
		_torn = 1.0
		game.audio.play("basyapit_darbe")
	super()


func _foe() -> W3Boss:
	var foe := W3Master.new()
	foe.setup(game, self, Vector2(data.inward(CANVAS_AT), data.floor_y()))
	return foe


## Kaybeden kapının önündeki iskelede ayılır.
func _wake() -> void:
	game.player.position = Vector2(-24, data.floor_y())
	game.player.climbing = false


func _reward(first: bool) -> void:
	game.progress.master_wins += 1
	game.earn(W3Progress.MASTER_LEG, 160.0 if first else 80.0)


func _tick_door(_delta: float) -> void:
	pass


func tick(delta: float) -> void:
	super(delta)
	_clock += delta
	_torn = maxf(0.0, _torn - delta * 2.0)
	if not game.quiet and game.view.intersects(data.area):
		queue_redraw()


# Tuval: dövüşten önce ve sonra içinde o vardır, dövüşte yırtıktır.
func _draw() -> void:
	var area := canvas()
	draw_rect(area, RetroUI.PANEL_BEIGE)
	if fighting():
		draw_rect(area, RetroUI.HEADER_DARK)
		for way: float in [-1.0, 1.0]:
			var edge := area.get_center().x + way * area.size.x * 0.5
			for i in 5:
				var y := area.position.y + i * area.size.y / 5.0
				draw_colored_polygon(PackedVector2Array([Vector2(edge, y), Vector2(edge, y + area.size.y / 5.0), Vector2(edge - way * (15.0 + 7.0 * sin(i * 2.3 + _clock * 3.0)), y + 9.0)]), RetroUI.PANEL_BEIGE)
		return
	var shake := Vector2(randf_range(-2, 2), 0) * ceilf(_torn)
	var pose := 13 if game.progress.master_wins > 0 else (2 if fmod(_clock, 3.4) > 3.2 else 0)
	W3Art.stamp(self, "basyapit", pose, area.get_center() + shake + Vector2(0, 2), 0.42)
	for i in _knock:
		draw_line(area.position + Vector2(12, 14 + i * 20), area.end - Vector2(14, 22), RetroUI.HEADER_DARK, 4.0)
	if game.progress.master_wins > 0:
		var tag := Rect2(area.end - Vector2(48, 15), Vector2(46, 13))
		draw_rect(tag.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(tag, RetroUI.ACCENT_RED)
		draw_string(W3Paper.FONT, tag.position + Vector2(0, 10), "SATILDI", HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, 8, RetroUI.TEXT_LIGHT)
