extends Node2D
## Bittekin'in yere attığı sümük: önce havada uçar, düşünce üstünden geçen düşmanı yavaşlatır.
## CockroachSpawner'ın çocuğudur; tur ya da Boss başlayınca o temizler.

const RADIUS := 54.0
const LIFE := 10.0
const FLIGHT := 0.5
## Sümükteki düşmanın zaman hızı.
const DRAG := 0.35
const GREEN := Color("a5d64c")
const LIGHT := Color("d9f59a")

static var pools: Array[Node2D] = []

var _from := Vector2.ZERO
var _age := -FLIGHT


func launch(from: Vector2, to: Vector2) -> void:
	_from = from
	position = to
	z_index = 1


## Düşmanlar kendi delta'larını bununla çarpar.
static func drag(bug: Node2D) -> float:
	for pool in pools:
		if ((bug.position - pool.position) * Vector2(1.0, 1.7)).length() < RADIUS:
			return DRAG
	return 1.0


func _exit_tree() -> void:
	pools.erase(self)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	var before := _age
	_age += delta
	if before < 0.0 and _age >= 0.0:
		pools.append(self)
		AudioManager.play_guide("splat")
	if _age >= LIFE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	if _age < 0.0:
		var t := 1.0 + _age / FLIGHT
		var at := (_from - position).lerp(Vector2.ZERO, t) + Vector2(0, -90.0 * sin(PI * t))
		draw_circle(at, 9.0, RetroUI.INK_BLACK)
		draw_circle(at, 7.5, GREEN)
		draw_circle(at + Vector2(-2, -3), 2.5, LIGHT)
		return
	var grow := 1.0 - pow(1.0 - minf(1.0, _age / 0.18), 3.0)
	var fade := clampf((LIFE - _age) / 1.5, 0.0, 1.0)
	for ring: Array in [[1.0, Color(RetroUI.INK_BLACK, 0.55 * fade)], [0.95, Color(GREEN, 0.8 * fade)], [0.62, Color(LIGHT, 0.35 * fade)]]:
		var shape := PackedVector2Array()
		for i in 28:
			var a := TAU * i / 28.0
			var lobe := 1.0 + 0.13 * sin(a * 5.0 + position.x) + 0.05 * sin(a * 3.0 + _age * 2.0)
			shape.append(Vector2(cos(a), sin(a) / 1.7) * RADIUS * lobe * grow * float(ring[0]))
		draw_colored_polygon(shape, ring[1])
	# Patlayan baloncuklar.
	for i in 6:
		var beat := fmod(_age * 0.7 + i * 0.37, 1.0)
		var spot := Vector2(cos(i * 2.4) * 30.0, sin(i * 2.4) * 15.0) * grow
		draw_arc(spot, 1.0 + 4.0 * beat, 0, TAU, 10, Color(LIGHT, (1.0 - beat) * fade), 1.0)
