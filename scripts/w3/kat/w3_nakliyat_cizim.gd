extends RefCounted
## KIRIK DÖKÜK NAKLİYAT'ın görünüşü: üç katlı kayan yol, yüzünde bir parçası eksik evler, sandık kamyon ve etrafındaki organlar.
## Ev yüzleri nk_organ karelerinden takılır: eksik parçanın yeri karanlık bir delik ve dönen kesik çizgidir. Oyun kuralı içermez.

const Parca := preload("res://scripts/w3/kat/w3_nakliyat_parca.gd")
## Semt renkleri: toprak, yol, yol kenarı.
const LAND: Array = [[Color("7a5a48"), Color("5a5470"), Color("8fe07a")], [Color("c89858"), Color("6a6078"), Color("ffe6a8")], [Color("4a4460"), Color("3f3a54"), Color("ff9a4a")], [Color("5a6a94"), Color("4a5078"), Color("f4f8ff")]]

var k: Node2D
var hurt := 0.0
## Coşkunun sonunda dağılan evler.
var fall: Array = []
var fall_t := 9.0
var _shake := Vector2.ZERO


func tick(delta: float) -> void:
	hurt = maxf(0.0, hurt - delta)
	fall_t += delta


func sc(at: Vector2) -> Vector2:
	return at - k.cam + _shake


func draw() -> void:
	_shake = k.shift()
	_sky()
	for home: Dictionary in k.homes:
		_home(home)
	_road()
	k.tasin.draw(self)
	_things(false)
	_giant()
	if k.has_up("romork") and not k.ghosts.is_empty():
		k.stamp("nk_kamyon", 1, sc(k.ghosts[0]), 0.86, Color(0.6, 0.9, 1.0, 0.45), k.ang * 0.5)
	_acts(false)
	_pile()
	_truck()
	if k.bridge_x > 0.0:
		var bx := sc(Vector2(k.bridge_x, k.land(k.bridge_x) - 94.0))
		if bx.x > -80.0 and bx.x < 720.0:
			k.draw_rect(Rect2(bx.x - 42.0, bx.y - 18.0, 84.0, 22.0), Color("ffaa44"))
			k.draw_rect(Rect2(bx.x - 42.0, bx.y - 18.0, 84.0, 22.0), RetroUI.INK_BLACK, false, 2.0)
			k.draw_line(Vector2(bx.x - 36.0, bx.y + 4.0), Vector2(bx.x - 36.0, bx.y + 94.0), RetroUI.INK_BLACK, 4.0)
			k.draw_line(Vector2(bx.x + 36.0, bx.y + 4.0), Vector2(bx.x + 36.0, bx.y + 94.0), RetroUI.INK_BLACK, 4.0)
			k.text(bx + Vector2(0, -4.0), "ALÇAK GEÇİT", 9, RetroUI.TEXT_LIGHT)
			k.text(bx + Vector2(0, -24.0), "ÜSTTEKİLER UÇAR", 9, RetroUI.ACCENT_AMBER)
	_things(true)
	_acts(true)
	_finale()
	_fallen()
	_hand()
	_teach()
	_panel()


# ---------------------------------------------------------------- yol

func _sky() -> void:
	var t: int = k.semt % 4
	for layer in 2:
		var off := fposmod(k.cam.x * (0.12 if layer == 0 else 0.42), 640.0)
		var y: float = 22.0 - k.cam.y * (0.05 if layer == 0 else 0.22)
		var cell := W3Art.cell("nk_gok", t * 2 + layer)
		if layer == 0:
			k.draw_rect(Rect2(0, 0, 640, 360), Color("5fb8f0") if t == 0 else [Color("ff9a7a"), Color("8a7ab0"), Color("3f4a9a")][t - 1])
			y = 22.0
		for i in 2:
			k.draw_texture_rect_region(W3Art.texture("nk_gok"), Rect2(Vector2(roundf(i * 640.0 - off), roundf(y)), Vector2(640, 338)), cell)
	if k._is("kasirga"):
		k.draw_rect(Rect2(0, 22, 640, 338), Color(0.4, 0.55, 0.75, 0.35))
		for i in 9:
			k.stamp("nk_yol", 23, Vector2(fposmod(k.clock * (380.0 + i * 40.0) + i * 131.0, 760.0) - 60.0, 50.0 + i * 33.0), 0.8 + 0.1 * (i % 4), Color(1, 1, 1, 0.55))


