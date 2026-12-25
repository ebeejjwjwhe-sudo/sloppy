class_name W3Stage
extends Node2D
## Dünyanın görünen yanı: kesit toprağı, masaüstü, oda manzaraları, ışık, buğulu cam. Oyun kuralı içermez.
## Resimler tools/build_world3.py üretimidir; derinlik, katmanların kameraya göre kaymasından gelir.

const EARTH := Rect2(-760, 0, 1520, 1300)
const TILES := Vector2i(6, 5)
const SHAFT_DARK := Color("6d6690")
const TOP_LIGHT := Color("d9d4f0")

var game: W3Game
var _dark := CanvasModulate.new()
var _sky := Sprite2D.new()
var _views: Dictionary[W3Room, W3RoomView] = {}
var _surface := W3Surface.new()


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
	_surface.setup(game)
	add_child(_surface)


# Toprak karelere bölünür: bir çizime en çok 16 ışık düşebilir.
func _build_earth() -> void:
	var page := W3Art.texture("kesit")
	if page == null:
		return
	var step := page.get_size() / Vector2(TILES)
	for y in TILES.y:
		for x in TILES.x:
			var part := Sprite2D.new()
			part.texture = page
			part.centered = false
			part.region_enabled = true
			part.region_rect = Rect2(Vector2(x, y) * step, step)
			part.scale = Vector2.ONE * W3Art.PX
			part.position = EARTH.position + Vector2(x, y) * step * W3Art.PX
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
	elif game.player.position.y < 60.0:
		goal = SHAFT_DARK.lerp(TOP_LIGHT, 1.0 - clampf(game.player.position.y / 60.0, 0.0, 1.0))
	_dark.color = _dark.color.lerp(goal, 1.0 - exp(-4.0 * delta))
	var eye := game.view.get_center()
	_sky.position = Vector2(eye.x * 0.55, -150.0 + (eye.y + 92.0) * 0.4)
	_sky.visible = game.view.position.y < 0.0
	_surface.visible = game.view.position.y < 60.0
	for room in _views:
		_views[room].refresh(delta, eye)


## Yapıştırılan kuralın rengi odayı baştan başa yıkar.
func wash(room: W3Room, rule: String) -> void:
	_views[room].wash(W3Rules.tint(rule))