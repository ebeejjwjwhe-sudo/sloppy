class_name W3Koyun
extends W3Prey
## Kısayol Otlağı'nın sürüsü. Koyun kaçar, köşeye sıkışınca üstünden atlar. İnek umursamaz. Altın olan çabuk kaybolur.

const SIGHT := 92.0

var _wait := 0.0
var _way := 1.0
var _run := 0.0
var _life := 13.0


func _born() -> void:
	_way = [-1.0, 1.0].pick_random()
	_wait = randf() * 2.0


func _think(delta: float) -> void:
	var gap := player_gap()
	var near := absf(gap.x) < SIGHT and absf(gap.y) < 60.0
	if kind == "altin":
		_life -= delta
		if _life <= 0.0:
			game.fx.word(center(), "KAÇTI!", RetroUI.ACCENT_AMBER, 11)
			room.lose(self)
			return
	if kind == "inek":
		_graze(delta, 14.0)
		if grow > 0.5:
			_bump(0.9 + grow)
		return
	if (near or _flash > 0.0) and not ghost:
		_run = 0.7
	_run -= delta
	if _run > 0.0:
		if absf(gap.x) < SIGHT * 1.6:
			_way = -signf(gap.x) if gap.x != 0.0 else _way
		var fast := (150.0 if kind == "altin" else 96.0) * (1.0 - 0.35 * minf(1.0, grow))
		vel.x = move_toward(vel.x, _way * fast, 620.0 * delta)
		if on_floor() and fmod(age, 0.36) < delta:
			vel.y = -95.0
	else:
		_graze(delta, 24.0)
	if grow > 0.55:
		_bump(0.7 + grow)
	_walk(delta)
	_pose(delta)


func _graze(delta: float, fast: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		_wait = randf_range(0.9, 2.6)
		_way = [-1.0, 0.0, 1.0].pick_random()
	vel.x = move_toward(vel.x, _way * fast, 260.0 * delta)
	if kind == "inek":
		_walk(delta)
		_pose(delta)


func _pose(_delta: float) -> void:
	if absf(vel.x) > 4.0:
		face = 1 if vel.x > 0.0 else -1
	W3Art.show_frame(body, 6 if _flash > 0.0 or _squash > 0.5 else (int(age * absf(vel.x) * 0.16) % 6 if absf(vel.x) > 6.0 else 0))


# Köşede kalan koyun avcının üstünden atlar.
func _at_wall() -> void:
	_way = -_way
	vel.x = _way * 120.0
	if _run > 0.0 and on_floor():
		vel.y = -285.0
		_run = 0.9
		game.audio.play("me", randf_range(0.9, 1.3), 400)


func _on_hurt(_amount: float, _way_hit: Vector2) -> void:
	_run = 1.1
	if kind == "inek":
		# İnek her darbede süt gibi para sızdırır.
		room.tip(self, 0.35)
		game.audio.play("mo", randf_range(0.9, 1.1), 500)
	elif randf() < 0.3:
		game.audio.play("me", randf_range(0.9, 1.35), 260)