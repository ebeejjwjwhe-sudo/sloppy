class_name TdBarricade
extends RefCounted
## Fazla katı İADE için siper yap. Siper zincirde çalışmaz, yalnız kendi
## önüne yığılan grubu tutar. Kırılınca kalıcı bir kat veya kök bırakmaz.

const OFFSET := 127.0
const WIDTH := 34.0
const TINT := RetroUI.ACCENT_AMBER
const INK := RetroUI.INK_BLACK
const TYPES := ["ZIRH", "YAYLIM", "ŞOK"]
enum Kind { ARMOR, VOLLEY, SHOCK }

var game: TdGame
var walls: Dictionary[int, Dictionary] = {}
var built_at := -1
## Halis'in oyununda sırası gelene kadar yer kapalıdır.
var open := true


static func kind(data: TdFloorData) -> Kind:
	if data.act in [TdFloorData.Act.GUST, TdFloorData.Act.PUDDLE, TdFloorData.Act.SMASH, TdFloorData.Act.CHAIN, TdFloorData.Act.BLAST, TdFloorData.Act.BOMBS]:
		return Kind.SHOCK
	if data.act == TdFloorData.Act.MATTER:
		return [Kind.ARMOR, Kind.VOLLEY, Kind.SHOCK, Kind.ARMOR][data.vein]
	if data.act == TdFloorData.Act.SPELL:
		return Kind.VOLLEY if data.id in ["rezistans", "ark", "termit", "azot", "asit"] else Kind.SHOCK
	return Kind.VOLLEY if data.damage > 0.0 else Kind.ARMOR


static func spot(side: int) -> Vector2:
	return Vector2(TdGame.CENTER + side * OFFSET, TdGame.GROUND)


func building() -> bool:
	return open and game.fighting() and is_finite(game.wait_left) and built_at != game.wave and not game.hand.is_empty() and game.topple < 0.0 and not game.loop.held


func pad(point: Vector2) -> int:
	if building():
		for side: int in [-1, 1]:
			if not walls.has(side) and Rect2(spot(side) - Vector2(WIDTH, 52), Vector2(WIDTH * 2, 52)).has_point(point):
				return side
	return 0


func place(side: int) -> bool:
	if not building() or absi(side) != 1 or walls.has(side):
		return false
	var data: TdFloorData = game.hand.data
	var level: int = game.hand.level
	var style := kind(data)
	var hp := (3 + level) * (2 if style == Kind.ARMOR else 1)
	walls[side] = {"data": data, "level": level, "hp": hp, "max": hp, "kind": style, "hurt": 0.0}
	built_at = game.wave
	game.hand = {}
	game.run.walls += 1
	game.puff(spot(side) - Vector2(0, 54), TYPES[style], TINT, 0.8)
	game.cue("yapis")
	game._after_place()
	return true


func tick(delta: float) -> void:
	for wall: Dictionary in walls.values():
		wall.hurt = maxf(0.0, wall.hurt - delta)


## Yürüyüş çizgisinde siperi geçmiş olanlar geri çekilmez. Boss ezip geçer.
func stops(foe: TdEnemy, delta: float) -> bool:
	if not walls.has(foe.side):
		return false
	var d := absf(foe.position.x - TdGame.CENTER) - OFFSET
	if d < 0.0 or d > 18.0 + foe.data.radius * foe.zoom() * 0.7:
		return false
	var wall := walls[foe.side]
	foe._bite -= delta
	if foe._bite <= 0.0 or foe.is_boss():
		foe._bite = TdEnemy.BITE_WAIT
		foe._lunge = 1.0
		wall.hurt = 0.16
		wall.hp -= 2 if foe.data.weight >= 0.7 else 1
		game.cue("isir")
		if foe.is_boss() or wall.hp <= 0:
			walls.erase(foe.side)
			game.wave_ring(spot(foe.side), 36.0, RetroUI.ACCENT_RED)
			game.cue("kirik")
			return false
	return true