func _road() -> void:
	var paint: Array = LAND[k.semt % 4]
	var spans: Array[Vector2] = []
	var from: float = k.cam.x - 20.0
	for pit: Dictionary in k.pits:
		# Ekranın sağındaki çukur sayılırsa bütün yol kaybolurdu.
		if float(pit.x0) >= k.cam.x + 660.0:
			continue
		if float(pit.x0) > from:
			spans.append(Vector2(from, pit.x0))
		if float(pit.x1) > from:
			from = float(pit.x1)
	spans.append(Vector2(from, k.cam.x + 660.0))
	for pit: Dictionary in k.pits:
		_pit(pit, paint)
	for span in spans:
		if span.y - span.x < 6.0:
			continue
		var top := PackedVector2Array()
		var x := span.x
		while x < span.y:
			top.append(sc(Vector2(x, k.land(x))))
			x += 16.0 - fposmod(x, 16.0) if fposmod(x, 16.0) > 1.0 else 16.0
		top.append(sc(Vector2(span.y, k.land(span.y))))
		if top.size() < 2:
			continue
		_band(top, 0.0, 400.0, paint[0])
		_band(top, 0.0, 26.0, paint[1])
		k.draw_polyline(top, RetroUI.INK_BLACK, 6.0)
		k.draw_polyline(top, paint[2], 3.0)
		x = ceilf(span.x / 48.0) * 48.0
		while x + 22.0 < span.y:
			k.draw_line(sc(Vector2(x, k.land(x) + 14.0)), sc(Vector2(x + 22.0, k.land(x + 22.0) + 14.0)), Color("ffe27a"), 3.0)
			# Toprağın içindeki taşlar.
			k.draw_circle(sc(Vector2(x + 11.0, k.land(x) + 46.0 + fposmod(x * 0.37, 30.0))), 3.0 + fposmod(x * 0.13, 3.0), Color(paint[0]).darkened(0.25))
			x += 48.0


func _band(top: PackedVector2Array, from: float, to: float, tint: Color) -> void:
	for i in top.size() - 1:
		if top[i + 1].x - top[i].x < 0.5:
			continue
		k.draw_colored_polygon(PackedVector2Array([top[i] + Vector2(0, from), top[i + 1] + Vector2(0.6, from), top[i + 1] + Vector2(0.6, to), top[i] + Vector2(0, to)]), tint)


func _pit(pit: Dictionary, paint: Array) -> void:
	var a := sc(Vector2(pit.x0, k.land(pit.x0)))
	var b := sc(Vector2(pit.x1, k.land(pit.x1)))
	if b.x < -20.0 or a.x > 660.0:
		return
	k.draw_rect(Rect2(a.x, minf(a.y, b.y) + 4.0, b.x - a.x, 400), Color(paint[0]).darkened(0.6))
	k.draw_line(a, a + Vector2(0, 300), RetroUI.INK_BLACK, 4.0)
	k.draw_line(b, b + Vector2(0, 300), RetroUI.INK_BLACK, 4.0)
	var mid := (a.x + b.x) * 0.5
	k.stamp("nk_yol", 11, Vector2(mid, a.y + 76.0), 1.35)
	k.stamp("nk_yol", 11, Vector2(mid + 38.0, a.y + 78.0), 1.1)
	k.stamp("nk_yol", 11, Vector2(mid - 40.0, a.y + 78.0), 1.1)
	var bar := sc(pit.bar)
	for side: float in [-1.0, 1.0]:
		k.draw_line(bar + Vector2(side * 21.0, -20), bar + Vector2(side * 21.0, -300), RetroUI.INK_BLACK, 5.0)
		k.draw_line(bar + Vector2(side * 21.0, -20), bar + Vector2(side * 21.0, -300), Color("8f9cb8"), 2.0)
	k.stamp("nk_yol", 10, bar, 1.0, Color.WHITE if not pit.used else Color(1, 1, 1, 0.6))


# ---------------------------------------------------------------- organ, ev

## Organ, verilen yöne bakar (way birim yön). mood: 0 sakin, 1 çalışıyor.
func organ(part: Dictionary, at: Vector2, way: Vector2, size: float, mood := 0, spin := 0.0, tint := Color.WHITE) -> void:
	var frame := 0
	if int(part.kay) >= 0:
		frame = 12 + int(part.kay)
	else:
		frame = int(part.t) * 3 + (2 if k.sira.evolved[part.t] else mood)
	k.stamp("nk_organ", frame, at, size, tint, way.angle() + PI * 0.5 + spin)


func _slot_ring(at: Vector2, part: Dictionary, far: float) -> void:
	if int(part.kay) >= 0:
		return
	var share: float = clampf(float(part.km) / k.full_km(), 0.0, 1.0)
	if share > 0.04:
		k.draw_arc(at, far, -PI * 0.5, -PI * 0.5 + TAU * share, 22, RetroUI.INK_BLACK, 4.0)
		k.draw_arc(at, far, -PI * 0.5, -PI * 0.5 + TAU * share, 22, RetroUI.ACCENT_AMBER if share >= 1.0 else Color(Parca.TINT[part.t], 0.9), 2.0)


