class_name TdThreats
extends RefCounted
## Düşman atışını hazırlanırken kes veya havadayken vur. Uçan merminin
## sahibine ihtiyacı yoktur. Dalga bittiğinde hiçbir atış sonraki tura kalmaz.

const AIM := 0.75
const FLIGHT := 1.45
const RADIUS := 19.0
const INK := RetroUI.INK_BLACK
const COLORS := {"havan": RetroUI.ACCENT_RED, "buyucu": RetroUI.SHIELD_BLUE, "ayna": RetroUI.ACCENT_AMBER}
const LABELS := {"havan": "HAVAN", "buyucu": "BÜYÜ", "ayna": "AYNA"}

var game: TdGame
var shots: Array[Dictionary] = []
var _gap := 0.0
var _weld_gap := 0.0


func reset() -> void:
	shots.clear()
	_gap = 0.0
	_weld_gap = 0.0


func tick(delta: float) -> void:
	# Hızlı oyunda da mermiyi görüp vurmak için aynı vakit var.
	var dt := delta / game.speed
	_gap = maxf(0.0, _gap - dt)
	_weld_gap = maxf(0.0, _weld_gap - dt)
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		if shot.wave != game.wave:
			shots.remove_at(i)
			continue
		shot.age += dt
		shot.point = _arc(shot.origin, game.top_point(), minf(1.0, shot.age / FLIGHT))
		if shot.age >= FLIGHT:
			shots.remove_at(i)
			_impact(shot.kind)

	for foe in game.enemies:
		if not foe.alive or not (foe.is_ranged() or foe.data.id == "kaynakci"):
			continue
		foe.ranged_rest = maxf(0.0, foe.ranged_rest - delta)
		if foe.stun_left > 0.0 or foe.shocked > 0.0 or foe.mode != TdEnemy.Mode.WALK or game.is_late():
			if foe.charging > 0.0 or foe.reflected:
				game.puff(foe.position - Vector2(0, 28), "KESİLDİ", RetroUI.ACCENT_GREEN)
				foe.charging = 0.0
				foe.reflected = false
				foe.ranged_rest = 3.5
			continue
		if foe.charging > 0.0:
			foe.charging -= dt
			if foe.charging <= 0.0:
				_fire(foe)
			continue
		var away := absf(foe.position.x - TdGame.CENTER)
		if foe.ranged_rest > 0.0 or away > 287.0:
			continue
		if foe.data.id == "kaynakci":
			if _weld_gap <= 0.0:
				_weld(foe)
			continue
		if away < 86.0 or _gap > 0.0 or shots.size() >= 2:
			continue
		if foe.data.id == "ayna" and not foe.reflected:
			foe.shield = maxi(1, foe.shield)
			continue
		if foe.data.id == "buyucu" and game.floors.is_empty():
			continue
		foe.charging = AIM
		foe.reflected = false
		_gap = 1.32
		game.cue("message")


func _weld(foe: TdEnemy) -> void:
	var target: TdEnemy
	var nearest := 98.0
	for other in game.enemies:
		if not other.alive or other.shield > 0 or other.data.quirk != TdEnemyData.Trait.ARMOR or other.side != foe.side:
			continue
		var d := foe.position.distance_to(other.position)
		if d < nearest:
			nearest = d
			target = other
	if target == null:
		foe.ranged_rest = 0.3
		return
	target.shield = 1
	foe.ranged_rest = 4.8
	_weld_gap = 1.2
	game._beam(foe.position, target.position, RetroUI.ACCENT_AMBER, 4.0)
	game.wave_ring(target.position, 24.0, RetroUI.SHIELD_BLUE)
	game.puff(target.position - Vector2(0, 26), "+1 KALKAN", RetroUI.SHIELD_BLUE)
	game.cue("yapis")


func killed(foe: TdEnemy) -> void:
	if foe.data.id == "varil":
		game.explode(foe.position, 69.0, foe.max_hp * 0.65, 0.28, "varil")


