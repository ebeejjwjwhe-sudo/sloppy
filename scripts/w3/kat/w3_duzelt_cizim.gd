extends "res://scripts/w3/kat/w3_basyapit_cizim.gd"
## OTOMATİK DÜZELTME'nin görünüşü. Kurallar w3_kat_duzelt.gd'dedir ("k"). Kâğıt, şerit, kalp, konuşma ortaktır; bu dosya yalnız farklı olanı çizer.

const Foe := preload("res://scripts/w3/kat/w3_kat_duzelt.gd")
const Dict := preload("res://scripts/w3/kat/w3_duzelt_sozluk.gd")
const MOOD: Array[Color] = [Color("58a8ff"), Color("e8434f"), Color("8ff05a")]
const PAGES: Array[Color] = [Color("fbf1da"), Color("ecd6ae"), Color("2a1838")]
const RULES: Array[Color] = [Color("a9cbea"), Color("d0a878"), Color("4a2f62")]
const GRIP := Color("ff5846")
const MINE := Color("35c97a")
const RAIN := "KTBYDUZSLMÇAİRPFŞĞÖ"


func _init() -> void:
	talk_top = 66.0


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), RetroUI.INK_BLACK)


func _draw_paper() -> void:
	_draw_page(Foe.FIELD)
	for zone in k.zones:
		_draw_zone(zone)
	for item in k.words:
		if item.late <= 0.0:
			_draw_under(item)
	_draw_book()
	for item in k.words:
		if item.late <= 0.0:
			_draw_word(item)
	for row in k.lines:
		_draw_stroke(row)
	for blob in k.blobs:
		_draw_blob(blob)
	for item in k.backs:
		if item.letter != "":
			_words(_paper, item.at + Vector2(0, 5), item.letter, 14, item.tint)
		else:
			_paper.draw_circle(item.at, 5.0, RetroUI.INK_BLACK)
			_paper.draw_circle(item.at, 3.4, item.tint)
	_draw_me()
	if k.cold > 0.0:
		_paper.draw_rect(Foe.FIELD, Color("a8ecff", 0.16))
		_paper.draw_rect(Foe.FIELD.grow(-2), Color("a8ecff", 0.7), false, 4.0)
	if k.move == Foe.Move.LAST or k.move == Foe.Move.DYING:
		_draw_sentence()
	elif not k.hover.is_empty():
		_draw_choice()
	_draw_pointer()


# Defter, müsvedde, çökmüş sayfa.
func _draw_page(area: Rect2) -> void:
	_paper.draw_rect(area.grow(4.0), RetroUI.INK_BLACK)
	_paper.draw_rect(area, PAGES[k.page])
	for i in 13:
		_paper.draw_line(Vector2(area.position.x, 50 + i * 22), Vector2(area.end.x, 50 + i * 22), RULES[k.page], 1.0)
	match k.page:
		0:
			_paper.draw_line(Vector2(56, area.position.y), Vector2(56, area.end.y), Color("f0a0a0"), 2.0)
			for i in 3:
				_paper.draw_circle(Vector2(26, 80 + i * 100), 7.0, Color("cbb894"))
		1:
			# Kırmızı kalemle didiklenmiş müsvedde.
			for i in 9:
				var x := 40.0 + fmod(i * 137.0, 520.0)
				var y := 56.0 + 22.0 * fmod(i * 5.0, 12.0)
				_paper.draw_line(Vector2(x, y), Vector2(x + 44.0 + 9.0 * (i % 4), y), Color("b08a60", 0.55), 5.0)
				_paper.draw_line(Vector2(x - 4, y + 2), Vector2(x + 50.0 + 9.0 * (i % 4), y - 3), Color(GRIP, 0.55), 2.0)
			_paper.draw_arc(Vector2(560, 268), 34.0, 0.3, TAU, 30, Color("a87848", 0.35), 5.0)
		2:
			# Sayfadan harf dökülür.
			for i in 34:
				var x := fmod(i * 97.0, area.size.x)
				var y := fmod(i * 53.0 + _clock * (18.0 + i % 5 * 9.0), area.size.y)
				_paper.draw_string(BOLD, area.position + Vector2(x, y), RAIN[i % RAIN.length()], HORIZONTAL_ALIGNMENT_LEFT, -1, 11 + i % 3 * 4, Color("7a4f9a", 0.5))
			for i in 3:
				var y := area.position.y + fmod(_clock * (31.0 + 17.0 * i) + i * 90.0, area.size.y - 6.0)
				_paper.draw_rect(Rect2(area.position.x, y, area.size.x, 2.0 + i), Color([Color("6fffe8"), Color("ff4f8f"), Color("8ff05a")][i], 0.16))
	_paper.draw_rect(area, [Color("3a62b8"), Color("8a3a2c"), Color("5a2a70")][k.page], false, 3.0)


