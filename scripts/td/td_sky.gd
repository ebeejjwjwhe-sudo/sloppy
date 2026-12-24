class_name TdSky
extends Node2D
## Tırmanılan manzara ve üstünde durulan asansör. Resimleri tools/build_sky.py çizer.
## Resim mantık ölçüsünün 1.5 katıdır: 640x360 pencere + 540 tırmanış + her yandan 10 pay.

const FOLDER := "res://assets/sprites/kule/"
const SCALE := 1.0 / 1.5
const PAD := 10.0
const TRAVEL := 540.0

var _far: Texture2D
var _near: Texture2D
var _lift: Texture2D
var _rope: Texture2D
var _board := ""
var _at := 0.0
var _clock := 0.0


func setup(board: TdBoardData) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if board.id == _board:
		return
	_board = board.id
	_far = load(FOLDER + "sky_%s.png" % _board)
	_near = load(FOLDER + "near_%s.png" % _board)
	_lift = load(FOLDER + "lift.png")
	_rope = load(FOLDER + "lift_rope.png")
	queue_redraw()


## 0 diyarın dibi, 1 tepesi.
func climb(share: float, _tower: float) -> void:
	_at = share
	queue_redraw()


func _process(delta: float) -> void:
	_clock += delta


func _draw() -> void:
	if _far == null:
		return
	var tall := _far.get_height() * SCALE
	draw_texture_rect(_far, Rect2(Vector2(-PAD, 360.0 + PAD - tall + TRAVEL * _at).snappedf(0.5), _far.get_size() * SCALE), false)
	if _near != null:
		var high := _near.get_height() * SCALE
		draw_texture_rect(_near, Rect2(Vector2(-PAD, 360.0 + PAD - high + (high - 360.0 - PAD * 2.0) * _at).snappedf(0.5), _near.get_size() * SCALE), false)
	# Asansörün halatları yukarı kayar.
	for x: float in [16.0, 608.0]:
		var step := _rope.get_height() * SCALE
		var y := fposmod(TRAVEL * _at * 1.6, step) - step
		while y < TdGame.GROUND:
			draw_texture_rect(_rope, Rect2(Vector2(x, y).snappedf(0.5), _rope.get_size() * SCALE), false)
			y += step
	draw_texture_rect(_lift, Rect2(Vector2(-PAD, TdGame.GROUND - 6.0 + 0.5 * sin(_clock * 1.8)), _lift.get_size() * SCALE), false)
