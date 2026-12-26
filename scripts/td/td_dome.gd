extends RefCounted
## Halis'in bariyeri: petekli kubbe, içinde kendi yazdığı bozuk dünya, dışında kubbeyi yumruklayan sloplar.
## Yalnız görüntüdür; dersi td_lesson.gd yürütür. Dünya kulenin arkasına, kabuk her şeyin önüne çizilir.

const Talk := preload("res://scripts/td/td_lines.gd")
const CENTER := Vector2(320, 300)
const REACH := Vector2(292, 266)
const FLOOR := 316.0
const GLASS := Color("6ff2dc")
const INSIDE := Color("0c2f38")
const OPEN_TIME := 0.5
const CRACKS := 9
const SHARDS := 34
## Dışarıdaki slopların kubbeye tutunduğu açılar (derece, sağdan yukarı doğru).
const OUTSIDE := [4.0, 13.0, 24.0, 37.0, 143.0, 156.0, 167.0, 176.0]

## Üst şeritte yazan dayanma payı.
var power := 1.0
var _wanted := 1.0
var _mask := Polygon2D.new()
var _world := Node2D.new()
var _shell := Node2D.new()
var _clock := 0.0
var _size := 0.0
var _opening := false
var _built := 0.0
var _building := false
var _broken := -1.0
var _jolt := 0.0
var _cells: Array[Vector2] = []
var _cracks: Array[PackedVector2Array] = []
var _sheet := ""


func setup(parent: Node2D) -> void:
	_sheet = TdProgress.enemy("parmak").sheet
	_mask.z_index = 1
	_mask.color = INSIDE
	_mask.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_mask.hide()
	parent.add_child(_mask)
	_world.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_world.draw.connect(_draw_world)
	_mask.add_child(_world)
	_shell.z_index = 41
	_shell.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shell.draw.connect(_draw_shell)
	_shell.hide()
	parent.add_child(_shell)
	# Petek yalnız kabuğun kenarında durur, ortası oyuna kalır.
	for row in 14:
		for col in 25:
			var at := Vector2(26.0 + col * 24.5 + 12.25 * (row % 2), 36.0 + row * 21.0)
			var edge := ((at - CENTER) / REACH).length()
			if edge > 0.8 and edge < 1.0 and at.y < 296.0:
				_cells.append(at)
	var random := RandomNumberGenerator.new()
	random.seed = 9
	for i in CRACKS:
		var line := PackedVector2Array([point(random.randf_range(8.0, 172.0))])
		var way := line[0].direction_to(CENTER + Vector2(0, -110))
		for k in random.randi_range(4, 7):
			line.append(line[-1] + way.rotated(random.randf_range(-0.95, 0.95)) * random.randf_range(9.0, 19.0))
		_cracks.append(line)


func free_all() -> void:
	for node: Node2D in [_mask, _shell]:
		if is_instance_valid(node):
			node.queue_free()


## Kubbenin üstündeki nokta. 0 sağ dip, 90 tepe, 180 sol dip.
func point(degrees: float, far := 1.0) -> Vector2:
	var a := deg_to_rad(degrees)
	return CENTER + Vector2(cos(a), -sin(a)) * REACH * far


func open() -> void:
	_opening = true
	_mask.show()
	_shell.show()


func is_open() -> bool:
	return _opening


func half_width() -> float:
	return REACH.x * ease(_size, 0.3) if _size > 0.0 else 0.0


## Halis'in dünyası içeride yüklenir.
func build() -> void:
	_building = true


func aim_power(to: float) -> void:
	_wanted = to


func crack() -> void:
	_jolt = 1.0


func shatter() -> void:
	_broken = 0.0
	_mask.hide()


func tick(delta: float) -> void:
	_clock += delta
	_jolt = maxf(0.0, _jolt - delta * 2.0)
	power = move_toward(power, _wanted, delta * 0.12)
	if _broken >= 0.0:
		_broken += delta
	elif _opening:
		_size = minf(1.0, _size + delta / OPEN_TIME)
		_mask.polygon = _outline(maxf(0.05, ease(_size, 0.3)))
	if _building:
		_built = minf(1.0, _built + delta / 1.3)
	_world.queue_redraw()
	_shell.queue_redraw()