func _draw_zone(zone: Dictionary) -> void:
	if zone.age < 0.0:
		return
	var area: Rect2 = zone.area
	var ready: float = clampf(zone.age / zone.warn, 0.0, 1.0)
	var hot: bool = zone.age >= zone.warn
	match zone.kind:
		"cetvel":
			_paper.draw_rect(area, Color(GRIP, 0.10 + 0.2 * ready))
			_paper.draw_rect(area, Color(GRIP, 0.8), false, 1.5)
			var x := area.position.x - area.size.x * (0.94 - 0.1 * ready) if not hot else area.position.x
			var bar := Rect2(x, area.position.y + 4, area.size.x, area.size.y - 8).intersection(Foe.FIELD)
			_paper.draw_rect(bar, RetroUI.INK_BLACK)
			_paper.draw_rect(bar.grow(-2), Color("ffcf5a"))
			for i in 32:
				var mark := x + 10.0 + i * 20.0
				if bar.has_point(Vector2(mark, bar.get_center().y)):
					_paper.draw_line(Vector2(mark, bar.position.y + 2), Vector2(mark, bar.position.y + (18 if i % 5 == 0 else 11)), RetroUI.INK_BLACK, 2.0)
		"altcizgi":
			if not hot:
				_dash(PackedVector2Array(range(26).map(func(i: int) -> Vector2: return Vector2(12 + i * 25, area.get_center().y))), Color(GRIP, 0.9), 2.0)
				return
			var pts := PackedVector2Array()
			for i in 26:
				pts.append(Vector2(clampf(area.position.x + i * 6.0, 8.0, 632.0), area.get_center().y + (6.0 if (i + int(_clock * 14.0)) % 2 == 0 else -6.0)))
			_line(pts, RetroUI.INK_BLACK, 8.0)
			_line(pts, GRIP, 4.5)
		"yorum":
			var close := area.grow(16.0 * (1.0 - ready)) if not hot else area
			_paper.draw_rect(close.grow(3), RetroUI.INK_BLACK, false, 7.0)
			_paper.draw_rect(close.grow(3), Color("ffd84a"), false, 4.0)
			_paper.draw_rect(area, Color("ffd84a", 0.12 + 0.25 * ready) if not hot else Color(GRIP, 0.65))
			_paper.draw_rect(Rect2(close.position + Vector2(-3, -17), Vector2(66, 15)), RetroUI.INK_BLACK)
			_words(_paper, close.position + Vector2(2, -6), "YORUM (1)", 9, Color("ffd84a"), false, 0)
		"unlem":
			if not hot:
				_paper.draw_rect(area, Color(GRIP, 0.08 + 0.18 * ready))
				_words(_paper, Vector2(area.get_center().x, area.position.y + 14.0 + 12.0 * ready), "!", 22, GRIP)
			else:
				var fall := clampf((zone.age - zone.warn) / 0.12, 0.0, 1.0)
				var wide := area.size.x - 22.0
				var tall := (area.size.y - 64.0) * fall
				_paper.draw_rect(Rect2(area.position + Vector2(8, -2), Vector2(wide + 6, tall + 5)), RetroUI.INK_BLACK)
				_paper.draw_rect(Rect2(area.position + Vector2(11, 0), Vector2(wide, tall)), GRIP)
				if fall >= 1.0:
					_paper.draw_circle(Vector2(area.get_center().x, area.end.y - 24.0), 22.0, RetroUI.INK_BLACK)
					_paper.draw_circle(Vector2(area.get_center().x, area.end.y - 24.0), 19.0, GRIP)


func _draw_stroke(row: Dictionary) -> void:
	if row.age < 0.0:
		return
	var ready: float = clampf(row.age / row.warn, 0.0, 1.0)
	if row.age < row.warn:
		_dash(W3Cizgi.even(PackedVector2Array([row.a, row.b]), 60), Color(GRIP, 0.4 + 0.6 * ready), 2.0)
		return
	_paper.draw_line(row.a, row.b, RetroUI.INK_BLACK, 18.0)
	_paper.draw_line(row.a, row.b, GRIP, 13.0)
	_paper.draw_line(row.a + Vector2(0, -3), row.b + Vector2(0, -3), Color("ffb0a0"), 3.0)