## Yüzü olan ev. miss: eksik organ (-1: tam).
func face(body: int, foot: Vector2, miss: int, joy: float, got: Dictionary, size := 1.0, lean := 0.0) -> void:
	var bob := Vector2(0, -6.0 * absf(sin(joy * 14.0)) if joy > 0.0 else 0.0)
	var put := func(at: Vector2) -> Vector2: return foot + bob + (at * size).rotated(lean)
	k.stamp("nk_ev", body, put.call(Vector2(0, -50)), size, Color.WHITE, lean)
	var spots := [[0, Vector2(-13, -58), 0.36, 0.0], [0, Vector2(13, -58), 0.36, 0.0], [2, Vector2(0, -43), 0.3, PI], [1, Vector2(0, -28), 0.38, 0.0], [3, Vector2(-42, -38), 0.36, -PI * 0.4], [3, Vector2(42, -38), 0.36, PI * 0.4]]
	for i in spots.size():
		var t: int = spots[i][0]
		var at: Vector2 = put.call(spots[i][1])
		var turn: float = spots[i][3] + lean
		if t == miss and not (i == 0 or i == 4):
			var pulse := 1.0 + 0.12 * sin(k.clock * 7.0)
			k.draw_circle(at, 13.0 * size, Color(RetroUI.INK_BLACK, 0.72))
			for n in 6:
				var a: float = k.clock * 1.6 + n * TAU / 6.0
				k.draw_arc(at, 15.0 * size * pulse, a, a + 0.62, 6, Parca.TINT[t], 3.0)
			k.text(at + Vector2(0, 6), "?", 15, Parca.TINT[t])
			continue
		var grow: float = 1.5 if not got.is_empty() and t == int(got.get("t", -1)) and not (i == 0 or i == 4) else 1.0
		if t == 3:
			turn += 0.35 * sin(k.clock * (14.0 if joy > 0.0 else 3.0) + i)
		k.stamp("nk_organ", t * 3 + (1 if joy > 0.0 else 0), at, float(spots[i][2]) * size * grow, Color.WHITE, turn)


func _home(home: Dictionary) -> void:
	var foot := sc(Vector2(home.x, k.land(home.x) + 3.0))
	if foot.x < -90.0 or foot.x > 730.0:
		return
	var open: bool = int(home.done) == 0
	if home.gold and open:
		for i in 8:
			var a: float = k.clock + i * TAU / 8.0
			k.draw_line(foot + Vector2(0, -50) + Vector2.from_angle(a) * 52.0, foot + Vector2(0, -50) + Vector2.from_angle(a) * 76.0, Color(1.0, 0.85, 0.35, 0.6), 5.0)
	if open and home.has("run") and float(home.run) > 0.0 and k.tasin.phase == 0:
		# Yetişmeye çalışan müşteri.
		for side: float in [-1.0, 1.0]:
			var toe := foot + Vector2(side * 18.0 + 13.0 * sin(k.clock * 19.0 + side * 1.6), 0)
			k.draw_line(foot + Vector2(side * 16.0, -16), toe, RetroUI.INK_BLACK, 8.0)
			k.draw_line(foot + Vector2(side * 16.0, -16), toe, Color("ffe2c4"), 4.0)
		foot.y -= 9.0
	face(home.body, foot, int(home.t) if open else -1, home.joy, home.got)
	if not open:
		return
	# Baloncuk: ne istediği uzaktan okunur.
	var tag := foot + Vector2(0, -124.0 + 3.0 * sin(k.clock * 4.0 + float(home.x)))
	var mine: bool = not k.held.is_empty() and int(k.held.part.kay) < 0 and int(k.held.part.t) == int(home.t)
	var size := 0.62 + (0.2 + 0.06 * sin(k.clock * 12.0) if mine else 0.0)
	k.draw_circle(tag, 24.0 * size / 0.62, RetroUI.INK_BLACK)
	k.draw_circle(tag, 21.0 * size / 0.62, RetroUI.ACCENT_AMBER if mine else RetroUI.TEXT_LIGHT)
	k.draw_colored_polygon(PackedVector2Array([tag + Vector2(-6, 18), tag + Vector2(6, 18), tag + Vector2(0, 29)]), RetroUI.ACCENT_AMBER if mine else RetroUI.TEXT_LIGHT)
	k.stamp("nk_simge", home.t, tag, size)


# ---------------------------------------------------------------- yoldaki şeyler

func _things(front: bool) -> void:
	for item: Dictionary in k.things:
		var at := sc(item.at)
		if at.x < -50.0 or at.x > 700.0 or (int(item.state) == 1) != front:
			continue
		match str(item.kind):
			"engel":
				k.stamp("nk_yol", item.n, at - Vector2(0, 8), 0.86 * float(item.size), Color.WHITE, item.turn)
			"koli":
				if item.gold:
					k.draw_circle(at, 12.0, Color(1.0, 0.85, 0.3, 0.3))
				k.stamp("nk_yol", 7 if item.gold else 6, at + Vector2(0, 2.0 * sin(k.clock * 5.0 + item.at.x * 0.05)), 0.34, Color.WHITE, 0.12 * sin(k.clock * 4.0 + item.at.x))
			"kus":
				k.stamp("nk_yol", 8 + int(k.clock * 9.0 + float(item.uid)) % 2, at, 0.72)
			"organ":
				_walker(item, at)


