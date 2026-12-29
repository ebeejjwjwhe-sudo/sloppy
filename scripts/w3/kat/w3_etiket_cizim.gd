extends RefCounted
## ETİKET SÖKME'nin görünüşü. Kural w3_kat_etiket.gd'de ("k"), rulo rafı w3_etiket_rulo.gd'de; burada yalnız çizilir.

const Rulo := preload("res://scripts/w3/kat/w3_etiket_rulo.gd")
const PAGES: Array[String] = ["etiket_s", "etiket_m", "etiket_l", "etiket_dev"]
const FRAMES: Array[int] = [12, 12, 12, 3]
const WALL := Color("3b3560")
const TABLE := Color("8a5a3c")

var k: Node2D
var _tex: Dictionary = {}


func _page(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = W3Art.texture(name)
	return _tex[name]


func draw() -> void:
	var move: Vector2 = k.shift()
	k.draw_set_transform(move)
	_room()
	var slide := Vector2(float(k.thing.x), 0)
	if k._giggle > 0.0:
		slide += Vector2(sin(k.clock * 46.0) * 4.0, cos(k.clock * 39.0) * 2.0)
	if k.thing.wobble > 0.0:
		slide += Vector2(sin(k.clock * 50.0) * 5.0, 0)
	if not k.gone.is_empty():
		_thing(Vector2(float(k.gone.x), 0) + move, k.gone)
	if k.duvar.busy():
		slide = Vector2.ZERO
		k.duvar.draw_crowd()
	else:
		_thing(slide + move, k.thing)
	k.draw_set_transform(slide + move)
	for label: Dictionary in k.labels:
		if not k.peel.is_empty() and is_same(k.peel.of, label):
			_peeled(label)
		else:
			_label(label)
	k.draw_set_transform(move)
	if k.duvar.busy():
		k.duvar.draw_sheet()
		_table()
	_marks()
	for cat: Dictionary in k.cats:
		var hop := absf(sin(k.clock * 12.0)) * 4.0
		k.stamp("etiket_ozel", 4, cat.at - Vector2(0, hop), 1.9, Color.WHITE, sin(k.clock * 10.0) * 0.12, cat.vel.x < 0.0)
	for foe: Dictionary in k.foes:
		k.stamp("cikti", int(k.clock * 8.0) % 4, foe.at, 2.0)
		k.stamp("etiket_tepki", 1, foe.at + Vector2(13, 4), 0.7)
	for act: Dictionary in k.rulo.acts:
		_act(act)
	for chip: Dictionary in k.chips:
		_sheet(chip.d, chip.g, chip.size, chip.at, chip.rot, 0.62, int(absf(float(chip.rot)) * 1.2) % 2 == 1, clampf(float(chip.left) * 2.0, 0.0, 1.0))
	if k._dark > 0.0:
		_night()
	_shelf()
	for item: Dictionary in k.flying:
		_ball(item.bits, item.at, 1.0 - 0.45 * clampf(float(item.t), 0.0, 1.0), k.clock * 9.0, int(item.n))
	if k.corner > 0.0:
		_desktop()
	if not k.wad.is_empty():
		_wad()
	elif k.peel.is_empty() and k.thing.state == "durur":
		_hover()
	_front()
	k.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- sahne

func _room() -> void:
	k.draw_rect(Rect2(-10, 0, 660, 370), WALL)
	k.duvar.draw_wall()
	if not k.duvar.busy():
		_table()


func _table() -> void:
	k.draw_rect(Rect2(-10, 292, 660, 80), TABLE.darkened(0.25))
	k.draw_rect(Rect2(-10, 292, 660, 5), TABLE.lightened(0.2))
	for i in 6:
		k.draw_rect(Rect2(-10, 306 + i * 11, 660, 1), TABLE.darkened(0.4))
	# Sökülen kâğıtlar masada birikir.
	var pile := mini(60, int(k.floor_count / 2))
	for i in pile:
		var x := fmod(i * 97.3, 440.0) + 16.0
		var y := 356.0 - fmod(i * 31.7, 12.0)
		var tint: Color = Rulo.GLUES[Rulo.ORDER[i % 4]].tint
		k.draw_set_transform(Vector2(x, y) + k.shift(), fmod(i * 1.7, 1.2) - 0.6)
		k.draw_rect(Rect2(-9, -6, 18, 12), RetroUI.INK_BLACK)
		k.draw_rect(Rect2(-8, -5, 16, 10), tint.lerp(Color.WHITE, 0.55) if i % 3 else tint.darkened(0.1))
	k.draw_set_transform(k.shift())


func _thing(at: Vector2, thing: Dictionary) -> void:
	var page := _page("etiket_esya")
	if page == null:
		return
	var cell := W3Art.cell("etiket_esya", int(thing.n))
	var bounce := 1.0
	if thing.get("state", "") == "gider" and float(thing.t) < 0.5:
		bounce = 1.0 + sin(float(thing.t) * 12.0) * 0.05
	var center: Vector2 = k.HOME + at
	k.draw_set_transform(center + Vector2(0, 112), 0.0, Vector2(1.0, 0.16))
	k.draw_circle(Vector2.ZERO, 150.0, Color(0, 0, 0, 0.35))
	k.draw_set_transform(center, 0.0, Vector2.ONE * W3Art.PX * bounce)
	k.draw_texture_rect_region(page, Rect2(-cell.size * 0.5, cell.size), cell)
	if bool(thing.get("signed", false)) and thing.get("state", "gider") == "gider":
		for line: Array in k.game.progress.imza:
			var path := PackedVector2Array()
			for i in line.size() / 2:
				path.append(Vector2(float(line[i * 2]) * 150.0, float(line[i * 2 + 1]) * 110.0))
			if path.size() > 1:
				k.draw_polyline(path, RetroUI.INK_BLACK, 13.0)
				k.draw_polyline(path, RetroUI.ACCENT_AMBER, 7.0)
	# Tertemiz parlaması.
	if float(thing.get("shine", 0.0)) > 0.0:
		var x := lerpf(260.0, -300.0, float(thing.shine) / 0.7)
		k.draw_colored_polygon(PackedVector2Array([Vector2(x, -170), Vector2(x + 46, -170), Vector2(x - 34, 170), Vector2(x - 80, 170)]), Color(1, 1, 1, 0.4))
		k.draw_set_transform(k.shift())
		k.text(Vector2(k.HOME.x, 74), k.ESYA_NAME[int(k.thing.n)], 18, RetroUI.ACCENT_AMBER)
	k.draw_set_transform(k.shift())


func _poly(poly: PackedVector2Array, uv: PackedVector2Array, size: int, design: int, tint := Color.WHITE) -> void:
	if poly.size() < 3 or k._area(poly) < 3.0:
		return
	var count := FRAMES[size]
	var at := PackedVector2Array()
	for point in uv:
		at.append(Vector2((design % count + clampf(point.x, 0.004, 0.996)) / count, clampf(point.y, 0.01, 0.99)))
	k.draw_polygon(poly, PackedColorArray([tint]), at, _page(PAGES[size]))


func _moved(poly: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for point in poly:
		out.append(point + by)
	return out


func _loop(poly: PackedVector2Array, tint: Color, wide: float) -> void:
	if poly.size() < 3:
		return
	var ring := poly.duplicate()
	ring.append(poly[0])
	k.draw_polyline(ring, tint, wide)


func _label(label: Dictionary) -> void:
	var poly: PackedVector2Array = label.poly
	var lift := Vector2.ZERO
	if bool(label.air):
		lift = Vector2(0, -8)
	elif float(label.walk) > 0.0:
		lift = Vector2(0, -5 - absf(sin(k.clock * 14.0)) * 3.0)
	if label.has("no") and float(label.no) > 0.0:
		lift.x += sin(k.clock * 70.0) * 1.5
	if k._area(poly) > 3.0:
		k.draw_colored_polygon(_moved(poly, Vector2(2.0, 2.5) - lift * 0.4), Color(0.07, 0.04, 0.12, 0.45))
	var glue: Color = Rulo.GLUES[label.g].tint
	if float(label.walk) > 0.0:
		for side: float in [-1.0, 1.0]:
			var foot: Vector2 = label.at + Vector2(side * 9.0 + sin(k.clock * 16.0 + side) * 4.0, k.HALF[int(label.size)].y + 5.0)
			k.draw_line(label.at + Vector2(side * 8.0, 8.0), foot, RetroUI.INK_BLACK, 4.0)
			k.draw_line(foot, foot + Vector2(5.0 * signf(label.vel.x), 0), RetroUI.INK_BLACK, 4.0)
	var body := _moved(poly, lift) if lift != Vector2.ZERO else poly
	var tint := Color.WHITE
	if float(label.pop) > 0.0:
		tint = Color.WHITE.lerp(Color(1.7, 1.7, 1.7), float(label.pop))
	_poly(body, label.uv, int(label.size), int(label.d), tint)
	_loop(body, glue.darkened(0.45), 3.4)
	_loop(body, glue, 2.0)
	# Gevşek etiketin köşesi kalkık durur, hangi köşeden tutulacağını da söyler.
	if float(label.loose) > 0.0 and body.size() >= 3:
		var a := body[0]
		var flap := 7.0 + sin(k.clock * 9.0 + float(label.z)) * 2.0
		var b := a.move_toward(body[1], flap)
		var c := a.move_toward(body[body.size() - 1], flap)
		k.draw_colored_polygon(PackedVector2Array([a, b, c]), RetroUI.INK_BLACK)
		k.draw_colored_polygon(PackedVector2Array([b, c, b + c - a]), glue.lightened(0.45))
	if label.has("no") and float(label.no) > 0.0:
		k.draw_rect(Rect2(label.at - Vector2(47, 10), Vector2(94, 14)), RetroUI.INK_BLACK)
		k.text(label.at, "YUMAK %d OLSUN" % k.NEED[int(label.size)], 10, RetroUI.ACCENT_AMBER)
	match str(label.tag):
		"indirim":
			if float(label.left) > 0.0:
				k.stamp("etiket_ozel", 0, label.at + lift + k.shift(), 1.5 + 0.12 * sin(k.clock * 8.0), Color.WHITE, sin(k.clock * 3.0) * 0.15)
				k.draw_set_transform(Vector2(float(k.thing.x), 0) + k.shift())
				k.text(label.at + Vector2(0, 26), "%.0f" % ceilf(float(label.left)), 10, Color("ff6a5a"))
		"garanti", "gumus":
			k.stamp("etiket_ozel", 1 if label.tag == "garanti" else 2, label.at + lift + k.shift(), 1.7)
			k.draw_set_transform(Vector2(float(k.thing.x), 0) + k.shift())


## Köşesinden kalkan etiket: düz kalan kısmı, altına düşen gölge ve ters dönen yapışkan yüz.
func _peeled(label: Dictionary) -> void:
	var peel: Dictionary = k.peel
	var now: Dictionary = k.fold(label.poly, label.uv, peel.corner, Vector2(peel.corner) + Vector2(peel.pull))
	var glue: Color = Rulo.GLUES[label.g].tint
	_poly(now.flat, now.flat_uv, int(label.size), int(label.d))
	_loop(now.flat, glue, 2.0)
	if now.curl.size() < 3 or k._area(now.curl) < 3.0:
		return
	k.draw_colored_polygon(_moved(now.curl, Vector2(4, 6)), Color(0.05, 0.02, 0.1, 0.35))
	k.draw_colored_polygon(now.curl, glue.lerp(Color("fff6e4"), 0.55))
	_loop(now.curl, RetroUI.INK_BLACK, 1.5)
	if now.line.size() == 2:
		k.draw_line(now.line[0], now.line[1], glue.darkened(0.25), 5.0)
		k.draw_line(now.line[0], now.line[1], Color.WHITE, 2.0)
		# Yapışkan iplikleri kopmadan önce uzar.
		for i in 5:
			var from: Vector2 = now.line[0].lerp(now.line[1], (i + 0.5) / 5.0)
			var out: Vector2 = -Vector2(peel.pull).normalized() * (5.0 + 5.0 * sin(k.clock * 11.0 + i * 2.0))
			k.draw_line(from, from + out, glue.lightened(0.2), 1.5)
	var tip: Vector2 = Vector2(peel.corner) + Vector2(peel.pull)
	var lag: float = peel.get("lag", 0.0)
	var tint := RetroUI.ACCENT_GREEN.lerp(RetroUI.ACCENT_AMBER, minf(1.0, lag * 2.0)).lerp(RetroUI.ACCENT_RED, clampf(lag * 2.0 - 1.0, 0.0, 1.0))
	if tip.distance_to(k.pad.aim) > 4.0:
		k.draw_line(tip, k.pad.aim, RetroUI.INK_BLACK, 4.0)
		k.draw_line(tip, k.pad.aim, tint, 2.0)
	k.draw_circle(tip, 4.5, RetroUI.INK_BLACK)
	k.draw_circle(tip, 3.0, tint)
	var spot: Vector2 = k.pad.aim + Vector2(-22, -26)
	k.gauge(Rect2(spot, Vector2(44, 5)), float(peel.share) / k.FREE_AT, tint)
	if lag > 0.75:
		k.text(spot + Vector2(22, -6), "YAVAŞ", 11, RetroUI.ACCENT_RED)


## Tek kâğıt (savrulan ya da yumaktaki).
func _sheet(design: int, glue: String, size: int, at: Vector2, turn: float, scale: float, back: bool, alpha := 1.0) -> void:
	var half: Vector2 = k.HALF[mini(size, 2)] * scale
	k.draw_set_transform(at + k.shift(), turn)
	k.draw_rect(Rect2(-half - Vector2.ONE, half * 2.0 + Vector2.ONE * 2.0), Color(RetroUI.INK_BLACK, alpha))
	if back:
		k.draw_rect(Rect2(-half, half * 2.0), Color((Rulo.GLUES[glue].tint as Color).lerp(Color("fff6e4"), 0.4), alpha))
	else:
		var cell := W3Art.cell(PAGES[mini(size, 2)], design % 12)
		k.draw_texture_rect_region(_page(PAGES[mini(size, 2)]), Rect2(-half, half * 2.0), cell, Color(1, 1, 1, alpha))
	k.draw_set_transform(k.shift())


func _ball(bits: Array, at: Vector2, scale: float, turn: float, n: int) -> void:
	var core := (6.0 + 3.0 * sqrt(float(n))) * scale
	k.draw_circle(at + Vector2(3, 5), core + 3.0, Color(0, 0, 0, 0.3))
	k.draw_circle(at, core + 1.5, RetroUI.INK_BLACK)
	k.draw_circle(at, core, Color("e8dcc4"))
	for i in bits.size():
		var bit: Dictionary = bits[i]
		var spot: Vector2 = at + (bit.off as Vector2).rotated(turn) * scale
		if float(bit.t) < 1.0:
			spot = (bit.from as Vector2).lerp(spot, float(bit.t))
		_sheet(bit.d, bit.g, bit.size, spot, float(bit.rot) + turn, (0.42 if int(bit.size) < 2 else 0.36) * scale, i % 3 == 0)


func _wad() -> void:
	var wad: Dictionary = k.wad
	var at: Vector2 = k.pad.aim
	if float(wad.shake) > 0.0:
		at += Vector2(sin(k.clock * 60.0) * 3.0, 0)
	var full: bool = float(wad.stick) <= 0.0 and not k.wild()
	var glue: Color = Rulo.GLUES[wad.last].tint if wad.last != "" else RetroUI.TEXT_LIGHT
	k.draw_arc(at, k.wad_reach(), 0.0, TAU, 28, Color(glue, 0.15 if full else 0.5), 1.5)
	if wad.has("wall"):
		k.duvar.draw_core(at, 20.0 + 3.0 * sqrt(float(wad.n)), k.clock * 0.8, int(wad.wall))
	_ball(wad.bits, at, 1.0 + 0.12 * float(wad.big), sin(k.clock * 2.0) * 0.2, int(wad.n))
	if wad.last != "" and not full:
		_next_react(at)
	# Kalan yapışkanlık: yumağın çevresindeki halka.
	var share := clampf(float(wad.stick) / maxf(1.0, float(wad.full)), 0.0, 1.0)
	var ring := 14.0 + 3.0 * sqrt(float(wad.n))
	k.draw_arc(at, ring, -PI * 0.5, TAU - PI * 0.5, 28, RetroUI.INK_BLACK, 5.0)
	if share > 0.0:
		k.draw_arc(at, ring, -PI * 0.5, -PI * 0.5 + TAU * share, 28, glue, 3.0)
	elif full:
		var blink := 0.5 + 0.5 * sin(k.clock * 18.0)
		var warn := RetroUI.ACCENT_RED.lerp(RetroUI.ACCENT_AMBER, blink)
		k.draw_arc(at, ring + 1.5 * blink, 0.0, TAU, 28, warn, 3.5)
		if k._stuck <= 0:
			k.text(at - Vector2(0, ring + 8.0), "BIRAK!", 10, warn)
	k.text(at + Vector2(0, 5), str(int(wad.n)), 13 + mini(9, int(wad.n) / 3), RetroUI.ACCENT_AMBER if full else Color.WHITE, true, 4)
	if k._stuck > 0:
		k.text(at - Vector2(0, 34), "ELİNE YAPIŞTI: TIKLA x%d" % k._stuck, 11, RetroUI.ACCENT_AMBER)


## Sıradaki etiket ne yapacak: en yakın başka renkli etiketin üstünde doğacak tepkimenin simgesi durur.
func _next_react(at: Vector2) -> void:
	var best := {}
	var least: float = k.wad_reach() + 46.0
	for label: Dictionary in k.labels:
		if label.g == k.wad.last or label.has("fly") or k._covered(label) or int(label.size) == 3:
			continue
		var gap: float = label.at.distance_to(at)
		if gap < least:
			least = gap
			best = label
	if best.is_empty():
		return
	var key := Rulo.pair(k.wad.last, best.g)
	var spot: Vector2 = best.at - Vector2(0, 16.0 + sin(k.clock * 8.0) * 2.0)
	k.draw_circle(spot, 11.0, RetroUI.INK_BLACK)
	k.draw_circle(spot, 9.5, Rulo.REACTS[key].tint)
	k.stamp("etiket_tepki", 4 + Rulo.REACTS.keys().find(key), spot + k.shift(), 0.6)
	k.draw_set_transform(k.shift())


func _hover() -> void:
	var at: Vector2 = k.pad.aim
	for i in range(k.labels.size() - 1, -1, -1):
		var label: Dictionary = k.labels[i]
		if Geometry2D.is_point_in_polygon(at, label.poly):
			var best: Vector2 = label.poly[0]
			for point: Vector2 in label.poly:
				if point.distance_to(at) < best.distance_to(at):
					best = point
			_loop(label.poly, Color.WHITE, 2.0)
			k.draw_circle(best, 6.0 + sin(k.clock * 9.0), RetroUI.INK_BLACK)
			k.draw_circle(best, 4.0 + sin(k.clock * 9.0), Color.WHITE)
			return


## Az kalınca kalan etiketler parlar: kimse kırıntı aramasın.
func _marks() -> void:
	if k.thing.state != "durur" or k.labels.size() > 3 or k.labels.is_empty() or not k.peel.is_empty():
		return
	for label: Dictionary in k.labels:
		var y: float = -k.HALF[int(label.size)].y - 12.0 - absf(sin(k.clock * 6.0)) * 5.0
		k.draw_colored_polygon(PackedVector2Array([label.at + Vector2(-7, y - 9), label.at + Vector2(7, y - 9), label.at + Vector2(0, y)]), RetroUI.ACCENT_AMBER)


func _night() -> void:
	var at: Vector2 = k.pad.aim
	var tint := Color(0.03, 0.02, 0.09, 0.93 * k._dark)
	var r := 74.0
	k.draw_rect(Rect2(-10, 22, 660, maxf(0.0, at.y - r - 22)), tint)
	k.draw_rect(Rect2(-10, at.y + r, 660, maxf(0.0, 370 - at.y - r)), tint)
	k.draw_rect(Rect2(-10, at.y - r, maxf(0.0, at.x - r + 10), r * 2.0), tint)
	k.draw_rect(Rect2(at.x + r, at.y - r, maxf(0.0, 650 - at.x - r), r * 2.0), tint)
	# Yuvarlak ışık: karenin köşeleri.
	for quarter in 4:
		var turn := quarter * PI * 0.5
		var dots := PackedVector2Array([at + Vector2(r, r).rotated(turn) * Vector2(1, 1)])
		for i in 9:
			dots.append(at + Vector2.from_angle(turn + PI * 0.5 * (1.0 - i / 8.0)) * r)
		k.draw_colored_polygon(dots, tint)
	for label: Dictionary in k.labels:
		if label.at.distance_to(at) > r:
			k.draw_circle(label.at, 2.0, Color(Rulo.GLUES[label.g].tint, k._dark))


# ---------------------------------------------------------------- raf

func _shelf() -> void:
	var rulo: RefCounted = k.rulo
	var ready_pair: Dictionary = rulo.plan()
	var shown: int = rulo.slots()
	k.text(Vector2(561, 117), "RULO RAFI", 10, RetroUI.TEXT_DIM)
	for i in shown:
		var area: Rect2 = rulo.slot_area(i)
		if i >= rulo.shelf.size():
			k.box(area, Color(RetroUI.HEADER_DARK, 0.75))
			k._small(area.get_center() + Vector2(0, 3), "buraya yumak at", RetroUI.TEXT_DIM)
			continue
		var roll: Dictionary = rulo.shelf[i]
		var tint: Color = Rulo.tint_of(roll.kind)
		var ready: bool = float(roll.load) >= 1.0
		k.box(area, RetroUI.HEADER_DARK.lerp(tint, 0.15 + 0.5 * float(roll.flash)))
		k.draw_rect(Rect2(area.position, Vector2(area.size.x * float(roll.load), area.size.y)), Color(tint, 0.3 if ready else 0.16))
		var spin: float = k.clock * 3.0 if ready and Rulo.ROLLS.has(roll.kind) and not bool(roll.evo) else 0.0
		k.stamp("etiket_rulo", Rulo.frame_of(roll), area.position + Vector2(21, 22) + k.shift(), 1.7 + (0.08 * sin(k.clock * 7.0) if ready else 0.0), Color.WHITE if ready else Color(0.6, 0.6, 0.7), spin * 0.0)
		k.draw_set_transform(k.shift())
		var words: String = Rulo.title_of(roll)
		k.text(area.position + Vector2(42, 14), words, 9 if words.length() < 14 else 8, tint.lightened(0.25), false)
		k.text(area.position + Vector2(42, 27), "%d  Sv.%d" % [i + 1, roll.lv], 9, RetroUI.TEXT_LIGHT, false)
		if ready:
			k.text(area.position + Vector2(118, 27), "HAZIR", 9, RetroUI.ACCENT_GREEN)
		if int(roll.lv) < Rulo.MOST:
			var from := float(Rulo.XP_AT[int(roll.lv) - 1])
			k.gauge(Rect2(area.position + Vector2(42, 34), Vector2(92, 4)), (float(roll.xp) - from) / (Rulo.XP_AT[int(roll.lv)] - from), tint)
		if Rulo.ROLLS.has(roll.kind) and not bool(roll.evo) and int(roll.lv) >= Rulo.EVOLVE:
			k._small(area.position + Vector2(88, 42), "evrim: " + str(W3Kats.row("etiket", Rulo.ROLLS[roll.kind].up).name), RetroUI.ACCENT_AMBER)
	if not ready_pair.is_empty() and fmod(k.clock, 0.7) < 0.5:
		var low: Rect2 = rulo.slot_area(shown - 1)
		var a: Rect2 = rulo.slot_area(ready_pair.a)
		var b: Rect2 = rulo.slot_area(ready_pair.b)
		k.draw_rect(a.grow(2.5), RetroUI.ACCENT_AMBER, false, 2.0)
		k.draw_rect(b.grow(2.5), RetroUI.ACCENT_AMBER, false, 2.0)
		k.text(Vector2(561, low.end.y + 14), "[%s] KAYNAŞTIR" % W3Lines.key_name("w3_fill"), 12, RetroUI.ACCENT_AMBER)
	elif not rulo.shelf.is_empty() and k._lifted < 80:
		k._small(Vector2(561, rulo.slot_area(shown - 1).end.y + 12), "SAĞ TIK: hazır ruloyu eşyaya sal", RetroUI.TEXT_LIGHT)


func _act(act: Dictionary) -> void:
	var body: Rect2 = k.body()
	var at: Vector2 = act.at
	var kind: String = act.kind
	if kind == "hayalet":
		if float(act.age) >= 0.0:
			k.draw_circle(at, act.big, Color(0.6, 0.85, 1.0, 0.35))
			k.stamp("disket_el", 0, at + k.shift(), 2.0, Color(0.6, 0.85, 1.0, 0.7))
		k.draw_set_transform(k.shift())
		return
	var tint: Color = Rulo.tint_of(kind)
	var age: float = act.age
	match kind:
		"sakiz":
			k.draw_circle(at + Vector2(3, 6), act.big, Color(0, 0, 0, 0.25))
			k.draw_circle(at, float(act.big) + 1.5, RetroUI.INK_BLACK)
			k.draw_circle(at, act.big, tint)
			k.draw_circle(at - Vector2.ONE * float(act.big) * 0.35, float(act.big) * 0.22, Color.WHITE)
			if bool(act.evo):
				k.stamp("etiket_rulo", 4, at + k.shift(), float(act.big) / 9.0)
		"bal":
			if bool(act.evo):
				k.stamp("etiket_rulo", 5, at + k.shift(), 2.6)
				k.draw_set_transform(k.shift())
				for bee: Dictionary in act.bits:
					var wing := sin(k.clock * 60.0) * 3.0
					k.draw_circle(bee.at, 6.0, RetroUI.INK_BLACK)
					k.draw_circle(bee.at, 4.8, Color("ffc83a"))
					k.draw_line(bee.at + Vector2(-1, -4), bee.at + Vector2(-1, 4), RetroUI.INK_BLACK, 2.0)
					k.draw_line(bee.at, bee.at + Vector2(-4, -7 + wing), Color(1, 1, 1, 0.8), 2.0)
					k.draw_line(bee.at, bee.at + Vector2(4, -7 - wing), Color(1, 1, 1, 0.8), 2.0)
			else:
				k.draw_circle(at, act.big, Color(tint, 0.16))
				for i in 3:
					k.draw_arc(at, float(act.big) * (1.0 - fmod(age * 1.2 + i / 3.0, 1.0)), 0.0, TAU, 30, Color(tint, 0.7), 2.0)
				k.draw_circle(at, float(act.big) * 0.4, Color(tint, 0.75))
				k.stamp("etiket_rulo", 1, at + k.shift(), 2.0, Color.WHITE, age * 5.0)
		"sumuk":
			if bool(act.evo):
				k.draw_rect(Rect2(body.position.x - 40.0, at.y + 40.0, maxf(0.0, at.x - body.position.x + 40.0), 10.0), Color(tint, 0.5))
				k.stamp("etiket_rulo", 6, at + k.shift(), 5.6 + 0.2 * sin(age * 12.0))
			else:
				for bit: Dictionary in act.bits:
					k.draw_line(Vector2(bit.at.x, body.position.y), Vector2(bit.at.x, maxf(body.position.y, bit.at.y)), Color(tint, 0.45), 5.0)
					k.draw_circle(bit.at, 9.0, RetroUI.INK_BLACK)
					k.draw_circle(bit.at, 7.5, tint)
		"cirt":
			if bool(act.evo):
				var open := (at.y - body.position.y) * 0.12
				k.draw_colored_polygon(PackedVector2Array([Vector2(at.x - open - 5.0, body.position.y - 6.0), Vector2(at.x + open + 5.0, body.position.y - 6.0), at + Vector2(0, 4)]), RetroUI.INK_BLACK)
				for i in int(maxf(0.0, at.y - body.position.y) / 9.0):
					var y := body.position.y + i * 9.0
					var gap := (at.y - y) * 0.12 + 3.0
					k.draw_rect(Rect2(at.x - gap - 6.0, y, 7, 4), Color("dfe8f4"))
					k.draw_rect(Rect2(at.x + gap - 1.0, y + 4.0, 7, 4), Color("dfe8f4"))
				k.stamp("etiket_rulo", 7, at + k.shift(), 2.6)
			else:
				k.draw_rect(Rect2(body.position.x - 20.0, at.y - float(act.big) * 0.6, at.x - body.position.x + 20.0, float(act.big) * 1.2), Color(tint, 0.3))
				k.stamp("etiket_rulo", 3, at + k.shift(), float(act.big) / 9.0, Color.WHITE, age * 22.0)
		"sakiz+bal":
			var spread := float(act.big) * minf(1.0, age * 3.0)
			k.draw_circle(at, spread + 2.0, Color(RetroUI.INK_BLACK, 0.8))
			k.draw_circle(at, spread, Color(tint, 0.85))
			k.draw_arc(at, spread * 0.8, 3.4, 5.0, 16, Color(1, 1, 1, 0.8), 4.0)
			if age > 0.55:
				k.text(at, "BİR... İKİ...", 15, Color.WHITE)
		"sakiz+sumuk":
			k.stamp("etiket_rulo", 9, at - Vector2(0, absf(sin(age * 11.0)) * 10.0) + k.shift(), float(act.big) / 9.0)
		"sakiz+cirt", "bal+sumuk":
			var hit := 1.0 - clampf(float(act.tick) / 0.32, 0.0, 1.0)
			k.draw_arc(at, float(act.big) * (0.4 + 0.6 * hit), 0.0, TAU, 28, Color(tint, 1.0 - hit), 4.0)
			if kind == "bal+sumuk":
				k.draw_line(Vector2(620, 60), at, RetroUI.INK_BLACK, 9.0)
				k.draw_line(Vector2(620, 60), at, tint, 6.0)
			k.stamp("etiket_rulo", 10 if kind == "sakiz+cirt" else 11, at + k.shift(), 3.6 - 1.4 * hit, Color.WHITE, 0.0 if kind == "sakiz+cirt" else -0.8)
		"bal+cirt":
			var tip := at + Vector2(sin(age * 2.2) * 26.0, minf(1.0, age * 3.0) * body.size.y * 0.5)
			for i in 9:
				var spot := at.lerp(tip, i / 8.0) + Vector2(sin(age * 4.0 + i) * 5.0, 0)
				k.draw_rect(Rect2(spot - Vector2(13, 6), Vector2(26, 13)), RetroUI.INK_BLACK)
				k.draw_rect(Rect2(spot - Vector2(12, 5), Vector2(24, 11)), tint if i % 2 else tint.darkened(0.15))
			k.draw_arc(tip, 36.0 + 8.0 * sin(age * 6.0), 0.0, TAU, 26, Color(tint, 0.6), 2.0)
		"sumuk+cirt":
			var half := float(act.big) * 0.62
			k.draw_rect(Rect2(at.x - half - 2.0, at.y, half * 2.0 + 4.0, 380.0 - at.y), RetroUI.INK_BLACK)
			k.draw_circle(at, half + 2.0, RetroUI.INK_BLACK)
			k.draw_circle(at, half, Color("ff7f9a"))
			k.draw_rect(Rect2(at.x - half, at.y, half * 2.0, 380.0 - at.y), Color("ff7f9a"))
			k.draw_line(at, Vector2(at.x, 370), Color("c84a6a"), 3.0)
			for i in 30:
				var spot := Vector2(at.x + (float(i % 5) - 2.0) * half * 0.36, at.y - 8.0 + (i / 5) * 15.0)
				k.draw_circle(spot, 2.0, Color("ffd0dc"))
		"deri":
			var up := clampf(age / 1.5, 0.0, 1.0)
			var x := lerpf(body.position.x, body.end.x, up)
			k.draw_rect(Rect2(x - 14.0, body.position.y - 14.0, 28.0, body.size.y + 28.0), Color("ffd9b0"))
			k.draw_rect(Rect2(x - 14.0, body.position.y - 14.0, 6.0, body.size.y + 28.0), Color.WHITE)
			k.stamp("etiket_rulo", 14, Vector2(x, body.get_center().y) + k.shift(), 4.0, Color.WHITE, sin(age * 14.0) * 0.2)
		"delik":
			for i in 5:
				k.draw_arc(at, float(act.big) * (0.5 + i * 0.28), age * (5.0 - i) + i, age * (5.0 - i) + i + 4.2, 28, Color(tint.darkened(i * 0.1), 0.9 - i * 0.14), 6.0)
			k.draw_circle(at, float(act.big) * 0.5, Color("0a0614"))
		"tirnak":
			k.draw_line(at, Vector2(body.position.x - 30.0 if int(age / 0.7) % 2 == 0 else body.end.x + 30.0, at.y), Color(1, 1, 1, 0.35), float(act.big) * 0.8)
			k.stamp("etiket_rulo", 16, at + k.shift(), float(act.big) / 7.0, Color.WHITE, PI * 0.5 if int(age / 0.7) % 2 == 0 else -PI * 0.5)
	k.draw_set_transform(k.shift())


# ---------------------------------------------------------------- coşku: masaüstünün köşesi

## Bütün ekran bir etikettir: sağ alt köşesi kalkar, altından başka bilgisayar bakar.
func _desktop() -> void:
	var from := Vector2(646, 366)
	var to := from.lerp(Vector2(-560, -330), k.corner)
	var screen := PackedVector2Array([Vector2(-6, 22), Vector2(646, 22), from, Vector2(-6, 366)])
	var now: Dictionary = k.fold(screen, PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]), from, to)
	if now.line.size() < 2:
		return
	# Açılan yer: köşe ile kıvrım çizgisi arasında kalan parça.
	var n := (to - from).normalized()
	var mid := (from + to) * 0.5
	var hole := PackedVector2Array()
	for i in screen.size():
		var a := (screen[i] - mid).dot(n)
		var b := (screen[(i + 1) % 4] - mid).dot(n)
		if a < 0.0:
			hole.append(screen[i])
		if (a < 0.0) != (b < 0.0):
			hole.append(screen[i].lerp(screen[(i + 1) % 4], a / (a - b)))
	if hole.size() < 3 or k._area(hole) < 20.0:
		return
	k.draw_colored_polygon(hole, Color("0d2b4a"))
	var eye: Vector2 = mid.lerp(from, 0.5)
	var size: float = 12.0 + 120.0 * k.corner
	for i in 7:
		var y := 40.0 + i * 48.0
		if (Vector2(620, y) - mid).dot(n) < -14.0:
			k.draw_rect(Rect2(604, y, 22, 17), Color("ffc83a"))
	var blink := 0.12 if fmod(k.clock, 2.4) < 0.12 else 1.0
	k.draw_set_transform(eye + k.shift(), 0.0, Vector2(1.0, 0.72 * blink))
	k.draw_circle(Vector2.ZERO, size + 3.0, RetroUI.INK_BLACK)
	k.draw_circle(Vector2.ZERO, size, Color("fff6e4"))
	var look := (Vector2(k.pad.aim) - eye).limit_length(size * 0.42)
	k.draw_circle(look, size * 0.5, Color("7a4fd8"))
	k.draw_circle(look, size * 0.26, RetroUI.INK_BLACK)
	k.draw_circle(look - Vector2.ONE * size * 0.16, size * 0.1, Color.WHITE)
	k.draw_set_transform(k.shift())
	if k._area(now.curl) > 20.0:
		k.draw_colored_polygon(_moved(now.curl, Vector2(-6, -4)), Color(0, 0, 0, 0.35))
		k.draw_colored_polygon(now.curl, Color("d8cdb4"))
		_loop(now.curl, RetroUI.INK_BLACK, 3.0)
	if now.line.size() == 2:
		k.draw_line(now.line[0], now.line[1], Color.WHITE, 4.0)
	if k.corner > 0.8:
		k.text(Vector2(320, 70), "YAN BİLGİSAYAR SANA BAKIYOR", 18, Color("ff8fd0"))