func _draw_blob(blob: Dictionary) -> void:
	if blob.age < 0.0:
		return
	match blob.kind:
		"harf":
			var tint := RetroUI.ACCENT_AMBER if blob.home else Color("ff6fae")
			var near: bool = k.pad.aim.distance_to(blob.at) < 17.0
			_cap(Rect2(blob.at - Vector2(9, 10), Vector2(18, 20)), blob.letter, tint if not near else Color.WHITE, 14)
		"virgul":
			_words(_paper, blob.at + Vector2(0, 8), ",", 36, Color("ffd84a"), true, 6)
			_paper.draw_circle(blob.at, 5.0, Color("ffd84a"))
		_:
			_paper.draw_circle(blob.at, 7.5, RetroUI.INK_BLACK)
			_paper.draw_circle(blob.at, 5.6, GRIP)
			_paper.draw_circle(blob.at + Vector2(-1.5, -1.5), 2.0, Color("ffd8a0"))


# ---------------------------------------------------------------- kelimeler

## Harf tuşu.
func _cap(area: Rect2, letter: String, tint: Color, size: int, canvas: CanvasItem = null) -> void:
	var on := canvas if canvas != null else _paper
	on.draw_rect(area.grow(1.0), RetroUI.INK_BLACK)
	on.draw_rect(Rect2(area.position, area.size - Vector2(0, 3)), tint)
	on.draw_rect(Rect2(area.position + Vector2(0, area.size.y - 3), Vector2(area.size.x, 3)), tint.darkened(0.35))
	_words(on, Vector2(area.get_center().x, area.get_center().y + size * 0.36 - 1.0), letter, size, RetroUI.INK_BLACK, true, 0)


# Uyarılar ve gölgeler Boss'un altında kalır.
func _draw_under(item: Dictionary) -> void:
	var big: float = item.big
	if item.mine:
		return
	match item.kind:
		"dus":
			if item.age < item.warn:
				var ready: float = item.age / item.warn
				_paper.draw_circle(item.goal, 27.0 * big, Color(GRIP, 0.12 + 0.25 * ready))
				_paper.draw_arc(item.goal, 27.0 * big, 0, TAU, 30, GRIP, 2.0)
				_paper.draw_arc(item.goal, 27.0 * big * (2.0 - ready), 0, TAU, 30, Color(GRIP, 0.6), 1.5)
		"at":
			if item.age < item.warn and item.age > item.warn - 0.6:
				var way: Vector2 = (k.me - item.at).normalized()
				_dash(W3Cizgi.even(PackedVector2Array([item.at, item.at + way * 130.0]), 22), Color(GRIP, 0.9), 2.0)
		"kur", "tuzak", "don":
			if item.age < item.warn:
				_paper.draw_arc(item.goal, 20.0, 0, TAU, 24, Color(GRIP, 0.8), 1.5)
			elif item.kind == "don":
				_paper.draw_arc(item.at, 88.0 * big, 0, TAU, 44, Color(GRIP, 0.3), 1.5)


func _draw_word(item: Dictionary) -> void:
	var spot: Vector2 = item.at - Vector2(0, item.z)
	var big: float = item.big
	var frame := Dict.frame(item.word)
	var tint: Color = MINE if item.mine else GRIP
	if item.z < 4.0:
		_paper.draw_set_transform(item.at + Vector2(0, 17 * big), 0.0, Vector2(1.0, 0.3))
		_paper.draw_circle(Vector2.ZERO, 17.0 * big, Color(RetroUI.INK_BLACK, 0.25))
		_paper.draw_set_transform(Vector2.ZERO)
	var hop := Vector2(0, -absf(sin(_clock * 7.0 + item.id)) * 4.0) if item.kind == "kovala" or item.mine else Vector2.ZERO
	var turn: float = 0.12 * sin(_clock * 9.0 + item.id)
	if item.kind == "at" and item.age > item.warn and not item.mine:
		turn = _clock * 5.0
	_paper.draw_circle(spot + hop, 22.0 * big, Color(tint, 0.2 + 0.08 * sin(_clock * 8.0)))
	if item.hole >= 0:
		_draw_half(item, spot + hop, frame)
	elif not item.mine and item.kind == "dalga":
		for i in 3:
			_stamp("duzelt_esya", frame, spot + Vector2(0, (i - 1) * 40.0), 1.0, Color.WHITE, 0.0, item.way < 0.0)
	elif not item.mine and item.kind == "don" and item.age > item.warn:
		var ends: PackedVector2Array = Foe.arm(item)
		_paper.draw_line(ends[0], ends[1], RetroUI.INK_BLACK, 11.0)
		_paper.draw_line(ends[0], ends[1], GRIP, 7.0)
		for end in ends:
			_stamp("duzelt_esya", frame, end, 0.9, Color.WHITE, item.turn)
		_stamp("duzelt_esya", frame, spot, 0.9)
	else:
		_stamp("duzelt_esya", frame, spot + hop, big * (1.12 if item.mine else 1.0), Color.WHITE if k.cold <= 0.0 or item.mine else Color("9fd8ff"), turn, not item.mine and k.me.x < item.at.x)
	if item.act == "uc":
		return
	_draw_letters(item)
	if item.mine:
		var part: float = clampf(1.0 - item.age / Foe.HOLD, 0.0, 1.0)
		if item.pen > 0.0:
			var pen_part: float = clampf(item.pen / 0.95, 0.0, 1.0)
			_paper.draw_arc(spot, 25.0 * big, -PI * 0.5, -PI * 0.5 + TAU * pen_part, 26, GRIP, 3.0)
			_draw_pen(item)
		else:
			_paper.draw_arc(spot, 25.0 * big, -PI * 0.5, -PI * 0.5 + TAU * part, 26, MINE, 3.0)
		if item.chain > 0:
			_words(_paper, spot - Vector2(0, 28.0 * big), "x%d" % (item.chain + 1), 12 + item.chain * 2, RetroUI.ACCENT_AMBER)
	elif item.rally > 0:
		_words(_paper, spot - Vector2(0, 27.0 * big), "DÜELLO %d/%d" % [item.rally, Foe.RALLY], 9, GRIP)


