class_name W3PlayerKat3
extends W3Player
## İki ödül de eldeki tuşlarla çalışır. Koşma, atılma ve çarpışma hâlâ W3Player'ın.
## Cetvel, atılma bittiğinde zıplamayı bırakana kadar kâğıdın dışına taşar.

const RULER_TIME := 0.52
const REACH_UP := 64.0

var ruler: float = 0.0
var _vertical: float = INF
## Tavana değiyor mu (cırt sesi yalnız ilk değişte).
var _hooked: bool = false


func arrive(at: Vector2) -> void:
	ruler = 0.0
	super.arrive(at)


func _earned(id: String) -> bool:
	var giver := W3Tracks.giver(id)
	return giver >= 0 and giver < game.progress.laps.size() and game.progress.can_move(id)


func _tick_dash(delta: float) -> void:
	super._tick_dash(delta)
	if not is_dashing() and jump_held and not grounded and _earned("cetvel"):
		ruler = RULER_TIME
		game.audio.play("cetvel")


func _tick_run(delta: float) -> void:
	_vertical = INF
	if not jump_held or grounded or jump_pressed or stun > 0.0:
		ruler = 0.0
	if stun <= 0.0:
		var lane := game.lane as W3TrackKat3
		if lane != null:
			_vertical = lane.stroke(self, delta)
		if not is_finite(_vertical) and climb < 0.0 and _earned("cirt") and game.lane != null:
			_vertical = ceiling_speed(delta)
		if not is_finite(_vertical) and ruler > 0.0:
			_vertical = 0.0
	if not is_finite(_vertical):
		_hooked = false
	if is_finite(_vertical):
		_buffer = 0.0
		_coyote = 0.0
		grounded = false
		if not game.quiet and ruler > 0.0:
			game.fx.dust(position, -face, 1)
	ruler = maxf(0.0, ruler - delta)
	super._tick_run(delta)
	_vertical = INF


## Düz tavana yalnız başının üstü değsin. Duvarın yan yüzü saçından çekmesin.
func ceiling_speed(delta: float) -> float:
	var head := position.y - TALL
	var near := Rect2(position.x - HALF + 1.0, head - REACH_UP, HALF * 2.0 - 2.0, REACH_UP + 1.0)
	var gap := INF
	for ceiling in game.solids(near):
		var distance := head - ceiling.end.y
		if distance >= -0.1:
			gap = minf(distance, gap)
	if not is_finite(gap):
		return INF
	if gap < 2.0:
		_spare = spares()
		if not _hooked:
			_hooked = true
			game.audio.play("cirt")
	else:
		game.audio.play("tavan_cek", 1.0, 240)
	return -clampf((gap - 0.05) / delta, 0.0, 260.0)


## Düşey hızı tam çarpışma hesabına girerken değiştir. Yerçekimini tahmin edip tersini ekleme.
func _shift(delta: float) -> void:
	if is_finite(_vertical):
		vel.y = _vertical
	super._shift(delta)
