class_name W3BossCizim
extends Node2D
## Boss'un görünüşü: kesik ve bantlı pencere, delirdikçe kayan şeritler, son formun kablolu ekran kafası, konuşması ve makas çizgisi. Oyun kuralı içermez.
## Gövde bu düğümde, konuşma, nişan çizgisi ve yönerge oyuncunun da önünde duran _over'da çizilir. Uçan şeyler W3BossCizimSaldiri'dadır.

const FONT := W3Fx.FONT
const EDGE := Color("f3efff")
const TAPE := Color("e8c98a")
## Son formda ekranın kendisi de yırtılır: satırlar kayar, renkler ayrılır. Parlaklık değişmez (göze çakmaz).
const TEAR := "shader_type canvas_item; render_mode unshaded; uniform sampler2D view : hint_screen_texture, filter_nearest, repeat_disable; uniform float power; uniform float beat; float dice(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); } void fragment() { vec2 at = SCREEN_UV; float row = floor(at.y * 45.0); float far = step(1.0 - power * 0.26, dice(vec2(row, beat))) * (dice(vec2(beat, row)) - 0.5) * 0.06 * power; float gap = 0.0045 * power; COLOR = vec4(texture(view, at + vec2(far + gap, 0.0)).r, texture(view, at + vec2(far, 0.0)).g, texture(view, at + vec2(far - gap, 0.0)).b, 1.0); COLOR.gb *= 1.0 - 0.4 * power * smoothstep(0.25, 0.75, distance(at, vec2(0.5))); }"
## Kabloların kafadaki yeri.
const ROOTS: Array[Vector2] = [Vector2(-22, 22), Vector2(-13, 25), Vector2(-4, 26), Vector2(5, 26), Vector2(14, 25), Vector2(23, 21)]

var boss: W3Boss
var game: W3Game
var _over := Node2D.new()
var _glow: PointLight2D
var _shots: W3BossCizimSaldiri
var _dice := RandomNumberGenerator.new()
var _clock := 0.0
var _veil := 0.0
var _seen_move := W3Boss.Move.OPEN
var _since := 0.0
## Kayan şeritler: {y, high, dx, tint}; kısa aralıklarla yenilenir.
var _bands: Array[Dictionary] = []
var _next_band := 0.0
var _tips: Array[Vector2] = []
var _tear := ColorRect.new()


func setup(to: W3Boss) -> void:
	boss = to
	game = to.game
	_shots = W3BossCizimSaldiri.new(to, self)
	material = W3Art.bright()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_over.material = W3Art.bright()
	_over.z_index = 50
	_over.draw.connect(_draw_over)
	add_child(_over)
	var tear := ShaderMaterial.new()
	tear.shader = Shader.new()
	tear.shader.code = TEAR
	_tear.material = tear
	_tear.size = Vector2(1500, 900)
	_tear.z_index = 55
	_tear.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tear.visible = false
	add_child(_tear)
	_glow = W3Art.lamp(Color("9a8cff"), 170.0, 0.8)
	add_child(_glow)
	for root in ROOTS:
		_tips.append(boss.position + root + Vector2(0, 30))


## Bozulmanın gücü (0-1).
func _broken() -> float:
	return clampf((boss.fury() - 0.65) / 1.7, 0.0, 1.0)


# Nişanda oyunun saati yavaşlar; çizgi ve titreşim gerçek süreyle akar.
func _process(delta: float) -> void:
	_clock += delta
	_since += delta
	if boss.move != _seen_move:
		_seen_move = boss.move
		_since = 0.0
	_veil = move_toward(_veil, 1.0 if boss.aiming or boss.move in [W3Boss.Move.LAST, W3Boss.Move.CUT] else 0.0, delta * 7.0)
	_glow.color = [Color("9a8cff"), Color("ffa36a"), Color("ff4a4a")][boss.page]
	_next_band -= delta
	if _next_band <= 0.0:
		_next_band = randf_range(0.05, 0.14)
		_bands.clear()
		var power := _broken()
		if randf() < power * 1.2:
			for i in 1 + int(power * 3.0):
				_bands.append({"y": randf_range(-0.5, 0.45), "high": randf_range(0.04, 0.16), "dx": randf_range(-16.0, 16.0) * (0.4 + power)})
	for i in _tips.size():
		var goal := boss.position + ROOTS[i].rotated(boss.tilt) + Vector2(ROOTS[i].x * 0.7 + 8.0 * sin(_clock * (3.0 + i) + i), 26.0 + 5.0 * sin(_clock * 5.0 + i * 2.0))
		_tips[i] = _tips[i].lerp(goal, 1.0 - exp(-8.0 * delta))
	_tick_tear()
	queue_redraw()
	_over.queue_redraw()