func _draw_letters(item: Dictionary) -> void:
	var text: String = item.word
	var open := {}
	for row: Dictionary in item.opts:
		open[row.i] = true
	for i in text.length():
		var area: Rect2 = Foe.tile(item, i)
		area.size.x -= 1.5
		var hole: bool = item.hole == i
		var lit: bool = open.has(i)
		if lit:
			area.position.y -= 1.5 + 1.5 * sin(_clock * 8.0 + i)
		if hole:
			_paper.draw_rect(area, Color(RetroUI.INK_BLACK, 0.85))
			_paper.draw_rect(area, RetroUI.ACCENT_AMBER, false, 1.5)
			_words(_paper, area.get_center() + Vector2(0, 4), "?", 11, RetroUI.ACCENT_AMBER, true, 0)
			continue
		_cap(area, text[i], RetroUI.ACCENT_AMBER if lit else (Color("bff0d0") if item.mine else Color("f4dcd4")), int(11 * item.big))


# Yarım kelimenin yarım canavarı: sol yarısı burada, sağı titreyen parazit.
func _draw_half(item: Dictionary, spot: Vector2, frame: int) -> void:
	var page := W3Art.texture("duzelt_esya")
	if page == null:
		return
	var from := W3Art.cell("duzelt_esya", frame)
	var half := Vector2(from.size.x * 0.5, from.size.y)
	_paper.draw_set_transform(spot, 0.1 * sin(_clock * 13.0 + item.id), Vector2.ONE * W3Art.PX * 1.15)
	_paper.draw_texture_rect_region(page, Rect2(-from.size * 0.5, half), Rect2(from.position, half))
	for i in 8:
		var off := randf_range(-5.0, 9.0)
		_paper.draw_texture_rect_region(page, Rect2(Vector2(off, -from.size.y * 0.5 + i * 10.0), Vector2(half.x, 10)), Rect2(from.position + Vector2(half.x, i * 10.0), Vector2(half.x, 10)), Color("ff6fae", 0.45))
	_paper.draw_set_transform(Vector2.ZERO)


# Editörün kalemi kelimeye uzanıyor: yetişmeden bir harf daha değiştir ya da bekle, yine düzelt.
func _draw_pen(item: Dictionary) -> void:
	var come: float = clampf(1.0 - item.pen / 0.95, 0.0, 1.0)
	var from: Vector2 = k.at + Vector2(k.face * 44.0, 0)
	var tip := from.lerp(item.at, come)
	var way: Vector2 = (item.at - from).normalized()
	_dash(W3Cizgi.even(PackedVector2Array([from, item.at]), 24), Color(GRIP, 0.8), 2.0)
	_paper.draw_line(tip - way * 40.0, tip - way * 8.0, RetroUI.INK_BLACK, 12.0)
	_paper.draw_line(tip - way * 38.0, tip - way * 9.0, GRIP, 8.0)
	_paper.draw_line(tip - way * 9.0, tip, RetroUI.STICKER, 5.0)


