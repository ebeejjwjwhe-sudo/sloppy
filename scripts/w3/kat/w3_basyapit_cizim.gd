extends Node2D
## BAŞYAPIT'ın görünüşü. Kurallar w3_kat_basyapit.gd'dedir ("k"), burada yalnız çizilir.
## Üç katman: bu düğüm (tuvalin arkasındaki boşluk), _paper (dönen kâğıt ve üstündeki her şey), _hud (dönmeyen şerit, tarifler, yönerge).

const Boss := preload("res://scripts/w3/kat/w3_kat_basyapit.gd")
const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const PAINT: Array[Color] = [Color("ff4f8f"), Color("ff4f8f"), Color("e0242f")]
const PEN := Color("4a4252")
const PAPER := Color("efe6d2")
## Göğsündeki "SON(3)" etiketinin karelerdeki yeri: resim aynalanınca yazı düz kalsın diye üstüne bir daha basılır.
const PLATE := Vector2(43, 17)
const PLATES: Array[Vector2] = [Vector2(92, 128), Vector2(93, 124), Vector2(92, 126), Vector2(90, 131), Vector2(85, 133), Vector2(80, 136), Vector2(106, 127), Vector2(111, 132), Vector2(100, 135), Vector2(91, 124), Vector2(94, 121), Vector2(91, 124), Vector2(82, 139), Vector2(88, 134)]

var k: W3KatBoss
var _paper := Node2D.new()
var _hud := Node2D.new()
var _clock := 0.0
## Konuşma balonu bundan yukarı çıkmaz.
var talk_top := 112.0
var _hp_seen := 1.0
var _hurt := 0.0
var _hearts := -1
var _grid: ImageTexture
var _dice := RandomNumberGenerator.new()


func setup(kat: W3KatBoss) -> void:
	k = kat
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_paper.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_paper.draw.connect(_draw_paper)
	add_child(_paper)
	_hud.z_index = 20
	_hud.draw.connect(_draw_hud)
	add_child(_hud)
	# Photoshop'un "burada hiçbir şey yok" karesi.
	var dots := Image.create(16, 16, false, Image.FORMAT_RGB8)
	for y in 16:
		for x in 16:
			dots.set_pixel(x, y, Color("dcd8e2") if (x / 8 + y / 8) % 2 == 0 else Color("bdb7c6"))
	_grid = ImageTexture.create_from_image(dots)
	_hp_seen = k.hp / k.max_hp


func _process(delta: float) -> void:
	if k.game.held:
		return
	_clock += delta
	_hurt = maxf(0.0, _hurt - delta)
	if _hearts >= 0 and k.hearts < _hearts:
		_hurt = 0.35
	_hearts = k.hearts
	_hp_seen = lerpf(_hp_seen, k.hp / k.max_hp, 1.0 - exp(-5.0 * delta))
	var view: Transform2D = k.view()
	view.origin += k.shift()
	_paper.transform = view
	k.fx.transform = view
	queue_redraw()
	_paper.queue_redraw()
	_hud.queue_redraw()


func _draw() -> void:
	# Kâğıt dönünce arkası görünür: programın boş çalışma alanı.
	draw_rect(Rect2(0, 0, 640, 360), Color("2a2433"))
	for i in 12:
		draw_line(Vector2(i * 64 - 40, 0), Vector2(i * 64 + 60, 360), Color("322b3d"), 10.0)


# ---------------------------------------------------------------- yardımcılar

func _line(points: PackedVector2Array, tint: Color, wide: float) -> void:
	if points.size() >= 2:
		_paper.draw_polyline(points, tint, wide)


## Elle çizilmiş mürekkep: kâğıt rengi pay, kalın iç.
func _ink(points: PackedVector2Array, tint: Color, wide := 2.6) -> void:
	_line(points, Color(RetroUI.INK_BLACK, tint.a), wide + 2.6)
	_line(points, tint, wide)


func _dash(points: PackedVector2Array, tint: Color, wide := 1.6) -> void:
	for i in range(1, points.size()):
		if (i + int(_clock * 9.0)) % 3 != 0:
			_paper.draw_line(points[i - 1], points[i], tint, wide)


func _stamp(sheet: String, frame: int, at: Vector2, size: float, tint := Color.WHITE, turn := 0.0, flip := false) -> void:
	var page := W3Art.texture(sheet)
	if page == null:
		return
	var from := W3Art.cell(sheet, frame)
	_paper.draw_set_transform(at, turn, Vector2(-1.0 if flip else 1.0, 1.0) * W3Art.PX * size)
	_paper.draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from, tint)
	_paper.draw_set_transform(Vector2.ZERO)


