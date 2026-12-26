extends "res://scripts/w3/kat/w3_maden_zemin.gd"
## DEV MADENİ'nin görünüşü ve ekranda duran durumu. Sıra: manzara, et (gölgelendirici), dişler ve yaratıklar (_draw), sökülen parçalar, matkap ve göstergeler (_over).

enum { REST, SINK, DIVE, BLOWN }

const TEETH: Texture2D = preload("res://assets/sprites/w3/maden_dis.png")
const VIEW: Texture2D = preload("res://assets/sprites/w3/maden_ufuk.png")
const CLINIC: Texture2D = preload("res://assets/sprites/w3/maden_kule.png")
const PORT := Rect2(0, 22, 640, 338)
const START := Vector2(WIDE * 0.5, -15.0)
const RAW := 1.5
const LAYER_NAMES: Array[String] = ["DİŞ ETİ", "ŞEKERLİ BOĞAZ", "JÖLE MİDE", "SİNİR AĞI", "TAŞ KALP"]
const LAYER_WORDS: Array[String] = ["Yumuşak ve naneli.", "Yutulan her şey buraya takılmış.", "Taksi hâlâ taksimetreyi açık tutuyor.", "Dokunma, gıdıklanıyor. Hem de çarpıyor.", "Kimseyi sevmemiş. Çal şunu."]
const FRENZY := 8.0
## Seri uzadıkça iz kızışır.
const HEAT: Array[Color] = [Color("fffdf4"), Color("fff3a0"), Color("ffc94a"), Color("ff8f4a"), Color("ff6fb0"), Color("d98aff")]

var _mode := REST
var _pos := START
var _vel := Vector2.ZERO
## Matkabın baktığı açı.
var _head := PI * 0.5
var _cam := Vector2(WIDE * 0.5, -48.0)
var _look := Vector2.ZERO
## İz: noktalar ve her noktanın açtığı dokular (aynı sıra).
var _line: PackedVector2Array = []
var _bites: Array[PackedInt32Array] = []
var _twin := {}
var _sleep := 35.0
var _dive_age := 0.0
var _turbo := 1.0
var _boosting := false
var _combo := 0
var _combo_left := 0.0
var _cans := 1
var _safe := 0.0
var _quake := 0.0
var _wake := 0.0
## Sökülüp uçan parçalar: {node, center, age, haul, next, turn, count, data}
var _pieces: Array[Dictionary] = []
## Şimdi kapatsan ne olur: {shape, to, count}
var _hint := {}
var _sticks: Array[Dictionary] = []
var _fuses: Array[Dictionary] = []
var _blades: Array[Dictionary] = []
var _voids: Array[Dictionary] = []
var _balls: Array[Dictionary] = []
var _echo: Array[Dictionary] = []
var _worms: Array[Dictionary] = []
var _zaps: Array[Dictionary] = []
var _event := {}
var _tally := {}
var _from_layer := 0
var _open_layers := 1
var _lesson := 9
var _lesson_words := ""
var _guide := Vector3.ZERO
var _banner := ""
var _banner_age := 9.0
var _top_age := 0.0
var _pop := 0.0
var _title := ""
var _title_age := 9.0
var _title_tint := Color.WHITE
var _spin := 0.0
var _tight := false
## Atıştırma sayacı: matkabın üstünde büyür.
var _munch := 0.0
var _munch_age := 9.0
var _face := 1.0

var _sky: Node2D
var _ground: ColorRect
var _paint: ShaderMaterial
var _sheet: ImageTexture
var _bench: Node2D
var _over: Node2D


func _build_stage() -> void:
	_sky = Node2D.new()
	_sky.show_behind_parent = true
	_sky.draw.connect(_draw_sky)
	add_child(_sky)
	_ground = ColorRect.new()
	_ground.show_behind_parent = true
	_ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ground.position = PORT.position
	_ground.size = PORT.size
	_paint = _new_paint()
	_sheet = ImageTexture.create_from_image(Image.create_from_data(COLS, ROWS, false, Image.FORMAT_L8, _mass))
	_paint.set_shader_parameter("mass", _sheet)
	_paint.set_shader_parameter("extent", PORT.size)
	_paint.set_shader_parameter("mass_size", Vector2(WIDE, DEEP))
	_ground.material = _paint
	add_child(_ground)
	_bench = Node2D.new()
	add_child(_bench)
	_over = Node2D.new()
	_over.draw.connect(_draw_over)
	add_child(_over)


