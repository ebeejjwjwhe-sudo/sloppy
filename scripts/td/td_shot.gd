class_name TdShot
extends Node2D
## Terlik, fatura, sigorta ya da Disket'in cevabı: hedefini izler, varınca vurur. Hareketini TdGame.tick() sürer.

enum Look { SLIPPER, PAPER, FUSE, ANSWER }
const PACE := {Look.SLIPPER: 340.0, Look.PAPER: 620.0, Look.FUSE: 260.0, Look.ANSWER: 520.0}

var look := Look.SLIPPER
var target: TdEnemy
var damage := 0.0
## FUSE patlama yarıçapı; 0 ise tek hedef.
var blast := 0.0
var stuns := 0.0
var slows := 0.0
## Patlama bu kadar parçaya sıçrar.
var splits := 0
var source := ""
## Isınmış silahın elementi (TdSpells).
var element := ""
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
		game.spells.charm = element
		if blast > 0.0:
			game.explode(_aim, blast, damage, stuns, source)
			if splits > 0:
				game.matter.scatter(_aim, splits, damage * 0.45, blast * 0.75, source, element)
		elif chasing:
			if slows > 0.0:
				target.slow(slows, 1.2)
			game.hit(target, damage, source)
		game.spells.charm = ""
		return
	var way := position.direction_to(_aim)
	position += way * step
	rotation = way.angle() if look in [Look.PAPER, Look.ANSWER] else rotation + delta * 18.0


func _draw() -> void:
	if not element.is_empty():
		var glow := TdMatter.tint_of(element)
		draw_line(Vector2(-26, 0), Vector2.ZERO, Color(glow, 0.45), 9.0)
		draw_circle(Vector2.ZERO, 11.0, Color(glow, 0.5))
	match look:
		Look.SLIPPER:
			CastArt.stamp(self, "slipper")
		Look.PAPER:
			draw_line(Vector2(-22, 0), Vector2(-6, 0), Color(1, 1, 1, 0.45), 3.0)
			draw_rect(Rect2(-7, -4, 14, 8), RetroUI.INK_BLACK)
			draw_rect(Rect2(-6, -3, 12, 6), RetroUI.STICKER)
			draw_line(Vector2(-4, -1), Vector2(3, -1), RetroUI.PENCIL, 1.0)
			draw_line(Vector2(-4, 1), Vector2(1, 1), RetroUI.ACCENT_RED, 1.0)
		Look.ANSWER:
			var tint := Color("6fe6ff") if source == "imlec" else Color("ffb53a")
			draw_line(Vector2(-20, 0), Vector2(-4, 0), Color(tint, 0.5), 5.0)
			draw_rect(Rect2(-8, -6, 16, 11), RetroUI.INK_BLACK)
			draw_rect(Rect2(-7, -5, 14, 9), tint)
			for i in 3:
				draw_rect(Rect2(-5 + i * 4, -2, 2, 2), RetroUI.INK_BLACK)
		Look.FUSE:
			draw_circle(Vector2.ZERO, 9, Color(1.0, 0.75, 0.2, 0.3))
			draw_rect(Rect2(-7, -4, 14, 8), RetroUI.INK_BLACK)
			draw_rect(Rect2(-6, -3, 12, 6), Color("bfe9ff"))
			draw_line(Vector2(-3, 1), Vector2(3, -1), RetroUI.ACCENT_RED, 2.0)