func _words(canvas: CanvasItem, at: Vector2, words: String, size: int, tint: Color, centered := true, outline := 4) -> void:
	if centered:
		at.x -= BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	at = at.round()
	if outline > 0:
		canvas.draw_string_outline(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(RetroUI.INK_BLACK, tint.a))
	canvas.draw_string(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


# ---------------------------------------------------------------- kâğıt

func _draw_paper() -> void:
	var area: Rect2 = Boss.FIELD
	_paper.draw_rect(area.grow(5.0), RetroUI.INK_BLACK)
	if k.page == 2:
		_paper.draw_texture_rect(_grid, area, true)
	else:
		var back := W3Art.texture("oda_tuval_arka")
		if back != null:
			_paper.draw_texture_rect_region(back, area, Rect2(0, 10, 810, 397))
		_paper.draw_rect(area, Color(PAPER, 0.42))
	if k.page == 1:
		_draw_melt(area)
	for zone in k.zones:
		_draw_zone(zone)
	for puddle in k.puddles:
		var ptint := Color("ff4f8f") if puddle.kind == "pembe" else Color("3fc4b4")
		var pfade := clampf(float(puddle.left) * 0.8, 0.0, 1.0)
		_paper.draw_circle(puddle.at, float(puddle.r), Color(ptint, 0.28 * pfade))
		_paper.draw_arc(puddle.at, float(puddle.r), 0.0, TAU, 24, Color(ptint, 0.7 * pfade), 1.8)
		_words(_paper, (puddle.at as Vector2) + Vector2(0, 4), "BOYA", 7, Color(ptint.lightened(0.3), pfade))
	for foe in k.foes:
		if foe.late <= 0.0:
			_draw_foe(foe)
	for item in k.mine:
		_draw_mine(item)
	_draw_painter()
	for blob in k.blobs:
		_draw_blob(blob)
	for item in k.backs:
		_ink(Transform2D(item.rot, Vector2.ONE * 0.62, 0.0, item.at) * (item.pts as PackedVector2Array), item.tint, 2.0)
	_draw_me()
	if not k.eye.is_empty():
		var e_at: Vector2 = k.eye.at
		var e_part := clampf(float(k.eye.left) / 7.5, 0.0, 1.0)
		_paper.draw_circle(e_at, 20.0, Color(RetroUI.INK_BLACK, 0.85))
		_paper.draw_arc(e_at, 22.0 + 2.0 * sin(_clock * 12.0), -PI * 0.5, -PI * 0.5 + TAU * e_part, 24, RetroUI.ACCENT_AMBER, 2.5)
		_paper.draw_arc(e_at, 10.0, 0.0, TAU, 16, Color.WHITE, 2.0)
		_paper.draw_circle(e_at, 3.5, RetroUI.ACCENT_AMBER)
		_paper.draw_line(e_at + Vector2(-12, 10), e_at + Vector2(12, -10), RetroUI.ACCENT_RED, 2.5)
		_words(_paper, e_at + Vector2(-2, 31), "GÖZÜ ÇİZ", 8, RetroUI.ACCENT_AMBER)
	_draw_pencil()
	if k.move == Boss.Move.LAST or k.move == Boss.Move.DYING:
		_draw_autograph(area)
	# Çerçeve: kâğıdın kenarı.
	_paper.draw_rect(area, Color("8a6a3a") if k.page == 0 else (Color("7a3050") if k.page == 1 else Color("5a5566")), false, 3.0)


# Kıskanç ressamın boyası tuvalin üstünden sızar.
func _draw_melt(area: Rect2) -> void:
	for i in 26:
		var x := area.position.x + 12.0 + i * 24.0
		var long := 18.0 + 26.0 * absf(sin(i * 2.7)) + 34.0 * k.heat() * absf(cos(i * 1.9)) + 4.0 * sin(_clock * 1.3 + i)
		var tint: Color = [Color("ff4f8f"), Color("3fc4b4"), Color("8a4fe0")][i % 3]
		_paper.draw_rect(Rect2(x - 5, area.position.y, 10, long), Color(tint, 0.55))
		_paper.draw_circle(Vector2(x, area.position.y + long), 5.0, Color(tint, 0.55))


func _draw_zone(zone: Dictionary) -> void:
	if zone.age < 0.0:
		return
	var area: Rect2 = zone.area
	var ready: float = clampf(zone.age / zone.warn, 0.0, 1.0)
	var hot: bool = zone.age >= zone.warn
	match zone.kind:
		"akinti":
			if not hot:
				_paper.draw_rect(area, Color(PAINT[1], 0.08 + 0.16 * ready))
				_paper.draw_rect(Rect2(area.position, Vector2(area.size.x, 14.0 + 16.0 * ready)), PAINT[1])
				_paper.draw_circle(area.position + Vector2(area.size.x * 0.5, 14.0 + 16.0 * ready), area.size.x * 0.3, PAINT[1])
			else:
				var fall := clampf((zone.age - zone.warn) / 0.12, 0.0, 1.0)
				_paper.draw_rect(Rect2(area.position, Vector2(area.size.x, area.size.y * fall)), Color("c22f68"))
				_paper.draw_rect(Rect2(area.position + Vector2(5, 0), Vector2(area.size.x - 14, area.size.y * fall)), PAINT[1])
				_paper.draw_rect(Rect2(area.position + Vector2(10, 0), Vector2(6, area.size.y * fall)), Color("ffb3d0"))
		"silgi":
			_paper.draw_rect(area, Color("6fb7ff", 0.10 + 0.22 * ready) if not hot else Color(Color.WHITE, 0.95))
			# Yürüyen karıncalar: seçim çerçevesi.
			var edge := area.grow(-4.0)
			var around := PackedVector2Array([edge.position, Vector2(edge.end.x, edge.position.y), edge.end, Vector2(edge.position.x, edge.end.y), edge.position])
			var ants := W3Cizgi.even(around, 90)
			for i in range(1, 90):
				_paper.draw_line(ants[i - 1], ants[i], Color.WHITE if (i + int(_clock * 12.0)) % 4 < 2 else RetroUI.INK_BLACK, 2.0)
			if not hot:
				_stamp("silgi_blok", 0, area.get_center() + Vector2(0, -6), 1.1 + 0.25 * ready, Color(1, 1, 1, 0.45 + 0.5 * ready), 0.06 * sin(_clock * 20.0 * ready))
				_words(_paper, area.get_center() + Vector2(0, 30), "%.1f" % maxf(0.0, zone.warn - zone.age), 11, RetroUI.TEXT_LIGHT)
			else:
				_stamp("silgi_blok", 2, area.position + area.size * Vector2((zone.age - zone.warn) / zone.stay, 0.5), 1.7)
		"cerceve":
			var close := area.grow(18.0 * (1.0 - ready)) if not hot else area
			for i in 3:
				_paper.draw_rect(close.grow(5.0 - i * 3.0), [RetroUI.INK_BLACK, Color("ffb13c"), Color("b8741c")][i], false, [9.0, 5.0, 1.5][i])
			if zone.warn - zone.age < 0.5 or hot:
				_paper.draw_rect(area, Color(RetroUI.ACCENT_RED, 0.3 if not hot else 0.6))
			_words(_paper, Vector2(close.get_center().x, close.end.y + 16.0), "99M$", 9, RetroUI.ACCENT_AMBER)


func _draw_foe(foe: Dictionary) -> void:
	var pts: PackedVector2Array = foe.pts
	var hot: bool = foe.age > foe.warn
	var paint := PAINT[k.page]
	if foe.mode == "imza":
		_line(pts, Color(PEN, 0.75 if not hot else 0.3), 1.6)
		if hot:
			var part: Vector2 = k.wet(foe)
			var from := int(part.x * (pts.size() - 1))
			var to := int(part.y * (pts.size() - 1))
			var flow := pts.slice(from, to + 1)
			_line(flow, RetroUI.INK_BLACK, 15.0)
			_line(flow, paint, 11.0)
			_line(W3Cizgi.moved(flow, Vector2(-1.5, -2.5)), Color(paint.lightened(0.5), 0.8), 2.5)
			if to < pts.size() - 1 and not flow.is_empty():
				_paper.draw_circle(pts[to], 9.0, paint)
		return
	if not hot:
		_dash(pts, Color(PEN.lerp(RetroUI.ACCENT_RED, 0.5 + 0.5 * sin(_clock * 12.0)), 0.9), 2.2)
		if foe.mode == "vur":
			_line(pts, Color(paint, 0.1 + 0.25 * foe.age / foe.full), 12.0)
	elif foe.mode == "vur":
		# Aktif 'vur' çizgisi geri alınamaz: koyu kırmızı tehlike halesiyle ayrılır.
		_line(pts, Color(RetroUI.ACCENT_RED, 0.35), 21.0)
		_line(pts, RetroUI.INK_BLACK, 15.0)
		_line(pts, paint, 10.0)
		_line(pts, Color.WHITE, 3.0)
	else:
		var ghost: bool = not k.eye.is_empty()
		if foe.age >= 0.12 and not ghost:
			_line(pts, Color(RetroUI.ACCENT_GREEN, 0.35 + 0.2 * sin(_clock * 10.0)), 11.5)
		# Hayalet de ısırır: soluk ama kenarı kırmızı, görülmeden vurmaz.
		_line(pts, Color(RetroUI.ACCENT_RED, 0.55) if ghost else RetroUI.INK_BLACK, 7.5)
		_line(pts, Color(paint.lightened(0.6), 0.55) if ghost else paint, 4.0)
	if foe.mode != "vur":
		# Senin çizimin, onun imzası (üstü çizilerek geri alınabilir).
		var area := W3Cizgi.box(pts)
		_words(_paper, Vector2(area.get_center().x, area.end.y + 11.0), "SON(3)", 8, Color(RetroUI.ACCENT_AMBER, 0.32 if not k.eye.is_empty() else 0.95), true, 3)


func _draw_mine(item: Dictionary) -> void:
	if item.kind == "simsek":
		var tint: Color = Boss.STROKES.zikzak.tint
		var fade: float = clampf(item.left / 0.22, 0.0, 1.0)
		var pts: PackedVector2Array = item.pts.duplicate()
		if (item.to as Vector2).is_finite():
			for i in 5:
				pts.append(pts[-1].lerp(item.to, 0.3) + Vector2(randf_range(-9, 9), randf_range(-9, 9)))
			pts.append(item.to)
		_line(pts, Color(tint, fade), 9.0)
		_line(pts, Color(Color.WHITE, fade), 3.5)
		return
	var tint: Color = Boss.STROKES[item.kind].tint
	var beat := 1.0 + (0.05 * sin(_clock * 8.0) if item.kind in ["daire", "ucgen"] else 0.0)
	var pts := Transform2D(item.rot, Vector2.ONE * beat, 0.0, item.at) * (item.pts as PackedVector2Array)
	match item.kind:
		"daire":
			_paper.draw_circle(item.at, item.size * 0.68, Color(tint, 0.18 + 0.03 * mini(6, item.caught)))
			if item.mix != "":
				for i in 4:
					var arm: Vector2 = Vector2.from_angle(_clock * 6.0 + i * PI * 0.5) * float(item.size) * 0.6
					_line(PackedVector2Array([item.at, item.at + arm * 0.5 + arm.orthogonal() * 0.25 * sin(_clock * 30.0 + i), item.at + arm]), Boss.STROKES.zikzak.tint, 2.0)
		"sarmal":
			_paper.draw_arc(item.at, 60.0 - fmod(_clock * 90.0, 50.0), 0, TAU, 28, Color(tint, 0.35), 1.5)
			if item.mix == "KARA DELİK":
				_paper.draw_circle(item.at, item.size * 0.75, RetroUI.INK_BLACK)
		"ucgen":
			_paper.draw_circle(item.at, 4.0, RetroUI.INK_BLACK)
			_paper.draw_circle(item.at, 2.4, Color.WHITE)
			_paper.draw_rect(Rect2(item.at + Vector2(-12, item.size * 0.7 + 4.0), Vector2(24.0 * clampf(item.left / 6.0, 0.0, 1.0), 2)), tint)
	_ink(pts, tint if item.gain >= 1.0 else tint.lerp(Color.GRAY, 0.6), 3.0 if item.kind != "cizgi" else 3.6)
	if item.kind == "cizgi":
		# Mızrağın ucu.
		var way := (item.vel as Vector2).normalized()
		if way.length_squared() < 0.001:
			way = Vector2.RIGHT
		var tip := pts[-1]
		_paper.draw_colored_polygon(PackedVector2Array([tip + way * 11.0, tip + way.orthogonal() * 6.0, tip - way.orthogonal() * 6.0]), RetroUI.INK_BLACK)
	if item.mix != "":
		_words(_paper, item.at + Vector2(0, -item.size * 0.8 - 4.0), item.mix, 8, RetroUI.ACCENT_AMBER)


func _draw_blob(blob: Dictionary) -> void:
	if blob.age < 0.0:
		if blob.age > -0.35:
			_paper.draw_circle(blob.at, 9.0 * (1.0 + blob.age / 0.35), Color(PAINT[k.page], 0.6))
		return
	if blob.kind == "palet":
		var turn: float = blob.age * 13.0
		_paper.draw_set_transform(blob.at, turn, Vector2.ONE)
		_paper.draw_circle(Vector2.ZERO, 17.0, RetroUI.INK_BLACK)
		_paper.draw_circle(Vector2.ZERO, 14.5, Color("c98d4e"))
		_paper.draw_circle(Vector2(5, 6), 3.5, RetroUI.INK_BLACK)
		for i in 4:
			_paper.draw_circle(Vector2.from_angle(i * 1.15 + 2.6) * 9.0, 3.2, [Color("ff4f8f"), Color("3fc4b4"), Color("ffd84a"), Color("6fb7ff")][i])
		_paper.draw_set_transform(Vector2.ZERO)
		return
	_stamp("boya_damla", int(_clock * 10.0) % 6, blob.at, 0.72, Color.WHITE if k.page < 2 else Color("ff8a8a"), (blob.vel as Vector2).angle() - PI * 0.5)


# ---------------------------------------------------------------- ressam ve Disket

func _painter_frame() -> int:
	var beat := int(_clock * 5.0)
	match k.move:
		Boss.Move.DYING, Boss.Move.LAST:
			return 12 + beat % 2
		Boss.Move.DAZE:
			return 13
	if k.page == 2:
		return 9 + beat % 3
	if k.move == Boss.Move.CAST and k.clock2 < 1.1:
		return 6 + mini(2, int(k.clock2 * 5.0))
	if k.move == Boss.Move.TURN:
		return 5
	return [0, 1, 2, 3][beat % 4]


func _draw_painter() -> void:
	if not k.fakes.is_empty():
		var left_share := clampf(1.0 - float(k.fakes[0].age) / 9.0, 0.0, 1.0)
		for fake in k.fakes:
			_draw_one(fake.at, fake.word)
			var bar := Rect2((fake.at as Vector2) + Vector2(-22, 83), Vector2(44, 4))
			_paper.draw_rect(bar.grow(1.0), RetroUI.INK_BLACK)
			_paper.draw_rect(bar, RetroUI.HEADER_DARK)
			_paper.draw_rect(Rect2(bar.position, Vector2(bar.size.x * left_share, bar.size.y)), RetroUI.ACCENT_AMBER if left_share > 0.3 else RetroUI.ACCENT_RED)
		return
	if k.move == Boss.Move.DYING:
		var gone := clampf((k.clock2 - 0.6) / 1.4, 0.0, 1.0)
		for i in 7:
			_paper.draw_circle(k.at + Vector2((i - 3) * 14.0, 40.0 + 6.0 * sin(i * 2.0)), 13.0 * gone, Color(PAINT[i % 2], 0.8))
		_stamp("basyapit", 12, k.at + Vector2(0, 46.0 * gone), 0.9, Color(1, 1, 1, 1.0 - gone), 0.0, k.face < 0.0)
		return
	_draw_one(k.at, "")


func _draw_one(at: Vector2, word: String) -> void:
	var hover := Vector2(0, 4.0 * sin(_clock * 3.0 + at.x * 0.01))
	var spot := at + hover
	if k.move == Boss.Move.OPEN and k.page > 0 or k.move == Boss.Move.TURN:
		spot += Vector2(randf_range(-2, 2), randf_range(-2, 2))
	_paper.draw_set_transform(Vector2(at.x, at.y + 64.0), 0.0, Vector2(1.0, 0.25))
	_paper.draw_circle(Vector2.ZERO, 38.0, Color(RetroUI.INK_BLACK, 0.22))
	_paper.draw_set_transform(Vector2.ZERO)
	var frame := _painter_frame()
	var flip: bool = k.face < 0.0
	var tint := Color(2.2, 2.2, 2.2) if k.glint > 0.0 else Color.WHITE
	var turn := 0.05 * sin(_clock * 2.2)
	if k.page == 2:
		# Aynı dosyanın üst üste binmiş kopyaları.
		for i in 2:
			var off := Vector2(randf_range(3.0, 8.0) * (1.0 if i == 0 else -1.0), randf_range(-2.0, 2.0)) * (0.5 + k.heat())
			_stamp("basyapit", frame, spot + off, 0.95, Color([Color("6fffe8"), Color("ff4f6a")][i], 0.45), turn, flip)
	_stamp("basyapit", frame, spot, 0.95, tint, turn, flip)
	if flip:
		var tex := W3Art.texture("basyapit")
		if tex != null:
			var from := W3Art.cell("basyapit", frame)
			var middle := PLATES[frame] + PLATE * 0.5 - from.size * 0.5
			_paper.draw_set_transform(spot, turn, Vector2.ONE * W3Art.PX * 0.95)
			_paper.draw_texture_rect_region(tex, Rect2(Vector2(-middle.x, middle.y) - PLATE * 0.5, PLATE), Rect2(from.position + PLATES[frame], PLATE), tint)
			_paper.draw_set_transform(Vector2.ZERO)
	for scar in k.scars:
		_line(W3Cizgi.moved(scar, spot), RetroUI.INK_BLACK, 5.0)
		_line(W3Cizgi.moved(scar, spot), Color("ffe9b0"), 2.0)
	if k.move == Boss.Move.DAZE:
		for i in 4:
			var star := spot + Vector2(cos(_clock * 5.0 + i * PI * 0.5) * 34.0, -58.0 + sin(_clock * 5.0 + i * PI * 0.5) * 8.0)
			_paper.draw_circle(star, 4.0, RetroUI.INK_BLACK)
			_paper.draw_circle(star, 2.6, RetroUI.ACCENT_AMBER)
		_words(_paper, spot + Vector2(0, -72), "SERSEM: ŞİMDİ ÇİZ!", 11, RetroUI.ACCENT_AMBER)
	if word != "":
		_words(_paper, spot + Vector2(0, 76), word, 11, RetroUI.TEXT_LIGHT)
	elif k.move == Boss.Move.TURN:
		_paper.draw_arc(at, 54.0 + 3.0 * sin(_clock * 8.0), 0, TAU, 40, RetroUI.ACCENT_AMBER, 2.5)


func _draw_me() -> void:
	if not k.mimic.is_empty():
		var spot: Vector2 = k.twin()
		var fade := clampf(k.mimic.age / 1.2, 0.0, 1.0)
		_paper.draw_set_transform(spot + Vector2(randf_range(-1, 1), -6), 0.0, Vector2.ONE * W3Art.PX * 0.74)
		k.draw_disket_on(_paper, 4 + int(_clock * 12.0) % 6, Color(1.0, 0.35, 0.35, 0.35 + 0.6 * fade))
		_paper.draw_set_transform(Vector2.ZERO)
		_words(_paper, spot + Vector2(0, -30), "SEN(2)", 8, RetroUI.ACCENT_RED)
	if k.lost != -1.0:
		return
	var me: Vector2 = k.me
	_paper.draw_set_transform(me + Vector2(0, 13), 0.0, Vector2(1.0, 0.3))
	_paper.draw_circle(Vector2.ZERO, 12.0, Color(RetroUI.INK_BLACK, 0.3))
	_paper.draw_set_transform(Vector2.ZERO)
	var frame := 4 + int(_clock * 13.0) % 6 if k.walking else int(_clock * 2.5) % 2
	var tint := Color(1, 1, 1, 0.45) if k.safe > 0.0 and fmod(_clock, 0.16) < 0.08 else Color.WHITE
	_paper.draw_set_transform(me + Vector2(0, -6), 0.0, Vector2(-1.0 if k.look.x < 0.0 else 1.0, 1.0) * W3Art.PX * 0.74)
	k.draw_disket_on(_paper, frame, tint)
	_paper.draw_set_transform(Vector2.ZERO)
	if not k.shield.is_empty():
		var pts: PackedVector2Array = k.shield.pts
		var fit := 27.0 / maxf(12.0, W3Cizgi.box(pts).size.length() * 0.36)
		var weak: bool = k.shield.left < 1.5 and fmod(_clock, 0.2) < 0.1
		_ink(Transform2D(_clock * 0.8, Vector2.ONE * fit, 0.0, me) * pts, Color(Boss.STROKES.daire.tint, 0.4 if weak else 1.0), 2.6)
		_paper.draw_circle(me, 25.0, Color(Boss.STROKES.daire.tint, 0.14))


# Çizilen çizgi: ne olacağı daha çizerken yazar.
func _draw_pencil() -> void:
	var tip: Vector2 = k.view().affine_inverse() * k.pad.aim
	if not k.line.is_empty() and k.lost == -1.0:
		var stroke := W3Cizgi.read(k.line)
		var tint: Color = Boss.STROKES[stroke.kind].tint if Boss.STROKES.has(stroke.kind) else RetroUI.INK_BLACK
		if k.calm():
			tint = RetroUI.PEN_BLUE
		_line(k.line, Color(PAPER, 0.9), 7.0)
		_line(k.line, tint, 3.6)
		if Boss.STROKES.has(stroke.kind) and not k.calm():
			var gain: float = k.gain_of(stroke.kind)
			_words(_paper, tip + Vector2(0, -18), Boss.STROKES[stroke.kind].name, 9, RetroUI.ACCENT_RED if gain < 1.0 else RetroUI.TEXT_LIGHT)
			for item: Dictionary in k.mine:
				var key := "%s|%s" % [item.kind, stroke.kind]
				if item.mix != "" or not Boss.MIXES.has(key):
					continue
				if W3Cizgi.crosses(stroke.pts, W3Cizgi.moved(item.pts, item.at), 10.0) or (item.at as Vector2).distance_to(stroke.at) <= item.size:
					var r: float = maxf(16.0, float(item.size) * 0.85) + 3.0 * sin(_clock * 14.0)
					_paper.draw_arc(item.at, r, 0.0, TAU, 28, RetroUI.ACCENT_AMBER, 2.5)
					for s in 4:
						var ang := _clock * 7.0 + s * PI * 0.5
						_paper.draw_line(item.at + Vector2.from_angle(ang) * (r - 2.0), item.at + Vector2.from_angle(ang) * (r + 5.0), Color.WHITE, 2.0)
					_words(_paper, (item.at as Vector2) + Vector2(0, -float(item.size) * 0.85 - 10.0), "KARIŞIR: " + Boss.MIXES[key], 9, RetroUI.ACCENT_AMBER)
					break
	# Kalem ve etrafında kalan mürekkep (azalınca titrer ve kızarır).
	var low_ink: bool = k.ink < Boss.LEAST * 1.6 and (not k.line.is_empty() or k.ink < Boss.LEAST)
	var draw_tip := tip + (Vector2(randf_range(-1.6, 1.6), randf_range(-1.6, 1.6)) if low_ink else Vector2.ZERO)
	_paper.draw_line(draw_tip, draw_tip + Vector2(9, -13), RetroUI.INK_BLACK, 6.0)
	_paper.draw_line(draw_tip + Vector2(2, -3), draw_tip + Vector2(9, -13), RetroUI.ACCENT_RED if k.ink < Boss.LEAST else Color("ffb13c"), 3.0)
	_paper.draw_circle(draw_tip, 1.8, RetroUI.INK_BLACK)
	_paper.draw_arc(draw_tip, 15.0, -PI * 0.5, -PI * 0.5 + TAU, 28, Color(RetroUI.INK_BLACK, 0.35), 4.0)
	if k.ink > 0.01:
		var arc_tint := RetroUI.ACCENT_RED if k.ink < Boss.LEAST else (RetroUI.ACCENT_AMBER if low_ink and fmod(_clock, 0.2) < 0.1 else RetroUI.SHIELD_BLUE)
		_paper.draw_arc(draw_tip, 15.0, -PI * 0.5, -PI * 0.5 + TAU * k.ink, 28, arc_tint, 2.4)


# Oyuncunun imzası: ressam eriyince altın çerçeveye girer.
func _draw_autograph(area: Rect2) -> void:
	if k.move == Boss.Move.LAST and k.clock2 > 1.0:
		_paper.draw_rect(area, Color(PAPER, 0.35))
		for part in k.autograph:
			_line(part, RetroUI.PEN_BLUE, 4.0)
		return
	if k.move != Boss.Move.DYING:
		return
	var come := clampf((k.clock2 - 0.3) / 1.2, 0.0, 1.0)
	_paper.draw_rect(area, Color(PAPER, 0.8 * come))
	var middle := area.get_center() + Vector2(0, -6)
	var frame := Rect2(middle - Vector2(118, 84) * come, Vector2(236, 168) * come)
	if come > 0.05:
		_paper.draw_rect(frame.grow(12.0), RetroUI.INK_BLACK)
		_paper.draw_rect(frame.grow(10.0), Color("ffb13c"))
		_paper.draw_rect(frame.grow(4.0), Color("b8741c"))
		_paper.draw_rect(frame, RetroUI.STICKER)
		draw_sign(_paper, k.game.progress.imza, middle, 62.0 * come, 4.0)
	if come >= 1.0:
		_words(_paper, middle + Vector2(0, 122), "ORİJİNAL.  SENİN.", 16, RetroUI.ACCENT_AMBER)


## Kayıttaki imzayı çizer (odadaki tuval de bunu kullanır).
static func draw_sign(canvas: CanvasItem, lines: Array, at: Vector2, size: float, wide: float) -> void:
	for row: Array in lines:
		var pts := PackedVector2Array()
		for i in row.size() / 2:
			pts.append(at + Vector2(row[i * 2], row[i * 2 + 1]) * size)
		if pts.size() >= 2:
			canvas.draw_polyline(pts, RetroUI.PEN_BLUE, wide)


# ---------------------------------------------------------------- dönmeyen yazılar

func _draw_hud() -> void:
	_draw_bar()
	_draw_recipes()
	_draw_album()
	_draw_hearts()
	if k.move == Boss.Move.CAST and k.casting != "" and k.clock2 < 1.7:
		var row: Dictionary = Boss.ATTACKS[k.casting]
		_words(_hud, Vector2(320, 62), row.name, 14, Color(row.tint, clampf((1.7 - k.clock2) * 3.0, 0.0, 1.0)))
	var order: String = k.banner()
	if order != "":
		var wide := BOLD.get_string_size(order, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 26.0
		_hud.draw_rect(Rect2(320 - wide * 0.5, 72, wide, 22), Color(RetroUI.INK_BLACK, 0.9))
		_hud.draw_rect(Rect2(320 - wide * 0.5, 72, 3, 22), RetroUI.ACCENT_AMBER)
		_words(_hud, Vector2(320, 87), order, 12, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, 0.3 + 0.3 * sin(_clock * 6.0)), true, 0)
	if not k.label.is_empty():
		_words(_hud, Vector2(320, 322), k.label.text, 13, Color((k.label.tint as Color).lightened(0.35), clampf(k.label.left * 4.0, 0.0, 1.0)))
	_draw_speech()
	if _hurt > 0.0:
		for i in 4:
			_hud.draw_rect(Rect2(0, 22, 640, 338).grow(-i * 5.0), Color(RetroUI.ACCENT_RED, _hurt * (1.6 - i * 0.35)), false, 5.0)
	if k.lost != -1.0:
		_hud.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, 0.82 * clampf(k.lost * 2.0 if k.lost >= 0.0 else 1.0, 0.0, 1.0)))
		_words(_hud, Vector2(320, 172), "SENİ DE SERGİLEDİ", 24, RetroUI.ACCENT_RED)
		_words(_hud, Vector2(320, 198), "Bu formdan devam edeceksin: %s" % Boss.FORMS[k.page], 11, RetroUI.TEXT_LIGHT)