func _new_paint() -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = FLESH
	paint.set_shader_parameter("layer", LAYER)
	var pal := PackedColorArray()
	for tint in COLORS:
		var mixed := tint
		# Her yeni devin eti başka renktir.
		mixed.h = fposmod(tint.h + 0.13 * (_giant - 1), 1.0)
		pal.append(mixed)
	paint.set_shader_parameter("pal", pal)
	return paint


func _show_stage(delta: float) -> void:
	if quiet:
		return
	var goal := _pos + _vel * 0.24
	if _mode == REST:
		goal = Vector2(WIDE * 0.5, -48.0)
	elif _mode == SINK or _mode == BLOWN and _wake > 0.9:
		goal = _pos + Vector2(0, signf(_vel.y) * 40.0)
	var ease_by := 1.0 - exp(-(16.0 if _mode == SINK or _mode == BLOWN else 6.0) * delta)
	_cam = _cam.lerp(goal, ease_by)
	_cam.x = clampf(_cam.x, 320.0, WIDE - 320.0)
	_cam.y = clampf(_cam.y, -48.0, DEEP - 160.0)
	_look = (_cam - PORT.size * 0.5 + shift()).round()
	if _stale:
		_stale = false
		_sheet.update(Image.create_from_data(COLS, ROWS, false, Image.FORMAT_L8, _mass))
	_paint.set_shader_parameter("origin", _look)
	_paint.set_shader_parameter("lamp", _pos)
	_paint.set_shader_parameter("tick", clock)
	_paint.set_shader_parameter("quake", _quake)
	_paint.set_shader_parameter("alarm", _alarm())
	_spin += delta * (26.0 if _boosting else 15.0)
	_banner_age += delta
	_title_age += delta
	_pop = maxf(0.0, _pop - delta * 4.0)
	_sky.queue_redraw()
	_over.queue_redraw()


func _alarm() -> float:
	if _mode == BLOWN:
		return 0.6
	if _mode != DIVE or _sleep > FRENZY or _lesson < 9:
		return 0.0
	return 0.25 + 0.3 * absf(sin(clock * (4.0 + (FRENZY - _sleep))))


## Dünya -> ekran, ekran -> dünya.
func _to(at: Vector2) -> Vector2:
	return at - _look + PORT.position


func _from(at: Vector2) -> Vector2:
	return at + _look - PORT.position


func _seen(at: Vector2, room := 60.0) -> bool:
	return PORT.grow(room).has_point(_to(at))


# ---------------------------------------------------------------- yardımcı kalem (üst katmanda da çizer)

func _put(canvas: CanvasItem, sheet: String, frame: int, at: Vector2, size := 1.0, tint := Color.WHITE, turn := 0.0, flip := false) -> void:
	var page := W3Art.texture(sheet)
	if page == null:
		return
	var from := W3Art.cell(sheet, frame)
	canvas.draw_set_transform(at, turn, Vector2(-1.0 if flip else 1.0, 1.0) * W3Art.PX * size)
	canvas.draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from, tint)
	canvas.draw_set_transform(Vector2.ZERO)


func _short(amount: float) -> String:
	return W3Progress.short(amount) if amount >= 10.0 else "%.1f" % amount


