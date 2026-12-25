class_name W3Kova
extends W3Prey
## Tuvalin tavanından sarkan boya kovası. Kesince patlar: değdiği avları yaralar ve yarı yarıya değerlendirir.

const SPLASH := 104.0
const TINTS: Array[Color] = [RetroUI.SHIELD_BLUE, RetroUI.ACCENT_RED, RetroUI.ACCENT_AMBER]

var home := Vector2.ZERO
var _tint := Color.WHITE


func _born() -> void:
	home = position
	_tint = TINTS.pick_random()


func can_grow() -> bool:
	return false


func _think(delta: float) -> void:
	vel = vel.lerp(Vector2.ZERO, minf(1.0, delta * 5.0))
	position = position.lerp(home, minf(1.0, delta * 4.0)) + vel * delta
	W3Art.show_frame(body, int(age * 6.0) % 6)


func die(way: Vector2) -> void:
	if gone:
		return
	var at := center()
	super(way)
	game.fx.ring(at, _tint, SPLASH, 0.35)
	game.fx.burst(at, _tint, 30, 220.0)
	game.audio.play("islak_boya", randf_range(0.95, 1.1), 120)
	for other: W3Prey in room.prey.duplicate():
		if other != self and not other.gone and other.kind != "kova" and other.center().distance_to(at) < SPLASH:
			other.worth *= 1.5
			other.hurt(game.blade(room) * 1.2, (other.center() - at).normalized(), 1.0)


func _draw() -> void:
	var hook := home - position
	draw_line(Vector2(0, -8), hook - Vector2(0, 60), RetroUI.WOOD, 1.5)
	var tin := PackedVector2Array([Vector2(-12, -10), Vector2(12, -10), Vector2(9, 10), Vector2(-9, 10)])
	draw_colored_polygon(PackedVector2Array([Vector2(-14, -12), Vector2(14, -12), Vector2(11, 12), Vector2(-11, 12)]), RetroUI.INK_BLACK)
	draw_colored_polygon(tin, RetroUI.PENCIL)
	draw_rect(Rect2(-12, -10, 24, 6), _tint)
	draw_rect(Rect2(-8, -4, 4, 8), _tint)