func _tick_tear() -> void:
	var power := boss.shock + (0.1 + 0.16 * boss.heat() if boss.page == 2 else 0.0)
	# Nişan alırken ve son kesikte ekran okunaklı kalır.
	if boss.aiming or boss.bare() or boss.move == W3Boss.Move.CUT:
		power *= 0.25
	_tear.visible = power > 0.04 and SettingsManager.get_value(&"flash")
	_tear.position = -_tear.size * 0.5
	var paint: ShaderMaterial = _tear.material
	paint.set_shader_parameter("power", minf(1.0, power))
	paint.set_shader_parameter("beat", floorf(_clock * 13.0))


func _here() -> Vector2:
	return -boss.position


func _draw() -> void:
	var here := _here()
	var pit := Rect2(game.arena.data.area.position + here, game.arena.data.area.size)
	if _veil > 0.0:
		draw_rect(pit, Color(Color("120c28"), 0.55 * _veil))
	if boss.page == 2 and not boss.bare():
		_draw_madness(pit)
	if boss.move == W3Boss.Move.SLAM and not boss._down:
		var area := boss.box()
		draw_rect(Rect2(Vector2(area.position.x, boss.ground() - 4.0) + here, Vector2(area.size.x, 4)), Color(RetroUI.ACCENT_RED, 0.35 + 0.5 * clampf(boss.clock / 1.6, 0.0, 1.0) * float(fmod(_clock, 0.16) < 0.1)))
	elif boss.move == W3Boss.Move.DRAG and boss.clock < 0.95:
		for i in 5:
			var x := fmod(_clock * 150.0 + i * 60.0, 300.0) - 150.0
			var way := boss._drag_way
			draw_colored_polygon(PackedVector2Array([Vector2(-way * x, -20) * Vector2(-1, 1), Vector2(way * x + way * 20.0, 0), Vector2(way * x, 20)]), Color(RetroUI.ACCENT_RED, 0.55))
	for chunk in boss.chunks:
		_draw_chunk(chunk)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if boss.page == 2:
		_draw_dash()
		_draw_head()
	else:
		_draw_body()
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_shots.draw(here, _clock)
	for item in boss.boxes:
		var spot: Vector2 = item.at + here + Vector2(0, 3.0 * sin(_clock * 3.0 + item.at.x))
		W3Art.stamp(self, "boss_robot", item.pick, spot)
		draw_rect(Rect2(spot - Vector2(26, 26), Vector2(52, 52)), Color(Color("8db8ff"), 0.5 + 0.5 * sin(_clock * 6.0)), false, 2.0)


# ---------------------------------------------------------------- pencere

func _paint(part: Dictionary, poly: PackedVector2Array, where: Transform2D, tint: Color) -> void:
	var page := W3Art.texture("boss_pencere")
	var uv := PackedVector2Array()
	for point in poly:
		uv.append(Vector2((float(part.page) + clampf(point.x / W3Boss.SIZE.x + 0.5, 0.0, 1.0)) / 3.0, clampf(point.y / W3Boss.SIZE.y + 0.5, 0.0, 1.0)))
	draw_set_transform_matrix(where)
	draw_colored_polygon(poly, tint, uv, page)