func _say(canvas: CanvasItem, at: Vector2, words: String, size := 10, tint := RetroUI.TEXT_LIGHT, centered := true, outline := 4) -> void:
	if centered:
		at.x -= BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	at = at.round()
	canvas.draw_string_outline(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(RetroUI.INK_BLACK, tint.a))
	canvas.draw_string(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _frame_box(canvas: CanvasItem, area: Rect2, tint: Color) -> void:
	canvas.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	canvas.draw_rect(area, tint)


# ---------------------------------------------------------------- manzara

func _draw_sky() -> void:
	if _look.y > 0.0:
		return
	var low := _to(Vector2.ZERO)
	_sky.draw_rect(Rect2(0, 22, 640, maxf(0.0, low.y - 220.0 - 22.0)), Color("c04a72"))
	var x := fposmod(low.x, 504.0) - 504.0
	while x < 640.0:
		_sky.draw_texture(VIEW, Vector2(x, low.y - 224.0))
		x += 504.0
	# Muayenehane: koltuk ve tabela solda, kavanoz ve fırça sağda.
	var mid := _to(Vector2(WIDE * 0.5, 0)).x
	_sky.draw_texture_rect_region(CLINIC, Rect2(mid - 236, low.y - 218, 156, 224), Rect2(0, 0, 156, 224))
	_sky.draw_texture_rect_region(CLINIC, Rect2(mid + 128, low.y - 218, 90, 224), Rect2(414, 0, 90, 224))


# ---------------------------------------------------------------- dünya

func _draw() -> void:
	if quiet:
		return
	for hole in _voids:
		_draw_void(hole)
	for item in _things:
		if not item.gone and _seen(item.at, 90.0):
			_draw_thing(self, item, _to(item.at), 1.0, 0.0)
	_draw_trail(_line, HEAT[clampi((_combo + 1) / 2, 0, HEAT.size() - 1)])
	if not _twin.is_empty():
		_draw_trail(_twin.line, Color("9fe8ff"))
	for foe in _foes:
		if _seen(foe.at, 120.0):
			_draw_foe(foe)
	for zap in _zaps:
		draw_arc(_to(zap.at), zap.reach * minf(1.0, zap.age / 0.35), 0, TAU, 30, Color("ffe97a", 1.0 - zap.age / 0.5), 3.0)
	for ball in _balls:
		var at := _to(ball.at)
		draw_circle(at, ball.r + 2.0, RetroUI.INK_BLACK)
		draw_circle(at, ball.r, COLORS[_layer_at(ball.at.y) * 5 + 1])
		draw_arc(at, ball.r * 0.6, ball.turn, ball.turn + 3.6, 14, COLORS[_layer_at(ball.at.y) * 5 + 2], 3.0)
	if _guide.z > 0.0:
		var at := _to(Vector2(_guide.x, _guide.y))
		for n in 22:
			var from := clock * 1.1 + n * TAU / 22.0
			draw_arc(at, _guide.z, from, from + 0.16, 4, RetroUI.INK_BLACK, 6.0)
			draw_arc(at, _guide.z, from, from + 0.16, 4, RetroUI.ACCENT_AMBER, 3.0)


func _draw_thing(canvas: CanvasItem, item: Dictionary, at: Vector2, grow: float, lean: float) -> void:
	var kind: int = item.kind
	var beat := sin(clock * 3.0 + item.seed)
	var size: float = item.size * grow
	var tint := Color(0.75, 1.0, 1.0, 0.75) if item.copy else Color.WHITE
	match kind:
		HEART:
			var thump := 1.0 + 0.05 * maxf(0.0, sin(clock * 5.0))
			_put(canvas, "maden_kalp", mini(_shell, 3), at, RAW * size * thump, tint, lean)
		SWALLOWED:
			_put(canvas, "maden_yutulan", item.frame, at + Vector2(2, 3), size, Color(0, 0, 0, 0.35), item.turn + lean)
			_put(canvas, "maden_yutulan", item.frame, at, size, tint, item.turn + lean)
		ROCK:
			_put(canvas, "maden_esya", 0, at, RAW * size, tint, item.turn + lean)
		COLA:
			var swell := 1.0 + 0.08 * sin(clock * 7.0 + item.seed)
			canvas.draw_circle(at, 15.0 * grow * swell, Color("e0353f", 0.25))
			_put(canvas, "maden_esya", 24, at, RAW * size * swell, tint, lean)
		_:
			if grow == 1.0 and not item.copy:
				canvas.draw_circle(at + Vector2(0, 1), 11.0 * size * sqrt(item.grown), Color(0.08, 0.03, 0.12, 0.38))
			size *= sqrt(item.grown)
			_put(canvas, "maden_dis", kind, at, size * (1.0 + 0.04 * beat), tint, item.turn + lean)
			if kind >= GOLD and kind <= KING and fmod(clock * 0.7 + item.seed, 1.6) < 0.22:
				var shine := at + Vector2(5, -6) * size
				canvas.draw_line(shine - Vector2(4, 0), shine + Vector2(4, 0), Color.WHITE, 1.5)
				canvas.draw_line(shine - Vector2(0, 4), shine + Vector2(0, 4), Color.WHITE, 1.5)
	if item.hot > 0.0 and grow == 1.0:
		var reach: float = maxf(item.rx, 11.0 * size) + 2.0
		canvas.draw_arc(at, reach + 1.5 * absf(beat), 0, TAU, 20, Color(1, 1, 1, 0.9), 2.0)
	elif item.marks > 0 and grow == 1.0:
		_say(canvas, at + Vector2(0, 5), "%%%d" % roundi(_marked(item) * 100.0), 14, RetroUI.ACCENT_AMBER)


func _marked(item: Dictionary) -> float:
	var sum := 0
	for n in 9:
		sum += (int(item.marks) >> n) & 1
	return sum / 9.0


## Seçim karıncaları gibi yürüyen kesik çizgi; kuyruğu sönerek kapanır.
func _draw_trail(line: PackedVector2Array, tint: Color) -> void:
	var count := line.size()
	if count < 3:
		return
	var walk := int(clock * 26.0)
	for n in range(1, count):
		var a := _to(line[n - 1])
		var b := _to(line[n])
		if not PORT.grow(12.0).has_point(b):
			continue
		var fresh := minf(1.0, n / minf(26.0, count * 0.4))
		draw_line(a, b, Color(0.08, 0.02, 0.1, 0.55 * fresh), 5.0)
		if posmod(n - walk, 4) < 2:
			draw_line(a, b, Color(tint, fresh), 2.5)
	draw_circle(_to(line[0]), 3.0, Color(RetroUI.ACCENT_RED, 0.8))


func _draw_void(hole: Dictionary) -> void:
	var at := _to(hole.at)
	var r: float = 26.0 * minf(1.0, minf(hole.age * 5.0, (1.7 - hole.age) * 4.0))
	draw_circle(at, r + 7.0, Color("6a3fe0", 0.35))
	draw_circle(at, r, Color("0a0418"))
	for n in 5:
		draw_arc(at, r + 3.0 + n * 9.0, clock * -7.0 + n * 1.3, clock * -7.0 + n * 1.3 + 1.7, 10, Color("b89aff", 0.8 - n * 0.14), 2.0)


func _draw_foe(foe: Dictionary) -> void:
	var at := _to(foe.at)
	var bob := Vector2(0, sin(clock * 5.0 + foe.age) * 2.0)
	var fat: float = minf(sqrt(foe.fat), 2.4)
	var pale := Color(1, 1, 1, 0.55) if foe.wait > 0.0 else Color.WHITE
	match foe.kind:
		"mikrop":
			_put(self, "maden_yaratik", int(clock * 7.0 + foe.age) % 4, at + bob, RAW * 0.9 * fat, pale)
		"antikor":
			_put(self, "maden_yaratik", 4 + int(clock * 8.0 + foe.age) % 4, at + bob, RAW * 0.95 * fat, pale)
		"kral":
			_put(self, "maden_yaratik", 4 + int(clock * 5.0) % 4, at + bob, RAW * 2.3 * (0.7 + 0.15 * foe.hp), pale)
			_put(self, "maden_esya", 12, at + bob + Vector2(0, -44), RAW * 1.3)
		"sinir":
			var charge: float = foe.charge
			if charge > 0.6:
				draw_arc(at, 66.0, 0, TAU, 32, Color("ffe97a", (charge - 0.6) * 1.6), 1.5)
			_put(self, "maden_yaratik", 8 + int(clock * (4.0 + charge * 14.0)) % 2, at, RAW * (0.95 + 0.25 * charge), pale)
		"tenya":
			var line: PackedVector2Array = foe.body
			for n in range(line.size() - 1, -1, -1):
				var last := n == line.size() - 1
				var way: Vector2 = line[n - 1] - line[n] if n > 0 else foe.at - line[n]
				_put(self, "maden_yaratik", 12 if last else 11, _to(line[n]), RAW * (0.95 - n * 0.025), pale, way.angle())
			var ahead: Vector2 = foe.vel
			_put(self, "maden_yaratik", 10, at, RAW * 1.1, pale, ahead.angle() if ahead.x >= 0.0 else ahead.angle() + PI, ahead.x < 0.0)


# ---------------------------------------------------------------- üst katman

func _draw_over() -> void:
	for piece in _pieces:
		_draw_piece(piece)
	for blade in _blades:
		_put(_over, "maden_yaratik", 13 + int(clock * 16.0) % 2, _to(blade.at), RAW, Color.WHITE, (blade.vel as Vector2).angle())
	for stick in _sticks:
		_put(_over, "maden_esya", 8, _to(stick.at), RAW, Color.WHITE, clock * 18.0)
	for worm in _worms:
		_put(_over, "maden_esya", 23, _to(worm.at) + Vector2(0, sin(clock * 9.0 + worm.age) * 2.0), RAW * 0.85, Color(0.8, 1.0, 0.8), 0.0, worm.vel.x < 0.0)
	if not _hint.is_empty() and _mode == DIVE:
		var a := _to(_pos)
		var b := _to(_hint.to)
		for n in 7:
			_over.draw_circle(a.lerp(b, (n + 0.5) / 7.0), 1.6, Color(1, 1, 1, 0.8))
		if _hint.count > 0:
			_say(_over, a + Vector2(0, -34), "%d" % _hint.count, 14 + mini(_hint.count, 12), RetroUI.ACCENT_AMBER)
	if not _twin.is_empty():
		_draw_rider(_twin.at, _twin.head, Color(0.6, 0.95, 1.0, 0.85), false)
	if not (_safe > 0.0 and int(clock * 20.0) % 2 == 0):
		_draw_rider(_pos, _head, Color.WHITE, true)
	if _mode == DIVE and (_turbo < 0.98 or _boosting):
		var wide := _girth() * 1.5 + 5.0
		_over.draw_arc(_to(_pos), wide, -PI * 0.5, -PI * 0.5 + TAU, 28, Color(0, 0, 0, 0.35), 4.0)
		_over.draw_arc(_to(_pos), wide, -PI * 0.5, -PI * 0.5 + TAU * _turbo, 28, Color("5ff0ff"), 2.5)
	if _munch > 0.0 and _munch_age < 0.7 and _mode == DIVE:
		_say(_over, _to(_pos) + Vector2(0, 14.0 + _girth() * 1.5), "+" + _short(_munch), 10 + int(4.0 * maxf(0.0, 1.0 - _munch_age * 6.0)), Color(room.data.coin_tint, minf(1.0, (0.7 - _munch_age) * 4.0)))
	if _mode == REST:
		_draw_top()
	else:
		_draw_gauges()
	if _title_age < 1.3:
		var grow := 1.0 + 0.7 * pow(1.0 - minf(_title_age / 0.16, 1.0), 2.0)
		_say(_over, Vector2(320, (112.0 if _lesson < 9 else 84.0) - 10.0 * _title_age), _title, int(22.0 * grow), Color(_title_tint, minf(1.0, (1.3 - _title_age) * 3.0)), true, 6)


## Matkap ve üstündeki Disket. Sola bakınca ters dönmez, aynalanır.
func _draw_rider(at: Vector2, turn: float, tint: Color, mine: bool) -> void:
	var spot := _to(at)
	var left := cos(turn) < 0.0
	var big: float = _girth() / 15.0 if mine else 0.85
	var rattle := Vector2(randf_range(-0.7, 0.7), randf_range(-0.7, 0.7)) * (1.6 if _boosting else 0.7) if _mode != REST else Vector2.ZERO
	var base := Transform2D(turn, Vector2.ONE * big, 0.0, spot + rattle)
	if left:
		base = base * Transform2D(0.0, Vector2(1, -1), 0.0, Vector2.ZERO)
	if _boosting and mine:
		_over.draw_set_transform_matrix(base)
		for n in 3:
			_over.draw_circle(Vector2(-30 - n * 8 - randf() * 5.0, randf_range(-3, 3)), 6.0 - n * 1.6, [Color("fffbe0"), Color("5ff0ff"), Color("3a7fe0", 0.7)][n])
	if mine:
		var hurt := _safe > 0.6
		var pose := 22 if hurt else (18 if _mode == REST else 23)
		if _mode == REST:
			pose = int(clock * 3.0) % 4
		_over.draw_set_transform_matrix(base * Transform2D(0.0 if _mode == REST else 0.16, Vector2.ONE * W3Art.PX * 0.82, 0.0, Vector2(-9, -19)))
		W3Skins.draw_part(_over, W3Skins.resolve(game.progress.skin, game.progress.form), "disket", pose, clock, tint)
	var page := W3Art.texture("maden_matkap")
	var from := W3Art.cell("maden_matkap", int(_spin) % 4)
	_over.draw_set_transform_matrix(base * Transform2D(0.0, Vector2.ONE * 0.86, 0.0, Vector2(-2, 0)))
	_over.draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from, tint)
	_over.draw_set_transform(Vector2.ZERO)