# Farenin altındaki kelime ne olacak, ne yapacak.
func _draw_choice() -> void:
	var item: Dictionary = k.hover.item
	var area: Rect2 = Foe.tile(item, k.hover.i)
	var to: String = k.hover.to
	var help: Dictionary = Dict.HELP[Dict.WORDS[to].good]
	_paper.draw_rect(area.grow(3.0), Color.WHITE, false, 2.0)
	var spot: Vector2 = item.at - Vector2(0, item.z + 44.0 * item.big)
	var text := "%s: %s" % [to, help.name]
	var wide := maxf(70.0, BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 38.0)
	var box := Rect2(clampf(spot.x - wide * 0.5, 10.0, 630.0 - wide), clampf(spot.y - 14.0, 30.0, 300.0), wide, 22)
	_paper.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	_paper.draw_rect(box, RetroUI.HEADER_DARK)
	_paper.draw_rect(Rect2(box.position, Vector2(3, box.size.y)), help.tint)
	_stamp("duzelt_esya", Dict.frame(to), box.position + Vector2(17, 11), 0.6)
	var gain: float = k.gain_of(to)
	_words(_paper, box.position + Vector2(31, 15), text, 10, (help.tint as Color).lightened(0.3) if gain >= 1.0 else RetroUI.TEXT_DIM, false, 0)
	for old in k.made:
		var row := Dict.pair(old.word, to)
		if not row.is_empty():
			_words(_paper, box.get_center() + Vector2(0, -16), "DEYİM: " + str(row.name), 11, RetroUI.ACCENT_AMBER)


func _draw_pointer() -> void:
	var tip: Vector2 = k.pad.aim
	_paper.draw_arc(tip, 13.0, 0, TAU, 24, RetroUI.INK_BLACK, 4.0)
	_paper.draw_arc(tip, 13.0, -PI * 0.5, -PI * 0.5 + TAU * maxf(0.02, k.focus / Foe.FOCUS), 24, RetroUI.SHIELD_BLUE if k.focus > 0.5 else GRIP, 2.2)
	if not k.calm():
		var slot: int = k.hover.slot if not k.hover.is_empty() else k.chosen
		_cap(Rect2(tip + Vector2(12, 8), Vector2(15, 17)), k.pocket[slot], RetroUI.ACCENT_AMBER, 11)
	_paper.draw_circle(tip, 2.0, Color.WHITE)


# ---------------------------------------------------------------- sözlük ve Disket

func _book_frame() -> int:
	var form: int = k.page * 5
	if k.move in [Foe.Move.DAZE, Foe.Move.TURN, Foe.Move.DYING]:
		return form + 4
	if k.move == Foe.Move.CAST and k.clock2 < 0.9:
		return form + 3
	if not k.speech.is_empty() and k.speech.age * 34.0 < str(k.speech.text).length():
		return form + 2 if int(_clock * 9.0) % 2 == 0 else form
	return form + int(_clock * 2.5) % 2


func _draw_book() -> void:
	var spot: Vector2 = k.at + Vector2(0, 4.0 * sin(_clock * 3.0))
	var size := [1.0, 1.18, 1.22][k.page] as float
	if k.move == Foe.Move.DYING:
		_draw_dying(spot, size)
		return
	if k.move == Foe.Move.TURN or k.move == Foe.Move.OPEN and k.page > 0:
		spot += Vector2(randf_range(-2, 2), randf_range(-2, 2))
	_paper.draw_set_transform(k.at + Vector2(0, 62.0 * size), 0.0, Vector2(1.0, 0.25))
	_paper.draw_circle(Vector2.ZERO, 42.0 * size, Color(RetroUI.INK_BLACK, 0.25))
	_paper.draw_set_transform(Vector2.ZERO)
	var turn := 0.05 * sin(_clock * 2.2)
	if k.page == 2:
		for i in 2:
			_stamp("duzelt_boss", _book_frame(), spot + Vector2(randf_range(3.0, 8.0) * (1.0 if i == 0 else -1.0), randf_range(-2, 2)), size, Color([Color("6fffe8"), Color("ff4f6a")][i], 0.4), turn, k.face < 0.0)
	_stamp("duzelt_boss", _book_frame(), spot, size, Color(2.2, 2.2, 2.2) if k.glint > 0.0 else Color.WHITE, turn, k.face < 0.0)
	if k.move == Foe.Move.DAZE:
		for i in 4:
			_words(_paper, spot + Vector2(cos(_clock * 5.0 + i * PI * 0.5) * 40.0, -54.0 + sin(_clock * 5.0 + i * PI * 0.5) * 8.0), "ABCÇ"[i], 13, RetroUI.ACCENT_AMBER)
		_words(_paper, spot + Vector2(0, -72), "SERSEM: x1,8", 11, RetroUI.ACCENT_AMBER)
	if k.move == Foe.Move.TURN:
		var first: int = 4 - k.plate.length()
		for i in k.plate.length():
			var area: Rect2 = k.plate_tile(first + i)
			var lit: bool = k.page == 1 or i == 0
			if lit:
				area.position.y += 2.0 * sin(_clock * 9.0 + i)
			_cap(area, k.plate[i], RetroUI.ACCENT_AMBER if lit else Color("d8d0c0"), 24)