func _draw_part(part: Dictionary, where: Transform2D, tint: Color, bands: bool) -> void:
	var poly: PackedVector2Array = part.poly
	_paint(part, poly, where, tint)
	# Kesik kenar kâğıt gibi beyaz, dış kenar mürekkep.
	var half := W3Boss.SIZE * 0.5 - Vector2.ONE * 0.4
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		if a.distance_squared_to(b) < 0.5:
			continue
		var rim := absf(a.x) > half.x and absf(b.x) > half.x and a.x * b.x > 0.0 or absf(a.y) > half.y and absf(b.y) > half.y and a.y * b.y > 0.0
		draw_line(a, b, RetroUI.INK_BLACK, 3.0 if not rim else 1.6)
		if not rim:
			draw_line(a, b, EDGE, 1.4)
	if not bands:
		return
	for band in _bands:
		var strip := W3BossGovde.clip(W3BossGovde.clip(poly, Vector2(0, band.y * W3Boss.SIZE.y), Vector2.DOWN), Vector2(0, (band.y + band.high) * W3Boss.SIZE.y), Vector2.UP)
		if strip.size() >= 3 and W3BossGovde.area(strip) > 8.0:
			_paint(part, strip, where * Transform2D(0.0, Vector2(band.dx + 2.0, 0)), Color(0.4, 1.4, 1.5, 0.7))
			_paint(part, strip, where * Transform2D(0.0, Vector2(band.dx, 0)), Color(1.25, 1.0, 1.05))


func _draw_body() -> void:
	var turn := Transform2D(boss.tilt, Vector2.ZERO)
	var shift := Transform2D.IDENTITY
	if boss.move == W3Boss.Move.OPEN and boss.page == 0:
		var t := clampf(_since / 0.4, 0.0, 1.0)
		var k := 1.0 - pow(1.0 - t, 3.0) + 0.12 * sin(t * PI)
		shift = Transform2D(0.0, Vector2(k, clampf(k * 1.4 - 0.4, 0.04, 1.2)), 0.0, Vector2.ZERO)
	elif boss.move == W3Boss.Move.SLAM and boss.clock > 0.65 and not boss._down:
		shift = Transform2D(0.0, Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5)))
	elif boss.move in [W3Boss.Move.STUCK, W3Boss.Move.CUT, W3Boss.Move.TURN]:
		shift = Transform2D(0.0, Vector2(roundf(sin(_clock * 40.0)) * (0.8 if boss.move == W3Boss.Move.STUCK else 1.8), 0))
	var tint := Color(1.9, 1.9, 1.9) if boss.flash > 0.0 else (Color(1.14, 1.14, 1.2) if boss.glint > 0.0 else Color.WHITE)
	for ghost in boss.ghosts:
		for part in boss.parts:
			_paint(part, part.poly, Transform2D(0.0, ghost.at + _here()) * (part.xf as Transform2D), Color(0.6, 0.8, 1.0, 0.4 * ghost.left / ghost.full))
	for part in boss.parts:
		_draw_part(part, turn * shift * (part.xf as Transform2D), tint, true)
	draw_set_transform_matrix(turn * shift)
	_draw_scars()
	_draw_bust(tint)
	for tape in boss.tapes:
		draw_set_transform_matrix(turn * Transform2D(tape.rot, tape.at))
		draw_rect(Rect2(-tape.wide * 0.5 - 1, -5, tape.wide + 2, 10), Color(RetroUI.INK_BLACK, 0.6))
		draw_rect(Rect2(-tape.wide * 0.5, -4, tape.wide, 8), Color(TAPE, 0.92))
		for i in 3:
			draw_line(Vector2(-tape.wide * 0.3 + i * tape.wide * 0.3, -4), Vector2(-tape.wide * 0.3 + i * tape.wide * 0.3 + 3, 4), Color("cfa964"), 1.0)


# Dövüşte üstünden geçen çizgiler çatlak bırakır.
func _draw_scars() -> void:
	for scar in boss.scars:
		for part in boss.parts:
			var home := (part.xf as Transform2D).affine_inverse()
			for piece in Geometry2D.intersect_polyline_with_polygon(home * PackedVector2Array([scar.a, scar.b]), part.poly):
				draw_line(piece[0], piece[piece.size() - 1], RetroUI.INK_BLACK, 3.0)
				draw_line(piece[0], piece[piece.size() - 1], Color("ffffff"), 1.0)


