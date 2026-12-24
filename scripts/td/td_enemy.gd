class_name TdEnemy
extends Node2D
## Yoldan Disket'e yürüyen slop. Hareketini TdGame.tick() sürer; Boss huyları da buradadır.

const Trait := TdEnemyData.Trait
## Boss'un yapacağı şeyi haber verdiği süre.
const CAST := 0.9
## Sersemlik geçince bu kadar bağışık kalır, yoksa kuleler düşmanı sonsuza dek dondururdu.
const STUN_REST := 1.1
const POWERS := {"makarna": "sleep", "karides": "cards", "kup": "blink", "vayb": "call"}
const RHYTHM := {"sleep": 7.0, "cards": 6.5, "blink": 5.5, "call": 7.0}

var data: TdEnemyData
var hp := 1.0
var max_hp := 1.0
var alive := true
var path := 0
## Yolda alınan piksel.
var gone := 0.0
var slow_left := 0.0
var slow_share := 0.0
var stun_left := 0.0
## Filtrenin kalan vuruş hakkı.
var shield := 0
var rage := false
## Ana Model'in çağırdığı küçük Boss: huyu yoktur, turu bitirmez.
var errand := false

var _lane := Vector2.ZERO
var _length := 1.0
var _start := Vector2.ZERO
var _push := 0.0
var _grip := 1.0
var _clock := randf() * TAU
var _hurt := 0.0
var _timer := 4.0
var _stun_rest := 0.0
## Övülen slop hemen yeniden övülmez: yan yana yalakalar birbirini katlamaz.
var _praised := 0.0
var _casting := 0.0
var _turn := 0
var _summons := 0
var _facing := 1.0


func setup(from: TdEnemyData, board: TdBoard, on_path: int, toughness: float, at := 0.0) -> void:
	data = from
	path = on_path
	gone = at
	max_hp = data.hp * toughness
	hp = max_hp
	_lane = Vector2(randf_range(-4, 4), randf_range(-4, 4)) if data.radius < 16.0 else Vector2.ZERO
	shield = int(data.power) if data.quirk == Trait.SHIELD else 0
	z_index = 7 if is_flying() else (5 if is_boss() else 4)
	_start = board.spot(path, 0.0)
	_length = _start.distance_to(board.data.cpu) if is_flying() else board.length(path)
	_place(board)


func is_boss() -> bool:
	return data.quirk == Trait.BOSS


func is_flying() -> bool:
	return data.quirk == Trait.FLY


## Disket'e kalan yol; kuleler en küçüğüne vurur.
func remaining() -> float:
	return _length - gone


func _place(board: TdBoard) -> void:
	var before := position
	if is_flying():
		position = _start.lerp(board.data.cpu, gone / _length) + Vector2(0, -10)
	else:
		position = board.spot(path, gone) + _lane
	if absf(position.x - before.x) > 0.2:
		_facing = signf(position.x - before.x)


## Disket'e ulaştıysa true döner.
func tick(delta: float, game: TdGame) -> bool:
	_clock += delta
	_hurt = maxf(0.0, _hurt - delta)
	slow_left = maxf(0.0, slow_left - delta)
	stun_left = maxf(0.0, stun_left - delta)
	_stun_rest = maxf(0.0, _stun_rest - delta)
	_praised = maxf(0.0, _praised - delta)
	_grip = minf(1.0, _grip + 0.13 * delta)
	var angry := game.is_late()
	if angry:
		_push = 0.0
		stun_left = 0.0
		slow_left = 0.0
	if _push > 0.0:
		var step := minf(_push, 280.0 * delta)
		_push -= step
		gone = maxf(0.0, gone - step)
	if stun_left <= 0.0 and _casting <= 0.0:
		var pace := data.speed * game.walk_pace() * (1.25 if rage else 1.0) * (1.4 if angry else 1.0)
		if slow_left > 0.0:
			pace *= 1.0 - slow_share * (0.5 if is_boss() else 1.0)
		gone += pace * delta
	_place(game.board)
	if data.quirk == Trait.HEAL and not angry:
		_heal(delta, game)
	elif is_boss() and not errand:
		_scheme(delta, game)
	return gone >= _length - 20.0


# Yalaka Asistan yakındakileri över, övülen iyileşir.
func _heal(delta: float, game: TdGame) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = 1.6
	for foe in game.enemies:
		if foe != self and foe.alive and foe._praised <= 0.0 and foe.hp < foe.max_hp and foe.position.distance_to(position) < 62.0:
			foe.hp = minf(foe.max_hp, foe.hp + foe.max_hp * data.power * (0.3 if foe.is_boss() else 2.0))
			foe._praised = 1.5
			game.puff(foe.position + Vector2(0, -14), "+", RetroUI.ACCENT_GREEN)