func _fire(foe: TdEnemy) -> void:
	foe.charging = 0.0
	foe.ranged_rest = 5.0
	var start := _muzzle(foe)
	shots.append({"origin": start, "point": start, "age": 0.0, "kind": foe.data.id, "wave": game.wave})
	game.wave_ring(start, 20.0, COLORS[foe.data.id])
	game.cue("evade")


func _impact(kind: String) -> void:
	if kind == "buyucu":
		if not game.floors.is_empty():
			var floor_ := game.floors[-1]
			if floor_.mute <= 0.0:
				floor_.sulk(2.0, "SUSTU")
	else:
		game.warm(0.065 if kind == "havan" else 0.035)
	game.wave_ring(game.top_point(), 30.0, COLORS[kind])
	game.puff(game.top_point() + Vector2(0, -30), LABELS[kind], COLORS[kind])
	game.cue("boom")
	game.shake(2.0)


func click(point: Vector2) -> bool:
	var selected := -1
	var nearest := RADIUS
	for i in shots.size():
		var distance := point.distance_to(shots[i].point)
		if distance <= nearest:
			nearest = distance
			selected = i
	if selected < 0:
		return false
	var at: Vector2 = shots[selected].point
	shots.remove_at(selected)
	game.wave_ring(at, 26.0, RetroUI.ACCENT_GREEN)
	game.puff(at, "VURDUN!", RetroUI.ACCENT_GREEN)
	game.cue("close")
	return true


func _muzzle(foe: TdEnemy) -> Vector2:
	return foe.position - Vector2(foe.side * 6, foe.half() + 6)


func _arc(start: Vector2, end: Vector2, t: float) -> Vector2:
	var lift := 46.0 + absf(end.x - start.x) * 0.16
	return start.lerp(end, t) - Vector2(0, 4.0 * lift * t * (1.0 - t))


func draw(canvas: Node2D) -> void:
	var end := game.top_point()
	for foe in game.enemies:
		if not foe.alive or foe.charging <= 0.0:
			continue
		var start := _muzzle(foe)
		var tint: Color = COLORS[foe.data.id]
		for i in range(1, 15):
			var dot := _arc(start, end, i / 15.0)
			canvas.draw_circle(dot, 2.0, INK)
			canvas.draw_circle(dot, 1.3, tint)
		_label(canvas, start - Vector2(0, 14), LABELS[foe.data.id], RetroUI.STICKER)
		canvas.draw_circle(start, 7, INK)
		canvas.draw_arc(start, 5.0, -PI / 2, TAU * (1.0 - foe.charging / AIM) - PI / 2, 20, tint, 3.0)
	for shot in shots:
		var tint: Color = COLORS[shot.kind]
		var at: Vector2 = shot.point
		for i in range(1, 6):
			var dot := _arc(shot.origin, end, maxf(0.0, (shot.age - i * 0.035) / FLIGHT))
			canvas.draw_circle(dot, 7.0 - i, Color(tint, 0.72 - i * 0.12))
		var lit := at.distance_to(game.aim_point) <= RADIUS
		canvas.draw_arc(at, RADIUS - 2, 0, TAU, 28, INK, 3.5)
		canvas.draw_arc(at, RADIUS - 2, 0, TAU, 28, RetroUI.ACCENT_GREEN if lit else RetroUI.STICKER, 1.5)
		canvas.draw_circle(at, 11.0, INK)
		canvas.draw_circle(at, 9.0, tint)
		_label(canvas, at + Vector2(0, 4), "!", RetroUI.STICKER, 13)
		_label(canvas, at - Vector2(0, 21), "TIKLA", RetroUI.ACCENT_GREEN if lit else RetroUI.STICKER)


func _label(canvas: Node2D, at: Vector2, words: String, tint: Color, size := 9) -> void:
	var origin := at - Vector2(30, 0)
	canvas.draw_string_outline(RetroUI.TITLE_FONT, origin, words, HORIZONTAL_ALIGNMENT_CENTER, 60, size, 4, INK)
	canvas.draw_string(RetroUI.TITLE_FONT, origin, words, HORIZONTAL_ALIGNMENT_CENTER, 60, size, tint)
