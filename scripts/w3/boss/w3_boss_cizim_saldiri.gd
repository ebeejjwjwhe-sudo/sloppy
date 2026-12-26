class_name W3BossCizimSaldiri
extends RefCounted
## Boss'un attığı şeylerin, uyarılarının ve makasla bölünen yarımların çizimi. W3BossCizim kendi _draw'ında çağırır.

const CABLES: Array[Color] = [Color("e5484d"), Color("f7b731"), Color("6fcf4a"), Color("4a9be0"), Color("b06ae0"), Color("f08a3c")]
const DEALS := ["MADDE 1: RUHUN BİZİM", "MADDE 14: BÖBREK OPSİYONEL", "MADDE 88: KESMEK YASAK", "MADDE 404: BULUNAMADI", "KÜÇÜK YAZI: ÇOK KÜÇÜK"]

var boss: W3Boss
var canvas: CanvasItem
var here := Vector2.ZERO
var clock := 0.0


func _init(to: W3Boss, on: CanvasItem) -> void:
	boss = to
	canvas = on


func draw(at: Vector2, now: float) -> void:
	here = at
	clock = now
	for shot in boss.shots:
		_shot(shot)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	for half in boss.halves:
		_half(half)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Sayfadaki bir kareyi verilen çokgenle çizer (kesik yarımlar da böyle durur).
static func card(on: CanvasItem, sheet: String, frame: int, poly: PackedVector2Array, where: Transform2D, tint := Color.WHITE, mirror := Vector2.ONE) -> void:
	var page := W3Art.texture(sheet)
	var from := W3Art.cell(sheet, frame)
	var size := from.size * W3Art.PX
	var uv := PackedVector2Array()
	for point in poly:
		var spot := (point * mirror / size + Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2.ONE)
		uv.append((from.position + spot * from.size) / page.get_size())
	on.draw_set_transform_matrix(where)
	on.draw_colored_polygon(poly, tint, uv, page)


func _whole(shot: Dictionary, spot: Vector2, tint := Color.WHITE, scale := 1.0) -> void:
	var spec: Dictionary = W3BossSaldiri.CARDS[shot.kind]
	var mirror := Vector2(-1, 1) if shot.kind == "el" and not shot.flip and shot.way < 0.0 else Vector2.ONE
	card(canvas, spec.sheet, shot.frame, W3BossGovde.quad(spec.size), Transform2D(shot.rot, Vector2.ONE * shot.size * scale, 0.0, spot), tint, mirror)


func _half(half: Dictionary) -> void:
	var where := Transform2D(half.rot, Vector2.ONE * half.size, 0.0, half.at + here)
	if half.sheet == "":
		canvas.draw_set_transform_matrix(where)
		canvas.draw_line(Vector2(-18, 0), Vector2(18, 0), RetroUI.INK_BLACK, 6.0)
		canvas.draw_line(Vector2(-17, 0), Vector2(17, 0), CABLES[half.frame % 6], 3.6)
		return
	card(canvas, half.sheet, half.frame, half.poly, where, Color.WHITE, half.mirror)
	# Kesik kenar parlar.
	for i in half.poly.size():
		var a: Vector2 = half.poly[i]
		var b: Vector2 = half.poly[(i + 1) % half.poly.size()]
		if absf(a.x - b.x) > 0.6 and absf(a.y - b.y) > 0.6:
			canvas.draw_line(a, b, Color.WHITE, 2.0)
	if half.age > W3BossSaldiri.HALF_DRIFT:
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		var tail: Vector2 = (half.vel as Vector2) * 0.05
		canvas.draw_line(half.at + here - tail, half.at + here, Color(0.7, 0.85, 1.0, 0.6), 3.0)