# Kendi silgisiyle silinir, harfleri dökülür.
func _draw_dying(spot: Vector2, size: float) -> void:
	var page := W3Art.texture("duzelt_boss")
	var gone := clampf((k.clock2 - 0.3) / 1.9, 0.0, 1.0)
	if page == null:
		return
	var from := W3Art.cell("duzelt_boss", 14)
	var left := Vector2(from.size.x * (1.0 - gone), from.size.y)
	_paper.draw_set_transform(spot + Vector2(randf_range(-2, 2), 0), 0.0, Vector2.ONE * W3Art.PX * size)
	_paper.draw_texture_rect_region(page, Rect2(-from.size * 0.5, left), Rect2(from.position, left))
	_paper.draw_set_transform(Vector2.ZERO)
	for i in 26:
		var born := i / 26.0
		if gone < born:
			continue
		var age: float = k.clock2 - 0.3 - born * 1.9
		_words(_paper, spot + Vector2(50.0 - born * 100.0 + sin(i * 3.0) * 30.0 * age, -30.0 + fmod(i * 37.0, 70.0) + 130.0 * age * age), RAIN[i % RAIN.length()], 13, Color(MOOD[2], clampf(2.0 - age, 0.0, 1.0)))
	if gone < 1.0:
		_stamp("silgi_blok", 0, spot + Vector2(50.0 * size - 100.0 * size * gone, 26.0 * sin(_clock * 26.0)), 1.5, Color.WHITE, 0.2 * sin(_clock * 20.0))


func _draw_me() -> void:
	if k.lost != -1.0:
		return
	var me: Vector2 = k.me
	for i in k.pals.size():
		var pal: Dictionary = k.pals[i]
		_stamp("duzelt_esya", Dict.frame(pal.word), k.pal_at(i), 0.62, Color(1, 1, 1, 1.0 if pal.left > 1.5 or fmod(_clock, 0.2) < 0.1 else 0.35), 0.0, k.at.x < me.x)
	_paper.draw_set_transform(me + Vector2(0, 13), 0.0, Vector2(1.0, 0.3))
	_paper.draw_circle(Vector2.ZERO, 12.0, Color(RetroUI.INK_BLACK, 0.3))
	_paper.draw_set_transform(Vector2.ZERO)
	var tint := Color(1, 1, 1, 0.45) if k.safe > 0.0 and fmod(_clock, 0.16) < 0.08 else Color.WHITE
	# Son cümle: yanlış durdukça Disket silinir.
	if k.move == Foe.Move.LAST and k.solved < 0.0:
		tint.a = clampf(1.0 - k.clock2 / 14.0, 0.25, 1.0)
	var marble: bool = not k.misket.is_empty()
	var frame := 4 + int(_clock * 13.0) % 6 if k.walking and not marble else int(_clock * 2.5) % 2
	if marble:
		_paper.draw_circle(me + Vector2(0, -4), 18.0, RetroUI.INK_BLACK)
		_paper.draw_circle(me + Vector2(0, -4), 16.0, Color("3fc4d8"))
	_paper.draw_set_transform(me + Vector2(0, -6), me.x * 0.06 if marble else 0.0, Vector2(-1.0 if k.look.x < 0.0 else 1.0, 1.0) * W3Art.PX * (0.5 if marble else 0.74))
	k.draw_disket_on(_paper, frame, tint)
	_paper.draw_set_transform(Vector2.ZERO)
	if marble:
		_paper.draw_circle(me + Vector2(0, -4), 16.0, Color("a8f4ff", 0.3))
		_paper.draw_arc(me + Vector2(0, -4), 12.0, 3.5, 4.7, 8, Color.WHITE, 3.0)
		for i in 6:
			_cap(Rect2(me + Vector2((i - 3) * 13.0, -42.0 + (2.0 * sin(_clock * 9.0) if i == 0 else 0.0)), Vector2(12, 14)), "MİSKET"[i], RetroUI.ACCENT_AMBER if i == 0 else Color("d8f6ff"), 9)
	if not k.shield.is_empty():
		var weak: bool = k.shield.left < 1.5 and fmod(_clock, 0.2) < 0.1
		_paper.draw_circle(me, 25.0, Color(MINE, 0.14))
		_paper.draw_arc(me, 25.0, 0, TAU, 30, Color(MINE, 0.4 if weak else 1.0), 2.5)
		_stamp("duzelt_esya", Dict.frame(k.shield.word), me + Vector2.from_angle(_clock * 2.4) * 25.0, 0.6)


