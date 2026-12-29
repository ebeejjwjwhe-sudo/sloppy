extends RefCounted
## SEN BAK BEN KORKAYIM'ın görünüşü: karanlık bina (sb_bina çift kare), ekranın ve fenerin aydınlattığı yer aydınlık kareden çizilir.
## Karanlıktaki yaratığın gözleri parlar. Elinde görüntü varken oklar kimin ne yapacağını önceden gösterir.

const Huy := preload("res://scripts/w3/kat/w3_korku_huy.gd")
const NIGHT_TINT := Color(0.56, 0.6, 0.88)
const TORCH := 66.0

var k: Node2D
var _halo := 0.0
var _hop := 0.0
var _hits := 0
var _shake := Vector2.ZERO
var _torch := 1.0


func tick(delta: float) -> void:
	_halo = maxf(0.0, _halo - delta)
	_hop = maxf(0.0, _hop - delta * 4.0)
	var hits := int(k.shot.hits)
	if hits > _hits:
		_hop = 1.0
		_halo = 1.6
	_hits = hits
	var on: bool = k.blind <= 0.0 and not k._is("sigorta")
	_torch = move_toward(_torch, 1.0 if on else 0.0, delta * 6.0)


func draw() -> void:
	_shake = k.shift()
	if not k.finale.is_empty() and int(k.finale.kind) == 0:
		_shake += Vector2(9.0 * sin(float(k.finale.t) / 0.45 * PI), -5.0 * absf(sin(float(k.finale.t) / 0.45 * PI)))
	if k.koca.riding():
		k.koca.draw_train(_shake)
	else:
		_house()
	if k.mirror_col >= 0:
		var mx: float = k.ORIGIN.x + k.ROOM.x * (k.mirror_col + 1) + _shake.x
		k.draw_line(Vector2(mx, k.HOUSE.position.y), Vector2(mx, k.HOUSE.end.y), Color("9fe6ff", 0.8 + 0.15 * sin(k.clock * 10.0)), 5.0)
		k.draw_line(Vector2(mx, k.HOUSE.position.y), Vector2(mx, k.HOUSE.end.y), Color.WHITE, 1.5)
	_acts(false)
	_screens()
	_beasts()
	if k.koca.on:
		k.koca.draw_lines(_shake)
		k.koca.draw_body(_shake)
	_acts(true)
	_crew()
	if not k.finale.is_empty():
		_finale()
	_aim()
	_teach()
	_panel()


# ---------------------------------------------------------------- bina ve ışık

func _theme() -> int:
	return k.nights % 4


func _light(area: Rect2, share: float) -> void:
	area = area.intersection(Rect2(0, 22, 640, 338))
	if share <= 0.02 or area.size.x < 1.0 or area.size.y < 1.0:
		return
	var frame: Rect2 = W3Art.cell("sb_bina", _theme() * 2 + 1)
	k.draw_texture_rect_region(W3Art.texture("sb_bina"), Rect2(area.position + _shake, area.size), Rect2(frame.position + area.position - Vector2(0, 22), area.size), Color(1, 1, 1, minf(1.0, share)))


func _torch_at(at: Vector2, far: float) -> void:
	var sheet: Texture2D = W3Art.texture("sb_bina")
	var frame: Rect2 = W3Art.cell("sb_bina", _theme() * 2 + 1)
	var points := PackedVector2Array()
	var where := PackedVector2Array()
	for i in 28:
		var dot := at + Vector2.from_angle(TAU * i / 28.0) * far
		dot = dot.clamp(Vector2(0, 22), Vector2(640, 360))
		if not points.is_empty() and points[-1].distance_to(dot + _shake) < 0.5:
			continue
		points.append(dot + _shake)
		where.append((frame.position + dot - Vector2(0, 22)) / sheet.get_size())
	if points.size() > 1 and points[-1].distance_to(points[0]) < 0.5:
		points.resize(points.size() - 1)
		where.resize(where.size() - 1)
	if points.size() > 8 and at.y > 26.0:
		var area := 0.0
		for i in points.size():
			var a := points[i]
			var b := points[(i + 1) % points.size()]
			area += a.x * b.y - b.x * a.y
		if absf(area) > 2.0:
			k.draw_colored_polygon(points, Color(1, 1, 1, 0.55), where, sheet)


