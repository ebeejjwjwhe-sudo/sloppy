class_name TdRebound
extends RefCounted
## İADE. İki taraf aynı yayı kullanır. Otomatik cevaplar yayı kurar.
## Öndeki slop geriye yuvarlanır. Silinse de darbe sonuna kadar gider.

const LOAD := 4
const LIMIT := 7
const PACE := 325.0
const REACH := 222.0
const EDGE := 315.0

var game: TdGame
var loaded := LOAD
var count := 0
var side := 0
var _power := 0.0
var _distance := 0.0
var _origin := Vector2.ZERO
var _point := Vector2.ZERO
var _ball: TdEnemy
var _struck: Dictionary[int, bool] = {}
var _reply := 0.0
var _cell_wait := 0.0


func reset() -> void:
	_land()
	loaded = LOAD
	_reply = 0.0
	_cell_wait = 0.0
	count = 0


func feed(pulse: Dictionary) -> void:
	if pulse.hand or pulse.child or pulse.lap > 0:
		return
	_reply = pulse.charge
	# Hız aşırtılırken bile aynı anda gelen cevaplar tek diş kurar.
	if _cell_wait <= 0.0 and loaded < LOAD:
		loaded += 1
		_cell_wait = 0.91


func ready() -> bool:
	return loaded >= LOAD and side == 0 and game.topple < 0.0 and game.wait_left <= 0.0 and game.fighting()


func _can_hit(foe: TdEnemy, lane: int) -> bool:
	return foe.alive and foe.side == lane and not foe.is_flying() and absf(foe.position.x - TdGame.CENTER) <= EDGE


func crowd(lane: int) -> int:
	var n := 0
	for foe in game.enemies:
		if _can_hit(foe, lane):
			n += 1
	return n


func counter(lane: int) -> bool:
	return game.boss != null and game.boss.side == lane and game.boss.counter_window() > 0.0


func front(lane: int) -> TdEnemy:
	var first: TdEnemy
	for foe in game.enemies:
		if _can_hit(foe, lane) and (first == null or foe.remaining() < first.remaining()):
			first = foe
	return first


func fire(lane: int) -> bool:
	if not ready() or absi(lane) != 1:
		return false
	var first := front(lane)
	if first == null:
		return false
	side = lane
	loaded = 0
	_distance = 0.0
	_origin = first.position
	_point = _origin
	count = 0
	_struck.clear()
	_power = maxf(game.base_charge(), _reply) * game.progress.mult("cevap")
	game.run.returns += 1
	if counter(side):
		game.boss.interrupt()
		game.run.blocks += 1
		game.puff(game.boss.position - Vector2(0, 60), "HAMLE İPTAL!", RetroUI.ACCENT_GREEN, 1.3)
		game._beam(game.top_point(), game.boss.position, RetroUI.ACCENT_GREEN, 9)
		game.cue("nova")
	game._beam(game.top_point(), _origin, RetroUI.ACCENT_AMBER, 6.0)
	game.cue("evade")
	game.shake(2.5)
	# Aynı slop sürekli geri sürülmesin. Ağır gövdeden yalnız darbe seker.
	if not first.is_boss() and first.data.weight < 0.7 and not first.sent_back and not game.is_late():
		_ball = first
		first.sent_back = true
		first.mode = TdEnemy.Mode.ROLL
		first.row = 0
		first.push = Vector2.ZERO
	_hit(first)
	return true


func _hit(foe: TdEnemy) -> void:
	_struck[foe.get_instance_id()] = true
	count += 1
	game.run.streak = maxi(game.run.streak, count)
	var scale := 1.0 + 0.22 * (count - 1)
	var force := _power * scale
	if not foe.is_boss():
		force += foe.max_hp * (0.09 / (1.0 + game.index))
		if count > 1:
			foe.stun(0.38)
	game.hit(foe, force, "iade")
	game.wave_ring(foe.position, 17.0 + count * 2.0, RetroUI.ACCENT_AMBER)
	if count >= 3:
		game.shake(1.8 + count * 0.32)