func _pose() -> int:
	match boss.move:
		W3Boss.Move.CAST, W3Boss.Move.OPEN:
			return 4 if boss.page == 0 else 7
		W3Boss.Move.SLAM, W3Boss.Move.DRAG:
			return 2 if not boss._down else 7
		W3Boss.Move.STUCK:
			return 5
		W3Boss.Move.CUT, W3Boss.Move.TURN:
			return 6
	if boss.flash > 0.0:
		return 6
	return int(_clock * 3.0) % 2 if boss.page == 0 else [0, 2, 1, 7][int(_clock * 4.0) % 4]


# Sihirbaz pencereden bel boyu sarkar.
func _draw_bust(tint: Color) -> void:
	var page := W3Art.texture("sihirbaz")
	var cell := W3Art.cell("sihirbaz", _pose())
	var spot := Vector2(-cell.size.x * W3Art.PX * 0.5, -44.0 + 1.5 * sin(_clock * 2.4))
	_draw_rows(page, Rect2(cell.position, Vector2(cell.size.x, 118.0)), spot, tint, 1.0 if boss.face > 0 else -1.0)


# Resmi satır satır çizer; bozulma şeritleri yana kayar, kenarında renk ayrılır.
func _draw_rows(page: Texture2D, cell: Rect2, spot: Vector2, tint: Color, way := 1.0) -> void:
	var size := cell.size * W3Art.PX
	var split := 3.0 * _broken() if not _bands.is_empty() else 0.0
	if split > 0.6:
		draw_texture_rect_region(page, Rect2(spot - Vector2(split, 0), Vector2(size.x * way, size.y)), cell, Color(0.2, 1.3, 1.5, 0.55))
		draw_texture_rect_region(page, Rect2(spot + Vector2(split, 0), Vector2(size.x * way, size.y)), cell, Color(1.6, 0.2, 0.3, 0.55))
	draw_texture_rect_region(page, Rect2(spot, Vector2(size.x * way, size.y)), cell, tint)
	for band in _bands:
		var from := roundf(cell.size.y * (band.y + 0.5))
		var high := minf(roundf(cell.size.y * band.high), cell.size.y - from)
		if high >= 2.0:
			draw_texture_rect_region(page, Rect2(spot + Vector2(band.dx * 0.7, from * W3Art.PX), Vector2(size.x * way, high * W3Art.PX)), Rect2(cell.position + Vector2(0, from), Vector2(cell.size.x, high)), Color(1.3, 1.05, 1.1))


func _draw_chunk(chunk: Dictionary) -> void:
	var where := Transform2D(0.0, _here()) * boss.chunk_pose(chunk)
	var area := boss.chunk_box(chunk)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var high := clampf(1.0 - (boss.ground() - area.end.y) / 160.0, 0.2, 1.0)
	draw_rect(Rect2(Vector2(chunk.at.x, boss.ground()) + _here() - Vector2(area.size.x * 0.4 * high, 1), Vector2(area.size.x * 0.8 * high, 2)), Color(0, 0, 0, 0.35))
	var walks: bool = chunk.wild and chunk.state != "fall"
	if walks:
		_draw_legs(area, chunk)
	var tint := Color(1.9, 1.9, 1.9) if chunk.hit > 0.29 else Color.WHITE
	if chunk.state == "lie":
		tint.a = clampf((W3Boss.LIE - chunk.age) * 1.5, 0.0, 1.0)
	for part: Dictionary in chunk.parts:
		_draw_part(part, where * (part.xf as Transform2D), tint, false)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if walks:
		var eye: Vector2 = Vector2(area.get_center().x, area.position.y + minf(12.0, area.size.y * 0.35)) + _here()
		var look := signf(game.player.position.x - chunk.at.x) * 1.5
		for side: float in [-1.0, 1.0]:
			draw_circle(eye + Vector2(side * 6.0, 0), 5.6, RetroUI.INK_BLACK)
			draw_circle(eye + Vector2(side * 6.0, 0), 4.6, Color("ffd9d0"))
			draw_circle(eye + Vector2(side * 6.0 + look, 0.6), 2.1, Color("b01028"))