func _draw_bar() -> void:
	_hud.draw_rect(Rect2(0, 0, 640, 22), RetroUI.INK_BLACK)
	_words(_hud, Vector2(8, 15), Boss.NAME + ".PSD", 11, RetroUI.TEXT_LIGHT, false, 0)
	var bar := Rect2(146, 5, 330, 11)
	_hud.draw_rect(bar.grow(1.5), RetroUI.CHIP)
	_hud.draw_rect(bar, RetroUI.HEADER_DARK)
	_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * _hp_seen, 11)), RetroUI.TEXT_LIGHT)
	_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * k.hp / k.max_hp, 11)), PAINT[k.page])
	var edge := 1.0
	for i in 2:
		edge -= Boss.SHARES[i]
		_hud.draw_rect(Rect2(bar.position.x + bar.size.x * edge - 1.0, 3, 2, 15), RetroUI.INK_BLACK)
	_words(_hud, Vector2(486, 15), "%s %d/3" % [Boss.FORMS[k.page], k.page + 1], 9, RetroUI.ACCENT_AMBER, false, 0)
	_words(_hud, Vector2(596, 15), "[%s] ÇIK" % W3Lines.key_name("w3_out"), 8, RetroUI.TEXT_DIM, false, 0)


# Alttaki tarif şeridi: hangi şekil ne olur, hangisi taze, hangisini ezberledi.
func _draw_recipes() -> void:
	_hud.draw_rect(Rect2(0, 336, 640, 24), RetroUI.INK_BLACK)
	var x := 150.0
	for kind: String in W3Cizgi.KINDS:
		var row: Dictionary = Boss.STROKES[kind]
		var gain: float = k.gain_of(kind)
		var tint: Color = (row.tint as Color).lightened(0.3)
		var shade := RetroUI.TEXT_DIM if gain == 1.0 else (Color.WHITE if gain > 1.0 else RetroUI.ACCENT_RED)
		_hud.draw_polyline(Transform2D(0.0, Vector2.ONE * 7.0, 0.0, Vector2(x, 348)) * W3Cizgi.sample(kind), tint if gain >= 1.0 else RetroUI.ACCENT_RED, 2.0)
		_words(_hud, Vector2(x + 12, 347), row.name, 9, shade, false, 0)
		_words(_hud, Vector2(x + 12, 356), "x1,5" if gain > 1.0 else ("x1" if gain == 1.0 else "EZBER"), 7, shade, false, 0)
		x += 72.0