func tick(delta: float) -> void:
	_cell_wait = maxf(0.0, _cell_wait - delta)
	if side == 0:
		return
	var before := _point.x
	var space := maxf(1.0, EDGE - absf(_origin.x - TdGame.CENTER))
	_distance = minf(REACH, _distance + minf(PACE, space / 0.32) * delta)
	var t := _distance / REACH
	_point.x = _origin.x + side * _distance
	_point.y = lerpf(_origin.y, TdGame.GROUND - 14.0, minf(t * 3.0, 1.0)) - 24.0 * absf(sin(t * TAU)) * (1.0 - t)
	if _rolling():
		_ball.position = _point
	# Bir karede geçilen aralığı tara. Parçalanan slopun çocukları sonraki karede katılır.
	for foe in game.enemies.duplicate():
		if not _can_hit(foe, side) or _struck.has(foe.get_instance_id()):
			continue
		if (foe.position.x - before) * side >= -16.0 and (foe.position.x - _point.x) * side <= 12.0:
			_hit(foe)
			if count >= LIMIT:
				break
	if t >= 1.0 or absf(_point.x - TdGame.CENTER) >= EDGE or count >= LIMIT:
		var at := Vector2(clampf(_point.x, 65.0, 575.0), TdGame.GROUND - 68.0)
		game.puff(at, "İADE x%d" % count, RetroUI.ACCENT_AMBER, 1.0)
		if count >= 3:
			game.cue("yapis")
		_land()


func _rolling() -> bool:
	return is_instance_valid(_ball) and _ball.alive and _ball.mode == TdEnemy.Mode.ROLL


func _land() -> void:
	if _rolling():
		_ball.mode = TdEnemy.Mode.WALK
		_ball.position.x = clampf(_ball.position.x, 12.0, 628.0)
		_ball.position.y = TdGame.GROUND - _ball.half()
	_ball = null
	side = 0
	_struck.clear()


func draw(canvas: Node2D) -> void:
	if side == 0:
		if ready() and game.event == null and game.hand.is_empty() and not game.loop.held:
			_draw_direction(canvas)
		return
	for i in 3:
		var at := _point + Vector2(-side * 10.0, (i - 1) * 6.0)
		var to := at - Vector2(side * minf(_distance, 54.0 - absf(i - 1) * 17.0), 0.0)
		canvas.draw_line(at, to, RetroUI.PEN_GOLD, 5.0)
		canvas.draw_line(at, to, RetroUI.ACCENT_AMBER, 2.0)
	canvas.draw_arc(_point, 19.0, 0.0, TAU, 24, RetroUI.INK_BLACK, 4.0)
	canvas.draw_arc(_point, 19.0, 0.0, TAU, 24, RetroUI.ACCENT_AMBER, 2.0)
	if not _rolling():
		canvas.draw_circle(_point, 16.0, RetroUI.ACCENT_AMBER)
		canvas.draw_set_transform(_point, side * _distance * 0.04)
		CastArt.stamp(canvas, "slipper")
		canvas.draw_set_transform(Vector2.ZERO)
	var base := _point + Vector2(-25, -24)
	canvas.draw_string_outline(RetroUI.TITLE_FONT, base, "x%d" % count, HORIZONTAL_ALIGNMENT_CENTER, 50, 13, 5, RetroUI.INK_BLACK)
	canvas.draw_string(RetroUI.TITLE_FONT, base, "x%d" % count, HORIZONTAL_ALIGNMENT_CENTER, 50, 13, RetroUI.ACCENT_AMBER)


func _draw_direction(canvas: Node2D) -> void:
	var lane := -1 if game.aim_point.x < TdGame.CENTER else 1
	var first := front(lane)
	if first == null:
		return
	var pulse := 2.0 * sin(game.time * 7.0)
	var at := first.position - Vector2(0, first.half() + 15.0 + pulse)
	var tint := RetroUI.ACCENT_AMBER if crowd(lane) > 1 else RetroUI.STICKER
	for i in 2:
		var tip := at + Vector2((i * 8 - 1) * lane, 0)
		var arrow := PackedVector2Array([tip + Vector2(-lane * 5, -5), tip, tip + Vector2(-lane * 5, 5)])
		canvas.draw_polyline(arrow, RetroUI.INK_BLACK, 6.0)
		canvas.draw_polyline(arrow, tint, 2.5)