func _draw_legs(area: Rect2, chunk: Dictionary) -> void:
	var base := Vector2(area.get_center().x, area.end.y - 2.0) + _here()
	var wide := clampf(area.size.x * 0.36, 8.0, 46.0)
	var long := W3Boss.LEGS + 2.0
	for i in 6:
		var x := lerpf(-wide, wide, i / 5.0)
		var step := sin(_clock * 17.0 + i * 1.9)
		var hip := base + Vector2(x, 0)
		var foot := base + Vector2(x + step * 5.0, long - maxf(0.0, -step) * 4.0)
		if chunk.state == "leap":
			foot = hip + Vector2(step * 7.0, long + 2.0)
		var knee := (hip + foot) * 0.5 + Vector2(signf(x) * 4.0, -2.0)
		draw_polyline(PackedVector2Array([hip, knee, foot]), RetroUI.INK_BLACK, 4.0)
		draw_polyline(PackedVector2Array([hip, knee, foot]), Color("a8683a"), 1.8)


# ---------------------------------------------------------------- son form

func _face() -> int:
	match boss.move:
		W3Boss.Move.STUCK:
			return 6 if fmod(_clock, 1.4) < 0.9 else 5
		W3Boss.Move.LAST, W3Boss.Move.DYING:
			return 6 if fmod(_clock, 1.6) < 0.9 else 0
		W3Boss.Move.TURN, W3Boss.Move.OPEN:
			return 7 if fmod(_clock, 0.7) < 0.12 else 2 + int(_clock * 9.0) % 2
		W3Boss.Move.DASH:
			return 2
	if fmod(_clock * 1.7, 2.3) < 0.09:
		return 7
	if boss.speech.get("text", "").begins_with("HAHA"):
		return 4
	if not boss.speech.is_empty() and boss.speech.age < 1.3:
		return 2 + int(_clock * 10.0) % 2
	return 1 if boss.heat() > 0.5 or boss.flash > 0.0 else 0


func _draw_head() -> void:
	var page := W3Art.texture("boss_kafa")
	var cell := W3Art.cell("boss_kafa", _face())
	var size := cell.size * W3Art.PX
	for i in boss.ghosts.size():
		var ghost := boss.ghosts[i]
		draw_texture_rect_region(page, Rect2(ghost.at + _here() - size * 0.5, size), cell, Color([Color(0.2, 1.5, 1.7), Color(1.8, 0.3, 0.9), Color(1.7, 1.4, 0.2)][i % 3], 0.6 * ghost.left / ghost.full))
	for i in ROOTS.size():
		_draw_root(ROOTS[i].rotated(boss.tilt), _tips[i] + _here(), W3BossCizimSaldiri.CABLES[i])
	var shiver := Vector2.ZERO
	if boss.move in [W3Boss.Move.TURN, W3Boss.Move.LAST, W3Boss.Move.CAST]:
		shiver = Vector2(roundf(sin(_clock * 46.0)), roundf(sin(_clock * 39.0)))
	var grow := 1.0
	if boss.move == W3Boss.Move.TURN:
		grow = 1.0 + 0.5 * sin(clampf(_since / 0.5, 0.0, 1.0) * PI)
	draw_set_transform(shiver, boss.tilt, Vector2.ONE * grow)
	_draw_rows(page, cell, -size * 0.5, Color(1.9, 1.9, 1.9) if boss.flash > 0.0 else (Color(1.2, 1.15, 1.15) if boss.glint > 0.0 else Color.WHITE))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if boss.move == W3Boss.Move.DYING:
		var way := Vector2.from_angle(boss._end_angle)
		draw_line(-way * 420.0, way * 420.0, Color.WHITE, 5.0 * clampf(1.0 - boss.clock, 0.1, 1.0))


func _draw_root(from: Vector2, to: Vector2, tint: Color) -> void:
	var points := PackedVector2Array()
	var knee := from + Vector2((to.x - from.x) * 0.1, (to.y - from.y) * 0.7 + 8.0)
	for i in 7:
		var t := i / 6.0
		points.append(from.lerp(knee, t).lerp(knee.lerp(to, t), t))
	draw_polyline(points, RetroUI.INK_BLACK, 5.0)
	draw_polyline(points, tint, 2.8)
	draw_circle(to, 2.6, RetroUI.INK_BLACK)
	draw_circle(to, 1.6, Color("ffe9b0") if fmod(_clock + from.x, 0.5) < 0.1 else tint.darkened(0.3))