## Kopan parça yerinden kalkar, titrer, içindekiler tek tek fırlar.
func _draw_piece(piece: Dictionary) -> void:
	var age: float = piece.age
	var node: ColorRect = piece.node
	var lift := clampf((age - 0.1) / 0.18, 0.0, 1.0)
	var grow := 1.0 + 0.16 * lift + 0.05 * sin(minf(age, 0.3) / 0.3 * PI)
	var lean: float = piece.turn * lift
	var at := _to(piece.center) + Vector2(0, -12.0 * lift)
	node.position = at - node.size * 0.5
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2.ONE * grow
	node.rotation = lean
	(node.material as ShaderMaterial).set_shader_parameter("flash", clampf(1.0 - age / 0.14, 0.0, 1.0) * 0.85)
	for loot in piece.haul:
		if not loot.popped:
			_draw_thing(_over, loot.item, at + (loot.off as Vector2).rotated(lean) * grow, grow * 1.02, lean)
	if piece.sum > 0.0:
		_say(_over, at + Vector2(0, 7), "+" + _short(piece.sum), int((13.0 + minf(piece.done, 14.0) * 0.9) * (1.0 + 0.35 * piece.kick)), Color("fff6b0") if piece.source == "el" else room.data.coin_tint, true, 5)
	# Makasın kesik çizgisi.
	var shape: PackedVector2Array = piece.shape
	var walk := int(age * 40.0)
	for n in shape.size():
		if posmod(n - walk, 4) < 2:
			var a: Vector2 = at + (shape[n] - piece.center).rotated(lean) * grow
			var b: Vector2 = at + (shape[(n + 1) % shape.size()] - piece.center).rotated(lean) * grow
			if a.distance_to(b) < 60.0:
				_over.draw_line(a, b, Color(1, 1, 1, clampf(1.4 - age * 2.0, 0.0, 1.0)), 2.5)