func _house() -> void:
	k.draw_rect(Rect2(0, 0, 640, 360), RetroUI.INK_BLACK)
	k.draw_texture_rect_region(W3Art.texture("sb_bina"), Rect2(Vector2(0, 22) + _shake, Vector2(640, 338)), W3Art.cell("sb_bina", _theme() * 2))
	var all: float = maxf(k.dawn, 0.35 if k.wild() else 0.0)
	if k.flash > 0.0:
		all = maxf(all, k.flash)
	_light(Rect2(0, 22, 640, 338), all)
	if not k.finale.is_empty() and int(k.finale.kind) == 2:
		_light(Rect2(0, 22, clampf(k.sun_at(k.finale.t), 0.0, 640.0), 338), 1.0)
	for show: Dictionary in k.shows:
		var share: float = minf(1.0, float(show.age) * 9.0) * minf(1.0, float(show.left) * 4.0) * (0.86 + 0.08 * sin(k.clock * 21.0 + float(show.uid)))
		_light(k.space(k.cell(show.at)).grow(k.up("alan") * (0.7 + 0.3 * k.reach())), share)
	if _torch > 0.05:
		_torch_at(k.pad.aim, TORCH * _torch)
	if k.wild():
		_eyes()
	if k.locked:
		var pulse := 0.6 + 0.4 * sin(k.clock * 9.0)
		for at: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]:
			var gate: Vector2 = k.door(at, Vector2i(0, -1 if at.y == 0 else 1)) + _shake
			for i in 5:
				k.draw_line(gate + Vector2(-20 + i * 10, -2), gate + Vector2(-20 + i * 10, 24 if at.y == 0 else -10), Color(1.0, 0.35, 0.4, pulse), 3.0)
			if at.x != 1:
				var side: Vector2 = k.door(at, Vector2i(at.x - 1, 0)) + _shake
				k.draw_rect(Rect2(side - Vector2(4, 26), Vector2(8, 52)), Color(1.0, 0.35, 0.4, pulse))


## Coşku: kameralar dev bir yaratığın gözleridir; altısı birden imlece bakar.
func _eyes() -> void:
	for i in 6:
		var at: Vector2 = k.space(Vector2i(i % 3, i / 3)).get_center() + Vector2(0, -14) + _shake
		var look: Vector2 = (k.pad.aim - at).limit_length(16.0)
		var wink := 1.0 if fposmod(k.clock + i * 0.7, 3.6) > 0.16 else 0.12
		k.stamp("sb_sey", 10, at, 1.45 * wink + 0.05, Color(1, 1, 1, 0.62))
		if wink > 0.5:
			k.draw_circle(at + look, 17.0, Color("8f5fe0", 0.8))
			k.draw_circle(at + look * 1.15, 9.0, RetroUI.INK_BLACK)
			k.draw_circle(at + look * 1.15 + Vector2(-4, -5), 3.0, RetroUI.TEXT_LIGHT)


## Bu nokta ne kadar aydınlık? 0 karanlık, 1 aydınlık.
func _bright(at: Vector2) -> float:
	var best: float = maxf(maxf(k.dawn, k.flash), 0.6 if k.wild() else 0.0)
	if not k.finale.is_empty() and int(k.finale.kind) == 2 and at.x < k.sun_at(k.finale.t):
		return 1.0
	for show: Dictionary in k.shows:
		if k.cell(show.at) == k.cell(at):
			return 1.0
	if at.distance_to(k.pad.aim) < TORCH + 8.0:
		best = maxf(best, _torch)
	return best


# ---------------------------------------------------------------- ekran ve yaratık

func _face(who: int, at: Vector2, size: float, tint := Color.WHITE) -> void:
	k.stamp("sb_yaratik", who * 3 + 1, at, size, tint)


