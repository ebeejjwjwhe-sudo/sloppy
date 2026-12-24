class_name TdShot
extends Node2D
## Terlik, fatura ya da sigorta: hedefini izler, varınca kulesine haber verir. Hareketini TdGame.tick() sürer.

enum Look { SLIPPER, PAPER, FUSE }
const PACE := {Look.SLIPPER: 300.0, Look.PAPER: 620.0, Look.FUSE: 210.0}

var look := Look.SLIPPER
var target: TdEnemy
var damage := 0.0
## FUSE patlama yarıçapı; 0 ise tek hedef.
var blast := 0.0
var stuns := 0.0
var source := ""
var alive := true
var _life := 2.5
var _aim := Vector2.ZERO


func tick(delta: float, game: TdGame) -> void:
	_life -= delta
	if _life <= 0.0:
		alive = false
		return
	var chasing := is_instance_valid(target) and target.alive
	if chasing:
		_aim = target.position
	var step: float = PACE[look] * delta
	if position.distance_to(_aim) <= step + (target.data.radius * 0.6 if chasing else 0.0):
		alive = false
		if blast > 0.0:
			game.explode(_aim, blast, damage, stuns, source)
		elif chasing:
			if look == Look.SLIPPER:
				target.shove(2.0)
			game.hit(target, damage, source)
		return
	var way := position.direction_to(_aim)
	position += way * step
	rotation = way.angle() if look == Look.PAPER else rotation + delta * 18.0


func _draw() -> void:
	match look:
		Look.SLIPPER:
			CastArt.stamp(self, "slipper")
		Look.PAPER:
			draw_line(Vector2(-22, 0), Vector2(-6, 0), Color(1, 1, 1, 0.45), 3.0)
			draw_rect(Rect2(-7, -4, 14, 8), RetroUI.INK_BLACK)
			draw_rect(Rect2(-6, -3, 12, 6), RetroUI.STICKER)
			draw_line(Vector2(-4, -1), Vector2(3, -1), RetroUI.PENCIL, 1.0)
			draw_line(Vector2(-4, 1), Vector2(1, 1), RetroUI.ACCENT_RED, 1.0)
		Look.FUSE:
			draw_circle(Vector2.ZERO, 9, Color(1.0, 0.75, 0.2, 0.3))
			draw_rect(Rect2(-7, -4, 14, 8), RetroUI.INK_BLACK)
			draw_rect(Rect2(-6, -3, 12, 6), Color("bfe9ff"))
			draw_line(Vector2(-3, 1), Vector2(3, -1), RetroUI.ACCENT_RED, 2.0)