func _draw_gauges() -> void:
	var share := clampf(_sleep / _sleep_max(), 0.0, 1.0)
	var hot := _sleep < FRENZY
	var tint := RetroUI.ACCENT_RED if hot else Color("8f9aff")
	var bar := Rect2(236, 29, 168, 9)
	if _lesson >= 9:
		_frame_box(_over, bar, Color("2a2140"))
		_over.draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), tint)
		_over.draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, 3)), tint.lightened(0.4))
		_draw_lid(Vector2(222, 34), 1.0 - share)
		_say(_over, Vector2(424, 38), "%d" % ceili(_sleep), 14 if hot else 10, tint.lightened(0.3))
		if hot and _mode == DIVE:
			_say(_over, Vector2(320, 56), "UYANIYOR!  HER ŞEY x2", 11 + int(2.0 * absf(sin(clock * 8.0))), RetroUI.ACCENT_AMBER)
	if _combo > 1:
		var at := Vector2(14, 48)
		_say(_over, at, "SERİ x%d" % _combo, 15 + int(6.0 * _pop), Color("ff8fd0"), false)
		_over.draw_rect(Rect2(at + Vector2(0, 5), Vector2(74, 4)), RetroUI.INK_BLACK)
		_over.draw_rect(Rect2(at + Vector2(1, 6), Vector2(72.0 * clampf(_combo_left / _combo_time(), 0.0, 1.0), 2)), Color("ff8fd0"))
	if _cans > 0 and _mode == DIVE and _lesson >= 9:
		_put(_over, "maden_esya", 8, Vector2(20, 340), RAW)
		_say(_over, Vector2(34, 345), "%d  SAĞ TIK" % _cans, 9, RetroUI.TEXT_LIGHT, false)
	if _mode == DIVE and _lesson >= 9:
		_say(_over, Vector2(628 - 90, 348), "%s  %d mm" % [LAYER_NAMES[_layer_at(_pos.y)], maxi(0, int(_pos.y / 4.0))], 8, RetroUI.TEXT_DIM)
	if not _event.is_empty() and _event.age < 2.4:
		var slide := 1.0 - pow(1.0 - minf(_event.age * 5.0, 1.0), 3.0)
		var y := lerpf(380.0, 318.0, slide)
		_frame_box(_over, Rect2(320 - 130, y - 15, 260, 30), Color("241a38"))
		_over.draw_rect(Rect2(320 - 130, y - 15, 4, 30), _event.tint)
		_say(_over, Vector2(322, y - 2), _event.name, 12, _event.tint)
		_say(_over, Vector2(322, y + 10), _event.text, 8, RetroUI.TEXT_LIGHT)
	elif _banner_age < 2.0:
		var fade := minf(1.0, minf(_banner_age * 6.0, (2.0 - _banner_age) * 3.0))
		_say(_over, Vector2(320, 318), LAYER_NAMES[int(_banner)], 17, Color(COLORS[int(_banner) * 5 + 2], fade))
		_say(_over, Vector2(320, 332), LAYER_WORDS[int(_banner)], 8, Color(RetroUI.TEXT_LIGHT, fade))
	if not _lesson_words.is_empty():
		var wide := BOLD.get_string_size(_lesson_words, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		_frame_box(_over, Rect2(320 - wide * 0.5 - 12, 60, wide + 24, 22), Color("241a38"))
		_over.draw_rect(Rect2(320 - wide * 0.5 - 12, 60, 4, 22), RetroUI.ACCENT_AMBER)
		_say(_over, Vector2(322, 75), _lesson_words, 12, RetroUI.ACCENT_AMBER)
	if _mode == BLOWN:
		if _wake > 0.9:
			_draw_blast()
		var words := "HAA..." if _wake < 0.45 else ("HAAAA..." if _wake < 0.9 else "HAPŞUUU!")
		_say(_over, Vector2(320 + randf_range(-3, 3), 170 + randf_range(-3, 3)), words, 26 if _wake < 0.45 else (36 if _wake < 0.9 else 54), Color("fff4dc"), true, 8)


## Hapşırığın rüzgârı ve salyası.
func _draw_blast() -> void:
	var at := _to(_pos)
	for n in 26:
		var x := fposmod(n * 97.3, 200.0) - 100.0
		var y := fposmod(n * 61.7 - clock * 1500.0, 420.0) - 130.0
		_over.draw_rect(Rect2(at + Vector2(x, y), Vector2(2, 26 + n % 5 * 9)), Color(1, 1, 1, 0.5 - absf(x) * 0.004))
	for n in 11:
		var spot := at + Vector2(sin(n * 2.3 + clock * 9.0) * (14.0 + n * 5.0), 22.0 + n * 17.0)
		var r := 9.0 - n * 0.55
		_over.draw_circle(spot, r + 1.5, Color("2f6b2a"))
		_over.draw_circle(spot, r, Color("a6f07a"))
		_over.draw_circle(spot - Vector2(r, r) * 0.3, r * 0.3, Color("eaffd0"))


## Devin göz kapağı: uyku azaldıkça açılır.
func _draw_lid(at: Vector2, open: float) -> void:
	_over.draw_circle(at, 9.0, RetroUI.INK_BLACK)
	_over.draw_circle(at, 7.5, Color.WHITE)
	_over.draw_circle(at + Vector2(sin(clock * 1.7) * 2.0, 1), 3.4, Color("e0353f") if open > 0.75 else RetroUI.INK_BLACK)
	# Kapak: dairenin üst dilimi, uyku azaldıkça yukarı çekilir.
	var edge := lerpf(6.5, -7.5, clampf(open, 0.0, 1.0))
	for y in range(-8, int(edge) + 1):
		var half := sqrt(maxf(0.0, 64.0 - y * y))
		_over.draw_rect(Rect2(at + Vector2(-half, y), Vector2(half * 2.0, 1)), Color("ea6f92"))
	var half := sqrt(maxf(0.0, 64.0 - edge * edge))
	_over.draw_line(at + Vector2(-half, edge), at + Vector2(half, edge), RetroUI.INK_BLACK, 1.5)
	if open < 0.5:
		_say(_over, at + Vector2(-14, -2 - fmod(clock * 6.0, 6.0)), "z", 8, Color("c8d0ff"))


# ---------------------------------------------------------------- yüzey

func _draw_top() -> void:
	var beat := 0.5 + 0.5 * sin(clock * 5.0)
	if not _tally.is_empty():
		var slide := 1.0 - pow(1.0 - minf(_top_age * 3.0, 1.0), 3.0)
		var card := Rect2(lerpf(-190.0, 12.0, slide), 52, 168, 128)
		_frame_box(_over, card, Color("fff4dc"))
		_over.draw_rect(Rect2(card.position, Vector2(card.size.x, 16)), Color("e0503c"))
		var x := card.position.x
		_say(_over, Vector2(x + 84, 64), "AMELİYAT RAPORU", 10, Color.WHITE)
		var rows: Array = [["Kesim", str(_tally.cuts)], ["Çıkan diş", str(_tally.teeth)], ["Yutulmuş eşya", str(_tally.finds)], ["En büyük kesim", "%d şey" % _tally.best]]
		for n in rows.size():
			if _top_age > 0.25 + n * 0.12:
				_over.draw_string(BOLD, Vector2(x + 10, 84 + n * 15), rows[n][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("5a4668"))
				_over.draw_string(BOLD, Vector2(x + 10, 84 + n * 15), rows[n][1], HORIZONTAL_ALIGNMENT_RIGHT, 148, 9, RetroUI.INK_BLACK)
		if _top_age > 0.8:
			_over.draw_rect(Rect2(x + 10, 135, 148, 2), Color("5a4668"))
			_say(_over, Vector2(x + 84, 156), "+" + W3Progress.short(_tally.worth) + " DİŞ", 16 + int(5.0 * maxf(0.0, 1.0 - (_top_age - 0.8) * 4.0)), RetroUI.ACCENT_GREEN)
			if _tally.record:
				_say(_over, Vector2(x + 84, 172), "YENİ REKOR KESİM!", 9, RetroUI.ACCENT_AMBER)
	if _open_layers > 1:
		_say(_over, Vector2(552, 62), "NEREDEN KESELİM?", 9, RetroUI.TEXT_LIGHT)
		for n in _open_layers:
			var row := _layer_row(n)
			var mine := n == _from_layer
			_frame_box(_over, row, COLORS[n * 5 + 1] if mine else COLORS[n * 5].darkened(0.25))
			_say(_over, row.get_center() + Vector2(0, 4), LAYER_NAMES[n], 9, Color.WHITE if mine else Color(1, 1, 1, 0.6))
			if mine:
				_say(_over, row.position + Vector2(-8, 13), ">", 12, RetroUI.ACCENT_AMBER)
	if _top_age > 0.5:
		_say(_over, Vector2(320, 246 + 2.0 * beat), "SOL TIK: DAL", 20, RetroUI.ACCENT_AMBER.lerp(Color.WHITE, beat * 0.5), true, 6)
		var can := 0
		for item: Dictionary in W3Kats.board(id):
			can += int(game.progress.row_shown(id, item) and game.progress.row_cost(id, item) <= game.progress.wallet[index])
		if can > 0:
			_say(_over, Vector2(320, 264), "[E] TEZGÂH: %d ŞEY ALABİLİRSİN" % can, 10, RetroUI.ACCENT_GREEN)
	if _giant > 1:
		_say(_over, Vector2(320, 44), "%d. DEV" % _giant, 12, Color("ffd23f"))


func _layer_row(n: int) -> Rect2:
	return Rect2(500, 70 + n * 23, 104, 18)


# Kuralların dosyası doldurur.
func _sleep_max() -> float:
	return 35.0


func _combo_time() -> float:
	return 3.0


func _girth() -> float:
	return 15.0