## Ekran: çerçeve ve içinde görüntü. Karışımda iki görüntü yan yana sıkışır.
func _screen(parts: Array, who: Array, at: Vector2, size: float, left := 1.0) -> void:
	var inside := Rect2(at + Vector2(-25.5, -21.0) * size, Vector2(50, 38) * size)
	var tint: Color = Huy.TINT[parts[0]]
	k.draw_rect(inside, tint.darkened(0.45))
	if parts.size() > 1:
		k.draw_rect(Rect2(inside.get_center().x, inside.position.y, inside.size.x * 0.5, inside.size.y), Color(Huy.TINT[parts[1]]).darkened(0.45))
	for i in 3:
		var y := inside.position.y + fposmod(k.clock * 40.0 + i * 13.0, 38.0) * size
		k.draw_line(Vector2(inside.position.x, y), Vector2(inside.end.x, y), Color(1, 1, 1, 0.12), 2.0)
	for i in who.size():
		var off := Vector2((i * 2 - 1) * 12.0 * size, 0) if who.size() > 1 else Vector2.ZERO
		_face(who[i], inside.get_center() + off + Vector2(0, sin(k.clock * 13.0 + i) * 1.5), size * (0.42 if who.size() > 1 else 0.58))
	k.stamp("sb_sey", 1, at, size)
	if left < 1.0:
		k.gauge(Rect2(at + Vector2(-20, 24) * size, Vector2(40.0 * size, 4)), left, tint)


func _screens() -> void:
	for show: Dictionary in k.shows:
		var born := minf(1.0, float(show.age) * 7.0)
		var at: Vector2 = show.at + _shake - Vector2(0, 14)
		if k.has_up("ayak") and int(show.kind) < 0:
			for side: float in [-1.0, 1.0]:
				var foot := at + Vector2(side * 9.0 + 5.0 * sin(k.clock * 15.0 + side), 27)
				k.draw_line(at + Vector2(side * 8.0, 14), foot, RetroUI.INK_BLACK, 4.0)
				k.draw_circle(foot, 4.0, RetroUI.ACCENT_RED)
		if float(show.age) < 0.35:
			k.draw_arc(at, 210.0 * float(show.age), 0, TAU, 36, Color(Huy.TINT[show.parts[0]], 0.9 - 2.4 * float(show.age)), 4.0)
		if show.get("koca", false):
			k.draw_circle(at, 36.0, Color(k.koca.PALE, 0.22 + 0.1 * sin(k.clock * 8.0)))
		_screen(show.parts, show.who, at, (0.78 if show.copy else 0.95) * (1.35 - 0.35 * born), clampf(float(show.left) / float(show.life), 0.0, 0.999))
		if show.get("koca", false) and int(show.kind) < 0:
			k.koca.shades(at + Vector2(0, -2), 0.55)
		# Elinde görüntü varken: bu ekranla karışırsa ne olur? Yapmadığın karanlık görünür.
		if k.held.has("t") and int(show.kind) < 0 and not show.copy and not (show.get("koca", false) and k.held.get("koca", false)) and show.at.distance_to(k.pad.aim) >= 34.0:
			var kind := Huy.pair(show.parts[0], k.held.t)
			var known: bool = k.game.progress.dex.has("korku:" + Huy.entry_of(kind))
			var tag := at - Vector2(0, 40.0 + 2.0 * sin(k.clock * 5.0))
			k.draw_arc(at, 34.0 + 3.0 * sin(k.clock * 7.0), 0, TAU, 30, Color(RetroUI.ACCENT_AMBER, 0.7), 2.5)
			k.stamp("sb_simge", 4 + kind, tag, 0.5, Color.WHITE if known else Color(0.22, 0.18, 0.34))
			if not known:
				k.text(tag + Vector2(0, 5), "?", 14, RetroUI.ACCENT_AMBER)
		if show.copy:
			var r := Rect2(at - Vector2(22, 17), Vector2(44, 34))
			k.draw_dashed_line(r.position, Vector2(r.end.x, r.position.y), Color("9fe6ff", 0.85), 2.0, 4.0)
			k.draw_dashed_line(Vector2(r.end.x, r.position.y), r.end, Color("9fe6ff", 0.85), 2.0, 4.0)
			k.draw_dashed_line(r.end, Vector2(r.position.x, r.end.y), Color("9fe6ff", 0.85), 2.0, 4.0)
			k.draw_dashed_line(Vector2(r.position.x, r.end.y), r.position, Color("9fe6ff", 0.85), 2.0, 4.0)
			k.text(at + Vector2(0, 26), "KOPYA", 7, Color("9fe6ff"))
		if show.turned:
			k.text(at + Vector2(0, -22), "TERS", 9, RetroUI.ACCENT_AMBER)