func _outline(share: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 49:
		line.append(point(i * 180.0 / 48.0, share))
	line.append(Vector2(CENTER.x - REACH.x * share, FLOOR))
	line.append(Vector2(CENTER.x + REACH.x * share, FLOOR))
	return line


# ---------------------------------------------------------------- Halis'in dünyası

func _write(on: Node2D, at: Vector2, text: String, size: int, tint: Color) -> void:
	on.draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _draw_world() -> void:
	if _built <= 0.0:
		return
	# Alttan üste, satır satır yüklenir.
	var top := lerpf(FLOOR, 30.0, _built)
	for x in range(32, 620, 24):
		_world.draw_line(Vector2(x, maxf(top, 30.0)), Vector2(x, FLOOR), Color(GLASS, 0.1), 1.0)
	for y in range(40, 296, 24):
		if y > top:
			_world.draw_line(Vector2(24, y), Vector2(616, y), Color(GLASS, 0.1), 1.0)
	# Arkada akan kendi kodu.
	for i in Talk.CODE.size():
		var y := 300.0 - fposmod(_clock * 11.0 + i * 23.0, 276.0)
		if y > top:
			_write(_world, Vector2(92.0 if i % 2 == 0 else 420.0, y), Talk.CODE[i], 8, Color(GLASS, 0.3))
	if _built >= 1.0:
		_draw_scenery()
	if top < 296.0:
		for i in 25:
			_world.draw_rect(Rect2(20 + i * 24, 296, 24, 20), Color("2f8f5b") if i % 2 == 0 else Color("267a4c"))
		_world.draw_line(Vector2(20, 296), Vector2(620, 296), Color("8ff0a8"), 2.0)
		_write(_world, Vector2(96, 310), "zemin_SON_son2.png", 7, Color(1, 1, 1, 0.6))
	if _built < 1.0:
		_world.draw_rect(Rect2(20, top - 3, 600, 4), Color(GLASS, 0.9))


func _draw_scenery() -> void:
	# Güneş. Halis ona ay diyor.
	var sun := Vector2(118, 138)
	for i in 10:
		var ray := Vector2.from_angle(i * TAU / 10.0 + _clock * 0.4)
		_world.draw_line(sun + ray * 24.0, sun + ray * 31.0, Color("ffd75e", 0.8), 3.0)
	_world.draw_circle(sun, 19.0, Color("ffd75e", 0.85))
	_write(_world, sun + Vector2(-8, 5), "AY", 11, RetroUI.INK_BLACK)
	# "Eyfel": her karede başka yöne yamulur.
	var foot := Vector2(140, 296)
	var bend := 5.0 * sin(floorf(_clock * 3.0) * 1.9)
	var iron := Color("c58a5a", 0.75)
	for side: float in [-1.0, 1.0]:
		_world.draw_polyline(PackedVector2Array([foot + Vector2(side * 27, 0), foot + Vector2(side * 14 + bend * 0.4, -44), foot + Vector2(side * 4 + bend, -104)]), iron, 4.0)
	for step: float in [18.0, 44.0, 74.0]:
		var wide := lerpf(25.0, 5.0, step / 104.0)
		_world.draw_line(foot + Vector2(-wide + bend * step / 104.0, -step), foot + Vector2(wide + bend * step / 104.0, -step), iron, 3.0)
	_write(_world, foot + Vector2(-34, -110), "EYFEL (gerçek)", 7, Color(1, 1, 1, 0.65))
	# Resmi bulunamayan ağaçlar: biri de baş aşağı.
	for tree: Array in [[Vector2(506, 296), 1.0], [Vector2(556, 252), -1.0]]:
		var at: Vector2 = tree[0]
		var up: float = tree[1]
		_world.draw_rect(Rect2(at + Vector2(-4, minf(0.0, -22.0 * up)), Vector2(8, 22)), Color("7a4a2a", 0.8))
		for i in 16:
			var cell := Vector2(i % 4, i / 4)
			_world.draw_rect(Rect2(at + Vector2(-20, -62 if up > 0.0 else 22) + cell * 10.0, Vector2(10, 10)), Color("e83bd0", 0.75) if int(cell.x + cell.y) % 2 == 0 else Color(RetroUI.INK_BLACK, 0.8))
	_write(_world, Vector2(456, 230), "AĞAÇ BULUNAMADI", 7, Color(1, 1, 1, 0.65))


# ---------------------------------------------------------------- kabuk

func _draw_shell() -> void:
	if _broken >= 0.0:
		_draw_shards()
		return
	var share := ease(_size, 0.3)
	if share <= 0.0:
		return
	var weak := 1.0 - power
	# Zayıfladıkça renk sarıya, sonra kırmızıya döner ve titrer.
	var tint := GLASS.lerp(RetroUI.ACCENT_AMBER, clampf(weak * 1.5 - 0.3, 0.0, 1.0)).lerp(RetroUI.ACCENT_RED, clampf(weak * 3.0 - 2.0, 0.0, 1.0))
	var glow := 0.75 + 0.25 * sin(_clock * 3.0) - (0.4 if weak > 0.6 and fmod(_clock, 1.3) < 0.08 else 0.0)
	var arc := PackedVector2Array()
	for i in 61:
		arc.append(point(i * 3.0, share))
	_shell.draw_polyline(arc, Color(tint, 0.2 * glow), 13.0)
	_shell.draw_polyline(arc, Color(tint, 0.9 * glow), 3.0)
	_shell.draw_polyline(arc, Color(1, 1, 1, 0.7 * glow), 1.0)
	if _size < 1.0:
		return
	for i in _cells.size():
		var at := _cells[i]
		var edge := ((at - CENTER) / REACH).length()
		var wave := 0.5 + 0.5 * sin(_clock * 2.4 - at.x * 0.03 + at.y * 0.05)
		var hex := PackedVector2Array()
		for k in 7:
			hex.append(at + Vector2.from_angle(k * TAU / 6.0 + PI / 6.0) * 12.0)
		_shell.draw_polyline(hex, Color(tint, (edge - 0.8) * 1.9 * (0.35 + 0.65 * wave)), 1.0)
	_draw_outsiders(tint)
	var shown := clampf(weak * CRACKS, 0.0, CRACKS)
	for i in ceili(shown):
		var line := _cracks[i]
		var part := maxi(2, roundi(line.size() * minf(1.0, shown - i)))
		_shell.draw_polyline(line.slice(0, part), Color(RetroUI.INK_BLACK, 0.55), 4.0)
		_shell.draw_polyline(line.slice(0, part), Color(1, 1, 1, 0.9), 1.5)
	if _jolt > 0.0:
		_shell.draw_polyline(arc, Color(1, 1, 1, _jolt * 0.8), 9.0)


# Dışarıda kalanlar kabuğa asılır, sırayla yumruk atar.
func _draw_outsiders(tint: Color) -> void:
	for i in OUTSIDE.size():
		var angle: float = OUTSIDE[i] + 1.6 * sin(_clock * 0.9 + i * 2.0)
		var beat := fposmod(_clock * 0.8 + i * 0.37, 1.0)
		var lunge := sin(clampf(beat * 5.0, 0.0, 1.0) * PI)
		var spot := point(angle)
		var out := ((spot - CENTER) / (REACH * REACH)).normalized()
		if beat < 0.24:
			_shell.draw_arc(spot, 5.0 + beat * 70.0, 0.0, TAU, 20, Color(tint, 0.8 * (1.0 - beat / 0.24)), 2.0)
		_shell.draw_set_transform(spot + out * (15.0 - 6.0 * lunge), out.angle() + PI * 0.5)
		CastArt.stamp(_shell, _sheet, int(_clock * 6.0 + i) % 6)
	_shell.draw_set_transform(Vector2.ZERO)


func _draw_shards() -> void:
	var fade := clampf(1.0 - _broken / 1.0, 0.0, 1.0)
	_shell.draw_rect(Rect2(-12, -12, 664, 384), Color(1, 1, 1, 0.85 * pow(maxf(0.0, 1.0 - _broken * 3.0), 2.0)))
	if fade <= 0.0:
		return
	for i in SHARDS:
		var from := point(180.0 * (i + 0.5) / SHARDS, 0.72 + 0.28 * fposmod(i * 0.618, 1.0))
		var way := (from - CENTER).normalized()
		var at := from + way * 190.0 * _broken + Vector2(0, 240.0 * _broken * _broken)
		var turn := i * 1.7 + _broken * (5.0 if i % 2 == 0 else -6.0)
		var size := 9.0 + 9.0 * fposmod(i * 0.37, 1.0)
		var piece := PackedVector2Array()
		for k in 3:
			piece.append(at + Vector2.from_angle(turn + k * 2.1) * size * (1.0 + 0.4 * (k % 2)))
		_shell.draw_colored_polygon(piece, Color(GLASS, 0.5 * fade))
		piece.append(piece[0])
		_shell.draw_polyline(piece, Color(1, 1, 1, fade), 1.5)