# SİSTEM DİSKETİ SİLER.
func _draw_sentence() -> void:
	var come := clampf((k.clock2 - 0.4) * 2.0, 0.0, 1.0) if k.move == Foe.Move.LAST else 1.0
	var solved: bool = k.solved >= 0.0
	for i in 3:
		var area: Rect2 = k.card(i)
		area.position.y -= 190.0 * (1.0 - come) * (1.0 - come)
		var near: bool = not solved and k.move == Foe.Move.LAST and i < 2 and area.has_point(k.pad.aim)
		if k.picked == i:
			area.position.y -= 10.0
		var tint := MINE.lightened(0.45) if solved else (Color("ffd6d0") if i < 2 else Color("d8d0c0"))
		if near or not solved and i < 2 and k.clock2 > 9.0 and fmod(_clock, 0.6) < 0.3:
			tint = RetroUI.ACCENT_AMBER
		_paper.draw_rect(area.grow(2.5), RetroUI.INK_BLACK)
		_paper.draw_rect(area, tint)
		_paper.draw_rect(Rect2(area.position + Vector2(0, area.size.y - 6), Vector2(area.size.x, 6)), tint.darkened(0.3))
		_words(_paper, area.get_center() + Vector2(0, 8), k.cumle[i], 27, RetroUI.INK_BLACK, true, 0)
	if k.move == Foe.Move.DYING and k.clock2 > 2.0:
		_words(_paper, Vector2(320, 292), "BUNU DEMEK İSTEMİŞTİM.", 16, RetroUI.ACCENT_AMBER)


## Odadaki kürsü: önce sözlüğün kendisi, yenilince çerçevede son cümle.
static func draw_desk(on: CanvasItem, foot: Vector2, won: bool, clock: float) -> void:
	on.draw_colored_polygon(PackedVector2Array([foot + Vector2(-9, -34), foot + Vector2(9, -34), foot + Vector2(18, 0), foot + Vector2(-18, 0)]), RetroUI.INK_BLACK)
	on.draw_colored_polygon(PackedVector2Array([foot + Vector2(-6, -33), foot + Vector2(6, -33), foot + Vector2(14, -3), foot + Vector2(-14, -3)]), RetroUI.WOOD)
	on.draw_rect(Rect2(foot + Vector2(-28, -40), Vector2(56, 8)), RetroUI.INK_BLACK)
	on.draw_rect(Rect2(foot + Vector2(-26, -38), Vector2(52, 4)), RetroUI.WOOD)
	if not won:
		W3Art.stamp(on, "duzelt_boss", [0, 1, 0, 2][int(clock * 3.0) % 4], foot + Vector2(0, -68.0 + 2.0 * sin(clock * 2.0)), W3Art.PX * 0.66)
		return
	var area := Rect2(foot + Vector2(-46, -80), Vector2(92, 34))
	on.draw_rect(area.grow(4.0), RetroUI.INK_BLACK)
	on.draw_rect(area.grow(3.0), Color("ffb13c"))
	on.draw_rect(area, RetroUI.STICKER)
	var row := 0
	for text: String in ["DİSKET", "SİSTEMİ SİLER"]:
		var wide := BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		on.draw_string(BOLD, (area.get_center() + Vector2(-wide * 0.5, -3 + row * 13)).round(), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, RetroUI.PEN_BLUE)
		row += 1


# ---------------------------------------------------------------- şeritler

func _draw_hud() -> void:
	_draw_bar()
	_draw_pocket()
	_draw_hearts()
	if not k.search.is_empty():
		var sbox := Rect2(236, 26, 168, 22)
		var spart := clampf(float(k.search.left) / float(k.search.max_left), 0.0, 1.0)
		_hud.draw_rect(sbox.grow(1.5), RetroUI.INK_BLACK)
		_hud.draw_rect(sbox, RetroUI.HEADER_DARK)
		_hud.draw_rect(Rect2(sbox.position.x, sbox.end.y - 3, sbox.size.x * spart, 3), RetroUI.ACCENT_GREEN if spart > 0.35 else RetroUI.ACCENT_AMBER)
		_words(_hud, sbox.get_center() + Vector2(0, 3), "CTRL+F  ARA: [ _ %s _ ]" % str(k.search.letter), 10, RetroUI.ACCENT_AMBER, true, 0)
	if k.move == Foe.Move.CAST and k.casting != "" and k.clock2 < 1.7:
		var row: Dictionary = Foe.ATTACKS[k.casting]
		_words(_hud, Vector2(320, 46 if k.search.is_empty() else 66), row.name, 14, Color(row.tint, clampf((1.7 - k.clock2) * 3.0, 0.0, 1.0)))
	var order: String = k.banner()
	if order != "":
		var wide := BOLD.get_string_size(order, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 26.0
		_hud.draw_rect(Rect2(320 - wide * 0.5, 284, wide, 22), Color(RetroUI.INK_BLACK, 0.92))
		_hud.draw_rect(Rect2(320 - wide * 0.5, 284, 3, 22), RetroUI.ACCENT_AMBER)
		_words(_hud, Vector2(320, 299), order, 12, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, 0.3 + 0.3 * sin(_clock * 6.0)), true, 0)
	if not k.label.is_empty():
		_words(_hud, Vector2(320, 325), k.label.text, 13, Color((k.label.tint as Color).lightened(0.3), clampf(k.label.left * 4.0, 0.0, 1.0)))
	_draw_speech()
	if _hurt > 0.0:
		for i in 4:
			_hud.draw_rect(Rect2(0, 22, 640, 338).grow(-i * 5.0), Color(RetroUI.ACCENT_RED, _hurt * (1.6 - i * 0.35)), false, 5.0)
	if k.lost != -1.0:
		_hud.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, 0.82 * clampf(k.lost * 2.0 if k.lost >= 0.0 else 1.0, 0.0, 1.0)))
		_words(_hud, Vector2(320, 172), Foe.LOST_WORDS, 24, RetroUI.ACCENT_RED)
		_words(_hud, Vector2(320, 198), "Bu formdan devam edeceksin: %s" % Foe.FORMS[k.page], 11, RetroUI.TEXT_LIGHT)