# Atılmanın yolu.
func _draw_dash() -> void:
	if boss.dash.is_empty() or boss.dash.go:
		return
	var from: Vector2 = boss.dash.from + _here()
	var to: Vector2 = boss.dash.to + _here()
	var way := (to - from).normalized()
	var side := way.orthogonal() * 20.0
	var fixed: bool = boss.dash.left <= 0.24
	draw_colored_polygon(PackedVector2Array([from + side, to + side, to - side, from - side]), Color(RetroUI.ACCENT_RED, 0.42 if fixed else 0.16))
	draw_line(from + side, to + side, RetroUI.ACCENT_RED, 1.5)
	draw_line(from - side, to - side, RetroUI.ACCENT_RED, 1.5)


# Arkadaki duvarda büyüyüp sönen çığlıklar; yavaş söner, göze çakmaz.
func _draw_madness(pit: Rect2) -> void:
	draw_rect(pit, Color(0.42, 0.0, 0.07, 0.34 + 0.2 * boss.heat() + 0.05 * sin(_clock * 2.0)))
	const WALL := ["YENEMZ", "OLAMAZ", "ÇÖP", "İZİN VERMİYORUM", "KESME", "SİL"]
	for i in 6:
		var t := fmod(_clock * 0.42 + i * 0.37, 1.0)
		var turn := int(_clock * 0.42 + i * 0.37)
		var size := 26 + (i * 7 + turn * 5) % 26
		var words: String = WALL[(i + turn) % 6]
		var spot := pit.position + Vector2(20.0 + float((i * 211 + turn * 97) % 480), 62.0 + float((i * 53 + turn * 31) % 150))
		var power := sin(t * PI) * (0.1 + 0.16 * boss.heat())
		draw_string(FONT, spot + Vector2(-2, 0), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.2, 0.9, 1.0, power * 0.7))
		draw_string(FONT, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.15, 0.25, power))


# ---------------------------------------------------------------- konuşma, nişan çizgisi

func _draw_over() -> void:
	var here := _here()
	for line in boss.lines:
		var k: float = clampf(line.left / 0.42, 0.0, 1.0)
		var way: Vector2 = (line.to - line.from).normalized()
		var side := way.orthogonal() * (7.0 * k + 0.4)
		var mid: Vector2 = (line.from + line.to) * 0.5 + here
		_over.draw_colored_polygon(PackedVector2Array([line.from + here, mid + side, line.to + here, mid - side]), Color(1, 1, 1, minf(1.0, k * 2.0)))
	if not boss.speech.is_empty():
		_draw_speech()
	if boss.lesson == 1 and not boss.aiming and not boss.shots.is_empty():
		var guide := boss.guide_line()
		_dashes(guide[0] + here, guide[1] + here, Color.WHITE)
		var t := fmod(_clock * 0.55, 1.0)
		_draw_mouse(guide[0].lerp(guide[1], clampf(t * 1.4, 0.0, 1.0)) + here + Vector2(10, 8), t < 0.75)
	if boss.move == W3Boss.Move.LAST and not boss.aiming and boss.clock > 0.9:
		_dashes(Vector2(0, -84), Vector2(0, 40), Color.WHITE)
	if boss.aiming:
		_draw_aim(boss.aim_from + here, boss.mouse + here)


