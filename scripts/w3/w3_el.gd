class_name W3El
extends W3Prey
## Galerinin yerde gezenleri. Altı parmaklı bekçi sana koşar, zıplayıp tokat atar. Altı bacaklı altın kedi kaçar ve çabuk kaybolur.

const SIGHT := 170.0

var _wait := 0.0
var _way := 1.0
var _shy := 0.0
var _hung := 0.0
var _life := 14.0


func _born() -> void:
	_way = [-1.0, 1.0].pick_random()


## Çerçeveye takılır, kıpırdayamaz. Zaten takılıysa ya da havadaysa false.
func hang(seconds: float) -> bool:
	if _hung > 0.0 or not on_floor():
		return false
	_hung = seconds
	return true


func _think(delta: float) -> void:
	var gap := player_gap()
	_shy -= delta
	_hung -= delta
	if kind == "altin_kedi":
		_life -= delta
		if _life <= 0.0:
			game.fx.word(center(), "KAÇTI!", RetroUI.ACCENT_AMBER, 11)
			room.lose(self)
			return
	if _hung > 0.0:
		vel.x = 0.0
	elif kind == "altin_kedi":
		if absf(gap.x) < SIGHT:
			_way = -signf(gap.x) if gap.x != 0.0 else _way
		vel.x = move_toward(vel.x, _way * (158.0 if absf(gap.x) < SIGHT else 60.0), 700.0 * delta)
	elif absf(gap.x) < SIGHT and absf(gap.y) < 90.0 and not ghost:
		# Tokattan sonra bir süre geri çekilir.
		_way = signf(gap.x) * (-1.0 if _shy > 0.0 else 1.0)
		vel.x = move_toward(vel.x, _way * 88.0, 420.0 * delta)
		if on_floor() and _shy <= 0.0 and absf(gap.x) < 52.0:
			vel.y = -215.0
			game.audio.play("el_vur", randf_range(0.95, 1.1), 350, -4.0)
		if _shy <= 0.0 and _bump(0.8 + grow):
			_shy = 1.5
	else:
		_wait -= delta
		if _wait <= 0.0:
			_wait = randf_range(0.8, 2.4)
			_way = [-1.0, 0.0, 1.0].pick_random()
		vel.x = move_toward(vel.x, _way * 34.0, 260.0 * delta)
		if room.has_player() and absf(vel.x) > 10.0:
			game.audio.play("el_yuru", randf_range(0.9, 1.1), 420)
	_walk(delta)
	if absf(vel.x) > 4.0:
		face = 1 if vel.x > 0.0 else -1
	W3Art.show_frame(body, 6 if _flash > 0.0 or _squash > 0.5 else int(age * (2.0 + absf(vel.x) * 0.14)) % 6 if _hung <= 0.0 else 0)


func _at_wall() -> void:
	_way = -_way
	vel.x = _way * 90.0
	if kind == "altin_kedi" and on_floor():
		vel.y = -300.0


func _on_hurt(_amount: float, _hit: Vector2) -> void:
	_shy = maxf(_shy, 0.5)
	var fingers := game.progress.board_level("galeri", 1)
	if fingers > 0:
		room.tip(self, 0.12 * fingers)


func die(way: Vector2) -> void:
	if not gone:
		game.audio.play("kedi_ol" if kind == "altin_kedi" else "el_ol", randf_range(0.93, 1.08), 90)
	super(way)
