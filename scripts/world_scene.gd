extends Node2D

var _background := ColorRect.new()
var _drift := 0.0
var _transition: Tween


func _ready() -> void:
	_background.position = Vector2(-10, -10)
	_background.size = Vector2(660, 380)
	_background.z_index = -10
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background.color = GameManager.current_world.background_color
	add_child(_background)
	GameManager.world_changed.connect(_change_background)


func _change_background(world: WorldData) -> void:
	queue_redraw()
	if _transition != null:
		_transition.kill()
	_transition = create_tween()
	_transition.tween_property(_background, "color", world.background_color, 0.4).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	var previous := int(_drift)
	_drift = fmod(_drift + delta * 6.0, 192.0)
	if previous != int(_drift):
		queue_redraw()


func _draw() -> void:
	var trace := Color(GameManager.current_world.accent_color, 0.1)
	var shift := int(_drift)
	for x in range(shift % 32 - 32, 681, 32):
		draw_rect(Rect2(x, -10, 1, 380), trace)
	for y in range(shift % 32 - 32, 401, 32):
		draw_rect(Rect2(-10, y, 660, 1), trace)
	for x in range(shift - 384, 672, 192):
		for y in range(shift - 384, 384, 192):
			for j in 2:
				var start := Vector2(x + 12, y + 12 + j * 6)
				var end := start + Vector2(130, 64)
				draw_polyline(PackedVector2Array([start, start + Vector2(44, 0),
					end - Vector2(22, 0), end]), trace, 1.0)
				draw_rect(Rect2(start - Vector2(2, 2), Vector2(5, 5)), trace)
				draw_rect(Rect2(end - Vector2(2, 2), Vector2(5, 5)), trace)
			draw_rect(Rect2(x + 118, y + 112, 38, 38), trace, false, 2)
			for pin in range(122, 154, 6):
				draw_rect(Rect2(x + pin, y + 106, 2, 6), trace)
				draw_rect(Rect2(x + pin, y + 150, 2, 6), trace)
	for i in range(-8, 56, 4):
		var shade := Color(0.01, 0.01, 0.04, (56 - i) * 0.004)
		draw_rect(Rect2(i, i, 640 - i * 2, 360 - i * 2), shade, false, 4)