func _draw_aim(from: Vector2, to: Vector2) -> void:
	if not boss._patient():
		_over.draw_arc(to, 15.0, -PI * 0.5, -PI * 0.5 + TAU * boss.aim_left(), 28, Color(1, 1, 1, 0.8), 2.0)
	if from.distance_to(to) < 14.0:
		_over.draw_circle(from, 3.0, Color.WHITE)
		_say(_over, from - Vector2(0, 14), "ÇEK", Color.WHITE, 11)
		return
	var way := (to - from).normalized()
	if boss.move == W3Boss.Move.LAST:
		_dashes(from - way * 60.0, to + way * 60.0, RetroUI.ACCENT_RED)
		return
	if boss.move == W3Boss.Move.CUT:
		_draw_window_plan(from, to, way)
		return
	var found := boss.hits(boss.aim_from, boss.mouse)
	var count: int = found.shots.size() + found.chunks.size()
	var tint := Color.WHITE if count > 0 or found.body else Color("ff6a5a")
	for shot: Dictionary in found.shots:
		if shot.kind == "kablo":
			_over.draw_line(shot.from + _here(), shot.at + _here(), Color(1, 1, 1, 0.8), 2.0)
			continue
		var area := boss.shot_box(shot)
		area = Rect2(area.position + _here(), area.size).grow(4.0 + 1.5 * sin(_clock * 12.0))
		_over.draw_rect(area, Color(Color("ffd35a"), 0.25))
		_over.draw_rect(area, Color("ffd35a"), false, 2.0)
	for chunk: Dictionary in found.chunks:
		_over.draw_arc(chunk.at + _here(), 26.0, 0, TAU, 24, Color("ffd35a"), 2.0)
	if found.body:
		_over.draw_arc(Vector2.ZERO, 34.0 + 2.0 * sin(_clock * 12.0), 0, TAU, 28, Color("ff8b7a"), 2.5)
	_dashes(from, to, tint)
	W3Art.stamp(_over, "boss_makas", 1, to + way * 10.0, W3Art.PX * 1.4)
	if count > 0:
		_say(_over, to - Vector2(0, 32), str(count), Color("ffd35a"), 14 + mini(12, count * 3))
		_say(_over, to - Vector2(0, 19), "x%.1f" % W3Boss.bonus(count), tint, 10)
	elif found.body:
		_say(_over, to - Vector2(0, 20), "BOSS", Color("ff8b7a"), 12)


func _draw_window_plan(from: Vector2, to: Vector2, way: Vector2) -> void:
	var plan := boss.split(boss.aim_from, boss.mouse)
	var able: bool = plan.share >= 0.006
	var where := Transform2D(boss.tilt, Vector2.ZERO)
	for part: Dictionary in plan.drop:
		_over.draw_set_transform_matrix(where * (part.xf as Transform2D))
		_over.draw_colored_polygon(part.poly, Color(Color("ffd35a"), 0.34 + 0.14 * sin(_clock * 12.0)))
	_over.draw_set_transform_matrix(Transform2D.IDENTITY)
	var tint := Color.WHITE if able else Color("ff6a5a")
	_dashes(from - way * 330.0, to + way * 330.0, Color(tint, 0.55))
	_dashes(from, to, tint)
	W3Art.stamp(_over, "boss_makas", 1, to + way * 10.0, W3Art.PX * 1.4)
	_say(_over, to - Vector2(0, 24), "%%%d" % roundi(plan.share * 100.0) if able else "PENCEREDEN GEÇİR", tint, 17 if able else 10)


# Kameranın gördüğü en sol ve en sağ yer (dünya); sağda derinlik cetveli için pay kalır.
func _sides() -> Vector2:
	var view := get_canvas_transform().affine_inverse() * Rect2(Vector2.ZERO, get_viewport_rect().size)
	return Vector2(view.position.x + 6.0, view.end.x - 20.0)


