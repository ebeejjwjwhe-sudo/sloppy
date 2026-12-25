class_name W3Pencere
extends W3Prey
## Saksıda büyüyen açılır pencere. Sapı uzar, olgunlaşınca değeri tam olur; BÜYÜME onu taşırır, sonunda patlar.
## Çarpısı kaçar: isabet ettiren çok daha derin keser. "37 VİRÜS" vurulunca saptan kopar, üstüne gelir.

const TALL := 74.0
## KAVGA kazananı bu kadar süre tam ekran kalır, o sırada bu kadar daha değerlidir.
const FULL_TIME := 4.0
const FULL_WORTH := 1.4
const CORNERS := [Vector2(1, -1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]

var root := Vector2.ZERO
var bloom := 0.0
var loose := false
var cross: Sprite2D
var _corner := 0
var _corner_wait := 0.0
var _ripe := 0.0
var _tall := TALL
## KAVGA: rakibe doğru eğilme ve tam ekranın kalan süresi.
var _lean := Vector2.ZERO
var _full := 0.0


func _born() -> void:
	root = position
	_tall = TALL * randf_range(0.72, 1.18)
	cross = W3Art.sprite("carpi")
	cross.z_index = 1
	add_child(cross)
	_stand()


func bulk() -> float:
	return (0.34 + 0.66 * bloom) * (1.0 + 0.7 * grow) * brawn() * (1.3 if _full > 0.0 else 1.0)


func can_grow() -> bool:
	return bloom >= 1.0 and not ghost and not loose


func deed() -> float:
	return 0.2 + 0.8 * bloom * bloom


func weak_spot() -> Rect2:
	var size := (13.0 + 1.1 * game.progress.board_level("bahce", 2)) * maxf(0.75, bulk())
	return Rect2(cross_at() - Vector2.ONE * size * 0.5, Vector2.ONE * size)


func weak_bonus() -> float:
	return 2.5 + game.progress.board_gain("bahce", 2)


func cross_at() -> Vector2:
	return center() + CORNERS[_corner] * (extent() * 0.5 - Vector2(6, 6))


## Yalnız olgun ve saksıdaki pencere kapışır.
func can_fight() -> bool:
	return bloom >= 1.0 and not loose


func _wrestle(delta: float) -> void:
	_lean = _lean.lerp((_clinch() - position + _lean).limit_length(46.0), minf(1.0, delta * 8.0))
	vel = vel.lerp(Vector2.ZERO, minf(1.0, delta * 7.0))
	_stand()
	_dress()


func _won(_loser: W3Prey) -> void:
	_full = FULL_TIME
	_ripe = 0.0
	perks["tam_ekran"] = FULL_WORTH


func calm() -> void:
	super()
	_shrink()


func _shrink() -> void:
	_full = 0.0
	perks.erase("tam_ekran")


func _think(delta: float) -> void:
	if _full > 0.0:
		_full -= delta
		if _full <= 0.0:
			_shrink()
	_lean = _lean.lerp(Vector2.ZERO, minf(1.0, delta * 6.0))
	if loose:
		_chase(delta)
	else:
		bloom = minf(1.0, bloom + delta * 0.21 * (1.0 + 0.6 * game.progress.board_gain("bahce", 1)))
		_stand()
		vel = vel.lerp(Vector2.ZERO, minf(1.0, delta * 7.0))
		if bloom >= 1.0 and grow >= game.rules.grow_cap():
			_ripe += delta
			if _ripe > 2.2:
				_pop()
				return
	_corner_wait -= delta
	if _corner_wait <= 0.0 or (room.has_player() and _corner_wait < 1.6 and game.player.center().distance_to(cross_at()) < 30.0):
		_hop_cross()
	_dress()
	if not game.quiet:
		body.rotation = 0.05 * sin(age * 1.7) + (0.05 * sin(age * 40.0) if _ripe > 0.0 else 0.0)


func _dress() -> void:
	if game.quiet:
		return
	cross.position = cross_at() - position
	cross.scale = Vector2.ONE * W3Art.PX * maxf(0.7, bulk()) * (1.0 + 0.09 * game.progress.board_level("bahce", 2))
	W3Art.show_frame(cross, 1 if _corner_wait < 0.3 else 0)
	W3Art.show_frame(body, 3 if _flash > 0.0 or _squash > 0.5 else (2 if loose or grow > 0.75 else int(age * 1.6) % 2))


func _stand() -> void:
	position = root + Vector2(5.0 * sin(age * 1.3) * bloom, -8.0 - _tall * bloom - extent().y * 0.32) + vel * 0.06 + _lean


func _hop_cross() -> void:
	_corner = (_corner + 1 + randi() % 3) % 4
	_corner_wait = 2.6
	game.audio.play("carpi", randf_range(1.5, 1.8), 600, -12.0)


func _chase(delta: float) -> void:
	var gap := player_gap()
	var goal := gap.normalized() * 74.0 if gap.x != INF else Vector2(30.0 * sin(age), 20.0 * cos(age * 1.4))
	vel = vel.move_toward(goal, 260.0 * delta)
	position += vel * delta
	var span := room.span()
	position.x = clampf(position.x, span.x + 24.0, span.y - 24.0)
	position.y = clampf(position.y, room.data.area.position.y + 40.0, room.data.floor_y() - 24.0)
	if _bump(1.0):
		vel = -gap.normalized() * 150.0


# Fazla beklenen pencere kendi kendine kapanır, yanındakini uçurur, para vermez.
func _pop() -> void:
	game.fx.burst(center(), look.spill, 26, 220.0)
	game.fx.ring(center(), look.spill, 86.0, 0.4)
	game.fx.word(center(), "PATLADI!", RetroUI.ACCENT_RED, 13, 0.9)
	game.audio.play("patla")
	if room.has_player() and game.player.center().distance_to(center()) < 82.0:
		game.shove(center(), 2.0)
	room.lose(self)


func _on_hurt(_amount: float, _way: Vector2) -> void:
	_corner_wait = minf(_corner_wait, 0.15)
	game.audio.play("pencere", randf_range(0.9, 1.15), 70)
	if kind == "virus" and not loose and hp > 0.0 and not ghost:
		loose = true
		game.fx.word(center(), "KAPATMA BENİ!", RetroUI.ACCENT_RED, 10)