func _beasts() -> void:
	var list: Array = k.beasts.duplicate()
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.y < b.at.y)
	var fused: bool = k._is("sigorta")
	var riding: bool = k.koca.riding()
	for j: Dictionary in list:
		var state := int(j.state)
		if state == 6:
			continue
		var car: Dictionary = k.koca.ride(j.at)
		var size: float = 0.62 * float(j.size) * (0.35 + 0.65 * float(car.s))
		var feet: Vector2 = car.at + _shake
		var light := 1.0 if riding else _bright(j.at)
		var tint := NIGHT_TINT.lerp(Color.WHITE, light)
		if fused and light < 0.5:
			tint = Color(0.16, 0.18, 0.34)
		if state == 5:
			tint.a = clampf(float(j.left) * 4.0, 0.0, 1.0)
		k.draw_set_transform(feet, 0.0, Vector2(1.0, 0.4))
		k.draw_circle(Vector2.ZERO, clampf(13.0 - float(j.z) * 0.05, 4.0, 13.0) * float(j.size), Color(RetroUI.INK_BLACK, 0.35 * tint.a))
		k.draw_set_transform(Vector2.ZERO)
		if state == 4:
			k.stamp("sb_sey", 2, feet - Vector2(0, 14), 0.62, tint, sin(k.clock * 34.0 + feet.x) * 0.09)
			continue
		var at := feet - Vector2(0, 17.0 * float(j.size) + float(j.z))
		var turn := sin(k.clock * 3.0 + feet.x) * 0.04
		var mood := 0
		if state in [1, 5] or float(j.shock) > 0.0:
			mood = 1
		if state == 1:
			turn = (float(j.age) * 14.0 * float(j.face)) if k.rule("yuvarla") else sin(k.clock * 26.0 + feet.y) * 0.16
			at.y -= absf(sin(k.clock * 18.0 + feet.x * 0.1)) * 5.0
			# Koşu çizgileri: nereye gittiği uzaktan belli olsun.
			for i in 3:
				var from := at - Vector2(j.dir) * (17.0 + 8.0 * i) + Vector2(j.dir.y, j.dir.x) * (i - 1) * 9.0
				k.draw_line(from, from - Vector2(j.dir) * 11.0, Color(1, 1, 1, 0.5 - 0.12 * i), 2.0)
		elif state == 3:
			turn = 0.25 * float(j.face)
			k.stamp("sb_sey", 4, at + Vector2(16.0 * float(j.face), 2), 0.36, Color.WHITE, 0.0, float(j.face) < 0.0)
		elif state == 2:
			at.y -= absf(sin(k.clock * 9.0 + feet.x)) * 4.0
			k.stamp("sb_sey", 3, at - Vector2(0, 25.0 + 3.0 * sin(k.clock * 8.0 + feet.x)), 0.24)
		if int(j.n) == k.GOLD:
			k.draw_circle(at, 26.0 + 3.0 * sin(k.clock * 10.0), Color(1, 0.85, 0.3, 0.35))
		var see_through: bool = int(j.n) == k.SHEET
		k.stamp("sb_yaratik", int(j.n) * 3 + mood, at, size, Color(tint, tint.a * (0.7 if see_through else 1.0)), turn, float(j.face) < 0.0)
		if light < 0.6 and mood == 0:
			var blink := 1.0 if fposmod(k.clock * 0.7 + float(j.uid) * 0.37, 2.3) > 0.1 else 0.0
			k.stamp("sb_yaratik", int(j.n) * 3 + 2, at, size, Color(1, 1, 1, blink * (1.0 - light)), turn, float(j.face) < 0.0)
		if int(j.n) == k.SLEEPER and state == 0:
			k.text(at + Vector2(13, -14.0 - 3.0 * sin(k.clock * 3.0)), "Z", 11, RetroUI.TEXT_LIGHT)
		if state == 1 and int(j.rooms) >= 3:
			k.text(at - Vector2(0, 20), "%d" % int(j.rooms), 9 + mini(6, int(j.rooms)), RetroUI.ACCENT_AMBER)