# İlk formda düzgün bir iletişim kutusu, ikincide yamuk, sonuncuda kutusuz çığlık.
func _draw_speech() -> void:
	var words: String = boss.speech.text
	var shown := words.substr(0, int(boss.speech.age * 34.0) + 1)
	var fade := clampf(boss.speech.left * 4.0, 0.0, 1.0)
	_dice.seed = int(_clock / 0.09)
	if boss.speech.loud and boss.page > 0:
		_draw_scream(W3BossSoz.mangle(shown, 0.1 if boss.page == 2 else 0.04, _dice), fade)
		return
	if boss.page == 1:
		shown = W3BossSoz.mangle(shown, 0.05, _dice)
	# Kutu, oyuncunun karşı yanında durur.
	var wide := minf(158.0, FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 16.0)
	var rows := ceili(FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x / (wide - 18.0) + 0.15)
	var side := -1.0 if game.player.position.x > boss.position.x else 1.0
	var sides := _sides()
	if boss.position.x + side * (boss.bounds.size.x * 0.5 + wide) > sides.y or boss.position.x + side * (boss.bounds.size.x * 0.5 + wide) < sides.x:
		side = -side
	var edge := boss.bounds.end.x if side > 0.0 else -boss.bounds.position.x
	var x := side * (edge + 8.0 + wide * 0.5)
	x = clampf(boss.position.x + x, sides.x + wide * 0.5, sides.y - wide * 0.5) - boss.position.x
	var area := Rect2(x - wide * 0.5, -58.0, wide, 17.0 + 12.0 * rows)
	var turn := 0.0
	if boss.page == 1:
		turn = 0.05 * sin(_clock * 13.0)
		area.position += Vector2(randf_range(-1, 1), randf_range(-1, 1))
	_over.draw_set_transform(area.get_center(), turn, Vector2.ONE)
	area.position -= area.get_center()
	_over.draw_rect(area.grow(2.0), Color(RetroUI.INK_BLACK, fade))
	_over.draw_rect(area, Color(Color("f3efff") if boss.page == 0 else Color("ffe3d4"), fade))
	_over.draw_rect(Rect2(area.position, Vector2(area.size.x, 9)), Color(Color("5a4bd0") if boss.page == 0 else Color("b8434f"), fade))
	_over.draw_string(FONT, area.position + Vector2(4, 8), "SİHİRBAZ" if boss.page == 0 else "S!HİRB4Z", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 1, 1, fade))
	_over.draw_multiline_string(FONT, area.position + Vector2(8, 21), shown, HORIZONTAL_ALIGNMENT_LEFT, wide - 12.0, 10, -1, Color(RetroUI.INK_BLACK, fade))
	_over.draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_scream(words: String, fade: float) -> void:
	var size := 17 if boss.page == 2 else 14
	var wide := FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var sides := _sides()
	var x := clampf(boss.position.x - wide * 0.5, sides.x, sides.y - wide) - boss.position.x
	var y := boss.bounds.position.y - 14.0
	for i in words.length():
		var letter := words[i]
		var spot := Vector2(x, y + 2.5 * sin(_clock * 31.0 + i * 1.7)) + Vector2(_dice.randf_range(-1.2, 1.2), _dice.randf_range(-1.2, 1.2))
		_over.draw_string(FONT, spot + Vector2(-2, 0), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.2, 0.9, 1.0, 0.7 * fade))
		_over.draw_string_outline(FONT, spot, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(RetroUI.INK_BLACK, fade))
		_over.draw_string(FONT, spot, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1.0, 0.36, 0.36, fade) if (i + int(_clock * 8.0)) % 5 > 0 else Color(1, 1, 1, fade))
		x += FONT.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


func _dashes(from: Vector2, to: Vector2, tint: Color) -> void:
	var way := (to - from).normalized()
	var far := from.distance_to(to)
	var at := -fmod(_clock * 26.0, 12.0) + 12.0
	while at < far:
		var end := minf(far, at + 7.0)
		_over.draw_line(from + way * at, from + way * end, Color(RetroUI.INK_BLACK, tint.a), 4.0)
		_over.draw_line(from + way * at, from + way * end, tint, 2.0)
		at += 12.0


# Dersteki fare: sağ tuşu yanar.
func _draw_mouse(at: Vector2, down: bool) -> void:
	_over.draw_rect(Rect2(at - Vector2(8, 11), Vector2(16, 22)), RetroUI.INK_BLACK)
	_over.draw_rect(Rect2(at - Vector2(7, 10), Vector2(14, 20)), Color("f3efff"))
	_over.draw_rect(Rect2(at + Vector2(0.5, -10), Vector2(6.5, 8)), RetroUI.ACCENT_RED if down else Color("c3bddb"))
	_over.draw_line(at + Vector2(0, -10), at + Vector2(0, -2), RetroUI.INK_BLACK, 1.0)
	_over.draw_line(at + Vector2(-7, -2), at + Vector2(7, -2), RetroUI.INK_BLACK, 1.0)


func _say(canvas: CanvasItem, at: Vector2, words: String, tint: Color, size: int) -> void:
	var wide := FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var spot := (at - Vector2(wide * 0.5, 0)).round()
	canvas.draw_string_outline(FONT, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(RetroUI.INK_BLACK, tint.a))
	canvas.draw_string(FONT, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
