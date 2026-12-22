extends Node2D

var _radius := 0.0
var _full := false


func _process(_delta: float) -> void:
	global_position = get_global_mouse_position()
	var full := not GameManager.can_collect_bytes()
	if _radius != GameManager.magnet_radius or _full != full:
		_radius = GameManager.magnet_radius
		_full = full
		queue_redraw()


func _draw() -> void:
	var color := Color("ff898969") if _full else Color("80fff580")
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, 128, color, 1.0)