# Öğrendikleri: senin gerçek çizgilerin, onun bozuk elinden.
func _draw_album() -> void:
	_words(_hud, Vector2(512, 347), "ALBÜMÜ", 8, RetroUI.TEXT_DIM, false, 0)
	_words(_hud, Vector2(512, 356), "(çaldıkları)", 7, RetroUI.TEXT_DIM, false, 0)
	for i in k.album.size():
		var item: Dictionary = k.album[i]
		var spot := Vector2(566 + i * 16.0, 348)
		_hud.draw_rect(Rect2(spot - Vector2(7, 8), Vector2(14, 16)), Color("b8741c"))
		_hud.draw_rect(Rect2(spot - Vector2(6, 7), Vector2(12, 14)), PAPER)
		var area := W3Cizgi.box(item.pts)
		_dice.seed = 40 + i
		var mark := W3Cizgi.slop(item.pts, 0.2, _dice)
		_hud.draw_polyline(Transform2D(0.0, Vector2.ONE * 9.0 / maxf(8.0, maxf(area.size.x, area.size.y) * 1.25), 0.0, spot) * mark, PAINT[k.page], 1.0)


func _draw_hearts() -> void:
	for i in k.most_hearts:
		var spot := Vector2(12 + i * 15.0, 348)
		var full: bool = i < k.hearts
		_hud.draw_rect(Rect2(spot - Vector2(6, 6), Vector2(12, 12)), Color("3f74d8") if full else Color("2b2638"))
		if full:
			_hud.draw_rect(Rect2(spot - Vector2(3, 6), Vector2(6, 4)), Color("cfd6ea"))
			_hud.draw_rect(Rect2(spot - Vector2(4, 0), Vector2(8, 5)), RetroUI.STICKER)


func _draw_speech() -> void:
	if k.speech.is_empty() or k.lost != -1.0:
		return
	var words: String = str(k.speech.text).substr(0, int(k.speech.age * 34.0) + 1)
	var fade := clampf(k.speech.left * 4.0, 0.0, 1.0)
	var size := 11
	if k.speech.loud:
		_dice.seed = int(_clock * 9.0)
		words = W3BossSoz.mangle(words, 0.12, _dice)
		size = 13
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var spot: Vector2 = k.view() * (k.at + Vector2(0, -78))
	spot = Vector2(clampf(spot.x, wide * 0.5 + 16.0, 624.0 - wide * 0.5), clampf(spot.y, talk_top, 300.0))
	var area := Rect2(spot.x - wide * 0.5 - 8.0, spot.y - 14.0, wide + 16.0, 20.0)
	_hud.draw_rect(area.grow(1.5), Color(RetroUI.INK_BLACK, fade))
	_hud.draw_rect(area, Color(RetroUI.STICKER if not k.speech.loud else Color("ffd6d6"), fade))
	_words(_hud, spot, words, size, Color(RetroUI.INK_BLACK if not k.speech.loud else RetroUI.PEN_RED, fade), true, 0)
