class_name W3Stage
extends Node2D
## Dünyanın görünen yanı: kesit toprağı, masaüstü, oda manzaraları, ışık, buğulu cam. Oyun kuralı içermez.
## Resimler tools/build_world3.py üretimidir; derinlik, katmanların kameraya göre kaymasından gelir.

## Toprağın genişliği ve bir karosu. Karo satırı sayısı resmin boyundan çıkar (build_world3.py earth).
const EARTH := Rect2(-760, 0, 1520, 260)
const COLUMNS := 6
const SHAFT_DARK := Color("6d6690")
const TOP_LIGHT := Color("d9d4f0")

var game: W3Game
var _dark := CanvasModulate.new()
var _sky := Sprite2D.new()
var _views: Dictionary[W3Room, W3RoomView] = {}
var surface := W3Surface.new()
var _lanes: Array[W3TrackView] = []


func setup(to_game: W3Game) -> void:
	game = to_game
	z_index = -20
	_dark.color = TOP_LIGHT
	add_child(_dark)
	_sky.texture = W3Art.texture("masaustu")
	_sky.scale = Vector2.ONE * W3Art.PX
	_sky.z_index = -12
	_sky.position = Vector2(0, -150)
	add_child(_sky)
	_build_earth()
	for room: W3Room in game.rooms + [game.arena]:
		var look := W3RoomView.new()
		look.setup(game, room)
		add_child(look)
		_views[room] = look
	for track in game.lanes:
		var pist := W3TrackView.new()
		pist.setup(game, track)
		add_child(pist)
		_lanes.append(pist)
	surface.setup(game)
	add_child(surface)


# Toprak karelere bölünür: bir çizime en çok 16 ışık düşebilir.
func _build_earth() -> void:
	var page := W3Art.texture("kesit")
	if page == null:
		return
	var rows := roundi(page.get_height() * W3Art.PX / EARTH.size.y)
	var step := page.get_size() / Vector2(COLUMNS, rows)
	for y in rows:
		for x in COLUMNS:
			var part := Sprite2D.new()
			part.texture = page
			part.centered = false
			part.region_enabled = true
			part.region_rect = Rect2(Vector2(x, y) * step, step)
			part.scale = Vector2.ONE * W3Art.PX
			part.position = EARTH.position + Vector2(x, y) * step * W3Art.PX
			part.z_index = 5
			add_child(part)
	# Parkurlar resmin dışına taşar: toprağın kenar şeridi yana doğru aynalanarak sürer.
	var strip := 200.0
	var deepest := 0.0
	var widest := 0.0
	for track in game.lanes:
		deepest = maxf(deepest, track.area.end.y)
		widest = maxf(widest, maxf(track.area.end.x - EARTH.end.x, EARTH.position.x - track.area.position.x))
	var deep_rows := maxi(rows, ceili((deepest + 400.0) / EARTH.size.y))
	# Resmin bittiği yerden aşağısı kendi son sıralarıyla sürer (altta yalnız parkurlar vardır).
	for y in range(rows, deep_rows):
		for x in COLUMNS:
			var part := Sprite2D.new()
			part.texture = page
			part.centered = false
			part.region_enabled = true
			part.region_rect = Rect2(Vector2(0 if x % 2 == 0 else COLUMNS - 1, rows - 1 - (y - rows) % 5) * step, step)
			part.flip_h = y % 2 == 0
			part.scale = Vector2.ONE * W3Art.PX
			part.position = EARTH.position + Vector2(x, y) * step * W3Art.PX
			part.z_index = 5
			add_child(part)
	for side: int in [-1, 1]:
		for i in ceili((widest + 500.0) / strip):
			for y in deep_rows:
				var part := Sprite2D.new()
				part.texture = page
				part.centered = false
				part.region_enabled = true
				var from := (EARTH.size.x - strip if side > 0 else 0.0) / W3Art.PX
				part.region_rect = Rect2(from, (y if y < rows else rows - 1 - (y - rows) % 5) * step.y, strip / W3Art.PX, step.y)
				part.flip_h = i % 2 == 0
				part.scale = Vector2.ONE * W3Art.PX
				part.position = Vector2(EARTH.end.x + i * strip if side > 0 else EARTH.position.x - (i + 1) * strip, EARTH.position.y + y * step.y * W3Art.PX)
				part.z_index = 5
				add_child(part)


func _process(delta: float) -> void:
	if game == null:
		return
	var goal := SHAFT_DARK
	if game.here != null:
		goal = game.here.data.ambient
		var glued := game.pasted(game.here)
		if glued != "":
			goal = goal.lerp(W3Rules.tint(glued), 0.16)
	elif game.lane != null:
		goal = game.lane.room.data.ambient.lerp(Color.WHITE, 0.45)
	elif game.player.position.y < 60.0:
		goal = SHAFT_DARK.lerp(TOP_LIGHT, 1.0 - clampf(game.player.position.y / 60.0, 0.0, 1.0))
	_dark.color = _dark.color.lerp(goal, 1.0 - exp(-4.0 * delta))
	var eye := game.view.get_center()
	_sky.position = Vector2(eye.x * 0.55, -150.0 + (eye.y + 92.0) * 0.4)
	_sky.visible = game.view.position.y < 0.0
	surface.visible = game.view.position.y < 60.0
	for room in _views:
		_views[room].refresh(delta, eye)
	for pist in _lanes:
		pist.refresh(delta)


## Yapıştırılan kuralın rengi odayı baştan başa yıkar.
func wash(room: W3Room, rule: String) -> void:
	_views[room].wash(W3Rules.tint(rule))