## Yolda bekleyen organ: iki ayak, bir bavul. Tutulabildiği halkadan belli olur.
func _walker(item: Dictionary, at: Vector2) -> void:
	var t: int = item.part.t
	if int(item.state) == 1:
		organ(item.part, at, Vector2.UP.rotated(item.turn), 0.56, 1)
		return
	var run := int(item.state) == 2
	var beat: float = k.clock * (24.0 if run else 6.0) + float(item.uid)
	if not run:
		k.draw_arc(at, 20.0 + 2.0 * sin(k.clock * 6.0), 0, TAU, 24, Color(Parca.TINT[t], 0.75), 2.0)
	for side: float in [-1.0, 1.0]:
		var foot := at + Vector2(side * 5.0 + (6.0 * sin(beat + side * 1.6) if run else 0.0), 17)
		k.draw_line(at + Vector2(side * 5.0, 8), foot, RetroUI.INK_BLACK, 4.0)
		k.draw_line(foot, foot + Vector2(5, 0), Color("e8574f"), 4.0)
	k.stamp("nk_yol", 12, at + Vector2(-15, 9), 0.3)
	organ(item.part, at - Vector2(0, 6.0 + absf(sin(beat)) * 3.0), Vector2.UP if t != 2 else Vector2.DOWN, 0.5, 1 if run else 0, 0.12 * sin(beat))


# ---------------------------------------------------------------- kamyon

func _truck() -> void:
	var at := sc(k.pos)
	var beat: float = k.horn_flash / 0.35
	if k.grounded:
		k.draw_set_transform(sc(Vector2(k.pos.x, k.land(k.pos.x) + 2.0)), atan(k.slope(k.pos.x)), Vector2(1.0, 0.22))
		k.draw_circle(Vector2.ZERO, 46.0, Color(RetroUI.INK_BLACK, 0.35))
		k.draw_set_transform(Vector2.ZERO)
	if k.double() > 1.0:
		for i in 2:
			k.stamp("nk_kamyon", 1, at + Vector2(0, (i * 2 - 1) * 26.0 * sin(k.clock * 6.0)), 1.0, Color(0.5, 0.85, 1.0, 0.4), k.ang)
	if not k.swing.is_empty():
		k.draw_line(at, sc(k.swing.at), RetroUI.INK_BLACK, 9.0)
		k.draw_line(at, sc(k.swing.at), Color("fff0d8"), 5.0)
		k.stamp("nk_organ", 10, sc(k.swing.at) + Vector2(0, 8), 0.5)
	# Kimse teker değilse Disket iter.
	if k.grounded and k.force(0, 0) + k.force(1, 0) + k.force(3, 0) <= 0.0 and k.finale.is_empty():
		var frame := int(k.clock * 10.0) % 4
		k.stamp("disket", frame, sc(Vector2(k.pos.x - 50.0, k.land(k.pos.x - 50.0) - 17.0)), 0.8)
	for slot in 12:
		var part: Dictionary = k.truck[slot]
		if part.is_empty():
			continue
		var off: Vector2 = k.arm(slot)
		var way: Vector2 = k.side_dir(slot / 3).rotated(k.ang)
		var face_now: int = k.facing(slot)
		var pop: float = part.beat
		var spot := at + off + way * (4.0 * pop + 3.0 * beat)
		var kinds: Array = k.kinds(part)
		var spin := 0.0
		if 0 in kinds and face_now == 0 and int(part.kay) <= 0:
			spin = k.pos.x / 13.0
		if 0 in kinds and face_now == 1:
			var far := 210.0
			var fwd := Vector2.RIGHT.rotated(k.ang)
			var perp := fwd.orthogonal()
			k.draw_colored_polygon(PackedVector2Array([spot + fwd * 8.0 - perp * 5.0, spot + fwd * far - perp * 58.0, spot + fwd * far + perp * 46.0, spot + fwd * 8.0 + perp * 5.0]), Color(1.0, 0.95, 0.6, 0.16 + 0.05 * sin(k.clock * 9.0)))
		if 0 in kinds and face_now == 2:
			k.draw_line(at + off * 0.7, spot + way * 12.0, RetroUI.INK_BLACK, 9.0)
			k.draw_line(at + off * 0.7, spot + way * 12.0, Color("8f9cb8"), 5.0)
			spot += way * 14.0
		if 3 in kinds and face_now == 0 and k.grounded:
			spot += Vector2(5.0 * sin(k.pos.x * 0.09 + slot * 2.1), -4.0 * maxf(0.0, cos(k.pos.x * 0.09 + slot * 2.1)))
		if 1 in kinds and face_now == 0:
			spot.y += 2.0 * sin(k.clock * 20.0 + slot)
		organ(part, spot, way, 0.52 + 0.012 * minf(8.0, part.km) + 0.12 * pop, 1 if pop > 0.25 or beat > 0.0 else 0, spin)
		_slot_ring(spot, part, 19.0)
		if int(part.kay) >= 0 and k.sira.saved.has(5 - int(part.kay)):
			k.draw_arc(spot, 23.0 + 2.0 * sin(k.clock * 7.0), 0, TAU, 24, Color(RetroUI.ACCENT_AMBER, 0.55 + 0.35 * sin(k.clock * 7.0)), 2.5)
	var broken: bool = hurt > 0.0
	var frame := 1 if broken else 0
	if not k.finale.is_empty() and int(k.finale.kind) < 2:
		frame = 2 + int(k.finale.kind)
	k.stamp("nk_kamyon", frame, at, 0.97 + 0.05 * beat, Color.WHITE if not broken else Color(1.0, 0.75, 0.7), k.ang)
	# Disket hep düz durur, sandık etrafında döner.
	k.stamp("disket", 0, at + Vector2(0, 2.0 + 1.5 * sin(k.clock * 11.0)), 0.66, Color.WHITE, clampf(k.spin * 0.05, -0.4, 0.4))
	if k.horn <= 0.0 and k.finale.is_empty() and k.held.is_empty():
		for pair: Dictionary in k.pairs_now().slice(0, 1 + int(k.up("zincir"))):
			var a: Vector2 = at + k.arm(pair.a)
			var b: Vector2 = at + k.arm(pair.b)
			k.draw_line(a, b, Color(1.0, 0.88, 0.35, 0.5 + 0.4 * sin(k.clock * 8.0)), 4.0)


