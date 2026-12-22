class_name ChainLightningVFX
extends Node2D

const LIFETIME := 0.18
var _points := PackedVector2Array()
var _age := 0.0


func setup(points: Array[Vector2]) -> void:
	z_index = 5
	top_level = true
	global_transform = Transform2D.IDENTITY
	_points = PackedVector2Array(points)
	queue_redraw()


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()
		return
	modulate.a = (1.0 - _age / LIFETIME) * (0.86 + 0.14 * cos(_age * 160.0))
	queue_redraw()


func _draw() -> void:
	if _points.size() < 2:
		return
	var bolt := PackedVector2Array([_points[0]])
	for i in range(1, _points.size()):
		var start := _points[i - 1]
		var end := _points[i]
		var normal := start.direction_to(end).orthogonal()
		var spread := minf(9.0, start.distance_to(end) * 0.11)
		var steps := randi_range(4, 5)
		for j in range(1, steps):
			var offset := normal * spread * randf_range(0.35, 1.0)
			bolt.append(start.lerp(end, float(j) / steps) + offset)
			normal = -normal
		bolt.append(end)
	draw_polyline(bolt, Color("3bc9db88"), 5.0)
	draw_polyline(bolt, Color("ffe066") if _age < 0.035 else Color("e3fafc"), 1.5)
	for point in _points:
		draw_arc(point, 2.0 + 9.0 * _age / LIFETIME, 0, TAU, 12, Color("e3fafc"), 1.5)
		draw_circle(point, 2.0, Color("ffe066"))