func _draw_bar() -> void:
	_hud.draw_rect(Rect2(0, 0, 640, 22), RetroUI.INK_BLACK)
	_words(_hud, Vector2(8, 15), Foe.NAME, 11, RetroUI.TEXT_LIGHT, false, 0)
	var bar := Rect2(158, 5, 318, 11)
	_hud.draw_rect(bar.grow(1.5), RetroUI.CHIP)
	_hud.draw_rect(bar, RetroUI.HEADER_DARK)
	_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * _hp_seen, 11)), RetroUI.TEXT_LIGHT)
	_hud.draw_rect(Rect2(bar.position, Vector2(bar.size.x * k.hp / k.max_hp, 11)), MOOD[k.page])
	var edge := 1.0
	for i in 2:
		edge -= Foe.SHARES[i]
		_hud.draw_rect(Rect2(bar.position.x + bar.size.x * edge - 1.0, 3, 2, 15), RetroUI.INK_BLACK)
	_words(_hud, Vector2(484, 15), "%s %d/3" % [Foe.FORMS[k.page], k.page + 1], 9, RetroUI.ACCENT_AMBER, false, 0)
	_words(_hud, Vector2(596, 15), "[%s] ÇIK" % W3Lines.key_name("w3_out"), 8, RetroUI.TEXT_DIM, false, 0)


# Cep, deyim ipucu ve bulduğun kelimeler.
func _draw_pocket() -> void:
	_hud.draw_rect(Rect2(0, 336, 640, 24), RetroUI.INK_BLACK)
	_words(_hud, Vector2(196, 352), "CEBİN", 9, RetroUI.TEXT_DIM, false, 0)
	var used: int = k.hover.slot if not k.hover.is_empty() else k.chosen
	var useful := {}
	for item: Dictionary in k.words:
		for row: Dictionary in item.opts:
			useful[row.slot] = true
	for i in k.pocket.size():
		var area := Rect2(238 + i * 34.0, 339, 22, 19)
		_words(_hud, area.position + Vector2(-8, 13), str(i + 1), 7, RetroUI.TEXT_DIM, false, 0)
		if i == used:
			_hud.draw_rect(area.grow(2.5), Color.WHITE)
		elif useful.has(i):
			_hud.draw_rect(area.grow(2.0), Color(RetroUI.ACCENT_GREEN, 0.55 + 0.35 * sin(_clock * 8.0 + i)), false, 1.5)
		_cap(area, k.pocket[i], RetroUI.ACCENT_AMBER if i == used else (Color("e8f4cc") if useful.has(i) else Color("d8c8a8")), 13, _hud)
	var note := "SAĞ TIK: SONRAKİ HARF"
	var tint := RetroUI.TEXT_DIM
	if k.yeast:
		note = "MAYA TUTTU: SONRAKİ x2"
		tint = Color("ff9ad0")
	elif not k.made.is_empty():
		for row in Dict.PAIRS:
			var last: String = k.made[-1].word
			if last in [row.a, row.b]:
				note = "%s + %s = DEYİM" % [last, row.b if last == row.a else row.a]
				tint = RetroUI.ACCENT_AMBER
				break
	_words(_hud, Vector2(376, 352), note, 9, tint, false, 0)
	_words(_hud, Vector2(536, 352), "SÖZLÜĞÜN %d/%d" % [k.game.progress.sozcuk.size(), Dict.WORDS.size()], 9, RetroUI.ACCENT_GREEN, false, 0)