func _pile() -> void:
	var base := sc(k.pos) - Vector2(0, 44)
	var sway: float = 0.05 * sin(k.clock * 2.6)
	for i in k.pile.size():
		var one: Dictionary = k.pile[i]
		var size := 0.6
		var spot := base + Vector2(sin(sway) * i * 46.0 + 3.0 * sin(k.clock * 5.0 + i * 1.3), -i * 45.0 - 120.0 * float(one.hop) * float(one.hop))
		if spot.y < -40.0:
			break
		for side: float in [-1.0, 1.0]:
			k.draw_line(spot + Vector2(side * 14.0, -6), spot + Vector2(side * 19.0 + 3.0 * sin(k.clock * 12.0 + i), 6), RetroUI.INK_BLACK, 5.0)
		face(one.body, spot, -1 if not one.got.is_empty() else int(one.t), float(one.hop), one.got, size, sway * (i + 1))


func _fallen() -> void:
	if fall_t > 2.2:
		return
	for i in fall.size():
		var way := -1.0 if i % 2 == 0 else 1.0
		var spot := sc(k.pos) + Vector2(way * (40.0 + 95.0 * i) * fall_t, -44.0 - i * 48.0 - 190.0 * fall_t + 330.0 * fall_t * fall_t)
		face(fall[i].body, spot, -1, 1.0, {}, 0.62, way * fall_t * (2.0 + i * 0.4))