func _scheme(delta: float, game: TdGame) -> void:
	if not rage and hp < max_hp * 0.5:
		rage = true
		_timer = 1.0
		game.on_boss_rage(self)
	if data.id == "ana_model" and _summons < 3 and hp < max_hp * (0.75 - 0.25 * _summons):
		_summons += 1
		game.summon_ghost(self, _summons)
	if stun_left > 0.0:
		return
	if _casting > 0.0:
		_casting -= delta
		if _casting <= 0.0:
			game.boss_cast(self, _power())
			_turn += 1
		return
	_timer -= delta
	if _timer <= 0.0 and gone > 40.0:
		_casting = CAST
		_timer = RHYTHM[_power()] * (0.65 if rage else 1.0)
		game.on_boss_cast(self)


func _power() -> String:
	return POWERS.get(data.id, ["cards", "sleep", "call", "blink"][_turn % 4])


## Geri iter. Art arda itilen düşman ayağını sağlam basar.
func shove(distance: float) -> void:
	_push = minf(_push + distance * (1.0 - data.weight) * _grip, 90.0)
	_grip = maxf(0.12, _grip * 0.84)


func stun(seconds: float) -> void:
	if _stun_rest > 0.0:
		return
	stun_left = seconds * (1.0 - data.weight)
	_stun_rest = stun_left + STUN_REST


func slow(share: float, seconds: float) -> void:
	slow_share = maxf(share, slow_share if slow_left > 0.0 else 0.0)
	slow_left = maxf(slow_left, seconds)


func hurt(amount: float) -> void:
	hp = maxf(0.0, hp - amount)
	_hurt = 0.12


# ---------------------------------------------------------------- çizim

func _process(_delta: float) -> void:
	queue_redraw()


func _frame(beat: float) -> int:
	if is_boss():
		if stun_left > 0.0:
			return 3
		if _hurt > 0.05:
			return 2
		if _casting > 0.0:
			return 5
		return 4 if rage else (1 if fmod(_clock, 3.0) < 0.15 else 0)
	return 6 if _hurt > 0.04 or stun_left > 0.0 else int(beat * 1.5) % 6


func _draw() -> void:
	var zoom := CastArt.PX * data.zoom * (0.6 if errand else 1.0)
	var extent := CastArt.cell(data.sheet) * zoom
	var beat := _clock * (4.0 + data.speed * 0.07)
	CastArt.shadow(self, extent.y * 0.42 + (14.0 if is_flying() else 0.0), extent.x * (0.45 if is_flying() else 0.66))
	var squash := Vector2(1.12, 0.88) if _hurt > 0.05 else Vector2.ONE
	if _casting > 0.0:
		squash = Vector2.ONE * (1.0 + 0.12 * sin(_casting * 30.0))
	elif is_boss():
		squash += Vector2(0.02, -0.03) * sin(_clock * 6.0)
	# Yandan görünenler sola giderken döner.
	if data.id in ["kopekbaligi", "kamyon", "timsah"] and _facing < 0.0:
		squash.x = -squash.x
	var sway := 0.03 * sin(beat * PI * 0.5) if not is_boss() else 0.03 * sin(_clock * 4.0)
	draw_set_transform(Vector2(0, 2.0 * sin(_clock * 5.0)) if is_flying() else Vector2.ZERO, sway, squash)
	var tint := Color.WHITE
	if _hurt > 0.07:
		tint = Color(1.9, 1.9, 1.9)
	elif slow_left > 0.0:
		tint = Color("b5dcff")
	elif rage:
		tint = Color(1.15, 0.92, 0.9)
	CastArt.stamp(self, data.sheet, _frame(beat), 0, zoom, tint)
	draw_set_transform(Vector2.ZERO)
	if shield > 0:
		draw_arc(Vector2.ZERO, extent.y * 0.55, 0, TAU, 24, Color(0.45, 0.8, 1.0, 0.35 + 0.1 * shield), 2.0)
	if stun_left > 0.0:
		for i in 3:
			draw_circle(Vector2(0, -extent.y * 0.5 - 2) + Vector2.from_angle(_clock * 7.0 + i * TAU / 3) * Vector2(9, 3), 1.6, RetroUI.ACCENT_AMBER)
	if hp < max_hp and (not is_boss() or errand):
		var bar := Rect2(-9, -extent.y * 0.5 - 5, 18, 3)
		draw_rect(bar.grow(1), RetroUI.INK_BLACK)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * hp / max_hp, 3)), RetroUI.ACCENT_RED)