# ---------------------------------------------------------------- yazılar

func _front() -> void:
	k.duvar.draw_front()
	if not k._event.is_empty() and not k.wild():
		var tint := Color(str(k._event.tint))
		var wide := maxf(230.0, k.THIN.get_string_size(k._event.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 20.0)
		var area := Rect2(roundf(k.HOME.x - wide * 0.5), 26, wide, 27)
		k.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
		k.draw_rect(area, RetroUI.HEADER_DARK)
		k.draw_rect(Rect2(area.position + Vector2(0, 25), Vector2(area.size.x * clampf(k._event_left / float(k._event.time), 0.0, 1.0), 2)), tint)
		k.text(Vector2(k.HOME.x, 37), k._event.name, 10, tint)
		k._small(Vector2(k.HOME.x, 47), k._event.text, RetroUI.TEXT_LIGHT)
	if k.thing.state == "durur" and not k.wild():
		var left: int = k.labels.size()
		k.gauge(Rect2(150, 312, 200, 7), 1.0 - left / maxf(1.0, float(k.thing.total)), RetroUI.ACCENT_GREEN)
		k.text(Vector2(250, 332), "ALTINDA NE VAR?  %d ETİKET KALDI" % left if left > 3 else "SON %d ETİKET" % left, 10, RetroUI.TEXT_LIGHT if left > 3 else RetroUI.ACCENT_AMBER)
	var words := _lesson()
	if words != "":
		var wide: float = k.BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 18.0
		var area := Rect2(roundf(k.HOME.x - wide * 0.5), 58, wide, 18)
		k.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
		k.draw_rect(area, RetroUI.ACCENT_AMBER)
		k.text(Vector2(k.HOME.x, 71), words, 11, RetroUI.INK_BLACK, true, 0)


## İlk yumaklarda ne yapılacağını oynatarak söyler.
func _lesson() -> String:
	if k.game.showing or k.duvar.busy() or k.wild() or k.game.progress.feat("etiket") > 26.0 or not k._event.is_empty():
		return ""
	if not k.wad.is_empty():
		if float(k.wad.stick) <= 0.0 or k.labels.is_empty():
			return "ŞİMDİ BIRAK: YUMAK RAFA UÇAR"
		return "BIRAKMA! ÖBÜR ETİKETLERİN ÜSTÜNE SÜR"
	if not k.peel.is_empty():
		return "YAVAŞÇA ÇEK, KOPANA KADAR"
	return "BİR ETİKETİ KÖŞESİNDEN TUT VE ÇEK" if k.thing.state == "durur" else ""