## Tekli ve alan siperi kulenin otomatik cevabından pay alır, üst kata güç vermez.
func reply(power: float) -> void:
	for side: int in walls:
		var wall := walls[side]
		if wall.kind == Kind.ARMOR:
			continue
		var closest: TdEnemy
		for foe in game.enemies:
			if not foe.alive or foe.is_flying() or foe.side != side:
				continue
			var d := absf(foe.position.x - TdGame.CENTER) - OFFSET
			if d >= 0.0 and d <= 108.0 and (closest == null or foe.remaining() < closest.remaining()):
				closest = foe
		if closest == null:
			continue
		var from := spot(side) - Vector2(0, 24)
		var force := power * (1.0 + 0.45 * (int(wall.level) - 1))
		if wall.kind == Kind.VOLLEY:
			game.shoot(from, closest, TdShot.Look.PAPER, 1.5 * force, "barikat")
		else:
			game._beam(from, closest.position, RetroUI.SHIELD_BLUE, 4.0)
			game.explode(closest.position, 38.0, 0.55 * force, 0.25, "barikat")


func draw(canvas: Node2D, clock: float) -> void:
	for side: int in [-1, 1]:
		var at := spot(side)
		if walls.has(side):
			_draw_wall(canvas, at, walls[side])
		elif building():
			var lit := pad(game.aim_point) == side
			var shade := RetroUI.ACCENT_GREEN if lit else TINT
			var box := Rect2(at - Vector2(WIDTH, 52), Vector2(WIDTH * 2, 52))
			canvas.draw_rect(box, Color(INK, 0.78 if lit else 0.55))
			for dx: float in [-1.0, 1.0]:
				for dy: float in [-1.0, 1.0]:
					var pt := box.get_center() + Vector2(dx, dy) * box.size * 0.5
					canvas.draw_line(pt, pt - Vector2(dx * 9, 0), shade, 2)
					canvas.draw_line(pt, pt - Vector2(0, dy * 9), shade, 2)
			var style := kind(game.hand.data)
			_label(canvas, at.y - 37, at.x, "BARİKAT", shade)
			_label(canvas, at.y - 25, at.x, TYPES[style], RetroUI.STICKER)
			if not lit:
				var y := roundf(at.y - 11 + sin(clock * 5.0) * 2.0)
				canvas.draw_polyline(PackedVector2Array([Vector2(at.x - 5, y - 4), Vector2(at.x, y), Vector2(at.x + 5, y - 4)]), shade, 3)
			else:
				var note: String = ["İki kat dayanır", "Tek hedefe ateş eder", "Grubu sersemletir"][style]
				_label(canvas, at.y - 72, at.x, note, RetroUI.ACCENT_GREEN)


func _label(canvas: Node2D, y: float, x: float, words: String, tint: Color) -> void:
	var origin := Vector2(x - 72, y)
	canvas.draw_string_outline(RetroUI.TITLE_FONT, origin, words, HORIZONTAL_ALIGNMENT_CENTER, 144, 9, 4, INK)
	canvas.draw_string(RetroUI.TITLE_FONT, origin, words, HORIZONTAL_ALIGNMENT_CENTER, 144, 9, tint)


func _draw_wall(canvas: Node2D, at: Vector2, wall: Dictionary) -> void:
	var shade: Color = [RetroUI.ACCENT_GREEN, TINT, RetroUI.SHIELD_BLUE][wall.kind]
	if wall.hurt > 0:
		at.y += 2.0
		shade = RetroUI.ACCENT_RED
	canvas.draw_set_transform(at - Vector2(0, 8))
	TdFloor.stamp(canvas, wall.data, wall.level, 0, 0.84)
	canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_rect(Rect2(at - Vector2(22, 14), Vector2(44, 14)), INK)
	for i in 5:
		var a := at + Vector2(i * 8 - 18, -3)
		canvas.draw_line(a, a + Vector2(5, -9), shade, 4.0)
	canvas.draw_rect(Rect2(at - Vector2(22, 49), Vector2(44, 7)), INK)
	canvas.draw_rect(Rect2(at - Vector2(20, 47), Vector2(40.0 * wall.hp / wall.max, 3)), shade)