func _shot(shot: Dictionary) -> void:
	var spot: Vector2 = shot.at + here
	var pit := Rect2(boss.game.arena.data.area.position + here, boss.game.arena.data.area.size)
	var waits: bool = shot.wait > 0.0
	var warn := clampf(1.0 - shot.wait / 0.7, 0.0, 1.0)
	var blink := 0.55 + 0.45 * sin(clock * 24.0)
	var floor_y := boss.ground() + here.y
	match shot.kind:
		"ileri", "madde":
			var tint := Color("8ee56a") if shot.kind == "ileri" else Color("ffb0a0")
			if waits:
				if warn > 0.0:
					canvas.draw_rect(Rect2(pit.position.x, spot.y - 9.0, pit.size.x, 18), Color(tint, 0.15 * blink))
					for i in 4:
						var x: float = clampf(spot.x, pit.position.x - 34.0, pit.end.x + 34.0) + shot.way * (44.0 + i * 20.0 + fmod(clock * 70.0, 20.0))
						canvas.draw_colored_polygon(PackedVector2Array([Vector2(x, spot.y - 9), Vector2(x + shot.way * 11.0, spot.y), Vector2(x, spot.y + 9)]), Color(tint, warn * (1.0 - i * 0.2)))
				return
			if shot.still:
				spot.y += 2.0 * sin(clock * 3.0 + shot.at.x)
			_whole(shot, spot)
			canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
			if not shot.still:
				var back: float = (W3BossSaldiri.CARDS[shot.kind].size as Vector2).x * 0.5
				for i in 3:
					canvas.draw_line(spot + Vector2(-shot.way * (back + 4.0), -5 + i * 5), spot + Vector2(-shot.way * (back + 20.0 + 8.0 * (i % 2)), -5 + i * 5), Color(1, 1, 1, 0.45), 1.5)
		"cubuk":
			if waits:
				if warn > 0.0:
					canvas.draw_rect(Rect2(spot.x - 19.0 * warn, floor_y - 3.0, 38.0 * warn, 3), Color(RetroUI.ACCENT_RED, 0.8))
					canvas.draw_rect(Rect2(spot.x - 0.5, pit.position.y + 20.0, 1, 206), Color(RetroUI.ACCENT_RED, 0.3 * warn))
					if shot.flip:
						canvas.draw_colored_polygon(PackedVector2Array([Vector2(spot.x - 7, floor_y - 6), Vector2(spot.x + 7, floor_y - 6), Vector2(spot.x, floor_y - 16)]), Color(RetroUI.ACCENT_RED, blink * warn))
				return
			_whole(shot, spot)
		"el":
			if waits:
				if warn <= 0.0:
					return
				if shot.flip:
					canvas.draw_rect(Rect2(spot.x - 7.0, pit.position.y, 14, pit.size.y), Color(Color("8db8ff"), 0.22 * blink))
					spot.y += 14.0 * warn
				else:
					canvas.draw_rect(Rect2(pit.position.x, spot.y - 1.0, pit.size.x, 2), Color(RetroUI.ACCENT_RED, 0.6 * warn))
					spot.x += shot.way * (18.0 * warn) + randf_range(-1.5, 1.5)
			_whole(shot, spot)
		"cerez":
			if waits:
				return
			var t: float = shot.age * boss.pace() / shot.fuse
			var far: float = 46.0 * shot.size
			var hot := t > 0.65 and fmod(clock, 0.18) < 0.09
			canvas.draw_circle(spot, far, Color(Color("ff7d6a"), 0.05 + 0.13 * t))
			canvas.draw_arc(spot, far, 0, TAU, 32, Color(Color("ff7d6a"), 0.25 + 0.6 * t), 1.5)
			canvas.draw_arc(spot, far, -PI * 0.5, -PI * 0.5 + TAU * t, 32, Color("ff7d6a"), 3.0)
			shot.frame = int(hot)
			_whole(shot, spot, Color.WHITE, minf(1.0, shot.age * 7.0) + 0.12 * t)
		"kopya":
			var soon := clampf(1.0 - shot.hang / 0.6, 0.0, 1.0)
			canvas.draw_rect(Rect2(spot.x - 35.0 * soon, floor_y - 3.0, 70.0 * soon, 3), Color(RetroUI.ACCENT_RED, 0.85))
			if soon > 0.0 and shot.vel.y <= 0.0:
				spot.x += randf_range(-1.5, 1.5)
			_whole(shot, spot, Color(1, 1, 1, 0.93))
		"laf":
			if waits:
				if warn > 0.4:
					canvas.draw_circle(spot, 5.0 * warn, Color(Color("ff5a5a"), 0.5 * blink))
				return
			_whole(shot, spot, Color.WHITE, minf(1.0, 0.4 + shot.age * 5.0) * 1.1)
		"hata":
			if waits:
				if shot.wait < 0.62:
					var area := Rect2(spot - Vector2(36, 25), Vector2(72, 50))
					canvas.draw_rect(area, Color(Color("ff5a5a"), 0.16 * blink))
					canvas.draw_rect(area, Color(Color("ff8b7a"), 0.9), false, 2.0)
				return
			var pop := 1.0 + 0.25 * maxf(0.0, 1.0 - shot.age * 9.0)
			_whole(shot, spot, Color.WHITE if shot.age < 0.45 else Color(1, 1, 1, 0.45 * clampf((0.95 - shot.age) * 3.0, 0.0, 1.0)), pop)
		"isin":
			var column := Rect2(spot.x - W3BossSaldiri.COLUMN * 0.5, pit.position.y, W3BossSaldiri.COLUMN, pit.size.y)
			if waits:
				if shot.wait < 0.95:
					canvas.draw_rect(column.grow_individual(-2, 0, -2, 0), Color(Color("3f6bff"), 0.24 + 0.12 * blink))
					canvas.draw_rect(Rect2(column.position.x + 2, floor_y - 4.0, (column.size.x - 4) * clampf(1.0 - shot.wait / 0.95, 0.0, 1.0), 4), Color("8db0ff"))
				return
			var fade := clampf((0.55 - shot.age) * 6.0, 0.0, 1.0)
			canvas.draw_rect(column.grow_individual(-1, 0, -1, 0), Color(Color("2348e0"), 0.94 * fade))
			for i in 9:
				canvas.draw_rect(Rect2(column.position.x + 9, column.position.y + 92.0 + i * 13.0, 30.0 + 41.0 * absf(sin(i * 2.3)), 4), Color(Color("cfe0ff"), 0.8 * fade))
			canvas.draw_string(W3Fx.FONT, column.position + Vector2(16, 76), ":(", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(1, 1, 1, fade))
		"kablo":
			_cable(shot, spot, waits, blink)
		"dalga":
			var k: float = (0.85 + 0.15 * sin(clock * 30.0)) * (1.0 if not waits else 0.35 + 0.5 * warn) * clampf((210.0 - shot.run) / 40.0, 0.3, 1.0)
			canvas.draw_colored_polygon(PackedVector2Array([spot + Vector2(-shot.way * 12.0, 0), spot + Vector2(shot.way * 9.0, 0), spot + Vector2(shot.way * 3.0, -17.0 * k)]), RetroUI.INK_BLACK)
			canvas.draw_colored_polygon(PackedVector2Array([spot + Vector2(-shot.way * 9.0, 0), spot + Vector2(shot.way * 7.0, 0), spot + Vector2(shot.way * 2.0, -14.0 * k)]), Color("cfc6ff"))
		"metin":
			_deal(shot, pit)


