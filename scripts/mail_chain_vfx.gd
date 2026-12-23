class_name MailChainVFX
extends Node2D
## Reply-All Botu'nun "şimşeği": zarf hedeften hedefe seker, konu satırı her sekmede uzar.

const HOP := 0.075
const FADE := 0.35
var _points: Array[Vector2] = []
var _age := 0.0


func setup(points: Array[Vector2]) -> void:
	z_index = 6
	top_level = true
	global_transform = Transform2D.IDENTITY
	_points = points


func _process(delta: float) -> void:
	_age += delta
	if _points.size() < 2 or _age >= HOP * (_points.size() - 1) + FADE:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	if _points.size() < 2:
		return
	var hops := _points.size() - 1
	var travel := minf(_age / HOP, hops)
	var fade := 1.0 - clampf((_age - HOP * hops) / FADE, 0.0, 1.0)
	for i in hops:
		if travel <= i:
			break
		var end := _points[i].lerp(_points[i + 1], minf(1.0, travel - i))
		draw_dashed_line(_points[i], end, Color(1.0, 0.92, 0.55, 0.8 * fade), 2.0, 4.0)
		if travel >= i + 1:
			# Ulaşan postanın "okunmamış" rozeti.
			draw_circle(_points[i + 1] + Vector2(11, -11), 6, Color(0.9, 0.22, 0.27, fade))
			draw_string(ThemeDB.fallback_font, _points[i + 1] + Vector2(8, -8), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, fade))
	var index := mini(int(travel), hops - 1)
	var spot := _points[index].lerp(_points[index + 1], minf(1.0, travel - index))
	draw_set_transform(spot, _age * 14.0 if travel < hops else 0.0, Vector2.ONE * (1.0 + 0.25 * sin(_age * 30)))
	draw_rect(Rect2(-9, -6, 18, 12), Color(0.05, 0.05, 0.08, fade))
	draw_rect(Rect2(-8, -5, 16, 10), Color(1, 1, 0.95, fade))
	draw_polyline(PackedVector2Array([Vector2(-8, -5), Vector2(0, 1), Vector2(8, -5)]), Color(0.9, 0.22, 0.27, fade), 1.5)
	draw_set_transform(Vector2.ZERO)
	var subject := "RE: ".repeat(index + 1)
	draw_string_outline(ThemeDB.fallback_font, spot + Vector2(-30, -12), subject, HORIZONTAL_ALIGNMENT_CENTER, 60, 8, 3, Color(0.05, 0.05, 0.08, fade))
	draw_string(ThemeDB.fallback_font, spot + Vector2(-30, -12), subject, HORIZONTAL_ALIGNMENT_CENTER, 60, 8, Color(1, 0.92, 0.55, fade))