func _giant() -> void:
	if k.giant.is_empty():
		return
	var at := sc(k.giant.at)
	var hop: float = k.giant.joy
	for side: float in [-1.0, 1.0]:
		var foot := at + Vector2(side * 16.0 + 14.0 * sin(k.clock * 10.0 + side * 1.6), 74)
		k.draw_line(at + Vector2(side * 14.0, 44), foot, RetroUI.INK_BLACK, 9.0)
		k.draw_line(at + Vector2(side * 14.0, 44), foot, Color("4f8ff0"), 5.0)
		k.draw_line(foot, foot + Vector2(11, 0), RetroUI.INK_BLACK, 8.0)
	k.stamp("nk_yol", 18, at, 1.9 + 0.2 * hop, Color.WHITE, 0.06 * sin(k.clock * 9.0))
	var holes: Array[Vector2] = [Vector2(-19, -8), Vector2(19, -8), Vector2(0, 8), Vector2(0, 29)]
	for i in 4:
		if i < k.giant.got.size():
			var part: Dictionary = k.giant.got[i]
			organ(part, at + holes[i], Vector2.DOWN if int(part.t) == 2 else Vector2.UP, 0.55 + 0.2 * hop, 1)
		else:
			k.draw_circle(at + holes[i], 12.0, Color(RetroUI.INK_BLACK, 0.65))
			k.draw_arc(at + holes[i], 14.0, k.clock * 2.0, k.clock * 2.0 + 4.4, 16, RetroUI.ACCENT_AMBER, 3.0)
	k.text(at + Vector2(0, -72), "%d/4" % k.giant.got.size(), 15, RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- karışımların görüntüsü

func _acts(front: bool) -> void:
	for act: Dictionary in k.acts:
		var t: float = act.t
		if t < 0.0:
			continue
		var share := clampf(t / float(act.life), 0.0, 1.0)
		var at := sc(k.pos)
		match int(act.kind):
			100:
				if front:
					var way: Vector2 = act.way
					k.stamp("nk_yol", 16, sc(act.at) + way * (20.0 + 50.0 * share), 0.6 + 0.7 * share, Color(1, 1, 1, 1.0 - share), way.angle())
			0:
				if front:
					k.stamp("nk_yol", 17, sc(act.at), 1.25, Color.WHITE, 0.25 * sin(t * 26.0))
			1:
				if front == false:
					for i in 4:
						k.stamp("nk_yol", 15, at + Vector2(-70.0 + i * 46.0, 34.0 + 5.0 * sin(t * 12.0 + i)), 1.3 + 0.14 * i, Color(1, 1, 1, minf(1.0, (1.0 - share) * 4.0)))
				else:
					k.stamp("nk_yol", 15, at + Vector2(78, 18), 1.6, Color(1, 1, 1, 0.8 * minf(1.0, (1.0 - share) * 4.0)))
			2:
				if front:
					var far := 80.0 + 420.0 * t
					var tilt := 0.2 * sin(t * 9.0)
					k.draw_colored_polygon(PackedVector2Array([at + Vector2(30, 0), at + Vector2(far, -130).rotated(tilt), at + Vector2(far, 110).rotated(tilt)]), Color(1.0, 0.95, 0.5, 0.35 * (1.0 - share * 0.6)))
					k.stamp("nk_organ", 20 - 6, at + Vector2(46, 0), 0.95, Color.WHITE, PI * 0.5 + tilt)
			3:
				if front == false:
					for i in 4:
						k.stamp("nk_yol", 13, at + Vector2(-46.0 - i * 24.0, 6.0 + 8.0 * sin(t * 30.0 + i * 2.0)), 1.2 - 0.18 * i, Color(1, 1, 1, 1.0 - 0.7 * share), -PI * 0.5)
			4:
				if front:
					var swing := sin(t * 20.0)
					k.stamp("nk_organ", 16, at + Vector2(60.0 + 34.0 * swing, -8.0 - 16.0 * absf(swing)), 1.15, Color.WHITE, PI * 0.5)
			5:
				if front:
					var open := minf(1.0, t * 4.0)
					k.stamp("nk_yol", 14, at + Vector2(4.0 * sin(t * 4.0), -78), 1.9 * open, Color.WHITE, 0.12 * sin(t * 4.0))
			7:
				if front:
					for side: float in [-1.0, 1.0]:
						k.stamp("nk_organ", 3 + int(t * 12.0 + side) % 2, at + Vector2(side * 66.0, -40), 0.9, Color.WHITE, 0.15 * side)
					for i in 3:
						k.draw_arc(at, 60.0 + 250.0 * fposmod(share + i / 3.0, 1.0), 0, TAU, 40, Color(Parca.TINT[1], 0.6 * (1.0 - share)), 3.0)
			8:
				if front:
					for i in 3:
						k.stamp("nk_yol", 16, at + Vector2.from_angle(i * 2.1 + floorf(t / 0.32) * 1.7) * (40.0 + 90.0 * fposmod(t, 0.32) / 0.32), 1.1, Color(1, 1, 1, 0.8))
			9:
				if front:
					var close := smoothstep(0.0, 0.42, t) if t < 0.42 else 1.0 - 0.5 * smoothstep(0.5, 0.9, t)
					var gap := lerpf(420.0, 62.0, close)
					k.stamp("nk_yol", 20, Vector2(320.0 - gap, 200) + _shake, 4.4)
					k.stamp("nk_yol", 20, Vector2(320.0 + gap, 200) + _shake, 4.4, Color.WHITE, 0.0, true)
					if t > 0.42 and t < 0.6:
						k.text(Vector2(320, 120), "ŞAK!", 34, RetroUI.ACCENT_AMBER)


func _finale() -> void:
	if k.finale.is_empty():
		return
	var t: float = k.finale.t
	var at := sc(k.pos)
	match int(k.finale.kind):
		0:
			k.stamp("nk_yol", 22, at + Vector2(112, -22), 2.5 + 0.2 * sin(t * 21.0), Color.WHITE, 0.12 * sin(t * 21.0))
			for i in 5:
				k.draw_circle(at + Vector2(170.0 + 20.0 * i, 50.0 + 12.0 * sin(t * 18.0 + i)), 7.0 + 3.0 * (i % 2), Color("5a5470"))
		1:
			for side: float in [-1.0, 1.0]:
				var flap := 26.0 * sin(t * 15.0)
				k.draw_colored_polygon(PackedVector2Array([at + Vector2(side * 24.0, -16), at + Vector2(side * 118.0, -58.0 + flap), at + Vector2(side * 132.0, -20.0 + flap), at + Vector2(side * 84.0, 10.0 + flap * 0.4)]), RetroUI.INK_BLACK)
				k.draw_colored_polygon(PackedVector2Array([at + Vector2(side * 28.0, -13), at + Vector2(side * 116.0, -52.0 + flap), at + Vector2(side * 126.0, -22.0 + flap), at + Vector2(side * 84.0, 5.0 + flap * 0.4)]), Color("fff6e4"))
			k.stamp("nk_organ", 7, at + Vector2(48, 2), 0.95, Color.WHITE, PI * 0.5)
		_:
			for i in 6:
				var side := -1.0 if i % 2 == 0 else 1.0
				var come := smoothstep(0.0, 1.0, clampf(t * 0.9 - i * 0.22, 0.0, 1.0))
				var foot := Vector2(320.0 + side * lerpf(430.0, 92.0 + 54.0 * (i / 2), come), 330.0 - 12.0 * absf(sin(t * 9.0 + i)))
				for leg: float in [-1.0, 1.0]:
					k.draw_line(foot + Vector2(leg * 20.0, -8), foot + Vector2(leg * 22.0 + 9.0 * sin(t * 12.0 + i + leg), 16), RetroUI.INK_BLACK, 7.0)
				face(i, foot + _shake, -1 if come >= 1.0 else i % 4, 1.0 if come >= 1.0 else 0.0, {}, 1.15, 0.05 * sin(t * 9.0 + i))


# ---------------------------------------------------------------- el, öğretme, gösterge

func _hand() -> void:
	var at: Vector2 = k.pad.aim
	if k.held.is_empty():
		if not k.finale.is_empty():
			return
		var where: Vector2 = at + k.cam
		var item: Dictionary = k.loose_at(where, 38.0)
		if not item.is_empty():
			k.draw_arc(sc(item.at), 24.0, 0, TAU, 28, RetroUI.ACCENT_AMBER, 3.0)
			return
		for slot in 12:
			if not k.truck[slot].is_empty() and where.distance_to(k.pos + k.arm(slot)) < 20.0:
				var part: Dictionary = k.truck[slot]
				k.draw_arc(sc(k.pos + k.arm(slot)), 21.0, 0, TAU, 28, RetroUI.ACCENT_AMBER, 3.0)
				var t: int = k.kinds(part)[0]
				var words: String = Parca.JOBS16[t * 4 + k.facing(slot)].name if int(part.kay) < 0 else Parca.name_of("kay_%d" % int(part.kay))
				k.text(sc(k.pos) - Vector2(0, 74), words, 12, Parca.TINT[t])
				return
		return
	var part: Dictionary = k.held.part
	var where: Vector2 = at + k.cam
	if int(part.kay) < 0:
		var home: Dictionary = k.home_at(where)
		if not home.is_empty() and where.distance_to(k.pos) > 62.0:
			var fits: bool = int(home.t) == int(part.t)
			k.draw_arc(sc(Vector2(home.x, k.land(home.x) - 48.0)), 62.0, 0, TAU, 40, RetroUI.ACCENT_AMBER if fits else RetroUI.ACCENT_RED, 4.0)
	# Takılacak yerler: her biri orada ne iş göreceğini söyler.
	if where.distance_to(k.pos) < 160.0:
		var pick: int = k.slot_at(where) if where.distance_to(k.pos) < 84.0 else -1
		var hold_t: int = k.kinds(part)[0]
		var pulse := 0.35 + 0.2 * sin(k.clock * 9.0)
		for slot in 12:
			var spot := sc(k.pos + k.arm(slot))
			if k.truck[slot].is_empty():
				k.draw_circle(spot, 10.0, Color(Parca.TINT[hold_t], pulse))
				k.draw_arc(spot, 11.0, 0, TAU, 18, RetroUI.TEXT_LIGHT, 2.0)
				k.draw_arc(spot, 12.5, 0, TAU, 18, RetroUI.INK_BLACK, 1.5)
			if slot == pick:
				k.draw_arc(spot, 20.0, 0, TAU, 24, RetroUI.ACCENT_AMBER, 4.0)
				k.draw_arc(spot, 23.0, 0, TAU, 24, Color(1, 1, 1, 0.7), 1.5)
		if pick >= 0:
			var t: int = k.kinds(part)[0]
			var what: Dictionary = Parca.JOBS16[t * 4 + k.facing(pick)]
			k.text(sc(k.pos) - Vector2(0, 84), Parca.YON[k.facing(pick)] + ": " + str(what.name), 15, Parca.TINT[t])
			k.text(sc(k.pos) - Vector2(0, 70), what.does, 10)
	organ(part, at, Vector2.DOWN if int(part.t) == 2 and int(part.kay) < 0 else Vector2.UP, 0.68, 1, 0.1 * sin(k.clock * 14.0))
	_slot_ring(at, part, 25.0)


func _point(from: Vector2, to: Vector2, t: int) -> void:
	var share := smoothstep(0.5, 1.5, fposmod(k.clock, 2.2))
	var spot := from.lerp(to, share)
	k.draw_dashed_line(from, to, RetroUI.TEXT_LIGHT, 3.0, 8.0)
	if share > 0.0:
		k.stamp("nk_organ", t * 3, spot, 0.42, Color(1, 1, 1, 0.8))
	k.stamp("ust_sey", 3, spot + Vector2(15, 20), 0.6 if share > 0.0 else 0.75)


## İlk ders: bir el organı tutar, kamyonun altına takar; sonra evdeki deliğe götürür; sonra korna.
func _teach() -> void:
	if k.guided() or k.sira.runs > 4 or not k.finale.is_empty() or k.wild() or k.tasin.on():
		return
	var words := ""
	var at := Vector2(320, 62)
	if k.sira.runs < 2:
		var home: Dictionary = {}
		for one: Dictionary in k.homes:
			if int(one.done) == 0 and sc(Vector2(one.x, 0)).x > 60.0 and sc(Vector2(one.x, 0)).x < 600.0:
				home = one
		var slot := -1
		for i in 12:
			if not k.truck[i].is_empty() and (home.is_empty() or int(k.truck[i].t) == int(home.t)):
				slot = i
		var loose: Dictionary = {}
		for item: Dictionary in k.things:
			if item.kind == "organ" and sc(item.at).x > 40.0 and sc(item.at).x < 600.0:
				loose = item
		if not k.held.is_empty():
			words = "EKSİK YÜZE BIRAK" if not home.is_empty() and k.carried() > 0 else "ALTINA TAK, TEKER OLSUN"
		elif not home.is_empty() and slot >= 0:
			words = "BİRİNİ SÖK, EVİN YÜZÜNE BIRAK"
			_point(sc(k.pos + k.arm(slot)), sc(Vector2(home.x, k.land(home.x)) + k.FACE[home.t]), k.truck[slot].t)
		elif not loose.is_empty() and k.carried() < 3:
			words = "ORGANI TUT, KAMYONUN ALTINA TAK"
			var free := 1
			for i in 12:
				if k.facing(i) == 0 and k.truck[i].is_empty():
					free = i
			_point(sc(loose.at), sc(k.pos + k.arm(free)), loose.part.t)
		else:
			words = "UZAĞA TAŞIRSAN ÇOK ÖDER"
	elif not k.pairs_now().is_empty() and k.horn <= 0.0:
		words = "SAĞ TIK: KORNA ÇAL, KARIŞSINLAR"
	else:
		words = "SANDIĞA TIKLA, DEVRİLSİN"
	k.text(at, words, 14)


func _panel() -> void:
	var road := Rect2(8, 26, 92, 8)
	k.gauge(road, fposmod(k.pos.x, k.SEMT) / k.SEMT, Color("ffb03a"))
	k.text(road.position + Vector2(46, 7), "SEMT %d  %s" % [k.semt + 1, k.THEMES[k.semt % 4]], 8, RetroUI.TEXT_LIGHT, true, 2)
	for i: int in k.sira.opened():
		var at := Vector2(20.0 + 27.0 * i, 344.0)
		k.stamp("nk_simge", 14 + i if k.sira.evolved[i] else i, at - Vector2(0, 4), 0.55)
		k.gauge(Rect2(at + Vector2(-11, 9), Vector2(22, 4)), k.sira.share(i), Parca.TINT[i])
		for n: int in k.sira.rank(i):
			k.draw_circle(at + Vector2(-6 + n * 6, -18), 2.4, RetroUI.INK_BLACK)
			k.draw_circle(at + Vector2(-6 + n * 6, -18), 1.6, RetroUI.ACCENT_AMBER)
	k.text(Vector2(142, 350), "%d/%d" % [k.carried(), k.room_for()], 11, RetroUI.TEXT_LIGHT if k.carried() < k.room_for() else RetroUI.ACCENT_AMBER)
	# Korna ve sıradaki karışım.
	var ready: bool = k.horn <= 0.0
	k.stamp("nk_yol", 16, Vector2(616, 338), 0.44 + (0.05 * sin(k.clock * 6.0) if ready else 0.0), Color(1, 1, 1, 1.0 if ready else 0.4))
	k.gauge(Rect2(598, 352, 36, 4), 1.0 - k.horn / k.horn_time(), RetroUI.ACCENT_AMBER)
	if ready:
		var pairs: Array = k.pairs_now().slice(0, 1 + int(k.up("zincir")))
		for i in pairs.size():
			var px := 584.0 - i * 24.0
			var pk: int = int(pairs[i].kind)
			k.stamp("nk_simge", 4 + pk, Vector2(px, 344), 0.5)
			if pk < 6 and not pk in k.sira.saved:
				for g in Parca.GLUE:
					var dot := Vector2(px + (g - (Parca.GLUE - 1) * 0.5) * 5.0, 355.0)
					k.draw_circle(dot, 2.0, RetroUI.INK_BLACK)
					k.draw_circle(dot, 1.3, RetroUI.ACCENT_AMBER if g < int(k.sira.glue[pk]) else Color("5c5574"))
	# Sağdaki ok: ekranda görünmeyen sıradaki ev.
	for home: Dictionary in k.homes:
		var x := sc(Vector2(home.x, 0)).x
		if int(home.done) == 0 and x > 640.0 and x < 1500.0:
			k.stamp("nk_simge", home.t, Vector2(616, 56), 0.55)
			k.text(Vector2(616, 82), "%d m" % int((x - 320.0) / 10.0), 10, RetroUI.TEXT_LIGHT)
			break
	if not k._event.is_empty():
		k.text(Vector2(320, 44), "%s  %d" % [k._event.name, ceili(k._event_left)], 11, Color(str(k._event.tint)))