func _cable(shot: Dictionary, spot: Vector2, waits: bool, blink: float) -> void:
	var from: Vector2 = (shot.from if shot.from != Vector2.ZERO else boss.position) + here
	if waits:
		if shot.wait < 0.7:
			canvas.draw_line(from, spot, Color(RetroUI.ACCENT_RED, 0.5 * blink), 1.5)
			canvas.draw_arc(spot, 9.0 + 14.0 * shot.wait, PI, TAU, 12, RetroUI.ACCENT_RED, 2.0)
		return
	var points := PackedVector2Array()
	var side := (spot - from).orthogonal().normalized()
	var loose: float = 3.0 + 9.0 * maxf(0.0, 0.25 - shot.age) * 4.0
	for i in 9:
		var t := i / 8.0
		points.append(from.lerp(spot, t) + side * sin(t * PI * 2.0 + clock * 30.0) * loose * sin(t * PI))
	canvas.draw_polyline(points, RetroUI.INK_BLACK, 7.0)
	canvas.draw_polyline(points, CABLES[shot.frame % 6], 4.2)
	canvas.draw_rect(Rect2(spot - Vector2(5, 7), Vector2(10, 7)), RetroUI.INK_BLACK)
	canvas.draw_rect(Rect2(spot - Vector2(4, 6), Vector2(8, 5)), Color("e8dcc4"))


func _deal(shot: Dictionary, pit: Rect2) -> void:
	var tall := 30.0 if not shot.flip else pit.size.y - 60.0
	var top: float = pit.end.y - tall if not shot.flip else pit.position.y
	if shot.level <= 0.0:
		if shot.wait <= 0.0 and shot.age * boss.pace() < 1.75:
			canvas.draw_rect(Rect2(pit.position.x, top, pit.size.x, tall), Color(RetroUI.ACCENT_RED, 0.14 + 0.12 * sin(clock * 22.0)))
		return
	var high: float = tall * shot.level
	var area := Rect2(pit.position.x, pit.end.y - high if not shot.flip else pit.position.y, pit.size.x, high)
	canvas.draw_rect(area, Color(Color("fbf3df"), 0.96 if not shot.flip else 0.8))
	canvas.draw_rect(Rect2(area.position.x, area.position.y if not shot.flip else area.end.y - 2.0, area.size.x, 2), RetroUI.INK_BLACK)
	for row in int(high / 11.0):
		var slide := fmod(clock * (40.0 + (row % 4) * 14.0), 180.0)
		for i in 5:
			canvas.draw_string(W3Fx.FONT, Vector2(area.position.x - slide + i * 180.0 + 90.0, area.position.y + 10.0 + row * 11.0), DEALS[(i + row) % 5], HORIZONTAL_ALIGNMENT_LEFT, 168, 8, Color("5a4a68"))