func _crew() -> void:
	for one: Dictionary in k.crew:
		if not k.held.is_empty() and int(k.held.get("uid", -1)) == int(one.uid):
			continue
		var at: Vector2 = k.koca.ride(one.at).at + _shake
		var near: bool = k.pad.aim.distance_to(one.at) < 24.0 and k.held.is_empty()
		if near:
			k.draw_arc(at, 25.0, 0, TAU, 28, RetroUI.ACCENT_AMBER, 3.0)
		elif k.huy.saved.has(5 - int(one.kind)):
			k.draw_arc(at, 24.0 + 2.0 * sin(k.clock * 7.0), 0, TAU, 26, Color(RetroUI.ACCENT_AMBER, 0.55 + 0.35 * sin(k.clock * 7.0)), 2.5)
		k.stamp("sb_simge", 18 + int(one.kind), at - Vector2(0, 3.0 * sin(k.clock * 4.0 + at.x) + 9.0 * float(one.beat)), 0.95 + 0.3 * float(one.beat), Color.WHITE, sin(k.clock * 3.0 + at.x) * 0.1)
		k.gauge(Rect2(at + Vector2(-14, 21), Vector2(28, 4)), clampf(1.0 - float(one.wait) / 5.0, 0.0, 1.0), RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- karışımların görüntüsü

func _acts(front: bool) -> void:
	for act: Dictionary in k.acts:
		var t: float = act.t
		if t < 0.0:
			continue
		var share := clampf(t / float(act.life), 0.0, 1.0)
		var at: Vector2 = act.at + _shake
		match str(act.kind):
			"kalp":
				if front:
					var beat := 1.0 - fposmod(t, 0.4) / 0.4
					k.stamp("sb_sey", 3, at - Vector2(0, 26), 0.9 + 0.5 * beat * beat, Color(1, 1, 1, minf(1.0, (1.0 - share) * 5.0)))
			"suru":
				if front:
					for i in 7:
						var off := Vector2(-float(act.way) * (i % 3) * 21.0, -34.0 + i * 9.0)
						k.draw_circle(at + off + Vector2(-float(act.way) * 26.0, 6), 9.0 + 4.0 * sin(t * 20.0 + i), Color(0.9, 0.88, 1.0, 0.35))
					for i in 7:
						var off := Vector2(-float(act.way) * (i % 3) * 21.0, -34.0 + i * 9.0 - absf(sin(t * 16.0 + i)) * 9.0)
						k.stamp("sb_yaratik", k.cast[i % k.cast.size()] * 3 + 1, at + off - Vector2(0, 10), 0.66, Color.WHITE, sin(t * 20.0 + i) * 0.2, float(act.way) < 0.0)
			"cee":
				if front:
					k.draw_arc(at, 230.0 * (1.0 - share) + 6.0, 0, TAU, 44, Color(Huy.TINT[3], 0.8), 3.0)
					k.text(at - Vector2(0, 40), "CEE...", 14 + int(10.0 * share))
			"hayran":
				if front:
					k.draw_circle(at - Vector2(0, 16), 25.0, Color(1.0, 0.55, 0.75, 0.25))
					k.stamp("sb_yaratik", 9, at - Vector2(0, 18.0 + 3.0 * absf(sin(t * 14.0))), 0.72, Color.WHITE, sin(t * 14.0) * 0.12, act.way.x < 0.0)
					k.stamp("sb_sey", 3, at - Vector2(0, 48.0 + 3.0 * sin(t * 9.0)), 0.34)
			"kutu":
				if front:
					var drop := maxf(0.0, 0.25 - t) * 500.0
					k.stamp("sb_sey", 2, at - Vector2(0, 15.0 + drop), 0.72, Color.WHITE, sin(t * (8.0 + 30.0 * share)) * 0.12)
			"siren":
				if front:
					k.draw_rect(Rect2(0, 22, 640, 338), Color(1.0, 0.2, 0.25, 0.16 + 0.12 * sin(t * 18.0)))
					k.stamp("sb_sey", 6, at - Vector2(0, 20), 1.1, Color.WHITE, sin(t * 26.0) * 0.18)
			"kavga":
				if front:
					var grow: float = 0.9 + 0.05 * act.load.size()
					k.stamp("sb_sey", 5, at - Vector2(0, 18), grow, Color.WHITE, t * 9.0)
					k.stamp("sb_sey", 5, at - Vector2(0, 18), grow * 0.7, Color.WHITE, -t * 13.0)
					k.text(at - Vector2(0, 30.0 + 24.0 * grow), "%d" % act.load.size(), 14, Huy.TINT[2])
			"gece":
				if front:
					k.text(Vector2(320, 190), "SAKLANMAYAN EBE!", 18, Huy.TINT[3])
			"priz":
				if front:
					var spark := PackedVector2Array([at])
					for i in 6:
						spark.append(at + Vector2(16.0 * (i + 1), sin(k.clock * 70.0 + i * 2.4) * 15.0))
					k.draw_polyline(spark, Color("ffe27a"), 4.0)
					k.draw_polyline(spark, RetroUI.TEXT_LIGHT, 1.5)
					k.stamp("sb_sey", 14, at, 0.75, Color.WHITE, sin(t * 50.0) * 0.12)


func _finale() -> void:
	var t: float = k.finale.t
	match int(k.finale.kind):
		0:
			var x := 320.0 + 210.0 * sin(t * 2.4)
			var hop := absf(sin(t / 0.45 * PI))
			k.draw_set_transform(Vector2(x, 292), 0.0, Vector2(1.0, 0.3))
			k.draw_circle(Vector2.ZERO, 88.0, Color(RetroUI.INK_BLACK, 0.4))
			k.draw_set_transform(Vector2.ZERO)
			k.stamp("sb_sey", 11, Vector2(x, 196.0 - 26.0 * hop) + _shake, 3.2, Color.WHITE, sin(t / 0.45 * PI) * 0.1, cos(t * 2.4) < 0.0)
		1:
			k.stamp("sb_sey", 12, Vector2(320, 186) + _shake, 2.2 + 0.12 * sin(t * 14.0), Color.WHITE, sin(t * 9.0) * 0.05)
			for i in 3:
				k.draw_arc(Vector2(320, 158), 380.0 * fposmod(t * 0.9 + i / 3.0, 1.0) + 4.0, 0, TAU, 48, Color(1.0, 0.35, 0.4, 0.55), 4.0)
		_:
			var x: float = k.sun_at(t)
			for i in 4:
				k.draw_rect(Rect2(x - 26.0 + i * 7.0, 22, 7, 338), Color(1.0, 0.95, 0.6, 0.12 + 0.12 * i))
			k.stamp("sb_sey", 13, Vector2(x, 96) + _shake, 1.7, Color.WHITE, t * 1.4)


# ---------------------------------------------------------------- el, öğretme, gösterge

func _arrow(at: Vector2, way: Vector2, tint: Color) -> void:
	var tip := at + way * (17.0 + 3.0 * sin(k.clock * 12.0))
	var side := way.orthogonal()
	k.draw_line(at, tip, RetroUI.INK_BLACK, 8.0)
	k.draw_colored_polygon(PackedVector2Array([tip + way * 13.0, tip + side * 10.0, tip - side * 10.0]), RetroUI.INK_BLACK)
	k.draw_line(at, tip, tint, 4.0)
	k.draw_colored_polygon(PackedVector2Array([tip + way * 9.0, tip + side * 6.5, tip - side * 6.5]), tint)


func _aim() -> void:
	var at: Vector2 = k.pad.aim
	if k.held.is_empty():
		var best: Dictionary = {}
		var gap := 34.0
		for j: Dictionary in k.beasts:
			var off: float = at.distance_to(k.body(j)) / maxf(1.0, float(j.size) * 0.8)
			if int(j.state) < 5 and off < gap:
				gap = off
				best = j
		if k.koca.on and k.koca.phase == "otur" and at.distance_to(k.koca.spot()) < 66.0:
			k.draw_arc(k.koca.spot() + _shake, 74.0 + 3.0 * sin(k.clock * 8.0), 0, TAU, 44, k.koca.PALE, 4.0)
		elif not best.is_empty() and k.finale.is_empty() and not k.koca.riding():
			k.draw_arc(k.body(best) + _shake, 22.0 * float(best.size), 0, TAU, 28, Color(Huy.TINT[k.temper(best.n)], 0.95), 3.0)
		k.stamp("sb_sey", 0, at + Vector2(5, 9), 0.42)
		return
	if k.held.has("cam"):
		for one: Dictionary in k.crew:
			if int(one.uid) != int(k.held.uid) and int(one.kind) + int(k.held.cam) == 5:
				k.draw_arc(one.at + _shake, 30.0 + 4.0 * sin(k.clock * 9.0), 0, TAU, 30, RetroUI.ACCENT_AMBER, 4.0)
		k.stamp("sb_simge", 18 + int(k.held.cam), at, 1.15, Color.WHITE, sin(k.clock * 16.0) * 0.1)
		return
	var t: int = k.held.t
	var over: Dictionary = {}
	for show: Dictionary in k.shows:
		if int(show.kind) < 0 and not show.copy and show.at.distance_to(at) < 34.0:
			over = show
			break
	if not over.is_empty():
		var kind := Huy.pair(over.parts[0], t)
		k.draw_arc(over.at + _shake - Vector2(0, 14), 40.0 + 4.0 * sin(k.clock * 10.0), 0, TAU, 36, RetroUI.ACCENT_AMBER, 4.0)
		k.text(over.at - Vector2(0, 62), Huy.name_of(Huy.entry_of(kind)), 14)
		if kind < 6 and not kind in k.huy.saved:
			k.gauge(Rect2(over.at - Vector2(30, 56), Vector2(60, 5)), float(k.huy.glue[kind]) / Huy.GLUE, RetroUI.ACCENT_AMBER)
			for g in Huy.GLUE:
				var dot: Vector2 = over.at + Vector2((g - (Huy.GLUE - 1) * 0.5) * 8.0, -47.0)
				k.draw_circle(dot, 2.3, RetroUI.INK_BLACK)
				k.draw_circle(dot, 1.5, RetroUI.ACCENT_AMBER if g < int(k.huy.glue[kind]) else Color("5c5574"))
	elif k.HOUSE.has_point(at):
		# Bırakırsan ne olacak: ok kaçar, kalp gelir, yumruk vurur, kutu saklanır.
		if not k.wild():
			var room: Rect2 = k.space(k.cell(at))
			k.draw_rect(Rect2(room.position + _shake, room.size).grow(-3), Color(Huy.TINT[t], 0.8), false, 3.0)
		var sum := 0
		for j: Dictionary in k.beasts:
			if int(j.state) != 0 or not k.sees(at, j):
				continue
			var where: Vector2 = k.body(j) + _shake
			sum += k.forecast(j, t, [k.held.who], at)
			match k.answer(j, t, [k.held.who]):
				"kac":
					_arrow(where, Vector2(k.away(at, j.at)), RetroUI.TEXT_LIGHT if int(j.n) == int(k.held.who) else Huy.TINT[t])
				"gel":
					k.stamp("sb_sey", 3, where - Vector2(0, 24), 0.3)
				"vur":
					k.stamp("sb_sey", 4, where - Vector2(0, 24), 0.34)
				"saklan":
					k.stamp("sb_sey", 2, where - Vector2(0, 24), 0.32)
		# Kaç oda koşacaklar: en iyi yeri ararken sayı elinin üstünde değişir.
		if sum > 0 and not k.wild():
			k.text(at - Vector2(0, 32), "%d ODA" % sum, 11 + mini(9, sum / 2), RetroUI.ACCENT_AMBER)
	_screen([t], [k.held.who], at, 0.85)
	if k.held.get("koca", false):
		k.koca.shades(at + Vector2(0, -2), 0.5)


## İlk derste bir el yaratığı tutar, yanına bırakır.
func _teach() -> void:
	if k.guided() or k.huy.runs > 14 or not k.finale.is_empty() or k.wild():
		return
	if k.huy.runs < 6:
		if k.held.is_empty() and k.shows.is_empty() and not k.beasts.is_empty():
			var from: Vector2 = k.body(k.beasts[0])
			var land: Rect2 = k.ground(k.cell(k.beasts[0].at))
			var to := Vector2(land.position.x - 2.0, from.y)
			var share := smoothstep(0.7, 1.7, fposmod(k.clock, 2.6))
			var spot := from.lerp(to, share)
			k.draw_dashed_line(from, to, RetroUI.TEXT_LIGHT, 3.0, 8.0)
			if share > 0.0:
				_screen([k.temper(k.beasts[0].n)], [k.beasts[0].n], spot, 0.6)
			k.stamp("ust_sey", 3, spot + Vector2(15, 20), 0.6 if share > 0.0 else 0.75)
			k.text(Vector2(320, 214), "YARATIĞI TUT, YANINA BIRAK", 14)
		elif not k.held.is_empty():
			k.text(Vector2(320, 214), "OKLAR NEREYE KAÇACAĞINI GÖSTERİR. BIRAK!", 13)
		else:
			k.text(Vector2(320, 214), "KENDİNİ GÖRDÜ!", 16)
	else:
		k.text(Vector2(320, 214), "UZAK KAPIYA KOŞTUR: ÇOK ODA, ÇOK PARA", 13)


func _panel() -> void:
	var room := Rect2(8, 26, 92, 8)
	k.gauge(room, clampf(float(k.night_out) / k.NIGHT, 0.0, 1.0), Color("ffb03a"))
	k.text(room.position + Vector2(46, 7), "GECE %d  %s" % [k.nights + 1, k.THEMES[_theme()]], 8, RetroUI.TEXT_LIGHT, true, 2)
	for i: int in k.huy.opened():
		var at := Vector2(20.0 + 27.0 * i, 344.0)
		k.stamp("sb_simge", 14 + i if k.huy.evolved[i] else i, at - Vector2(0, 4), 0.55)
		k.gauge(Rect2(at + Vector2(-11, 9), Vector2(22, 4)), k.huy.share(i), Huy.TINT[i])
		for n: int in k.huy.rank(i):
			k.draw_circle(at + Vector2(-6 + n * 6, -18), 2.4, RetroUI.INK_BLACK)
			k.draw_circle(at + Vector2(-6 + n * 6, -18), 1.6, RetroUI.ACCENT_AMBER)
	# Flaş hazır mı?
	var ready: bool = k.flash_wait <= 0.0
	k.stamp("sb_sey", 7, Vector2(620, 340), 0.36 + (0.05 * sin(k.clock * 5.0) if ready else 0.0), Color(1, 1, 1, 1.0 if ready else 0.35))
	if not ready:
		k.gauge(Rect2(606, 352, 28, 4), 1.0 - k.flash_wait / 5.0, Color("fff6c0"))
	if int(k.shot.hits) > 2 and _halo > 0.0:
		k.text(Vector2(320, 346), "%d KAÇTI" % int(k.shot.hits), 14 + int(5.0 * _hop), Color(RetroUI.ACCENT_AMBER, minf(1.0, _halo * 2.0)))
